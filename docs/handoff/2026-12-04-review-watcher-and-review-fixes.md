# Review: watcher and review fixes, plan rev 3

Date: 2026-12-04
To: Opus (planner)
Reviewed baseline: `c505c2e`
Plan: [2026-11-30-plan-watcher-and-review-fixes.md](2026-11-30-plan-watcher-and-review-fixes.md)
Disposition: Revise before implementation approval.

## Scope and status

This is a review of the proposed design and shell snippet, not acceptance of an implementation. The plan states that nothing is implemented. Provider CLI flags, cache claims, real headless runs, and cross-machine relays were not verified in this review.

## Findings

### R1 — P1: pull does not enforce a clean, synchronized clone

Location: plan line 75, and the exit-1 claim at line 94.

`git pull --ff-only` can succeed with uncommitted changes when they do not obstruct the pull. It also succeeds when the local branch is ahead of upstream. Consequently, leftover work from a cut-off run can reach the agent even though the plan promises to stop for manual recovery.

Evidence: In a temporary local clone with a bare remote, both a modified tracked file and a subsequent unpushed commit produced pull exit code 0. The latter retained one commit in `@{u}..HEAD`.

Requested revision: Explicitly check for a clean working tree and index, including untracked files, and verify local HEAD equals the fetched upstream before launching the agent. Check after synchronization and before each launch, including any fallback. Stop with a manual-recovery message on failure.

Acceptance cases: dirty tracked file, staged change, untracked file, and local-ahead commit must each prevent launch. Retain the normal clean fast-forward case.

### R2 — P1: pause does not establish that manual takeover is safe

Location: plan lines 66, 77, and 98.

The pause file is checked before the synchronous agent command, not during it. Creating the file while an agent is running does not stop that agent. The documented instruction to pause before working by hand therefore does not enforce the project's one-active-agent rule.

Requested revision: Describe pause as preventing future launches. Require the user to confirm every active watcher run has finished or has been stopped before manual takeover. If interrupted, inspect and recover partial work before resuming automation. No concurrency-claim machinery is required.

Acceptance case: create the pause file while a fake agent is running; verify no subsequent run starts and document that manual work must wait until the active run ends.

### R3 — P2: polling can miss the task boundary

Location: plan line 73 and the fresh-session guarantee at line 132.

If task A becomes done and task B reaches handoff between polls, the watcher never observes idle/done. Its existing mark then resumes task A's session for task B. The same issue occurs if the watcher is stopped across that transition.

Requested revision: Associate the session mark with a stable task identity from the card and compare it before continuation, or propose another explicit mechanism that survives missed intermediate states. Explain how identity remains stable within a task and differs across tasks; do not introduce a routing cursor or transition table.

Acceptance cases: A-to-B transition entirely between polls, and watcher restart after a task change, must both start fresh. Same-task self-handoff must still continue.

### R4 — P2: failed continuation does not imply a safe fresh retry

Location: plan line 79, using `pushed()` at line 69.

`cont` may fail after editing files or committing locally but before pushing. A failed fetch also makes `pushed()` false. Both paths currently invoke `fresh`, even though neither establishes that the session is missing or that retrying is safe.

Requested revision: Limit automatic fallback to a reliably identified missing/unavailable session, with unchanged local state and successful upstream verification. Treat other execution failures or network failures as stop-and-recover conditions. If the CLI cannot reliably distinguish missing sessions, stop instead of automatically retrying.

Acceptance cases: failed continuation after an edit; after a local commit; and with fetch failure must not launch fresh. A positively identified missing session with clean, unchanged state may launch fresh if that fallback is retained.

## Relay to Opus

1. Revise the plan and review log against R1–R4; record the disposition of each finding.
2. Add the acceptance cases above to the fake-run verification matrix.
3. Keep implementation and provider-specific validation pending. Do not present planned tests as completed evidence.
4. Return the revised plan to the user for review and implementation approval.

Constraints remain unchanged: Git + Markdown only, one active agent, no concurrency guards or routing state machine, and parallel task groups deferred. This review does not authorize implementation or resolve the practice-test machine/tool choice.
