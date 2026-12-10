#!/usr/bin/env bash
# RIP USAGE LIMITS: puts your agent on the uncensored model on this computer. macOS, Linux, Windows (Git Bash).
#   bash .rip/rip.sh          Claude Code on the local model. It takes the baton and keeps going
#   bash .rip/rip.sh codex    Codex on the local model. It takes the baton and keeps going
#   bash .rip/rip.sh mix      Claude Code on the local model next to your cloud agent. It does the [local] steps
#   bash .rip/rip.sh model    Shows the local model, whether Ollama has it and whether it fits your GPU
#   hook                      Claude Code runs this when a turn ends on a usage limit (StopFailure, rate_limit).
#                             It stamps the baton and opens a new window with Claude Code on the local model
# The model is the LOCAL line of RELAY.md (or RIP_MODEL). It spends no cloud tokens.

ROOT=$(cd "$(dirname "$0")/.." && pwd)
F="$ROOT/RELAY.md"
mode=${1:-claude}
M=$(sed -n -E 's/^LOCAL:[[:space:]]*//p' "$F" 2>/dev/null | head -n 1 | tr -d '\r' | sed -E 's/[[:space:]]+$//')
M=${RIP_MODEL:-${M:-huihui_ai/qwen3.5-abliterated:9b}}
WIN=; case "$(uname -s)" in MINGW*|MSYS*|CYGWIN*) WIN=1 ;; esac

GO="Take the baton. Read RELAY.md, then run git status and git diff. Finish the NOW step first (the files may be ahead of the baton), then do the NEXT steps in order. After every finished step rewrite RELAY.md in its own format, one line per key: move the step to DONE with its proof, set NOW and NEXT, and set LAST to you, $M and the time. When NEXT is empty, stop and say what you did. Never commit or push."
GO_MIX="Take the baton local. A cloud agent works next to you. Read RELAY.md. Do only the NEXT steps tagged [local], one at a time, and never edit a file the NOW step is working on. After each one, move it to DONE in RELAY.md with its proof. Stop when no [local] step is left. Never commit or push."

case "$mode" in
  claude|mix)
    cd "$ROOT" || exit 1
    go=$GO; [ "$mode" = mix ] && go=$GO_MIX
    # a slim Claude Code for a 64k model: the core tools only, no MCP servers or skills, a small output reserve
    tools="Bash,Read,Edit,Write,Glob,Grep"; [ -n "$WIN" ] && tools="Bash,PowerShell,Read,Edit,Write,Glob,Grep"
    set -- --tools "$tools" --strict-mcp-config --disable-slash-commands
    [ -f .rip/local.json ] && set -- "$@" --settings .rip/local.json        # the guard: no commit, push, git config or rm -rf
    export RIP_LOCAL=1
    export CLAUDE_CODE_MAX_CONTEXT_TOKENS=${CLAUDE_CODE_MAX_CONTEXT_TOKENS:-65536} CLAUDE_CODE_MAX_OUTPUT_TOKENS=${CLAUDE_CODE_MAX_OUTPUT_TOKENS:-8192}
    ollama launch claude --model "$M" --yes -- "$@" "$go"; rc=$?
    if [ "$rc" -ne 0 ]; then
      echo "RIP: the local window stopped (code $rc). Check the model: bash .rip/rip.sh model"
      [ -t 0 ] && read -r -p "Press Enter to close " _
    fi
    exit "$rc" ;;
  codex)
    cd "$ROOT" || exit 1
    export RIP_LOCAL=1
    exec codex --oss --local-provider ollama -m "$M" -c model_context_window=65536 "$GO" ;;
  model)
    echo "local model: $M"
    if ! command -v ollama >/dev/null 2>&1; then echo "Ollama is not installed: https://ollama.com/download"; exit 0; fi
    if ! have=$(ollama list 2>/dev/null); then echo "Ollama is installed but not running: open the Ollama app (or run: ollama serve), then try again"; exit 0; fi
    w=$(printf '%s' "$M" | tr 'A-Z' 'a-z'); case "$w" in *:*) ;; *) w="$w:latest" ;; esac
    if ! printf '%s\n' "$have" | awk 'NR > 1 { print tolower($1) }' | grep -qx "$w"; then echo "not pulled yet: ollama pull $M"; exit 0; fi
    echo "pulled. Loading it to see where it runs..."
    ollama run "$M" "" </dev/null >/dev/null 2>&1
    p=$(ollama ps 2>/dev/null | awk -v w="$w" 'tolower($1) == w { for (i = 2; i <= NF; i++) if ($i ~ /^(GPU|CPU|CPU\/GPU)$/) { s = $(i-1) " " $i; c = $(i+1) } } END { print s "|" c }')
    on=${p%%|*}; ctx=${p##*|}
    echo "runs on: ${on:-unknown}   context: ${ctx:-unknown}"
    case "$ctx" in
      ''|*[!0-9]*) ;;
      *) if [ "$ctx" -lt 65536 ]; then echo "Ollama's context is $ctx: set it to 64k (see Set it up in the README), restart Ollama, then run this again"; exit 0; fi ;;
    esac
    case "$on" in
      "100% GPU") echo "ready: it fits your GPU with a 64k context" ;;
      "100% CPU") echo "it runs on the CPU only, so it is slow. A GPU or an Apple chip makes it fast" ;;
      *CPU/GPU) echo "part of it runs on the CPU, so it is slower. For speed put the next smaller model on the LOCAL line of RELAY.md" ;;
    esac
    exit 0 ;;
  hook) ;;
  *) echo "usage: bash .rip/rip.sh [claude|codex|mix|model]"; exit 1 ;;
