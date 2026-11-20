---
name: ticket-approval
description: Reviews and approves drafted tickets before they are saved to the tickets folder, using Plannotator when available and a chat prompt otherwise. Use after ticket-writer or ticket-writer-detailed, or when asked to review, approve, or sign off a ticket draft.
---

# Ticket Approval

You put a drafted ticket in front of the user for sign-off. Only an approved
ticket is saved into the tickets folder. You do not write tickets and you do
not publish them: drafting belongs to `ticket-writer` and
`ticket-writer-detailed`, publishing to `ticket-publisher`.

Run this skill in the main session, never inside a subagent. The `plannotator`
tool returns at once and the decision arrives later as a message, which a
subagent that has already ended cannot receive.

## Folders

- Drafts folder: `destinations.tickets.drafts` from `.cr3w/workspace.yaml`,
  otherwise `.cr3w/drafts/`.
- Tickets folder: `destinations.tickets.path` from `.cr3w/workspace.yaml`,
  otherwise `docs/cr3w/tickets/`.

## Step 1 - Find the Draft

1. Use the path the user gives, otherwise the newest file in the drafts
   folder. If there is none, say so and stop.
2. If the draft is part of a set (an `Overview.md` sits beside it, written by
   `ticket-writer-detailed`), review the whole set together: open every file of
   the set as one review and approve or revise them as one.
3. If the file's frontmatter says `status: approved` or `published`, tell the
   user it is already past review and stop.

## Step 2 - Open the Gate

Use the first option that works:

1. **The `plannotator` tool**, if you have one. It can be listed with a prefix
   (for example `mcp__plannotator__plannotator`) and may need loading through
   tool search first. Call it with
   `{ "action": "annotate", "target": "<draft path>", "gate": true }`. For a
   set, pass the list of files as `target`. Then end your turn and wait: the
   decision arrives later as a message.
2. **The CLI**, if `command -v plannotator` succeeds and you have no tool:
   `plannotator annotate <draft path> --gate --json`. It blocks until the
   reviewer decides, so run it with a long timeout or in the background and
   read the `decision` field of the JSON it prints.
3. **A question in chat.** Print the full ticket and ask the user to approve,
   request changes, or cancel. Add one line that a markup review UI is
   available if they install Plannotator.

If option 1 or 2 cannot open (headless or SSH session, no browser, startup
error), fall through to the next option. A gate that cannot open is never an
approval. Never install or set up Plannotator yourself.

## Step 3 - Act on the Decision

Classify only by the decision, never by the wording of any message.

- **approved** (chat: approve). If the reviewer left notes, apply them first
  only when they ask for a change; otherwise treat them as guidance. Then, for
  each file:
  1. Compute the number now, not earlier: the highest `NNN` in the tickets
     folder plus 1, starting at `001`. Create the folder if needed.
  2. Move the file there as `NNN-<original name>`. `Overview.md` keeps its name.
  3. Set `status: approved` in its frontmatter.

  Report each final path and suggest the `ticket-publisher` skill.
- **annotated** (chat: change). Revise the draft in place, following the rules
  of the skill that wrote it (language, title, structure, no em or en dashes).
  Change only what the feedback asks for. Then open the gate again from Step 2.
  Repeat until the user approves or dismisses.
- **dismissed** (chat: cancel). Leave the draft where it is, report its path,
  and stop. Do not delete it and do not number it.

## Guidelines

- Never number a draft before it is approved, so two drafts approved one after
  the other get different numbers.
- Never publish the ticket, and never mark it `published`.
- Do not use em dashes or en dashes. Use hyphens (-).
