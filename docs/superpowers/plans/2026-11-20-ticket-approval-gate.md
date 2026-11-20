# Ticket Approval Gate Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Drafted tickets are approved by a human (Plannotator when available) before they are saved into the tickets folder.

**Architecture:** Writer skills save drafts to a scratch folder. A new main-session skill, `ticket-approval`, opens a review gate (plannotator tool, then CLI, then chat), then moves approved drafts into the tickets folder with their number. No agent is added, so no generated file changes.

**Tech Stack:** Markdown skills (Agent Skills standard), `make check` for validation.

**Spec:** `docs/superpowers/specs/2026-11-20-ticket-approval-gate-design.md`

## Global Constraints

- Never use em dashes or en dashes. Plain ASCII hyphens only.
- Never hand-edit generated files (`agents/`, dot-directory manifests). No agent is added or changed.
- Never hand-edit a version. No version bump in this plan.
- Skill frontmatter: `name` equals folder name, `description` says what and when.
- Drafts folder default `.cr3w/drafts/`, override `destinations.tickets.drafts` in `.cr3w/workspace.yaml`.
- Statuses: `draft` -> `approved` -> `published`.
- Gate decisions are classified by `decision` only: `approved`, `annotated`, `dismissed`.
- Plannotator is never installed or set up by the skill, and a gate that cannot open is never an approval.

## Review Focus

- A draft dismissed or abandoned mid-review stays in drafts and is not numbered.
- Two drafts approved in a row get distinct `NNN` numbers (number computed at move time).
- A detailed-ticket set with `Overview.md` is approved and moved together.
- Approval notes that request a change are applied before the move, not ignored.
- Plannotator present but headless or failing to start falls through to the chat question.

## Verification note

These are prose skills, so there are no unit tests. Each task is verified by
`make check` (validator, drift, markdown lint) plus a stated read-through. The
final task is a manual walkthrough of every path.

---

### Task 1: Writers save to drafts

**Files:**

- Modify: `plugins/cr3w/skills/ticket-writer/SKILL.md` (sections "Output - Save to Repository", "After Writing")
- Modify: `plugins/cr3w/skills/ticket-writer-detailed/SKILL.md` (sections "Output - Save to Repository" at ~line 300, "File Naming Convention", "After Writing - Review, Then Publish" at ~line 348)

**Interfaces:**

- Produces: draft files at `<drafts>/Pascal-Case-Title.md` (no `NNN-` prefix), frontmatter `status: draft`; detailed sets also `<drafts>/Overview.md`. Closing message reports each draft path and names `ticket-approval` as the next step. Consumed by Task 2.

- [ ] **Step 1: Light writer output section.** Replace output steps 1-2 with: output path is the drafts folder (`destinations.tickets.drafts` from `.cr3w/workspace.yaml`, else `.cr3w/drafts/`), create if needed; file name is `Pascal-Case-Title.md` with no number (the number is assigned at approval). Keep the frontmatter block unchanged (`status: draft`). Add one line: never write to the tickets folder.
- [ ] **Step 2: Light writer "After Writing".** Replace the two suggestions with: report the draft path(s) and say the next step is `ticket-approval`, which opens the review gate and saves the ticket on approval; publishing with `ticket-publisher` comes after. Keep "Do not publish the ticket yourself."
- [ ] **Step 3: Detailed writer, same two changes** in its Output section (steps 1-2, File Naming Convention bullets now `Pascal-Case-Title.md` and `Overview.md`, all in the drafts folder) and its "After Writing" section. Keep its review-focus bullets list (unstated requirements, split, assumptions, technical vocabulary) as what the reviewer should look at, phrased as guidance for the gate, and drop the "Publish when the review is done" item in favour of the `ticket-approval` pointer.
- [ ] **Step 4: Verify.** Run `make check`. Expected: exits 0. Run `grep -rn "NNN-" plugins/cr3w/skills/ticket-writer plugins/cr3w/skills/ticket-writer-detailed`. Expected: no matches.
- [ ] **Step 5: Commit.**

```bash
git add plugins/cr3w/skills/ticket-writer plugins/cr3w/skills/ticket-writer-detailed
git commit -m "feat(cr3w): ticket writers save drafts to scratch folder"
```

### Task 2: ticket-approval skill

**Files:**

- Create: `plugins/cr3w/skills/ticket-approval/SKILL.md`

**Interfaces:**

- Consumes: drafts from Task 1 (`<drafts>/*.md`, `status: draft`).
- Produces: approved files at `<tickets>/NNN-Pascal-Case-Title.md` with `status: approved` (tickets folder: `destinations.tickets.path`, else `docs/cr3w/tickets/`). Consumed by Task 3.

