#!/usr/bin/env bash
# RIP USAGE LIMITS: puts the relay into a project. macOS, Linux, Windows (Git Bash).
#   bash install.sh [your project folder, default: the current folder]
# Keeps everything already in your files. Safe to run twice: nothing doubles.
set -euo pipefail
KIT="$(cd "$(dirname "$0")" && pwd)/kit"
T="$(cd "${1:-.}" && pwd)"
say() { printf '  %s\n' "$*"; }
nl() { [ -s "$1" ] && [ -n "$(tail -c 1 "$1")" ] && printf '\n' >> "$1"; return 0; }   # end the file with a newline before appending
echo "RIP USAGE LIMITS: setting up the relay in $T"

# 1. the baton
if [ -f "$T/RELAY.md" ]; then say "RELAY.md      already there, kept"
else cp "$KIT/RELAY.md" "$T/RELAY.md"; say "RELAY.md      created"; fi

# 2. the rules every runner reads
if [ -f "$T/AGENTS.md" ] && grep -q '^## Relay' "$T/AGENTS.md"; then say "AGENTS.md     Relay block already there"
else
  touch "$T/AGENTS.md"; nl "$T/AGENTS.md"; [ -s "$T/AGENTS.md" ] && printf '\n' >> "$T/AGENTS.md"
  cat "$KIT/AGENTS.md" >> "$T/AGENTS.md"; say "AGENTS.md     Relay block added"
fi

# 3. Claude Code reads AGENTS.md through CLAUDE.md (works on every version)
if [ -f "$T/CLAUDE.md" ] && grep -q '^@AGENTS.md' "$T/CLAUDE.md"; then say "CLAUDE.md     already imports AGENTS.md"
elif [ -f "$T/CLAUDE.md" ]; then { printf '@AGENTS.md\n\n'; cat "$T/CLAUDE.md"; } > "$T/CLAUDE.md.relay-tmp" && mv "$T/CLAUDE.md.relay-tmp" "$T/CLAUDE.md"; say "CLAUDE.md     @AGENTS.md added on top"
else printf '@AGENTS.md\n' > "$T/CLAUDE.md"; say "CLAUDE.md     created: @AGENTS.md"; fi

# 4. the alarm (Claude Code is the one runner with an event at the limit)
mkdir -p "$T/.claude/hooks"
cp "$KIT/hooks/relay.sh" "$T/.claude/hooks/relay.sh"; chmod +x "$T/.claude/hooks/relay.sh"
S="$T/.claude/settings.json"
if [ -f "$S" ] && grep -q 'relay\.sh' "$S"; then say "settings.json alarm already there"
elif [ ! -f "$S" ]; then cp "$KIT/settings.json" "$S"; say "settings.json created with the alarm"
else
  m=""
  if command -v node >/dev/null 2>&1; then
    m=$(node -e 'const fs = require("fs"), [a, b] = process.argv.slice(1), s = JSON.parse(fs.readFileSync(a, "utf8")), k = JSON.parse(fs.readFileSync(b, "utf8")); s.hooks = s.hooks || {}; s.hooks.StopFailure = (s.hooks.StopFailure || []).concat(k.hooks.StopFailure); process.stdout.write(JSON.stringify(s, null, 2))' "$S" "$KIT/settings.json" 2>/dev/null) || m=""
  fi
  if [ -z "$m" ] && command -v python3 >/dev/null 2>&1; then
    m=$(python3 -c 'import json, sys; s = json.load(open(sys.argv[1], encoding="utf-8")); k = json.load(open(sys.argv[2], encoding="utf-8")); s.setdefault("hooks", {}).setdefault("StopFailure", []).extend(k["hooks"]["StopFailure"]); print(json.dumps(s, indent=2))' "$S" "$KIT/settings.json" 2>/dev/null) || m=""
  fi
  if [ -n "$m" ]; then printf '%s\n' "$m" > "$S"; say "settings.json alarm added, the rest kept"
  else say "settings.json could not merge it here (no node or python3). Add the StopFailure block from kit/settings.json to $S"; fi
fi

echo
echo "Relay ready. When an agent hits 100%, open the next one in this folder and say: take the baton"
