# dotfiles

Apple Silicon macOS・Fish シェル・4 AI エージェント（Claude Code / Codex / Antigravity / OpenCode）＋ `herdr` の個人開発環境を `mise bootstrap` で再現するためのリポジトリ。

## 構成概要

`.gitignore` 以外の管理対象をドットなしの `config/` と `agents/` に分け、配置先との対応をルートの [`mise.toml`](mise.toml) に集約している。

```text
.
├── mise.toml             # bootstrap（packages / repos / user / dotfiles）
├── config/
│   ├── mise/config.toml  # グローバル [tools] / [env] / [settings.github]
│   ├── fish/             # config.fish, conf.d/10-mise.fish, functions/（Fisher なし）
│   ├── git/              # gitconfig, catppuccin.gitconfig
│   ├── rex/              # init.lua、Catppuccin Mocha / Latte
│   ├── karabiner/        # ディレクトリ単位で symlink
│   ├── nvim/             # init.lua, stylua.toml, lua/
│   ├── tmux/tmux.conf    # XDG 配置・TPM なし・3 プラグイン直接読み込み
│   └── ...               # ghostty, herdr, zed, helix, zellij, starship, direnv, bat, glow
├── agents/
│   ├── AGENTS.md         # 全ツール共通ルールのみ
│   ├── plugins.tsv       # Claude / Codex / Antigravity のプラグイン宣言正本
│   ├── skills.tsv        # 外部スキル 9 リポジトリ・29 件
│   ├── themes/           # catppuccin-{mocha,latte}.json
│   ├── claude/           # CLAUDE.md, settings.json, pstack-models.md, statusline.sh
│   ├── codex/            # AGENTS.md.tmpl, config.toml, pstack-models.md
│   ├── antigravity/      # settings.json, mcp_config.json, pstack-models.md, statusline.sh
│   └── opencode/         # opencode.json, cli.json, pstack-models.md
├── bin/                  # git-aicommit, git-merged-branch-cleanup（Bash）、setup-rex（Python 3）
├── mise-tasks/           # bootstrap, setup-tools, setup-plugins, setup-skills
├── tests/                # statusline、Git のブランチ削除、OpenCode 設定、setup-plugins / setup-skills のテスト
└── .github/workflows/    # ci.yml（構文チェック・stylua・tests を ubuntu-slim で実行）
```

端末固有の差分は `.gitignore` 済みの `mise.local.toml`、仕事用差分は `mise.work.toml`（`-E work`）で重ねる前提とする。

## 設計判断

### 1. `mise.toml` と `config/mise/config.toml` の 2 ファイル分離

- ルート `mise.toml` は `[bootstrap.*]` と `[dotfiles]` のみを持ち、`config/mise/config.toml` を `~/.config/mise/config.toml` へ symlink する。
- 1 ファイルに統合して `~/.config/mise/config.toml` へ symlink すると、リポジトリ外で実行した際に `[dotfiles]` の相対 `source` が `~/.config/mise/` 基準で解決されて破損するため、役割を明確に分離している。

### 2. `mise` 本体・SSH・Fish テーマの方針

- `mise` 本体は公式インストーラ（`~/.local/bin/mise` + `mise self-update`）に一本化し、`brew:mise` は導入しない。`[bootstrap.brew]` では `homebrew_metadata = false` とする。
- SSH は macOS 標準の `/usr/bin/ssh` を前提とし、`brew:openssh` は導入しない。`~/.ssh/config` ブロック先頭に `IgnoreUnknown UseKeychain` を入れ、パーミッション（`700` / `600`）は `mise-tasks/setup-tools` で設定する。
- Fish は 4.9.3 同梱の `catppuccin-mocha` テーマを `config.fish` 内で選択する構成とし、Fisher と `fish_plugins` を廃止している。

### 3. `[dotfiles]` の `merge = true` における上書き仕様

以下の 5 ファイルはローカル状態（`hooks`, `permissions.allow`, `[projects.*]`, プラグイン状態など）を保持しつつベース設定だけを反映するため、`merge = true` で管理している。

- `~/.claude/settings.json`
- `~/.codex/config.toml`
- `~/.gemini/antigravity-cli/settings.json`
- `~/.gemini/config/mcp_config.json`
- `~/.config/opencode/cli.json`

`merge = true` はオブジェクトをディープマージし、配列を置換し、キー削除は反映しない。アプリ UI から dotfiles 側の管理キーを変更した場合、次回の `mise bootstrap` または `mise dot apply` で dotfiles 側の値に戻る。管理キーの変更は本リポジトリ側を編集する。

