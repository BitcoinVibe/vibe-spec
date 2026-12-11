#!/bin/bash
# check-relnotes-coverage.sh — flag staged candidates missing from the Vibe release notes.
#
# WHY. A candidate can be staged, audited, assembled and published while its entry in
# doc/release-notes.md on the relnotes branch (vibedev/vibe_relnotes-29) is never
# written. Nothing verified coverage, so the omission was caught only by a human
# reading the notes (see PROCESS-IMPROVEMENTS.md §29). This is that coverage check:
# it is wired into spec/triage.sh so a missing entry shows up on every run.
#
# WHAT. For every candidate line in spec/vibe-next-29.spec it derives the release-notes
# reference the line should produce and reports any that are absent from the notes.
#
# SPEC ID vs PR NUMBER (why the id alone is not enough). The spec id is internal
# shorthand and is *not* always the PR number: a line tracks an upstream PR by its
# branch, and the PR number is the number in that ref. E.g. spec line `v2` tracks
# `origin-pull-v/4/head`, i.e. `vibe#4` (not `vibe#2`); `k263` tracks
# `origin-pull-k/263/head` → `knots#263`. Only when no such ref is present does the id
# itself name the PR (`kNNN` → `knots#NNN`, `vNNN` → `vibe#NNN`). A `bare` line is a
# plain upstream PR with no numeric id form and is skipped. Orphan refs in the notes
# (a PR folded into another candidate, e.g. knots#487 inside k481) are fine and are
# never reported: only *expected* refs are checked.
#
# The notes are read from the relnotes branch of the local knots checkout. The script
# NEVER fetches: another process may be using the repo.
#
# Usage:
#   spec/check-relnotes-coverage.sh [-q|--quiet]
#
# Options:
#   -q, --quiet   print only the summary line
#
# Environment:
#   VIBE_KNOTS_DIR   knots checkout holding the refs (default: $HOME/KnotsAI/knots)
#
# Exit: 0 nothing missing; 1 something missing; 2 setup error (missing git/repo/spec).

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
RELNOTES_REF=refs/remotes/vibedev/vibe_relnotes-29

command -v git >/dev/null 2>&1 || { echo "check-relnotes-coverage: git not found" >&2; exit 2; }
[ -f "$SPEC" ] || { echo "check-relnotes-coverage: spec not found: $SPEC" >&2; exit 2; }
git -C "$KNOTS_DIR" rev-parse --git-dir >/dev/null 2>&1 \
	|| { echo "check-relnotes-coverage: not a git checkout: $KNOTS_DIR" >&2; exit 2; }

# Read the notes, preferring the relnotes branch and falling back to the release
# branch, exactly the way the release tail would see them. No fetch.
if ! NOTES=$(git -C "$KNOTS_DIR" show "$RELNOTES_REF:doc/release-notes.md" 2>/dev/null); then
	NOTES=$(git -C "$KNOTS_DIR" show "29.x-vibe:doc/release-notes.md" 2>/dev/null) || {
		echo "check-relnotes-coverage: cannot read doc/release-notes.md from $RELNOTES_REF or 29.x-vibe in $KNOTS_DIR" >&2
		exit 2
	}
fi

# The set of (knots|vibe)#N references present in the notes.
NOTES_REFS=$(printf '%s\n' "$NOTES" | grep -oE '(knots|vibe)#[0-9]+' | sort -u)

# Candidate lines: those beginning with a TAB whose first field is `kNNN`, `vNNN` or
# `bare`. That single test already excludes comments, `(CHECK-LAST)` and `n/a` lines.
# For each, derive the expected ref (branch ref beats the id; see the header).
EXPECTED=$(awk '
	{
		line = $0
		if (line !~ /^\t/) next
		t = line
		sub(/^[\t ]+/, "", t)
		n = split(t, f, /[\t ]+/)
		id = f[1]
		if (id !~ /^([kv][0-9]+|bare)$/) next
		ref = ""
		if (match(line, /origin-pull-v\/[0-9]+\/head/)) {
			s = substr(line, RSTART, RLENGTH)
			if (match(s, /[0-9]+/)) ref = "vibe#" substr(s, RSTART, RLENGTH)
		} else if (match(line, /origin-pull-k\/[0-9]+\/head/)) {
			s = substr(line, RSTART, RLENGTH)
			if (match(s, /[0-9]+/)) ref = "knots#" substr(s, RSTART, RLENGTH)
		} else if (id ~ /^k[0-9]+$/) {
			ref = "knots#" substr(id, 2)
		} else if (id ~ /^v[0-9]+$/) {
			ref = "vibe#" substr(id, 2)
		}
		if (ref == "") next			# bare / unclassifiable
		print id "\t" ref
	}
' "$SPEC" | awk -F'\t' '!seen[$2]++')		# one id per expected ref

missing=0
while IFS=$'\t' read -r id ref; do
	[ -n "$id" ] || continue
	if ! printf '%s\n' "$NOTES_REFS" | grep -qxF "$ref"; then
		missing=$((missing + 1))
		[ "$quiet" = 1 ] || printf '  MISSING: %s (%s)\n' "$id" "$ref"
	fi
done < <(printf '%s\n' "$EXPECTED")

if [ "$missing" -eq 0 ]; then
	printf 'release-notes coverage: OK\n'
	exit 0
fi
printf 'release-notes coverage: %d missing\n' "$missing"
exit 1
