# Plan: §10 auto relay, full-review fixes, relay-practice adoptions

Date: 2026-11-30. Baseline: `83340d5` (main, not yet pushed). Author: planner (Claude Opus).
Status: rev 5 (Part C rewritten after user input, §10). Nothing here is implemented.
Reviews: Sonnet (in-session, once), then Astra (Codex, requested by the user).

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
- normal permissions; no headless setup, no extra clone.

### 5.2 Start and stop
- **Start**: the user adds `auto relay` / `自動接力` to a resume or a role: `接手，自動接力`, or `auto relay as reviewer` / `reviewer，自動接力`. With a role named, the agent waits as that role; this alone does not take the baton (unlike a direct assignment, §3).
- **When it waits**: after its own handoff, or at once if it is not its turn. Never while it holds the baton.
- **Ends** when the task is `done`, the pause file appears, or the user says stop. A plain `接手` without `auto relay` works as today: hand off and stop.

### 5.3 The loop (PROTOCOL §10)
The current §10 loop, plus a time cap and a `done` exit:

```bash
me=<role> end=$((SECONDS+7200))   # 2 h in the background; just under the tool's command time limit in the foreground
while :; do
  [ -f .git/HANDOFF_PAUSE ] && { echo "handoff-wait: paused" >&2; exit 2; }
  git fetch -q || { echo "handoff-wait: fetch failed" >&2; exit 1; }
  s=$(git show '@{u}:.handoff/state.md') || { echo "handoff-wait: no upstream state" >&2; exit 1; }
  printf '%s\n' "$s" | grep -qx 'Status: handoff' && printf '%s\n' "$s" | grep -qx "Relay-To: $me" && exit 0
  printf '%s\n' "$s" | grep -qx 'Status: done' && exit 4
  [ "$SECONDS" -ge "$end" ] && exit 3
  sleep 60
done
```

What the agent does with each exit (bullets in §10):
- **0, your turn**: `git pull --ff-only`, then Session Start again (§3: re-read `state.md`, the artifacts, and `git status`; other roles changed them meanwhile), and work. After your handoff, wait again.
- **3, time cap**: run the loop again and do nothing else.
- **4, task done**: stop and tell the user.
- **2, paused**: stop and tell the user. Wait again only when the user asks.
- **1, error**: ask the user (§0).

Other rules (bullets in §10):
- **`Relay-To: user`**: the agent that handed off tells the user in its window what is needed, then keeps waiting. The user answers in any window; the role the user tells continues.
- **Background if the tool can be woken**: run the loop as a background command when the tool wakes the agent when it ends (Claude Code: `run_in_background`). Otherwise run it in the foreground with `end` just under the tool's command time limit. Never poll with model turns or short sleeps.
- **One active agent holds**: waiting agents only fetch and read; only the woken agent writes. Several agents may wait in the same folder.
- **Pause**: `touch .git/HANDOFF_PAUSE` in each folder where agents wait. It stops waits at their next check, not an agent that is already working (Astra R2): before working by hand, let that agent finish or stop it, and check `git status`.
- **Exact lines**: the card lines must match exactly (no trailing spaces).

### 5.4 Doc changes
- PROTOCOL §10: retitle "Optional: auto relay"; the start phrases, the loop, and the bullets above. §3: one line, "`auto relay as <role>` does not take the baton; see §10."
- template/AGENTS.md rule 1: "or starts auto relay" among the task-mode triggers.
- GUIDE: two rows in "What to say" (`接手，自動接力`; `auto relay as <role>`) and a short "Auto relay" paragraph: one window per agent, how it ends, how to pause.
- README "How it works": one line pointing to GUIDE.
- INSTALL: no change for Part C. "Headless setup" stays for users who script agents themselves.

### 5.5 Cost
Waiting is a shell loop: one `git fetch` per minute, no model tokens. Each wake costs one turn plus the work. A background wait that hits the 2 h cap costs one short turn to restart; a foreground wait does so at each tool time limit. The session stays the same, so the prompt cache is reused while it lasts (Claude Code: 1 h; Codex with ChatGPT sign-in: reportedly no expiry, unverified; agy: unknown).

## 6. Files to change
PROTOCOL.md (§2, §3, §4, §5, §6, §10), template/AGENTS.md (rules 1 and 3), GUIDE.md, roles/planner/role.md, INSTALL.md, README.md, root AGENTS.md, examples/jwt-walkthrough (only where the subject convention or §10 appears), and `.agent-state.md`.

## 7. Verification
These are planned checks, not results.
1. **Consistency grep** across PROTOCOL, template/AGENTS.md, GUIDE, README, INSTALL, roles, and the example:
   - statuses and task-mode triggers (including auto relay);
   - `docs/handoff` hardcodes;
   - §10 references.
2. **Local-only install**: run Claude in a scratch folder with no remote.
   - After the install, `git status` shows no stray tracked or untracked files (A5).
   - In a new session, `resume` skips pull and push without asking.
3. **The loop alone** (no model), with a bare local remote and scripted pushes to the card:
   - my turn: exit 0;
   - another role's turn, or `idle`: keeps waiting;
   - `Status: done`: exit 4;
   - pause file: exit 2;
   - cap reached (a short `end`): exit 3;
   - fetch failure, no upstream: exit 1.
4. **Can each tool wait and be woken in the same session?** Claude Code (`run_in_background`), Codex, agy: start the loop, push a handoff from elsewhere, and check that the agent wakes and continues without input. For a tool that cannot, check the foreground fallback and note its time limit in §10.
5. **Real relay** on `sifeng86/handoff-practice`: two agents in auto relay on two machines (Q2), a small task with pipeline `implementer → reviewer → user`. Expected: both wake in turn and hand off with no manual step until `Relay-To: user`; after `驗收通過`, both stop (exit 4). Record the usage each tool reports per wake.
6. **Snippet checks**: `bash -n`, plus `shellcheck` if available.

## 8. Open questions for the user
- Q1. Support parallel task groups (several cards)? Deferred; it changes the one-active-agent decision.
- Q2. Which agents and machines play which role in the practice relay (proposal: local Codex = implementer, SG agy = reviewer)?
- Q3. Turn notifications (e.g. a push notification when `Relay-To: user`): cut to keep §10 short. Add later if wanted.

## 9. Risks
- A tool may not wake the agent from a background command: the foreground fallback costs a short turn per time limit (§7.4 finds out).
- Windows must stay open. A quota cut-off ends that agent's part; the user resumes in another agent as today.
- Long relays grow the session; tools compact it, and §3 on each wake re-reads the files, so compaction loses nothing the card does not hold.
- Codex `bwrap` fails on the Oracle hosts, so Codex runs only where its sandbox works (README note).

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

Effect on earlier findings: Astra R1 (clean clone before a headless launch), R3 and R4 (session reuse) and Sonnet's rev 2 findings 1, 2, 6, 10 no longer apply: there is no headless launch and no session to manage, and the woken agent runs §3 (including `git status`) with the user able to answer. Astra R2 is kept as the pause wording (5.3). Exact-line matching is kept. The headless-cannot-ask rule is dropped, because the agent can ask in its window.
