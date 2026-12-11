# Ticket Agents with Model Tiers - Design

Status: approved approach (conversation, 2026-12-11). Size: small change.

## Intent and why

Ticket work should run on models priced for the job, without the user
switching models by hand: light drafting on a mid model, detailed drafting on
a strong model, publishing on a cheap model. Skills cannot pick a model;
agents can. The user's usual flow is: generate, approve, publish. Revisions
after review are rare.

## Goals

- `cr3w-ticket-writer` (tier `balanced`) and `cr3w-ticket-writer-detailed`
  (tier `frontier`) agents, generated for all six clients.
- `cr3w-ticket-publisher` stays on tier `cheap`, and works correctly as an
  agent, including the confirmation before creation.
- Default models live in `agent-targets.json`; each client's native mechanism
  is documented for a user who wants a different model locally.
- Installing the plugin installs its agents wherever the client supports it.

## Non-goals

- No per-user model configuration built into the repo or the install script.
- No change to ticket content rules, numbering, or the review gate itself.
- No automatic routing of revisions back to the writer agents.

## Anti-goals

- An agent must never count as approval, and must never create a tracker
  ticket without the user's explicit yes in the main session.
- No model ID in `agents.json` or any skill; tiers only.
- No hand-edited generated files.

## Constraints

- The review gate and any question to the user run in the main session: a
  subagent cannot wait for a later answer (see 2026-11-28 design).
- Copilot CLI uses first-found-wins for agents; `~/.copilot/agents/` shadows
  plugin agents.
- Plain hyphens only. `make check` must pass.

## Approaches

- **A. Agents draft and prepare; main session reviews and confirms (chosen).**
  Writer agents save the draft and return its path; the main session runs the
  gate and, on rare change requests, edits the draft itself. The publisher
  agent runs in two passes around a main-session confirmation.
- B. Agents run the whole flow including review. Impossible: the review
  decision arrives after the agent has ended.
- C. No agents; the user switches models with `/model`. Nothing to build, but
  it is the manual step this change removes.

## Design

1. **Agents.** Add to `plugins/cr3w/agents.json`:
   - `cr3w-ticket-writer`, skill `ticket-writer`, tier `balanced`.
   - `cr3w-ticket-writer-detailed`, skill `ticket-writer-detailed`, tier
     `frontier`.
   Tools: read, write, edit, bash, grep, glob, skill (no MCP needed). Run
   `make agents`.
2. **Writers.** Both skills already stop after saving the draft when run as a
   subagent. Verify that the instruction also covers any clarifying question
   the skill would ask: as a subagent, draft with stated assumptions and list
   them in the report instead of asking. The main session runs Review and
   Save, and makes any requested edits itself.
3. **Publisher, two passes.** Add a subagent section to `ticket-publisher`:
   - Pass 1 (no confirmation from the caller): do Steps 1-5, then return the
     Step 6 preview plus any open question (parent, estimate, required
     field), and stop. Create nothing.
   - The main session shows the preview and asks the user.
   - Pass 2 (caller passes the user's explicit yes and answers, with the
     ticket path): re-check the file is not already published, create the
     ticket, and do Step 7.
   Run in the main session, the skill behaves as today.
4. **Model defaults.** In `agent-targets.json`, update the Copilot and
   opencode `models` maps to the current model generation, matching Pi.
   Verify that Copilot honors `model` in `.agent.md` frontmatter; if it does
   not, document that Copilot agents use the session model.
5. **Install.**
   - Copilot: remove `copy_agents` from `install_copilot` in
     `scripts/install.sh`; the plugin install carries
     `com.github.copilot/agents/`. Tell users with old copies in
     `~/.copilot/agents/cr3w-*` to delete them (they shadow the plugin).
   - Codex, Cursor, opencode: keep copying.
   - Claude Code and Pi: unchanged (agents ship with the install).
6. **Docs.** README Agents section and `plugins/cr3w/README.md`: the three
   ticket agents and their tiers; the generate-approve-publish flow with
   agents; per-client local model override (Claude Code: same-name agent in
   `~/.claude/agents/`; Copilot: same-name agent in `~/.copilot/agents/`;
   opencode: `agents.<id>.model` in `opencode.json`; others: edit the copied
   file). Update the `using-cr3w` flow text if it mentions agents.

## Calls made by me (not discussed)

- Tool lists for the writer agents as above; the publisher keeps inheriting
  all tools because it needs the tracker MCP server or CLI.
- The opencode `ctx.agent.transform` API (seen in `@opencode/plugin` 2.1.2
  types, no `add`) is not used here; registering agents from the opencode
  plugin is a possible follow-up spike.
- Version bump (`make bump PLUGIN=cr3w LEVEL=minor`) is left for the user to
  trigger.

## Left to the builder

Exact wording of the publisher's subagent section and agent descriptions, and
how the Copilot `model` check is run.
