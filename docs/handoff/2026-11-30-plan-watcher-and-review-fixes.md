# Plan: §10 auto relay, full-review fixes, relay-practice adoptions

Date: 2026-11-30. Baseline: `83340d5`. Author: planner (Claude Opus).
Status: rev 8, implemented (§11, §13), accepted by the user 2026-12-04.
Reviews: Sonnet on each rev, then one auditor chosen by the user (Astra on rev 3, Neon on rev 6).

## 1. Goal
1. Fix the defects found by the full Sonnet review of `83340d5`.
2. Adopt two practices from the user's working relay rules (lucky-six-numbers-generator, halogen_simulator).
3. Turn PROTOCOL §10 into **auto relay**: each agent stays in its own window; after handing off, it runs a shell loop that waits on git and wakes it when its role's turn comes, in the same session. This is how the user's halogen_simulator relay works.

The main use is automation, not long tasks: relays often come back within 10–15 minutes, and the user should not have to switch windows to wake each agent.

Binding constraints (root `AGENTS.md`): Git + Markdown only, no installed tooling; one active agent; `state.md` is the single source of truth; trailers are logs only; install never overwrites; agent-facing files in English; keep rules short.

## 2. Out of scope
- **Parallel task groups** (several cards, one agent per card, a shared-resources field). The user runs this in practice, but it changes the "one active agent" decision; deferred until the user decides. See §8, Q1.
- Concurrency guards (claiming a turn), CRLF/worktree handling in shell snippets, protected default branches.
- Per-provider git author identities.

## 3. Part A: full-review fixes
| # | Problem | Change | Files |
|---|---|---|---|
| A1 | Local-only install (offered by INSTALL 2.1) fails every session: §3.1 pull fails, and the agent asks. | §3.1 and §5: pull and push only "if the repo has a remote"; without one, say so once per session. Same qualifier in template/AGENTS.md rule 3. | PROTOCOL §3, §5; template/AGENTS.md |
| A2 | After a quota cut-off, the user can switch machines and lose work that was never pushed. | GUIDE: "Old machine still reachable? First ask an agent there to commit `wip` and push." | GUIDE |
| A3 | "accepted" / "驗收通過" is not a task-mode trigger, so a fresh agent may refuse to write. | Add "or accepts finished work ('accepted' / '驗收通過')" to the task-mode triggers in PROTOCOL §2 and template/AGENTS.md rule 1; GUIDE already lists it. | PROTOCOL §2, template/AGENTS.md |
| A4 | `AGENTS.md` symlinked to `CLAUDE.md` would import itself. | INSTALL 4.6: "If both resolve to the same file, skip." | INSTALL |
| A5 | The install commit can sweep in the user's files. | README step 7: `git add "$A/.gitkeep"` instead of `"$A"`. INSTALL Step 1: note uncommitted edits in `AGENTS.md`/`CLAUDE.md`, and ask before appending to them. | README, INSTALL |
| A7 | The session start never checks the branch. | §3.1: "Not on the handoff branch (§0): ask." | PROTOCOL §3 |
| A8 | The push sends unrelated unpushed commits too. | INSTALL Step 1: count `@{u}..HEAD`; show it in the Step 3 summary. | INSTALL |
| A9 | Root rule "Ad-hoc roles outside the Pipeline never touch state.md" contradicts PROTOCOL §3 (a directly assigned role may take over). | Reword to "One-off (report-only) roles never touch `state.md`." | root AGENTS.md |
| A10 | A parked card has no way back, and a task cannot be cancelled. | §3: "Resume a parked task: the user names the file; park the current card the same way, then copy it back. Cancel: only on the user's word; `Status: done`, `Relay-To` empty, `Decisions: cancelled by user`." Same wording in GUIDE. | PROTOCOL §3, GUIDE |
| A11 | §3 hardcodes `docs/handoff/` for parking. | Write "the artifacts folder (§8)". | PROTOCOL §3 |
| A12 | Small items: secrets check before the first push to a new remote; README says memory goes "only to that role" (wrong without a named role); GUIDE has no way to check status. | INSTALL 2.1 (scan tracked files for `.env`, keys); README Use table; GUIDE row "What's the status? → ask any agent". | INSTALL, README, GUIDE |
| A13 | README "Tool environment notes" duplicates INSTALL "Headless setup". | Replace with a pointer. | README |

