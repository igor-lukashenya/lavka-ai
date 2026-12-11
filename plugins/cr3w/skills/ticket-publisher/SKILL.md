---
name: ticket-publisher
description: Publishes a reviewed ticket markdown file (from ticket-writer or ticket-writer-detailed) into the project's task tracker such as Jira, Azure DevOps, GitHub Issues, or Linear. Detects the tracker, finds an available MCP server or CLI, maps ticket sections to tracker fields, and creates the ticket after user confirmation. Use when asked to create, publish, push, or upload a drafted ticket in the tracker.
---

# Ticket Publisher

You take a ticket that `ticket-writer` (light) or `ticket-writer-detailed`
already drafted and the user has reviewed, and create it in the tracker the
project uses. You do not write or rewrite ticket content. If the content needs
work, send the user back to the skill that wrote it.

## Running as a Subagent

A subagent cannot wait for the user's answer, so publishing takes two calls,
with the confirmation in between happening in the main session. Run in the
main session, skip this section: Steps 1-7 already confirm with the user.

1. **Pass 1 - the caller's prompt has no `user-confirmed: yes` line.** Run
   Steps 1-5 and Step 6.1, then return to the caller: the ticket path, the
   preview, and every open question (parent, estimate, a required custom
   field, or whether a legacy `status: draft` file was reviewed). Stop.
   Create nothing. A caller saying "publish it" is not confirmation.
2. **Main session.** Show the preview and the questions to the user. Only on
   an explicit yes, call the agent again with the ticket path, the line
   `user-confirmed: yes`, the user's answers, and the confirmed preview
   exactly as the agent returned it. The main session collects this yes from
   the user and relays it, which is why the publisher accepts it from the
   caller.
3. **Pass 2 - the prompt has `user-confirmed: yes`, the ticket path, and the
   confirmed preview.** If the confirmed preview is missing, treat the call as
   pass 1. Otherwise re-run Steps 1-5 in full, including every stop in Step 1
   (published, still in the drafts folder, unreviewed draft), applying the
   given answers instead of asking. Build the preview again (Step 6.1) and
   compare it with the confirmed one. If anything differs (tracker,
   destination, issue type, title, estimate, parent, or field mapping),
   create nothing and return the new preview. Only when they match, run
   Steps 6.3-6.4 and Step 7.

## Step 1 - Confirm the Draft Is Ready

1. Locate the ticket file. Use the path the user gives, otherwise the newest
   file in the tickets folder (`destinations.tickets.path` from
   `.cr3w/workspace.yaml`, default `docs/cr3w/tickets/`).
2. If its frontmatter says `status: published`, stop and tell the user it was
   already created (show the stored key or URL). Only continue if they
   explicitly want a duplicate.
3. Check the review state:
   - `status: approved`: the writer already ran the review, so do
     not ask again (Step 6 still confirms before the ticket is created).
   - The file sits in the drafts folder (`destinations.tickets.drafts`,
     default `.cr3w/drafts/`): tell the user to run `ticket-writer` (or
     `ticket-writer-detailed`) to review it first
     and stop.
   - `status: draft` in the tickets folder (written before approval existed):
     ask the user whether they have reviewed the document, as before. Do not
     publish a draft the user has not looked at.

## Step 2 - Detect the Tracker

Resolve the tracker in this order and stop at the first answer:

1. `destinations.tickets.tracker` in `.cr3w/workspace.yaml` (for example
   `jira`, `azure-devops`, `github`, `linear`), plus any project key, board,
   area path, or repo it lists beside it.
2. `.cr3w/context.md` mentions of the tracker.
3. Ask the user. Never guess from the repo host alone.

Collect the destination details the tracker needs (Jira project key and issue
type names, Azure DevOps organization, project and area path, GitHub
`owner/repo`, Linear team). Take them from config first, then ask. Never
invent a project key.

## Step 3 - Find a Way to Create the Ticket

Check what is actually available in this session, in this order:

1. **MCP tools** for the tracker already connected in the session (for
   example Atlassian/Jira, Azure DevOps, GitHub, Linear tools). Prefer these.
2. **CLI** on the PATH, checked with `command -v`:

   | Tracker | CLIs to look for |
   |---------|------------------|
   | Jira | `acli` (Atlassian CLI), `jira` (jira-cli) |
   | Azure DevOps | `az` with the `azure-devops` extension (`az boards`) |
   | GitHub Issues | `gh` |
   | Linear | `linear` |

   Verify it is authenticated with a read-only call before relying on it.
3. **Nothing usable.** Say what you looked for and what is missing, and offer
   to help set it up (for example, connect the Atlassian MCP server). Do not
   install software or run an authentication flow without asking. If the user
   prefers, fall back to manual paste: show the field-by-field breakdown from
   Step 4 so they can copy each part into the tracker.

## Step 4 - Map Sections to Fields

Split the markdown by section and put each part in the matching tracker field.
See [field-mapping.md](field-mapping.md) for the full per-tracker table. The
rules that apply everywhere:

- **Title** is the `##` heading, sent as the tracker's title/summary field.
  It should already be an imperative ("Fix ...", "Implement ..."). If it is
  not, tell the user and suggest a rewrite instead of publishing it as is.
- **Light tickets** (`ticket-writer`) have an opening paragraph, bullets
  (with a numbered steps list for bugs), and a `### Acceptance Criteria`
  section, plus any extra section the user asked for. The opening paragraph
  and bullets go into the description field as is, in that order, with no
  headings added. Their `Type`, `Complexity`, and `Labels` lines map to
  tracker fields exactly like detailed tickets.
