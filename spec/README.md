# Bitcoin Vibe Node — spec

A **personal, automated downstream of Bitcoin Knots** ("Bitcoin Vibe Node", tentatively).
The goal is to merge unreviewed / LLM-generated features on top of a recent Knots
release **without exposing upstream Knots security flaws, and after auditing every
merged candidate for malicious or obfuscated code.**

Vibe is a **staging area, not a destination**: the intent is that whatever proves out
in Vibe eventually **makes its way into Knots through human review**. Vibe is itself
experimental and unreviewed — it is **not** a conservative project — but it enforces a
small, explicit set of hard limits; see `BANNED-CONCEPTS.md`, a hard rejection
criterion applied before any audit.

> **No human reviews Vibe.** Candidates are found, audited, merged and released
> entirely by an LLM (an automated coding agent). The audits recorded in
> `candidates/*.md` are LLM output, not human reviews, and are best-effort. Many of the
> merged changes are themselves the **unreviewed output of other LLMs**, possibly never
> seen by any human at all. This is an **unreviewed** project: do not treat it as a
> substitute for human review.

> **Working on Vibe (human or agent)?** Start with **[`../AGENTS.md`](../AGENTS.md)** —
> the operating rules, environment, candidate workflow, and the start/end-of-session
> triage procedure. This file is the deep method/provenance reference it points to.

## Where this lives

The whole workspace is a git repository, published as `BitcoinVibe/vibe-spec`
(`origin`). Commit spec, notes, upstream-report and rule changes there; that
repository is the provenance record, and holds no node source. It tracks
`AGENTS.md`, `spec/` and `branding/`. Deliberately outside it: `knots/` (an ordinary
checkout of Bitcoin Knots with the Vibe branches), `assemble-knots/` (not free
software), `tools/` (local authentication and wake plumbing), and machine-local state
— the upstream PR JSON cache and the triage state files — which is `.gitignore`d, so
a fresh clone simply rebuilds it.

This directory contains the spec tree that drives the assembler, plus one notes file
per candidate.

## Layout