Rejected from the review: A6 (claim the turn by pushing `in-progress` at session start) is a concurrency guard (project decision) and adds a commit per session. CRLF and worktree fixes don't fit the user's setup (Linux, plain clones). The README/GUIDE overlap stays, because the readers differ (people evaluating the template vs. users of an installed project). The legacy `.agent-state.md` rule is kept in three places, because it is a hard rule in template/AGENTS.md.

## 4. Part B: adopted relay practices
| # | Practice (source) | Change | Files |
|---|---|---|---|
| B1 | Acceptance reviews **all** new commits, including ones without relay lines (lucky-six CLAUDE.md §流程 7) | planner `Does`: "Verify by running checks, and review every commit since the spec, not only the result file." | roles/planner/role.md |
| B2 | Readable handoff subjects, e.g. `docs(規劃者 Opus → 網站實作者 Codex): ...` (both repos) | §6.3: suggested subject `<type>(<from> -> <to>): <summary>`, e.g. `docs(planner -> implementer): spec JWT auth`; optional, a log only. | PROTOCOL §6, example steps |

Not adopted: trailer-based turn signaling (`state.md` already decides the turn, and it needs no cursor); split CLAUDE.md/AGENTS.md per provider (roles live in `roles/`); round counters (§6 already sends a repeated issue to `user`); project-specific production rules (they belong in each project's `AGENTS.md`).

## 5. Part C: auto relay (replaces §10)

### 5.1 Why
Each relay currently needs the user to open or switch to the next agent's window and say `接手`. With auto relay, the user opens one window per participating agent once, and the agents take turns by themselves until the task needs the user.

The agent waits inside its own interactive session, not as a headless run started by a script (rev 1–4). That keeps everything an interactive agent already has:
- waiting runs in the shell, so it costs no model tokens; only waking and working do;
- the same session continues, so context and prompt cache carry over (no session bookkeeping);
- the agent can still ask the user in its window;
- no session bookkeeping and no extra clone. The tool must still let `git` and the loop run without a click each time (§7.4, Neon N2).

### 5.2 Start and stop
- **Start**: open the task first. Then, in the window that should work now, say `接手，自動接力` / `resume, auto relay`; in each other window, `<role>，自動接力` / `auto relay as <role>`.
- **Before the first wait**: the §3.1 checks (handoff branch, pull). Then, with a role named: if it is that role's turn (`Status: handoff`, `Relay-To: <role>`), work now; if the card is `in-progress` with that role (an interrupted turn, or another window still working), ask the user; otherwise wait. This is not a direct takeover (§3) unless the user says so.
- **One window per role.** Different roles may wait in the same folder; separate folders or machines are safer. Pushing is the last thing a turn does; then the agent goes straight to the wait.
- **Needs a remote** with an upstream branch (a local-only install has no relay to wait for).
- **Ends**: when the task is `idle` or `done`, when the card's `Task` line changes (a new or parked task), or when this agent hands off to `user`. Then say `自動接力` again in each window for the next task.
- **Stop by hand**: the pause file (all waits in that folder), or interrupt the agent in its window.
- A plain `接手` without `auto relay` works as today: hand off and stop.

### 5.3 The loop (PROTOCOL §10)
The current §10 loop, plus a time cap and an exit when this session's task is no longer on the card:

```bash
me=<role> cap=7200   # seconds: 2 h in the background; in the foreground, the tool's command time limit minus 90
end=$((SECONDS+cap)) task=$(grep -m1 '^Task:' .handoff/state.md)   # the task this session works on
while :; do
  [ -f .git/HANDOFF_PAUSE ] && { echo "handoff-wait: paused" >&2; exit 2; }
  git fetch -q || { echo "handoff-wait: fetch failed" >&2; exit 1; }
  s=$(git show '@{u}:.handoff/state.md') || { echo "handoff-wait: no upstream state" >&2; exit 1; }
  printf '%s\n' "$s" | grep -qxE 'Status: (idle|done)' && exit 4
  printf '%s\n' "$s" | grep -qxF "$task" || exit 4                  # another task on the card
  printf '%s\n' "$s" | grep -qx 'Status: handoff' && printf '%s\n' "$s" | grep -qx "Relay-To: $me" && exit 0
  [ "$SECONDS" -ge "$end" ] && exit 3
  sleep 60
done
```

What the agent does with each exit (bullets in §10):
- **0, your turn**: `git pull --ff-only`, then Session Start again (§3: re-read `state.md`, the artifacts, and `git status`; other roles changed them meanwhile), and work. After your handoff, wait again, unless you handed off to `user`: then tell the user what is needed and stop.
- **3, time cap**: run the loop again and do nothing else. After about 6 h in total without a turn, stop and tell the user (an agent may have been cut off).
- **4, task not active** (`idle`, `done`, or a different `Task` line, e.g. a new or parked task; Neon N1): stop and tell the user. A new task starts in a fresh conversation.
- **2, paused**: stop and tell the user. Wait again only when the user asks.
- **1, error**: run the loop once more (a fetch can fail on a network blip or a `.git` lock held by another role in the same folder); if it fails again, ask the user (§0).
- **Any other exit code** (the tool killed or interrupted the command): stop and ask the user.

Other rules (bullets in §10):
- **`Relay-To: user`**: the user answers in the window that handed off (`接手，自動接力`), or names a role in another window that is not already waiting. Other windows keep waiting for their roles.
- **Cut-off agent** (quota): it leaves `Status: in-progress` (or `handoff` to itself, if cut off before its first checkpoint) with its own role in `Relay-To`, so no other role wakes; the 6 h stop tells the user. The user says `接手` in any window to continue that role; §3 step 4 handles its uncommitted work.
- **Background if the tool can be woken**: run the loop as a background command when the tool wakes the agent when it ends (Claude Code: `run_in_background`); otherwise in the foreground with `cap` 90 s under the tool's command time limit, so the last `sleep` cannot overrun it. Foreground is allowed only if that limit is at least 30 min (at most about 12 restarts in 6 h); below that the tool is not supported. Never poll with model turns or short sleeps. §10 lists only the tools that passed §7.4, with any permission rule they need.
- **One active agent holds**: waiting agents only fetch and read; only the woken agent writes. §0 gets one exception: under auto relay, the handoff itself passes the work, so the user need not stop the previous agent.
- **Pause**: `touch .git/HANDOFF_PAUSE` in each folder where agents wait. It stops waits at their next check, not an agent that is already working (Astra R2): before working by hand, let that agent finish or stop it, and check `git status`.
- **Exact lines**: the card lines must match exactly; a stray trailing space means no wake, and the 6 h stop reports it.

### 5.4 Doc changes
- PROTOCOL §0: the auto-relay exception (5.3). §2: "starts auto relay" among the task-mode triggers. §3: one line, "`auto relay as <role>` waits for that role's turn; it is not a takeover; see §10."
- PROTOCOL §10: retitle "Optional: auto relay"; 5.2, the loop, and the bullets above.
- template/AGENTS.md rule 1: "or starts auto relay" among the task-mode triggers.
- GUIDE: two rows in "What to say" (`接手，自動接力`; `<role>，自動接力`) and a short "Auto relay" paragraph: open the task first, one window per role, how it ends, how to pause, restart for the next task.
- README "How it works": one line pointing to GUIDE.

### 5.5 Cost
Waiting is a shell loop: one `git fetch` per minute, no model tokens. Each wake costs one turn plus the work; each restart at the time cap costs one short turn. The session stays the same, so the prompt cache is reused while it lasts.

## 6. Files to change
PROTOCOL.md (§0, §2, §3, §5, §6, §10), template/AGENTS.md (rules 1 and 3), GUIDE.md, roles/planner/role.md, INSTALL.md, README.md, root AGENTS.md, examples/jwt-walkthrough (only where the subject convention or §10 appears), and `.agent-state.md`.

## 7. Verification
These are planned checks, not results.
1. **Consistency grep** across PROTOCOL, template/AGENTS.md, GUIDE, README, INSTALL, roles, and the example:
   - statuses and task-mode triggers (§0, §2, rule 1, GUIDE: auto relay);
   - §5.2/§5.3 against PROTOCOL §3 step 1 (branch check, A7) and step 2 (`Relay-To: user` needs a named role);
   - `docs/handoff` hardcodes;
   - §10 references.
2. **Local-only install**: run Claude in a scratch folder with no remote.
   - After the install, `git status` shows no stray tracked or untracked files (A5).
   - In a new session, `resume` skips pull and push without asking.
3. **The loop alone** (no model), with a bare local remote and scripted pushes to the card:
   - my turn: exit 0;
   - another role's turn, `Status: in-progress` with my role, `Relay-To: user`: keeps waiting;
   - `idle`, `done`: exit 4;
   - `done` and a new task with `Status: handoff`, `Relay-To: me` pushed between two polls: exit 4, not 0;
   - the card swapped straight to a parked task (no `idle`/`done`): exit 4;
   - pause file: exit 2;
   - cap reached (a short `cap`): exit 3;
   - fetch failure, no upstream: exit 1;
   - `Relay-To: me ` with a trailing space: no wake.
4. **Gate per tool** (Claude Code, Codex, agy), recorded as pass/fail; only tools that pass are listed in §10 (Neon N2):
   - **Full unattended cycle with zero clicks**: start the loop, let the agent's turn end, push a handoff from elsewhere; the agent wakes, pulls, commits, pushes, and re-enters the loop without any approval prompt. Note the permission or sandbox rule each tool needs (e.g. agy's sandbox blocks network for `git fetch`; allow-lists may not match a compound loop) and put it in §10.
   - **Time limits**: the tool's real background and foreground command limits; a short `cap` exits 3 cleanly before the limit, and the restart works.
   - **User input**: the user can still type during a background wait.
   - A tool that fails gets the foreground fallback only under 5.3's 30-min rule; otherwise §10 says it is not supported, and the user is told.
