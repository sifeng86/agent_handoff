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
- Small fix: implementer → user
- Small fix with review: implementer → reviewer → user
- Standard feature: planner (spec + insider check) → auditor → planner → implementer → planner → user
- Analysis only: planner (spec + insider check) → auditor → planner → user
- One-off independent check: auditor reports to user (through the planner in parallel mode), without taking over the card

Without a planner, your instruction is the spec: say what to change, the expected behavior, and how to check it.

Shortcuts without a planner apply to single-task projects. In parallel mode, prefix role names with `<group>-` and end each pipeline with that group's planner, then you.

| Role | Job |
|---|---|
| planner | Plan and spec; arrange an insider check (subagent if available, otherwise reviewer), fix findings, get auditor review and revise, then verify implementation |
| reviewer | Insider: check an artifact against its own inputs |
| implementer | Check and implement the spec; report verification results |
| auditor | Outsider: read the whole project and review what the task changes elsewhere; report to the assigning role, normally the planner |

The planner records a decision for each finding; you see the auditor's report with those decisions. A one-off audit only delivers a report and leaves the task card alone.

## Typical situations
- **Quota ran out / switching provider or machine**: stop the current agent, open another one in the same project, and say `接手`. It pulls from git and continues. Old machine still reachable? First ask an agent there to commit `wip` and push, or that work stays behind.
- **`Relay-To: user`**: it is your turn to decide. Read `Next action` in the task card (and the question file it points to), then tell a role your decision, usually the planner; in parallel mode, tell the group's planner.
- **A new task while one is unfinished**: the agent asks whether to park the current one, wait, or open a parallel group (below). To go back to a parked task, name its file; to drop a task, say `cancel this task`.
- **Two agents at once**: don't. Stop one before starting another.

## Parallel tasks
Opt in when you want a second task open: approve each group's name (no `-`), planner, and scope. The agent moves the existing card into `.handoff/cards/<group>.md`, prefixes its role folders (keeping their memory), and makes `.handoff/state.md` a board with one `Active` group. The new card waits for its planner. To add another group later, approve its names and scope; existing groups stay as they are.

You talk only to planners: e.g. `art-planner` and `seo-planner`. Other roles take instructions from and report to their own planner, including questions and one-off audits. Each group's pipeline ends with its planner, then you.

Stop the working agent before giving task-mode work to another group's planner; that switches the active group. Discussion alone writes nothing and does not switch. Dirty files or a pending cross-group question block a switch; the planner asks you first. With "continue", the planner hands back to the role its card was waiting for instead of doing that role's work. New direction lets the planner take over. `接手` / `resume` reads the active card.

When work crosses a boundary, the role asks its own planner. For example, `art-planner` hands its active card and a question file to `seo-planner`; SEO answers, records the outcome on both cards, and hands back. The active group stays art. If you give SEO work while its question is pending, it answers first, then switches. Under auto relay, if SEO's planner is not waiting, art's planner asks you to start it.

Tell the group's planner `accepted` / `驗收通過` or `cancel`; for an inactive group, it closes only that card without switching, so the active group keeps going. Acceptance makes that card `done`. You may remove a finished group's board line and card, picking a remaining active group if needed. The board stays with at least one group.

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
- `.handoff/PROTOCOL.md`: the full rules agents follow.

## Running agents from scripts (headless)
If you run agents from scripts or schedules (`claude -p`, `codex exec`, `agy -p`), each machine needs permission settings; ask an agent on that machine to "set up this machine for agent handoff, following the agent_handoff INSTALL.md".
