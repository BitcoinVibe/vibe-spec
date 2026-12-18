# Process improvements (proposed)

These are proposals, deliberately kept **out of scope** for the initial assembly. Each
is a candidate change to the tooling or workflow, not to the Vibe spec.

## 1. Surface PR state (open/closed) in the status tooling

`check-pr-updates.pl` reports activity (`updated_at`) and `head.label`, but not whether
a PR is open, closed, or merged. Requirement: candidates whose upstream PR is **closed**
must still surface. Proposal: add a `state` (open/closed/merged) and `merged_at` column,
and flag closed-without-merge PRs prominently.

## 2. Read comments on closed PRs

The requirement is to read comments on closed PRs too (both in the Vibe repo and in
Luke's `tmp` tracking repo). Proposal: have the status tooling dump the last N comments
for closed PRs into the candidate notes template automatically.

## 3. `assemble-knots-resolutions/` vs. integration-branch resolution

The driver's conflict path still looks in `assemble-knots-resolutions/` for
`.diff`/`.res` autoresolvers. The adopted policy is the opposite: pre-resolve conflicts
on integration branches and never use a resolutions directory. Proposal: add a
`--no-resolutions` (or `--strict-clean`) mode that fails instead of offering the
resolutions directory, so the deprecated path cannot be used by accident.

## 4. Poison check is Core-master-based

`handle_checkout` derives the poison commit from `..master --first-parent`, i.e. the
oldest Bitcoin **Core** commit not in the base. For a released-Knots-tag base this is a
poor fit (it is not the Knots dev tip). Proposal: allow a configurable poison ref
(e.g. the Knots `29.x-knots` branch), or disable poison explicitly when building from a
released tag. Currently it happens not to flag the candidates, but that is incidental.

## 5. Reproducibility of local-only branches — done

The spec used to reference local-only branches (`vibe_branding-29`, `vibe_relnotes-29`,
`btrfs-nocow-29`), so it could not be assembled on another machine. **Done:** the
intermediates are published to `BitcoinVibe-devel/bitcoin` (fetched as the `vibedev`
remote, `--no-tags`) and the spec now names them `vibedev/...` with `last=`. Renaming a
branch changes the merge message, so the spec (and the assembled hashes) were regenerated
at the same time; two consecutive runs are byte-identical. `BitcoinVibe/bitcoin` keeps
only the release branch `29.x-vibe` plus the upstream tags.

## 6. Machine-checkable audit manifest + CI

Proposal: emit a manifest that maps each spec id → its `candidates/<id>.md` →
its assembled hash, and add a CI job that re-runs the assembler and asserts it
reproduces the committed hashes. This makes both "the merges are clean" and "every
merged candidate was audited" continuously true rather than point-in-time.

## 7. `last=` target for closed PRs

`refs/pull/N/head` freezes when a PR closes, so `last=` must name the real head branch
(the driver already auto-adds `origin-pull*/N/head` as an extra candidate). For closed
PRs, additionally record the commit the PR closed at, so a later force-push/rename of the
branch is detectable.

## 8. `(bump_version=...)` is deterministic — but only with `lastapply no-merge`

**Correction to an earlier note.** At first it looked like the `n/a (bump_version=...)`
pseudo-directive churned hashes: with no directive, each run does
`git merge --no-ff --no-commit <stored-hash>` before rewriting the version, so the stored
hash is added as an extra merge parent and the commit hash changes every run. That is
exactly the same for every `(cherrypick=...)` step, not just the version bump.

The fix is to put `lastapply no-merge` at the top of the spec. That makes the driver skip
the stored-commit merge entirely, so the pseudo-directive (and every branch step) becomes
a **fixed point**. Note this is **our own choice, not copied from Knots**: Knots ships the
line *commented out* (`#lastapply no-merge`, line 2 of both its rolling `knots-next-29.spec`
and its frozen release specs). Verified with an isolated spec containing only a
`bump_version` line:

```
without lastapply no-merge:  run1 82487e4727  run2 5ed3329e47  run3 994a247021  (churns)
with    lastapply no-merge:  run1 82487e4727  run2 82487e4727  run3 82487e4727  (stable)
```

**Adopted:** `lastapply no-merge` in `vibe-next-29.spec`, and the version bump is done
with Knots' `(bump_version=knots20260508.vibe20261130)` pseudo-directive (the temporary
`vibe_version-29` branch workaround is dropped). Two consecutive runs now produce
byte-identical specs.

## 9. Non-interactive conflict prompts spin and can fill the disk

The conflict prompt at `assemble-knots.pl:1181` is `$res = <>`: with stdin not a TTY, `<>`
returns `undef` immediately, so the `while ($res !~ /^[123]$/)` loop spins forever printing
warnings — **~0.5–1 GB of log per second**. In one incident this filled a 4 TB scratch disk
to ~2 TB; earlier it filled the root disk (40 GB).

The trigger in that incident was self-inflicted: a branch (`vibe_relnotes-29`) had been
amended while its old merge hash was still stored, so the driver tried a second merge (old
vs. new release notes) → conflict → loop. (With `lastapply no-merge` from item 8, that
particular `merge_more` path is not taken.) But *any* genuine conflict would have the same
effect, so the hazard is general.

**Adopted mitigations (always use these):**
- Run the assembler with a file-size cap and an abort answer on stdin:
  `( ulimit -f 51200; yes 2 | perl assemble-knots.pl ... )`. `yes 2` makes any conflict
  abort immediately instead of looping; `ulimit -f` bounds the log if anything else runs
  away.
- Write scratch to `$SCRATCH`, not the root filesystem.

**Proposal:** make the driver treat non-interactive stdin (not a TTY) as "abort" rather
than reading `undef`; and write the outspec only on success, so a failed run cannot leave a
partial spec behind.

## 10. Pin the assembler revision

Reproducibility depends on the assembler as much as on the spec and branches: a different
`assemble-knots.pl` can produce different commits. The official `assemble-knots` submodule
in `knots-assembly` is pinned at
`892ab94e9ca71d11af07155daf43a398720ce43e`, and our checkout matches it (the file is **not
free software**). Proposal: record the assembler revision in this repo (e.g. in the spec
header) and have the CI job from item 6 assert it before reproducing. Same for the
reference spec/tooling revision (`luke-jr/tmp@knots-spec`).

## 11. Monitor the Vibe repo (PRs and issues) — tooling done, use ongoing

