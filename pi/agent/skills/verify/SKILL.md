---
name: verify
description: Prove a change works before calling it done. Use after implementing a plan step and before any commit, PR or "done" message.
---
# Verify

1. Read the repo AGENTS.md for its lint, test and smoke commands. If they are
   missing, ask the user and offer to add them.
2. Run them in this order and keep the exact command plus the last lines of output:
   - lint and type check
   - unit tests for the files you touched, then the full CPU-safe suite
   - the smoke test
3. For a behaviour change, show before and after: run the same command on main
   in a temporary worktree and on this branch, then compare.
4. If anything fails, fix it and start again from step 2. After 3 failed
   rounds, stop and report.
5. Never start GPU jobs, large downloads or calls to production endpoints to
   verify. Ask instead.
6. Finish with a table: check, command, result. Without that table the task
   is not done.
