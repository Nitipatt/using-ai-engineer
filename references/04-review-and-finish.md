# Phase 5 & Phase 6: Severity-Gated Review Loop & Branch Completion

## 1. Phase 5: Code Review & Auto-Fix Loop

Check the user's review loop configuration recorded in `decisions.md`:
- **If Review Loop is `OFF`:** Skip Phase 5 and proceed directly to Phase 6.
- **If Review Loop is `ON`:** Run iterative review rounds (`Round N = 1, 2, ...`, max `5` rounds circuit breaker) against the branch base commit (`MERGE_BASE=$(git merge-base <base-branch> HEAD)`).

### Step 5.1: Package Diff & Dispatch Reviewer (Round `N`)
1. Generate the review package file:
   ```bash
   bash <skill-dir>/scripts/review-package "docs/[JIRA-XXX] - <Feature>/plan.md" "$MERGE_BASE" HEAD
   ```
2. Dispatch a read-only code reviewer subagent using `prompts/code-reviewer-prompt.md` (or perform a dedicated read-only review pass if subagents are unavailable), passing:
   - `spec.md` (and `ui-design.md` / `root-cause.md` if present)
   - `plan.md` and `decisions.md`
   - The generated `.diff` review package path

### Step 5.2: Technical Reception & Verification (No Blind Agreement)
Before acting on any finding from the reviewer:
1. **Verify Against Codebase:** Read the cited `file:line`. Check if the finding is technically valid for this stack, aligns with `spec.md`, and does not violate YAGNI.
2. **Classify Each Finding's Action:**
   - **Rejected (False Positive / YAGNI / Conflicts with Spec):** Do not implement. Document technical reasoning in the Resolution Table and log a `Ruling:` in `decisions.md`.
   - **Skipped (Accepted Severity):** Finding is valid, and its severity (`Minor`, or `Minor`/`Important` per user config in `decisions.md`) is in the user's **Accepted Severities** list.
   - **Must Fix (Unaccepted Severity):** Finding is valid and its severity is NOT in the user's Accepted Severities list (e.g. `Critical` or `Important` when only `Minor` is accepted).

### Step 5.3: Write `docs/[JIRA-XXX] - <Feature>/reviews/round-N.md`
Save every review round's full report and resolution table to `docs/[JIRA-XXX] - <Feature>/reviews/round-N.md`:

```markdown
> **JIRA:** [JIRA-XXX] - <Feature>
> **Owner:** <OWNER_NAME> <<OWNER_EMAIL>>
> **Branch:** `<BRANCH_NAME>`
> **Round:** <N> | **Range:** `<BASE_SHORT>..<HEAD_SHORT>`
> **Accepted Severities Config:** <e.g. Minor only>
> **Round Verdict:** <Clean | Accepted Only (Loop Complete) | Fixes Required>
> **Created:** <YYYY-MM-DD HH:MM> | **Updated:** <YYYY-MM-DD HH:MM>

# Code Review — Round <N>

## 1. Strengths
- [Specific well-implemented items with file:line references]

## 2. Findings by Severity

### Critical (Must Fix)
- **[C1]** `path/to/file:line` — [Issue, impact, and recommended fix] *(or "None")*

### Important (Should Fix)
- **[I1]** `path/to/file:line` — [Issue, impact, and recommended fix] *(or "None")*

### Minor (Nice to Have)
- **[M1]** `path/to/file:line` — [Issue, impact, and recommended fix] *(or "None")*

## 3. Technical Reception & Resolution Table
| ID | Severity | Technical Evaluation | Action | Fix Commit / Test Proof |
|----|----------|----------------------|--------|-------------------------|
| C1 | Critical | Valid: null input throws unhandled error | Fixed | `a1b2c3d` (`test_null_input` RED->GREEN) |
| M1 | Minor | Valid: magic number 100 in helper | Skipped (Accepted Severity) | Deferred per review config |
```

### Step 5.4: Severity Gate Decision
Check all valid findings in Round `N`:
- **Exit Condition:** If **zero findings** exist, OR **all valid findings have severities inside the user's Accepted Severities list**:
  - Mark `Round Verdict: Accepted Only (Loop Complete)` (or `Clean`) in `reviews/round-N.md`.
  - Exit the review loop and proceed to Phase 6.
- **Continue Loop Condition:** If **1 or more valid findings have an unaccepted severity** (and `N < 5`):
  1. Fix all unaccepted-severity findings in a single pass using Root-Cause Debugging (`references/05-root-cause-debugging.md`) + strict TDD:
     - Trace root cause backward to original trigger (never patch symptoms; stop & escalate if 3 fix attempts fail).
     - Write failing test reproducing the finding (`RED`).
     - Implement minimal surgical fix + defense-in-depth validation (`GREEN`).
     - *(Parallelization rule)* If Subagent-driven Execution is active and Round `N` has 2+ unrelated unaccepted findings in strictly disjoint files/subsystems, dispatch parallel fix subagents using Phase 4's Parallel Wave Protocol (Mode A isolated worktrees preferred, Mode B deferred-commit fallback), integrate cleanly, then verify. Keep related/overlapping findings in one pass.
     - Run full test suite to verify zero regressions.
  2. Commit fixes: `git commit -m "fix(<JIRA-XXX>): address review round <N> findings"`.
  3. Update the `Fix Commit / Test Proof` column in `reviews/round-N.md` and append to `progress.md`.
  4. Increment `N = N + 1` and repeat from Step 5.1 so `reviews/round-(N+1).md` verifies the fixes.

---

## 2. Phase 6: Final Verification, Cleanup & User Notification

### Step 6.1: Mandatory Full-Suite Verification
Run the project's complete test/build/typecheck suite on the final HEAD commit.
- Never claim completion from earlier test runs.
- If any test fails, investigate root cause (`references/05-root-cause-debugging.md`) and fix via TDD before proceeding.

### Step 6.2: Finalize `docs/[JIRA-XXX] - <Feature>/README.md` & Clean Scratch
1. Update `docs/[JIRA-XXX] - <Feature>/README.md`:
   - Set `Status: Ready for PR`.
   - Record final commit range, test suite output summary, total review rounds completed (`round-1.md` .. `round-N.md`), and any deferred accepted findings.
   - Include a ready-to-use **Pull Request Title & Description** block (`feat(<JIRA-XXX>): <Feature Name>`, summary, spec/plan/review links, test evidence).
2. Commit the finalized documentation in `docs/[JIRA-XXX] - <Feature>/`.
3. Remove the temporary git-ignored scratch folder `.ai-engineer/<slug>/` (`rm -rf`). Never delete `docs/[JIRA-XXX] - <Feature>/`.

### Step 6.3: Notify User & Ask Integration Action
Present a concise completion summary (JIRA folder path, tasks completed, review rounds passed, test suite result) and ask the user how to finish the branch (3 choices + 1 `(Recommended)` + custom text):

1. **Push branch & create Pull Request `(Recommended)`** — Runs `git push -u origin <branch>` and creates the PR using the title/body from `docs/[JIRA-XXX] - <Feature>/README.md`.
2. **Merge locally into `<base-branch>`** — Checks out `<base-branch>`, merges `<branch>`, runs tests on merged result, and cleans up worktree/branch.
3. **Keep branch / worktree as-is** — Preserves current branch and worktree for manual inspection.
