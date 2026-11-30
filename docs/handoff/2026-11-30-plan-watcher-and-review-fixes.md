# Plan: §10 watcher, full-review fixes, relay-practice adoptions

Date: 2026-11-30. Baseline: `83340d5` (main, not yet pushed). Author: planner (Claude Opus).
Status: rev 1 after the Sonnet review (§10). Nothing here is implemented.
Reviews: Sonnet (in-session, once), then Astra (Codex, requested by the user).

## 1. Goal
1. Fix the defects found by the full Sonnet review of `83340d5`.
2. Adopt two practices from the user's working relay rules (lucky-six-numbers-generator, halogen_simulator).
3. Replace PROTOCOL §10 (an agent waits in the background) with a **watcher**: a plain shell loop that waits for the agent's turn, then starts a fresh headless agent session. Waiting costs zero model tokens and works with Claude Code, Codex, and agy.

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
The current §10 needs an agent that can run a background command and be woken by it, and that holds only for Claude Code. A foreground wait burns a model turn, re-reading the whole context, every time the tool kills the command (Claude has a 10-minute foreground cap; for Codex and agy the cap is untested). A shell watcher keeps the model out of the wait entirely. Each wake starts a **fresh** session, which is what PROTOCOL §3 is designed for: a cold start with a small context.

### 5.2 Design
One watcher per role per machine, in a **dedicated clone** that nobody works in interactively. The user runs it in `tmux`, `nohup`, or a systemd user unit, and copies the snippet from PROTOCOL §10. Nothing is installed. It needs a remote with an upstream branch.

```bash
# .handoff watcher: start a fresh headless agent when it is <role>'s turn. Run from the clone's root.
me=<role>                                            # e.g. implementer
run() { codex exec -s workspace-write "resume"; }    # or claude -p / agy -p, see 5.3
paused() { [ -f .git/HANDOFF_PAUSE ] && { echo "watcher: paused" >&2; exit 2; }; }
card() { git fetch -q && git show '@{u}:.handoff/state.md'; }   # upstream card
myturn() { printf '%s\n' "$1" | grep -qx 'Status: handoff' && printf '%s\n' "$1" | grep -qx "Relay-To: $me"; }
while :; do
  paused
  s=$(card) || { echo "watcher: fetch or upstream card failed" >&2; exit 1; }
  myturn "$s" || { sleep 60; continue; }
  git pull --ff-only || { echo "watcher: pull failed (local commits or dirty tree); resume by hand" >&2; exit 1; }
  myturn "$(cat .handoff/state.md)" || continue      # turn changed between fetch and pull
  paused
  before=$(git rev-parse HEAD)
  run
  s=$(card) || { echo "watcher: fetch failed after the run" >&2; exit 1; }
  [ "$(git rev-parse '@{u}')" = "$before" ] && { echo "watcher: the run pushed nothing; resume by hand" >&2; exit 3; }
  if printf '%s\n' "$s" | grep -qx "Relay-To: $me" && ! printf '%s\n' "$s" | grep -qx 'Status: handoff'; then
    echo "watcher: $me still holds the turn (cut off?); resume by hand" >&2; exit 3
  fi
done
```

Behavior (written as bullets in §10):
- **Wakes** only when the upstream card has the exact lines `Status: handoff` and `Relay-To: <me>`. It checks again after the pull, so a turn that changed meanwhile is skipped. The prompt is plain `resume`: the role comes from the card, and "you are <role>" would count as a direct user assignment (§3).
- **Self-handoff works**: if the run pushes `Status: handoff`, `Relay-To: <me>` (e.g. two adjacent items for one role), the loop starts the next run.
- **Stops**:
  - exit 1: fetch, upstream, or pull error. A dirty tree or a leftover local commit from a cut-off session means "resume by hand".
  - exit 2: the pause file, checked every loop and again right before the run.
  - exit 3: the run pushed nothing, or `<me>` still holds the turn without a handoff (quota cut-off, failure). This avoids endless re-launches.
- **Headless cannot ask**: one §10 line. "In a headless run, wherever the protocol says ask the user, set `Status: blocked`, `Relay-To: user`, write the question in `Next action`, then commit and push." This is the same as §6 "asking is a handoff".
- **One active agent (§0)**: before working in that project by hand or assigning a role yourself, `touch .git/HANDOFF_PAUSE` in each watcher clone. Remove the file and restart the watcher afterwards. GUIDE says the same.
- **Waiting** costs no model tokens: one `git fetch` per minute.
- **Optional**: `timeout 4h` around the run command, so a hung agent cannot block the watcher forever.

### 5.3 Prerequisites
- Headless permissions for that tool on that machine (INSTALL "Headless setup"). Without them the run is denied at its first command and the watcher exits 3.
- Run commands per tool, listed in §10:
  - Claude Code: `claude -p "resume"`, with an allow-list (`--allowedTools` or the clone's `.claude/settings.local.json`).
  - Codex: `codex exec -s workspace-write "resume"`; `writable_roots` must include the clone's `.git`.
  - agy: `agy --settings <file> -p "resume"` (the prompt flag goes last).

### 5.4 Doc changes
- PROTOCOL §10: replace the current loop with §5.2 and its bullets, and retitle it "Optional: watcher (unattended relay)".
- GUIDE: an "Unattended relay" paragraph covering what the watcher does, the dedicated clone, and how to start, pause, and stop it.
- README "How it works" and INSTALL "Headless setup": one pointer each to GUIDE / §10.

## 6. Files to change
PROTOCOL.md (§2, §3, §4, §5, §6, §10), template/AGENTS.md (rule 3), GUIDE.md, roles/planner/role.md, INSTALL.md, README.md, root AGENTS.md, examples/jwt-walkthrough (only where the subject convention or §10 appears), and `.agent-state.md`.

## 7. Verification
1. **Consistency grep** across PROTOCOL, template/AGENTS.md, GUIDE, README, INSTALL, roles, and the example:
   - statuses and task-mode triggers;
   - `docs/handoff` hardcodes;
   - §10 references.
2. **Local-only install**: run Claude in a scratch folder with no remote.
   - After the install, `git status` shows no stray tracked or untracked files (A5).
   - In a new session, `resume` skips pull and push without asking.
3. **Watcher with a fake `run`** (no model): a bare local remote and scripted `run()` functions that edit the card, commit, and push. Cases:
   - normal handoff to another role: the loop continues;
   - self-handoff: a second run starts;
   - a run that pushes nothing: exit 3;
   - a run that pushes `Status: in-progress` and keeps `Relay-To: me`: exit 3;
   - the pause file present while it is my turn: exit 2, no run;
   - `Relay-To` changed between fetch and pull: no run;
   - a dirty tree at pull time: exit 1;
   - no upstream: exit 1.
4. **Real relay** on the practice repo (`sifeng86/handoff-practice`): a small task with pipeline `implementer → reviewer → user`.
   - Two watchers in dedicated clones: implementer on one machine and tool, reviewer on another (see Q2).
   - Expected: each wakes in turn, commits, pushes, and hands off. Both idle at `Relay-To: user`, with no manual steps.
5. **Snippet checks**: `bash -n`, plus `shellcheck` if available.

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
