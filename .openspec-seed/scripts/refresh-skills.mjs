#!/usr/bin/env node
// Regenerate this project's OpenSpec skills from the pinned OpenSpec release.
//
//   node .openspec-seed/scripts/refresh-skills.mjs              # use the version in seed.json
//   node .openspec-seed/scripts/refresh-skills.mjs --version 2.3.0   # move the pin, then refresh
//   node .openspec-seed/scripts/refresh-skills.mjs --dry-run    # show what would change
//
// How: runs `openspec init --scope project --tools claude` with the seed's
// workflow list in a throwaway folder, under a throwaway HOME, so the user's
// real OpenSpec config, global skills and known-project list are never touched.
// Then it copies the generated skills into this project as plain files (no
// symlinks, so Windows checkouts work) in both places OpenSpec keeps them:
//   .agents/skills/openspec*/   OpenSpec's own copy, which `openspec update` checks
//   .claude/skills/openspec*/   the copy Claude Code loads
// Only folders named `openspec` or `openspec-*` are replaced. Other skills
// (yours, or another SDD kit's) are never touched. openspec/ is never touched.
import { cpSync, existsSync, mkdirSync, mkdtempSync, readdirSync, readFileSync, rmSync, statSync, writeFileSync } from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { expectedSkillNames, openspecEnv, projectRoot, readSeed, run } from './lib.mjs';

const args = process.argv.slice(2);
const dryRun = args.includes('--dry-run');
const vIdx = args.indexOf('--version');
const newVersion = vIdx >= 0 ? args[vIdx + 1] : undefined;
if (vIdx >= 0 && !/^\d+\.\d+\.\d+([-+][\w.]+)?$/.test(newVersion || '')) {
  console.error('--version needs an exact version such as 2.3.0');
  process.exit(2);
}

const root = projectRoot();
const seedPath = path.join(root, '.openspec-seed', 'seed.json');
const seed = readSeed(root);
if (newVersion) seed.openspecVersion = newVersion;
const spec = `${seed.openspecPackage}@${seed.openspecVersion}`;

const tmp = mkdtempSync(path.join(os.tmpdir(), 'openspec-seed-'));
const home = path.join(tmp, 'home');
const work = path.join(tmp, 'project');
for (const d of [home, work, path.join(home, 'AppData', 'Roaming'), path.join(home, 'AppData', 'Local')]) mkdirSync(d, { recursive: true });

// Every place OpenSpec looks for global state points into the throwaway HOME.
const env = openspecEnv({
  HOME: home,
  USERPROFILE: home,
  APPDATA: path.join(home, 'AppData', 'Roaming'),
  LOCALAPPDATA: path.join(home, 'AppData', 'Local'),
  XDG_CONFIG_HOME: path.join(home, '.config'),
  XDG_DATA_HOME: path.join(home, '.local', 'share'),
  XDG_STATE_HOME: path.join(home, '.local', 'state'),
  // npm itself still uses the real cache, so a repeat run needs no download.
  npm_config_cache: process.env.npm_config_cache || path.join(os.homedir(), '.npm'),
});

function openspec(cliArgs, cwd = work) {
  const r = run('npx', ['--yes', spec, ...cliArgs], { cwd, env, timeout: 300_000 });
  if (!r.ok) {
    console.error(`openspec ${cliArgs.join(' ')} failed:\n${r.stderr || r.stdout || r.error}`);
    rmSync(tmp, { recursive: true, force: true });
    process.exit(1);
  }
  return r.stdout;
}

console.log(`Generating skills with ${spec} (workflows: ${seed.workflows.join(', ')})`);
// The workflow list goes in the throwaway global config (XDG_CONFIG_HOME wins on
// every platform). Written directly rather than via `openspec config set`, so no
// JSON has to survive Windows shell quoting.
const configDir = path.join(env.XDG_CONFIG_HOME, 'openspec');
mkdirSync(configDir, { recursive: true });
writeFileSync(path.join(configDir, 'config.json'), JSON.stringify({ featureFlags: {}, profile: 'custom', workflows: seed.workflows }, null, 2));
openspec(['init', '--scope', 'project', '--tools', seed.tools.join(','), '--no-copilot-cloud', '--no-animation', '.']);

const generated = path.join(work, '.agents', 'skills');
const names = readdirSync(generated).filter((n) => n === 'openspec' || n.startsWith('openspec-')).sort();
const expected = expectedSkillNames(seed);
const missing = expected.filter((n) => !names.includes(n));
if (missing.length) console.warn(`Warning: ${spec} did not generate: ${missing.join(', ')}`);

function listFiles(dir, base = dir) {
  if (!existsSync(dir)) return [];
  return readdirSync(dir).flatMap((n) => {
    const p = path.join(dir, n);
    return statSync(p).isDirectory() ? listFiles(p, base) : [path.relative(base, p)];
  });
}

const changes = [];
for (const target of ['.agents/skills', '.claude/skills']) {
  const targetDir = path.join(root, target);
  const existing = existsSync(targetDir)
    ? readdirSync(targetDir).filter((n) => n === 'openspec' || n.startsWith('openspec-'))
    : [];
  for (const name of existing.filter((n) => !names.includes(n))) changes.push(`remove ${target}/${name}/`);
  for (const name of names) {
    const src = path.join(generated, name);
    const dst = path.join(targetDir, name);
    const srcFiles = listFiles(src);
    let same = false;
    try {
      const dstFiles = statSync(dst).isDirectory() ? listFiles(dst) : [];
      same = dstFiles.length === srcFiles.length && srcFiles.every((f) =>
        dstFiles.includes(f) && readFileSync(path.join(src, f), 'utf8') === readFileSync(path.join(dst, f), 'utf8').replace(/\r\n/g, '\n'));
    } catch { same = false; }
    if (!same) changes.push(`${existing.includes(name) ? 'update' : 'add'} ${target}/${name}/`);
  }
  if (dryRun) continue;
  mkdirSync(targetDir, { recursive: true });
  for (const name of existing) rmSync(path.join(targetDir, name), { recursive: true, force: true });
  // rmSync above removes a link or a link-stub text file as well as a folder.
  for (const name of names) cpSync(path.join(generated, name), path.join(targetDir, name), { recursive: true, dereference: true });
}

// OpenSpec's list of the tools set up in this project.
const markerSrc = path.join(generated, '.openspec-target');
const markerDst = path.join(root, '.agents', 'skills', '.openspec-target');
if (existsSync(markerSrc)) {
  const want = readFileSync(markerSrc, 'utf8');
  const have = existsSync(markerDst) ? readFileSync(markerDst, 'utf8').replace(/\r\n/g, '\n') : null;
  if (want !== have) {
    changes.push(`${have === null ? 'add' : 'update'} .agents/skills/.openspec-target`);
    if (!dryRun) writeFileSync(markerDst, want);
  }
}

if (newVersion && !dryRun) {
  writeFileSync(seedPath, `${JSON.stringify(seed, null, 2)}\n`);
  changes.push(`pin .openspec-seed/seed.json to ${seed.openspecVersion}`);
}

rmSync(tmp, { recursive: true, force: true });
console.log(changes.length ? `${dryRun ? 'Would change' : 'Changed'}:\n  ${changes.join('\n  ')}` : 'Skills already match the pinned release. Nothing changed.');
