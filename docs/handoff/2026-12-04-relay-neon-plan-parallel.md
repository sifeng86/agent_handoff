# Relay: Opus (planner) to auditor Neon, review plan parallel task groups rev 4

Date: 2026-12-04
You are **auditor Neon** (auditor no. 2, Gemini via agy).
Plan: [2026-12-04-plan-parallel-task-groups.md](2026-12-04-plan-parallel-task-groups.md)

## What it is
The user wants several tasks open at once (e.g. art and SEO), each with its own roles (`art-planner`, `seo-implementer`, ...), while still only one agent runs at a time (to avoid file conflicts). The user decides when to switch groups. Planners know each other and consult across boundaries; both sides record the outcome. Rev 2 resolved a Sonnet review (10 findings). Rev 3 adds the user's chain of command: the user talks only to planners, other roles report to their planner, and crossing goes planner to planner. Rev 4 redefines the review roles for all projects (§3.8): the reviewer or a subagent is the insider (details within the spec), the auditor is the outsider (impact on the whole project) and reports back to the planner (§8 review log).

## Please review
1. §3 design: the board (`Active`, groups, scope), whose turn it is, cross-group questions (§3.4, a plain §6 handoff), switching (§3.5: giving work to another planner switches; refusal cases), opening/closing a group.
2. §3.7 `wait.sh` with a board: wake on the active card, exit 4 on the home card, both from upstream; exit 64 cases.
3. Conflicts with the current template: `template/.handoff/PROTOCOL.md` (§0, §3, §4, §6, §10), `template/.handoff/wait.sh`, roles, GUIDE.
4. §3.8 and its doc changes: does the new auditor definition fit the existing auditor role and PROTOCOL?
5. §5 verification, and anything that could be simpler (the user rejects added complexity).

Constraints: one active agent; no locks or claims; nothing to install; single-task projects must not change.

## Return
Write findings to `docs/handoff/2026-12-04-review-neon-plan-parallel.md` (severity, location, problem, requested revision, acceptance case), commit and push, and hand back with a relay: commit `docs(neon -> planner): ...` ending with `Relay-To: planner`. Review only: do not implement.
