#!/bin/sh
#
# One-line installer for the Lavka marketplace. No clone needed:
#
#   curl -fsSL https://raw.githubusercontent.com/igor-lukashenya/lavka-ai/main/install.sh | sh
#   curl -fsSL https://raw.githubusercontent.com/igor-lukashenya/lavka-ai/main/install.sh | sh -s -- cr3w --tool claude
#
# Downloads the repo into a temporary folder, runs scripts/install.sh with the
# given arguments, and removes the folder. Every scripts/install.sh option
# works except --local (that one needs a clone).
#
# Needs: curl, tar, bash, node.
#
# Environment:
#   LAVKA_REF      branch or tag to install from (default: main)
#   LAVKA_ARCHIVE  path to a local .tar.gz of the repo, used instead of
#                  downloading (offline installs and tests)
#
# Everything runs inside main(), called on the last line, so a download that
# is cut off part way through runs nothing.

set -eu

main() {
  for arg in "$@"; do
    if [ "$arg" = "--local" ]; then
      echo "error: --local registers a local clone; clone the repo and run ./scripts/install.sh --local instead" >&2
      exit 1
    fi
  done

  missing=""
  for tool in curl tar bash node; do
    command -v "$tool" >/dev/null 2>&1 || missing="$missing $tool"
  done
  if [ -n "$missing" ]; then
    echo "error: missing required tool(s):$missing" >&2
    exit 1
  fi

  ref="${LAVKA_REF:-main}"
  url="https://codeload.github.com/igor-lukashenya/lavka-ai/tar.gz/$ref"

  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' EXIT
  trap 'exit 130' INT
  trap 'exit 143' TERM

  if [ -n "${LAVKA_ARCHIVE:-}" ]; then
    archive="$LAVKA_ARCHIVE"
  else
    echo "Downloading lavka-ai ($ref)"
    archive="$tmp/repo.tar.gz"
    if ! curl -fsSL "$url" -o "$archive"; then
      echo "error: could not download lavka-ai at ref \"$ref\" from $url" >&2
      exit 1
    fi
  fi

  mkdir "$tmp/src"
  tar -xzf "$archive" -C "$tmp/src" --strip-components=1

  status=0
  bash "$tmp/src/scripts/install.sh" "$@" || status=$?
  exit "$status"
}

main "$@"
