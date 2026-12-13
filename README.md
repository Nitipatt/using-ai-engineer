# using-ai-engineer

> **End-to-End Autonomous AI Software Engineering Skill for Coding Agents**

`using-ai-engineer` is an orchestrator skill for AI agents (Antigravity, Claude Code, Cursor, Windsurf, OpenCode, and Codex) that enforces software engineering rigor: requirement discovery, root-cause debugging, traceable specifications, test-driven development (TDD), surgical code modifications, automated severity-gated review loops, and git/PR lifecycle management.

---

## Why `using-ai-engineer`?

Most AI agents jump immediately to writing code when prompted, causing:
- Missing edge cases and unstated requirements
- Breaking existing architecture and untested regression bugs
- Code bloat, unnecessary refactoring, and dead code (violating YAGNI)
- Fictitious test verification ("hallucinated passes")
- Untracked artifacts with no audit trail

`using-ai-engineer` replaces fragmented skills with a unified 6-phase engineering lifecycle protected by strict hard-gates.

---

## Core Pillars & Iron Laws

1. **Process Before Code:** No implementation code without an approved specification and bite-sized TDD plan.
2. **Git Owner Metadata:** Every document under `docs/[JIRA-XXX] - <Feature>/` begins with git author, branch, and timestamp metadata.
3. **TDD Iron Law:** No production code without a failing automated test first (`RED` $\to$ `GREEN` $\to$ `REFACTOR`).
4. **Root-Cause Iron Law:** For bug fixes, fixes are forbidden until symptom reproduction, backward tracing, and single-hypothesis validation occur. Stop after 3 failed fix attempts.
5. **Surgical Scope:** Touch only task-scoped lines. Keep diffs minimal, clean, and intentional.
6. **Severity-Gated Review:** Changes run through a Senior Staff reviewer subagent prompt. Critical and Important findings must be addressed via TDD before merge.

---

## 6-Phase Lifecycle

```
┌────────────────────────────────────────────────────────┐
│ Phase 1: Frontier Grilling & Workspace Isolation       │
│ • Ask 3-choice questions (JIRA, Full/Express track,    │
│   branch mode, review loop severity threshold)         │
│ • "skip" escape hatch available                        │
│ • Setup git worktree + capture non-interactive cmds    │
└──────────────────────────┬─────────────────────────────┘
                           ▼
┌────────────────────────────────────────────────────────┐
│ Phase 2: Root Cause / Spec (or Express Brief) / UI     │
│ • Bugfix: Root-cause debugging (reproduce & trace)     │
│ • UI/Frontend: State matrix, design tokens, a11y       │
│ • Full: spec.md + Builder Check | Express: brief.md    │
└──────────────────────────┬─────────────────────────────┘
                           ▼
┌────────────────────────────────────────────────────────┐
│ Phase 3: Bite-Sized TDD Plan & Execution Gate          │
│ • Write plan.md (waves) + validate via plan-check      │
│ • Initialize progress.md & pause for execution choice: │
│   1. Subagent-driven (parallel)  2. Inline  3. Pause   │
└──────────────────────────┬─────────────────────────────┘
                           ▼
┌────────────────────────────────────────────────────────┐
│ Phase 4: Strict TDD Implementation (Wave-Parallel)     │
│ • Resume check (progress.md + task-worktree list)      │
│ • Parallel waves + Mode A Ready-Queue & pipelined rev  │
│ • RED: Write failing test, verify it fails             │
│ • GREEN: Minimal code to pass                          │
│ • REFACTOR: Clean up without changing behavior         │
│ • Wave verification gate (+ FE visual check if UI)     │
│ • Update progress.md ledger with commit SHAs           │
└──────────────────────────┬─────────────────────────────┘
                           ▼
┌────────────────────────────────────────────────────────┐
│ Phase 5: Severity-Gated Code Review & Fix Loop         │
│ • Lockfile-filtered diffs + disk-backed compact reports│
│ • Auto Multi-Lens parallel review (>400 lines/>8 files)│
│ • Triage: Critical, Important, Minor                   │
│ • Auto-fix loop resolves unaccepted severities         │
└──────────────────────────┬─────────────────────────────┘
                           ▼
┌────────────────────────────────────────────────────────┐
│ Phase 6: Final Verification, Hygiene & PR Handoff      │
│ • Run full non-interactive test/typecheck/lint suite   │
│ • FE Visual Gate (if UI) + Pre-PR Hygiene & Base Sync  │
│ • Finalize README.md (with Telemetry) & PR description │
│ • Delete scratch directory (.ai-engineer/<slug>/)      │
│ • User prompt: Push & PR (opt. squash) / Merge / Keep  │
└────────────────────────────────────────────────────────┘
```

