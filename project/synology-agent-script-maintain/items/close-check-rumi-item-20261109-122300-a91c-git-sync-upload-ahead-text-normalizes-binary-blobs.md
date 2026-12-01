# 二進位檔經 git-sync-upload-ahead 同步後損毀：根因是 wrapper 把 blob 當 UTF-8 文字改寫（PNG／exe 在上游已壞）

## 現象

2026-11-09 /close-check-rumi（起因：claude-allow-click 沒有自動點 allow）查出根因，並補足 [[close-check-rumi-item-20261109-113030-f458-claude-allow-click-binaries-corrupted-on-upstream]] 當時不知道的原因。

- `synology-agent-script.ps1` 的 `Do-GitSyncUploadAhead`（約 1100-1190 行，第 1177 行）以位元組讀 blob，但接著 `UTF8Encoding.GetString` 解碼、把 CRLF／CR 換成 LF、補結尾換行，再以 UTF-8 文字寫出。非 UTF-8 位元組（例如 PNG 檔頭 0x89）被換成 EF BF BD，exe 因此由 74 MB 膨脹成 135 MB。
- 目前上游（本機 clone HEAD ca5902e、NAS、origin/master 三層一致）損毀的檔案：`utils/claude-allow-click/assets/allow_once_v8.png`、`assets/always_allow_v8.png`（檔頭 efbfbd50）、`dist/claude-allow-click.exe`（135,148,372 位元組）。`allow_once_v6.png` 是好的。
- 好的 exe 只存在 `C:\Users\User\Desktop\claude-tools\claude-allow-click.exe`（74,143,199 位元組）；不要用 repo 內的 exe 覆蓋它。v8 圖可由 `C:\ClaudeCode\tmp\.trash\20261109\` 的截圖重新裁切。
- 這是 wrapper 缺口，不是 git 或 `.gitattributes` 的問題。

```reverify
check: wc -c C:/Users/User/.claude/agent-knowledge/utils/claude-allow-click/dist/claude-allow-click.exe
still-true-if: contains 135148372
manual: 修復後以 od 檢查 PNG 開頭 89 50 4e 47、exe 開頭 4d 5a 90 00
```

## 為什麼 agent 不能直接處理

收尾流程規定：缺少需要的 action 時停下來記成 synology-agent-script-maintain 的待辦，不用原生 ssh 或手動繞過 wrapper（見 MEMORY：NAS 讀寫一律走 synology-git-backend）。目前 wrapper 沒有能二進位安全上傳的路徑，所以無法在收尾中把壞檔修回上游；而且修 wrapper 本身需另外立案、驗收。

## 建議下一步

1. 先做 [[todo-git-sync-upload-ahead-binary-safe-and-build-png-preflight-20261109]]（wrapper 改為位元組原樣傳輸，加 sha256 來回測試）。
2. 修好後，把好的 exe 與重裁的 v8 兩張 PNG 經修好的路徑發布到 agent-knowledge，並用 od 驗證檔頭。
3. 與 f458 合併處理，完成後兩筆一起封存。

## 進度

- 2026-11-09 建議 1、2 完成：
  - wrapper v1.7.1（agent-space-rumi `ef10066`）改成二進位檔原樣傳送，並加入 sha256 round-trip 回歸測試。
  - 完好的 v7 樣板與 exe 由 v1.7.1 發布到 agent-knowledge `d9141c8`，檔頭與 sha256 都已驗證。
  - 損毀的 v8 已移除，等待重新截圖。
- 建議 3：等 f458 剩下的部署與 v8 重新截圖完成後，兩筆一起封存。

## 2026-12-01 範疇檢查：移出

- 原專案：`agent-space-rumi/project/close-check-rumi`
- 判定不在範圍的依據：git-sync-upload-ahead 把二進位檔當文字改寫的問題已由 v1.7.1 修好，好檔也已發布；只等 f458 一起封存
- 移往：`agent-space-rumi/project/synology-agent-script-maintain/items/`（檔名不變）
- 備註：分類時看起來已完成，待負責專案確認後封存
