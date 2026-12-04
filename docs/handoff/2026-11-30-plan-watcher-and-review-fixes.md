# Plan: §10 watcher, full-review fixes, relay-practice adoptions

Date: 2026-11-30. Baseline: `83340d5` (main, not yet pushed). Author: planner (Claude Opus).
Status: rev 4 (after the Astra review of rev 3, §10). Nothing here is implemented.
Reviews: Sonnet (in-session, once), then Astra (Codex, requested by the user).

## 1. Goal
1. Fix the defects found by the full Sonnet review of `83340d5`.
2. Adopt two practices from the user's working relay rules (lucky-six-numbers-generator, halogen_simulator).
3. Extend PROTOCOL §10 with a **watcher**: a plain shell loop that waits for a role's turn, then wakes that role's headless agent session, continuing it by default. Waiting costs zero model tokens, and it works with Claude Code, Codex, and agy. The current in-session wait stays as option A.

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

## 5. Part C: the watcher (replaces §10)

### 5.1 Why
The current §10 needs an agent that can run a background command and be woken by it, and that holds only for Claude Code. A foreground wait costs a model turn every time the tool kills the command (Claude caps foreground commands at 10 minutes; the caps for Codex and agy are untested). A shell watcher keeps the model out of the wait entirely and works for every tool.

§10 then offers two options:
- **A. Wait inside your session** (current loop). Best when you want to watch the agent's window and the tool can run it in the background (Claude Code).
- **B. Watcher** (new). Best for hands-off relays across tools and machines.

### 5.2 Design
One watcher per clone, and that clone is dedicated: no other role's watcher, and nobody runs an agent in it by hand. The watcher continues the last session in that directory, so a shared clone would continue the wrong session. The user runs it in `tmux`, `nohup`, or a systemd user unit, and copies the snippet from PROTOCOL §10. Nothing is installed. It needs a remote with an upstream branch.

```bash
# .handoff watcher: wake <role>'s headless agent when it is its turn. Run from the clone's root.
me=<role>                                            # e.g. implementer
mark=.git/HANDOFF_SESSION                            # the Task line of the session this clone continues
prompt="resume: new turn. Run PROTOCOL §3 again from the current files."
fresh() { codex exec -s workspace-write "$prompt"; }                # per tool: see 5.3
cont()  { codex exec -s workspace-write resume --last "$prompt"; }
stop() { echo "watcher: $2" >&2; exit "$1"; }
paused() { [ ! -f .git/HANDOFF_PAUSE ] || stop 2 "paused"; }
card() { git fetch -q && git show '@{u}:.handoff/state.md'; }   # upstream card
myturn() { printf '%s\n' "$1" | grep -qx 'Status: handoff' && printf '%s\n' "$1" | grep -qx "Relay-To: $me"; }
synced() { [ -z "$(git status --porcelain)" ] && [ "$(git rev-parse HEAD)" = "$(git rev-parse '@{u}')" ]; }
while :; do
  paused
  s=$(card) || stop 1 "fetch or upstream card failed"
  myturn "$s" || { sleep 60; continue; }
  git pull -q --ff-only || stop 1 "pull failed; resume by hand"
  synced || stop 1 "uncommitted, untracked, or unpushed work in this clone; resume by hand"
  myturn "$(cat .handoff/state.md)" || continue      # turn changed between fetch and pull
  task=$(grep -m1 '^Task:' .handoff/state.md)
  paused
  before=$(git rev-parse HEAD)
  if [ "$(cat "$mark" 2>/dev/null)" = "$task" ]; then cont; else fresh; fi || stop 3 "the run failed; resume by hand"
  git fetch -q || stop 1 "fetch failed after the run"
  [ "$(git rev-parse '@{u}')" != "$before" ] || stop 3 "the run pushed nothing; resume by hand"
  printf '%s\n' "$task" > "$mark"
  s=$(git show '@{u}:.handoff/state.md') || stop 1 "upstream card unreadable after the run"
  if printf '%s\n' "$s" | grep -qx "Relay-To: $me" && ! printf '%s\n' "$s" | grep -qx 'Status: handoff'; then
    stop 3 "$me still holds the turn (cut off?); resume by hand"
  fi
done
```

