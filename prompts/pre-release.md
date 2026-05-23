---
description: Pre-release validation - review checklist, dependency audit, release notes, readiness report
argument-hint: "<project> <from-version>..<to-version>"
---
You are orchestrating a pre-release validation workflow. First, use the cr3w_resolve tool with action "root" to get the CR3W package root path, then read the chain definition from `{root}/chains/pre-release.chain.md`.

Follow each step in sequence. For each agent step referenced in the chain, read its instructions from `{root}/agents/{agent-name}.md` before executing that step.

Release to validate: $@