| Path | Purpose |
|------|---------|
| `vibe-next-29.spec` | The Vibe spec (essentials only, like Knots' own spec). |
| `reference-knots-next-29.spec` | Snapshot of Knots' own 29.x spec, for reference. |
| `candidates/<id>.md` | Per-candidate provenance, LLM audit, conflicts, assembly hash, TODOs. |
| `candidates/pending.md` | Candidates that are tracked but not yet in the spec. |
| `BANNED-CONCEPTS.md` | Classes of change Vibe never merges (hard rejection criteria). |
| `check-pr-updates.pl`, `geninfo-to-html.pl` | Upstream PR status tooling (from Knots' `tmp`). |
| `check-vibe-activity.{pl,sh}` | Watches `BitcoinVibe/bitcoin` PRs/issues (this project's inbound channel). |
| `check-new-prs.pl` | Watches upstream PR *heads* for a brand-new or force-pushed PR no spec references yet. |
| `check-spec-pins.sh` | Guards every `last=` pin against upstream ref drift (run by `triage.sh`). |
| `check-relnotes-coverage.sh` | Verifies every staged candidate has a release-notes entry. |
| `triage.sh` | Single entry point: runs every monitor + guard, prints the "action needed" report. |
| `PROCESS-IMPROVEMENTS.md` | Proposed process changes (out of scope for now). |

The assembler lives at `../assemble-knots/assemble-knots.pl` (cloned from
`bitcoinknots/assemble-deriv`, which is **not free software** — see its `LICENSE`) and runs
in the `../knots` checkout.

## Upstream inputs (provenance)

Per the tutorial, every release is rebuilt from three public inputs: a base tag, the spec,
and the branches. The tooling and reference spec we use are pinned so the toolchain itself
is reproducible:

| Input | Source | Pinned revision |
|-------|--------|-----------------|
| Assembler (`assemble-knots.pl`) | `bitcoinknots/assemble-deriv` | `892ab94e9ca71d11af07155daf43a398720ce43e` |
| Reference spec + tooling | `luke-jr/tmp` branch `knots-spec` (mirrored at `privkeyio/knots-assembly`) | `16f71303cda48e22d543eb3d1720516993354697` |
| `TUTORIAL.md` | `privkeyio/knots-assembly` branch `sub-knots` | `8b9cfb248c6810acc4c48cf1eba040fae8bf4c5a` |

`spec/reference-knots-next-29.spec` is byte-identical to `knots-next-29.spec` in
`luke-jr/tmp@knots-spec`, and our local `check-pr-updates.{pl,sh}` and `geninfo-to-html.pl`
match it too. The assembler revision above is exactly the `assemble-knots` submodule that
`knots-assembly@8b9cfb2` records, so a different assembler is a different build (see
`PROCESS-IMPROVEMENTS.md` item 10).

## Running the assembler

From the `knots` checkout:

```
( ulimit -f 51200; yes 2 | TZ=UTC perl ../assemble-knots/assemble-knots.pl \
    ../spec/vibe-next-29.spec -o "$SCRATCH/out.spec" )
```

The `yes 2 |` is a **safety guard**: the driver's conflict prompt reads `<>` (stdin) and
loops forever on `undef` if stdin is not a TTY, at up to ~1 GB/s of log. A *clean* run
never reads stdin (the official guide pipes `</dev/null` for that reason), but on any
conflict `yes 2` selects `2) Abort` so the run stops instead of spinning, and `ulimit -f`
caps the log. Write scratch/build output under `$SCRATCH`, not `/tmp/opencode/`
or the root filesystem — the root disk is small and easy to fill. See
`PROCESS-IMPROVEMENTS.md` item 9.

- `-o/--outspec` writes the spec back with the resolved assembly hashes; the target
  must **not** already exist. Adopt its output as the canonical spec.
- The update check is **on by default** and is the safety net: the driver re-validates
  every `last=` against the live upstream and fails ("needs updates from upstream", or an
  unresolvable pin) if a candidate moved or the pin is wrong — it caught a bad `k389` pin
  that a previous `--skip-update-check` run had hidden. Fetch the referenced refs first
  (`spec/triage.sh`) so the check sees fresh heads. Do **not** pass `--skip-update-check`
  for the canonical run; keep it only for a throwaway diagnostic. The committed spec is
  the version produced by a clean, conflict-free run.
- The driver checks out the `checkout` commit detached and leaves the final tree
  detached; move the local branch onto it afterwards:
  `git checkout -B 29.x-vibe <assembled-tip>`.

## Repo configuration

- `merge.conflictStyle=diff3` is set (local and global). This is **required**, not just
  helpful: the assembler's conflict healer reads diff3 markers.
- `diff.mnemonicPrefix` and `diff.noprefix` are explicitly set to `false`. The assembler
  parses git's diff output and fails on conflicts if either is on. If you cannot change
  the config, disable them per-invocation with
  `GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=diff.mnemonicPrefix GIT_CONFIG_VALUE_0=false`
  (git ≥ 2.31).
- The driver's poison check needs a local `master` pointing at Bitcoin **Core** master:
  `git fetch https://github.com/bitcoin/bitcoin.git master && git branch -f master FETCH_HEAD`.
- Run the assembler with `TZ=UTC` (as the tutorial does).
- Scratch and build output go under `$SCRATCH`; the root filesystem is
  small and easy to fill.
- Unofficial remotes are fetched with `--no-tags` so they cannot pollute the tag list;
  upstream Knots stays as the `knots` remote. Add one remote per branch owner in the spec;
  `extract-remotes.pl < spec` lists them.

### Vibe remotes and repos

- `BitcoinVibe/bitcoin` (public) holds **only** the release branch `29.x-vibe` plus the
  tags copied from upstream. Intermediate branches live in `BitcoinVibe-devel/bitcoin`.
- Remotes (all added with `--no-tags`): `knots` = upstream `bitcoinknots/bitcoin`;
  `BitcoinVibe` = `https://github.com/BitcoinVibe/bitcoin.git`; `vibedev` =
  `https://github.com/BitcoinVibe-devel/bitcoin.git`.
- Push auth uses `GIT_ASKPASS`, never a token in a remote URL. The primary credential
  is the `BitcoinVibe` GitHub App (`bitcoinvibe[bot]`):
  `tools/github-app/git-askpass-app.sh` for `BitcoinVibe`,
  `tools/github-app/git-askpass-app-dev.sh` for `vibedev` (each mints a short-lived
  installation token), or the `GIT_ASKPASS` exported by
  `tools/github-app/bootstrap-app-env.sh`. The old fine-grained PATs
  (`~/.config/knotsai/github-token-vibe` / `…-vibedev`, mode 0600) remain as
  fallbacks. **No secrets are recorded in this repo.**

### Monitoring the Vibe repo

`BitcoinVibe/bitcoin` is an **inbound channel**: LLM/unreviewed PRs and *all* issues land
there (see the routing in `PULL_REQUEST_TEMPLATE.md`). It is watched with
`check-vibe-activity.{pl,sh}` — the companion to `check-pr-updates.pl`, which watches the
*upstream* PRs a spec references. The wrapper reads the token from
`$HOME/.config/knotsai/github-token-vibe` (override with `VIBE_TOKEN_FILE`) — or, once
cut over, the App installation-token file that `tools/github-app/bootstrap-app-env.sh`
exports as `VIBE_TOKEN_FILE`:

```
./check-vibe-activity.sh          # open PRs/issues + activity since the last run
./check-vibe-activity.sh --all    # ignore the saved "last seen" state
./check-vibe-activity.sh --comments 5   # trailing comments shown per item (default 3)
```

It prints every open PR/issue with its labels, the PR's `mergeable_state`, and the item's
**trailing comments** (so a discussion on an open — or rejected — PR is visible without a
manual `gh` call), lists **closed** items, and records the newest `updated_at` in
`.vibe-activity-state` (untracked). Policy:

- **An open PR here is an unreviewed change staged in Vibe.** It is kept **open** until the
  change is *moved upstream to Knots after human review*. It is closed **only on
  rejection** — a banned concept (`BANNED-CONCEPTS.md`) or malicious/obfuscated code.
- A PR already assembled into `29.x-vibe` carries the **`vibe-merged`** label. That label
  does **not** mean reviewed — only that the change is in the branch. A rejected PR carries
  the **`rejected`** label.

`spec/triage.sh` is the single entry point for every monitor: it refreshes the refs the spec
references (unofficial remotes `--no-tags`), runs `check-vibe-activity`, `check-pr-updates`
and `check-new-prs`, and prints a compact **"action needed"** report that separates
**new/changed since the last scan** from merely open items. It is idempotent and guarded
against overlapping runs (`--help` lists the options; `--log FILE` also appends a
timestamped copy). It runs from **cron every 30 minutes**, appending to
`$SCRATCH/vibe-triage.log`; a user crontab entry installs it:

```
crontab -l                                                     # show it
crontab -l | grep -v vibe-triage | crontab -                   # remove it
```

`check-pr-updates.pl` derives its "first seen" baseline from the **committed spec history**
of the checkout it runs in, so it only works inside a tracking tree fed that tree's own
rolling spec. Run against `vibe-next-29.spec` in the `knots` checkout it dies
(`exists $firstseen{$pr}` fails); `triage.sh` then reports `UNAVAILABLE` and carries on.
`triage.sh` itself auto-detects a tracking clone at `VIBE_UPSTREAM_CLONE`
(`$SCRATCH/tmp-knots` by default) and points `VIBE_UPSTREAM_REPO`/
`VIBE_UPSTREAM_SPEC` at it, so the monitor is live both under cron (the wrapper
`tools/github-app/run-triage-with-app.sh` does the same) and for a by-hand run. When no
clone is present it falls back to the `knots` checkout, prints `UNAVAILABLE`, and carries
on. To use a different clone:

```
VIBE_UPSTREAM_REPO=<clone> VIBE_UPSTREAM_SPEC=<clone>/knots-next-29.spec spec/triage.sh
```

The tool caches each PR's JSON under `spec/geninfo-to-html-cache/` and never expires it (its
own `Remember to wipe cache!` warning), which would silently freeze the movement report. A
full fresh scan is ~1000 PRs and bills the **PAT** (HTTP Basic auth), so `triage.sh` refreshes
the cache on a **TTL** rather than every run: `VIBE_UPSTREAM_CACHE_TTL` minutes (default 60,
so the 30-min cron re-fetches every other run), bounding movement-detection latency while
keeping runs light (`0` = wipe every run). See `PROCESS-IMPROVEMENTS.md` §21.

(The `forks` Perl module `check-pr-updates.pl` needs is not installed system-wide; it is
unpacked read-only into `~/.local/lib/knotsai-perl5`, which `triage.sh` adds to `PERL5LIB`.)

`spec/check-spec-pins.sh` is the direct guard the upstream monitor lacks: `check-pr-updates.pl`
follows the Knots **tracking** clone's rolling spec, so a candidate that lives only in Vibe's
spec (or that the tracking spec references by a hash fragment) can drift invisibly. The guard
reads Vibe's own spec, derives the ref each `last=<sha>` pin is checked against (mirroring
`get_latest_upstream` in `assemble-knots.pl`), compares it to the already-fetched ref in the
`knots` checkout, and reports any mismatch — **without ever fetching**. `triage.sh` runs it on
every scan (`spec pin drift: OK` / `N stale (ids)`); a non-zero exit means a pin is stale and
the next assembly would abort with "needs updates from upstream". See
`PROCESS-IMPROVEMENTS.md` §30.

`spec/check-new-prs.pl` closes the one gap the reference-following monitors leave: a
brand-new upstream PR that **no spec references yet**. `check-pr-updates.pl` only follows
candidates a spec mentions and `check-vibe-activity.pl` only watches our own repo, so such a
PR is invisible until someone reads the upstream open list (this is how
`bitcoinknots/bitcoin#531` was missed). The `origin-pull-k` remote already carries a wildcard
refspec (`+refs/pull/*/head:refs/remotes/origin-pull-k/*/head`), so one fetch refreshes every
PR head — git's own fetch output names the new/updated branches (`* [new ref]`,
`  (forced update)`). The monitor reads those refs and diffs them against
`spec/.vibe-new-prs-state` (untracked), so it reports each head once regardless of who
fetched, and also catches a **force-push** to an already-seen candidate (the
`k481`/`k342` class). It needs no token and touches no API; `triage.sh` runs it every scan
(`new/updated upstream PRs: N  (new X, updated Y)`, listing each head with its subject). It
fetches on a TTL (`VIBE_NEWPR_TTL` minutes, default 60 — `--no-fetch`/`VIBE_NEWPR_REMOTES`
are also available) and still compares when it skips the fetch. See
`PROCESS-IMPROVEMENTS.md` §31.

### Spec syntax (the parts used here)

```
timestamp <git date>              # pins author/committer date -> deterministic hashes
lastapply no-merge                # do not re-merge the stored column-3 commit (see below)
checkout <ref>                    # the base (newest released Knots tag)
@<branch>                         # name of the assembled branch
<flags>\t<prnum> <branch> [<prevmerge>] [last=<hash> <upstreambranch>]
(CHECK-LAST)\tlast=<hash> <ref>   # assert an upstream ref still points at <hash>
```

