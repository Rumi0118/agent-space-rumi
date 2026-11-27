# git-fix 完成前的四 repo 機械核對要一個 action 一次輸出

## 現象

/close-check-rumi 步驟 3～5 結束前，git-fix Completion 第 3 點要求對四個 repo 各自引用 `git status --porcelain`、`git rev-parse HEAD`、`nas-rev-sync`、`git-sync-branches`（branch_count／missing_count／mismatch_count）。2026-11-10 這一輪是手動逐 repo 呼叫 3～4 支指令（共約 16 次），輸出再人工比對 HEAD 是否相等。每輪收尾都重複同一組呼叫，不需要 LLM 判斷。

reverify:
manual: 無法機械重驗（需有人確認 synology-agent-script 是否已有彙總四 repo 的 action）

## 為什麼 agent 不能直接處理

新增 action 屬 synology-agent-script 腳本本體的改動（治理資產，走 /asset-set + /execute-division），收尾中不能直接改。

## 建議下一步

在 synology-agent-script 加 `git-fix-final-check` action：輸入四個 repo 名稱，逐 repo 輸出 local porcelain 行數、local／NAS／upstream 的 HEAD、dirty 數、`git-sync-branches` 的三個計數，任一不一致時 exit 1 並列出該 repo。

## 再次出現

- 2026-11-23（/git-fix 分支收斂 session）：最終核對又手動逐 repo 跑 porcelain／rev-parse／nas-rev-sync／git-sync-branches 共約 16 次；其中一次因同一 shell 設了 `MSYS_NO_PATHCONV=1`，`git -C /c/...` 全部失敗、需重跑，action 化可一併避開。

## 本地佇列

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-gitfix-final-check-four-repo-summary-action-20261110.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| todo-gitfix-final-check-four-repo-summary-action-20261110-split | `delegate/todo-gitfix-final-check-four-repo-summary-action-20261110-split/out/` | 待回收 |

## 執行指示

（2026-11-27，/auto-project-run review-5）

# 第 1 段：git-fix 最終檢查有一個 action 輸出四 repo 三層同步摘要

- 目標：git-fix 最終檢查有一個 action 輸出四 repo 三層同步摘要。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 已裁決：（無）

## State Tracker

- 本地佇列：已回收 0、待回收 1、BLOCKED 0、取消 0；下一步：等佇列回收 todo-gitfix-final-check-four-repo-summary-action-20261110-split
- 回收前不要自行製作
