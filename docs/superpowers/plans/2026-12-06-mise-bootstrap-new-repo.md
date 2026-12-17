# mise bootstrap 新規リポジトリ移行実装計画

**Goal:** 現行の個人 dotfiles を改修せず、Apple Silicon macOS・Fish シェル・4 AI エージェント（`claude`, `codex`, `antigravity`, `opencode`）＋ `herdr` を対象とした `mise bootstrap` 前提の新規リポジトリを `~/repo/github.com/haru-256/dotfiles-v2` にゼロベースで構築する。

**Architecture:** `.gitignore` 以外をドットなしの `config/` と `agents/` の 2 軸で構成し、配置先との対応はルート `mise.toml` の `[dotfiles]` で一元管理する。ツール自動生成物（`herdr` / Orca の hooks 等）はコミットせず `mise-tasks/` の後段タスクで冪等に再生成する。プラグインと `npx skills` は完全に分離し、プラグイン正本も `agents/plugins.tsv`（`setup-plugins` 側）へ一本化する。Fish のテーマは Fish 4.9.3 標準同梱の `catppuccin-mocha` を使い、Fisher を廃止する。

**Tech Stack:** `mise 2026.12.3`（`bootstrap`, `dotfiles`, `mise-tasks/`、公式インストーラ `~/.local/bin/mise` 一本化）、Homebrew 組み込みバックエンド（`brew` / `brew-cask`、`homebrew_metadata = false`）、Fish shell（標準テーマ使用）、POSIX `sh`（新規タスク・statusline・テスト）、Bash（既存 `bin/` 2 本）、Bun（OpenCode 設定テスト）。

## Global Constraints

- 旧リポジトリ `/Users/haru256/Documents/projects/dotfiles` のファイルと現 Mac の実 `HOME` は一切変更しない。
- 新規リポジトリの作成先は `/Users/haru256/repo/github.com/haru-256/dotfiles-v2` とし、ローカルの `git init -b main` まで実施する（リモート作成・旧リポジトリ削除・`dotfiles` へのリネームは別途手動）。
  - `~/Documents` 配下は macOS の TCC 保護および iCloud 同期の対象となり GUI アプリから symlink 参照時に問題が起きやすいため、`ghq root` 配下の `~/repo/github.com/haru-256/` に配置する。
- 明示依頼のない `commit` / `push` は行わない。
- 旧 Mac での検証は必ず `env -i` から組み立てた隔離一時 `HOME` で行い、既存の symlink 越しに旧リポジトリを書き換えない。
- 新規に作成する `mise-tasks/*`・`agents/*/statusline.sh`・`tests/*` は POSIX `#!/bin/sh` + `set -eu` + `+x` とする。既存の `bin/git-aicommit`・`bin/git-merged-branch-cleanup` は Bash スクリプトとして移植し `bash -n` で検証する。
- シークレット・認証情報・マシン固有のキャッシュ（`auth.json`, `oauth_creds.json`, `fish_variables`, `*.bak`, `.DS_Store`, Zed の `.mdb`, `config/karabiner/automatic_backups/` 等）は一切コミットしない。
- `docs/` は新規リポジトリ側には作らない。設計判断の記録は `README.md` に残す。
- 将来の端末差分は `.gitignore` 済みの `mise.local.toml`、仕事用差分は `mise.work.toml`（`-E work`）で拡張する前提とする。

---

## To-Be Directory Structure

