/**
 * Lavka marketplace plugin for OpenCode.ai
 *
 * OpenCode installs this repo as a single git-backed package, so unlike the
 * marketplace clients it cannot install one plugin out of the monorepo. This
 * loader fills that gap: it registers the skills directory of each *selected*
 * plugin and injects their `using-*` bootstraps into the first user message.
 *
 * Selection comes from the CR3W_PLUGINS environment variable:
 *
 *   (unset)                        -> cr3w only, the general-purpose toolkit
 *   CR3W_PLUGINS=cr3w,obsidian     -> those two
 *   CR3W_PLUGINS=*                 -> every plugin in the repo
 *
 * Project-specific plugins therefore stay out of unrelated sessions unless you
 * opt in, usually per project rather than globally.
 */

import path from 'path';
import fs from 'fs';
import { fileURLToPath } from 'url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const pluginsDir = path.resolve(__dirname, '../../plugins');

const DEFAULT_PLUGINS = ['cr3w'];

// Minimal frontmatter stripper (avoids a dependency for the bootstrap text).
const stripFrontmatter = (content) => {
  const match = content.match(/^---\n[\s\S]*?\n---\n([\s\S]*)$/);
  return match ? match[1] : content;
};

const allPlugins = () => {
  if (!fs.existsSync(pluginsDir)) return [];
  return fs
    .readdirSync(pluginsDir, { withFileTypes: true })
    .filter((entry) => entry.isDirectory()
      && fs.existsSync(path.join(pluginsDir, entry.name, 'plugin.json')))
    .map((entry) => entry.name)
    .sort();
};

/** Resolves CR3W_PLUGINS to the plugin directories that actually exist. */
const selectedPlugins = () => {
  const available = allPlugins();
  const raw = (process.env.CR3W_PLUGINS || '').trim();

  if (raw === '*') return available;

  const requested = raw
    ? raw.split(',').map((name) => name.trim()).filter(Boolean)
    : DEFAULT_PLUGINS;

  return requested.filter((name) => {
    if (available.includes(name)) return true;
    console.warn(`cr3w: CR3W_PLUGINS names "${name}", which is not a plugin in this repo`);
    return false;
  });
};

export const Cr3wPlugin = async () => {
  const plugins = selectedPlugins();

  // Cached per instance, not per module: the text depends on the selection,
  // which CR3W_PLUGINS can change between sessions in the same process.
  // undefined = not built yet, null = no bootstrap skill among the selection.
  let bootstrapCache;
  const skillDirs = plugins
    .map((name) => path.join(pluginsDir, name, 'skills'))
    .filter((dir) => fs.existsSync(dir));

  const getBootstrap = () => {
    if (bootstrapCache !== undefined) return bootstrapCache;

    const sections = plugins
      .map((name) => path.join(pluginsDir, name, 'skills', `using-${name}`, 'SKILL.md'))
      .filter((skillPath) => fs.existsSync(skillPath))
      .map((skillPath) => stripFrontmatter(fs.readFileSync(skillPath, 'utf8')));

    if (!sections.length) {
      bootstrapCache = null;
      return null;
    }

    const toolMapping = `**Tool mapping for OpenCode:**
- Invoke a skill -> OpenCode's native \`skill\` tool
- Read files -> \`read\`
- Create, edit, or delete files -> \`apply_patch\`
- Run shell commands -> \`bash\`
- Search files -> \`grep\`, \`glob\`
- Fetch a URL -> \`webfetch\`

Use OpenCode's native \`skill\` tool to list and load these skills.`;

    bootstrapCache = `<EXTREMELY_IMPORTANT>
You have the following cr3w plugins loaded: ${plugins.join(', ')}.

Their bootstrap skills are included below - they are ALREADY LOADED, so do NOT
call the skill tool to load any \`using-*\` skill again.

${sections.join('\n\n---\n\n')}

${toolMapping}
</EXTREMELY_IMPORTANT>`;
    return bootstrapCache;
  };

  return {
    // Register each selected plugin's skills path in the live config so
    // OpenCode discovers the skills without any manual symlink or config edit.
    config: async (config) => {
      config.skills = config.skills || {};
      config.skills.paths = config.skills.paths || [];
      for (const dir of skillDirs) {
        if (!config.skills.paths.includes(dir)) config.skills.paths.push(dir);
      }
    },

    // Inject the bootstrap into the first user message of the session.
    'experimental.chat.messages.transform': async (_input, output) => {
      const bootstrap = getBootstrap();
      if (!bootstrap || !output.messages.length) return;

      const firstUser = output.messages.find((m) => m.info.role === 'user');
      if (!firstUser || !firstUser.parts.length) return;

      // Avoid double injection if this array was already transformed.
      if (firstUser.parts.some((p) => p.type === 'text' && p.text.includes('EXTREMELY_IMPORTANT'))) {
        return;
      }

      const ref = firstUser.parts[0];
      firstUser.parts.unshift({ ...ref, type: 'text', text: bootstrap });
    },
  };
};
