// Shared helpers for the openspec-seed scripts. Node built-ins only, so the
// scripts run the same on Linux (Claude Code cloud), macOS and Windows.
import { spawnSync } from 'node:child_process';
import { existsSync, readFileSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

export const IS_WINDOWS = process.platform === 'win32';

/** The project root: CLAUDE_PROJECT_DIR when Claude Code set it, else two levels above this file. */
export function projectRoot() {
  const fromEnv = process.env.CLAUDE_PROJECT_DIR;
  if (fromEnv && existsSync(path.join(fromEnv, '.openspec-seed', 'seed.json'))) return fromEnv;
  return path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..', '..');
}

/** The pinned settings in .openspec-seed/seed.json. */
export function readSeed(root = projectRoot()) {
  return JSON.parse(readFileSync(path.join(root, '.openspec-seed', 'seed.json'), 'utf8'));
}

/** Environment for every OpenSpec CLI call the seed makes: no telemetry, no update nag, project-scoped skills. */
export function openspecEnv(extra = {}) {
  return {
    ...process.env,
    OPENSPEC_TELEMETRY: '0',
    OPENSPEC_NO_UPDATE_CHECK: '1',
    OPENSPEC_SKILLS_SCOPE: 'project',
    OPENSPEC_NO_ANIMATION: '1',
    NO_COLOR: '1',
    ...extra,
  };
}

/**
 * Run a command and capture its output. On Windows, npm/npx/openspec are .cmd
 * shims, which Node only runs through a shell, so the shell is used there.
 * Callers pass only simple arguments (flags, versions, paths); a path with
 * spaces is wrapped in double quotes, which cmd.exe passes through intact.
 */
export function run(cmd, args = [], options = {}) {
  if (IS_WINDOWS && args.some((a) => /["&|<>^%]/.test(a))) {
    throw new Error(`refusing to pass shell metacharacters through cmd.exe: ${args.join(' ')}`);
  }
  const quoted = IS_WINDOWS ? args.map((a) => (/\s/.test(a) ? `"${a}"` : a)) : args;
  const result = spawnSync(cmd, quoted, {
    encoding: 'utf8',
    shell: IS_WINDOWS,
    stdio: ['ignore', 'pipe', 'pipe'],
    ...options,
  });
  return {
    ok: result.status === 0 && !result.error,
    status: result.status,
    stdout: (result.stdout || '').trim(),
    stderr: (result.stderr || '').trim(),
    error: result.error,
  };
}

/** The version of the `openspec` on PATH, or null when there is none. */
export function installedOpenspecVersion() {
  const r = run('openspec', ['--version'], { env: openspecEnv() });
  if (!r.ok) return null;
  const match = r.stdout.match(/\d+\.\d+\.\d+(?:[-+][\w.]+)?/);
  return match ? match[0] : null;
}

/** Compare two x.y.z versions: negative, zero or positive. Pre-release tags are ignored. */
export function compareVersions(a, b) {
  const pa = String(a).split(/[.+-]/).slice(0, 3).map(Number);
  const pb = String(b).split(/[.+-]/).slice(0, 3).map(Number);
  for (let i = 0; i < 3; i++) {
    const d = (pa[i] || 0) - (pb[i] || 0);
    if (d !== 0) return d;
  }
  return 0;
}

/** Skill folder names the pinned workflows install, plus the `openspec` router. */
export const WORKFLOW_SKILLS = {
  propose: 'openspec-propose',
  explore: 'openspec-explore',
  new: 'openspec-new-change',
  continue: 'openspec-continue-change',
  apply: 'openspec-apply-change',
  update: 'openspec-update-change',
  ff: 'openspec-ff-change',
  sync: 'openspec-sync-specs',
  archive: 'openspec-archive-change',
  'bulk-archive': 'openspec-bulk-archive-change',
  verify: 'openspec-verify-change',
  onboard: 'openspec-onboard',
};

export function expectedSkillNames(seed) {
  return ['openspec', ...seed.workflows.map((w) => WORKFLOW_SKILLS[w]).filter(Boolean)].sort();
}
