# RIP USAGE LIMITS: the relay alarm (Windows PowerShell).
# Claude Code runs this when a turn ends on a usage limit (hook event StopFailure, matcher rate_limit).
# It stamps the LAST line of RELAY.md with the time and the session log, then tells you who runs next.
# It spends no tokens and starts no agent. Set RELAY_QUIET=1 to skip the notification.

$raw = [Console]::In.ReadToEnd()
$j = $null
try { $j = $raw | ConvertFrom-Json } catch { }

$dir = $env:CLAUDE_PROJECT_DIR
if (-not $dir -and $j -and $j.cwd) { $dir = $j.cwd }
if (-not $dir) { $dir = (Get-Location).Path }
$f = Join-Path $dir 'RELAY.md'
if (-not (Test-Path -LiteralPath $f)) { exit 0 }

$log = 'unknown'
if ($j -and $j.transcript_path) { $log = $j.transcript_path }
$line = "LAST: Claude Code hit its limit at $(Get-Date -Format 'yyyy-MM-dd HH:mm'). Log: $log"
$lines = @([IO.File]::ReadAllLines($f))
$done = $false
$out = New-Object System.Collections.Generic.List[string]
foreach ($l in $lines) { if (-not $done -and $l -match '^LAST:') { $out.Add($line); $done = $true } else { $out.Add($l) } }
if (-not $done) { $out.Add($line) }
[IO.File]::WriteAllLines($f, $out.ToArray(), (New-Object System.Text.UTF8Encoding $false))

# the runner after Claude Code in RUNNERS (wraps around)
$next = 'the next runner'
$r = $lines | Where-Object { $_ -match '^RUNNERS:' } | Select-Object -First 1
if ($r) {
  $names = @(($r -replace '^RUNNERS:\s*', '') -split '[>,]' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
  for ($i = 0; $i -lt $names.Count; $i++) { if ($names[$i] -match 'claude code') { if ($names.Count -gt 1) { $next = $names[($i + 1) % $names.Count] }; break } }
}
$msg = ("Claude Code hit 100%. Baton saved. Next: $next") -replace "['`"]", ''

if (-not $env:RELAY_QUIET) {
  $ps = 'Add-Type -AssemblyName System.Windows.Forms,System.Drawing; $n = New-Object System.Windows.Forms.NotifyIcon; $n.Icon = [System.Drawing.SystemIcons]::Information; $n.Visible = $true; $n.ShowBalloonTip(10000, "RIP usage limits", "' + $msg + '", [System.Windows.Forms.ToolTipIcon]::None); Start-Sleep -Seconds 11; $n.Dispose()'
  Start-Process powershell -WindowStyle Hidden -ArgumentList @('-NoProfile', '-Command', $ps)
}
[Console]::Error.WriteLine($msg)
exit 0
