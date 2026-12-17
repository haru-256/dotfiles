# OpenCode V2 Native Config Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** OpenCode のグローバル設定とファイル定義を V2 の形式に揃え、使っている機能と CLI の個人設定を維持する。

**Architecture:** 独自エージェントは `agents/*.md`、組み込みエージェントの上書きと共有設定は `opencode.json` に置く。i-have-adhd のスキルとコマンドは V2 標準の検出に任せ、フラグによる常時適用だけローカル V2 プラグインで維持する。実環境はバックアップ後に切り替える。

**Tech Stack:** OpenCode v2.0.18、JSONC、Markdown frontmatter、Node.js、bun、Herdr v0.9.1。

## Global Constraints

- `docs/superpowers/specs/2026-09-28-opencode-v2-native-config-design.md` に従う。
- `.config/opencode/opencode.json` と `tui.json`、`README.md` の未コミット変更を移行先に残す。
- `~/.config/opencode/cli.json` の `diffs`、`session`、`animations` を残し、Mocha は `theme.name: catppuccin` と `theme.mode: dark` にする。
- 既存の `superpowers` プラグインと Herdr 管理の設定は、不要な再実装をせず公式の V2 経路を使う。
- V2 で使われない LSP と per-agent request の制約を検証・報告し、動作したと断言しない。
- 明示依頼のない commit/push はしない。実環境のファイル移動・削除は対象を限定し、バックアップと参照確認を先に行う。

---

## File Structure

| ファイル | 役割 |
| --- | --- |
| `.config/opencode/opencode.json` | V2 の共有設定、組み込みエージェント、モデル variant、MCP、プラグイン |
| `.config/opencode/agents/*.md` | 5 件の独自エージェントの frontmatter と system 本文 |
| `.config/opencode/commands/*.md` | 既存の 10 件と i-have-adhd コマンド |
| `.config/opencode/cli.json` | V2 の CLI 個人設定 |
| `.config/opencode/i-have-adhd/index.mjs` | フラグがある場合だけ system 文を追加する V2 プラグイン |
| `tests/opencode-v2-config.sh`, `tests/opencode-v2-plugin.mjs` | 設定の退行とプラグイン動作の確認 |
| `README.md`, `.config/opencode/CONTEXT.md`, `.cursor/skills/switch-catppuccin-flavor/{SKILL.md,reference.md}` | 現行のファイル配置と導入手順 |

## Task 1: Native config and file definitions

**Files:** Modify `.config/opencode/opencode.json`; move `.config/opencode/prompts/{orchestrator,implementer,explorer,reviewer,oracle}.md` to `.config/opencode/agents/`; inspect `.config/opencode/commands/*.md`; create `tests/opencode-v2-config.sh`.

**Interfaces:** Produces `agents.<name>` file IDs, `permissions` array, `mcp.servers.context7`, and valid V2 model references. Task 2 uses the config's `plugins` list and `commands` directory; Task 3 installs these files globally.

