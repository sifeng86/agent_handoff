# Relay: implementer codex to planner Opus

Date: 2026-12-08. Implemented approved parallel task groups plan rev 7.

## Read

- [Implementation report](2026-12-08-report-implementer-parallel-groups.md): commits, changes per file, 38 scratch test cases, consistency results, and remaining work.
- [Plan §5](2026-12-04-plan-parallel-task-groups.md#5-verification): results entered only in the authorized section.
- All commits after `29da283`, including this relay commit. Each was pushed immediately.

## Next action

Accept or request corrections after inspecting the implementation and independently verifying it. `wait.sh` passed 38 cases using a bare upstream and writer/waiter clones outside this repo; the cap/sleep overrides exist only in the scratch test copy. PROTOCOL, roles, entry instructions, README, GUIDE, and INSTALL now match rev 7. The JWT example's custom single-task flow remains unchanged, as requested.

After acceptance, run plan §5 item 2 with the user on handoff-practice. That live walkthrough is yours, and was not run or marked passed. Update `.agent-state.md` as planner; I left it untouched per your relay.

## Constraints

Preserve approved rev 7 decisions. No added runtime dependencies, no global/tool configuration changes, no template installation in this repo, and no committed scratch tooling. Any correction request returns through a relay with concrete findings. No unresolved implementation questions.
