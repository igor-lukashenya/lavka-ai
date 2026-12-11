# One-Line curl Install Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Let users run the full installer with `curl -fsSL .../install.sh | sh`, with no manual clone.

**Architecture:** A POSIX `sh` bootstrap at the repo root downloads the repo archive into a temp folder, runs the unchanged `scripts/install.sh` with bash and the user's arguments, and removes the folder. A shell test script exercises the bootstrap against a local `git archive` tarball, so it is testable before merge.

**Tech Stack:** POSIX sh (verified under `dash`), bash, curl, tar, node, Make, markdownlint.

**Spec:** `docs/superpowers/specs/2026-12-11-curl-install-design.md`

## Global Constraints

- Bootstrap is POSIX `sh` with `set -eu`; it must run under `dash`.
- Download URL: `https://codeload.github.com/igor-lukashenya/lavka-ai/tar.gz/<ref>`, `<ref>` from `LAVKA_REF`, default `main`.
- Prerequisites checked before any download: `curl`, `tar`, `bash`, `node`.
- `--local` is refused; every other argument passes through to `scripts/install.sh` unchanged.
- No temp folder survives exit, failure, INT, or TERM.
- Plain hyphens only, no em or en dashes. `make check` passes. Root must not gain `plugin.json`, `skills/`, or `agents/`.
- Do not commit the unrelated uncommitted `AGENTS.md` change in the working tree.

## Review Focus

- A download cut off mid-stream (`curl | sh` on a flaky network) must execute nothing (Task 1 test `truncated_script_runs_nothing`).
- `scripts/install.sh` failing (unknown plugin) must return its non-zero status and still clean the temp folder (Task 1 test `failure_status_and_cleanup`).
- A bad `LAVKA_REF` (404 from GitHub) must fail with a clear message naming the ref, not a tar error (Task 1 test `bad_ref_message`, network-dependent, skipped when offline).
- Arguments with spaces or special characters (`--tool claude`) must reach `scripts/install.sh` intact, so use `"$@"` end to end (covered by `list_via_archive` passing `--list`).
- Running from a directory the user cannot write to must still work, since only `mktemp -d` is written (covered by running tests from `/`).

---

### Task 1: Bootstrap script with tests

**Files:**

- Create: `install.sh` (repo root, executable)
- Create: `scripts/test-bootstrap.sh` (executable, bash)
- Modify: `Makefile` (new target `test-install`, added to `check`)

**Interfaces:**

- Produces: `install.sh` honoring env vars `LAVKA_REF` (default `main`) and `LAVKA_ARCHIVE` (path to a local `.tar.gz` used instead of downloading; for tests and offline installs). Task 2 documents `LAVKA_REF` and the `sh -s -- <args>` form.

- [ ] **Step 1: Write `scripts/test-bootstrap.sh`**

Bash, `set -u`; builds `$tmp/repo.tar.gz` with `git archive --format=tar.gz --prefix=lavka-ai/ HEAD` (the bootstrap strips one leading component), sets `TMPDIR` to a fresh empty dir so leftover temp folders are detectable, runs each case with `cd /`, prints `PASS <name>` / `FAIL <name>`, and exits non-zero if any case failed. Cases, each running `dash <repo>/install.sh`:

- `missing_prereq`: `PATH` reduced to a dir containing only `curl`, `tar`, `bash` symlinks (no `node`); expect exit 1, stderr contains `node`, `TMPDIR` empty.
- `local_refused`: args `--local`; expect exit 1, stderr contains `--local`, `TMPDIR` empty.
- `list_via_archive`: `LAVKA_ARCHIVE=$tmp/repo.tar.gz`, args `--list`; expect exit 0, stdout contains `cr3w`, `TMPDIR` empty.
- `failure_status_and_cleanup`: `LAVKA_ARCHIVE=...`, args `no-such-plugin`; expect non-zero exit, stderr contains `no plugin named`, `TMPDIR` empty.
- `truncated_script_runs_nothing`: pipe the first half of `install.sh` (by line count) into `dash`; expect stdout and stderr contain no `Downloading` line and `TMPDIR` empty (exit status not asserted).
- `bad_ref_message`: only if `curl -fsI https://codeload.github.com` succeeds, else print `SKIP`; `LAVKA_REF=no-such-ref-zz`; expect exit 1 and stderr contains `no-such-ref-zz`.

