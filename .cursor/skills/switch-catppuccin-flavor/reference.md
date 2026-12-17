# Catppuccin Flavor Switch — Reference

Official sources:

- Ports: https://catppuccin.com/ports/
- Palette: https://catppuccin.com/palette/
- fzf: https://github.com/catppuccin/fzf
- Glow/glamour: https://github.com/catppuccin/glamour

## Active config map

| File | Key / what to change | Latte | Mocha |
|------|----------------------|-------|-------|
| `.config/ghostty/config` | `theme` | `Catppuccin Latte` | `Catppuccin Mocha` |
| `.config/wezterm/wezterm.lua` | `color_scheme` | `"Catppuccin Latte"` | `"Catppuccin Mocha"` |
| `.config/fish/config.fish` | `fish_config theme choose` | `"Catppuccin Latte"` | `"Catppuccin Mocha"` |
| `.config/fish/config.fish` | `FZF_DEFAULT_OPTS` colors | fzf latte snippet | fzf mocha snippet |
| `.config/starship.toml` | `palette` | `'catppuccin_latte'` | `'catppuccin_mocha'` |
| `.config/nvim/lua/plugins/catppuccin.lua` | `flavour` (+ comments / default) | `"latte"` | `"mocha"` |
| `.config/nvim/lua/plugins/indent-blankline.lua` | `get_palette(...)` | `"latte"` | `"mocha"` |
| `.config/helix/config.toml` | `theme` | `"catppuccin_latte"` | `"catppuccin_mocha"` |
| `.config/zed/settings.json` | `theme.mode` | `"light"` | `"dark"` |
| `.config/zed/settings.json` | `theme.light` / `theme.dark` | both `"Catppuccin Latte"` | both `"Catppuccin Mocha"` |
| `.config/zed/settings.json` | `icon_theme.light` / `.dark` | both `"Catppuccin Latte"` | both `"Catppuccin Mocha"` |
| `.tmux.conf` | `@catppuccin_flavor` | `"latte"` | `"mocha"` |
| `.config/zellij/config.kdl` | `theme` | `"catppuccin-latte"` | `"catppuccin-mocha"` |
| `.config/herdr/config.toml` | `[theme] name` | `"catppuccin-latte"` | `"catppuccin-mocha"` |
| `.config/bat/config` | `--theme` | `"Catppuccin Latte"` | `"Catppuccin Mocha"` |
| `.gitconfig` | `[delta] feature` | `"catppuccin-latte"` | `"catppuccin-mocha"` |
| `.gitconfig` | `[include] path` | `~/repo/github.com/catppuccin/delta/catppuccin.gitconfig`（絶対パス禁止） |
| `.config/glow/glow.yml` | `style` | `~/.config/glow/styles/catppuccin-latte.json` | `.../catppuccin-mocha.json` |
| `.config/opencode/cli.json` | `theme.name` / `theme.mode` | `"catppuccin"` / `"light"` | `"catppuccin"` / `"dark"` |
| `.codex/config.toml` | `[tui] theme` | `"catppuccin-latte"` | `"catppuccin-mocha"` |
| `.codex/config.toml` | `appearanceTheme` | `"light"` | `"dark"` |
| `.pi/agent/settings.json` | `theme` | `"catppuccin-latte"` | `"catppuccin-mocha"` |
| `.gemini/antigravity-cli/settings.json` | `colorScheme` | `"light"` | `"dark"` |
| `claude/settings.json` | `theme` | `"custom:catppuccin-latte"` | `"custom:catppuccin-mocha"` |
| `scripts/cursor-statusline` | ANSI RGB consts | Latte table below | Mocha table below |
| `scripts/claude-statusline` | ANSI RGB consts | Latte table below | Mocha table below |
| `scripts/agy-statusline` | ANSI RGB consts | Latte table below | Mocha table below |
| `README.md` | active theme / glow / statusline / Claude wording | Latte | Mocha |

`.vimrc` は既に mocha 固定のことがある。切替時は `colorscheme` / lightline も target に合わせる。

## Do not change

