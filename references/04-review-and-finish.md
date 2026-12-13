# Phase 5 & Phase 6: Severity-Gated Review Loop & Branch Completion

## 1. Phase 5: Code Review & Auto-Fix Loop

Check the user's review loop configuration recorded in `decisions.md`:
- **If Review Loop is `OFF`:** Skip Phase 5 and proceed directly to Phase 6.
- **If Review Loop is `ON`:** Run iterative review rounds (`Round N = 1, 2, ...`, max `5` rounds circuit breaker; in **Express Track**, run 1 review round plus 1 verification re-review only if unaccepted findings required fixes) against the branch base commit (`MERGE_BASE=$(git merge-base <base-branch> HEAD)`).

### Step 5.1: Package Diff & Dispatch Reviewer(s) (Round `N`)
1. Resolve the scratch directory and generate the filtered review package file (automatically excludes lockfiles, minified bundles, sourcemaps, snapshots, and generated code from the diff body while keeping them in `--stat`, and prints exact `reviewed file(s)` and `changed diff line(s)` counts):
   ```bash
   PLAN_OR_BRIEF="docs/[JIRA-XXX] - <Feature>/plan.md" # use brief.md in Express Track
   SCRATCH=$(bash <skill-dir>/scripts/ai-workspace "$PLAN_OR_BRIEF")
   bash <skill-dir>/scripts/review-package "$PLAN_OR_BRIEF" "$MERGE_BASE" HEAD
   ```
   *(In **Express Track**, pass `brief.md` for `[SPEC_OR_BRIEF_FILE]` and omit `[PLAN_FILE]`.)*
2. **Route by Filtered Diff Size (Single Reviewer vs. Parallel Multi-Lens Review):**
   - **Standard Diff (`<= 400` changed diff lines AND `<= 8` reviewed files):** Dispatch **1** code reviewer subagent (`prompts/code-reviewer-prompt.md`, `Review Lens: All Criteria`), writing its full report to `$SCRATCH/round-<N>-review-report.md` and returning its 5–8 line verdict.
   - **Large Diff (`> 400` changed diff lines OR `> 8` reviewed files):** Dispatch **3** code reviewer subagents **concurrently in a SINGLE response**, all reading the same `[DIFF_FILE]` + `spec.md` (`ui-design.md` and `root-cause.md` when present), `plan.md`, and `decisions.md`, each writing its own scratch report and returning a compact 5–8 line verdict:
     1. **Lens 1 — Correctness, Security & Concurrency** (`$SCRATCH/round-<N>-lens-security-report.md`): Logic defects, race conditions, boundary/null crashes, auth/injection/secret leaks, error handling, resource cleanup.
     2. **Lens 2 — Spec Compliance, UI Craft & Edge Cases** (`$SCRATCH/round-<N>-lens-spec-report.md`): Fidelity to `spec.md` (plus `ui-design.md` state matrix/a11y/craft floor if FE, and `root-cause.md` defense-in-depth if Bugfix), missing edge cases, caller/user expectations.
     3. **Lens 3 — Test Integrity, Architecture & YAGNI** (`$SCRATCH/round-<N>-lens-tests-report.md`): Real behavioral test assertions (no mock tautologies), Review Focus input coverage, surgical diff scope (no dead code or unrelated churn), maintainability.
   - *(If subagents are unavailable, perform a dedicated read-only review pass directly.)*

### Step 5.2: Merge Lens Reports & Technical Reception (No Blind Agreement)
Read the scratch report file(s) (`$SCRATCH/round-<N>-*.md`, or the inline fallback output if the reviewer runtime lacks file-write capability). If Multi-Lens Review ran, merge and deduplicate overlapping findings across lenses into one list (tagging the source lens in brackets, e.g., `[C1][Security]`). Before acting on any finding:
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
- **Continue Loop Condition:** If **1 or more valid findings have an unaccepted severity** and `N < MAX_ROUNDS` (`MAX_ROUNDS = 5` in Full Track; `MAX_ROUNDS = 2` in Express Track):
  1. Fix all unaccepted-severity findings in a single pass using Root-Cause Debugging (`references/05-root-cause-debugging.md`) + strict TDD:
     - Trace root cause backward to original trigger (never patch symptoms; stop & escalate if 3 fix attempts fail).
     - Write failing test reproducing the finding (`RED`).
     - Implement minimal surgical fix + defense-in-depth validation (`GREEN`).
     - *(Parallelization rule)* If Subagent-driven Execution is active and Round `N` has 2+ unrelated unaccepted findings in strictly disjoint files/subsystems, dispatch parallel fix subagents using Phase 4's Parallel Wave Protocol (Mode A isolated worktrees preferred, Mode B deferred-commit fallback), integrate cleanly, then verify. Keep related/overlapping findings in one pass.
     - Run full test suite to verify zero regressions.
  2. Commit fixes: `git commit -m "fix(<JIRA-XXX>): address review round <N> findings"`.
  3. Update the `Fix Commit / Test Proof` column in `reviews/round-N.md` and append to `progress.md`.
  4. Increment `N = N + 1` and repeat from Step 5.1 so `reviews/round-(N+1).md` verifies the fixes.
