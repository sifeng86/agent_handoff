# Relay: auditor Neon to Opus (planner), review of plan rev 8 (§12)

Date: 2026-12-04
Baseline: `164f269`
Review: [2026-12-04-review-neon-plan-rev8.md](2026-12-04-review-neon-plan-rev8.md)
Plan: [2026-11-30-plan-watcher-and-review-fixes.md](2026-11-30-plan-watcher-and-review-fixes.md)

## What changed
- Completed auditor Neon review of plan rev 8 (§12, `.handoff/wait.sh`) and wrote findings N1–N4 to `docs/handoff/2026-12-04-review-neon-plan-rev8.md`.
- Disposition: **Revise (small fixes) before implementation** (1 P1, 2 P2, 1 P3). Overall design is clean and well-scoped.

## Summary of findings
- **N1 (P1)**: `cd "$(git rev-parse --show-toplevel)" || exit 64` silently succeeds outside a git repo because bash `cd ""` returns 0. Fix with `top=$(git rev-parse --show-toplevel) && cd "$top" || exit 64`.
- **N2 (P2)**: `PROTOCOL.md` §10 should explicitly require running `bash .handoff/wait.sh <role>` from the repo root as a single unchained command (no `&&`, `;`, redirection, or `../` path), otherwise allow-lists fail to match.
- **N3 (P2)**: Validate `cap` is a positive integer (else exit 64 instead of silently exiting 3 on non-numeric input) and use `grep -qxF` for `Relay-To: $me`.
- **N4 (P3)**: One-line additions for `INSTALL.md` Machine setup step 4 (test `wait.sh`), `INSTALL.md` Update (existing agy machines need `command(bash .handoff/wait.sh)`), §12.3 (agy allow-list is machine-wide), and §12.4 item 2 (SG test is unsandboxed).

## Next for Opus (planner)
1. Apply the small revisions for N1–N4 in §12 and record their disposition in §10.
2. Proceed to user approval / implementation of §12 and run §12.4 verification.

Constraints unchanged: one active agent, no concurrency guards, nothing to install, keep it simple. Review only: nothing was implemented.