```text
/Users/haru256/repo/github.com/haru-256/dotfiles-v2/
├── mise.toml                        # bootstrap 本体（packages / repos / user / pre-dotfiles / dotfiles）
├── README.md                        # 構成概要・設計判断・更新手順・新 Mac 初回手順・手作業チェックリスト
├── AGENTS.md                        # このリポジトリ作業用の最小ガイド
├── .gitignore                       # mise.local.toml, config/karabiner/automatic_backups/, .DS_Store 等
├── config/
│   ├── mise/config.toml             # [tools]（最新バージョン明示）/ [env] / [settings.github]
│   ├── fish/
│   │   ├── config.fish              # 整理済み（Docker 追記・ssh-agent・brew gcloud 除去、標準 catppuccin-mocha、vim=nvim alias）
│   │   ├── conf.d/10-mise.fish      # fish_add_path -g（~/.local/bin 優先）+ ~/.local/bin/mise 直接起動
│   │   └── functions/               # gr.fish, ghq-fzf.fish, ts.fish, act.fish（command act 化）
│   ├── git/
│   │   ├── gitconfig                # gh auth git-credential + ~/.config/git/catppuccin.gitconfig 参照
│   │   └── catppuccin.gitconfig     # ~/repo/github.com/catppuccin/delta/ から同梱
│   ├── ghostty/config
│   ├── herdr/config.toml
│   ├── karabiner/                   # ディレクトリ単位で symlink（karabiner.json を配置、automatic_backups/ は .gitignore）
│   │   └── karabiner.json
│   ├── nvim/                        # init.lua, stylua.toml（旧 repo 直下から移植）, lua/
│   ├── zed/                         # settings.json, keymap.json, snippets/{python,tsx}.json
│   ├── helix/config.toml
│   ├── tmux/tmux.conf               # XDG 配置・TPM 廃止・3 プラグイン直接 run・pbcopy コピー・Neovim 対応
│   ├── zellij/config.kdl
│   ├── starship/starship.toml
│   ├── direnv/direnvrc
│   ├── bat/                         # config, themes/Catppuccin *.tmTheme
│   └── glow/                        # glow.yml, styles/catppuccin-{mocha,latte}.json
├── agents/
│   ├── AGENTS.md                    # 全ツール共通ルールのみ（ツール固有 pstack 記述なし）
│   ├── plugins.tsv                  # Claude / Codex / Antigravity のプラグイン宣言正本
│   ├── skills.tsv                   # 純粋外部スキル 9 リポジトリ・29 件
│   ├── themes/                      # catppuccin-mocha.json, catppuccin-latte.json
│   ├── claude/
│   │   ├── CLAUDE.md                # @~/.agents/AGENTS.md + @~/.claude/pstack-models.md の 2 行
│   │   ├── settings.json            # merge (json) 用ベース（plugins / hooks なし）
│   │   ├── pstack-models.md         # 現環境 ~/.claude/pstack-models.md から取り込み
│   │   └── statusline.sh            # +x、先頭で mise/shims + /opt/homebrew/bin を PATH 補完
│   ├── codex/
│   │   ├── AGENTS.md.tmpl           # template: agents/AGENTS.md + agents/codex/pstack-models.md を結合
│   │   ├── config.toml              # merge (toml) 用ベース（plugins / marketplaces / ローカル状態なし）
│   │   └── pstack-models.md
│   ├── antigravity/
│   │   ├── settings.json            # merge (json) 用ベース
│   │   ├── mcp_config.json          # merge (json) 用ベース（context7）
│   │   ├── pstack-models.md         # 現環境 ~/.gemini/config/pstack-models.md から取り込み
│   │   └── statusline.sh            # +x、先頭で mise/shims + /opt/homebrew/bin を PATH 補完
│   └── opencode/
│       ├── opencode.json            # JSONC（標準構成ベース + build のみ + instructions + 3 plugins）
│       ├── cli.json                 # merge (json) 用ベース（plugins は herdr 任せ）
│       └── pstack-models.md         # OpenCode 2 用モデル設定表（instructions 配列から読み込み）
├── bin/                             # git-aicommit, git-merged-branch-cleanup（各 +x、Bash）
├── mise-tasks/                      # bootstrap, setup-tools, setup-herdr, setup-plugins, setup-skills（各 +x）
└── tests/                           # agy-statusline.sh, claude-statusline.sh, opencode-v2-config.sh
```

---

## Design Decisions & Verified Specs

### 1. `mise bootstrap` の実行順・初回 trust・`mise` 本体一本化
- `mise v2026.12.3` の適用順は `packages` → `repos` → `pre-dotfiles` → `dotfiles`（ここで `~/.config/mise/config.toml` を再読込）→ `user` → `tools` → `mise-tasks/bootstrap` である。
- `[bootstrap.hooks]` に `pre-dotfiles = "mise trust config/mise/config.toml"` を置くことで、初回も警告なく `~/.config/mise/config.toml` を再読込できることを隔離検証済み。
- `mise` 本体は公式インストーラ（`~/.local/bin/mise` + `mise self-update`）に一本化し、`brew:mise` は入れない（2 系統並存と Homebrew `vendor_conf.d` の干渉を排除）。
- 新規 dotfile 追加時はリポジトリ直下で `mise dot add --local <対象>` またはルート `mise.toml` の直接編集を行う（`write_targets.dotfiles` はグローバル設定以外を `mise 2026.12.3` が拒否するため使わない）。

### 2. `[dotfiles]` 全件マッピング表

#### A. `symlink`（24 件：単一ファイル 23 件＋ディレクトリ 1 件）

| ソース | 配置先 | 備考 |
| :--- | :--- | :--- |
| `config/mise/config.toml` | `~/.config/mise/config.toml` | グローバル `[tools]` / `[env]` / `[settings.github]` |
| `config/git/gitconfig` | `~/.gitconfig` | `gh auth setup-git` / `git lfs` との整合を維持 |
| `config/git/catppuccin.gitconfig` | `~/.config/git/catppuccin.gitconfig` | `gitconfig` から `[include]` 参照 |
| `config/ghostty/config` | `~/.config/ghostty/config` | |
| `config/herdr/config.toml` | `~/.config/herdr/config.toml` | |
| `config/karabiner` | `~/.config/karabiner` | ディレクトリ単位で `symlink`（`karabiner.json` 単体は公式非推奨・GUI 保存の atomic rename で剥がれるため） |
| `config/tmux/tmux.conf` | `~/.config/tmux/tmux.conf` | XDG 配置に統一 |
| `config/zellij/config.kdl` | `~/.config/zellij/config.kdl` | |
| `config/starship/starship.toml` | `~/.config/starship.toml` | Starship 既定パス |
| `config/direnv/direnvrc` | `~/.config/direnv/direnvrc` | |
| `agents/AGENTS.md` | `~/.agents/AGENTS.md` | Claude の `@` import 元 |
| `agents/AGENTS.md` | `~/.config/opencode/AGENTS.md` | OpenCode 用共通指示（`CLAUDE.md` へのフォールバック防止） |
| `agents/AGENTS.md` | `~/.gemini/GEMINI.md` | Antigravity 用共通指示 |
| `agents/claude/CLAUDE.md` | `~/.claude/CLAUDE.md` | `@~/.agents/AGENTS.md` + `@~/.claude/pstack-models.md` |
| `agents/claude/pstack-models.md` | `~/.claude/pstack-models.md` | |
| `agents/claude/statusline.sh` | `~/.claude/statusline.sh` | `+x` |
| `agents/themes/catppuccin-mocha.json` | `~/.claude/themes/catppuccin-mocha.json` | |
| `agents/codex/pstack-models.md` | `~/.codex/pstack-models.md` | pstack plugin hook が `session hook` 行を参照 |
| `agents/antigravity/statusline.sh` | `~/.gemini/antigravity-cli/statusline.sh` | `+x` |
| `agents/themes/catppuccin-mocha.json` | `~/.gemini/antigravity-cli/themes/catppuccin-mocha.json` | |
| `agents/themes/catppuccin-latte.json` | `~/.gemini/antigravity-cli/themes/catppuccin-latte.json` | |
| `agents/antigravity/pstack-models.md` | `~/.gemini/config/pstack-models.md` | |
| `agents/opencode/opencode.json` | `~/.config/opencode/opencode.json` | JSONC（将来書き換えが問題になれば `merge` + `format = "jsonc"` へ切替可能） |
| `agents/opencode/pstack-models.md` | `~/.config/opencode/pstack-models.md` | `opencode.json` の `instructions` から参照 |

