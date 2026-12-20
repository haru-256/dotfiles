#!/bin/sh
set -eu

if [ -n "${HOME:-}" ]; then
  PATH="$HOME/.local/share/mise/shims:/opt/homebrew/bin:${PATH:-/usr/bin:/bin}"
else
  PATH="/opt/homebrew/bin:${PATH:-/usr/bin:/bin}"
fi
export PATH

# Render the Antigravity CLI status line from its JSON input.
blue='\033[38;2;137;180;250m'
green='\033[38;2;166;227;161m'
lavender='\033[38;2;180;190;254m'
mauve='\033[38;2;203;166;247m'
peach='\033[38;2;250;179;135m'
red='\033[38;2;243;139;168m'
subtext='\033[38;2;166;173;200m'
yellow='\033[38;2;249;226;175m'
reset='\033[0m'

print_error() {
  printf '%b● error%b\n' "$red" "$reset"
}

data=$(jq -r '
  def value($path): try getpath($path) catch null;
  def text_or_empty:
    if type == "string" then gsub("[\u0000-\u001f\u007f-\u009f]"; "") else "" end;
  def array_count: if type == "array" then length else 0 end;

  (value(["agent_state"]) | text_or_empty) as $raw_state |
  (if $raw_state == "idle" then "idle"
   elif $raw_state == "thinking" or $raw_state == "working" or
        $raw_state == "tool_use" or $raw_state == "initializing" then "working"
   else "error"
   end) as $state |
  (value(["terminal_width"]) | if type == "number" then floor else 0 end) as $width |
  (value(["vcs", "branch"]) | text_or_empty) as $branch |
  (value(["vcs", "dirty"]) | if . == true then "dirty" else "clean" end) as $dirty |
  (value(["model", "display_name"]) | text_or_empty) as $display_name |
  (value(["model", "id"]) | text_or_empty) as $model_id |
  (if $display_name != "" then $display_name
   elif $model_id != "" then $model_id
   else "unknown"
   end) as $model |
  (value(["context_window", "used_percentage"])) as $usage |
  (if $usage | type == "number" then
      ($usage | round | if . < 0 then 0 elif . > 100 then 100 else . end | tostring)
   else "?"
   end) as $context |
  (value(["subagents"]) | array_count | tostring) as $agents |
  (value(["background_tasks"]) | array_count | tostring) as $tasks |
  [$state, $width, $branch, $dirty, $model, $context, $agents, $tasks] | @sh
' 2>/dev/null) || {
  print_error
  exit 0
}

[ -n "$data" ] || {
  print_error
  exit 0
}

eval "set -- $data"
[ "$#" -ge 8 ] || {
  print_error
  exit 0
}
state=$1
width=$2
branch=$3
dirty=$4
model=$5
context=$6
agents=$7
tasks=$8

if [ "$state" = "error" ]; then
  print_error
  exit 0
fi

case $state in
  idle) printf '%b● idle%b' "$green" "$reset" ;;
  working) printf '%b● working%b' "$yellow" "$reset" ;;
esac

if [ "$width" -ge 80 ] && [ -n "$branch" ]; then
  if [ "$dirty" = "dirty" ]; then
    printf ' %b|%b %b%s %s%b' "$subtext" "$reset" "$yellow" "$branch" "$dirty" "$reset"
  else
    printf ' %b|%b %b%s %s%b' "$subtext" "$reset" "$green" "$branch" "$dirty" "$reset"
  fi
fi

if [ "$width" -ge 60 ]; then
  printf ' %b|%b %b%s%b' "$subtext" "$reset" "$blue" "$model" "$reset"
fi

if [ "$context" = "?" ]; then
  printf ' %b|%b %bctx ?%b' "$subtext" "$reset" "$mauve" "$reset"
else
  filled=$(((context + 5) / 10))
  empty=$((10 - filled))
  bar=
  i=0
  while [ "$i" -lt "$filled" ]; do
    bar="${bar}█"
    i=$((i + 1))
  done
  i=0
  while [ "$i" -lt "$empty" ]; do
    bar="${bar}░"
    i=$((i + 1))
  done
  printf ' %b|%b %bctx [%s] %s%%%b' "$subtext" "$reset" "$mauve" "$bar" "$context" "$reset"
fi

if [ "$width" -ge 100 ]; then
  printf ' %b|%b %bagents %s%b %b|%b %btasks %s%b' \
    "$subtext" "$reset" "$lavender" "$agents" "$reset" \
    "$subtext" "$reset" "$peach" "$tasks" "$reset"
fi

printf '\n'
