# sgb 新增 sync-local-clone 與 record-note 兩個 action

- 建立：2026-11-19（延續 [todo-sgb-git-queue-fail-detail-20261119](todo-sgb-git-queue-fail-detail-20261119.md) 的操作失誤檢討）
- 類型：功能增強（synology-git-backend）
- Priority：中

## 使用者原話

> 為什麼這些都沒記錄?這個表一個大功用就是記錄這些方便日後改善，機制上我們還要改什麼才會記

> 這個要開（A：sync-local-clone）／這個要開（B：record-note）

> A+B 合成一個 item

> 這個 git 排隊表跟 SGB 都是我個人用的
> 不要把個人用跟公用的混雜
> 這一條重新規劃

> 這個擺放的位置有點奇怪
> 我原本預期他要修改在 /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain
> 可是處理方向跟我想要處理的好像不一樣
> 幫我重新統整一下

> 幫我看是不是可以併進
> todo-sgb-sync-local-clone-and-record-note-20261119.md
> /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain
> 然後都在SGB做

## 背景

2026-11-19 發布後對本機 clone 做 `git reset --hard origin/master`，NAS main tree 尚未追上 upstream，clone 一度退回舊 commit（已用 backup branch 還原，無資料遺失）。失誤是本機直接下的 git 指令，不經 sgb，表看不到；手寫表格列也沒有正式入口。

## 設計

- A `sync-local-clone`：一個指令做 `realign-main-tree` → 驗證發布的 sha 已在 origin/master → 自動建 backup branch → 才 reset 本機 clone。任一步失敗就停下，並把原因寫進「git 排隊」表。
- B `record-note`：用 `-Summary`、`-Detail` 寫一列 NOTE 到「git 排隊」表，沿用 I..M 欄與 `SGB_QUEUE_NOTE`，寫入前遮掉密碼類字串。
- 版本 bump、SPEC、SKILL.md、README.md 同步；TDD。
- 失誤記錄全部在 sgb 內完成（併入原 close-check-rumi item，見下方「併入紀錄」）：
  - 經 sgb 的動作失敗：照現有機制自動寫進「git 排隊」表（I..M 欄，見 [todo-sgb-git-queue-fail-detail-20261119](todo-sgb-git-queue-fail-detail-20261119.md)）。
  - 不經 sgb 的本機 git 失誤：改用 A `sync-local-clone` 走正規流程（失敗自動寫表）；已經發生的，用 B `record-note` 補一列。
  - 不在收尾時檢查，不改共用或個人版的收尾 SKILL；claude-fail-count 與 item State Tracker 不在這條範圍內。

## 併入紀錄

- 2026-11-19：原 `agent-space-rumi/project/close-check-rumi/items/todo-close-check-rumi-record-mistakes-three-places-20261119.md`（收尾時檢查三處有沒有記到失誤）併入本 item，原檔以 `merged-` 封存。使用者裁示：放到 synology-agent-script-maintain，併進本 item，都在 sgb 做，只管「git 排隊」表。

## 使用者裁示（2026-11-19）

1. A、B 都要做，合成一個 item。
2. 另提的 D（直接打 reset 的 PreToolUse 護欄）不做：/simply-check 判無出處，且與 2026-09-30 使用者要求移除 reset 硬擋的裁示衝突。

## State Tracker

| 日期 | 狀態 | 說明 |
|---|---|---|
| 2026-11-19 | TODO | 開 item，尚未動手 |
| 2026-11-19 | TODO | 併入 close-check-rumi 的「三處記錄」item：失誤記錄改由 sgb 完成，只管排隊表；尚未動手 |
