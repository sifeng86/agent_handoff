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

## Common pipelines
- Small fix: implementer → user
- Small fix with review: implementer → reviewer → user
- Standard feature: planner → reviewer → planner → implementer → planner → user
- Analysis only: planner → reviewer → planner → user
- Independent check: auditor → user

Without a planner, your instruction is the spec: say what to change, the expected behavior, and how to check it.

## Typical situations
- **Quota ran out / switching provider or machine**: stop the current agent, open another one in the same project, and say `接手`. It pulls from git and continues.
- **`Relay-To: user`**: it is your turn to decide. Read `Next action` in `state.md` (and the question file it points to), then tell any role your decision, usually the planner.
- **A new task while one is unfinished**: the agent asks whether to park the current one or wait.
- **Two agents at once**: don't. Stop one before starting another.

## Where things are
- `.handoff/state.md`: the current task card. Its git history is the handoff log.
- `.handoff/memory.md`: facts every role needs. `.handoff/roles/<role>/memory.md`: one role's memory.
- `docs/handoff/` (or the folder named in `AGENTS.md`): plans, specs, reviews, questions.
- `.handoff/PROTOCOL.md`: the full rules agents follow.

## Running agents unattended (headless)
Interactive sessions ask before running commands, so nothing needs setting up. If you run agents from scripts or schedules (`claude -p`, `codex exec`, `agy -p`), each machine needs permission settings; ask an agent on that machine to "set up headless mode for agent handoff, following the agent_handoff INSTALL.md".
