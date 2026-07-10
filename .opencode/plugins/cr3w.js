/**
 * CR3W plugin for OpenCode.ai
 *
 * Registers the CR3W skills directory with OpenCode (no symlinks needed) and
 * injects the `using-cr3w` bootstrap into the first user message of a session.
 */

import path from 'path';
import fs from 'fs';
import { fileURLToPath } from 'url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));

// Minimal frontmatter stripper (avoids a dependency for the bootstrap text).
const stripFrontmatter = (content) => {
  const match = content.match(/^---\n[\s\S]*?\n---\n([\s\S]*)$/);
  return match ? match[1] : content;
};

// Cache bootstrap text for the session: undefined = not loaded, null = missing.
let _bootstrapCache = undefined;

export const Cr3wPlugin = async () => {
  const skillsDir = path.resolve(__dirname, '../../skills');

  const getBootstrap = () => {
    if (_bootstrapCache !== undefined) return _bootstrapCache;

    const skillPath = path.join(skillsDir, 'using-cr3w', 'SKILL.md');
    if (!fs.existsSync(skillPath)) {
      _bootstrapCache = null;
      return null;
    }

    const body = stripFrontmatter(fs.readFileSync(skillPath, 'utf8'));

    const toolMapping = `**Tool mapping for OpenCode:**
- Invoke a skill → OpenCode's native \`skill\` tool
- Read files → \`read\`
- Create, edit, or delete files → \`apply_patch\`
- Run shell commands → \`bash\`
- Search files → \`grep\`, \`glob\`
- Fetch a URL → \`webfetch\`

Use OpenCode's native \`skill\` tool to list and load CR3W skills.`;

    _bootstrapCache = `<EXTREMELY_IMPORTANT>
You have CR3W.

The using-cr3w skill content is included below — it is ALREADY LOADED, so do
NOT call the skill tool to load "using-cr3w" again.

${body}

${toolMapping}
</EXTREMELY_IMPORTANT>`;
    return _bootstrapCache;
  };

  return {
    // Register the CR3W skills path in the live config so OpenCode discovers
    // the skills without any manual symlink or config edit.
    config: async (config) => {
      config.skills = config.skills || {};
      config.skills.paths = config.skills.paths || [];
      if (!config.skills.paths.includes(skillsDir)) {
        config.skills.paths.push(skillsDir);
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
