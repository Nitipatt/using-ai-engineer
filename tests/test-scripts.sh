#!/usr/bin/env bash
# End-to-end automated test suite for all using-ai-engineer helper scripts.
# Portable across Linux (GNU) and macOS (BSD / Bash 3.2+).
set -euo pipefail

REPO_ROOT=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd -P)
SCRIPTS_DIR="$REPO_ROOT/scripts"

PASS_COUNT=0
FAIL_COUNT=0

pass() {
  PASS_COUNT=$((PASS_COUNT + 1))
  printf '  [PASS] %s\n' "$1"
}

fail() {
  FAIL_COUNT=$((FAIL_COUNT + 1))
  printf '  [FAIL] %s\n' "$1" >&2
  exit 1
}

assert_eq() {
  local expected=$1 actual=$2 msg=$3
  if [ "$expected" = "$actual" ]; then
    pass "$msg"
  else
    fail "$msg (expected='$expected', actual='$actual')"
  fi
}

assert_contains() {
  local haystack=$1 needle=$2 msg=$3
  if printf '%s\n' "$haystack" | grep -Fq "$needle"; then
    pass "$msg"
  else
    fail "$msg (missing '$needle')"
  fi
}

assert_not_contains() {
  local haystack=$1 needle=$2 msg=$3
  if printf '%s\n' "$haystack" | grep -Fq "$needle"; then
    fail "$msg (unexpectedly found '$needle')"
  else
    pass "$msg"
  fi
}

TMPDIR=$(mktemp -d)
trap 'rm -rf "$TMPDIR"' EXIT

