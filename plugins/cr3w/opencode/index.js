/**
 * opencode v2 entry for a cr3w marketplace plugin.
 *
 * GENERATED from scripts/templates/opencode-entry.js - do not edit by hand.
 * Run `make manifests` instead.
 *
 * Installed with `opencode plugin add`, one plugin at a time via the `::path:`
 * selector. It registers every skill in the plugin's `skills/` directory and
 * injects the plugin's `using-*` bootstrap skill into the session context.
 */

import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { Plugin } from '@opencode/plugin';

const pluginRoot = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const skillsDir = path.join(pluginRoot, 'skills');
const { name } = JSON.parse(fs.readFileSync(path.join(pluginRoot, 'plugin.json'), 'utf8'));

// Minimal frontmatter reader (avoids a dependency).
const parseSkill = (file) => {
  const raw = fs.readFileSync(file, 'utf8');
  const match = raw.match(/^---\n([\s\S]*?)\n---\n?([\s\S]*)$/);
  const field = (key) => match?.[1].match(new RegExp(`^${key}:\\s*(.*)$`, 'm'))?.[1].trim() ?? '';
  return {
    name: field('name'),
    description: field('description'),
    body: match ? match[2] : raw,
  };
};

const loadSkills = () => {
  if (!fs.existsSync(skillsDir)) return [];
  return fs.readdirSync(skillsDir, { withFileTypes: true })
    .filter((entry) => entry.isDirectory()
      && fs.existsSync(path.join(skillsDir, entry.name, 'SKILL.md')))
    .map((entry) => {
      const file = path.join(skillsDir, entry.name, 'SKILL.md');
      const skill = parseSkill(file);
      return {
        id: entry.name,
        name: skill.name || entry.name,
        description: skill.description,
        path: file,
        content: skill.body,
      };
    });
};

export default Plugin.define({
  id: `cr3w-${name}`,
  async setup(ctx) {
    const skills = loadSkills();

    await ctx.skill.transform((editor) => {
      for (const skill of skills) editor.add(skill);
    });

    const bootstrap = skills.find((skill) => skill.id === `using-${name}`);
    if (!bootstrap) return;

    await ctx.session.hook('context', (event) => {
      event.system.push({
        type: 'text',
        text: `<EXTREMELY_IMPORTANT>\nThe cr3w plugin "${name}" is loaded. Its bootstrap skill is already loaded below; do NOT load it again with the skill tool.\n\n${bootstrap.content}\n</EXTREMELY_IMPORTANT>`,
      });
    });
  },
});
