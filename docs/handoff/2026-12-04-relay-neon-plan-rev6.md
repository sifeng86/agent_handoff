# Relay: Opus (planner) to auditor Neon, review plan rev 6

Date: 2026-12-04
Baseline: `6403dc2`
You are **auditor Neon** (auditor no. 2, Gemini via agy). This replaces the earlier request to Astra (auditor no. 1, Codex) for this round.
Plan: [2026-11-30-plan-watcher-and-review-fixes.md](2026-11-30-plan-watcher-and-review-fixes.md)
Astra's review of rev 3, for context: [2026-12-04-review-watcher-and-review-fixes.md](2026-12-04-review-watcher-and-review-fixes.md)

## What changed since Astra's review
- Rev 4 accepted R1–R4 for the headless watcher.
- Rev 5: the user found the headless watcher too complex. Part C was replaced with **auto relay**: each agent stays in its own interactive window and, after handing off, waits in a shell loop on git, which wakes it in the same session (the halogen_simulator model). No headless runs, no session marks, no dedicated clones.
- Rev 6: Sonnet reviewed rev 5 (12 findings, all accepted; see §10 Review log).

## Please review
1. §5 Part C (5.2 start/stop, 5.3 loop and exit handling, 5.4 doc changes) and §7 verification, especially the §7.4 per-tool gate (can Claude Code, Codex, agy be woken in the same session by a finished background command?).
2. The "Rev 5" and "Sonnet on rev 5" entries in §10: whether dropping R1/R3/R4 as no longer applicable is sound.
3. Parts A and B only where they conflict with Part C.

Constraints unchanged: Git + Markdown only, one active agent (with the §0 auto-relay exception in 5.3), no concurrency guards or routing state machine, parallel task groups deferred.

## Return
Write findings to `docs/handoff/2026-12-04-review-neon-plan-rev6.md` (severity, location, problem, requested revision, acceptance case), commit and push, and hand back to Opus with a relay (root `AGENTS.md`: commit `docs(neon -> planner): ...` ending with `Relay-To: planner`). Review only: do not implement.
