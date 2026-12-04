# Agent handoff: user guide

This project passes work between AI agents (Claude Code, Codex, agy, ...), accounts, and machines through git. You talk to one agent at a time; the next one picks up from where the last one stopped.

## The idea in one minute
- `.handoff/state.md` is the task card: the task, the route (`Pipeline`), and `Relay-To`, whose turn it is.
- Each role (planner, implementer, ...) is a folder in `.handoff/roles/` with its own instructions and memory, so any agent can play any role.
- Agents commit and push after every step. Anything not pushed does not exist for the next agent.
- When an agent is unsure, it asks instead of guessing: another role, or you.

## What to say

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
- Small fix: implementer → user
- Small fix with review: implementer → reviewer → user
- Standard feature: planner → reviewer → planner → implementer → planner → user
- Analysis only: planner → reviewer → planner → user
- Independent check: auditor → user

Without a planner, your instruction is the spec: say what to change, the expected behavior, and how to check it.

## Typical situations
- **Quota ran out / switching provider or machine**: stop the current agent, open another one in the same project, and say `接手`. It pulls from git and continues. Old machine still reachable? First ask an agent there to commit `wip` and push, or that work stays behind.
- **`Relay-To: user`**: it is your turn to decide. Read `Next action` in `state.md` (and the question file it points to), then tell any role your decision, usually the planner.
- **A new task while one is unfinished**: the agent asks whether to park the current one or wait. To go back to a parked task, name its file; to drop a task, say `cancel this task`.
- **Two agents at once**: don't. Stop one before starting another.

## Auto relay
Open one window per role (any tool, any machine), open the task, then say `接手，自動接力` in the window that works now and `<role>，自動接力` in the others, e.g. `reviewer，自動接力`. Each agent waits with `.handoff/wait.sh`, a small shell loop on git that costs no tokens, and wakes when its role's turn comes.
- It stops when the task needs you (`Relay-To: user`), when the task is done or changes, or after about 6 h without a turn. For the next task, say `自動接力` again in each window.
- Pause everything: `touch .git/HANDOFF_PAUSE` in the project folder on each machine; delete it to allow waiting again. An agent already working finishes its turn first.
- Each new agent window asks a few permissions at the start (`bash .handoff/wait.sh`, test commands): choose "always". agy needs a one-time setup per machine; ask an agent there to "set up this machine for agent handoff, following the agent_handoff INSTALL.md".

## Where things are
- `.handoff/state.md`: the current task card. Its git history is the handoff log.
- `.handoff/memory.md`: facts every role needs. `.handoff/roles/<role>/memory.md`: one role's memory.
- `docs/handoff/` (or the folder named in `AGENTS.md`): plans, specs, reviews, questions.
- `.handoff/PROTOCOL.md`: the full rules agents follow.

## Running agents from scripts (headless)
If you run agents from scripts or schedules (`claude -p`, `codex exec`, `agy -p`), each machine needs permission settings; ask an agent on that machine to "set up this machine for agent handoff, following the agent_handoff INSTALL.md".