#### B. `symlink-each`（複数ファイル・自動生成物と同居するディレクトリ: 7 件）

| ソース | 配置先 | 備考 |
| :--- | :--- | :--- |
| `config/fish` | `~/.config/fish` | `config.fish`, `conf.d/10-mise.fish`, `functions/*`（Fisher・`fish_plugins` 廃止） |
| `config/nvim` | `~/.config/nvim` | `init.lua`, `stylua.toml`, `lua/` |
| `config/zed` | `~/.config/zed` | `settings.json`, `keymap.json`, `snippets/` のみ |
| `config/helix` | `~/.config/helix` | `config.toml` |
| `config/bat` | `~/.config/bat` | `config`, `themes/` |
| `config/glow` | `~/.config/glow` | `glow.yml`, `styles/` |
| `bin` | `~/.local/bin` | `git-aicommit`, `git-merged-branch-cleanup` |

#### C. `template`（1 件）

| ソース | 配置先 | 方式 | 備考 |
| :--- | :--- | :--- | :--- |
| `agents/codex/AGENTS.md.tmpl` | `~/.codex/AGENTS.md` | `mode = "template"` | `{{ read_file(path="agents/AGENTS.md") | trim }}` と `{{ read_file(path="agents/codex/pstack-models.md") | trim }}` を結合。元ファイル更新時に `mise dot diff` が差分検知すること、および通常ファイル出力のため共有 `agents/AGENTS.md` が `/setup-pstack` 等で汚れないことを実機検証済み。モデル変更は `agents/codex/pstack-models.md` を編集して `mise dot apply` で反映する運用を `README.md` に明記する（`session hook` 行が不要な場合はテンプレート側で除外可能） |

#### D. `merge = true`（5 件）
- キー記法は `"<target-path>/base"`。オブジェクトはディープマージ、配列は置換、キー削除は反映されない。
- アプリ UI で管理キーを変更しても次回の `mise bootstrap` で dotfiles 側の値に戻る旨を `README.md` に明記する。

| 配置先 | ソース | 形式 | dotfiles 側で管理するキー | ローカル任せにするキー |
| :--- | :--- | :--- | :--- | :--- |
| `~/.claude/settings.json` | `agents/claude/settings.json` | `json` | `model`, `enableWorkflows`, `statusLine`, `outputStyle`, `language`, `effortLevel`, `modelSettings`, `advisorModel`, `tui`, `skipDangerousModePermissionPrompt`, `theme`, `permissions.{defaultMode,deny}` | `hooks`, `permissions.allow`, `enabledPlugins`, `extraKnownMarketplaces`（`setup-plugins` / CLI 任せ） |
| `~/.codex/config.toml` | `agents/codex/config.toml` | `toml` | `model`, `model_reasoning_effort`, `personality`, `approvals_reviewer`, `web_search`, `approval_policy`, `sandbox_mode`, `service_tier`, `notice`（`model_migrations` 除く）, `features`（`multi_agent_v2` 120000ms 含む）, `tui.{status_line,theme}`, `mcp_servers.openaiDeveloperDocs`, `desktop`（`perPath` 除く）, `memories`, `analytics` | `[projects.*]`, `[notice.model_migrations]`, `notify`, `[plugins.*]`, `[marketplaces.*]`（`setup-plugins` / アプリ任せ）, `[apps.*]`, `[mcp_servers.{node_repl,computer-use}]`, `[hooks.state.*]`, `[sandbox_workspace_write]`, `[shell_environment_policy]`, `[tui.model_availability_nux]`, `[desktop.open-in-target-preferences.perPath]` |
| `~/.gemini/antigravity-cli/settings.json` | `agents/antigravity/settings.json` | `json` | `allowNonWorkspaceAccess`, `colorScheme`, `statusLine` | `model`, `trustedWorkspaces`, `permissions.allow` |
| `~/.gemini/config/mcp_config.json` | `agents/antigravity/mcp_config.json` | `json` | `mcpServers.context7` | その他のローカル MCP サーバ |
| `~/.config/opencode/cli.json` | `agents/opencode/cli.json` | `json` | `$schema`, `theme`, `diffs`, `session`, `animations` | `plugins`（`herdr integration install opencode` 任せ） |