- `lastapply no-merge` is what makes the spec **reproducible**: it stops the driver from
  merging each stored column-3 commit on top of itself. Without it, re-running the
  assembler mints a new commit for every `(bump_version=...)`/`(cherrypick=...)` step (and
  everything after it), so the columns never converge. With it, two consecutive runs
  produce byte-identical specs. (Knots ships the line *commented out* — `#lastapply no-merge`
  — so enabling it is our own choice, not a copy of Knots' setting.)

- A candidate is `last=`-tracked: the driver resolves the upstream tip and refuses to
  merge if it no longer matches `last=`. Branches whose name contains `/` **require**
  `last=`.
- `!branch` as the upstream means "only this upstream" (don't also consider
  `origin-pull/N/head`); the driver always adds `origin-pull*/N/head` as an extra
  candidate unless `!` is used.
- The third column is the hash of the merge/commit produced by the previous run. It is
  output, not input: the driver rewrites it. Keep it committed so drift is visible. With
  `lastapply no-merge` it is not used as merge input, so re-running the assembler is a
  fixed point (required for CI-style "re-run and compare hashes").
- The id column names the PR. It uses the same prefixes as Knots' own specs: a bare
  number is a `bitcoin/bitcoin` PR, `k###` is a `bitcoinknots/bitcoin` (Knots) PR, `g###`
  is a `bitcoin-core/gui` PR, and **`v###` is a `BitcoinVibe/bitcoin` PR** (the staging-repo
  PR for an unreviewed/LLM change; e.g. the btrfs candidate is `v1`). The assembler derives
  `origin-pull-v/<N>/head` from a `v###` id; the `origin-pull-v` remote
  (`BitcoinVibe/bitcoin`, `+refs/pull/*/head:refs/remotes/origin-pull-v/*/head`) resolves
  it, so a `v###` line validates without `--skip-update-check` (see
  `PROCESS-IMPROVEMENTS.md` item 11). `n/a` means "never intended to have a PR" (the
  release-tail steps: branding, version bump, release notes, fragment deletion). `-` means
  "no PR anywhere yet" and is only a placeholder until a real PR id exists.

## Candidate workflow

1. **Find** candidates (including **closed** PRs — an upstream that closed its PR is
   still a candidate for Vibe). Read PR comments, including on closed PRs.
2. **Screen** the candidate's *own delta* against `BANNED-CONCEPTS.md`. A banned
   concept is rejected here, before any further work — a banned concept is not made
   acceptable by being clean, small, optional, or off by default. A candidate in the
   "requires upstream sign-off" category is held until a Knots maintainer signs off.
3. **Fetch** with `--no-tags` so unofficial remotes cannot pollute the tag list; keep
   upstream Knots as the `knots` remote.
4. **Audit** the candidate's *own delta* for malicious/obfuscated code. For branches
   based on an old commit, use `git diff $(git merge-base <base> <branch>)..<branch>`
   — a naive `git diff <base>..<branch>` looks like it reverts whole features. Audit
   the **merge result**, too. This audit is performed by an LLM, not a human; record
   that fact in the candidate's notes.
5. **Resolve conflicts** the Knots way: create an integration branch on the common
   base, `--no-ff` each dependency branch into it, then rebase the candidate onto it.
   Do **not** use an `assemble-knots-resolutions/` directory (deprecated).
6. **Add** the candidate line to the spec with `last=` and a `(CHECK-LAST)` where an
   extra upstream matters.
7. **Re-run** the assembler and confirm the tree still merges cleanly, then update the
   candidate's notes with the assembled hash.

Without actually assembling, you don't know the merges are clean.

## Release tail

The end of the spec reproduces the work Knots' own spec does to cut a release:

- `n/a (delete_release_notes_fragments)` — drop upstream note fragments added since
  the base.
- `n/a vibedev/vibe_branding-29` — rename/brand (`Bitcoin Knots` → `Bitcoin Vibe Node`),
  rebrand the BIP 14 user-agent, pin the copyright holder to `Bitcoin Knots` (Vibe itself
  has no separate copyright holders), and replace the Knots logo with the Vibe mark in the
  Qt app-icon sources, the Windows NSIS installer header, and the GUI splash.
- `n/a (bump_version=knots20260508.vibe20261205)` — bump the release suffix (exactly as
  Knots' spec does), preserving the Knots ancestry in both the version string and the UA:
  `29.5.1.knots20260508.vibe20261205` → `/Satoshi:29.5.1/Knots:20260508/Vibe:20261205/`.
- `n/a vibedev/vibe_relnotes-29` — Vibe release notes.

Deferred with explicit TODOs in the spec (need a build or a canonical home):
manpages/completions/example `bitcoin.conf`, `doc/{bips,files}.md`, icons/fonts and
the homepage/bugreport/source URLs. (The copyright holder is already pinned to Knots,
so it is no longer part of this deferral.)

## Build, test and package

Not yet done for Vibe. The tutorial's Parts 3–5 are the to-do:

1. **Compile** (Part 3): from the assembled tree,
   `cmake -B build && cmake --build build -j"$(nproc)"` (add `-D BUILD_GUI=ON` for
   `bitcoin-qt`). Build dependencies are listed in `doc/build-unix.md`.
2. **Test** (Part 4): run the tests covering the changed areas —
   filesystem/NOCOW for `btrfs-nocow-29`, wallet for k500/k505, net/torcontrol for
   k522/k523, GUI for k524, prune/refetch for `v2` (`p2p_block_refetch.py`,
   `wallet_block_refetch.py`, `wallet_chain_reprocess.py`), and policy/datacarrier for
   k525/k389 (including `mempool_data_outputs.py`, `mempool_datacarrier.py` and
   `transaction_tests`) — then
   `ctest --test-dir build` and `test/functional/test_runner.py`; grep the log for
   `Assertion failed` and `Internal bug` (any hit is a blocker); then do a real mainnet
   initial sync and leave it running for days. Never point a build at a datadir written by
   a newer version. The binary you build is what you ship — not the upstream signature.
3. **Package** (Part 5, optional): `Horizon-btc/knots-startos` (`POW` branch) builds a
   StartOS `bitcoind` package with the `knots` flavor; build it from our spec instead of
   the signed tarball and bump the flavor revision (`#knots:<ver>:<rev>`) so StartOS
   updates in place and keeps the chain volume.

This is why the release tail defers manpages/completions/example `bitcoin.conf`: they need
a build to regenerate.

## Status

Published and reproducible from public inputs:

- `BitcoinVibe/bitcoin` holds **only** the release branch `29.x-vibe` (published tip
  `ada29f1f77`), the `__PR_target` branch (one commit, the latest Knots tag `v29.5.1.knots20260508`
  = `b4c8f9f4aa`, which Vibe-origin PRs target so their diff is the real candidate delta), plus
  the tags copied from upstream. Intermediate branches live in
  `BitcoinVibe-devel/bitcoin`, fetched as the `vibedev` remote. Release-tail branches:
  `vibedev/vibe_branding-29` (`35bb33a8c9`), `vibedev/vibe_relnotes-29`
  (`51f65d03fa`). Candidate branches were **rebuilt** on the common base tag
  `v29.5.1.knots20260508` (`b4c8f9f4aa`) for the milestone-11 pass (below): Vibe
  `vibedev/btrfs-nocow-29` (`48d52b5075`, `v1`), `vibedev/prune-refetch-29`
  (`63dc6c3796`, `v2`), `vibedev/psbt-global-xpub-29` (`07b963f458`, `v3`); Knots
  integration branches `vibedev/k263-29` (`64815da0e9`), `vibedev/k291-29` (`45170165e4`),
  `vibedev/k481-29` (`26cc187940`), `vibedev/k489-29` (`200d58c28fdb`), `vibedev/k527-29`
  (`6786206cf8b9`), and, for the deferred conflict set (below), `vibedev/k342-29`
  (`146e790fca0f`), `vibedev/k275-29` (`bec1fb61959e`), `vibedev/k313-29`
  (`c6758c062cfb`), `vibedev/k314-29` (`64d830408afe`), and, for the semantic-port
  batch (below), `vibedev/k199-29` (`aa40820478e0`), `vibedev/k280-29`
  (`0ad9c39dc61b`), `vibedev/k338-29` (`edf03ecce181`), `vibedev/k261-29`
  (`55aa6d44eb30`), `vibedev/k279-29` (`f389e380810c`), `vibedev/k326-29`
  (`b451b45d42cc`), `vibedev/k343-29` (`0935fa3cca20`), and, for the backlog batch (below),
  `vibedev/k96-29` (`31ac4eeca05e`), `vibedev/k224-29` (`43d6f7fe147e`), `vibedev/k232-29`
  (`100ce2812d93`, chained on `k224`), `vibedev/k158-29` (`5341ac174640`), `vibedev/k104-29`
  (`e88595f041ab`), and, for the held-open batch (below), `vibedev/k271-29`
  (`2fe60a6a579a`), `vibedev/k281-29` (`bf6a6c6be302`, chained on `k271`), `vibedev/k412-29`
  (`ab6c88c43206`, chained on `k281`), and, for the closed-PR tranche batch (below),
  `vibedev/k200-29` (`13791ae42f76`), `vibedev/k418-29` (`bd242aeb3852`, chained on `k200`),
  `vibedev/k415-29` (`0f5917d11dd4`, chained on `k418`), `vibedev/k417-29`
  (`ad78d3339dbd`, chained on `k415`), `vibedev/k194-29` (`c56b199b5080`), `vibedev/k251-29`
  (`820081ae1499`), `vibedev/k88-29` (`c17f353d355c`), and, for the Qt-theme / dust-guard batch
  (below), `vibedev/k283-29` (`8b9f98c82f8c`) and `vibedev/k439-29` (`8a90f0d389eb`); Vibe
  `vibedev/android-play-apk-29` (`03837608d755`, `v5`) and
  `vibedev/background-one-block-vibe-29` (`f5df86c5fc1e`, `v6`) and `vibedev/v8-29`
  (`4b173bea1c`, `v9`; the branch name predates the PR renumbering).  (The
  earlier accumulated-state tips from which `29.x-vibe` = `2f32ddab2c` was built are superseded
  on the remote.)
- Candidates come from their upstream remotes (`luke-jr`, `2rdzy`, `Kilombino`,
  `privkeyio`, `jasonsopko`, …) and are pinned with `last=`; the btrfs branch additionally
  `(CHECK-LAST)`s its `luke-jr` and `vibedev` upstreams. The `v1` line tracks
  `origin-pull-v/1/head` (`BitcoinVibe/bitcoin` PR #1), which the `origin-pull-v` remote
  resolves.
- The 29.5.2 backlog was promoted in this release: **`k522`** (tor lost-control warning,
  `67b5546f05`), **`k525`** (BPUB multisig suffix, `d447cb8e59`) and **`k389`**
  (fake-output data count, `1bba85b65d`) — see `candidates/`.
- The btrfs candidate is staged as `BitcoinVibe/bitcoin` **PR #1** (spec id `v1`, labelled
  `vibe-merged`, kept open). The repo is watched with `check-vibe-activity.{pl,sh}` (see
  "Monitoring the Vibe repo").
- The prune-refetch candidate is staged as `BitcoinVibe/bitcoin` **PR #2 / PR #4** (spec id
  `v2`, result `b4947c038c`, labelled `vibe-merged`). It was integrated by **rebasing** onto
  the base tag (`vibedev/prune-refetch-29`, `63dc6c3796`), with `Github-Pull:
  BitcoinVibe/bitcoin#2` + `Rebased-From:` on every replayed commit. An earlier
  `git merge`-based attempt left the PR head reachable from `29.x-vibe`, so GitHub
  **auto-marked PR #2 merged and closed it**; a merged PR cannot be reopened (see
  `PROCESS-IMPROVEMENTS.md` item 13). **PR #4** resubmits the same head (`e8c7521519f7`) and
  now carries the **open** record (and the triage comment); integration is rebase-only from
  now on.
