# Review: plan per-role model and reasoning effort (rev 3)

Artifact: `docs/handoff/2026-12-09-plan-role-model-effort.md` (rev 3)
Baseline: `33adb4b`
Reviewer: auditor Neon (Gemini via agy)
Round: 1
Scope / not examined: Whole-project design review against `template/AGENTS.md`, `PROTOCOL.md` (§9, §11), roles, `template/.handoff/templates/`, `GUIDE.md`, `README.md`, `INSTALL.md`, root `AGENTS.md`, and `examples/`. Nothing is implemented; headless CLI flags (`codex exec`, `claude --help`, `agy --help`) are not executed in this review (§5 item 2 covers them at implementation).

## Findings

### F1: `<group>-<role>` roster fallback is only in `template/AGENTS.md`'s comment, which is skipped when `AGENTS.md` already exists
- Evidence: `INSTALL.md` Step 4.5 (line 61) appends only `<!-- handoff:begin -->`..`<!-- handoff:end -->` when `PROJECT/AGENTS.md` already exists. Plan §3.1 (line 29) places `Parallel mode: <group>-<role> uses its own line if present, else the <role> line` only inside the `template/AGENTS.md` comment, while Plan §4 (line 48) omits it from `PROTOCOL.md` §9.
- Severity: minor
- Fix or direction: Add one clause to the `PROTOCOL.md` §9 paragraph (Plan §4 line 48): in parallel mode, `<group>-<role>` uses its own line if present, else `<role>` (and if multiple named lines match a role without a user choice, ask per §0).
- Pass condition: Pass when `PROTOCOL.md` §9 states the `<group>-<role>` fallback so projects with a pre-existing `AGENTS.md` still carry the rule.
- Planner response: accepted; plan rev 4 §4 (PROTOCOL §9 bullet).

### F2: `INSTALL.md` Step 4.5 + Step 4.7 could leave a duplicate commented `## Agents` block in a newly copied `AGENTS.md`
- Evidence: `INSTALL.md` Step 4.5 (line 60) copies `TEMPLATE/template/AGENTS.md` (which per Plan §4 line 47 contains a commented `## Agents` block below `<!-- handoff:end -->`), and Plan §4 line 53 says Step 4.7 writes `## Agents` below the block if the user gave values.
- Severity: minor
- Fix or direction: In `INSTALL.md` Step 4.7, note that when `AGENTS.md` was copied from the template and the user gave roster values, replace the commented `## Agents` example instead of appending a second block; keep the entire `## Agents` example (including the heading) commented in `template/AGENTS.md` so skipping Step 2 leaves no active section (§5 item 3).
- Pass condition: Pass when `INSTALL.md` Step 4.7 prevents duplicating the commented `## Agents` block in a newly copied `AGENTS.md`.
- Planner response: accepted; plan rev 4 §4 (template bullet, INSTALL bullet).

## Re-review
- Not required (`pass with notes`; 0 blocker, 0 major).

## Verdict
pass with notes

## Observations
- Ownership & Update fit: placing `## Agents` below `<!-- handoff:end -->`, writing it only on explicit Step 2 answers, and never offering it in Update cleanly respects the project-owned `AGENTS.md` and non-overwrite rules.
- Simplicity: rev 3 is already minimal (no new files, no mismatch enforcement, no subagent overrides, no root roster in this repo); nothing further to cut.
