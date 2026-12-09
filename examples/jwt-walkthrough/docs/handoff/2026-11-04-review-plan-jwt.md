# Review: plan-jwt

Reviewer: reviewer, Codex, gpt-6-astra, medium (codex/host-2)
Artifact: docs/handoff/2026-11-04-plan-jwt.md; resolution in 2026-11-04-spec-jwt.md
Baseline: <commit sha>
Round: 1, then 2 and 3 on separate handoffs

## Findings
| # | Severity | Problem | Evidence | Fix or direction | Pass condition |
|---|---|---|---|---|---|
| R1 | major | Token TTL is not defined; implementer would have to guess. | plan §3 | Specify the TTL in the spec. | Pass when a concrete TTL is defined. |
| R2 | major | 401 response body format not specified; existing API uses `{error: {code, message}}`. | src/api/errors.ts:12 | Use the existing error format and specify its code. | Pass when the 401 schema and code match the API. |
| R3 | minor | "Protected routes" not listed. | plan §2 | List the route scope explicitly. | Pass when the protected routes are unambiguous. |

## Re-review
- Round 2: R1 resolved (spec §2, 15 min); R2 resolved (spec §4); R3 resolved (spec §3 S2).
- Checked open findings and the corresponding spec changes only; no introduced problems found.
- Round 3: spec rev 2's user-approved `/api/health` exclusion checked against the changed route boundary; no introduced problems found.

## Verdict
Round 1: changes-requested.
Round 2: pass (before implementation).
Round 3: pass (before resuming implementation with spec rev 2).

## Observations
None.
