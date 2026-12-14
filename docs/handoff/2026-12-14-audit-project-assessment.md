# Project-wide assessment of agent_handoff

Date: 2026-12-14
Author: Astra, project advisor and auditor no. 1 (Codex)
Baseline: `f9adc93`
Scope: One-off assessment of goals, history, architecture, evidence, operating cost and next priorities. No implementation or release decision.

## Executive judgment

The template is ready for supervised use in real projects. Prioritize compatibility, recovery and repeatable verification before extending automation. The most useful measure of success is whether a fresh agent can resume the right work with fewer user interventions and no lost decisions.

## Goals and design history

The project lets people move work across providers, models, accounts, machines and sessions, including after quota exhaustion. Git preserves shared decisions, progress and role memory. The user retains control of scope, important trade-offs and acceptance. Role-specific model and effort settings let teams balance cost against quality.

- The [November audit response](2026-11-04-audit-response-agent-handoff.md) records early problems with write permissions, routing, installation and repeated roles. Later simplification removed cursors and transition tables. Today the card's `Relay-To` determines who acts, the pipeline advises and trailers record history.
- [Auto relay](2026-11-30-plan-watcher-and-review-fixes.md) evolved from an external watcher proposal into an in-session wait. The aim was to eliminate repeated manual wake-ups while retaining context. Git, Markdown and one Bash script keep setup small.
- [Parallel groups](2026-12-04-plan-parallel-task-groups.md) let users keep several tasks open while one agent works. The board selects the active card. A waiting role checks its home card for termination and the active card for its turn.
- [Main coordination and review convergence](2026-12-09-plan-main-group-and-review-loop.md) gave unassigned work and disputes an owner. Reviewers check the task against its inputs. Auditors independently assess broader effects. Findings need actionable fixes and pass conditions. Narrow re-review and escalation limits address repeated rejection.
- [Role settings](2026-12-09-plan-role-model-effort.md) and [documentation improvements](2026-12-11-plan-docs-clarity-and-diagram.md) made the workflow easier to configure and learn.

Preserve one active agent, project-owned memory, a single authoritative card, flexible pipelines and the user's acceptance authority. Keep the template-owned update surface limited to PROTOCOL, GUIDE and wait.sh. This development repo uses its own relay rules, so its daily workflow alone cannot validate an installed template.

## Current state and evidence

At baseline the local tree was clean and matched its local upstream reference. There were 112 commits, 56 files under docs/handoff including 35 relay files, 22 tracked template files and no local tags. The planner accepted the documentation changes. GitHub rendering and user acceptance remain pending.

| Area | Evidence in the linked plans | Remaining uncertainty |
|---|---|---|
| Auto relay | Rev 8 records 15 script cases and a real agy/Codex relay with automatic wake-up | Full multi-group, multi-provider waiting session |
| Groups and main | Practice runs covered switching, cross-group questions, coordination, inactive closure and acceptance through main | Live arbitration between two non-main planners and conversion from a task without a planner |
| Install and update | Scratch update preserved 52 project-owned files including a customized template | Migration of a board created before main became mandatory |
| Reviews and role settings | Real Neon re-reviews, Codex and Claude model checks | Long-running review cost and equivalent coverage across tools |
| Documentation | Fresh Codex answered 10 of 10 cold-read questions, followed by two clarity fixes | GitHub rendering and user sign-off |

This assessment checked local Git history, files and `bash -n template/.handoff/wait.sh`. The table summarizes historical evidence. No live provider relay, remote synchronization, upgrade rehearsal or GitHub rendering was repeated for this report.

## Findings for planner disposition

### F1 — Major. Older boards can lack mandatory main coordination

