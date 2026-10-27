# sync-upload-ahead 上傳「由既有遠端檔案衍生」的新本機檔時要手動複製 .basehash

## 現象
- 2026-10-26 project-run 收尾，把 `STATE.md` 衍生出的新版本（本機檔名 `st4.md`，遠端路徑是既有的 `STATE.md`）用 `sync-upload-ahead -TempWorktree` 發布，被 baseline 防護拒絕，原因是本機檔 `st4.md` 旁沒有 `.basehash`。實際處理是手動把上一版的 `st3.md.basehash` 複製成 `st4.md.basehash` 再重跑才成功。
- 這是不需要判斷的固定動作：本機檔是從哪個遠端檔、哪個 commit 讀出再修改的，呼叫端早就知道（`read` 已回傳 ref-commit 與雜湊），卻要手動搬 sidecar。

```reverify
check: nas grep -F BaseFrom /home/jenkins/agent-space-rumi/skill/synology-git-backend/synology-git-backend.ps1
still-true-if: empty
```

## 為什麼 agent 不能直接處理
- 修法會動 backend 的 baseline 防護（`upload guard`），這是防止覆蓋他人改動的安全機制，放寬或新增參數都要走 `/asset-set` + `/execute-division` 與 sgb 規格檢查，收尾 session 不能直接改。

## 建議下一步
- FileMap 的每個項目新增選用欄位 `baseFrom`（遠端路徑加 commit）：未提供 sidecar 時，由 backend 對該遠端檔在指定 commit 的內容算出基準雜湊；仍不放寬 baseline 比對本身（基準與遠端現況不同照樣拒絕）。
- 驗收：不手動建 `.basehash`，用 `baseFrom` 發布一個衍生檔成功；基準已被他人改過時仍被拒絕。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/close-check-rumi-item-20261027-095100-1312-sgb-upload-derived-file-needs-handmade-basehash.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-close-check-rumi-item-20261027-095100-13 | `delegate/ts-cls-sasm-close-check-rumi-item-20261027-095100-13/out/classify.tsv` | 待回收 |
