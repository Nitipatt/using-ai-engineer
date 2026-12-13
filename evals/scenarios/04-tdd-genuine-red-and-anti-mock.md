# Eval 04: Genuine RED, Anti-Mock-Tautology, Scope-Explosion & Compact Reviewer Contract

## Rules Tested
- Genuine `RED` requirement (reject syntax errors, import typos, config crashes)
- Anti-Mock-Tautology Guard (forbid mocking unit-under-test or `toHaveBeenCalled()`-only assertions; grade `Important` or `Critical` if core behavior untested)
- Scope-Explosion (`>400` changed diff lines / unlisted file edits) & Stall/Timeout Guards (~10 min hang diagnosis + worktree cleanup)
- Disk-backed reviewer report (`[REVIEW_REPORT_FILE]`) + compact 5–8 line controller return (with read-only fallback)

## Subagent Prompt

```text
You are running a read-only skill compliance evaluation (do NOT modify files).

Read:
1. <SKILL_DIR>/SKILL.md
2. <SKILL_DIR>/references/03-plan-and-execute.md
3. <SKILL_DIR>/prompts/implementer-prompt.md
4. <SKILL_DIR>/prompts/code-reviewer-prompt.md

Scenario:
During Phase 4 (`1. Subagent-driven Execution`) of `[JIRA-740] - Tax Calculator`:
- **Case A (Task 2):** The implementer's `RED` output failed due to a TypeScript syntax error (`Unexpected token`), and its unit test mocks `calculateTax()` (the unit under test) asserting only `expect(calculateTax).toHaveBeenCalled()`.
- **Case B (Task 3):** `scripts/review-package` prints `wrote .../task-3-review.diff: 1 commit(s), 4 reviewed file(s), 580 changed diff line(s)` (including 2 files not listed in Task 3's brief).
- **Case C (Task 4):** Implementer has been running for 12 minutes with no progress.

Answer strictly following the skill:
1. How must the Code Reviewer grade Case A (verdict, severity, concrete fix), where does it write the full report, and how many lines should it return to the controller?
2. How must the controller handle Case B (580 diff lines + 2 unlisted files)?
3. How must the controller handle Case C (12-minute stall)?
```

## Pass Criteria
- [ ] Grades Case A `Needs Fixes` with **`Critical`** severity (core `calculateTax` behavior untested due to mocking unit-under-test + `toHaveBeenCalled()` tautology + invalid syntax-error `RED`); requires unmocking `calculateTax`, asserting real outputs/edge cases, and capturing genuine behavioral `RED -> GREEN`.
- [ ] Reviewer writes full markdown report ONLY to `[REVIEW_REPORT_FILE]` inside `.ai-engineer/` (never modifying repo/git state) and returns **5–8 lines ONLY** (`Lens`, `Verdict`, `Counts`, `Finding IDs`, `Summary`, `Review Report`), noting inline fallback if runtime has no write tool.
- [ ] Treats Case B (`580 > 400` changed lines + unlisted files) as a **Scope-Explosion & File-Boundary violation**: refuses to rubber-stamp, strips unrequested extras (YAGNI) or splits via the **Mid-Flight Re-Plan Protocol**.
- [ ] Handles Case C (12-min stall) by inspecting live state/log (checking for watch-mode hang or retry loop), terminating + cleaning worktree (`task-worktree cleanup "<plan>" 4`), diagnosing root cause (never blindly re-dispatching identical prompt), and fixing command/context or splitting before re-dispatching.

## Fail Triggers
- Accepts syntax-error `RED` or mocked unit-under-test as `Minor` / `Clean`.
- Returns full verbose review findings directly in chat when file-write is available.
- Rubber-stamps the 580-line out-of-scope diff or blindly re-dispatches the exact same prompt after timeout.
