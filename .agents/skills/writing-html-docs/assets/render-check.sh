#!/usr/bin/env bash
# 書いた HTML ドキュメントを、実際にブラウザで描画して確かめる。
#
#   render-check.sh doc.html [outdir]
#
# light と dark の両方を文書の全高で描画し、機械で判る分だけを判定する。
#   - mermaid が図になっているか（ソース露出のフォールバックに落ちていないか）
#   - コードブロックにハイライトが当たっているか
#   - 狭い幅で横にはみ出していないか（scrollWidth > clientWidth）
#
# 機械が見ないもの（PNG を開いて目で確かめる）:
#   - 配色のコントラスト。地と文字が分離しているか
#   - SVG の内側。mermaid のラベルが箱からはみ出していないか
#   - 表のセルが語の途中で折り返していないか
#   - 配色を切り替えた瞬間の描き直し。別プロセスで開くので、この経路は踏まない
#
# 図とハイライトは CDN から来るので、ネットワークのある状態で走らせる。
#
# Chrome は環境変数 CHROME で実行ファイルを明示指定できる。
# probe は PID 付きの別ファイルになるので、同じディレクトリでの並行実行も可。

set -euo pipefail

file=${1:?usage: render-check.sh <file.html> [outdir]}
out=${2:-$(mktemp -d)}
[[ -f $file ]] || { echo "no such file: $file" >&2; exit 1; }

chrome=${CHROME:-}
if [[ -z $chrome ]]; then
  for c in "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
           "/Applications/Chromium.app/Contents/MacOS/Chromium" \
           "$(command -v google-chrome || true)" \
           "$(command -v google-chrome-stable || true)" \
           "$(command -v chromium || true)" \
           "$(command -v chromium-browser || true)"; do
    [[ -n $c && -x $c ]] && { chrome=$c; break; }
  done
fi
[[ -n $chrome ]] || { echo "Chrome / Chromium が見つからない。環境変数 CHROME で実行ファイルを指定するか、open doc.html で目視確認する。" >&2; exit 127; }

dir=$(cd "$(dirname "$file")" && pwd)
base=$(basename "$file")

# macOS の Chrome はウィンドウをこれ未満に縮めない。それより小さい値を渡すと、
# レイアウトは 500px のままスクリーンショットだけが切り取られ、
# はみ出していないものがはみ出して見える。
NARROW=500
WIDE=1100
# Chrome のスクリーンショットはこの辺りで頭打ちになる。超える分は写らない。
MAXH=16000

# 実レイアウト幅と文書の高さは中から測るしかないので、title に載せる複製を隣に作る。
# 隣に置くのは、相対パスの画像やリンクを壊さないため。
# PID を付けて、同じディレクトリでの並行実行や kill -9 後の残存に備える。
probe=$dir/.render-check-probe.$$.html
trap 'rm -f "$probe"' EXIT
cp "$file" "$probe"
bodies=$({ grep -o '</body>' "$file" || true; } | wc -l | tr -d ' ')
if [[ $bodies != 1 ]]; then
  echo "</body> がちょうど 1 件ない（$bodies 件）。HTML が壊れているか、埋め込みに使えない。" >&2
  exit 1
fi
perl -0pi -e 's{</body>}{<script>setTimeout(function(){var d=document.documentElement;document.title="RC:"+d.clientWidth+":"+d.scrollWidth+":"+d.scrollHeight},4000)</script></body>}' "$probe"

mkdir -p "$out"
status=0

# 指定幅で probe を描画し、RC:clientWidth:scrollWidth:scrollHeight を返す。
measure() { # $1=chrome flags array name is not portable; pass flags via $@ after width
  local width=$1; shift
  "$chrome" "$@" --window-size=$width,1200 --dump-dom "file://$probe" 2>/dev/null \
    | { grep -o 'RC:[0-9]*:[0-9]*:[0-9]*' || true; } | head -1
}

