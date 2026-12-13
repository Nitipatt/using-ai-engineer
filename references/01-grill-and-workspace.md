# Phase 1 & Phase 2: Grill, Workspace Setup, and Specification

<HARD-GATE>
Do NOT perform deep codebase analysis, root-cause debugging, spec writing, planning, or coding before:
1. Asking Phase 1 Round 1 (JIRA Card & Feature Name, Workspace Isolation, Code Review & Auto-Fix Loop, plus initial requirement questions).
2. Receiving the user's answers (or `skip`).
3. Setting up the workspace and writing `docs/[JIRA-XXX] - <Feature>/README.md` and `docs/[JIRA-XXX] - <Feature>/decisions.md` with the git owner metadata header.
</HARD-GATE>

## 1. Resolve Git Owner Identity

Before creating any file, capture git author metadata once:

```bash
OWNER_NAME=$(git config user.name || echo "Unknown")
OWNER_EMAIL=$(git config user.email || echo "unknown@local")
```

Use `bash <skill-dir>/scripts/doc-header` to generate the top metadata blockquote for every markdown file under `docs/[JIRA-XXX] - <Feature>/`.

---

## 2. Phase 1: Frontier Grilling & Process Setup

### Rules of Grilling
1. **Skip Escape Hatch:** Start the very first message with:
   > "Reply `skip` at any point to skip remaining questions and proceed with the `(Recommended)` defaults."
2. **Question Format Contract:**
   - Use the platform's `question` tool when available; otherwise format clearly in chat.
   - **Every question MUST have exactly 3 choices**, with Option 1 marked `(Recommended)`.
   - **Always allow free-text custom input** so the user can type any custom value.
3. **Design-Tree Frontier Rounds:**
   - Ask all independent prerequisite questions in the current round.
   - Never ask a downstream question whose prerequisite is still unsettled in the current round.
   - Look up codebase facts yourself (via `read`/`grep`/`glob`); only ask the user for product/process decisions.
   - If the user replies `skip`, record `(Recommended)` choices for all remaining questions in `decisions.md` and proceed immediately.

### Round 1: Mandatory Working Process Questions

Include these three process questions in Round 1 alongside your initial requirement frontier questions:

1. **JIRA Card & Feature Name**
   - Used for folder `docs/[JIRA-XXX] - <Feature>/`, branch `feat/JIRA-XXX-<slug>`, commits, and PR title.
   - If JIRA ID was in the user's prompt, confirm it as Option 1 `(Recommended)`; otherwise propose 3 sensible formats/IDs (e.g., `1. [JIRA-001] - <Inferred Feature> (Recommended)`, `2. [TASK-001] - <Inferred Feature>`, `3. [HOTFIX-001] - <Inferred Feature>`) and invite the user to enter their exact `[JIRA-XXX] - Feature Name` via free text.
2. **Workspace Isolation**
   - `1. Isolated Git Worktree (Recommended)` — creates isolated worktree on `feat/<jira-id>-<slug>`
   - `2. New working branch in current checkout` — runs `git checkout -b feat/<jira-id>-<slug>`
   - `3. Keep current branch as-is` — works directly on the active branch
3. **Code Review & Auto-Fix Loop**
   - `1. ON — Accept Minor only; auto-fix Critical & Important (Recommended)`
   - `2. ON — Accept Minor & Important; auto-fix Critical only`
   - `3. OFF — Skip post-implementation review loop`
   - *(Note in description: User can also type `Accept none` in free text to auto-fix all severities including Minor, or customize accepted severities.)*

---

## 3. Isolated Workspace Setup

Execute the user's workspace choice:

### Option 1: Isolated Git Worktree (Recommended)
1. **Detect existing worktree:**
   ```bash
   GIT_DIR=$(cd "$(git rev-parse --git-dir)" 2>/dev/null && pwd -P)
   GIT_COMMON=$(cd "$(git rev-parse --git-common-dir)" 2>/dev/null && pwd -P)
   SUBMODULE=$(git rev-parse --show-superproject-working-tree 2>/dev/null || true)
   ```
   If `GIT_DIR != GIT_COMMON` and `SUBMODULE` is empty, you are already in a linked worktree — stay there.
2. **Create worktree:**
   - Prefer native harness worktree tool (`worktree_create` / `EnterWorktree`) if available, then move session if supported.
   - Otherwise, use `.worktrees/<branch-slug>`:
     - Verify `.worktrees` is git-ignored (`git check-ignore -q .worktrees`); if not, add `.worktrees/` to `.gitignore`.
     - Run `git worktree add ".worktrees/$BRANCH_NAME" -b "$BRANCH_NAME"`.
3. **Project Setup & Baseline Test:**
   - Install dependencies if lockfile/manifest exists (`npm install`, `cargo build`, `pytest`, `go mod download`).
   - Run baseline test suite to confirm clean starting state.

