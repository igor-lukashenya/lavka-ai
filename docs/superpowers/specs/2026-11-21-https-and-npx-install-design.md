# HTTPS-default and npx skills install - design (short)

## Intent

Installing cr3w should not require SSH keys. Most people are trying `npx`
right now, so that path leads. SSH stays available as an alternative, and the
native `claude` / `copilot` marketplace commands stay documented.

## Goals

- README leads with `npx skills add igor-lukashenya/cr3w` (skills only).
- HTTPS is the default everywhere (script, Makefile, manual commands).
- SSH remains a documented alternative (`--ssh`, `SSH=1`, SSH URL lines).
- Manual `claude plugin ...` and `copilot plugin ...` commands remain.

## Non-goals / anti-goals

- No change to plugin layout, manifests, or generated files.
- Do not claim `npx skills` installs agents or per-client shims; it installs
  skills only. The README says so.
- Do not break existing `--https` invocations.

## Findings

- `npx skills add . --list` already discovers every skill in both plugins; no
  repo change is needed for it to work.
- `scripts/install.sh` already supports `--https`; it is just not the default.
- Copilot accepts `https://` URLs, so its manual step gets simpler.

## Approaches

1. Flip the script default to HTTPS, add `--ssh` (chosen, recommended).
2. README-only change, script stays SSH (rejected: README and script disagree).
3. Auto-detect SSH with HTTPS fallback (rejected: hides the registered URL,
   adds a probe to every run).

## Design

- `scripts/install.sh`: default to HTTPS; add `--ssh` (runs the existing SSH
  probe, uses SSH URLs); keep `--https` as a no-op alias; update header
  comments and usage text.
- `Makefile`: `install-plugins` takes `SSH=1`; keep `HTTPS=1` working.
- `README.md`: new "Quick install (npx skills)" first, then "Full install"
  (HTTPS clone + script), "Using SSH instead", manual per-tool commands with
  HTTPS first and an SSH line each, Updating section unchanged in substance.
  Note that a private repo needs SSH or a token.
- No em or en dashes; run `make check` at the end.

## Left to the builder

Exact README wording, and whether the README repeats the skills-only caveat in
the manual section (my call: say it once, in the npx section).
