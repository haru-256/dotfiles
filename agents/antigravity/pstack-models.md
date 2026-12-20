# pstack model configuration

Per-role model overrides for pstack skills. Each pstack SKILL.md names its defaults in a Models section; the values here override those defaults. Delete a line to fall back to the skill default. A value of `inherit-parent` or `auto` runs that role on the parent session's model (the `invoke_subagent` call omits `Model`); an alias entry in a panel list still counts toward that panel's fan-out. `session hook: off` stops the Antigravity pstack routing hook from injecting the poteto-mode mandate; any other value, or no line, leaves it on. Setting `PSTACK_SESSION_HOOK=off` in the environment also keeps the hook off when Antigravity passes the variable to its hooks.

feature, refactoring: flash
bug-fix: pro
perf-issue: pro
hillclimb: pro
judgment and prose: pro
strongest judgment: pro
arena runners: pro, flash, flash_lite
arena cross-judge pool: pro, flash, flash_lite
swarm workers: pro
interrogate reviewers: pro, flash, flash_lite
thermos reviewers: pro
no-comments reviewer: pro

session hook: on
