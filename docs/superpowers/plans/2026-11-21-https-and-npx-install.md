# HTTPS-default and npx skills install Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Make HTTPS the default way to install cr3w, keep SSH as an alternative, and lead the README with `npx skills add`.

**Architecture:** `scripts/install.sh` flips its default transport to HTTPS and gains `--ssh` (which keeps the existing SSH probe). The Makefile passes `SSH=1` through. The README is reordered around three paths: npx (skills only), full install (script), manual per-tool commands.

**Tech Stack:** bash, GNU make, Markdown (markdownlint via `make check`).

**Spec:** `docs/superpowers/specs/2026-11-21-https-and-npx-install-design.md`

## Global Constraints

- Never use em dashes or en dashes; plain hyphens only (AGENTS.md).
- Do not hand-edit generated files; this plan touches none.
- Keep `--https` working as a no-op alias; keep `HTTPS=1` working in the Makefile.
- Manual `claude plugin marketplace add` and `copilot plugin marketplace add` commands stay documented, HTTPS first, with an SSH line each.
- Claude SSH URL: `git@github.com:igor-lukashenya/cr3w.git`; Copilot SSH URL: `ssh://git@github.com/igor-lukashenya/cr3w.git`; HTTPS URL: `https://github.com/igor-lukashenya/cr3w.git`.
- `npx skills` installs skills only, not agents or per-client shims; the README says so once, in the npx section.
- Run `make check` at the end.

## Review Focus

- `--ssh` and `--https` together: expected to be rejected with a clear error, not silently pick one.
- `--local` combined with `--ssh`: local wins, no SSH probe runs.
- SSH probe failure under `--ssh`: error message tells the user to drop `--ssh` (HTTPS is the default now), not to "pass --https".
- `make install-plugins` with neither `SSH` nor `HTTPS`: must pass no transport flag and use HTTPS.
- `./scripts/install.sh --help`: header text must describe the new default (the help output is the script header lines 2-20).

---

### Task 1: Flip install.sh to HTTPS default, add --ssh

**Files:**

- Modify: `scripts/install.sh` (header comment lines 2-15, flag parsing lines 28-42, source selection and probe lines 78-102)
- Modify: `Makefile:37-43`

**Interfaces:**

- Produces: `install.sh` flags `--ssh` (SSH URLs plus probe), `--https` (accepted, no-op), `--local` (unchanged). Makefile variable `SSH=1` maps to `--ssh`; `HTTPS=1` still maps to `--https`.

- [ ] **Step 1: Build a stub harness to observe behavior**

Create a temp dir in the scratchpad with executable stubs `claude`, `copilot`, `codex` that print `STUB <name> $*` and exit 0, and a stub `ssh` that prints `Hi x! You've successfully authenticated` (a second variant that prints `Permission denied`). Run installs with `PATH=<stubdir>:$PATH ./scripts/install.sh --tool claude cr3w` and capture output.

- [ ] **Step 2: Run the baseline and confirm the old behavior**

Run: `PATH=<stubdir>:$PATH ./scripts/install.sh --tool claude cr3w`
Expected: output contains `Checking SSH access` and a `marketplace add git@github.com:...` line (the behavior being changed).

- [ ] **Step 3: Edit `scripts/install.sh`**

- Replace `use_https=0` with `use_ssh=0` plus `use_https=0` (the latter only to detect `--ssh --https`).
- Parse `--ssh) use_ssh=1 ;;`; keep `--https) use_https=1 ;;`.
- After parsing: if both `use_ssh` and `use_https` are 1, `die "--ssh and --https are mutually exclusive"`.
- Source selection: `--local` first; then `use_ssh` selects `SSH_URL` / `SSH_URL_SCHEME`; otherwise `HTTPS_URL` for both.
- Run the SSH probe only when `use_ssh` is 1 and `use_local` is 0; its failure message becomes `SSH to github.com failed, drop --ssh to use HTTPS (the default):` followed by the probe output.
- Rewrite the header comment: default is HTTPS; `--ssh` clones over SSH and suits private repos; keep every other example line; keep the header within lines 2-20 so `--help` still prints it all.

- [ ] **Step 4: Edit `Makefile` install-plugins**

