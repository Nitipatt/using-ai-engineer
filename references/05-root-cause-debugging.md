# Root-Cause Debugging Protocol

Apply this protocol whenever:
1. The user's request is a **bugfix, test failure, regression, build error, or performance issue**.
2. A step's verification output in **Phase 4** fails unexpectedly.
3. Fixing a bug finding in **Phase 5** review rounds.

## The Debugging Iron Law

```text
NO FIXES WITHOUT ROOT CAUSE INVESTIGATION FIRST
```

Symptom patches and guess-and-check edits are forbidden. Complete Phases 1–3 before writing any fix in Phase 4.

---

## The 4 Mandatory Debugging Phases

### Phase 1: Root Cause Investigation (Before Any Fix)
1. **Read Error Messages & Stack Traces Completely:** Note exact file paths, line numbers, error codes, and warnings.
2. **Reproduce Consistently:** Identify the exact command or steps that trigger the failure reliably. If intermittent, add diagnostic instrumentation first — never guess.
3. **Check Recent Changes:** Inspect `git diff` / `git log` / dependency or config changes.
4. **Instrument Multi-Component Boundaries:** When data crosses boundaries (UI -> API -> Service -> DB, or CI -> build -> script), log input/output/env state at each boundary in a single diagnostic run to pinpoint which boundary fails.
5. **Backward Call-Stack Tracing:**
   - Never fix merely where the error surfaces.
   - Trace backward up the call chain: *What called this? What value was passed? Where did the bad/empty value originate?*
   - Fix at the original source trigger, not at the downstream symptom.

### Phase 2: Pattern Analysis
1. **Locate Working Examples:** Find similar working code in the same repository.
2. **Compare Completely:** Read the working reference implementation line-by-line without skimming.
3. **List Every Difference:** Identify all differences in inputs, state, lifecycle, dependencies, or environment between the working and broken paths.

### Phase 3: Single Hypothesis & Minimal Test
1. **State One Explicit Hypothesis:** Write down: *"Root cause is `X` at `file:line` because `Y`."*
2. **Test One Variable at a Time:** Make the smallest diagnostic check to confirm or refute the hypothesis.
3. **If Refuted:** Revert any diagnostic edit, form a new hypothesis from the new evidence, and re-verify. Never stack speculative fixes on top of failed ones.

### Phase 4: TDD Root-Cause Fix & Defense-in-Depth
1. **Create Failing Reproduction Test (`RED`):** Write an automated test reproducing the exact bug and watch it fail.
2. **Implement Single Root-Cause Fix (`GREEN`):**
   - Fix the source trigger identified in Phase 1–3.
   - **Defense-in-Depth:** Where bad data caused the bug, add validation at both the entry boundary and the internal operation layer so the bug becomes structurally impossible.
   - Remove any temporary debug logging before committing.
3. **Verify Full Suite:** Confirm the reproduction test passes and the full test suite remains green.

---

## The 3-Strike Architecture Breaker (Mandatory Stop)

Count every fix attempt on the same issue:
- **Attempt 1 or 2 fails:** Stop, revert the failed fix, return to Phase 1 with the new evidence, and record the failed hypothesis in `progress.md`.
- **Attempt 3 fails (`>= 3` failed fixes):**
  - **STOP IMMEDIATELY.** Do NOT attempt Fix #4.
  - 3+ failed fixes indicate an architectural or design flaw (hidden shared state, broken coupling, wrong abstraction).
  - Document the 3 attempted hypotheses and findings in `decisions.md` / `root-cause.md` and ask the user how to proceed (3 choices + 1 `(Recommended)` + free text).

---

## Artifact for Bugfix Tickets: `docs/[JIRA-XXX] - <Bug>/root-cause.md`

When the ticket itself is a bugfix/defect, create `docs/[JIRA-XXX] - <Bug>/root-cause.md` (with the standard `scripts/doc-header` Owner metadata block) alongside `spec.md`:

```markdown
> **JIRA:** [JIRA-XXX] - <Bug Title>
> **Owner:** <OWNER_NAME> <<OWNER_EMAIL>>
> **Branch:** `<BRANCH_NAME>`
> **Status:** Root Cause Confirmed
> **Created:** <YYYY-MM-DD HH:MM> | **Updated:** <YYYY-MM-DD HH:MM>

# Root Cause Analysis: <Bug Title>

## 1. Symptom & Reproduction
- **Observed Failure:** [Exact error message / stack trace / broken behavior]
- **Reproduction Command / Steps:** `<exact command or steps>`

## 2. Backward Call-Stack Trace
1. **Symptom Point:** `fileA:line` — [Where error surfaces]
2. **Intermediate Caller:** `fileB:line` — [What passed the invalid state/value]
3. **Original Trigger (Root Cause):** `fileC:line` — [Where bad state originated and why]

## 3. Working vs. Broken Pattern Comparison
- **Working Reference:** `fileWorking:line`
- **Key Difference:** [Exact difference causing failure]

## 4. Verified Hypothesis & Defense-in-Depth Plan
- **Confirmed Hypothesis:** [Why root cause X produces symptom Y]
- **Source Fix:** [Minimal change at `fileC:line`]
- **Defense-in-Depth Layers:** [Entry validation + internal guard]
- **Reproduction Test:** `path/to/test.ext::<test_name>`
```
