# Candidates tracked but not yet added

Fetched and tracked, but not (yet) in `vibe-next-29.spec`. Add them only after their
own audit and after resolving any dependency the same way as the added candidates.
Any audit here is LLM-performed (no human review), and a candidate may itself be
LLM-generated with no human review.

> **Closed-PR sweep (2026-12-16).** All 205 closed PRs on `bitcoinknots/bitcoin` were
> enumerated (most recent first). 146 were already referenced here or in the spec, 7 of the
> remaining 8 are already inside the base tag, and the last one (`#533`, ZBTC identity set)
> was staged — nothing from the closed surface is left tracked here. The open surface was
> exhausted earlier, so further candidate hunting now needs new upstream work, not backlog.
> See `k533.md` and `README.md`.

> **Cascade rebuild (2026-12-05).** Upstream force-pushed `bitcoinknots/bitcoin#481`
> (`24a4831ac72c` → `37c0f11e2c8f`; the option became the default-OFF
> `-rejectunknowninputscripts`). Every `vibedev` integration branch downstream of it was
> **rebuilt by linear replay** from the new `v3` result `b5a633a608` (rebasing each branch's
> own delta in spec order, never a merge or squash), re-assembled to a fixed point and
> republished as `29.x-vibe` = `ff0e5e175c`. The tips and result hashes in the tables below
> reflect that rebuild; see `spec/README.md` → Status for the authoritative tip list. Prior
> tip/result values (e.g. `k481` `24a4831ac72c`, `k489` `a89d2d13727b`, `k527` `1fd0c56e33`)
> are pre-rebuild history.

> **Unbundle rebuild (2026-12-08).** The `vibedev` chain branches stopped being **cumulative
> assembly snapshots**: each is now `base tag + only the dependency merges a candidate
> genuinely needs + its own rebased commits` (still **rebase-only** — never a merge or squash
> of a candidate, so no original head becomes reachable). Re-assembled to a fixed point and
> first republished as `29.x-vibe` = `5c15fd3231`, which **did not compile**: the `k481` rebase
> left an out-of-scope `utxo` in `src/policy/policy.cpp` **and** left
> `scriptshape_tests.cpp` calling `DatacarrierBytes`/`CalculateExtraTxWeight` with argument
> lists that predate the k487 fold's added `data_outputs` argument. Two Vibe-only fixups were
> amended onto k481's commits 3 and 4 (`FieldBudgetBytes(utxo.scriptPubKey, txin)` →
> `…(spent_script(i), txin)`, and five test calls threaded with `DataOutputBytes(tx, &view)`),
> `vibedev/k481-29` re-pinned `3bb67942b446` → `a98f2bbb75cf` → `72dd2611cd0b`, every branch
> downstream of k481 (`k489`, `k527`, `k280`, `k343`, `k271`, `k281`) rebuilt forward, and the
> release **re-cut** as `29.x-vibe` = `933182ff5d` (same `vibe20261208` version; the re-cut
> tip compiles clean). The tips and result hashes in the tables below reflect that fix; the
> only assembled-tree change vs `ff0e5e175c` is the newer `k481` revision (`72dd2611cd0b`) plus
> the `vibe20261208` notes/version bump. The Vibe-only fixups described further down
> (`0fa1c24f50`, `53006b9d7fa3`, …) are pre-unbundle history and no longer appear on the
> branches. See `spec/README.md` → Status for the authoritative tips.

## Promoted in this release

The 29.5.2 backlog below was screened, audited and **added** to `vibe-next-29.spec`
(assembled onto `29.x-vibe` = `871a5bb71a`); each now has its own note:

| id | branch | result | note |
| --- | --- | --- | --- |
| `k522` | `Kilombino/tor-warn-lost-control` | `67b5546f05` | [`k522.md`](k522.md) |
| `k525` | `privkeyio/datacarrier_bpub_anyscript-29+knots` | `d447cb8e59` | [`k525.md`](k525.md) |
| `k389` | `jasonsopko/policy-fake-outputs` | `1bba85b65d` | [`k389.md`](k389.md) |
| `v1` | `luke-jr/llm/feature/20261109/btrfs-nocow` (`BitcoinVibe/bitcoin` PR #1) | `4b540bfcd3` | [`v1.md`](v1.md) |
| `v2` | `luke-jr/llm/rw/prune-refetch` (`BitcoinVibe/bitcoin` PR #2/#4) | `75869c09d8` | [`v2.md`](v2.md) |

- **v1** was integrated by **rebasing** onto the base tag (`vibedev/btrfs-nocow-29`,
  `Github-Pull`/`Rebased-From` on every replayed commit); see its note. It is the NOCOW
  feature (default-on only on Btrfs).
- **k522** dependency (k508) was already satisfied: k508 is in the base tag.
- All three merge cleanly individually and together (k525+k389 both touch
  `src/policy/policy.cpp`).
- **v2** was integrated by **rebasing** onto the base tag (`vibedev/prune-refetch-29`,
  `Github-Pull`/`Rebased-From` on every commit); see its note and
  `PROCESS-IMPROVEMENTS.md` item 13 (a merge would make GitHub auto-merge the PR).

## bitcoinknots/bitcoin milestone 11 ("TBD Feature-including release")

The milestone-11 Knots feature PRs below were screened, audited and **integrated onto
`vibedev`** (rebased where needed), assembled to a **fixed point** with 0 conflicts
(`spec/vibe-next-29.spec`), and **published** to `29.x-vibe` = `871a5bb71a`. Each candidate
has its own note; result hashes are from the fixed-point assembly. Ordering follows the spec
(human `k*` candidates first; `k231` and `k526` deferred).

| id | branch | integrated as | result | note |
| --- | --- | --- | --- | --- |
| `k154` | `privkeyio/kwsantiago/gui-options-rpc-export` | direct | `7b7dbacb78` | [`k154.md`](k154.md) |
| `k254` | `privkeyio/cmake-hardening-module` | direct | `a5abdcb44f` | [`k254.md`](k254.md) |
| `k237` | `privkeyio/159-build-checks` | direct | `6e2ccb2178` | [`k237.md`](k237.md) |
| `k263` | `privkeyio/fix-vsize-sigops-datacarrier` | `vibedev/k263-29` (`64815da0e9b1`) | `b921eadab1` | [`k263.md`](k263.md) |
| `k286` | `Bortlesboat/gui-warn-missing-config` | direct | `d0f1873bb9` | [`k286.md`](k286.md) |
| `k291` | `luke-jr/checkpoint_update_pr34677-29+knots` | `vibedev/k291-29` (`45170165e497`) | `4b02eafd60` | [`k291.md`](k291.md) |
| `k392` | `jasonsopko/qa-header-v2` | direct | `9d5e31d341` | [`k392.md`](k392.md) |
| `k401` | `2rdzy/gui-collapsible-banlist` | direct | `7234805f1a` | [`k401.md`](k401.md) |
| `k431` | `chrisguida/stuck_invalid_block_retest-29` | direct | `835ad10d13` | [`k431.md`](k431.md) |
| `k447` | `connorslab/policy-truc-only` | direct | `51ab246ce3` | [`k447.md`](k447.md) |
| `k452` | `2rdzy/port-core-35550-sendcmpct-announce` | direct | `082bfdc130` | [`k452.md`](k452.md) |
| `k460` | `privkeyio/intro-keep-existing-prune` | direct | `2447bd5c8f` | [`k460.md`](k460.md) |
| `k481` | `chrisguida/policy-script-whitelist` | `vibedev/k481-29` (`72dd2611cd0b`) | `4574b39822` | [`k481.md`](k481.md) |
| `k482` | `privkeyio/cbm-historical-regtest` | direct | `a71a420ad7` | [`k482.md`](k482.md) |
| `k487` | `jasonsopko/policy-ln-taproot-revoke` | folded into `k489-29`/`k527-29` (no standalone line) | `cab0963792` | [`k487.md`](k487.md) |
| `k488` | `jasonsopko/net-serve-blake2b-to-download-peers` | direct | `046cd9f1bf` | [`k488.md`](k488.md) |
| `k489` | `jasonsopko/policy-token-messages` | `vibedev/k489-29` (`200d58c28fdb`) | `b7fe0dd834` | [`k489.md`](k489.md) |
| `k493` | `2rdzy/backport-35984-psbt-sighash-single` | direct | `f1311c77ee` | [`k493.md`](k493.md) |
| `k494` | `2rdzy/backport-34931-utxo-abort-on-error` | direct | `1c2a1706fd` | [`k494.md`](k494.md) |
| `k495` | `2rdzy/backport-35833-log-newlines` | direct | `965f6d23fd` | [`k495.md`](k495.md) |
| `k511` | `privkeyio/blake2b-static-init-param` | direct | `bfd21fb4ef` | [`k511.md`](k511.md) |
| `k512` | `privkeyio/blake2b-kat-vectors` | direct | `b81602dea5` | [`k512.md`](k512.md) |
| `k517` | `luke-jr/blake2b_wo_nodewitness` | direct | `996b2b0aeb` | [`k517.md`](k517.md) |
| `k518` | `luke-jr/rpc_drop_noncerange` | direct | `9ab01cbcec` | [`k518.md`](k518.md) |
| `k519` | `luke-jr/rpc_gbt_implicit_segwit` | direct | `c1063e2f9b` | [`k519.md`](k519.md) |
| `k527` | `jasonsopko/policy-unproven-keys` | `vibedev/k527-29` (`6786206cf8b9`) | `28b42bd53e` | [`k527.md`](k527.md) |
| `k528` | `RobertClarke/default_minrelay_100` | direct | `b5ce9075ef` | [`k528.md`](k528.md) |
| `v3` | `luke-jr/llm/psbt-global-xpub` (`BitcoinVibe/bitcoin` PR #3) | `vibedev/psbt-global-xpub-29` (`07b963f45874`) | `2d196c6874` | [`v3.md`](v3.md) |

- **Ordering:** `k254` is a strict **ancestor** of `k237` (its commit is k237's first
  commit), so `k254` is listed/placed **before** `k237` — a deliberate deviation from
  strict numerical order (a spec header comment records this).
- **Rebased candidates** (integration branch): `k263`, `k291`, `k481`, `k489`, `k527`,
  `v3`. Every replayed commit carries `Github-Pull: <owner>/<repo>#N` +
  `Rebased-From: <orig-sha>` (the `k291` kernel commits keep their genuine upstream
  `bitcoin/bitcoin#34677` trailers). Rebasing keeps the upstream/Vibe PRs **open**.
- **k487** is **folded** into `k489-29`/`k527-29`: its author head `cab0963792` is merged
  there as a dependency (Knots-style `--no-ff`), so a standalone `k487` line would be a
  no-op and abort the assembler.
- **k482** merged standalone as an author branch (no conflict) and is listed as such.
- **k291** keeps Knots' extended-header `HEADER_COMMITMENT_PERIOD{378}` /
  `REDOWNLOAD_BUFFER_SIZE{8609}`: the author's `{641}`/`{15218}` are the *standard-header*
  Core values, and its own "diff-minimise" tip reverted the `headerssync-params.py` refresh.
  The net delta is therefore a **mainnet-only `chainparams.cpp` refresh**; see `k291.md`.
- **v3** was rebased dropping its two unrelated/stale `miniupnpc` commits; see `v3.md`.
- **v1/v2/v3 were rebuilt** on the common base tag for this batch (so the LLM candidates
  sort last); their current `vibedev` tips are `48d52b5075` (v1), `63dc6c3796` (v2) and
  `07b963f458` (v3).
- **CI lint fixups** were folded in by a later rebuild (assembly-only, **not** build-verified):
  Vibe-only commits on `vibedev/k481-29` (`0fa1c24f50`, make `mempool_script_whitelist.py`
  executable), `vibedev/k489-29` (`3b0d263dfe`, restore the executable bit on `test_runner.py`)
  and `vibedev/psbt-global-xpub-29` (`07b963f458`, use `CHECK_NONFATAL` instead of `Assume`
  in the PSBT xpub options); `vibedev/k489-29`/`vibedev/k527-29` also gained merge commits
  re-merging the fixed ancestors. `vibedev/vibe_relnotes-29` got the release-notes disclosure
  fix ("drop the branch name from the Vibe-only NOCOW changelog line" and "do not disclose
  security content — neutral wording"), and the `v2` remote was re-aligned to
  `vibedev/prune-refetch-29` (`63dc6c3796`). The other reported lint findings (`subtree
  check`, duplicate includes, vulture) are **pre-existing on the base tag**.
- **Build fix (this pass).** The first published `29.x-vibe` did not compile (CI `tidy`). A
  second rebuild folded in three more Vibe-only fixups, assembly-only and **not** locally
  build-verified: `vibedev/k481-29` (`53006b9d7fa3`, drop `ShapeCtx`'s unused
  `ToPKBytes`/`ToPKHBytes`/`ToString`, which fail the clang `-Wunused-member-function`
  build) and, rebuilt forward on it, `vibedev/k489-29` (`2bb73b8555ee`, pass
  `DataOutputBytes(...)` to k487's `leaf_tx` `DatacarrierBytes` checks) and
  `vibedev/k527-29` (`5982a66e01c6`, pass `DataOutputBytes(...)` **and** k487's
  `first`/`counted` to the remaining stale `DatacarrierBytes`/`DatacarrierBytesReusing`
  checks); re-assembled to a fixed point and published as `29.x-vibe` = `871a5bb71a`.
- **Unit-test reconciliation (this pass).** The local `test_bitcoin` suite had 28 failures,
  all caused by `k481`'s per-input **field budget**: the base `DatacarrierBytes` verified-key
  and BPUB-weight tests (`5ae4363d97709bec53e3f1320f11085c5b7248f8`, `ad24234c8e4ae153013e6566c0893424aeac51f3` — k481's base `58398baf33` predates them)
  and `k527`'s own unproven-key test carried constants written before that floor. Each was
  reconciled at its owner: a Vibe-only fixup on `vibedev/k481-29` (`24a4831ac72c`, verified-key
  + BPUB weight) and, rebuilt forward on it, `vibedev/k489-29` (`a89d2d13727b`) and
  `vibedev/k527-29` (`1fd0c56e33`, unproven-key). The release-notes credits also drop the
  "Copilot" entry (`vibedev/vibe_relnotes-29` `86ea7b49f802`): LLMs are not people and are not
  credited as code authors, though the notes still say some changes are LLM-generated.
  Re-assembled to a fixed point (0 conflicts) and published as `29.x-vibe` = `871a5bb71a`;
  the assembled tree compiles warning-free (clang 18, Release) and the full `test_bitcoin`
  suite passes with **0 failures**.

## 2026-12-02 open-PR sweep

The full `bitcoinknots/bitcoin` open list (98 PRs) was screened against
`spec/BANNED-CONCEPTS.md` and each candidate's **own delta** audited (LLM-only, **no human
review**). The **clean-merge, audit-benign** set below was **promoted** into
`vibe-next-29.spec`, assembled to a fixed point (0 conflicts, no autoresolvers) and published
as `29.x-vibe` = `4678a1e68f25ba7d15e36b5cb64cb5ba96d90cf2`; each has its own note:

| id | branch | result | note |
| --- | --- | --- | --- |
| `k529` | `privkeyio/tor-onlynet-noproxy-warning` | `bcdf405209` | [`k529.md`](k529.md) |
| `k530` | `jasonsopko/ci-each-commit-ubuntu-2404` | `dbacf3c372` | [`k530.md`](k530.md) |
| `k367` | `Rob1Ham/verify-commits-divergent-history` | `f71e2331f7` | [`k367.md`](k367.md) |
| `k393` | `jasonsopko/txbridge` | `41d995d3fa` | [`k393.md`](k393.md) |
| `k408` | `2rdzy/verify-binaries-knots` | `9a0e95bd31` | [`k408.md`](k408.md) |
| `k347` | `pdath/bug-unitester-escaping` | `43977e00ae` | [`k347.md`](k347.md) |
| `k331` | `privkeyio/fix-rpcconsole-wallet-selector-sync` | `c5d564320b` | [`k331.md`](k331.md) |
| `k315` | `pdath/feature-jemalloc` | `410752c8df` | [`k315.md`](k315.md) |
| `k307` | `pdath/blocknotify-http` | `4a02f8d109` | [`k307.md`](k307.md) |
| `k278` | `privkeyio/feature-runtime-scriptcheck-calibration` | `137650dc11` | [`k278.md`](k278.md) |
| `k270` | `privkeyio/compile-tr-native` | `9736ae5a0d` | [`k270.md`](k270.md) |
| `k248` | `8144225309/doc-zmq-clarify-data-scope` | `04aa45ff98` | [`k248.md`](k248.md) |
| `k247` | `Retropex/rpcexpiry` | `f27fdb9743` | [`k247.md`](k247.md) |
| `k240` | `Ataraxia009/clean-up-load-chainstate` | `631783c41b` | [`k240.md`](k240.md) |
| `k236` | `Retropex/guix-docker` | `f269b99acf` | [`k236.md`](k236.md) |
| `k233` | `Ataraxia009/rpc-doc-update` | `870b1089ac` | [`k233.md`](k233.md) |
| `k209` | `mstampfer/test-feature-block-bad-version-log` | `bef4ad8629` | [`k209.md`](k209.md) |
| `k182` | `bigshiny90/v29.1-optionsdialog-validation-fixes` | `8768f478f0` | [`k182.md`](k182.md) |

All 18 merged **directly** (author branches, no integration branch needed). `#182` carries
unresolved upstream `changes-requested` (see its note); Vibe stages it anyway.

### Integrated from the deferred conflict set (same sweep)

Four of the deferred conflict candidates were integrated by **rebasing** onto `vibedev`
(`Github-Pull`/`Rebased-From` trailers on every replayed commit) and published in the same
`29.x-vibe` = `4678a1e68f25ba7d15e36b5cb64cb5ba96d90cf2`. Because `k313` rewrites
`src/net_processing.h` in the same region as the Vibe `v2` line, the set is placed **after**
the Vibe candidates and rebased onto the `v3` result, so every merge is a clean fast-forward:

| id | branch | integration branch | result | note |
| --- | --- | --- | --- | --- |
| `k342` | `privkeyio/fix-miner-package-weight` | `vibedev/k342-29` (`146e790fca0f`) | `107e647f24` | [`k342.md`](k342.md) |
| `k275` | `privkeyio/feature-rbf-feerate-mode` | `vibedev/k275-29` (`bec1fb61959e`) | `c4db7d8ce3` | [`k275.md`](k275.md) |
| `k313` | `pdath/feature-persist-extra-pool` | `vibedev/k313-29` (`c6758c062cfb`) | `290fb6e8e0` | [`k313.md`](k313.md) |
| `k314` | `pdath/doc-contributing` | `vibedev/k314-29` (`64d830408afe`) | `982cd5736f` | [`k314.md`](k314.md) |

### Integrated from the semantic-port batch (same sweep)

The remaining conflict candidates from the same sweep were given the **semantic ports** they
needed into m11's rebuilt policy engine, integrated by **rebasing** onto `vibedev`
(`Github-Pull`/`Rebased-From` trailers on every replayed commit), screened and audited
(LLM-only, no human review), assembled to a **fixed point** (0 conflicts, no autoresolvers)
and published as `29.x-vibe` = `f074e749df`:

| id | branch | integration branch | result | note |
| --- | --- | --- | --- | --- |
| `k199` | `mstampfer/cmake-zsh-completion-only` | `vibedev/k199-29` (`aa40820478e0`) | `9e26c3f4ac` | [`k199.md`](k199.md) |
| `k280` | `privkeyio/feature-priority-vsize-discount` | `vibedev/k280-29` (`0ad9c39dc61b`) | `05cd2695c4` | [`k280.md`](k280.md) |
| `k338` | `privkeyio/block-min-feerate-ramp` | `vibedev/k338-29` (`edf03ecce181`) | `7b180757e7` | [`k338.md`](k338.md) |
| `k261` | `privkeyio/216-rework-memory-pressure-system` | `vibedev/k261-29` (`55aa6d44eb30`) | `0dbdc15ff8` | [`k261.md`](k261.md) |
| `k279` | `privkeyio/feature-autosize-dbcache` | `vibedev/k279-29` (`f389e380810c`) | `57bbb93ad0` | [`k279.md`](k279.md) |
| `k326` | `pdath/lib-univalue-yyjson-pr` | `vibedev/k326-29` (`b451b45d42cc`) | `9d0db615c0` | [`k326.md`](k326.md) |
| `k343` | `privkeyio/policy-scriptsig-cost` | `vibedev/k343-29` (`0935fa3cca20`) | `756602419d` | [`k343.md`](k343.md) |

- **Ordering / chaining.** `k279-29` contains `k261-29` (the `-lowmem` pair). `k343` overlaps
  `k280` in `src/kernel/mempool_entry.h`, `src/policy/settings.cpp` and
  `src/test/fuzz/util/mempool.cpp`, so it is based on the batch tip (the result of the six
  other lines) and the overlap was resolved as a hand-union of both features
  (`m_extra_weight` + `m_coinblocks_weight_discount`/`m_cached_coin_age`) — see
  `PROCESS-IMPROVEMENTS.md` item 17.
- **`k338`** drops its `doc/release-notes.md` hunk (the release tail replaces that file) — see
  `PROCESS-IMPROVEMENTS.md` item 16.
- **`k199`** linearizes the author's internal merge and does **not** replay the two commits
  already upstream via knots#190.
- **`k343`** drops commit `fb8a60fa903d` (identical to the staged `k342`) and merges its "new"
  `src/test/policy_tests.cpp` into the existing suite.
- **`k279`** drops the dbcache auto-sizing commit (redundant with the base's
  `node::GetDefaultDBCache`), keeping only the `-lowmem` default.


### Integrated from the backlog batch (same sweep)

Open Knots PRs that had not been recorded were screened and audited (LLM-only, no human
review); the clean, integrable set was integrated by **rebasing** onto `vibedev`
(`Github-Pull`/`Rebased-From` trailers on every replayed commit), assembled to a **fixed
point** (0 conflicts, no autoresolvers) and published as `29.x-vibe` = `2a4c46ba18`:

| id | PR | author branch | integration branch | result | note |
| --- | --- | --- | --- | --- | --- |
| `k96` | `#96` | `lucas-naman/update-repo-url-in-doc` | `vibedev/k96-29` (`31ac4eeca05e`) | `8a16815b52` | [`k96.md`](k96.md) |
| `k224` | `#224` | `tevios/rcov-and-genhtml` | `vibedev/k224-29` (`43d6f7fe147e`) | `b2f0f9373e` | [`k224.md`](k224.md) |
| `k232` | `#232` | `tevios/update-coverage-include-mapport-test` | `vibedev/k232-29` (`100ce2812d93`, on `k224`) | `ef606842d9` | [`k232.md`](k232.md) |
| `k158` | `#158` | `luke-jr/pruneduringinit_diskcheck` | `vibedev/k158-29` (`5341ac174640`) | `6bb00e2c29` | [`k158.md`](k158.md) |
| `k104` | `#104` | `rebroad/trafficgraphwidget-knots` | `vibedev/k104-29` (`e88595f041ab`) | `2a1f471d0c` | [`k104.md`](k104.md) |

- **`k232` is chained on `k224`** (both edit `cmake/script/CoverageInclude.cmake.in`); they
  touch distinct regions, so the chain is a clean fast-forward with no union needed.
- **`k96`** drops its `doc/build-unix.md` hunk (the base already carries
  `bitcoinknots/bitcoin.git` there — an empty pick).
- **`k138`** (`#138`, CONTRIBUTING.md links) is **redundant**: the staged `k314` already made
  every edit it intended, so replaying it yields an empty delta. Recorded in
  [`k138.md`](k138.md) but **not** staged — see `PROCESS-IMPROVEMENTS.md` item 19.
- **`#119`** is **rejected on the malice audit** (not the screen); `#378`/`#456`/`#475` are
  deferred (details in the screening section below).


### Integrated from the held-open batch (same sweep)

Three open Knots PRs previously held on upstream review state (`changes-requested` / concept
NACKs) were re-evaluated — Vibe stages unreviewed changes regardless — screened and audited
(LLM-only, no human review), and integrated by **rebasing** onto the pre-tail candidate tip
`7c0cc935c5` (`Github-Pull`/`Rebased-From` trailers on every replayed commit). Assembled to a
**fixed point** (0 conflicts, no autoresolvers) and published as `29.x-vibe` = `8855c6cd3b`:

| id | PR | author branch | integration branch | result | note |
| --- | --- | --- | --- | --- | --- |
| `k271` | `#271` | `privkeyio/rejectnetnegativeinputs` | `vibedev/k271-29` (`2fe60a6a579a`) | `394a737ae8` | [`k271.md`](k271.md) |
| `k281` | `#281` | `privkeyio/qt-options-collapsible` | `vibedev/k281-29` (`bf6a6c6be302`, on `k271`) | `2ccfe4ed3a` | [`k281.md`](k281.md) |
| `k412` | `#412` | `jasonsopko/net-disconnect-blake2b` | `vibedev/k412-29` (`ab6c88c43206`, on `k281`) | `74c184fd30` | [`k412.md`](k412.md) |

- **Chaining:** `k281` on `k271` (both edit `src/qt/optionsdialog.{cpp,h}`); `k412` on `k281`
  (`k271`/`k412` both edit `test/functional/test_runner.py`).
- The same pass extended `doc/release-notes.md` (on `vibedev/vibe_relnotes-29` = `d533f0d3cd`)
  to cover the follow-on, deferred, semantic-port, backlog and held-open candidates and their
  credits.
- This corrects an earlier mis-based integration: the held branches were first built on the
  **full assembled tip** `2a4c46ba18` (which already contains the release tail/branding), which
  made the branding step a no-op tree-merge; they were rebased onto the pre-tail candidate tip
  and force-pushed.


### Integrated from the closed-PR tranche batch (same sweep)

Seven candidates from the **closed-but-unmerged** tranches (a closed upstream PR is still a
valid candidate, `AGENTS.md` §5) were screened and audited (LLM-only, no human review) and
integrated by **rebasing** onto the pre-tail candidate tip `4a0d0ce911`
(`Github-Pull`/`Rebased-From` trailers on every replayed commit). Assembled to a **fixed
point** (0 conflicts, no autoresolvers) and published as `29.x-vibe` = `d3871d6b12`:

| id | PR | author head | integration branch | result | note |
| --- | --- | --- | --- | --- | --- |
| `k200` | `#200` | `47ac766bac98` | `vibedev/k200-29` (`13791ae42f76`) | `b7b162dc70` | [`k200.md`](k200.md) |
| `k418` | `#418` | `7f430380cfb4` | `vibedev/k418-29` (`bd242aeb3852`, on `k200`) | `1083dc1465` | [`k418.md`](k418.md) |
| `k415` | `#415` | `ba2b21445a42` | `vibedev/k415-29` (`0f5917d11dd4`, on `k418`) | `2722ff71e9` | [`k415.md`](k415.md) |
| `k417` | `#417` | `8b0635062e1a` | `vibedev/k417-29` (`ad78d3339dbd`, on `k415`) | `420c689e7b` | [`k417.md`](k417.md) |
| `k194` | `#194` | `a5d4250f845a` | `vibedev/k194-29` (`c56b199b5080`) | `746a228b7c` | [`k194.md`](k194.md) |
| `k251` | `#251` | `054b93d58f23` | `vibedev/k251-29` (`820081ae1499`) | `54e172d54c` | [`k251.md`](k251.md) |
| `k88` | `#88` | `baf06d83a5c9` | `vibedev/k88-29` (`c17f353d355c`) | `bf21def6ae` | [`k88.md`](k88.md) |

- **Chaining:** `k418` on `k200` (both edit `src/net_processing.cpp`); `k415` on `k418`
  (both edit `test/functional/test_runner.py`); `k417` on `k415` (both edit
  `src/rpc/{blockchain,client}.cpp` and `test_runner.py`). The three independents (`k194`,
  `k251`, `k88`) are based directly on `4a0d0ce911`.
- **`#415`/`#417` are staged as single net-delta commits**, not replays: each branch carried an
  earlier, reverted banned-concept commit (`#415` a B2 "retire the block subsidy", `#417` a B3
  "reject coinbases paying a listed script"), which was dropped; only the RPC-only net diff is
  integrated, and each commit body says so.
- **Dropped as redundant** (already satisfied by the base tag / accumulated tree;
  `PROCESS-IMPROVEMENTS.md` item 19): **`#106`** (the tree already queues `updateBestBlock` on
  the GUI thread), **`#151`** (the base already rejects the OpenStamps `"stamp:"` P2WSH pattern
  as `tokens-olga` via `CScript::IsOLGA`), **`#484`** (the base already persists only explicit
  fee deltas, with the identical comment). Recorded in `k106.md`/`k151.md`/`k484.md`; no branch
  was built or pushed.
- The next release-notes pass (`vibedev/vibe_relnotes-29`) must fold these seven in; see the
  "Closed-PR tranche batch … release-note TODO" below.


### Held / deferred from the same sweep

- **REJECT — B3** `#396` ("blacklist alphapool's address"): enforces a hardcoded address
  blacklist inside `Consensus::CheckTxInputs` (`src/consensus/tx_verify.cpp:212-217`, script at
  `:26-29`), i.e. a **consensus** change with no activation height and retroactive effect.
- **Not a candidate** `#426` (rebrand Core→Knots): merge-commit topology (violates the
  rebase-only rule) + 5 conflicts, and it duplicates Vibe's own branding step.
- **Redundant** `#249` ("Wallet fixes for Knots 29.3"): based on `v29.2.knots20251110`; its
  content is already in `29.x-vibe` (built on `v29.3.knots20260210`), so it conflicts only as an
  older rebase and still applies nothing new.
- **Held-open batch — integrated (re-evaluated 2026-12-02):** the previously-held open PRs were
  re-checked — Vibe stages unreviewed changes regardless of upstream review state — so
  `#271` (`-rejectnetnegativeinputs`), `#281` (Qt option-group widths) and `#412` (disconnect
  peers lacking `NODE_BLAKE2B` post-fork; P2P policy, not consensus) were integrated by rebase
  and published (see the held-open batch table above). (All three screen clean; `#271`/`#281`
  carry upstream `changes-requested`, `#412` carries concept NACKs — noted, but not Vibe gates.)
- **Deferred — conflict with the current tree (screen-clean):** *integrated* this pass — the
  deferred conflict set `#342`, `#275`, `#313`, `#314` and the semantic-port batch `#199`,
  `#280`, `#338`, `#261`, `#279`, `#326`, `#343` (see the tables above). **Still deferred:**
  `#324` (its mempool opt-in helper is written against an **older reduced-data (RDTS) design**
  that m11 replaced, so it needs a **semantic rewrite to the new boundary**, not a rebase;
  `CheckInputScripts` and `feature_reduced_data_utxo_height.py` both also moved. This one
  touches the inherited RDTS script-flag path — leave that code in place, untouched); and
  `#274` (design-reviewed 2026-12-02: **redundant** with the already-staged `k401` "Banned
  peers" collapse — same user-visible behaviour, no test, and Knots itself defers it; keep
  tracked, do not stage).
- **Deferred — by choice:** `#181` (overlaps `#408`, which was taken instead).
- **Integrated (staged 2026-12-02):** `#283` (Qt Fusion-based system/light/dark theme selector)
  and the guard-only part of `#439` (priority-mining ephemeral-dust skip). Both screened and
  audited (LLM-only) and staged by **rebasing** onto the pre-tail candidate tip `2def552b8438`
  (`Github-Pull`/`Rebased-From` trailers), assembled to a fixed point, and published as
  `29.x-vibe` = `2450bb5bab`:
  - **`#283`** — 28 files in `src/qt` (+430/-43): a `ThemePreference` enum + `Theme` option in
    `OptionsModel`, a `theme` combo, `CreateStyle`/`MakeLightPalette`/`MakeDarkPalette`, the new
    `GUIUtil` themed-color helpers, and Qt tests. It **layers on `#194`**; three overlaps were
    resolved against the tree (see [`k283.md`](k283.md)): the base already carries `#194` and
    `#301` ("Show warnings on all tabs"), so the candidate's separate `walletframe.cpp`
    constructor block and its `overviewpage.{ui,cpp}` `labelAlerts` references (the widget was
    removed by `#301`) were dropped, and `apptests.cpp` was merged as a union.
  - **`#439`** — staged as a **guard-only net delta**: the +6-line `GetDust(...).empty()` skip in
    `addPriorityTxs`, plus `mining_ephemeral_priority.py` (which uses `-corepolicy=0` and does
    not depend on the TRUC flip) and its `test_runner.py` entry. The branch's `-mempooltruc`
    default flip is dropped — already staged by `k447`.
  Results: `k283`→`73993772fa`, `k439`→`5d543fda1a`. Notes: [`k283.md`](k283.md),
  [`k439.md`](k439.md). The release-notes pass folded both into `doc/release-notes.md`
  (`vibedev/vibe_relnotes-29` = `ce3ddedc1958`; added the `GUI` theme entry, an `RPC and
  mining` priority-selection note, and the `cal-gooo` credit — `connorslab` was already
  listed), re-minting the published tip to `29.x-vibe` = `311ec018b267`.
- `+` = default-on behavior change; `*` = upstream `changes-requested`; `^` = conflicts.
- Every verdict here is LLM output, not human review.

### Release-note TODOs for the next release pass

**Update (relnotes pass).** This list was written before the relnotes pass; that pass (branch
`vibedev/vibe_relnotes-29`, tip `d533f0d3cd`) has since folded every item below into
`doc/release-notes.md` — both the "Notable changes" prose and the subsystem changelog — and
extended the credits. It is kept as the record of what that pass covered. The **closed-PR
tranche batch** integrated next still needs its own release-note entries (see the end of this
section). The original list follows.
The same is true of the four deferred-set candidates (`k342`, `k275`, `k313`, `k314`) and
the seven semantic-port batch candidates (`k199`, `k280`, `k338`, `k261`, `k279`, `k326`,
`k343`), which were added **after** the Vibe candidates but **before** the release tail. The
same again holds for the five backlog-batch candidates (`k96`, `k224`, `k232`, `k158`,
`k104`), which were added **after** the semantic-port batch and **before** the release tail.
When the
next release notes are authored, the changes to call out in "Notable changes" (per
`AGENTS.md` §7, end-user-visible changes) are:

- **`k307`**: `-blocknotify` now routes a command that literally begins with `http://` to
  the native HTTP path instead of the shell (`src/common/system.cpp:runCommand`), and
  `-blocknotify` is now registered even in builds without `HAVE_SYSTEM`.
- **`k275`**: a new `-mempoolreplacement=feerate` RBF mode (skips the BIP125 absolute-fee
  bump; requires only that the replacement cover its own relay bandwidth).
- **`k313`**: a new `-persistextrapool` option (off by default) that persists the
  compact-block extra pool to `extrapool.dat` across restarts.
- **`k280`**: a new `-coinblocksvsizediscount` option (default on; forced off under
  `-corepolicy`) that discounts the policy vsize of a transaction spending older coins.
- **`k338`**: a new `-blockmintxfeerampstart` option (default `50`) — the miner raises its
  minimum feerate as the block fills. (Its own `doc/release-notes.md` bullet was dropped
  during integration; this is the replacement.)
- **`k261`/`k279`**: reworked memory-pressure handling; `-lowmem` now defaults on (256 MiB).
- **`k343`**: a new `-scriptsigcost` option (default `1.0`, a no-op) that reprices pre-segwit
  `scriptSig` bytes for policy.
- **`k326`**: an optional yyjson `UniValue` backend (`-DWITH_YYJSON`, off by default).
- **`k199`**: the CMake build can generate and install a zsh completion file
  (`INSTALL_ZSH_COMPLETION`, on except on Windows).
- **`k158`**: on startup with low free disk space, prune-during-init now prunes **less** —
  never further than the normal `-prune` target would (changed behavior).
- **`k104`**: the Debug window's network traffic graph gains selectable time ranges,
  across-session persistence, and improved interactive rendering (Qt GUI feature).
- **`k224`**: the CMake Coverage profile splits `genhtml` options from `lcov` via a new
  `-DHTML_OPTS` (build/developer-notes only).
- **`k96`/`k232`**: build-guide URL fixes and mapport coverage tests — changelog / internal
  only (no user-visible change).
- **`k271`**: a new relay-policy option `-rejectnetnegativeinputs` (off by default) that rejects
  transactions whose input spending cost exceeds the input value (key-path spends exempt); a
  Qt spam-filtering checkbox is added too.
- **`k412`**: past the BLAKE2b fork height, peers that do not advertise `NODE_BLAKE2B` are
  disconnected (manual, `noban`, addr-fetch and feeler connections exempt) — a networking
  behavior change.
- **`k281`**: Qt options-dialog collapsible groups now reserve widths and build expanded then
  collapse (GUI-only).

Everything else (`k342`'s mempool/mining accounting fix, `k314`'s `CONTRIBUTING.md`) is
bugfix/doc and belongs in the subsystem changelog only. (`k307`'s `doc/man/bitcoind.1` and
`share/examples/bitcoin.conf` edits are deferred TODOs — they cannot be regenerated here.)

**Closed-PR tranche batch (2026-12-02) — release-note pass DONE.** Folded into
`doc/release-notes.md` on `vibedev/vibe_relnotes-29` (`3a520a247aba`, atop `d533f0d3cd`):
"Notable changes" prose + subsystem changelog + credits (added fork-delta authors
**btc4547**, **Garland Key**, **Lionel Wardhaugh**, **Marcel Hernandez**). The items were:

- **`k418`**: a node no longer starts header sync with a pre-fork peer while a fork-aware
  (`NODE_BLAKE2B`) peer is connected; if none is connected it still syncs from whichever peers
  it has (networking behavior change → prose + `### Net`).
- **`k415`**: new read-only `getminerrevenue` RPC (→ prose + `### RPC`).
- **`k417`**: new read-only `getcoinbasepayouts` RPC (→ prose + `### RPC`).
- **`k200`**: new read-only `getextratxinfo` RPC; the compact-block extra-tx cache is now
  populated only once the node is mining (`getblocktemplate` seen) (→ prose + `### Net`/`### RPC`).
- **`k194`**: the Qt status bar is now two rows with a centred progress display (GUI feature →
  prose + `### GUI`).
- **`k251`**: default-initialise `KeyOriginInfo::fingerprint` (hygiene → `### Misc` only).
- **`k88`**: `contrib/signet/miner` allows `--max-interval` below 960 (tooling → `### Misc` only).

(`k106`, `k151`, `k484` were **dropped as redundant** — already satisfied by the base tree — so
they get **no** release-note entries.)

## Deferred / rejected

- **`k231`** ([bitcoinknots/bitcoin#231](https://github.com/bitcoinknots/bitcoin/pull/231),
  Qt6 support) — **deferred**: no usable rebase onto the current base this pass. Not
  screened out; not in the spec or this batch. Revisit when the base/Qt situation allows.
- **`k526`** ([bitcoinknots/bitcoin#526](https://github.com/bitcoinknots/bitcoin/pull/526),
  "Add 'What is Bitcoin?' section to README") — **deferred (was rejected B3; the basis is
  now void).** The author **force-pushed twice**: the branch first dropped the bundled
  `doc/bounded-nonce-height.md` (an explicit flag-day **consensus change / hard-fork**
  proposal) by reverting it (`7ea09c74b7`), then — after the maintainer asked for a clean
  rewrite (`2026-12-02 19:34`) — was **rewritten to a single commit** `51024cb342db`
  holding only the README addition (merge-base back at the base tag `b4c8f9f4aa`; the
  banned doc is absent from the branch **and its history**). Own delta
  (`b4c8f9f4aa..51024cb342db`, re-screened 2026-12-02) is **README-only** (+9) and, on its
  own delta, **screen-clean** — B3 no longer applies to what the candidate would add. It
  remains **not staged**, and not cleared: (a) it is a redundant *second* "What is Bitcoin?"
  section (the base README already has "What is Bitcoin Knots?", which the release tail's
  `vibedev/vibe_branding-29` rewrites to "What is Bitcoin Vibe Node?"); (b) its text ends
  "…Bitcoin Knots is the name of open source software…", a stray "Bitcoin Knots" line the
  branding hunk does **not** cover (its context predates the swap), so staging would leave a
  branding regression unless the wording is hand-edited (deviating from the candidate); and
  (c) the author's own rationale frames the PR as advancing a **rejected consensus /
  relay-policy agenda**, not the README text. Screen-clean but not worth staging now; revisit
  if the upstream change is reworked/merged or a canonical Vibe README rebrand lands. (Its
  commits were also carried into the `vibedev/k527-29` and v1/v2/v3 integration branches when
  they were first built; those branches were **rebuilt** off the clean pre-`k526` base so the
  final assembly is free of it.)

- **`k531`** ([bitcoinknots/bitcoin#531](https://github.com/bitcoinknots/bitcoin/pull/531),
  "Regtest-only prototype: opt-in post-quantum signatures (OP_CHECKSIGPQVERIFY)") —
  **rejected: B3 (consensus change).** A **draft** Kilombino PR (created 2026-12-05, after the
  2026-12-02 sweep). It redefines `OP_NOP10` as `OP_CHECKSIGPQVERIFY` behind a new script flag
  `SCRIPT_VERIFY_PQ_CHECKSIG` and adds a **buried deployment** `DEPLOYMENT_PQCHECKSIG`
  (regtest-only, activated via `-testactivationheight=pqchecksig@N`), touching
  `src/script/interpreter.{cpp,h}`, `src/consensus/params.h`, `src/kernel/chainparams.cpp`,
  `src/deploymentinfo.cpp`, and `src/validation.cpp`. New opcode semantics + a new deployment
  change what transactions/blocks are valid, and B3 applies "however it is framed and however it
  would be activated" — regtest-only/off-by-default does not exempt it. Screened before any
  audit; **not staged**. See `spec/candidates/k531.md`. No upstream comment (Vibe's own staging
  decision, not a PR defect).

### Older backlog, screened 2026-12-02 (previously unrecorded)

Reconciling the live open list against the spec and this file turned up open PRs that were not
recorded as staged, deferred, or rejected. Each was screened against `spec/BANNED-CONCEPTS.md`;
the consensus/soft-fork set below is **rejected outright (B3)** — a banned concept is rejected
**before** the audit and is not made acceptable by being small, optional, or off-by-default.

- **[bitcoinknots/bitcoin#391](https://github.com/bitcoinknots/bitcoin/pull/391)** — "Softfork:
  consensus: Enforce the BIP94 timewarp rule from the BLAKE2b fork height". Consensus rule
  change (**B3**).
- **[bitcoinknots/bitcoin#397](https://github.com/bitcoinknots/bitcoin/pull/397)** — "[WIP]
  consensus: Relock outputs of early coinbase spends". Consensus rule change (**B3**).
- **[bitcoinknots/bitcoin#404](https://github.com/bitcoinknots/bitcoin/pull/404)** — "Consensus:
  Batched extended coinbase maturity temporary softfork". Consensus soft-fork (**B3**).
- **[bitcoinknots/bitcoin#405](https://github.com/bitcoinknots/bitcoin/pull/405)** — "Consensus:
  Extra-work temporary softfork against hit-and-run hashrate". Consensus soft-fork (**B3**).
- **[bitcoinknots/bitcoin#409](https://github.com/bitcoinknots/bitcoin/pull/409)** — "Consensus:
  Batched extended coinbase maturity … hash based random maturity". Consensus soft-fork (**B3**).
- **[bitcoinknots/bitcoin#429](https://github.com/bitcoinknots/bitcoin/pull/429)**,
  **[#434](https://github.com/bitcoinknots/bitcoin/pull/434)** — "T.Softfork: Long coinbase
  maturity" (extend to 1 year; release in four periods). Consensus soft-forks (**B3**).
- **[bitcoinknots/bitcoin#442](https://github.com/bitcoinknots/bitcoin/pull/442)** — "consensus:
  make difficulty retarget windows contiguous (timewarp hardfork)". Consensus rule change (**B3**).
- **[bitcoinknots/bitcoin#467](https://github.com/bitcoinknots/bitcoin/pull/467)**,
  **[#469](https://github.com/bitcoinknots/bitcoin/pull/469)**,
  **[#476](https://github.com/bitcoinknots/bitcoin/pull/476)**,
  **[#480](https://github.com/bitcoinknots/bitcoin/pull/480)**,
  **[#490](https://github.com/bitcoinknots/bitcoin/pull/490)** — the rolling/1-year/dynamic
  **coinbase-maturity soft-fork** family (including the "Continue RDTS" variant). Consensus
  soft-forks (**B3**).
- **[bitcoinknots/bitcoin#406](https://github.com/bitcoinknots/bitcoin/pull/406)** — "[RFC] Create
  a p2p network between datum coordinators and nodes with round commitments …". A 739k-line
  **draft RFC** adding a whole out-of-scope subsystem; not a change Vibe can stage, and it
  reaches into consensus-adjacent round/commitment machinery. **Rejected** (out-of-scope RFC).

Non-consensus items left in the backlog were given a full screen + LLM malice audit. Verdicts:

- **REJECT — malice/obfuscation (fails the audit, not the screen)**
  `#119` ([bitcoinknots/bitcoin#119](https://github.com/bitcoinknots/bitcoin/pull/119), "Draft:
  Add support for Lua-based TX filtering"). Screen-clean (relay policy, not consensus), but the
  delta **silently disables an unrelated compiler-sanity abort** — the terminal `return false;`
  in `src/kernel/checks.cpp:27` becomes `return true;`, which is the only "bug detected → abort"
  path in `SanityChecks` — and it **executes arbitrary Lua during `IsStandardTx`** from a
  hardcoded personal absolute path (`std::filesystem::directory_iterator("/Users/jfoura/…")` at
  `src/policy/policy.cpp:216`, `lua.script_file(...)` at `:218`; global mutable `sol::state lua`
  at `:33-34`). The ~30k added lines are the **sol2 v3.3.0** header-only binding (`sol.hpp` md5
  `9423cc4e74a7221a6b271b24be44f815`, byte-identical to the upstream release asset; the `3.2.3`
  string is sol2's own), i.e. no tampering there. A maintainer already has CHANGES_REQUESTED on
  it. **Not integrated and not to be repeated upstream** (a human already owns it).
- **DEFER — screen-clean, not worth staging now:**
  `#378` (doc: BLAKE2b operator/miner guide — documents an already-inherited PoW change; written
  against superseded rc2–rc5 and cites still-open PRs; home questionable),
  `#456` (policy fee floor for unproven multisig operands — **duplicates the staged `k527`/#422**
  unproven-key accounting; NACKed at its default; self-declared uncompiled draft),
  `#475` (experimental next-block gate for TRUC replacement — author calls it a draft "not ready
  for deployment"; open review concerns; overlaps the staged `k447` TRUC area).
- **STAGE — screen-clean + audit-benign** (integrated as the follow-up backlog batch):
  `#96` (builds.md repo URLs), `#104` (GUI traffic-graph widget), `#158` (prune-during-init
  disk-space fix), `#224` (split lcov/genhtml cmake opts), `#232` (mapport coverage tests).
  Each is recorded in its own note. (Several carry upstream `changes-requested`/NACKs; per Vibe
  rules they are staged anyway as **unreviewed** changes.)
- **REDUNDANT — screen-clean but already satisfied:** `#138` (CONTRIBUTING.md links). The base
  (via the staged `k314`) already makes every edit the PR intended, so replaying it yields an
  empty delta. Recorded in [`k138.md`](k138.md); **not** integrated.

### Closed-but-unmerged upstream PRs, scanned 2026-12-02

A closed-but-unmerged PR is **still a valid candidate** (`AGENTS.md` §5). A scan of the
recently-updated closed-without-merge set found many not yet recorded; dispositions:

- **REJECT — B3 consensus / monetary** (no audit): `#357` (unified opt-in sighash), `#359`
  (BLAKE2b PoW hardfork), `#362` (remove RDTS consent requirement), `#402`/`#403`/`#410`
  (extended coinbase-maturity softforks), `#411`/`#413`/`#414` (PoW-vote / subsidy-share /
  coinbase-curfew), `#416` (withdrawn identity-mining cap), `#421` (Proof of Datum), `#424`
  (consensus nonce-height bound), `#468`/`#477`/`#478`/`#479`/`#483` (rolling/180-day maturity
  softfors), `#509` (testnet4 maturity end), `#520` (BIP110 rule split — consensus-flag refactor).
- **No action — touches the inherited reduced-data flag path** (`#323` validation per-input
  flags): **left untouched** (security-sensitive; never modified, reverted, or reported).
- **Not a candidate:** `#407` (spam), `#387` (a downstream release PR).
- **Superseded by the staged data-carrier/unproven-multisig policy** (`k481`/`k525`/`k527`):
  `#470` (credit a pubkey only when a signature verified), `#449`/`#435`/`#507` (1-of-N witness
  key fee penalty / fake-BPUB data carriers), `#506` (always count dead-branch data).
- **Review backlog — screen-clean-looking, not yet audited or staged** (re-check state and
  own-delta before any future batch): `#88` (signet miner max-interval), `#222` (taproot/script
  limits policy), `#370` (test `create_block` v1 header),
  `#375`/`#386`/`#394`/`#418`/`#437` (net seeds / BLAKE2b peers / pre-fork header sync),
  `#415`/`#417`/`#443` (mining/coinbase RPC, dump-txoutset rollback), `#438` (negative modified
  fees for ephemeral dust), `#439` (enforce TRUC by default), `#441` (write block index before
  post-IBD), `#444` (assumeutxo snapshot), `#484` (persist only explicit fee deltas), `#501`
  (release-note doc), `#514` (reject script reuse). One further closed **crypto backport** is
  deliberately **not enumerated or described here**: if it is security-relevant it routes
  **privately to Luke** and is neither staged nor disclosed by Vibe. (The GUI/build set —
  `#301`, `#309`, `#320`, `#328`, `#330`, `#332`, `#336`, `#339`, `#352`, `#354` — was screened
  and found wholly **REDUNDANT**; see the tranche results below.)

### Full closed-PR history scan, 2026-12-02

The `bitcoinknots/bitcoin` closed list was then paged in full (204 closed PRs; 153 unmerged).
The recently-updated 59 are dispositioned just above; the remaining ~94 older closed-but-unmerged
PRs were skimmed and grouped:

- **REJECT — B3 consensus / hardfork / RDTS** (no audit): the CTV/CSFS regtest softforks
  (`#178`/`#179`), the RDTS softfork/activation set (`#234`/`#238`/`#256`/`#289`/`#322`/`#358`),
  the Purity activation pin (`#371`), the hardfork pin (`#382`), the BLAKE2b parameter hardfork
  (`#385`) and the BLAKE2b-peer / header RPC set (`#363`/`#366`/`#368`/`#373`/`#374`).
- **Security-adjacent — deliberately not enumerated, not staged:** a set of long-closed PRs
  that touch shell/validation/OOB/underflow/null-deref or log-redaction. Under `AGENTS.md` §2 a
  security fix is neither disclosed nor staged by Vibe (a human owns it), so they are **not
  named here** and were not analysed further. This is a policy decision, not a link analysis.
- **Exhaustive closed-PR sweep (2026-12-02).** All **204** closed PRs (**153** unmerged) were
  paged and checked against this file: every one is staged, mentioned, or in the security-adjacent
  set above. The three remaining never-flagged closed PRs were re-examined and **not staged**:
  `#107` (`-invertmempool` — when the mempool is full, evict the *highest*-fee transactions and
  keep the lowest; off by default, the reverse of Knots' eviction design, no plausible benefit),
  `#365` (test-only: skip the completion-file comparison in PR CI) and `#377` (MSVC C4305
  `1.2`→`1.2f` in `mempoolstats.cpp` — the fix is **already present** at the tip, so redundant).
- **Historical / stale — not staged:** 2017–2024-vintage closed PRs whose base is many
  releases behind (`#11`, `#13`, `#23`, `#27`, `#40`, `#53`, `#54`, `#55`, `#76`, `#78`, `#84`,
  `#85`, `#86`, `#89`, `#100`, `#101`, `#102`, `#103`, `#133`, `#155`, `#156`, `#165`, `#167`,
  `#170`, `#192`, `#196`, `#198`, `#211`, `#223`, `#235`, `#258`, `#302`); they add
  nothing the current tree lacks.
- **Review backlog (2025–2026 feature/policy/GUI) — re-check state and own-delta before any
  future batch:** `#99`, `#106`, `#126`, `#131`, `#134`, `#135`, `#136`, `#148`, `#150`,
  `#151`, `#157`, `#160`, `#162`, `#194`, `#200`, `#214`, `#215`, `#219`, `#245`, `#251`,
  `#262`, `#269`, `#272`, `#276`, `#277`, `#283`, `#284`, `#287`, `#288`, `#290`, `#292`,
  `#296`, `#297`, `#303`, `#381`, `#388`. (Several are near-duplicates of each other or of
  already-staged lines; a screener will dedupe before any staging.)
- **Review backlog — re-scanned against the tip (2026-12-02, second pass).** Every item was
  re-checked against the published tip `5d543fda1a93`. **Already in the accumulated tree
  (REDUNDANT):** `#126`, `#131`, `#134`, `#136`, `#148`, `#150`, `#157`, `#160`, `#162`, `#214`,
  `#215`, `#245`, `#262`, `#269`, `#272`, `#276`, `#277`, `#284`, `#287`, `#288`, `#290`, `#292`,
  `#296`, `#297`, `#303` — each item's exact code is present (e.g. `BaseIndex::GetDisableAction()`,
  the banman sweep-at-expiry scheduler, `/clearhistory`, `OPNetWitnessSize`/op-net datacarrier,
  `-permitephemeral`/`-permitbareanchor`, `-minrelaymaturity`/`-minrelaycoinblocks`,
  `-subdustfeepenalty` (at `validation.cpp:1164`), the sweep-privkey Qt dialog, the Windows
  taskbar-progress COM port, `FormatSubVersion(..., base_name_only)`). **Still DEFER:** `#99`
  (rewrites the global `ParseMoney`; needs a rework) and `#219` (a large mempressure rework that
  duplicates the already-staged `k261`/`k279`; conflict- and build-break-prone — re-check before
  any staging). **REJECT:** `#381` (the Bitcoin Purity fork), `#388` (empty "Initial plan" WIP).
  **No new inbound:** a fresh open/closed PR scan found nothing new; all 97 open PRs remain
  dispositioned. Nothing in the backlog was stageable this pass.

### Screening results — closed-PR tranches, 2026-12-02

- **Tranche 1** (`#301`, `#309`, `#320`, `#328`, `#330`, `#332`, `#336`, `#339`, `#352`, `#354`)
  was screened and audited (LLM-only): **all REDUNDANT** — every own-delta is already satisfied
  by the base tag `v29.5.1.knots20260508` (= `knots/29.x-knots` tip `b4c8f9f4aa`) and by
  `29.x-vibe`; each was superseded by an identically-titled commit already merged upstream
  (`#301`→`29c776d41f`, `#309`→`d56e7cf772`, `#320`→`1edac2c0b6`, `#328`→`4eb3a18be7`,
  `#330`→`4334b1ea5b`, `#332`→`fa9fa8024d`, `#336`→`efe9d68f35`, `#352`→`20d3c57ae0`,
  `#354`→`945e1fb7fb`; `#339`'s head is an ancestor of the tag). Nothing staged. `#330` was
  flagged security-adjacent and not analysed further per `AGENTS.md` §2 — it is already merged
  upstream, so there is nothing to disclose or route.
- **Tranche 2** (`#88`, `#222`, `#370`, `#375`, `#386`, `#394`, `#415`, `#417`, `#418`, `#437`,
  `#438`, `#439`, `#441`, `#443`, `#444`, `#484`, `#501`, `#514`) was screened and audited
  (LLM-only). **STAGE shortlist** (to be integrated in the next batch):
  - `#484` — `mempool: persist only explicit fee deltas`. **Superseded: REDUNDANT.** The base
    tag already contains the exact fix (same code and comment) in
    `src/node/mempool_persist.cpp`; not staged.
  - `#418` — never start header sync with a pre-fork peer (P2P sync-source policy; deps in base).
  - `#88` — signet miner max-interval floor `<960`→`<1` (tooling only; based on `27.x-knots`,
    needs a rebase onto `29.x-knots`).
  - `#415` / `#417` — `getminerrevenue` / `getcoinbasepayouts` read-only RPCs: **stage the net
    delta only.** Both branches contain an *earlier, reverted* banned-concept commit — `#415`
    a B2 "retire the block subsidy", `#417` a B3 "reject coinbases paying a listed script" —
    which must **not** be replayed.
  - `#439` **partial** — only the `src/policy/coin_age_priority.cpp` dust-exclusion guard; its
    TRUC-default flip duplicates the already-staged `k447`.
  **REJECT — B3:** `#222` (a consensus `versionbits` deployment stub for BIP‑0444, plus
  chainparams wiring), rejected before audit.
  **REDUNDANT (already in base):** `#370`, `#375`, `#386`, `#394`, `#437`, `#438`, `#441`,
  `#443`, `#444`, `#514`. **DEFER:** `#501` (a doc-only release-note fragment — the tail drops
  fragments, so it is folded into the Vibe notes instead). (Note: GitHub's title hints for
  `#394`/`#418` are swapped — `#394` is the seeds regen, `#418` the header-sync policy.)
- **Tranche 3** (37 older long-closed PRs) was screened and audited (LLM-only). **STAGE
  shortlist:**
  - `#106` — Qt: fix a block-view crash during IBD (run `setItemText` on the GUI thread).
    **Superseded: REDUNDANT** — the accumulated tree already queues `updateBestBlock` on the
    GUI thread (commit `47ae1e1ac3`); not staged.
  - `#151` — extend `-rejecttokens` to catch OpenStamps messages. **Superseded: REDUNDANT** —
    the base tag already rejects the `"stamp:"` P2WSH pattern as `tokens-olga` via
    `CScript::IsOLGA`; the candidate's matcher is a weaker duplicate; not staged.
  - `#194` — two-row status bar with a centred progress display. (Subsumes `#288`.)
  - `#200` — enable the extra-tx cache only after the first `getblocktemplate`; adds
    `getextratxinfo`.
  - `#251` — initialise `KeyOriginInfo::fingerprint` (uninitialised-member hygiene).
  - `#283` — Qt Fusion-based system/light/dark theme selector (layers on `#194`).
  - `#288` — expand the sync progress bar (one-liner; subsumed by `#194`, stage only if
    `#194` is dropped).
  **REJECT:** `#381` (the whole *Bitcoin Purity* fork — B3 consensus pin + B4 remote
  "official package" source + third-party branding, rejected at screen), `#388` (an empty
  `Initial plan` WIP commit). **DEFER:** `#99` (its `-minrelaytxfee` warning rewrites the
  global `ParseMoney` and can throw on an empty arg — needs rework), `#134` and `#135`
  (superseded by the tree's own software-expiry / `-uaspoof` rework), `#219` (a large
  mempressure rework on an old base). **REDUNDANT (22)** — the rest; each is already in the
  accumulated tree.

## Watchlist checks

- Re-check upstream PR state with `spec/check-pr-updates.pl` before adding a new
  candidate, and read **comments on closed PRs** — a closed-but-unmerged PR is still a
  valid candidate for Vibe.
- New unreviewed/LLM changes arrive as PRs on `BitcoinVibe/bitcoin` and are picked up by
  `spec/triage.sh` / `check-vibe-activity.sh` (see `README.md`, "Monitoring the Vibe repo").
- **Full reconciliation, 2026-12-02.** Every one of the **97 open** `bitcoinknots/bitcoin` PRs
  is now dispositioned (a staged spec id, a note, or a mention in this file), and the
  recently-updated **closed-but-unmerged** set was scanned the same day — its B3/consensus
  items rejected, its candidates screened, and its clearly redundant ones marked. New closed
  PRs still need the same read (a closed-but-unmerged PR remains a valid candidate).
- **ORDERING (Luke, 2026-12-03):** when the **Guix StartOS** candidate lands, it goes into
  the spec **before `v5`** (which sits just before `v6` at the end of the candidate list,
  immediately before the release tail); see the ORDERING comment in
  `spec/vibe-next-29.spec`.
- **`v5`** = `BitcoinVibe/bitcoin` **PR #5** ("Guix-built native Android APK",
  `luke-jr/llm/feat/android-play-apk` @ `1662b2844fa3`, 29 commits, `Codex`-authored,
  LLM-only, no upstream PR) is **staged** as `vibedev/android-play-apk-29`. Screened
  clean and audited benign over four parallel read-only passes; carries a Vibe-only
  branding fixup that renames the Android launcher label and the application id
  (`org.bitcoinknots.qt` → `org.bitcoinknots.qt.vibe`, and the node module →
  `org.bitcoinknots.android.vibe`). See `spec/candidates/v5.md`.
- **`v6`** = `BitcoinVibe/bitcoin` **PR #6** ("validation: connect one block per step on the
  background chainstate", `FlyTheElephant1:background-one-block-vibe` @ `2a64b3dff666`,
  single commit, no upstream PR) is **staged last** as `vibedev/background-one-block-vibe-29`.
  Screened clean and audited benign (LLM-only); a validation-scheduling / RPC-locking change
  (batch size `{1,32}`, an in-flight-RPC yield). See `spec/candidates/v6.md`.
- **Inbound:** `BitcoinVibe/bitcoin` **PR #3** ("Populate PSBT_GLOBAL_XPUB",
  `luke-jr/llm/psbt-global-xpub` @ `b973b0283347`) is now **staged** as `v3`
  (`vibedev/psbt-global-xpub-29` @ `07b963f458`). **PR #1** (`v1` btrfs) is
  staged/`vibe-merged`; **PR #2** (`v2`) is staged but GitHub auto-closed it, and **PR #4**
  resubmits the same head (`e8c7521519f7`) and carries the open record (see `v2.md`).