---

## Tracked Artifacts Structure

All tracked project documentation is written to `docs/[JIRA-XXX] - <Feature>/`:

```text
docs/[JIRA-235] - Add login page/
├── README.md           # Status summary, test evidence, ready-to-use PR title & body
├── decisions.md        # Q&A log, workflow track, non-interactive cmds & review config
├── brief.md            # (Express Track only) Combined spec + 1-2 file TDD plan
├── spec.md             # (Full Track) Functional requirements, goals, non-goals, constraints
├── root-cause.md       # (Bugfix only) Symptom trace, hypothesis, verification proof
├── ui-design.md        # (UI tasks only) Design tokens, interactive states, a11y
├── plan.md             # Bite-sized TDD tasks with dependency waves & file boundaries
├── progress.md         # Live execution ledger with commit SHAs and RED->GREEN logs
└── reviews/
    ├── round-1.md      # Review findings and resolution table
    └── round-N.md      # Follow-up review rounds
```

Temporary task briefs, raw subagent reports, and diff packages live in `.ai-engineer/<slug>/` (automatically git-ignored and purged in Phase 6).

---

## Installation Guide

### Option 1: Easy Install via Agent Prompt (Recommended)

Copy and paste this prompt directly into your agent session (Antigravity, Claude Code, Cursor, OpenCode, Windsurf, etc.):

```text
Install the `using-ai-engineer` skill into my environment:

1. Determine my agent harness skills directory:
   - For Antigravity / OpenCode:
     - Global: `~/.antigravity/skills/using-ai-engineer`
     - Project-local: `.antigravity/skills/using-ai-engineer`
   - For Claude Code:
     - Global: `~/.claude/skills/using-ai-engineer`
     - Project-local: `.claude/skills/using-ai-engineer`
   - For Cursor / generic agents:
     - Project-local: `.agents/skills/using-ai-engineer` or `.cursor/skills/using-ai-engineer`

2. If the repository is available on GitHub:
   git clone https://github.com/Nitipatt/using-ai-engineer.git <TARGET_SKILLS_DIR>

   Or if installing from a local path:
   git clone /Users/b796an/App/using-ai-engineer <TARGET_SKILLS_DIR>

3. Ensure all scripts are executable:
   chmod +x <TARGET_SKILLS_DIR>/scripts/*

4. Verify that SKILL.md, references/, prompts/, and scripts/ are present in the target directory. Confirm installation when finished.
```

---

### Option 2: Direct Shell / CLI Installation

#### Antigravity / OpenCode

**Global install (available across all projects):**
```bash
git clone https://github.com/Nitipatt/using-ai-engineer.git ~/.antigravity/skills/using-ai-engineer
chmod +x ~/.antigravity/skills/using-ai-engineer/scripts/*
```

**Project-local install:**
```bash
mkdir -p .antigravity/skills
git clone https://github.com/Nitipatt/using-ai-engineer.git .antigravity/skills/using-ai-engineer
chmod +x .antigravity/skills/using-ai-engineer/scripts/*
```

#### Claude Code

**Global install:**
```bash
git clone https://github.com/Nitipatt/using-ai-engineer.git ~/.claude/skills/using-ai-engineer
chmod +x ~/.claude/skills/using-ai-engineer/scripts/*
```

**Project-local install:**
```bash
mkdir -p .claude/skills
git clone https://github.com/Nitipatt/using-ai-engineer.git .claude/skills/using-ai-engineer
chmod +x .claude/skills/using-ai-engineer/scripts/*
```

---

## How to Use

### 1. Triggering the Workflow

Start any feature, enhancement, or bug fix with your AI agent:

