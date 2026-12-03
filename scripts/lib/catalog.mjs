/**
 * shared helpers for the Lavka marketplace.
 *
 * The repo root is a marketplace, not a plugin: every plugin is a directory
 * under `plugins/` rooted at its own `plugin.json`, as Agent Plugins 1.0.0
 * section 4.1 requires. Each plugin's portable manifest is the single source
 * of truth - the per-client shims and the marketplace catalogs are generated
 * from it, so nothing can drift.
 */

import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

export const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..');

export const SCHEMA_ID = 'https://agent-plugins.org/schemas/1.0.0/plugin.schema.json';
export const PLUGINS_DIR = 'plugins';

/** Reverse-domain namespaces this repo reads out of a manifest's `extensions`. */
export const NS = {
  marketplace: 'dev.cr3w.marketplace',
  codex: 'com.openai.codex',
  cursor: 'com.cursor',
};

export const abs = (...parts) => path.join(root, ...parts);
export const readJson = (rel) => JSON.parse(fs.readFileSync(abs(rel), 'utf8'));
export const exists = (rel) => fs.existsSync(abs(rel));

/**
 * Writes JSON only when the content actually changes, so generators are
 * idempotent and `--check` can compare byte for byte.
 * Returns true when the file was written (or would be, in check mode).
 */
export const writeJson = (rel, value, { check = false } = {}) => {
  const content = `${JSON.stringify(value, null, 2)}\n`;
  const filePath = abs(rel);
  const current = fs.existsSync(filePath) ? fs.readFileSync(filePath, 'utf8') : null;
  if (current === content) return false;
  if (!check) {
    fs.mkdirSync(path.dirname(filePath), { recursive: true });
    fs.writeFileSync(filePath, content);
  }
  return true;
};

/** Text counterpart of writeJson, with the same write-only-on-change contract. */
export const writeText = (rel, content, { check = false } = {}) => {
  const filePath = abs(rel);
  const current = fs.existsSync(filePath) ? fs.readFileSync(filePath, 'utf8') : null;
  if (current === content) return false;
  if (!check) {
    fs.mkdirSync(path.dirname(filePath), { recursive: true });
    fs.writeFileSync(filePath, content);
  }
  return true;
};

/**
 * Reads the root catalog file (identity plus externally hosted plugins).
 * Deliberately NOT named marketplace.json: a root file of that name shadows
 * .claude-plugin/marketplace.json for Copilot CLI, which then rejects the repo.
 */
export const readCatalog = () => {
  const catalog = readJson('catalog.json');
  catalog.external = catalog.external || [];
  return catalog;
};

/**
 * Discovers in-repo plugins: every immediate child of `plugins/` holding a
 * `plugin.json`. Returned sorted by name so generated output is stable.
 */
export const discoverPlugins = () => {
  const dir = abs(PLUGINS_DIR);
  if (!fs.existsSync(dir)) return [];

  return fs.readdirSync(dir, { withFileTypes: true })
    .filter((entry) => entry.isDirectory())
    .map((entry) => entry.name)
    .filter((name) => fs.existsSync(path.join(dir, name, 'plugin.json')))
    .sort()
    .map((name) => {
      const rel = `${PLUGINS_DIR}/${name}`;
      return {
        dir: name,
        rel,
        source: `./${rel}`,
        manifest: readJson(`${rel}/plugin.json`),
        skills: listSkills(rel),
      };
    });
};

/** Lists the skill directory names of a plugin (section 7.1: no recursion). */
export const listSkills = (pluginRel) => {
  const dir = abs(pluginRel, 'skills');
  if (!fs.existsSync(dir)) return [];
  return fs.readdirSync(dir, { withFileTypes: true })
    .filter((entry) => entry.isDirectory() && fs.existsSync(path.join(dir, entry.name, 'SKILL.md')))
    .map((entry) => entry.name)
    .sort();
};

/** Returns a plugin by name, or exits with a clear error listing what exists. */
export const requirePlugin = (name) => {
  const plugins = discoverPlugins();
  const found = plugins.find((plugin) => plugin.manifest.name === name || plugin.dir === name);
  if (!found) {
    console.error(`error: no plugin named "${name}" in ${PLUGINS_DIR}/`);
    console.error(`available: ${plugins.map((p) => p.manifest.name).join(', ') || 'none'}`);
    process.exit(1);
  }
  return found;
};

/** Reads a reverse-domain extension block, always returning an object. */
export const ext = (manifest, namespace) => manifest.extensions?.[namespace] ?? {};

/** The display name a client should show, falling back to the plugin name. */
export const displayName = (manifest) =>
  ext(manifest, NS.marketplace).displayName
  || ext(manifest, NS.cursor).displayName
  || manifest.name;

export const isSemver = (value) => /^\d+\.\d+\.\d+(?:[-+].+)?$/.test(value);
