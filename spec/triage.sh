#!/bin/sh
# triage.sh — single entry point for Bitcoin Vibe Node inbound monitoring.
#
# It wraps the two existing monitors and prints a compact "action needed"
# report:
#   * check-vibe-activity.sh  — open PRs/issues on BitcoinVibe/bitcoin
#     (the inbound channel), NEW-since-last-scan activity, closed items.
#   * check-pr-updates.pl     — movement of the upstream PRs a spec references.
#   * check-relnotes-coverage.sh — staged candidates missing from the release
#     notes (vibedev/vibe_relnotes-29); best effort, reported as one line.
#   * check-spec-pins.sh — `last=` pins whose upstream ref has moved (the
#     assembly update-check, run *between* assemblies); best effort.
#   * check-new-prs.pl — upstream PR heads that are brand-new or force-pushed.
#     The other monitors only see *referenced* candidates, so a PR nobody has
#     referenced yet (a fresh upstream PR) is invisible until someone looks;
#     this watches the origin-pull-k/*/head refs instead; best effort.
#
# It also refreshes exactly the git refs the spec references (unofficial
# remotes with --no-tags) so the assembly work that follows sees current
# branches. It never pushes, never edits the spec, and never prints token
# values. It is idempotent: running it again is always safe.
#
# Usage:
#   spec/triage.sh [options]
#
# Options:
#   --all              ignore the saved "last seen" state; every open item is
#                      treated as active (passed through to check-vibe-activity)
#   --comments N       trailing comments shown per item (default 3)
#   --no-fetch         do not refresh git refs
#   --fetch-all        refresh *all* remotes instead of only those the spec uses
#   --no-upstream      skip the check-pr-updates (upstream) step
#   --no-newpr         skip the check-new-prs (new/updated PR heads) step
#   --log FILE         also append the timestamped report to FILE
#   --quiet, -q        summary only; omit the raw monitor output
#   -h, --help         this help
#
# Environment overrides:
#   VIBE_KNOTS_DIR     git checkout to run in (default: <spec dir>/../knots)
#   VIBE_SPEC          spec to monitor (default: <spec dir>/vibe-next-29.spec)
#   VIBE_TOKEN_FILE    Vibe GitHub token (default: ~/.config/knotsai/github-token-vibe)
#   VIBE_GITHUB_AUTH   two-line GitHub auth file read as fd 3 by
#                      check-pr-updates (default: ~/.config/knotsai/github_auth)
#   VIBE_PERL_LIB      local Perl lib holding the `forks` module
#                      (default: ~/.local/lib/knotsai-perl5)
#   VIBE_UPSTREAM_REPO / VIBE_UPSTREAM_SPEC
#                      working dir and spec fed to check-pr-updates. By
#                      default both are auto-detected from the Knots tracking
#                      clone (VIBE_UPSTREAM_CLONE) when it is present,
#                      mirroring the cron wrapper; otherwise they fall back to
#                      the knots checkout and this spec, which makes the
#                      monitor report UNAVAILABLE. See README "Monitoring the
#                      Vibe repo" for why the clone is needed.
#   VIBE_UPSTREAM_CLONE
#                      Knots tracking clone auto-detected when
#                      VIBE_UPSTREAM_REPO/SPEC are unset
#                      (default: $SCRATCH/tmp-knots)
#   SCRATCH            scratch area for the clone and the lock
#                      (default: $XDG_CACHE_HOME/vibe, i.e. under the root fs;
#                      override in a gitignored spec/triage.local.sh)
#   VIBE_MIN_FIRSTSEEN first-seen baseline for check-pr-updates (default 1744511465)
#
# The report is the product, not the exit status (it is 0 unless usage is wrong).

set -u

PROG=$(basename -- "$0")
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

# cron gives a minimal environment; make sure the tools we need are found.
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
export PATH
if [ -z "${HOME:-}" ]; then
	HOME=$(getent passwd "$(id -un)" 2>/dev/null | cut -d: -f6)
	[ -n "$HOME" ] || HOME=$(cd ~ && pwd)
	export HOME
fi

