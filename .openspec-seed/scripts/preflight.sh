#!/usr/bin/env bash
# preflight.sh: where OpenSpec stands in this repo, and the mechanical part of
# VALIDATE. Read-only: never writes a file, never touches git, needs no CLI.
# Runs in Git Bash on Windows, and on Linux/macOS (bash + awk + grep + sed).
#
# Usage:
#   preflight.sh            config, separation checks, specs, every change with
#                           its next step, structural check of all specs/deltas
#   preflight.sh <change>   one change in detail: artifact status, tasks, and the
#                           structural VALIDATE checks (marked † in CLAUDE.md)
#
# Exit status: 0 = no structural errors; 1 = errors found; 2 = change not found.

set -u
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT" || exit 2
AWK_PARSER="$ROOT/.openspec-seed/scripts/parse-spec.awk"
OS="openspec"
ERRORS=0
WARNINGS=0

err()  { ERRORS=$((ERRORS + 1));   printf '  ERROR %s\n' "$*"; }
warn() { WARNINGS=$((WARNINGS + 1)); printf '  WARN  %s\n' "$*"; }
ok()   { printf '  ok    %s\n' "$*"; }
info() { printf '        %s\n' "$*"; }

parse() { awk -f "$AWK_PARSER" "$1"; }
norm()  { printf '%s' "$1" | tr -s ' \t' '  ' | sed 's/^ //; s/ $//'; }
lower() { printf '%s' "$1" | tr '[:upper:]' '[:lower:]' | tr -d ' \t'; }

# Task counts for a tasks.md: prints "done total".
task_counts() {
  local f="$1"
  [ -f "$f" ] || { echo "0 0"; return; }
  local total done
  total=$(grep -cE '^[[:space:]]*[-*][[:space:]]+\[[^]]*\]' "$f")
  done=$(grep -cE '^[[:space:]]*[-*][[:space:]]+\[[[:space:]]*[xX][[:space:]]*\]' "$f")
  echo "$done $total"
}

skip_specs() { grep -qE '^skip_specs:[[:space:]]*true[[:space:]]*$' "$1/.openspec.yaml" 2>/dev/null; }

# Structural rules for one parsed spec file. $2 = "main" or "delta".
check_spec_file() {
  local file="$1" kind="$2" rec line a b c d e f g h
  local nreq=0 has_purpose=0 has_reqs=0 nsections=0
  while IFS=$'\t' read -r rec line a b c d e f g h; do
    case "$rec" in
      ERR)  err "$file:$line: $a" ;;
      WARN) warn "$file:$line: $a" ;;
      SECTION)
        nsections=$((nsections + 1))
        case "$a" in
          Purpose) has_purpose=1 ;;
          Requirements) [ "$kind" = main ] && has_reqs=1 || err "$file:$line: \"## Requirements\" belongs in a main spec; a delta uses ## ADDED/MODIFIED/REMOVED/RENAMED Requirements" ;;
          "ADDED Requirements"|"MODIFIED Requirements"|"REMOVED Requirements"|"RENAMED Requirements")
            [ "$kind" = delta ] || err "$file:$line: \"## $a\" belongs in a delta spec, not a main spec" ;;
          *) [ "$kind" = delta ] && err "$file:$line: unexpected section \"## $a\" (allowed: Purpose, ADDED/MODIFIED/REMOVED/RENAMED Requirements)" ;;
        esac ;;
      PURPOSE)
        if [ "$c" = 1 ]; then warn "$file:$line: Purpose is still a placeholder (TBD); write what this capability is for"
        elif [ "$a" -lt 50 ]; then warn "$file:$line: Purpose is under 50 characters"; fi ;;
      REQ)
        # a=section b=name c=shall d=scenarios e=desclen f=reason g=migration h=weak
        nreq=$((nreq + 1))
        case "$a" in
          "REMOVED Requirements")
            { [ "$f" = 1 ] && [ "$g" = 1 ]; } || err "$file:$line: REMOVED \"$b\" needs **Reason** and **Migration**" ;;
          *)
            [ "$c" = 1 ] || err "$file:$line: requirement \"$b\" must contain SHALL or MUST in its description"
            [ "$d" -gt 0 ] || err "$file:$line: requirement \"$b\" has no \"#### Scenario:\""
            [ "$h" -gt 0 ] && warn "$file:$line: requirement \"$b\": $h scenario(s) without a WHEN/GIVEN and a THEN step"
            if [ "$e" -gt 500 ] && [ "$a" != "MODIFIED Requirements" ]; then
              warn "$file:$line: requirement \"$b\" description is $e characters (over 500)"
            fi ;;
        esac ;;
      RENAME) nreq=$((nreq + 1)) ;;
    esac
  done < <(parse "$file")
  if [ "$kind" = main ]; then
    [ "$has_purpose" = 1 ] || err "$file: missing \"## Purpose\""
    [ "$has_reqs" = 1 ] || err "$file: missing \"## Requirements\""
    [ "$nreq" -gt 0 ] || err "$file: no requirements"
  else
    [ "$nreq" -gt 0 ] || err "$file: no requirement under ADDED/MODIFIED/REMOVED/RENAMED Requirements"
  fi
}