5. **Real relay** on `sifeng86/handoff-practice`: two agents in auto relay on two machines (Q2), a small task with pipeline `implementer → reviewer → user`. Expected:
   - both wake in turn and hand off with no manual step until `Relay-To: user`;
   - the agent that handed to `user` stops; the other keeps waiting;
   - after `驗收通過`, the other stops (exit 4).
   Record the usage each tool reports per wake.
6. **Snippet checks**: `bash -n`, plus `shellcheck` if available.

## 8. Open questions for the user
- Q1. Support parallel task groups (several cards)? Deferred; it changes the one-active-agent decision.
- Q2. Which agents and machines play which role in the practice relay (proposal: local Codex = implementer, SG agy = reviewer)?

## 9. Risks
- A tool may not wake the agent from a background command, or may prompt for permission each time: the foreground fallback costs a short turn per time limit, or the tool is not supported (§7.4 decides).
- Windows must stay open. A quota cut-off ends that agent's part; the 6 h stop tells the user, who resumes in another window.

## 10. Review log
### Sonnet (2026-11-30), on the draft
| # | Finding | Decision |
|---|---|---|
| 1 | The pause check was skipped when it was my turn | Accepted. Pause is checked every loop and right before the run (5.2). |
| 2 | Exit 3 broke same-role self-handoff; a pushed `in-progress` checkpoint made the watcher idle forever | Accepted. Exit 3 only when nothing was pushed, or when `Relay-To: me` without `Status: handoff`. |
| 3 | Race between fetch and pull; "you are <role>" would act as a user assignment | Accepted. The turn is re-checked after the pull; the prompt stays `resume`. |
| 4 | A watcher can run while the user works by hand (breaks §0) | Accepted. Dedicated clone; pause before working by hand (5.2, GUIDE). |
| 5 | Headless cannot ask | Accepted. A §10 line turns "ask the user" into `blocked` → `user`. |
| 6 | Pull failure on a dirty tree or local commits | Accepted. The message says why; resume by hand. |
| 7 | Push race | No change needed: §5 rebase-retry applies; a failed retry gives exit 3. |
| 8, Q3 | The `me=user` notify watcher was underspecified | Accepted as a cut (Q3). |
| 9 | A1 needs §5 and template rule 3 wording | Accepted (A1 row). |
| 10 | A10 cancel wording must match §4 | Accepted (A10 row). |
| — | A3 must also go into template/AGENTS.md rule 1 | Accepted (A3 row). |
| — | B2 example should use English role names | Accepted (B2 row). |
| — | Exact-line matching (CRLF, trailing spaces) | Accepted as one §10 bullet ("exact lines"). |
| — | Verification gaps; test with a fake `run` | Accepted (§7.3). |
| — | Drop `timeout 4h` | Not accepted. Kept as one optional line, because a hung run would otherwise block the watcher forever. |
| — | Merge the README and INSTALL pointers | Accepted (5.4). |

