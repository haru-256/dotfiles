#!/bin/sh
# writing-html-docs のテンプレート 4 枚が、共有部で drift していないか確かめる。
#
#   tests/writing-html-docs.sh
#
# 見るもの:
#   - <style> ブロックが 4 枚で同一か
#   - 末尾のインライン <script> ブロックが 4 枚で同一か
#   - 共通コメント（見出し規範・トークン規約）が全枚にあるか
#   - 廃止した印刷対応が残っていないか

set -eu

cd "$(dirname "$0")/.."
templates=.agents/skills/writing-html-docs/assets/templates

files="$templates/investigation.html $templates/design-proposal.html $templates/code-explanation.html $templates/tutorial.html"

status=0
base_style=
base_script=

for f in $files; do
  s=$(awk '/<style>/{f=1} f{print} /<\/style>/{f=0}' "$f" | cksum)
  c=$(awk '/^  <script>$/{fl=1} fl{print} /<\/script>$/{fl=0}' "$f" | cksum)

  if [ -z "$base_style" ]; then
    base_style=$s
    base_script=$c
    continue
  fi

  [ "$s" = "$base_style" ] || { echo "drift: <style> が他のテンプレートと違う: $f" >&2; status=1; }
  [ "$c" = "$base_script" ] || { echo "drift: <script> が他のテンプレートと違う: $f" >&2; status=1; }

  grep -q '結論の一文' "$f" || { echo "drift: 共通コメントの見出し規範が無い: $f" >&2; status=1; }
  grep -q '4 枚で共有' "$f" || { echo "drift: 共通コメントのトークン規約が無い: $f" >&2; status=1; }
done

for f in $files; do
  grep -q '印刷\|@media print' "$f" && { echo "印刷対応は廃止済み。残っている: $f" >&2; status=1; } || true
done

[ "$status" -eq 0 ] && echo "writing-html-docs: templates OK"
exit $status