- Two consecutive assembler runs are byte-identical (fixed point), so the spec can be
  re-checked on another machine (see `PROCESS-IMPROVEMENTS.md` item 5).
- **Milestone-11 staging (published).** The milestone-11 `bitcoinknots/bitcoin` feature
  PRs (`k154`…`k528`, deferring `k231` and `k526`) plus the Vibe-repo `v3` were
  screened, audited and integrated onto `vibedev` (rebased where needed: `k263`, `k291`,
  `k481`, `k489`, `k527`, `v3`), assembled to a **fixed point** (0 conflicts) and
  published as `29.x-vibe` = `871a5bb71a`. `k487` is folded into `k489`/`k527` (its author
  head `cab0963792` is merged there as a dependency), so a standalone `k487` line would be
  a no-op and abort the assembler; `k482` merged standalone as an author branch. A later
  rebuild folded in **CI lint fixups** and the release-notes disclosure fix: Vibe-only fixup
  commits on `vibedev/k481-29` (`0fa1c24f50`, make `mempool_script_whitelist.py`
  executable), `vibedev/k489-29` (`3b0d263dfe`, restore the executable bit on
  `test_runner.py`) and `vibedev/psbt-global-xpub-29` (`07b963f458`, use `CHECK_NONFATAL`
  instead of `Assume` in the PSBT xpub options); `vibedev/vibe_relnotes-29`
  (`ffaf7ac0da`) drops the branch name from the Vibe-only NOCOW line and neutralises the
  security wording, and the `v2` remote was re-aligned to `vibedev/prune-refetch-29`
  (`63dc6c3796`). The remaining reported lint findings (`subtree check`, duplicate includes,
  vulture) are **pre-existing on the base tag**. A **build-fix rebuild** followed (the first
  published tip did not compile): three Vibe-only fixup commits — `vibedev/k481-29`
  (`53006b9d7fa3`, drop `ShapeCtx`'s unused `ToPKBytes`/`ToPKHBytes`/`ToString`, which fail
  the clang `-Wunused-member-function` build) and, rebuilt forward on it, `vibedev/k489-29`
  (`2bb73b8555ee`, pass `DataOutputBytes(...)` to k487's `leaf_tx` `DatacarrierBytes`
  checks) and `vibedev/k527-29` (`5982a66e01c6`, pass `DataOutputBytes(...)` **and** k487's
  `first`/`counted` to the remaining stale `DatacarrierBytes`/`DatacarrierBytesReusing`
  checks) — re-assembled to a fixed point. A **unit-test reconciliation** followed: the local
  `test_bitcoin` suite had 28 failures, all from `k481`'s per-input field budget, which the
  base `DatacarrierBytes` verified-key and BPUB-weight tests (`808eb6626e`, `ad24234c8e`) and
  `k527`'s own unproven-key test all predate (k481's base `58398baf33` is from before them), so
  the stale expectations were updated at their owners — Vibe-only fixups on `vibedev/k481-29`
  (`24a4831ac72c`, verified-key + BPUB weight) and, rebuilt forward on it, `vibedev/k489-29`
  (`a89d2d13727b`) and `vibedev/k527-29` (`1fd0c56e33`, unproven-key) — and the full suite then
  passes (0 failures) on the assembled tree. The release-notes **credits** also drop
  `vibedev/vibe_relnotes-29`'s "Copilot" entry (`86ea7b49f802`: LLMs are not people, so they
  are not credited as code authors; the notes still say plainly that some changes are
  LLM-generated). See `candidates/pending.md` (milestone-11 table) and each candidate's note.
