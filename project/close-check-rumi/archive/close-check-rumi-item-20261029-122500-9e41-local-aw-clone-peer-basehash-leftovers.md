# 本機 agent-workspace clone 留有他 session 的兩個 `*.basehash` 未追蹤檔

## 現象

2026-10-29 /close-check-rumi 步驟 3：本機 clone `C:/ClaudeCode/agent-workspace` 快轉到 NAS 現況（`a1cebb7a`）後，HEAD 三層一致，但工作區仍有兩個未追蹤檔：

- `asset-maintain/agent-workspace-maintain/STATE.md.basehash`（12:12）
- `asset-maintain/agent-workspace-maintain/items/todo-framework-lifecycle-selftest-baseline-reds-20261029/item.md.basehash`（12:12）

判斷依據：兩檔 mtime 與該 project-run session 發布 item.md 的 commit `15aaff00`（12:12:24）同一分鐘，是 `guarded-replace` 寫入時留下的基準雜湊；本 session 沒有寫這兩個檔。

```reverify
check: git -C C:/ClaudeCode/agent-workspace status --porcelain
still-true-if: contains .basehash
```

## 為什麼 agent 不能直接處理

`*.basehash` 是他 session 用來偵測併發改寫的基準檔，無法確認該 session 已結束、不會再用它做下一次 `guarded-replace`；依「他人併發未提交內容一律不碰」，判不準視為仍在使用，不刪除。

## 建議下一步

1. 確認 framework-lifecycle selftest baseline reds 的 project-run session 已結束（item 已發布、無程序在跑）。
2. 確認後刪除這兩個 `*.basehash`（或移到 `C:\ClaudeCode\tmp\.trash\<YYYYMMDD>\`），再跑 `git -C C:/ClaudeCode/agent-workspace status -sb` 確認乾淨。
3. 長期：`guarded-replace` 成功寫入後是否該自行清掉 `.basehash`，可併入 [[close-check-rumi-item-20261028-160900-b3c7-local-aw-clone-pre-sync-backup-branches-from-state-link-rewrite-run]] 一起看；前身 [[close-check-rumi-item-20261029-115100-3004-local-aw-clone-peer-project-run-wip-not-synced]]（已封存）。
