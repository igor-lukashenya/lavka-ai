#!/usr/bin/env node
/**
 * Generates every per-client manifest in the repo from the canonical sources.
 *
 *   node scripts/generate-manifests.mjs            # write them
 *   node scripts/generate-manifests.mjs --check    # fail if any is out of date
 *
 * Inputs:
 *   plugins/<name>/plugin.json   the portable Agent Plugins 1.0.0 manifest
 *   catalog.json                 catalog identity + externally hosted plugins
 *
 * Outputs:
 *   plugins/<name>/.claude-plugin/plugin.json   compatibility shims
 *   plugins/<name>/.codex-plugin/plugin.json
 *   plugins/<name>/.cursor-plugin/plugin.json
 *   plugins/<name>/package.json                 opencode v2 package
 *   plugins/<name>/opencode/index.js            opencode v2 entry
 *   .claude-plugin/marketplace.json             catalogs (Claude Code, Copilot CLI)
 *   .cursor-plugin/marketplace.json
 *   .agents/plugins/marketplace.json            (Codex)
 *   package.json                                 the `pi.skills` array
 *
 * Plugin discovery and marketplaces are outside the Agent Plugins spec, which
 * is why these client formats exist at all. Generating them means a new plugin
 * needs exactly one hand-written file.
 */

import fs from 'fs';
import {
  NS, abs, discoverPlugins, displayName, exists, ext, readCatalog, readJson, writeJson, writeText,
} from './lib/catalog.mjs';

const check = process.argv.includes('--check');

const catalog = readCatalog();
const plugins = discoverPlugins();
const stale = [];

const record = (rel, value) => {
  if (writeJson(rel, value, { check })) {
    stale.push(rel);
    if (!check) console.log(`${rel}: written`);
  }
};

const recordText = (rel, content) => {
  if (writeText(rel, content, { check })) {
    stale.push(rel);
    if (!check) console.log(`${rel}: written`);
  }
};

const opencodeEntry = fs.readFileSync(abs('scripts/templates/opencode-entry.js'), 'utf8');

/** Shared metadata every client shim repeats. */
const common = (manifest) => ({
  name: manifest.name,
  version: manifest.version,
  description: manifest.description,
  ...(manifest.author ? { author: manifest.author } : {}),
  ...(manifest.homepage ? { homepage: manifest.homepage } : {}),
  ...(manifest.repository ? { repository: manifest.repository } : {}),
  ...(manifest.license ? { license: manifest.license } : {}),
  ...(manifest.keywords ? { keywords: manifest.keywords } : {}),
});

// ---------------------------------------------------------------- plugin shims

for (const { rel, manifest } of plugins) {
  // Claude Code and Copilot CLI read the plugin manifest from .claude-plugin/
  // and discover skills/ relative to the plugin root, so no skills pointer.
  record(`${rel}/.claude-plugin/plugin.json`, common(manifest));

  // Codex wants an explicit skills path plus its interface block.
  const codex = ext(manifest, NS.codex);
  record(`${rel}/.codex-plugin/plugin.json`, {
    ...common(manifest),
    skills: './skills/',
    ...(codex.interface ? { interface: codex.interface } : {}),
  });

  // Cursor wants a displayName and an explicit skills path.
  record(`${rel}/.cursor-plugin/plugin.json`, {
    name: manifest.name,
    displayName: displayName(manifest),
    description: manifest.description,
    version: manifest.version,
    ...(manifest.author ? { author: manifest.author } : {}),
    ...(manifest.homepage ? { homepage: manifest.homepage } : {}),
    ...(manifest.repository ? { repository: manifest.repository } : {}),
    ...(manifest.license ? { license: manifest.license } : {}),
    ...(manifest.keywords ? { keywords: manifest.keywords } : {}),
    skills: './skills/',
  });

  // opencode v2 installs a plugin as an npm package, so each plugin dir gets a
  // package.json and an entry module. `opencode plugin add
  // 'github:<owner>/<repo>::path:plugins/<name>'` then installs just this one.
  record(`${rel}/package.json`, {
    name: `@lavka-ai/${manifest.name}`,
    version: manifest.version,
    description: manifest.description,
    type: 'module',
    exports: { '.': './opencode/index.js' },
    ...(manifest.repository ? { repository: manifest.repository } : {}),
    ...(manifest.license ? { license: manifest.license } : {}),
    dependencies: { '@opencode/plugin': 'latest' },
  });
  recordText(`${rel}/opencode/index.js`, opencodeEntry);
}

