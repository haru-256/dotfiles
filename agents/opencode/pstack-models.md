# pstack model configuration

OpenCode 2 で使う pstack の役割ごとのモデル設定。既定は親セッションのモデルを引き継ぐ（`inherit-parent`）。
OpenCode 2 の `subagent` ツールには effort パラメータがないため、`default effort` と `@<level>` は省略する。variant を使う場合は `providerID/modelID#variant` 形式で指定する。

feature, refactoring: inherit-parent
bug-fix: inherit-parent
perf-issue: inherit-parent
hillclimb: inherit-parent
judgment and prose: inherit-parent
strongest judgment: inherit-parent
how explorer: inherit-parent
how explainer: inherit-parent
why investigators: inherit-parent
why synthesizer: inherit-parent
reflect tooling: inherit-parent
reflect judgment, divergent, synthesizer: inherit-parent
arena runners: inherit-parent
arena cross-judge pool: inherit-parent
swarm workers: inherit-parent
architect runners: inherit-parent
interrogate reviewers: inherit-parent

session hook: on
