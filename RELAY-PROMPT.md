# The relay setup prompt

Paste this into the agent you use most (Claude Code, Antigravity or Codex) in your project folder. It asks which agents you run, writes the baton, the rules and the alarm from your current task, tests the alarm and reports back. Nothing to install.

```text
Set up THE RELAY in this project. When one coding agent hits its plan's usage limit, the next one picks up the same task from files on disk. Work in the current project folder only and ask me before you touch anything outside it.

1. ASK
Ask me, then wait for my answer:
- which agents I use, in the order they should take over (default: Claude Code, Antigravity, Grok Bot, Codex)
- my OS, if you can't tell

2. THE BATON
Create RELAY.md in the project root. Keep it under 40 lines:
RUNNERS: the order from step 1, names joined by " > "
GOAL: what we are building, one line
DONE: finished steps, each with its proof (the command you ran and what it showed)
NOW: the step in progress and how far it got
NEXT: the remaining steps, in order
FILES: files changed since the last commit
CHECK: the commands that prove it works
LAST: which agent wrote this and when (my local time)
Fill it from our current task. No task yet? Leave GOAL empty.

3. THE RULES
Add this block to AGENTS.md in the project root. Create the file if it's missing and keep everything already in it:

## Relay
- RELAY.md is the baton. After every finished step, rewrite DONE, NOW, NEXT, FILES, CHECK and LAST.
- At a usage warning (85% or more of a session or weekly limit), finish the current edit, update RELAY.md and start nothing big.
- When I say "take the baton": read RELAY.md, then run git status and git diff (no git? compare file times). If the files are ahead of the baton, finish that half-done step first. If LAST names a log file, read its last 200 lines. Tell me in 3 lines where you pick up, then continue from NEXT.
- Never undo the last runner's work without asking. Keep its style. Never commit, push or delete unless I ask.

Then make every runner read it:
- Claude Code reads AGENTS.md on its own (v2.1.277 or later) only when the project has no CLAUDE.md. If there is a CLAUDE.md, add the line @AGENTS.md at its top.
- Antigravity and Codex read AGENTS.md from the project root. Nothing to add.
- Grok Bot needs nothing here. It reads RELAY.md through my computer (desktop app, Settings > Computer > Your computer) when I hand it the baton.

4. THE ALARM (Claude Code only)
Claude Code runs a StopFailure hook when a turn ends on a usage limit, with the matcher rate_limit. The hook gets the JSON with cwd and transcript_path on stdin and CLAUDE_PROJECT_DIR in its environment. Merge this into .claude/settings.json in the project and keep what's there:
- macOS, Linux, Windows with Git Bash: {"hooks": {"StopFailure": [{"matcher": "rate_limit", "hooks": [{"type": "command", "command": "bash \"$CLAUDE_PROJECT_DIR/.claude/hooks/relay.sh\""}]}]}}
- Windows without Git Bash: the same entry with "shell": "powershell" and the command powershell -NoProfile -ExecutionPolicy Bypass -File "$env:CLAUDE_PROJECT_DIR\.claude\hooks\relay.ps1"
Write that script (.claude/hooks/relay.sh, executable, or relay.ps1). It must:
- read the hook JSON from stdin and take cwd and transcript_path from it
- replace the LAST line of RELAY.md (add it if missing) with: "LAST: Claude Code hit its limit at <local time>. Log: <transcript_path>"
- show a notification with nothing to install (macOS osascript, Linux notify-send, Windows a balloon tip): "Claude Code hit 100%. Baton saved. Next: <the runner after Claude Code in RUNNERS>"
- spend no tokens and start no agent on its own
Test it once: pipe {"cwd": "<this project>", "transcript_path": "test"} into it, show me the LAST line it wrote, then put the old LAST line back.

5. REPORT
Show me RELAY.md, the Relay block and the hook in 12 lines at most. End with:
"Relay ready. When an agent hits 100%, open the next one in this folder and say: take the baton"
```

Rather run a script? See [Set it up](README.md#set-it-up).
