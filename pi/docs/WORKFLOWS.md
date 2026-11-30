# Agent workflows: Cherny, Karpathy, Willison

Three published ways of working with coding agents, mapped to this Pi config.
Each section has a chart, a short description, and the commands that run it
here.

The charts are Mermaid. They render on GitHub, GitLab and in Obsidian; in a
plain editor they read as text. In every chart:

- rounded purple boxes are steps **you steer**
- square teal boxes and diamonds **run without you** (the agent, or a script)

## At a glance

| Workflow | Core idea | Best for | Status in this config |
| --- | --- | --- | --- |
| Boris Cherny | Plan hard, run several sessions, make the agent prove its work, record every mistake as a rule | Ticket work with clear acceptance criteria | Mostly installed |
| Andrej Karpathy | Give success criteria instead of instructions, then review hard | Optimizations, refactors, bug hunts, experiments | Rules partly in `AGENTS.md`, templates not installed |
| Simon Willison | Tests first, manual test with notes, evidence in the PR | Bug fixes and behaviour changes | Rules partly in `AGENTS.md`, templates not installed |

They stack. On one ticket, Karpathy shapes the plan, Willison shapes the
build, and Cherny's structure wraps both. See
[Combined flow](#combined-flow-for-one-clickup-ticket).

### What is installed

| Command | Workflow | Installed |
| --- | --- | --- |
| `/cu <task-id>`, `/cu-build <task-id>` | Cherny | Yes, `agent/prompts/` |
| `/skill:verify` | Cherny | Yes, `agent/skills/verify/` |
| `/learn [what went wrong]` | Cherny | Yes, `agent/prompts/` |
| `cu <task-id>` shell function (worktree and tmux window) | Cherny | No, would live in `~/.zshrc` |
| `/goal`, `/hawk` | Karpathy | No |
| `/tdd`, `/demo` | Willison | No |
| `ratchet.sh` | Karpathy, research | No, one per research repo |

Where a template is not installed, the section gives the prompt to type by
hand.

## Boris Cherny: plan, parallelize, verify, record

```mermaid
flowchart TD
    subgraph S["One session per ticket, several in parallel"]
        A(["Plan mode<br/>iterate until the plan is right"])
        B["Auto-accept edits<br/>usually done in one pass"]
        C["Verify<br/>tests, lint, smoke run"]
        D["Commit, push, open the PR"]
        A --> B --> C
        C -->|fails| B
        C -->|passes| D
    end
    D --> E(["Update AGENTS.md<br/>each mistake becomes a rule"])
    E -.->|next ticket starts smarter| A
    classDef you fill:#EEEDFE,stroke:#534AB7,color:#26215C
    classDef agent fill:#E1F5EE,stroke:#0F6E56,color:#04342C
    class A,E you
    class B,C,D agent
```

Boris Cherny created Claude Code. His workflow gets throughput from running
many sessions and quality from two habits: a plan argued over before any code
exists, and a check the agent can run by itself.

- **Plan first.** He iterates on the plan until it reads right, then lets the
  agent execute with edits auto-accepted. One pass is usually enough.
- **Parallel sessions.** About five terminal sessions, each in its own git
  checkout, plus more in the web app. He abandons 10–20% of them.
- **Verification loop.** A way for the agent to check its own work (a test
  suite, a shell command, a browser) is his top tip. He credits it with 2–3x
  better results.
- **Rules file.** Every mistake the agent makes becomes a rule in a shared,
  git-tracked file. His is about 2.5k tokens.
- **Routine is scripted.** One command commits, pushes and opens the PR.

### In this config

| Step | How |
| --- | --- |
| Plan | `pi --plan`, then `/cu <task-id>`; annotate the plan in Plannotator |
| Build | the `/handoff` line the agent prints, then `/cu-build <task-id>` |
| Verify | `/skill:verify`; the agent also loads the skill on its own |
| PR | last step of `/cu-build`, after `/plannotator-review` |
| Record | `/learn [what went wrong]`, right after you correct the agent |
| Parallel | one git worktree and one tmux window per ticket |

### Rules of thumb

- Start with two or three tickets, staggered: plan the next one only when the
  previous one is building. Keep at most one plan waiting on you.
- Parallelize tickets that touch different modules.
- Sessions stay on CPU-safe tests, as `agent/AGENTS.md` requires.
- Treat a session as disposable. Drop it when you have made the same
  correction twice, when it drifts from the approved plan, or when it edits
  files the task does not need. Restart from the plan and run `/learn`.
- Do not patch a bad session mid-stream. Reset the branch to the last good
  per-step commit and re-plan. Pi's session tree restores the conversation,
  not the files.

## Andrej Karpathy: success criteria, then review hard

```mermaid
flowchart TD
    A(["Write success criteria<br/>goals, not step-by-step orders"])
    B["Tests first<br/>they must fail before the change"]
    C["Naive, obviously correct version"]
    D{"Tests pass?"}
    E["Optimize<br/>tests guard every change"]
    F(["Review everything<br/>assumptions, bloat, collateral edits"])
    A --> B --> C --> D
    D -->|no| C
    D -->|yes| E --> F
    F -.->|findings become new criteria| A
    classDef you fill:#EEEDFE,stroke:#534AB7,color:#26215C
    classDef agent fill:#E1F5EE,stroke:#0F6E56,color:#04342C
    class A,F you
    class B,C,D,E agent
```

Karpathy's notes on coding with agents (January 2026) come down to one move:
tell the agent what done looks like and let it loop, then keep professional
scrutiny on what comes back.

- **Declarative, not imperative.** Success criteria let the agent loop alone
  for longer than a list of steps does.
- **Tests first.** "Done" becomes something the agent can check itself.
- **Naive first.** An obviously correct version comes before any optimization.
- **Review for three failures.** Silent wrong assumptions, over-built code,
  and edits to things nobody asked it to touch.

A popular community file distills the notes into four rules: think before
coding, simplicity first, surgical changes, goal-driven execution. Karpathy
did not write that file.

### In this config

- Already in `agent/AGENTS.md`: ask with `ask_user_question` instead of
  guessing, and don't refactor or reformat code unrelated to the task.
- `/goal` and `/hawk` are not installed. Until they are, type the shape by
  hand:

```text
Goal: <one sentence>.
Before coding: list your assumptions, then write success criteria as checks
you can run ([step] -> verify: [command and expected result]) and wait for my
OK. Then write the tests first, build the simplest correct version, and
optimize only if a criterion needs it.
```

```text
Use reviewer to review the diff against main in fresh context. Report, with
file and line: what the change assumes that the task never said, what can be
deleted without failing a test, which changed lines the task did not require,
and which test would still pass if the feature were broken. Do not fix
anything yet.
```

### Research variant: the ratchet

```mermaid
flowchart TD
    P(["program.md<br/>direction and constraints"])
    A["Agent makes one change<br/>to train.py"]
    E["eval.sh<br/>fixed budget, agent cannot edit it"]
    D{"Better than the best so far?"}
    P --> A --> E --> D
    D -->|yes: commit, new best| A
    D -->|no: revert| A
    classDef you fill:#EEEDFE,stroke:#534AB7,color:#26215C
    classDef agent fill:#E1F5EE,stroke:#0F6E56,color:#04342C
    class P you
    class A,E,D agent
```

This is the pattern from his autoresearch repo (March 2026). The agent changes
one file, an evaluation it cannot touch scores every run, and only
improvements are kept. You edit the direction file and nothing else.

- The scorer has a fixed budget so results stay comparable.
- A script, not the agent, decides keep or revert.
- It runs unattended on whatever hardware the evaluation uses, so start it
  yourself, in a throwaway worktree, with a small round count.

## Simon Willison: tests first, evidence last

```mermaid
flowchart TD
    A["First run the tests<br/>the agent learns the suite"]
    B["Red: write a failing test"]
    C["Green: implement until it passes"]
    D["Manual test with notes<br/>real commands, real output"]
    E{"Bug found?"}
    F(["Review, then open the PR<br/>attach the evidence"])
    A --> B --> C --> D --> E
    E -->|yes| B
    E -->|no| F
    classDef you fill:#EEEDFE,stroke:#534AB7,color:#26215C
    classDef agent fill:#E1F5EE,stroke:#0F6E56,color:#04342C
    class F you
    class A,B,C,D,E agent
```

Simon Willison's guide, Agentic Engineering Patterns, relies on short prompts
that carry discipline the models already know.

- **"First run the tests."** It opens a session on an existing codebase. The
  agent finds the suite and keeps running it afterwards.
- **"Use red/green TDD."** The test is written first and must fail before the
  implementation exists. That guards against code that does not work and code
  nobody needs.
- **Manual testing by the agent.** The agent exercises the feature for real.
  A bug found that way goes back to red/green, so a permanent test covers it.
  His Showboat tool records each command with the output it really produced.
- **No unreviewed code in a PR.** Read it yourself first, and attach evidence
  that it works.

### In this config

- Already in `agent/AGENTS.md`: never claim something works without running
  it, and PR bodies state how the change was tested.
- `/cu-build` stops for `/plannotator-review` before the PR is opened.
- `/tdd` and `/demo` are not installed. Until they are, type the phrases by
  hand:

```text
First run the tests.
```

```text
Use red/green TDD: <the change>.
```

```text
Exercise the change by hand the way a user would. Save the commands and their
real output to notes/demo-<branch>.md. If something is wrong, fix it with
red/green TDD and redo the demo.
```

For image outputs, make the red test numeric: a golden-image diff, a tensor
shape, a mask area.

## Combined flow for one ClickUp ticket

```mermaid
flowchart TD
    S1(["Shell: one worktree and tmux window<br/>for the ticket"])
    S2["/cu TASK-ID<br/>intake and plan with success criteria"]
    S3(["Annotate and approve the plan"])
    S4["/handoff, then /cu-build TASK-ID<br/>red, green, commit per step"]
    S5["Verify skill<br/>results table"]
    S6(["/plannotator-review<br/>you read the diff"])
    S7["PR with evidence<br/>comment on the ClickUp task"]
    S8(["/learn<br/>corrections become rules"])
    S1 --> S2 --> S3 --> S4 --> S5 --> S6
    S6 -->|changes requested| S4
    S6 -->|approved| S7 --> S8
    classDef you fill:#EEEDFE,stroke:#534AB7,color:#26215C
    classDef agent fill:#E1F5EE,stroke:#0F6E56,color:#04342C
    class S1,S3,S6,S8 you
    class S2,S4,S5,S7 agent
```

| Step | Comes from |
| --- | --- |
| Worktree per ticket, plan first, verify, PR, `/learn` | Cherny |
| Success criteria in the plan, review for assumptions and bloat | Karpathy |
| Red and green per step, evidence in the PR | Willison |

The success criteria, the red/green wording and the evidence block are not in
`/cu` and `/cu-build` yet. Until they are, ask for them when you approve the
plan.

## Which workflow for which work

| Kind of work | Start with | Why |
| --- | --- | --- |
| ClickUp ticket | `/cu <task-id>` | Full flow with plan review and PR |
| Bug with a clear repro | "Use red/green TDD" | The failing test is the repro |
| Optimization or refactor without a ticket | Success criteria prompt | Runnable criteria define done |
| Experiment sweep | The ratchet | A script judges, not the agent |
| Anything you had to correct | `/learn` | The rule outlives the session |

## Sources

- [Claude Code creator workflow](https://www.infoq.com/news/2026/01/claude-code-creator-workflow), InfoQ
- [Claude Code power user tips](https://support.claude.com/en/articles/14554000-claude-code-power-user-), Claude Help Center
- [Karpathy's notes on coding with agents](https://x.com/karpathy/status/2015883857489522876), and the
  [community rules file](https://cdn.jsdelivr.net/gh/multica-ai/andrej-karpathy-skills@main/README.md) derived from them
- [karpathy/autoresearch](https://github.com/karpathy/autoresearch)
- [Agentic Engineering Patterns](https://simonwillison.net/guides/agentic-engineering-patterns/), Simon Willison:
  [red/green TDD](https://simonwillison.net/guides/agentic-engineering-patterns/red-green-tdd/),
  [agentic manual testing](https://simonwillison.net/guides/agentic-engineering-patterns/agentic-manual-testing/)
