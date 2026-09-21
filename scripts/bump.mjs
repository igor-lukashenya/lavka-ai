#!/usr/bin/env node
/**
 * Bumps one plugin's version, regenerates everything derived from it, then
 * commits and tags.
 *
 *   node scripts/bump.mjs <plugin> patch|minor|major
 *   node scripts/bump.mjs <plugin> --version 2.4.0
 *   node scripts/bump.mjs <plugin> minor --no-commit
 *
 * Each plugin versions independently, so the tag is `<plugin>-v<x.y.z>` and
 * the commit touches only that plugin plus the regenerated catalogs. The repo
 * `package.json` version is the tooling version and is deliberately untouched.
 */

import { execFileSync } from 'child_process';
import { abs, isSemver, readJson, requirePlugin, writeJson } from './lib/catalog.mjs';

const LEVELS = ['patch', 'minor', 'major'];

const argv = process.argv.slice(2);
const noCommit = argv.includes('--no-commit');
const explicit = argv.includes('--version') ? argv[argv.indexOf('--version') + 1] : undefined;
const positional = argv.filter((arg) => !arg.startsWith('--') && arg !== explicit);
const [pluginName, level] = positional;

if (!pluginName || (!level && !explicit)) {
  console.error('usage: node scripts/bump.mjs <plugin> <patch|minor|major>');
  console.error('       node scripts/bump.mjs <plugin> --version <x.y.z>');
  process.exit(1);
}
if (level && !LEVELS.includes(level)) {
  console.error(`error: "${level}" is not one of ${LEVELS.join(', ')}`);
  process.exit(1);
}
if (explicit && !isSemver(explicit)) {
  console.error(`error: "${explicit}" is not a semantic version (expected x.y.z)`);
  process.exit(1);
}

const git = (...args) => execFileSync('git', args, { cwd: abs('.'), encoding: 'utf8' }).trim();

if (!noCommit && git('status', '--porcelain')) {
  console.error('error: working tree is not clean - commit or stash first, or pass --no-commit');
  process.exit(1);
}

const plugin = requirePlugin(pluginName);
const name = plugin.manifest.name;
const from = plugin.manifest.version;

const next = () => {
  if (explicit) return explicit;
  const [major, minor, patch] = from.split('.').map(Number);
  if (level === 'major') return `${major + 1}.0.0`;
  if (level === 'minor') return `${major}.${minor + 1}.0`;
  return `${major}.${minor}.${patch + 1}`;
};

const version = next();
if (version === from) {
  console.error(`error: ${name} is already at ${version}`);
  process.exit(1);
}

const manifest = readJson(`${plugin.rel}/plugin.json`);
manifest.version = version;
writeJson(`${plugin.rel}/plugin.json`, manifest);
console.log(`${plugin.rel}/plugin.json: ${from} -> ${version}`);

// Shims and catalogs carry the version too, so regenerate before committing.
execFileSync('node', [abs('scripts', 'generate-manifests.mjs')], { stdio: 'inherit' });

if (noCommit) {
  console.log(`\n${name} is at ${version}. Nothing committed (--no-commit).`);
  process.exit(0);
}

const tag = `${name}-v${version}`;
git('add', '-A');
git('commit', '-m', `release(${name}): v${version}`);
git('tag', '-a', tag, '-m', `${name} v${version}`);

console.log(`
Committed and tagged ${tag}.
Push with: git push origin HEAD --follow-tags`);
