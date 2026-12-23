#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
TMP_DIR=$(mktemp -d "${TMPDIR:-/tmp}/setup-skills.XXXXXX")
trap 'rm -rf "$TMP_DIR"' EXIT HUP INT TERM

mkdir -p "$TMP_DIR/bin" "$TMP_DIR/repo/mise-tasks" "$TMP_DIR/repo/agents"
cp "$ROOT/mise-tasks/setup-skills" "$TMP_DIR/repo/mise-tasks/setup-skills"
ln -s "$(command -v jq)" "$TMP_DIR/bin/jq"

TAB=$(printf '\t')
cat >"$TMP_DIR/repo/agents/skills.tsv" <<TSV
# repo${TAB}skill
owner/one${TAB}a
owner/one${TAB}b
owner/two${TAB}c
TSV

cat >"$TMP_DIR/bin/npx" <<'NPX'
#!/bin/sh
set -eu
printf '%s\n' "npx $*" >>"$CALLS"
if [ -n "${FAIL_REPO:-}" ]; then
  case "$*" in
    *"add $FAIL_REPO "*) exit 1 ;;
  esac
fi
NPX
chmod +x "$TMP_DIR/bin/npx"

env -i PATH="$TMP_DIR/bin:/usr/bin:/bin" TMP_DIR="$TMP_DIR" CALLS="$TMP_DIR/calls" \
  FAIL_REPO="${FAIL_REPO:-}" SCRIPT="$TMP_DIR/repo/mise-tasks/setup-skills" /bin/sh <<'TEST'
set -eu

failures=0
cases=0

fail() {
  printf 'FAIL: %s: %s\n' "$case_name" "$1" >&2
  failures=$((failures + 1))
}

# a, b は owner/one、c は owner/two から 3 エージェントの skills ディレクトリへ導入済みの HOME を作る。
new_case() {
  case_name=$1
  cases=$((cases + 1))
  HOME="$TMP_DIR/home-$cases"
  export HOME
  FAIL_REPO=
  : >"$CALLS"
  for dir in .agents/skills .claude/skills .gemini/config/skills; do
    for skill in a b c; do
      mkdir -p "$HOME/$dir/$skill"
      printf 'name: %s\n' "$skill" >"$HOME/$dir/$skill/SKILL.md"
    done
  done
  printf '%s\n' '{"skills":{"a":{"source":"owner/one"},"b":{"source":"owner/one"},"c":{"source":"owner/two"}}}' \
    >"$HOME/.agents/.skill-lock.json"
}

expect_run() {
  if output=$("$SCRIPT" 2>&1); then
    status=0
  else
    status=$?
  fi
  [ "$status" = 0 ] || fail "expected exit 0, got $status: $output"
  [ "$output" = "$1" ] || fail "output mismatch
--- expected
$1
--- actual
$output"
  calls=$(cat "$CALLS")
  [ "$calls" = "$2" ] || fail "npx calls mismatch
--- expected
$2
--- actual
$calls"
}

expect_run_fail() {
  if output=$("$SCRIPT" 2>&1); then
    status=0
  else
    status=$?
  fi
  [ "$status" -ne 0 ] || fail "expected nonzero exit, got 0"
  [ "$output" = "$1" ] || fail "output mismatch
--- expected
$1
--- actual
$output"
  calls=$(cat "$CALLS")
  [ "$calls" = "$2" ] || fail "npx calls mismatch
--- expected
$2
--- actual
$calls"
}

new_case all_installed
expect_run '[setup-skills] skip owner/one (all skills installed)
[setup-skills] skip owner/two (all skills installed)' ''

new_case missing_in_antigravity
rm "$HOME/.gemini/config/skills/b/SKILL.md"
expect_run '[setup-skills] install owner/one
[setup-skills] skip owner/two (all skills installed)' \
  'npx -y skills add owner/one --skill a --skill b -g -a claude-code -a codex -a opencode -a antigravity -y'

new_case lock_source_mismatch
printf '%s\n' '{"skills":{"a":{"source":"owner/one"},"b":{"source":"owner/one"},"c":{"source":"someone/two"}}}' \
  >"$HOME/.agents/.skill-lock.json"
expect_run '[setup-skills] skip owner/one (all skills installed)
[setup-skills] install owner/two' \
  'npx -y skills add owner/two --skill c -g -a claude-code -a codex -a opencode -a antigravity -y'

new_case partial_failure
rm "$HOME/.gemini/config/skills/b/SKILL.md"
rm "$HOME/.gemini/config/skills/c/SKILL.md"
export FAIL_REPO=owner/one
expect_run_fail '[setup-skills] install owner/one
[setup-skills] ERROR: npx skills add owner/one
[setup-skills] install owner/two

[setup-skills] Some skill steps failed:
  - npx skills add owner/one
Fix the errors and re-run: mise run setup-skills' \
  'npx -y skills add owner/one --skill a --skill b -g -a claude-code -a codex -a opencode -a antigravity -y
npx -y skills add owner/two --skill c -g -a claude-code -a codex -a opencode -a antigravity -y'

if [ "$failures" -ne 0 ]; then
  printf 'FAIL: %s assertions in %s cases\n' "$failures" "$cases" >&2
  exit 1
fi
printf 'PASS: setup-skills (%s cases)\n' "$cases"
TEST
