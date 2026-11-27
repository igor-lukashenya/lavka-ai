# Inline Ticket Review - Design

Status: approved (conversation, 2026-11-28). Size: small change.

## Intent and why

Writing, approving, and publishing a ticket takes three separate skill
invocations. `ticket-approval` is an extra step the user must trigger by hand
and adds nothing the writer could not do itself. The writer should own the
review: draft, review, save, then offer the publisher.

## Goals

- `ticket-writer` and `ticket-writer-detailed` run the review gate themselves:
  Plannotator tool, then Plannotator CLI, then a chat prompt.
- On approval the writer numbers the file, moves it from the drafts folder to
  the tickets folder, sets `status: approved`, and suggests `ticket-publisher`.
- "Change" revises the draft and reopens the gate; "cancel" leaves the draft.
- `ticket-approval` is removed.

## Non-goals

- No change to gate behavior, numbering rules, set/overview handling, or the
  publisher's own confirmation step.
- No new skills or agents.

## Anti-goals

- A gate that cannot open, or a session that ends with no decision, must never
  count as approval.
- Do not duplicate review logic in a way that drifts between the two writers
  (see calls below).

## Constraints

- The gate must run in the main session: Plannotator returns at once and the
  decision arrives later as a message, which a subagent cannot receive.
- Generated files are never hand-edited; use `make agents` / `make manifests`.
  Versions change only through `make bump`.
- Plain hyphens only, no em or en dashes. `make check` must pass.

## Approaches

1. **Drop the two writer agents (chosen).** Writers run only as skills in the
   user's session. Simplest; loses cheap-tier delegation for drafting.
2. Keep agents as draft-only, main session runs the gate. Keeps cheap drafting
   but reintroduces the hand-off.
3. Keep agents and detect subagent mode in the skill. Most fragile.

## Design

- Move the Folders, Find the Draft (set handling), Open the Gate, and Act on
  the Decision logic from `ticket-approval` into both writers, as a "Review and
  Save" section placed after "Output". The writer already holds the draft path,
  so the "find the draft" step reduces to the file(s) it just wrote.
- Both writers end by suggesting `ticket-publisher` after approval, replacing
  the "next step is ticket-approval" text.
- Remove `plugins/cr3w/skills/ticket-approval/`.
- Remove the `cr3w-ticket-writer` and `cr3w-ticket-writer-detailed` entries
  from `plugins/cr3w/agents.json`; run `make agents` to drop the generated
  agent files.
- `ticket-publisher`: replace "run `ticket-approval` first" with "run
  `ticket-writer` (or `ticket-writer-detailed`) to review it first"; keep the
  handling of legacy `status: draft` files in the tickets folder.
- Update `using-cr3w` skill table and flow text, `plugins/cr3w/README.md`, and
  any root README mention.

## Calls made by me (not discussed)

- Draft file stays in the drafts folder during review (Plannotator needs a
  file). Numbering still happens only at approval.
- The detailed writer's gate text is copied rather than shared via a
  cross-skill file, because skills must stay self-contained across all six
  clients. Builder keeps the two copies identical.
- Release: a `make bump PLUGIN=cr3w LEVEL=minor` is a follow-up the user
  decides on, not part of this change.

## Left to the builder

Exact wording of the merged section, and grep for any remaining
`ticket-approval` references.
