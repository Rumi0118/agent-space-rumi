# token-saving 步驟 2：另一 session 已建 local-queue skill，與本 session 規劃的 local-queue-worker 重疊，建置暫停待裁示

## 現象
本 session 依 `agent-workspace` 的 `asset-maintain/token-saving/items/todo-local-autonomous-run.md`（Contract v5，commit 6ad352f3）準備新建 agent-framework skill `local-queue-worker`（佇列表格 Worker、同步腳本、command `local-queue-sync`、manifest 兩項）。收尾時 `/framework-install` 發現 agent-framework 已有他人（rumilu 的另一 session）於 2026-10-21 發布的 `skills/local-queue/`（v0.1.0 commit fff0652、v0.2.0 commit 8f50628）與 `/local-queue-add`：同一張佇列表格（`queue.py init/add/pull/work`）、Worker 領取依賴與回填 E～K、Mac mini 部署用 `worker-ctl.sh`、離線 `tests/run-all.sh`。覆蓋範圍幾乎等同本 Contract 的 Worker 部分；尚未涵蓋的是：同步腳本（表格結果寫回 item 並以路徑明列 commit）、中斷重試一次、NEEDS-DECISION 標記、`--max-minutes` 與 stop reason 行。
本 session 尚未在 agent-framework 建立任何檔案（只在本機暫存 `C:\ClaudeCode\tmp\tlar\prl\pick-next` 寫了一個未跑過的 project-run-local task 草稿），因此沒有重複產物需要清理。已發布的只有 item 改寫與 Contract v5（6ad352f3）。

## 為什麼 agent 不能直接處理
繼續照 Contract v5 建 `local-queue-worker` 會與已發布的 `local-queue` 重複（兩個 skill 管同一張表）；改成擴充 `local-queue` 則 Contract 的「新 skill」「manifest 兩項」「標準 14（既有 skill 不動）」都要改，屬於改 Contract 與治理資產歸屬的決定，需使用者裁示（也要確認 `local-queue` 的作者 session 是否還在動它）。

## 建議下一步
使用者擇一：(a) 以 `local-queue` 為基底，將 todo-local-autonomous-run 的 Contract 改為「補齊缺口（同步腳本、中斷重試、NEEDS-DECISION、stop reason）」並重跑 Contract review；(b) 維持新 skill 並說明與 `local-queue` 的分工。裁示後在新 session 讀本 item 與 `todo-local-autonomous-run.md`「Contract review 紀錄」接手；Contract round 5 review 尚未跑。關聯：[[todo-local-autonomous-run]]、[[todo-worker-loop-runner-without-claude]]、[[todo-worker-git-persistence-without-operator]]。

```reverify
manual: 需使用者裁示 local-queue 與 local-queue-worker 的取捨，無單一可機械重驗的指令
```
