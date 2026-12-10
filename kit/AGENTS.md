## Relay
- RELAY.md is the baton. After every finished step, rewrite DONE, NOW, NEXT, FILES, CHECK and LAST. Keep it under 40 lines, in this order: RUNNERS, GOAL, DONE, NOW, NEXT, FILES, CHECK, LAST.
- DONE lists each finished step with its proof: the command you ran and what it showed. LAST says which agent wrote the baton and when (local time).
- At a usage warning (85% or more of a session or weekly limit), finish the current edit, update RELAY.md and start nothing big.
- When I say "take the baton": read RELAY.md, then run git status and git diff (no git? compare file times). If the files are ahead of the baton, finish that half-done step first. If LAST names a log file, read its last 200 lines. Tell me in 3 lines where you pick up, then continue from NEXT.
- Never undo the last runner's work without asking. Keep its style. Never commit, push or delete unless I ask.
