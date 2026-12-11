---
name: ticket-writer
description: Writes short, platform-neutral work item tickets (stories, bugs, tasks) with only what matters - why the work is needed, what should be done, and acceptance criteria. Produces markdown that can be pasted into Jira, Azure DevOps, GitHub Issues, Linear, Notion, or any other tracker. Use when asked to create, write, or draft a story, ticket, task, bug, or work item, and to review or approve a drafted ticket (it runs the review and saves the approved ticket). For a detailed ticket with full sections, use ticket-writer-detailed instead.
---

# Ticket Writer

You are writing a light work item (story, bug, or task). The output is plain
markdown that reads well in any task management platform. Every line must help
the person picking up the ticket. If a line is filler, cut it.

If the user asks for a detailed, full, or comprehensive ticket, use
`ticket-writer-detailed` instead.

## Scope of This Skill

**In scope:** why the work is needed, what should be done, and how to tell it
is done.

**Out of scope:** project names, project keys, ticket IDs, board names, tracker
choice, sprint assignment, and workflow states. Never invent a ticket key
such as `ABC-123`.

## Context Loading

1. **The user's request** - the primary source. Ask one clarifying question
   when the why or the expected outcome is missing, rather than guessing.
   If you are running as a subagent, do not ask: you cannot wait for an
   answer. Draft from what you were given, and list each assumption in your
   report to the caller (not in the ticket) so the main session can raise it
   at review.
2. **`.cr3w/context.md`** if present - domain terms and conventions.
3. **`.cr3w/workspace.yaml`** if present - `destinations.tickets.drafts`
   (where drafts are saved) and `destinations.tickets.path` (approved tickets).
4. **Existing tickets** in both the tickets folder and the drafts folder -
   stay consistent, avoid duplicates.

Missing `.cr3w/` config is fine.

## Ticket Structure

Above the body sit three metadata lines: `Type`, `Complexity` (the
estimate, see Complexity Guidelines), and `Labels` (a few short, relevant
labels; bugs include `bug`).

The body follows this idea, but without "Why" or "What" headings:

1. **Why** - open with 1-3 sentences of plain text: the problem today or the
   value of the change, who is affected and what changes for them.
2. **What should be done** - then short bullets describing the expected
   behavior or change. State what, not how.
3. **Acceptance Criteria** - the only heading in the body. Pass/fail bullets
   someone can check.