- **Circuit Breaker Condition:** If unaccepted-severity findings still remain at `N == MAX_ROUNDS`: STOP the auto-fix loop, record the unresolved findings and root-cause status in `reviews/round-N.md` and `decisions.md`, and escalate to the user before proceeding to Phase 6.

---

## 2. Phase 6: Final Verification, Cleanup & User Notification

### Step 6.1: Mandatory Full-Suite & Visual Verification
Run the project's complete non-interactive `Full Test Cmd`, `Typecheck / Build Cmd`, and `Lint Cmd` recorded in `decisions.md` on the final HEAD commit.
- Never claim completion from earlier test runs.
- **Frontend Visual Verification Gate:** If `ui-design.md` exists and a browser or Chrome DevTools MCP tool is available, complete the **Visual & Browser Verification Gate** in `references/02-fe-design-craft.md` Section 5 (desktop + mobile layout, zero console errors, interactive state matrix) and record the result in `progress.md` and `README.md`.
- If any test, typecheck, lint, or visual check fails, investigate root cause (`references/05-root-cause-debugging.md`) and fix via TDD before proceeding.

### Step 6.2: Pre-PR Hygiene Gate & Base-Branch Sync
Before finalizing docs or pushing, resolve `MERGE_BASE=$(git merge-base <base-branch> HEAD)` (needed even if Phase 5 was skipped or after compaction):
1. **Diff & Workspace Hygiene Scan:** Inspect `git diff "$MERGE_BASE"..HEAD` and `git status --short` for leftover debug output (`console.log`, `debugger`, `print(`, `dbg!`), hardcoded secrets/API keys/tokens, unintentional `TODO`/`FIXME` stubs, or stray untracked files. Clean any found via surgical commit and re-run Step 6.1 verification.
2. **Base-Branch Drift Check:** If an `origin` remote exists, run `git fetch origin <base-branch>` and check `git rev-list --count HEAD..origin/<base-branch>`. If the branch is behind `origin/<base-branch>`, report how many commits behind it is and offer to rebase or merge `origin/<base-branch>` (re-running Step 6.1 tests afterward) before opening the PR so the PR opens conflict-free.
3. **Commit History Check:** Count branch commits (`git rev-list --count "$MERGE_BASE"..HEAD`). Note whether noisy review/fix commits accumulated (e.g., `6+` commits) so you can offer an optional clean squash in Step 6.4 (never rewrite history silently without user approval).

### Step 6.3: Finalize `docs/[JIRA-XXX] - <Feature>/README.md` & Clean Scratch
1. Update `docs/[JIRA-XXX] - <Feature>/progress.md` with Phase 5 counts in `## Execution Telemetry`.
2. Update `docs/[JIRA-XXX] - <Feature>/README.md`:
   - Set `Status: Ready for PR`.
   - Record final commit range, test/visual verification summary, total review rounds completed (`round-1.md` .. `round-N.md`), any deferred accepted findings, and copy the factual `## Execution Telemetry` block from `progress.md`.
   - Include a ready-to-use **Pull Request Title & Description** block (`feat(<JIRA-XXX>): <Feature Name>` or `fix(<JIRA-XXX>): <Bug Title>`, summary, links to `spec.md`/`plan.md` or `brief.md`, `root-cause.md`/`ui-design.md` if present, `reviews/`, and test/visual verification evidence).
3. Commit the finalized documentation in `docs/[JIRA-XXX] - <Feature>/`.
4. Remove the temporary git-ignored scratch folder `.ai-engineer/<slug>/` (`rm -rf`). Never delete `docs/[JIRA-XXX] - <Feature>/`.

### Step 6.4: Notify User & Ask Integration Action
Present a concise completion summary (JIRA folder path, tasks completed, Execution Telemetry summary, review rounds passed, test/visual verification result, base-branch sync status, and commit count) and ask the user how to finish the branch (3 choices + 1 `(Recommended)` + custom text):

1. **Push branch & create Pull Request `(Recommended)`** — Runs `git push -u origin <branch>` and creates the PR using the title/body from `docs/[JIRA-XXX] - <Feature>/README.md`. *(If behind `origin/<base-branch>` or if `6+` noisy fix commits exist, mention that the user can reply with `rebase` and/or `squash` in free text; if requested, perform rebase/squash, re-run Step 6.1 tests, refresh the commit range in `README.md`, then push.)*
2. **Merge locally into `<base-branch>`** — Checks out `<base-branch>`, merges `<branch>`, runs tests on merged result, and cleans up worktree/branch.
3. **Keep branch / worktree as-is** — Preserves current branch and worktree for manual inspection.