Commit this test with the git archive of HEAD in mind: the test archives `HEAD`, so commit `install.sh` before running the green run (Step 4).

- [ ] **Step 2: Run the tests to verify they fail**

Run: `bash scripts/test-bootstrap.sh`
Expected: every case `FAIL` (no `install.sh` yet), except `bad_ref_message` may `SKIP`; exit non-zero.

- [ ] **Step 3: Implement `install.sh`**

Structure: header comment with both one-liners and the env vars; all logic inside `main() { ... }`; last line `main "$@"`. Inside `main`:

- reject `--local` in `"$@"` with `error: --local registers a local clone; clone the repo and run ./scripts/install.sh --local instead`;
- collect missing tools among `curl tar bash node` via `command -v`, print `error: missing required tool(s): <list>` to stderr, exit 1;
- `tmp=$(mktemp -d)`, `trap 'rm -rf "$tmp"' EXIT` plus `trap 'exit 130' INT` and `trap 'exit 143' TERM` so EXIT cleanup runs;
- if `LAVKA_ARCHIVE` is set, use that file; else print `Downloading lavka-ai (<ref>)` and `curl -fsSL "$url" -o "$tmp/repo.tar.gz"`, on failure `error: could not download lavka-ai at ref "<ref>" from <url>` and exit 1;
- `tar -xzf ... -C "$tmp/src" --strip-components=1`;
- `bash "$tmp/src/scripts/install.sh" "$@"`, capture status, exit with it (do not `exec`, so the EXIT trap runs).

`chmod +x install.sh scripts/test-bootstrap.sh`. Add to `Makefile`: `test-install: ## Test the curl bootstrap installer` running `bash scripts/test-bootstrap.sh`, and append `test-install` to the `check` prerequisites and `.PHONY`.

- [ ] **Step 4: Commit, then run the tests to verify they pass**

```bash
git add install.sh scripts/test-bootstrap.sh Makefile
git commit -m "feat: one-line curl bootstrap installer"
bash scripts/test-bootstrap.sh
```

Expected: `PASS` for every case (`bad_ref_message` `PASS` or `SKIP`), exit 0. If a case fails, fix and amend before Task 2.

- [ ] **Step 5: Full check**

Run: `make check`
Expected: exit 0, including `test-install`.

### Task 2: Documentation

**Files:**

- Modify: `README.md` ("Full install (plugins and agents)" section, lines ~50-70)
- Modify: `scripts/install.sh` (header comment only, lines 1-15)

**Interfaces:**

- Consumes: `install.sh`, `LAVKA_REF` (Task 1).

- [ ] **Step 1: Write the failing check**

Run: `grep -c "install.sh | sh" README.md scripts/install.sh`
Expected: `0` for both.

- [ ] **Step 2: Update the docs**

- README "Full install": lead with `curl -fsSL https://raw.githubusercontent.com/igor-lukashenya/lavka-ai/main/install.sh | sh`, then a block of `sh -s --` examples (`cr3w`, `--tool claude cr3w`, `--ssh`, `--list`), one line on prerequisites (`bash`, `node`, `curl`, `tar`), one line on `LAVKA_REF=<branch-or-tag>`. Then a "From a clone" subsection with the existing clone commands and `--local`.
- `scripts/install.sh` header: one line saying it can also be run without a clone via the root `install.sh` one-liner.

- [ ] **Step 3: Verify**

Run: `grep -c "install.sh | sh" README.md scripts/install.sh; grep -nP "[\x{2013}\x{2014}]" README.md install.sh scripts/install.sh scripts/test-bootstrap.sh; make check`
Expected: counts at least 1; no dash matches; `make check` exits 0.

- [ ] **Step 4: Commit**

```bash
git add README.md scripts/install.sh
git commit -m "docs: lead the full install with the curl one-liner"
```
