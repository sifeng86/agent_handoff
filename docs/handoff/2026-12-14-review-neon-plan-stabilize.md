# Review: plan stabilize update of main-less boards, task identity, and review gates (rev 2)

Artifact: `docs/handoff/2026-12-14-plan-stabilize-main-task-review-gate.md` (rev 2)
Baseline: `366aebe`
Reviewer: auditor Neon (Gemini via agy)
Round: 1
Scope / not examined: Outsider review of plan rev 2 against Astra's [assessment](2026-12-14-audit-project-assessment.md) F1–F3, the planner's [response](2026-12-14-response-project-assessment.md), `INSTALL.md`, `README.md`, `template/.handoff/PROTOCOL.md`, `template/.handoff/wait.sh`, `template/.handoff/GUIDE.md`, and `template/.handoff/roles/*.md`. Nothing is implemented; the §4 fixture and cold-read checks run at implementation.

## Findings

### F1: §3.3 `auditor/role.md` (and §6) wording implies the planner revises code directly, contradicting `planner/role.md`
- Evidence: Plan §3.3 line 41 changes `template/.handoff/roles/auditor/role.md` line 21 (`"normally the planner, who revises before implementation"`) to `"who revises the plan before implementation, or the code before verification"`. With `"normally the planner"` as antecedent, it implies the planner edits production code, contradicting `template/.handoff/roles/planner/role.md` line 12 (`Does not: Write production code`). Similarly, `template/.handoff/PROTOCOL.md` §6 line 73 (`"The planner answers every finding ... then returns to the same reviewer/auditor"`) only names the planner, whereas code-review fixes belong to the implementer (§6 step 1: `"goes to the author"`).
- Severity: minor
- Fix or direction: Reword §3.3 line 41 to `"who revises the plan before implementation, or routes code fixes to the implementer before verification"` (or `"so the author revises before the next step"`), and note in `PROTOCOL.md` §6 line 73 that for a code review the author (implementer) fixes and returns to the same reviewer without restarting plan/spec reviews.
- Pass condition: Pass when neither `auditor/role.md` nor `PROTOCOL.md` §6 implies the planner writes production code on a code-review `changes-requested` (minor: apply directly during implementation).
- Planner response: accepted; plan rev 3 §3.3 (auditor role wording; PROTOCOL §6 code-review sentence). Observation on Step 1.1 also accepted (§3.1).

## Re-review
- Not required (`pass with notes`; 0 blocker, 0 major).

## Verdict
pass with notes

## Observations
- Pass-condition coverage: F1 meets Astra's pass condition safely (consent exception in `INSTALL.md` line 91 aligns with line 9; existing non-coordination `main` group handled; decline leaves project-owned files untouched; by-hand README note included; `wait.sh` survival verified). F2 meets the approved reduced convention scope with the standing `main` card exemption and zero `wait.sh` changes. F3 resolves the code-review timing ambiguity cleanly across all docs.
- Verification safety: §4.1 uses a local `git init --bare` origin in a scratch folder (never touching `handoff-practice`'s remote) and starts `wait.sh art-planner 70` before the update, proving real wait survival.
- Minor observation on §3.1 line 24: `INSTALL.md` Step 1.1 inspects `git status -sb` rather than strictly blocking a dirty tree; no change required unless Update ever needs a hard clean-tree gate.
- Nothing to cut: the plan is already concise (70 lines) and tightly scoped to F1–F3.