- [ ] **Step 1: Write a failing structural check.** In `tests/opencode-v2-config.sh`, parse JSONC with Bun and assert that `agents` contains disabled `plan`, `general`, `explore`, and `scout`; `default_agent` is `orchestrator`; `mcp.servers.context7.url` matches the current URL; `plugins` includes `superpowers`; legacy keys `agent`, `permission`, `plugin` are absent. Check five `agents/*.md` frontmatters for descriptions, modes, models, and permission actions. Include a permission-order check that the global `shell:*` allow precedes `shell:rm -rf *` deny and `shell:sudo *` ask, while `orchestrator` allows four named child IDs after its wildcard deny. Run with `sh tests/opencode-v2-config.sh` and expect FAIL on missing native config.

  ```sh
  #!/bin/sh
  set -eu
  ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
  ROOT="$ROOT" bun -e '
  import { readFileSync } from "node:fs";
  import assert from "node:assert/strict";
  const config = Bun.JSONC.parse(readFileSync(`${process.env.ROOT}/.config/opencode/opencode.json`, "utf8"));
  assert.equal(config.default_agent, "orchestrator");
  for (const name of ["plan", "general", "explore", "scout"]) assert.equal(config.agents[name].disabled, true);
  for (const name of ["agent", "permission", "plugin"]) assert.equal(name in config, false);
  assert.equal(config.mcp.servers.context7.url, "https://mcp.context7.com/mcp");
  assert(config.plugins.some(entry => String(entry).startsWith("superpowers@")));
  const shell = config.permissions.filter(rule => rule.action === "shell");
  assert(shell.findIndex(rule => rule.resource === "*") < shell.findIndex(rule => rule.resource === "rm -rf *"));
  assert(shell.some(rule => rule.resource === "sudo *" && rule.effect === "ask"));
  const childRules = readFileSync(`${process.env.ROOT}/.config/opencode/agents/orchestrator.md`, "utf8");
  for (const name of ["implementer", "explorer", "reviewer", "oracle"]) assert(childRules.includes(`resource: ${name}`));
  for (const name of ["orchestrator", "implementer", "explorer", "reviewer", "oracle"]) {
    const body = readFileSync(`${process.env.ROOT}/.config/opencode/agents/${name}.md`, "utf8");
    assert.match(body, /^---\n(?:.|\n)*?\n---\n/);
    assert.match(body, /^description: /m);
    assert.match(body, /^mode: (primary|all|subagent)$/m);
    assert.match(body, /^model: /m);
    assert.match(body, /^permissions:$/m);
  }
  '
  ```
- [ ] **Step 2: Convert the shared JSONC.** Retain `$schema` and `default_agent`. Replace singular maps with V2 maps/arrays: `bash→shell`, `task→subagent`, `disable→disabled`, and `prompt→system` only where JSON prompts remain. Keep `build` model `opencode-go/glm-5.3-flash` and disabled built-ins. Keep the explicit read-only `edit`/`shell`/`subagent` denies for explorer and reviewer, and the existing allowed agent names for orchestrator and oracle. Map per-agent request settings to model variants with `providers.<provider>.models.<id>.variants[]` and `agent.model: provider/model#variant`; verify each requested variant against V2 model resolution before claiming it is active. The existing `lsp: true` has no V2 runtime effect; remove that field and inert `lsp` permission rules after checking no plugin provides that action. Preserve `context7` remote URL and `superpowers` plugin entry; drop the V1 i-have-adhd plugin entry.

  ```jsonc
  {
    "$schema": "https://opencode.ai/config.json",
    "default_agent": "orchestrator",
    "agents": {
      "build": { "model": "opencode-go/glm-5.3-flash#build" },
      "plan": { "disabled": true },
      "general": { "disabled": true },
      "explore": { "disabled": true },
      "scout": { "disabled": true }
    },
    "permissions": [
      { "action": "shell", "resource": "*", "effect": "allow" },
      { "action": "shell", "resource": "rm -rf *", "effect": "deny" },
      { "action": "shell", "resource": "sudo *", "effect": "ask" },
      { "action": "subagent", "resource": "*", "effect": "allow" }
    ],
    "mcp": { "servers": { "context7": { "type": "remote", "url": "https://mcp.context7.com/mcp" } } },
    "plugins": ["superpowers@git+https://github.com/obra/superpowers.git", "./i-have-adhd"]
  }
  ```

  上記は共有設定の形を示す。モデル variant は次の値を各 `providers.<provider>.models.<id>.variants` の `settings` に置き、当該ファイルの `model` に `#<variant>` を付ける。認識されない設定を有効化しない。

  | モデル | variant | settings |
  | --- | --- | --- |
  | `opencode-go/glm-5.3-flash` | `build` | `reasoningEffort: high` |
  | `openai/gpt-5.6-sol` | `orchestrator` | `reasoningEffort: medium`, `textVerbosity: low`, `temperature: 0.1` |
  | `opencode-go/deepseek-v4-flash` | `specialist` | `reasoningEffort: max`, `temperature: 0.1` |
  | `opencode-go/kimi-k3` | `reviewer` | `reasoningEffort: max`, `temperature: 0.1` |
  | `openai/gpt-5.5` | `oracle` | `reasoningEffort: xhigh`, `textVerbosity: low`, `temperature: 0.1` |