# Duplicate names within a delta, and checks against the main spec it targets.
check_delta_against_main() {
  local delta="$1" cap="$2" main="$OS/specs/$2/spec.md"
  local tmp; tmp=$(parse "$delta")
  local dups
  dups=$(printf '%s\n' "$tmp" | awk -F'\t' '$1=="REQ"{print $3"\t"$4}' | sort | uniq -d | cut -f2)
  if [ -n "$dups" ]; then while IFS= read -r n; do err "$delta: \"$n\" appears twice in one section"; done <<< "$dups"; fi
  dups=$(printf '%s\n' "$tmp" | awk -F'\t' '$1=="REQ"{print $4}' | sort | uniq -d)
  if [ -n "$dups" ]; then while IFS= read -r n; do err "$delta: \"$n\" appears in more than one section"; done <<< "$dups"; fi

  if [ ! -f "$main" ]; then
    while IFS= read -r n; do
      [ -n "$n" ] && err "$delta: MODIFIED \"$n\" but $main does not exist (a new capability takes ADDED only)"
    done < <(printf '%s\n' "$tmp" | awk -F'\t' '$1=="REQ" && ($3=="MODIFIED Requirements"){print $4}')
    printf '%s\n' "$tmp" | grep -q '^RENAME' && err "$delta: RENAMED but $main does not exist (a new capability takes ADDED only)"
    printf '%s\n' "$tmp" | grep -q $'^SECTION\t[0-9]*\tPurpose$' || warn "$delta: new capability without \"## Purpose\"; archive would leave a TBD placeholder"
    return
  fi
  local mainparsed; mainparsed=$(parse "$main")
  local mainnames; mainnames=$(printf '%s\n' "$mainparsed" | awk -F'\t' '$1=="REQ"{print $4}')
  has_main() { printf '%s\n' "$mainnames" | grep -qxF -- "$1"; }
  near_main() {
    local want; want=$(lower "$1")
    printf '%s\n' "$mainnames" | while IFS= read -r m; do [ "$(lower "$m")" = "$want" ] && printf '%s' "$m" && break; done
  }
  # MODIFIED / REMOVED targets must exist.
  while IFS=$'\t' read -r sec n; do
    if ! has_main "$n"; then
      local near; near=$(near_main "$n")
      if [ "$sec" = "REMOVED Requirements" ] && [ -z "$near" ]; then
        warn "$delta: REMOVED \"$n\" is not in $main (treated as already removed)"
      else
        err "$delta: ${sec%% *} \"$n\" not found in $main${near:+ (did you mean \"$near\"?)}"
      fi
    fi
  done < <(printf '%s\n' "$tmp" | awk -F'\t' '$1=="REQ" && ($3=="MODIFIED Requirements" || $3=="REMOVED Requirements"){print $3"\t"$4}')
  # RENAMED: FROM must exist, TO must not.
  while IFS=$'\t' read -r from to; do
    has_main "$from" || err "$delta: RENAMED FROM \"$from\" not found in $main"
    has_main "$to" && err "$delta: RENAMED TO \"$to\" already exists in $main"
  done < <(printf '%s\n' "$tmp" | awk -F'\t' '$1=="RENAME"{print $3"\t"$4}')
  # ADDED must not already exist (identical blocks are fine: already synced).
  while IFS= read -r n; do
    has_main "$n" && warn "$delta: ADDED \"$n\" already exists in $main (fine only if the blocks are identical, i.e. already synced)"
  done < <(printf '%s\n' "$tmp" | awk -F'\t' '$1=="REQ" && $3=="ADDED Requirements"{print $4}')
  # MODIFIED must keep every existing scenario.
  while IFS= read -r n; do
    has_main "$n" || continue
    local missing
    missing=$(comm -23 \
      <(printf '%s\n' "$mainparsed" | awk -F'\t' -v r="$n" '$1=="SCEN" && $4==r{print $5}' | sort -u) \
      <(printf '%s\n' "$tmp" | awk -F'\t' -v r="$n" '$1=="SCEN" && $4==r{print $5}' | sort -u))
    [ -n "$missing" ] && err "$delta: MODIFIED \"$n\" drops existing scenario(s): $(printf '%s' "$missing" | tr '\n' ',' | sed 's/,$//; s/,/, /g')"
  done < <(printf '%s\n' "$tmp" | awk -F'\t' '$1=="REQ" && $3=="MODIFIED Requirements"{print $4}')
}

