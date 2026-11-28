# Pi configuration

Shared configuration for the [Pi coding agent](https://pi.dev): packages,
global rules, prompt templates, MCP servers and extensions. No credentials are
stored here. Logins, MCP tokens and sessions stay on each machine and are
excluded by `.gitignore`.

## Layout

```
pi/
├── .gitignore                  allowlist: only the shared config below is tracked
└── agent/                      becomes Pi's agent directory
    ├── settings.json           model, pinned packages, compaction
    ├── mcp.json                ClickUp MCP server (URL only, no tokens)
    ├── AGENTS.md               global rules for every repo
    ├── prompts/
    │   ├── cu.md               /cu <task-id>: intake + plan
    │   └── cu-build.md         /cu-build <task-id>: build, verify, ship
    ├── extensions/
    │   └── clickup-guard.ts    blocks or confirms ClickUp writes
    ├── skills/                 add reusable procedures here (SKILL.md folders)
    └── npm/package.json        managed by Pi, don't edit by hand
```

## Set up a machine

1. Install Pi with the managed installer:
   ```bash
   curl -fsSL https://pi.dev/install.sh | sh
   ```
2. Point Pi at this folder. Add to `~/.zshrc`:
   ```bash
   export PI_CODING_AGENT_DIR="$HOME/Projects/configuration/pi/agent"
   ```
   Then open a new terminal. Pi now reads settings, prompts, extensions and
   skills from here, and writes logins and sessions here too (ignored by git).
3. Install the pinned packages: run `pi update --all`, then `pi list` to check
   the versions match `settings.json`.
4. Sign in (credentials land in ignored files):
   ```bash
   pi                         # then /login inside Pi
   pi mcp login clickup       # ClickUp OAuth
   ```
5. One-time setup inside Pi:
   - `/guardrails:onboarding`, then commit the `agent/extensions/guardrails.json` it creates
   - `/subagents-doctor`
   - `/scoped-models` to pick the models `Ctrl+P` cycles through
   - `/compact` once to confirm pi-cache-compact works on this Pi version

If you already have a `~/.pi/agent`, move anything you want to keep (for
example sessions) before switching, or keep both and switch with the variable.

## Daily flow for a ClickUp ticket

1. Start in plan mode: `pi --plan`, then `/cu <task-id>`.
2. Answer the agent's questions, then review and annotate the plan in the browser.
3. After approval, run the `/handoff` command the agent gives you, then
   `/cu-build <task-id>` in the new session.
4. Review the diff with `/plannotator-review` when the agent asks.
5. The agent opens the PR and comments on the task. You change the task status.

Start each ticket in a fresh session. Before changing direction mid-ticket,
run `/compact <what to keep>`.

## Per-repo setup (lives in each repo, not here)

- `AGENTS.md`: test and lint commands, CPU-safe tests, GPU and service limits.
- `.gitignore`: add `.pi/plans/` if plans shouldn't be committed.
- Optional `.pi/settings.json` for repo-specific packages (`pi install -l`).

## Changing packages

- Add: `pi install npm:<package>@<version>`, then commit `settings.json`.
- Upgrade: bump the version in `settings.json`, run `pi update --all`, test, commit.
- Only one package per job: one plan mode, one LSP/diagnostics tool, one
  `ask_user_question` provider, one compaction summarizer.
- Review the source of any package before installing. Extensions run with full
  access to your machine.

## Safety notes

- Pi has no permission system of its own. Guardrails covers dangerous shell
  commands and secret files; `clickup-guard.ts` covers ClickUp writes.
- For unattended runs, use a sandbox (Pi's Gondolin example extension, Docker)
  and remember that print mode (`pi -p`) skips project extensions unless you
  pass `-a`.
- Running Claude models in Pi is billed per token (API key or Claude extra
  usage), not from Claude plan limits.