`BitcoinVibe/bitcoin` is an inbound channel: LLM/unreviewed PRs and *all* issues land
there (per the routing in `PULL_REQUEST_TEMPLATE`). It is now watched with
`spec/check-vibe-activity.{pl,sh}` — the companion to `check-pr-updates.pl`, which watches
the *upstream* PRs a spec references. It lists every open PR/issue with labels and the PR's
`mergeable_state`, prints activity since the last run, and saves `updated_at` state in
`spec/.vibe-activity-state` (untracked).

Policy (adopted): an open PR is an unreviewed change staged in Vibe. It stays **open** until
the change is *moved upstream to Knots after human review*; it is closed **only on
rejection** (a banned concept, or malicious/obfuscated code). Two repo labels encode this:
`vibe-merged` (already assembled into `29.x-vibe` — *not* a review signal) and `rejected`
(the only thing that closes a PR).

Open items:
- ~~A `v###` spec id makes the assembler derive `origin-pull-v/<N>/head`, but no
  `origin-pull-v` remote exists~~ **Done**: added the `origin-pull-v` remote
  (`BitcoinVibe/bitcoin`, `+refs/pull/*/head:refs/remotes/origin-pull-v/*/head`); the `v1`
  spec line now carries `last=322986217bea origin-pull-v/1/head`, so it validates without
  `--skip-update-check`. (`extract-remotes.pl` still omits it — add it by hand.)
- ~~`check-vibe-activity.pl` reports only an item's `updated_at`, not its *comments*~~
  **Done**: it now prints each item's trailing comments (`--comments N`, default 3) and
  lists closed items too (a closed PR means *rejected* — read its comments).
- **Done (2026-12-01):** `spec/triage.sh` is the single entry point: it refreshes the
  spec-referenced remotes (`--no-tags`) and runs **both** monitors, printing an **"action
  needed"** report that separates new/changed-since-last-scan from merely open items. A
  user crontab entry runs it **every 30 min**, appending to
  `$SCRATCH/vibe-triage.log` (remove with
  `crontab -l | grep -v vibe-triage | crontab -`).
- ~~**Blocker (needs a human decision):** `check-pr-updates.pl` builds its first-seen
  baseline from the *committed spec history* of its checkout, so against `vibe-next-29.spec`
  in `knots` it dies (`exists $firstseen{$pr}`); `triage.sh` reports `UNAVAILABLE` and
  carries on.~~ **Done (2026-12-02):** `run-triage-with-app.sh` now points
  `VIBE_UPSTREAM_REPO`/`VIBE_UPSTREAM_SPEC` at the `luke-jr/tmp@knots-spec` tracking clone
  (`$SCRATCH/tmp-knots`) when it is present, and `triage.sh` fetches that clone
  `--no-tags` alongside the spec-referenced remotes. The 08:00 run reports
  `upstream PR movement: 672 line(s)`. (The tool still never persists its cache, so it
  re-fetches each run — acceptable at a 30-minute cadence.) Note the clone's CWD is what
  feeds the `git log -p` first-seen baseline, so the env vars must point *there*, not at the
  `knots` checkout; a `NOT FOUND` line for a bare 5-digit number is the `\d{5}` matcher
  catching a DOC-url fragment, not a real PR.

## 12. GitHub Actions never run on the Vibe forks

Symptom (2026-12-01): `BitcoinVibe/bitcoin` and `BitcoinVibe-devel/bitcoin` report
`actions/permissions` = `enabled`, the `CI` workflow as `state: active`, and receive
pushes + PRs, yet `actions/runs` is `total_count: 0` and the workflow badge reads
`no status`.

Cause: both repos are forks, and a fork's workflows do not execute until they are
enabled once. This gate is invisible to the REST API — `enabled` stays `true` and the
workflow stays `active` — so `total_count: 0` combined with `fork: true` is the only
API-visible tell. No banner is required and none is part of the cause; the earlier note
blaming a banner-announced auto-disable was wrong (no such banner appears, and
`showActionsNotEnabledBanner` is `false` even for healthy repos). That a different fork,
`luke-jr/bitcoin`, runs 269 workflows proves the account and org can run Actions in
forks, so the only variable is the one-time enablement of these two new forks.
(`BitcoinVibe/.github` is a non-fork with zero workflows, so it is not a counterexample.)

Fix, once, as an admin:

    Web UI:  https://github.com/<org>/bitcoin/actions/enable
             (or the Actions tab -> "Enable workflows")

    API:     PUT /repos/<org>/bitcoin/actions/workflows/ci.yml/enable
             (needs a PAT with Actions: Read and write; our fine-grained tokens are
             read-only on Actions and return 403)

To classify the rare case where no enable path is offered and the API enable is refused,
dispatch and read the status:

    POST /repos/<org>/bitcoin/actions/workflows/ci.yml/dispatches
    {"ref":"29.x-vibe"}

    204 -> gate / healthy, a run appears.
    422 "Actions has been disabled for this repository" -> GitHub has disabled Actions
    on the repo; only GitHub Support can re-enable it
    (https://support.github.com/contact).

Tokens: all three `~/.config/knotsai/github-token*` are fine-grained PATs with
`Administration`/`Contents` but **no `Actions: write`**, so even dispatch to test returns
403. Add `Actions: Read and write` (or use a classic PAT with the `workflow` scope) to
inspect/trigger CI programmatically once it is enabled.

See: github.com/orgs/community/discussions/211109 (fork gate not exposed via the API) and
.../210949 (silently disabled fork -> dispatch 422).

## 13. Rebasing keeps a Vibe PR open; merging or squashing can auto-merge it

**Incident (2026-12-01, `v2`).** The `v2` candidate (`BitcoinVibe/bitcoin` PR #2,
prune-refetch) was first integrated with `git merge --no-ff`, so the PR's original commits
stayed as ancestors of `29.x-vibe`. On the next push to `29.x-vibe`, GitHub saw the PR head
as reachable from the base branch and auto-marked PR #2 **merged** (timeline shows
`base_ref_force_pushed` → `merged` + `closed` in the same second). A **merged** PR cannot be
reopened: `PATCH /repos/BitcoinVibe/bitcoin/pulls/2 {"state":"open"}` returns 422
"The pull request cannot be reopened." So the rule that a Vibe PR "stays open until the
change moves upstream" was broken, and the base branch force-push that later removed the
ancestry did **not** un-merge it (the merged flag is permanent).

**Cause.** GitHub marks a PR merged when its head commit becomes reachable from the base
branch. A `git merge` keeps the original commits as ancestors; a **rebase rewrites the
SHAs**, so the original head is *not* reachable.