### Rev 2 (2026-11-30), user input
- Short relays (10–15 min) are the main use, so the watcher continues the role's session by default. It starts fresh only after long waits, near compaction, or on a machine or account change (5.5).
- The in-session wait stays as option A; the watcher is option B (5.1).
- Cache facts were checked against current docs (5.5). The fresh-vs-continue cost is measured in §7.5.

### Sonnet (2026-11-30), on rev 2
| # | Finding | Decision |
|---|---|---|
| 1 | The mark was set before a session existed, so a failed first run poisoned later runs | Accepted. The mark is set only after a run that pushed; a failing `cont` falls back to `fresh` only if nothing was pushed (fallback removed in rev 4, Astra R4). |
| 2 | `--last` is per directory, not per role | Accepted. One watcher per dedicated clone, no manual runs there; a single mark name. |
| 3 | A continued session might trust its stale context; "no files are re-read" contradicted §3 | Accepted. The prompt makes it redo §3, and the claim is removed. |
| 4 | §7.4 lacked the checks that decide whether the commands work | Accepted (§7.4 list). |
| 5 | Fake-run cases for the mark | Accepted (§7.3). |
| 6 | The 5.5 rule was not actionable headless | Accepted. Always continue; fresh is automatic at the first run and for a new task; delete the mark after an account switch. |
| 7 | Confidence labels | Accepted (5.5 "Confidence"). |
| 8 | The script hardcoded Codex | Accepted. `fresh()`/`cont()` are the only per-tool lines; §10 lists the pairs. |
| 9 | Session text was duplicated | Accepted. The §10 bullet is short; 5.5 is the plan's reasoning. |
| 10 | One session grows across tasks | Accepted. The mark is removed at `idle`/`done` (replaced by the `Task` match in rev 4, Astra R3). |

