#!/usr/bin/env node
/**
 * Scaffolds a new plugin in this marketplace.
 *
 *   node scripts/new-plugin.mjs <name> [--desc "..."] [--display "..."]
 *                               [--category "..."] [--no-bootstrap]
 *
 * Writes the one file that cannot be derived - the portable `plugin.json` -
 * plus an empty agent source and a `using-<name>` bootstrap skill, then runs
 * the manifest and agent generators so the per-client shims and every
 * marketplace entry appear immediately.
 */

import fs from 'fs';
import { execFileSync } from 'child_process';
import {
  NS, PLUGINS_DIR, SCHEMA_ID, abs, exists, readCatalog, writeJson,
} from './lib/catalog.mjs';

const NAME_PATTERN = /^(?!.*(?:--|\.\.))[a-z0-9](?:[a-z0-9.-]*[a-z0-9])?$/;

// Flags that take a value, so a positional scan can skip past their argument.
const VALUED = new Set(['desc', 'display', 'category']);

const flags = {};
const positional = [];
for (const argv = process.argv.slice(2); argv.length;) {
  const arg = argv.shift();
  if (!arg.startsWith('--')) {
    positional.push(arg);
    continue;
  }
  const key = arg.slice(2);
  flags[key] = VALUED.has(key) ? argv.shift() : true;
}

const [name] = positional;
const flag = (key) => (typeof flags[key] === 'string' ? flags[key] : undefined);
const bootstrap = !flags['no-bootstrap'];

if (!name) {
  console.error('usage: node scripts/new-plugin.mjs <name> [--desc "..."] [--display "..."] [--category "..."] [--no-bootstrap]');
  process.exit(1);
}
if (name.length > 64 || !NAME_PATTERN.test(name)) {
  console.error(`error: "${name}" is not a valid plugin name (lowercase kebab-case, section 5.5)`);
  process.exit(1);
}

const rel = `${PLUGINS_DIR}/${name}`;
if (exists(rel)) {
  console.error(`error: ${rel} already exists`);
  process.exit(1);
}

const catalog = readCatalog();
const title = name.replace(/[-.]/g, ' ').replace(/\b\w/g, (c) => c.toUpperCase());
const display = flag('display') || title;
const description = flag('desc') || `Project skills for ${title}`;
const category = flag('category') || 'Project Skills';

writeJson(`${rel}/plugin.json`, {
  $schema: SCHEMA_ID,
  name,
  version: '0.1.0',
  description,
  author: catalog.owner,
  homepage: catalog.repository,
  repository: catalog.repository,
  license: 'MIT',
  keywords: [name, 'project-skills'],
  extensions: {
    [NS.marketplace]: { displayName: display, category },
    [NS.codex]: {
      interface: {
        displayName: display,
        shortDescription: description,
        longDescription: description,
        developerName: catalog.owner?.name,
        category: 'Coding',
        capabilities: ['Interactive', 'Read', 'Write'],
      },
    },
  },
});

writeJson(`${rel}/agents.json`, {
  $comment: `Agent definitions for the ${name} plugin. Each agent is a thin delegator to a skill in this plugin. See agent-targets.json at the repo root for the tier -> model mapping. Run \`make agents\` after editing.`,
  agents: [],
});

const write = (relPath, content) => {
  fs.mkdirSync(abs(relPath).replace(/\/[^/]+$/, ''), { recursive: true });
  fs.writeFileSync(abs(relPath), content);
  console.log(`${relPath}: written`);
};

write(`${rel}/README.md`, `# ${display}

${description}

Part of the [cr3w marketplace](${catalog.repository}).

## Skills

| Skill | Load When |
|-------|-----------|
${bootstrap ? `| \`using-${name}\` | Bootstrap - lists this plugin's skills |\n` : ''}
## Install

\`\`\`text
/plugin marketplace add ${(catalog.repository || '').replace('https://github.com/', '')}
/plugin install ${name}@${catalog.name}
\`\`\`

Run \`make list\` in the marketplace repo for install commands for every tool.
`);

if (bootstrap) {
  write(`${rel}/skills/using-${name}/SKILL.md`, `---
name: using-${name}
description: Bootstrap for the ${display} plugin - establishes the skills it provides and when to use them. Load at session start or when working in the ${display} project.
---

# Using ${display}

${description}

## Available Skills

| Skill | Load When |
|-------|-----------|
| _add skills here_ | _describe when to load them_ |

## Project Context

If the current project has a \`.cr3w/\` folder, read it for project-specific
guidance:

- \`.cr3w/context.md\` - architecture, domain knowledge, team conventions
- \`.cr3w/workspace.yaml\` - repository list, tech stack, deployment targets
`);
}

// Generate everything derived, so the new plugin is installable right away.
for (const script of ['generate-manifests.mjs', 'generate-agents.mjs']) {
  execFileSync('node', [abs('scripts', script)], { stdio: 'inherit' });
}

console.log(`
Created ${rel}. Next:
  1. Add skills under ${rel}/skills/<skill-name>/SKILL.md
  2. List them in ${bootstrap ? `${rel}/skills/using-${name}/SKILL.md` : `${rel}/README.md`}
  3. make check
  4. make bump PLUGIN=${name} LEVEL=minor`);