### Option 2: New Working Branch
```bash
git checkout -b "feat/${JIRA_ID}-${FEATURE_SLUG}"
```

### Option 3: Current Branch
Stay on `$(git branch --show-current)`.

---

## 4. Initialize `README.md` and `decisions.md`

Create directory `docs/[JIRA-XXX] - <Feature>/` and write:

### `docs/[JIRA-XXX] - <Feature>/decisions.md`
```markdown
> **JIRA:** [JIRA-XXX] - <Feature>
> **Owner:** <OWNER_NAME> <<OWNER_EMAIL>>
> **Branch:** `<BRANCH_NAME>`
> **Created:** <YYYY-MM-DD HH:MM> | **Updated:** <YYYY-MM-DD HH:MM>

# Decisions & Process Configuration

## Working Process Configuration
- **JIRA Folder:** `docs/[JIRA-XXX] - <Feature>/`
- **Workspace Mode:** <Worktree | New Branch | Current Branch>
- **Review & Auto-Fix Loop:** <ON | OFF>
- **Accepted Severities (Skip Auto-Fix):** <Minor | Minor, Important | None | N/A>

## Requirement Clarification Log (Grill Q&A)
| Round | Question | Options Offered | User Choice |
|-------|----------|-----------------|-------------|
| 1 | ... | 1. ... (Recommended)<br>2. ...<br>3. ... | ... |

## Autonomous Technical Rulings
*(Populated during Planning, Implementation, and Review when resolving ambiguities)*
```

### `docs/[JIRA-XXX] - <Feature>/README.md` (Initial Stub)
```markdown
> **JIRA:** [JIRA-XXX] - <Feature>
> **Owner:** <OWNER_NAME> <<OWNER_EMAIL>>
> **Branch:** `<BRANCH_NAME>`
> **Status:** In Progress
> **Created:** <YYYY-MM-DD HH:MM> | **Updated:** <YYYY-MM-DD HH:MM>

# [JIRA-XXX] - <Feature>

## Artifact Index
- [Decisions & Q&A Log](./decisions.md)
- [Specification](./spec.md)
- [Implementation Plan](./plan.md)
- [Execution Progress](./progress.md)
- [Review Rounds](./reviews/)
```
*(Add `- [Root Cause Analysis](./root-cause.md)` if Bugfix task, and `- [UI Design System](./ui-design.md)` if Frontend/UI task.)*

---

## 5. Phase 2: Specification (`spec.md`) & Builder Check

### Write `docs/[JIRA-XXX] - <Feature>/spec.md`
```markdown
> **JIRA:** [JIRA-XXX] - <Feature>
> **Owner:** <OWNER_NAME> <<OWNER_EMAIL>>
> **Branch:** `<BRANCH_NAME>`
> **Status:** Draft
> **Created:** <YYYY-MM-DD HH:MM> | **Updated:** <YYYY-MM-DD HH:MM>

# Specification: <Feature>

## 1. Intent & Problem Statement
[Why this exists and what user/system problem it solves]

## 2. Goals, Non-Goals & Anti-Goals
- **Goals:** [Must achieve]
- **Non-Goals:** [Explicitly out of scope for this ticket]
- **Anti-Goals:** [Outcomes that constitute failure even if technically working]

## 3. Functional Requirements & Behavior
[Exact behaviors, data flows, API contracts, edge cases, error states]

## 4. Global Constraints
[Version floors, dependency limits, security/performance rules, naming rules — copied verbatim into plan and reviews]

## 5. Builder Calls & Open Choices
[Decisions delegated to engineering, marked explicitly as Builder Calls]
```

### Bugfix Check & Frontend / UI Check
- **Parallel Read-Only Discovery:** Once Round 1 is answered and the workspace is initialized, independent read-only investigations (e.g., exploring separate codebase modules, inspecting incumbent UI tokens, or reading reference tests) may be dispatched as parallel read-only subagents to speed up Phase 2.
- **If the task is a Bugfix / Defect / Regression:**
  - **REQUIRED:** Read `references/05-root-cause-debugging.md` NOW, complete Phases 1–3 (reproduce, backward call-stack trace, pattern analysis, single hypothesis verification), and create `docs/[JIRA-XXX] - <Feature>/root-cause.md` before `spec.md`.
- **If the task touches Frontend UI, components, pages, styling, or UX flows:**
  - **REQUIRED:** Read `references/02-fe-design-craft.md` NOW and create `docs/[JIRA-XXX] - <Feature>/ui-design.md` alongside `spec.md`.

### Builder Check & Approval Gate
1. Dispatch a fresh subagent using `prompts/builder-check-prompt.md` (or perform a dedicated read-only audit pass if subagents are unavailable) against `spec.md` (and `ui-design.md` / `root-cause.md`).
2. Resolve minor gaps as Builder Calls in `spec.md` and `decisions.md`.
3. Ask the user to approve `spec.md` (unless the user already used `skip`). Once approved, update `spec.md` header status to `Approved`.
