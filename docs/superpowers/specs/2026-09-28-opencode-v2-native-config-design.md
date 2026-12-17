# OpenCode V2 設定への移行

## 目的

dotfiles で管理する OpenCode V1 設定を V2 の形式に揃える。現在の未コミット変更、エージェントの役割と権限、コマンド、テーマ、CLI の既存設定を保つ。OpenCode 本体はすでに V2 である。

## 設定とファイル

- `.config/opencode/opencode.json` の `agent`、`permission`、`mcp`、`plugin` を V2 の `agents`、`permissions`、`mcp.servers`、`plugins` に移す。`agents` には組み込みエージェントの上書きだけを残し、独自エージェントはファイルで定義する。許可規則は最後に一致したものが優先される順序で置く。既存のモデル指定、無効化設定、`default_agent`、MCP 接続、プラグインの指定を維持する。
- 既存の `.config/opencode/prompts/*.md` は本文を変えず、V2 の `.config/opencode/agents/*.md` に移して frontmatter に各エージェントの設定を置く。V1 のツール名・引数に依存する指示だけ V2 に直す。既存の `commands/*.md` は現在の配置とコマンド名を維持し、同様の記述だけ点検する。
- V1 の `tui.json` は V2 の `cli.json` に置き換える。実環境の `cli.json` にある `diffs`、`session`、`animations` を引き継ぎ、現在の Mocha 指定を V2 の Catppuccin dark mode に反映する。実環境のファイルはバックアップしてから symlink を切り替える。
- V1 用 `@opencode-ai/plugin` 依存を除き、不要になった V1 の設定ファイルと参照を撤去する。README の導入手順と、テーマ切替スキルで参照する OpenCode の設定先も更新する。

## 外部プラグイン

- `superpowers` は導入済みの V2 対応版をそのまま使う。
- `i-have-adhd` は公開プラグインが V1 専用である。既存のグローバルスキルを V2 の自動検出で読み込み、コマンドを V2 のファイル定義にする。フラグファイルを使う常時適用だけ、dotfiles 管理の最小限の V2 プラグインに移す。プラグインは `~/.config/opencode/skills/` と既存の `~/.agents/skills/` の両方に対応する。移行後は V1 のプラグインを読み込まない。
- Herdr 管理の OpenCode 連携はファイルを手で直さず、`herdr integration install opencode` で公式の現行版に入れ直す。CLI の他の設定やプラグイン指定は保持する。Herdr が導入状態の確認に使う V1 互換の `tui.jsonc` は管理元に任せて残し、V2 の表示設定は `cli.json` に置く。

## 制約と検証

- V2 は LSP を実行しない。V1 の `lsp: true` だけでは従来の LSP 動作を維持できないため、残存する用途を確認し、この制約を報告する。
- V2 のエージェントごとの `request` は現行 runner ではモデルへの送信に使われない。推論設定は有効なモデル・variant 設定へ移せる範囲で移し、動作を確認できない値は維持できたと断言しない。
- JSON/JSONC の読み込み、CLI 設定、エージェントとコマンドの列挙、プラグインの登録、Herdr の導入状態、権限規則、差分を確認する。実際のモデル応答や MCP 認証が必要な検証は、実行状況を区別して報告する。
- リポジトリ外の V1 データは参照と用途を確認してから対象を限定して撤去する。他ツールの設定やユーザーの未コミット変更は変更しない。commit は行わない。
