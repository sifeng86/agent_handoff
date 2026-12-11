# Agent handoff: user guide

This project passes work between AI agents (Claude Code, Codex, agy, ...), accounts, and machines through git. You talk to one agent at a time; the next one picks up from where the last one stopped.

## The idea in one minute
- `.handoff/state.md` is the task card: the task, the route (`Pipeline`), and `Relay-To`, whose turn it is.
- Each role (planner, implementer, ...) is a folder in `.handoff/roles/` with its own instructions and memory, so any agent can play any role.
- Agents commit and push after every step. Anything not pushed does not exist for the next agent.
- When an agent is unsure, it asks instead of guessing: another role, or you.

## What to say

These are single-task shortcuts. In parallel mode, give work and acceptance to the group's planner ("Parallel tasks" below).

| You want to | Say to any agent |
|---|---|
| Ask or discuss (nothing is written) | anything |
| Start a task | `start task: <goal>` (optional: `pipeline: planner → implementer → user`) |
| Continue whoever's turn it is | `接手` / `resume` |
| Give the baton to a role | `you are reviewer, <instruction>` |
| One-off opinion without taking over | `as auditor, give me a report on ...` |
| Make a role remember something | `implementer, remember: <rule>` |
| Accept finished work | `驗收通過` / `accepted` |
| See where things stand | `status?` / `現在狀態如何？` |
| Let agents take turns by themselves | `接手，自動接力` in the window that works now; `<role>，自動接力` in each other window |

## A task from start to finish

1. You say `start task: <goal>`; the agent proposes the route (`Pipeline`) unless you gave one, and you approve.
2. The planner writes the plan and spec and arranges the insider check.
3. The configured reviewer/auditor checks it. The planner answers findings and revises until the checks pass.
4. The implementer checks the spec, implements, and writes a result. Questions go to the owner or you, who answers and hands back.
5. The planner verifies; problems return to the implementer. When ready, the planner hands off with `Relay-To: user`.
6. You say `驗收通過` / `accepted`; the agent sets `Status: done`.

