#!/usr/bin/env bash
# RIP USAGE LIMITS: sets up the switch in a project. macOS, Linux, Windows (Git Bash).
#   bash install.sh [your project folder, default: the current folder]
# Picks the uncensored model for your GPU (or set RIP_MODEL). Keeps everything already in your files. Safe to run twice.
set -euo pipefail
KIT="$(cd "$(dirname "$0")" && pwd)/kit"
T="$(cd "${1:-.}" && pwd)"
say() { printf '  %s\n' "$*"; }
nl() { [ -s "$1" ] && [ -n "$(tail -c 1 "$1")" ] && printf '\n' >> "$1"; return 0; }

# the model for this computer: the strongest uncensored build with tool calling that runs fast here.
# Speed comes from the GPU's own memory (VRAM). Apple chips share all of the RAM with the GPU.
RAM=0; VRAM=0; APPLE=
case "$(uname -s)" in
  Darwin)
    RAM=$(( ($(sysctl -n hw.memsize) + 536870912) / 1073741824 )); if [ "$(uname -m)" = arm64 ]; then APPLE=1; fi ;;
  MINGW*|MSYS*|CYGWIN*)
    RAM=$(awk '/^MemTotal:/ { printf "%d", ($2 + 524288) / 1048576 }' /proc/meminfo 2>/dev/null) || RAM=0
    VRAM=$(powershell.exe -NoProfile -Command '$m = 0; Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\0*" -ErrorAction SilentlyContinue | ForEach-Object { $p = $_."HardwareInformation.qwMemorySize"; try { if ($p -is [byte[]]) { $v = [BitConverter]::ToUInt64($p, 0) } else { $v = [uint64]$p } } catch { $v = 0 }; if ($v -gt $m) { $m = $v } }; [int][Math]::Floor($m / 1GB)' 2>/dev/null | tr -dc '0-9') || VRAM=0 ;;
  *)
    RAM=$(awk '/^MemTotal:/ { printf "%d", ($2 + 524288) / 1048576 }' /proc/meminfo 2>/dev/null) || RAM=0
    for f in /sys/class/drm/card*/device/mem_info_vram_total; do
      if [ -r "$f" ]; then v=$(( $(cat "$f") / 1073741824 )); if [ "$v" -gt "$VRAM" ]; then VRAM=$v; fi; fi
    done ;;
esac
if command -v nvidia-smi >/dev/null 2>&1; then
  n=$(nvidia-smi --query-gpu=memory.total --format=csv,noheader,nounits 2>/dev/null | tr -d '\r ' | grep -E '^[0-9]+$' | sort -n | tail -n 1) || n=0
  n=$(( ${n:-0} / 1024 )); if [ "$n" -gt "${VRAM:-0}" ]; then VRAM=$n; fi
fi
RAM=${RAM:-0}; VRAM=${VRAM:-0}
Q4B="huihui_ai/qwen3.5-abliterated:4B"; Q9="huihui_ai/qwen3.5-abliterated:9b"; Q27="huihui_ai/Qwen3.8-abliterated:27b"; Q4="huihui_ai/Qwen4-abliterated"
if [ -n "$APPLE" ]; then
  HW="Apple chip, $RAM GB"
  if [ "$RAM" -ge 64 ]; then PICK=$Q4; elif [ "$RAM" -ge 32 ]; then PICK=$Q27; elif [ "$RAM" -ge 16 ]; then PICK=$Q9; else PICK=$Q4B; fi
elif [ "$VRAM" -ge 6 ]; then
  HW="$VRAM GB GPU"
  if [ "$VRAM" -ge 40 ]; then PICK=$Q4; elif [ "$VRAM" -ge 22 ]; then PICK=$Q27; elif [ "$VRAM" -ge 11 ]; then PICK=$Q9; else PICK=$Q4B; fi
else
  HW="no GPU, $RAM GB RAM"   # on the CPU, Qwen4 with 3B active weights runs about as fast as a 4B model, if the RAM holds it
  if [ "$RAM" -ge 48 ]; then PICK=$Q4; else PICK=$Q4B; fi
fi
PICK=${RIP_MODEL:-$PICK}
echo "RIP USAGE LIMITS: setting up $T ($HW)"

# 1. the baton, with the local model on its LOCAL line
if [ ! -f "$T/RELAY.md" ]; then
  sed "s#^LOCAL:.*#LOCAL: $PICK#" "$KIT/RELAY.md" > "$T/RELAY.md"; say "RELAY.md      created, LOCAL: $PICK"
elif ! grep -q '^LOCAL:' "$T/RELAY.md"; then
  awk -v l="LOCAL: $PICK" 'NR == 1 { print; print l; next } { print } END { if (NR == 0) print l }' "$T/RELAY.md" > "$T/RELAY.md.rip-tmp" && mv "$T/RELAY.md.rip-tmp" "$T/RELAY.md"; say "RELAY.md      LOCAL: $PICK added"
