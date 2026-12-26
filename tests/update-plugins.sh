#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
TMP_DIR=$(mktemp -d "${TMPDIR:-/tmp}/update-plugins.XXXXXX")
trap 'rm -rf "$TMP_DIR"' EXIT HUP INT TERM

mkdir -p "$TMP_DIR/bin" "$TMP_DIR/repo/mise-tasks" "$TMP_DIR/repo/agents" "$TMP_DIR/state"
cp "$ROOT/mise-tasks/update-plugins" "$TMP_DIR/repo/mise-tasks/update-plugins"
chmod +x "$TMP_DIR/repo/mise-tasks/update-plugins"

TAB=$(printf '\t')
cat >"$TMP_DIR/repo/agents/plugins.tsv" <<TSV
# harness${TAB}installer${TAB}plugin${TAB}marketplace${TAB}source
claude${TAB}cli${TAB}superpowers${TAB}claude-plugins-official${TAB}anthropics/claude-plugins-official
claude${TAB}open-pstack${TAB}pstack${TAB}pstack-claude${TAB}michael-denyer/pstack-claude
codex${TAB}cli${TAB}ponytail${TAB}ponytail${TAB}https://github.com/DietrichGebert/ponytail.git
codex${TAB}open-pstack${TAB}pstack${TAB}pstack-claude${TAB}https://github.com/michael-denyer/pstack-claude.git
agy${TAB}cli${TAB}ponytail${TAB}-${TAB}https://github.com/DietrichGebert/ponytail
agy${TAB}open-pstack${TAB}pstack${TAB}-${TAB}-
TSV

cat >"$TMP_DIR/bin/stub" <<'STUB'
#!/bin/sh
set -eu
name=${0##*/}
printf '%s %s\n' "$name" "$*" >>"$STATE/calls"
if [ "${FAIL_CODEX:-0}" = 1 ] && [ "$name $*" = 'codex plugin add ponytail@ponytail' ]; then
  exit 1
fi
STUB
chmod +x "$TMP_DIR/bin/stub"
for name in claude codex agy open-pstack opencode; do
  ln -s stub "$TMP_DIR/bin/$name"
done

env -i HOME="$TMP_DIR/home" PATH="$TMP_DIR/bin:/usr/bin:/bin" STATE="$TMP_DIR/state" \
  SCRIPT="$TMP_DIR/repo/mise-tasks/update-plugins" /bin/sh <<'TEST'
set -eu

failures=0
cases=0

fail() {
  printf 'FAIL: %s: %s\n' "$case_name" "$1" >&2
  failures=$((failures + 1))
}

new_case() {
  case_name=$1
  cases=$((cases + 1))
  : >"$STATE/calls"
  : >"$STATE/stdout"
  : >"$STATE/stderr"
}

run_update() {
  if "$SCRIPT" >"$STATE/stdout" 2>"$STATE/stderr"; then
    status=0
  else
    status=$?
  fi
}

expect_status() {
  [ "$status" = "$1" ] || fail "expected exit $1, got $status: $(cat "$STATE/stderr")"
}

expect_file() {
  actual=$(cat "$STATE/$1")
  [ "$actual" = "$2" ] || fail "$1 mismatch
--- expected
$2
--- actual
$actual"
}

new_case success
run_update
expect_status 0
expect_file calls 'claude plugin marketplace update
codex plugin marketplace upgrade
claude plugin update superpowers@claude-plugins-official -s user -y
codex plugin add ponytail@ponytail
agy plugin install https://github.com/DietrichGebert/ponytail
open-pstack --only claude,codex,agy --yes
opencode plugin update'
expect_file stderr ''
expect_file stdout '[update-plugins] update claude marketplaces
[update-plugins] update codex marketplaces
[update-plugins] update claude superpowers@claude-plugins-official
[update-plugins] update codex ponytail@ponytail
[update-plugins] update agy ponytail
[update-plugins] update pstack (claude,codex,agy)
[update-plugins] update opencode plugins'

new_case continue_after_failure
FAIL_CODEX=1 run_update
expect_status 1
expect_file calls 'claude plugin marketplace update
codex plugin marketplace upgrade
claude plugin update superpowers@claude-plugins-official -s user -y
codex plugin add ponytail@ponytail
agy plugin install https://github.com/DietrichGebert/ponytail
open-pstack --only claude,codex,agy --yes
opencode plugin update'
expect_file stderr "[update-plugins] ERROR: codex plugin add ponytail@ponytail

[update-plugins] Some plugin updates failed:
  - codex plugin add ponytail@ponytail
Fix the errors and re-run: mise run update-plugins"

if [ "$failures" -ne 0 ]; then
  printf 'FAIL: %s assertions in %s cases\n' "$failures" "$cases" >&2
  exit 1
fi
printf 'PASS: update-plugins (%s cases)\n' "$cases"
TEST