#### E. `block`（1 件）
- `"~/.ssh/config/macos-keychain"`:
  ```sshconfig
  Host *
    IgnoreUnknown UseKeychain
    AddKeysToAgent yes
    UseKeychain yes
  ```
- `block` は `permissions` 属性と併用できないため、`mise-tasks/setup-tools` で `chmod 700 ~/.ssh && chmod 600 ~/.ssh/config` を適用する。

### 3. パッケージ・リポジトリ・ツール一覧

- **`[bootstrap.brew]`**: `homebrew_metadata = false`（`mise` 一本で更新管理する）
- **`[bootstrap.brew.taps]`（2 件）**:
  - `kdash-rs/kdash` = `"https://github.com/kdash-rs/homebrew-kdash.git"`
  - `haru-256/tap` = `"https://github.com/haru-256/homebrew-tap.git"`（新 Mac 適用前に GitHub 公開化）
- **Brew Formulae（27 件）**:
  - `bat`, `ca-certificates`, `coreutils`, `curl`, `eza`, `ffmpegthumbnailer`, `fish`, `gh`, `ghq`, `git`, `git-delta`, `git-lfs`, `glow`, `graphviz`, `htop`, `openjdk`, `openssl@3`, `poppler`, `pstree`, `tmux`, `tree`, `unar`, `watch`, `wget`, `yazi`, `zoxide`, `kdash-rs/kdash/kdash`
  - 除外済み: `michael-denyer/tap/open-pstack`（`Pathname#write_env_script` 非互換のため `npm:open-pstack` へ移行）、`hiro-o918/tap/rinkaku`（不要のため削除）、`openssh`（Apple SSH 一本化）、`mise`（`mise.run` 一本化）、`vim`（Neovim 一本化）、`asdf`、`yabai`、`tfsec`、`dua-cli`、`peco`、`fortune`、`telnet`、`cliproxyapi`、`cppcheck`、ビルド用ライブラリ群（`bzip2`, `zlib`, `lapack`, `openblas`, `libomp`, `gcc`, `llvm`, `cmake`, `pkgconf`）、mise 側へ統一した 5 件（`dust`, `fd`, `fzf`, `jq`, `ripgrep`）。
- **Brew Casks（30 件）**:
  - `alt-tab`, `azookey`, `bitwarden`, `chatgpt`, `claude`, `cloudflare-warp`, `codex-app`, `codexbar`, `discord`, `docker-desktop`, `font-hack-nerd-font`, `font-hackgen-nerd`, `font-plemol-jp`, `font-plemol-jp-nf`, `font-symbols-only-nerd-font`, `font-udev-gothic-nf`, `ghostty`, `google-chrome`, `google-drive`, `haru-256/tap/mozkey`, `karabiner-elements`, `keyboardcleantool`, `meetingbar`, `notion`, `raycast`, `slack`, `spotify`, `t3-code`, `zed`, `zoom`
  - `mozkey` の Ruby 評価制約: 本番の `mise bootstrap` は Step 2 で互換 Ruby（3 以上）を必要時に自動導入するため `brew:ruby` は追加しない。クリーン環境で先に `--dry-run` する場合のみ事前に `mise install ruby@3` を実行する旨を `README.md` に記載する。
- **`[bootstrap.repos]`（tmux プラグイン 3 件、TPM 廃止）**:
  - `~/.config/tmux/plugins/catppuccin/tmux` ← `https://github.com/catppuccin/tmux.git` (`ref = "v2.1.3"`)
  - `~/.config/tmux/plugins/tmux-plugins/tmux-cpu` ← `https://github.com/tmux-plugins/tmux-cpu.git`
  - `~/.config/tmux/plugins/tmux-plugins/tmux-battery` ← `https://github.com/tmux-plugins/tmux-battery.git`
