# Dotfiles

This repository serves as a collection of configuration files that I use to personalize and customize my development environment. It includes various settings, preferences, and tweaks that enhance my productivity and workflow.

## Configuration Files

### Fish Shell

- **Fish Config**: [`.config/fish/config.fish`](command:_github.copilot.openRelativePath?%5B%7B%22scheme%22%3A%22file%22%2C%22authority%22%3A%22%22%2C%22path%22%3A%22%2FUsers%2Fharu256%2FDocuments%2Fprojects%2Fdotfiles%2F.config%2Ffish%2Fconfig.fish%22%2C%22query%22%3A%22%22%2C%22fragment%22%3A%22%22%7D%2C%22f3a5329d-980b-4209-9e7f-8f06eb22f622%22%5D "/Users/haru256/Documents/projects/dotfiles/.config/fish/config.fish")
- **Z Plugin for Fish**: [`.config/fish/conf.d/z.fish`](command:_github.copilot.openRelativePath?%5B%7B%22scheme%22%3A%22file%22%2C%22authority%22%3A%22%22%2C%22path%22%3A%22%2FUsers%2Fharu256%2FDocuments%2Fprojects%2Fdotfiles%2F.config%2Ffish%2Fconf.d%2Fz.fish%22%2C%22query%22%3A%22%22%2C%22fragment%22%3A%22%22%7D%2C%22f3a5329d-980b-4209-9e7f-8f06eb22f622%22%5D "/Users/haru256/Documents/projects/dotfiles/.config/fish/conf.d/z.fish")

### Tmux

- **Tmux Configuration**: [`.tmux.conf`](command:_github.copilot.openRelativePath?%5B%7B%22scheme%22%3A%22file%22%2C%22authority%22%3A%22%22%2C%22path%22%3A%22%2FUsers%2Fharu256%2FDocuments%2Fprojects%2Fdotfiles%2F.tmux.conf%22%2C%22query%22%3A%22%22%2C%22fragment%22%3A%22%22%7D%2C%22f3a5329d-980b-4209-9e7f-8f06eb22f622%22%5D "/Users/haru256/Documents/projects/dotfiles/.tmux.conf")

### Hyper Terminal

- **Hyper Configuration**: [`.hyper.js`](command:_github.copilot.openRelativePath?%5B%7B%22scheme%22%3A%22file%22%2C%22authority%22%3A%22%22%2C%22path%22%3A%22%2FUsers%2Fharu256%2FDocuments%2Fprojects%2Fdotfiles%2F.hyper.js%22%2C%22query%22%3A%22%22%2C%22fragment%22%3A%22%22%7D%2C%22f3a5329d-980b-4209-9e7f-8f06eb22f622%22%5D "/Users/haru256/Documents/projects/dotfiles/.hyper.js")

### Rex (macOS)

Rex を終了し、Python 3 と UDEV Gothic 35NF を用意してリポジトリのルートで実行する。

```sh
mkdir -p ~/.config/rex
ln -s "$PWD/.config/rex/themes" ~/.config/rex/
ln -s "$PWD/.config/rex/init.lua" ~/.config/rex/
./scripts/setup-rex
```

リンクの作成は初回のみ。既存の `themes` や `init.lua` がある場合はリンク先を先に確認する。
[init.lua](.config/rex/init.lua) を変更したら `rex config reload` で反映する。
`Ctrl+q` に続けて `|` で右に分割、`-` で下に分割、`h/j/k/l` で移動、`z` で最大化・復元する。

[テーマ](.config/rex/themes)や[フォント・外観の設定](scripts/setup-rex)を変更したら、Rex を終了して `./scripts/setup-rex` を再実行する。
同じ ID のテーマは上書きし、ほかのテーマは残す。

### Starship Prompt

