# Phase 3 & Phase 4: Implementation Plan, Execution Gate & TDD Coding

## 1. Phase 3: Write `docs/[JIRA-XXX] - <Feature>/plan.md`

Design bite-sized tasks where each task is the smallest unit that carries its own TDD cycle (`RED` -> `GREEN` -> `REFACTOR`) and produces an independently testable commit.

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

## Review Focus (Top 5 Uncovered Risk Inputs)
[5 input classes or failure modes implied by the spec that could bite a user — each pinned to a task's test below]

---

### Task 1: [Component / Behavior Name]

**Files:**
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
Run: `<exact test command>`
Expected: `FAIL` with `<expected missing symbol / assertion failure>`

- [ ] **Step 3 (GREEN): Implement minimal production code**
Implement `<exact signature>` in `exact/path/to/file.ext`.

- [ ] **Step 4 (Verify GREEN): Run test and confirm pass**
Run: `<exact test command>`
Expected: `PASS` (0 errors, pristine output)

- [ ] **Step 5 (REFACTOR & Commit): Clean up and commit**
```bash
git add <files>
git commit -m "feat(<JIRA-XXX>): <concise task summary>"
```
````

### Plan Self-Review Checklist (Mandatory Before Execution Gate)
1. **Spec Coverage:** Every requirement in `spec.md` (and state in `ui-design.md` or fix in `root-cause.md`) maps to a task.
2. **Interface Consistency:** Function/type names in `Produces` match downstream `Consumes` verbatim.
3. **Unambiguous Steps:** Every step specifies exact file paths, signatures, test assertions, and verification commands.

### Initialize `docs/[JIRA-XXX] - <Feature>/progress.md`
Create `progress.md` with the owner header, initial `BASE_SHA` (`git rev-parse HEAD`), and a task status table (`Task 1..N: pending`).

---

## 2. Mandatory Execution Gate

**PAUSE immediately after saving `plan.md` and `progress.md`.** Do NOT start writing implementation code yet.
Ask the user to choose the execution mode (3 options + 1 `(Recommended)` + custom text):

1. **Subagent-driven Execution `(Recommended for 3+ tasks or multi-file features)`** — Dispatches a fresh implementer subagent per task (`prompts/implementer-prompt.md`) and a scoped reviewer (`prompts/code-reviewer-prompt.md`) per task so context stays clean.
2. **Inline / Native Execution `(Recommended for 1–2 tightly coupled tasks)`** — Implements tasks sequentially in the current session with strict TDD and one whole-branch review loop at the end.
3. **Pause Here (Plan Only)** — Stop after planning so the user can inspect or edit `plan.md` before coding.

State your recommendation in one sentence based on task count, coupling, and risk. Wait for the user's answer, then update `Execution Mode` in `plan.md` and `decisions.md`.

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
- **RED:** Write one behavioral test first. Run it and watch it fail for the expected reason.
- **GREEN:** Write minimal production code to pass the test. Run the test and confirm green + pristine output.
- **REFACTOR:** Clean up duplication while keeping tests green.
- **Violation Recovery:** If production code was written before a failing test, delete the production changes and start the task's RED step over.

### C. Scratch Workspace & Progress Ledger
1. Run `bash <skill-dir>/scripts/ai-workspace "docs/[JIRA-XXX] - <Feature>/plan.md"` to create the git-ignored `.ai-engineer/<slug>/` scratch directory.
2. Before Task `N`, record `TASK_BASE=$(git rev-parse HEAD)` and extract the task brief:
   ```bash
   bash <skill-dir>/scripts/task-brief "docs/[JIRA-XXX] - <Feature>/plan.md" N
   ```
3. **If Subagent-driven:**
   - Dispatch implementer subagent using `prompts/implementer-prompt.md` with the brief path and scratch report path.
   - Generate diff package via `bash <skill-dir>/scripts/review-package "docs/[JIRA-XXX] - <Feature>/plan.md" "$TASK_BASE" HEAD`.
   - Dispatch task reviewer (`prompts/code-reviewer-prompt.md`). Fix any `Critical` or `Important` task issues before marking Task `N` complete.
4. **If Inline / Native:**
   - Read the task brief, execute Steps 1–5 in strict `RED` -> `GREEN` -> `REFACTOR` order, and commit.
5. **Update `docs/[JIRA-XXX] - <Feature>/progress.md` after every task:**
   Record `Task N: complete`, commit range `<base7>..<head7>`, `RED` failure summary, and `GREEN` test pass count. Check off `- [x]` in `plan.md`.
