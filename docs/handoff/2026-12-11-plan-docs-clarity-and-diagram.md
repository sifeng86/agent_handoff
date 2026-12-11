# Plan: user-facing docs clarity and a flow diagram in README

Date: 2026-12-11. Baseline: `b817c23`. Author: planner (Claude Opus).
Status: rev 1. Nothing here is implemented.
Reviews: Sonnet (insider), then one auditor chosen by the user.

## 1. Goal (user, 2026-12-11)
"檢視一下所有對外文件的內容, 確認agent和使用者都可以很容易明白如何操作. 另外在README.md附上一張完整的流程和運作圖."
Readers: (a) a user who has never seen the repo, (b) an agent that reads only the installed files. Success: each can answer "how do I start, continue, decide, accept, and what happens in between" from the docs without reading PROTOCOL.

## 2. Scope
In: `README.md`, `template/.handoff/GUIDE.md`, `template/AGENTS.md`, `INSTALL.md` (two small fixes), consistency touches in `examples/pipelines.md`.
Out: PROTOCOL rule changes (agent-facing, verified by walkthroughs; only wording that a finding below names), `wait.sh`, roles, new features.

## 3. Findings from the planner's read (2026-12-11)
| # | File | Problem | Change |
|---|---|---|---|
| R1 | README | No quick start: a new user meets 10 dense bullets, then by-hand install commands. | Add "Quick start" right after the intro: 1 install sentence, 2 `start task: ...`, 3 `接手` in the next agent, 4 decide when `Relay-To: user`, 5 `驗收通過`. Five lines. |
| R2 | README | No picture of the flow (user request). | Add the diagram of §4 after "How it works", with a 3-line legend. |
| R3 | README | "Use" table lacks accept, status, one-off report (GUIDE has them); parallel mode is one dense paragraph (line 95). | Add the three rows; replace the paragraph with a short "Parallel mode" list (4 bullets: when to open, who to talk to, switching, closing) linking GUIDE and PROTOCOL §11. |
| R4 | README, GUIDE | Two consecutive "without a planner" paragraphs, the second hard to parse (README 122–124, GUIDE 30–32). | Merge into one: "Small fixes without a planner: your instruction is the spec (scope, expected behavior, how to check). In parallel mode, prefix roles with `<group>-` and end with the group's planner." |
| R5 | README, GUIDE | Default pipeline says "planner: resolve findings"; `examples/pipelines.md` says "resolve findings and obtain pass". | Use "resolve findings and obtain pass" everywhere. |
| R6 | README | Prerequisites require a remote; INSTALL and PROTOCOL allow local-only on one machine. | "A remote is needed for several machines/accounts and for auto relay; without one, everything works on one machine." |
| R7 | README | "How it works" parallel and review bullets read like protocol text. | One plain sentence each, details linked. |
| G1 | GUIDE | "Parallel tasks" is four dense paragraphs restating PROTOCOL §11 rules a user never acts on (held cards, commit contents, wait exits). | Rewrite user-facing: a "You say → what happens" table (open a group, give work, switch, cross-group question, decide, accept/cancel, close) plus 3 rules (one agent at a time; stop the worker before switching; main is always there). Agent mechanics stay in PROTOCOL §11; link it. |
| G2 | GUIDE | No end-to-end walk: the user cannot tell when it is their turn. | Add "A task from start to finish": 6 numbered lines matching the README diagram. |
| G3 | GUIDE | Headless Codex command lacks what made our own runs work: `-s workspace-write`, `.git` writable, stdin closed (runs hung without `< /dev/null`; commits failed without `.git` in `writable_roots`). | Codex line: `codex exec -s workspace-write -c 'sandbox_workspace_write.writable_roots=["<project>/.git"]' -m <model> -c 'model_reasoning_effort="<effort>"' "<prompt>" < /dev/null`. One sentence: Claude Code headless needs its allow-list (INSTALL "Machine setup"). |
| T1 | template/AGENTS.md | Removing the outer comment, as GUIDE says, leaves the grammar line `- <role>[ <name>]: ...` as an active roster bullet. | Two comments: a grammar comment (stays), then the example block commented in exactly the active form of GUIDE. GUIDE: "remove the comment around the example block". INSTALL 4.7 wording follows. |
| I1 | INSTALL | Machine setup for Codex offers only a global `config.toml` change; scripts can pass `writable_roots` per run. Test command `codex exec "run git status and report"` can hang when stdin is not a terminal. | Add the per-run `-c` alternative (recommended: no global change); test command ends with `< /dev/null`. |