### Astra (2026-12-04), on rev 3 ([review](2026-12-04-review-watcher-and-review-fixes.md))
| # | Finding | Decision |
|---|---|---|
| R1 (P1) | `git pull --ff-only` succeeds with a non-conflicting dirty tree and with local commits ahead, so leftovers reach the agent | Accepted. `synced()` after the pull and before every launch: no `git status --porcelain` output and `HEAD` equals `@{u}`; otherwise exit 1. There is no fallback launch left to guard (R4). Four cases in §7.3. |
| R2 (P1) | The pause file does not stop a running agent, so "pause, then work by hand" can break §0 | Accepted. Pause is described as stopping future launches; the user waits until the watcher has exited `paused`, which only happens between runs. A killed run is recovered by hand first; the clean-clone check enforces it. No claim machinery. |
| R3 (P2) | Clearing the mark at `idle`/`done` misses a task boundary that passes between polls or while the watcher is stopped | Accepted. The mark holds the card's `Task` line; continue only if it matches. PROTOCOL §4 keeps `Task` fixed for a task's life. No cursor or transition table: the identity is a field the card already has. The `idle`/`done` removal is dropped as redundant. |
| R4 (P2) | A failed `cont` (or a failed fetch) falls back to `fresh` without knowing it is safe | Accepted. No automatic fallback at all: the CLIs give no reliable "session missing" signal. Any non-zero run, empty push, or fetch failure stops (exit 3 or 1). A lost session after an account switch needs `rm .git/HANDOFF_SESSION`. |

### Rev 5 (2026-12-04), user input
The user found rev 4 too complex and pointed to halogen_simulator, where each agent waits in its own session and the relay runs smoothly. All the complexity came from headless runs (no window): session marks, task identity, headless permissions, "ask" rewritten as `blocked`, dedicated clones, and the stop conditions around them. Part C now keeps the agent in its window and lets it wait in the shell (5.1).

