timestamp 2026-11-30 20:20:00
# Regenerating the spec must be reproducible. With `lastapply no-merge` the driver does
# not re-merge each stored column-3 commit on top of itself, which makes the
# (bump_version=...) pseudo-directive (and every branch step) a fixed point across runs.
lastapply no-merge

# Base: newest Knots release tag.
checkout v29.5.1.knots20260508
@29.x-vibe
# 29.5.2 candidates (human/upstream Knots PRs, unchanged order)
	k523  luke-jr/fix_torcontrol_dc_handlers	1329b2314c	last=5e269a5fe08f
	k524  luke-jr/qt_ipc_cleanup	5dce721204	last=996c8b431cde
	k500  2rdzy/backport-35975-malleated-metadata-sync	ef1540ad73	last=f4c9881d3d58
	(CHECK-LAST)	last=2c6047df8746 origin-pull/35975/head
	k505  2rdzy/wallet-malleations-replaced-on-load	4782c04cc0	last=944632145ade
	k522  vibedev/k522-29	16ec38ee07	last=3e8d07b4f7 origin-pull-k/522/head
	(CHECK-LAST)	last=5e0e0e06f6cd vibedev/k522-29
	(CHECK-LAST)	last=3e8d07b4f7 origin-pull-k/522/head
	k525  privkeyio/datacarrier_bpub_anyscript-29+knots	ff0191ffe2	last=487c8f453788
	k389  jasonsopko/policy-fake-outputs	9c6308720b	last=7659713bace2

# ---- bitcoinknots/bitcoin milestone 11 ("TBD Feature-including release"): human/upstream feature candidates ----
# NOTE: k254 (cmake-hardening-module) is placed before k237 (159-build-checks). k254's
# commits are an ANCESTOR of k237, so merging k237 first makes k254 a no-op and the
# assembler aborts; this deviates from strict numerical order deliberately.
	k154  privkeyio/kwsantiago/gui-options-rpc-export	97c95bbceb	last=8cc902ecfc53
	k254  privkeyio/cmake-hardening-module	9c9da8bc70	last=5c77cb564518
	k237  privkeyio/159-build-checks	06b7a502a6	last=49e69180ed51
	k263  vibedev/k263-29	ba2ed43549	last=457ec48410fe origin-pull-k/263/head
	(CHECK-LAST)	last=64815da0e9b1 vibedev/k263-29
	(CHECK-LAST)	last=457ec48410fe privkeyio/fix-vsize-sigops-datacarrier
	k286  Bortlesboat/gui-warn-missing-config	c7edbe08db	last=ec658cdc9332
	k291  vibedev/k291-29	5d7051b34e	last=ea4e3496f1f1 origin-pull-k/291/head
	(CHECK-LAST)	last=45170165e497 vibedev/k291-29
	(CHECK-LAST)	last=ea4e3496f1f1 luke-jr/checkpoint_update_pr34677-29+knots
	k392  jasonsopko/qa-header-v2	0a5307c50a	last=0f18ab4ca0c6
	k401  2rdzy/gui-collapsible-banlist	370ad2903d	last=87441cdbb59f
	k431  chrisguida/stuck_invalid_block_retest-29	2d7803cdfa	last=c80169ddac97
	k447  connorslab/policy-truc-only	6325ead011	last=d54ef1e1ae89
	k452  2rdzy/port-core-35550-sendcmpct-announce	ecc551e6a0	last=c080c0e25f28
	k460  privkeyio/intro-keep-existing-prune	bc48d2f00e	last=fe5fb9487cd1
	k481  vibedev/k481-29	30948564b9	last=5392b6598c origin-pull-k/481/head
	(CHECK-LAST)	last=26cc187940 vibedev/k481-29
	(CHECK-LAST)	last=5392b6598c chrisguida/policy-script-whitelist
	k482  privkeyio/cbm-historical-regtest	4a1ce8575a	last=182af72fbd3b
	# k487 (jasonsopko/policy-ln-taproot-revoke) is folded into k489-29/k527-29 (merged as a
	#   dependency there); a standalone line would be a no-op and abort the assembler.
	k488  jasonsopko/net-serve-blake2b-to-download-peers	f6b4f090af	last=022156961fb5
	k489  vibedev/k489-29	883ff2e7f2	last=40099c724408 origin-pull-k/489/head
	(CHECK-LAST)	last=200d58c28fdb vibedev/k489-29
	(CHECK-LAST)	last=40099c724408 jasonsopko/policy-token-messages
	k493  2rdzy/backport-35984-psbt-sighash-single	f8026ae798	last=2e0d8851e89a
	k494  2rdzy/backport-34931-utxo-abort-on-error	6ec5b73db7	last=7e8885e527f7
	k495  2rdzy/backport-35833-log-newlines	b93b29d6c9	last=1512c2c3b677
	k511  privkeyio/blake2b-static-init-param	56f9ea96e1	last=16054ca2b4be
	k512  privkeyio/blake2b-kat-vectors	352057d333	last=68614c0998cc
	k517  luke-jr/blake2b_wo_nodewitness	d8eb828d4e	last=2f80a3055a68
	k518  luke-jr/rpc_drop_noncerange	51d9faf88c	last=59fed3064f47
	k519  luke-jr/rpc_gbt_implicit_segwit	d49845a891	last=c3cd845bfadf
	k527  vibedev/k527-29	3334a73dc3	last=e1cfed69549c origin-pull-k/527/head
	(CHECK-LAST)	last=6786206cf8b9 vibedev/k527-29
	(CHECK-LAST)	last=e1cfed69549c jasonsopko/policy-unproven-keys
	k528  RobertClarke/default_minrelay_100	f7c4653a5d	last=938310402005


