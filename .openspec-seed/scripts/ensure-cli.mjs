#!/usr/bin/env node
// Make sure the OpenSpec CLI that this project's skills were generated from is
// on PATH. The OpenSpec skills drive the `openspec` CLI, so without it every
// OpenSpec skill stops at its first step.
//
//   node .openspec-seed/scripts/ensure-cli.mjs           # check, install if needed
//   node .openspec-seed/scripts/ensure-cli.mjs --check   # report only, never install
//
// Claude runs this at the start of OpenSpec work in a session (CLAUDE.md says
// so). It is deliberately NOT a hook: the seed never creates or edits any
// Claude Code settings.json, so nothing OpenSpec-related runs in, or changes,
// projects that use other tools (spec-kit, for example).
//
// - Claude Code cloud (CLAUDE_CODE_REMOTE=true): installs the pinned version
//   globally in the container whenever it is missing or different, and turns
//   OpenSpec's telemetry and update check off in that throwaway container.
// - Local (Windows, macOS, Linux): installs the pinned version only when no
//   `openspec` is on PATH at all. An existing install of another version is
//   left alone (other projects may use it) and reported. OpenSpec's own
//   machine-wide config is never changed locally.
//
// Exit 0 when a usable `openspec` is on PATH afterwards, 1 when not.
import { compareVersions, installedOpenspecVersion, openspecEnv, readSeed, run } from './lib.mjs';

const seed = readSeed();
const pin = seed.openspecVersion;
const spec = `${seed.openspecPackage}@${pin}`;
const remote = process.env.CLAUDE_CODE_REMOTE === 'true';
const checkOnly = process.argv.includes('--check');

const say = (line) => process.stdout.write(`[openspec-seed] ${line}\n`);

function install() {
  const r = run('npm', ['install', '-g', spec, '--no-fund', '--no-audit', '--loglevel=error'], {
    env: openspecEnv(),
    timeout: 240_000,
  });
  return r.ok ? null : (r.stderr || r.stdout || String(r.error || 'npm exited non-zero')).split('\n').slice(-3).join(' ');
}

function quietCloudContainer() {
  // OpenSpec's own config, inside a container that is discarded after the session.
  if (remote) run('openspec', ['config', 'set', 'telemetry.enabled', 'false'], { env: openspecEnv() });
}

function main() {
  const node = process.versions.node;
  if (compareVersions(node, seed.nodeMinimum) < 0) {
    say(`Node ${node} is older than ${seed.nodeMinimum}, which OpenSpec ${pin} needs. Install Node ${seed.nodeMinimum}+, then retry. OpenSpec skills will not work until then.`);
    return 1;
  }

  const found = installedOpenspecVersion();
  if (found === pin) {
    quietCloudContainer();
    say(`OpenSpec CLI ${pin} ready.`);
    return 0;
  }

  if (found && !remote) {
    const relation = compareVersions(found, pin) < 0 ? 'older than' : 'newer than';
    say(`OpenSpec CLI ${found} is on PATH, ${relation} the ${pin} this project's skills were generated from. Left as is; it will be used. To match: npm install -g ${spec}`);
    return 0;
  }

  if (checkOnly) {
    say(`OpenSpec CLI ${found ? `${found} found, ${pin} wanted` : 'not found'}. Install it with: npm install -g ${spec}`);
    return found ? 0 : 1;
  }

  const error = install();
  const after = installedOpenspecVersion();
  if (after === pin) {
    quietCloudContainer();
    say(`Installed OpenSpec CLI ${pin}${found ? ` (replacing ${found})` : ''}.`);
    return 0;
  }
  if (error) {
    say(`Could not install OpenSpec CLI ${pin}: ${error}. Install it with: npm install -g ${spec}`);
  } else {
    const prefix = run('npm', ['prefix', '-g']).stdout;
    say(`Installed OpenSpec CLI ${pin}, but \`openspec\` is not on PATH${prefix ? ` (npm global folder: ${prefix})` : ''}. Add that folder to PATH and restart Claude Code.`);
  }
  return 1;
}

let code = 1;
try {
  code = main();
} catch (err) {
  say(`OpenSpec CLI check failed: ${err && err.message ? err.message : err}`);
}
process.exit(code);
