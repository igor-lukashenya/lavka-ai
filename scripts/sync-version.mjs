#!/usr/bin/env node
/**
 * Propagates the `package.json` version into every other manifest, so the
 * portable Agent Plugins manifest and the per-tool compatibility manifests
 * never drift apart.
 *
 *   node scripts/sync-version.mjs            # sync to package.json's version
 *   node scripts/sync-version.mjs 2.2.0      # set that version everywhere
 *
 * Run by the npm `version` lifecycle hook, so `npm version <patch|minor|major>`
 * and `make bump-*` update all manifests in the same commit.
 */

import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');

// Each target lists the JSON paths holding the plugin version. A marketplace's
// own `metadata.version` is the catalog version, not the plugin's, so it is
// deliberately absent here.
const TARGETS = [
  { file: 'package.json', paths: [['version']] },
  { file: 'plugin.json', paths: [['version']] },
  { file: '.claude-plugin/plugin.json', paths: [['version']] },
  { file: '.claude-plugin/marketplace.json', paths: [['plugins', '*', 'version']] },
  { file: '.codex-plugin/plugin.json', paths: [['version']] },
  { file: '.cursor-plugin/plugin.json', paths: [['version']] },
  { file: '.cursor-plugin/marketplace.json', paths: [['plugins', '*', 'version']] },
];

const [, , requested] = process.argv;
if (requested && !/^\d+\.\d+\.\d+(?:[-+].+)?$/.test(requested)) {
  console.error(`error: "${requested}" is not a semantic version (expected x.y.z)`);
  process.exit(1);
}

const pkgPath = path.join(root, 'package.json');
const version = requested || JSON.parse(fs.readFileSync(pkgPath, 'utf8')).version;
if (!version) {
  console.error('error: no version found in package.json and none given');
  process.exit(1);
}

/** Sets `value` at `keys` in `target`, expanding a `*` key over array entries. */
const setAt = (target, keys, value) => {
  const [key, ...rest] = keys;
  if (key === '*') {
    if (!Array.isArray(target)) return 0;
    return target.reduce((count, entry) => count + setAt(entry, rest, value), 0);
  }
  if (target === undefined || target === null) return 0;
  if (!rest.length) {
    if (target[key] === value) return 0;
    target[key] = value;
    return 1;
  }
  return setAt(target[key], rest, value);
};

let changedFiles = 0;
for (const { file, paths } of TARGETS) {
  const filePath = path.join(root, file);
  if (!fs.existsSync(filePath)) {
    console.warn(`warning: ${file} not found, skipping`);
    continue;
  }
  const raw = fs.readFileSync(filePath, 'utf8');
  const json = JSON.parse(raw);
  const changes = paths.reduce((count, keys) => count + setAt(json, keys, version), 0);
  if (!changes) continue;

  const trailingNewline = raw.endsWith('\n') ? '\n' : '';
  fs.writeFileSync(filePath, `${JSON.stringify(json, null, 2)}${trailingNewline}`);
  console.log(`${file}: version -> ${version}`);
  changedFiles += 1;
}

console.log(changedFiles
  ? `Synced version ${version} across ${changedFiles} manifest(s).`
  : `All manifests already at version ${version}.`);
