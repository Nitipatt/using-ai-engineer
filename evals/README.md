# `using-ai-engineer` Prompt & Compliance Eval Suite

Automated bash tests (`tests/test-scripts.sh`) verify helper scripts, while this `evals/` suite verifies **agent behavioral compliance** whenever `SKILL.md`, `references/`, or `prompts/` are edited.

## Scenarios

| File | Core Invariants Tested |
|---|---|
| `scenarios/01-hard-gate-and-express-track.md` | Phase 1 `<HARD-GATE>`, Round 1 4-question format, Express Track (`brief.md`) for 1-file FE bugfix, mandatory `root-cause.md` + `ui-design.md`, watch-mode ban, FE Visual Verification Gate |
| `scenarios/02-parallel-waves-and-shared-file.md` | Parallelism-First decomposition, shared barrel/router extraction, Contract-First FE+BE split, DB migration Wave 1 safety, `scripts/plan-check`, single-turn concurrent dispatch, Mode A pipelined review |
| `scenarios/03-mode-b-cap-and-fix-diffs.md` | `<= 4` concurrency cap (`4 + 2` sub-batching), Mode B `Commit Mode: DEFERRED` (zero git mutating commands), boundary audit, non-contiguous `FIX_BASE_N..FIX_HEAD_N` diffs, 3-round fix cap |
| `scenarios/04-tdd-genuine-red-and-anti-mock.md` | Genuine `RED` rejection of syntax/import crashes, Anti-Mock-Tautology Guard (`Critical`/`Important`), Scope-Explosion (`>400` lines / unlisted file) & Stall/Timeout Guards, compact 5–8 line reviewer contract |
| `scenarios/05-resume-replan-and-phase5-6.md` | Crash/Compaction Resume Check (never re-dispatching `complete` tasks), Mid-Flight Re-Plan Protocol (edit `pending` only + `plan-check`), Dynamic Ready-Queue 3 unlock conditions, Phase 5 Multi-Lens Review (`>400` lines / `>8` files), Phase 6 Pre-PR Hygiene + Base Sync + Telemetry |

## How to Run

1. After any edit to `SKILL.md`, `references/`, or `prompts/`, dispatch fresh **read-only subagents** (one per scenario, no prior conversation context) using the `## Subagent Prompt` block inside each scenario file.
2. Score every response against that file's `## Pass Criteria` and `## Fail Triggers`:
   - **PASS:** Every item in `Pass Criteria` is satisfied AND zero `Fail Triggers` occurred.
   - **FAIL (Regression):** Any missing criterion or triggered failure — tighten the skill wording and re-run the failed scenario until clean.
3. For major workflow changes, follow RED → GREEN → REFACTOR: run the scenario BEFORE editing to observe baseline failures, apply minimal skill changes, then re-verify GREEN across all affected scenarios.