- **Starship Configuration**: [`.config/starship.toml`](command:_github.copilot.openRelativePath?%5B%7B%22scheme%22%3A%22file%22%2C%22authority%22%3A%22%22%2C%22path%22%3A%22%2FUsers%2Fharu256%2FDocuments%2Fprojects%2Fdotfiles%2F.config%2Fstarship.toml%22%2C%22query%22%3A%22%22%2C%22fragment%22%3A%22%22%7D%2C%22f3a5329d-980b-4209-9e7f-8f06eb22f622%22%5D "/Users/haru256/Documents/projects/dotfiles/.config/starship.toml")

### Glow

- **Glow Configuration**: [`.config/glow/glow.yml`](.config/glow/glow.yml)
- **Glow Catppuccin Mocha Style**: [`.config/glow/styles/catppuccin-mocha.json`](.config/glow/styles/catppuccin-mocha.json)

### Neovim

- **Neovim Configuration**: [`.config/nvim/init.lua`](command:_github.copilot.openRelativePath?%5B%7B%22scheme%22%3A%22file%22%2C%22authority%22%3A%22%22%2C%22path%22%3A%22%2FUsers%2Fharu256%2FDocuments%2Fprojects%2Fdotfiles%2F.config%2Fnvim%2Finit.lua%22%2C%22query%22%3A%22%22%2C%22fragment%22%3A%22%22%7D%2C%22f3a5329d-980b-4209-9e7f-8f06eb22f622%22%5D "/Users/haru256/Documents/projects/dotfiles/.config/nvim/init.lua")

### Git

- **Git Configuration**: [`.gitconfig`](command:_github.copilot.openRelativePath?%5B%7B%22scheme%22%3A%22file%22%2C%22authority%22%3A%22%22%2C%22path%22%3A%22%2FUsers%2Fharu256%2FDocuments%2Fprojects%2Fdotfiles%2F.gitconfig%22%2C%22query%22%3A%22%22%2C%22fragment%22%3A%22%22%7D%2C%22f3a5329d-980b-4209-9e7f-8f06eb22f622%22%5D "/Users/haru256/Documents/projects/dotfiles/.gitconfig")

### Direnv

- **Direnv Configuration**: [`.config/direnv/direnvrc`](command:_github.copilot.openRelativePath?%5B%7B%22scheme%22%3A%22file%22%2C%22authority%22%3A%22%22%2C%22path%22%3A%22%2FUsers%2Fharu256%2FDocuments%2Fprojects%2Fdotfiles%2F.config%2Fdirenv%2Fdirenvrc%22%2C%22query%22%3A%22%22%2C%22fragment%22%3A%22%22%7D%2C%22f3a5329d-980b-4209-9e7f-8f06eb22f622%22%5D "/Users/haru256/Documents/projects/dotfiles/.config/direnv/direnvrc")

### VSCode

- **VSCode Keybindings**: [`vscode/keybindings.json`](command:_github.copilot.openRelativePath?%5B%7B%22scheme%22%3A%22file%22%2C%22authority%22%3A%22%22%2C%22path%22%3A%22%2FUsers%2Fharu256%2FDocuments%2Fprojects%2Fdotfiles%2Fvscode%2Fkeybindings.json%22%2C%22query%22%3A%22%22%2C%22fragment%22%3A%22%22%7D%2C%22f3a5329d-980b-4209-9e7f-8f06eb22f622%22%5D "/Users/haru256/Documents/projects/dotfiles/vscode/keybindings.json")

### Herdr

- **Herdr Configuration**: [`.config/herdr/config.toml`](.config/herdr/config.toml)
- **Herdr Orchestration Package**: [`.agents/skills/orchestrating-herdr-workers`](.agents/skills/orchestrating-herdr-workers)
- **Herdr Worker Prompts**: [`.agents/skills/orchestrating-herdr-workers/prompts`](.agents/skills/orchestrating-herdr-workers/prompts)

### Claude Code

- **Claude Settings**: [`claude/settings.json`](claude/settings.json)
- **Claude Themes**: [`claude/themes/`](claude/themes/)

## Themes and Plugins

