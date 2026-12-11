#!/usr/bin/env bash
#
# Tests the root install.sh (the curl one-liner bootstrap) under dash, a
# strict POSIX sh (or sh when dash is not installed). Runs against a
# `git archive` of HEAD via LAVKA_ARCHIVE, so it needs no network; the bad-ref
# case is skipped when GitHub is unreachable.
#
#   bash scripts/test-bootstrap.sh     # or: make test-install

set -u

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BOOTSTRAP="$REPO_ROOT/install.sh"
# dash is the strictest common POSIX sh; fall back to sh where it is absent
# (macOS ships without dash), so `make check` still runs there.
DASH="$(command -v dash || true)"
if [ -z "$DASH" ]; then
  DASH="$(command -v sh)"
  echo "note: dash not found, testing with $DASH instead" >&2
fi

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
git -C "$REPO_ROOT" archive --format=tar.gz --prefix=lavka-ai/ HEAD > "$work/repo.tar.gz"

failures=0
pass() { echo "PASS $1"; }
fail() { echo "FAIL $1: $2"; failures=$((failures + 1)); }

# Runs the bootstrap from / with a fresh, empty TMPDIR. Sets $status, $out,
# $err, and $tmpdir (to check for leftover temp folders).
run() {
  tmpdir="$(mktemp -d "$work/tmp.XXXXXX")"
  out="$work/out"; err="$work/err"
  (cd / && TMPDIR="$tmpdir" "$@" >"$out" 2>"$err")
  status=$?
}

tmp_empty() { [ -z "$(ls -A "$tmpdir")" ]; }

# missing_prereq: node is not on PATH.
bin="$work/bin"; mkdir -p "$bin"
for tool in curl tar bash mktemp rm; do
  ln -s "$(command -v "$tool")" "$bin/$tool"
done
run env PATH="$bin" "$DASH" "$BOOTSTRAP"
if [ "$status" -eq 1 ] && grep -q node "$err" && tmp_empty; then pass missing_prereq
else fail missing_prereq "status=$status err=$(cat "$err")"; fi

# local_refused: --local would register a temp folder.
run "$DASH" "$BOOTSTRAP" --local
if [ "$status" -eq 1 ] && grep -q -- --local "$err" && tmp_empty; then pass local_refused
else fail local_refused "status=$status err=$(cat "$err")"; fi

# list_via_archive: arguments reach scripts/install.sh, temp folder removed.
run env LAVKA_ARCHIVE="$work/repo.tar.gz" "$DASH" "$BOOTSTRAP" --list
if [ "$status" -eq 0 ] && grep -q cr3w "$out" && tmp_empty; then pass list_via_archive
else fail list_via_archive "status=$status out=$(cat "$out") err=$(cat "$err")"; fi

# failure_status_and_cleanup: the installer's failure is passed through.
run env LAVKA_ARCHIVE="$work/repo.tar.gz" "$DASH" "$BOOTSTRAP" no-such-plugin
if [ "$status" -ne 0 ] && grep -q "no plugin named" "$err" && tmp_empty; then pass failure_status_and_cleanup
else fail failure_status_and_cleanup "status=$status err=$(cat "$err")"; fi

# truncated_script_runs_nothing: half a download must not run.
half=$(( $(wc -l < "$BOOTSTRAP") / 2 ))
head -n "$half" "$BOOTSTRAP" > "$work/half.sh"
run "$DASH" "$work/half.sh"
if ! grep -q Downloading "$out" "$err" && tmp_empty; then pass truncated_script_runs_nothing
else fail truncated_script_runs_nothing "out=$(cat "$out") err=$(cat "$err")"; fi

# bad_ref_message: needs network.
if curl -fsI --max-time 10 https://codeload.github.com >/dev/null 2>&1; then
  run env LAVKA_REF=no-such-ref-zz "$DASH" "$BOOTSTRAP" --list
  if [ "$status" -eq 1 ] && grep -q no-such-ref-zz "$err" && tmp_empty; then pass bad_ref_message
  else fail bad_ref_message "status=$status err=$(cat "$err")"; fi
else
  echo "SKIP bad_ref_message (GitHub unreachable)"
fi

[ "$failures" -eq 0 ] || { echo "$failures test(s) failed"; exit 1; }
echo "all bootstrap tests passed"