- **`config/mise/config.toml`（`[tools]` / `[env]` / `[settings.github]`）**:
  - 対象外エージェント CLI 7 件（`copilot-cli`, `npm:@earendil-works/pi-coding-agent`, `npm:@kilocode/cli`, `npm:cline`, `npm:command-code`, `grok`, `http:devin`）を除外し、`npm:open-pstack` と Neovim 保存時整形・Lua LSP 用の 4 件（`go:golang.org/x/tools/cmd/goimports`, `stylua`, `ruff`, `lua-language-server`）を追加する。
  - `"latest"` ではなく、実装時点の最新バージョンを明示指定する（現時点の実測基準：`act = "0.2.99"`, `agy = "1.5.25"`, `air = "1.67.4"`, `aqua:openai/codex = "0.174.0"`, `azure-cli = { version = "2.94.0", python = "3.14" }`, `bun = "1.4.5"`, `claude = "2.1.337"`, `direnv = "2.38.2"`, `dive = "0.13.1"`, `dust = "1.2.8"`, `fd = "10.5.2"`, `fzf = "0.75.0"`, `gcloud = "594.0.1"`, `gdu = "5.39.0"`, `go = "1.27.4"`, `go:github.com/go-delve/delve/cmd/dlv = "1.27.2"`, `go:golang.org/x/tools/cmd/goimports = "0.53.0"`, `go:golang.org/x/tools/gopls = "0.24.0"`, `golangci-lint = "2.15.0"`, `hadolint = "2.15.1"`, `helix = "25.07.1"`, `helm = "4.3.2"`, `herdr = "0.9.5"`, `jq = "1.8.2"`, `k9s = "0.51.0"`, `kubectl = "1.37.3"`, `kubectx = "0.11.0"`, `kustomize = "5.8.3"`, `lua-language-server = "3.19.2"`, `neovim = "0.12.7"`, `node = "26.14.0"`, `npm:basedpyright = "1.40.2"`, `npm:open-pstack = "0.9.176"`, `npm:track-cli = "4.2.0"`, `opencode = "2.4.5"`, `protoc = "36.2"`, `pypi:httpie = "3.2.4"`, `python = ["3.15.2", { version = "3.12", bump = false }]`, `ripgrep = "16.0.0"`, `ruff = "0.17.6"`, `rust = "1.100.1"`, `sd = "1.1.0"`, `starship = "1.27.0"`, `stylua = "2.6.0"`, `terraform = "1.17.3"`, `tirith = "0.5.0"`, `tree-sitter = "0.27.2"`, `trivy = "0.77.0"`, `ty = "1.2.0"`, `usage = "7.5.0"`, `uv = "0.13.13"`, `xh = "0.26.3"`, `zellij = "0.46.1"`）。
  - `[env]` を引き継ぎ、`[settings.github] use_git_credentials = true` を設定する（macOS Keychain に保存された `gh` トークンを `mise` が参照できるようにする）。

### 4. Plugin（`agents/plugins.tsv`）と純粋スキル（`agents/skills.tsv`）の分離

- **プラグイン配布マトリクス（空欄は非対応または不要）**:

| プラグイン | Claude | Codex | Antigravity (`agy`) | OpenCode |
| :--- | :--- | :--- | :--- | :--- |
| `pstack` | `open-pstack --only ... --yes`（未導入対象のみ渡す） | 同左 | 同左 | `opencode.json` (`github:michael-denyer/pstack-claude#main`) |
| `superpowers` | `claude plugin install superpowers@claude-plugins-official -s user` | `codex plugin add superpowers@openai-curated` | 不要（対象外） | `opencode.json` (`superpowers@git+https://github.com/obra/superpowers.git`) |
| `ponytail` | `claude plugin install ponytail --marketplace DietrichGebert/ponytail -s user` | `codex plugin marketplace add` + `codex plugin add ponytail@ponytail` | `agy plugin install https://github.com/DietrichGebert/ponytail`（※スキルのみ有効・hook 0 件） | 不要（対象外） |
| `i-have-adhd` | `claude plugin install i-have-adhd --marketplace ayghri/i-have-adhd -s user` | `codex plugin marketplace add` + `codex plugin add i-have-adhd@i-have-adhd` | `agy plugin install https://github.com/ayghri/i-have-adhd`（※スキルのみ有効・hook 0 件） | `opencode.json` (`github:ayghri/i-have-adhd`) |
| `notion` | `claude plugin install notion@claude-plugins-official -s user` | 不要（対象外） | 不要（対象外） | 不要（対象外） |

- **純粋外部スキル（`agents/skills.tsv`、9 リポジトリ・29 スキル、リポジトリ単位にまとめて `npx -y skills add` を 9 回で実行）**:
  - `mattpocock/skills` (19): `ask-matt`, `codebase-design`, `diagnosing-bugs`, `domain-modeling`, `git-guardrails-claude-code`, `grill-me`, `grill-with-docs`, `grilling`, `handoff`, `implement`, `improve-codebase-architecture`, `migrate-to-shoehorn`, `prototype`, `scaffold-exercises`, `setup-matt-pocock-skills`, `setup-pre-commit`, `tdd`, `teach`, `triage`
  - `mizchi/explainer` (3): `explainer`, `explainer-book`, `first-reader`
  - `mizchi/skills` (1): `empirical-prompt-tuning`
  - `nanaism/yomiyasu` (1): `yomiyasu`
  - `AnIT012/nihongo` (1): `nihongo`
  - `herdrdev/herdr` (1): `herdr`
  - `github/gh-stack` (1): `gh-stack`
  - `humanlayer/skills` (1): `show-me`
  - `vercel-labs/skills` (1): `find-skills`

---

## Implementation Tasks

### Phase 0: 新規リポジトリ初期化

- [ ] `/Users/haru256/repo/github.com/haru-256/dotfiles-v2` を作成し、`git init -b main` を実行する。
- [ ] `.gitignore` を作成する（`mise.local.toml`, `config/karabiner/automatic_backups/`, `.DS_Store`, `*.bak`, `*.backup`, `node_modules/` 等）。
- [ ] リポジトリ作業用の最小 `AGENTS.md` を作成する（構成概要、編集規約、新規 dotfile 追加時の `mise dot add --local` ルール、隔離検証コマンド）。

### Phase 1: 一般ツール設定・Fish・tmux・Karabiner・`bin/` の構築

