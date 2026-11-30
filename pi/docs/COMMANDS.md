# Command cheat sheet

A quick reference for running the daily flow and for anyone coming from Claude
Code. Based on this config's prompts (`agent/prompts/`), its installed packages
(`agent/settings.json`) and Pi 1.6.1. For the reasoning behind the flow, see
[WORKFLOWS.md](WORKFLOWS.md).

## Main flow: one ClickUp ticket

```bash
cd ~/Projects/<repo>
git switch <base-branch>        # /cu takes the branch you're on as the base
pi --plan                       # start with Plannotator plan mode on
```

| Step | Command |
| --- | --- |
| Intake and plan | `/cu <task-id>`. Answer its questions, then annotate and approve the plan in the browser |
| Hand off to a clean session | `/handoff Implement ClickUp task <id> from .pi/plans/CU-<id>.md` (the agent prints this line for you) |
| Build, verify, open the PR | `/cu-build <task-id>` |
| Review the diff | `/plannotator-review` (`/cu-build` stops and asks you to run it) |
| Turn a correction into a rule | `/learn <what went wrong>` |
| Run the checks yourself | `/skill:verify` |

## Claude Code → Pi equivalents

| Claude Code | Pi |
| --- | --- |
| `claude` / `claude -c` / `claude -r` | `pi` / `pi -c` / `pi -r` |
| `claude -p "…"` | `pi -p "…"` |
| Shift+Tab into plan mode | **Ctrl+Alt+P** or `pi --plan` (in Pi, Shift+Tab cycles the **thinking level**) |
| `/clear` | `/new` |
| Esc Esc (rewind) | `/tree` or `/fork` (restores the conversation, not the files) |
| `/compact` | `/compact <what to keep>` |
| `/model` | `/model` or **Ctrl+L**; **Ctrl+P** cycles the models set in `/scoped-models` |
| `@file` | `@file`, same as Claude Code |
| `!cmd` | `!cmd` sends the output to the model; `!!cmd` runs it without sending |
| `#` memory / CLAUDE.md | `/learn` / `AGENTS.md` |
| Queue a message while it works | **Alt+Enter** (Alt+↑ brings queued messages back) |
| Interrupt | **Esc** |
| Expand tool output | **Ctrl+O** |
| Long prompt in your editor | **Ctrl+G** |
| `/mcp` | `/mcp`; to sign in to ClickUp again: `pi mcp login clickup` |
| Subagents | Ask in plain words, e.g. "use **scout** to find…" or "use **reviewer** on the diff against `<base>`". Manage them with `/subagents`, `/subagents-stop`, `/subagents-doctor` |
| Web search | `/search` or `/websearch`, or just ask |
| Check diagnostics | `/lens-health`, `/lens-toggle` |
| All shortcuts | `/hotkeys` |

## Quick work without a ticket

- **Bug:** `First run the tests.` then `Use red/green TDD: <bug>`
- **Refactor or optimization:** use the "Goal + success criteria" prompt in
  [WORKFLOWS.md](WORKFLOWS.md).
- **One-off question:** `pi -p "explain src/foo.py"`
- Start each task with `/new` and give it a name with `/name <x>` so `/resume`
  can find it later.

## One-time setup

Run once per machine if you haven't: `/scoped-models` (decides what Ctrl+P
cycles through), `/guardrails:onboarding`, `/subagents-doctor`.

To work on several tickets at once, use one git worktree per ticket:

```bash
git worktree add ../<repo>-CU-<id> -b CU-<id>-slug
```

then run `pi --plan` inside it.