// ------------------------------------------------------------------ catalogs

/**
 * Normalises one catalog entry to the fields the client formats draw from,
 * covering both in-repo plugins and externally hosted ones.
 */
const entries = [
  ...plugins.map(({ source, manifest }) => ({
    name: manifest.name,
    description: manifest.description,
    version: manifest.version,
    displayName: displayName(manifest),
    category: ext(manifest, NS.marketplace).category,
    author: manifest.author,
    local: source,
  })),
  ...catalog.external.map((entry) => ({
    name: entry.name,
    description: entry.description,
    version: entry.version,
    displayName: entry.displayName || entry.name,
    category: entry.category,
    author: entry.author || catalog.owner,
    external: entry.source,
  })),
];

/** Claude Code / Copilot CLI: a relative path, or a typed source object. */
const claudeSource = (entry) => entry.local ?? (
  entry.external?.type === 'github'
    ? { source: 'github', repo: entry.external.repo }
    : { source: 'url', url: entry.external?.url }
);

record('.claude-plugin/marketplace.json', {
  name: catalog.name,
  owner: catalog.owner,
  metadata: {
    description: catalog.description,
    version: readJson('package.json').version,
  },
  plugins: entries.map((entry) => ({
    name: entry.name,
    source: claudeSource(entry),
    description: entry.description,
    ...(entry.version ? { version: entry.version } : {}),
    ...(entry.category ? { category: entry.category } : {}),
    strict: true,
  })),
});

record('.cursor-plugin/marketplace.json', {
  name: catalog.name,
  displayName: 'CR3W Marketplace',
  description: catalog.description,
  owner: catalog.owner,
  plugins: entries.map((entry) => ({
    name: entry.name,
    displayName: entry.displayName,
    description: entry.description,
    ...(entry.version ? { version: entry.version } : {}),
    source: entry.local ?? entry.external?.url ?? `https://github.com/${entry.external?.repo}`,
    author: entry.author,
  })),
});

record('.agents/plugins/marketplace.json', {
  name: catalog.name,
  interface: { displayName: 'CR3W Marketplace' },
  plugins: entries.map((entry) => ({
    name: entry.name,
    description: entry.description,
    source: entry.local
      ? { source: 'url', url: entry.local }
      : { source: 'url', url: entry.external?.url ?? `https://github.com/${entry.external?.repo}` },
    policy: { installation: 'AVAILABLE', authentication: 'ON_INSTALL' },
    category: entry.category || 'Developer Tools',
  })),
});

// --------------------------------------------------------------- pi.skills

// Pi.dev has no per-plugin selection, so it gets every plugin's skills dir.
const pkg = readJson('package.json');
pkg.pi = { ...pkg.pi, skills: plugins.map(({ source }) => `${source}/skills`) };

// pi-subagents discovers package agents from `pi.subagents.agents`. Only
// plugins that actually define agents contribute a directory.
const piTarget = readJson('agent-targets.json').targets.pi;
const piAgentDirs = piTarget
  ? plugins
      .filter(({ source }) => exists(`${source}/agents.json`) && (readJson(`${source}/agents.json`).agents ?? []).length > 0)
      .map(({ source }) => `${source}/${piTarget.output.replace(/^\.\//, '')}`)
  : [];
pkg.pi = { ...pkg.pi, subagents: { ...pkg.pi.subagents, agents: piAgentDirs } };
record('package.json', pkg);

// ------------------------------------------------------------------ report

if (check) {
  if (stale.length) {
    console.error(`error: generated manifests are out of date:\n  ${stale.join('\n  ')}`);
    console.error('\nRun `make manifests` and commit the result.');
    process.exit(1);
  }
  console.log(`Generated manifests are up to date (${plugins.length} plugin(s), ${entries.length} catalog entr(ies)).`);
} else {
  console.log(stale.length
    ? `Generated ${stale.length} manifest(s).`
    : 'All manifests already up to date.');
}