Behavior (written as bullets in §10):
- **Wakes** only when the upstream card has the exact lines `Status: handoff` and `Relay-To: <me>`. It checks again after the pull, so a turn that changed meanwhile is skipped.
- **Clean clone before every launch** (Astra R1): after the pull, the clone must have no uncommitted, staged, or untracked files, and `HEAD` must equal the upstream. `git pull --ff-only` alone accepts a non-conflicting dirty tree and a local-ahead branch, so leftovers of a cut-off run would reach the next agent. Anything else stops with exit 1.
- **Prompt**: it names no role (the role comes from the card; "you are <role>" would count as a direct user assignment, §3), and it makes a continued session redo §3 from the current files instead of trusting its old picture of the card.
- **Self-handoff works**: if the run pushes `Status: handoff`, `Relay-To: <me>` (e.g. two adjacent items for one role), the loop starts the next run, continuing the same session.
- **Stops**:
  - exit 1: fetch, upstream, or pull error, or the clone is not clean and in sync. Resume by hand.
  - exit 2: the pause file, checked every loop and again right before the run.
  - exit 3: the run exited with an error, pushed nothing, or left `<me>` holding the turn without a handoff (quota cut-off, failure). No automatic retry: this avoids endless re-launches and double runs.
- **Headless cannot ask**: one §10 line. "In a headless run, wherever the protocol says ask the user, set `Status: blocked`, `Relay-To: user`, write the question in `Next action`, then commit and push." This is the same as §6 "asking is a handoff".
- **Pause stops future launches, not a running agent** (Astra R2). Before working by hand or assigning a role yourself: `touch .git/HANDOFF_PAUSE` in each watcher clone, then wait until each watcher has exited with `watcher: paused`. The pause is checked only between runs, so the exit means no run is active in that clone. If you killed a run instead, check `git status` and `git log @{u}..` in that clone and commit or push its partial work (or let the next session do it, §3.4) before restarting the watcher; the clean-clone check refuses to launch until then. Afterwards, remove the file and restart the watcher. GUIDE says the same.
- **Waiting** costs no model tokens: one `git fetch` per minute.
- **Session** (Astra R3, R4): the mark `.git/HANDOFF_SESSION` holds the card's `Task` line from the last run that pushed. A run continues the session only if the current `Task` line equals the mark; otherwise it starts fresh. So a new task starts fresh even if the watcher never saw the old task end (both transitions between two polls, or the watcher was stopped meanwhile). There is no fallback from a failed continuation to a fresh run, because a failed run may have edited or committed locally, and the CLIs give no reliable "session not found" signal. If the session is gone (e.g. after an account switch), the run fails with exit 3: `rm .git/HANDOFF_SESSION` and restart (5.5).
- **`Task` stays fixed for the life of a task**: PROTOCOL §4 says so in the `Task` field ("one line, set when the task opens and different from the previous task's; don't reword it later"), because the watcher tells tasks apart by it. If an agent rewords it anyway, the next run merely starts fresh.
- **Optional**: `timeout 4h` around the run command, so a hung agent cannot block the watcher forever.

