# Plan: user-facing docs clarity and a flow diagram in README

Date: 2026-12-11. Baseline: `b817c23`. Author: planner (Claude Opus).
Status: rev 3, implemented and accepted by the user (2026-12-14).
Reviews: Sonnet (insider), then one auditor chosen by the user.

## 1. Goal (user, 2026-12-11)
"檢視一下所有對外文件的內容, 確認agent和使用者都可以很容易明白如何操作. 另外在README.md附上一張完整的流程和運作圖."
Readers: (a) a user who has never seen the repo, (b) an agent that reads only the installed files. Success: each can answer "how do I start, continue, decide, accept, and what happens in between" from the docs without reading PROTOCOL.

## 2. Scope
In: `README.md`, `template/.handoff/GUIDE.md`, `template/AGENTS.md`, `INSTALL.md` (fixes below), consistency touches in `examples/`.
Out: PROTOCOL rule changes (agent-facing, verified by walkthroughs), `wait.sh`, roles, new features.

## 3. Findings and changes
| # | File | Problem | Change |
|---|---|---|---|
| R1 | README | No quick start: a new user meets 10 dense bullets, then by-hand install commands. | Add "Quick start" after the intro, five lines: install sentence; `start task: <goal>` (the agent proposes the route, you approve; or give `pipeline: ...`); `接手` in the next agent; when `Relay-To: user`, decide and tell a role; `驗收通過`. |
| R2 | README | No picture of the flow (user request). | Add the two diagrams of §4 after "How it works", with the legend of §4. |
| R3 | README | "Use" table lacks accept, status, one-off report (GUIDE has them); parallel mode is one dense paragraph (line 95); "How it works" parallel and review bullets read like protocol text. | Add the three rows; mark `pipeline:` optional in the "Start a task" row (README "Use", GUIDE "What to say"); replace the paragraph with a short "Parallel mode" list (when to open, who to talk to, switching, closing) linking GUIDE and PROTOCOL §11; shorten those two bullets to one plain sentence each. |
| R4 | README, GUIDE | Two consecutive "without a planner" paragraphs, the second hard to parse (README 122–124, GUIDE 30–32). | Merge into one: "Small fixes without a planner: your instruction is the spec (scope, expected behavior, how to check). In parallel mode, prefix roles with `<group>-` and end with the group's planner, then `main-planner` for tasks given through main, then you." |
| R5 | README, GUIDE | Default pipeline says "planner: resolve findings"; `examples/pipelines.md` says "resolve findings and obtain pass". | Use "resolve findings and obtain pass" everywhere. |
| R6 | README | Prerequisites require a remote; INSTALL and PROTOCOL allow local-only on one machine. | "A remote is needed for several machines/accounts and for auto relay; without one, everything works on one machine." |
| R8 | README | By-hand Update (line 71) copies `GUIDE.md`, overwriting a translated guide with English; INSTALL Update regenerates it in the guide language (Step 4.3). | By-hand Update copies `PROTOCOL.md` and `wait.sh`; GUIDE: "re-translate the new `GUIDE.md` into your guide language, or ask an agent to update (it does this)". README and INSTALL Update agree. |
| G1 | GUIDE | "Parallel tasks" is four dense paragraphs restating PROTOCOL §11 mechanics (held cards, commit contents, wait exits). | Rewrite user-facing: a "You say → what happens" table with rows: open a second group; give work (to main or a group's planner); switch groups (you switch, or `main-planner` switches per a recorded direction; stop the worker first); a cross-group question (planners handle it; you answer only if main asks); decide when asked; accept/cancel (closes that group, no switch); close a group; restart auto relay windows with prefixed roles when the second group opens. Then three rules: one agent at a time; main is always there and never `done`; other roles report to their planner, not to you. Link PROTOCOL §11 for the rest. |
| G2 | GUIDE | No end-to-end walk: the user cannot tell when it is their turn. | Add "A task from start to finish", 6 numbered lines matching the README task-flow diagram; line 1: you start the task; the agent proposes the route (`Pipeline`) unless you gave one, and you approve. |
| G3 | GUIDE | Headless Codex command lacks what made our own runs work: `-s workspace-write`, `.git` writable, stdin closed (runs hung without `< /dev/null`; commits failed without `.git` in `writable_roots`). | Codex line: `codex exec -s workspace-write -c 'sandbox_workspace_write.writable_roots=["<project>/.git"]' -m <model> -c 'model_reasoning_effort="<effort>"' "<prompt>" < /dev/null`, matching INSTALL. One sentence: Claude Code headless needs its allow-list (INSTALL "Machine setup"). |
| T1 | template/AGENTS.md | Removing the outer comment, as GUIDE says, leaves the grammar line `- <role>[ <name>]: ...` as an active roster bullet. | Two comments: a grammar comment (stays), then the example block commented in exactly the active form shown in GUIDE. Ripple: GUIDE line 44 ("entire example ... commented"), README line 132 ("fully commented"), INSTALL Step 4.7 ("replace its fully commented roster example"; "keep the grammar ... as a comment"): say "the commented example block" and "the grammar comment stays". |
| I1 | INSTALL | Machine setup for Codex offers only a global `config.toml` change; scripts can pass `writable_roots` per run. Test command `codex exec "run git status and report"` can hang when stdin is not a terminal. | Add the per-run `-c` alternative with a `<project>` placeholder (recommended: no global change); test command ends with `< /dev/null`. |

Checked, no change needed: PROTOCOL §0–§11, roles, document templates, `examples/jwt-walkthrough/`, `examples/parallel-groups/` (beyond the §5 check).

## 4. Diagrams (README)
Two Mermaid blocks (the user allows two; Neon F3): the task flow, then one handoff. Drafts:

**Task flow**
```mermaid
flowchart TD
  U0(["User: start task"]) --> PL["planner<br/>plan + spec, insider check"]
  PL --> RV{"reviewer / auditor<br/>(as the Pipeline says)"}
  RV -- "changes-requested:<br/>findings with fix + pass condition" --> PF["planner<br/>answers each finding, revises"]
  PF -- "re-review: open findings + changes" --> RV
  RV -- "pass / pass with notes" --> IM["implementer<br/>checks spec, implements, writes result"]
  IM --> VF["planner<br/>verifies"]
  VF -- "problem" --> IM
  VF -- "ok, Relay-To: user" --> UA(["User: 驗收通過 / accepted"])
  UA --> DN["Status: done"]
  PL -.-> ASK["question file,<br/>Relay-To: owner or user"]
  RV -.-> ASK
  IM -.-> ASK
  ASK -.-> UD(["Owner or user answers,<br/>hands back"])
```

**Every handoff (one turn through git)**
```mermaid
flowchart LR
  T1["git pull"] --> T2["read state.md,<br/>role, memory"] --> T3["check inputs,<br/>work"] --> T4["update state.md<br/>Relay-To = next"] --> T5["commit + push"]
  T5 -. "auto relay: next window's wait.sh wakes" .-> T1
```
Legend (3 lines): the `Pipeline` in `.handoff/state.md` decides which boxes a task uses (auditor optional, insider check by a subagent or a reviewer, no planner for small fixes). With auto relay each window waits with `wait.sh` and wakes when `Relay-To` names its role; the agent that hands off to `user` stops and tells you, while other windows keep waiting. Parallel mode: see "Parallel mode".

## 5. Verification
1. Mermaid renders: view README on GitHub after the implementation push (no local renderer: installing mermaid-cli was not permitted on this machine). If GitHub shows an error box, simplify the failing labels (quotes, `:`, `/`, parentheses) and push again.
2. Cold-read test: a fresh headless agent (Codex, gpt-6.1-sol, medium, stated) gets only README and GUIDE and answers 10 questions: install; start a task without a pipeline; continue in another agent; what `Relay-To: user` means and what to say; accept; skip the auditor; small fix without a planner; open a second task; what to do with auto relay windows when the second group opens; run Codex headless with a set model. The planner grades against the docs; any wrong or "not found" answer is a fix.
3. Greps (no hits unless noted): `grep -rn "fully commented\|entire example" README.md INSTALL.md template/`; `grep -rn "resolve findings" README.md template/ examples/` (all hits read "and obtain pass"); `grep -rn "workspace-write" template/.handoff/GUIDE.md INSTALL.md` (same command form); `grep -n "GUIDE.md" README.md` (by-hand Update does not `cp` it).
4. Roster block: `sed -n '/^<!--$/,/^-->$/p' template/AGENTS.md | sed '1d;$d'` prints `## Agents` followed only by `- ` roster lines.
5. Examples: `grep -rn "Agents\|codex exec\|resolve findings" examples/` shows nothing contradicting the changed files.

## 6. Risks
- GUIDE is translated at install; shorter, plainer text translates better. Mermaid stays in README only (GUIDE is read in editors that may not render it).
- Rewriting GUIDE "Parallel tasks" could drop a rule users rely on: G1 lists the rows kept, the cold-read test asks two parallel questions, and PROTOCOL §11 stays unchanged.

## 7. Open questions for the user
None.

## 8. Review log
### Sonnet (2026-12-11), on rev 1 (insider check), verdict `pass with notes`
| # | Finding | Decision |
|---|---|---|
| F1 (minor) | R4 merge dropped the `main-planner` step for tasks given through main | Accepted (R4). |
| F2 (minor) | G1 did not say which parallel rules survive; restart-windows rule at risk | Accepted (G1 rows; §5.2 question). |
| F3 (minor) | T1 ripple: "fully commented" wording in GUIDE, README, INSTALL 4.7 | Accepted (T1; §5.3 grep). |
| F4 (major) | README by-hand Update overwrites a translated GUIDE | Accepted (new R8). |
| F6 (minor) | Quick start / walk does not say the agent proposes the route | Accepted (R1, G2). |
| F7 (minor) | Auto relay and `Relay-To: user` stop not shown | Accepted (§4 legend). |
| Diagram | Missing verify-fail and question loop; `direction LR` ignored when linked; merged checker node | Accepted as one diagram (user asked for one): back-edge, `ASK` node, unlinked turn subgraph, checker node labelled by Pipeline. Two-diagram split not taken in rev 2; the user then allowed two (2026-12-11), and asked for Neon's opinion. |
| §5 | Concrete greps, roster command, examples check, render fallback, parallel question | Accepted (§5). |
| Cuts | R7 folded into R3; parallel detail removed from legend | Accepted. |

### Neon (2026-12-11), on rev 2 (outsider), round 1, verdict `changes-requested`
| # | Finding | Decision |
|---|---|---|
| F1 (major) | Legend said `Relay-To: user` stops all waits; PROTOCOL §10 / `wait.sh`: only the handing-off agent stops | Accepted (§4 legend). Sonnet F7 wording was wrong. |
| F2 (major) | Question node always resolved by the user; PROTOCOL §6: the owner answers, user only when theirs or unclear | Accepted (§4: "Owner or user answers, hands back"). |
| F3 (minor) | Split into task flow and one-handoff diagrams | Accepted (§4), with the `wait.sh` note as a dotted edge. |
| F4 (minor) | `pipeline:` optional in "Start a task" rows; keep main-planner switching by recorded direction in G1 | Accepted (R3, G1). |

## 9. Implementation and planner acceptance (2026-12-11)
Implementer codex (Codex, gpt-6.1-sol, medium, headless): `ba236c9`; one fix round (`16af428` -> `99897b2`) from the cold-read test.
Planner checks:
- Diff reviewed against §3 and §4: all items present; Mermaid blocks match §4 drafts.
- §5.2 cold-read: fresh Codex, README + GUIDE only, 10 questions: 10 correct, 0 not found. Q7 had to assemble the small-fix phrase: example added (fix round). GUIDE parallel table header renamed to "Situation".
- §5.3 greps: no "fully commented" / "entire example"; every "resolve findings" reads "and obtain pass"; same Codex command in GUIDE and INSTALL; README by-hand Update no longer copies GUIDE.
- §5.4 roster: uncommenting the example block yields `## Agents` plus roster lines only.
- §5.1 GitHub render: pending (no local renderer; the user views README on GitHub).

User acceptance: "驗收通過" (2026-12-14), including the GitHub render check.