# ---- Follow-on candidates (open-PR sweep 2026-12-02; clean-merge, screened + audited LLM-only) ----
	k529  privkeyio/tor-onlynet-noproxy-warning	9a06c450a5	last=d465df920a52
	k530  jasonsopko/ci-each-commit-ubuntu-2404	19854c5aa7	last=611ed0b372b7
# k533 (closed-unmerged sweep 2026-12-16) was staged and then reverted whole on 2026-12-17: it is
# one author's brand-new coin (ZBTC, 21M cap + premine, no consensus wiring), not Bitcoin. The
# three non-coin fixes it buried live on as v7; its notes stay in spec/candidates/k533.md.
	k367  Rob1Ham/verify-commits-divergent-history	ca8373253c	last=8789d482d6b9
	k393  jasonsopko/txbridge					0b896e1f8c	last=1b12c3822aa3
	k408  2rdzy/verify-binaries-knots			600ee4a327	last=4b495ba45e81
	k347  pdath/bug-unitester-escaping			90a843a004	last=e75e047b59d6
	k331  privkeyio/fix-rpcconsole-wallet-selector-sync	be4afdaf6e	last=0f74ad0ba8ee
	k315  pdath/feature-jemalloc				2eb04dea54	last=b6accde72796
	k307  pdath/blocknotify-http				4440535d9b	last=084ec8a6bbd7
	k278  privkeyio/feature-runtime-scriptcheck-calibration	3b2bdaa762	last=4c610545cf04
	k270  privkeyio/compile-tr-native			3ceea096c9	last=3f21771b496f
	k248  8144225309/doc-zmq-clarify-data-scope	e8f4201567	last=e34d70c0dda3
	k247  Retropex/rpcexpiry					7308b9240c	last=60b618c3aca4
	k240  Ataraxia009/clean-up-load-chainstate	e59cd92912	last=923c3ab25ad1
	k236  Retropex/guix-docker					ce0236b1f4	last=15f098b38369
	k233  Ataraxia009/rpc-doc-update			713a2d8bad	last=7e903b362997
	k209  mstampfer/test-feature-block-bad-version-log	760748ea54	last=f6cb99648c18
	k182  bigshiny90/v29.1-optionsdialog-validation-fixes	0275b8e975	last=bb701223ab55

# ---- LLM/Vibe candidates (BitcoinVibe/bitcoin PRs; integrated by rebasing onto vibedev) ----
# ORDERING (Luke, 2026-12-03): when the Guix StartOS candidate lands, place it *before*
#   v5 (v5 = luke-jr/bitcoin:llm/feat/android-play-apk). v5 is staged after the Knots
#   candidates so its Android/Qt/Guix delta reconciles with k283 in its own integration
#   branch rather than forcing a rebuild of every candidate after it (v6 now follows v5).
# v1: NOCOW on block/undo files (BitcoinVibe PR #1; no upstream PR).
	v1  vibedev/btrfs-nocow-29	17ac0f1c27	last=322986217bea origin-pull-v/1/head
	(CHECK-LAST)	last=48d52b5075d1 vibedev/btrfs-nocow-29
	(CHECK-LAST)	last=322986217bea luke-jr/llm/feature/20261109/btrfs-nocow
# v2: on-demand/automatic block re-fetching on pruned nodes (BitcoinVibe PR #2/#4; no upstream PR).
	v2  vibedev/prune-refetch-29	9920f8be22	last=e8c7521519f7 origin-pull-v/4/head
	(CHECK-LAST)	last=63dc6c3796bf vibedev/prune-refetch-29
	(CHECK-LAST)	last=e8c7521519f7 luke-jr/llm/rw/prune-refetch