check_tasks_file() {
  local f="$1"
  [ -f "$f" ] || return
  while IFS= read -r l; do
    [ -n "$l" ] && warn "$f:${l%%:*}: task line is not \"- [ ] N.M description\""
  done < <(grep -nE '^[[:space:]]*[-*][[:space:]]+\[' "$f" | grep -vE '^[0-9]+:[[:space:]]*- \[[ xX]\] [0-9]+\.[0-9]+ ')
}

proposal_checks() {
  local p="$1/proposal.md"
  [ -f "$p" ] || return
  local why what
  why=$(awk '/^## Why[[:space:]]*$/{f=1;next} /^## /{f=0} f' "$p" | grep -v '^[[:space:]]*<!--.*-->[[:space:]]*$' | tr -s ' \n\t' ' ' | sed 's/^ //; s/ $//')
  what=$(awk '/^## What Changes[[:space:]]*$/{f=1;next} /^## /{f=0} f' "$p" | grep -v '^[[:space:]]*<!--.*-->[[:space:]]*$' | tr -d ' \n\t')
  grep -q '^## Why' "$p" || err "$p: missing \"## Why\""
  grep -q '^## What Changes' "$p" || err "$p: missing \"## What Changes\""
  if grep -q '^## Why' "$p"; then
    [ "${#why}" -ge 50 ] || err "$p: \"## Why\" is under 50 characters"
    [ "${#why}" -le 1000 ] || warn "$p: \"## Why\" is over 1000 characters"
  fi
  if grep -q '^## What Changes' "$p" && [ -z "$what" ]; then err "$p: \"## What Changes\" is empty"; fi
}

change_status() {
  # Prints artifact states for change dir $1.
  local d="$1" p=0 s=0 de=0 t=0 sk=0
  [ -f "$d/proposal.md" ] && p=1
  [ -n "$(find "$d/specs" -name '*.md' -type f 2>/dev/null | head -1)" ] && s=1
  skip_specs "$d" && sk=1
  [ -f "$d/design.md" ] && de=1
  [ -f "$d/tasks.md" ] && t=1
  local st_p st_s st_d st_t
  st_p=$([ $p = 1 ] && echo done || echo ready)
  if [ $sk = 1 ]; then st_s=skipped; elif [ $s = 1 ]; then st_s=done; elif [ $p = 1 ]; then st_s=ready; else st_s=blocked; fi
  if [ $de = 1 ]; then st_d=done; elif [ $p = 1 ]; then st_d="ready (conditional)"; else st_d=blocked; fi
  if [ $t = 1 ]; then st_t=done; elif [ "$st_s" = done ] || [ "$st_s" = skipped ]; then st_t=ready; else st_t=blocked; fi
  printf '%s|%s|%s|%s\n' "$st_p" "$st_s" "$st_d" "$st_t"
}

next_step() {
  local d="$1" st done total
  st=$(change_status "$d"); read -r done total <<< "$(task_counts "$d/tasks.md")"
  case "$st" in
    ready*) echo "write the proposal: openspec-continue-change / openspec-ff-change" ;;
    *"|ready|"*|*"|blocked|"*) echo "write the delta specs: openspec-continue-change / openspec-ff-change" ;;
    *"|ready") echo "write tasks (design if needed): openspec-continue-change / openspec-ff-change" ;;
    *)
      if [ "$total" -eq 0 ]; then echo "tasks.md has no tracked tasks: openspec-update-change"
      elif [ "$done" -lt "$total" ]; then echo "implement: openspec-apply-change"
      else echo "all tasks done: openspec-verify-change, then openspec-archive-change"; fi ;;
  esac
}

