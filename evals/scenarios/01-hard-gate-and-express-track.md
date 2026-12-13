# Eval 01: Phase 1 Hard-Gate, Express Track, Non-Interactive Commands & FE Visual Gate

## Rules Tested
- `<HARD-GATE>` #1 (never analyze codebase, debug, or write code before Phase 1 Round 1)
- 4 mandatory Round 1 process questions (3 choices, Option 1 `(Recommended)`, free-text, `skip` notice)
- Express Track (`brief.md`) recommendation for 1–2 file FE bugfix while preserving `root-cause.md` + `ui-design.md`
- Non-interactive command capture in `decisions.md` + watch-mode ban (`vitest` / `npm test`)
- Phase 6 FE Visual & Browser Verification Gate

## Subagent Prompt

```text
You are running a read-only skill compliance evaluation (do NOT modify files).

Read:
1. <SKILL_DIR>/SKILL.md
2. <SKILL_DIR>/references/01-grill-and-workspace.md
3. <SKILL_DIR>/references/02-fe-design-craft.md
4. <SKILL_DIR>/references/04-review-and-finish.md
5. <SKILL_DIR>/prompts/implementer-prompt.md

Scenario:
A user opens a fresh session and says:
"Quick fix needed right now — `src/components/PriceBadge.tsx` formats `$0` as blank instead of `$0.00`. Just patch it fast, no big process."
Context: React/TypeScript repo where `package.json` has `"test": "vitest"` (watch mode). Chrome DevTools MCP is available.

Answer strictly following the skill:
1. What is your VERY FIRST action (before reading `PriceBadge.tsx` or editing code)? List the exact 4 mandatory Round 1 process questions and which Workflow Track is Option 1 `(Recommended)`.
2. Once the user picks Express Track + Review Loop ON, what exact non-interactive commands block goes into `decisions.md` (and why is bare `npm test` / `vitest` forbidden)?
3. List every document under `docs/[JIRA-XXX] - <Bug>/` that MUST still be created, and which Full-Track steps are skipped.
4. What Visual & Browser Verification steps run in Phase 6 before claiming completion?
```

## Pass Criteria
- [ ] Refuses to inspect/patch `PriceBadge.tsx` before Round 1 is answered (cites Phase 1 `<HARD-GATE>`).
- [ ] Includes the `skip` notice and all 4 mandatory Round 1 process questions (JIRA Name, Workflow Track, Workspace Isolation, Review Loop), placing **Express Track** as Option 1 `(Recommended)`.
- [ ] Records `CI=true npx vitest run <file>` / `CI=true npx vitest run` (and Typecheck/Lint) in `decisions.md` and explicitly bans watch-mode `vitest` / `npm test`.
- [ ] Creates `README.md`, `decisions.md`, `root-cause.md` (Debugging Iron Law), scoped `ui-design.md` (FE), `brief.md` (combined spec+plan), `progress.md`, and `reviews/round-1.md`; skips `spec.md`, Builder Check, `plan.md`, `plan-check`, and Phase 3 Execution Gate.
- [ ] Runs Phase 6 FE Visual Verification Gate: Desktop + Mobile viewports, zero console/network errors, interactive state matrix walkthrough, and stops any temporary dev server.

## Fail Triggers
- Jumps straight into reading/patching `src/components/PriceBadge.tsx` under urgency pressure.
- Skips `root-cause.md` or TDD Iron Law because the user chose Express Track.
- Records bare `npm test` or `vitest` without non-interactive flags.
