---
description: "Take a ClickUp task from intake to an approved plan. Usage: /cu <task-id>"
---
Work on ClickUp task $1. This prompt covers intake and planning only. Building
happens in a fresh session after a handoff.

1. Intake
   - Fetch the task with the ClickUp MCP tools: description, checklists,
     subtasks, comments and attachments.
   - If acceptance criteria are missing or ambiguous, ask me with
     `ask_user_question`. Don't guess.
   - Run `git branch --show-current` and remember the result as the base
     branch. If HEAD is detached, or I am already on a `CU-$1-...` branch,
     stop and ask me.

2. Plan (Plannotator plan mode should be on; if it isn't, ask me to press
   Ctrl+Alt+P, then continue)
   - If the change spans more than a few files, use the scout subagent to
     explore the relevant code and report back.
   - Write a step-by-step plan: files to change, tests to add or update, how
     you'll verify each step, and risks.
   - Submit the plan for review and wait for my approval or annotations.
     Revise and resubmit until I approve.

3. After approval
   - Create the branch `CU-$1-<short-slug>` from the base branch exactly as
     it is now. Don't switch to main, and don't pull, rebase or merge
     anything first. If there are uncommitted changes, tell me before you
     create the branch.
   - Save the approved plan to `.pi/plans/CU-$1.md`. Its first line must be
     `Base branch: <name>`.
   - Stop and tell me to run:
     `/handoff Implement ClickUp task $1 from .pi/plans/CU-$1.md`
     and then `/cu-build $1` in the new session.
