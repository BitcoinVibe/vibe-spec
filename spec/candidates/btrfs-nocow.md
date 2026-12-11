# Candidate: Btrfs NOCOW on block/undo files

- **Spec id:** `v1` (`BitcoinVibe/bitcoin` PR #1; no *upstream* Knots/Core PR)
- **Original branch:** `luke-jr/llm/feature/20261109/btrfs-nocow` @ `322986217bea6435fd558b9c4ebb3845cf120310`
- **Original merge-base:** `a7c4617524c3` (= tag `v29.4.3.knots20260508`)
- **Rebased branch (used in spec):** `vibedev/btrfs-nocow-29` @ `48d52b5075d1bcc05a70d49c93c5b4d175e943fd`
  (published to `BitcoinVibe-devel/bitcoin`; the spec pins it with `last=48d52b5075`; supersedes
  the earlier tips `56dce06468f5` and `1e634510a2`)
- **Base tag:** `v29.5.1.knots20260508` (`b4c8f9f4aa5715c98d0d550fc1395c2cc7a416f1`)
- **Tracked upstream:** `luke-jr/llm/feature/20261109/btrfs-nocow` @ `322986217bea`, guarded
  by a `(CHECK-LAST)` (the branch merged is the pinned `vibedev` one)
- **Commits:** 14 — the original branch's 13 commits (authored by `Copilot
  <223556219+Copilot@users.noreply.github.com>`), replayed on the rebased branch as
  `merge-script <merge-script@localhost>`, **plus one Vibe-only tip fixup** (`merge-script`)

## What it does

Adds a `-setnocow=<mode>` option (`auto`/`0`/`1`/`blocks`/`all`) that sets the
NOCOW file attribute on newly-created empty block (`blk`) and undo (`rev`) files,
so the filesystem updates them in place instead of copying. Setting is done with
`FS_IOC_SETFLAGS`/`FS_IOC_GETFLAGS` ioctls. The default mode (`Auto`) applies only
on Btrfs (determined with an `fstatfs` check) and preserves an existing compression
attribute; the forced modes (`1`/`blocks`/`all`) instead attempt NOCOW on any
filesystem that supports it. CMake probes `HAVE_FILE_NOCOW` and `HAVE_BTRFS_STATFS`.
Adds unit tests (`src/test/flatfile_tests.cpp`) and a functional test
(`test/functional/feature_blocksnocow.py`).

## Audit (malice / obfuscation)

> LLM audit only — no human reviewed this candidate (it is itself an LLM-generated
> branch). Best-effort, not a guarantee.

Reviewed all 13 commits and the complete diff.

- No network, no `system`/`exec`/`popen`/`fork`, no `dlopen`/`ptrace`, no
  environment scraping, no credential/key/descriptor handling.
- The only syscalls are `fstat`, `fstatfs`, and `FS_IOC_GETFLAGS`/`FS_IOC_SETFLAGS`
  on an already-open block/undo file descriptor. No file paths are derived from
  network input; paths come from the existing block storage dirs.
- `SetFileNoCow` only acts on regular files of size 0 (unless forced), and fails
  safe with `LogWarning` on every error path.
- CMake checks are `check_cxx_source_compiles` probes only; they do not execute
  the built test at configure time.
- The functional test uses raw `fcntl` ioctls via `ctypes`/`array`, which is
  normal for exercising file flags; no obfuscation.
- Grep for high-risk tokens over the whole branch diff matched only MIT license
  URLs.

**Verdict: benign.** Behavior change (NOCOW disables Btrfs data checksums /
compression) is documented in the `-setnocow` help text; not a security issue in
the "malicious/obfuscated code" sense. Flag the default-on `Auto` behavior for
review anyway.

## Conflict resolution (rebase onto base)

The branch is a v29.4.3-era branch, so it conflicted with v29.5.1 in two spots.
Resolved by rebasing the candidate onto the base tag (Knots method):

```
git checkout -B btrfs-nocow-29 luke-jr/llm/feature/20261109/btrfs-nocow
git rebase --onto v29.5.1.knots20260508 a7c4617524c3 btrfs-nocow-29
```

1. `src/flatfile.cpp` — Knots replaced `fseek(...)` with `FileSeek64(...)`.
   Kept `FileSeek64` and inserted the branch's `SetFileNoCow(file, path, m_nocow)`
   call just before the seek.
2. `src/util/fs_helpers.cpp` — Knots refactored `AllocateFileRange` into
   `static AllocateFileRangeUnsynced(...)` plus a thin `AllocateFileRange(...)`
   wrapper. Kept Knots' `AllocateFileRangeUnsynced` and placed the branch's
   `SetFileNoCow(...)` definition above it (the branch's trailing `AllocateFileRange`
   block was the pre-refactor version and was dropped).

Net diffstat vs base is unchanged from the original branch
(15 files, +541/-5), confirming no feature was lost in the rebase.

## Assembly result

Assembled cleanly (`Automatic merge went well`) onto the 29.x-vibe chain for milestone 11
(after `k528`). Assembled merge commit: `33985687c3` (whole-release tip `871a5bb71a`; the
merge message is `Merge v1 via vibedev/btrfs-nocow-29`). The previous-pass tip
`56dce06468f5` and result `dfaa10a299` (whole-release tip `2a30ac6083`) are **superseded**.

- **Rebuilt (milestone 11):** the 13 PR commits were replayed on the base tag, each with
  `Github-Pull: BitcoinVibe/bitcoin#1` + `Rebased-From: <original-sha>`, plus one
  **Vibe-only tip commit** `48d52b5075` "lint: IWYU pragma for bitcoin-build-config.h in
  flatfile tests" — it adds `// IWYU pragma: keep` to `#include <bitcoin-build-config.h>`
  in `src/test/flatfile_tests.cpp`, fixing the `includes_build_config` lint CI breaker
  (assembly-only, **not** build-verified).

## Caveats / TODO

- The rebased branch is published as `vibedev/btrfs-nocow-29` in
  `BitcoinVibe-devel/bitcoin` (the `vibedev` remote), so the spec is reproducible
  elsewhere.
- The branch itself is pinned with `last=322986217bea origin-pull-v/1/head` (the
  `BitcoinVibe/bitcoin` PR #1 head); the `vibedev` branch and the original `luke-jr`
  branch are still tracked by `(CHECK-LAST)` lines so further movement is detectable.
  The `origin-pull-v` remote resolves the PR-head ref, so `v1` now validates without
  `--skip-update-check`.
- Staged as **`BitcoinVibe/bitcoin` PR #1** (`luke-jr:llm/feature/20261109/btrfs-nocow`
  → `29.x-vibe`), which is why the spec id is now `v1`. It is labelled **`vibe-merged`**
  and stays **open** until the change is *moved upstream to Knots after human review*
  (closing is reserved for rejection). Its `mergeable_state` is `dirty` only because
  `29.x-vibe` already contains the branch.
- There is still no *upstream* (Knots/Core) PR, so there are no upstream PR comments to
  review.
