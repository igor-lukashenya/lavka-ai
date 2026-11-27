# Inline Ticket Review Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** `ticket-writer` and `ticket-writer-detailed` run the review gate themselves, save the approved ticket, and suggest `ticket-publisher`; `ticket-approval` and the two writer agents are removed.

**Architecture:** The gate logic in `plugins/cr3w/skills/ticket-approval/SKILL.md` (Steps 2 and 3) moves into a new "Review and Save" section in each writer. Generated agent files are regenerated, never edited. This is a docs-only repo, so verification is `grep` plus `make check`.

**Tech Stack:** Markdown skills, `make` (validate, manifest/agent generators, markdownlint).

**Spec:** `docs/superpowers/specs/2026-11-28-inline-ticket-review-design.md`

## Global Constraints

- Plain ASCII hyphens only: no em dashes or en dashes anywhere.
- Never hand-edit generated files (`plugins/cr3w/agents/*`, any `plugin.json` under a dot-directory, `package.json`, `opencode/`, marketplace catalogs). Use `make agents` / `make manifests`.
- Never hand-edit a version; no `make bump` in this change.
- The gate runs in the main session only; a missing or unreadable decision is never an approval.
- Numbering happens only at approval: highest `NNN` in the tickets folder plus 1, starting at `001`.
- `make check` must pass at the end of every task.

## Review Focus

- Detailed set (overview plus tickets) approved together: overview keeps its name, entries are rewritten to the new numbered file names.
- Gate cannot open (headless, SSH): falls through to the chat prompt, never to approval.
- Two drafts approved back to back get different numbers (number computed at move time).
- A name collision in the tickets folder never overwrites an existing file.
- Any leftover reference to `ticket-approval` or the removed agents breaks the user's next step.

---

### Task 1: Move the review into `ticket-writer`

**Files:**

- Modify: `plugins/cr3w/skills/ticket-writer/SKILL.md` (Output section lines ~146-170, "After Writing" lines ~172-end)
- Read first: `plugins/cr3w/skills/ticket-approval/SKILL.md` (still present in this task)

**Interfaces:**

- Produces: a `## Review and Save` section (heading text exact) that Task 2 mirrors, containing sub-headings `### Open the Gate` and `### Act on the Decision`.

- [ ] **Step 1: Confirm the failing check**

Run: `grep -c "Review and Save" plugins/cr3w/skills/ticket-writer/SKILL.md`
Expected: `0`

- [ ] **Step 2: Rewrite the Output references**

In the "Output - Save to Repository" list, change "a draft moves there only after `ticket-approval`" to "a draft moves there only after you approve it in Review and Save", and "assigned by `ticket-approval` when the draft is approved" to "assigned in Review and Save when the draft is approved".

- [ ] **Step 3: Replace the "After Writing" section with `## Review and Save`**

Carry over from `ticket-approval` Steps 2 and 3 (Open the Gate: plannotator tool, then CLI, then chat question; Act on the Decision: approved, annotated, dismissed), word for word except these adaptations:

- Add the opening rule: run in the main session, never in a subagent (keep the reason sentence).
- Drop "Find the Draft": the draft is the file you just saved.
- Before opening the gate, tell the user in one or two lines what most deserves a second look (for example a missing edge case in the acceptance criteria).
- "Folders" is two bullets inside the section: drafts folder and tickets folder, same defaults as today.
- The approved branch ends with: report the final path, then suggest `ticket-publisher` as the next step (suggest only, do not run it, do not set `published`).
- Keep: never number before approval, never publish, hyphens only.

- [ ] **Step 4: Verify**

Run: `grep -c "Review and Save" plugins/cr3w/skills/ticket-writer/SKILL.md; grep -n "ticket-approval" plugins/cr3w/skills/ticket-writer/SKILL.md; make lint`
Expected: first count at least `1`; no `ticket-approval` lines; lint passes.

- [ ] **Step 5: Commit**

```bash
git add plugins/cr3w/skills/ticket-writer/SKILL.md
git commit -m "feat(ticket-writer): run the review gate inline"
```

### Task 2: Move the review into `ticket-writer-detailed`

**Files:**