### 4. Codex `AGENTS.md` テンプレートの更新手順

Codex は `@` import を解釈しないため、`agents/codex/AGENTS.md.tmpl` を使い `agents/AGENTS.md` と `agents/codex/pstack-models.md` を結合した通常ファイルとして `~/.codex/AGENTS.md` を生成している。

- 共通ルールまたは Codex の pstack モデル設定を変更する場合は、それぞれ `agents/AGENTS.md` または `agents/codex/pstack-models.md` を編集したうえで `mise dot apply` を実行する。
- `~/.codex/AGENTS.md` を直接編集しても次回 `mise dot apply` で上書きされる。

### 5. Karabiner と statusline の制約

- `~/.config/karabiner` は単一ファイル symlink ではなくディレクトリ単位で symlink している（Karabiner-Elements の GUI 保存は atomic rename で単一ファイル symlink を剥がすため）。自動バックアップディレクトリ `config/karabiner/automatic_backups/` は `.gitignore` 対象とする。
- `agents/claude/statusline.sh` と `agents/antigravity/statusline.sh` は、GUI 起動時の最小 `PATH` でも `jq` を解決できるよう先頭で `~/.local/share/mise/shims` と `/opt/homebrew/bin` を補完している。`jq` は mise 管理のため、未 trust ディレクトリで mise shim が失敗するケースは許容する。

### 6. プラグインとスキルの分離・Antigravity の hook 挙動

- プラグインは `agents/plugins.tsv`（Claude / Codex / Antigravity）と `agents/opencode/opencode.json`（OpenCode）で管理し、純粋な外部スキルは `agents/skills.tsv`（9 リポジトリ・29 件）に分離している。
- `open-pstack` は Homebrew 版が `mise 2026.12.3` の brew backend と非互換なため、`config/mise/config.toml` の `npm:open-pstack` で導入する。
- Antigravity での `ponytail` および `i-have-adhd` は、現時点の `agy plugin validate` 上はスキルのみ有効（hook 0 件）となる。

### 7. 新規 dotfile の追加方法

`write_targets.dotfiles` はグローバル設定以外への書き込みを `mise` が拒否するため設定していない。新規 dotfile を追加する場合は、リポジトリ直下で `--local` を付けて実行するかルート `mise.toml` を直接編集する。

```sh
mise dot add --local <対象パス>
```

## マージ済みブランチの削除

`git bcleanup` は、同名のマージ済み PR の先端コミットとローカルブランチの先端が一致する場合だけ、ローカルブランチを削除する。保護対象の `main`、`master`、`develop`、`staging` と、いずれかの worktree で使用中のブランチは残す。

GitHub への問い合わせには `gh`、応答の検証には `jq` を使う。問い合わせや検証に失敗した時点で処理を中止する。それまでに削除したブランチは元に戻らない。

## Rex と Neovim

Rex では `Ctrl+q`、Neovim では `Space` に続けて `|` で右に分割、`-` で下に分割、`z` で最大化・復元する。
移動は Rex では `Ctrl+q` に続けて `h/j/k/l`、Neovim では `Ctrl+h/j/k/l` を使う。Karabiner の矢印キー変換から Rex を除外している。

[init.lua](config/rex/init.lua) の変更は `rex config reload` で反映する。
初回は `mise bootstrap` で [setup-rex](bin/setup-rex) を実行し、フォント・外観と [テーマ](config/rex/themes) を復元する。
外観を再適用するときは Rex を終了して `./bin/setup-rex` を実行する。同じ ID のテーマは上書きし、ほかのテーマは残す。

`mise bootstrap` では次の 2 つも実行する。

- `rex terminfo setup` で `xterm-rex` を導入し、`~/.ssh/config` の先頭に `~/.config/rex/ssh_config` の Include を追加する。未対応の接続先には `xterm-256color` を送る。
- `rex skill setup` で検出したエージェントに Rex のスキルを導入し、対応するエージェントにはフックも登録する。

導入状況は `rex terminfo status` と `rex skill status` で確認する。

## 更新手順

```sh
# Homebrew Formulae / Casks の更新
mise bootstrap packages upgrade

# mise [tools] のバージョン更新確認（config/mise/config.toml のバージョン指定を更新）
# ※ python は 3.12 に bump = false を付けているため、更新時は 3.12 側の意図しない昇格がないか確認する
mise upgrade --bump --dry-run

# npx skills の更新
npx -y skills update

# mise 本体の更新
~/.local/bin/mise self-update
```

