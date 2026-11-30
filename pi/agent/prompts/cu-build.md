---
description: "Build, verify and ship a planned ClickUp task. Usage: /cu-build <task-id>"
---
Implement ClickUp task $1 from the approved plan in `.pi/plans/CU-$1.md`.

1. Read the plan, `git status` and the current branch. You should be on
   `CU-$1-...`. If you aren't, or the plan file is missing, stop and ask me.
   The plan's `Base branch:` line names the branch this work started from.
   If the line is missing, ask me which branch that was. Don't assume main.
2. Put the plan steps in the todo list. For each step: implement it, run the
   relevant tests, fix what pi-lens reports, then commit with `#$1` in the
   message.
3. When every step is done, run the repo's full test and lint commands from
   AGENTS.md and report the results.
4. Run the reviewer subagent on the full diff against the base branch in fresh
   context. Fix blockers and re-review. Stop after 3 review rounds and report
   what's left.
5. Stop and ask me to review the diff with `/plannotator-review`. Say which
   branch the PR will target (the base branch, unless I name another). Apply
   my feedback, then ask again until I approve.
6. After I approve: push the branch and open a PR with
   `gh pr create --base <base branch>` (format in AGENTS.md). Then comment
   on the ClickUp task with the PR link and a 3-line summary. Don't change
   the task status.
