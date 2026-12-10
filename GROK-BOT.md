# Grok Bot

Grok Bot can't switch its own model, and at 100% it stops replying. So while you still have usage, it sets up a local uncensored agent on your computer, copies your work there and leaves the baton. At 100% you open that agent and keep going.

1. **Check Execution on this computer.** Grok Bot desktop app: Settings, Computer, Your computer, **Execution on this computer: Ask every time** (the default). On the first card pick **Allow once**. Do this at 70 to 80%, because setup steps spend usage too.
2. **Paste this into Grok Bot.** You approve each command.

```text
<task>
My Grok Bot usage will hit 100% soon. While I still have usage, set up a local uncensored agent on THIS computer (Execution on this computer), so I can keep working when the limit lands.
</task>

<steps>
1. Check my OS, RAM and GPU. Tell me what you found in one line.
2. Install or update Ollama (0.40.21 or newer). Windows: irm https://ollama.com/install.ps1 | iex  Mac: don't run the installer yourself, it asks for my password. Give me this to run in Terminal and wait for my OK: curl -fsSL https://ollama.com/install.sh | sh
3. Install Claude Code. Windows: irm https://claude.ai/install.ps1 | iex  Mac: curl -fsSL https://claude.ai/install.sh | bash
4. Set Ollama's context to 64k. Windows: run [Environment]::SetEnvironmentVariable('OLLAMA_CONTEXT_LENGTH', '65536', 'User') then ask me to quit Ollama in the taskbar tray and open it again. Mac: tell me to drag Context length to 64k in Ollama Settings. Wait for my OK.
5. Make a folder on this computer for my current work (ask me where). Copy into it the files from your cloud computer that I need to keep going. If you copy a RELAY.md, delete its LOCAL line first, so the installer picks a model for this computer.
6. Download https://github.com/Carm1ne6/rip-usage-limits/archive/refs/heads/main.zip, unzip it to a temp folder and run its installer on my folder. It picks the uncensored model for this computer's GPU. Windows: powershell -ExecutionPolicy Bypass -File <kit>\install.ps1 <folder>  Mac: bash <kit>/install.sh <folder>
7. Pull the model on the LOCAL line of RELAY.md in my folder: ollama pull <model>. Tell me its download size first.
8. Check it. Windows: powershell -ExecutionPolicy Bypass -File <folder>\.rip\rip.ps1 model  Mac: bash <folder>/.rip/rip.sh model  Tell me where it runs.
9. Fill RELAY.md in my folder: the goal, what is done, the files that matter, the next steps. Keep its LOCAL line.
10. End with the folder path and the one command I run there at 100%. Windows: powershell -ExecutionPolicy Bypass -File .rip\rip.ps1  Mac: bash .rip/rip.sh
</steps>

<rules>
One command per approval card. On Windows run commands in PowerShell. If a tool you just installed is not found, call it by its full path. Never use sudo: if a step needs it, give me the command to run myself.
</rules>
```

3. **At 100%,** open a terminal in that folder and run the command the Bot gave you. Claude Code starts on your local model and takes the baton.
4. **Usage back?** Tell Grok Bot: **Read RELAY.md in that folder and copy back what changed.**