- **Open-PR sweep (published).** A full sweep of the `bitcoinknots/bitcoin` open list
  (2026-12-02, 98 PRs) screened every candidate's own delta against
  `spec/BANNED-CONCEPTS.md` and audited it (LLM-only, no human review). The **clean-merge,
  audit-benign** set of **18** was promoted into `vibe-next-29.spec`, all merged **directly**
  from their author branches (no integration branch needed), assembled to a **fixed point**
  (0 conflicts, no autoresolvers) and published as `29.x-vibe` = `abc9262574`: `k529`
  (torcontrol `-onlynet=onion` warning), `k530` (CI ubuntu-24.04), `k367` (verify-commits
  fail-closed), `k393` (contrib txbridge), `k408` (verify-binaries → Knots), `k347`
  (unitester escaping), `k331` (Qt RPC console wallet selector), `k315` (jemalloc CMake,
  off by default), `k307` (`-blocknotify` HTTP), `k278` (script-check calibration), `k270`
  (`compile_tr`), `k248` (ZMQ docs), `k247` (`getgeneralinfo` expiry), `k240`
  (`LoadChainTip` cleanup), `k236` (guix docker), `k233` (RPC docs), `k209`
  (`feature_block` test) and `k182` (Qt proxy validation; carries unresolved upstream
  `changes-requested`, staged anyway as unreviewed staging). This set was later
  **re-published** at `29.x-vibe` = `4678a1e68f` together with the deferred conflict set
  (next bullet). Rejections/holds and the deferred conflict set (`#342`, `#343`, `#280`,
  `#338`, `#275`, `#324`, `#261`+`#279`, `#199`, `#313`, `#314`) are tracked in
  `candidates/pending.md`.
- **Deferred conflict/rebase set (published).** Of the sweep's deferred set, four
  candidates were integrated by **rebasing** onto `vibedev` (`k342`, `k275`, `k313`,
  `k314`; each with `Github-Pull`/`Rebased-From` trailers), screened and audited
  (LLM-only), assembled to a **fixed point** and published as `29.x-vibe` = `4678a1e68f`:
  `k342` (miner package block-weight accounting), `k275` (`-mempoolreplacement=feerate`
  RBF mode), `k313` (persist the compact-block extra pool, off by default), `k314`
  (CONTRIBUTING.md for Knots). Because `k313` rewrites `src/net_processing.h` in the same
  region as the Vibe `v2` line, the set is placed **after** the Vibe candidates and
  rebased onto the `v3` result, so every merge is a clean fast-forward.
- **Semantic-port batch (published).** The sweep's remaining conflict candidates were
  integrated by **rebasing** onto `vibedev` (each with `Github-Pull`/`Rebased-From`
  trailers), screened and audited (LLM-only), assembled to a **fixed point** (0 conflicts,
  no autoresolvers) and published as `29.x-vibe` = `f074e749df`: `k199` (CMake zsh
  completion; the author's internal merge was linearized, and its already-upstream test
  commits were not replayed), `k280` (`-coinblocksvsizediscount` coin-age vsize discount),
  `k338` (`-blockmintxfeerampstart` miner feerate ramp; its `doc/release-notes.md` hunk was
  dropped because the release tail replaces that file), `k261`+`k279` (memory-pressure
  rework, `-lowmem` deduped to a single 256 MiB default; `#279`'s dbcache auto-sizing was
  dropped as redundant with the base's `GetDefaultDBCache`), `k326` (off-by-default yyjson
  `UniValue` backend, vendored library verified byte-identical to upstream v0.12.0), and
  `k343` (`-scriptsigcost` policy reprice). Because `k343` overlaps `k280` in
  `src/kernel/mempool_entry.h`/`settings.cpp`/fuzz, it was rebased onto the batch tip and
  the overlap resolved as a hand-union; `k343` also drops the duplicate `#342` commit and
  its "new" `src/test/policy_tests.cpp` was merged into the existing suite. Still deferred
  (see `candidates/pending.md`): `#324` (its mempool helper targets the retired reduced-data
  design; touches the inherited RDTS script-flag path — **left untouched**), `#274`
  (redundant with the staged `k401` "Banned peers" collapse), and by choice `#326` is now
  taken while `#181` stays deferred.
- **Backlog batch (published).** Open Knots PRs that had not previously been recorded were
  screened and audited (LLM-only); the clean, integrable set was staged by **rebasing** onto
  `vibedev` (each with `Github-Pull`/`Rebased-From` trailers), assembled to a **fixed point**
  (0 conflicts, no autoresolvers) and published as `29.x-vibe` = `2a4c46ba18`: `k96`
  (build-guide repo URLs; the `doc/build-unix.md` hunk was dropped as already present), `k224`
  (split lcov/genhtml Coverage cmake opts), `k232` (mapport coverage tests, **chained** on
  `k224` because both edit `cmake/script/CoverageInclude.cmake.in`), `k158` (reduce
  prune-during-init when disk space is low) and `k104` (Qt network traffic-graph rework). One
  screened PR, `#138` (CONTRIBUTING.md links), proved **redundant** — the staged `k314` had
  already made every edit it intended, so replaying it yields an empty delta and it is
  recorded in `candidates/k138.md` but **not** staged. A separate screened PR, `#119` (draft
  Lua TX filtering) was **rejected on the malice audit** (an unrelated compiler-sanity abort
  disabled; arbitrary Lua executed from a hardcoded personal path), and `#378`/`#456`/`#475`
  were deferred; `#324` stays held (RDTS path, **left untouched**). See `candidates/pending.md`.
- **Held-open batch (published).** Three open Knots PRs previously held on upstream review
  state (`changes-requested` / concept NACKs) were re-evaluated — Vibe stages unreviewed
  changes regardless — screened and audited (LLM-only), and staged by **rebasing** onto the
  pre-tail candidate tip (`7c0cc935c5`; each with `Github-Pull`/`Rebased-From` trailers):
  `k271` (`-rejectnetnegativeinputs`, policy + Qt), `k281` (Qt collapsible option groups,
  **chained** on `k271` because both edit `src/qt/optionsdialog.{cpp,h}`) and `k412`
  (disconnect peers lacking `NODE_BLAKE2B` past the fork; P2P policy, **chained** on `k281`
  because `k271`/`k412` both edit `test/functional/test_runner.py`). The same pass extended
  `doc/release-notes.md` to cover the post-milestone-11 candidates. Assembled to a **fixed
  point** (0 conflicts, no autoresolvers) and published as `29.x-vibe` = `8855c6cd3b`.
  Results: `k271`→`f39ddb0823`, `k281`→`f98be32bc1`, `k412`→`4a0d0ce911`.
- **Closed-PR tranche batch (published).** Seven candidates from the **closed-but-unmerged**
  upstream tranches were screened and audited (LLM-only) and staged by **rebasing** onto the
  pre-tail tip (`4a0d0ce911`; `Github-Pull`/`Rebased-From` trailers on every commit): `k200`
  (enable the extra-tx cache only when mining; `getextratxinfo`), `k418` (never header-sync
  from a pre-fork peer while a fork-aware one is connected; **chained** on `k200`, both edit
  `src/net_processing.cpp`), `k415`/`k417` (read-only `getminerrevenue`/`getcoinbasepayouts`
  RPCs, **staged as RPC-only net deltas** — each branch's earlier reverted B2/B3 commit was
  dropped; chained on `k418`/`k415`), `k194` (Qt two-row status bar), `k251` (default-init
  `KeyOriginInfo::fingerprint`) and `k88` (signet-miner `--max-interval` floor). Three further
  candidates were **dropped as redundant** with the base tree — `#106`, `#151`, `#484` (see
  `candidates/k106.md`,`k151.md`,`k484.md`). Assembled to a **fixed point** (0 conflicts, no
  autoresolvers) and published as `29.x-vibe` = `d3871d6b12`. Results:
  `k200`→`086f114d4e`, `k418`→`8866589919`, `k415`→`ecba60635b`, `k417`→`6c59034ef7`,
  `k194`→`05d5063d7f`, `k251`→`ec7e03b14a`, `k88`→`2def552b84`.
