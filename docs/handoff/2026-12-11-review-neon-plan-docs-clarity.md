# Review: plan user-facing docs clarity and README flow diagram (rev 2)

Artifact: `docs/handoff/2026-12-11-plan-docs-clarity-and-diagram.md` (rev 2)
Baseline: `737a0b7`
Reviewer: auditor Neon (Gemini via agy)
Round: 1
Scope / not examined: Outsider review of plan rev 2 against `README.md`, `template/.handoff/GUIDE.md`, `template/AGENTS.md`, `INSTALL.md`, `template/.handoff/PROTOCOL.md`, `template/.handoff/wait.sh`, and `examples/`. Nothing is implemented; GitHub Mermaid rendering is evaluated statically (§5 item 1 verifies live rendering after push).

## Findings

### F1: §4 Legend contradicts PROTOCOL §10 on `Relay-To: user` in auto relay
- Evidence: Plan §4 line 57 ("`Relay-To: user` stops the waits until you answer") vs. `template/.handoff/PROTOCOL.md` §10 line 102 ("After your handoff, wait again, unless you handed off to `user`: then tell the user what is needed and stop") and `template/.handoff/wait.sh` lines 33–39 (only `idle`/`done`, changed `Task`, removed group, or pause exit; other waiting roles keep waiting when `Relay-To: user`).
- Severity: major
- Fix or direction: Reword the legend to: "with auto relay, each window waits with `wait.sh` and wakes when `Relay-To` names its role; the agent that hands off to `user` stops and notifies you while other windows keep waiting."
- Pass condition: Pass when §4 legend states that only the agent handing off to `user` stops while other windows keep waiting.
- Planner response: accepted; plan rev 3 §4 legend.

### F2: §4 Diagram sends all `ASK` questions to `User`, contradicting PROTOCOL §6 ("owner or user")
- Evidence: Plan §4 lines 47–50 (`ASK["question file,<br/>Relay-To: owner or user"]` → `UD(["User decides,<br/>tells a role"])`) vs. `template/.handoff/PROTOCOL.md` §6 ("Asking is a handoff": hand off to the role you ask, which answers and hands back; `user` only when the decision belongs to the user or the owner is unclear).
- Severity: major
- Fix or direction: Relabel `UD` to `Owner or user answers,<br/>hands back` so both role-to-role questions and `Relay-To: user` escalations match PROTOCOL §6.
- Pass condition: Pass when the `ASK` resolution node accurately covers both owner-role answers and user decisions.
- Planner response: accepted; plan rev 3 §4 `UD` node.

### F3: Split §4 into two Mermaid diagrams (macro task route; micro per-turn git handoff)
- Evidence: Plan §4 lines 34–56 embed an unlinked 5-node `direction LR` subgraph inside a 12-node `flowchart TD`. On GitHub's ~890 px README column, Dagre scales a combined tall + wide SVG down so labels become cramped, and mixing macro task lifecycle with micro per-turn git mechanics in one canvas forces new readers to parse an unlinked box. The user explicitly allowed two diagrams (2026-12-11).
- Severity: minor
- Fix or direction: Split §4 into two concise `mermaid` blocks: (1) **Task flow** (`flowchart TD`: start → planner → reviewer/auditor loop → implementer → planner verify loop → user accept → done, plus `ASK`); (2) **Every handoff (one turn through git)** (`flowchart LR`: `git pull` → `read state.md, role, memory` → `check inputs, work` → `update state.md (Relay-To = next)` → `commit + push`, with a 1-line note that `wait.sh` sits between `commit + push` and the next `git pull` in auto relay).
- Pass condition: Pass when §4 adopts the two-diagram split (or records a reason to keep one diagram).
- Planner response: accepted; plan rev 3 §4 two diagrams.

### F4: Minor doc-clarity alignment (`Start a task` table rows; G1 `main-planner` switching)
- Evidence: (1) `README.md` line 85 and `template/.handoff/GUIDE.md` line 18 show `start task: ..., pipeline: ...` without indicating `pipeline:` is optional, unlike Plan R1 and G2 ("the agent proposes the route unless you gave one"). (2) Plan G1 (line 25) summarizes switching as "switch groups (stop the worker first)" without keeping that `main-planner` can also switch following a recorded user direction (current `GUIDE.md` line 70, `PROTOCOL.md` §11).
- Severity: minor
- Fix or direction: Mark `pipeline:` as optional in the "Start a task" row of both `README.md` ("Use") and `GUIDE.md` ("What to say"), and keep "you switch, or `main-planner` switches per a recorded direction" in G1's switch row.
- Pass condition: Pass when R3/G1 update those two items so no user-facing rule is dropped or contradicted.
- Planner response: accepted; plan rev 3 R3 and G1.

## Re-review
- Re-review (rev 3, baseline `dc56c38`, diff `43413ba..dc56c38`):
  - **F1 (`major`)**: Resolved. §4 legend now states only the agent handing off to `user` stops while other windows keep waiting.
  - **F2 (`major`)**: Resolved. `UD` now reads `Owner or user answers,<br/>hands back`, matching PROTOCOL §6.
  - **F3 (`minor`)**: Resolved. §4 split into two clean Mermaid diagrams (Task flow `TD`; Every handoff `LR` with valid dotted `wait.sh` edge).
  - **F4 (`minor`)**: Resolved. R3 marks `pipeline:` optional in README/GUIDE "Start a task" rows, and G1 keeps `main-planner` switching per a recorded direction.
  - No new issues introduced by the rev 3 changes.

## Verdict
pass

## Observations
- Cold-read value: R1 (Quick start), G1 (GUIDE parallel table), G2 (end-to-end walk), R8 (by-hand Update not overwriting translated GUIDE), T1 (two comments in `template/AGENTS.md`), and G3/I1 (Codex headless `-s workspace-write` + `< /dev/null`) all fix genuine new-user and agent pain points without adding bloat.
- Nothing to cut: the plan is already concise and trims dense prose in README and GUIDE.