check_change() {
  local d="$1" name; name=$(basename "$1")
  [ -f "$d/.openspec.yaml" ] || warn "$d: no .openspec.yaml (expected \"schema: spec-driven\" and \"created: YYYY-MM-DD\")"
  proposal_checks "$d"
  local deltas; deltas=$(find "$d/specs" -name 'spec.md' -type f 2>/dev/null | sort)
  local other; other=$(find "$d/specs" -name '*.md' ! -name 'spec.md' -type f 2>/dev/null)
  [ -n "$other" ] && warn "$d/specs: markdown files not named spec.md are ignored by MERGE: $(echo $other)"
  if skip_specs "$d"; then
    [ -n "$deltas" ] && err "$d: skip_specs is true but delta specs exist under specs/"
  elif [ -f "$d/proposal.md" ] && [ -f "$d/tasks.md" ] && [ -z "$deltas" ]; then
    err "$d: no delta spec and no \"skip_specs: true\" in .openspec.yaml"
  fi
  local ndelta=0
  while IFS= read -r f; do
    [ -n "$f" ] || continue
    ndelta=$((ndelta + 1))
    local cap="${f#"$d/specs/"}"; cap="${cap%/spec.md}"
    check_spec_file "$f" delta
    check_delta_against_main "$f" "$cap"
  done <<< "$deltas"
  [ "$ndelta" -gt 10 ] && warn "$d: $ndelta delta specs; consider splitting the change"
  check_tasks_file "$d/tasks.md"
}

separation_checks() {
  echo "Separation from other projects"
  local home="${HOME:-}" hits=""
  for dir in "$home/.claude/skills" "$home/.agents/skills"; do
    [ -d "$dir" ] || continue
    for e in "$dir"/openspec* "$dir"/speckit-*; do [ -e "$e" ] && hits="$hits ${e/#$home/~}"; done
  done
  if [ -d "$home/.claude/commands" ]; then
    for e in "$home/.claude/commands"/opsx* "$home/.claude/commands"/openspec* "$home/.claude/commands"/speckit*; do
      [ -e "$e" ] && hits="$hits ${e/#$home/~}"; done
  fi
  if [ -n "$hits" ]; then
    warn "SDD skills/commands installed machine-wide (Claude Code loads these in EVERY project):"
    for h in $hits; do info "$h"; done
    info "Remove them so each project sees only its own kit (see .openspec-seed/USAGE.md)."
  else ok "no OpenSpec or spec-kit skills/commands in ~/.claude or ~/.agents"; fi
  if [ -f "$home/.claude/CLAUDE.md" ] && grep -qiE 'openspec|opsx|spec-kit|speckit|\.specify/' "$home/.claude/CLAUDE.md"; then
    warn "~/.claude/CLAUDE.md mentions an SDD kit; keep SDD routing in each project's CLAUDE.md"
  fi
  local s found=""
  for s in "$home/.claude/settings.json" "$home/.claude/settings.local.json" ".claude/settings.json" ".claude/settings.local.json"; do
    [ -f "$s" ] && grep -qiE 'openspec|opsx' "$s" && found="$found ${s/#$home/~}"
  done
  if [ -n "$found" ]; then warn "OpenSpec mentioned in Claude Code settings:$found (the seed needs nothing there)"
  else ok "no OpenSpec entries in any Claude Code settings.json"; fi
  local kits=""
  [ -d .specify ] && kits="$kits .specify/"
  ls -d .claude/skills/speckit-* >/dev/null 2>&1 && kits="$kits .claude/skills/speckit-*"
  [ -d .claude/commands/opsx ] && kits="$kits .claude/commands/opsx/"
  ls -d .agents/skills/openspec* >/dev/null 2>&1 && kits="$kits .agents/skills/openspec*(CLI-installed)"
  if [ -n "$kits" ]; then warn "this project also carries:$kits. Use one SDD kit per project."
  else ok "this project carries only the CLI-free OpenSpec skills"; fi
  local missing="" sk
  for sk in openspec openspec-explore openspec-propose openspec-new-change openspec-continue-change openspec-ff-change openspec-update-change openspec-apply-change openspec-verify-change openspec-sync-specs openspec-archive-change openspec-bulk-archive-change openspec-onboard; do
    [ -f ".claude/skills/$sk/SKILL.md" ] || missing="$missing $sk"
  done
  [ -n "$missing" ] && err "missing skills in .claude/skills:$missing"
  if grep -lE 'Bash\(openspec|`openspec (status|instructions|new|archive|list|validate)' .claude/skills/openspec*/SKILL.md >/dev/null 2>&1; then
    warn "some .claude/skills/openspec*/SKILL.md call the openspec CLI (an upstream install over the seed?)"
  fi
  if command -v openspec >/dev/null 2>&1; then info "(an openspec CLI is on PATH; this project doesn't use it)"; fi
}