- `.hyper.js`（未使用）
- `docs/superpowers/**`（歴史記録）
- Unused assets kept on disk: `claude/themes/catppuccin-*.json`, `.config/glow/styles/catppuccin-*.json`, `.config/bat/themes/*`, starship `[palettes.*]` blocks, `.pi/agent/themes/catppuccin-latte-vivid.json`

## Official fzf snippets

Keep `--layout=reverse` and `--border=rounded` when embedding.

### Latte (`catppuccin/fzf`)

```
--color=bg+:#CCD0DA,bg:#EFF1F5,spinner:#DC8A78,hl:#D20F39 \
--color=fg:#4C4F69,header:#D20F39,info:#8839EF,pointer:#DC8A78 \
--color=marker:#7287FD,fg+:#4C4F69,prompt:#8839EF,hl+:#D20F39 \
--color=selected-bg:#BCC0CC \
--color=border:#9CA0B0,label:#4C4F69
```

### Mocha (`catppuccin/fzf`)

```
--color=bg+:#313244,bg:#1E1E2E,spinner:#F5E0DC,hl:#F38BA8 \
--color=fg:#CDD6F4,header:#F38BA8,info:#CBA6F7,pointer:#F5E0DC \
--color=marker:#B4BEFE,fg+:#CDD6F4,prompt:#CBA6F7,hl+:#F38BA8 \
--color=selected-bg:#45475A \
--color=border:#6C7086,label:#CDD6F4
```

Refresh from upstream if snippets drift:

- https://raw.githubusercontent.com/catppuccin/fzf/main/themes/catppuccin-fzf-latte.sh
- https://raw.githubusercontent.com/catppuccin/fzf/main/themes/catppuccin-fzf-mocha.sh

## Glow assets

If missing, fetch official glamour themes:

```sh
curl -fsSL https://raw.githubusercontent.com/catppuccin/glamour/main/themes/catppuccin-latte.json \
  -o .config/glow/styles/catppuccin-latte.json
curl -fsSL https://raw.githubusercontent.com/catppuccin/glamour/main/themes/catppuccin-mocha.json \
  -o .config/glow/styles/catppuccin-mocha.json
```

Home symlink for the active style:

```sh
mkdir -p ~/.config/glow/styles
ln -sf ~/dotfiles/.config/glow/styles/catppuccin-<flavor>.json \
  ~/.config/glow/styles/catppuccin-<flavor>.json
```

## Statusline RGB (no official port — palette)

Format: `'\033[38;2;R;G;Bm'`

### Latte

| Name | Hex | R;G;B |
|------|-----|-------|
| blue | `#1e66f5` | `30;102;245` |
| green | `#40a02b` | `64;160;43` |
| lavender | `#7287fd` | `114;135;253` |
| mauve | `#8839ef` | `136;57;239` |
| peach | `#fe640b` | `254;100;11` |
| red | `#d20f39` | `210;15;57` |
| subtext | `#6c6f85` (subtext0) | `108;111;133` |
| teal | `#179299` | `23;146;153` |
| yellow | `#df8e1d` | `223;142;29` |

### Mocha

| Name | Hex | R;G;B |
|------|-----|-------|
| blue | `#89b4fa` | `137;180;250` |
| green | `#a6e3a1` | `166;227;161` |
| lavender | `#b4befe` | `180;190;254` |
| mauve | `#cba6f7` | `203;166;247` |
| peach | `#fab387` | `250;179;135` |
| red | `#f38ba8` | `243;139;168` |
| subtext | `#a6adc8` (subtext0) | `166;173;200` |
| teal | `#94e2d5` | `148;226;213` |
| yellow | `#f9e2af` | `249;226;175` |

## Claude themes symlink

```sh
mkdir -p ~/.claude/themes
ln -sf ~/dotfiles/claude/themes/catppuccin-<flavor>.json \
  ~/.claude/themes/catppuccin-<flavor>.json
```

`claude/settings.json` hooks stay `~`-relative (`bash ~/.claude/hooks/herdr-agent-state.sh session`).