else
  had=$(sed -n -E 's/^LOCAL:[[:space:]]*//p' "$T/RELAY.md" | head -n 1 | tr -d '\r' | sed -E 's/[[:space:]]+$//')
  if [ -n "$had" ]; then PICK=$had; say "RELAY.md      already there, LOCAL: $PICK kept (to change it, edit that line)"
  else sed -E "s#^LOCAL:.*#LOCAL: $PICK#" "$T/RELAY.md" > "$T/RELAY.md.rip-tmp" && mv "$T/RELAY.md.rip-tmp" "$T/RELAY.md"; say "RELAY.md      LOCAL: $PICK filled in"; fi
fi

# 2. the rules every agent reads
if [ -f "$T/AGENTS.md" ] && grep -q '^## RIP USAGE LIMITS' "$T/AGENTS.md"; then say "AGENTS.md     rules already there"
else
  touch "$T/AGENTS.md"; nl "$T/AGENTS.md"; [ -s "$T/AGENTS.md" ] && printf '\n' >> "$T/AGENTS.md"
  cat "$KIT/AGENTS.md" >> "$T/AGENTS.md"; say "AGENTS.md     rules added"
fi

# 3. Claude Code reads AGENTS.md through CLAUDE.md (on the cloud and on the local model)
if [ -L "$T/CLAUDE.md" ]; then say "CLAUDE.md     is a link, left as it is. Make sure it reaches AGENTS.md"
elif [ -f "$T/CLAUDE.md" ] && grep -q '^@AGENTS.md' "$T/CLAUDE.md"; then say "CLAUDE.md     already imports AGENTS.md"
elif [ -f "$T/CLAUDE.md" ]; then { printf '@AGENTS.md\n\n'; cat "$T/CLAUDE.md"; } > "$T/CLAUDE.md.rip-tmp" && mv "$T/CLAUDE.md.rip-tmp" "$T/CLAUDE.md"; say "CLAUDE.md     @AGENTS.md added on top"
else printf '@AGENTS.md\n' > "$T/CLAUDE.md"; say "CLAUDE.md     created: @AGENTS.md"; fi

# 4. the switch: .rip/rip.sh (and rip.ps1 for PowerShell windows)
mkdir -p "$T/.rip"
cp "$KIT/rip.sh" "$KIT/rip.ps1" "$KIT/local.json" "$T/.rip/"; chmod +x "$T/.rip/rip.sh"; printf '.fired\n' > "$T/.rip/.gitignore"; say ".rip/         rip.sh + rip.ps1 + local.json (the guard)"

# 5. the alarm: Claude Code's StopFailure hook (matcher rate_limit) runs the switch at 100%
mkdir -p "$T/.claude"
S="$T/.claude/settings.json"
if [ -f "$S" ] && grep -Eq '\.rip[/\\]+rip\.(sh|ps1)' "$S"; then say "settings.json switch already there"
elif [ ! -f "$S" ]; then cp "$KIT/settings.json" "$S"; say "settings.json created with the switch"
else
  m=""
  if command -v node >/dev/null 2>&1; then
    m=$(node -e 'const fs = require("fs"), [a, b] = process.argv.slice(1), s = JSON.parse(fs.readFileSync(a, "utf8")), k = JSON.parse(fs.readFileSync(b, "utf8")); s.hooks = s.hooks || {}; s.hooks.StopFailure = (s.hooks.StopFailure || []).concat(k.hooks.StopFailure); process.stdout.write(JSON.stringify(s, null, 2))' "$S" "$KIT/settings.json" 2>/dev/null) || m=""
  fi
  if [ -z "$m" ] && command -v python3 >/dev/null 2>&1; then
    m=$(python3 -c 'import json, sys; s = json.load(open(sys.argv[1], encoding="utf-8")); k = json.load(open(sys.argv[2], encoding="utf-8")); s.setdefault("hooks", {}).setdefault("StopFailure", []).extend(k["hooks"]["StopFailure"]); print(json.dumps(s, indent=2))' "$S" "$KIT/settings.json" 2>/dev/null) || m=""
  fi
  if [ -n "$m" ]; then printf '%s\n' "$m" > "$S"; say "settings.json switch added, the rest kept"
  else say "settings.json could not merge it here (no node or python3). Add the StopFailure block from kit/settings.json to $S"; fi
fi

# 6. what is left on this computer
echo
if ! command -v ollama >/dev/null 2>&1; then
  echo "Next: install Ollama (ollama.com/download), set its context to 64k, then: ollama pull $PICK and check it: bash .rip/rip.sh model"
else
  have=$(ollama list 2>/dev/null | awk 'NR > 1 { print tolower($1) }') || have=""
  want=$(printf '%s' "$PICK" | tr 'A-Z' 'a-z'); case "$want" in *:*) ;; *) want="$want:latest" ;; esac
  if printf '%s\n' "$have" | grep -qx "$want"; then echo "Ollama has $PICK. Set its context to 64k if you haven't, then check it: bash .rip/rip.sh model"
  else echo "Next: set Ollama's context to 64k, then: ollama pull $PICK and check it: bash .rip/rip.sh model"; fi
fi
echo "Ready. At 100% Claude Code opens the local window by itself. Codex: bash .rip/rip.sh codex"
