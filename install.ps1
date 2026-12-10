# RIP USAGE LIMITS: sets up the switch in a project (Windows PowerShell).
#   powershell -ExecutionPolicy Bypass -File install.ps1 [your project folder, default: the current folder]
# Picks the uncensored model for your GPU (or set RIP_MODEL). Keeps everything already in your files. Safe to run twice.
param([string]$Target = '.')
$ErrorActionPreference = 'Stop'
$Kit = Join-Path $PSScriptRoot 'kit'
$T = (Resolve-Path -LiteralPath $Target).Path
$utf8 = New-Object System.Text.UTF8Encoding $false
function Read-Text($p) { [IO.File]::ReadAllText($p) }
function Write-Text($p, $t) { [IO.File]::WriteAllText($p, $t, $utf8) }
function Say($m) { Write-Host "  $m" }

# the model for this computer: the strongest uncensored build with tool calling that runs fast here.
# Speed comes from the GPU's own memory (VRAM), read from the display drivers (any GPU maker) or nvidia-smi.
$RAM = [int][Math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB)
$VRAM = 0
Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\0*' -ErrorAction SilentlyContinue | ForEach-Object {
  $p = $_.'HardwareInformation.qwMemorySize'
  try { if ($p -is [byte[]]) { $p = [BitConverter]::ToUInt64($p, 0) }; $v = [int][Math]::Floor([uint64]$p / 1GB) } catch { $v = 0 }
  if ($v -gt $VRAM) { $VRAM = $v }
}
if (Get-Command nvidia-smi -ErrorAction SilentlyContinue) {
  $smi = @(& { $ErrorActionPreference = 'Continue'; nvidia-smi --query-gpu=memory.total --format=csv,noheader,nounits 2>$null })
  foreach ($n in $smi) { if ("$n".Trim() -match '^\d+$') { $v = [int][Math]::Floor([int]"$n".Trim() / 1024); if ($v -gt $VRAM) { $VRAM = $v } } }
}
$Q4B = 'huihui_ai/qwen3.5-abliterated:4B'; $Q9 = 'huihui_ai/qwen3.5-abliterated:9b'; $Q27 = 'huihui_ai/Qwen3.8-abliterated:27b'; $Q4 = 'huihui_ai/Qwen4-abliterated'
if ($VRAM -ge 6) {
  $HW = "$VRAM GB GPU"
  if ($VRAM -ge 40) { $Pick = $Q4 } elseif ($VRAM -ge 22) { $Pick = $Q27 } elseif ($VRAM -ge 11) { $Pick = $Q9 } else { $Pick = $Q4B }
} else {
  $HW = "no GPU, $RAM GB RAM"   # on the CPU, Qwen4 with 3B active weights runs about as fast as a 4B model, if the RAM holds it
  if ($RAM -ge 48) { $Pick = $Q4 } else { $Pick = $Q4B }
}
if ($env:RIP_MODEL) { $Pick = $env:RIP_MODEL }
Write-Host "RIP USAGE LIMITS: setting up $T ($HW)"

# 1. the baton, with the local model on its LOCAL line
$f = Join-Path $T 'RELAY.md'
if (-not (Test-Path -LiteralPath $f)) {
  Write-Text $f ((Read-Text (Join-Path $Kit 'RELAY.md')) -replace '(?m)^LOCAL:.*$', "LOCAL: $Pick"); Say "RELAY.md      created, LOCAL: $Pick"
} else {
  $lines = [IO.File]::ReadAllLines($f)
  $l = $lines | Where-Object { $_ -match '^LOCAL:' } | Select-Object -First 1
  $had = ''; if ($l) { $had = ($l -replace '^LOCAL:\s*', '').Trim() }
  if ($had) { $Pick = $had; Say "RELAY.md      already there, LOCAL: $Pick kept (to change it, edit that line)" }
  elseif ($l) { [IO.File]::WriteAllLines($f, [string[]]@($lines | ForEach-Object { if ($_ -match '^LOCAL:') { "LOCAL: $Pick" } else { $_ } }), $utf8); Say "RELAY.md      LOCAL: $Pick filled in" }
  elseif ($lines.Count -eq 0) { Write-Text $f "LOCAL: $Pick`n"; Say "RELAY.md      LOCAL: $Pick added" }
  else { [IO.File]::WriteAllLines($f, [string[]](@($lines[0], "LOCAL: $Pick") + @($lines | Select-Object -Skip 1)), $utf8); Say "RELAY.md      LOCAL: $Pick added" }
}

