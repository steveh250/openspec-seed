#!/usr/bin/env node
// SessionStart hook: make sure the OpenSpec CLI that this project's skills were
// generated from is on PATH. The OpenSpec skills drive the `openspec` CLI, so
// without it every OpenSpec skill stops at its first step.
//
// - Claude Code cloud (CLAUDE_CODE_REMOTE=true): installs the pinned version
//   globally in the container whenever it is missing or different.
// - Local (Windows, macOS, Linux): installs the pinned version only when no
//   `openspec` is on PATH at all. An existing install of another version is
//   left alone (other projects on the machine may use it) and reported.
//   Set OPENSPEC_SEED_AUTO_INSTALL=0 to never install locally.
//
// Whatever this prints on stdout is added to Claude's context, so it stays to
// one or two lines. It always exits 0: a missing CLI must not block a session.
import { compareVersions, installedOpenspecVersion, openspecEnv, readSeed, run } from '../../.openspec-seed/scripts/lib.mjs';

const seed = readSeed();
const pin = seed.openspecVersion;
const spec = `${seed.openspecPackage}@${pin}`;
const remote = process.env.CLAUDE_CODE_REMOTE === 'true';
const autoInstall = remote || process.env.OPENSPEC_SEED_AUTO_INSTALL !== '0';

function say(line) {
  process.stdout.write(`[openspec-seed] ${line}\n`);
}

function install() {
  const r = run('npm', ['install', '-g', spec, '--no-fund', '--no-audit', '--loglevel=error'], {
    env: openspecEnv(),
    timeout: 240_000,
  });
  return r.ok ? null : (r.stderr || r.stdout || String(r.error || 'npm exited non-zero')).split('\n').slice(-3).join(' ');
}

function main() {
  const node = process.versions.node;
  if (compareVersions(node, seed.nodeMinimum) < 0) {
    say(`Node ${node} is older than ${seed.nodeMinimum}, which OpenSpec ${pin} needs. Install Node ${seed.nodeMinimum}+ (or the standalone openspec binary), then restart the session. OpenSpec skills will not work until then.`);
    return;
  }

  const found = installedOpenspecVersion();
  if (found === pin) {
    say(`OpenSpec CLI ${pin} ready.`);
    return;
  }

  if (found && !remote) {
    const relation = compareVersions(found, pin) < 0 ? 'older than' : 'newer than';
    say(`OpenSpec CLI ${found} is on PATH, ${relation} the ${pin} this project's skills were generated from. Left as is. To match: npm install -g ${spec}`);
    return;
  }

  if (!autoInstall) {
    say(`OpenSpec CLI not found and OPENSPEC_SEED_AUTO_INSTALL=0. Install it with: npm install -g ${spec}`);
    return;
  }

  const error = install();
  const after = installedOpenspecVersion();
  if (after === pin) {
    say(`Installed OpenSpec CLI ${pin}${found ? ` (replacing ${found})` : ''}.`);
  } else if (error) {
    say(`Could not install OpenSpec CLI ${pin}: ${error}. OpenSpec skills need it; install it with: npm install -g ${spec}`);
  } else {
    const prefix = run('npm', ['prefix', '-g']).stdout;
    say(`Installed OpenSpec CLI ${pin}, but \`openspec\` is not on PATH${prefix ? ` (npm global folder: ${prefix})` : ''}. Add that folder to PATH and restart the session.`);
  }
}

try {
  main();
} catch (err) {
  say(`OpenSpec CLI check failed: ${err && err.message ? err.message : err}`);
}
process.exit(0);