Checked, no change needed: PROTOCOL §0–§11 (precise for agents; walkthroughs passed), roles, document templates, `examples/jwt-walkthrough/`, `examples/parallel-groups/` (beyond R5).

## 4. Diagram (README)
Mermaid `flowchart` (GitHub renders it). One diagram, three parts: the task route with the review loop, what every turn does, and git as the shared channel. Draft:

```mermaid
flowchart TD
  U0(["User: start task: goal, pipeline"]) --> PL["planner<br/>plan + spec, insider check"]
  PL --> RV{"auditor / reviewer<br/>verdict"}
  RV -- "changes-requested<br/>findings with fix + pass condition" --> PF["planner<br/>answers each finding, revises"]
  PF -- "re-review: open findings + changes" --> RV
  RV -- "pass / pass with notes" --> IM["implementer<br/>checks spec, implements, writes result"]
  IM --> VF["planner<br/>verifies"]
  VF --> UA(["User: 驗收通過 / accepted"])
  UA --> DN["Status: done"]
  PL & IM & VF -. "unsure or a user decision<br/>Relay-To: user" .-> UD(["User decides,<br/>tells a role"])
  UD -.-> PL

  subgraph TURN["Every turn, any agent, any machine"]
    direction LR
    T1["git pull"] --> T2["read state.md,<br/>role.md, memory"] --> T3["check inputs,<br/>work"] --> T4["update state.md<br/>Relay-To = next role"] --> T5["commit + push"]
  end

  subgraph GIT["Git remote: the only shared channel"]
    S[".handoff/state.md<br/>whose turn: Relay-To"]
    A["docs/handoff/<br/>plans, reviews, results, questions"]
    R[".handoff/roles/<br/>role.md + memory.md"]
  end
  TURN <--> GIT
```
Legend under it: the `Pipeline` in `state.md` decides which boxes a task uses (auditor optional, reviewer instead of a subagent, no planner for small fixes); in auto relay each window waits with `wait.sh` and wakes when `Relay-To` names its role; parallel mode runs one such flow per group card, one active at a time (PROTOCOL §11).

## 5. Verification
1. Mermaid renders: view README on GitHub after the implementation push (no local renderer: installing mermaid-cli was not permitted on this machine). A parse error shows on GitHub as an error box; fix before acceptance.
2. Cold-read test: a fresh headless agent (Codex, gpt-6.1-sol, medium, stated) gets only README and GUIDE and answers 8 questions: install; start a task; continue in another agent; what `Relay-To: user` means and what to say; accept; skip the auditor; open a second task; run headless with a set model. The planner grades against the docs; any wrong or "not found" answer is a fix.
3. Consistency grep: pipeline wording (R5), `without a planner` (one paragraph each), roster form in GUIDE = template example (T1), Codex headless command same in GUIDE and INSTALL.
4. `template/AGENTS.md`: after removing only the example's comment, the `## Agents` section has only roster lines (script check).

## 6. Risks
- GUIDE is translated at install; shorter, plainer text translates better. Mermaid stays in README only (GUIDE is read in editors that may not render it).
- Rewriting GUIDE "Parallel tasks" could drop a rule users rely on: the cold-read test includes a parallel question, and PROTOCOL §11 stays unchanged.

## 7. Open questions for the user
None.

## 8. Review log
(empty)
