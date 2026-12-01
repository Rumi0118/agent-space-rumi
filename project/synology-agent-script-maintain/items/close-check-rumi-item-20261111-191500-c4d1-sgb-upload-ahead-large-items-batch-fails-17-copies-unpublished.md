# git-sync-upload-ahead 一次上傳大批含 /items/ 路徑的檔案失敗，17 份 item 副本未發布且原因未查明

## 現象

2026-11-11 在 agent-workspace 發布 token-saving 專案相關檔案時，一次 `git-sync-upload-ahead` 帶 113 個檔案、路徑段含 `/items/`，上傳失敗（清單截斷後同樣失敗）；後來只留必要檔案才發布成功（commit 6f06ef0c）。其中 17 份是 item 的冗餘副本（`delegate/<task>/…` 底下複製的 item 本文），沒有發布，已移到 `C:\ClaudeCode\tmp\.trash\20261111\item-copies\`（本機暫存、不在任何 repo）。失敗原因沒有查明；手上假設是路徑含 `/items/` 的檔案在批次上傳時被擋或截斷，尚未驗證。已存的 wiki 筆記：`00-SNQ-wiki/inbox/session-20261111-163000-sgb-upload-ahead-item-copies-fail.md`。

```reverify
manual: 這 17 份副本只在 C:\ClaudeCode\tmp\.trash\20261111\item-copies\；失敗原因要在 synology-agent-script 的 git-sync-upload-ahead 用小批次／單檔重現才查得出，無法機械判斷
```

## 為什麼 agent 不能直接處理

查原因要改或加診斷在共用 wrapper `synology-agent-script`（屬 synology-agent-script-maintain 專案的機制修改，需走該專案 item 與測試）；17 份副本是否有保存價值（多半只是 item 本文重複）也要看 token-saving 專案決定，收尾流程不能就地改 wrapper。

## 建議下一步

1. 在 `/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain` 開 item：用二分法（10 檔、單檔）重現 `/items/` 路徑的批次上傳失敗，找出是 wrapper 的路徑處理還是 backend 的限制。
2. 到 trash 目錄比對 17 份副本與 repo 內 item 本文；內容完全重複就刪，有差異才補進 token-saving 的 `delegate/` 並發布。

## 2026-12-01 範疇檢查：移出

- 原專案：`agent-space-rumi/project/close-check-rumi`
- 判定不在範圍的依據：git-sync-upload-ahead 大批含 /items/ 路徑的檔案上傳失敗，待重現查因；次要歸屬 token-saving（17 份副本去留）
- 移往：`agent-space-rumi/project/synology-agent-script-maintain/items/`（檔名不變）