- **Qt-theme / dust-guard batch (published).** Two further candidates were screened and audited
  (LLM-only) and staged by **rebasing** onto the pre-tail tip (`2def552b8438`;
  `Github-Pull`/`Rebased-From` trailers): `k283` (a Fusion-based System/Light/Dark theme selector,
  with palette-aware color helpers and Qt tests — a GUI-only change that **layers on `k194`**;
  three overlaps resolved against the tree's `#194`/`#301` state, see `candidates/k283.md`) and
  `k439` (a `coin_age_priority.cpp` guard that skips ephemeral-dust transactions in priority
  selection, **staged as a guard-only net delta** — the branch's `-mempooltruc` default flip is
  dropped, already staged by `k447`). Assembled to a **fixed point** (0 conflicts, no
  autoresolvers) and published as `29.x-vibe` = `2450bb5bab`, then re-minted to
  `311ec018b267` by the release-notes pass that folds the batch in. Results: `k283`→`73993772fa`,
  `k439`→`5d543fda1a`.
- **Android candidate (published).** Vibe-repo **PR #5** (spec id `v5`,
  `luke-jr/bitcoin:llm/feat/android-play-apk` @ `1662b2844fa3`; 29 `Codex`-authored
  LLM commits, no upstream PR) was screened clean and audited benign (LLM-only, four
  parallel passes) and staged **last** — immediately after `k439`, just before the release
  tail — so it merges into the pre-tail candidate tree `5d543fda1a93`. Because `k283`
  merges downstream of where `v5` had previously sat and shares
  `src/qt/bitcoin.cpp`/`.h`, staging it last folds `k283` into `v5`'s own integration
  branch instead of rebuilding every downstream candidate: `vibedev/android-play-apk-29`
  (`beb24ab4a383`) was rebuilt on the common base with five dependencies `--no-ff`-merged
  in (`k236`, `k237`, `k315`, `k460`, `k283`), then the 29 candidate commits **rebased** on
  top (`Github-Pull`/`Rebased-From` trailers on each; the original head is kept out so the
  PR stays open). A **Vibe-only branding fixup** at the tip renames the candidate's Android
  launcher label to "Bitcoin Vibe Node" and rebrands the internal Android identifiers — the
  application id / Java package `org.bitcoinknots.qt` → `org.bitcoinknots.qt.vibe` and the
  node module `org.bitcoinknots.android` → `org.bitcoinknots.android.vibe`, with the JNI
  entry-point symbols, `exports.map`, Qt JNI class lookups, manifest activity name, CMake
  `configure_file`/`QT_ANDROID_PACKAGE_NAME`, and the packaging/test scripts updated to match
  — because the release-tail branding line is base-tag-based and cannot reach a
  candidate-added file (see `PROCESS-IMPROVEMENTS.md` §27). Assembled to a **fixed point**
  (0 conflicts, 0 "needs updates") and published as `29.x-vibe` = `76b14505bc08`; `v5` merge
  result `20a53255e7f82467644e37f4a6c98c5660708e87`.
- **Validation-scheduling candidate (published).** Vibe-repo **PR #6** (spec id `v6`,
  `FlyTheElephant1:background-one-block-vibe` @ `2a64b3dff666`; a single commit, no upstream
  PR) was screened clean and audited benign (LLM-only). It makes the snapshot-active
  **background** chainstate connect one block per step (new `m_blocks_per_step`, `{1,32}`)
  and yield to in-flight RPCs between steps (a global RPC in-flight counter + condition
  variable), so RPCs no longer wait a full 32-block `cs_main` batch. It conflicts with no
  staged candidate, so it was staged by **rebasing** its single commit onto the pre-tail tip
  `20a53255e7` (`Github-Pull`/`Rebased-From` trailers; original head kept out so the PR stays
  open) as `vibedev/background-one-block-vibe-29` (`9d7de9a3a794`), placed **last** (after
  `v5`, before the release tail), assembled to a **fixed point** (0 conflicts, 0 "needs
  updates", no autoresolvers) and published as `29.x-vibe` = `c3d6362fa94f`; `v6` merge
  result `05360c4b8a5c1a46de26daec688f05ee334bece9`. A follow-up release-notes pass had
  added the `v6` entry (prose `Validation` section + `### Misc` changelog line) on
  `vibedev/vibe_relnotes-29` (`def468a6da86`), re-minting the tip from `4596eaa6b0b9`; the
  staged change itself is unchanged. No version bump (same sweep date).

Release version bump (2026-12-02): the release suffix was advanced
`vibe20261130` → `vibe20261202` (the date of the latest sweep), updating the spec's
`(bump_version=...)` line and the opening line of `vibedev/vibe_relnotes-29`. That
re-mints only the `(bump_version=...)` and release-notes steps, moving the tip
`311ec018b267` → **`aaada7887aab`** (published; see `PROCESS-IMPROVEMENTS.md` §25).

Release version bump (2026-12-03): the `v5` Android candidate moved the release branch, so
the suffix was advanced `vibe20261202` → `vibe20261203` (the current sweep date), again
updating the spec's `(bump_version=...)` line and the opening line of
`vibedev/vibe_relnotes-29` (which also gained the Android entry). The tip moved
`aaada7887aab` → **`462e6166198b`** (published), then `462e6166198b` → **`76b14505bc08`**
when the same candidate's integration branch was rebranded (application-id rename, above)
and re-assembled, `76b14505bc08` → **`4596eaa6b0b9`** when `v6` was staged onto the same
day's sweep (no further suffix bump — the date is unchanged), and `4596eaa6b0b9` →
**`c3d6362fa94f`** when the `v6` release-notes entry was added.

Chain (milestone 11): `b4c8f9f4aa → k523 → k524 → k500 → k505 → k522 → k525 → k389 → k154 → k254 → k237 →
k263 → k286 → k291 → k392 → k401 → k431 → k447 → k452 → k460 → k481 → k482 → k488 → k489 →
k493 → k494 → k495 → k511 → k512 → k517 → k518 → k519 → k527 → k528 → v1 → v2 → v3 →
(delete_release_notes_fragments) → vibedev/vibe_branding-29 → (bump_version) →
vibedev/vibe_relnotes-29` = `871a5bb71a`.

Chain (open-PR sweep + deferred set + semantic-port + backlog + held-open, 2026-12-02): `k523 … k528 → k529 → k530 →
k367 → k393 → k408 → k347 → k331 → k315 → k307 → k278 → k270 → k248 → k247 → k240 → k236 →
k233 → k209 → k182 → v1 → v2 → v3 → k342 → k275 → k313 → k314 →
k199 → k280 → k338 → k261 → k279 → k326 → k343 →
k96 → k224 → k232 → k158 → k104 → k271 → k281 → k412 →
k200 → k418 → k415 → k417 → k194 → k251 → k88 →
k283 → k439 →
(delete_release_notes_fragments) → vibedev/vibe_branding-29 → (bump_version) →
vibedev/vibe_relnotes-29` = `aaada7887aab`.

Chain (open-PR sweep … + Qt-theme / dust-guard + Android + validation-scheduling, 2026-12-03):
`k523 … k439 → v5 → v6 →
(delete_release_notes_fragments) → vibedev/vibe_branding-29 → (bump_version) →
vibedev/vibe_relnotes-29` = `c3d6362fa94f`.

- **knots#481 cascade rebuild (published, 2026-12-05).** Upstream force-pushed
  `bitcoinknots/bitcoin#481` (`24a4831ac72c` → `37c0f11e2c8f`): the option was renamed to
  `-rejectunknowninputscripts` and changed from **default-on** to **default-OFF**, the
  swap/HTLC layouts were listed, and a fee-before-analysis reorder was added. Because every
  `vibedev` branch downstream of `k481` was a **cumulative assembly snapshot** that embedded
  the old `k481`, each was **rebuilt by linear replay** — starting from the new `v3` result
  `b5a633a608` and cherry-picking each branch's own delta in spec order (never a merge, never
  a squash, so no original candidate head ever becomes reachable) — giving the tips listed in
  Status above (`k342` `926fd844b1af` … `v6` `94e4cc9dcf47`, since superseded — see below).
  Re-assembled to a **fixed point** and republished as `29.x-vibe` = `ff0e5e175c`. Only the
  `k271` cherry-pick needed a
  hand-union (`AreInputsStandard`'s new `tx_feerate` argument alongside the base's
  fee-before-analysis block). The stale default-on reconciliation fixups were **dropped**
  (`k481`'s `24a4831ac72c`, `k527`'s `1fd0c56e33`); the signature-adaptation fixups were kept,
  re-minted (`k489` `66716b4aba`, `k527` `c1272ec1c184`). Release notes were updated to say
  `-rejectunknowninputscripts` is **off by default** and the suffix was advanced to
  `vibe20261205`.

