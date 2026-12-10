# The one-paste setup

Paste this into the agent you use most (Claude Code, Codex or Antigravity), in your project folder. It installs the switch, gets your uncensored model, tests it and fills the baton from your current task. You approve every command.

```text
Set up RIP USAGE LIMITS in this project, so when a usage limit hits 100% I keep working on an uncensored model on this computer.

1. Get the kit: git clone https://github.com/Carm1ne6/rip-usage-limits into a temp folder (no git? download https://github.com/Carm1ne6/rip-usage-limits/archive/refs/heads/main.zip and unzip it). Run its installer on this project folder. Windows PowerShell: powershell -ExecutionPolicy Bypass -File <kit>\install.ps1 <this folder>. Everywhere else: bash <kit>/install.sh <this folder>. Show me what it printed.
2. Run ollama --version. Missing or older than 0.40.21? Ask me first, then install or update it. Windows: irm https://ollama.com/install.ps1 | iex. Mac and Linux: give me curl -fsSL https://ollama.com/install.sh | sh to run myself.
3. Set Ollama's context to 64k. Windows: run [Environment]::SetEnvironmentVariable('OLLAMA_CONTEXT_LENGTH', '65536', 'User'), then ask me to quit Ollama from the taskbar tray and open it again. Mac: ask me to set Context length to 64k in Ollama's menu bar Settings. Linux: give me the sudo systemctl edit lines to run myself. Wait for my OK.
4. Pull the model on the LOCAL line of RELAY.md: ollama pull <model>. Tell me its download size first.
5. Check it: bash .rip/rip.sh model (Windows PowerShell: powershell -ExecutionPolicy Bypass -File .rip\rip.ps1 model). Tell me where it runs. Not 100% GPU? Tell me and offer the next smaller model from the README. If the claude command exists, test it: ollama launch claude --model <model> --yes -- -p "what files are in this folder?" Show me the answer.
6. Fill RELAY.md from our current task: GOAL, DONE with proof, NOW, NEXT with every step tagged [cloud] or [local], FILES, CHECK, LAST. Keep the LOCAL line.
7. Report in 4 lines: the model and where it runs, the test result, what happens at 100%, and the mix command.
```

Rather do it by hand? See [Set it up](README.md#set-it-up). Using Grok Bot? See [GROK-BOT.md](GROK-BOT.md).
