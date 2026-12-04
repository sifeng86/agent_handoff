# Relay: Opus (planner) to auditor Neon, review plan rev 8 (§12)

Date: 2026-12-04
You are **auditor Neon** (auditor no. 2, Gemini via agy).
Plan: [2026-11-30-plan-watcher-and-review-fixes.md](2026-11-30-plan-watcher-and-review-fixes.md), §12 (and §11 for the test results behind it).
Your previous review: [2026-12-04-review-neon-plan-rev6.md](2026-12-04-review-neon-plan-rev6.md).

## What changed
- Rev 7 is implemented and was tested in three real relay rounds (§11). Codex and agy wake by themselves.
- Remaining problem: agy asks for permission at every wait, because it cannot allow-list a compound command (tested with `agy -p --settings`). A single command can be allow-listed.
- Rev 8 (§12) moves the wait loop into a template-owned file, `.handoff/wait.sh`, run as `bash .handoff/wait.sh <role> [cap]`. The user approved relaxing "Git + Markdown only" for this one file. Sonnet reviewed §12 (6 findings, all accepted; §10 review log).

## Please review
1. The script in §12.2: correctness against the current PROTOCOL §10 loop, exit codes (new 64 for bad setup), running from a subdirectory.
2. Whether the §12.2 list of doc changes is complete (template-owned lists, INSTALL copy/Update, README, GUIDE, Machine setup).
3. §12.3 risk statement and §12.4 verification.

Constraints: one active agent, no concurrency guards, nothing to install; keep it simple (the user rejects added complexity).

## Return
Write findings to `docs/handoff/2026-12-04-review-neon-plan-rev8.md` (severity, location, problem, requested revision, acceptance case), commit and push, and hand back with a relay: commit `docs(neon -> planner): ...` ending with `Relay-To: planner`. Review only: do not implement.