- **Catppuccin Mocha Theme**: Used across Fish, Neovim, Ghostty, WezTerm, Zed, Starship, Zellij, Herdr, Codex, Claude Code, and Antigravity CLI statusline.

## Usage

Clone the repository and symlink the configuration files to their respective locations:

```sh
git clone https://github.com/yourusername/dotfiles.git
ln -s ~/dotfiles/.vimrc ~/.vimrc
ln -s ~/dotfiles/.tmux.conf ~/.tmux.conf
ln -s ~/dotfiles/.gitconfig ~/.gitconfig
mkdir -p ~/.local/bin
ln -s ~/dotfiles/scripts/git-merged-branch-cleanup ~/.local/bin/git-merged-branch-cleanup
ln -s ~/dotfiles/.hyper.js ~/.hyper.js
ln -s ~/dotfiles/.config/fish/config.fish ~/.config/fish/config.fish
ln -s ~/dotfiles/.config/fish/conf.d/z.fish ~/.config/fish/conf.d/z.fish
ln -s ~/dotfiles/.config/direnv/direnvrc ~/.config/direnv/direnvrc
ln -s ~/dotfiles/.config/starship.toml ~/.config/starship.toml
mkdir -p ~/.config/glow/styles
ln -s ~/dotfiles/.config/glow/glow.yml ~/.config/glow/glow.yml
ln -s ~/dotfiles/.config/glow/styles/catppuccin-mocha.json ~/.config/glow/styles/catppuccin-mocha.json
mkdir -p ~/.config/nvim
ln -s ~/dotfiles/.config/nvim/init.lua ~/.config/nvim/init.lua
ln -s ~/dotfiles/.config/nvim/lua ~/.config/nvim/lua
ln -s ~/dotfiles/.config/nvim/lazy-lock.json ~/.config/nvim/lazy-lock.json
mkdir -p ~/.config/herdr
ln -s ~/dotfiles/.config/herdr/config.toml ~/.config/herdr/config.toml
npx skills add herdrdev/herdr --skill herdr -g -a codex -a claude-code -y
~/dotfiles/.agents/skills/orchestrating-herdr-workers/scripts/install
```

### マージ済みブランチの削除

`git bcleanup` は、同名のマージ済み PR の先端コミットとローカルブランチの先端が一致する場合だけ、ローカルブランチを削除する。保護対象の `main`、`master`、`develop`、`staging` と、いずれかの worktree で使用中のブランチは残す。

GitHub への問い合わせには `gh`、応答の検証には `jq` を使う。問い合わせや検証に失敗した時点で処理を中止する。それまでに削除したブランチは元に戻らない。

### VSCode

VSCode 本体はアンインストール済みで、[`vscode/`](vscode/) は設定の保管のみを行っています。再インストールした場合は macOS の設定ディレクトリへ symlink します。

```sh
mkdir -p ~/Library/Application\ Support/Code/User
ln -s ~/dotfiles/vscode/settings.json    ~/Library/Application\ Support/Code/User/settings.json
ln -s ~/dotfiles/vscode/keybindings.json ~/Library/Application\ Support/Code/User/keybindings.json
ln -s ~/dotfiles/vscode/mcp.json         ~/Library/Application\ Support/Code/User/mcp.json
```

### OpenCode

V2 の設定を管理します。汎用の `build` エージェントだけを使い、独自エージェントは置きません。既存の `~/.config/opencode/cli.json` が通常のファイルなら、内容を確認して別名で保存してから symlink を作ります。V1 の `tui.json` は使いません。

```sh
mkdir -p ~/.config/opencode
ln -s ~/dotfiles/.config/opencode/opencode.json ~/.config/opencode/opencode.json
ln -s ~/dotfiles/.config/opencode/cli.json      ~/.config/opencode/cli.json
ln -s ~/dotfiles/.config/opencode/commands      ~/.config/opencode/commands
ln -s ~/dotfiles/.config/opencode/i-have-adhd   ~/.config/opencode/i-have-adhd

# i-have-adhd のスキル本体（~/.config/opencode/skills/ に導入）
npx skills add ayghri/i-have-adhd --skill i-have-adhd -g -a opencode -y

# cli.json で使う Herdr 連携を導入する
herdr integration install opencode
```

