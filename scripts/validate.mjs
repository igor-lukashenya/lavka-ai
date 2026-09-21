#!/usr/bin/env node
/**
 * Validates every plugin in this marketplace against the Agent Plugins
 * Specification 1.0.0 (https://github.com/agentplugins/agent-plugins-spec).
 *
 * Per plugin: the manifest (section 5), skill discovery in `skills/`
 * (section 7.1), and that the directory name matches the manifest name.
 * Repo-wide: the root is a marketplace and not itself a plugin, and every
 * catalog entry resolves.
 *
 * Generated files are not checked here - `generate-manifests.mjs --check` and
 * `generate-agents.mjs --check` own that, and `make check` runs all three.
 */

import fs from 'fs';
import {
  PLUGINS_DIR, SCHEMA_ID, abs, discoverPlugins, exists, isSemver, readCatalog,
} from './lib/catalog.mjs';

const ALLOWED_FIELDS = [
  '$schema', 'name', 'version', 'description', 'author',
  'homepage', 'repository', 'license', 'keywords', 'extensions',
];
const NAME_PATTERN = /^(?!.*(?:--|\.\.))[a-z0-9](?:[a-z0-9.-]*[a-z0-9])?$/;

const errors = [];
const warnings = [];
const fail = (msg) => errors.push(msg);
const warn = (msg) => warnings.push(msg);

/** Section 5: the manifest schema is closed - unknown fields are an error. */
const validateManifest = (manifest, where, dirName) => {
  if (manifest.$schema !== SCHEMA_ID) {
    fail(`${where}: $schema must be "${SCHEMA_ID}" (got ${JSON.stringify(manifest.$schema)})`);
  }
  if (typeof manifest.name !== 'string' || !manifest.name) {
    fail(`${where}: name is required and must be a non-empty string`);
  } else {
    if (manifest.name.length > 64 || !NAME_PATTERN.test(manifest.name)) {
      fail(`${where}: name "${manifest.name}" violates the section 5.5 name constraints`);
    }
    if (manifest.name !== dirName) {
      fail(`${where}: name "${manifest.name}" must equal the directory name "${dirName}"`);
    }
  }
  for (const field of Object.keys(manifest)) {
    if (!ALLOWED_FIELDS.includes(field)) {
      fail(`${where}: unknown top-level field "${field}" (the manifest schema is closed)`);
    }
  }
  for (const field of ['version', 'description', 'homepage', 'repository', 'license']) {
    if (field in manifest && typeof manifest[field] !== 'string') {
      fail(`${where}: ${field} must be a string`);
    }
  }
  if (!manifest.version) {
    fail(`${where}: version is required so the marketplace can pin the plugin`);
  } else if (typeof manifest.version === 'string' && !isSemver(manifest.version)) {
    fail(`${where}: version "${manifest.version}" is not a semantic version`);
  }
  if ('keywords' in manifest
      && (!Array.isArray(manifest.keywords) || manifest.keywords.some((k) => typeof k !== 'string'))) {
    fail(`${where}: keywords must be an array of strings`);
  }
  if ('author' in manifest) {
    const author = manifest.author;
    if (typeof author !== 'object' || author === null || Array.isArray(author)) {
      fail(`${where}: author must be an object`);
    } else {
      for (const [key, value] of Object.entries(author)) {
        if (!['name', 'email', 'url'].includes(key)) {
          fail(`${where}: author.${key} is not a permitted author field`);
        } else if (typeof value !== 'string') {
          fail(`${where}: author.${key} must be a string`);
        }
      }
    }
  }
  if ('extensions' in manifest) {
    const ext = manifest.extensions;
    if (typeof ext !== 'object' || ext === null || Array.isArray(ext)) {
      fail(`${where}: extensions must be an object keyed by reverse-domain namespace`);
    } else {
      for (const [ns, value] of Object.entries(ext)) {
        if (!ns.includes('.')) {
          fail(`${where}: extensions["${ns}"] must be a reverse-domain namespace (section 8.1)`);
        }
        if (typeof value !== 'object' || value === null || Array.isArray(value)) {
          fail(`${where}: extensions["${ns}"] must be an object`);
        }
      }
    }
  }
};