# 2. the rules every agent reads
$f = Join-Path $T 'AGENTS.md'
$old = ''
if (Test-Path -LiteralPath $f) { $old = Read-Text $f }
if ($old -match '(?m)^## RIP USAGE LIMITS') { Say 'AGENTS.md     rules already there' }
else {
  if ($old.Length -gt 0) { if (-not $old.EndsWith("`n")) { $old += "`n" }; $old += "`n" }
  Write-Text $f ($old + (Read-Text (Join-Path $Kit 'AGENTS.md'))); Say 'AGENTS.md     rules added'
}

# 3. Claude Code reads AGENTS.md through CLAUDE.md (on the cloud and on the local model)
$f = Join-Path $T 'CLAUDE.md'
if ((Test-Path -LiteralPath $f) -and (Get-Item -LiteralPath $f).LinkType) { Say 'CLAUDE.md     is a link, left as it is. Make sure it reaches AGENTS.md' }
elseif (Test-Path -LiteralPath $f) {
  $old = Read-Text $f
  if ($old -match '(?m)^@AGENTS\.md') { Say 'CLAUDE.md     already imports AGENTS.md' }
  else { Write-Text $f ("@AGENTS.md`n`n" + $old); Say 'CLAUDE.md     @AGENTS.md added on top' }
} else { Write-Text $f "@AGENTS.md`n"; Say 'CLAUDE.md     created: @AGENTS.md' }

# 4. the switch: .rip\rip.ps1 (and rip.sh for bash)
$r = Join-Path $T '.rip'
New-Item -ItemType Directory -Force -Path $r | Out-Null
foreach ($n in 'rip.ps1', 'rip.sh', 'local.json') { Copy-Item -LiteralPath (Join-Path $Kit $n) -Destination (Join-Path $r $n) -Force }
Write-Text (Join-Path $r '.gitignore') ".fired`n"
Say '.rip\         rip.ps1 + rip.sh + local.json (the guard)'

# 5. the alarm: Claude Code's StopFailure hook (matcher rate_limit) runs the switch at 100%. "shell": "powershell" works with or without Git Bash
New-Item -ItemType Directory -Force -Path (Join-Path $T '.claude') | Out-Null
$s = Join-Path $T '.claude\settings.json'
$add = @((Read-Text (Join-Path $Kit 'settings.windows.json') | ConvertFrom-Json).hooks.StopFailure)
if ((Test-Path -LiteralPath $s) -and ((Read-Text $s) -match '\.rip[\\/]+rip\.(ps1|sh)')) { Say 'settings.json switch already there' }
elseif (-not (Test-Path -LiteralPath $s)) { Write-Text $s (Read-Text (Join-Path $Kit 'settings.windows.json')); Say 'settings.json created with the switch' }
else {
  $j = Read-Text $s | ConvertFrom-Json
  if (-not $j) { $j = New-Object psobject }
  if (-not ($j.PSObject.Properties.Name -contains 'hooks')) { $j | Add-Member -NotePropertyName hooks -NotePropertyValue (New-Object psobject) }
  $cur = @()
  if ($j.hooks.PSObject.Properties.Name -contains 'StopFailure') { $cur = @($j.hooks.StopFailure) }
  $j.hooks | Add-Member -NotePropertyName StopFailure -NotePropertyValue ([object[]]($cur + $add)) -Force
  Write-Text $s ($j | ConvertTo-Json -Depth 32)
  Say 'settings.json switch added, the rest kept'
}

# 6. what is left on this computer
Write-Host ''
if (-not (Get-Command ollama -ErrorAction SilentlyContinue)) {
  Write-Host "Next: install Ollama (irm https://ollama.com/install.ps1 | iex), set its context to 64k, then: ollama pull $Pick and check it: powershell -ExecutionPolicy Bypass -File .rip\rip.ps1 model"
} else {
  $want = $Pick.ToLower(); if ($want -notmatch ':') { $want += ':latest' }
  $have = @(& { $ErrorActionPreference = 'Continue'; ollama list 2>$null } | Select-Object -Skip 1 | ForEach-Object { ($_ -split '\s+')[0].ToLower() })
  if ($have -contains $want) { Write-Host "Ollama has $Pick. Set its context to 64k if you haven't, then check it: powershell -ExecutionPolicy Bypass -File .rip\rip.ps1 model" }
  else { Write-Host "Next: set Ollama's context to 64k, then: ollama pull $Pick and check it: powershell -ExecutionPolicy Bypass -File .rip\rip.ps1 model" }
}
Write-Host 'Ready. At 100% Claude Code opens the local window by itself. Codex: powershell -ExecutionPolicy Bypass -File .rip\rip.ps1 codex'
