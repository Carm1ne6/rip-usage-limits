#!/usr/bin/env bash
# RIP USAGE LIMITS: the relay alarm.
# Claude Code runs this when a turn ends on a usage limit (hook event StopFailure, matcher rate_limit).
# It stamps the LAST line of RELAY.md with the time and the session log, then tells you who runs next.
# It spends no tokens and starts no agent. Works on macOS, Linux and Windows (Git Bash). Set RELAY_QUIET=1 to skip the notification.

in=$(cat)
# one string field of the hook JSON, unescaped (no jq needed)
field() { printf '%s' "$in" | tr -d '\r\n' | sed -E -n "s/.*\"$1\"[[:space:]]*:[[:space:]]*\"(([^\"\\\\]|\\\\.)*)\".*/\\1/p" | sed -E 's/\\\\/\\/g; s/\\"/"/g'; }

dir=${CLAUDE_PROJECT_DIR:-$(field cwd)}
[ -n "$dir" ] || dir=$PWD
f="$dir/RELAY.md"
[ -f "$f" ] || exit 0

log=$(field transcript_path)
line="LAST: Claude Code hit its limit at $(date '+%Y-%m-%d %H:%M'). Log: ${log:-unknown}"
L="$line" awk 'BEGIN { l = ENVIRON["L"] } /^LAST:/ && !d { print l; d = 1; next } { print } END { if (!d) print l }' "$f" > "$f.relay-tmp" && mv "$f.relay-tmp" "$f"

# the runner after Claude Code in RUNNERS (wraps around)
next=$(sed -n -E 's/^RUNNERS:[[:space:]]*//p' "$f" | head -n 1 | tr '>,' '\n\n' | sed -E 's/^[[:space:]]+//; s/[[:space:]]+$//' | awk 'NF { n[++c] = $0 } END { for (i = 1; i <= c; i++) if (tolower(n[i]) ~ /claude code/) { if (c > 1) print n[i % c + 1]; exit } }')
msg="Claude Code hit 100%. Baton saved. Next: ${next:-the next runner}"
msg=${msg//\'/}; msg=${msg//\"/}

if [ -z "${RELAY_QUIET:-}" ]; then
  if command -v osascript >/dev/null 2>&1; then
    osascript -e "display notification \"$msg\" with title \"RIP usage limits\" sound name \"Glass\"" >/dev/null 2>&1
  elif command -v notify-send >/dev/null 2>&1; then
    notify-send "RIP usage limits" "$msg" >/dev/null 2>&1
  elif command -v powershell.exe >/dev/null 2>&1; then
    ps='Add-Type -AssemblyName System.Windows.Forms,System.Drawing; $n = New-Object System.Windows.Forms.NotifyIcon; $n.Icon = [System.Drawing.SystemIcons]::Information; $n.Visible = $true; $n.ShowBalloonTip(10000, "RIP usage limits", "'"$msg"'", [System.Windows.Forms.ToolTipIcon]::None); Start-Sleep -Seconds 11; $n.Dispose()'
    (powershell.exe -NoProfile -WindowStyle Hidden -Command "$ps" >/dev/null 2>&1 &)
  fi
fi
printf '%s\n' "$msg" >&2
exit 0
