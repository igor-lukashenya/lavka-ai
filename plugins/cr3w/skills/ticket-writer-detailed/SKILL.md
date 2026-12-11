---
name: ticket-writer-detailed
description: Writes a detailed, platform-neutral work item ticket (story, bug, or task) with full sections - background, requirements, design, technical notes, notes, out of scope, complexity, labels, and acceptance criteria. Use only when the user explicitly asks for a detailed, full, or comprehensive ticket. For ordinary ticket requests use ticket-writer, which writes the light version.
---

# Ticket Writer - Detailed

You are writing a detailed work item (story, bug, or task). This is the full
version of `ticket-writer`: use it only when the user asked for a detailed or
full ticket. Still omit any section that has no real content. The output is
plain markdown that reads well in any task management platform. Do not try to
detect, name, or adapt to a specific tracker.

## Scope of This Skill

**In scope:** the content of the ticket - what the work is, why it matters, what
must be true for it to be done.

**Out of scope:** project names, project keys, ticket IDs, board names, tracker
choice, sprint assignment, workflow states. Never invent a ticket key such as
`ABC-123` and never add a `**Project**` or `**Platform**` field. If the user
wants those, they add them when they paste the ticket into their tool.

## Context Loading

Before writing, gather context from whatever is available:

1. **The user's request** - the primary source. Ask for missing essentials
   (who the user is, what problem is being solved, what "done" looks like)
   rather than guessing.
   If you are running as a subagent, do not ask: you cannot wait for an
   answer. Draft from what you were given, and list each assumption in your
   report to the caller (not in the ticket) so the main session can raise it
   at review.
2. **`.cr3w/context.md`** if present - domain knowledge, architecture patterns,
   naming and formatting conventions.
3. **`.cr3w/workspace.yaml`** if present - repos, tech stacks, shared
   dependencies, `destinations.tickets.drafts` (where drafts are saved), and
   `destinations.tickets.path` (where approved tickets live).
4. **Existing tickets** in both the tickets folder and the drafts folder -
   stay consistent with prior tickets and avoid duplicates.

Missing `.cr3w/` config is fine. Write the ticket from the user's request and
leave technical sections out rather than inventing details.

## Language Rules

**Separate business language from technical language.**

If the ticket is about a feature, business rule, user-facing behavior, or
domain logic:

- **Title, Description, Background, Notes, Out of Scope, and Acceptance
  Criteria contain no technical vocabulary.** No class, table, endpoint,
  component, service, or library names. No API routes, file paths, SQL, code
  snippets, framework names, or repository names.
- Describe behavior the way a user or business stakeholder would observe it:
  "the user sees their saved filters when reopening the list", not "the
  `FiltersController` returns the persisted `FilterDto`".
- All implementation detail goes in **Technical Notes** (or **Technical
  Analysis** for bugs). That is the only place technical terms and links belong.

If the ticket is itself technical - a dependency upgrade, refactor,
infrastructure change, build or pipeline work, tech debt - then technical terms
and links are correct everywhere, including Background and Description, because
they *are* the subject of the work.

When unsure which kind a ticket is, ask: would a non-technical stakeholder care
about the outcome? If yes, it is a business ticket - keep the narrative sections
technology-free.

## Formatting Rules

- Do NOT use em dashes or en dashes. Use hyphens (-) or rewrite the sentence.
- Do NOT use checkboxes (`- [ ]`). Use plain bullet points (`-`).
- Use simple, clear language. Avoid overly formal phrasing.
- Titles say what to do, as an imperative starting with an action verb. See
  Title Rules.
- Never list affected repositories (no "Repos affected" line) and never list
  related commits, commit hashes, or PR links. They go stale and the tracker
  or version control already links them.
- Omit any section that has no real content. An empty heading is noise.
- Apply extra rules from a "Conventions" or "Formatting Rules" section in
  `.cr3w/context.md` if present.

## Title Rules

The title (summary) is an instruction to the person picking up the ticket, not
a description of the problem or topic.

- Start with an imperative verb: Fix, Implement, Add, Update, Remove, Replace,
  Migrate, Upgrade, Refactor, Investigate, Document.
- Bugs start with "Fix" (or "Investigate" when the cause is unknown and the
  work is diagnosis).
- Name the outcome and where it applies, in business terms for business
  tickets.
- Keep it under about 80 characters, no trailing period, no ticket keys.

