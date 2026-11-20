---
name: ticket-writer
description: Writes short, platform-neutral work item tickets (stories, bugs, tasks) with only what matters - why the work is needed, what should be done, and acceptance criteria. Produces markdown that can be pasted into Jira, Azure DevOps, GitHub Issues, Linear, Notion, or any other tracker. Use when asked to create, write, or draft a story, ticket, task, bug, or work item. For a detailed ticket with full sections, use ticket-writer-detailed instead.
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

## Output - Save to Repository

1. Output path: the drafts folder, `destinations.tickets.drafts` from
   `.cr3w/workspace.yaml` if set, otherwise `.cr3w/drafts/` in the repository
   root. Create the folder if needed. Never write to the tickets folder: a
   draft moves there only after `ticket-approval`.
2. File name: `Pascal-Case-Title.md` with no number. The `NNN-` number is
   assigned by `ticket-approval` when the draft is approved. Never overwrite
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

## After Writing

Do not publish the ticket yourself, and do not approve it yourself. Report the
full draft path and say the next step is the `ticket-approval` skill, which
opens the review gate and saves the ticket into the tickets folder once the
user approves it. Publishing with `ticket-publisher` comes after approval.
Point out the one or two things most worth a second look in review (for
example a missing edge case in the acceptance criteria).
