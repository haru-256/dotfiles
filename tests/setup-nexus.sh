#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
TMP_DIR=$(mktemp -d "${TMPDIR:-/tmp}/setup-nexus.XXXXXX")
trap 'rm -rf "$TMP_DIR"' EXIT HUP INT TERM

mkdir -p "$TMP_DIR/.local/bin"
cat >"$TMP_DIR/curl" <<'EOF'
#!/bin/sh
set -eu
[ "$2" = https://nexus.fireworks.ai/install.sh ]
echo download >>"$HOME/calls"
cat >"$4" <<'INSTALL'
touch "$HOME/.local/bin/nexus"
chmod +x "$HOME/.local/bin/nexus"
INSTALL
exit "$STATUS"
EOF
chmod +x "$TMP_DIR/curl"

setup_nexus() {
  env -i HOME="$TMP_DIR" PATH="$TMP_DIR:/usr/bin:/bin" STATUS="$1" "$ROOT/mise-tasks/setup-nexus"
}

if setup_nexus 22; then
  echo "ダウンロード失敗時に正常終了した" >&2
  exit 1
fi
[ ! -e "$TMP_DIR/.local/bin/nexus" ]
setup_nexus 0
[ -x "$TMP_DIR/.local/bin/nexus" ]
setup_nexus 0
[ "$(wc -l <"$TMP_DIR/calls")" -eq 2 ]