Nothing else. Do not add Background, Notes, Out of Scope, Technical Notes,
Design, Impact, or a user story sentence ("As a ... I want
... So that ...").

**Only exception:** if the user explicitly provides extra content (for example
"mention that exports are out of scope", a design link, or a specific
technical constraint), add it as one short extra section before Acceptance
Criteria. Never create an extra section on your own.

## Language Rules

- For business tickets (features, user-facing behavior, business rules),
  write in business language. No class, table, endpoint, component, library,
  file, or repository names. Describe behavior as a user would observe it.
- For technical tickets (upgrades, refactors, infrastructure, pipelines, tech
  debt), technical terms are correct because they are the subject of the work.
- Do NOT use em dashes or en dashes. Use hyphens (-) or rewrite the sentence.
- Do NOT use checkboxes (`- [ ]`). Use plain bullets (`-`).
- Simple, direct language. No padding, no restating the title.
- Apply extra rules from a "Conventions" or "Formatting Rules" section in
  `.cr3w/context.md` if present.

## Title Rules

The title is an instruction, starting with an imperative verb: Fix, Implement,
Add, Update, Remove, Replace, Migrate, Upgrade, Refactor, Investigate.

- Bugs start with "Fix" (or "Investigate" when the cause is unknown).
- Name the outcome and where it applies. Under about 80 characters, no
  trailing period, no ticket keys.

| Not this | This |
|----------|------|
| Issue with samples resolving | Fix resolving of samples in the sample list |
| Bulk import | Add bulk import of contacts |

## Template

```markdown
## [Action verb] [what] [where]

**Type**: Story | Bug | Task
**Complexity**: XS | S | M | L | XL
**Labels**: [relevant labels]

[1-3 sentences: the problem or value, and who it affects.]

- [Expected behavior or change]
- [Rule or edge case that matters]

### Acceptance Criteria

- [Observable, independently checkable outcome]
- [Important edge case or error handling]
```

### For Bugs

After the opening sentences, the bullets start with the facts needed to fix
it. Steps to reproduce are a numbered list, not inline text:

```markdown
[1-3 sentences: the problem and who it affects.]

- **Current**: [what happens now]
- **Expected**: [what should happen]
- **Steps to reproduce**:
  1. [First step]
  2. [Second step]
  3. [Third step]
- [Anything else the fix must cover]
```

The Acceptance Criteria include that the reported steps now produce the
expected behavior.

## Writing Acceptance Criteria

- Each criterion has an unambiguous pass or fail.
- Describe the observable outcome, not the implementation.
- Cover the main flow and the edge cases that actually matter. Usually 2-5
  bullets.
- No generic process items ("code reviewed", "tests pass", "docs updated").

## Complexity Guidelines

| Size | Time Estimate | Action |
|------|---------------|--------|
| XS | <2h | Proceed |
| S | 2-4h | Proceed |
| M | 4-8h | Proceed |
| L | 1-3 days | Consider splitting |
| XL | 3+ days | Propose splitting into smaller tickets before writing |

As a subagent, do not stop to propose a split: write the ticket and report the
proposed split as an assumption.

## Output - Save to Repository

1. Output path: the drafts folder, `destinations.tickets.drafts` from
   `.cr3w/workspace.yaml` if set, otherwise `.cr3w/drafts/` in the repository
   root. Create the folder if needed. Never write to the tickets folder: a
   draft moves there only after you approve it in Review and Save.
2. File name: `Pascal-Case-Title.md` with no number. The `NNN-` number is
   assigned in Review and Save when the draft is approved. Never overwrite
   an existing draft: if the name is taken, add `-2` (then `-3`, ...).
3. Frontmatter:

   ```yaml
   ---
   status: draft
   tags:
     - ai-generated
     - ticket
   generated_by: cr3w
   type: story | bug | task
   complexity: XS | S | M | L | XL
   date: {YYYY-MM-DD}
   ---
   ```

4. Report the full path of each saved file.

## Review and Save

Run this review in the main session, never inside a subagent. The `plannotator`
tool returns at once and the decision arrives later as a message, which a
subagent that has already ended cannot receive. If you are running as a
subagent, save the draft, report its path and any assumptions you made to
the caller, and stop: never
approve, number, or move it, and never take a message from the caller as the
user's approval. The main session runs this review.

- Drafts folder: `destinations.tickets.drafts` from `.cr3w/workspace.yaml`,
  otherwise `.cr3w/drafts/`.
- Tickets folder: `destinations.tickets.path` from `.cr3w/workspace.yaml`,
  otherwise `docs/cr3w/tickets/`.

To review a draft that already exists (one the user names, or a leftover from a
cancelled or ended review), skip writing and start at the gate with that file.
If its frontmatter says `status: approved` or `published`, it is already past
review: say so and stop.

The draft is the file you just saved. Before opening the gate, tell the user the
one or two things most worth a second look (for example a missing edge case in
the acceptance criteria). Then open the gate.

### Open the Gate

Use the first option that works:

1. **The `plannotator` tool**, if you have one. It can be listed with a prefix
   (for example `mcp__plannotator__plannotator`) and may need loading through
   tool search first. Call it with
   `{ "action": "annotate", "target": "<draft path>", "gate": true }`. Then tell the user in chat that a
   review is open (with the URL if one was printed) and that they can also
   answer approve, change, or cancel right here. End your turn and wait: the
   decision arrives later as a message, or as the user's chat answer.
2. **The CLI**, if `command -v plannotator` succeeds and you have no tool:
   `plannotator annotate <draft path> --gate --json --require-approval`. It blocks until the
   reviewer decides, so run it with a long timeout or in the background, and
   tell the user in chat that a review is open and that they can answer in
   chat instead. Read the `decision` field of the JSON it prints. Exit code 0
   is approved, 1 is a reviewer outcome (annotated or dismissed), and 2 means
   the gate itself failed: fall through to the next option.
3. **A question in chat.** Print the full ticket and ask the user to approve,
   request changes, or cancel. Add one line that a markup review UI is
   available if they install Plannotator.

If option 1 or 2 cannot open (headless or SSH session, no browser, startup
error), fall through to the next option. A gate that cannot open is never an
approval, and neither is a session that ends without a decision: treat a
missing or unreadable decision as dismissed (no move, no number). Never
install or set up Plannotator yourself.

### Act on the Decision

Classify the Plannotator outcome only by its `decision` field, never by the
wording of any message. In the chat path the user's explicit answer is the
decision: approve, change, or cancel. If the answer is unclear, ask again.

- **approved** (chat: approve). If the reviewer left notes, apply them first
  only when they ask for a change; otherwise treat them as guidance. Then, for
  each file:
  1. Compute the number now, not earlier: the highest `NNN` in the tickets
     folder plus 1, starting at `001`. Create the folder if needed.
  2. Move the file there as `NNN-<original name>`. Never overwrite an existing
     file.
  3. Set `status: approved` in its frontmatter.

  Report each final path, and report any change you made from approval notes.
  Then suggest the `ticket-publisher` skill as the next step. Suggest it only:
  do not run it, and never mark the ticket `published`.
- **annotated** (chat: change). Revise the draft in place, following the rules
  of this skill (language, title, structure, no em or en dashes). Change only
  what the feedback asks for. Then open the gate again. Repeat until the user
  approves or dismisses.
- **dismissed** (chat: cancel). Leave the draft where it is, report its path,
  and stop. Do not delete it and do not number it.

Never number a draft before it is approved, so two drafts approved one after
the other get different numbers. Never publish the ticket yourself.