- Modify: `plugins/cr3w/skills/ticket-writer-detailed/SKILL.md` (Output lines ~300-335, "After Writing - Review, Then Publish" lines ~351-end)

**Interfaces:**

- Consumes: the `## Review and Save` section from Task 1 (copy its text).

- [ ] **Step 1: Confirm the failing check**

Run: `grep -c "Review and Save" plugins/cr3w/skills/ticket-writer-detailed/SKILL.md`
Expected: `0`

- [ ] **Step 2: Rewrite the Output references**

Replace the three `ticket-approval` mentions (lines ~311, ~314, ~340 area) with Review and Save, as in Task 1 Step 2.

- [ ] **Step 3: Replace "After Writing - Review, Then Publish" with `## Review and Save`**

Use the Task 1 section with these additions for sets:

- The set is the overview plus the ticket files it lists; one review, one decision for all.
- On approval, number ticket files in the order the overview lists them; the overview is not numbered and keeps its name unless taken (then `Overview-<Feature>.md` from frontmatter `feature`, or `-2`); afterwards rewrite each overview entry to the new file name.
- Keep the existing "second look" bullets (unstated requirements, split, unvalidated assumptions, technical vocabulary in business sections) and the optional `superpowers:brainstorming` hint, both placed before opening the gate.

- [ ] **Step 4: Verify**

Run: `grep -c "Review and Save" plugins/cr3w/skills/ticket-writer-detailed/SKILL.md; grep -n "ticket-approval" plugins/cr3w/skills/ticket-writer-detailed/SKILL.md; make lint`
Expected: count at least `1`; no `ticket-approval` lines; lint passes.

- [ ] **Step 5: Commit**

```bash
git add plugins/cr3w/skills/ticket-writer-detailed/SKILL.md
git commit -m "feat(ticket-writer-detailed): run the review gate inline"
```

### Task 3: Remove `ticket-approval` and the writer agents, fix references

**Files:**

- Delete: `plugins/cr3w/skills/ticket-approval/`
- Modify: `plugins/cr3w/agents.json` (remove the `cr3w-ticket-writer` and `cr3w-ticket-writer-detailed` entries)
- Modify: `plugins/cr3w/skills/ticket-publisher/SKILL.md:22-29` (review-state bullets)
- Modify: `plugins/cr3w/skills/using-cr3w/SKILL.md:29,40-47` (table row, Ticket Writing Notes)
- Modify: `plugins/cr3w/README.md:20`
- Regenerate: `plugins/cr3w/agents/` via `make agents`

- [ ] **Step 1: Confirm the failing check**

Run: `grep -rn "ticket-approval" --exclude-dir=.git --exclude-dir=plans --exclude-dir=specs . | wc -l`
Expected: non-zero.

- [ ] **Step 2: Delete the skill and the two agent entries**

`git rm -r plugins/cr3w/skills/ticket-approval`; edit `agents.json` so only `cr3w-weekly-status` and `cr3w-ticket-publisher` remain (keep valid JSON).

- [ ] **Step 3: Update references**

- `ticket-publisher`: `status: approved` bullet says the review was done by the writer; drafts-folder bullet says run `ticket-writer` (or `ticket-writer-detailed`) to review it first; keep the legacy `status: draft` bullet unchanged.
- `using-cr3w`: delete the `ticket-approval` table row; in Ticket Writing Notes say writers save a draft, run the review gate themselves (Plannotator when available, chat prompt otherwise), save the approved ticket to the tickets folder and suggest `ticket-publisher`.
- `plugins/cr3w/README.md`: delete the `ticket-approval` row; adjust the writer rows if they mention the next step.

- [ ] **Step 4: Regenerate and verify**

Run: `make agents && make manifests && make check`
Expected: all pass; `ls plugins/cr3w/agents` lists only the weekly-status and ticket-publisher files per client; `grep -rn "ticket-approval\|cr3w-ticket-writer" --exclude-dir=.git --exclude-dir=plans --exclude-dir=specs .` prints nothing.

- [ ] **Step 5: Commit**

```bash
git add -A plugins/cr3w
git commit -m "refactor(cr3w): remove ticket-approval and writer agents"
```
