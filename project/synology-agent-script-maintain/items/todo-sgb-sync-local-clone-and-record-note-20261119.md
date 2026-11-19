# sgb 新增 sync-local-clone 與 record-note 兩個 action

- 建立：2026-11-19（延續 [todo-sgb-git-queue-fail-detail-20261119](todo-sgb-git-queue-fail-detail-20261119.md) 的操作失誤檢討）
- 類型：功能增強（synology-git-backend）
- Priority：中

## 使用者原話

> 為什麼這些都沒記錄?這個表一個大功用就是記錄這些方便日後改善，機制上我們還要改什麼才會記

> 這個要開（A：sync-local-clone）／這個要開（B：record-note）

> A+B 合成一個 item

## 背景

2026-11-19 發布後對本機 clone 做 `git reset --hard origin/master`，NAS main tree 尚未追上 upstream，clone 一度退回舊 commit（已用 backup branch 還原，無資料遺失）。失誤是本機直接下的 git 指令，不經 sgb，表看不到；手寫表格列也沒有正式入口。

## 設計

- A `sync-local-clone`：一個指令做 `realign-main-tree` → 驗證發布的 sha 已在 origin/master → 自動建 backup branch → 才 reset 本機 clone。任一步失敗就停下，並把原因寫進「git 排隊」表。
- B `record-note`：用 `-Summary`、`-Detail` 寫一列 NOTE 到「git 排隊」表，沿用 I..M 欄與 `SGB_QUEUE_NOTE`，寫入前遮掉密碼類字串。
- 版本 bump、SPEC、SKILL.md、README.md 同步；TDD。

## 使用者裁示（2026-11-19）

1. A、B 都要做，合成一個 item。
2. 另提的 D（直接打 reset 的 PreToolUse 護欄）不做：/simply-check 判無出處，且與 2026-09-30 使用者要求移除 reset 硬擋的裁示衝突。

## State Tracker

| 日期 | 狀態 | 說明 |
|---|---|---|
| 2026-11-19 | TODO | 開 item，尚未動手 |
