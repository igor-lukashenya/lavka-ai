# Ticket Approval Gate (short design)

Status: approved. Size: small change (one new skill plus edits).

## Intent

A drafted ticket should be approved by a human before it is saved into the
tickets folder. Today the writer saves straight to `docs/cr3w/tickets/` and
only suggests a manual review. The review should happen in Plannotator when it
is available (Claude Code, Copilot CLI, Pi.dev, others), with a plain fallback
when it is not.

## Goals

- Nothing lands in `docs/cr3w/tickets/` until the reviewer approves.
- Reviewer can annotate the draft and get a revised draft back (loop).
- Works the same in every client; logic lives in skills, not agents.
- Plannotator is optional: the flow still works without it.

## Non-goals and anti-goals

- No hard dependency on Plannotator. No Plannotator-specific manifest fields.
- No new agent for approval, no model IDs anywhere.
- Do not change how tickets are written (structure, language, titles).
- Do not make a subagent wait on an asynchronous decision.

## Approaches (picked: B)

- A. Gate inside `ticket-writer`: smallest, but cheap subagents cannot wait
  for the `plannotator` tool's later reply.
- B. Split drafting from approval (chosen): writers draft only, a new
  `ticket-approval` skill runs in the main session.
- C. Blocking CLI inside the agent: works in subagents but ignores the tool,
  risks client timeouts, no clean revision loop.

## Design

1. **Writers** (`ticket-writer`, `ticket-writer-detailed`) save the draft to a
   scratch folder, `.cr3w/drafts/` by default (override:
   `destinations.tickets.drafts` in `.cr3w/workspace.yaml`), as
   `Pascal-Case-Title.md` with no `NNN-` prefix and `status: draft`. They no
   longer write to the tickets folder. "After Writing" becomes: report the draft
   path and say the next step is `ticket-approval`. The cheap agents need no
   change (they just follow the skill).
2. **New skill `ticket-approval`** (main session only) takes a draft path
   (default: newest file in the drafts folder) and opens a gate, picking the
   first available:
   1. the `plannotator` tool: `{ action: "annotate", target: <draft>, gate: true }`,
      then end the turn and act when the decision message arrives
      (in Claude Code it may need loading through tool search first);
   2. the CLI, `plannotator annotate <draft> --gate --json`, run with a long
      timeout or in the background;
   3. a plain question in chat showing the ticket, asking approve / change / cancel.
   If Plannotator is missing, or the CLI cannot open (headless, SSH, startup
   failure), the skill falls through to the chat question. A gate that cannot
   open is never treated as an approval. The skill never installs or sets up
   Plannotator; on fallback it may add one line saying a markup UI exists if
   the user installs it. All paths end in the same three decisions below.
3. **On the decision** (classify by `decision` only):
   - `approved`: assign `NNN` (highest in the tickets folder plus 1), move the
     file there, set `status: approved`. Any notes on an approval are guidance,
     apply them first only if they ask for a change. Report the final path and
     suggest `ticket-publisher`.
   - `annotated`: revise the draft in place following the writer skill's rules,
     then reopen the gate. Repeat until approved or dismissed.
   - `dismissed`: leave the draft in the drafts folder, report its path, stop.
4. **`ticket-publisher`** Step 1: if `status: approved`, skip the "have you
   reviewed it" question (still confirms before creating in the tracker). A
   `draft` still asks, as today.
5. **Docs**: list `ticket-approval` in `using-cr3w` and the plugin README, and
   update the ticket notes there. Release with `make bump PLUGIN=cr3w
   LEVEL=minor` after testing, not as part of this change.

## Decisions I made (please check)

- Draft scratch location `.cr3w/drafts/` (annotate needs a real file path).
- New status value `approved` between `draft` and `published`.
- Dismiss keeps the draft rather than deleting it.
- Handoff from writer agent to approval is the writer's closing line plus the
  main session invoking `ticket-approval`; no automatic chaining.

## Left to the builder

Exact wording of the skills; where in `using-cr3w` the new row goes; keeping
`make check` green (no generated files change, since no agent is added).

## Risks to watch during the few days of testing

- Whether the main session reliably invokes `ticket-approval` after a writer
  agent returns, or needs a stronger hint in the writer skill or agent text.
- Plannotator tool name and loading differ per client; the CLI fallback covers it.