### 5.3 Prerequisites
- Headless permissions for that tool on that machine (INSTALL "Headless setup"). Without them the run is denied at its first command and the watcher exits 3.
- Run commands per tool, listed in §10 (fresh / continue):
  - Claude Code: `claude -p "resume"` / `claude -p --continue "resume"`, with an allow-list (`--allowedTools` or the clone's `.claude/settings.local.json`).
  - Codex: `codex exec -s workspace-write "resume"` / `codex exec -s workspace-write resume --last "resume"`; `writable_roots` must include the clone's `.git`.
  - agy: `agy --settings <file> -p "resume"` / `agy -c --settings <file> -p "resume"` (the prompt flag goes last).
  - `fresh()` and `cont()` are the only per-tool lines in the script; §10 lists these pairs. The exact flags are verified in §7.4 before they go into §10.

### 5.4 Doc changes
- PROTOCOL §4 `Task`: "one line, set when the task opens and different from the previous task's; don't reword it later."
- PROTOCOL §10: retitle it "Optional: automatic relay". Keep the current loop as option A. Add the watcher (§5.2, its bullets, and 5.5's choice rule) as option B.
- GUIDE: an "Unattended relay" paragraph covering what the watcher does, the dedicated clone, and how to start, pause, and stop it.
- README "How it works" and INSTALL "Headless setup": one pointer each to GUIDE / §10.

### 5.5 Continue the session, or start fresh?
Cache facts, checked on 2026-11-30:
| Provider | Cache lifetime | Source |
|---|---|---|
| Codex signed in with ChatGPT | Reportedly **no expiry** since 2026-10-20 | A Codex lead's post, cited in senpi issue #6290; no API doc |
| OpenAI API, GPT-5.6+ | 30 min default, 12 h max | OpenAI prompt-caching docs |
| OpenAI API, older models | `in_memory` 5–10 min (≤1 h); `24h` ≤24 h | OpenAI prompt-caching docs |
| Claude | 5 min default, 1 h option; Claude Code uses 1 h | Anthropic prompt-caching docs |
| Gemini / agy | Implicit caching, no guaranteed lifetime (Vertex: ≤24 h, often evicted earlier); nothing found for agy | Gemini / Vertex docs |

Cached input costs 0.05–0.1× the normal rate.

Confidence: the Codex "no expiry" claim is unverified (a third-party issue quoting a post). That `claude -p` gets the 1 h TTL is also unverified (§7.4).

Rule (in §10, one line each):
- **Always continue** the session within a task. Relays are usually short (10–15 min), so the cache is likely warm. Even when it is cold, a continued session costs about the same as a fresh one, which also has to re-read the files.
- **Fresh** starts are automatic for the first run in a clone and whenever the card's `Task` line differs from the mark (a new task). After switching the account on that machine, delete the mark yourself; otherwise the continuation fails and the watcher stops (exit 3).
- The continued session still redoes §3 (prompt), because other roles changed the files meanwhile.
- Subscription quotas may weigh cached tokens differently, and no doc says how; §7.5 measures it.

## 6. Files to change
PROTOCOL.md (§2, §3, §4 incl. `Task`, §5, §6, §10), template/AGENTS.md (rule 3), GUIDE.md, roles/planner/role.md, INSTALL.md, README.md, root AGENTS.md, examples/jwt-walkthrough (only where the subject convention or §10 appears), and `.agent-state.md`.

## 7. Verification
1. **Consistency grep** across PROTOCOL, template/AGENTS.md, GUIDE, README, INSTALL, roles, and the example:
   - statuses and task-mode triggers;
   - `docs/handoff` hardcodes;
   - §10 references.
2. **Local-only install**: run Claude in a scratch folder with no remote.
   - After the install, `git status` shows no stray tracked or untracked files (A5).
   - In a new session, `resume` skips pull and push without asking.
3. **Watcher with a fake `run`** (no model): a bare local remote and scripted `fresh()`/`cont()` functions that edit the card, commit, push, or fail as each case needs; each records which one ran. These are planned cases, not results.
   - Turn and loop:
     - normal handoff to another role: the loop continues;
     - self-handoff in the same task: a second run starts and takes `cont`;
     - `Relay-To` changed between fetch and pull: no run;
     - no upstream: exit 1.
   - Clean clone (R1), each must prevent the launch with exit 1: a modified tracked file, a staged change, an untracked file, a local commit ahead of upstream. The clean fast-forward case still launches.
   - Pause (R2): the pause file present while it is my turn: exit 2, no run. Created while a fake run is active (the fake run sleeps): the run finishes, no later run starts, and the watcher exits 2.
   - Session identity (R3):
     - first run in a clone: `fresh`; the mark is written only after a run that pushed; a first run that fails leaves no mark;
     - task A done and task B handed to me between two polls: `fresh`;
     - watcher stopped, task changed, watcher restarted: `fresh`;
     - a mark deleted by the user: `fresh`.
   - Failures (R4), none may launch `fresh`:
     - `cont` exits non-zero after editing a file: exit 3, and the next start stops at the clean-clone check;
     - `cont` exits non-zero after a local commit: exit 3, same;
     - the run succeeds but the fetch after it fails: exit 1;
     - a run that exits 0 but pushes nothing: exit 3;
     - a run that pushes `Status: in-progress` and keeps `Relay-To: me`: exit 3.
4. **Real relay** on the practice repo. First check each tool's fresh and continue commands headless:
   - Codex: does `-s workspace-write` before `resume` still apply on resume? Is the positional after `--last` read as the prompt, not a session id?
   - `claude -p --continue` and `agy -c`: are they scoped to the current directory?
   - `claude -p`: which cache TTL does it get (usage report)?

   Then run it (`sifeng86/handoff-practice`): a small task with pipeline `implementer → reviewer → user`.
   - Two watchers in dedicated clones: implementer on one machine and tool, reviewer on another (see Q2).
   - Expected: each wakes in turn, commits, pushes, and hands off. Both idle at `Relay-To: user`, with no manual steps.
5. **Continue vs fresh, measured**: in the same practice relay, run the reviewer round twice, once continuing the session and once fresh, about 10–15 min after the previous turn. Record the token or usage reports from each tool (Codex usage line, Claude `/cost` or JSON usage, agy if shown).
6. **Snippet checks**: `bash -n`, plus `shellcheck` if available.

## 8. Open questions for the user
- Q1. Support parallel task groups (several cards)? Deferred; it changes the one-active-agent decision.
- Q2. Which machine and tool run which role's watcher in the practice test (proposal: local Codex = implementer, SG agy = reviewer)?
- Q3. Turn notifications (e.g. a push notification when `Relay-To: user`): cut from this plan to keep §10 short. Add later if wanted.

## 9. Risks
- Headless runs act without asking: limited by the allow-lists in Headless setup and by `Next action`. A run that hits a user decision hands off to `user` and stops.
- Quota exhaustion during a run is handled by exit 3. The user resumes by hand.
- Codex `bwrap` fails on the Oracle hosts, so Codex watchers run only where the sandbox works (README note).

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
