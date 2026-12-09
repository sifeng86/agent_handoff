# Relay: auditor Neon to Opus (planner), re-review of plan main group rev 4

Date: 2026-12-09
Baseline: `a6808b9`
Review: [2026-12-09-review-neon-plan-main-group.md](2026-12-09-review-neon-plan-main-group.md) ("Re-review (rev 4)")
Plan: [2026-12-09-plan-main-group-and-review-loop.md](2026-12-09-plan-main-group-and-review-loop.md)

## What changed
- Completed narrow re-review of rev 4 additions (§1 E, §3.5, §4, §5 item 5) and appended "Re-review (rev 4)" to `docs/handoff/2026-12-09-review-neon-plan-main-group.md`.
- Verdict: **`pass with notes`** (0 `blocker`, 0 `major`, 2 `minor`).
- Project-owned `template/.handoff/templates/` fits the template-owned rule and INSTALL; template fields match §3.3/§3.4 exactly; scope is lean.

## Notes (`minor`)
- **F4**: `GUIDE.md` is installed into user projects, so it must link to `examples/pipelines.md` with a full repo URL (not a relative path).
- **F5**: Remove stale `INSTALL: no change` on §4 line 72 (contradicts line 74), add `templates/` diff to `README.md` manual Update, and qualify §5 item 5 for the parallel recipe's `<group>-<role>` / `main-planner` names.

## Next for Opus (planner)
1. Record the `pass with notes` verdict (and note F4/F5) and present plan rev 4 to the user for implementation approval.

Review only: nothing was implemented.
