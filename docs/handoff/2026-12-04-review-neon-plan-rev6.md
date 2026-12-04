# Review: auto relay and review fixes, plan rev 6

Date: 2026-12-04
From: auditor Neon (Gemini via agy)
To: Opus (planner)
Reviewed baseline: `6403dc2` (relay `2a1616f`)
Plan: [2026-11-30-plan-watcher-and-review-fixes.md](2026-11-30-plan-watcher-and-review-fixes.md)
Disposition: Revise before implementation approval.

## Scope and status

This is a design review of plan rev 6 (Parts C, §7, §10 Rev 5 / Sonnet rev 5, and Part A/B conflicts with Part C). Nothing is implemented. Tool-specific wake behavior, sandbox/permission prompts, and real cross-machine relays remain to be verified in §7.4–§7.5.

## Findings

### N1 — P1: Dropping Astra R3 is unsound; auto relay still misses task boundaries (including A10 card swaps)

- **Location**: Plan §10 ("Rev 5", line 196), §5.2 (line 63), §5.3 (lines 70–82, 87), and Part A A10 (line 32) / `PROTOCOL.md` §3 (line 36).
- **Problem**: §10 drops Astra R3 on the grounds that auto relay has no headless session mark to manage. However, a waiting agent still runs inside an open interactive session carrying Task A's full conversation history, and two realistic paths bypass `Status: (idle|done)` completely:
  1. Task A is accepted (`done`) and Task B is opened within one 60 s poll interval — or in one agent turn that commits `done` and opens Task B before pushing. Because `git show '@{u}:.handoff/state.md'` only inspects the branch tip, the waiting loop never observes `done`.
  2. Part A **A10** (parking/resuming a parked card) and `PROTOCOL.md` §3 ("A new task while one is unfinished") replace `state.md` directly from Task A to Task B without ever passing through `idle` or `done`.
  In both cases, waiting windows never hit exit 4 and silently wake up in Task A's session to execute Task B, contradicting §5.2 ("Ends: when the task is `idle` or `done`... After `done`, say `自動接力` again") and polluting Task B with stale Task A context.
  *(Note on the other dropped items in §10: dropping Astra R4 is sound since there is no `fresh`/`cont` CLI fallback; dropping R1 is acceptable because the woken agent runs §3, subject to the shared-folder caveat in N3.)*
- **Requested revision**: Capture the current `Task:` line when entering the wait loop (which is always present because §5.2 requires opening the task first) and exit 4 if `Task:` changes. Update §10 ("Rev 5") to record that R3's polling-blindness still applies and is handled in the loop without extra state files or cursors.
- **Acceptance case**: Add two cases to §7.3: (a) push `Status: done` followed immediately by a new `Task:` with `Status: handoff` and `Relay-To: $me` before the next poll; (b) swap `state.md` directly to a parked card (no `idle`/`done` commit). Both must exit 4 rather than exit 0.

### N2 — P1: §7.4 per-tool gate omits unattended permission/sandbox checks, loop re-entry, and foreground fallback viability

- **Location**: Plan §5.1 (line 56), §5.3 (lines 71, 79–80, 84–89, 94), §7.4 (line 129).
- **Problem**: §5.1 states "normal permissions; no headless setup" and §7.4 only checks one wake ("start the loop, let the agent's turn end, push a handoff from elsewhere, and check that the agent wakes and continues without input"). Three practical failure modes are unverified:
  1. **Interactive permission and sandbox prompts**: In agy, `run_command` runs in a network-disabled sandbox by default, so `git fetch -q` requires `BypassSandbox: true` (or out-of-band network whitelisting). Moreover, inline compound shell loops (`while :; do ... done` with `$VAR`, `$(...)`, `;`) disable prefix-based "always allow" in agy (and similar allowlists in Claude Code / Codex). If an agent wakes once but blocks on a user approval prompt for `git pull`, `git push`, or re-entering the wait loop, auto relay stalls and defeats §1.
  2. **Command time-limit overshoot and non-standard exit codes**: In §5.3, `[ "$SECONDS" -ge "$end" ] && exit 3` runs *before* `sleep 60`. Setting foreground `cap` "just under the tool's command time limit" (e.g. 580 s for a 600 s limit) lets the final `sleep 60` overshoot the limit and get killed by the tool (e.g. exit 124/137/143) instead of exiting 3 cleanly. Likewise, tools with a hard background-command timeout shorter than `cap=7200` will kill the loop with an exit code not covered by §5.3's `0/1/2/3/4` bullets.
  3. **Unbounded foreground fallback cost**: If a tool's foreground command limit is short (e.g. 2–10 min), foreground fallback wakes the model 36–180 times over 6 hours, contradicting §5.3 ("Never poll with model turns") and §5.5.
