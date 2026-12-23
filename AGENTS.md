# AGENTS.md

このファイルは、この dotfiles リポジトリで作業する AI エージェント向けの最小ガイドである。

## 構成

- `mise.toml`: `mise bootstrap` 本体（`packages` / `repos` / `user` / `dotfiles`）。
- `config/`: 一般ツール設定（`mise`, `fish`, `git`, `ghostty`, `herdr`, `karabiner`, `nvim`, `zed`, `helix`, `tmux`, `zellij`, `starship`, `direnv`, `bat`, `glow`）。
- `agents/`: AI エージェント 4 種（`claude`, `codex`, `antigravity`, `opencode`）の設定・共通 `AGENTS.md`・`plugins.tsv`・`skills.tsv`・`themes/`。
- `bin/`: `~/.local/bin` へ配置する補助コマンド（既存 2 本は Bash）。
- `mise-tasks/`: `mise bootstrap` 後段タスク（`bootstrap`, `setup-tools`, `setup-plugins`, `setup-skills`）。
- `tests/`: statusline、Git のブランチ削除、OpenCode 設定、`setup-plugins` / `setup-skills` のテスト。

## 編集規約

- 新規 dotfile を追加するときはリポジトリ直下で `mise dot add --local <対象>` を使うか、ルート `mise.toml` の `[dotfiles]` を直接編集する。
- `mise-tasks/*`・`agents/*/statusline.sh`・`tests/*.sh` は POSIX `#!/bin/sh` + `set -eu` + `+x` を保つ。
- `bin/*` は既存の Bash 構文を維持し `bash -n` で検証する。
- `config/nvim/` の Lua は `config/nvim/stylua.toml` に従う。
- シークレット、トークン、認証ファイル、マシン固有のキャッシュを追加しない。
- 明示依頼のない `commit` / `push` は行わない。

## 検証

実環境の `HOME` を汚さないよう、dotfile 適用の検証は `env -i` ベースの隔離一時 `HOME` で行う。

```sh
for f in mise-tasks/* agents/claude/statusline.sh agents/antigravity/statusline.sh tests/*.sh; do sh -n "$f"; done
for f in bin/git-aicommit bin/git-merged-branch-cleanup; do bash -n "$f"; done
stylua --check config/nvim
sh tests/agy-statusline.sh
sh tests/claude-statusline.sh
sh tests/git-merged-branch-cleanup.sh
sh tests/opencode-v2-config.sh
sh tests/setup-plugins.sh
sh tests/setup-skills.sh
```
