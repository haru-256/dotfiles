#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)

ROOT="$ROOT" bun -e '
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";

const root = process.env.ROOT;
const config = Bun.JSONC.parse(readFileSync(`${root}/agents/opencode/opencode.json`, "utf8"));

assert.equal("default_agent" in config, false);
for (const legacyKey of ["agent", "permission", "plugin"]) {
  assert.equal(legacyKey in config, false);
}

assert.deepEqual(Object.keys(config.agents), ["build"]);
assert.equal(config.agents.build.model, "opencode-go/deepseek-v4.1-flash#max");
assert.equal("openai" in config.providers, false);

const buildVariant = config.providers["opencode-go"].models["deepseek-v4.1-flash"].variants.find(
  (item) => item.id === "max",
);
assert.equal(buildVariant?.settings?.reasoningEffort, "max");

assert.ok(Array.isArray(config.instructions));
assert.ok(config.instructions.includes("~/.config/opencode/pstack-models.md"));

assert.equal(config.mcp.servers.context7.url, "https://mcp.context7.com/mcp");
assert.deepEqual(config.plugins, [
  "superpowers@git+https://github.com/obra/superpowers.git",
  "github:ayghri/i-have-adhd",
  "github:michael-denyer/pstack-claude#main",
]);

const shell = config.permissions.filter((rule) => rule.action === "shell");
const allow = shell.findIndex((rule) => rule.resource === "*" && rule.effect === "allow");
const deny = shell.findIndex((rule) => rule.resource === "rm -rf *" && rule.effect === "deny");
const ask = shell.findIndex((rule) => rule.resource === "sudo *" && rule.effect === "ask");
assert.ok(allow >= 0 && deny > allow && ask > allow);

const cliConfig = JSON.parse(readFileSync(`${root}/agents/opencode/cli.json`, "utf8"));
assert.equal("plugins" in cliConfig, false);
assert.equal(cliConfig.theme?.name, "catppuccin");
assert.equal(cliConfig.theme?.mode, "dark");

const pstackModels = readFileSync(`${root}/agents/opencode/pstack-models.md`, "utf8");
assert.match(pstackModels, /^feature, refactoring: inherit-parent$/m);
assert.match(pstackModels, /^session hook: on$/m);
assert.doesNotMatch(pstackModels, /^default effort:/m);
assert.doesNotMatch(pstackModels, /^[^#\n]+:\s*.*@\w+/m);
'

printf '%s\n' "PASS: OpenCode V2 config"