## Common pipelines
The default is planner (spec + insider check) → auditor → planner (resolve findings and obtain pass) → implementer → planner (verify) → user. You choose the insider checker (any agent/model), which auditor, or no auditor per task. Copy-ready checklists: `examples/pipelines.md` in the [agent_handoff repo](https://github.com/sifeng86/agent_handoff). A one-off audit reports to you (through the planner in parallel mode) without taking over the card.

Small fixes without a planner: your instruction is the spec (scope, expected behavior, how to check). Example: `you are implementer: <change>; expected: <behavior>; check: <command>`. In parallel mode, prefix roles with `<group>-` and end with the group's planner, then `main-planner` for tasks given through main, then you.

| Role | Job |
|---|---|
| planner | Plan and spec; arrange the configured checks (default: insider check, then auditor), resolve findings and obtain pass, then verify implementation |
| reviewer | Insider: check an artifact against its own inputs |
| implementer | Check and implement the spec; report verification results |
| auditor | Outsider: read the whole project and review what the task changes elsewhere; report to the assigning role, normally the planner |

Each finding carries evidence, severity (`blocker` / `major` / `minor`), a fix or direction, and a pass condition. The planner answers each with a reason and returns to the same reviewer/auditor. Re-review covers open findings and changes; new findings only for introduced problems or a `blocker`. Configured reviews must end `pass` / `pass with notes` before implementation. The planner asks you if the same finding gets `changes-requested` twice after rejection or a different fix, or round three still has an open `blocker` / `major`. Minor findings may be accepted or deferred. Every role also reports non-blocking upstream omissions under `Observations`, with a suggestion; the receiver answers each at its next handoff.

## Model and effort per role
Optionally fill in `## Agents` below the handoff block in `AGENTS.md`. Activate the commented example block by removing its surrounding comment and replacing the examples with your choices; the grammar comment stays:

```markdown
<!-- - <role>[ <name>]: <tool>, <model>, <effort>
     model: a model name, or `default` (the tool's default model); effort: low / medium / high.
     A role with several lines (different names): the user picks one per task; ask if none is picked.
     Parallel mode: <group>-<role> uses its own line if present, else the <role> line. -->
## Agents
- planner: Claude Code, opus, high
- implementer: Codex, gpt-6.1-sol, medium
- auditor Neon: agy, default, medium
```

When opening a window for a role, select its model and effort in that tool. With several named lines for a role, pick one per task; agents ask if you have not picked. Without a line, launchers use the tool's default model and `medium`, and state which. Suggested models in role files are advisory; set the actual choice in the roster.

## Typical situations
- **Quota ran out / switching provider or machine**: stop the current agent, open another one in the same project, and say `接手`. It pulls from git and continues. Old machine still reachable? First ask an agent there to commit `wip` and push, or that work stays behind.
- **`Relay-To: user`**: it is your turn to decide. Read `Next action` in the task card (and the question file it points to), then tell a role your decision, usually the planner; in parallel mode, tell the group's planner.
- **A new task while one is unfinished**: the agent asks whether to park the current one, wait, or open a parallel group (below). To go back to a parked task, name its file; to drop a task, say `cancel this task`.
- **Two agents at once**: don't. Stop one before starting another.

## Parallel tasks

| Situation | What happens |
|---|---|
| Open a second group | Approve each group's name (no `-`), planner, and scope. The running task moves to `.handoff/cards/<group>.md` (default group: `main`); roles gain that prefix and keep their memory. `state.md` becomes a board with one `Active` group. |
| Give work to main or a group's planner | Talk to `main-planner` by default; it coordinates and owns unassigned or shared work. Work given through main returns group-planner → main-planner → you; direct work returns group-planner → you. Coordination alone does not switch `Active`; main's own work does. |
| Switch groups | Stop the worker first. You switch, or `main-planner` follows a recorded user direction. Dirty files or a pending cross-group question block switching. `接手` / `resume` continues the active card. |
| Ask a cross-group question | Planners handle it without switching `Active`; disagreements go to main. You answer only if main asks. Under auto relay, start the receiving planner if asked. |
| Decide when asked | Read the card's `Next action` and question file; tell the group's planner your decision. |
| `accepted` / `驗收通過` or `cancel` | Stop the worker first. A group's planner closes its task; main closes the group it just reported, or the one you name. This does not switch groups. Main's own task returns to its standing coordination card. |
| Close a group | After acceptance, you may remove its board entry and card. If it was active, choose a remaining group. Keep the board even with only main left. |
| Restart auto relay when the second group opens | Restart windows with prefixed roles, e.g. `art-planner`: old waits exit because `state.md` became a board. Later switches keep waits alive. |

- Only one agent works at a time.
- Main is always there, never `done`; without its own task, it waits for you on its standing coordination card.
- Other roles take instructions from and report to their group's planner, not to you.

Full rules: [PROTOCOL §11](PROTOCOL.md#11-optional-parallel-task-groups).

## Auto relay
Open one window per role (any tool, any machine), open the task, then say `接手，自動接力` in the window that works now and `<role>，自動接力` in the others, e.g. `reviewer，自動接力`. Each agent waits with `.handoff/wait.sh`, a small shell loop on git that costs no tokens, and wakes when its role's turn comes.
- The agent that hands off to `user` stops and tells you; other windows keep waiting. Waits stop when the task is done or changes, or after about 6 h without a turn. For the next task, say `自動接力` again in each window.
- Pause everything: `touch .git/HANDOFF_PAUSE` in the project folder on each machine; delete it to allow waiting again. An agent already working finishes its turn first.
- Each new agent window asks a few permissions at the start (`bash .handoff/wait.sh`, test commands): choose "always". agy needs a one-time setup per machine; ask an agent there to "set up this machine for agent handoff, following the agent_handoff INSTALL.md".

## Where things are
- `.handoff/state.md`: the current task card, or the board in parallel mode (cards in `.handoff/cards/<group>.md`). Each card's git history is its handoff log.
- `.handoff/memory.md`: facts every role needs. `.handoff/roles/<role>/memory.md`: one role's memory.
- `docs/handoff/` (or the folder named in `AGENTS.md`): plans, specs, reviews, questions.
- `.handoff/templates/`: project-owned document formats. Results record `Agent: <tool, model, effort>`; reviews record `Reviewer: <role, tool, model, effort>` when known.
- `.handoff/PROTOCOL.md`: the full rules agents follow.

## Running agents from scripts (headless)
If you run agents from scripts or schedules (`claude -p`, `codex exec`, `agy -p`), each machine needs permission settings; ask an agent on that machine to "set up this machine for agent handoff, following the agent_handoff INSTALL.md".

The launcher reads the roster and passes model and effort explicitly, or uses the tool's default model and `medium` if the role has no line. It states the tool, model, and effort in its handoff or report. If the tool cannot take an explicit setting, ask the user.

- Codex: `codex exec -s workspace-write -c 'sandbox_workspace_write.writable_roots=["<project>/.git"]' -m <model> -c 'model_reasoning_effort="<effort>"' "<prompt>" < /dev/null`. Replace `<project>` with the project's absolute path. For `default`, omit `-m` to use the tool's default model; still pass effort with `-c`.
- Claude Code: `claude -p --model <model> --effort <effort> "<prompt>"`; for `default`, omit `--model`.
- agy: no model/effort flag verified; set them in agy's settings. A launcher that cannot pass them explicitly asks the user.

Claude Code headless also needs its allow-list (INSTALL "Machine setup").
