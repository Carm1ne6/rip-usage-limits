# RIP USAGE LIMITS: puts your agent on the uncensored model on this computer (Windows PowerShell).
#   powershell -ExecutionPolicy Bypass -File .rip\rip.ps1          Claude Code on the local model. It takes the baton and keeps going
#   powershell -ExecutionPolicy Bypass -File .rip\rip.ps1 codex    Codex on the local model. It takes the baton and keeps going
#   powershell -ExecutionPolicy Bypass -File .rip\rip.ps1 mix      Claude Code on the local model next to your cloud agent. It does the [local] steps
#   powershell -ExecutionPolicy Bypass -File .rip\rip.ps1 model    Shows the local model, whether Ollama has it and whether it fits your GPU
#   hook   Claude Code runs this when a turn ends on a usage limit (StopFailure, rate_limit).
#          It stamps the baton and opens a new window with Claude Code on the local model
# The model is the LOCAL line of RELAY.md (or RIP_MODEL). It spends no cloud tokens.
param([string]$Mode = 'claude')

$Root = Split-Path -Parent $PSScriptRoot
$F = Join-Path $Root 'RELAY.md'
$M = $null
if (Test-Path -LiteralPath $F) {
  $l = [IO.File]::ReadAllLines($F) | Where-Object { $_ -match '^LOCAL:' } | Select-Object -First 1
  if ($l) { $M = ($l -replace '^LOCAL:\s*', '').Trim() }
}
if ($env:RIP_MODEL) { $M = $env:RIP_MODEL }
if (-not $M) { $M = 'huihui_ai/qwen3.5-abliterated:9b' }

$Go = "Take the baton. Read RELAY.md, then run git status and git diff. Finish the NOW step first (the files may be ahead of the baton), then do the NEXT steps in order. After every finished step rewrite RELAY.md in its own format, one line per key: move the step to DONE with its proof, set NOW and NEXT, and set LAST to you, $M and the time. When NEXT is empty, stop and say what you did. Never commit or push."
$GoMix = 'Take the baton local. A cloud agent works next to you. Read RELAY.md. Do only the NEXT steps tagged [local], one at a time, and never edit a file the NOW step is working on. After each one, move it to DONE in RELAY.md with its proof. Stop when no [local] step is left. Never commit or push.'

