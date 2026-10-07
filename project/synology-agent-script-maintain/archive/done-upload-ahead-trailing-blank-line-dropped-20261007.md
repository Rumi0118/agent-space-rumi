---
source: items/todo-git-sync-upload-ahead-force-not-forwarded-20261006.md（AC-4 雜湊比對，2026-10-07）
source_heading: "git-sync-upload-ahead 讀 blob 時丟掉結尾多餘空行（位元不一致）"
original_date: 2026-10-07
status: done
---

## `git-sync-upload-ahead` 讀 blob 後丟掉結尾多餘的空行

**來源**：Force 修復項 AC-4 的「NAS 端內容與本機 blob 逐位元相同」比對（2026-10-07）。

**現象**：`todo-basehash-guard-no-baseline-helper-20260911.md` 的 blob 以 `---\r\n\r\n` 結尾（結尾多一個空行），
上傳到 NAS 後少了最後一個 `\n`（CR 去除後 5752 → 5751 位元組，雜湊不同）；其他檔案結尾僅一個換行，不受影響。

**根因**：`Do-GitSyncUploadAhead` 以 `$raw = & git show ...` 取得行陣列後 `($raw -join "`n")`，PowerShell 把
輸出切成行，尾端空行的最後一個換行在 join 時消失；之後只在「不以 `\n` 結尾」時補一個，補不回第二個。

**建議方向**：改以位元組層級讀 blob（`git cat-file blob` 寫到暫存檔，或 `[Console]::OpenStandardOutput`
擷取原始 bytes），再只做 CRLF→LF 正規化；加測試（blob 結尾含 2 個以上換行）。範圍：`synology-agent-script`。

## Contract

路徑：輕量 Tier 2（單一 skill 腳本 + 測試，不動共用治理檔）。

- 範圍：`skill/synology-agent-script/script/synology-agent-script.ps1` 的 `Do-GitSyncUploadAhead` blob 讀取。
- AC:
  - AC-1：blob 結尾含 2 個以上換行時，上傳內容與 blob 逐位元相同（CRLF→LF 後）。
  - AC-2：CRLF 結尾空行（`b\r\n\r\n`）正規化為 `b\n\n`。
  - AC-3：既有 upload-ahead 測試（含 live SSH e2e）與 11 支 self 測試全數通過。
  - AC-4：版本升 v1.3.5（腳本 line 1、describe、SKILL.md frontmatter），版本測試同步。

## Plan

1. RED：`tests/git-sync-upload-ahead.tests.ps1` 加 `trailing-blank-lines-preserved`（先失敗：`61 0a`）。
2. GREEN：以 `cmd.exe /c git show "HEAD:path" > tmp` 取原始位元組，再 CRLF→LF、缺結尾才補 `\n`。
3. 升版 v1.3.5，`script-version-v1-3-4.ps1` 更名 `-v1-3-5`。

## Execute / QA 紀錄（2026-10-07）

- RED 實測：blank.txt 期望 `61 0a 0a` 實得 `61 0a`；crlf-blank.txt 期望 `62 0a 0a` 實得 `62 0a`。
- AC-1 PASS：GREEN 後 `-Only trailing-blank-lines-preserved` 通過。
- AC-2 PASS：同上 crlf-blank 案例通過。
- AC-3 PASS：upload-ahead 全套（含 2 個 live e2e）`[PASS]`；tests/self 11 支逐一 exit 0。
- AC-4 PASS：script-version-v1-3-5 與 skill-md-seven-classifications 通過。
