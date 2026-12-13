#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
TMP_DIR=$(mktemp -d "${TMPDIR:-/tmp}/git-merged-branch-cleanup.XXXXXX")
trap 'rm -rf "$TMP_DIR"' EXIT HUP INT TERM

mkdir -p "$TMP_DIR/bin" "$TMP_DIR/home"
ln -s "$(command -v git)" "$TMP_DIR/bin/git"
ln -s "$(command -v jq)" "$TMP_DIR/bin/jq"

# Git の環境変数やユーザー設定を一時リポジトリへ引き継がない。
env -i HOME="$TMP_DIR/home" PATH="$TMP_DIR/bin:/usr/bin:/bin" \
  GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null \
  TMP_DIR="$TMP_DIR" SCRIPT="$ROOT/scripts/git-merged-branch-cleanup" /bin/sh <<'TEST'
set -eu

failures=0
cases=0
export GH_RESPONSE="$TMP_DIR/response" GH_CALLS="$TMP_DIR/gh-calls"
export GH_MODE=response GH_UPDATED_OID=

cat >"$TMP_DIR/bin/gh" <<'GH'
#!/bin/sh
set -eu
while [ "$#" -gt 0 ]; do
  if [ "$1" = --head ]; then
    printf '%s\n' "$2" >>"$GH_CALLS"
    break
  fi
  shift
done
case "$GH_MODE" in
  failure) exit 1 ;;
  advance) git update-ref refs/heads/feature "$GH_UPDATED_OID" ;;
esac
cat "$GH_RESPONSE"
[ "$GH_MODE" != failure_after_json ]
GH
chmod +x "$TMP_DIR/bin/gh"

fail() {
  printf 'FAIL: %s: %s\n' "$case_name" "$1" >&2
  failures=$((failures + 1))
}

new_repo() {
  case_name=$1
  cases=$((cases + 1))
  mkdir "$TMP_DIR/repo-$cases"
  cd "$TMP_DIR/repo-$cases"
  git init -q
  git symbolic-ref HEAD refs/heads/main
  git config user.name Test
  git config user.email test@example.invalid
  printf 'base\n' >file
  git add file
  git commit -qm base
  base_oid=$(git rev-parse HEAD)
  git checkout -qb feature
  printf 'feature\n' >>file
  git commit -qam feature
  feature_oid=$(git rev-parse HEAD)
  git checkout -q main
  GH_MODE=response
  GH_UPDATED_OID=
  : >"$GH_CALLS"
  printf '[{"headRefOid":"%s"}]\n' "$feature_oid" >"$GH_RESPONSE"
}

run_cleanup() {
  if output=$(/bin/bash "$SCRIPT" 2>&1); then
    status=0
  else
    status=$?
  fi
  case "$1:$status" in
    success:0) ;;
    error:0) fail "expected nonzero exit, got 0" ;;
    error:*) ;;
    *) fail "expected exit 0, got $status: $output" ;;
  esac
}

assert_kept() {
  git show-ref --verify --quiet "refs/heads/$1" || fail "deleted branch $1"
}

assert_deleted() {
  if git show-ref --verify --quiet "refs/heads/$1"; then
    fail "kept branch $1"
  fi
}

for mode in failure failure_after_json; do
  new_repo "$mode"
  git branch z-later "$feature_oid"
  GH_MODE=$mode
  run_cleanup error
  assert_kept feature
  assert_kept z-later
  if [ "$(cat "$GH_CALLS")" != feature ]; then
    fail "continued after gh failure"
  fi
done

new_repo stale_pr
printf '[{"headRefOid":"%s"}]\n' "$base_oid" >"$GH_RESPONSE"
run_cleanup success
assert_kept feature

new_repo no_pr
printf '[]\n' >"$GH_RESPONSE"
run_cleanup success
assert_kept feature

for response in '' '{broken' '{}' '[{}]' '[{"headRefOid":null}]' \
  '[{"headRefOid":""}]' '[{"headRefOid":123}]' '[] []'; do
  new_repo "invalid_response_$response"
  printf '%s\n' "$response" >"$GH_RESPONSE"
  run_cleanup error
  assert_kept feature
done

for suffix in '\n' '\u0000'; do
  new_repo "invalid_oid_$suffix"
  printf '[{"headRefOid":"%s%s"}]\n' "$feature_oid" "$suffix" >"$GH_RESPONSE"
  run_cleanup error
  assert_kept feature
done

new_repo squash_merge
git merge --squash feature >/dev/null
git commit -qm squash
if git merge-base --is-ancestor "$feature_oid" HEAD; then
  fail "fixture is not a squash merge"
fi
git config branch.feature.remote origin
run_cleanup success
assert_deleted feature
if git config --get-regexp '^branch\.feature\.' >/dev/null; then
  fail "left deleted branch configuration"
fi

for tag_state in no_tag same_name_tag; do
  new_repo "current_branch_$tag_state"
  git checkout -q feature
  if [ "$tag_state" = same_name_tag ]; then
    git tag feature "$base_oid"
  fi
  run_cleanup success
  assert_kept feature
  [ ! -s "$GH_CALLS" ] || fail "queried the current or protected branch"
done

new_repo protected_branches
for branch in master develop staging; do
  git branch "$branch" "$feature_oid"
done
run_cleanup success
for branch in main master develop staging; do
  assert_kept "$branch"
done
assert_deleted feature

for worktree_state in clean dirty no_pr; do
  new_repo "worktree_$worktree_state"
  git worktree add -q "$TMP_DIR/worktree-$cases" feature
  case "$worktree_state" in
    dirty) printf 'untracked\n' >"$TMP_DIR/worktree-$cases/untracked" ;;
    no_pr) printf '[]\n' >"$GH_RESPONSE" ;;
  esac
  if [ "$worktree_state" = no_pr ]; then
    run_cleanup success
  else
    run_cleanup error
  fi
  assert_kept feature
done

new_repo branch_advanced_during_lookup
GH_MODE=advance
GH_UPDATED_OID=$(printf 'advanced\n' | git commit-tree "$feature_oid^{tree}" -p "$feature_oid")
run_cleanup success
assert_kept feature
[ "$(git rev-parse refs/heads/feature)" = "$GH_UPDATED_OID" ] || fail "lost new branch tip"

new_repo same_name_tag
git tag feature "$base_oid"
run_cleanup success
assert_deleted feature
git show-ref --verify --quiet refs/tags/feature || fail "deleted tag"

if [ "$failures" -ne 0 ]; then
  printf 'FAIL: %s assertions in %s cases\n' "$failures" "$cases" >&2
  exit 1
fi
printf 'PASS: git merged branch cleanup (%s cases)\n' "$cases"
TEST
