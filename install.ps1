# RIP USAGE LIMITS: puts the relay into a project (Windows PowerShell).
#   powershell -ExecutionPolicy Bypass -File install.ps1 [your project folder, default: the current folder]
# Keeps everything already in your files. Safe to run twice: nothing doubles.
param([string]$Target = '.')
$ErrorActionPreference = 'Stop'
$Kit = Join-Path $PSScriptRoot 'kit'
$T = (Resolve-Path -LiteralPath $Target).Path
$utf8 = New-Object System.Text.UTF8Encoding $false
function Read-Text($p) { [IO.File]::ReadAllText($p) }
function Write-Text($p, $t) { [IO.File]::WriteAllText($p, $t, $utf8) }
function Say($m) { Write-Host "  $m" }
Write-Host "RIP USAGE LIMITS: setting up the relay in $T"

# 1. the baton
$f = Join-Path $T 'RELAY.md'
if (Test-Path -LiteralPath $f) { Say 'RELAY.md      already there, kept' }
else { Write-Text $f (Read-Text (Join-Path $Kit 'RELAY.md')); Say 'RELAY.md      created' }

# 2. the rules every runner reads
$f = Join-Path $T 'AGENTS.md'
$old = ''
if (Test-Path -LiteralPath $f) { $old = Read-Text $f }
if ($old -match '(?m)^## Relay') { Say 'AGENTS.md     Relay block already there' }
else {
  if ($old.Length -gt 0) { if (-not $old.EndsWith("`n")) { $old += "`n" }; $old += "`n" }
  Write-Text $f ($old + (Read-Text (Join-Path $Kit 'AGENTS.md'))); Say 'AGENTS.md     Relay block added'
}

# 3. Claude Code reads AGENTS.md through CLAUDE.md (works on every version)
$f = Join-Path $T 'CLAUDE.md'
if (Test-Path -LiteralPath $f) {
  $old = Read-Text $f
  if ($old -match '(?m)^@AGENTS\.md') { Say 'CLAUDE.md     already imports AGENTS.md' }
  else { Write-Text $f ("@AGENTS.md`n`n" + $old); Say 'CLAUDE.md     @AGENTS.md added on top' }
} else { Write-Text $f "@AGENTS.md`n"; Say 'CLAUDE.md     created: @AGENTS.md' }

# 4. the alarm (Claude Code is the one runner with an event at the limit). "shell": "powershell" runs it the same with or without Git Bash
$h = Join-Path $T '.claude\hooks'
New-Item -ItemType Directory -Force -Path $h | Out-Null
Copy-Item -LiteralPath (Join-Path $Kit 'hooks\relay.ps1') -Destination (Join-Path $h 'relay.ps1') -Force
$s = Join-Path $T '.claude\settings.json'
$add = @((Read-Text (Join-Path $Kit 'settings.windows.json') | ConvertFrom-Json).hooks.StopFailure)
if ((Test-Path -LiteralPath $s) -and ((Read-Text $s) -match 'relay\.ps1')) { Say 'settings.json alarm already there' }
elseif (-not (Test-Path -LiteralPath $s)) { Write-Text $s (Read-Text (Join-Path $Kit 'settings.windows.json')); Say 'settings.json created with the alarm' }
else {
  $j = Read-Text $s | ConvertFrom-Json
  if (-not $j) { $j = New-Object psobject }
  if (-not ($j.PSObject.Properties.Name -contains 'hooks')) { $j | Add-Member -NotePropertyName hooks -NotePropertyValue (New-Object psobject) }
  $cur = @()
  if ($j.hooks.PSObject.Properties.Name -contains 'StopFailure') { $cur = @($j.hooks.StopFailure) }
  $j.hooks | Add-Member -NotePropertyName StopFailure -NotePropertyValue ([object[]]($cur + $add)) -Force
  Write-Text $s ($j | ConvertTo-Json -Depth 32)
  Say 'settings.json alarm added, the rest kept'
}

Write-Host ''
Write-Host 'Relay ready. When an agent hits 100%, open the next one in this folder and say: take the baton'
