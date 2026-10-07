---
source: items/todo-git-sync-upload-ahead-force-not-forwarded-20261006.md（AC-4 雜湊比對，2026-10-07）
source_heading: "git-sync-upload-ahead 讀 blob 時丟掉結尾多餘空行（位元不一致）"
original_date: 2026-10-07
status: todo
---

## `git-sync-upload-ahead` 讀 blob 後丟掉結尾多餘的空行

**來源**：Force 修復項 AC-4 的「NAS 端內容與本機 blob 逐位元相同」比對（2026-10-07）。

**現象**：`todo-basehash-guard-no-baseline-helper-20260911.md` 的 blob 以 `---\r\n\r\n` 結尾（結尾多一個空行），
上傳到 NAS 後少了最後一個 `\n`（CR 去除後 5752 → 5751 位元組，雜湊不同）；其他檔案結尾僅一個換行，不受影響。

**根因**：`Do-GitSyncUploadAhead` 以 `$raw = & git show ...` 取得行陣列後 `($raw -join "`n")`，PowerShell 把
輸出切成行，尾端空行的最後一個換行在 join 時消失；之後只在「不以 `\n` 結尾」時補一個，補不回第二個。

**建議方向**：改以位元組層級讀 blob（`git cat-file blob` 寫到暫存檔，或 `[Console]::OpenStandardOutput`
擷取原始 bytes），再只做 CRLF→LF 正規化；加測試（blob 結尾含 2 個以上換行）。範圍：`synology-agent-script`。