# v3: populate PSBT_GLOBAL_XPUB from descriptor origins (BitcoinVibe PR #3; upstream bitcoin/bitcoin#36154).
	v3  vibedev/psbt-global-xpub-29	686f910c67	last=b973b0283347 origin-pull-v/3/head
	(CHECK-LAST)	last=07b963f45874 vibedev/psbt-global-xpub-29
	(CHECK-LAST)	last=b973b0283347 luke-jr/llm/psbt-global-xpub


# ---- Deferred conflict/rebase set (open-PR sweep 2026-12-02) ----
# Upstream Knots candidates that needed conflict resolution; integrated by rebasing
# onto vibedev. Placed after the Vibe candidates because k313 rewrites
# src/net_processing.h in the same region as v2; basing on the v3 result keeps every
# merge a clean fast-forward. Screened against BANNED-CONCEPTS.md and audited
# (LLM-only) on 2026-12-02.
	k342  vibedev/k342-29						0395d2ea2a	last=6d5c5759c9f6 origin-pull-k/342/head
	(CHECK-LAST)	last=146e790fca0f vibedev/k342-29
	(CHECK-LAST)	last=6d5c5759c9f6 privkeyio/fix-miner-package-weight
	k275  vibedev/k275-29						65f708474e	last=b014322790ba origin-pull-k/275/head
	(CHECK-LAST)	last=bec1fb61959e vibedev/k275-29
	(CHECK-LAST)	last=b014322790ba privkeyio/feature-rbf-feerate-mode
	k313  vibedev/k313-29						5ced728dba	last=fdf999c6e910 origin-pull-k/313/head
	(CHECK-LAST)	last=c6758c062cfb vibedev/k313-29
	(CHECK-LAST)	last=fdf999c6e910 pdath/feature-persist-extra-pool
	k314  vibedev/k314-29						989c5e2f98	last=1123cf1eb8a2 origin-pull-k/314/head
	(CHECK-LAST)	last=64d830408afe vibedev/k314-29
	(CHECK-LAST)	last=1123cf1eb8a2 pdath/doc-contributing


# ---- 2026-12-02 open-PR sweep, semantic-port batch (m11 policy engine) ----
# Upstream Knots candidates whose deltas needed a hand port into the rebuilt policy
# engine; integrated by rebasing onto vibedev. k343 is based on the batch tip because
# it overlaps k280 in src/kernel/mempool_entry.h, src/policy/settings.cpp and
# src/test/fuzz/util/mempool.cpp; its doc/release-notes.md hunk is dropped (the release
# tail replaces that file). Screened against BANNED-CONCEPTS.md and audited (LLM-only)
# on 2026-12-02.
	k199  vibedev/k199-29						2f3ef9a638	last=6a7b5bdc70aa origin-pull-k/199/head
	(CHECK-LAST)	last=aa40820478e0 vibedev/k199-29
	(CHECK-LAST)	last=6a7b5bdc70aa mstampfer/cmake-zsh-completion-only
	k280  vibedev/k280-29						198574d848	last=92d9cf38beb4 origin-pull-k/280/head
	(CHECK-LAST)	last=0ad9c39dc61b vibedev/k280-29
	(CHECK-LAST)	last=92d9cf38beb4 privkeyio/feature-priority-vsize-discount
	k338  vibedev/k338-29						5f75f3e4d0	last=dd4a7c56dee8 origin-pull-k/338/head
	(CHECK-LAST)	last=edf03ecce181 vibedev/k338-29
	(CHECK-LAST)	last=dd4a7c56dee8 privkeyio/block-min-feerate-ramp
	k261  vibedev/k261-29						11e58546a2	last=0d95f2d92f4d origin-pull-k/261/head
	(CHECK-LAST)	last=55aa6d44eb30 vibedev/k261-29
	(CHECK-LAST)	last=0d95f2d92f4d privkeyio/216-rework-memory-pressure-system
	k279  vibedev/k279-29						913336c77b	last=274664b4501a origin-pull-k/279/head
	(CHECK-LAST)	last=f389e380810c vibedev/k279-29
	(CHECK-LAST)	last=274664b4501a privkeyio/feature-autosize-dbcache
	k326  vibedev/k326-29						de25e9ddd0	last=a509a85010b7 origin-pull-k/326/head
	(CHECK-LAST)	last=b451b45d42cc vibedev/k326-29
	(CHECK-LAST)	last=a509a85010b7 pdath/lib-univalue-yyjson-pr
	k343  vibedev/k343-29						7058b19058	last=df23907af578 origin-pull-k/343/head
	(CHECK-LAST)	last=0935fa3cca20 vibedev/k343-29
	(CHECK-LAST)	last=df23907af578 privkeyio/policy-scriptsig-cost