- [ ] **Step 3: Convert agent files.** Move the five Markdown bodies into `agents/<same-name>.md` and prepend frontmatter using the current `description`, `mode`, `model`, and ordered `permissions`; do not duplicate these five entries under `agents` in JSONC. Keep `mode: all` for explorer, implementer, reviewer, `mode: primary` for orchestrator, `mode: subagent` for oracle. In orchestrator replace V1 `task_id` with V2 `sessionID` and `apply_patch` / `bash` / `list` / `LSP` mentions only where they describe an actual V1 tool. Do not rewrite the specialist instructions unnecessarily; check command frontmatters for V1 `subtask` or `variant` before changing them.

  ```yaml
  ---
  description: Read-only deep repository exploration subagent. Finds relevant files, dependencies, data/control flow, and likely impact radius. Returns compact reports.
  mode: all
  model: opencode-go/deepseek-v4-flash#specialist
  permissions:
    - action: edit
      resource: "*"
      effect: deny
    - action: shell
      resource: "*"
      effect: deny
    - action: subagent
      resource: "*"
      effect: deny
  ---
  ```
- [ ] **Step 4: Run checks and compare behavior.** `sh tests/opencode-v2-config.sh`, `opencode debug agents`, and `git diff -- .config/opencode tests/opencode-v2-config.sh`; check that the user's build-model and plugin additions are present. Do not run model prompts or change credentials.

## Task 2: Replace the V1 plugin and CLI files

**Files:** Add `.config/opencode/i-have-adhd/index.mjs`, `.config/opencode/commands/i-have-adhd.md`, `.config/opencode/cli.json`, `tests/opencode-v2-plugin.mjs`; remove `.config/opencode/tui.json`, `.config/opencode/package.json`, `.config/opencode/bun.lock`; edit `README.md`, `.config/opencode/CONTEXT.md`, `.cursor/skills/switch-catppuccin-flavor/{SKILL.md,reference.md}`.

**Interfaces:** `index.mjs` default-exports `{ id: 'i-have-adhd', setup(ctx) }`; setup registers `ctx.session.hook('context', handler)`. The global plugin entry in `opencode.json` is `./i-have-adhd`; the skill lives at `~/.agents/skills/i-have-adhd/SKILL.md`.