/** Section 7.1: skills are immediate children of skills/ holding a SKILL.md. */
const validateSkills = (pluginRel) => {
  const skillsDir = abs(pluginRel, 'skills');
  if (!fs.existsSync(skillsDir)) {
    warn(`${pluginRel}: no skills/ directory, so the plugin ships no skills`);
    return;
  }
  const entries = fs.readdirSync(skillsDir, { withFileTypes: true }).filter((e) => e.isDirectory());
  if (!entries.length) warn(`${pluginRel}/skills: contains no skill directories`);

  for (const entry of entries) {
    const where = `${pluginRel}/skills/${entry.name}`;
    const skillPath = abs(where, 'SKILL.md');
    if (!fs.existsSync(skillPath) || !fs.statSync(skillPath).isFile()) {
      fail(`${where}: no SKILL.md, so it is not discovered as a skill`);
      continue;
    }
    const frontmatter = fs.readFileSync(skillPath, 'utf8').match(/^---\r?\n([\s\S]*?)\r?\n---/);
    if (!frontmatter) {
      fail(`${where}/SKILL.md: missing YAML frontmatter`);
      continue;
    }
    const name = frontmatter[1].match(/^name:\s*(.+?)\s*$/m)?.[1];
    const description = frontmatter[1].match(/^description:\s*(.+?)\s*$/m)?.[1];
    if (name !== entry.name) {
      fail(`${where}/SKILL.md: frontmatter name "${name}" must equal the folder name`);
    }
    if (!description) {
      fail(`${where}/SKILL.md: frontmatter description is required`);
    }
  }
};

// The root is a marketplace. Leftovers from the single-plugin layout would be
// picked up by clients that read the portable manifest and load the wrong thing.
for (const leftover of ['plugin.json', 'skills', 'agents', 'agent-sources']) {
  if (exists(leftover)) {
    fail(`${leftover}: the repo root is a marketplace, not a plugin - this belongs inside ${PLUGINS_DIR}/<name>/`);
  }
}

const plugins = discoverPlugins();
if (!plugins.length) fail(`${PLUGINS_DIR}/: no plugins found`);

for (const plugin of plugins) {
  validateManifest(plugin.manifest, `${plugin.rel}/plugin.json`, plugin.dir);
  validateSkills(plugin.rel);

  if (exists(`${plugin.rel}/agents.json`)) {
    const { agents } = JSON.parse(fs.readFileSync(abs(plugin.rel, 'agents.json'), 'utf8'));
    if (!Array.isArray(agents)) fail(`${plugin.rel}/agents.json: "agents" must be an array`);
  }
}

// Catalog entries must resolve: in-repo names are discovered, so only the
// externally hosted ones can be wrong, plus name collisions between the two.
const catalog = readCatalog();
const names = new Set(plugins.map((p) => p.manifest.name));
for (const entry of catalog.external) {
  if (!entry.name) fail('marketplace.json: an external entry has no name');
  if (names.has(entry.name)) {
    fail(`marketplace.json: external entry "${entry.name}" collides with an in-repo plugin`);
  }
  if (!entry.source?.repo && !entry.source?.url) {
    fail(`marketplace.json: external entry "${entry.name}" needs source.repo or source.url`);
  }
  names.add(entry.name);
}

for (const message of warnings) console.warn(`warning: ${message}`);
for (const message of errors) console.error(`error: ${message}`);

if (errors.length) {
  console.error(`\nAgent Plugins 1.0.0 validation failed with ${errors.length} error(s).`);
  process.exit(1);
}
console.log(`Agent Plugins 1.0.0: ${plugins.length} plugin(s) valid (${plugins.map((p) => p.manifest.name).join(', ')}).`);