esac

# ---- hook: Claude Code hit its usage limit ----
cat >/dev/null
[ -n "${RIP_LOCAL:-}" ] && exit 0                                                         # already on the local model
case "${ANTHROPIC_BASE_URL:-}" in *localhost*|*127.0.0.1*) exit 0 ;; esac
[ -f "$F" ] || exit 0
now=$(date +%s); last=$(cat "$ROOT/.rip/.fired" 2>/dev/null | tr -dc '0-9')               # one window per limit:
[ -n "$last" ] && [ $(( now - last )) -lt 600 ] && exit 0                                 # a retry within 10 minutes opens nothing
printf '%s\n' "$now" > "$ROOT/.rip/.fired"

# stamp the LAST line of the baton (add it if missing)
L="LAST: Claude Code hit its usage limit at $(date '+%Y-%m-%d %H:%M'). Switched to $M." \
  awk 'BEGIN { l = ENVIRON["L"] } /^LAST:/ && !d { print l; d = 1; next } { print } END { if (!d) print l }' "$F" > "$F.rip-tmp" && mv "$F.rip-tmp" "$F"

# open a new window: the same Claude Code, now on the local model, taking the baton
open_window() {
  if [ -n "${RIP_DRY:-}" ]; then echo "would open: Claude Code on $M in $ROOT"; return 0; fi
  if [ -n "$WIN" ]; then
    w=$(cygpath -w "$ROOT"); w=${w//\'/\'\'}
    powershell.exe -NoProfile -Command "Start-Process powershell -WorkingDirectory '$w' -ArgumentList '-NoExit -ExecutionPolicy Bypass -File .rip\\rip.ps1 claude'" >/dev/null 2>&1 && return 0
    return 1
  fi
  case "$(uname -s)" in
    Darwin)
      osascript -e 'on run argv' -e 'tell application "Terminal" to do script "cd " & quoted form of (item 1 of argv) & " && bash .rip/rip.sh claude"' -e 'tell application "Terminal" to activate' -e 'end run' "$ROOT" >/dev/null 2>&1 && return 0 ;;
    *)
      [ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ] || return 1                               # no desktop here (SSH, server)
      if command -v gnome-terminal >/dev/null 2>&1; then gnome-terminal --working-directory="$ROOT" -- bash .rip/rip.sh claude >/dev/null 2>&1 && return 0; fi
      for t in konsole xfce4-terminal x-terminal-emulator xterm; do
        command -v "$t" >/dev/null 2>&1 && { (cd "$ROOT" && "$t" -e bash .rip/rip.sh claude >/dev/null 2>&1 &); return 0; }
      done ;;
  esac
  return 1
}
if ! open_window; then
  msg="Claude Code hit 100%. Run: bash .rip/rip.sh"
  command -v notify-send >/dev/null 2>&1 && notify-send "RIP usage limits" "$msg"
  command -v osascript >/dev/null 2>&1 && osascript -e "display notification \"$msg\" with title \"RIP usage limits\"" >/dev/null 2>&1
  printf '%s\n' "$msg" >&2
fi
exit 0
