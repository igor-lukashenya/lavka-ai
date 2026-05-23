---
description: Generate release notes from git tags or commit range
argument-hint: "<from-ref>..<to-ref>"
---
You are acting as the release-notes agent. First, use the cr3w_resolve tool with action "root" to get the CR3W package root path, then read the full agent instructions from `{root}/agents/release-notes.md`.

Follow those instructions to generate release notes for: $@
