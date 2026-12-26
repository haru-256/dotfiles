# dotfiles

Apple Silicon 搭載の Mac に、Fish と開発ツール、AI エージェントの設定を `mise bootstrap` で導入する。

[初回セットアップ](#新しい-mac-の初回セットアップ) · [更新手順](#更新手順) · [設計判断](docs/design.md)

## ディレクトリ構成

ツールの設定は `config/`、AI エージェントの設定は `agents/` に置き、配置先との対応をルートの [`mise.toml`](mise.toml) に集約している。

```text
.
├── mise.toml             # bootstrap（packages / repos / user / dotfiles）
├── config/
│   ├── mise/config.toml  # グローバル [tools] / [env] / [settings.github]
│   ├── fish/             # config.fish, conf.d/10-mise.fish, functions/（Fisher なし）
│   ├── git/              # gitconfig, catppuccin.gitconfig
│   ├── rex/              # init.lua、Catppuccin Mocha / Latte
│   ├── t3-code/          # モデル、表示設定、キーバインド
│   ├── karabiner/        # ディレクトリ単位で symlink
│   ├── nvim/             # init.lua, stylua.toml, lua/
│   ├── tmux/tmux.conf    # XDG 配置・TPM なし・3 プラグイン直接読み込み
│   └── ...               # zed, helix, zellij, starship, direnv, bat, glow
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
├── mise-tasks/           # bootstrap, setup-tools, setup-plugins, update-plugins, setup-skills, setup-nexus
├── docs/design.md        # 設計判断とその背景
├── tests/                # statusline、Git のブランチ削除、OpenCode 設定、setup-plugins / update-plugins / setup-skills / setup-nexus のテスト
└── .github/workflows/    # ci.yml（構文チェック・stylua・tests を ubuntu-slim で実行）
```

## 新しい Mac の初回セットアップ

Apple Silicon 搭載の Mac を想定する。最初の `mise bootstrap --skip tools,task --force-dotfiles` でログインシェルが Fish に変わり、macOS の設定も適用される。優先言語は英語、日本語の順で、地域は日本になる。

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

4. パッケージを導入し、リポジトリと設定ファイルを配置する。途中で `sudo` と `chsh` のパスワード入力がある。

   `mas` で MarginNote 5 をインストールするため、`mise bootstrap` の実行前に、MarginNote 5 を取得した Apple Account で Mac App Store にサインインする。

   `--force-dotfiles` を指定すると、配置先で競合する既存ファイルを上書きする。残したい設定は実行前に退避する。

   ```sh
   mise trust
   mise bootstrap --skip tools,task --force-dotfiles
   ```

   - トラックパッドの「軌跡の速さ」や「タップでクリック」が反映されない場合は、macOS からログアウトし、再度ログインする。
   - クリーン環境で先に `--dry-run` を実行したい場合のみ、事前に `mise install ruby@3` を実行する（`haru-256/tap/mozkey` の cask 評価に Ruby 3 以上が必要なため。本番適用時は `mise bootstrap` が自動で互換 Ruby を導入する）。
   - Karabiner-Elements のインストーラがすでに `~/.config/karabiner` を作成していた場合は、既存ディレクトリを退避してから `mise dot apply` を実行し、配置後に Karabiner のユーザーサービスを再起動する。

5. 新しい端末（Fish ログインシェル）を開き、リポジトリ直下で GitHub にログイン（プロトコルは **HTTPS** を選択。`git` 認証ヘルパーは `config/git/gitconfig` に設定済みのため上書き不要）し、`mise` からトークンが参照できることを確認する。

   ```sh
   cd ~/repo/github.com/haru-256/dotfiles
   gh auth login
   mise token github
   ```

6. `[tools]` のツールを導入し、`mise-tasks/bootstrap` で外部スキルなどをセットアップする。このとき、内蔵キーボードの輝度の自動調整をオフにし、輝度を 0% に設定してバックライトを消灯する。

   ```sh
   mise bootstrap
   ```

   Fireworks Nexus CLI が未導入なら、[公式インストーラー](https://docs.fireworks.ai/nexus/quickstart)で導入する。単独で導入する場合は `mise run setup-nexus` を実行する。

   完了してプロンプトが返ったあと（`mise activate fish` による `PATH` 更新後）、主要ツールの疎通を確認する。

   ```sh
   gcloud version
   az version
   ```

7. Claude Code / Codex / Antigravity / OpenCode にログインしたあと、リポジトリ直下でプラグインを導入する。

   ```sh
   mise run setup-plugins
   ```

8. 未適用の項目がないことを確認する。どちらも終了コード 0 になることを確認する。

   ```sh
   mise bootstrap status --missing
   mise dot status --missing
   ```

### 手動で設定する項目

- [ ] **Karabiner-Elements**: ドライバ許可とシステム設定「入力監視」の許可
- [ ] **AltTab**: システム設定「アクセシビリティ」と「画面収録」の許可
- [ ] **Cloudflare WARP**: ネットワーク拡張機能の許可
- [ ] **azookey / mozkey**: ログアウト／再ログイン後、システム設定「キーボード → テキスト入力」から入力ソースを追加
- [ ] **Codex**: `/hooks` で `pstack`・`ponytail`・`Rex` の hook を信頼登録
- [ ] **Fireworks Nexus CLI**: `nexus login` でログイン
- [ ] **Claude Notion plugin**: 初回利用時に OAuth 認証を完了

## 更新手順

以下はリポジトリ直下で実行する。

### パッケージとツールを更新する

| 対象 | コマンド |
| --- | --- |
| mise 本体 | `~/.local/bin/mise self-update` |
| Homebrew の Formulae と Casks | `mise bootstrap packages upgrade` |
| mise 管理のツール | `mise up --bump --minimum-release-age=0` |
| インストール済みの外部スキル | `npx -y skills update -g -y` |
| bat のテーマキャッシュ | `mise run setup-tools` |
| Fireworks Nexus CLI | `nexus update` |
| AI エージェントのプラグイン | `mise run update-plugins` |
| `[bootstrap.repos]` の Git リポジトリ | `mise bootstrap repos update -y` |

mise 管理のツールは、まず更新候補を確認する。

```sh
mise upgrade --bump --dry-run
```

候補を確認してから更新し、[ツール設定](config/mise/config.toml) の差分を確認する。開発用の Python は `latest` で更新し、gcloud 用は `3.12.16` に固定する。

```sh
mise upgrade --bump
git diff -- config/mise/config.toml
```

`make update` は mise 本体、Homebrew のパッケージ、mise 管理のツール、外部スキル、bat のテーマキャッシュ、Fireworks Nexus CLI、AI エージェントのプラグイン、`[bootstrap.repos]` の Git リポジトリをこの順に更新する。

### 不要なツールとキャッシュを削除する

`make clean` は、設定から参照されていない mise のツールバージョン、mise で管理している Homebrew の Formulae と Casks、30 日以上使っていない mise のキャッシュを削除する。Homebrew CLI を使わず、mise のパッケージ管理経由で実行する。Cask は mise が導入し、変更がないと判定できたものだけを削除する。

```sh
make clean
```

### dotfile を追加・変更する

新しいファイルは `mise dot add --local <対象パス>` で登録するか、[`mise.toml`](mise.toml) の `[dotfiles]` に配置先とソースを追記する。

既存の設定はリポジトリ内のソースを編集する。端末固有の設定は Git 管理外の `mise.local.toml` に、仕事用の設定は `mise.work.toml` に書き、仕事用の設定を使う場合は `-E work` を指定する。

```sh
mise dot apply
mise dot status --missing
```

### T3 Code の設定を更新する

T3 Code を終了し、[`config/t3-code/`](config/t3-code/) の JSON を編集してから適用する。

```sh
mise dot apply ~/.t3/userdata/{settings,client-settings,desktop-settings,keybindings}.json
```

`keybindings.json` はシンボリックリンクで配置する。T3 Code でキーバインドを変更すると、リポジトリ内のファイルにも反映される。

ほかの3ファイルは管理対象の項目だけをマージする。サイドバーの行構成とスレッド詳細の表示順は `client-settings.json` に記載する。`desktop-settings.json` の最大化設定は、ウィンドウの位置とサイズを一度保存した後に有効になる。アプリ内での変更を残す場合は、適用前に必要な項目だけを転記する。実機の `settings.json` には接続先やパスワードの設定も含まれるため、丸ごとコピーしない。

テーマとサイドバーの幅・開閉状態はアプリで手動設定する。現在の配色を再現するには、Open VSX から Catppuccin for VSCode を導入し、OS の外観に合わせてライト時は Latte、ダーク時は Mocha を選ぶ。

### AI エージェントの設定を更新する

| 変更内容 | 編集対象 | 反映コマンド |
| --- | --- | --- |
| 共通ルール・Codex のモデル設定 | [`agents/AGENTS.md`](agents/AGENTS.md)・[`agents/codex/pstack-models.md`](agents/codex/pstack-models.md) | `mise dot apply` |
| Claude Code・Codex・Antigravity のプラグイン | [`agents/plugins.tsv`](agents/plugins.tsv) | `mise run setup-plugins` |
| OpenCode のプラグイン | [`agents/opencode/opencode.json`](agents/opencode/opencode.json) | `mise dot apply` |
| 外部スキルの追加 | [`agents/skills.tsv`](agents/skills.tsv) | `mise run setup-skills` |
| プラグインの更新 | [`agents/plugins.tsv`](agents/plugins.tsv) | `mise run update-plugins` |

`~/.codex/AGENTS.md` は `mise dot apply` で再生成されるため、直接編集した内容は上書きされる。

### macOS の設定を変更する

[`mise.toml`](mise.toml) の `[bootstrap.settings.macos]` を編集し、現在の状態と変更予定を確認してから適用する。

```sh
mise bootstrap macos defaults status
mise bootstrap macos defaults apply --dry-run
mise bootstrap macos defaults apply
```

`mise bootstrap macos defaults status` で `set` と表示されても、トラックパッドの「軌跡の速さ」や「タップでクリック」がすぐに反映されないことがある。その場合は macOS からログアウトし、再度ログインする。

Raycast で `⌘Space` を使うため、後段の `mise-tasks/bootstrap` で Spotlight 検索のショートカット（ID 64）を無効にする。上記のコマンドでは変更しない。設定が反映されない場合はログアウトして再ログインする。