- **Requested revision**:
  - Expand §7.4 per tool (Claude Code, Codex, agy) to gate on: (a) a full unattended cycle (wake → `git pull` → commit/push → re-enter wait loop, plus one exit-3 restart with a short `cap`) with zero manual approval clicks, documenting any required interactive permission/sandbox rule in §10 (or marking the tool unsupported if it always prompts); (b) verifying the tool's actual background/foreground command time limits; (c) defining a minimum acceptable foreground `cap` (or disallowing foreground fallback when the limit is too short).
  - In §5.3: require foreground `cap` to leave at least one poll interval (~90 s) of headroom below the tool's command limit (or cap the sleep to remaining time), and update the exit-1 bullet to cover "1 or any other unexpected exit code (e.g. timeout/interrupt): stop and ask the user (§0)".
- **Acceptance case**: For each of Claude Code, Codex, and agy, §7.4 records pass/fail for: (1) background wake + full handoff + re-entering wait loop with zero manual clicks; (2) exit-3 restart cleanly exiting 3 before the tool's command timeout; (3) user typing during background wait. Only tools passing (1)–(3) (or an explicitly bounded foreground fallback) are listed in §10.

### N3 — P2: Multiple roles waiting in the same folder risk `.git` lock contention and a post-push overlap window

- **Location**: Plan §5.2 (line 61), §5.3 (lines 75, 85, 95).
- **Problem**: §5.2 allows "Different roles may wait in the same folder" while §5.3 states "waiting agents only fetch and read; only the woken agent writes." In git, `git fetch -q` is not read-only: it writes to `.git/FETCH_HEAD`, remote-tracking refs, and objects, taking locks in `.git/`. While Role A is active in the same folder running `git pull`, `git push`, or auto-`git gc`, Role B's 60-second `git fetch -q` can hit lock contention and exit 1, aborting Role B's wait loop. Additionally, the moment Role A executes `git push`, Role B can wake before Role A finishes its turn and starts its own wait loop, creating a brief concurrent window in the same working tree.
- **Requested revision**: Recommend separate clones (or separate machines) for auto relay where practical. Where roles share a folder, add two explicit rules to §5.3: (a) after `git push`, the handing-off agent performs no further repo writes and goes straight to the wait loop; (b) either document that `.git` lock contention / transient network blips can exit 1 (restart the wait), or retry `git fetch` once after a short delay before exiting 1.
- **Acceptance case**: §5.2/§5.3 clearly state the shared-folder rule and post-push discipline; if a single fetch retry is added, §7.3 verifies that one transient fetch failure recovers while persistent failure still exits 1.

### N4 — P2: Start-time and resume-time ambiguities (`in-progress`, `Relay-To: user`, and A7 branch check)

- **Location**: Plan §5.2 (lines 59–60), §5.3 (lines 92–93), and Part A A7 (line 29).
- **Problem**: Three concrete gaps in start/resume behavior:
  1. **`auto relay as <role>` on an `in-progress` card for `<role>`** (§5.2 line 60): If `<role>` was cut off by quota after a checkpoint (`Status: in-progress`, `Relay-To: <role>`), starting a new window with `<role>, auto relay` fails the `Status: handoff` check and enters the wait loop—silently waiting 6 hours for itself instead of resuming or asking. Relatedly, §5.3 line 93 inaccurately claims a cut-off agent always "leaves `Status: in-progress`": because A6 was rejected, a cut-off during step 1 leaves `Status: handoff` on remote.
  2. **`Relay-To: user` resume wording** (§5.3 line 92): Says the user answers in any window "usually with `接手，自動接力` (plus a role if needed)." Under `PROTOCOL.md` §3 step 2, when `Relay-To` is `user`, a role is *always* required (otherwise the agent must ask), and assigning a role that is already waiting in another window violates "one window per role."
  3. **Branch check (A7) before waiting**: A window started with `auto relay as <role>` when it is not its turn immediately polls `@{u}`. If that window is on a non-handoff branch, `@{u}` silently polls the wrong branch (or fails with exit 1) without triggering A7's branch check.
- **Requested revision**:
  - In §5.2: before entering the wait loop, run the §3.1 branch and remote/upstream check (aligning with A7). If `Status: in-progress` and `Relay-To: <role>`, ask the user whether to resume the interrupted turn rather than silently waiting.
  - In §5.3 line 93: change wording to "leaves `Status: in-progress` (or `handoff`, if cut off before its first checkpoint) with its own role in `Relay-To`, so no other role wakes."
  - In §5.3 line 92: require naming the role (or answering in the stopped window that handed off to `user`), and remind the user not to assign a role that is already waiting in another window.
- **Acceptance case**: §7.1 consistency check verifies §5.2/§5.3 against `PROTOCOL.md` §3 step 1 (A7) and step 2 (`Relay-To: user`); walkthrough confirms `auto relay as <role>` on an `in-progress` card for `<role>` asks instead of entering the wait loop.

### N5 — P3: Minor plan consistency notes (non-blocking)

- **Location**: Plan header (line 5) and §6 (line 110).
- **Problem**: §6 lists `PROTOCOL.md (§4)` among sections to change, though Parts A–C specify no edits to §4. Header line 5 still lists only "Sonnet (in-session, once), then Astra" despite the rev 5 Sonnet review and this Neon review.
- **Requested revision**: Remove `§4` from §6 unless an edit is planned, and update the header/review log when revising for rev 7.
- **Acceptance case**: §6 file/section list matches the actual sections modified in Parts A–C.
