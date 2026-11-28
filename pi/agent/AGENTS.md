# Global agent rules

These rules apply in every repository. Repo-specific rules (test and lint
commands, which tests are CPU-safe, GPU limits, service names) live in each
repo's own AGENTS.md.

## Working style
- Read the relevant code before editing. Prefer small, reviewable diffs.
- If requirements are missing or ambiguous, ask with `ask_user_question`
  instead of guessing.
- Don't add new dependencies without asking.
- Don't refactor or reformat code unrelated to the task.
- Use subagents (scout) for broad exploration so the main session stays small.

## Git
- Never commit to or push `main`/`master` directly. Work on a branch.
- Branch names: `CU-<task-id>-<short-slug>` for ClickUp tasks, otherwise
  `<type>/<short-slug>` (feat, fix, chore, refactor).
- Commit after each completed plan step. Imperative mood; include
  `#<task-id>` in the message when there is a ClickUp task.
- Never force-push, rewrite published history, or delete branches without asking.
- Never commit secrets, `.env` files, model weights, datasets or large binaries.

## Verification
- Run the repo's tests and linters (see the repo AGENTS.md) before calling a
  task done. Report the exact commands and their results.
- Never claim something works without running it. If you couldn't run it, say so.
- Fix what pi-lens reports in files you changed.

## ClickUp
- Read tasks, comments and attachments freely. You may comment on tasks.
- Don't change status, assignees, dates or priority, and never delete, archive,
  merge or move tasks. The user does that.
- Don't add `[status]` to a `#<task-id>` reference in commits or PRs unless the
  user asks: ClickUp's GitHub integration changes the task status from it.

## Safety
- Never deploy or run commands against production systems or production
  inference endpoints.
- Never start GPU training, large downloads or long-running jobs unless the
  user asks.
- Never print, log, copy or commit credentials, tokens or keys.

## After context compaction or a handoff
Before continuing, re-read the plan file (`.pi/plans/` or the path named in the
handoff), the todo list, and `git status` + `git diff`. Re-run the failing test
to get the exact error instead of relying on the summary.

## Pull requests
- Title: `CU-<task-id>: <summary>` when there is a task, otherwise a short summary.
- Body: what changed and why, how it was tested (commands + results), risks
  and follow-ups.
