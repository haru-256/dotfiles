#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)

ROOT="$ROOT" bun -e '
import assert from "node:assert/strict";
import { existsSync, readFileSync } from "node:fs";

const root = process.env.ROOT;
const raw = readFileSync(`${root}/.config/opencode/opencode.json`, "utf8");
const config = Bun.JSONC.parse(raw);

assert.equal(config.default_agent, "build");
for (const name of ["plan", "general", "explore", "scout"]) {
  assert.equal(config.agents[name].disabled, true);
}
assert.equal(config.agents.build.model.startsWith("opencode-go/glm-5.3-flash"), true);
assert.deepEqual(Object.keys(config.providers), ["opencode-go"]);
assert.deepEqual(Object.keys(config.providers["opencode-go"].models), ["glm-5.3-flash"]);
const build = config.providers["opencode-go"].models["glm-5.3-flash"].variants
  .find((item) => item.id === "build")?.settings;
assert.equal(build?.reasoningEffort, "high");
for (const name of ["orchestrator", "explorer", "implementer", "reviewer", "oracle"]) {
  assert.equal(raw.includes(name), false);
}
for (const name of ["agent", "permission", "plugin"]) {
  assert.equal(name in config, false);
}
assert.equal(config.mcp.servers.context7.url, "https://mcp.context7.com/mcp");
assert(config.plugins.some((entry) => String(entry).startsWith("superpowers@")));
assert.equal(config.plugins.includes("./i-have-adhd"), true);

const shell = config.permissions.filter((rule) => rule.action === "shell");
const allow = shell.findIndex((rule) => rule.resource === "*" && rule.effect === "allow");
const deny = shell.findIndex((rule) => rule.resource === "rm -rf *" && rule.effect === "deny");
const ask = shell.findIndex((rule) => rule.resource === "sudo *" && rule.effect === "ask");
assert(allow >= 0 && deny > allow && ask > allow);

assert.equal(existsSync(`${root}/.config/opencode/agents`), false);
assert.equal(existsSync(`${root}/.config/opencode/commands/i-have-adhd.md`), true);
'

printf '%s\n' 'PASS: OpenCode V2 config'
