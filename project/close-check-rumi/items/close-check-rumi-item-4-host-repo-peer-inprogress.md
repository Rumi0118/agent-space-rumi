# host 端 `agent-framework`/`agent-workspace` 的未提交異動，不確定是否為其他 session 進行中的工作

## 現象

2026-09-30 執行 `/close-check-rumi` 步驟 2（4 個 host repo 乾淨度檢查）發現：

- `/home/jenkins/agent-framework`：`skills/framework-lifecycle/script/sync-status.ps1` 本地修改中；
  未追蹤 `commands/contract-check.md` + `skills/contract-check/` 整套新檔案。
- `/home/jenkins/agent-workspace`：`asset-maintain/project-running-maintain/items/` 下兩個
  `done-*.md` 本地修改中；未追蹤 `asset-maintain/project-running-maintain/tests/` 整個目錄
  （含 5 個 `prm-goal-*.ps1`）；另有一則未提交的 `00-SNQ-wiki/inbox/` 草稿。

兩個 repo 皆與 origin 同步（無 ahead/behind），純粹是 working tree 有未提交內容。

## 為什麼 Claude 不能直接處理

這些改動看起來是**其他 session 正在進行中的工作**（新 skill `contract-check` 開發中、
`project-running-maintain` 測試檔撰寫中），不是本 session（Task A / close-check-rumi 本身）造成。
依個人 memory `feedback_ignore_peer_session_changes_outside_my_task`，peer session 的併發改動
不歸我管、不能代為 commit 或還原——尤其這些是「未完成」而非「已完成待整理」的狀態，貿然 commit
可能把半成品當正式版本發布，或搞亂對方進度。

## 建議下一步

僅供追蹤，不建議任何 session 主動處理；若確認是已中斷/廢棄的工作（例如對應的 session 已結束且
確認不會回來完成），再由使用者決定是否代為 commit 或清除。