# ---- Backlog batch (previously-unrecorded open PRs, screened 2026-12-02) ----
# Open Knots PRs that had not been recorded as staged/deferred/rejected. Each screened
# against BANNED-CONCEPTS.md and audited (LLM-only). k232 is chained on k224 (both edit
# cmake/script/CoverageInclude.cmake.in). #138 was redundant (the base already satisfied
# it) so it is not staged; #119 was rejected on the malice audit; #378/#456/#475 were
# deferred. Still held: #324 (RDTS path, left untouched).
	k96  vibedev/k96-29							adda7bfec0	last=2d944a2a0345 origin-pull-k/96/head
	(CHECK-LAST)	last=31ac4eeca05e vibedev/k96-29
	(CHECK-LAST)	last=2d944a2a0345 lucas-naman/update-repo-url-in-doc
	k224  vibedev/k224-29						597ec772fa	last=b581b4447222 origin-pull-k/224/head
	(CHECK-LAST)	last=43d6f7fe147e vibedev/k224-29
	(CHECK-LAST)	last=b581b4447222 tevios/rcov-and-genhtml
	k232  vibedev/k232-29						94c72b60a4	last=0ebd401a8028 origin-pull-k/232/head
	(CHECK-LAST)	last=100ce2812d93 vibedev/k232-29
	(CHECK-LAST)	last=0ebd401a8028 tevios/update-coverage-include-mapport-test
	k158  vibedev/k158-29						336a799792	last=6595c90ad3d0 origin-pull-k/158/head
	(CHECK-LAST)	last=5341ac174640 vibedev/k158-29
	(CHECK-LAST)	last=6595c90ad3d0 luke-jr/pruneduringinit_diskcheck
	k104  vibedev/k104-29						a2c925a51d	last=1a7d1213560a origin-pull-k/104/head
	(CHECK-LAST)	last=e88595f041ab vibedev/k104-29
	(CHECK-LAST)	last=1a7d1213560a rebroad/trafficgraphwidget-knots


# ---- Held-open batch (open PRs held on upstream review state, staged 2026-12-02) ----
# #271/#281/#412 were previously held on upstream changes-requested / concept NACKs;
# Vibe stages unreviewed changes regardless. Screened against BANNED-CONCEPTS.md and
# audited (LLM-only). Chained: k281 on k271 (both edit src/qt/optionsdialog.{cpp,h});
# k412 on k281 (k271/k412 both edit test/functional/test_runner.py).
	k271  vibedev/k271-29						47a117c103	last=3376dc7aa6b0 origin-pull-k/271/head
	(CHECK-LAST)	last=2fe60a6a579a vibedev/k271-29
	k281  vibedev/k281-29						8f55f9b3d8	last=41f020bea247 origin-pull-k/281/head
	(CHECK-LAST)	last=bf6a6c6be302 vibedev/k281-29
	k412  vibedev/k412-29						a93360cee8	last=363d44334efb origin-pull-k/412/head
	(CHECK-LAST)	last=ab6c88c43206 vibedev/k412-29


# ---- Closed-PR tranche batch (closed upstream PRs, staged 2026-12-02) ----
# Screened against BANNED-CONCEPTS.md and audited (LLM-only). #415/#417 are staged as
# RPC-only net deltas: each branch carried an earlier reverted banned commit (B2/B3)
# that was dropped. Chained: k418 on k200 (src/net_processing.cpp); k415 on k418,
# k417 on k415 (test_runner.py, src/rpc/{blockchain,client}.cpp).
# Dropped as redundant with the base tree: #106, #151, #484.
	k200  vibedev/k200-29						548fc0e504	last=47ac766bac98 origin-pull-k/200/head
	(CHECK-LAST)	last=13791ae42f76 vibedev/k200-29
	k418  vibedev/k418-29						ccdc8a3dc0	last=7f430380cfb4 origin-pull-k/418/head
	(CHECK-LAST)	last=71e199f47564 vibedev/k418-29
	k415  vibedev/k415-29						b4e7e3117d	last=ba2b21445a42 origin-pull-k/415/head
	(CHECK-LAST)	last=0f5917d11dd4 vibedev/k415-29
	k417  vibedev/k417-29						0b9931a472	last=8b0635062e1a origin-pull-k/417/head
	(CHECK-LAST)	last=ad78d3339dbd vibedev/k417-29
	k194  vibedev/k194-29						39c437a47c	last=a5d4250f845a origin-pull-k/194/head
	(CHECK-LAST)	last=c56b199b5080 vibedev/k194-29
	k251  vibedev/k251-29						a5189c2d86	last=054b93d58f23 origin-pull-k/251/head
	(CHECK-LAST)	last=820081ae1499 vibedev/k251-29
	k88   vibedev/k88-29							eb1356d5b7	last=baf06d83a5c9 origin-pull-k/88/head
	(CHECK-LAST)	last=c17f353d355c vibedev/k88-29




