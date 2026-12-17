---
name: switch-catppuccin-flavor
description: Switch this dotfiles repo between Catppuccin Latte and Mocha across all managed theme settings. Use when the user asks to switch Catppuccin flavor, change Latte/Mocha, unify light/dark theme, or update theme configs in this repository.
---

# Switch Catppuccin Flavor (Latte ↔ Mocha)

Dotfiles リポジトリ限定。有効な theme 設定を **Latte** か **Mocha** のどちらか一方に揃える。

## Rules

1. Target はユーザー指定の flavor のみ（`latte` / `mocha`）。他 flavor（frappe / macchiato）は触らない。
2. [Catppuccin ports](https://catppuccin.com/ports/) があるアプリは公式 port 名 / 公式スニペット / 公式アセットを使う。
3. Port が無いもの（statusline など）は [palette](https://catppuccin.com/palette/) の該当 flavor hex を使う。
4. 既存の未コミットな非 theme 変更を壊さない。
5. Out of scope: Hyper、過去の `docs/superpowers/**`、未使用アセットの削除、Neovim tokyonight プラグイン削除。
6. 詳細なキー対応表・hex・スニペットは [reference.md](reference.md) を読む。

## Workflow

```
Task Progress:
- [ ] 1. Confirm target flavor (latte|mocha)
- [ ] 2. Read reference.md mapping for that flavor
- [ ] 3. Update all active config keys (do not touch Hyper / historical docs)
- [ ] 4. Update README active-theme wording + glow symlink path
- [ ] 5. Verify (JSON / sh -n / statusline tests / leftover scan)
- [ ] 6. Report changed files + verification results
```

### Step 1 — Confirm target

ユーザーが `latte` / `mocha` / 「ライトに」「ダークに」と言ったら:

| User intent | Target |
|-------------|--------|
| Latte / light / 明るい | `latte` |
| Mocha / dark / 暗い | `mocha` |

曖昧なら一言確認する。

### Step 2 — Apply mappings

[reference.md](reference.md) の表に従い、**active な設定だけ**を書き換える。

要点:

- Zed: `theme` と `icon_theme` の **light と dark を両方** target 名にする（`mode` は latte→`light`、mocha→`dark`）。
- Codex: TUI theme + `appearanceTheme`（latte→`light`、mocha→`dark`）。`~/.codex/config.toml` はリポジトリ `.codex/config.toml` への symlink 前提。
- OpenCode: `cli.json` の `theme.name` は `catppuccin`、`theme.mode` は latte→`light`、mocha→`dark`。
- Antigravity: `colorScheme`（latte→`light`、mocha→`dark`）。
- Claude: `claude/settings.json` の `theme` を `custom:catppuccin-<flavor>`。themes アセットは両方案内済み。
- Pi: パッケージ theme `catppuccin-latte` / `catppuccin-mocha`（カスタム vivid は使わない）。
- fzf: 公式 catppuccin/fzf スニペット。既存の `--layout=reverse` と `--border=rounded` は維持。
- Glow: `glow.yml` の style パスを切替。JSON が無ければ公式 glamour から取得。
- Statusline: `scripts/cursor-statusline`、`scripts/claude-statusline`、`scripts/agy-statusline` の RGB を palette 表で置換。
- Starship: `palette = 'catppuccin_<flavor>'`（`[palettes.*]` 定義ブロックは残す）。
- README: 現行手順の flavor 表記を更新（歴史 docs は触らない）。

### Step 3 — Verify

```sh
python -m json.tool claude/settings.json >/dev/null
python -m json.tool .config/glow/styles/catppuccin-<flavor>.json >/dev/null
sh -n scripts/cursor-statusline scripts/claude-statusline scripts/agy-statusline
./tests/cursor-statusline.sh
./tests/claude-statusline.sh
./tests/agy-statusline.sh
test -f ~/repo/github.com/catppuccin/delta/catppuccin.gitconfig
jq -r '.theme | .name, .mode' .config/opencode/cli.json
```

Leftover scan（意図的残存を除く）:

```sh
rg -n -i 'latte|mocha' \
  .config/ghostty/config .config/wezterm/wezterm.lua .config/fish/config.fish \
  .config/starship.toml .config/nvim/lua/plugins/catppuccin.lua \
  .config/nvim/lua/plugins/indent-blankline.lua .config/helix/config.toml \
  .config/zed/settings.json .tmux.conf .config/zellij/config.kdl \
  .config/herdr/config.toml .config/bat/config .gitconfig \
  .config/glow/glow.yml .codex/config.toml \
  .pi/agent/settings.json .gemini/antigravity-cli/settings.json \
  claude/settings.json scripts/cursor-statusline scripts/claude-statusline \
  scripts/agy-statusline README.md
```

Active 設定に **反対 flavor** が残っていたら直す。Starship の未使用 `[palettes.*]` 定義と、未使用の theme JSON アセットは残してよい。
OpenCode の flavor は `cli.json` の `theme.mode` で確認する（`latte` / `mocha` の文字列は出ない）。

### Step 4 — Report

- 変更ファイル一覧
- target flavor
- 実行した検証と結果
- ホームへの symlink が必要な場合のみ手順を示す（Claude themes / Glow style）