- [ ] **Step 1: Write a failing plugin check.** In `tests/opencode-v2-plugin.mjs` use `node:test`, `node:assert/strict`, and a temporary HOME and XDG_CONFIG_HOME. Stub `ctx.session.hook` and invoke the handler with `{ system: [] }`: without `.i-have-adhd-always` no injection; with the flag and a test `SKILL.md`, add one text part with its body but no YAML frontmatter; removing the flag stops injection. Run `node --test tests/opencode-v2-plugin.mjs` and expect FAIL before adding the plugin.

  ```js
  import test from 'node:test';
  import assert from 'node:assert/strict';
  import { mkdtempSync, mkdirSync, writeFileSync, rmSync, unlinkSync } from 'node:fs';
  import { tmpdir } from 'node:os';
  import { join } from 'node:path';
  import plugin from '../.config/opencode/i-have-adhd/index.mjs';

  test('the flag controls system injection', async () => {
    const dir = mkdtempSync(join(tmpdir(), 'opencode-adhd-'));
    const original = { HOME: process.env.HOME, XDG_CONFIG_HOME: process.env.XDG_CONFIG_HOME };
    try {
      process.env.HOME = dir;
      process.env.XDG_CONFIG_HOME = join(dir, '.config');
      const configDir = join(process.env.XDG_CONFIG_HOME, 'opencode');
      const skillDir = join(dir, '.agents', 'skills', 'i-have-adhd');
      mkdirSync(configDir, { recursive: true });
      mkdirSync(skillDir, { recursive: true });
      writeFileSync(join(skillDir, 'SKILL.md'), '---\nname: i-have-adhd\n---\nDo the next step.\n');
      let hook;
      await plugin.setup({ session: { hook: async (name, callback) => { assert.equal(name, 'context'); hook = callback; } } });
      const off = { system: [] };
      await hook(off);
      assert.equal(off.system.length, 0);
      const flag = join(configDir, '.i-have-adhd-always');
      writeFileSync(flag, '');
      const on = { system: [] };
      await hook(on);
      assert.match(on.system[0].text, /Do the next step/);
      assert.doesNotMatch(on.system[0].text, /name: i-have-adhd/);
      unlinkSync(flag);
      const again = { system: [] };
      await hook(again);
      assert.equal(again.system.length, 0);
    } finally {
      if (original.HOME === undefined) delete process.env.HOME; else process.env.HOME = original.HOME;
      if (original.XDG_CONFIG_HOME === undefined) delete process.env.XDG_CONFIG_HOME; else process.env.XDG_CONFIG_HOME = original.XDG_CONFIG_HOME;
      rmSync(dir, { recursive: true, force: true });
    }
  });
  ```
- [ ] **Step 2: Add the smallest V2 plugin.** Define `id: 'i-have-adhd'`, `setup(ctx)`, and a `context` hook; check the flag under `${XDG_CONFIG_HOME:-$HOME/.config}/opencode`, read `$HOME/.agents/skills/i-have-adhd/SKILL.md` only when enabled, strip leading frontmatter and trailing blank lines, append `{ type: 'text', text: header + '\n\n' + body }` to `event.system`. Report a missing skill file rather than silently ignoring an enabled flag. Register by the `./i-have-adhd` config entry; keep Herdr's managed `plugins/` directory separate.

  ```js
  import { existsSync, readFileSync } from 'node:fs';
  import { join } from 'node:path';
  export default {
    id: 'i-have-adhd',
    async setup(ctx) {
      await ctx.session.hook('context', (event) => {
        const home = process.env.HOME;
        const flag = join(process.env.XDG_CONFIG_HOME || join(home, '.config'), 'opencode', '.i-have-adhd-always');
        if (!existsSync(flag)) return;
        const body = readFileSync(join(home, '.agents/skills/i-have-adhd/SKILL.md'), 'utf8')
          .replace(/^---[^\S\r\n]*\r?\n[\s\S]*?\r?\n---[^\S\r\n]*(?:\r?\n|$)/, '')
          .replace(/(?:\r?\n)+$/, '');
        event.system.push({ type: 'text', text: `ADHD MODE ACTIVE (always-on).\n\n${body}` });
      });
    },
  };
  ```
- [ ] **Step 3: Replace the remaining V1 files.** Add a native `commands/i-have-adhd.md` with `description` and the existing command body. Write `cli.json` with the existing `$schema`, `diffs.wrap: word`, `session.sidebar: auto`, `session.scrollbar: false`, `session.thinking: hide`, `animations: false`, and `theme: {name: catppuccin, mode: dark}`. Delete the obsolete repo `tui.json` and unused V1 plugin dependency package and lock only after confirming that nothing in this repo imports `@opencode-ai/plugin`. Update README installation paths, i-have-adhd skill installation, and live-file backup instructions. Update theme-switch reference from `tui.json.theme` to `cli.json.theme.mode`, leaving unrelated theme changes untouched.

  ```json
  {
    "$schema": "https://opencode.ai/v2/cli.json",
    "theme": { "name": "catppuccin", "mode": "dark" },
    "diffs": { "wrap": "word" },
    "session": { "sidebar": "auto", "scrollbar": false, "thinking": "hide" },
    "animations": false
  }
  ```

  ```md
  ---
  description: Shape output for a reader with ADHD for the rest of this session
  ---
  Use the `i-have-adhd` skill and apply its ruleset to every response for the rest of this session: lead with the next action, number multi-step work, restate state across turns, suppress tangents, give concrete time estimates, and make wins visible. These rules persist until I say "stop adhd mode" or "normal mode".
  ```
