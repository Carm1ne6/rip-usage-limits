<p align="center"><img src="assets/rip.png" alt="A black granite headstone: R.I.P. Usage limits, killed by the relay. Clawd hands a glowing baton to the Antigravity logo." width="100%"></p>

<h1 align="center">RIP USAGE LIMITS</h1>

<p align="center"><b>Claude Code hits 100%? Antigravity takes the baton mid-task. Then Grok Bot. Then Codex.</b><br>One task. Four plans. No waiting for a reset.</p>

<p align="center"><a href="RELAY-PROMPT.md">The prompt</a> · <a href="#set-it-up">Set it up</a> · <a href="#when-a-runner-hits-100">Take the baton</a> · <a href="#the-runners">The runners</a> · <a href="#faq">FAQ</a></p>

---

Every coding plan has a wall: a 5-hour window, a weekly cap, a quota. You hit it in the middle of a task and the agent stops cold.

**The relay** turns the agents you already pay for into one team. They share one baton file in your project. When a runner hits 100%, the next one opens the same folder, reads the baton and carries on from the same step.

```mermaid
flowchart LR
  CC[Claude Code] -->|"hits 100%"| AG[Antigravity]
  AG -->|"hits 100%"| GB[Grok Bot]
  GB -->|"hits 100%"| CX[Codex]
  B[(RELAY.md)]
  CC -.-> B
  AG -.-> B
  GB -.-> B
  CX -.-> B
```

## Three files

| File | Its job |
|---|---|
| `RELAY.md` | **The baton.** The goal, what's done (with proof), the step in progress, what's next, the changed files, the checks, who ran last. Under 40 lines. |
| `AGENTS.md` | **The rulebook** every runner reads: rewrite the baton after every step, wrap up at an 85% warning, pick up on `take the baton`. |
| `.claude/hooks/relay.sh` | **The alarm.** The second Claude Code stops on a usage limit, it stamps the baton and tells you who runs next. No tokens, no agent, nothing to install. |

## Set it up

**A. One paste.** Copy [RELAY-PROMPT.md](RELAY-PROMPT.md) into the agent you use most. It asks for your runners, writes the three files from your current task, tests the alarm and reports back.

**B. One command.** Clone this repo and point the script at your project:

```bash
# macOS, Linux, Windows with Git Bash
bash install.sh /path/to/your/project
```

```powershell
# Windows PowerShell
powershell -ExecutionPolicy Bypass -File install.ps1 C:\path\to\your\project
```

It keeps everything already in your files. Run it twice and nothing doubles.

## When a runner hits 100%

Open the next one in the same folder and type:

```text
take the baton
```

It reads `RELAY.md`, checks `git status` and `git diff` against it, finishes any half-done step, tells you in 3 lines where it picks up and keeps going.

**Grok Bot** works on your files through your computer (desktop app, Settings > Computer > Your computer), so hand it the folder:

```text
take the baton: read RELAY.md in my project folder on my computer, continue the task & rewrite RELAY.md after every step
```

## The runners

| | Limit | At 100% you see | See it coming | Reads the rules from |
|---|---|---|---|---|
| **Claude Code** | 5-hour session + weekly | "You've hit your session limit" | `/usage` or the statusline | `AGENTS.md` (v2.1.277+) or `@AGENTS.md` in `CLAUDE.md` |
| **Antigravity** | every 5 hours + weekly | "Model quota reached" | `/usage` or Settings > Models | `AGENTS.md` in the workspace |
| **Grok Bot** | weekly usage pool | "you hit your usage limit" | Settings > Usage & billing | `RELAY.md` through your computer |
| **Codex** | 5-hour + weekly | "You've hit your usage limit" | `/status` | `AGENTS.md` |

Claude Code is the one runner that fires an event at the limit (hook `StopFailure`, matcher `rate_limit`), so it gets the alarm. The others keep the baton fresh by rewriting it after every step.

## The baton, two runners in

```text
RUNNERS: Claude Code > Antigravity > Grok Bot > Codex
GOAL: Stripe checkout for the shop
DONE: 1 products API (npm test: 6 pass) · 2 cart · 3 checkout session · 4 webhook (stripe trigger: 200)
NOW: 5 order emails: template done, send hook next
NEXT: 6 tests · 7 deploy
FILES: api/webhook.ts · emails/order.tsx
CHECK: npm test · stripe trigger checkout.session.completed
LAST: Antigravity, 15:47
```

## What's in here

```text
RELAY-PROMPT.md            the one-paste setup
install.sh / install.ps1   the one-command setup
kit/RELAY.md               the empty baton
kit/AGENTS.md              the Relay rules block
kit/hooks/relay.sh         the alarm for macOS, Linux, Windows with Git Bash
kit/hooks/relay.ps1        the alarm for Windows PowerShell
kit/settings.json          the hook entry (settings.windows.json for PowerShell)
```

## FAQ

**Is this allowed?**
Every runner is its own official app on your own login, and they only share files in your project. What gets accounts banned is using one tool's login inside another tool, or sharing one plan between people. The relay does neither.

**What if it stops mid-step?**
Claude Code stamps the baton the moment it stops. Every runner checks the baton against `git diff` before it starts, so a half-done step gets finished first.

**Does the next agent know everything?**
It knows the baton, your files and the last runner's log. The long chat doesn't move over, the work does. That's why the baton gets rewritten after every step.

**I only have two agents.**
Two is a relay. Put both in `RUNNERS` and the second one takes over while the first one's window resets.

**Why not a local model?**
That's [nolimitai.app/limits](https://nolimitai.app/limits): your agent keeps going on a model on your own computer. The relay keeps you on the big ones. Use both.

---

<p align="center">MIT · made by <a href="https://x.com/0xCarnagee">@0xCarnagee</a> · <a href="https://nolimitai.app/limits">nolimitai.app</a></p>