# ---- Qt theme selector + priority-mining dust guard (staged 2026-12-02) ----
# Screened against BANNED-CONCEPTS.md and audited (LLM-only). #283 layers on k194
# (both edit the Qt status bar / options dialog); staged as one rebased commit.
# #439 is staged as a guard-only net delta: its branch also flipped the -mempooltruc
# default, already staged by k447, so only the priority coin-age dust guard is kept.
	k283  vibedev/k283-29						34bf87de60	last=f42c5d39e122 origin-pull-k/283/head
	(CHECK-LAST)	last=8b9f98c82f8c vibedev/k283-29
	k439  vibedev/k439-29						9138b74799	last=d896460b810c origin-pull-k/439/head
	(CHECK-LAST)	last=8a90f0d389eb vibedev/k439-29
# v5: Guix-built native Android APK (BitcoinVibe PR #5; no upstream PR).
	v5  vibedev/android-play-apk-29	4b85e48418	last=1662b2844fa3 origin-pull-v/5/head
	(CHECK-LAST)	last=03837608d755 vibedev/android-play-apk-29
	(CHECK-LAST)	last=1662b2844fa3 luke-jr/llm/feat/android-play-apk
# v6: connect one block per step on the background chainstate (BitcoinVibe PR #6; no upstream PR; staged last).
	v6  vibedev/background-one-block-vibe-29	6acc60f9ab	last=2a64b3dff666 origin-pull-v/6/head
	(CHECK-LAST)	last=f5df86c5fc1e vibedev/background-one-block-vibe-29
# v8: the non-coin part of k533, dug out of it while k533 itself was reverted (BitcoinVibe PR #8;
# upstream source bitcoinknots/bitcoin#533, closed unmerged by its author). The list commit is Vibe's.
# #7 was the first attempt, targeting 29.x-vibe, where the head commit became a parent of the
# published merge and GitHub auto-marked it merged (PROCESS-IMPROVEMENTS 33). #8 targets the
# `__PR_target` branch (just the latest Knots tag), so it keeps its real diff and stays open; its
# head is BitcoinVibe/v7-29.
	v8  vibedev/v8-29	af120fb8bd	last=4b173bea1c origin-pull-v/8/head
	(CHECK-LAST)	last=4b173bea1c vibedev/v8-29
# ---- Vibe release tail (mirrors Knots end-of-release work) ----
# Pre-branding: drop upstream release-note fragments added by candidates.
	n/a   (delete_release_notes_fragments)		2dbddbd4ba
# Branding: "Bitcoin Knots" -> "Bitcoin Vibe Node" (name + BIP14 user-agent).
	n/a  vibedev/vibe_branding-29	4e72814c27	last=35bb33a8c9 vibedev/vibe_branding-29
# Bump the release suffix, preserving Knots ancestry (same mechanism as Knots' spec):
#   29.5.1.knots20260508.vibe20261208
#   -> /Satoshi:29.5.1/Knots:20260508/Vibe:20261208/
	n/a  (bump_version=knots20260508.vibe20261208)	ea031ad584
# Vibe release notes (replaces the upstream Knots notes at release time).
	n/a  vibedev/vibe_relnotes-29	b9473d4318	last=4f2a3ba441 vibedev/vibe_relnotes-29
# TODO(release): regenerate doc/man + shell completions + share/examples/bitcoin.conf
#   (Knots: cherrypick 68b8ee1ccf0). Requires a CMAKE_BUILD_TYPE=Release build
#   and the maintainer dobuild/runtest scaffolding.
# TODO(release): Vibe-specific doc/{bips,files}.md (Knots: cherrypick 488640fe20b).
# TODO(branding): the OCR-Bitcoin font and the prebuilt share/pixmaps/* binaries (the
#   Qt/NSIS icon SVG sources now use vibe-logo.svg), HOMEPAGE/BUGREPORT/SOURCE URLs,
#   the QAPP_APP_NAME_* settings namespace, and the full doc/README rebrand - deferred
#   until the project has a canonical home.
