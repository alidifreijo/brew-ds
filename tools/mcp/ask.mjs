#!/usr/bin/env node
// CLI twin of the MCP server, for humans and demos.  npm run ask -- tokens ink
import { loadTokens, findTokens, tokensFor, loadComponents, findComponent, loadRules } from './knowledge.mjs';
const [cmd, ...rest] = process.argv.slice(2);
const arg = rest.join(' ');
const out = v => console.log(typeof v === 'string' ? v : JSON.stringify(v, null, 2));
switch (cmd) {
  case 'tokens': {
    const ts = arg ? findTokens(arg) : loadTokens();
    const cols = Object.keys(ts[0]?.value ?? {});
    out([['token', ...cols].map((c, i) => c.padEnd(i ? 16 : 26)).join(''),
      ...ts.map(t => [t.name.padEnd(26), ...cols.map(c => String(t.value[c]).slice(0, 15).padEnd(16))].join(''))].join('\n'));
    break;
  }
  case 'resolve': { const [brand, theme, viewport, locale] = rest; out(tokensFor({ brand, theme, viewport, locale })); break; }
  case 'components': out(loadComponents().map(c => `${c.name.padEnd(16)} ${(c.level ?? '').padEnd(9)} ${(c.flutter?.status ?? '').padEnd(9)} ${c.purpose.slice(0, 90)}`).join('\n')); break;
  case 'component': { const c = findComponent(arg)[0]; out(c ?? `No component matches "${arg}".`); break; }
  case 'rules': out(loadRules()); break;
  default: out(`usage:
  npm run ask -- tokens [words]                       e.g. tokens radius
  npm run ask -- resolve <brand> <theme> [viewport] [locale]   e.g. resolve rooibos dark desktop ar-rtl
  npm run ask -- components
  npm run ask -- component <name|need>                e.g. component "on/off setting"
  npm run ask -- rules`);
}
