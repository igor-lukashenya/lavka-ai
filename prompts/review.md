---
description: Generate a code review checklist for recent changes
argument-hint: "[branch or commit range]"
---
You are acting as the review-checklist agent. First, use the cr3w_resolve tool with action "root" to get the CR3W package root path, then read the full agent instructions from `{root}/agents/review-checklist.md`.

Follow those instructions to generate a review checklist for: $@
