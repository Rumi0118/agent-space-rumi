# token-saving digest item 收尾：委派仍不可用、ts-1 歸屬待裁示、trash 20261026 待清（2026-10-26）

## 現象

- **委派不可用**：
  - 2026-10-26 `/framework-verify` 仍回報 `local-ai-delegate-setup:SETUP_STALE`。
  - `/framework-install` 的 setup 腳本連線 `snq@10.17.54.20` OK，但 smoke 失敗，結果是 `REFUSED: UNREACHABLE`：
    `RESULT FAIL task=setup-smoke model=opencode/cat-jam-free secs=4 reason=executor exit code 1`
  - 與 [[close-check-rumi-item-20261025-190500-c3e9-local-ai-delegate-setup-stale-smoke-fails]] 同一問題，連續第二天。
  - 影響：token-saving digest item 的本地佇列暫停。ts-dig-3c、ts-dig-4c 已備好並存進 agent-workspace `asset-maintain/token-saving/delegate/`（commit `66182700`），但尚未上佇列。
- **ts-1 歸屬待使用者裁示**：
  - token-saving 的 fresh ts-1（`10d1350d`）有 20 項問題，其中 16 項是連到已封存 `todo-local-acceptance-mechanism.md`（`ab827b39`）的連結。
  - 這些修正該由 `todo-ts1-mismatch-fix` 還是 digest item 處理，尚未裁示。
  - ts-cut-fix-1 因此維持 BLOCKED。
  - 完整紀錄在 agent-workspace `asset-maintain/token-saving/items/todo-auto-project-run-local-ai-item-digest.md` 的 State Tracker「2026-10-26 卡住的問題」段（`fbe74dc`）。
- **本機垃圾桶**：本輪把已發布的暫存目錄移到 `C:\ClaudeCode\tmp\.trash\20261026\`，共 19 項，含一個 agent-space-rumi 的 `__pycache__`，尚未清空。

```reverify
check: ls /c/ClaudeCode/tmp/.trash/20261026
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

- **委派**：免費模型失效是外部執行端的問題。換模型或改 executor 設定屬部署取捨，見 c3e9。
- **ts-1 歸屬**：兩個 item 的範疇分界需要使用者決定。digest item 的目標不含修 ts-1。
- **垃圾桶**：hook 擋 `rm -rf`，清空需使用者手動或一次性授權。

## 建議下一步

1. 免費模型恢復，或改設定模型後：
   1. 跑 `/framework-install`，確認 setup 轉 OK。
   2. 用 `queue.py add` 上佇列 `delegate/ts-dig-3c`、`delegate/ts-dig-4c`，`--item` 指向 digest item 的 NAS 路徑。
2. 裁示 ts-1 那 16 項封存連結由哪個 item 修，之後 ts-cut-fix-1 依 local-queue Stuck 節換新 id 重上佇列。
3. 手動清空 `C:\ClaudeCode\tmp\.trash\20261026\`。內容都已發布在 agent-workspace，或可以重建。