`i-have-adhd` のプラグインは、OpenCode 用のスキルと `~/.agents/skills/i-have-adhd/` のどちらも読み込めます。常時適用する場合は `~/.config/opencode/.i-have-adhd-always` を作成します。Herdr は管理用に V1 互換の `tui.jsonc` も生成しますが、V2 の表示設定は `cli.json` を使います。

### Codex

```sh
mkdir -p ~/.codex
if [ -e ~/.codex/config.toml ] && [ ! -L ~/.codex/config.toml ]; then
  mv ~/.codex/config.toml ~/.codex/config.toml.backup
fi
ln -sf ~/dotfiles/.codex/config.toml ~/.codex/config.toml
ln -s ~/dotfiles/.codex/pstack-models.md ~/.codex/pstack-models.md
```

`~/.codex/config.toml` はリポジトリの [`.codex/config.toml`](.codex/config.toml) を symlink して管理します。TUI theme は Catppuccin Mocha です。Astra が subagent 待ちで 10 秒ポーリングしないよう、`wait_agent` の最短・既定タイムアウトは 120 秒です。グローバル指示は `~/.codex/AGENTS.md` から [`.agents/AGENTS.md`](.agents/AGENTS.md) を参照します。

pstack のモデル設定は [`.codex/pstack-models.md`](.codex/pstack-models.md) を `~/.codex/pstack-models.md` へ symlink して管理します。役割ごとのモデルと `default effort` は [`.agents/AGENTS.md`](.agents/AGENTS.md) の Codex 用の節にも記載し、各セッションで読み込みます。Luna の推論レベルは `max` に固定し、それ以外は親セッションのレベルを引き継ぎます。SessionStart フックは設定表の `session hook` を読みます。

### Cline

token を節約しつつコーディング性能を上げるため、Cline は adaptive workflow で使います。

- 小さく局所的な作業: 通常の `cline`
- 複数 step、広い調査、独立レビュー、失敗ループがある作業: `cline-team`
- 常時読むルール: `.cline/rules/adaptive-coding.md`
- escalation 時だけ読む role prompt: `.config/cline/prompts/*.md`

```sh
mkdir -p ~/.local/bin ~/.config/cline
ln -s ~/dotfiles/scripts/cline-team ~/.local/bin/cline-team
ln -s ~/dotfiles/.config/cline/prompts ~/.config/cline/prompts
chmod +x ~/dotfiles/scripts/cline-team
```

通常は安い single-session path を使います。

```sh
cline "小さな修正を実装して"
```

複雑な作業だけ Agent Teams に escalation します。

```sh
cline-team
```

prompt を渡して Agent Teams を起動することもできます。

```sh
cline-team "調査して、必要なら実装してレビューして"
```

`cline-team` の既定値は環境変数で上書きできます。

```sh
CLINE_TEAM_NAME=my-task CLINE_THINKING=high cline-team "..."
```

通常の `cline` は mise などでインストールした実体をそのまま使います。

### Cursor (orchestrator / worker)

強い親モデルが計画・委譲し、worker が実装・調査・検証します。`implementer` は `grok-4.5[fast=false]`、`auditor` / `verifier` は `composer-2.5[fast=false]` です。通常作業では rule を付けず、必要なときだけ `@orchestrator-worker` を添付します。

- Rule: [`.cursor/rules/orchestrator-worker.mdc`](.cursor/rules/orchestrator-worker.mdc)（manual only）
- Rule: [`.cursor/rules/pstack-models.mdc`](.cursor/rules/pstack-models.mdc)（pstack の役割ごとのモデル、always apply）
- Workers: `~/.cursor/agents/` — `implementer`, `auditor`, `verifier`（dotfiles の [`.cursor/agents/`](.cursor/agents/) から symlink）
- Statusline: [`scripts/cursor-statusline`](scripts/cursor-statusline) — Catppuccin Mocha palette

