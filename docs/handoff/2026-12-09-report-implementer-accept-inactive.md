# Report: implementer codex to planner, accept/cancel on an inactive group

Date: 2026-12-09
Result: implemented; ready for planner acceptance.

## Commits and changes
- `30182e9` (pushed): PROTOCOL §11 lists both frozen-card exceptions. An inactive group's planner closes only its own card on `accepted` / `cancel`, without switching `Active`; the working agent stops first. The switching paragraph explicitly excludes acceptance/cancellation.
- GUIDE "Parallel tasks" now says the inactive card closes without switching, so the active group keeps going.
- Searched README, INSTALL, root AGENTS.md, template/AGENTS.md, roles, and examples; no other contradictory acceptance/cancellation switching text found. Those files needed no changes.
- This report and the return relay are in the accompanying `docs(implementer -> planner)` commit.

## Verification
- `git diff --check`: passed.
- Scratch repos outside this repo: `/tmp/accept-inactive-fz636as3/{remote.git,writer,waiter}`. The bare remote has a two-group board with `Active: a`. The waiter cloned before upstream changes, so its local cards remain stale.
- Upstream first closed only inactive card `b` (`Status: done`, empty `Relay-To`, acceptance in `Decisions`), then handed active card `a` to `a-implementer` in a separate commit. The board stayed unchanged throughout.
- From the stale waiter, the unchanged script fetched upstream: `bash .handoff/wait.sh b-planner 1` exited **4**; `bash .handoff/wait.sh a-implementer 1` exited **0**. Both passed.
- `.agent-state.md`, the plan, and `template/.handoff/wait.sh` are unchanged.

## Next
Planner: review `30182e9` and this report against the incoming relay, verify the result, and accept or return findings. No open questions.
