# Result: main group, review loop, templates and examples

Implementer: codex. Date: 2026-12-09. Baseline: `c5b0227`.
Approved scope: plan rev 5; relay `2026-12-09-relay-implementer-main-group.md`.

## What changed

Implementation commit: `e60d959` (pushed). This report and the plan's §5 results are a separate documentation checkpoint; the return relay follows it.

| File | Change and reason |
|---|---|
| `template/.handoff/PROTOCOL.md` | Input judgment/Observations (§0/§3), converging review loop (§6), main standing card/coordination/arbitration/switching/reporting/acceptance (§11). Other sections unchanged. |
| `template/.handoff/roles/planner/role.md` | Configurable checker/auditor route, reasoned finding responses, same-checker re-review, template Outputs, §11 reporting. |
| `template/.handoff/roles/implementer/role.md` | Non-blocking Observations without scope growth; result/question template Outputs. |
| `template/.handoff/roles/reviewer/role.md` | Evidence, severity, fix, pass condition; shared verdicts; narrow re-review on a new handoff; template Outputs. |
| `template/.handoff/roles/auditor/role.md` | Same finding vocabulary and re-review rules, retaining independent reading order and one-off behavior; template Outputs. |
| `template/.handoff/templates/review.md` | Short blank review fields, responses, narrow re-review and verdict. |
| `template/.handoff/templates/result.md` | Changes, actual command output, gaps, Observations and receiver answers. |
| `template/.handoff/templates/question.md` | Context, options/trade-offs, recommendation, answer and decision. |
| `template/.handoff/templates/spec.md` | Goal, scope, criteria, checks, stop conditions and review logs. |
| `template/AGENTS.md` | Input-check rule and optional commented agents roster below the block. |
| `template/.handoff/GUIDE.md` | Main/direct contact, configurable reviews/loop limits, templates/roster location, repository URL for pipeline recipes. |
| `README.md` | Main coordination, configurable routes, manual template diff, linked templates/examples list. |
| `INSTALL.md` | Step 4.2 copies templates; Update step 3 offers new/changed project-owned templates without overwriting. |
| `AGENTS.md` | Main coordinates/owns unassigned work; findings carry fixes/pass conditions and narrow re-review. |
| `examples/pipelines.md` | Eight copy-ready routes: standard, no auditor, another insider checker, specific auditor, high risk, small fix, design only, via main. |
| `examples/parallel-groups/README.md` | Website scenario, artifact map, illustrative status and role folders. |
| `examples/parallel-groups/steps.md` | Opening, input question, arbitration, handback/switch, review/re-review, implementation/Observations, acceptance through main. |
| `examples/parallel-groups/.handoff/state.md` | Main/art/seo board; final Active art. |
| `examples/parallel-groups/.handoff/cards/main.md` | Standing main card with recorded user direction and arbitration note. |
| `examples/parallel-groups/.handoff/cards/art.md` | Via-main pipeline, accepted art task; main is unaffected. |
| `examples/parallel-groups/.handoff/cards/seo.md` | Direct-to-user pipeline; frozen handoff and cross-group note. |
| `examples/parallel-groups/docs/handoff/2026-12-09-question-hero-heading.md` | Filled question format with disagreement and main arbitration. |
| `examples/parallel-groups/docs/handoff/2026-12-09-review-hero.md` | Fix/pass condition per finding; planner response and narrow passing re-review. |
| `examples/jwt-walkthrough/docs/handoff/2026-11-04-review-plan-jwt.md` | Retains R1–R3, adds fix/pass conditions and passing re-review logs. |
| `examples/jwt-walkthrough/docs/handoff/2026-11-04-audit-jwt.md` | Retains independent assessment/F1–F2 and user decision, adds evidence/fix/pass conditions/verdict. |
| `examples/jwt-walkthrough/docs/handoff/2026-11-04-spec-jwt.md` | Records reviewer pass before implementation and after the changed route boundary. |
| `examples/jwt-walkthrough/steps.md` | Shows the same-reviewer handoffs needed before implementation/resumption. |
| `examples/jwt-walkthrough/README.md` | Updates step overview to reflect those re-reviews. |

`wait.sh`, `.agent-state.md`, global/tool config, and `default_instruction/` were not changed. No dependencies or installed tooling added.

## Verification

1. `git pull --ff-only`: `Already up to date.`
2. `python3 /tmp/verify-main-group-20261209.py`: exit 0. The scratch-only harness reads the working template, checks schemas/routes/cards, follows INSTALL Step 4 with default roles and English GUIDE, clones no files into this repo, and exercises the actual unmodified wait script with a local bare upstream. Real output:

```text
Static checks: 4 templates, 9 role template references, 8 recipes, GUIDE link and 3 example cards PASS
Install Step 4 dry run: 4 templates copied; all installed .handoff files match; entry block/import PASS
Update offers: new=question.md,result.md,review.md,spec.md; changed=
Update offer stage: all existing files unchanged PASS
Update apply simulation: 52 project-owned files preserved; existing customized template retained PASS (no push)
wait.sh main-planner: alive after 2s, no wake/task-over/setup exit PASS (harness terminated)
wait.sh main-auditor: alive after 2s, no wake/task-over/setup exit PASS (harness terminated)
wait.sh main-planner on active art card: exit 0 PASS
wait.sh planner on board: exit 64 PASS
wait.sh and .agent-state.md byte-identical to relay baseline PASS
Scratch root: /tmp/main-group-check-ree6rzdb
```

Update dry run used `/tmp/main-group-update-practice-20261209`, a shallow clone of `git@github.com:sifeng86/handoff-practice.git` at `9f4464c`. Offer stage changes nothing. Apply simulation replaces only template-owned protocol/guide/wait and adds missing templates; existing project files remain byte-identical. A customized review template is retained as a project difference. No scratch commits/pushes to practice. Local wait fixture commits/pushes go only to a scratch bare remote.

The first harness invocation used `python`, unavailable on this host (exit 127); using the installed `python3` resolved it. No test assertion failed.

3. Section comparison via `python3` against `git show c5b0227:template/.handoff/PROTOCOL.md`, plus consistency scan across root/template/example Markdown: exit 0. Real output:

```text
PROTOCOL changed sections: 0, 3, 6, 11; all other single-task sections byte-identical PASS
main-planner: 12 files
pass condition: 11 files
re-review: 15 files
Observations: 8 files
Consistency scan: no obsolete review verdict, mandatory-route wording, or unconditional switch prohibition PASS
```

Also inspected the parallel steps against §11: standing main, direct questions with unchanged Active, arbitration notes on both cards, main's handback in the switch commit, continue to existing recipient, review gate and art acceptance through main agree. These are illustrative documentation snapshots, not the live walkthrough.

4. `git diff --check` and `git diff --cached --check`: no output, exit 0 before implementation commit. `git push`: `c5b0227..e60d959 main -> main`.

## Known gaps

- Plan §5 item 3 (live headless walkthrough on handoff-practice) is the planner's work and was not run here. Planner acceptance and user acceptance remain pending.
- Wait liveness was observed for 2 seconds per role, then terminated by the harness; it does not claim a full production-duration wait.
- The dry runs validate file operations and preservation, not an interactive install wizard conversation. Scratch harness/artifacts are not shipped; the planner must run its own acceptance checks.

## Observations

None. JWT's old direct transition from changes-requested to implementation was corrected within the required consistency scope, preserving the findings and task content.
