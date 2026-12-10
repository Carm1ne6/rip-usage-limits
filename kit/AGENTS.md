## RIP USAGE LIMITS
- RELAY.md is the baton. After every finished step, rewrite DONE, NOW, NEXT, FILES, CHECK and LAST. Keep it under 40 lines. Never change the LOCAL line unless I ask.
- DONE lists each finished step with its proof: the command you ran and what it showed. LAST says which agent and model wrote the baton, and when (local time).
- Tag every NEXT step [cloud] or [local]. [local]: bulk edits, tests, docs, scripts and anything a cloud model refuses. [cloud]: architecture, hard bugs and the final review.
- At a usage warning (85% or more of a session or weekly limit), finish the current edit, update RELAY.md and start nothing big.
- "take the baton": read RELAY.md, then run git status and git diff (no git? compare file times). If the files are ahead of the baton, finish that half-done step first. Tell me in 3 lines where you pick up, then do NOW and the NEXT steps in order, any tag.
- "take the baton local": the same, but a cloud agent works next to you. Do only the [local] steps, never touch a file the NOW step is editing, then update RELAY.md and stop.
- Never undo the last runner's work without asking. Keep its style. Never commit, push or delete unless I ask.
