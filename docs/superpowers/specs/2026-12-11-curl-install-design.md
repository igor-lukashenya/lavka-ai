# One-Line curl Install - Design

Status: approach chosen (conversation, 2026-12-11). Size: small change.

## Intent and why

Users who want the full install (plugins and agents) should not have to clone
the repo by hand. Like other modern tools, one command does it:

```bash
curl -fsSL https://raw.githubusercontent.com/igor-lukashenya/lavka-ai/main/install.sh | sh
curl -fsSL https://raw.githubusercontent.com/igor-lukashenya/lavka-ai/main/install.sh | sh -s -- cr3w --tool claude
```

## Goals

- A POSIX `sh` bootstrap at the repo root, `install.sh`, that downloads the
  repo, runs the existing `scripts/install.sh` with every argument passed
  through, and cleans up.
- No clone, no leftover files on the user's machine.
- Clear, early errors when a prerequisite is missing.
- README leads the full install with the one-liner; the clone path stays for
  contributors.

## Non-goals

- No change to what `scripts/install.sh` installs or how.
- No custom domain or hosting; the raw GitHub URL is the address.
- No persistent copy, no self-update command, no Windows support.

## Anti-goals

- Never leave a half-downloaded tree or temp folder behind, including on
  failure or Ctrl-C.
- Never run anything before the download is complete (a truncated pipe must
  not execute a partial script).
- Never accept `--local`: it would register a temp folder that is deleted
  right after.

## Constraints

- The repo is public, so the raw URL and the archive download need no token.
- `scripts/install.sh` is bash and needs `node`; the bootstrap itself is
  POSIX `sh`.
- Plain hyphens only; `make check` passes. The repo root must not gain
  `plugin.json`, `skills/`, or `agents/` (validator rule); `install.sh` is fine.

## Approaches

- **A. Root bootstrap script, temp archive (chosen).** Small `sh` script
  downloads the archive to a temp folder, runs `scripts/install.sh` with bash,
  removes the folder. The full script stays unchanged for clone users.
- B. Make `scripts/install.sh` self-bootstrapping. One file, but it mixes
  setup with installing and forces `| bash`.
- C. Clone into a persistent `~/.lavka-ai`. Keeps a hidden repo users did not
  ask for, needs git, goes stale; its only gain (`--local`) is for developers.

## Design

1. **`install.sh` (repo root, POSIX sh, `set -eu`).**
   - Wrap the whole body in a function called on the last line, so a
     truncated download runs nothing.
   - Check `curl`, `tar`, `bash`, `node`; on a miss, name the missing tool(s)
     and exit 1 before downloading.
   - Reject `--local` with a message pointing to the clone path.
   - `LAVKA_REF` env var picks the branch or tag (default `main`); download
     `https://codeload.github.com/igor-lukashenya/lavka-ai/tar.gz/<ref>` (or
     the equivalent `github.com/.../archive/` URL) into `mktemp -d`, extract
     with `tar -xz --strip-components=1`.
   - `trap` removes the temp folder on exit, INT, and TERM.
   - Run `bash "$tmp/scripts/install.sh" "$@"` and exit with its status.
2. **`scripts/install.sh`.** Unchanged, except its header comment mentions
   the one-liner.
3. **README.** "Full install" leads with the one-liner and the
   `sh -s -- <args>` form (plugins, `--tool`, `--ssh`, `--list`), then
   "From a clone" for contributors and `--local`. Note that it needs `bash`,
   `node`, `curl`, and `tar`.

## Calls made by me (not discussed)

- `LAVKA_REF` override, so a branch can be tested before merge and a tag can
  be pinned.
- `--local` is refused rather than silently ignored.
- `--list` works through the bootstrap (it only reads the downloaded
  manifest).

## Left to the builder

Exact messages; whether to use `codeload.github.com` or the `archive/` URL;
how to test the bootstrap before merge (for example a `LAVKA_ARCHIVE` path
override pointing at a local `git archive` tarball, or `LAVKA_REF` against
the pushed branch).
