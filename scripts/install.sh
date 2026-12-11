#!/usr/bin/env bash
#
# Installs cr3w plugins into the AI coding tools on this machine.
#
#   ./scripts/install.sh                      # every plugin, every detected tool
#   ./scripts/install.sh cr3w                 # just the toolkit
#   ./scripts/install.sh cr3w nutrient-analysis
#   ./scripts/install.sh --tool claude cr3w   # one tool only
#   ./scripts/install.sh --local cr3w         # register this working copy
#   ./scripts/install.sh --ssh cr3w           # clone over SSH instead of HTTPS
#   ./scripts/install.sh --list
#
# Without a clone, the root install.sh runs this script for you:
#   curl -fsSL https://raw.githubusercontent.com/igor-lukashenya/lavka-ai/main/install.sh | sh
#
# Clients clone the marketplace over HTTPS by default. --ssh clones over SSH,
# which suits a private repo as long as `ssh -T git@github.com` authenticates.
# --https is accepted and is the same as the default.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MARKETPLACE_MANIFEST="$REPO_ROOT/.claude-plugin/marketplace.json"

SSH_URL="git@github.com:igor-lukashenya/lavka-ai.git"
HTTPS_URL="https://github.com/igor-lukashenya/lavka-ai.git"

# Copilot only accepts the ssh:// URL form, not the scp-like git@host:path form.
SSH_URL_SCHEME="ssh://git@github.com/igor-lukashenya/lavka-ai.git"

tools=()
plugins=()
use_local=0
use_ssh=0
use_https=0
list_only=0

die() { printf 'error: %s\n' "$1" >&2; exit 1; }
info() { printf '\n==> %s\n' "$1"; }

while [ $# -gt 0 ]; do
  case "$1" in
    --tool) shift; [ $# -gt 0 ] || die "--tool needs a value"; tools+=("$1") ;;
    --local) use_local=1 ;;
    --ssh) use_ssh=1 ;;
    --https) use_https=1 ;;
    --list) list_only=1 ;;
    -h|--help) sed -n '2,${/^#/!q;p;}' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
    -*) die "unknown option: $1" ;;
    *) plugins+=("$1") ;;
  esac
  shift
done

[ "$use_ssh" -eq 1 ] && [ "$use_https" -eq 1 ] && die "--ssh and --https are mutually exclusive"

[ -f "$MARKETPLACE_MANIFEST" ] \
  || die "$MARKETPLACE_MANIFEST is missing - run 'make manifests' first"

marketplace_name="$(node -p "require('$MARKETPLACE_MANIFEST').name")"
available="$(node -p "require('$MARKETPLACE_MANIFEST').plugins.map(p => p.name).join(' ')")"

