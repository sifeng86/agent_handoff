# Review: hero spec

Artifact: docs/handoff/2026-12-09-spec-hero.md (illustrative rev 1 → rev 2)
Baseline: <example commit before round 1>
Reviewer: art-reviewer, Codex, default, medium (illustrative roster in README.md)
Round: 1, then 2 on a new handoff
Scope / not examined: hero spec and changed CSS approach; no production audit.

## Findings
### R1: mobile overflow is unspecified
- Evidence: spec rev 1 acceptance criteria cover desktop only.
- Severity: major
- Fix or direction: define a responsive background size and narrow-viewport check.
- Pass condition: pass when a 320px viewport has no horizontal overflow and the live heading remains visible.
- Planner response: accept; rev 2 adds the viewport criterion and browser check.

### R2: export filename is unspecified
- Evidence: spec rev 1 says only "export background".
- Severity: minor
- Fix or direction: name the exported file `assets/hero-background.webp`.
- Pass condition: pass when an unambiguous asset path is specified.
- Planner response: reject the proposed filename; rev 1 already links the existing asset `assets/hero.webp`. Reuse avoids a redundant file.

## Re-review
- R1: resolved; rev 2 defines sizing and the 320px browser check.
- R2: resolved; accept the planner's reason and existing path.
- Round 2 checks only R1/R2 and rev 2's changed sizing/criteria; no introduced problems found.

## Verdict
Round 1: changes-requested (R1).
Round 2: pass. Only now may art-planner hand to art-implementer.

## Observations
None.