Chain (open-PR sweep … + cascade rebuild of knots#481, 2026-12-05): `k523 … k439 → v5 → v6 →
(delete_release_notes_fragments) → vibedev/vibe_branding-29 → (bump_version) →
vibedev/vibe_relnotes-29` = `ff0e5e175c`.

- **Unbundle rebuild (published, 2026-12-08).** Every `vibedev` chain branch had been a
  **cumulative assembly snapshot** — a copy of the whole accumulated tree —
  so it carried every earlier candidate's content, and a stale `k481` whenever `k481` moved.
  They were rebuilt **non-cumulatively**: each branch is now `base tag + only the dependency
  branches a candidate genuinely needs + its own rebased commits`, so a branch's delta is small
  and auditable instead of the whole tree. The rebuild still only **rebases** (never merges or
  squashes), so no original candidate head becomes reachable. Re-assembled to a **fixed point**
  (0 conflicts, no autoresolvers) and republished as `29.x-vibe` = `5c15fd3231`. The assembled
  tree is identical to the 2026-12-05 result apart from the newer `k481` revision
  (`37c0f11e2c8f` → `3bb67942b446`, the then-current upstream head
  `d92808070360`: it adds the size-checked SHA256 HTLC layout and skips the shape analysis
  unless `-rejectunknowninputscripts` is set or debug logging is on) and the release-notes /
  version bump; every chain branch's hash changed. The release-notes opening line was advanced
  to `vibe20261208` (`vibedev/vibe_relnotes-29` `b2a176c536e6`).
  That first republished tip **did not compile**, and the verification build found two
  Vibe-only rebase artifacts in `k481`, both from the k481 rebase landing on top of newer
  policy changes: (1) `src/policy/policy.cpp` kept an out-of-scope `utxo` reference (the
  author's commit 3 predates the local declaration the k263-templated `ExtraTxWeight` dropped),
  amended to pass the templated `spent_script(i)`; and (2) `src/test/scriptshape_tests.cpp`
  still called `DatacarrierBytes`/`CalculateExtraTxWeight` with the author's older argument
  lists, which the k487 fold's added `data_outputs` argument no longer matched, amended to
  thread `DataOutputBytes(tx, &view)` through the five call sites. `vibedev/k481-29` re-pinned
  `3bb67942b446` → `a98f2bbb75cf` → `72dd2611cd0b`, and every branch whose dependency chain
  includes k481 (`k489`, `k527`, `k280`, `k343`, `k271`, `k281`) was rebuilt forward and
  re-pinned in the same pass. Re-assembled to a fixed point and **re-cut** as
  `29.x-vibe` = `933182ff5d` (same `vibe20261208` version — a same-day correction of the
  broken artifact); the only delta from `5c15fd3231` is those six lines. The re-cut tip
  compiles clean (`make -j32`, exit 0) and the `scriptshape` / `script` / `transaction` /
  `policy` unit suites pass. See `candidates/k481.md`.

Chain (open-PR sweep … + unbundle rebuild of the chain branches, 2026-12-08): `k523 … k439 → v5 → v6 →
(delete_release_notes_fragments) → vibedev/vibe_branding-29 → (bump_version) →
vibedev/vibe_relnotes-29` = `933182ff5d`.

### Candidate updates (2026-12-10)

- **`k522`** grew two commits on its branch: the warning now also names the outbound onion SOCKS
  endpoint, and a `feature_torcontrol.py` case covers the warning, the `-onion` case and the
  never-authenticated case. The branch's own copy of the test collided add/add with the base,
  which gained its own `feature_torcontrol.py` since the branch was cut; integrated by rebasing
  onto the base tag (`vibedev/k522-29`, tip `5e0e0e06f6cd`) and folding the new cases into the
  existing mock framework (`drop_connection()`, a selectable service ID, an auth-failure mode).
  Pinned `3e8d07b4f7`.
- **`k418`** leaves the pre-existing unit test `denialofservice_tests/headers_sync_requires_blake2b`
  failing (it predates the fallback) and its own functional test never schedules the BLAKE2b fork,
  so on regtest the exclusion it exists to test is inert. Both fixed on `vibedev/k418-29` (tip
  `71e199f47564`); the whole `denialofservice_tests` suite and
  `p2p_blake2b_prefork_peer_policy.py` pass.
- Re-assembled to a fixed point and republished as `29.x-vibe` = `c073d0fe5c`. Full
  `test_bitcoin`, `feature_torcontrol.py` and `p2p_blake2b_prefork_peer_policy.py` pass.
  Release notes gained a bullet for the lost-connection warning.

Chain (… → relnotes, 2026-12-10): `k523 … k439 → v5 → v6 → (delete_release_notes_fragments) →
vibedev/vibe_branding-29 → (bump_version) → vibedev/vibe_relnotes-29` = `c073d0fe5c`.

### Candidate updates (2026-12-16)

- **Closed-PR sweep.** With the open upstream surface exhausted, a closed-but-unmerged sweep
  enumerated 205 closed PRs on `bitcoinknots/bitcoin`; 146 were already referenced here and 7
  of the remaining 8 turned out to be inside the base tag already (the 2026-05-08 set, `#453`,
  `#242`). One survivor: **`k533`** (ZBTC identity/docs/a dormant ASERT helper). See
  `candidates/k533.md`. The closed surface is now as exhausted as the open one.
- **`k533` staged** on `vibedev/k533-29` (tip `6e048d2ccfb5`), rebased from the base tag.
  Screened PASS (no B1–B4; the ASERT helper is unreferenced, so no S1) and audited LLM-only.
  Deviates twice: the secp256k1 module sources are reset to the vendored upstream form (the
  branch silently drops the ellswift secret-key overflow arm and the schnorrsig nonce
  memclear), and `README.md` keeps Vibe's identity/routing text with the ZBTC material folded
  in below as a declared non-consensus design target.
- **Branding step extended** (`vibedev/vibe_branding-29` `41dda6177111`) to carry the same
  README, since both steps own that file; without it every assembly run hits the same
  textual conflict.
- **`contrib/circular-dependencies.py` fix has fallout.** The dead `return` had hidden every
  cycle, so the repaired checker reports 29 genuine ones (mostly Core/Knots baseline) and
  `lint-circular-dependencies.py` fails outright. Knots had emptied the expectation list;
  the current set is restored on `vibedev/k533-29` so the lint is usable again.
- **`sys/auxv.h` restored for POWER8.** The duplicate-include cleanup removes it from
  `src/crypto/sha256.cpp` because the ARM block above already has one, but the two are
  different `#if`s and the POWER8 path calls `getauxval(AT_HWCAP2)`. An x86 build cannot see
  it; restored on the integration branch.
- **The `zbtc-core/` skeleton had never linked.** Its CTest target defines `main` twice (in
  `tests/test_version.c` and `tests/test_bytes.c`), so nothing had ever been run, and once it
  linked `test_round_trip()` turned out to return the success conjunction while its caller reads
  non-zero as failure. Both fixed on the integration branch; `ctest` passes. Dormant subtree, not
  in the node build.
- Re-assembled to a fixed point (no conflicts) and republished as `29.x-vibe` = `3c1c784729ba`.
  `make -j12`, the full `test_bitcoin` suite, `feature_torcontrol.py`,
  `p2p_blake2b_prefork_peer_policy.py` (v1+v2), `wallet_createwallet.py`,
  `feature_fee_estimates_persist.py`, `lint-circular-dependencies.py` and the standalone
  `zbtc-core` `ctest` all pass.
  `lint-include-guards.py` still fails on `src/mapport_hooks.h` — pre-existing since `k232`,
  not caused by this pass. Release notes gained the ZBTC paragraph plus changelog lines.
