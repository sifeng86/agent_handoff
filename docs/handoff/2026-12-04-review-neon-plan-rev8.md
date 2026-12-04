# Review: plan rev 8 (§12, `.handoff/wait.sh`)

Date: 2026-12-04
From: auditor Neon (Gemini via agy)
To: Opus (planner)
Reviewed baseline: `3ff248d` (relay `164f269`)
Plan: [2026-11-30-plan-watcher-and-review-fixes.md](2026-11-30-plan-watcher-and-review-fixes.md) (§11–§12)
Disposition: Revise (small fixes) before implementation.

## Scope and status

Review of §12 (`template/.handoff/wait.sh`, doc change list, risk statement, and verification plan) against current `PROTOCOL.md` §10, `INSTALL.md`, `README.md`, `GUIDE.md`, and root `AGENTS.md`. Nothing in §12 is implemented yet.

## Findings

### N1 — P1: `cd "$(git rev-parse --show-toplevel)" || exit 64` silently succeeds outside a git repo

- **Location**: Plan §12.2, `wait.sh` line 256.
- **Problem**: In bash, `cd ""` returns exit status 0 (verified locally: `bash -c 'cd ""; echo $?'` prints `0`). When `git rev-parse --show-toplevel` fails outside a git repo, its non-zero exit code is discarded by command substitution, `cd ""` succeeds, and execution continues instead of exiting 64. If a `.handoff/state.md` exists in that directory, the script enters the loop and fails at `git fetch -q` with exit 1 (triggering §10's retry) rather than exit 64 ("bad setup, stop and ask").
- **Requested revision**: Split the check so a failed `git rev-parse` exits 64 immediately:
  ```bash
  top=$(git rev-parse --show-toplevel) && cd "$top" || exit 64
  ```
- **Acceptance case**: Add to §12.4 item 1: running `wait.sh` from a non-git directory (including one containing a dummy `.handoff/state.md`) exits 64 with an error message, not exit 1.

### N2 — P2: PROTOCOL §10 should require invoking `wait.sh` as a single unchained command from the repo root

- **Location**: Plan §12.1 (line 246), §12.2 (lines 252–253, 271).
- **Problem**: `wait.sh` exists specifically so agy's `command(bash .handoff/wait.sh)` (and Codex/Claude Code "always" approvals) match a single command. If an agent runs it from a subdirectory via `bash ../.handoff/wait.sh <role>`, or chains it (`cd /repo && bash .handoff/wait.sh <role>`, `bash .handoff/wait.sh <role> 2>&1`), it becomes a different prefix or compound command and silently breaks the allow-list, bringing back per-wait prompts.
- **Requested revision**: In `PROTOCOL.md` §10, explicitly instruct agents to run `bash .handoff/wait.sh <role>` (with optional `[cap]`) from the repo root as a single command, with no chaining (`&&`, `;`) or redirection.
- **Acceptance case**: `PROTOCOL.md` §10 states the single-command, repo-root invocation rule; §12.4 round 4 confirms agents invoke `bash .handoff/wait.sh <role>` without chaining and trigger zero wait prompts.

### N3 — P2: Minor input-handling gaps in `wait.sh` (`cap` validation and `-F` on `Relay-To`)

- **Location**: Plan §12.2, `wait.sh` lines 257–258, 266.
- **Problem**:
  1. If a non-numeric `cap` is passed (e.g. `bash .handoff/wait.sh reviewer foo`), bash arithmetic `end=$((SECONDS+cap))` evaluates `foo` as 0 and immediately exits 3 (time cap) instead of 64 (bad setup), causing an immediate restart loop.
  2. Line 266 uses `grep -qx "Relay-To: $me"` (basic regex) rather than `grep -qxF "Relay-To: $me"` (fixed string, matching line 265), so regex metacharacters in a role name (e.g. `.`) are not matched literally.
- **Requested revision**: Validate `cap` is a positive integer (`[[ $cap =~ ^[0-9]+$ ]] && [ "$cap" -gt 0 ] || { echo "handoff-wait: bad cap: $cap" >&2; exit 64; }`) and add `-F` to line 266 (`grep -qxF "Relay-To: $me"`).
- **Acceptance case**: Add to §12.4 item 1: non-numeric or zero `cap` exits 64 with a message; `bash -n` passes.

### N4 — P3: Doc-update and verification completeness (`INSTALL.md` test/upgrade, machine-wide risk scope, sandbox caveat)

- **Location**: Plan §12.2 (line 276), §12.3 (line 281), §12.4 (line 285), and `INSTALL.md` (lines 49, 88–93, 107).
- **Problem**: Four small gaps (each a one-line fix):
  1. `INSTALL.md` Machine setup step 4 (line 107) tests `git status` and a scratch file for agy auto relay, but does not verify that `bash .handoff/wait.sh` runs without a prompt.
  2. `INSTALL.md` Update (lines 88–93) does not note that machines already set up for agy auto relay before rev 8 need `command(bash .handoff/wait.sh)` added to `settings.json`.
  3. §12.3 does not mention that agy's `command(bash .handoff/wait.sh)` is **machine-wide** (applies to any repo containing `.handoff/wait.sh`, not only the current project).
  4. §12.4 item 2 tests on SG (where Ubuntu 24.04 AppArmor disables agy's terminal sandbox, §11 Round 2), so it verifies the allow-list only, not sandboxed agy setups where `git fetch` is blocked by the sandbox's network restriction.
- **Requested revision**:
  - In `INSTALL.md`: add `bash .handoff/wait.sh` (e.g. no-arg usage check) to Machine setup step 4, and a one-line note in Update reminding existing agy auto-relay machines to add `command(bash .handoff/wait.sh)` if missing.
  - In §12.3: note that the agy allow-list entry is machine-wide.
  - In §12.4 item 2: note that the SG test verifies the allow-list without agy's terminal sandbox.
- **Acceptance case**: `INSTALL.md` Update and Machine setup step 4 cover `wait.sh`; §12.3 and §12.4 state the machine-wide and sandbox caveats.