**Rules (adopted).**
- Integrate a candidate only by **rebasing** its commits onto the integration branch —
  **never `git merge` the candidate, and never squash** (squashing discards the author's
  commits under one; rebasing preserves them under new SHAs).
- Every rebased commit carries `Github-Pull: <owner>/<repo>#N` and
  `Rebased-From: <original-sha>` (the upstream Knots backport convention, e.g.
  `Github-Pull: bitcoin/bitcoin#35294`). A commit that already carries genuine upstream
  trailers (a Core backport embedded in the PR) is left as-is.
- Before pushing, assert `git merge-base --is-ancestor <pr-head> 29.x-vibe` is **false**.
- **Scope:** the rule is mandatory for a **Vibe-repo** candidate (`v###`), whose PR base is
  `29.x-vibe` itself. An **upstream Knots** candidate referenced by its fork branch
  (`k###`) is merged by the assembler as usual — its PR base is `29.x-knots` in
  `bitcoinknots/bitcoin`, a different repo, so merging it into `29.x-vibe` cannot
  auto-merge it. When a `k###` candidate *conflicts*, its conflict resolution still uses a
  **rebased** `vibedev/<id>-29` integration branch (same trailers).

**If a PR has already been auto-merged:** reopening is impossible; the options are a
replacement tracking PR from the still-existing head branch, or a GitHub Support request.
**Decision for `v2` (2026-12-01): leave the PR closed and document only** — no replacement
PR. Prevent future occurrences with the rebase rule.

## 14. Never skip the update check

The assembler validates every `last=<sha>` against the live upstream and aborts with
"needs updates from upstream" (or fails to resolve the pin) when a candidate has moved or
the pin is wrong. `--skip-update-check` hides exactly that, so it must not be used for the
canonical run.

**Incident (2026-12-01).** The canonical spec's `k389` line (and its own note, which had
the correct value) carried a mistyped pin `last=a0ad435876b4`, which is not an object in
the repo; the real head is `a0bd435876b4`. Every `--skip-update-check` run accepted it
silently. The canonical command (`AGENTS.md` §4, `README.md` "Running the assembler") now
runs the update check by default, so a bad/stale pin is a hard error. `/tmp`-style
throwaway diagnostics may still pass the flag; the committed spec must come from a run
that did not.

Corollary: the check is only as fresh as the last fetch — fetch the referenced refs first
(`spec/triage.sh`, which refreshes the spec-referenced remotes), since the driver only
auto-fetches when given `-f`.

## 15. Upstream write is comment-only, via a role-less machine account

Vibe's **only** write on `bitcoinknots/bitcoin` (and any other upstream repo) is a
**comment**, posted by the dedicated machine account **`luke-jr-bot`** through
`tools/upstream-comment.sh` (token in `~/.config/knotsai/upstream-comment-token`, a classic
PAT with `public_repo`). That account has **no role** on the repo, so it can comment but
cannot label, close, assign, push code, or touch CI. Anything beyond a comment is drafted
(`spec/upstream-reports/`) for a human to post; upstream stays read-only for everything else.

**Why not the `BitcoinVibe` App?** It is public and *could* be installed on `bitcoinknots`,
but an installation grants the App's **entire** permission set (`Contents`, `Actions`,
`Workflows`, Issues/PR) — permissions are app-level, not per-installation — so it would carry
far more than commenting.

**Why not a comment-only *token* alone?** An App's or fine-grained PAT's issue/PR permission
is atomic: `Issues: write` / `Pull requests: write` grant commenting **together with**
labelling, closing, and assigning, and there is no comment-only sub-permission. Fine-grained
PATs also cannot contribute to public repos where the account is not a member, so they cannot
stand in here either.

**What makes comment-only possible — a role-less *user* account.** For user accounts, GitHub
gates labelling/closing/assigning on the repository **role** (Triage or higher), *separately*
from the right to comment: any signed-in user who can read a public repo may comment, while
those actions need the role. So `luke-jr-bot` — a *classic* PAT (`public_repo`) on an account
with no role on the repo — comments but is denied labels/closes. (The scope is required: a
classic PAT with no scopes can only read and gets `403 Must have admin rights to Repository`.)

**Decision + evidence (2026-12-02).** The App was confirmed unable to write upstream
(`403 Resource not accessible by integration`); the retained `luke-jr` token in `github_auth`
is read-only (`403 Resource not accessible by personal access token`). Verified for
`luke-jr-bot`: `GET /repos/bitcoinknots/bitcoin` → `pull:true, push:false, triage:false`;
label-create → `404`; an empty-body comment probe on `#481` → `422` (can comment). The
comment-only account is therefore the sanctioned upstream reporter.

