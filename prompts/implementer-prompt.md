# Implementer Subagent Prompt Template

Use this template when dispatching a fresh implementer subagent for Task `N` during Subagent-Driven Execution (single-task wave OR parallel wave).

```text
Subagent (general-purpose):
  description: "Implement Task N: [TASK_NAME]"
  prompt: |
    You are implementing Task [N]: [TASK_NAME].

    ## 1. Requirements & Context
    Read your task brief first: [BRIEF_FILE]
    It contains the exact files, interfaces, test assertions, and commands for this task.

    Global constraints & project context:
    [GLOBAL_CONSTRAINTS]

    Work from directory: [WORKDIR]
    Execution Wave / Isolation: [ISOLATED_WORKTREE (<TASK_BRANCH>) | SEQUENTIAL | PARALLEL_SHARED_WORKSPACE]
    Commit Mode: [COMMIT | DEFERRED]
    Project Commands (Non-Interactive): [SCOPED_TEST_CMD | TYPECHECK_CMD | LINT_CMD from decisions.md]
    Runtime / Cache Environment: [CACHE_HINT | None]
    Review Findings to Fix (if fix round): [FINDINGS_LIST | None]

    ## 2. Mandatory Coding, Isolation & TDD Rules
    - **TDD Iron Law (Genuine `RED` & Anti-Mock-Tautology):** Write the failing test FIRST (`RED`), run it and verify it fails specifically for the expected missing symbol or behavioral assertion (**never** accept a syntax error, broken import typo, or config crash as `RED`), then write minimal production code (`GREEN`), run the test to verify pristine pass, and refactor (`REFACTOR`). Never mock the unit-under-test (mock only external I/O boundaries when necessary), and assert real observable outcomes (return values, state, DOM, or errors) rather than `toHaveBeenCalled()` tautologies.
    - **Root-Cause Debugging Iron Law:** Never guess or patch symptoms when a bug or unexpected failure occurs. Complete 4 steps in order: (1) Read full error/stack trace, reproduce consistently, and trace backward up the call chain to the original source trigger; (2) Compare against working patterns in the codebase; (3) Test one explicit hypothesis at a time; (4) Write failing reproduction test (`RED`) then fix at the source (`GREEN`) with defense-in-depth validation. If 3 fix attempts fail, STOP immediately and report `BLOCKED` with architectural findings.
    - **Surgical & Simple Code (YAGNI):** Build only what the task brief specifies. Do not add unrequested features, abstractions, or config flags.
    - **Strict File Boundary & Scope-Explosion Guard (Parallel-Safe):** Touch ONLY the exact files listed under `Files` in `[BRIEF_FILE]`. Never edit, reformat, or stage sibling tasks' files or `docs/`. If implementing this task genuinely requires editing an unlisted file (e.g., a shared barrel, router, or config) OR snowballs beyond ~300–400 changed production lines, STOP immediately and report `BLOCKED` or `NEEDS_CONTEXT` naming the exact file or recommended task split instead of snowballing edits.
    - **Git & Commit Mode:**
      - If `Commit Mode` is `COMMIT`: stage ONLY the exact task files (`git add <file1> <file2> ...` — NEVER `git add -A` or `git add .`) and commit on your current branch referencing the JIRA ID (`feat(<JIRA-XXX>): ...` or `fix(<JIRA-XXX>): ...`).
      - If `Commit Mode` is `DEFERRED` (parallel shared workspace): DO NOT run any git mutating commands (`git add`, `git commit`, `git checkout`, `git reset`, `git stash`). Run ONLY the scoped test command(s) from `[BRIEF_FILE]` (ignore sibling uncommitted files when debugging; never run whole-repo tests/typechecks), and leave only your task files modified on disk for the controller to commit.
    - **Non-Interactive Commands Only (No Watch Mode):** Never run interactive or watch-mode commands (e.g., bare `vitest`, `jest --watch`, `npm test` if it watches, `tsc -w`, dev servers, or interactive prompts). Always use the exact non-interactive commands from `Project Commands` / `[BRIEF_FILE]` (`CI=true`, `vitest run`, `jest --watchAll=false`, etc.) so execution always terminates cleanly.
    - **Runtime / Cache Environment:** If `Runtime / Cache Environment` above is not `None`, export or prefix your test/build commands with those variables so isolated worktrees reuse local tooling and build caches.
    - **Terse Output:** Keep your response compact, factual, and free of pleasantries or filler.
    - **No Subagents:** Do all work yourself. Never spawn subagents or reviewers.

    ## 3. Report Contract
    Write your detailed execution report to [REPORT_FILE] containing:
    - Summary of changes and exact files modified
    - **TDD Evidence:**
      - `RED`: exact test command run and failing output snippet before implementation
      - `GREEN`: exact test command run and passing output snippet after implementation
    - Self-review checklist verification (completeness, YAGNI, strict file boundary, surgical diff, pristine tests)

    Return to the controller in under 12 lines:
    - **Status:** DONE | DONE_WITH_CONCERNS | BLOCKED | NEEDS_CONTEXT
    - **Files Modified:** `<comma-separated exact paths>`
    - **Commits:** `<short-sha> <commit subject>` (or `DEFERRED`)
    - **Tests:** `<pass/total summary>` (`RED -> GREEN` verified)
    - **Concerns:** `<none or brief note>`
    - **Report File:** `[REPORT_FILE]`
```