- [ ] **Step 1: Write the skill.** Frontmatter: `name: ticket-approval`; description: "Reviews and approves drafted tickets before they are saved to the tickets folder, using Plannotator when available and a chat prompt otherwise. Use after ticket-writer or ticket-writer-detailed, or when asked to review, approve, or sign off a ticket draft." The body has these sections, each short:
  1. **Scope:** runs in the main session only, never as a subagent (the plannotator tool answers later as a message). Does not write or restyle ticket content beyond applying reviewer feedback under the writer skill's rules.
  2. **Find the draft(s):** path given by the user, else newest file in the drafts folder; a draft with `Overview.md` is one set reviewed together (open the set as one multi-file annotate target).
  3. **Open the gate, first available:** (a) `plannotator` tool, which may be prefixed (for example `mcp__plannotator__plannotator`) and may need loading via tool search: call `{ "action": "annotate", "target": "<draft>", "gate": true }`, end the turn, act when the decision message arrives; (b) CLI, if `command -v plannotator` succeeds: `plannotator annotate <draft> --gate --json` with a long timeout or in the background, read `decision` from the JSON; (c) chat: print the full ticket and ask approve / change / cancel. If (a) or (b) cannot start (headless, SSH, startup error), fall through to (c). On fallback to (c) add one line that a markup UI exists if Plannotator is installed. Never install it.
  4. **On the decision** (by `decision` only): `approved` (feedback, if any, is guidance: apply it first only if it asks for a change), assign `NNN` at move time (highest number in the tickets folder plus 1, start `001`), move the file (`git mv` not needed, plain move), set `status: approved`, report final path, suggest `ticket-publisher`; `annotated` revise the draft in place per the writer skill rules and reopen the gate, repeat; `dismissed` leave the draft, report its path, stop.
  5. **Guidelines:** no em or en dashes; never publish; never number a draft before approval.
- [ ] **Step 2: Verify.** Run `make check`. Expected: exits 0. Read the skill once against the spec's Design items 2 and 3 and confirm every fallback and decision is covered.
- [ ] **Step 3: Commit.**

```bash
git add plugins/cr3w/skills/ticket-approval
git commit -m "feat(cr3w): add ticket-approval skill with plannotator gate"
```

### Task 3: Publisher, bootstrap and README

**Files:**

- Modify: `plugins/cr3w/skills/ticket-publisher/SKILL.md` (Step 1, item 3)
- Modify: `plugins/cr3w/skills/using-cr3w/SKILL.md` (skills table, "Ticket Writing Notes")
- Modify: `plugins/cr3w/README.md` (skills table)

**Interfaces:**

- Consumes: `status: approved` frontmatter from Task 2.

- [ ] **Step 1: Publisher Step 1.** Item 3 becomes: if `status: approved`, the review is already done, skip the question (Step 6 still confirms before creating); if `status: draft` or the file sits in the drafts folder, tell the user to run `ticket-approval` first. Keep the "already published" check.
- [ ] **Step 2: using-cr3w.** Add a table row for `ticket-approval` (Reviewing and approving a drafted ticket before it is saved, Plannotator when available) between `ticket-writer-detailed` and `ticket-publisher`. In "Ticket Writing Notes" replace the "After drafting, suggest the user review..." sentences with: writers save drafts to scratch, `ticket-approval` reviews and saves the approved ticket, then `ticket-publisher` creates it in the tracker.
- [ ] **Step 3: README.** Add the matching `ticket-approval` row in the same position.
- [ ] **Step 4: Verify.** Run `make check`. Expected: exits 0. Run `grep -rn "ticket-approval" plugins/cr3w --include=*.md -l`. Expected: lists the two writer skills, the new skill, the publisher, `using-cr3w` and the README.
- [ ] **Step 5: Commit.**

```bash
git add plugins/cr3w
git commit -m "feat(cr3w): wire ticket-approval into publisher, bootstrap and README"
```

### Task 4: Manual walkthrough (user-run, few days)

**Files:** none.

- [ ] **Step 1:** In a test project, draft a ticket. Expected: file appears in `.cr3w/drafts/` without a number, nothing in `docs/cr3w/tickets/`.
- [ ] **Step 2:** Run `ticket-approval` with Plannotator available. Annotate once, then approve. Expected: revised draft returns to the gate, approval moves it to `docs/cr3w/tickets/001-...md` with `status: approved`.
- [ ] **Step 3:** Repeat with Plannotator unavailable. Expected: full ticket printed in chat, approve/change/cancel works the same.
- [ ] **Step 4:** Dismiss a draft. Expected: it stays in drafts, unnumbered.
- [ ] **Step 5:** Note whether the main session invokes `ticket-approval` unprompted after a writer agent returns. If not, strengthen the writer's closing line, then release with `make bump PLUGIN=cr3w LEVEL=minor`.

## Self-review

- Spec coverage: design items 1 (Task 1), 2-3 (Task 2), 4-5 docs (Task 3), version bump deferred (Task 4 step 5), risks (Task 4).
- Names consistent: `ticket-approval`, `.cr3w/drafts/`, `destinations.tickets.drafts`, status `approved`.
- Review Focus lines map to Task 2 step 1 (numbering at move time, set handling, notes, fallback) and Task 4 step 4.