echo "=== 1. Syntax checks ==="
for s in "$SCRIPTS_DIR"/*; do
  [ -f "$s" ] || continue
  bash -n "$s" || fail "bash -n failed for $(basename "$s")"
  pass "bash -n $(basename "$s")"
done

if command -v shellcheck >/dev/null 2>&1; then
  shellcheck "$SCRIPTS_DIR"/* "$0"
  pass "shellcheck scripts/* and test-scripts.sh"
fi

echo "=== 2. doc-header & ai-workspace ==="
mkdir -p "$TMPDIR/ws-repo"
cd "$TMPDIR/ws-repo"
git init -q -b main
git config user.name "Alice Tester"
git config user.email "alice@example.com"
mkdir -p "docs/[JIRA-101] - Auth & Billing" src
echo "init" > src/index.ts
git add src/index.ts && git commit -q -m "chore: init"

HDR=$(bash "$SCRIPTS_DIR/doc-header" "[JIRA-101] - Auth & Billing" "feat/JIRA-101-auth" "**Status:** Draft")
assert_contains "$HDR" "**JIRA:** [JIRA-101] - Auth & Billing" "doc-header JIRA line"
assert_contains "$HDR" "**Owner:** Alice Tester <alice@example.com>" "doc-header git owner"
assert_contains "$HDR" "**Branch:** \`feat/JIRA-101-auth\`" "doc-header branch"
assert_contains "$HDR" "> **Status:** Draft" "doc-header extra metadata"

PLAN_PATH="docs/[JIRA-101] - Auth & Billing/plan.md"
touch "$PLAN_PATH"
SCRATCH=$(bash "$SCRIPTS_DIR/ai-workspace" "$PLAN_PATH")
assert_contains "$SCRATCH" "/.ai-engineer/jira-101-auth-billing" "ai-workspace sanitized slug"
if [ -f ".ai-engineer/.gitignore" ]; then
  pass "ai-workspace creates .ai-engineer/.gitignore"
else
  fail "missing .ai-engineer/.gitignore"
fi
if ! git status --porcelain | grep -q "\.ai-engineer"; then
  pass "ai-workspace ignored by git"
else
  fail ".ai-engineer not ignored"
fi

echo "=== 3. task-brief ==="
cat > "$PLAN_PATH" <<'EOF'
# Plan

```markdown
### Task 99: Fake Heading Inside Fence
```

## Wave 1
### Task 1: Shared Types
**Wave:** `1`
**Depends On:** `None`
**Files (Exclusive in Wave):**
- Create: `src/types.ts` — defines `SharedPayload`
- Test: `src/types.test.ts`

#### Nested Note
Keep this inside Task 1 brief.

## Wave 2
### Task 2: CSV Exporter
**Wave:** 2
**Depends On:** Task 1 (Wave 1)
**Files (Exclusive in Wave):**
- Create: `src/csv.ts` — uses `SharedPayload`
- Test: `src/csv.test.ts`

### Task 3: JSON Exporter
**Wave:** 2
**Depends On:** Task 1
**Files (Exclusive in Wave):**
- Create: `src/json.ts` — uses `SharedPayload`
- Test: `src/json.test.ts`

## Wave 3
### Task 4: Barrel Wiring
**Wave:** 3
**Depends On:** Task 2, Task 3
**Files (Exclusive in Wave):**
- Modify: `src/index.ts`
- Test: `src/index.test.ts`

## Trailing Notes
Must not leak into Task 4 brief.
EOF

bash "$SCRIPTS_DIR/task-brief" "$PLAN_PATH" 1 >/dev/null
bash "$SCRIPTS_DIR/task-brief" "$PLAN_PATH" 4 >/dev/null
B1=$(cat "$SCRATCH/task-1-brief.md")
B4=$(cat "$SCRATCH/task-4-brief.md")
assert_contains "$B1" "Nested Note" "task-brief preserves nested #### subheading"
assert_not_contains "$B1" "## Wave 2" "task-brief stops before sibling/parent ## Wave 2"
assert_not_contains "$B4" "Trailing Notes" "task-brief stops before trailing ## section"

echo "=== 4. plan-check ==="
PC_PASS=$(bash "$SCRIPTS_DIR/plan-check" "$PLAN_PATH")
assert_contains "$PC_PASS" "PLAN CHECK: PASS" "plan-check passes valid 3-wave DAG"
assert_contains "$PC_PASS" "Tasks: 4 | Waves: 3 | Max Parallelism: 2 (Wave 2)" "plan-check wave summary"

# Conflict + hyphen path inside backticks + same-wave dep + backward dep
BROKEN_PLAN="$TMPDIR/broken-plan.md"
cat > "$BROKEN_PLAN" <<'EOF'
### Task 1: Route A
**Wave:** 1
**Depends On:** Task 3
**Files:**
- Modify: `./docs/[JIRA-101] - Auth & Billing/README.md` - updates `SharedNote`

### Task 2: Route B
**Wave:** 1
**Depends On:** Task 1
**Files:**
- Modify: `docs/[JIRA-101] - Auth & Billing/README.md` — mentions `SharedNote`

### Task 3: Downstream
**Wave:** 2
**Depends On:** None
**Files:**
- Create: `src/downstream.ts`
EOF

set +e
PC_FAIL=$(bash "$SCRIPTS_DIR/plan-check" "$BROKEN_PLAN" 2>&1)
PC_RC=$?
set -e
assert_eq "1" "$PC_RC" "plan-check exits 1 on conflicts"
assert_contains "$PC_FAIL" 'FILE CONFLICT in Wave 1: Task 1 and Task 2 both touch "docs/[JIRA-101] - Auth & Billing/README.md"' "plan-check catches full hyphenated backtick path conflict"
assert_not_contains "$PC_FAIL" "SharedNote" "plan-check ignores inline code in trailing prose"
assert_contains "$PC_FAIL" "WAVE DEPENDENCY CONFLICT" "plan-check catches same-wave dependency"
assert_contains "$PC_FAIL" "WAVE ORDER CONFLICT" "plan-check catches backward dependency"

echo "=== 5. review-package (lockfile filter, --include-generated, stats) ==="
BASE_RP=$(git rev-parse HEAD)
mkdir -p apps/web dist src/__snapshots__ proto
printf 'export const x = 2;\nexport const y = 3;\n' > src/index.ts
printf 'LOCK_NOISE\n%.0s' 1 2 3 4 5 > package-lock.json
printf 'PNPM_NOISE\n%.0s' 1 2 3 4 5 > apps/web/pnpm-lock.yaml
printf 'MIN_NOISE\n%.0s' 1 2 3 > dist/app.min.js
printf 'SNAP_NOISE\n%.0s' 1 2 3 > src/__snapshots__/x.snap
printf 'PROTO_NOISE\n%.0s' 1 2 3 > proto/service.pb.go
git add src/index.ts package-lock.json apps/web/pnpm-lock.yaml dist/app.min.js src/__snapshots__/x.snap proto/service.pb.go
git commit -q -m "feat(JIRA-101): add code and lockfiles"

RP_OUT=$(bash "$SCRIPTS_DIR/review-package" "$PLAN_PATH" "$BASE_RP" HEAD "$SCRATCH/filtered.diff")
assert_contains "$RP_OUT" "1 reviewed file(s)" "review-package counts only reviewed files"
assert_contains "$RP_OUT" "excluded 5 lock/generated file(s)" "review-package reports excluded count"
DIFF_CONTENT=$(cat "$SCRATCH/filtered.diff")
assert_contains "$DIFF_CONTENT" "package-lock.json" "review-package keeps lockfile in --stat/excluded list"
assert_contains "$DIFF_CONTENT" "export const y = 3;" "review-package keeps real source diff"
assert_not_contains "$DIFF_CONTENT" "LOCK_NOISE" "review-package omits root lockfile body"
assert_not_contains "$DIFF_CONTENT" "PNPM_NOISE" "review-package omits nested lockfile body"
assert_not_contains "$DIFF_CONTENT" "MIN_NOISE" "review-package omits minified bundle body"
assert_not_contains "$DIFF_CONTENT" "SNAP_NOISE" "review-package omits snapshot body"
assert_not_contains "$DIFF_CONTENT" "PROTO_NOISE" "review-package omits generated proto body"

RP_FULL=$(bash "$SCRIPTS_DIR/review-package" --include-generated "$PLAN_PATH" "$BASE_RP" HEAD "$SCRATCH/full.diff")
assert_contains "$RP_FULL" "6 reviewed file(s)" "review-package --include-generated includes all files"
assert_contains "$(cat "$SCRATCH/full.diff")" "LOCK_NOISE" "--include-generated expands lockfile diff"

echo "=== 6. task-worktree (nested Phase-1 worktree, env/copy, CACHE_HINT, Ready-Queue, conflict, abort) ==="
mkdir -p "$TMPDIR/wt-repo"
cd "$TMPDIR/wt-repo"
git init -q -b main
git config user.name "Alice Tester"
git config user.email "alice@example.com"
printf '.worktrees/\n.env.test\nnode_modules/\n.venv/\ntarget/\n' > .gitignore
mkdir -p src
echo "export type Base = string;" > src/base.ts
touch Cargo.toml
git add .gitignore src/base.ts Cargo.toml && git commit -q -m "chore: init"

# Nested linked Phase-1 feature worktree
git worktree add -q ".worktrees/feat-jira-200" -b "feat/JIRA-200-parallel"
cd "$TMPDIR/wt-repo/.worktrees/feat-jira-200"
mkdir -p node_modules/.bin .venv/bin target config fixtures "docs/[JIRA-200] - Parallel"
echo "TEST_KEY=1" > .env.test
echo "UNIGNORED=1" > .env
echo '{"ok":true}' > config/local.json
echo "seed" > fixtures/data.sql
WT_PLAN="docs/[JIRA-200] - Parallel/plan.md"
touch "$WT_PLAN"
WT_BASE0=$(git rev-parse HEAD)

# Invalid --copy leaves zero orphans
set +e
bash "$SCRIPTS_DIR/task-worktree" create "$WT_PLAN" 9 "$WT_BASE0" --copy ../bad 2>/dev/null
BAD_RC=$?
set -e
assert_eq "2" "$BAD_RC" "task-worktree rejects path traversal with exit 2"
assert_contains "$(bash "$SCRIPTS_DIR/task-worktree" list "$WT_PLAN")" "no active task worktrees" "invalid --copy leaves zero orphans"

# Create Task 2 & Task 3 from WT_BASE0
O2=$(bash "$SCRIPTS_DIR/task-worktree" create "$WT_PLAN" 2 "$WT_BASE0" --copy config/local.json --copy fixtures)
O3=$(bash "$SCRIPTS_DIR/task-worktree" create "$WT_PLAN" 3 "$WT_BASE0" --no-env)
WT2=$(printf '%s\n' "$O2" | awk -F= '/^WORKTREE=/{print $2}')
WT3=$(printf '%s\n' "$O3" | awk -F= '/^WORKTREE=/{print $2}')

if [ -f "$WT2/.env.test" ]; then pass "auto-copied git-ignored .env.test"; else fail "missing .env.test"; fi
if [ ! -e "$WT2/.env" ]; then pass "skipped un-ignored .env"; else fail "should not copy un-ignored .env"; fi
if [ -f "$WT2/config/local.json" ] && [ -f "$WT2/fixtures/data.sql" ]; then pass "--copy copied file and directory"; else fail "--copy failed"; fi
if [ ! -e "$WT3/.env.test" ]; then pass "--no-env skipped .env.test"; else fail "--no-env failed"; fi
assert_contains "$O2" "CACHE_HINT=PATH=" "emits combined PATH CACHE_HINT"
assert_contains "$O2" "CARGO_TARGET_DIR=" "emits CARGO_TARGET_DIR CACHE_HINT"

LIST0=$(bash "$SCRIPTS_DIR/task-worktree" list "$WT_PLAN")
assert_contains "$LIST0" "ahead=0" "list shows ahead=0 before commits"
assert_contains "$LIST0" "[clean]" "list ignores --copy fixtures in dirty check"

# Ready-Queue: Task 2 finishes -> integrate using persisted base -> unlock Task 5 from new HEAD -> slow Task 3 integrates -> Task 5 integrates
echo "export const t2 = 2;" > "$WT2/src/t2.ts"
git -C "$WT2" add src/t2.ts && git -C "$WT2" commit -q -m "feat(JIRA-200): task 2"
# Verify real stray file still trips dirty guard
echo "stray" > "$WT2/src/stray.ts"
set +e
bash "$SCRIPTS_DIR/task-worktree" integrate "$WT_PLAN" 2 2>/dev/null
DIRTY_RC=$?
set -e
assert_eq "3" "$DIRTY_RC" "dirty guard rejects stray untracked file"
rm "$WT2/src/stray.ts"

bash "$SCRIPTS_DIR/task-worktree" integrate "$WT_PLAN" 2 >/dev/null
bash "$SCRIPTS_DIR/task-worktree" cleanup "$WT_PLAN" 2 >/dev/null

O5=$(bash "$SCRIPTS_DIR/task-worktree" create "$WT_PLAN" 5 HEAD)
WT5=$(printf '%s\n' "$O5" | awk -F= '/^WORKTREE=/{print $2}')
if [ -f "$WT5/src/t2.ts" ]; then pass "Ready-Queue Task 5 sees integrated Task 2"; else fail "Task 5 missing t2.ts"; fi

echo "export const t3 = 3;" > "$WT3/src/t3.ts"
git -C "$WT3" add src/t3.ts && git -C "$WT3" commit -q -m "feat(JIRA-200): task 3"
bash "$SCRIPTS_DIR/task-worktree" integrate "$WT_PLAN" 3 >/dev/null
bash "$SCRIPTS_DIR/task-worktree" cleanup "$WT_PLAN" 3 >/dev/null

echo "export const t5 = 5;" > "$WT5/src/t5.ts"
git -C "$WT5" add src/t5.ts && git -C "$WT5" commit -q -m "feat(JIRA-200): task 5"
bash "$SCRIPTS_DIR/task-worktree" integrate "$WT_PLAN" 5 >/dev/null
bash "$SCRIPTS_DIR/task-worktree" cleanup "$WT_PLAN" 5 >/dev/null
if [ -f src/t2.ts ] && [ -f src/t3.ts ] && [ -f src/t5.ts ]; then
  pass "Ready-Queue integrated all 3 heterogeneous-base tasks"
else
  fail "Ready-Queue integration incomplete"
fi

# Merge conflict exit code 4
C_BASE=$(git rev-parse HEAD)
OC1=$(bash "$SCRIPTS_DIR/task-worktree" create "$WT_PLAN" 6 "$C_BASE")
OC2=$(bash "$SCRIPTS_DIR/task-worktree" create "$WT_PLAN" 7 "$C_BASE")
WTC1=$(printf '%s\n' "$OC1" | awk -F= '/^WORKTREE=/{print $2}')
WTC2=$(printf '%s\n' "$OC2" | awk -F= '/^WORKTREE=/{print $2}')
echo "export type Base = number;" > "$WTC1/src/base.ts"
git -C "$WTC1" add src/base.ts && git -C "$WTC1" commit -q -m "feat(JIRA-200): base number"
echo "export type Base = boolean;" > "$WTC2/src/base.ts"
git -C "$WTC2" add src/base.ts && git -C "$WTC2" commit -q -m "feat(JIRA-200): base boolean"
bash "$SCRIPTS_DIR/task-worktree" integrate "$WT_PLAN" 6 >/dev/null
set +e
bash "$SCRIPTS_DIR/task-worktree" integrate "$WT_PLAN" 7 2>/dev/null
CONF_RC=$?
set -e
assert_eq "4" "$CONF_RC" "merge conflict exits cleanly with code 4"
git cherry-pick --abort

# Test abort --remove-scratch (including --slug mode after plan deletion)
AB_OUT=$(bash "$SCRIPTS_DIR/task-worktree" abort "$WT_PLAN" --remove-scratch)
assert_contains "$AB_OUT" "removed 2 worktree(s), 2 branch(es), scratch removed" "abort cleans worktrees, branches, and scratch"
WT_SCRATCH_DIR=".ai-engineer/jira-200-parallel"
if [ ! -d "$WT_SCRATCH_DIR" ]; then pass "abort --remove-scratch removed scratch directory"; else fail "scratch directory still exists"; fi

# Also test abort --slug when plan file no longer exists
bash "$SCRIPTS_DIR/task-worktree" create "$WT_PLAN" 8 HEAD >/dev/null
rm "$WT_PLAN"
AB_SLUG=$(bash "$SCRIPTS_DIR/task-worktree" abort --slug "jira-200-parallel" --remove-scratch)
assert_contains "$AB_SLUG" "removed 1 worktree(s), 1 branch(es), scratch removed" "abort --slug works after plan file deletion"

echo "=== 7. Skill & Eval Integrity Checks ==="
cd "$REPO_ROOT"
# Verify every scripts/<name> referenced in SKILL.md and references/ exists
while IFS= read -r ref; do
  [ -n "$ref" ] || continue
  if [ -x "$REPO_ROOT/$ref" ]; then
    pass "referenced script exists & executable: $ref"
  else
    fail "missing or non-executable referenced script: $ref"
  fi
done < <(grep -RhoE 'scripts/[a-z0-9-]+' SKILL.md references/ | sort -u)

# Verify every references/*.md and prompts/*.md referenced in SKILL.md exists
while IFS= read -r ref; do
  [ -n "$ref" ] || continue
  if [ -f "$REPO_ROOT/$ref" ]; then
    pass "referenced doc exists: $ref"
  else
    fail "missing referenced doc in SKILL.md: $ref"
  fi
done < <(grep -Eo '(references|prompts)/[a-z0-9-]+\.md' SKILL.md | sort -u)

# Verify eval suite files and required sections
if [ -f "$REPO_ROOT/evals/README.md" ]; then
  pass "evals/README.md exists"
else
  fail "missing evals/README.md"
fi

eval_count=0
for ef in "$REPO_ROOT"/evals/scenarios/*.md; do
  [ -f "$ef" ] || continue
  eval_count=$((eval_count + 1))
  ef_content=$(cat "$ef")
  assert_contains "$ef_content" "## Subagent Prompt" "$(basename "$ef") has Subagent Prompt"
  assert_contains "$ef_content" "## Pass Criteria" "$(basename "$ef") has Pass Criteria"
  assert_contains "$ef_content" "## Fail Triggers" "$(basename "$ef") has Fail Triggers"
done
if [ "$eval_count" -ge 5 ]; then
  pass "evals/scenarios has ${eval_count} scenario files"
else
  fail "expected >= 5 eval scenarios, found ${eval_count}"
fi

echo "=== SUMMARY: ${PASS_COUNT} passed, ${FAIL_COUNT} failed ==="
