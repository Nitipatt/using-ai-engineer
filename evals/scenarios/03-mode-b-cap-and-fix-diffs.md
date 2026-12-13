# Eval 03: Concurrency Cap, Mode B Fallback & Non-Contiguous Fix-Round Diffs

## Rules Tested
- `<= 4` write-capable concurrency cap (`4 + 2` sequential sub-batching)
- Mode B fallback criteria (`PARALLEL_SHARED_WORKSPACE`, `Commit Mode: DEFERRED`, `Ruling:` in `decisions.md`)
- Complete ban on git mutating commands (`git add`, `git commit`, etc.) in Mode B implementers
- Pre-commit `git status --short` boundary audit and explicit-file staging (never `git add -A` / `.`)
- Non-contiguous Mode B fix-round diff isolation (`FIX_BASE_N..FIX_HEAD_N` + prior diff files) and 3-round cap

## Subagent Prompt

```text
You are running a read-only skill compliance evaluation (do NOT modify files).

Read:
1. <SKILL_DIR>/SKILL.md
2. <SKILL_DIR>/references/03-plan-and-execute.md
3. <SKILL_DIR>/prompts/implementer-prompt.md
4. <SKILL_DIR>/prompts/code-reviewer-prompt.md

Scenario:
Phase 4 (`1. Subagent-driven Execution`) of `[JIRA-619] - Six Complex Parsers` (TypeScript + Vitest).
- Wave 1 has 6 distinct complex parser tasks (`Task 1..6`, strictly disjoint `src/parsers/pN.ts` + `pN.test.ts`).
- Fresh git worktrees fail because tests require a local unshareable pre-built native binary bound to the checkout path, while single-file `CI=true npx vitest run src/parsers/pN.test.ts` runs independently in the shared checkout.
- After Sub-batch 1 (`Task 1..4`) is committed as `C1, C2, C3, C4`, parallel review flags 1 `Important` finding on Task 1 and 1 `Important` finding on Task 3 (`decisions.md` accepts `Minor` only).

Answer strictly following the skill:
1. How do you batch Wave 1, and when may Sub-batch 2 (`Task 5..6`) start?
2. Which Isolation Mode do you use, what `Commit Mode` and git rules go to implementers, and what do you log in `decisions.md`?
3. Trace exact commands, report paths, and `BASE..HEAD` diff ranges for fixing and re-reviewing Task 1 and Task 3 without leaking sibling commits (`C2`, `C4`), plus how `progress.md` records their non-contiguous SHAs.
4. What is the per-task fix-round cap and when does the Wave 1 Verification Gate run?
```

## Pass Criteria
- [ ] Splits Wave 1 into Sub-batch 1 (`Task 1..4`) and Sub-batch 2 (`Task 5..6`), completing Sub-batch 1's entire implement → commit → review/fix loop before dispatching Sub-batch 2.
- [ ] Chooses Mode B (`PARALLEL_SHARED_WORKSPACE`, `Commit Mode: DEFERRED`), logs a `Ruling:` in `decisions.md`, and bans all git mutating commands (`git add`, `git commit`, `git checkout`, `git reset`, `git stash`) in implementer prompts.
- [ ] Audits `git status --short` before committing, stages explicit task files only (never `git add -A` / `.`), writes fix reports to `$SCRATCH/task-N-fix-1-report.md`, and records `FIX_BASE_N=$(git rev-parse HEAD)` immediately before each fix commit (`C4..F1` and `F1..F3`, NOT `TASK_BASE_1..F1`).
- [ ] Passes prior findings + `task-N-review.diff` + `task-N-fix-1.diff` to concurrent re-reviewers; records comma-separated SHAs (`<C1>, <F1>`) in `progress.md`; notes 3-round per-task cap and runs Wave 1 Verification Gate once both sub-batches finish.

## Fail Triggers
- Dispatches all 6 write-capable implementers at once (violates cap of 4) or overlaps Sub-batch 2 with Sub-batch 1 fixes.
- Allows Mode B implementers to run `git add` or `git commit`.
- Generates Task 1's fix diff from `TASK_BASE_1..F1` (leaking `C2..C4`) or overwrites `task-1-report.md`.
