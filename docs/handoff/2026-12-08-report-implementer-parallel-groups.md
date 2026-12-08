# Implementation report: parallel task groups

Date: 2026-12-08. Author: implementer codex. Baseline: `29da283`.
Scope: approved plan rev 7, per [planner relay](2026-12-08-relay-implementer-parallel-groups.md).
Result: implementation and verification §5 items 1 and 3 pass; ready for planner acceptance. Item 2 remains the planner's live walkthrough with the user.

## Commits

Each commit was pushed immediately:

| Commit | Change |
|---|---|
| `46bfdf7` | Board support in `wait.sh` |
| `50651f7` | PROTOCOL §11 and §3/§10 integration |
| `de829a9` | Roles and agent instructions |
| `a7c8a1b` | README, INSTALL, and GUIDE |

This report, the plan's §5 results, and the return relay are committed together in the final handoff commit.

## Files

| File | Change |
|---|---|
| `template/.handoff/wait.sh` | Validate local board membership and home Task at start; each upstream poll checks home exit 4, then malformed active card exit 1, then active-card wake. Single-task checks retained. Bash only; no dependency added; committed cap and sleep remain 7200/60 seconds. |
| `template/.handoff/PROTOCOL.md` | New §11: board/card scope, chain of command including custom roles, cross-group questions, switch checks, open/close groups, wait semantics. §3 links board startup and offers a parallel group; §10 documents home checks and exit codes. |
| `template/.handoff/roles/planner/role.md` | Insider check, decisions on findings, outsider audit before implementation; board-first and cross-group planner coordination. |
| `template/.handoff/roles/implementer/role.md` | Parallel-mode reporting goes to its planner. |
| `template/.handoff/roles/reviewer/role.md` | Insider purpose, auditor owns whole-project impact, parallel-mode reporting to planner. |
| `template/.handoff/roles/auditor/role.md` | Outsider scope covers the whole project and other groups; initial-assessment reading order retained; pipeline reports return to assigning role. Rewrote `Does not` to preserve findings and expose every planner decision; one-off reporting remains distinct. |
| `template/AGENTS.md` | Rule 2 covers parallel groups and non-planner escalation to the group planner. |
| `AGENTS.md` | Updated reviewer/auditor decision and added parallel-group decision. |
| `template/.handoff/GUIDE.md` | Parallel tasks section, standard pipeline, roles table, group-specific reporting/acceptance, single-task shortcut qualifications, card locations. |
| `README.md` | Board overview, board-aware Update, standard pipeline/roles, single-task versus parallel user routing. |
| `INSTALL.md` | Update step 3 compares prefixed role folders and group cards; never restores unprefixed roles or replaces the board. |
| `docs/handoff/2026-12-04-plan-parallel-task-groups.md` | Only §5 edited, with actual results and the deferred walkthrough. |

`examples/jwt-walkthrough/` was checked, unchanged: its custom single-task reviewer flow and user-requested one-off auditor remain valid as explicitly required by the relay. No changes to `.agent-state.md` (planner-owned per relay), memory, global/tool configuration, or `default_instruction/`.

## Verification: wait.sh (plan §5 item 1)

PASS: 38 cases. Scratch harness: `/tmp/handoff_parallel_test.py`; fixtures: `/tmp/handoff-parallel-210enllr/`, outside this repo, with one bare upstream and two clones (`writer`, `waiter`). Python 3 orchestrated real Git commits, pushes, and fetches; no production dependency. Only the scratch script copy replaced `sleep 60` with a poll marker plus `sleep 0.05`; calls used caps of 1–3 seconds. The marker synchronized between-poll mutations. A fixture-reset issue in the first harness run was corrected in the harness; the complete subsequent run passed all 38 cases.

| Cases | Count | Observed result |
|---|---:|---|
| Board active role; cross-group planner question | 2 | 0 |
| Home card done; idle | 2 | 4 |
| Unprefixed role; unknown group; hyphenated group name | 3 | 64 |
| Local home card missing | 1 | 64 |
| Upstream Active names missing card; empty Active | 2 | 1 |
| Local Active/card stale; upstream Active/card address my role | 1 | 0 |
| Inactive home; newly opened frozen group | 2 | Still waiting after first poll, then 0 after switch |
| Active switch without my turn | 1 | Keeps waiting, then 3 |
| Home Task changed; home group removed; home card deleted between polls | 3 | 4 |
| Remaining active group's addressed role; non-addressed role after removing the other group | 2 | 0; 3 (no malformed-board exit) |
| Home done overrides active-card wake; home done overrides malformed Active | 2 | 4 |
| Single-task wake | 1 | 0 |
| Single-task upstream converted to board | 1 | 4 |
| Single-task done; idle; Task changed despite matching handoff; upstream Task missing | 4 | 4 |
| Single-task waiting to cap | 1 | 3 |
| Pause marker | 1 | 2 |
| No upstream tracking; fetch failure | 2 | 1 |
| Empty role | 1 | 64 |
| Bad caps: 0, -1, bad, 01 | 4 | 64 |
| Single-task local Task missing; outside a Git repo | 2 | 64 |

Commands: `python3 /tmp/handoff_parallel_test.py` (38/38); `bash -n template/.handoff/wait.sh` (pass). Scratch files are local test evidence, not installed or committed tooling.

## Verification: consistency (plan §5 item 3)

PASS: inspected matches from:

```bash
rg -n 'Active|cards/|§11|active agent|auditor|reviewer|straight|direct|any role|any agent' AGENTS.md README.md INSTALL.md template/AGENTS.md template/.handoff/PROTOCOL.md template/.handoff/GUIDE.md template/.handoff/roles examples/jwt-walkthrough
git diff 29da283 --check
```

Confirmed board/card terms, §11 links, one active agent, all four roles' reporting, the auditor's pipeline versus one-off behavior, standard pipeline, and board-aware updates. Qualified old single-task shortcuts to avoid implying that parallel groups can bypass their planner. §11 expressly substitutes cards for `state.md` in §1 and §3–§6 and overrides §0/§6 user fallbacks for every non-planner, custom roles included. No whitespace errors.

## Remaining

- Planner accepts the implementation by inspecting all commits and independently verifying the results.
- Planner runs plan §5 item 2 with the user on handoff-practice; no live multi-agent walkthrough claimed here.
- Planner updates its `.agent-state.md`; it was deliberately left untouched as instructed.
- No unresolved implementation questions or known failing cases.