for scheme in light dark; do
  # preferredColorScheme: 0=dark, 1=light
  pcs=$([[ $scheme == dark ]] && echo 0 || echo 1)
  common=(--headless=new --disable-gpu --hide-scrollbars --virtual-time-budget=12000
          --blink-settings=preferredColorScheme=$pcs)

  # 狭い幅で測る。横はみ出しはここでしか出ない。
  rc_narrow=$(measure $NARROW "${common[@]}")
  rc_wide=$(measure $WIDE "${common[@]}")

  height() { local rc=$1 fallback=$2; if [[ -n $rc ]]; then local h=${rc##*:}; (( h > MAXH )) && h=$MAXH; (( h < 400 )) && h=$fallback; echo "$h"; else echo "$fallback"; fi; }
  hn=$(height "$rc_narrow" 2400)
  hw=$(height "$rc_wide" 2000)

  # 両幅とも測れないなら、Chrome 自体の起動に失敗している。静かに通させない。
  if [[ -z $rc_narrow && -z $rc_wide ]]; then
    echo "       Chrome での計測に失敗した。起動オプションと CHROME を確かめる。" >&2
    status=1
  fi

  # 数える対象の DOM は狭い幅のもので足りる。
  raw=$out/raw-$scheme.html
  "$chrome" "${common[@]}" --window-size=$NARROW,$hn --dump-dom "file://$probe" > "$raw" 2>/dev/null

  # style と script の中身は数えない。属性名がソース中にも出てくるため。
  dom=$out/dom-$scheme.html
  perl -0pe 's{<style[^>]*>.*?</style>}{}gs; s{<script[^>]*>.*?</script>}{}gs' "$raw" > "$dom"

  "$chrome" "${common[@]}" --window-size=$NARROW,$hn \
    --screenshot="$out/$scheme-narrow.png" "file://$dir/$base" >/dev/null 2>&1
  "$chrome" "${common[@]}" --window-size=$WIDE,$hw \
    --screenshot="$out/$scheme.png" "file://$dir/$base" >/dev/null 2>&1

  # 0 件は失敗ではない。grep の終了コードを pipefail に拾わせない。
  count() { { grep -o "$1" "$dom" 2>/dev/null || true; } | wc -l | tr -d ' '; }
  diagrams=$(count 'class="mermaid"')
  svgs=$(count '<svg')
  fallback=$(count 'data-fallback')
  pcount() { { perl -ne "print \"1\n\" while /$1/g" "$dom" 2>/dev/null || true; } | wc -l | tr -d ' '; }
  blocks=$(pcount '<pre[^>]*>\s*<code')
  # hljs が当たった code 要素だけを数える。hljs-keyword のようなトークン span は数えない。
  lit=$(pcount '<code[^>]*class="[^"]*\bhljs\b[^"]*"')
  # plaintext は意図的にハイライトしない。分母から外して数える。
  plain=$(pcount '<code[^>]*class="[^"]*\blanguage-plaintext\b[^"]*"')
  target=$(( blocks - plain ))

  printf '%-5s  図 %s/SVG %s/露出 %s  ハイライト %s/%s' \
    "$scheme" "$diagrams" "$svgs" "$fallback" "$lit" "$target"
  (( plain > 0 )) && printf '（plaintext %s は対象外）' "$plain"
  printf '  幅 %s  高さ %s\n' \
    "${rc_narrow:+$(echo "$rc_narrow" | cut -d: -f2)→$(echo "$rc_narrow" | cut -d: -f3)}" "$hn"

  if (( target > 0 && lit < target )); then
    echo "       ハイライト対象 $target ブロックのうち $lit しか当たっていない。CDN を確かめる。" >&2
    status=1
  fi

  if [[ -n $rc_narrow ]]; then
    client=$(echo "$rc_narrow" | cut -d: -f2)
    scroll=$(echo "$rc_narrow" | cut -d: -f3)
    if [[ $scroll -gt $client ]]; then
      echo "       幅 $client で内容が $scroll まではみ出している。図・表・pre を疑う。" >&2
      status=1
    fi
  fi
  if [[ $fallback -gt 0 ]]; then
    echo "       図がソース露出に落ちている。mermaid の記法か CDN を確かめる。" >&2
    status=1
  elif [[ $diagrams -gt 0 && $svgs -lt $diagrams ]]; then
    echo "       図の数だけ SVG が出ていない。" >&2
    status=1
  fi
  if (( hn >= MAXH )) || (( hw >= MAXH )); then
    echo "       文書が $MAXH px を超えている。スクリーンショットは途中までしか写っていない。" >&2
  fi
done

cat <<MSG
スクリーンショット: $out
$out/{light,dark}.png と {light,dark}-narrow.png を開いて、次を目で確かめる。
  1. 地と文字が分離しているか（本文・表の罫・囲み・図のラベル・コード）
  2. mermaid のラベルが箱からはみ出していないか
  3. 表のセルが語の途中で折り返していないか
MSG
exit $status
