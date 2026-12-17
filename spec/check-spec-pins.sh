#!/bin/bash
# check-spec-pins.sh — flag spec `last=` pins whose upstream ref has moved.
#
# WHY. Every candidate whose upstream head was force-pushed or rebased leaves a
# stale `last=` pin. The assembler's update check turns that into a hard abort
# ("needs updates from upstream"), but nothing noticed it *between* assemblies:
# the upstream monitor (check-pr-updates.pl) follows the Knots *tracking* clone's
# rolling spec, so a candidate that lives only in Vibe's spec — or that the
# tracking spec references by a hash fragment rather than a `kNNN` token — is
# invisible to it. Two such candidates (k342, k481) drifted on 2026-12-03 and
# went unnoticed until a full re-assembly was attempted. This is the direct guard
# the monitor lacks: it compares every pin in Vibe's own spec to the ref the
# assembler would compare it against.
#
# WHAT. For each `last=<sha>` in spec/vibe-next-29.spec it derives the ref the
# assembler checks (mirroring get_latest_upstream in assemble-knots.pl):
#   * a candidate line (`kN`/`vN`) whose PR ref is `origin-pull-{k,v}/N/head`
#     (the derived upstream, always consulted); and
#   * the explicit branch token that follows `last=<sha>`, when present
#     (`origin-pull-*/N/head`, `owner/branch`, `vibedev/branch`).
# Both are compared to the fetched ref in the local knots checkout. A token
# prefixed with `!` means "only this upstream", exactly as in the assembler, so
# the derived PR ref is NOT consulted for that pin (a Vibe-origin PR keeps its
# head one commit ahead of the tree on purpose, see PROCESS-IMPROVEMENTS 33).
# The script
# NEVER fetches: another process may be using the repo, and triage.sh has just
# refreshed the refs. A ref absent locally is skipped (not reported), since the
# update check cannot validate what it cannot resolve either.
#
# Exit: 0 all pins match; 1 drift found; 2 setup error (missing git/repo/spec).
#
# Usage: spec/check-spec-pins.sh [-q|--quiet]
# Environment: VIBE_KNOTS_DIR  knots checkout holding the refs (default: $HOME/KnotsAI/knots)

set -u

quiet=0
while [ $# -gt 0 ]; do
	case "$1" in
		-q|--quiet) quiet=1 ;;
		-h|--help)
			sed -n 's/^# \{0,1\}//p' "$0" | sed -n '1,/^Exit:/p'
			exit 0
			;;
		*) echo "$(basename "$0"): unknown option: $1" >&2; exit 2 ;;
	esac
	shift
done

ROOT=$(cd "$(dirname "$0")/.." && pwd)
SPEC="$ROOT/spec/vibe-next-29.spec"
KNOTS_DIR=${VIBE_KNOTS_DIR:-$HOME/KnotsAI/knots}

command -v git >/dev/null 2>&1 || { echo "check-spec-pins: git not found" >&2; exit 2; }
[ -f "$SPEC" ] || { echo "check-spec-pins: spec not found: $SPEC" >&2; exit 2; }
git -C "$KNOTS_DIR" rev-parse --git-dir >/dev/null 2>&1 \
	|| { echo "check-spec-pins: not a git checkout: $KNOTS_DIR" >&2; exit 2; }

# Emit "line-number<TAB>pin<TAB>ref<TAB>label" for every (pin, ref) the assembler
# would check. `label` is the candidate id when the line opens with one, else the
# literal `(check)` (a `(CHECK-LAST)` or release-tail line).
PAIRS=$(awk '
	{
		line = $0
		if (line ~ /^[ \t]*#/) next
		if (line ~ /^[ \t]*$/) next

		label = "(check)"
		t = line
		sub(/^[\t ]+/, "", t)
		n = split(t, f, /[\t ]+/)
		if (f[1] ~ /^([kv][0-9]+|bare)$/) label = f[1]

		# derived PR ref from a kN/vN id
		derived = ""
		if (f[1] ~ /^k[0-9]+$/)      derived = "origin-pull-k/" substr(f[1], 2) "/head"
		else if (f[1] ~ /^v[0-9]+$/) derived = "origin-pull-v/" substr(f[1], 2) "/head"

		# every last=<sha> [ref]
		s = line
		while (match(s, /last=[0-9a-f]{7,}([ \t]+[^ \t]+)?/)) {
			tok = substr(s, RSTART, RLENGTH)
			sub(/^last=/, "", tok)
			split(tok, g, /[ \t]+/)
			pin = g[1]
			ref = (g[2] != "" ? g[2] : "")
			only = 0
			if (ref ~ /^!/) { only = 1; sub(/^!/, "", ref) }
			if (derived != "" && !only && derived != ref) print NR "\t" pin "\t" derived "\t" label
			if (ref ~ /\//)                      print NR "\t" pin "\t" ref     "\t" label
			s = substr(s, RSTART + RLENGTH)
		}
	}
' "$SPEC" | sort -u)

drift=0
while IFS=$'\t' read -r ln pin ref label; do
	[ -n "${pin:-}" ] || continue
	live=$(git -C "$KNOTS_DIR" rev-parse --verify --quiet "$ref" 2>/dev/null) || continue
	case "$live" in "$pin"*) continue ;; esac		# short-pin prefix match = same commit
	full=$(git -C "$KNOTS_DIR" rev-parse --verify --quiet "$pin" 2>/dev/null || true)
	[ -n "$full" ] && [ "$full" = "$live" ] && continue
	drift=$((drift + 1))
	[ "$quiet" = 1 ] || printf '  DRIFT: %s pinned %s but %s is now %s\n' \
		"$label" "$pin" "$ref" "$(printf '%s' "$live" | cut -c1-12)"
done < <(printf '%s\n' "$PAIRS")

if [ "$drift" -eq 0 ]; then
	printf 'spec pins: OK\n'
	exit 0
fi
printf 'spec pins: %d stale\n' "$drift"
exit 1
