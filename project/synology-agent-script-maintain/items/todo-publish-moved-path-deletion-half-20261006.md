---
source: close-check-rumi 2026-10-06 步驟 1 Intent 2（固定動作）
original_date: 2026-10-06
status: todo
---

## 2026-10-06 新增待辦：`publish -Paths` 對被 `git mv` 移走的舊路徑 pathspec 失敗，省略舊路徑則刪除半邊不進 commit

**現象**：NAS 端先 `git mv items/<d> archive/<d>`（已 staged rename），再 `publish -Paths ...,archive/<d>,items/<d> -IgnoreNoise -SkipRebase`：帶舊路徑 → `git add (scoped)` 報 `pathspec did not match any files` 並整個失敗；省略舊路徑 → 成功但 commit 只含新路徑，刪除半邊留在 index（`D `），上游同時有新舊兩份。手動以 `git commit -- <old path>` + `git push` 補救。

**固定動作（不需 LLM 介入）**：`-Paths` 項目若不存在於工作樹但存在於 index/HEAD，改走 `git add -A -- <path>`；commit 後輸出剩餘 staged 清單，非空即警告。

**驗收**：重現 `git mv` 資料夾後 publish（含舊路徑與不含舊路徑兩種呼叫），commit 同時含新增與刪除，上游無舊路徑；`git status` 無遺留 staged。

關聯：[[close-check-rumi-item-71-publish-paths-git-mv-deletion-half-lost]]（在 close-check-rumi 專案的 item 71）。

## 2026-10-07 補充：自 `token-saving` 專案轉入的同症狀記錄

（使用者裁示 `synology-git-backend` 屬本專案管轄；與上方 2026-10-06 項為同一根因，併入此檔不另立新檔。以下為原 `token-saving/items/todo-backend-publish-staged-deletion-bug.md` 內容，逐字保留。）

### 來源

2026-10-06 closeout 時遇到：`synology-git-backend.ps1` 的 `publish`／`remove-commit`，在 `-Paths` 含「已 staged 的刪除」（例如 `move` 之後的舊路徑）時，會因 `git add -- <已刪除路徑>` 回 `pathspec did not match any files` 而失敗。v2.11.4 的 probe 修正只涵蓋 probe 輸出為空的情況，而 staged deletion 在 `git status --porcelain` 會有 `D ` 行，所以沒被涵蓋。

## 暫行做法

先對舊路徑做 `git reset -q -- <舊路徑>`（變成未 staged 的刪除），再 `publish` 該路徑即可。

## 待辦

在 `synology-git-backend` 的治理流程修正：scoped add 對 staged deletion 要略過或改用 `git add -A -- <path>`。governed asset，不可直接 Edit。

## 完成條件

`move` 後單次 `publish` 含舊路徑與新路徑可成功 commit。
