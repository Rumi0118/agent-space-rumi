# 多台機器同時上傳 MEMORY 快照，PLAN.md 的 upload-guard 一再 UPLOAD_BASE_STALE，加上遠端 lock 競爭

## 現象
- 2026-10-29 /close-check-rumi 步驟 2（10202-DT-007）：用 `sync-upload-ahead -TempWorktree -BaseCommit <上游 tip>` 上傳 72 個快照檔，連續 3 次被 `UPLOAD_BASE_STALE` 擋下。原因是別台機器（10206-DT-016 等）在同一段時間也更新 `project/close-check-rumi/memory/PLAN.md` 並發布，每次抓到的上游 tip 在上傳前又變了（`fa37edf` → `51391a3` → `0f0afd5`）。第 4 次才成功（`7eee94b`）。
- 同期還遇到 `LOCK_TIMEOUT`（遠端 `/tmp/.sgb-lock-*` 被別台持有，`-LockTimeoutSec 400` 仍超時）。
- 第一次上傳前台執行超過 120 秒被移到背景，我誤以為卡住，另起一次背景上傳，兩個呼叫互相爭鎖。
- 同輪 wiki-save 發布到 agent-workspace 被 `NOISE_REFUSED`（NAS 上他人的 synocam `ci.pid` 未追蹤檔），要加 `-IgnoreNoise` 才能發布，沿用 [[close-check-rumi-item-20261029-094500-a8c2-aw-nas-7-ci-pid-untracked-no-process-running]] 的同一批檔案。

```reverify
manual: needs human judgment
```

## 為什麼 agent 不能直接處理
- `PLAN.md` 是四台機器共寫的單一檔，每台的 `/close-check-rumi` 步驟 2 都會改它；這是 `/memory-consolidate` 的設計（單一計畫表），改設計屬使用者取捨。
- upload-guard 與遠端 lock 是 synology-git-backend 的契約，不能繞過（不加 `-Force`、不強拆 lock）。

## 建議下一步
1. 評估把「快照涵蓋」表從共寫的 `PLAN.md` 拆出，改成每台機器只寫自己的 `machines/<NAME>/_snapshot.txt`，讓 `PLAN.md` 只在 `/memory-consolidate` 產出計畫時才改，消除多機搶寫同一檔。
2. `/close-check-rumi` 步驟 2 的上傳指令流程：每次重試前先重新 `fetch-upstream-ref` 取最新 tip、重建 PLAN，再立即上傳；長上傳一開始就用背景執行並等通知，不要再另起第二個。
