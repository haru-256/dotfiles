import test from 'node:test';
import assert from 'node:assert/strict';
import { mkdtempSync, mkdirSync, writeFileSync, rmSync, unlinkSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';

test('i-have-adhd flag controls the V2 system hook', async () => {
  const home = mkdtempSync(join(tmpdir(), 'opencode-adhd-'));
  const savedHome = process.env.HOME;
  const savedXdg = process.env.XDG_CONFIG_HOME;

  try {
    process.env.HOME = home;
    process.env.XDG_CONFIG_HOME = join(home, '.config');
    const configDir = join(process.env.XDG_CONFIG_HOME, 'opencode');
    const skillDir = join(home, '.agents', 'skills', 'i-have-adhd');
    mkdirSync(configDir, { recursive: true });
    mkdirSync(skillDir, { recursive: true });
    const skillFile = join(skillDir, 'SKILL.md');
    writeFileSync(skillFile, '---\nname: i-have-adhd\ndescription: test\n---\nTake one next step.\n');

    const { default: plugin } = await import('../.config/opencode/i-have-adhd/index.mjs');
    let hook;
    await plugin.setup({ session: { hook: async (name, callback) => {
      assert.equal(name, 'context');
      hook = callback;
    } } });

    const disabled = { system: [] };
    await hook(disabled);
    assert.deepEqual(disabled.system, []);

    const flag = join(configDir, '.i-have-adhd-always');
    writeFileSync(flag, '');
    const enabled = { system: [] };
    await hook(enabled);
    assert.equal(enabled.system.length, 1);
    assert.equal(enabled.system[0].type, 'text');
    assert.match(enabled.system[0].text, /ADHD MODE ACTIVE/);
    assert.match(enabled.system[0].text, /Take one next step\.$/);
    assert.doesNotMatch(enabled.system[0].text, /name: i-have-adhd/);

    unlinkSync(flag);
    const disabledAgain = { system: [] };
    await hook(disabledAgain);
    assert.deepEqual(disabledAgain.system, []);

    writeFileSync(flag, '');
    unlinkSync(skillFile);
    const nativeSkillDir = join(configDir, 'skills', 'i-have-adhd');
    mkdirSync(nativeSkillDir, { recursive: true });
    const nativeSkillFile = join(nativeSkillDir, 'SKILL.md');
    writeFileSync(nativeSkillFile, '---\nname: i-have-adhd\n---\nUse the OpenCode skill.\n');
    const native = { system: [] };
    await hook(native);
    assert.match(native.system[0].text, /Use the OpenCode skill\.$/);

    unlinkSync(nativeSkillFile);
    await assert.rejects(async () => hook({ system: [] }), /ENOENT/);
  } finally {
    if (savedHome === undefined) delete process.env.HOME;
    else process.env.HOME = savedHome;
    if (savedXdg === undefined) delete process.env.XDG_CONFIG_HOME;
    else process.env.XDG_CONFIG_HOME = savedXdg;
    rmSync(home, { recursive: true, force: true });
  }
});
