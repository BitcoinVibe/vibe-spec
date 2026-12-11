# Upstream reports

Upstream comments are posted by the role-less machine account **`luke-jr-bot`** — comment-only
(see `AGENTS.md` §2 and `PROCESS-IMPROVEMENTS.md` §15) — via `tools/upstream-comment.sh`
(token in `~/.config/knotsai/upstream-comment-token`). This directory keeps the body of each
report for the record.

Name each file for the upstream PR/issue (e.g. `k481.md`). Each file separates the posted
**body** (between the `BEGIN`/`END COMMENT BODY` markers) from internal notes that are never
posted, and records the post date and URL.

Only file a report for a **concrete** issue (a defect, a broken conflict resolution, a PR
conflict, or a question the author should answer) — never for routine Vibe staging status or
provenance.

**Report each issue once.** Check this directory (and the target's existing comments) before
posting; `tools/upstream-comment.sh` refuses an identical body, and its `--allow-duplicate` is
for when a **human** explicitly asks for a re-check. A file may hold more than one posted body
(use one `BEGIN`/`END COMMENT BODY` block per comment, as `k481.md` does).
