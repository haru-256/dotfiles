import { existsSync, readFileSync } from 'node:fs';
import { homedir } from 'node:os';
import { join } from 'node:path';

export default {
  id: 'i-have-adhd',
  async setup(ctx) {
    await ctx.session.hook('context', (event) => {
      const home = process.env.HOME || homedir();
      const configDir = join(process.env.XDG_CONFIG_HOME || join(home, '.config'), 'opencode');
      const flag = join(configDir, '.i-have-adhd-always');
      if (!existsSync(flag)) return;

      const nativeSkill = join(configDir, 'skills', 'i-have-adhd', 'SKILL.md');
      const sharedSkill = join(home, '.agents', 'skills', 'i-have-adhd', 'SKILL.md');
      const body = readFileSync(existsSync(nativeSkill) ? nativeSkill : sharedSkill, 'utf8')
        .replace(/^---[^\S\r\n]*\r?\n[\s\S]*?\r?\n---[^\S\r\n]*(?:\r?\n|$)/, '')
        .replace(/(?:\r?\n)+$/, '');
      const header = 'ADHD MODE ACTIVE (always-on). The ruleset below applies to every response. ' +
        '"stop adhd mode" or "normal mode" turns it off for this session; delete ' + flag + ' to turn always-on off for good.';
      event.system.push({ type: 'text', text: header + '\n\n' + body });
    });
  },
};
