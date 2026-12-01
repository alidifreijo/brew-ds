#!/usr/bin/env node
// Derives the next semver and a CHANGELOG section from Conventional Commits since the last tag.
// feat → minor, fix/perf → patch, "!" or BREAKING CHANGE → major. Writes CHANGELOG.md with --write.
import { execSync } from 'node:child_process';
import { readFileSync, writeFileSync, existsSync } from 'node:fs';

const sh = c => execSync(c, { encoding: 'utf8' }).trim();
const pkg = JSON.parse(readFileSync('package.json', 'utf8'));
let lastTag = ''; try { lastTag = sh('git describe --tags --abbrev=0 2>/dev/null'); } catch {}
const range = lastTag ? `${lastTag}..HEAD` : 'HEAD';
const log = sh(`git log ${range} --pretty=format:%H%x1f%s%x1f%b%x1e`).split('\x1e').filter(Boolean).map(r => { const [hash, subject, body] = r.split('\x1f'); return { hash: hash.trim().slice(0, 7), subject, body: body ?? '' }; });

const re = /^(\w+)(?:\(([^)]+)\))?(!)?:\s*(.+)$/;
const groups = { major: [], minor: [], patch: [], other: [] };
for (const c of log) {
  const m = c.subject.match(re); if (!m) { groups.other.push(c); continue; }
  const [, type, scope, bang, desc] = m;
  const breaking = !!bang || /BREAKING CHANGE/.test(c.body);
  const e = { ...c, type, scope, desc, breaking };
  if (breaking) groups.major.push(e); else if (type === 'feat') groups.minor.push(e); else if (type === 'fix' || type === 'perf') groups.patch.push(e); else groups.other.push(e);
}
// The last tag wins over package.json, so a forgotten bump cannot produce a wrong number.
const current = lastTag ? lastTag.replace(/^v/, '') : pkg.version;
const [M, m, p] = current.split('.').map(Number);
const next = groups.major.length ? `${M + 1}.0.0` : groups.minor.length ? `${M}.${m + 1}.0` : groups.patch.length ? `${M}.${m}.${p + 1}` : current;
const bump = groups.major.length ? 'MAJOR' : groups.minor.length ? 'MINOR' : groups.patch.length ? 'PATCH' : 'none';

const line = e => `- ${e.scope ? `**${e.scope}:** ` : ''}${e.desc} (${e.hash})`;
let md = `## ${next} — ${new Date().toISOString().slice(0, 10)}\n\n`;
if (groups.major.length) md += `### ⚠ Breaking changes\n${groups.major.map(line).join('\n')}\n\n`;
if (groups.minor.length) md += `### Features\n${groups.minor.map(line).join('\n')}\n\n`;
if (groups.patch.length) md += `### Fixes\n${groups.patch.map(line).join('\n')}\n\n`;
const chores = groups.other.filter(e => e.type);
if (chores.length) md += `### Internal\n${chores.map(line).join('\n')}\n\n`;

console.log(`${current} → ${next}  (${bump} bump, ${log.length} commits since ${lastTag || 'start'})\n`);
console.log(md);
if (process.argv.includes('--write')) {
  const prev = existsSync('CHANGELOG.md') ? readFileSync('CHANGELOG.md', 'utf8').replace(/^# Changelog\n\n/, '') : '';
  writeFileSync('CHANGELOG.md', `# Changelog\n\n${md}${prev}`);
  console.log('CHANGELOG.md written.');
}