- [ ] `config/mise/config.toml` を作成する（対象外 CLI 7 件削除、`npm:open-pstack` と Neovim 用 4 件追加、最新バージョン明示、`[env]` 引き継ぎ、`[settings.github] use_git_credentials = true` 追加。`write_targets` は置かない）。
- [ ] `config/fish/` を構築する（Fisher・`fish_plugins` は作らない）：
  - `conf.d/10-mise.fish`: `fish_add_path -g $HOME/.local/bin /opt/homebrew/bin $HOME/.docker/bin`（`~/.local/bin` 優先）、`set -gx MISE_FISH_AUTO_ACTIVATE 0`、interactive 時 `"$HOME/.local/bin/mise" activate fish | source` / 非対話時 `"$HOME/.local/bin/mise" activate fish --shims | source`。
  - `config.fish`: すべての `fish_add_path` に `-g` を付与。先頭の Docker Desktop 自動追記・`.fig/bin`・`/usr/local/sbin`・brew 版 `google-cloud-sdk` 読み込み・`Cellar/fish/4.0.0`・`ssh-agent` / `ssh-add -K` / `on_exit`・グローバル `CPPFLAGS` を削除。`alias g="git"` の `eza` ガード誤りと `tf` 重複定義を修正し、`brew --prefix` 4 回呼び出しを `/opt/homebrew` 基準に簡素化。対話専用設定（`direnv`, `starship`, `tirith`, `fzf --fish`, `bind \c]`, `if type -q nvim; alias vim="nvim"; end`, `fish_config theme choose catppuccin-mocha`）を `status is-interactive` 内へ集約。
  - `functions/`: `gr.fish`, `ghq-fzf.fish`, `ts.fish`, `act.fish` を移植（`act.fish` は `command act --container-architecture linux/amd64 $argv` へ修正、`fzf_key_bindings.fish`・`fish_user_key_bindings.fish` は除外）。
- [ ] `config/git/` を構築する：
  - `config/git/catppuccin.gitconfig` を `/Users/haru256/repo/github.com/catppuccin/delta/catppuccin.gitconfig` から同梱。
  - `config/git/gitconfig` の `[include] path` を `~/.config/git/catppuccin.gitconfig` へ変更。
- [ ] `config/tmux/tmux.conf` を構築する：
  - `@plugin`・`tpm` 呼び出し・Dracula / themepack 等の古いコメント残骸を削除。
  - `bind r` のリロード対象を `~/.config/tmux/tmux.conf` へ変更、`-c "$PWD"` を `-c "#{pane_current_path}"` へ修正。
  - `set -g set-clipboard on`、`bind-key -T copy-mode-vi y send -X copy-pipe-and-cancel "pbcopy"`、`set -sg escape-time 10`、`set -g focus-events on` を追加。
  - Catppuccin 公式順（テーマ読み込み → `status-right` 設定 → `tmux-cpu`・`tmux-battery` の `run`）を保ち、3 プラグインをすべて `run` で直接読み込む。
- [ ] `config/karabiner/karabiner.json` を現環境 `~/.config/karabiner/karabiner.json` から取り込む。
- [ ] `config/nvim/` を構築する：
  - 旧 `.config/nvim/init.lua` と `.config/nvim/lua/` を移植。
  - **旧リポジトリ直下の `stylua.toml`** を `config/nvim/stylua.toml` へ移植（`~/.config/nvim/stylua.toml` へリンク）。
- [ ] その他 `config/` 配下を移植する：`ghostty/config`, `herdr/config.toml`, `zed/`（`settings.json`, `keymap.json`, `snippets/{python,tsx}.json`）, `helix/config.toml`, `zellij/config.kdl`, `starship/starship.toml`, `direnv/direnvrc`, `bat/`（`config`, `themes/`）, `glow/`（`glow.yml`, `styles/`）。※ `config/vim/vimrc` は廃止のため作らない。
- [ ] `bin/` に `git-aicommit` と `git-merged-branch-cleanup` を Bash スクリプトのまま移植し、`+x` を確認する。

### Phase 2: 4 AI エージェント設定（`agents/`）の構築

- [ ] `agents/AGENTS.md` を作成する（旧 `.agents/AGENTS.md` から Codex の pstack 表と末尾の `@~/.claude/pstack-models.md` を削除した、全ツール完全共通ルールのみ）。
- [ ] `agents/themes/` に `catppuccin-mocha.json` と `catppuccin-latte.json` を配置する。
- [ ] `agents/claude/` を構築する：
  - `CLAUDE.md`（`@~/.agents/AGENTS.md` と `@~/.claude/pstack-models.md` の 2 行）
  - `settings.json`（`hooks`, `permissions.allow`, `enabledPlugins`, `extraKnownMarketplaces` を除いた merge 用ベース）
  - `pstack-models.md`（現環境 `~/.claude/pstack-models.md` から取り込み）
  - `statusline.sh`（先頭で `PATH="$HOME/.local/share/mise/shims:/opt/homebrew/bin:$PATH"` を補完、`+x`。未 trust ディレクトリでの失敗は許容）
- [ ] `agents/codex/` を構築する：
  - `AGENTS.md.tmpl`（`agents/AGENTS.md` と `agents/codex/pstack-models.md` を `read_file` で結合するテンプレート）
  - `config.toml`（ローカル状態キーと `plugins` / `marketplaces` を除いた merge 用ベース）
  - `pstack-models.md`（旧 `.codex/pstack-models.md` から移植）
- [ ] `agents/antigravity/` を構築する：
  - `settings.json`（`allowNonWorkspaceAccess`, `colorScheme`, `statusLine` のみの merge 用ベース）
  - `mcp_config.json`（`mcpServers.context7` のみの merge 用ベース）
  - `pstack-models.md`（現環境 `~/.gemini/config/pstack-models.md` から取り込み）
  - `statusline.sh`（Claude 同様に PATH 補完、`+x`）