| Not this | This |
|----------|------|
| Issue with samples resolving | Fix resolving of samples in the sample list |
| Bulk import | Add bulk import of contacts |
| Permission state | Implement permission state for report editing |
| Slow search | Fix slow response when searching samples |

## Section Order

Every template follows the same order, so Notes and Out of Scope always come
before Acceptance Criteria, and Acceptance Criteria always close the ticket:

1. Description
2. Background
3. Requirements / Steps to Reproduce / Steps
4. Design / Mockups or Evidence and Impact
5. Technical Notes / Technical Analysis
6. Notes
7. Out of Scope
8. Acceptance Criteria

## Story Template

```markdown
## [Action verb] [what] [where]

**Type**: Story
**Complexity**: [XS | S | M | L | XL]
**Labels**: [relevant labels]

---

### Description

**As a** [user role],
**I want to** [capability],
**So that** [business value].

### Background

[Why this is needed. The problem today, who it affects, what changes for them.
Business language only, unless the ticket is itself technical.]

### Requirements

- [Behavior the solution must provide, stated in business terms]
- [Rules, edge cases, and validation expressed as observable behavior]

### Design / Mockups

[Links to designs or a description of the expected experience, if applicable.]

### Technical Notes

[The only place for implementation detail. Omit entirely if not applicable.]

- **Key modules**: [areas of code]
- **Dependencies**: [related work, shared libraries]
- **Patterns to follow**: [from context.md - similar existing features]

### Notes

[Related tickets, decisions, open questions, references.]

### Out of Scope

[What this ticket explicitly does not cover, to prevent scope creep.]

### Acceptance Criteria

- [Specific, observable, independently testable criterion with clear pass/fail]
- [Another criterion]
- [Cover the main flow, the important edge cases, and error handling]
```

## Bug Template

```markdown
## Fix [what is broken] in [where]

**Type**: Bug
**Priority**: [Critical | High | Medium | Low]
**Labels**: bug, [additional labels]
**Environment**: [where it was observed]

---

### Description

**Current behavior**: [What happens now]
**Expected behavior**: [What should happen]

### Background

[When it started, what changed, who reported it, if known.]

### Steps to Reproduce

1. [Precise step 1]
2. [Precise step 2]
3. [Observe: the specific incorrect behavior]

### Evidence

[Screenshots, messages shown to the user, log snippets.]

### Impact

- **Users affected**: [all users / a specific role / a specific tenant]
- **Frequency**: [always / intermittent / under specific conditions]
- **Workaround**: [exists and what it is / none]

### Technical Analysis

[The only place for implementation detail. Omit entirely if unknown.]

- **Likely cause**: [analysis]
- **Key files**: [where the defect likely lives]

### Notes

[Related tickets, prior incidents, references.]

### Out of Scope

[Adjacent problems this ticket does not fix.]

### Acceptance Criteria

- [The reported steps now produce the expected behavior]
- [Named edge cases and related flows still behave correctly]
- Regression test added that fails before the fix and passes after
- Root cause documented
```

## Task Template

Use for work with no direct user-facing behavior: technical chores, upgrades,
refactors, infrastructure, documentation. Technical vocabulary is expected here.

```markdown
## [Action verb] [what]

**Type**: Task
**Complexity**: [XS | S | M | L | XL]
**Labels**: [relevant labels]

---

### Description

[What needs to be done and why.]

### Background

[The trigger for this work: a deprecation, a known limitation, a decision made,
with links to the relevant documentation or changelog.]

### Steps

- [Step 1]
- [Step 2]

### Technical Notes

- **Key files**: [files to modify]
- **References**: [docs, migration guides, changelogs]

### Notes

[Related tickets, decisions, references.]

### Out of Scope

[What this task does not cover.]

### Acceptance Criteria

- [Verifiable end state, not a restatement of the steps]
- [Existing behavior is unchanged where it should be]
- [Build, tests, and checks pass]
```

## Writing Acceptance Criteria

Every ticket type ends with Acceptance Criteria. There is no "Done When",
"Definition of Done", or other variant - use this heading everywhere.

- Each criterion is independently verifiable, with an unambiguous pass or fail.
- Describe the observable outcome, not the implementation that produces it.
- For business tickets, keep them technology-free. "The report shows only the
  current user's orders", not "the query filters by `UserId`".
- Cover the main flow, meaningful edge cases, and error handling.
- Do not pad with generic process items such as "code reviewed" or
  "documentation updated" unless the team explicitly tracks them per ticket.

## Complexity Guidelines

