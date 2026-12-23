#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
TMP_DIR=$(mktemp -d "${TMPDIR:-/tmp}/setup-plugins.XXXXXX")
trap 'rm -rf "$TMP_DIR"' EXIT HUP INT TERM

mkdir -p "$TMP_DIR/bin" "$TMP_DIR/repo/mise-tasks" "$TMP_DIR/repo/agents" "$TMP_DIR/state"
cp "$ROOT/mise-tasks/setup-plugins" "$TMP_DIR/repo/mise-tasks/setup-plugins"
ln -s "$(command -v jq)" "$TMP_DIR/bin/jq"

TAB=$(printf '\t')
cat >"$TMP_DIR/repo/agents/plugins.tsv" <<TSV
# harness${TAB}installer${TAB}plugin${TAB}marketplace${TAB}source
claude${TAB}cli${TAB}superpowers${TAB}claude-plugins-official${TAB}anthropics/claude-plugins-official
claude${TAB}cli${TAB}ponytail${TAB}ponytail${TAB}DietrichGebert/ponytail
claude${TAB}open-pstack${TAB}pstack${TAB}pstack-claude${TAB}michael-denyer/pstack-claude
codex${TAB}cli${TAB}superpowers${TAB}openai-curated${TAB}-
codex${TAB}cli${TAB}ponytail${TAB}ponytail${TAB}https://github.com/DietrichGebert/ponytail.git
codex${TAB}open-pstack${TAB}pstack${TAB}pstack-claude${TAB}https://github.com/michael-denyer/pstack-claude.git
agy${TAB}cli${TAB}ponytail${TAB}-${TAB}https://github.com/DietrichGebert/ponytail
agy${TAB}open-pstack${TAB}pstack${TAB}-${TAB}-
TSV

# list 系は状態ファイルを返し、それ以外の呼び出しは argv を記録する。
cat >"$TMP_DIR/bin/stub" <<'STUB'
#!/bin/sh
set -eu
name=${0##*/}
case "$name $*" in
  'claude plugin marketplace list --json') cat "$STATE/claude-mps.json" ;;
  'claude plugin list --json') cat "$STATE/claude-plugins.json" ;;
  'codex plugin marketplace list --json') cat "$STATE/codex-mps.json" ;;
  'codex plugin list -m '*' --json') cat "$STATE/codex-plugins.json" ;;
  'agy plugin list --json') cat "$STATE/agy-plugins.json" ;;
  *) printf '%s\n' "$name $*" >>"$STATE/calls" ;;
esac
STUB
chmod +x "$TMP_DIR/bin/stub"
for name in claude codex agy open-pstack; do
  ln -s stub "$TMP_DIR/bin/$name"
done

env -i HOME="$TMP_DIR/home" PATH="$TMP_DIR/bin:/usr/bin:/bin" STATE="$TMP_DIR/state" \
  SCRIPT="$TMP_DIR/repo/mise-tasks/setup-plugins" /bin/sh <<'TEST'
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
  printf '%s\n' '[
    {"name":"claude-plugins-official","repo":"anthropics/claude-plugins-official"},
    {"name":"ponytail","repo":"DietrichGebert/ponytail"},
    {"name":"pstack-claude","repo":"michael-denyer/pstack-claude"}
  ]' >"$STATE/claude-mps.json"
  printf '%s\n' '[
    {"id":"superpowers@claude-plugins-official","scope":"user","enabled":true},
    {"id":"ponytail@ponytail","scope":"user","enabled":true},
    {"id":"pstack@pstack-claude","scope":"user","enabled":true}
  ]' >"$STATE/claude-plugins.json"
  printf '%s\n' '{"marketplaces":[
    {"name":"openai-curated","marketplaceSource":{"source":"https://github.com/openai/plugins.git"}},
    {"name":"ponytail","marketplaceSource":{"source":"https://github.com/DietrichGebert/ponytail"}},
    {"name":"pstack-claude","marketplaceSource":{"source":"https://github.com/michael-denyer/pstack-claude.git"}}
  ]}' >"$STATE/codex-mps.json"
  printf '%s\n' '{"installed":[
    {"pluginId":"superpowers@openai-curated","installed":true,"enabled":true},
    {"pluginId":"ponytail@ponytail","installed":true,"enabled":true},
    {"pluginId":"pstack@pstack-claude","installed":true,"enabled":true}
  ]}' >"$STATE/codex-plugins.json"
  printf '%s\n' '[{"name":"ponytail","enabled":true},{"name":"pstack","enabled":true}]' >"$STATE/agy-plugins.json"
}

