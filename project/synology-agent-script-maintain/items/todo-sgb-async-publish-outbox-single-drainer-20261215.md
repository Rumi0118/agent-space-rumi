# 多個 session 同步等 NAS 鎖，等待本身耗時又耗用量：改成「需求進表、單一處理者消化」的非同步發布

來源：2026-12-15 /git-fix session（機器 User 帳號）。使用者原話：

> 再建一個 item
> 我想解決鎖占用的問題
> /initiative 幫我想解法
> 例如把需求都加到表格之後
> 一律由一個 session 專門處理表格
> 或者其他的處置方法
> 現在多個 session 都等來等去
> 光是等就花費掉很多時間跟來回確認的用量

## 現象

- 2026-12-15 18:3x：agent-space-rumi 的 `git-sync-upload-ahead`（只上傳 3 個 md 檔）拿到 `LOCK_TIMEOUT -- the remote mutex is held by 10206-DT-016:5944:213cbdfc (age 327s)`；改成背景每 60 秒重試，第 1 次重試仍是 lock。同時間 inv-7 的 /project-run session 也在對 agent-workspace 發布。
- 現行機制（synology-git-backend v2.39.0 檔頭 "Remote mutex lock" 與 `git-queue-sheet.ps1`）：每個寫入動作先在 git 排隊表排 FIFO，再拿 NAS 上 `/tmp/.sgb-lock-<repo>` 互斥鎖，然後在 NAS 主工作樹上 scp／add／commit／rebase／push。呼叫端是**同步等待**：`-LockTimeoutSec` 預設 90 秒，逾時回 `LOCK_TIMEOUT`，由呼叫的 session 自己重試。
- 排隊表解決了「誰先」，沒解決「每個 session 都要親自等」：等待時 session 卡住、重試要再呼叫、每次重試與確認都花 token；一個持有者慢（例如長上傳、被殺掉留下的鎖要等 600 秒才算過期），後面所有 session 一起空等。

## 為什麼 agent 不能直接處理

這是 backend 的架構改動（新動作、新的處理者角色、跨機器的發布語意），超出當下 /git-fix 的範圍；而且相關的排隊表缺陷（下列既有 item）還沒修，直接在上面疊新流程會互相干擾。需要在本專案用 /project-run 設計與驗證。

相關既有 item（不重複記錄，實作時一併看）：
- [todo-sgb-queue-sheet-write-hangs-no-timeout-20261215](todo-sgb-queue-sheet-write-hangs-no-timeout-20261215.md)
- [todo-sgb-queue-sheet-orphan-rows-and-lock-timeout-owner-20261215](todo-sgb-queue-sheet-orphan-rows-and-lock-timeout-owner-20261215.md)
- [close-check-rumi-item-20261202-173000-3b7e-backend-stale-lock-pid-reuse-and-batch-basecommit](close-check-rumi-item-20261202-173000-3b7e-backend-stale-lock-pid-reuse-and-batch-basecommit.md)
- [todo-sgb-lock-left-by-killed-call-blocks-publish-10min-20261029](todo-sgb-lock-left-by-killed-call-blocks-publish-10min-20261029.md)

## 建議下一步

推薦方案 A（就是使用者提的「需求進表、一個處理者專門處理」，再把 git 的特性用上）：

1. **送出不等鎖**：session 要發布時，把自己的 commit 推到 NAS repo 的專屬 ref（例如 `refs/heads/outbox/<機器>-<token>`），並在排隊表加一列「待處理」（repo、ref、預期目標分支、session 註記）。推一個沒 checkout 的 ref 是 git 原子更新，不碰 NAS 主工作樹，所以不需要互斥鎖，幾秒就回來；session 拿到 token 就繼續做事，不再等待。
2. **單一處理者消化**：只有一個處理者拿互斥鎖，依排隊表順序把每個 outbox ref 合進目標分支（能 fast-forward 就 ff，否則 rebase；乾淨套用才推上游），寫回結果欄（`done <commit>`／`FAIL:<code> <原因>`），成功後刪掉 outbox ref。處理者優先做成本機排程的腳本（機械工作，不需要 Claude session，省用量），與 local-queue worker 同一類；需要判斷的衝突才記成 item 交給人或 agent。
3. **結果回查不輪詢**：session 需要確認時，用一個唯讀動作（例如 `outbox-status -Token <t>`）查排隊表那一列；收尾流程（/close-check-rumi、/project-run 的發布點）只在結束前查一次，`done` 才算發布完成。
4. **驗收**：兩台以上機器同時送出 N 筆發布，每個呼叫都在 10 秒內回來、沒有 `LOCK_TIMEOUT`；處理者把 N 筆依序合完、上游與 NAS 一致；衝突那筆標 `FAIL` 且其他筆不受影響。

其他可一併評估的方案：
- B. **縮短持鎖時間**：用排隊表的 K 欄（持有時間）與完成時間算出每個動作的持鎖秒數，找出最長的動作（大量 scp、rebase 重試）優先優化；不改架構，效果有限但便宜。
- C. **呼叫端預設背景化**：wrapper 遇 `LOCK_TIMEOUT` 自動轉背景重試並回傳 token，session 不必自己寫重試迴圈（本次就是手動這樣做）；是 A 的過渡做法。
- D. **讀寫分流**：唯讀動作本來就不拿鎖；把 /git-fix 盤點、verify 這類只讀流程確認都走唯讀動作，減少不必要的寫入呼叫。

建議先做 B 的量測（決定 A 的優先度），再實作 A；C 可在 A 完成前先上線止血。