```text
/using-ai-engineer Implement user authentication with JWT
```
or simply describe the task:
```text
We have a bug where session tokens expire prematurely on refresh. Please fix it.
```

The agent will recognize `using-ai-engineer`, halt premature coding, and launch **Phase 1: Frontier Grilling**.

### 2. Fast-Forwarding with `skip`

When the agent presents Phase 1 frontier questions, reply:
```text
skip
```
The agent immediately selects all `(Recommended)` defaults (git worktree, automated review loop, standard spec template) and advances directly to specification writing or root-cause reproduction.

### 3. Review Loop Settings

Configure how strictly reviews are handled:
- **Option 1 (Recommended):** Auto-fix `Critical` and `Important` findings via TDD. Minor suggestions are logged as non-blocking suggestions.
- **Option 2:** Auto-fix `Critical` findings only.
- **Option 3:** Review loop off (skip automated review rounds).

---

## Repository Structure

```text
using-ai-engineer/
├── SKILL.md                          # Skill definition & agent instruction rules
├── README.md                         # Project documentation and installation guide
├── references/
│   ├── 01-grill-and-workspace.md     # Phase 1 questions & workspace setup rules
│   ├── 02-fe-design-craft.md         # UI/Frontend design tokens, states, a11y
│   ├── 03-plan-and-execute.md        # TDD planning, execution modes, progress tracking
│   ├── 04-review-and-finish.md       # Severity-gated code review & PR handoff
│   └── 05-root-cause-debugging.md    # Investigation procedure for bug fixing
├── prompts/
│   ├── builder-check-prompt.md       # Self-audit prompt before finalizing specs
│   ├── implementer-prompt.md         # Subagent prompt for individual TDD tasks
│   └── code-reviewer-prompt.md       # Senior staff code review subagent prompt
├── scripts/
│   ├── ai-workspace                  # Initializes scratchpad in .ai-engineer/<slug>/
│   ├── doc-header                    # Prepends author & branch metadata to markdown
│   ├── plan-check                    # Validates DAG wave ordering & disjoint file ownership
│   ├── review-package                # Bundles filtered git diff, spec, and plan for review
│   ├── task-brief                    # Extracts isolated task brief for implementers
│   └── task-worktree                 # Creates (env/cache hints), integrates, cleans & aborts worktrees
├── tests/
│   └── test-scripts.sh               # Automated E2E + shellcheck + reference integrity tests
├── evals/
│   ├── README.md                     # Behavioral compliance eval guide & scoring rubric
│   └── scenarios/                    # 5 pressure scenarios testing gates, waves, TDD & resume
└── .github/workflows/
    └── ci.yml                        # Cross-platform CI (Ubuntu + macOS) running shellcheck & tests
```

---

## Included Helper Scripts

| Script | Purpose |
| :--- | :--- |
| `scripts/ai-workspace <plan.md>` | Prepares `.ai-engineer/<slug>/` scratch directory and git-ignores it |
| `scripts/doc-header "<DIR>" "<BRANCH>" "[EXTRA]"` | Generates git metadata header block for all `docs/` files |
| `scripts/plan-check <plan.md>` | Validates DAG wave ordering, acyclic dependencies, and disjoint file ownership per wave |
| `scripts/task-brief <plan.md> <task_num>` | Generates a standalone task brief for implementer subagents |
| `scripts/task-worktree <cmd> <plan.md> ...` | Manages isolated per-task git worktrees (`create` with env/cache hints, `integrate`, `cleanup`, `abort`, `list`) |
| `scripts/review-package [--include-generated] <plan.md> <base> <head> [out]` | Packages filtered git diffs (excluding lockfiles/generated noise by default) and prints reviewed file & diff-line counts |

---

## Testing Helper Scripts & Behavioral Evals

Run the automated script & reference integrity suite locally (also enforced via GitHub Actions on Ubuntu and macOS):

```bash
bash tests/test-scripts.sh
```

After editing `SKILL.md`, `references/`, or `prompts/`, run the 5 read-only behavioral compliance scenarios in [`evals/README.md`](./evals/README.md) (`evals/scenarios/01..05`) with fresh subagents to verify no hard-gate, TDD, or parallel-wave regressions were introduced.

---

## License

MIT License. See individual files for attribution.
