# 本機 agent-workspace clone（C:/ClaudeCode/agent-workspace）有他 session 正在寫的 WIP，本輪未對齊 NAS

## 現象

2026-10-29 /close-check-rumi 步驟 2：本機 clone `C:/ClaudeCode/agent-workspace` 的 `git status -sb` 為 ahead 3、behind 13（NAS＝上游＝`435efe53`）。

- ahead 3（`96c91cdd`、`72217d3a`、`2bc22f2d`）與上游的 `4a409448`、`15a9de5d`、`f0c1e8fb` 訊息相同，看起來是同一批 Contract 內容經上傳流程後在上游重寫，屬「等價本地 commit」。
- 未提交異動：`asset-maintain/agent-workspace-maintain/STATE.md`（M，11:01）、`asset-maintain/agent-workspace-maintain/items/todo-framework-lifecycle-selftest-baseline-reds-20261029/item.md`（M，11:38 → 11:47 仍在增長，+174 行）、兩個 `*.basehash`（11:01，未追蹤）。
- 判斷依據：item.md 在本輪執行期間（11:38→11:47）持續被改寫，是另一個 `/project-run`（framework-lifecycle selftest baseline reds）session 正在寫；本 session 只在 item 的檔案形態時期寫過一段「做法確認」（已在上游 ef406b00），未碰資料夾形態的 item.md。

```reverify
check: git -C C:/ClaudeCode/agent-workspace status -sb
still-true-if: contains behind
```

## 為什麼 agent 不能直接處理

工作區有他 session 未提交、仍在增長的內容；依「他人併發未提交內容一律不碰」，不可 stash／checkout／reset，也不可 `checkout -B` 對齊（會覆蓋該 session 的工作基準）。本地 clone 是唯讀鏡像，對齊只能在工作區乾淨後做。

## 建議下一步

1. 等該 project-run session 結束、它自己把 item.md／STATE.md 發布後，確認工作區乾淨。
2. 建備份分支 `backup/pre-sync-<時間>` 保留 ahead 3 的等價 commit，再 `git checkout -B master origin/master` 對齊 NAS。
3. 重跑 `/close-check-rumi` 步驟 2 確認三層 HEAD 一致；相關既有待辦 [[close-check-rumi-item-20261028-160900-b3c7-local-aw-clone-pre-sync-backup-branches-from-state-link-rewrite-run]]。