Change the comment above it from "cloning over SSH" to "cloning over HTTPS by default (SSH=1 for SSH)". Update the help string to `(PLUGINS=, TOOL=, LOCAL=1, SSH=1)` and add `$(if $(SSH),--ssh)` to the command, keeping `$(if $(HTTPS),--https)`.

- [ ] **Step 5: Verify with the stub harness**

Run each and check:

- no flags: output has no `Checking SSH access`, and has `marketplace add https://github.com/igor-lukashenya/cr3w.git`.
- `--ssh` with the success stub: probe runs, `marketplace add git@github.com:igor-lukashenya/cr3w.git`.
- `--ssh --tool copilot` : `marketplace add ssh://git@github.com/igor-lukashenya/cr3w.git`.
- `--ssh` with the `Permission denied` stub: exit non-zero, message contains `drop --ssh`.
- `--ssh --https`: exit non-zero, message contains `mutually exclusive`.
- `--https`: same output as no flags.
- `--local --ssh`: no probe, source is the repo path.
- `--help`: prints the new header, mentions `--ssh`.
- `make -n install-plugins SSH=1 PLUGINS=cr3w` contains `--ssh`; without it, contains neither `--ssh` nor `--https`.
- `bash -n scripts/install.sh` exits 0.

- [ ] **Step 6: Commit**

```bash
git add scripts/install.sh Makefile
git commit -m "feat(install): default to HTTPS, add --ssh"
```

---

### Task 2: Rewrite the README install section

**Files:**

- Modify: `README.md` (Installation section, currently lines 35-142; also any other "SSH" mentions found by `grep -n -i ssh README.md`, such as the line 4-15 intro and the layout table if they say SSH)

**Interfaces:**

- Consumes: Task 1 flags (`--ssh`, `--https`, `--local`, `SSH=1`).

- [ ] **Step 1: Restructure headings**

New order under `## Installation`:

1. `### Quick install (npx skills)`: `npx skills add igor-lukashenya/cr3w` (all skills) and `npx skills add igor-lukashenya/cr3w --skill ticket-writer` (one skill). One short paragraph: skills only, no agents or per-client plugin shims, use the full install for those; a private repo needs git credentials (token or SSH) for this too.
2. `### Full install (plugins and agents)`: `git clone https://github.com/igor-lukashenya/cr3w.git`, `cd cr3w`, the existing `install.sh` example block unchanged, then the existing flags paragraph reworded: `--ssh` for SSH, `--local` for a working copy, `make install-plugins ... SSH=1`; keep the re-run-is-safe paragraph.
3. `### Using SSH instead`: clone with `git@github.com:igor-lukashenya/cr3w.git`, run `./scripts/install.sh --ssh`; explain the probe and that SSH works for a private repo once `ssh -T git@github.com` authenticates.
4. `### Manual install` with the per-tool subsections. Claude Code: HTTPS `claude plugin marketplace add https://github.com/igor-lukashenya/cr3w.git`, then the existing install lines, plus a labelled "SSH:" line with the `git@` URL. Copilot CLI: HTTPS command first, then an "SSH:" line using the `ssh://` form, and keep the sentence that Copilot needs the `ssh://` form for SSH. Codex, Cursor, opencode (already has an SSH note), Pi.dev unchanged. Update the intro sentence "Both `claude` and `copilot` accept an SSH URL directly" to say they accept HTTPS or SSH URLs directly.

- [ ] **Step 2: Update the top-of-file install references**

Make the plugin table's Install column and the line after it still valid; add a one-line pointer to the npx quick install if the intro mentions how to install. The Updating section stays; add `npx skills update` as a one-line note for the npx path.

- [ ] **Step 3: Verify**

Run:

- `grep -n -i "quick install (ssh)" README.md` returns nothing.
- `grep -n -P "[\x{2013}\x{2014}]" README.md docs/superpowers/specs/2026-11-21-https-and-npx-install-design.md docs/superpowers/plans/2026-11-21-https-and-npx-install.md scripts/install.sh Makefile` returns nothing.
- `make check` passes.

- [ ] **Step 4: Commit**

```bash
git add README.md docs/superpowers
git commit -m "docs: lead with npx skills, HTTPS default, SSH as alternative"
```
