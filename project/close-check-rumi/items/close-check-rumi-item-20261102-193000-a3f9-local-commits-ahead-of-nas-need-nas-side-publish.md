# agent-framework 與 agent-workspace 本地 clone 有未發布的本地 commit（NAS 缺口），收尾未對齊

## 現象

2026-11-02 收尾時，本地 clone 領先 NAS 上游：agent-framework 領先 2 個 commit（含 `ee72b1f` project-run v3.14.0），agent-workspace 領先 43 個 commit（含 `a19b2db9`，unsourced-mechanisms item 的狀態紀錄）。這些是 `/auto-project-run --run` 在本機做的 commit，NAS 端沒有（verify-published 回報 NOT PUSHED TO UPSTREAM，既有 NAS 缺口）。agent-framework 另有他人 session 未提交的 `skills/local-queue/*` 三檔變更。

```reverify
manual: 本機 git rev-list --left-right --count HEAD...@{u} 在 agent-framework 與 agent-workspace 是否仍為非 0；本機有 clone 才能重驗
```

## 為什麼 agent 不能直接處理

收尾步驟 3 的對齊做法（備份分支後 `checkout -B` 到上游）會把這批 commit 從分支上拿掉，而該 run 正在進行中（unsourced-mechanisms item 剩 1 條自測 RED），對齊等於中斷它；agent-framework 工作區另有他人未提交變更，依規則也不能動。本地 clone 不能直接 push，發布只能走 synology-git-backend，目前該路徑對這批 commit 停在既有 NAS 缺口。

## 建議下一步

1. 先讓 unsourced-mechanisms item 跑完（`items/todo-project-run-unsourced-mechanisms-maintain-6-round2/item.md` 的 Session Log 末段有待做清單）。
2. 補好 NAS 發布缺口後，把這批 commit 經 synology-git-backend 發布，再重跑 verify-published。
3. 發布成功前不要對齊本地 clone，以免丟失這批 commit。
