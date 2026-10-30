# agent-framework 本機 clone DIRTY：local-queue 3 個檔案未發布，/framework-install 拒絕

## 現象

2026-10-30 /close-check-rumi 步驟 4：`/framework-verify` 回報 `sync=DIRTY`；`restore-published.ps1` 輸出 `UNPUBLISHED skills/local-queue/SKILL.md`、`skills/local-queue/script/queue.py`、`skills/local-queue/tests/run-all.sh`（`KEPT: unpublished=3`，rc=1），`/framework-install` 因此拒絕、未動任何部署目標、未加強制參數。這 3 個檔案是本 session 修改（local-queue SKILL v0.8.4、queue.py、run-all.sh，完整測試套件結尾 PASS），尚未 commit／發布到 agent-framework。步驟 3 的 agent-framework 三層同步也因此未達成（本地 HEAD fe62a92 帶 3 個修改檔）。

```reverify
check: git -C C:/Users/User/.claude/agent-framework status --short skills/local-queue
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

agent-framework 不是 agent-workspace／agent-space-rumi，commit／push 需要使用者授權（記憶規則：其他 repo 仍需授權）；收尾流程沒有人可授權。本地 clone 是唯讀鏡像，也不可直接 push，只能經 NAS 端 commit。

## 建議下一步

使用者授權後：確認這 3 檔的 diff 屬於預期，經 NAS 端對 agent-framework 以 `--only` 只 commit 這三個路徑並 push，再本地 `fetch` + `merge --ff-only`，重跑 `/framework-install` 讓 sync-status 回到 OK。
