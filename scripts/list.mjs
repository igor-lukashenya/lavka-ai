#!/usr/bin/env node
/**
 * Prints the marketplace catalog and the install command for every plugin in
 * every supported tool.
 *
 *   node scripts/list.mjs             # the whole catalog
 *   node scripts/list.mjs <plugin>    # one plugin, with install commands
 */

import { discoverPlugins, exists, readCatalog, readJson } from './lib/catalog.mjs';

const catalog = readCatalog();
const plugins = discoverPlugins();
const [wanted] = process.argv.slice(2).filter((arg) => !arg.startsWith('--'));

const repoSlug = (catalog.repository || '').replace('https://github.com/', '');

const installCommands = (name) => [
  ['Claude Code', `/plugin marketplace add ${repoSlug}\n    /plugin install ${name}@${catalog.name}`],
  ['Copilot CLI', `copilot plugin marketplace add ${repoSlug}\n    copilot plugin install ${name}@${catalog.name}`],
  ['Codex CLI', `codex plugin marketplace add ${repoSlug}\n    codex plugin install ${name}`],
  ['Cursor', `/add-plugin, then search for "${name}"`],
  ['opencode', `CR3W_PLUGINS=${name} in the environment (comma-separate to load several)`],
  ['Pi.dev', `pi install git:github.com/${repoSlug} (loads every plugin's skills)`],
];

const agentCount = (plugin) => (exists(`${plugin.rel}/agents.json`)
  ? (readJson(`${plugin.rel}/agents.json`).agents || []).length
  : 0);

if (wanted) {
  const plugin = plugins.find((p) => p.manifest.name === wanted || p.dir === wanted);
  if (!plugin) {
    console.error(`error: no plugin named "${wanted}"`);
    console.error(`available: ${plugins.map((p) => p.manifest.name).join(', ')}`);
    process.exit(1);
  }
  const { manifest } = plugin;
  console.log(`\n${manifest.name} ${manifest.version}\n${manifest.description}\n`);
  console.log(`source:  ${plugin.source}`);
  console.log(`skills:  ${plugin.skills.join(', ') || 'none'}`);
  console.log(`agents:  ${agentCount(plugin) || 'none'}\n`);
  console.log('install:');
  for (const [tool, command] of installCommands(manifest.name)) {
    console.log(`  ${tool}\n    ${command}`);
  }
  console.log();
  process.exit(0);
}

console.log(`\n${catalog.name} - ${catalog.description}`);
console.log(`${catalog.repository}\n`);

const rows = [
  ...plugins.map((plugin) => [
    plugin.manifest.name,
    plugin.manifest.version,
    String(plugin.skills.length),
    String(agentCount(plugin)),
    'in-repo',
  ]),
  ...catalog.external.map((entry) => [
    entry.name,
    entry.version || '-',
    '-',
    '-',
    entry.source?.repo || entry.source?.url || 'external',
  ]),
];

const headers = ['PLUGIN', 'VERSION', 'SKILLS', 'AGENTS', 'SOURCE'];
const widths = headers.map((header, i) =>
  Math.max(header.length, ...rows.map((row) => row[i].length)));
const line = (cells) => cells.map((cell, i) => cell.padEnd(widths[i])).join('  ').trimEnd();

console.log(line(headers));
console.log(widths.map((width) => '-'.repeat(width)).join('  '));
for (const row of rows) console.log(line(row));

console.log(`\nInstall commands for one plugin: make list PLUGIN=<name>`);
