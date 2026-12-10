<p align="center"><img src="assets/rip.png" alt="A black granite headstone: R.I.P. Usage limits, killed by the relay. Clawd hands a glowing baton on." width="100%"></p>

<h1 align="center">RIP USAGE LIMITS</h1>

<p align="center"><b>Your agent hits 100%. It doesn't stop. It goes uncensored.</b><br>Claude Code, Codex, Antigravity & Grok Bot keep working on an uncensored model on your own computer, from the same step.</p>

<p align="center"><a href="PROMPT.md">The prompt</a> · <a href="#set-it-up">Set it up</a> · <a href="#at-100">At 100%</a> · <a href="#the-models">The models</a> · <a href="#the-agents">The agents</a> · <a href="#faq">FAQ</a></p>

---

Every coding plan has a wall: a 5-hour window, a weekly cap, a quota. You hit it in the middle of a task and the agent stops cold.

**RIP USAGE LIMITS** puts an uncensored model on your computer behind the agents you already use. One file, the baton, carries the task across. At 100% the work moves to your local model and keeps going. When your limit resets, it moves back.

## Work, switch, mix

| | |
|---|---|
| **Work** | Your agent as usual. After every step it rewrites `RELAY.md`: the goal, what's done with proof, what's next. |
| **Switch** | At 100% Claude Code opens a new window by itself (on a desktop; over SSH it tells you the command): the same Claude Code, now on your local uncensored model, reading the baton and carrying on. Codex, Antigravity and Grok Bot switch with one command or one line. |
| **Mix** | Run the local model next to the cloud one, any time. The cloud agent tags each step `[cloud]` or `[local]`. The local model takes the `[local]` ones: bulk edits, tests, docs and whatever the cloud model refuses. |

## Set it up

**A. One paste.** Copy [PROMPT.md](PROMPT.md) into the agent you use most. It installs everything, picks your model, tests it and fills the baton from your current task.

**B. One command.** Clone this repo and point the installer at your project:

```bash
# macOS, Linux, Windows with Git Bash
git clone https://github.com/Carm1ne6/rip-usage-limits
bash rip-usage-limits/install.sh /path/to/your/project
```

```powershell
# Windows PowerShell
git clone https://github.com/Carm1ne6/rip-usage-limits
powershell -ExecutionPolicy Bypass -File rip-usage-limits\install.ps1 C:\path\to\your\project
```

It picks the model for your GPU, keeps everything already in your files and never doubles anything. Then, once per computer:

1. Install [Ollama](https://ollama.com/download) 0.40.21 or newer.
2. Set its context to 64k. Windows: `[Environment]::SetEnvironmentVariable('OLLAMA_CONTEXT_LENGTH', '65536', 'User')`, then restart Ollama from the tray. Mac: Ollama in the menu bar, Settings, Context length 64k. Linux: `sudo systemctl edit ollama`, add `Environment="OLLAMA_CONTEXT_LENGTH=65536"` under `[Service]`, then `sudo systemctl restart ollama`.
3. `ollama pull` the model the installer printed, then check it: `bash .rip/rip.sh model` (PowerShell: `powershell -ExecutionPolicy Bypass -File .rip\rip.ps1 model`).

## At 100%

```text
1. Claude Code stops: "You've hit your session limit"
2. The hook stamps RELAY.md and opens a new window
3. Same Claude Code, now on your uncensored model: "take the baton"
4. It checks git diff, says where it picks up, keeps going
```

Limit reset? Type `/exit` in the local window, run plain `claude` and say `take the baton`. The cloud model picks up what the local one did.

Switch by hand any time:

| | macOS · Linux · Git Bash | Windows PowerShell |
|---|---|---|
| Claude Code on your model | `bash .rip/rip.sh` | `powershell -ExecutionPolicy Bypass -File .rip\rip.ps1` |
| Codex on your model | `bash .rip/rip.sh codex` | `powershell -ExecutionPolicy Bypass -File .rip\rip.ps1 codex` |
| Mix: local next to cloud | `bash .rip/rip.sh mix` | `powershell -ExecutionPolicy Bypass -File .rip\rip.ps1 mix` |
| Which model, does it fit | `bash .rip/rip.sh model` | `powershell -ExecutionPolicy Bypass -File .rip\rip.ps1 model` |

## The models

Uncensored builds with the refusals removed that still call tools, so the agent reads files, runs commands and edits code. Checked on Ollama, Dec 10 2026. Speed comes from your GPU's own memory, so the installer reads it and picks for you.

| Your computer | Model | Download | |
|---|---|---|---|
| 8 GB GPU, or no GPU | `huihui_ai/qwen3.5-abliterated:4B` | 3.3 GB | Fast on any GPU. Runs on a CPU too, slowly |
| 12 to 16 GB GPU · Mac with 16 GB | `huihui_ai/qwen3.5-abliterated:9b` | 6.6 GB | Strong tool calling for its size |
| 24 GB GPU · Mac with 32 GB | `huihui_ai/Qwen3.8-abliterated:27b` | 17.7 GB | Dense 27B: a big step up from the 9b |
| 48 GB GPU · Mac with 64 GB · no GPU and 48 GB RAM | `huihui_ai/Qwen4-abliterated` **NEW** | 36.1 GB | Qwen4-35B-A3B, Qwen's newest open model, uncensored build from Dec 9. Only 3B weights work per token, so it stays fast. Tools and vision |

Check yours with `bash .rip/rip.sh model`: **100% GPU** means it fits. Another model? Put its Ollama name on the `LOCAL:` line of `RELAY.md`.

The local window is a slim Claude Code, so a 64k model has room to work: your CLAUDE.md and hooks, the core tools (Bash, Read, Edit, Write, Glob, Grep, and PowerShell on Windows), no MCP servers or skills. And a guard, `.rip/local.json`: whatever the local model decides, Claude Code blocks it from committing, pushing, changing git settings, `rm -rf` and `Remove-Item`.

## The agents

| | At 100% you see | The switch |
|---|---|---|
| **Claude Code** | "You've hit your session limit" | **Automatic.** Its `StopFailure` hook (matcher `rate_limit`) opens the local window |
| **Codex** | "You've hit your usage limit" | `bash .rip/rip.sh codex`: the same Codex in its `--oss` mode on your model |
| **Antigravity** | "Model quota reached" | Its agent can't use local models, so add **Cline** in the Antigravity IDE: API Provider Ollama, your model, context window 65536. Say `take the baton` |
| **Grok Bot** | "you hit your usage limit" | It can't switch models. At 70 to 80% paste [GROK-BOT.md](GROK-BOT.md): it sets up the local agent on your computer while you still have usage |

## The baton, mid-switch

```text
LOCAL: huihui_ai/qwen3.5-abliterated:9b
GOAL: Stripe checkout for the shop
DONE: 1 products API (npm test: 6 pass) · 2 cart · 3 checkout · 4 webhook (stripe: 200)
NOW: 5 order emails: template done, send hook next
NEXT: [local] 6 tests · [cloud] 7 review & deploy
FILES: api/webhook.ts · emails/order.tsx
CHECK: npm test · stripe trigger checkout.session.completed
LAST: Claude Code hit its limit at 15:47, switched to the local model
```

## What's in here

```text
PROMPT.md                  the one-paste setup
GROK-BOT.md                the Grok Bot setup
install.sh / install.ps1   the one-command setup
kit/RELAY.md               the empty baton
kit/AGENTS.md              the rules every agent reads
kit/rip.sh / kit/rip.ps1   the switch: the hook at 100%, claude (default), codex, mix, model
kit/local.json             the guard for the local window: no commit, push, git config, rm -rf or Remove-Item
kit/settings.json          the hook entry (settings.windows.json for PowerShell)
```

## FAQ

**Is it really unlimited?**
On usage, yes. The model runs on your own computer: no meter, nothing to reset. Speed depends on your GPU and RAM.

**Is it as smart as Claude or GPT?**
No. A local model is weaker on hard tasks. That's why the mix keeps `[cloud]` steps on the cloud and gives the local model the rest: fixes, tests, refactors, scripts, docs.

**What does uncensored mean here?**
Community builds with the refusals removed (abliterated). They answer what the original model would refuse. Your agent's own approvals and sandbox still work.

**Does my code leave my computer?**
Not on the local model. Ollama serves it on your machine. Skip any model with a `:cloud` tag, those run on Ollama's servers.

**Is this allowed?**
Every agent stays its own official app on your own login. The switch runs through Ollama's own `ollama launch claude` and Codex's own `--oss` mode. No login is shared or moved.

**No GPU?**
It runs on the CPU, slowly: the first reply can take a few minutes. A GPU or an Apple chip makes it fast.

**Why 64k context?**
Agents send whole files and tool results. Ollama starts most computers at 4k to 32k, which breaks the agent.

**Can the local model wreck my repo?**
The guard stops the risky git commands, `rm -rf` and `Remove-Item` before they run, and every other command still asks you unless you allowed it.

**What if it stops mid-step?**
Every agent checks the baton against `git diff` before it starts, so a half-done step gets finished first.

---

<p align="center">MIT · made by <a href="https://x.com/0xCarnagee">@0xCarnagee</a> · <a href="https://nolimitai.app/limits">nolimitai.app</a></p>