switch ($Mode) {
  { $_ -eq 'claude' -or $_ -eq 'mix' } {
    Set-Location -LiteralPath $Root
    $go = $Go; if ($Mode -eq 'mix') { $go = $GoMix }
    # a slim Claude Code for a 64k model: the core tools only, no MCP servers or skills, a small output reserve
    $env:RIP_LOCAL = '1'
    if (-not $env:CLAUDE_CODE_MAX_CONTEXT_TOKENS) { $env:CLAUDE_CODE_MAX_CONTEXT_TOKENS = '65536' }
    if (-not $env:CLAUDE_CODE_MAX_OUTPUT_TOKENS) { $env:CLAUDE_CODE_MAX_OUTPUT_TOKENS = '8192' }
    $a = @('--tools', 'Bash,PowerShell,Read,Edit,Write,Glob,Grep', '--strict-mcp-config', '--disable-slash-commands')
    if (Test-Path -LiteralPath '.rip\local.json') { $a += @('--settings', '.rip/local.json') }   # the guard: no commit, push, git config or Remove-Item
    & ollama launch claude --model $M --yes '--' @a $go
    $rc = $LASTEXITCODE
    if ($rc -ne 0) { "RIP: the local window stopped (code $rc). Check the model: powershell -ExecutionPolicy Bypass -File .rip\rip.ps1 model" }
    exit $rc
  }
  'codex' {
    Set-Location -LiteralPath $Root
    $env:RIP_LOCAL = '1'
    & codex --oss --local-provider ollama -m $M -c model_context_window=65536 $Go
    exit $LASTEXITCODE
  }
  'model' {
    "local model: $M"
    if (-not (Get-Command ollama -ErrorAction SilentlyContinue)) { 'Ollama is not installed: https://ollama.com/download'; exit 0 }
    $list = @(ollama list 2>$null)
    if ($LASTEXITCODE -ne 0) { 'Ollama is installed but not running: open the Ollama app from the Start menu, then try again'; exit 0 }
    $w = $M.ToLower(); if ($w -notmatch ':') { $w += ':latest' }
    if (@($list | Select-Object -Skip 1 | ForEach-Object { ($_ -split '\s+')[0].ToLower() }) -notcontains $w) { "not pulled yet: ollama pull $M"; exit 0 }
    'pulled. Loading it to see where it runs...'
    $h = 'http://127.0.0.1:11434'
    if ($env:OLLAMA_HOST) { $h = $env:OLLAMA_HOST -replace '0\.0\.0\.0', '127.0.0.1'; if ($h -notmatch '^https?://') { $h = "http://$h" } }
    try { Invoke-RestMethod -Method Post -Uri "$h/api/generate" -Body (@{ model = $M } | ConvertTo-Json) -ContentType 'application/json' -TimeoutSec 600 | Out-Null } catch { }
    $on = 'unknown'; $ctx = ''
    foreach ($row in @(ollama ps 2>$null | Select-Object -Skip 1)) {
      $c = @($row -split '\s+' | Where-Object { $_ })
      if ($c.Count -gt 0 -and $c[0].ToLower() -eq $w) {
        for ($i = 1; $i -lt $c.Count; $i++) { if ($c[$i] -match '^(GPU|CPU|CPU/GPU)$') { $on = $c[$i - 1] + ' ' + $c[$i]; if ($i + 1 -lt $c.Count) { $ctx = $c[$i + 1] } } }
      }
    }
    "runs on: $on   context: $ctx"
    if ($ctx -match '^\d+$' -and [int]$ctx -lt 65536) { "Ollama's context is ${ctx}: set it to 64k (see Set it up in the README), restart Ollama, then run this again"; exit 0 }
    if ($on -eq '100% GPU') { 'ready: it fits your GPU with a 64k context' }
    elseif ($on -eq '100% CPU') { 'it runs on the CPU only, so it is slow. A GPU makes it fast' }
    elseif ($on -like '*CPU/GPU') { 'part of it runs on the CPU, so it is slower. For speed put the next smaller model on the LOCAL line of RELAY.md' }
    exit 0
  }
  'hook' { }
  default { 'usage: powershell -ExecutionPolicy Bypass -File .rip\rip.ps1 [claude|codex|mix|model]'; exit 1 }
}

# ---- hook: Claude Code hit its usage limit ----
[void][Console]::In.ReadToEnd()
if ($env:RIP_LOCAL -or ($env:ANTHROPIC_BASE_URL -match 'localhost|127\.0\.0\.1')) { exit 0 }   # already on the local model
if (-not (Test-Path -LiteralPath $F)) { exit 0 }
$now = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()                                              # one window per limit:
$fired = Join-Path $PSScriptRoot '.fired'                                                        # a retry within 10 minutes opens nothing
$last = 0
if (Test-Path -LiteralPath $fired) { [void][long]::TryParse(([IO.File]::ReadAllText($fired)).Trim(), [ref]$last) }
if ($last -gt 0 -and ($now - $last) -lt 600) { exit 0 }
[IO.File]::WriteAllText($fired, "$now`n")

# stamp the LAST line of the baton (add it if missing)
$line = "LAST: Claude Code hit its usage limit at $(Get-Date -Format 'yyyy-MM-dd HH:mm'). Switched to $M."
$out = New-Object System.Collections.Generic.List[string]
$done = $false
foreach ($x in [IO.File]::ReadAllLines($F)) { if (-not $done -and $x -match '^LAST:') { $out.Add($line); $done = $true } else { $out.Add($x) } }
if (-not $done) { $out.Add($line) }
[IO.File]::WriteAllLines($F, $out.ToArray(), (New-Object System.Text.UTF8Encoding $false))

# open a new window: the same Claude Code, now on the local model, taking the baton
if ($env:RIP_DRY) { "would open: Claude Code on $M in $Root"; exit 0 }
Start-Process powershell -WorkingDirectory $Root -ArgumentList '-NoExit -ExecutionPolicy Bypass -File .rip\rip.ps1 claude'
exit 0