Cursor CLI は terminal theme を自動検出するため、`cli-config.json` には native な Catppuccin theme 設定を持ちません。端末側を Catppuccin Mocha にしてください。statusline は Catppuccin Mocha の truecolor 配色を直接出力します。

このリポジトリでは `.cursor/` がそのまま使われます。他プロジェクトでも同じ worker と statusline を使う場合は user-level に symlink します。
`cursor-statusline` は `jq` と `git` を使います。clone 先が `~/dotfiles` でない場合は、以下の symlink 元パスを実際のパスに置き換えてください。

```sh
mkdir -p ~/.cursor/agents ~/.cursor/rules
ln -s ~/dotfiles/.cursor/agents/implementer.md ~/.cursor/agents/implementer.md
ln -s ~/dotfiles/.cursor/agents/auditor.md ~/.cursor/agents/auditor.md
ln -s ~/dotfiles/.cursor/agents/verifier.md ~/.cursor/agents/verifier.md
ln -s ~/dotfiles/.cursor/rules/orchestrator-worker.mdc ~/.cursor/rules/orchestrator-worker.mdc
ln -s ~/dotfiles/.cursor/rules/pstack-models.mdc ~/.cursor/rules/pstack-models.mdc
ln -s ~/dotfiles/scripts/cursor-statusline ~/.cursor/statusline.sh
chmod +x ~/dotfiles/scripts/cursor-statusline
```

`~/.cursor/cli-config.json` は auth/cache/model picker 状態も含むため、ファイル全体は dotfiles 管理しません。coding 用の推奨値だけを既存 JSON に追加します。

```json
{
  "approvalMode": "auto-review",
  "notifications": true,
  "hints": true,
  "rewind": true,
  "suggestNextPrompt": false,
  "display": {
    "showLineNumbers": true,
    "showThinkingBlocks": true,
    "showStatusIndicators": true,
    "showStatusLineRunningTime": false
  },
  "statusLine": {
    "type": "command",
    "command": "~/.cursor/statusline.sh",
    "padding": 1,
    "updateIntervalMs": 500,
    "timeoutMs": 1000
  }
}
```

使い方:

1. Agent chat（IDE または Cursor CLI）で親モデルを選ぶ
2. `@orchestrator-worker` とタスクを書く
3. 親が plan → `implementer` が実装 → 必要なら `verifier` が確認

```text
@orchestrator-worker Refactor the auth module.
```

### Antigravity CLI

- Statusline: [`scripts/agy-statusline`](scripts/agy-statusline) — Catppuccin Mocha palette

Antigravity CLI の TUI は `colorScheme: "dark"` のみ持ち、native な Catppuccin theme はありません。端末側を Catppuccin Mocha にしてください。statusline は Catppuccin Mocha の truecolor 配色を直接出力します。

```sh
mkdir -p ~/.gemini/antigravity-cli
if [ -e ~/.gemini/antigravity-cli/settings.json ] && [ ! -L ~/.gemini/antigravity-cli/settings.json ]; then
  mv ~/.gemini/antigravity-cli/settings.json ~/.gemini/antigravity-cli/settings.json.backup
fi
ln -s "$(pwd)/.gemini/antigravity-cli/settings.json" ~/.gemini/antigravity-cli/settings.json
ln -s "$(pwd)/scripts/agy-statusline" ~/.gemini/antigravity-cli/statusline.sh
chmod +x "$(pwd)/scripts/agy-statusline"
```

`statusLine.command` は `~/.gemini/antigravity-cli/statusline.sh` を参照します。リポジトリのクローン先が変わった場合は、このシンボリックリンクを張り直してください。

### Claude Code