- [ ] **Step 4: Verify Task 2.** Run `node --test tests/opencode-v2-plugin.mjs`, `sh tests/opencode-v2-config.sh`, `jq . .config/opencode/cli.json`, `git diff --check`, and inspect the diff. Because the V1 package is removed rather than upgraded, there is no dependency for `bun install` to resolve; confirm the absence of the old import and lockfile.

## Task 3: Safe live cutover and runtime checks

**Files:** Back up and replace only `~/.config/opencode/cli.json`; remove the old `tui.json` symlink and old `package.json`/`bun.lock` symlinks; install new `agents/` and `i-have-adhd/` symlinks alongside the existing `commands/` symlink. Update the Herdr-managed OpenCode integration using its own installer. After checking that nothing references it, remove only `~/.config/opencode/vendor/i-have-adhd` if it is still a clean clone.

**Interfaces:** Global V2 configuration remains symlinked to this checkout; the saved `cli.json` backup is retained for rollback. The Herdr installer may add its V2 TUI plugin to the symlinked `cli.json` without replacing other settings.

- [ ] **Step 1: Capture the live state.** Check `git status --short`, `readlink` on each existing symlink, `herdr integration status` for OpenCode, `git -C ~/.config/opencode/vendor/i-have-adhd status --short`, and compare the live `cli.json` with the new repo file. Back up the live `cli.json` to a distinct file before replacing it; never overwrite a pre-existing backup.

  ```sh
  git status --short
  ls -l ~/.config/opencode/{cli.json,tui.json,opencode.json,commands,plugins}
  herdr integration status
  git -C ~/.config/opencode/vendor/i-have-adhd status --short
  # バックアップ名は既存ファイルと衝突しないものを選び、cp -n で保存する。
  ```
- [ ] **Step 2: Switch only the identified links.** Add `agents` and `i-have-adhd` symlinks; switch `cli.json` to the repo file; unlink the legacy `tui.json`, `package.json`, and `bun.lock` symlinks after checking their targets. Do not remove the external vendor clone until the native skill, command, and hook are verified.

  ```sh
  # 実行時には各リンクが予想した repo 内のパスを指すことを readlink で確認する。
  REPO=$(pwd)
  ln -s "$REPO/.config/opencode/agents" ~/.config/opencode/agents
  ln -s "$REPO/.config/opencode/i-have-adhd" ~/.config/opencode/i-have-adhd
  # 既存 cli.json は保存した後で、新しい symlink を作る。
  ln -s "$REPO/.config/opencode/cli.json" ~/.config/opencode/cli.json
  ```
- [ ] **Step 3: Reinstall the managed integration.** Run `herdr integration install opencode`; check `herdr integration status` reports current for OpenCode and that the installer preserved `cli.json`'s theme/diffs/session/animations. Check no V1 plugin entry is loaded and the new V2 plugin is active. If the installer fails, leave the backup intact and report the error rather than resetting unrelated files.
- [ ] **Step 4: Verify and report.** Run the two tests, `opencode debug agents`, `opencode plugin list`, `opencode mcp list`, and `git diff --check`; inspect `git diff --stat` and `git status --short`. Validate that the requested agent IDs and the `i-have-adhd` command are listed. If live validation and references show the old vendor checkout is unnecessary and clean, remove that one checkout; do not touch other vendor paths. Note untestable provider request options, LSP, authentication, and any TUI checks that require user interaction.

## Implementation Log

## Review Findings

### Reviewer Raw Findings

### Orchestrator Adjudication

## Deviations from Plan

## Open Questions