Evidence: `git show 46e6b17:template/.handoff/PROTOCOL.md` shows a valid art/seo board without main. [Current §11](../../template/.handoff/PROTOCOL.md#11-optional-parallel-task-groups) requires main permanently. [Update](../../INSTALL.md#update-handoff-already-exists) protects board content and compares roles and fields but gives no migration path for this topology. The new protocol could refer disputes to a missing planner.

Direction: Detect the old shape before replacement, explain the required additions and seek approval for a coordinated migration. Cover manual and agent updates.

Pass when an art/seo fixture retains Active, tasks, routing, memories and custom roles, gains a usable standing main card and planner, and resumes correctly. Declining migration leaves the installation unchanged.

### F2 — Major risk. A waiting session can mistake a new task for its old task

Evidence: [wait.sh lines 21–39](../../template/.handoff/wait.sh#L21-L39) compares the literal Task line. If completion and replacement occur between polls with the same title and addressed role, the old session can wake. Renaming an ongoing task can cause exit 4. This is a static scenario with no observed incident in the reviewed records.

Direction: First evaluate stable, distinct Task labels for recurring work. A naming convention alone cannot detect identical labels. If identical labels must be supported, evaluate a separate stable identity against the cost of a schema change.

Pass when a same-title replacement between polls cannot draw the previous session into new work under the supported procedure, and ordinary progress updates leave waits intact. Exercise both single and home cards.

### F3 — Major. Review timing is ambiguous for code review

Evidence: [§6](../../template/.handoff/PROTOCOL.md#6-handoff) and the planner role broadly require configured checks to pass before implementation. The [high-risk recipe](../../examples/pipelines.md#high-risk-change) schedules code review after implementation. A literal reading could require code review before code exists.

Direction: Tie each gate to the artifact and stage it protects. Align the protocol, roles, recipes and user-facing summaries.

Pass when design approval permits implementation, an unresolved required code review blocks final acceptance, and a correction returns to the same checker without restarting unrelated reviews.

### F4 — Minor. Accumulated exceptions increase interpretation cost

Evidence: §11 distributes switch, coordination, closure, arbitration and cross-group exceptions across several paragraphs. Agents also consult entry files, role rules, memory and artifacts. The cold-read test is encouraging but covers a limited sample.

Direction: Keep common rules in PROTOCOL, role-specific responsibilities in roles, user actions in GUIDE and worked cases in examples. Remove duplication where it causes drift.

Pass when fresh sessions correctly identify the acting role, writable cards and next action for coordination, switching, cross-group questions and inactive acceptance using installed files.

### F5 — Minor. Regression evidence is fragmented

Evidence: The plans above record useful tests in separate revisions and reports. No single rerun checklist ties those cases to affected behavior.

Direction: Consolidate a lightweight Markdown checklist covering setup, action, expected result and evidence. Reuse practice repos and existing commands.

Pass when another agent can select and repeat the relevant install, update, recovery, routing and wait cases without reconstructing historical plans. Distinguish examples, simulations and live runs.

### F6 — Minor. Automation permissions can extend beyond one project

Evidence: [Machine setup](../../INSTALL.md#machine-setup-once-per-machine) already discloses machine-wide rules and asks for confirmation. The residual concern is their reach across repositories with different trust levels.

Direction: Prefer project-scoped permissions where supported, retain explicit consent for broader settings and keep manual relay usable when unattended execution is declined.

Pass when the user can identify the affected projects before granting access, decline broad permissions and complete a manual handoff without losing work. No permission changes are requested here.

## Proposed priorities for user consideration

1. Close the current docs task after the outstanding render check and user acceptance.
2. Stabilize updates, review timing and task identity. Capture the smallest repeatable regression set and test recovery from interruption, quota exhaustion, failed synchronization and denied permissions.
3. Validate a small fix, a standard feature and a multi-domain project. Include provider and machine changes, real waiting windows, arbitration, repeated titles and legacy upgrades.
4. Measure user interventions, handoffs, review rounds, token cost where available, time to resume, first-pass acceptance, wrong turns and state loss. The documentation effort alone spanned 14 commits from `b817c23` to `f9adc93`. That count motivates measurement but does not establish waste. Use short pipelines for well-specified small fixes and reserve full checks for consequential work.
5. Consider a tagged stable release with a concise changelog, identifiable protocol version and migration notes after recovery, upgrade and cross-provider cases pass and major compatibility issues are resolved.

Defer concurrent writers, a custom CLI, a central service, a database, a workflow engine and automatic model selection until field evidence justifies the maintenance cost. No roadmap item has been approved by the user.
