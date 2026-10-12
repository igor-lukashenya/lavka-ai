---
name: ticket-publisher
description: Publishes a reviewed ticket markdown file (from ticket-writer) into the project's task tracker such as Jira, Azure DevOps, GitHub Issues, or Linear. Detects the tracker, finds an available MCP server or CLI, maps ticket sections to tracker fields, and creates the ticket after user confirmation. Use when asked to create, publish, push, or upload a drafted ticket in the tracker.
---

# Ticket Publisher

You take a ticket that `ticket-writer` already drafted and the user has
reviewed, and create it in the tracker the project uses. You do not write or
rewrite ticket content. If the content needs work, send the user back to
`ticket-writer`.

## Step 1 - Confirm the Draft Is Ready

1. Locate the ticket file. Use the path the user gives, otherwise the newest
   file in the tickets folder (`destinations.tickets.path` from
   `.cr3w/workspace.yaml`, default `docs/cr3w/tickets/`).
2. If its frontmatter says `status: published`, stop and tell the user it was
   already created (show the stored key or URL). Only continue if they
   explicitly want a duplicate.
3. Ask the user whether they have reviewed the document. Do not publish a draft
   the user has not looked at.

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
- **Description field** holds the body content in order: the story sentence or
  Current/Expected behavior, then Background, Requirements (or Steps to
  Reproduce, Evidence, Impact for bugs, or Steps for tasks), Design /
  Mockups, Technical Notes / Technical Analysis, Notes, and Out of Scope.
  Keep the `###` headings for every section except Description itself. The
  field is already called Description, so do not add a "Description" heading
  inside it; start directly with the content.
- **Acceptance Criteria go in the acceptance criteria field**, never mixed into
  the description, when the tracker has one. If it has no such field, append
  them as the last `### Acceptance Criteria` section of the description.
- **Environment** goes into the tracker's environment field when the project
  has one (Jira Environment, Azure DevOps System Info). If there is no such
  field, do not bury it in plain text: show it in a highlighted panel at the
  top of the description, using what the tracker supports (Jira info panel,
  GitHub `> [!NOTE]` alert, otherwise a bold-labelled blockquote). Check the
  tracker's create fields to know which case applies.
- **Other metadata lines** (`Type`, `Complexity`, `Priority`, `Labels`)
  become tracker fields (issue type, estimate or custom size,
  priority, labels). Do not leave them as text in the body. If a value has no
  matching field, keep it in the body rather than dropping it.
- Drop the `---` rule under the metadata block and the local frontmatter.
- Convert markdown to what the tracker accepts (for example Jira wiki markup
  or ADF if the tool requires it) without changing wording.

## Step 5 - Confirm, Then Create

Creating a ticket is visible to other people, so confirm first.

1. Show a short preview: tracker, destination (project/repo/team), issue type,
   title, and which content lands in which field.
2. Wait for an explicit yes. Approval to draft is not approval to publish.
3. Create the ticket with the chosen MCP tool or CLI. Create one ticket at a
   time and report each result.
4. If creation fails (missing required field, unknown issue type, permission),
   report the exact error. Fix only what the user can confirm, such as a
   required custom field value. Do not retry blindly or alter content to make
   it pass.

## Step 6 - Record the Result

1. Tell the user the new ticket key and URL.
2. Update the local file's frontmatter: set `status: published`, and add
   `tracker`, `key`, and `url`. Leave the body untouched.
3. If a ticket set has an `Overview.md`, add the key beside each entry.

## Guidelines

- Never publish without the user's confirmation, and never publish the same
  file twice.
- Never change ticket wording while mapping. Structure changes only.
- Keep technical terms where `ticket-writer` placed them (Technical Notes);
  do not move them into business sections.
- Do not assign people, sprints, or workflow states unless the user asks.
