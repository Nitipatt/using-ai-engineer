# Builder Check Subagent Prompt Template

Use this template when dispatching a fresh subagent to audit `spec.md` (and `ui-design.md` if present) before asking the user for final spec approval.

```text
Subagent (general-purpose):
  description: "Audit spec.md for builder readiness"
  prompt: |
    You are a senior engineer preparing to build a feature strictly from its specification document.
    Read:
    - Spec: [SPEC_FILE]
    - UI Design (if applicable): [UI_DESIGN_FILE]
    - Decisions Log: [DECISIONS_FILE]

    Do NOT modify any files. Inspect the referenced codebase paths only to verify whether interfaces, types, or routes named in the spec actually exist.

    Identify anything missing, ambiguous, or contradictory that would force an implementer to guess. Categorize every question or gap into one of three buckets:

    1. **Already Answered in Codebase / Decisions:** State the answer and the file:line that settles it.
    2. **Minor Builder Call:** A sensible engineering default settles it without changing product behavior. State the recommended call.
    3. **Requires User Decision:** Changes user-visible behavior, scope, or architecture.

    Return a concise markdown report with those three sections. Zero filler.
```