if [ "$list_only" -eq 1 ]; then
  node -e "
    const m = require('$MARKETPLACE_MANIFEST');
    console.log('');
    for (const p of m.plugins) console.log(\`  \${p.name.padEnd(20)} \${p.version || ''}  \${p.description}\`);
    console.log('');
  "
  exit 0
fi

# No plugin named: install everything in the catalog.
if [ "${#plugins[@]}" -eq 0 ]; then
  # shellcheck disable=SC2206
  plugins=($available)
fi

for plugin in "${plugins[@]}"; do
  case " $available " in
    *" $plugin "*) ;;
    *) die "no plugin named \"$plugin\". Available: $available" ;;
  esac
done

# Where clients should fetch the marketplace from.
if [ "$use_local" -eq 1 ]; then
  source_claude="$REPO_ROOT"
  source_copilot="$REPO_ROOT"
elif [ "$use_ssh" -eq 1 ]; then
  source_claude="$SSH_URL"
  source_copilot="$SSH_URL_SCHEME"
else
  source_claude="$HTTPS_URL"
  source_copilot="$HTTPS_URL"
fi

if [ "$use_ssh" -eq 1 ] && [ "$use_local" -eq 0 ]; then
  info "Checking SSH access to github.com"
  # `ssh -T git@github.com` always exits 1 (GitHub refuses shell access), so
  # the greeting is the only reliable signal. Captured, not piped, because
  # pipefail would surface that exit status.
  ssh_probe="$(ssh -o BatchMode=yes -o StrictHostKeyChecking=accept-new \
    -T git@github.com 2>&1 || true)"
  case "$ssh_probe" in
    *"successfully authenticated"*) echo "  ok" ;;
    *) die "SSH to github.com failed, drop --ssh to use HTTPS (the default):
    $ssh_probe" ;;
  esac
fi

# Detect the tools to target when --tool was not given.
if [ "${#tools[@]}" -eq 0 ]; then
  for candidate in claude copilot codex cursor opencode pi; do
    command -v "$candidate" >/dev/null 2>&1 && tools+=("$candidate")
  done
  [ "${#tools[@]}" -gt 0 ] || die "no supported CLI found (claude, copilot, codex, cursor, opencode, pi)"
fi

install_claude() {
  command -v claude >/dev/null 2>&1 || { echo "  claude not installed, skipping"; return; }
  if claude plugin marketplace list 2>/dev/null | grep -q "^  . $marketplace_name$"; then
    claude plugin marketplace update "$marketplace_name" || true
  else
    claude plugin marketplace add "$source_claude"
  fi
  for plugin in "${plugins[@]}"; do
    claude plugin install "$plugin@$marketplace_name"
  done
}

install_copilot() {
  command -v copilot >/dev/null 2>&1 || { echo "  copilot not installed, skipping"; return; }
  if copilot plugin marketplace list 2>/dev/null | grep -q " $marketplace_name "; then
    copilot plugin marketplace update "$marketplace_name" || true
  else
    copilot plugin marketplace add "$source_copilot"
  fi
  for plugin in "${plugins[@]}"; do
    copilot plugin install "$plugin@$marketplace_name"
  done
  # The Copilot plugin install carries com.github.copilot/agents/ (as
  # <plugin>:<agent>), so nothing is copied. Copies an older version of this
  # script left in ~/.copilot/agents/ are stale duplicates, so point them out.
  warn_stale_agents com.github.copilot "$HOME/.copilot/agents"
}

# Warns about user-level agent files that duplicate a plugin's generated agents.
# Never deletes them: the user decides.
warn_stale_agents() {
  local source_dir="$1" dest="$2" plugin file
  for plugin in "${plugins[@]}"; do
    for file in "$REPO_ROOT/plugins/$plugin/$source_dir/agents"/*; do
      [ -f "$file" ] || continue
      [ -f "$dest/$(basename "$file")" ] || continue
      echo "  warning: $dest/$(basename "$file") is a stale copy of the $plugin plugin's agent; delete it"
    done
  done
}

# Copies a plugin's generated agent files (agent-targets.json `output`) into a
# client's user-level agent directory. Used for clients whose plugin install
# does not carry agents (Codex, Cursor, opencode). Existing files of the same name are overwritten.
copy_agents() {
  local source_dir="$1" dest="$2" copied=0 plugin dir
  for plugin in "${plugins[@]}"; do
    dir="$REPO_ROOT/plugins/$plugin/$source_dir/agents"
    [ -d "$dir" ] || dir="$REPO_ROOT/plugins/$plugin/$source_dir"
    [ -d "$dir" ] || continue
    mkdir -p "$dest"
    for file in "$dir"/*; do
      [ -f "$file" ] || continue
      cp "$file" "$dest/" && copied=$((copied + 1))
    done
  done
  echo "  copied $copied agent file(s) to $dest"
}

install_codex() {
  command -v codex >/dev/null 2>&1 || { echo "  codex not installed, skipping"; return; }
  codex plugin marketplace add "$source_claude" || true
  for plugin in "${plugins[@]}"; do
    codex plugin install "$plugin"
  done
  copy_agents com.openai.codex "$HOME/.codex/agents"
}

install_cursor() {
  copy_agents com.cursor "$HOME/.cursor/agents"
}

install_opencode() {
  copy_agents opencode "$HOME/.config/opencode/agents"
}

install_pi() {
  command -v pi >/dev/null 2>&1 || { echo "  pi not installed, skipping"; return; }
  # Pi installs the whole repo as one package; skills and agents come with it.
  if [ "$use_local" -eq 1 ]; then pi install "$REPO_ROOT"; else pi install "git:github.com/igor-lukashenya/lavka-ai"; fi
}

for tool in "${tools[@]}"; do
  info "Installing into $tool: ${plugins[*]}"
  case "$tool" in
    claude) install_claude ;;
    copilot) install_copilot ;;
    codex) install_codex ;;
    cursor) install_cursor ;;
    opencode) install_opencode ;;
    pi) install_pi ;;
    *) die "unknown tool: $tool (expected claude, copilot, codex, cursor, opencode, or pi)" ;;
  esac
done

cat <<EOF

Done. Installed: ${plugins[*]}

Skills for Cursor and opencode still need their own wiring:
  Cursor     /add-plugin, then search for the plugin name
  opencode   add the loader to opencode.json, then set CR3W_PLUGINS

See README.md for those, and \`make list PLUGIN=<name>\` for per-tool commands.
EOF