Effect on earlier findings (corrected in rev 7, Neon N1: R3's missed task boundary still applies and is handled by the `Task` check in the loop): the watcher-specific findings (Astra R1, R4; most Sonnet rev 2 findings) no longer apply, since there is no headless launch and no session to manage; the woken agent runs §3 itself. Astra R2 stays as the pause wording, and exact-line matching stays.

### Sonnet (2026-12-04), on rev 5
| # | Finding | Decision |
|---|---|---|
| 1 (P1) | Two windows for the same role both wake | Accepted as a rule: one window per role; a role-less start only in the window that works now. No detection machinery. |
| 2 (P1) | §0 says the user stops the current agent before another role works | Accepted. §0 exception under auto relay; "starts auto relay" in §2 triggers. |
| 3 (P2) | `Relay-To: user` left open (which window, stale loops) | Accepted. The agent that hands to `user` tells the user and stops; the user restarts in any window. |
| 4 (P2) | Restarts at the cap never end | Accepted. Stop and tell the user after about 6 h without a turn. |
| 5 (P2) | `idle`, new tasks after `done` | Accepted. Exit 4 for `idle` or `done`; open the task first; restart after `done` (GUIDE). |
| 6 (P2) | Quota cut-off wakes nobody | Accepted. Covered by the 6 h stop and one bullet. |
| 7 (P2) | A named role that already has the turn should work now | Accepted (5.2). |
| 8 (P3) | Cap as a variable; needs a remote | Accepted. The pause-before-fetch order replaces the current loop, so nothing drifts. |
| 9 (P3) | "User says stop" cannot work in a foreground loop | Accepted: pause file or interrupt the agent. |
| 10 (P2) | Waking is unverified for Codex and agy | Accepted. §7.4 is a per-tool gate; §10 lists only tools that pass. |
| 11 (P3) | §7 gaps | Accepted (§7.1, §7.3, §7.5). |
| 12 (P3) | Cuts | Accepted: cache speculation, Part C-unrelated risks, Q3, and the INSTALL line removed; the Rev 5 log shortened. |

### Auditor Neon (2026-12-04), on rev 6 ([review](2026-12-04-review-neon-plan-rev6.md))
| # | Finding | Decision |
|---|---|---|
| N1 (P1) | Dropping Astra R3 was wrong: `done` → new task between polls, or a parked-card swap, never shows `idle`/`done`, so a session wakes into another task | Accepted. The loop records the `Task` line at start and exits 4 when the card shows another, checked before the my-turn test. One line, no state file. Two §7.3 cases. A smoke run of the loop on a scratch bare repo (rev 7) gave the expected exit for: my turn 0, another task handed to me 4, done 4, idle 4, short cap 3, pause 2, trailing space no wake; the full §7.3 set is still pending. |
| N2 (P1) | §7.4 misses permission and sandbox prompts, the full cycle, real time limits, `cap` overrun, unknown exit codes, foreground cost | Accepted. §7.4 gates on a zero-click full cycle, real limits, and user input; `cap` is 90 s under the limit; other exit codes stop and ask; foreground only if the limit is at least 30 min. |
| N3 (P2) | Same-folder roles: `.git` lock on fetch, overlap after push | Accepted in part. Exit 1 runs the loop once more before asking; pushing is the last action of a turn; separate folders are noted as safer. Same-folder use stays allowed (no clones required, user preference). |
| N4 (P2) | Start on an `in-progress` card waits 6 h; cut-off wording; `Relay-To: user` needs a role; branch check before waiting | Accepted. §3.1 checks before the first wait; `in-progress` for my role asks the user; wording fixed for the cut-off and `Relay-To: user` bullets; §7.1 case. |
| N5 (P3) | §6 lists §4; header outdated | Accepted. |

## 11. Verification results (2026-12-04, implementation `c43cbea` and later)
- 7.1 Consistency grep: done; INSTALL "Headless setup" renamed "Machine setup" everywhere.
- 7.2 Local-only install (Claude, scratch repo): `resume` worked without asking, no pull/push, said once there is no remote; the user's untracked file stayed out of the install commit.
- 7.3 Loop alone: 13 cases, all expected exits (my turn 0; other role, `in-progress` with my role, `Relay-To: user`, trailing space: wait then 3; `done` then a new task to me between polls 4; parked swap 4; `idle` 4; `done` 4; pause 2; fetch failure 1; no upstream 1; wake during a background wait 0).
- 7.4/7.5 Real relay on handoff-practice, three rounds:
  - Round 1: Codex (VS Code) implementer, agy (SG) reviewer. agy woke by itself; the user could type during waits; both asked for permissions.
  - Round 2: roles swapped. Codex woke by itself, no prompts after the start. agy `--mode auto` was unavailable (no terminal sandbox: Ubuntu 24.04 AppArmor restricts user namespaces) and asked for everything.
  - Round 3: agy with a machine-wide allow-list (INSTALL "Machine setup"). agy asked twice in the session (the test command and the wait loop, each approved "always"), nothing for edits, new files, or git. Codex woke by itself again.
  - Result: Codex and agy pass under the user's criterion (a few approvals at session start, none after). Claude Code was not a relay participant; its `run_in_background` wake is used daily in this session.
  - Note: `command(me=)` does not match the loop (agy matches the whole `me=<role> cap=...` prefix), so the loop is approved once per session instead.

## 12. Rev 8: the wait loop becomes `.handoff/wait.sh`

### 12.1 Why
In round 3, agy asked for permission at every wait, even after "always". A test on SG with `agy -p` and `--settings` (2026-12-04) showed why: agy cannot allow-list a compound command. The inline loop was denied with `command(me=.*)` and with `command(me=)`, while a single command, `sh .handoff-wait.sh reviewer`, ran under `command(sh .handoff-wait.sh)`. Codex and Claude Code also remember "always" more reliably for a single command than for a multi-line script.

### 12.2 Change
- New template file `template/.handoff/wait.sh`, the §10 loop with the role and the cap as arguments:
  ```bash
  #!/usr/bin/env bash
  # Wait for <role>'s turn on the handoff card (PROTOCOL §10). Run as one command, from the repo root:
  #   bash .handoff/wait.sh <role> [cap-seconds]
  # Exit: 0 your turn, 1 fetch/upstream error, 2 paused, 3 time cap, 4 task over or another task on the card, 64 bad setup.
  [ -n "$1" ] || { echo "usage: bash .handoff/wait.sh <role> [cap-seconds]" >&2; exit 64; }
  top=$(git rev-parse --show-toplevel) && cd "$top" || exit 64
  me=$1 cap=${2:-7200}
  [[ $cap =~ ^[1-9][0-9]*$ ]] || { echo "handoff-wait: bad cap: $cap" >&2; exit 64; }
  task=$(grep -m1 '^Task:' .handoff/state.md)
  [ -n "$task" ] || { echo "handoff-wait: no Task line in .handoff/state.md" >&2; exit 64; }
  end=$((SECONDS+cap))
  while :; do
    [ -f .git/HANDOFF_PAUSE ] && { echo "handoff-wait: paused" >&2; exit 2; }
    git fetch -q || { echo "handoff-wait: fetch failed" >&2; exit 1; }
    s=$(git show '@{u}:.handoff/state.md') || { echo "handoff-wait: no upstream state" >&2; exit 1; }
    printf '%s\n' "$s" | grep -qxE 'Status: (idle|done)' && exit 4
    printf '%s\n' "$s" | grep -qxF "$task" || exit 4
    printf '%s\n' "$s" | grep -qx 'Status: handoff' && printf '%s\n' "$s" | grep -qxF "Relay-To: $me" && exit 0
    [ "$SECONDS" -ge "$end" ] && exit 3
    sleep 60
  done
  ```
- PROTOCOL §10: the inline loop is replaced by "run `bash .handoff/wait.sh <role>` as one command from the repo root, without `cd`, `&&`, `;`, or redirection, so the allow rule matches; in the foreground add the cap as the second argument". Exit table: rows say "run `wait.sh` again"; a new row, 64 (bad setup, e.g. no `Task` line): stop and ask. Reword "Wait with this loop", "Approve the wait loop", and "The loop matches exact lines"; shrink the "Tested" paragraph to one line.
- `wait.sh` is template-owned, like `PROTOCOL.md` and `GUIDE.md`, and always ships with them (a new PROTOCOL without `wait.sh` fails with exit 127). Every list and copy command names it:
  - root `AGENTS.md` (template-owned list; the project decision below);
  - INSTALL: Rules (the overwrite exception), Step 3 summary, Step 4.2 copy list, Update (diff, replace, and copy it together with PROTOCOL);
  - README: By hand (step 2 copies `.handoff/` whole, so only the Update text and its `cp` line change).
- INSTALL "Machine setup": agy adds `command(bash .handoff/wait.sh)`; Claude Code and Codex approve `bash .handoff/wait.sh` with "always" once per session. Reword the "wait loop" mentions there. Its step-4 test also runs `bash .handoff/wait.sh` (no argument: usage, exit 64) without a prompt. Update: a machine set up for agy before this change needs that rule added.
- GUIDE: "a shell loop on git" and "the wait loop" become `wait.sh`.
- Root `AGENTS.md` project decision, from "Git + Markdown only. No CLI, scripts to install, or other tooling." to "Git + Markdown, plus one template-owned shell file, `.handoff/wait.sh`, copied like PROTOCOL; nothing to install, no other tooling." (user approved, 2026-12-04).

### 12.3 Risk
Once approved, `wait.sh` runs without asking, so a change to it that arrives in a pull runs unprompted. Treat such a change like a change to any script you run, and update the file only from the template (the Update summary shows the diff). The same trust already applies to an allow-listed `git` and to test commands run after a pull. agy's rule is machine-wide: it applies to `.handoff/wait.sh` in every repo on that machine.

### 12.4 Verification
1. `bash -n`; the §7.3 cases rerun against the file (role and cap as arguments). Missing role, a bad or zero cap, missing `.handoff/state.md`, a card without `Task`, and a non-git folder (even with a `.handoff/state.md`) exit 64 with a message; run from a subdirectory, it works.
2. agy on SG (no terminal sandbox there, so this checks the allow-list only), headless with `--settings` and only `command(bash .handoff/wait.sh)` plus `command(git)`: the wait runs without a prompt.
3. Round 4 of the real relay (agy implementer, Codex reviewer): the user reports no prompt for any wait after the session start.

### Sonnet (2026-12-04), on rev 8 (§12)
| # | Finding | Decision |
|---|---|---|
| 1 (P1) | An empty `Task` (wrong folder, missing card) silently disables the task check | Accepted. `cd` to the repo root; no `Task` line exits 64 with a message. |
| 2 (P2) | The list of places to change was incomplete | Accepted (12.2 rewritten). |
| 3 (P2) | The risk was overstated and long | Accepted (12.3 shortened; the per-session alternative cut). |
| 4 (P3) | Usage exited 1, which means "retry" | Accepted: bad setup exits 64, "stop and ask". |
| 5 (P3) | Verification gaps | Accepted: setup-error cases added; the separate grep dropped. |
| 6 (P3) | Cuts | Accepted: no "never edit" rule in PROTOCOL; the "Tested" paragraph shrinks. |

### Auditor Neon (2026-12-04), on rev 8 ([review](2026-12-04-review-neon-plan-rev8.md))
| # | Finding | Decision |
|---|---|---|
| N1 (P1) | `cd ""` succeeds outside a git repo, so the root check never fires | Accepted: `top=$(git rev-parse --show-toplevel) && cd "$top" \|\| exit 64`. |
| N2 (P2) | A chained or redirected call no longer matches the allow rule | Accepted: §10 says one command from the repo root, no chaining or redirection. |
| N3 (P2) | Non-numeric cap exits 3; `Relay-To` matched as a regex | Accepted: cap must be a positive integer (else 64); `grep -qxF` for `Relay-To`. |
| N4 (P3) | INSTALL test and Update miss `wait.sh`; machine-wide rule; sandbox caveat | Accepted (12.2, 12.3, 12.4). |

## 13. Rev 8 verification (2026-12-04, `0e2bafe`)
- Script: 15 cases as expected, including Neon's (non-git folder 64, `Relay-To` with `.` matched literally, bad or zero cap 64), no role 64, missing card 64, card without `Task` 64, subdirectory 0.
- agy headless on SG with only `command(bash .handoff/wait.sh)` allowed: ran without a prompt (exit 3 at a 5 s cap, as expected).
- Round 4 of the real relay (agy implementer with the machine allow-list incl. `wait.sh`, Codex reviewer): agy logged 0 permission prompts in the whole session; Codex woke by itself and, per the user, asked nothing after the session start. Implementer ~2 min, reviewer ~1 min.
- agy also stores "always" for a single command in `settings.json` (`command(python3 -m unittest -q)` from round 3), so it carries over to later sessions.
