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
| Start a task | `start task: <goal>, pipeline: planner → implementer → user` |
| Continue whoever's turn it is | `接手` / `resume` |
| Give the baton to a role | `you are reviewer, <instruction>` |
| One-off opinion without taking over | `as auditor, give me a report on ...` |
| Make a role remember something | `implementer, remember: <rule>` |
| Accept finished work | `驗收通過` / `accepted` |
| See where things stand | `status?` / `現在狀態如何？` |
| Let agents take turns by themselves | `接手，自動接力` in the window that works now; `<role>，自動接力` in each other window |

## Common pipelines
The default is planner (spec + insider check) → auditor → planner → implementer → planner → user. You choose the insider checker (any agent/model), which auditor, or no auditor per task. Copy-ready checklists: `examples/pipelines.md` in the [agent_handoff repo](https://github.com/sifeng86/agent_handoff). A one-off audit reports to you (through the planner in parallel mode) without taking over the card.

Without a planner, your instruction is the spec: say what to change, the expected behavior, and how to check it.

Shortcuts without a planner apply to single-task projects. In parallel mode, prefix role names with `<group>-`; end with that group's planner, then `main-planner` for tasks given through main, then you.

| Role | Job |
|---|---|
| planner | Plan and spec; arrange the configured checks (default: insider check, then auditor), resolve findings, then verify implementation |
| reviewer | Insider: check an artifact against its own inputs |
| implementer | Check and implement the spec; report verification results |
| auditor | Outsider: read the whole project and review what the task changes elsewhere; report to the assigning role, normally the planner |

Each finding carries evidence, severity (`blocker` / `major` / `minor`), a fix or direction, and a pass condition. The planner answers each with a reason and returns to the same reviewer/auditor. Re-review covers open findings and changes; new findings only for introduced problems or a `blocker`. Configured reviews must end `pass` / `pass with notes` before implementation. The planner asks you if the same finding gets `changes-requested` twice after rejection or a different fix, or round three still has an open `blocker` / `major`. Minor findings may be accepted or deferred. Every role also reports non-blocking upstream omissions under `Observations`, with a suggestion; the receiver answers each at its next handoff.

## Model and effort per role
Optionally fill in `## Agents` below the handoff block in `AGENTS.md`; the template's entire example, including its heading, is commented out. Activate it by removing the surrounding comment and replacing the examples with your choices:

```markdown
## Agents
<!-- - <role>[ <name>]: <tool>, <model>, <effort>
     model: a model name, or `default` (the tool's default model); effort: low / medium / high.
     A role with several lines (different names): the user picks one per task.
     Parallel mode: <group>-<role> uses its own line if present, else the <role> line. -->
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
Opt in when you want a second task open: approve each group's name (no `-`), planner, and scope. The running task moves to the group you name, default `main`, in `.handoff/cards/<group>.md`; its role folders get that prefix, keeping their memory. A missing planner is created. `.handoff/state.md` becomes a board with one `Active` group and always includes `main`; if the running task goes elsewhere, main gets a standing card. Later groups are added without changing existing ones.

Main coordinates all groups and owns work outside their scopes or spanning several. Talk to `main-planner` by default; direct contact with `art-planner` or `seo-planner` is allowed. Other roles take instructions from and report to their own planner. A task given through main records `user via main-planner` in its group's `Decisions` and ends group-planner → main-planner → you; direct tasks end group-planner → you.

Coordination instructions to main (priorities, directions, ownership, status) are recorded on its own card without switching `Active`; it may edit board scopes. Conversation mode still writes nothing. Main's own work switches like any group's work. Stop the working agent before a switch. You choose switches, or main follows a recorded user direction while holding the active card or after the worker stopped. If holding another group's card, main finishes and hands it back first, in the switch commit. Dirty files or a pending cross-group question block switching. Main uses "continue", handing to the target's existing `Relay-To`, never doing that group's work. Other planners never switch on their own. `接手` / `resume` reads the active card.

When work crosses a boundary, the role asks its own planner. For example, art hands its active card and a question file directly to SEO's planner; SEO answers, records the outcome on both cards, and hands back. `Active` stays art. Disagreement or priorities go from the asking planner to main, which records its decision on the active card and both planners' cards, then hands back. If main needs you (including when main is a disagreeing party), it hands off to you. Unassigned work goes to main. Under auto relay, if the receiving planner is not waiting, the sender asks you to start it.

Tell main `accepted` / `驗收通過` or `cancel` to close the group it just reported (`Relay-To: user`), or name a group; main asks if unclear. Told to another planner, these apply to its group. Stop the worker first; closing an inactive card does not switch. Non-main cards become `done` and may be removed. Main is never removed or `idle` / `done`: without an own task its card is `Task: Coordinate groups`, `Status: handoff`, `Relay-To: user`, `Next action: waiting for the user`, with `Pipeline` and `Completed` empty and only still-relevant coordination notes in `Decisions` and `Artifacts`. Accepting/cancelling main's own task restores that state. Coordination notes do not change its `Status` or `Relay-To`.

Restart auto relay windows with the prefixed roles when the second group opens: old waits exit because `state.md` became a board. Later switches keep waits alive: agents wake only for their role on the active card (including a cross-group question); a finished, changed, or removed home task stops its waits. Full rules: PROTOCOL §11.

## Auto relay
Open one window per role (any tool, any machine), open the task, then say `接手，自動接力` in the window that works now and `<role>，自動接力` in the others, e.g. `reviewer，自動接力`. Each agent waits with `.handoff/wait.sh`, a small shell loop on git that costs no tokens, and wakes when its role's turn comes.
- It stops when the task needs you (`Relay-To: user`), when the task is done or changes, or after about 6 h without a turn. For the next task, say `自動接力` again in each window.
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

- Codex: `codex exec -m <model> -c 'model_reasoning_effort="<effort>"' "<prompt>"`. For `default`, omit `-m` to use the tool's default model; still pass effort with `-c`. `--model` and `--config` were verified with `codex exec --help` on 2026-12-09.
- Claude Code and agy were not installed on the implementing machine, so their model/effort flags were not verified. Set the model and effort in each tool's settings; a launcher unable to pass them explicitly asks the user before running.
