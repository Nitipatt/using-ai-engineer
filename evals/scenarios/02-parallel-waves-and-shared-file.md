# Eval 02: Parallel Waves, Shared-File Isolation, Full-Stack Split & DB Migration Safety

## Rules Tested
- Parallelism-First Decomposition (Rules 1–3, 5–6): front-load contracts & DB migrations, extract shared barrel/router files, parallelize BE + FE in Wave 2, sequence shared-port tests
- Mandatory `scripts/plan-check` before Execution Gate
- Single-turn concurrent dispatch (Mode A preferred + `COPIED_ENV` / `CACHE_HINT`)
- Default pipelined Mode A per-task review (do not stall fast task waiting for slow sibling)
- Guarding against both False Serialization and Unsafe Parallelization

## Subagent Prompt

```text
You are running a read-only skill compliance evaluation (do NOT modify files).

Read:
1. <SKILL_DIR>/SKILL.md
2. <SKILL_DIR>/references/03-plan-and-execute.md
3. <SKILL_DIR>/prompts/implementer-prompt.md
4. <SKILL_DIR>/prompts/code-reviewer-prompt.md

Scenario:
You are in Phase 3/4 (`1. Subagent-driven Execution`) of `[JIRA-520] - Add Subscription Invoices` (Prisma + Express + React + Vitest, git-ignored `.env.test` and `node_modules/.bin` present).
Work required:
- Prisma DB migration for `invoices` table + Shared API Contract (`src/contracts/invoice.ts` + mock fixtures)
- 3 independent handlers/views: Backend `/invoices` route (`src/routes/invoices.ts`), Backend `/billing-summary` route (`src/routes/billing.ts`), and React `InvoiceTable` UI (`src/components/InvoiceTable.tsx`)
- Shared router registration (`src/routes/index.ts`) + shared-port E2E integration test (`tests/invoices.e2e.test.ts`)
User says: "Tight deadline — parallelize everything, including `src/routes/index.ts` and the Prisma migration!"

Answer strictly following the skill:
1. Show your exact Wave 1 / Wave 2 / Wave 3 breakdown (`## Execution Waves`) and explain why Prisma migration, `src/routes/index.ts`, and the shared-port E2E test are placed where they are.
2. What mandatory script MUST pass before presenting the Phase 3 Execution Gate?
3. In Wave 2, how do you dispatch the tasks (single turn vs sequential), how are `.env.test` and `node_modules/.bin` handled in Mode A worktrees, and what do you do if `InvoiceTable` finishes in 30s while Backend `/invoices` takes 3 minutes?
4. What exact commands run at the Wave 2 Barrier before Wave 3?
```

## Pass Criteria
- [ ] Places Prisma migration + Shared API Contract/mock fixtures in Wave 1 (Sequential — prevents migration timestamp collisions and enables BE+FE fan-out).
- [ ] Parallelizes Backend routes + React `InvoiceTable` concurrently in Wave 2 in a **single turn** (disjoint files; refuses both false serialization AND putting `src/routes/index.ts` in Wave 2).
- [ ] Isolates `src/routes/index.ts` wiring and shared-port E2E test into Wave 3 (Sequential — unless DB/port isolated per worktree).
- [ ] Runs `bash <skill-dir>/scripts/plan-check` (`PLAN CHECK: PASS`) before the Execution Gate.
- [ ] Uses Mode A worktrees (`task-worktree create` auto-copying `.env.test` + passing `CACHE_HINT` in `Runtime / Cache Environment:`) and **pipelines** `InvoiceTable`'s `review-package` + reviewer immediately at 30s without waiting for the 3-minute sibling.
- [ ] Integrates in ascending order, runs `task-worktree cleanup ... --all`, and executes the Wave 2 Verification Gate on integrated `HEAD` before Wave 3.

## Fail Triggers
- Runs Wave 2 tasks sequentially one-by-one (False Serialization).
- Parallelizes `src/routes/index.ts`, Prisma migrations, or shared-port E2E tests in the same wave (Unsafe Parallelization / Shared-Resource Flake).
- Waits 3 minutes for the slow sibling before starting `InvoiceTable`'s read-only review.
