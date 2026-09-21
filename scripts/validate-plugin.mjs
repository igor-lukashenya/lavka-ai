#!/usr/bin/env node
/**
 * Validates this repo against the Agent Plugins Specification 1.0.0
 * (https://github.com/agentplugins/agent-plugins-spec).
 *
 * Checks the root `plugin.json` manifest (spec section 5), skill discovery in
 * `skills/` (section 7.1), and that the per-tool compatibility manifests still
 * agree with the portable manifest on name and version.
 */

import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const SCHEMA_ID = 'https://agent-plugins.org/schemas/1.0.0/plugin.schema.json';
const ALLOWED_FIELDS = [
  '$schema', 'name', 'version', 'description', 'author',
  'homepage', 'repository', 'license', 'keywords', 'extensions',
];
const NAME_PATTERN = /^(?!.*(?:--|\.\.))[a-z0-9](?:[a-z0-9.-]*[a-z0-9])?$/;

const errors = [];
const warnings = [];
const fail = (msg) => errors.push(msg);
const warn = (msg) => warnings.push(msg);
const readJson = (rel) => JSON.parse(fs.readFileSync(path.join(root, rel), 'utf8'));

// Section 5: manifest
const manifest = readJson('plugin.json');

if (manifest.$schema !== SCHEMA_ID) {
  fail(`plugin.json: $schema must be "${SCHEMA_ID}" (got ${JSON.stringify(manifest.$schema)})`);
}
if (typeof manifest.name !== 'string' || !manifest.name) {
  fail('plugin.json: name is required and must be a non-empty string');
} else if (manifest.name.length > 64 || !NAME_PATTERN.test(manifest.name)) {
  fail(`plugin.json: name "${manifest.name}" violates the section 5.5 name constraints`);
}
for (const field of Object.keys(manifest)) {
  if (!ALLOWED_FIELDS.includes(field)) {
    fail(`plugin.json: unknown top-level field "${field}" (the manifest schema is closed)`);
  }
}
for (const field of ['version', 'description', 'homepage', 'repository', 'license']) {
  if (field in manifest && typeof manifest[field] !== 'string') {
    fail(`plugin.json: ${field} must be a string`);
  }
}
if ('keywords' in manifest &&
    (!Array.isArray(manifest.keywords) || manifest.keywords.some((k) => typeof k !== 'string'))) {
  fail('plugin.json: keywords must be an array of strings');
}
if ('author' in manifest) {
  const author = manifest.author;
  if (typeof author !== 'object' || author === null || Array.isArray(author)) {
    fail('plugin.json: author must be an object');
  } else {
    for (const [key, value] of Object.entries(author)) {
      if (!['name', 'email', 'url'].includes(key)) {
        fail(`plugin.json: author.${key} is not a permitted author field`);
      } else if (typeof value !== 'string') {
        fail(`plugin.json: author.${key} must be a string`);
      }
    }
  }
}
if ('extensions' in manifest) {
  const ext = manifest.extensions;
  if (typeof ext !== 'object' || ext === null || Array.isArray(ext)) {
    fail('plugin.json: extensions must be an object keyed by reverse-domain namespace');
  } else {
    for (const [ns, value] of Object.entries(ext)) {
      if (typeof value !== 'object' || value === null || Array.isArray(value)) {
        fail(`plugin.json: extensions["${ns}"] must be an object`);
      }
    }
  }
}

// Section 7.1: skills are immediate children of skills/ holding a SKILL.md
const skillsDir = path.join(root, 'skills');
if (!fs.existsSync(skillsDir) || !fs.statSync(skillsDir).isDirectory()) {
  fail('skills/ is missing or is not a directory');
} else {
  const skills = fs.readdirSync(skillsDir, { withFileTypes: true }).filter((e) => e.isDirectory());
  if (!skills.length) warn('skills/ contains no skill directories');

  for (const entry of skills) {
    const skillPath = path.join(skillsDir, entry.name, 'SKILL.md');
    if (!fs.existsSync(skillPath) || !fs.statSync(skillPath).isFile()) {
      fail(`skills/${entry.name}: no SKILL.md, so it is not discovered as a skill`);
      continue;
    }
    const frontmatter = fs.readFileSync(skillPath, 'utf8').match(/^---\r?\n([\s\S]*?)\r?\n---/);
    if (!frontmatter) {
      fail(`skills/${entry.name}/SKILL.md: missing YAML frontmatter`);
      continue;
    }
    const name = frontmatter[1].match(/^name:\s*(.+?)\s*$/m)?.[1];
    const description = frontmatter[1].match(/^description:\s*(.+?)\s*$/m)?.[1];
    if (name !== entry.name) {
      fail(`skills/${entry.name}/SKILL.md: frontmatter name "${name}" must equal the folder name`);
    }
    if (!description) {
      fail(`skills/${entry.name}/SKILL.md: frontmatter description is required`);
    }
  }
}

// Compatibility manifests must not drift from the portable one. Run
// `npm run sync-version` (or `make sync-version`) to realign them.
const compatManifests = [
  ['package.json', (m) => [['version', m.version]]],
  ['.claude-plugin/plugin.json', (m) => [['version', m.version]]],
  ['.codex-plugin/plugin.json', (m) => [['version', m.version]]],
  ['.cursor-plugin/plugin.json', (m) => [['version', m.version]]],
  // A marketplace's own metadata.version is the catalog version, not the
  // plugin's, so only the per-plugin entries are compared.
  ['.claude-plugin/marketplace.json',
    (m) => (m.plugins || []).map((p, i) => [`plugins[${i}].version`, p.version])],
  ['.cursor-plugin/marketplace.json',
    (m) => (m.plugins || []).map((p, i) => [`plugins[${i}].version`, p.version])],
];

for (const [rel, extract] of compatManifests) {
  if (!fs.existsSync(path.join(root, rel))) continue;
  for (const [field, value] of extract(readJson(rel))) {
    if (value !== manifest.version) {
      warn(`${rel}: ${field} is ${JSON.stringify(value)}, expected ${manifest.version}`);
    }
  }
}

for (const message of warnings) console.warn(`warning: ${message}`);
for (const message of errors) console.error(`error: ${message}`);

if (errors.length) {
  console.error(`\nAgent Plugins 1.0.0 validation failed with ${errors.length} error(s).`);
  process.exit(1);
}
console.log(`Agent Plugins 1.0.0: plugin "${manifest.name}" is valid.`);