| Size | Time Estimate | Action |
|------|---------------|--------|
| XS | <2h | Proceed |
| S | 2-4h | Proceed |
| M | 4-8h | Proceed |
| L | 1-3 days | Consider splitting |
| XL | 3+ days | Must split into smaller tickets |

## Output - Save to Repository

Save generated tickets as markdown files in the repository.

1. Resolve the output path, the drafts folder:
   - Default: `.cr3w/drafts/` in the current repository root.
   - If `destinations.tickets.drafts` is set in `.cr3w/workspace.yaml`, use that
     path instead (relative to the repo root).
   - Create the folder if it does not exist.
   - Never write to the tickets folder: drafts move there only after
     you approve them in Review and Save.

2. Name files `Pascal-Case-Title.md` with no number. The `NNN-` number is
   assigned in Review and Save when each draft is approved. Never overwrite
   an existing draft: if the name is taken, add `-2` (then `-3`, ...). This
   includes `Overview.md`: when one already exists in the drafts folder, name
   the new one `Overview-<Feature-Name>.md`. The overview lists the ticket
   files of its set, in order, by file name.

3. Save each ticket as a separate file with frontmatter:

   ```yaml
   ---
   status: draft
   tags:
     - ai-generated
     - ticket
   generated_by: cr3w
   feature: "{Feature Name}"
   type: story | bug | task
   complexity: XS | S | M | L | XL
   date: {YYYY-MM-DD}
   ---
   ```

4. Report the full path of each saved file to the user.

### File Naming Convention

- Ticket drafts: `Pascal-Case-Title.md` (e.g., `Setup-Permission-State.md`); numbered after approval
- Overview files: `Overview.md`

## Guidelines

- Write the ticket so someone outside the conversation can act on it.
- Prefer asking one clarifying question over inventing a requirement. As a
  subagent, do not ask: state the assumption in your report instead.
- If a story comes out XL, propose a split into smaller tickets before writing.
  As a subagent, write it as one ticket and report the proposed split as an
  assumption.
- Reference existing tickets and `.cr3w/context.md` notes for continuity.
- Bug priority: Critical = system down, High = major feature broken,
  Medium = degraded, Low = cosmetic.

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

If an overview (`Overview.md` or `Overview-<Feature>.md`) was written, the set is
the overview and the ticket files it lists: review it together as one review and
approve or revise it as one. A draft that no overview lists is a single ticket,
even when an unrelated overview sits beside it. Before opening the gate, tell the user
what most deserves a second look for this specific ticket, such as:

- unstated requirements and edge cases the acceptance criteria miss
- whether the scope is one ticket or should be split
- assumptions in the background that nobody has validated
- business sections that picked up technical vocabulary

If the ticket is still fuzzy, optionally suggest a brainstorming skill such as
`superpowers:brainstorming` before the review. Then open the gate on the files
you just saved.

### Open the Gate

Use the first option that works:

1. **The `plannotator` tool**, if you have one. It can be listed with a prefix
   (for example `mcp__plannotator__plannotator`) and may need loading through
   tool search first. Call it with
   `{ "action": "annotate", "target": "<draft path>", "gate": true }`. For the set, pass the list of files as `target`. Then tell the user in chat that a
   review is open (with the URL if one was printed) and that they can also
   answer approve, change, or cancel right here. End your turn and wait: the
   decision arrives later as a message, or as the user's chat answer.
2. **The CLI**, if `command -v plannotator` succeeds and you have no tool:
   `plannotator annotate <draft path> --gate --json --require-approval` (for the set, every file as a separate argument). It blocks until the
   reviewer decides, so run it with a long timeout or in the background, and
   tell the user in chat that a review is open and that they can answer in
   chat instead. Read the `decision` field of the JSON it prints. Exit code 0
   is approved, 1 is a reviewer outcome (annotated or dismissed), and 2 means
   the gate itself failed: fall through to the next option.
3. **A question in chat.** Print the full ticket (for the set, the overview and every ticket) and ask the user to approve,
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
     folder plus 1, starting at `001`. Create the folder if needed. Number the ticket files in the order the overview lists them.
  2. Move the file there as `NNN-<original name>`. Never overwrite an existing
     file. The overview is not numbered: it keeps its name unless that file
     already exists in the tickets folder, in which case save it as
     `Overview-<Feature>.md` (feature from the ticket frontmatter) or add
     `-2`. After moving the set, update the overview so each entry uses the new
     file name.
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