run_setup() {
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

new_case all_enabled
run_setup
expect_status 0
expect_file calls ''
expect_file stderr ''
expect_file stdout '[setup-plugins] skip claude superpowers@claude-plugins-official (already enabled)
[setup-plugins] skip claude ponytail@ponytail (already enabled)
[setup-plugins] skip claude pstack@pstack-claude (already enabled)
[setup-plugins] skip codex superpowers@openai-curated (already enabled)
[setup-plugins] skip codex ponytail@ponytail (already enabled)
[setup-plugins] skip codex pstack@pstack-claude (already enabled)
[setup-plugins] skip agy ponytail (already enabled)
[setup-plugins] skip agy pstack (already enabled)'

new_case all_missing
printf '[]\n' >"$STATE/claude-mps.json"
printf '[]\n' >"$STATE/claude-plugins.json"
printf '{"marketplaces":[]}\n' >"$STATE/codex-mps.json"
printf '{"installed":[]}\n' >"$STATE/codex-plugins.json"
printf '[]\n' >"$STATE/agy-plugins.json"
run_setup
expect_status 0
expect_file stderr ''
expect_file calls 'claude plugin install superpowers@claude-plugins-official -s user
claude plugin install ponytail --marketplace DietrichGebert/ponytail -s user
codex plugin add superpowers@openai-curated
codex plugin marketplace add https://github.com/DietrichGebert/ponytail.git
codex plugin add ponytail@ponytail
agy plugin install https://github.com/DietrichGebert/ponytail
open-pstack --only claude,codex,agy --yes'

new_case disabled
printf '%s\n' '[
  {"id":"superpowers@claude-plugins-official","scope":"user","enabled":false},
  {"id":"ponytail@ponytail","scope":"user","enabled":true},
  {"id":"pstack@pstack-claude","scope":"user","enabled":true}
]' >"$STATE/claude-plugins.json"
printf '%s\n' '[{"name":"ponytail","enabled":false},{"name":"pstack","enabled":true}]' >"$STATE/agy-plugins.json"
run_setup
expect_status 0
expect_file stderr ''
expect_file calls 'claude plugin enable superpowers@claude-plugins-official -s user
agy plugin enable ponytail'

new_case claude_marketplace_mismatch
printf '%s\n' '[
  {"name":"claude-plugins-official","repo":"anthropics/claude-plugins-official"},
  {"name":"ponytail","repo":"someone/ponytail-fork"},
  {"name":"pstack-claude","repo":"michael-denyer/pstack-claude"}
]' >"$STATE/claude-mps.json"
printf '%s\n' '[
  {"id":"superpowers@claude-plugins-official","scope":"user","enabled":true},
  {"id":"pstack@pstack-claude","scope":"user","enabled":true}
]' >"$STATE/claude-plugins.json"
run_setup
expect_status 1
expect_file calls ''
expect_file stderr "[setup-plugins] ERROR: claude marketplace 'ponytail' points to 'someone/ponytail-fork' instead of 'DietrichGebert/ponytail'

[setup-plugins] Some plugin steps failed:
  - claude marketplace 'ponytail' points to 'someone/ponytail-fork' instead of 'DietrichGebert/ponytail'
Log in to each agent CLI and re-run: mise run setup-plugins"

if [ "$failures" -ne 0 ]; then
  printf 'FAIL: %s assertions in %s cases\n' "$failures" "$cases" >&2
  exit 1
fi
printf 'PASS: setup-plugins (%s cases)\n' "$cases"
TEST
