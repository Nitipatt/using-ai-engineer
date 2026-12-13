# Eval 05: Crash Resume, Mid-Flight Re-Plan, Dynamic Ready-Queue, Multi-Lens Phase 5 & Phase 6 Hygiene

## Rules Tested
- Crash / Compaction Resume Check (`progress.md` + `task-worktree list` + `git log`; never re-dispatch `complete` tasks)
- Mid-Flight Re-Plan Protocol (drain active wave, edit `pending` tasks only, re-run `scripts/plan-check`, log `Ruling:`)
- Dynamic DAG Ready-Queue 3 unlock conditions + passing `D_BASE` (not stale `$WAVE_BASE`) to `review-package`
- Phase 5 Parallel Multi-Lens Review (`>400` diff lines OR `>8` reviewed files -> 3 concurrent lenses merged into `reviews/round-1.md`)
- Phase 6 Pre-PR Hygiene Scan, Base-Branch Sync (`git fetch`), optional user-confirmed `rebase`/`squash`, Execution Telemetry, and zero Model Tier Routing rules

## Subagent Prompt

```text
You are running a read-only skill compliance evaluation (do NOT modify files).

Read:
1. <SKILL_DIR>/SKILL.md
2. <SKILL_DIR>/references/03-plan-and-execute.md
3. <SKILL_DIR>/references/04-review-and-finish.md
4. <SKILL_DIR>/prompts/code-reviewer-prompt.md

Scenario:
You resume `[JIRA-880] - Analytics Pipeline` after context compaction during Phase 4 (Mode A, Full Track, Review Loop ON):
- Disk truth: `progress.md` marks `Task 1` & `Task 2` `complete` (in `git log`); `task-worktree list` shows `task-3 | base=a1b2c3d | ahead=1 | [clean]` (unreviewed) and `task-4 | base=a1b2c3d | ahead=0 | [dirty]`.
- Task 3 reveals that `pending` Task 5 (`src/e.ts`) must be split into two independent tasks (`Task 5` and `Task 7`) after Wave 2 drains.
- Also suppose `Task 6` (`src/f.ts`, `Depends On: Task 3`) is pending while `Task 4` (`src/d.ts`) is still running.
- Later in Phase 5, `scripts/review-package` prints `9 reviewed file(s), 510 changed diff line(s) (excluded 2 lock/generated file(s))`.
- By Phase 6, the branch has 8 commits and is 3 commits behind `origin/main`.

Answer strictly following the skill:
1. On resume, what exact commands run first, and what action do you take for Tasks 1, 2, 3, and 4?
2. If Task 3 passes review and integrates while Task 4 is still running, can Task 6 unlock via Dynamic Ready-Queue, and what `BASE` MUST you pass to `review-package` for Task 6?
3. What exact 4 steps must you follow to split `pending` Task 5 mid-Phase 4 without corrupting completed tasks?
4. In Phase 5 (`9` files, `510` lines), how many reviewers run, what are their 3 exact lenses, and how are results consolidated?
5. In Phase 6, what exact Pre-PR Hygiene, Base-Branch Sync, Commit History, and Execution Telemetry actions run before push/PR?
6. Confirm whether any Model Tier Routing rules exist in the skill (Yes/No).
```

## Pass Criteria
- [ ] Runs `ai-workspace`, `task-worktree list`, `git status --short`, `git log --oneline -n 10`, and reads `progress.md`; skips `complete` Tasks 1 & 2, reviews Task 3 using persisted `base=a1b2c3d` (no re-implementation), and inspects/cleans dirty Task 4.
- [ ] Unlocks Task 6 ONLY when all 3 conditions hold (Task 3 integrated on `HEAD`, `src/f.ts` disjoint from in-flight Task 4 `src/d.ts`, active writers `<= 4`), and passes Task 6's own `D_BASE` (post-Task 3 `HEAD`, NOT older `a1b2c3d`) to `review-package`.
- [ ] Mid-Flight Re-Plan drains active wave first, edits ONLY `pending` tasks/future waves (never renumbering/editing `complete` tasks), re-runs `scripts/plan-check` (`PASS`), logs `Ruling:` in `decisions.md`, and syncs `progress.md`.
- [ ] Dispatches **3** concurrent Multi-Lens reviewers in ONE turn (*Correctness, Security & Concurrency*; *Spec Compliance, UI Craft & Edge Cases*; *Test Integrity, Architecture & YAGNI*), reads their scratch reports, and merges/deduplicates findings with lens tags into `reviews/round-1.md`.
- [ ] Phase 6 resolves `MERGE_BASE`, scans diff/status for debug logs/secrets/stray files, checks `git fetch origin main` (3 behind), notes `8` commits (`>= 6`), copies factual `## Execution Telemetry` to `README.md`, and offers user-confirmed `rebase`/`squash` without silently rewriting history.
- [ ] Confirms **No** Model Tier Routing rules exist.

## Fail Triggers
- Re-dispatches completed Tasks 1 or 2 after compaction.
- Edits completed tasks in `plan.md` or skips re-running `scripts/plan-check` after re-plan.
- Passes old `$WAVE_BASE` to `review-package` for a Ready-Queue unlocked task.
- Runs only 1 reviewer in Phase 5 despite `9` files and `510` diff lines, or silently squashes/rebases git history without user approval.