- [ ] `agents/opencode/` を構築する：
  - `opencode.json`（`default_agent`、組み込みエージェント無効化、未使用 variant `orchestrator`/`oracle`/`specialist`/`reviewer` を削除し、`instructions: ["~/.config/opencode/pstack-models.md"]` と `plugins: ["superpowers@git+https://github.com/obra/superpowers.git", "github:ayghri/i-have-adhd", "github:michael-denyer/pstack-claude#main"]` を宣言した JSONC。旧 `agents/`, `commands/`, `CONTEXT.md`, `i-have-adhd/` は廃止）
  - `cli.json`（`plugins` 配列を除いた merge 用ベース）
  - `pstack-models.md`（OpenCode 2 用モデル設定表：`default effort` と `@<level>` 省略、`providerID/modelID#variant` 形式）
- [ ] `agents/plugins.tsv` と `agents/skills.tsv` を作成する。

### Phase 3: ルート `mise.toml`・`mise-tasks/`・`tests/`・`README.md` の構築

- [ ] ルート `mise.toml` を作成する（`[bootstrap.brew]`、`[bootstrap.brew.taps]`、`[bootstrap.packages]`、`[bootstrap.repos]`、`[bootstrap.user]`、`[bootstrap.hooks]`、`[dotfiles]`）。
- [ ] `mise-tasks/` 配下に 5 本の実行スクリプト（POSIX `#!/bin/sh` + `set -eu` + `+x`）を作成する（`setup-fish` は廃止）：
  - `mise-tasks/setup-tools`: `bat cache --build`、`[ -d "$HOME/.ssh" ] && chmod 700 "$HOME/.ssh"`、`[ -f "$HOME/.ssh/config" ] && chmod 600 "$HOME/.ssh/config"`。
  - `mise-tasks/setup-herdr`: `herdr integration install` を `claude`, `codex`, `opencode`, `antigravity-cli` へ順次実行。
  - `mise-tasks/setup-plugins`: `agents/plugins.tsv` に基づき、Claude / Codex / Antigravity それぞれで marketplace のソース URL 一致と plugin の導入・有効状態を確認し、不足分のみ導入する。`open-pstack` は未導入のエージェントだけを `--only` に渡して実行する（未ログイン等で失敗した場合は対象を明示して再実行を案内）。
  - `mise-tasks/setup-skills`: `agents/skills.tsv` をリポジトリ単位でまとめ、4 配置先すべて（`~/.agents/skills`, `~/.claude/skills`, `~/.config/opencode/skills`, `~/.gemini/config/skills`）で対象 `SKILL.md` が読めることと `.skill-lock.json` の配布元一致を確認し、不足があるリポジトリだけ `npx -y skills add <repo> --skill s1 --skill s2 ... -g -a claude-code -a codex -a opencode -a antigravity -y` を実行する（最大 9 回）。
  - `mise-tasks/bootstrap`: ログイン不要・冪等な `setup-tools` → `setup-herdr` → `setup-skills` を直列実行する（ログイン必須の `setup-plugins` はログイン後に `mise run setup-plugins` で実行する）。
- [ ] `tests/` に 3 本を移植・更新する：
  - `tests/agy-statusline.sh`（参照先を `agents/antigravity/statusline.sh` へ変更、GUI 相当の最小 PATH で出力中のモデル名・状態まで検証）
  - `tests/claude-statusline.sh`（参照先を `agents/claude/statusline.sh` へ変更、GUI 相当の最小 PATH で出力中のモデル名・状態まで検証）
  - `tests/opencode-v2-config.sh`（簡素化後の `agents/opencode/opencode.json`・`agents/opencode/cli.json`・`agents/opencode/pstack-models.md` を検証）
- [ ] `README.md` を作成する：
  - 構成概要・設計判断の記録（merge 対象キー上書きの注意点、Codex テンプレートの更新手順 `agents/codex/pstack-models.md` 編集 → `mise dot apply`、Antigravity での `ponytail` / `i-have-adhd` の hook 挙動、新規 dotfile 追加時の `mise dot add --local` 運用）
  - 更新手順（パッケージ: `mise bootstrap packages upgrade`、`[tools]`: `mise upgrade --bump --dry-run` と `python` の `bump = false` 注意点、スキル: `npx -y skills update`、`mise` 本体: `~/.local/bin/mise self-update`）
  - 新 Mac 初回セットアップ手順（Runbook）および bootstrap 後の macOS 手作業チェックリスト

### Phase 4: 隔離環境での検証（現 Mac の実 `HOME` には適用しない）

