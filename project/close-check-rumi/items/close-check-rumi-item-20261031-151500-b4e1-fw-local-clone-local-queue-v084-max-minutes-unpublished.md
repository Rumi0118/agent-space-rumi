# agent-framework 本機 clone 有未提交的 local-queue v0.8.4（--max-minutes）改動，NAS／origin 沒有，framework-verify 長期 DIRTY、framework-install 拒絕執行

## 現象

2026-10-31 /close-check-rumi 步驟 4：`/framework-verify` 的 `sync-status.ps1` 回 `DIRTY`；`/framework-install` 先跑 `clean-runtime.ps1`（`CLEANED: 0`），再跑 `restore-published.ps1`，exit 1，輸出 `UNPUBLISHED` 三檔、`KEPT: unpublished=3`，依 Install flow 拒絕執行、未動 clone 與任何部署目標（部署層檢查因此跳過）。

- 本機 `C:\Users\User\.claude\agent-framework` 的 `HEAD=2f24102`（2026-10-30），與 origin 一致，沒有落後或領先。
- 工作區 3 個已追蹤檔案被修改（忽略行尾差異：+151／−16）：
  - `skills/local-queue/SKILL.md`（mtime 2026-10-30 02:01）：版本 v0.8.3 → v0.8.4，新增 `--max-minutes`、`NEEDS-DECISION:`／越權路徑前置檢查、J 欄改數值。
  - `skills/local-queue/script/queue.py`（mtime 2026-10-30 01:39）：新增 `--max-minutes` 參數。
  - `skills/local-queue/tests/run-all.sh`（mtime 2026-10-30 02:01）：對應測試。
- 這些內容不在 origin 的任何歷史版本（restore-published 逐檔比對為 UNPUBLISHED），NAS 端為 v0.8.3 且乾淨；作者 session 已結束、未 commit。
- 完整 diff 已備份到 `evidence/fw-local-queue-dirty-20261031.patch`。本輪未改動或還原 clone。

```reverify
check: git -C C:/Users/User/.claude/agent-framework status --porcelain
still-true-if: contains skills/local-queue
```

## 為什麼 agent 不能直接處理

- 本機 clone 是唯讀鏡像，無法直接 push；強制還原會丟掉尚未發布的功能改動。
- `local-queue` 是治理資產（SKILL.md），依規則須走 `/asset-set` + `/execute-division`，收尾流程不能直接 commit；改動是否完整、是否通過 `tests/run-all.sh`，本 session 無法判定。

## 建議下一步

1. 先跑 `tests/run-all.sh` 確認 v0.8.4 完整可用。
2. 完整則經 NAS 端（agent-framework 的 sgb write／publish）重做這 3 檔並 push，之後本機 `fetch` + `merge --ff-only`，再重跑 `/framework-install`。
3. 不要則依 patch 備份後還原本機（`git checkout -- skills/local-queue`）。