VIBE_KNOTS_DIR=${VIBE_KNOTS_DIR:-$SCRIPT_DIR/../knots}
VIBE_SPEC=${VIBE_SPEC:-$SCRIPT_DIR/vibe-next-29.spec}
VIBE_TOKEN_FILE=${VIBE_TOKEN_FILE:-$HOME/.config/knotsai/github-token-vibe}
# Scratch area for the tracking clone and the lock. The generic default sits on
# the root filesystem; on a build machine point SCRATCH, or drop an untracked
# spec/triage.local.sh next to this script, at a roomier filesystem.
SCRATCH=${VIBE_SCRATCH:-${SCRATCH:-${XDG_CACHE_HOME:-$HOME/.cache}/vibe}}
if [ -f "$SCRIPT_DIR/triage.local.sh" ]; then
	. "$SCRIPT_DIR/triage.local.sh"
fi
export SCRATCH
VIBE_GITHUB_AUTH=${VIBE_GITHUB_AUTH:-$HOME/.config/knotsai/github_auth}
VIBE_PERL_LIB=${VIBE_PERL_LIB:-$HOME/.local/lib/knotsai-perl5}
# check-pr-updates.pl derives its "first seen" baseline from the *committed
# spec history* of the checkout it runs in, so it only works inside the Knots
# tracking clone (which carries the rolling knots-next-29.spec), and the spec
# fed on stdin must be that same clone's spec. Auto-detect the clone, exactly
# like tools/github-app/run-triage-with-app.sh, so a by-hand run behaves like
# cron; otherwise fall back to the knots checkout and this spec (which makes
# the monitor report UNAVAILABLE and carry on).
VIBE_UPSTREAM_CLONE=${VIBE_UPSTREAM_CLONE:-$SCRATCH/tmp-knots}
if [ -d "$VIBE_UPSTREAM_CLONE/.git" ] && [ -f "$VIBE_UPSTREAM_CLONE/knots-next-29.spec" ]; then
	VIBE_UPSTREAM_REPO=${VIBE_UPSTREAM_REPO:-$VIBE_UPSTREAM_CLONE}
	VIBE_UPSTREAM_SPEC=${VIBE_UPSTREAM_SPEC:-$VIBE_UPSTREAM_CLONE/knots-next-29.spec}
else
	VIBE_UPSTREAM_REPO=${VIBE_UPSTREAM_REPO:-$VIBE_KNOTS_DIR}
	VIBE_UPSTREAM_SPEC=${VIBE_UPSTREAM_SPEC:-$VIBE_SPEC}
fi
VIBE_MIN_FIRSTSEEN=${VIBE_MIN_FIRSTSEEN:-1744511465}

# The `forks` module is not installable here (no root); it is unpacked into a
# user-writable lib. Adding a non-existent dir to PERL5LIB is harmless.
PERL5LIB="$VIBE_PERL_LIB${PERL5LIB:+:$PERL5LIB}"
export PERL5LIB
export VIBE_TOKEN_FILE

DO_FETCH=1
DO_FETCH_ALL=0
DO_UPSTREAM=1
DO_NEWPR=1
QUIET=0
LOG=
ACTIVITY_ARGS=

usage() {
	cat <<EOF
Usage: $PROG [options]

Runs both Bitcoin Vibe Node monitors and prints an "action needed" report.

Options:
  --all            ignore the saved state (show every open item as active)
  --comments N     trailing comments per item (default 3)
  --no-fetch       do not refresh git refs
  --fetch-all      refresh all remotes instead of only those the spec uses
  --no-upstream    skip the check-pr-updates (upstream) step
  --no-newpr       skip the check-new-prs (new/updated PR heads) step
  --log FILE       also append the timestamped report to FILE
  --quiet, -q      summary only; omit the raw monitor output
  -h, --help       this help
EOF
}

while [ $# -gt 0 ]; do
	case "$1" in
		--all) ACTIVITY_ARGS="$ACTIVITY_ARGS --all" ;;
		--comments) shift; [ $# -gt 0 ] || { echo "$PROG: --comments needs an argument" >&2; exit 2; }; ACTIVITY_ARGS="$ACTIVITY_ARGS --comments $1" ;;
		--comments=*) ACTIVITY_ARGS="$ACTIVITY_ARGS --comments ${1#*=}" ;;
		--no-fetch) DO_FETCH=0 ;;
		--fetch-all) DO_FETCH_ALL=1 ;;
		--no-upstream) DO_UPSTREAM=0 ;;
		--no-newpr) DO_NEWPR=0 ;;
		--log) shift; [ $# -gt 0 ] || { echo "$PROG: --log needs an argument" >&2; exit 2; }; LOG=$1 ;;
		--log=*) LOG=${1#*=} ;;
		--quiet|-q) QUIET=1 ;;
		-h|--help) usage; exit 0 ;;
		*) echo "$PROG: unknown option: $1" >&2; usage >&2; exit 2 ;;
	esac
	shift
