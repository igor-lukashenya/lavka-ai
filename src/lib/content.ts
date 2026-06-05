import { readFileSync, readdirSync, existsSync } from "node:fs";
import { join, basename, extname } from "node:path";

export interface ContentItem {
  name: string;
  description: string;
  filePath: string;
}

export interface ContentWithBody extends ContentItem {
  body: string;
}

export function parseFrontmatter(raw: string): { meta: Record<string, string>; body: string } {
  const match = raw.match(/^---\n([\s\S]*?)\n---\n?([\s\S]*)$/);
  if (!match) {
    return { meta: {}, body: raw };
  }
  const meta: Record<string, string> = {};
  for (const line of match[1].split("\n")) {
    const colonIdx = line.indexOf(":");
    if (colonIdx > 0) {
      const key = line.slice(0, colonIdx).trim();
      const value = line.slice(colonIdx + 1).trim().replace(/^["']|["']$/g, "");
      meta[key] = value;
    }
  }
  return { meta, body: match[2] };
}

export function listSkills(skillsDir: string): ContentItem[] {
  if (!existsSync(skillsDir)) return [];
  const items: ContentItem[] = [];
  for (const entry of readdirSync(skillsDir, { withFileTypes: true })) {
    if (!entry.isDirectory()) continue;
    const skillFile = join(skillsDir, entry.name, "SKILL.md");
    if (!existsSync(skillFile)) continue;
    const raw = readFileSync(skillFile, "utf-8");
    const { meta } = parseFrontmatter(raw);
    items.push({
      name: meta.name || entry.name,
      description: meta.description || "",
      filePath: skillFile,
    });
  }
  return items;
}

export function listAgents(agentsDir: string): ContentItem[] {
  if (!existsSync(agentsDir)) return [];
  const items: ContentItem[] = [];
  for (const entry of readdirSync(agentsDir)) {
    if (!entry.endsWith(".md")) continue;
    const filePath = join(agentsDir, entry);
    const raw = readFileSync(filePath, "utf-8");
    const { meta } = parseFrontmatter(raw);
    const name = basename(entry, ".md").replace(/^cr3w-/, "");
    items.push({
      name,
      description: meta.description || "",
      filePath,
    });
  }
  return items;
}

export function listChains(chainsDir: string): ContentItem[] {
  if (!existsSync(chainsDir)) return [];
  const items: ContentItem[] = [];
  for (const entry of readdirSync(chainsDir)) {
    if (!entry.endsWith(".chain.md")) continue;
    const filePath = join(chainsDir, entry);
    const raw = readFileSync(filePath, "utf-8");
    const { meta } = parseFrontmatter(raw);
    const name = basename(entry, ".chain.md");
    items.push({
      name,
      description: meta.description || "",
      filePath,
    });
  }
  return items;
}

export function readContent(filePath: string): ContentWithBody | null {
  if (!existsSync(filePath)) return null;
  const raw = readFileSync(filePath, "utf-8");
  const { meta, body } = parseFrontmatter(raw);
  return {
    name: meta.name || basename(filePath, extname(filePath)),
    description: meta.description || "",
    filePath,
    body: raw,
  };
}

export function readSkillContent(skillsDir: string, name: string): string | null {
  const skillFile = join(skillsDir, name, "SKILL.md");
  if (!existsSync(skillFile)) return null;
  return readFileSync(skillFile, "utf-8");
}
