# pstack のモデル設定

Codex で使う pstack の役割ごとのモデル設定。この表の値を各 SKILL.md の既定値より優先する。行を削除すると、その役割はスキルの既定値に戻る。

`inherit-parent` と `auto` は親セッションのモデルを使う。その役割を起動するときは `model` を指定しない。パネルはリストの各項目につき1エージェントを起動する。別名を指定した項目も1枠として数える。`arena cross-judge pool` からは、可能なら親と異なるモデルを1つ選ぶ。

推論レベルは `gpt-6.2-sol @high` のようにモデル名の後へ付ける。Codex では `reasoning_effort` に渡す。レベルの指定がない役割には `default effort` を使い、`session` なら親セッションのレベルを引き継ぐ。

`gpt-6-luna` の推論レベルは `max` に固定する。それ以外のモデルは親セッションの推論レベルを引き継ぐ。

`session hook: off` にすると、SessionStart フックで poteto-mode の手順を読み込まない。`on` または行の省略で有効になる。

feature, refactoring: gpt-6.2-sol
bug-fix: gpt-6.3-astra
perf-issue: gpt-6.3-astra
hillclimb: gpt-6.3-astra
judgment and prose: gpt-6.3-astra
strongest judgment: gpt-6.3-astra
how explorer: gpt-6.2-sol
how explainer: gpt-6.2-sol
why investigators: gpt-6.2-sol
why synthesizer: gpt-6.2-sol
reflect tooling: gpt-6.2-sol
reflect judgment, divergent, synthesizer: gpt-6.2-sol
arena runners: gpt-6.3-astra, gpt-6.2-sol, gpt-6-luna @max
arena cross-judge pool: gpt-6.3-astra, gpt-6.2-sol, gpt-6-luna @max
swarm workers: gpt-6.2-sol
architect runners: gpt-6.3-astra, gpt-6.2-sol, gpt-6-luna @max
interrogate reviewers: gpt-6.3-astra, gpt-6.2-sol, gpt-6-luna @max

default effort: session
session hook: on
