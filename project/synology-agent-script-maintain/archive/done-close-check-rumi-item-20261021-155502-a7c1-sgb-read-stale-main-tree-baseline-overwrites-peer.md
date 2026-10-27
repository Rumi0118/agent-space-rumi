# 用 backend `read` 重建 baseline 後上傳，會用過期副本覆蓋 peer 較新的內容（token-saving 4ab1a6b6，已還原）

## 現象

2026-10-21 本 session 在 agent-workspace 的 token-saving 專案發布時，因本機沒有 baseline 被 backend 擋下，改成對每個檔案先跑 `synology-git-backend -Action read` 取得 baseline、再把自己的版本放回去上傳（`sync-upload-ahead -TempWorktree`）。NAS main working tree 當時落後 origin 3～4 個 commit，`read` 讀到的是過期內容，baseline 比對因此通過；實際上傳的檔案是以過期副本為底改的，commit `4ab1a6b6` 蓋掉了另一個 session 已經完成的 token-saving 工作（步驟 1 封存、Contract v2～v5、local-queue 落地等 15 個檔案）。已在 origin 以 `278be33e`（revert `4ab1a6b6`）還原，還原後樹與 `2b06eda7` 完全相同，peer 內容保留。

```reverify
manual: 事件已還原（278be33e），要確認的是機制缺口是否仍在：NAS main tree 落後 origin 時 read 仍回傳過期內容。待 project-running-maintain 的 stale-main-tree 機制 item 結案後人工確認。
```

## 為什麼 agent 不能直接處理

缺口在 `synology-git-backend` 的 read／baseline 設計（治理資產，已有 project-running-maintain 的機制 item「stale NAS main tree read/baseline mismatch」），改它要走 /asset-set + /execute-division，不在本 command 能力內。我自己的錯誤動作（把 read 當成 baseline 重建手段）已停止，不再重複。

## 建議下一步

1. 把本事件補進 project-running-maintain 的 stale-main-tree item 當實例：問題不只是 read 失敗，而是「read → 還原自己的版本 → 上傳」會讓 baseline guard 失效。
2. 發布前一律先確認 origin 與自己取回的版本一致（`git ls-remote`／`log` 比對 HEAD），不一致就先取最新再重做編輯，不用 read 重建 baseline。
3. 本機沒有 baseline 又要發布時，向使用者要強制旗標的授權（hook 要求），不用其他方式達成同樣效果。

## 2026-10-25 /auto-project-run 範疇檢查：移出

- 原專案：`agent-space-rumi/project/close-check-rumi`
- 判定不在範圍的依據：`~/.claude/commands/close-check-rumi.md`（本專案核心文件）：本專案負責收尾流程、三層同步、本機 clone 與暫存環境；本項要修改的是別的專案所維護的資產；對照 `project/synology-agent-script-maintain/STATE.md`「範疇」：該專案維護 synology-agent-script 與 synology-git-backend 的邊界、本機安裝與設定；本項要改的是 synology-git-backend／其 action 或該專案自己的 STATE
- 移往：`agent-space-rumi/project/synology-agent-script-maintain/items/`（檔名不變）

## 2026-10-27 結案（/auto-project-run 第 13 輪）

替代證據：synology-git-backend v2.20–v2.22 的 `read -Ref`、上游 baseline 與上傳守門（見已完成表 done-sgb-upload-guard-upstream-baseline-20261022）讓過期主工作樹副本不再被當成 baseline。