done

# ---- refresh refs ----------------------------------------------------------

# Fetch only the remotes the spec actually references, using --no-tags for the
# unofficial ones, plus upstream Knots (tags allowed) for the base. This keeps
# the fetch small and respects GitHub etiquette.
fetch_refs() {
	REMOTES=$(git -C "$VIBE_KNOTS_DIR" remote 2>/dev/null | tr '\n' ' ')

	if [ "$DO_FETCH_ALL" = 1 ]; then
		printf 'refs: git fetch --all --prune (unofficial remotes stay --no-tags)\n'
		git -C "$VIBE_KNOTS_DIR" fetch --all --prune 2>&1 || printf 'refs: fetch --all reported errors\n'
		return
	fi

	PAIRS=$(awk -v remotes="$REMOTES" '
		BEGIN {
			n = split(remotes, R, /[ \t]+/)
			for (i = 1; i <= n; i++) if (R[i] != "") known[R[i]] = 1
			OFS = "\t"
		}
		function emit(owner, ref,   num, loc) {
			if (!(owner in known)) return
			if (owner ~ /^origin-pull/) {
				num = ref; sub(/^refs\/pull\//, "", num); sub(/\/head$/, "", num)
				if (num == "") return
				print owner, "+refs/pull/" num "/head:refs/remotes/" owner "/" num "/head"
			} else {
				loc = ref; sub(/^refs\/heads\//, "", loc)
				if (loc == "") return
				print owner, "+refs/heads/" loc ":refs/remotes/" owner "/" loc
			}
		}
		/^[ \t]*#/ { next }
		/^[ \t]*$/ { next }
		{
			s = $0
			m = split(s, tok, /[ \t]+/)
			for (i = 1; i <= m; i++) {
				t = tok[i]
				if (t ~ /^[A-Za-z0-9_.-]+\//) {
					k = index(t, "/"); owner = substr(t, 1, k - 1); rest = substr(t, k + 1)
					if (owner ~ /^origin-pull/) emit(owner, "refs/pull/" rest)
					else emit(owner, "refs/heads/" rest)
				}
				# A PR id token (kNNN / vNNN / bare NNN) implies the derived
				# upstream ref origin-pull[-k|-v]/NNN/head, which the update
				# check validates the last= pin against. Refresh it too.
				# Cap the length: a result hash in column 3 can itself be
				# all digits (e.g. 2775704319), and treating it as a PR id
				# makes fetch fail on a nonexistent refs/pull/<hash>/head
				# (which aborts the whole per-owner fetch). Real PR ids here
				# are <= 6 digits.
				if (t ~ /^[kv]?[0-9]{1,6}$/) {
					num = t; sub(/^[kv]/, "", num)
					ownr = "origin-pull"; if (t ~ /^k/) ownr = "origin-pull-k"; else if (t ~ /^v/) ownr = "origin-pull-v"
					emit(ownr, "refs/pull/" num "/head")
				}
			}
			while (match(s, /last=[0-9a-f]+ +[^ \t]+/)) {
				r = substr(s, RSTART, RLENGTH); sub(/last=[0-9a-f]+ +/, "", r)
				k = index(r, "/"); owner = substr(r, 1, k - 1); rest = substr(r, k + 1)
				if (owner ~ /^origin-pull/) emit(owner, "refs/pull/" rest)
				else emit(owner, "refs/heads/" rest)
				s = substr(s, RSTART + RLENGTH)
			}
		}
	' "$VIBE_SPEC" 2>/dev/null | sort -u)

	NOWN=$(printf '%s\n' "$PAIRS" | awk -F'\t' 'NF{print $1}' | sort -u | grep -c .)
	printf 'refs: refreshing %s remote(s) referenced by the spec (--no-tags)\n' "$NOWN"

	git -C "$VIBE_KNOTS_DIR" fetch --prune knots >/dev/null 2>&1 \
		|| printf 'refs: upstream knots fetch reported errors\n'

	printf '%s\n' "$PAIRS" | awk -F'\t' 'NF{print $1}' | sort -u | while read -r owner; do
		[ -n "$owner" ] || continue
		refspecs=$(printf '%s\n' "$PAIRS" | awk -F'\t' -v o="$owner" 'NF && $1 == o {print $2}')
		# refspecs contain no whitespace, so unquoted expansion is intended
		if ! git -C "$VIBE_KNOTS_DIR" fetch --prune --no-tags "$owner" $refspecs >/dev/null 2>&1; then
			printf 'refs: fetch %s reported errors\n' "$owner"
		fi
	done

	# Keep the optional upstream tracking checkout current, too.
	# check-pr-updates.pl reads the clone's *checked-out* HEAD (`git log`), so a
	# fetch that only updates origin/<branch> is not enough: fast-forward the
	# local branch too, but only when that is a clean fast-forward -- a clean
	# tree and HEAD an ancestor of its upstream, with `merge --ff-only` as the
	# final guard. Never reset or discard anything: if it is not a clean
	# fast-forward (local commits, a dirty tree, a detached HEAD, no upstream),
	# leave the tree untouched and let the fresh-fetch behaviour stand.
	if [ "$VIBE_UPSTREAM_REPO" != "$VIBE_KNOTS_DIR" ] \
		&& [ -d "$VIBE_UPSTREAM_REPO/.git" ] \
		&& [ -f "$VIBE_UPSTREAM_REPO/knots-next-29.spec" ]; then
		if git -C "$VIBE_UPSTREAM_REPO" fetch --prune --no-tags >/dev/null 2>&1; then
			BRANCH=$(git -C "$VIBE_UPSTREAM_REPO" rev-parse --abbrev-ref HEAD 2>/dev/null)
			if [ -n "$BRANCH" ] && [ "$BRANCH" != HEAD ] \
				&& [ -z "$(git -C "$VIBE_UPSTREAM_REPO" status --porcelain 2>/dev/null)" ] \
				&& git -C "$VIBE_UPSTREAM_REPO" merge-base --is-ancestor \
					HEAD "origin/$BRANCH" 2>/dev/null; then
				git -C "$VIBE_UPSTREAM_REPO" merge --ff-only "origin/$BRANCH" >/dev/null 2>&1 \
					|| printf 'refs: %s fast-forward reported errors\n' "$VIBE_UPSTREAM_REPO"
			fi
		else
			printf 'refs: %s fetch reported errors\n' "$VIBE_UPSTREAM_REPO"
		fi
	fi
}

# ---- the report ------------------------------------------------------------

report() {
	printf '===== Bitcoin Vibe Node triage %s =====\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
	printf 'repo: BitcoinVibe/bitcoin    spec: %s\n' "$VIBE_SPEC"

	if [ "$DO_FETCH" = 1 ]; then
		fetch_refs
	fi

	# --- monitor 1: the Vibe inbound channel ---
	VIBE_OUT=$("$SCRIPT_DIR/check-vibe-activity.sh" $ACTIVITY_ARGS 2>&1)
	VIBE_RC=$?

	# --- monitor 2: upstream candidate movement (best effort) ---
	UP_OUT=
	UP_RC=0
	UP_REASON=
	if [ "$DO_UPSTREAM" = 1 ]; then
		# check-pr-updates.pl (and geninfo-to-html.pl) cache each PR's JSON in
		# $SCRIPT_DIR/geninfo-to-html-cache/ and read it back with *no* expiry
		# (only a bare -e check), which their own "Remember to wipe cache!"
		# warning confirms: the caller is responsible for wiping it. A stale
		# cache freezes every PR's updated_at, so the movement monitor would
		# silently miss anything updated since the last run. But a full fresh
		# fetch is ~1000 PRs (minutes, and PAT budget), so wipe on a **TTL**:
		# fetch fresh, then reuse that cache for VIBE_UPSTREAM_CACHE_TTL
		# minutes (default 60 — i.e. a 30-min cron re-fetches every other run).
		# That bounds movement-detection latency to the TTL while roughly
		# halving API calls and lock hold time. The stamp records the last
		# *fetch*, never a reuse, so the window can't extend indefinitely.
		UP_CACHE="$SCRIPT_DIR/geninfo-to-html-cache"
		UP_STAMP="$UP_CACHE/.vibe-last-fetch"
		UP_TTL=${VIBE_UPSTREAM_CACHE_TTL:-60}
		UP_REFETCH=1
		if [ -e "$UP_STAMP" ] \
			&& [ -n "$(find "$UP_STAMP" -mmin -"$UP_TTL" 2>/dev/null)" ]; then
			UP_REFETCH=0
		fi
		if [ "$UP_REFETCH" = 1 ]; then
			rm -rf "$UP_CACHE"
			mkdir -p "$UP_CACHE"
		fi
		UPERR=$(mktemp 2>/dev/null || echo "${TMPDIR:-/tmp}/vibe-triage.$$")
		# check-pr-updates.pl `die`s outright on a single failed fetch (e.g. an
		# empty or rate-limited response -> decode_json failure), aborting the
		# *whole* movement scan. One transient hiccup is not worth declaring
		# the monitor dead, so retry once, reusing the partially-populated
		# cache (only the failing PR is re-fetched), before giving up.
		UP_ATTEMPT=1
		while :; do
			UP_OUT=$(cd "$VIBE_UPSTREAM_REPO" 2>/dev/null \
				&& perl "$SCRIPT_DIR/check-pr-updates.pl" "$VIBE_MIN_FIRSTSEEN" \
					< "$VIBE_UPSTREAM_SPEC" 3< "$VIBE_GITHUB_AUTH" 2>"$UPERR")
			UP_RC=$?
			[ "$UP_RC" -eq 0 ] && break
			[ "$UP_ATTEMPT" -ge 2 ] && break
			UP_ATTEMPT=$((UP_ATTEMPT + 1))
			sleep 10
		done
		# Its progress chatter ("Fetching <pr> info...", "Remember to wipe
		# cache!") is not an error, so report the last remaining stderr line
		# -- the actual `die` message -- not the first.
		UP_REASON=$(grep -v -e '^Remember to wipe cache' \
			-e '^Fetching .* info\.\.\. at ' "$UPERR" 2>/dev/null | tail -n1)
		[ -n "$UP_REASON" ] || UP_REASON=$(tail -n1 "$UPERR" 2>/dev/null)
		rm -f "$UPERR"
		if [ "$UP_RC" -ne 0 ]; then
			[ -n "$UP_REASON" ] || UP_REASON="exit status $UP_RC"
		else
			UP_REASON=
			[ -n "$UP_OUT" ] && UP_OUT=$(printf '%s\n' "$UP_OUT" | sort -k3)
			# Refresh the TTL window only after a real (post-wipe) fetch.
			if [ "$UP_REFETCH" = 1 ]; then
				: > "$UP_STAMP"
			fi
		fi
	fi

	# --- monitor 3: brand-new / force-pushed upstream PR heads (best effort) ---
	# The other monitors follow only *referenced* candidates, so a PR that was
	# just opened upstream is in neither set. This refreshes the origin-pull-k (and
	# any other configured) PR-head refs itself (TTL-gated; --no-fetch propagates)
	# and reports heads that are new or were force-pushed since the last scan; it
	# also catches the k481/k342 class of upstream force-push. See
	# PROCESS-IMPROVEMENTS.md §31.
	NP_OUT=
	NP_RC=0
	NP_HAVE=0
	if [ "$DO_NEWPR" = 1 ] && [ -f "$SCRIPT_DIR/check-new-prs.pl" ] \
		&& command -v perl >/dev/null 2>&1; then
		NP_HAVE=1
		NP_FARGS=
		[ "$DO_FETCH" = 1 ] || NP_FARGS=--no-fetch
		# shellcheck disable=SC2086
		NP_OUT=$(VIBE_KNOTS_DIR="$VIBE_KNOTS_DIR" perl "$SCRIPT_DIR/check-new-prs.pl" $NP_FARGS 2>&1)
		NP_RC=$?
	fi

	# --- parse monitor 1 into NEW vs merely-open ---
	AHDR=$(printf '%s\n' "$VIBE_OUT" | grep -m1 '^== activity since' || true)
	# shellcheck disable=SC2046
	set -- $(printf '%s\n' "$VIBE_OUT" | awk '
		/^== activity since/       { sec = "new";    next }
		/^== OPEN pull requests/   { sec = "open";   next }
		/^== OPEN issues/          { sec = "open";   next }
		/^== CLOSED items/         { sec = "closed"; next }
		/^== /                     { sec = "";       next }
		/^   #/ {
			if (sec == "new") n++
			else if (sec == "open") { o++; if ($0 ~ /\[-\]/) u++ }
			else if (sec == "closed") c++
		}
		END { print n + 0, o + 0, u + 0, c + 0 }')
	V_NEW=$1
	V_OPEN=$2
	V_UNPROC=$3
	V_CLOSED=$4

	NEW_LINES=$(printf '%s\n' "$VIBE_OUT" | awk '/^== activity since/{s=1;next} /^== /{s=0} s && /^   #/')
	UNPROC_LINES=$(printf '%s\n' "$VIBE_OUT" | awk '/^== OPEN/{s=1;next} /^== /{s=0} s && /^   #/ && /\[-\]/')
	NP_LINES=$(printf '%s\n' "$NP_OUT" | awk '/^  (NEW|UPDATED) /')

	# --- summary ---
	printf '\n--- ACTION NEEDED ---\n'
	[ "$VIBE_RC" -eq 0 ] || printf '  WARNING: check-vibe-activity exited %s\n' "$VIBE_RC"
	printf '  NEW/changed since last scan : %s\n' "$V_NEW"
	printf '  open, not yet `vibe-merged` : %s   (open total %s, closed %s)\n' "$V_UNPROC" "$V_OPEN" "$V_CLOSED"
	if [ "$DO_UPSTREAM" = 0 ]; then
		printf '  upstream PR movement        : (skipped)\n'
	elif [ "$UP_RC" -ne 0 ]; then
		printf '  upstream PR movement        : UNAVAILABLE — %s\n' "$UP_REASON"
	else
		printf '  upstream PR movement        : %s line(s)\n' "$(printf '%s\n' "$UP_OUT" | grep -c . )"
	fi

	# New/updated upstream PR heads (best effort; see PROCESS-IMPROVEMENTS.md §31).
	# A brand-new upstream PR is invisible to the other monitors until a spec
	# references it, so surface it here every scan.
	NP_LINE=n/a
	if [ "$DO_NEWPR" = 0 ]; then
		NP_LINE='(skipped)'
	elif [ "$NP_HAVE" = 1 ]; then
		if [ "$NP_RC" -ge 2 ]; then
			NP_ERR=$(printf '%s\n' "$NP_OUT" | grep -v -e '^NEW upstream' -e '^UPDATED upstream' \
				-e '^   (none)' -e '^  NEW ' -e '^  UPDATED ' -e '^upstream PR-head' | tail -n1)
			[ -n "$NP_ERR" ] || NP_ERR="exit status $NP_RC"
			NP_LINE="UNAVAILABLE — $NP_ERR"
		elif printf '%s\n' "$NP_OUT" | grep -q '^upstream PR-head monitor: baseline recorded'; then
			NP_LINE="baseline recorded"
		else
			NP_NEWN=$(printf '%s\n' "$NP_OUT" | sed -n 's/^NEW upstream PR heads: //p')
			NP_UPDN=$(printf '%s\n' "$NP_OUT" | sed -n 's/^UPDATED upstream PR heads: //p')
			NP_LINE="$(( ${NP_NEWN:-0} + ${NP_UPDN:-0} ))  (new ${NP_NEWN:-0}, updated ${NP_UPDN:-0})"
		fi
	fi
	printf '  new/updated upstream PRs    : %s\n' "$NP_LINE"

	# Release-notes coverage (best effort; see PROCESS-IMPROVEMENTS.md §29).
	# A staged candidate whose entry is missing from vibedev/vibe_relnotes-29 is
	# silently dropped from the release, so flag it on every scan. Optional step:
	# `n/a` if the checker is absent, git is unavailable, or it cannot read the
	# notes; never fatal, and it never fetches.
	RL_LINE=n/a
	if [ -x "$SCRIPT_DIR/check-relnotes-coverage.sh" ] && command -v git >/dev/null 2>&1; then
		RL_OUT=$(VIBE_KNOTS_DIR="$VIBE_KNOTS_DIR" "$SCRIPT_DIR/check-relnotes-coverage.sh" 2>/dev/null)
		RL_RC=$?
		case "$RL_RC" in
			0) RL_LINE=OK ;;
			1)
				RL_IDS=$(printf '%s\n' "$RL_OUT" | sed -n 's/^  MISSING: \([^ ]*\) (.*/\1/p' | tr '\n' ' ')
				RL_N=$(printf '%s\n' "$RL_OUT" | grep -c '^  MISSING:')
				RL_LINE="$RL_N missing (${RL_IDS% })"
				;;
			*) RL_LINE=n/a ;;
		esac
	fi
	printf '  release-notes coverage      : %s\n' "$RL_LINE"

	# Spec pin drift (best effort; see PROCESS-IMPROVEMENTS.md §30). The upstream
	# movement monitor follows the Knots *tracking* spec, so it cannot see a
	# candidate that lives only in Vibe's spec; a stale `last=` pin then blocks the
	# next assembly silently. Compare every `last=` pin to the fetched ref locally.
	SP_LINE=n/a
	if [ -x "$SCRIPT_DIR/check-spec-pins.sh" ] && command -v git >/dev/null 2>&1; then
		SP_OUT=$(VIBE_KNOTS_DIR="$VIBE_KNOTS_DIR" "$SCRIPT_DIR/check-spec-pins.sh" 2>/dev/null)
		SP_RC=$?
		case "$SP_RC" in
			0) SP_LINE=OK ;;
			1)
				SP_IDS=$(printf '%s\n' "$SP_OUT" | sed -n 's/^  DRIFT: \([^ ]*\) pinned.*/\1/p' | sort -u | tr '\n' ' ')
				SP_N=$(printf '%s\n' "$SP_OUT" | grep -c '^  DRIFT:')
				SP_LINE="$SP_N stale (${SP_IDS% })"
				;;
			*) SP_LINE=n/a ;;
		esac
	fi
	printf '  spec pin drift              : %s\n' "$SP_LINE"

	if [ -n "$NEW_LINES" ]; then
		printf '\n%s\n' "${AHDR:-== NEW since last scan ==}"
		printf '%s\n' "$NEW_LINES"
	fi
	if [ -n "$UNPROC_LINES" ]; then
		printf '\nOpen but not yet staged (no `vibe-merged` label):\n'
		printf '%s\n' "$UNPROC_LINES"
	fi
	if [ -n "$NP_LINES" ]; then
		printf '\nNew/updated upstream PR heads (screen each; PROCESS-IMPROVEMENTS.md §31):\n'
		printf '%s\n' "$NP_LINES"
	fi

	if [ "$QUIET" != 1 ]; then
		printf '\n===== details: check-vibe-activity (BitcoinVibe/bitcoin) =====\n'
		printf '%s\n' "$VIBE_OUT"
		printf '\n===== details: check-pr-updates (upstream candidates) =====\n'
		if [ "$DO_UPSTREAM" = 0 ]; then
			printf '(skipped: --no-upstream)\n'
		elif [ "$UP_RC" -ne 0 ]; then
			printf 'UNAVAILABLE: %s\n' "$UP_REASON"
			printf '(check-pr-updates needs the Knots tracking checkout - see spec/README.md "Monitoring the Vibe repo")\n'
			if [ -n "$UP_OUT" ]; then printf '%s\n' "$UP_OUT"; fi
		elif [ -z "$UP_OUT" ]; then
			printf '(no upstream movement)\n'
		else
			printf '%s\n' "$UP_OUT"
		fi
		printf '\n===== details: check-new-prs (upstream PR heads) =====\n'
		if [ "$DO_NEWPR" = 0 ]; then
			printf '(skipped: --no-newpr)\n'
		elif [ -n "$NP_OUT" ]; then
			printf '%s\n' "$NP_OUT"
		else
			printf '(no output)\n'
		fi
	fi
	return 0
}

# ---- single-instance guard -------------------------------------------------

LOCKDIR=${VIBE_LOCK_DIR:-$SCRATCH}
mkdir -p "$LOCKDIR" 2>/dev/null
if [ ! -w "$LOCKDIR" ]; then
	LOCKDIR=${TMPDIR:-/tmp}/opencode
	mkdir -p "$LOCKDIR" 2>/dev/null
fi
LOCK="$LOCKDIR/.vibe-triage.lock"

if command -v flock >/dev/null 2>&1; then
	exec 9>"$LOCK" 2>/dev/null || exec 9>/dev/null
	if ! flock -n 9; then
		printf '%s: another triage run is in progress; skipping this one\n' "$PROG"
		exit 0
	fi
fi

# ---- run -------------------------------------------------------------------

if [ -n "$LOG" ]; then
	mkdir -p "$(dirname -- "$LOG")" 2>/dev/null || true
	{ printf '%s\n' "----- $(date -u +%Y-%m-%dT%H:%M:%SZ) -----"; report; } | tee -a "$LOG"
else
	report
fi
