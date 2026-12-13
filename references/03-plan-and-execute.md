# Phase 3 & Phase 4: Implementation Plan, Execution Gate & TDD Coding

## 1. Phase 3: Write `docs/[JIRA-XXX] - <Feature>/plan.md`

Design bite-sized tasks where each task is the smallest unit that carries its own TDD cycle (`RED` -> `GREEN` -> `REFACTOR`) and produces an independently testable commit.

### Parallelism-First Task Decomposition Rules
Structure the task graph so unrelated tasks run concurrently in **Execution Waves** during Subagent-driven Execution:
1. **Front-Load Shared Contracts:** Extract shared types, schemas, interfaces, constants, or DB migrations into an early wave (`Wave 1`) so independent downstream modules can fan out in parallel (`Wave 2`).
2. **Defer Shared Wiring / Barrel Files:** Never let multiple sibling tasks in the same wave edit the same shared file (e.g., `index.ts`, router registry `routes/index.ts`, DI container, `App.tsx`, `package.json`). Isolate shared wiring into a dedicated downstream integration wave.
3. **Strict Wave Membership Rule:** Tasks `A` and `B` belong in the same parallel wave **if and only if**:
   - Neither consumes an interface or artifact produced by the other (no dependency edge), **AND**
   - Their `Files:` sets (source, test, config, and generated files) are **strictly disjoint** (zero overlap).
4. **Batch Same-Shape Micro-Tasks (Avoid Subagent Overhead):** When `spec.md` calls for multiple small, repetitive, identical-pattern edits (e.g., 5–6 small field validators, boilerplate DTOs, constant/schema additions, or mechanical 1-line wiring across files) that do not require independent architectural judgment, **batch them into 1 cohesive task** (or 1–2 small batches) instead of spawning a separate implementer + reviewer subagent for each micro-item. Reserve separate parallel tasks for distinct components/modules with substantial independent logic or test suites.
5. **Contract-First Full-Stack Split (Parallel BE + FE):** On full-stack features, never serialize Frontend behind Backend unnecessarily. Place the **Shared API Contract** (request/response schemas, TypeScript/OpenAPI types, and deterministic mock fixtures) in **Wave 1**, then run **Backend endpoints/services** AND **Frontend UI components/hooks (tested against the shared contract & mock fixtures)** **concurrently in Wave 2**, and converge API client wiring + end-to-end integration tests in **Wave 3**.
6. **Shared-Resource & DB/Migration Safety:** File disjointness alone is not enough when tasks contend for shared external state:
   - **DB Schemas & Migrations** (Prisma, Drizzle, Alembic, TypeORM, SQL migrations) MUST live in an early **Sequential Wave (`Wave 1`)** so migration timestamps/sequence numbers never collide.
   - **Shared DB / Redis / Fixed-Port Integration Tests** MUST either isolate per-worktree resources (unique `DATABASE_URL` schema/SQLite path, dynamic `PORT=0`, isolated test container) OR run in a **Sequential Wave** to prevent flaky table locks and `EADDRINUSE` failures.

### `plan.md` Template

````markdown
> **JIRA:** [JIRA-XXX] - <Feature>
> **Owner:** <OWNER_NAME> <<OWNER_EMAIL>>
> **Branch:** `<BRANCH_NAME>`
> **Spec:** `docs/[JIRA-XXX] - <Feature>/spec.md`
> **Execution Mode:** Pending User Selection
> **Created:** <YYYY-MM-DD HH:MM> | **Updated:** <YYYY-MM-DD HH:MM>

# [JIRA-XXX] - <Feature> Implementation Plan

**Goal:** [One sentence describing what this builds]
**Architecture:** [2-3 sentences on decomposition and data flow]
**Tech Stack:** [Key frameworks, libraries, test runner]

## Global Constraints
[Copied verbatim from `spec.md` (and `ui-design.md` if FE). Every task implicitly includes these.]

## File Map
- Create/Modify: `exact/path/to/file.ext` — [Single clear responsibility]
- Test: `exact/path/to/file.test.ext` — [Behavior verified]

## Execution Waves (Dependency Graph)
| Wave | Mode | Tasks | Depends On Wave(s) | Disjoint File Ownership Verified |
|------|------|-------|--------------------|----------------------------------|
| 1 | Sequential | Task 1 (shared types/contracts) | None | Yes (single task) |
| 2 | Parallel (x3) | Task 2, Task 3, Task 4 | Wave 1 | Yes (zero overlapping files) |
| 3 | Sequential | Task 5 (integration & barrel wiring) | Wave 2 | Yes (single task) |