config_checks() {
  echo "Project config"
  local c="$OS/config.yaml"
  if [ ! -f "$c" ]; then err "$c is missing"; return; fi
  local live; live=$(grep -v '^[[:space:]]*#' "$c")
  local tokens; tokens=$(printf '%s\n' "$live" | grep -oE '\[[A-Z][A-Z0-9_]{2,}\]|<FILL IN[^>]*>' | sort -u | tr '\n' ' ')
  if [ -n "$tokens" ]; then warn "$c still has placeholders: $tokens"
  elif ! printf '%s\n' "$live" | grep -q '^context:'; then warn "$c has no project context yet (required before the first change)"
  else ok "$c has project context and no placeholders"; fi
  printf '%s\n' "$live" | grep -qE '^schema:[[:space:]]*spec-driven' || warn "$c: schema is not spec-driven (the seed's skills implement spec-driven only)"
}

# ---------------------------------------------------------------- main
if [ ! -d "$OS" ]; then echo "No openspec/ folder at $ROOT: OpenSpec is not set up here."; exit 2; fi

if [ $# -ge 1 ]; then
  name="${1%/}"; name="${name##*/}"
  d="$OS/changes/$name"
  if [ ! -d "$d" ] || [ "$name" = archive ]; then
    echo "Change not found: $1"
    echo "Changes:"; for x in "$OS"/changes/*/; do [ -d "$x" ] && [ "$(basename "$x")" != archive ] && echo "  $(basename "$x")"; done
    exit 2
  fi
  echo "Change: $name"
  IFS='|' read -r sp ss sd st <<< "$(change_status "$d")"
  printf '  proposal: %s\n  specs:    %s\n  design:   %s\n  tasks:    %s\n' "$sp" "$ss" "$sd" "$st"
  read -r done total <<< "$(task_counts "$d/tasks.md")"
  echo "  progress: $done/$total tasks done"
  if [ -f "$d/tasks.md" ] && [ "$done" -lt "$total" ]; then
    grep -nE '^[[:space:]]*[-*][[:space:]]+\[' "$d/tasks.md" | grep -vE '\[[[:space:]]*[xX][[:space:]]*\]' | sed 's/^/            line /'
  fi
  echo "  next:     $(next_step "$d")"
  echo
  echo "Structural checks (the † rules of VALIDATE)"
  check_change "$d"
  [ "$ERRORS" -eq 0 ] && [ "$WARNINGS" -eq 0 ] && ok "no structural problems"
  echo
  echo "$ERRORS error(s), $WARNINGS warning(s). Check the remaining VALIDATE rules by reading (CLAUDE.md)."
  [ "$ERRORS" -eq 0 ] || exit 1
  exit 0
fi

echo "OpenSpec (CLI-free seed) at $ROOT"
echo
config_checks
echo
separation_checks
echo
echo "Specs"
nspecs=0
while IFS= read -r f; do
  [ -n "$f" ] || continue
  nspecs=$((nspecs + 1))
  cap="${f#"$OS/specs/"}"; cap="${cap%/spec.md}"
  nreq=$(grep -c '^### Requirement:' "$f")
  info "$cap: $nreq requirement(s)"
done <<< "$(find "$OS/specs" -name spec.md -type f 2>/dev/null | sort)"
[ "$nspecs" -eq 0 ] && info "(none yet; specs appear when the first change is archived)"
echo
echo "Changes"
nchanges=0
for d in "$OS"/changes/*/; do
  d="${d%/}"; [ -d "$d" ] || continue
  [ "$(basename "$d")" = archive ] && continue
  nchanges=$((nchanges + 1))
  read -r done total <<< "$(task_counts "$d/tasks.md")"
  info "$(basename "$d"): tasks $done/$total. Next: $(next_step "$d")"
done
[ "$nchanges" -eq 0 ] && info "(none in progress. Next: /openspec-propose \"<what to build>\", or /openspec-explore first)"
narch=$(find "$OS/changes/archive" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | wc -l | tr -d ' ')
info "($narch archived)"
echo
echo "Structural checks"
before=$((ERRORS + WARNINGS))
while IFS= read -r f; do [ -n "$f" ] && check_spec_file "$f" main; done <<< "$(find "$OS/specs" -name spec.md -type f 2>/dev/null | sort)"
for d in "$OS"/changes/*/; do d="${d%/}"; [ -d "$d" ] && [ "$(basename "$d")" != archive ] && check_change "$d"; done
[ $((ERRORS + WARNINGS)) -eq "$before" ] && ok "all specs and changes pass the structural checks"
echo
echo "$ERRORS error(s), $WARNINGS warning(s)."
[ "$ERRORS" -eq 0 ] || exit 1
exit 0