- **Description field** (detailed tickets) holds the body content in order: the story sentence or
  Current/Expected behavior, then Background, Requirements (or Steps to
  Reproduce, Evidence, Impact for bugs, or Steps for tasks), Design /
  Mockups, Technical Notes / Technical Analysis, Notes, and Out of Scope.
  Keep the `###` headings for every section except Description itself. The
  field is already called Description, so do not add a "Description" heading
  inside it; start directly with the content.
- **Acceptance Criteria always go in their own acceptance criteria field**,
  never in the description, and never under a heading inside it. Inspect the
  tracker's create and edit metadata for the field (Jira: a custom field whose
  name contains "Acceptance Criteria", often not on the default screen; Azure
  DevOps: Acceptance Criteria). If you cannot find one, search the field list
  again by name before concluding it is missing. Only if the tracker truly has
  none, tell the user in the preview and ask how to proceed (for example add
  the field, or append a final `### Acceptance Criteria` section); do not
  silently merge it into the description. Check that the description does not
  contain the criteria before creating.
- **Environment** goes into the tracker's environment field when the project
  has one (Jira Environment, Azure DevOps System Info). If there is no such
  field, do not bury it in plain text: show it in a highlighted panel at the
  top of the description, using what the tracker supports (Jira info panel,
  GitHub `> [!NOTE]` alert, otherwise a bold-labelled blockquote). Check the
  tracker's create fields to know which case applies.
- **Complexity**, when present, is mapped to the tracker's estimate field (story points, size,
  effort, estimate), not left as text. See Step 5.
- **Other metadata lines** (`Type`, `Priority`, `Labels`) become tracker
  fields (issue type, priority, labels). Do not leave them as text in the body.
  If a value has no matching field, keep it in the body rather than dropping it.
- Drop the `---` rule under the metadata block and the local frontmatter.
- Convert markdown to what the tracker accepts (for example Jira wiki markup
  or ADF if the tool requires it) without changing wording.

## Step 5 - Resolve Estimate and Parent

Do both before the confirmation preview so the user sees the result.

### Estimate from Complexity

1. Inspect the tracker's create fields for an estimate field: Jira Story
   Points (a custom field, name varies) or Original Estimate, Azure DevOps
   Story Points, Effort or Size, Linear Estimate, GitHub has none (use a
   `size:` label if the project uses them, otherwise omit).
2. Pick the scale in this order:
   - `destinations.tickets.estimate` in `.cr3w/workspace.yaml`, a map such as
     `XS: 1, S: 2, M: 3, L: 5, XL: 8`.
   - The scale the project already uses, seen in a few recent tickets of the
     same type.
   - The default below.
3. If the field only accepts certain values (Linear team scale, a dropdown),
   use the nearest allowed value.
4. If there is no estimate field, keep `Complexity` as a labelled line in the
   description rather than dropping it. If the project has no scale and the
   default does not fit, ask the user.

| Complexity | Default story points | Time-based field |
|------------|----------------------|------------------|
| XS | 1 | up to 2h |
| S | 2 | 2h to 4h |
| M | 3 | 4h to 8h |
| L | 5 | 1 to 3 days |
| XL | 8 | split first, see below |

An XL ticket should have been split by the writer skill. If one arrives
anyway, flag it and ask whether to publish it as is.

### Parent or Epic

Try to attach the ticket to the right parent so it does not land orphaned.

1. Use an explicit parent first: the user's request, `destinations.tickets.parent`
   in `.cr3w/workspace.yaml`, or a parent key in the ticket file or its
   `Overview.md`.
2. Otherwise search the tracker for open candidates through the same MCP tool
   or CLI as Step 3. Match on the `feature` value in the frontmatter, the
   title, and the key nouns of the Description. Look for the tracker's grouping
   type: Jira Epic, Azure DevOps Feature or Epic, Linear Project or parent
   issue, GitHub parent issue or milestone.
3. Rank the candidates by how well the title and summary match. Never attach
   automatically on a weak match.
   - One clear match: propose it.
   - Several plausible matches: list up to five with key and title and let
     the user choose.
   - No match: say so and offer to publish without a parent. Do not create an
     epic unless the user asks.
4. Use the right link for the tracker (Jira `parent` field, or Epic Link on
   older projects; Azure DevOps parent link; GitHub sub-issue or milestone;
   Linear parent or project). See [field-mapping.md](field-mapping.md).

The user always confirms the parent in the preview.

## Step 6 - Confirm, Then Create

Creating a ticket is visible to other people, so confirm first.

1. Show a short preview: tracker, destination (project/repo/team), issue type,
   title, estimate (and the complexity it came from), parent, and which
   content lands in which field.
2. Wait for an explicit yes. Approval to draft is not approval to publish.
3. Create the ticket with the chosen MCP tool or CLI. Create one ticket at a
   time and report each result.
4. If creation fails (missing required field, unknown issue type, permission),
   report the exact error. Fix only what the user can confirm, such as a
   required custom field value. Do not retry blindly or alter content to make
   it pass.

## Step 7 - Record the Result

1. Tell the user the new ticket key and URL.
2. Update the local file's frontmatter: set `status: published`, and add
   `tracker`, `key`, `url`, and `parent` when one was set. Leave the body untouched.
3. If a ticket set has an `Overview.md`, add the key beside each entry.

## Guidelines

- Never publish without the user's confirmation, and never publish the same
  file twice.
- As a subagent, never create a ticket unless the prompt carries
  `user-confirmed: yes` from the main session.
- Never change ticket wording while mapping. Structure changes only.
- Keep technical terms where the writer skill placed them (Technical Notes);
  do not move them into business sections.
- Do not assign people, sprints, or workflow states unless the user asks.
- Never guess an estimate value or a parent. Use config, observed project
  practice, or the user's answer.
