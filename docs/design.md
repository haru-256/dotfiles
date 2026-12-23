# dotfiles の設計判断

セットアップと更新の手順は [README](../README.md) を参照。

## `mise.toml` と `config/mise/config.toml` の 2 ファイル分離

- ルート `mise.toml` は `[bootstrap.*]` と `[dotfiles]` のみを持ち、`config/mise/config.toml` を `~/.config/mise/config.toml` へ symlink する。
- 1 ファイルに統合して `~/.config/mise/config.toml` へ symlink すると、リポジトリ外で実行した際に `[dotfiles]` の相対 `source` が `~/.config/mise/` 基準で解決されて破損するため、役割を明確に分離している。
- `write_targets.dotfiles` はグローバル設定以外への書き込みを mise が拒否するため設定していない。

## `mise` 本体・SSH・Fish テーマの方針

- `mise` 本体は公式インストーラ（`~/.local/bin/mise` + `mise self-update`）に一本化し、`brew:mise` は導入しない。`[bootstrap.brew]` では `homebrew_metadata = false` とする。
- SSH は macOS 標準の `/usr/bin/ssh` を前提とし、`brew:openssh` は導入しない。`~/.ssh/config` ブロック先頭に `IgnoreUnknown UseKeychain` を入れ、パーミッション（`700` / `600`）は `mise-tasks/setup-tools` で設定する。
- Fish は同梱の `catppuccin-mocha` テーマを `config.fish` 内で選択する構成とし、Fisher と `fish_plugins` を廃止している。

## `[dotfiles]` の `merge = true` における上書き仕様

以下の 5 ファイルはローカル状態（`hooks`, `permissions.allow`, `[projects.*]`, プラグイン状態など）を保持しつつベース設定だけを反映するため、`merge = true` で管理している。

- `~/.claude/settings.json`
- `~/.codex/config.toml`
- `~/.gemini/antigravity-cli/settings.json`
- `~/.gemini/config/mcp_config.json`
- `~/.config/opencode/cli.json`

`merge = true` はオブジェクトをディープマージし、配列を置換し、キー削除は反映しない。アプリ UI から dotfiles 側の管理キーを変更した場合、次回の `mise bootstrap` または `mise dot apply` で dotfiles 側の値に戻る。管理キーの変更は本リポジトリ側を編集する。

## Codex のルールをテンプレートから生成する理由

Codex は `@` import を解釈しないため、`agents/codex/AGENTS.md.tmpl` を使い `agents/AGENTS.md` と `agents/codex/pstack-models.md` を結合した通常ファイルとして `~/.codex/AGENTS.md` を生成している。

## Karabiner と statusline の制約

- `~/.config/karabiner` はディレクトリ単位でシンボリックリンクを張る。Karabiner-Elements の GUI は保存時にファイルを置き換えるため、ファイル単位のリンクは失われる。自動バックアップディレクトリ `config/karabiner/automatic_backups/` は `.gitignore` 対象とする。
- `agents/claude/statusline.sh` と `agents/antigravity/statusline.sh` は、GUI 起動時の最小 `PATH` でも `jq` を解決できるよう先頭で `~/.local/share/mise/shims` と `/opt/homebrew/bin` を補完している。`jq` は mise 管理のため、未 trust ディレクトリで mise shim が失敗するケースは許容する。

## プラグインとスキルの分離・Antigravity の hook 挙動

- プラグインは `agents/plugins.tsv`（Claude / Codex / Antigravity）と `agents/opencode/opencode.json`（OpenCode）で管理し、外部スキルは `agents/skills.tsv` で管理する。
- `open-pstack` は Homebrew 版が `mise 2026.12.3` の brew backend と非互換なため、`config/mise/config.toml` の `npm:open-pstack` で導入する。
- Antigravity での `ponytail` および `i-have-adhd` は、現時点の `agy plugin validate` 上はスキルのみ有効（hook 0 件）となる。
