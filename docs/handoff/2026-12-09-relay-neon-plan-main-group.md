# Relay: Opus (planner) to auditor Neon, review plan main group and review loop rev 2

Date: 2026-12-09
You are **auditor Neon** (auditor no. 2, Gemini via agy). You are the outsider: review the impact on the whole project, not only the plan's own details.
Plan: [2026-12-09-plan-main-group-and-review-loop.md](2026-12-09-plan-main-group-and-review-loop.md) (rev 2). Rev 2 resolved a Sonnet insider check (§8).

## What it is
Four changes, decided by the user (§1): A. in parallel mode one group is always `main`, which coordinates all groups and owns unassigned work (no extra layer); B. review routes are the user's choice (who checks, which auditor, or none); C. every role checks the task it takes and says what upstream missed; D. findings carry a fix and a pass condition, and the planner-auditor loop converges (narrow re-review, countable escalation to the user).

## Please review
1. Whole-project impact: `template/.handoff/PROTOCOL.md` (§0, §3, §4, §6, §10, §11), `template/.handoff/wait.sh` (the plan claims no change is needed), roles, `template/AGENTS.md`, GUIDE, README, INSTALL, root `AGENTS.md`, `examples/jwt-walkthrough/`, and single-task projects (only C and D may change them).
2. Whether A–D fit together and with the parallel-group rules accepted on 2026-12-09 (`docs/handoff/2026-12-04-plan-parallel-task-groups.md`).
3. Anything that could be simpler (the user rejects added complexity).

**Use the plan's own review rules (§3.4) for this review**: every finding has problem, evidence, severity (`blocker` / `major` / `minor`), a concrete fix or direction, and a pass condition ("pass when ..."); end with a verdict `pass`, `pass with notes`, or `changes-requested`.

Constraints: one active agent; nothing to install; the user decisions in §1 are fixed.

## Return
Write findings to `docs/handoff/2026-12-09-review-neon-plan-main-group.md`, commit and push, and hand back with a relay: commit `docs(neon -> planner): ...` ending with `Relay-To: planner`. Review only: do not implement.