**Report each issue once.** The record of every comment posted lives in
`spec/upstream-reports/<id>.md`. Check it (and the target's existing comments) before posting,
and **never re-file the same issue**; `tools/upstream-comment.sh` refuses an identical
(whitespace-normalised) body, and its `--allow-duplicate` exists only for when a human
explicitly asks for a re-check. **A finding a human has already raised is not ours to repeat** —
read the PR's reviews and inline comments first, and if a reviewer (e.g. kwsantiago/jasonsopko)
has already said it, drop it or credit it and add only the new part. Posted so far (2026-12-02):

- [bitcoinknots/bitcoin#481](https://github.com/bitcoinknots/bitcoin/pull/481) — one comment
  (after editing): the `#470` test `script_DatacarrierBytes_tx_verified_keys`, credited against
  kwsantiago's `policy.cpp:710` note and jasonsopko's NACK. A second comment (the unused
  `ShapeCtx` accessors) was posted and then **deleted** because kwsantiago's inline review at
  `scriptshape.cpp:97` already raised it.
- [bitcoinknots/bitcoin#527](https://github.com/bitcoinknots/bitcoin/pull/527) — the conflict
  with `#481`: its `script_DatacarrierBytes_tx_unproven_keys` expectations predate k481's
  field-budget floor, and the branches also conflict at the source level.

## 16. A candidate edit to `doc/release-notes.md` breaks the release tail — drop it

  **Found 2026-12-02** while staging `k338` (bitcoinknots/bitcoin#338). The candidate's first
  commit added a "Block creation" bullet to `doc/release-notes.md`. Vibe's release tail ends by
  merging `vibedev/vibe_relnotes-29`, which **replaces that file wholesale** (verified: the
  staged tree's copy is byte-identical to the relnotes branch's version, and all 48 other staged
  candidate branches leave the file untouched). A candidate hunk in that file therefore
  (a) conflicted in the release-tail merge — the assembler aborted; and (b) would have been
  discarded anyway, because the relnotes branch overwrites it.

  **Rule.** A candidate's `doc/release-notes.md` change is **ephemeral**. Drop it from the
  integration branch (rewrite the commit that carries it so the file never appears in the
  branch diff); capture the content by hand in Vibe's own release notes at release time
  (AGENTS.md §7). Do **not** try to keep both sides — the release tail is a full replacement,
  not a merge. This is a deliberate divergence from the upstream candidate, so note it in the
  candidate's `.md`.

## 17. Integration branches must CHAIN where candidates overlap

  **Found 2026-12-02** staging the open-PR batch `k199,k280,k338,k261,k279,k326,k343`. All were
  rebased onto the same base (`0836a2ae62`), which is fine when their deltas are disjoint. But
  `k343` and `k280` both rewrite `src/kernel/mempool_entry.h`, `src/policy/settings.cpp` and
  `src/test/fuzz/util/mempool.cpp`, so merging `k343` onto the accumulated result (which already
  contains `k280`) conflicts, and the assembler aborts.

  **Rule.** As with the deferred set (`k313` placed after `v3` because both rewrite
  `src/net_processing.h`), an integration branch that overlaps a *previous line in the same
  batch* must be **rebased onto that line's accumulated result** (the pre-release-tail tip), not
  onto the shared base — the merge then becomes a clean fast-forward. The assembler's commits
  are deterministic (`timestamp` pin + `lastapply no-merge`), so a tip computed by a trial
  assembly is reproducible and can be used as the rebase target; preserve it as a local ref
  until the final run. The rebase resolves the overlap as a hand-union of both features (here:
  `m_extra_weight` from `k343` renamed `m_base_extra_weight`, plus `k280`'s
  `m_coinblocks_weight_discount`/`m_cached_coin_age`).

## 18. Our own `29.x-vibe` force-push shows up as "changed" on every staged PR

  **Found 2026-12-02.** Each publish of `29.x-vibe` is a force-push, which GitHub records on
  every open PR whose base is that branch as a `base_ref_force_pushed` event and bumps the
  PR's `updated_at`. `check-vibe-activity.pl` compares `updated_at`, so every publish makes
  all staged Vibe PRs (`#1`, `#3`, `#4`, …) reappear as **"NEW/changed since last scan"** —
  e.g. the 08:00 triage reported `NEW/changed since last scan : 3` with all three PRs stamped
  at the publish second, while `check-vibe-activity` itself showed **no new comment or label**.

  **Triage rule.** Three staged PRs all timestamped at *the same second as our last push*,
  with no new comment/label and no head movement, are **self-inflicted noise** — the publish
  of `29.x-vibe`, not inbound work. Do not chase them; the state file has already advanced,
  so the next run will not repeat it. **Proposal (not done):** have `check-vibe-activity.pl`
  ignore a `base_ref_force_pushed`-only change (read the item's events, and treat a PR whose
  only change is our own App force-pushing the base as unchanged).


## 19. A candidate may already be satisfied by the accumulated tree — check before staging

  **Found 2026-12-02.** `#138` (fix `CONTRIBUTING.md` links to point at Knots) looked like a
  trivial, screen-clean, audit-benign candidate. But the accumulated tree already contained a
  staged PR (`k314`, "CONTRIBUTING.md for Knots") that had **already made every edit `#138`
  intended**. Replaying `#138`'s single commit conflicted in three `CONTRIBUTING.md` regions,
  and in every one the resolution was simply the base content — the file ended **byte-identical
  to the base**, i.e. an empty delta, so there was nothing to stage.

  **Rule.** Before creating an integration branch, replay the candidate's own commits in a
  throwaway worktree and check the result against the base. If the replayed tip's diff is empty
  (or contains nothing the base lacks), the candidate is **REDUNDANT**, not staged — record it
  in its note and in `pending.md` alongside the REJECT/DEFER sets. This is the same reasoning
  that already drops individual redundant *commits* inside a batch (`k96`'s
  `doc/build-unix.md` hunk, `k199`'s upstreamed tests, `k343`'s duplicate `#342` commit,
  `k279`'s dbcache commit); item 19 just extends it to a whole candidate. A candidate that
  conflicts *only* against a newer base but still applies nothing new is likewise redundant
  (cf. `#249`), and a candidate whose content the base already has is why `check-pr-updates`
  and the fixed-point test matter — the tree, not the PR's open/closed state, decides.

## 20. Triage's refspec derivation mistook all-digit result hashes for PR ids

  **Found 2026-12-02.** `triage.sh` refreshes only the refs the spec references: it scans the
  spec for bare PR-id tokens (`kNNN`/`vNNN`/`NNN`) and turns each into a
  `refs/pull/<N>/head` refspec. The matcher was `^[kv]?[0-9]+$`, which also matched a
  **column-3 result hash that happens to be all digits** — e.g. `v1`'s result `2775704319`
  and `k418`'s `8866589919`. That emitted refspecs for nonexistent upstream refs
  (`refs/pull/2775704319/head`), and `git fetch` then **aborts the whole per-owner fetch**
  (`fatal: couldn't find remote ref …`) — so the `origin-pull` refresh failed on **every**
  triage run ("refs: fetch origin-pull reported errors") and the Core PR ref it needs
  (`origin-pull/35975/head`, for `k500`'s `(CHECK-LAST)`) was never refreshed. A plain
  `git fetch --prune origin-pull` would also drop that manually-fetched PR ref, aborting the
  assembler.

  **Fix.** (a) Cap the token length — `^[kv]?[0-9]{1,6}$` — so a 10–12 char all-digit result
  hash can't be read as a PR id (real ids here are ≤ 6 digits). (b) Add a **targeted**
  refspec for the one Core PR ref the spec needs
  (`+refs/pull/35975/head:refs/remotes/origin-pull/35975/head`) so a normal `git fetch
  --prune origin-pull` keeps it instead of pruning it. A wildcard `refs/pull/*` refspec is
  deliberately **not** used — that would pull tens of thousands of Core PR refs. Both are in
  place; the `origin-pull` refresh now derives exactly the one legitimate refspec and
  succeeds.

## 21. `check-pr-updates` cached PR JSON with no expiry, hiding upstream movement

  **Found 2026-12-02.** The upstream-movement monitor runs `check-pr-updates.pl`, which caches
  every PR's JSON under `$SCRIPT_DIR/geninfo-to-html-cache/` and reads it back on a bare
  `-e` check (**no** mtime/age test) — hence its own `Remember to wipe cache!` warning, i.e.
  the *caller* is responsible for wiping. `triage.sh` omitted that wipe. With the cache
  directory present, every PR's `updated_at` is frozen at the last run, so a PR updated since
  then never shows movement and the monitor silently goes stale — the worst kind of monitor
  failure. (The `triage.sh` report even filters that warning out of the "reason" line, which
  masked it.) With the directory *absent*, the fetch simply re-runs each time (correct but
  slow), which is why the issue only bites once the dir exists.

  **Fix.** `triage.sh` now manages the cache itself, inside the `DO_UPSTREAM` branch: it wipes
  and re-creates `$SCRIPT_DIR/geninfo-to-html-cache` and, after a successful run, stamps
  `.vibe-last-fetch`. It then **reuses** that cache for `VIBE_UPSTREAM_CACHE_TTL` minutes
  (default 60) before wiping again. A full fresh scan is ~1000 PRs (the tool fetches every PR
  its tracking clone references, via the **PAT** — not the App token — as HTTP Basic auth), so
  re-fetching on every 30-min cron run was minutes of work and ~2000 calls/hour; the TTL
  roughly halves that (a 30-min cron re-fetches every other run) and bounds movement-detection
  latency to one TTL. The stamp records the last *fetch*, never a reuse, so reuse can't extend
  the window indefinitely. Verified: a fresh stamp reuses the cache in ~22 s (movement still
  reported); a stale stamp wipes (1000 → handful) and re-fetches. The interval is tunable via
  `VIBE_UPSTREAM_CACHE_TTL` (e.g. `0` forces a wipe every run, `120` re-fetches every ~2 h).

## 22. Left-over local `vibedev/*` branches silently shadow the spec's refs

  **Found 2026-12-02.** The spec references candidate branches as bare `vibedev/<name>` (e.g.
  `vibedev/k263-29` in a `last=` pin and as the branch the update check validates). Git
  resolves a short ref by trying `refs/heads/<name>` **before** `refs/remotes/<name>`, so a
  stale **local** branch of the same name shadows the remote-tracking ref the assembler means
  to merge. `git fetch` only updates `refs/remotes/vibedev/*`, never `refs/heads/vibedev/*`,
  so such a shadow does not track the remote and will drift as soon as a candidate moves —
  at which point the driver would merge (and the update check would validate against) the
  stale local copy, silently. The `knots` checkout had accumulated 15 local `refs/heads/
  vibedev/*` branches with exactly the spec's names; they happened to equal their remotes at
  the time (hence the fixed point still held), but the hazard was real.

  **Fix / rule.** After pushing an integration branch, delete the **local** branch, as the
  workflow already requires (so `git merge vibedev/<name>` resolves unambiguously to the
  remote-tracking ref). The 15 shadows were verified to have zero commits absent from their
  remotes and deleted; the three local-only `vibedev/v{1,2,3}-29` (no remote counterpart, not
  in the spec) were left for manual review. The spec re-assembled **byte-identical** after the
  cleanup, confirming the resolution change was inert. Keep `refs/heads/vibedev/*` empty.

## 23. A single transient fetch error aborts the whole upstream-movement scan

  **Found 2026-12-02.** The 18:30 cron reported `upstream PR movement: UNAVAILABLE — Fetching
  35239 info... at check-pr-updates.pl line 93, <> line 4.` `check-pr-updates.pl` `die`s outright
  if any one PR fetch fails to decode (`die $content unless $j->{title} ...`, line 98) — so one
  empty/HTML/rate-limited response from the GitHub API kills the *entire* ~1000-PR movement scan,
  losing every line of output. A direct re-run immediately afterwards completed normally (exit
  0, 672 lines), i.e. the failure was transient. Worse, the reported reason was useless: the
  `triage.sh` wrapper took the **first** non-`Remember to wipe cache` stderr line, which is
  `check-pr-updates.pl`'s per-PR progress chatter (`Fetching <pr> info...`), not the actual `die`
  message printed after it — so the "reason" named an arbitrary PR and hid the real error.

  **Fix.** `triage.sh` now (a) retries the tool **once** on failure, reusing the
  partially-populated cache (only the failing PR is re-fetched), before declaring the monitor
  `UNAVAILABLE`; and (b) extracts the reason from the **last** non-chatter stderr line (filtering
  both `Remember to wipe cache` and `Fetching .* info\.\.\. at`), which is the real `die` message,
  falling back to the raw last line if nothing else is present. Verified: a synthetic failure
  yields the `malformed JSON ...` line, and a full live run completes (exit 0, 672 lines, stamp
  refreshed). Retrying at the scan level (rather than patching upstream's `check-pr-updates.pl`
  per-PR) keeps the divergence from upstream tooling minimal and is enough for a transient fault.

## 24. `last=` pins had drifted to 10 chars; the assembler preserves them verbatim

  **Found 2026-12-02.** An audit of every `last=` pin in `vibe-next-29.spec` found **37 of 145
  were 10 hex chars**, not the **12** that `AGENTS.md` §4/§9 requires (the newer lines — `k500`,
  `k522`–`k524`, … — were 12; the older ones had drifted). The pins still validated (the driver
  prefix-compares `last=` to the live tip), so the fixed point held and nothing was broken, but
  the inconsistency was real. A confirming experiment showed the assembler **preserves `last=`
  verbatim**: editing one 10-char pin to 12 in a scratch spec and assembling produced a
  byte-identical output, so normalization is stable and must be done in the spec itself.

  **Fix.** Every 10-char pin was resolved to its full commit (`git rev-parse --verify
  <sha>^{commit}`) and extended to 12 chars — 32 unique hashes, 37 occurrences. The spec then
  re-assembled **byte-identical** with 0 "needs updates", and the assembled tip is unchanged
  (`311ec018b267`), so **no branch re-publish was needed**. Prose references in the notes and
  `README.md` (which mix 10-, 12- and 40-char hashes freely) were left as-is: `AGENTS.md` §9's
  12-char rule is scoped to `last=`, not to narrative text. Rule going forward: any new `last=`
  pin is 12 chars (`git rev-parse --short=12 <ref>`); re-audit
  `grep -oE 'last=.+' | length != 12` whenever the spec is edited by hand.

## 25. `vibeYYYYMMDD` is the sweep date — bump it whenever the release branch moves

  **Decided 2026-12-02.** The release suffix `vibeYYYYMMDD` records the date of the latest
  PR sweep that fed `29.x-vibe`, playing the same role `knotsYYYYMMDD` plays for Knots.
  It had sat at `vibe20261130` while the branch kept moving into December, so the version
  string and BIP 14 UA understated how current the branch was. Rule: whenever a sweep
  changes `29.x-vibe` (a candidate staged, a re-cut, …) bump `vibeYYYYMMDD` to **that day**
  in the spec's `(bump_version=...)` line, the spec `timestamp`, and the `spec/README.md`
  description — and update the opening line of `vibedev/vibe_relnotes-29`'s
  `doc/release-notes.md`, which names the version literally, plus that branch's `last=` pin.

  The version is a real branch change, not metadata: the `(bump_version=...)` step and
  everything after it (the release-notes step) are re-minted, so the assembled tip moves and
  the branch must be re-published with the lease guard. Bumping alone (no candidate changes)
  was done 2026-12-02: `vibe20261130` → `vibe20261202`, and the relnotes branch tip moved
  `ce3ddedc1958` → `a338c311e8a7`.

## 26. Publishing `29.x-vibe` re-flags our own open PRs as "changed"

  **Observed 2026-12-02.** A force-push to the release branch emits a `base_ref_force_pushed`
  event on every open `BitcoinVibe/bitcoin` PR based on it (#1/#3/#4), bumping their
  `updated_at`. `check-vibe-activity.sh` keys "activity since last scan" on `updated_at`, so
  the next triage prints `NEW/changed: 3` — those *PRs*, not any new work. It is harmless: they
  are already `vibe-merged`, the monitor's "open, not yet `vibe-merged`" count stays 0, and a
  genuinely new comment would still show under the PR's trailing comments. No action needed;
  just recognise a base-move bump for what it is. (A monitor tweak could filter
  `base_ref_force_pushed`-only updates on already-`vibe-merged` PRs, but the current
  separation — `NEW/changed` vs `not yet vibe-merged` — already distinguishes them.)

## 27. The release-tail branding step cannot reach files a candidate adds

  **Observed 2026-12-03.** `vibedev/vibe_branding-29` (the release-tail branding line) is
  built on the **base tag** — its commits edit files that already exist there
  (`CMakeLists.txt`, `README.md`, `src/clientversion.cpp`, …). A candidate that *introduces*
  a new file containing the product name is therefore not branded: `v5`'s
  `src/qt/android/AndroidManifest.xml` hardcodes `android:label="Bitcoin Knots"`, so the
  built APK would ship named "Bitcoin Knots". The branding branch cannot create-then-edit a
  file it cannot see, so the rename is carried as a **Vibe-only fixup commit at the tip of
  the candidate's integration branch** (same pattern as v1/v3's Vibe-only fixups), not in
  the branding branch. Rule: when a candidate adds a user-visible name location, brand it in
  the candidate's own integration branch and note it in the candidate notes; do not try to
  extend the base-tag-based branding branch.

  This also covers **Knots-derived internal identifiers**, not just display strings: `v5`
  introduced the Android application id / Java package `org.bitcoinknots.qt` (and the node
  module `org.bitcoinknots.android`). Leaving those as "…knots…" would make the app
  indistinguishable from Bitcoin Knots' own Android app, so a maintainer asked for them to be
  rebranded too — carried in the same Vibe-only fixup as `org.bitcoinknots.qt.vibe` /
  `org.bitcoinknots.android.vibe`, with the JNI entry-point symbols, `exports.map`, Qt JNI
  class lookups, the manifest activity name, CMake `configure_file`/`QT_ANDROID_PACKAGE_NAME`,
  and the packaging/test scripts renamed in lockstep (a partial package rename is a silent
  runtime/build break). Class names (`KnotsActivity`, `Node`), asset filenames, and synthetic
  tool-test fixture names are out of scope and left alone. (A future improvement would be to
  rebuild the branding branch on the accumulated pre-release tree so it can brand
  candidate-added files generically.)

## 28. A by-hand `triage.sh` run reported the upstream monitor `UNAVAILABLE`

  **Observed 2026-12-03.** Running `spec/triage.sh` on the command line (without the cron
  wrapper) printed `upstream PR movement: UNAVAILABLE — Died at check-pr-updates.pl line
  142, <> line 21.` `check-pr-updates.pl` derives its `%firstseen` baseline from the
  **committed `.spec` history of the checkout it runs in** (`git log --reverse -p`), so it
  only works inside the Knots tracking clone `$SCRATCH/tmp-knots` (a clone of
  `luke-jr/tmp`, branch `knots-spec`), with **that clone's** `knots-next-29.spec` fed on
  stdin; a token present in the spec but absent from the CWD's `.spec` history trips `die
  unless exists $firstseen{$pr}`. The cron wrapper
  `tools/github-app/run-triage-with-app.sh` exported `VIBE_UPSTREAM_REPO`/
  `VIBE_UPSTREAM_SPEC` at the clone, so cron was healthy — but `triage.sh`'s own defaults
  fell back to the `knots` checkout + canonical `vibe-next-29.spec`, which has no matching
  `.spec` history, so a by-hand run died.

  **Fix.** `triage.sh` now auto-detects the clone exactly as the wrapper does (new
  `VIBE_UPSTREAM_CLONE`, default `$SCRATCH/tmp-knots`), pointing both
  `VIBE_UPSTREAM_REPO` and `VIBE_UPSTREAM_SPEC` at it when present and otherwise keeping the
  old fallback (which still reports `UNAVAILABLE` and carries on). It also now fast-forwards
  the clone's local `knots-spec` to `origin/knots-spec` after fetching — only when the tree
  is clean and the move is a fast-forward (`merge --ff-only`; never `reset --hard`) — since
  `check-pr-updates.pl` reads the **checked-out HEAD**, so a fetch that updated only
  `origin/knots-spec` would otherwise leave the monitor reading a stale spec.

  **Residual.** A genuinely transient single-PR fetch failure still surfaces as
  `UNAVAILABLE` for that one run (retried once, §23); that is expected, not a regression.

## 29. A staged candidate's release-notes entry can be forgotten; check coverage

  **Observed 2026-12-03.** Candidate `v6` (`BitcoinVibe/bitcoin` PR #6, "validation:
  connect one block per step on the background chainstate") was staged, assembled and
  published to `29.x-vibe`, but no entry for it was ever added to the release notes on
  `vibedev/vibe_relnotes-29`. The omission was found only by a human reading the notes.

  **Root cause.** `AGENTS.md` §5 (candidate workflow) ended at "assemble, publish, write
  the note, label the PR" — "the note" being the candidate's own `.md` — and never
  required a release-notes entry. Entries were written later, by hand, in batches, with
  nothing checking that a staged candidate was actually covered, so a missing line stayed
  invisible until someone read the notes.

  **Fix.** (a) §5 gains an explicit step: before publishing, the candidate must be covered
  in the release notes on `vibedev/vibe_relnotes-29` — the "Notable changes" prose when
  the change is end-user-visible, plus always a Knots-style summary-changelog line (per
  §7). (b) `spec/check-relnotes-coverage.sh` derives, for every candidate line in the
  spec, the release-notes reference it should produce and reports any that are absent;
  `spec/triage.sh` runs it on every scan (`release-notes coverage: OK` / `N missing
  (ids)`), so a gap surfaces within 30 minutes instead of at release.

  **Subtlety the checker handles: the spec id is not the PR number.** A candidate tracks
  an upstream PR by its *branch* (`last=... origin-pull-v/N/head`), and the notes must use
  that PR number. Spec line `v2` tracks `origin-pull-v/4/head`, i.e. `vibe#4`; `k263`
  tracks `origin-pull-k/263/head` → `knots#263`. Only when no such ref is present does the
  id name the PR (`kNNN` → `knots#NNN`, `vNNN` → `vibe#NNN`); `bare` lines are skipped.
  Orphan refs folded into another candidate (e.g. `knots#487` inside `k481`) are fine and
  are never reported.

## 30. A stale `last=` pin in Vibe's own spec is invisible to the upstream monitor

  **Observed 2026-12-05.** A user asked why Vibe had gone quiet. The monitors were all
  healthy, but two candidates whose upstream heads had moved (`k342`, `k481`) were sitting
  on stale `last=` pins; nothing had flagged them, and the next assembly would have aborted
  with "needs updates from upstream".

  **Root cause.** The upstream-movement monitor (`check-pr-updates.pl`) follows the Knots
  *tracking* checkout's rolling spec, not Vibe's `spec/vibe-next-29.spec`. A candidate that
  exists only in Vibe's spec — or that the tracking spec references by a hash fragment rather
  than a `kNNN` token — is invisible to it. So upstream PR movement that matters only to Vibe
  produces no signal, and a `last=` pin can drift unnoticed between assemblies.

  **Fix.** `spec/check-spec-pins.sh` reads Vibe's own spec, and for each `last=<sha>`
  derives the ref the assembler's update check would compare against (mirroring
  `get_latest_upstream` in `assemble-knots.pl`): the candidate's `origin-pull-{k,v}/N/head`
  and the explicit branch token after the sha. It compares those against the refs in the
  local `knots` checkout and reports any mismatch. It **never fetches** (another process may
  hold the repo; `triage.sh` has just refreshed the refs). `spec/triage.sh` runs it on every
  scan and prints `spec pin drift: OK` / `N stale (ids)`, so drift surfaces within 30 minutes.
  This is also why `AGENTS.md` forbids `--skip-update-check`: that flag is what let a bad
  `k389` pin hide once already.

## 31. A brand-new upstream PR is invisible until a spec references it

  **Observed 2026-12-06.** Told "you should be monitoring!", the operator pointed out that
  a fresh upstream PR had not been noticed. `bitcoinknots/bitcoin#531` (opened 2026-12-05)
  was in no report; it had only been found by hand.

  **Root cause.** Both existing monitors key off *references*. `check-pr-updates.pl` follows
  the candidates a spec mentions; `check-vibe-activity.pl` watches our own repo. A PR that
  nobody has referenced yet is in neither set, so it is invisible until someone happens to
  read the upstream open list. There was no monitor for the upstream *open-PR surface*.

  **Fix.** `spec/check-new-prs.pl` watches the upstream PR *heads* instead of references.
  The `origin-pull-k` remote already carries a wildcard refspec
  (`+refs/pull/*/head:refs/remotes/origin-pull-k/*/head`), so one fetch refreshes every PR
  head and git's own fetch output names the new/updated branches (`* [new ref]`,
  `  (forced update)` — the operator's hourly `git fetch` produces exactly these lines). The
  monitor reads those refs and diffs them against a saved seen-set
  (`spec/.vibe-new-prs-state`), which is more robust than scraping the human-readable fetch
  text: it reports a PR exactly once no matter *who* fetched, and it also catches a
  force-push to an already-seen candidate (the `k481`/`k342` class). It needs no token and
  touches no API. `spec/triage.sh` runs it every scan, prints
  `new/updated upstream PRs: N  (new X, updated Y)` and lists each head with its subject, so
  a candidate PR surfaces on the next scan — whether or not a spec references it yet.

  **Subtlety.** The comparison is deliberately *refs-against-state*, not a parse of the
  fetch output: another process (e.g. the operator's hourly fetch) may advance the refs
  first, and a text parse would then see nothing. It fetches on a TTL (default 60 min) to
  respect API/bandwidth etiquette, and still compares when it skips the fetch.

## 32. The spec tree lived on one unversioned disk; it is now a public repo

  **Observed 2026-12-10.** Asked to put the spec under git. Until then `spec/` (with
  `AGENTS.md`, `tools/`, `branding/`) was a plain directory: no history, no backup, and a
  candidate audit or a resolved conflict was only ever as durable as the machine.

  **Fix.** The workspace is a git repository, published as **`BitcoinVibe/vibe-spec`**
  (`origin`, public). It is public for the same reason the Vibe repos are: the spec is the
  provenance behind every staged change, and a Knots reviewer checking *why* something was
  merged should be able to read the note and audit rather than take a PR comment's word for
  it. Tracked: `AGENTS.md`, `spec/`, `branding/`. Untracked: `knots/` (its own checkout),
  `assemble-knots/` (not free software, so not redistributed), `tools/` (local
  authentication and wake plumbing), the upstream JSON cache and the triage state files
  (machine-local; `triage.sh` recreates the cache directory, and a fresh clone just
  re-baselines its state).

  **Naming.** The product is *Bitcoin Vibe Node*, and the established wording is "say
  **vibe**" — never `knots-fork`, `vibenode`, or `KnotsAI` (the App definition already
  warns against that one). `~/.config/knotsai/` keeps the older name because it is a local
  config path; the public repo is `vibe-spec`, descriptive because it holds the spec, the
  notes and the rules rather than any node source.

  **No paths or credentials in the published tree.** The repo does not disclose the
  account name, the filesystem layout or absolute paths: docs say `~/KnotsAI`,
  `$SCRATCH` (default `$XDG_CACHE_HOME/vibe`, overridable in the gitignored
  `spec/triage.local.sh`) and `$HOME`-relative token locations, and the
  scripts use the same defaults. `tools/` — the GitHub App, token minting, the askpass
  helpers and the wake trigger — stays local, so what the public can read is the method
  and the provenance, not the authentication setup. The exception is the monitors in
  `spec/`, which are the method and therefore published; they name token *files*, never
  values.

  **Creation needs a human.** Creating a repo inside a `BitcoinVibe` org is gated on the
  *organization* role, not on token scope or repository permission: both retained `luke-jr`
  PATs hold `admin: true` on `BitcoinVibe/bitcoin` (so they can edit repo settings and push
  there) yet `POST /orgs/BitcoinVibe/repos` answers `403 You need admin access to the
  organization before adding a repository to it`, and the App requests no `Administration`
  permission at all (deliberately, see §15 and `tools/github-app/app-definition.md`). So the
  org repo has to be made in the UI by the human — exactly as `BitcoinVibe/.github` was on
  2026-12-01 — and the automation takes over from there.

  **Consequences.** Two, both felt here. (1) A *selected*-repository fine-grained PAT returns
  `404` for any repository outside its list, even a public one, so a brand-new repo is
  invisible to the retained PATs until it is added to their selection; the App, installed on
  all repositories, sees it at once and can push to it, but cannot change its settings —
  description and topics need `Administration: write`, which the App does not request. The
  exception is the org-scoped `github-token-vibe`, which is selected for `BitcoinVibe` and
  therefore *does* set that metadata (it did for this repo). (2) A
  classic `public_repo` PAT can create a *user* repo, which is how the interim
  `luke-jr-bot` copy was bootstrapped (deleted once the org repo held the same commit).
  Granting the App `Administration: write` is the one change that covers metadata without a
  human, and GitHub documents org repo creation with that permission — though it is untested
  here whether it also clears the org-role wall, since an installation token is a different
  principal from a member-backed PAT. It does widen the blast radius of a minted token
  (create/delete repos, change settings), so the trade is a human decision.

  **License gap.** Nothing in the tree is free software and there is no `LICENSE` file,
  although `spec/geninfo-to-html.pl` says "See LICENSE for details". The repo is therefore
  all-rights-reserved by default; the terms are a human decision, not something to invent.

## 33. A Vibe-origin PR whose head is the merged branch is auto-marked merged, permanently

The rule is that a Vibe-repo PR is never closed on merge — it stays open until the change moves
upstream, and only `rejected` closes one. §13 covers the upstream-candidate case: rebasing keeps
the *author's* head unreachable, so GitHub never notices.

It does not hold for a PR whose head is the `vibedev` branch the spec itself merges. Every
upstream-facing Vibe PR so far had a head in a *foreign* repo (`luke-jr`, `FlyTheElephant1`, …)
that is never merged; the reachability trick therefore never applied. `vibedev/v7-29` is both the
PR head and the spec line, so the assembler merged the head commit as a parent of the published
merge commit, GitHub saw the head land in the base, marked the PR **merged**, and closed it.
Reopen is refused for a merged PR (`state cannot be changed. The pull request cannot be
reopened.` → 422), so it is one-way.

Options, in order of preference:

1. **Give the PR a head that is never merged.** Open it from a second branch (e.g.
   `vibedev/v7-pr`) that mirrors the spec branch at open time and is refreshed by rebasing it onto
   the published tip after each publish, while the spec keeps its own `vibedev/v7-29`. The head
   then always leads the tree and stays unreachable.
2. **Accept the merged state** and label it `vibe-merged`, as here. It costs the PR as a live
   discussion surface — later commits to the branch are invisible in it — and a follow-up change
   needs its own PR.
3. Push the head to a fresh rebase *after* publishing (rather than before), so that at base-push
   time the head is already ahead. This only helps if the head is not the spec branch; against
   the same branch the next assembly merges it again and re-marks it.

Also note the ordering trap this exposed: a head commit is only detected if it is the head *at
the moment* the base is pushed. Publishing first and rebasing afterwards is already too late.

Untested: whether reopening works for a PR whose merge commit is later reverted.

### Resolution: a `__PR_target` branch (2026-12-18)

`BitcoinVibe/bitcoin` now carries a second branch, **`__PR_target`**, holding one commit: the
latest Knots release tag (`v29.5.1.knots20260508` = `b4c8f9f4aa`), advanced only when the base tag
moves. A Vibe-origin PR targets `__PR_target` instead of `29.x-vibe`:

- The PR diff is the candidate's real delta (merge-base is the tag) instead of collapsing to zero
  files once the head commit becomes a parent of the published merge.
- The head commit landing in `29.x-vibe` cannot mark the PR merged, because GitHub only looks at
  the PR's own base branch.

**Rule: re-target a PR to `__PR_target` before pushing an assembly that includes it.** Changing the
base works (`PATCH /pulls/N {"base": ...}`), unlike a same-repo `head` retarget, which returns 200
and silently changes nothing — so open a Vibe-origin PR against `__PR_target` from the start. (A
foreign-fork PR keeps `29.x-vibe` as its base: its head is not in `29.x-vibe`, so it already keeps
a live diff and stays open.)

An interim attempt used an **empty marker commit** on the head to keep it one commit ahead of the
tree. It worked, but only because the base was still `29.x-vibe`, and it left a zero-file diff. It
is superseded by `__PR_target`; the PR's head is the plain four commits again and its pin is
`origin-pull-v/9/head` (`check-spec-pins.sh` still understands `!` upstream tokens, since that is
how `get_latest_upstream` reads them, but no line needs it now).

Finally, the head moved out of the release repo altogether: **#9** has its head in
`BitcoinVibe-devel/bitcoin` (`vibedev/v8-29`; the branch name predates the PR renumbering) and
its base `__PR_target`, so `BitcoinVibe/bitcoin` holds only `29.x-vibe` and `__PR_target`. #8 was
closed and its `v7-29` branch deleted.

Traps worth remembering:

- **Same-repo `head` retarget is ignored.** `PATCH` accepts it and keeps the old head; choose the
  head branch name before opening.
- **Order matters at every publish.** If the base is `29.x-vibe`, the head commit must be absent
  when the base is pushed; with `__PR_target` the base push is harmless.
- **The author matters.** A `-vibe` PAT makes the PR `luke-jr`'s. The App token can open a
  cross-repo PR from `BitcoinVibe-devel` only through GraphQL `createPullRequest` with
  `headRepositoryId` **and `maintainerCanModify: false`**; the REST endpoint and the GraphQL
  default `true` fail with `fork_collab`. A PR that should belong to the automation must be opened
  with an installation token, and its head belongs in `BitcoinVibe-devel`.
- **Deleting the head branch** leaves the PR open but freezes its recorded head SHA.