```sh
mkdir -p ~/.claude/themes
if [ -e ~/.claude/settings.json ] && [ ! -L ~/.claude/settings.json ]; then
  mv ~/.claude/settings.json ~/.claude/settings.json.backup
fi
ln -sf ~/dotfiles/claude/settings.json ~/.claude/settings.json
ln -sf ~/dotfiles/claude/themes/catppuccin-mocha.json ~/.claude/themes/catppuccin-mocha.json
ln -sf ~/dotfiles/scripts/claude-statusline ~/.claude/statusline.sh
chmod +x ~/dotfiles/scripts/claude-statusline
```

`claude/settings.json` は theme・statusLine・hooks などを管理します。hooks のパスは `~` 相対です。`claude-statusline` は `jq` と `git` を使います。clone 先が `~/dotfiles` でない場合は、symlink 元パスを実際のパスに置き換えてください。

### Herdr Multi-Agent System

Codex or Claude acts as the opt-in Orchestrator. It owns planning, user approval, worker control, review adjudication, and task cleanup while Herdr keeps every worker pane visible for intervention.

| Role | Harness | Model | Use |
| --- | --- | --- | --- |
| Explorer | Cursor Agent | `composer-2.5` | fresh read-only repository evidence |
| Implementer | Cursor Agent | `cursor-grok-4.5-high` | approved-plan implementation and validation |
| Reviewer | Cursor Agent | `composer-2.5` | fresh read-only diff and test review |

Install the official `herdr` skill into Codex and Claude with `npx skills`, then run the repository installer for the Orchestrator skill, agent definitions, and `herdr-worker` command:

```sh
npx skills add herdrdev/herdr --skill herdr -g -a codex -a claude-code -y
./.agents/skills/orchestrating-herdr-workers/scripts/install
```

Operational contract:

- The Orchestrator must receive explicit plan approval before starting Implementer.
- Task tabs are created and managed by the human. The worker skill never creates, renames, or closes a tab.
- Workers open as sibling panes in the current tab without stealing focus. A sufficiently wide pane splits right; a narrow or tall pane splits down.
- Explorer and Reviewer are fresh one-shot panes. Implementer is retained only through the same task's review/fix loop.
- Successful one-shot panes close after their report is captured. The Orchestrator closes the retained Implementer pane at task completion.
- Blocked, crashed, timed-out, or ambiguous panes stay open for diagnosis.
- After capturing evidence and deciding to discard a failed worker, close that pane explicitly with `herdr pane close <pane-id>`; `herdr-worker close` intentionally ignores failed panes.
- Workers run on Cursor Agent only. A failed or blocked Cursor run is left open for diagnosis without fallback to another tool.
- Pane labels include repository context, task, role, run, and lifecycle state. Cleanup is scoped to the current tab and closes only successful worker panes; blocked or ambiguous panes remain.
- Worker reports use a per-turn completion token, so a retained Implementer follow-up cannot reuse an earlier turn's status marker.

Dry-run examples:

```sh
HERDR_WORKER_DRY_RUN=1 herdr-worker run explorer --task-id example --brief "find relevant files"
HERDR_WORKER_DRY_RUN=1 herdr-worker run implementer --task-id example --plan docs/superpowers/plans/example.md
HERDR_WORKER_DRY_RUN=1 herdr-worker run reviewer --task-id example --plan docs/superpowers/plans/example.md
```

Validation:

```sh
sh -n .agents/skills/orchestrating-herdr-workers/scripts/herdr-worker \
  .agents/skills/orchestrating-herdr-workers/scripts/herdr-worker-lib \
  .agents/skills/orchestrating-herdr-workers/scripts/install \
  .agents/skills/orchestrating-herdr-workers/tests/herdr-worker.sh \
  tests/herdr-worker.sh
sh tests/herdr-worker.sh
```

The Orchestrator decides whether Reviewer findings are accepted, rejected, or need more evidence. Accepted findings return to the retained Implementer with `herdr-worker follow-up`; `herdr-worker close --task-id <id>` closes the task after completion.