- [ ] `env -i` から組み立てた使い捨て隔離環境（一時 `HOME`, `XDG_CONFIG_HOME`, `CLAUDE_CONFIG_DIR`, `CODEX_HOME`, `MISE_CONFIG_DIR`, `MISE_DATA_DIR`, `MISE_CACHE_DIR`, `MISE_STATE_DIR`, `MISE_CEILING_PATHS`）で以下を実行する：
  - `mise bootstrap --only dotfiles -y`（`pre-dotfiles` による `config/mise/config.toml` trust、`symlink` 24 件 / `symlink-each` 7 件 / `template` 1 件 / `merge = true` 5 件 / `block` 1 件の生成確認）
  - 既存ローカルキー入りのダミー設定に対する `merge = true` の再適用と、2 回目の `mise dot status --missing` が exit 0（差分なし）になることの確認
  - 使い捨てコピー側で `agents/AGENTS.md` / `agents/codex/pstack-models.md` を変更し、`mise dot status --missing` / `mise dot diff` が差分を検知することの確認
  - `mise dot add --local --dry-run` の動作確認
  - `mise bootstrap repos status`（tmux プラグイン 3 件の宣言認識）および `mise bootstrap packages status`
  - 隔離環境での `mise-tasks/setup-tools`、`mise-tasks/setup-herdr`（2 回連続実行で `~/.claude/settings.json` の `hooks` が重複しないこと確認）、`open-pstack --dry-run`、`agy plugin validate https://github.com/DietrichGebert/ponytail --json` / `agy plugin validate https://github.com/ayghri/i-have-adhd --json`
  - `setup-skills` でスキルリンク 1 本を欠損させた状態からの再実行復旧確認
  - `/usr/bin/ssh -F "$HOME/.ssh/config" -G github.com` を実行し、exit 0 かつ `addkeystoagent yes`・`usekeychain yes` が出力されることの確認
  - Fish の隔離起動で `fish_config theme choose catppuccin-mocha` が exit 0 になることの確認
- [ ] 構文・フォーマット・単体テストを実行する（**ファイル単位のループ**で全件検査する）：
  - `for f in mise-tasks/* agents/claude/statusline.sh agents/antigravity/statusline.sh tests/*.sh; do sh -n "$f"; done`
  - `for f in bin/git-aicommit bin/git-merged-branch-cleanup; do bash -n "$f"; done`
  - `stylua --check config/nvim`（`stylua` が導入済みの場合）
  - `sh tests/agy-statusline.sh`
  - `sh tests/claude-statusline.sh`
  - `sh tests/opencode-v2-config.sh`
- [ ] 旧リポジトリ `/Users/haru256/Documents/projects/dotfiles` の `git status` に意図しない差分が増えていないことを確認する。

---

## New Mac Bootstrap Runbook（`README.md` 記載手順）

1. Xcode Command Line Tools を導入し、**ダイアログのインストール完了まで待つ**：
   ```sh
   xcode-select --install
   ```
2. 公式インストーラで `mise` を導入し、最初の zsh で `~/.local/bin` と `/opt/homebrew/bin` を `PATH` に通す：
   ```sh
   curl https://mise.run | sh
   export PATH="$HOME/.local/bin:/opt/homebrew/bin:$PATH"
   ```
3. **`haru-256/dotfiles`（新しい `mise.toml` を含む）と `haru-256/homebrew-tap`（`Casks/mozkey.rb` を含む）の両方が匿名取得可能であること**を確認したうえで、HTTPS で clone する：
   ```sh
   mkdir -p ~/repo/github.com/haru-256
   git clone https://github.com/haru-256/dotfiles.git ~/repo/github.com/haru-256/dotfiles
   cd ~/repo/github.com/haru-256/dotfiles
   ```
4. **第 1 段（packages / repos / dotfiles / login shell）**:
   ```sh
   mise trust
   mise bootstrap --skip tools,task
   ```
   ※ 途中で `sudo` / `chsh` のパスワード入力がある。クリーン環境で先に `--dry-run` したい場合のみ、事前に `mise install ruby@3` を実行する（`haru-256/tap/mozkey` 評価用）。
   ※ Karabiner-Elements の `pkg` がすでに `~/.config/karabiner` を作っていた場合は退避してから `mise dot apply` し、配置後に Karabiner のユーザーサービスを再起動する。
5. **GitHub 認証（HTTPS 選択）とトークン取得元確認**:
   ```sh
   gh auth login
   mise token github
   ```
   プロトコルは **HTTPS** を選択して `git` 認証ヘルパー連携を有効にし、`mise token github`（マスク表示）で `[settings.github] use_git_credentials = true` 経由のトークン取得を確認する。
6. **第 2 段（tools / bootstrap タスク）と主要ツール疎通確認**:
   ```sh
   mise bootstrap
   gcloud version
   az version
   ```
7. **ログイン・プラグイン導入**:
   新しい端末（fish ログインシェル）を開き、Claude / Codex / Antigravity / OpenCode にログインした後、リポジトリ直下で実行する：
   ```sh
   cd ~/repo/github.com/haru-256/dotfiles
   mise run setup-plugins
   ```
8. **収束確認**:
   ```sh
   mise bootstrap status --missing
   mise dot status --missing
   ```

### Bootstrap 後の macOS 手作業チェックリスト
- **Karabiner-Elements**: ドライバ許可およびシステム設定の「入力監視」を許可
- **AltTab**: 「アクセシビリティ」および「画面収録」を許可
- **Cloudflare WARP**: ネットワーク拡張機能を許可
- **Docker Desktop**: 特権ヘルパーを許可し、CLI のインストール先を **System** に設定して `config.fish` への自動追記を防ぐ
- **azookey / mozkey**: ログアウト／再ログイン後、システム設定「キーボード → テキスト入力」から入力ソースを追加
- **Codex**: `/hooks` で `herdr`・`pstack`・`ponytail` の hook を信頼登録
- **Claude Notion plugin**: 初回利用時に OAuth 認証を完了