*(Adjust waves to the actual dependency DAG. Mark a wave `Parallel (xK)` whenever `K >= 2` tasks have zero intra-wave dependencies and strictly disjoint files.)*

## Review Focus (Top 5 Uncovered Risk Inputs)
[5 input classes or failure modes implied by the spec that could bite a user — each pinned to a task's test below]

---

### Task 1: [Component / Behavior Name]

**Wave:** 1
**Depends On:** None

**Files (Exclusive in Wave):**
- Create/Modify: `exact/path/to/file.ext`
- Test: `exact/path/to/file.test.ext`

**Interfaces:**
- Consumes: [Exact signatures from existing code or earlier tasks]
- Produces: [Exact function/component names, parameter types, return types]

- [ ] **Step 1 (RED): Write failing test**
```<lang>
// Exact test name and behavioral assertions
```
- [ ] **Step 2 (Verify RED): Run test and confirm expected failure**
Run: `<exact non-interactive Scoped Test Cmd from decisions.md>`
Expected: `FAIL` with `<expected missing symbol / assertion failure>`

- [ ] **Step 3 (GREEN): Implement minimal production code**
Implement `<exact signature>` in `exact/path/to/file.ext`.

- [ ] **Step 4 (Verify GREEN): Run test and confirm pass**
Run: `<exact non-interactive Scoped Test Cmd from decisions.md>`
Expected: `PASS` (0 errors, pristine output)

- [ ] **Step 5 (REFACTOR & Commit): Clean up and commit**
*(Stage ONLY the exact files listed above — never `git add -A` or `git add .`. In Parallel Mode B (`Commit Mode: DEFERRED`), skip BOTH `git add` and `git commit` — run no git mutating commands; the controller stages and commits per task after the batch.)*
```bash
git add <exact task files>
git commit -m "feat(<JIRA-XXX>): <concise task summary>"
```
````

### Plan Self-Review Checklist (Mandatory Before Execution Gate)
1. **Spec Coverage:** Every requirement in `spec.md` (and state in `ui-design.md` or fix in `root-cause.md`) maps to a task.
2. **Interface Consistency:** Function/type names in `Produces` match downstream `Consumes` verbatim.
3. **Unambiguous Steps:** Every step specifies exact file paths, signatures, test assertions, and verification commands.
4. **Automated DAG & Wave Disjointness Check (Mandatory):** Run the bundled validator BEFORE presenting the Execution Gate:
   ```bash
   bash <skill-dir>/scripts/plan-check "docs/[JIRA-XXX] - <Feature>/plan.md"
   ```
   It must exit `0` (`PLAN CHECK: PASS`) confirming every task has valid `Wave`, `Depends On`, and `Files` entries, strictly layered acyclic dependencies (`wave[dep] < wave[task]`), and zero intra-wave file conflicts. Fix any reported conflict (e.g., extract shared barrel/router/config edits into an earlier foundation wave or downstream wiring wave) and re-run until clean. Use its printed wave summary (`Tasks | Waves | Max Parallelism`) in the Execution Gate recommendation below.

### Initialize `docs/[JIRA-XXX] - <Feature>/progress.md`
Create `progress.md` with the owner header, initial `BASE_SHA` (`git rev-parse HEAD`), a wave-aware task status table (`| Wave | Task | Depends On | Mode | Status | Commits | TDD Evidence |` initialized `pending` for `Task 1..N`; `Mode` is `Sequential`, `Parallel-A`, `Parallel-B`, or `Inline`), a `## Wave Verification Log` section, and an `## Execution Telemetry` section updated upon Phase 4/5 completion.

---

## 2. Mandatory Execution Gate

**PAUSE immediately after saving `plan.md` and `progress.md`.** Do NOT start writing implementation code yet.
Ask the user to choose the execution mode (3 options + 1 `(Recommended)` + custom text):

1. **Subagent-driven Execution `(Recommended for 3+ tasks or any plan with parallel waves)`** — Dispatches fresh implementer subagents (`prompts/implementer-prompt.md`) and scoped reviewers (`prompts/code-reviewer-prompt.md`) per task, automatically running independent/unrelated tasks concurrently in parallel waves (with isolated worktrees or disjoint-file guards) and reviewing them in parallel while sequencing dependent waves.
2. **Inline / Native Execution `(Recommended for 1–2 tightly coupled tasks)`** — Implements tasks sequentially in the current session with strict TDD and one whole-branch review loop at the end.
3. **Pause Here (Plan Only)** — Stop after planning so the user can inspect or edit `plan.md` before coding.

State your recommendation in one sentence including the detected wave shape (e.g., *"5 tasks across 3 waves, max parallelism 3 in Wave 2"*). Wait for the user's answer, then update `Execution Mode` in `plan.md` and `decisions.md`.

---

## 3. Phase 4: Coding Discipline (Enforced Automatically in Both Modes)

### A. Surgical & Simple Coding Rules
1. **Think Before Coding:** Never silently guess when interfaces conflict. Resolve against `spec.md` and log `Ruling: <decision> — <why> — <cost if wrong>` in `decisions.md` and `progress.md`.
2. **Simplicity First (YAGNI):** Write the minimum code required to pass the tests and satisfy `spec.md`. No speculative abstractions, unrequested config flags, or dead-code scaffolding.
3. **Surgical Changes:** Touch only lines required by the active task. Do not reformat adjacent code or refactor unrelated files. Remove only imports/helpers orphaned by your own changes.
4. **Goal-Driven Loop:** Loop on each step until the verification command output matches `Expected:` verbatim.
5. **Root-Cause Debugging on Unexpected Failures:** Whenever a test or command fails unexpectedly, never guess or patch symptoms. Immediately follow `references/05-root-cause-debugging.md` (Phase 1 Root Cause & Backward Trace -> Phase 2 Pattern Comparison -> Phase 3 Single Hypothesis -> Phase 4 TDD Fix; stop and escalate if 3 fix attempts fail).

### B. Test-Driven Development (TDD Iron Law)
```text
NO PRODUCTION CODE WITHOUT A FAILING TEST FIRST
```
- **Genuine `RED`:** Write one behavioral test first. Run it and confirm it fails specifically for the missing symbol or behavioral assertion being built — **never** accept a syntax error, broken import-path typo, missing test config, or unrelated fixture crash as `RED`.
- **Anti-Mock-Tautology Guard:** Never mock the unit-under-test (mock only external I/O boundaries such as network, clock, filesystem, or third-party APIs when required). Assert real observable outcomes (return values, state mutations, rendered DOM/UI, or thrown errors) — never rely solely on `toHaveBeenCalled()` tautologies.
- **GREEN:** Write minimal production code to pass the test. Run the test and confirm green + pristine output.
- **REFACTOR:** Clean up duplication while keeping tests green.
- **Violation Recovery:** If production code was written before a failing test, delete the production changes and start the task's RED step over.

### C. Scratch Workspace, Parallel Wave Execution & Progress Ledger

#### 1. Phase 4 Entry: Crash / Compaction Resume Check & Scratch Setup
Run at the **start of Phase 4** and immediately after any session restart or context compaction — **BEFORE** dispatching any subagent:
```bash
SCRATCH=$(bash <skill-dir>/scripts/ai-workspace "docs/[JIRA-XXX] - <Feature>/plan.md")
bash <skill-dir>/scripts/task-worktree list "docs/[JIRA-XXX] - <Feature>/plan.md"
git status --short
git log --oneline -n 10
```
Read `docs/[JIRA-XXX] - <Feature>/progress.md` and reconcile live git state (**trust `progress.md` + `git log` + `task-worktree list` over conversation memory**; if using harness-native isolated workspaces, also list active subagents/branches):
- **Already `complete` in `progress.md` (commits present in `git log`):** DONE — **NEVER re-dispatch**.
- **Existing task entry in `task-worktree list`** (which prints persisted `base=<sha>`, `ahead=<count>`, `[clean|dirty]`, and `CACHE_HINT`):
  - `ahead=0 [clean]` -> worktree provisioned but not yet implemented; dispatch implementer directly in that worktree with the printed `CACHE_HINT`.
  - `ahead>=1 [clean]` -> already implemented (do NOT re-implement). If `progress.md` already marks it `reviewed`, skip straight to integration; otherwise run `review-package "<plan>" "<base>" "<branch>"` + code review, then integrate.
  - `[dirty]` -> inspect uncommitted changes; either resume in place if TDD state is intact, or run `task-worktree cleanup "<plan>" N` and recreate cleanly.
  - `worktree=none` -> dangling branch; if `ahead>=1`, review/integrate from `<base>..<branch>` and clean up; if `ahead=0`, run `task-worktree cleanup "<plan>" N`.
- Resume strictly at the first incomplete wave/task.

Use deterministic per-task filenames inside `$SCRATCH` so parallel subagents never collide:
- Task Brief: `$SCRATCH/task-<N>-brief.md`
- Implementer Report: `$SCRATCH/task-<N>-report.md` (append fix rounds, or write `$SCRATCH/task-<N>-fix-<R>-report.md` so original `RED -> GREEN` evidence is never overwritten)
- Review Diff Package: `$SCRATCH/task-<N>-review.diff` (and `$SCRATCH/task-<N>-fix-<R>.diff` for fix rounds; `$SCRATCH/wave-<W>-batch-<B>-review.diff` when using wave-level mechanical review)
- Reviewer Report: `$SCRATCH/task-<N>-review-report.md` (and `$SCRATCH/task-<N>-fix-<R>-review-report.md`; `$SCRATCH/wave-<W>-batch-<B>-review-report.md` for wave-level review) — reviewers write full findings to disk and return only a compact 5–8 line verdict to keep controller context lean.

Always pass **absolute paths** for `[BRIEF_FILE]`, `[REPORT_FILE]`, `[PLAN_FILE]`, `[DIFF_FILE]`, and `[REVIEW_REPORT_FILE]` to subagents (along with the non-interactive `Detected Project Commands` from `decisions.md`) so isolated worktrees resolve them identically without re-scanning manifests.

#### 2. Execution Router (By Mode & Wave Shape)

**Unified Per-Task Review Gate (Applies to Single-Task, Mode A, and Mode B):**
- Verify every reviewer finding technically against `spec.md` (no blind agreement; reject false positives with a `Ruling:` in `decisions.md`).
- Fix any valid finding whose severity is NOT in `decisions.md`'s Accepted Severities (i.e., fix `Critical` & `Important` when only `Minor` is accepted; **always** fix `Critical` bugs/failing tests even if Phase 5 Review Loop is `OFF`).
- Cap per-task fix loops at **3 rounds**; if unresolved after Round 3, stop and escalate or log an explicit `Ruling:` in `decisions.md`.
- **Wave-Level Combined Review Option (Mechanical Parallel Waves Only):** When a parallel wave batch consists *exclusively* of small, mechanical, single-concern tasks (1–2 files each, complete specs, pristine TDD reports — touching ZERO security, auth, payments, concurrency, data-migration, or multi-file state logic) **AND** Phase 5 Review Loop is `ON`, the controller MAY replace `K` per-task reviewers with **one combined Wave-Batch review** instead: record `BATCH_BASE=$(git rev-parse HEAD)`, integrate/commit all batch tasks onto `HEAD` (cleaning up Mode A temp worktrees first), generate `$SCRATCH/wave-<W>-batch-<B>-review.diff` over `$BATCH_BASE..HEAD`, and dispatch 1 read-only reviewer passing all batch `task-N-brief.md` and `task-N-report.md` files. If unaccepted findings are returned, fix them on `HEAD` (1 fix subagent, or parallel disjoint Mode B fixes) and re-review `$FIX_BASE..HEAD` before the Wave Verification Gate. Never skip review completely.
- **Scope-Explosion & Stall/Timeout Guards:**
  - **Scope Explosion:** Inspect `scripts/review-package` stdout (`reviewed file(s)` and `changed diff line(s)`). If a single task unexpectedly exceeds **400 changed diff lines** or modifies files outside its brief, do NOT rubber-stamp it — strip unrequested extras (YAGNI) or split the task using the Mid-Flight Re-Plan Protocol below.
  - **Stall / Timeout:** Monitor active subagents in bounded stretches (never poll in tight loops; never wait indefinitely). If a subagent stalls with no progress (e.g., ~10 minutes) or hangs on an interactive command: inspect its live state/log, terminate it, clean up its worktree (`task-worktree cleanup "<plan>" N`), diagnose root cause (never blindly re-dispatch the identical prompt), and fix the command/context or split the task before re-dispatching.

Execute waves in ascending order (`Wave 1`, `Wave 2`, ..., `Wave W`; unless downstream tasks unlock early under Mode A Step 5 Dynamic DAG Ready-Queue). Within each wave:

- **If Inline / Native:**
  - Extract each task brief via `bash <skill-dir>/scripts/task-brief "docs/[JIRA-XXX] - <Feature>/plan.md" N`, execute Steps 1–5 in strict `RED` -> `GREEN` -> `REFACTOR` order, commit exact task files, and update `progress.md` + `plan.md`.

- **If Subagent-driven AND Wave `W` has `1` task (Single-Task Wave):**
  1. Record `TASK_BASE=$(git rev-parse HEAD)` and generate `$SCRATCH/task-N-brief.md`.
  2. Dispatch 1 implementer (`prompts/implementer-prompt.md`) with `[WORKDIR]` = feature workspace, `Execution Wave / Isolation: SEQUENTIAL`, and `Commit Mode: COMMIT`.
  3. Run `bash <skill-dir>/scripts/review-package "docs/[JIRA-XXX] - <Feature>/plan.md" "$TASK_BASE" HEAD "$SCRATCH/task-N-review.diff"`.
  4. Dispatch 1 read-only code reviewer (`prompts/code-reviewer-prompt.md`), passing `plan.md` + `$SCRATCH/task-N-brief.md` + `$SCRATCH/task-N-report.md` + `$SCRATCH/task-N-review.diff`. Apply the Unified Per-Task Review Gate before marking Task `N` complete.

- **If Subagent-driven AND Wave `W` has `2+` independent tasks (Parallel Wave):**
  - **Concurrency Cap & Sub-Batching:** Run up to **4** write-capable implementer subagents concurrently per batch. If Wave `W` has `5+` tasks, split into sequential sub-batches of at most 4 (e.g., `4 + 2`). Complete Sub-batch 1's full implement -> commit/integrate -> review/fix cycle before launching Sub-batch 2 (so concurrent write subagents never exceed 4), then run the **Wave Verification Gate** once all sub-batches of Wave `W` are integrated on `HEAD`.
  - **Pre-Batch Brief Extraction:** Extract ALL task briefs for the current batch up front:
    ```bash
    for n in <batch task numbers>; do
      bash <skill-dir>/scripts/task-brief "docs/[JIRA-XXX] - <Feature>/plan.md" "$n"
    done
    ```
  - **Choose Isolation Mode (Prefer Mode A; use Mode B only when Mode A is impractical — log a brief `Ruling:` in `decisions.md` when choosing Mode B):**

    ##### Mode A — Isolated Per-Task Worktree (Preferred — Zero Git / Compiler / Test Collisions)
    1. **Provision isolated worktrees (with env & cache bootstrapping):**
       - Record `WAVE_BASE=$(git rev-parse HEAD)`.
       - Use harness-native isolated subagent workspaces when available (e.g., Antigravity `Workspace: "share"` [isolated working copy sharing repo storage] or `"branch"`, or Claude Code `isolation: "worktree"`), **OR**
       - Run `bash <skill-dir>/scripts/task-worktree create "docs/[JIRA-XXX] - <Feature>/plan.md" N "$WAVE_BASE"` for every task `N` in the batch (creates `.ai-engineer/<slug>/worktrees/task-N` on branch `ai-eng/<slug>-task-N` from `$WAVE_BASE`, automatically copies git-ignored local `.env*` test files into each worktree, and prints ecosystem `CACHE_HINT` values such as parent `node_modules/.bin`, `.venv/bin`, or `CARGO_TARGET_DIR`). Pass `--copy <rel-path>` if tests require additional untracked local fixtures, or `--no-env` to opt out.
    2. **Dispatch ALL batch implementers concurrently in a SINGLE response:**
       - Issue all `K` subagent dispatch calls together in ONE turn (multiple dispatches in one turn = parallel; one per turn = sequential).
       - Pass each implementer `[WORKDIR]` = its isolated worktree path, `Execution Wave / Isolation: ISOLATED_WORKTREE (<TASK_BRANCH>)`, `Commit Mode: COMMIT`, absolute `[BRIEF_FILE]`, absolute `[REPORT_FILE]`, and any printed `CACHE_HINT` env prefix (e.g., `PATH` / `CARGO_TARGET_DIR`) so tests reuse existing local tooling/caches without cold rebuilds or falling back to Mode B.
    3. **Pipelined Per-Task Review & Fix Loop (Default — Do NOT Wait for Slower Siblings):**
       - **As soon as ANY task `N` implementer finishes** (while slower sibling implementers in the wave are still running), IMMEDIATELY generate its isolated diff package from the feature worktree and dispatch its read-only code reviewer (`prompts/code-reviewer-prompt.md`):
         ```bash
         bash <skill-dir>/scripts/review-package "docs/[JIRA-XXX] - <Feature>/plan.md" "$WAVE_BASE" "<TASK_BRANCH>" "$SCRATCH/task-N-review.diff"
         ```
         *(If the harness only wakes the controller once the whole parallel turn completes, dispatch all per-task reviewers concurrently in a SINGLE response. For eligible mechanical waves with Phase 5 ON, you may use the Wave-Level Combined Review Option above after integrating the batch.)*
       - Apply the Unified Per-Task Review Gate: if a task has unaccepted findings, immediately dispatch its fix subagent in its isolated worktree (while other tasks continue, keeping total active write subagents `<= 4`; pass findings in `Review Findings to Fix`, commit `fix(<JIRA-XXX>): ...` on `<TASK_BRANCH>`, write `$SCRATCH/task-N-fix-<R>-report.md`), regenerate `$SCRATCH/task-N-fix-<R>.diff` over `$PRIOR_TASK_HEAD..<TASK_BRANCH>`, and re-review passing prior findings plus prior diff file(s) (`task-N-review.diff` and any earlier `task-N-fix-*.diff`) until clean. Record `reviewed` in `progress.md` once a pipelined task passes review (so a crash before integration never duplicates its review).
    4. **Batch Integration Barrier & Cleanup:**
       - Once every task in the batch passes review *(or immediately after implementers finish if using the Wave-Level Combined Review Option for an eligible mechanical batch)*, integrate commits onto the feature branch in ascending task order:
         ```bash
         bash <skill-dir>/scripts/task-worktree integrate "docs/[JIRA-XXX] - <Feature>/plan.md" N "$WAVE_BASE"
         ```
         *(Or cherry-pick/merge each harness-native workspace branch in ascending task order.)*
       - If an unexpected merge conflict occurs, resolve strictly against `spec.md`, log `Ruling:` in `decisions.md`, and re-run affected tests.
       - Clean up all temporary worktrees and branches BEFORE verification:
         ```bash
         bash <skill-dir>/scripts/task-worktree cleanup "docs/[JIRA-XXX] - <Feature>/plan.md" --all
         ```
    5. **Optional Dynamic DAG Ready-Queue (Mode A Only — Asymmetric 3+ Wave DAGs):**
       When a deep DAG has uneven task durations (a slow straggler in Wave `W` would otherwise stall a Wave `W+1` task that does NOT depend on it) and the harness delivers per-subagent completions:
       - As soon as task `T` passes its pipelined review, integrate `T` immediately onto the feature branch (`bash <skill-dir>/scripts/task-worktree integrate "<plan>" T` — reads `T`'s persisted base SHA automatically), clean up `T` (`task-worktree cleanup "<plan>" T`), mark `T: complete` in `progress.md`, and run `T`'s scoped verification on `HEAD`.
       - Dispatch any pending downstream task `D` immediately — first extracting `$SCRATCH/task-D-brief.md` via `scripts/task-brief`, recording `D_BASE=$(git rev-parse HEAD)`, and creating `D`'s worktree from `"$D_BASE"` (always pass `"$D_BASE"` — NOT an earlier wave's `$WAVE_BASE` — to `scripts/review-package` for `D` so already-integrated commits never leak into `D`'s diff) — **if and only if ALL 3 hold**:
         1. Every task in `D`'s `Depends On:` is already `complete` and integrated on `HEAD`,
         2. `D`'s `Files:` set has **zero overlap** with every currently in-flight/unintegrated task's `Files:` set, AND
         3. Total active write-capable subagents stays `<= 4`.
       - Run the combined verification gate whenever all tasks feeding a join node complete (and after the final task integrates). *(Never use Dynamic Ready-Queue in Mode B shared workspace.)*

    ##### Mode B — Shared Workspace, Disjoint Files & Controller-Serialized Commits (Fallback)
    Use **ONLY** when Mode A worktrees are impractical (e.g., heavy unshareable runtime deps/services/DB locks that cannot run in a fresh worktree, or no worktree support) **AND** the project's test runner supports isolated single-file/package runs without breaking on sibling mid-edit files.
    1. Re-verify zero file overlap across every task in the batch (source, test, barrel, lockfile, config).
    2. **Dispatch ALL batch implementers concurrently in a SINGLE response** with `[WORKDIR]` = feature workspace, `Execution Wave / Isolation: PARALLEL_SHARED_WORKSPACE`, and `Commit Mode: DEFERRED` (implementers MUST NOT run any git mutating commands or repo-wide builds/tests).
    3. **Boundary Audit & Controller-Serialized Commits:** Once the batch returns, inspect `git status --short` to verify ONLY declared task files (aside from expected controller-owned `docs/[JIRA-XXX] - <Feature>/` updates) were modified (revert or escalate any stray unlisted edits or partial files from a `BLOCKED` task before committing). Then sequentially stage and commit each completed task's exact declared files in ascending task order:
       ```bash
       TASK_BASE_N=$(git rev-parse HEAD)
       git add <exact task-N files>
       git commit -m "feat(<JIRA-XXX>): <task-N summary>"
       TASK_HEAD_N=$(git rev-parse HEAD)
       bash <skill-dir>/scripts/review-package "docs/[JIRA-XXX] - <Feature>/plan.md" "$TASK_BASE_N" "$TASK_HEAD_N" "$SCRATCH/task-N-review.diff"
       ```
    4. **Dispatch ALL per-task read-only code reviewers concurrently in a SINGLE response.**
    5. **Parallel Disjoint Fixes & Scoped Re-Review:** Apply the Unified Per-Task Review Gate. If multiple tasks have unaccepted findings on disjoint files, dispatch their fix subagents concurrently (`Commit Mode: DEFERRED`, writing `$SCRATCH/task-N-fix-<R>-report.md`). Once returned, re-audit `git status --short` and sequentially stage/commit each fix's exact declared files (recording `FIX_BASE_N=$(git rev-parse HEAD)` immediately before that fix's commit and `FIX_HEAD_N=$(git rev-parse HEAD)` after), generate `$SCRATCH/task-N-fix-<R>.diff` over `$FIX_BASE_N..$FIX_HEAD_N` (never from `TASK_BASE_N`, which would include sibling commits), and re-review concurrently passing prior findings, `task-N-review.diff`, any earlier `task-N-fix-*.diff`, and `task-N-fix-<R>.diff`.

  - **Wave Verification Gate (Mandatory in Both Modes):**
    After all tasks/sub-batches of Wave `W` are integrated/committed on feature branch `HEAD` (and after cleaning up Mode A temp worktrees), run the combined non-interactive test command covering all tasks in Wave `W` plus `Typecheck / Build Cmd` (and `Lint Cmd` if fast) from `decisions.md` on `HEAD`. For UI waves when `ui-design.md` exists and a browser/DevTools tool is available, run the **Visual & Browser Verification Gate** (`references/02-fe-design-craft.md` Section 5). Fix any integration breakage via Root-Cause Debugging + TDD before launching Wave `W+1`.

#### 3. Update `progress.md` & `plan.md` After Every Wave (or Single Task)
- Record each completed task's Wave, Mode (`Sequential | Parallel-A | Parallel-B | Inline`), `complete` status, commit SHAs/range (`<base7>..<head7>`, or comma-separated `<sha1>, <fix-sha>` for non-contiguous Mode B fixes), `RED` failure summary, and `GREEN` pass count in `docs/[JIRA-XXX] - <Feature>/progress.md`.
- Record the Wave Verification Gate command and result under `## Wave Verification Log`.
- Check off `- [x]` for completed tasks in `plan.md`.
- **Finalize `## Execution Telemetry` in `progress.md`** once Phase 4 completes (and append Phase 5 counts in Phase 6 — record ONLY directly observed facts, never fabricated timings):
  ```markdown
  ## Execution Telemetry
  - **Track:** <Full 6-Phase | Express>
  - **Execution Mode:** <Subagent-driven (Mode A | Mode B | Ready-Queue) | Inline>
  - **Waves / Tasks:** <W> waves, <N> tasks (Max Parallelism: <P>)
  - **Phase 4 Review / Fix Rounds:** <R4> review(s), <F4> fix round(s)
  - **Phase 5 Review / Fix Rounds:** <R5> round(s) (<Single | Multi-Lens>), <F5> fix round(s)
  - **Mode B Fallbacks / Conflicts:** <count or None>
  ```

#### 4. Mid-Flight Re-Plan Protocol (Safe `plan.md` Updates Mid-Phase 4)
When codebase discoveries invalidate upcoming `pending` tasks or require splitting an oversized task:
1. **Drain Active Wave / Batch First:** Let in-flight tasks finish and integrate (or cleanly abort the affected task) — never edit `plan.md` underneath running subagents.
2. **Edit ONLY `pending` Tasks & Future Waves:** Never modify, renumber, or delete tasks already marked `complete` in `progress.md`. Update only `pending` task bodies, append new task IDs (`N+1, ...`), and update future rows of `## Execution Waves`.
3. **Re-Validate DAG:** Run `bash <skill-dir>/scripts/plan-check "docs/[JIRA-XXX] - <Feature>/plan.md"` and require `PLAN CHECK: PASS` before dispatching any re-planned wave.
4. **Log Ruling & Sync Ledger:** Record `Ruling: Re-planned pending tasks <X..Y> — <why> — <cost if wrong>` in `decisions.md`, sync `progress.md` rows for added/modified `pending` tasks, and resume from the next incomplete wave. *(If the change alters user-visible behavior or scope in `spec.md`, pause and confirm with the user first.)*

#### 5. Emergency Abort / Mid-Wave Teardown
If the user cancels or aborts a task mid-wave (e.g., cancelled ticket or requirement pivot), cleanly remove all temporary wave worktrees and branches in one command:
```bash
bash <skill-dir>/scripts/task-worktree abort "docs/[JIRA-XXX] - <Feature>/plan.md" --remove-scratch
# Or if docs/[JIRA-XXX] - <Feature>/ was already removed:
bash <skill-dir>/scripts/task-worktree abort --slug "<slug>" --remove-scratch
```
*(If harness-native isolated workspaces were used instead of `scripts/task-worktree`, terminate active task subagents and remove their temp workspaces/branches via the harness cleanup tool, then remove `.ai-engineer/<slug>/`. Never delete the outer Phase-1 feature worktree `.worktrees/<branch>` or feature branch without explicit user confirmation.)*

---

## 4. Parallel Execution Guardrails (Red Flags)

| Temptation / Failure Mode | Required Action |
|---|---|
| *"Tasks 2, 3, 4 are independent, I'll just run them sequentially — simpler."* | **False serialization.** In Subagent-driven Execution, unrelated tasks with disjoint files MUST be placed in the same wave and dispatched concurrently in a single turn. |
| *"Deadline pressure — let's parallelize 3 tasks that all edit `src/routes/index.ts`."* | **Unsafe parallelization.** Never put overlapping files in the same parallel wave. Split the shared barrel/registry into a downstream wiring wave so the 3 handlers run in parallel safely. |
| *"Let's run two DB migrations or shared-port integration tests in parallel."* | **Shared-resource flake.** Put DB migrations in Wave 1 (Sequential), and either isolate DB schema/port per worktree (`PORT=0`, unique `DATABASE_URL`) or sequence shared-DB integration tests. |
| *"Let Mode B parallel implementers run `git add` / `git commit` themselves."* | **Git race hazard.** Concurrent commits in a shared worktree trigger `.git/index.lock` failures and mixed diffs. Mode B implementers use `Commit Mode: DEFERRED`; only the controller commits. |
| *"Run `git add -A` or `git add .` to save typing."* | **Dirty doc/file pollution.** Sweeps unstaged `plan.md`/`progress.md` or sibling files into task commits. Always stage explicit task-scoped file paths. |
| *"Each task passed in its own worktree — skip Wave Verification and start Wave `W+1`."* | **Hidden integration regression.** Always clean up Mode A worktrees and run the combined Wave Verification Gate on integrated `HEAD` before starting the next wave (or at join nodes / final integration when using Mode A Dynamic DAG Ready-Queue). |
| *"Task 2 finished early, but I'll wait 3 minutes for Task 3 before starting Task 2's review."* | **Unnecessary stall.** In Mode A, pipeline each task's `review-package` + read-only reviewer immediately on completion whenever the harness delivers per-subagent completion events. |
| *"I'll visually eyeball the 10-task wave plan instead of running `scripts/plan-check`."* | **Silent DAG/overlap bugs.** Always run `bash <skill-dir>/scripts/plan-check "<plan>"` before the Execution Gate. |
| *"Context compacted — I'll restart Phase 4 from Task 1 to be safe."* | **Wasteful rework.** Always run the Phase 4 Resume Check (`progress.md` + `task-worktree list` + `git log`) and never re-dispatch `complete` tasks. |
| *"Just run `vitest` or `npm test` — it's probably fine."* | **Wave hang hazard.** Watch-mode commands hang parallel subagents indefinitely. Always use the non-interactive commands recorded in `decisions.md` (`CI=true`, `vitest run`, `jest --watchAll=false`). |
| *"Task 4 grew to 650 lines or stalled for 15 minutes — let it keep grinding."* | **Scope explosion / stall.** Stop oversized (`>400` lines) or hung subagents, clean up their worktree, diagnose root cause, and split via the Mid-Flight Re-Plan Protocol (editing only `pending` tasks + re-running `plan-check`). |