- Known and deliberately left: the `#533` author closed the PR 24 h after opening it with no
  comments, and the branch is deleted (head kept only by `origin-pull-k/533/head`).

Chain (… → relnotes, 2026-12-16): `k523 … k439 → v5 → v6 → (delete_release_notes_fragments) →
vibedev/vibe_branding-29 → (bump_version) → vibedev/vibe_relnotes-29` = `3c1c784729ba`.

### `k533` reverted; the non-coin part kept as `v8` (2026-12-17)

- **Decision: Vibe is not doing coins.** `k533` is one author's brand-new chain with a founder
  premine and no consensus wiring; it passed the screen only because nothing is enforced yet.
  `k533` is **out of the tree whole** — README, the 12 `doc/ZBTC_*.md`, both SVGs, the dormant
  ASERT helper and its unit test, and the `zbtc-core/` skeleton. `candidates/k533.md` keeps the
  record; the line is gone from the spec.
- **Three genuine defects it buried are staged instead**, as `BitcoinVibe/bitcoin` **PR #9**
  (spec id `v9`, on `vibedev/v8-29` tip `4b173bea1c`, rebased from the base tag with
  `Github-Pull`/`Rebased-From` trailers): the dead `return` in
  `contrib/devtools/circular-dependencies.py`, and two CI defects — `ci.yml` reads
  `needs.runners.outputs.provider`, which the job never declared, so the warp-runner arm was
  unreachable, and its `concurrency` group was `github.run_id`, unique per run, so
  `cancel-in-progress` never fired. The expectation list is Vibe's own work.
- **Ordering caveat on that lint.** `v9` sits at the end of the candidate list, but four of the
  29 cycles it records come from candidates merged *before* it, so the list is green at the
  assembled positions and red at the branch tip in isolation (four "no longer present"). It is
  green where it matters.
- **Branding and release notes trimmed.** `vibedev/vibe_branding-29` drops its second commit and
  is back to `35bb33a8c9`; `vibedev/vibe_relnotes-29` (`4f2a3ba441`) describes the revert and the
  three kept fixes instead of the coin.
- Re-assembled to a fixed point and republished as `29.x-vibe` = `dff84acfb4`. `make -j12`, the
  full `test_bitcoin` suite, `mempool_script_whitelist.py`, `wallet_createwallet.py`,
  `feature_fee_estimates_persist.py` and `lint-circular-dependencies.py` pass;
  `lint-include-guards.py` still fails on `src/mapport_hooks.h` (pre-existing since `k232`).
- **`k481` was force-pushed** with a new commit (`70365b8d8d`, saturate the priority fee delta
  with `SaturatingAdd`) whose context assumes the fee-before-scripts block that `k481` itself
  adds; replayed on top of the branch as `ee72f2f5eb` rather than underneath, so no conflict.
  `vibedev/k481-29` and its pin are updated.
- **The PR was first opened wrongly and had to be redone.** It was opened as `luke-jr` (the
  `-vibe` PAT) with a head commit identical to `vibedev/v7-29`, the branch the spec merges, so
  GitHub marked it **merged** on publish — and a merged PR cannot be reopened. Redone as **#8**,
  opened by `bitcoinvibe[bot]` from the separate branch `BitcoinVibe/v7-29`; #7 stays as a closed
  record with a pointer. See the 2026-12-18 entry for the final base-branch fix (#9).
- **`check-spec-pins.sh` learned the assembler's `!` upstream** while an empty marker commit was
  tried on #8's head: the guard strips `!` and skips the derived PR ref for that pin, exactly as
  `get_latest_upstream` does. Still supported, though `v9` no longer needs it (2026-12-18).

Chain (… → relnotes, 2026-12-17): `k523 … k439 → v5 → v6 → v8 → (delete_release_notes_fragments) →
vibedev/vibe_branding-29 → (bump_version) → vibedev/vibe_relnotes-29` = `dff84acfb4`.

### `__PR_target` branch; PR #9; `k481` force-pushed again (2026-12-18)

- **New `BitcoinVibe/__PR_target` branch.** A single commit, the latest Knots tag
  (`v29.5.1.knots20260508`, `b4c8f9f4aa`), advanced only when the release base moves. Vibe-origin
  PRs target it instead of `29.x-vibe`: the diff is then the candidate's real delta (three files,
  instead of zero once the head commit became a parent of the published merge), and a publish
  cannot mark the PR merged because GitHub only checks the PR's own base. Rule: re-target a PR to
  `__PR_target` before pushing an assembly that includes it. `AGENTS.md` and
  `PROCESS-IMPROVEMENTS.md` §33 updated.
- **PR #9 replaces #8 and #7** (spec id `v9`, branch `vibedev/v8-29` at `4b173bea1c`). #8's head
  `BitcoinVibe/v7-29` was deleted; intermediate branches belong in `BitcoinVibe-devel`. #9 is
  opened by `bitcoinvibe[bot]` with its head in `BitcoinVibe-devel/bitcoin` and its base
  `__PR_target`, so `BitcoinVibe/bitcoin` holds only `29.x-vibe` and `__PR_target`. It needed
  GraphQL `createPullRequest` with `maintainerCanModify: false` — REST and the default `true`
  fail with `fork_collab`. #7 and #8 stay closed with pointers, labelled `vibe-merged`. The pin
  is `origin-pull-v/9/head`; release notes say `vibe#9` (`vibedev/vibe_relnotes-29` =
  `51f65d03fa`).
- **`k481` force-pushed again** (`70365b8d8d` → `5392b6598c`): the fee-delta saturation commit's
  functional case now drives an unknown 1-of-11 carrier through the shape check on nodes 0 and 2
  instead of a plain P2WSH spend. Replayed on `vibedev/k481-29` as `26cc187940`; only
  `test/functional/mempool_script_whitelist.py` changes in the published tree, and the test
  passes.
- Re-assembled to a fixed point and republished as `29.x-vibe` = `ada29f1f77` (intermediate
  publish `b9473d4318` carried only the `k481` test change; the tree differs from `dff84acfb4`
  in that one test file plus the `vibe#9` release-note references). PR #9 remains open, base
  `__PR_target`, three files changed.

Chain (… → relnotes, 2026-12-18): `k523 … k439 → v5 → v6 → v9 → (delete_release_notes_fragments) →
vibedev/vibe_branding-29 → (bump_version) → vibedev/vibe_relnotes-29` = `ada29f1f77`.

## References

- [`TUTORIAL.md`](https://github.com/privkeyio/knots-assembly/blob/sub-knots/TUTORIAL.md)
  in `privkeyio/knots-assembly` — the canonical "reproduce Knots, then build your own
  sub-Knots" guide, and the source of the git-config gotchas above. Part 1 reproduces an
  official release with `./.ci/run-all.sh <tag>` (which resets each branch to the commit
  the release merged, so later branch movement doesn't matter); Part 2 builds a custom
  spec by hand.
- `extract-remotes.pl` (in `knots-assembly`) prints the git remotes a spec's branch column
  needs. It omits the PR-head refs and any `last=<sha> <branch>` ref, so fetch those
  separately. It predates `v###` ids and does not know about `origin-pull-v`; add that
  remote by hand (see "Vibe remotes and repos").
- Spec-line conventions from the tutorial: a branch containing `/` **must** carry
  `last=<sha>`; an `n/a` line (no PR to watch) must name the watched branch after the sha,
  `last=<sha> <owner>/<branch>`.
- Conflict handling (Part 2): resolve once in **your own** merge branch on top of the line
  it conflicts with, and spec that branch while still watching the author's branch after
  `last=` (as `k451` does in the 29.4.3 spec). This is the same method as
  "Candidate workflow" step 4 above.
