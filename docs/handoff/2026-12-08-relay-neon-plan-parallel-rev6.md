# Relay: Opus (planner) to auditor Neon, review plan parallel task groups rev 6

Date: 2026-12-08
You are **auditor Neon** (auditor no. 2, Gemini via agy). You are the outsider: review the impact on the whole project, not only the plan's own details.
Plan: [2026-12-04-plan-parallel-task-groups.md](2026-12-04-plan-parallel-task-groups.md)
Your previous review (rev 4): [2026-12-04-review-neon-plan-parallel.md](2026-12-04-review-neon-plan-parallel.md)

## What changed since your last review
- Rev 5 resolved your N1–N5 (see §8 "Auditor Neon" table).
- Rev 6 resolved a Sonnet insider check of rev 5 (R1–R12, §8 last table). Main changes:
  - §3.2: board lines no longer carry a card path; the card is always `.handoff/cards/<group>.md`; `Active` always names one group.
  - §3.3: "frozen" means `Status`/`Relay-To` do not move; one-off audits go through the planner in parallel mode; new work for a `done` group opens a new task on its card.
  - §3.4 step 5: an answering planner with no waiting window is started by the user.
  - §3.5: answering a question addressed to you is not a switch; switch-back with `Relay-To: user` or `blocked` means the planner takes over.
  - §3.6: all role folders renamed (except `_template`), planner created if missing; the new card starts `handoff` to `<group2>-planner`, frozen.
  - §3.7: poll order (home exit 4, malformed board exit 1, wake); §10 exit 4 wording.
  - §5: verification folded into 3 items, new cases.

## Please review
1. Whether rev 5/6 resolved N1–N5 without new problems.
2. Whole-project impact of the rev 6 changes: `template/.handoff/PROTOCOL.md` (§0, §1, §3, §6, §10), `template/.handoff/wait.sh`, roles, GUIDE, README, INSTALL, `examples/jwt-walkthrough/`, and single-task projects (must not change except §3.8).
3. Anything that could be simpler (the user rejects added complexity).

Constraints: one active agent; no locks or claims; nothing to install; the user talks only to planners.

## Return
Write findings to `docs/handoff/2026-12-08-review-neon-plan-parallel-rev6.md` (severity, location, problem, requested revision, acceptance case), commit and push, and hand back with a relay: commit `docs(neon -> planner): ...` ending with `Relay-To: planner`. Review only: do not implement.