## 新 Mac 初回セットアップ手順（Runbook）

1. Xcode Command Line Tools を導入し、ダイアログのインストール完了まで待つ。

   ```sh
   xcode-select --install
   ```

2. 公式インストーラで `mise` を導入し、最初の zsh で `~/.local/bin` と `/opt/homebrew/bin` を `PATH` に通す。

   ```sh
   curl https://mise.run | sh
   export PATH="$HOME/.local/bin:/opt/homebrew/bin:$PATH"
   ```

3. `haru-256/dotfiles` と `haru-256/homebrew-tap`（`Casks/mozkey.rb` を含む）の両方が匿名取得可能であることを確認したうえで、HTTPS で clone する。

   ```sh
   mkdir -p ~/repo/github.com/haru-256
   git clone https://github.com/haru-256/dotfiles.git ~/repo/github.com/haru-256/dotfiles
   cd ~/repo/github.com/haru-256/dotfiles
   ```

4. 第 1 段（packages / repos / dotfiles / login shell）を適用する。途中で `sudo` と `chsh` のパスワード入力がある。

   ```sh
   mise trust
   mise bootstrap --skip tools,task
   ```

   - クリーン環境で先に `--dry-run` を実行したい場合のみ、事前に `mise install ruby@3` を実行する（`haru-256/tap/mozkey` の cask 評価に Ruby 3 以上が必要なため。本番適用時は `mise bootstrap` が自動で互換 Ruby を導入する）。
   - Karabiner-Elements のインストーラがすでに `~/.config/karabiner` を作成していた場合は、既存ディレクトリを退避してから `mise dot apply` を実行し、配置後に Karabiner のユーザーサービスを再起動する。

5. 新しい端末（Fish ログインシェル）を開き、リポジトリ直下で GitHub にログイン（プロトコルは **HTTPS** を選択。`git` 認証ヘルパーは `config/git/gitconfig` に設定済みのため上書き不要）し、`mise` からトークンが参照できることを確認する。

   ```sh
   cd ~/repo/github.com/haru-256/dotfiles
   gh auth login
   mise token github
   ```

6. 第 2 段（`[tools]` と `mise-tasks/bootstrap`）を実行する。

   ```sh
   mise bootstrap
   ```

   完了してプロンプトが返ったあと（`mise activate fish` による `PATH` 更新後）、主要ツールの疎通を確認する。

   ```sh
   gcloud version
   az version
   ```

7. Claude Code / Codex / Antigravity / OpenCode にログインしたあと、リポジトリ直下でプラグインを導入する。

   ```sh
   mise run setup-plugins
   ```

8. 収束を確認する（いずれも終了コード 0 であること）。

   ```sh
   mise bootstrap status --missing
   mise dot status --missing
   ```

## macOS の設定

`mise.toml` の `[bootstrap.settings.macos]` でキーボード、トラックパッド、マウス、Dock、操作スペース、ウィンドウ、Finder、外観、言語・地域、時計を管理する。初回の `mise bootstrap --skip tools,task` でも適用される。優先言語は英語、日本語の順で、地域は日本に設定する。

```sh
mise bootstrap macos defaults status
mise bootstrap macos defaults apply --dry-run
mise bootstrap macos defaults apply
```

Raycast で `⌘Space` を使うため、後段の `mise-tasks/bootstrap` で Spotlight 検索のショートカット（ID 64）を無効にする。上記のコマンドでは変更しない。設定が反映されない場合はログアウトして再ログインする。

## Bootstrap 後の macOS 手作業チェックリスト

- [ ] **Karabiner-Elements**: ドライバ許可とシステム設定「入力監視」の許可
- [ ] **AltTab**: システム設定「アクセシビリティ」と「画面収録」の許可
- [ ] **Cloudflare WARP**: ネットワーク拡張機能の許可
- [ ] **Docker Desktop**: 特権ヘルパーを許可し、CLI のインストール先を **System** に設定（`config.fish` への自動追記を防ぐため）
- [ ] **azookey / mozkey**: ログアウト／再ログイン後、システム設定「キーボード → テキスト入力」から入力ソースを追加
- [ ] **Codex**: `/hooks` で `herdr`・`pstack`・`ponytail`・`Rex` の hook を信頼登録
- [ ] **Claude Notion plugin**: 初回利用時に OAuth 認証を完了
