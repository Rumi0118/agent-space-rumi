---
status: todo
original_date: 2026-10-29
source: /close-check-rumi 2026-10-29 Intent 2（/auto-project-run 改版的發布過程）
---

# git-sync-upload-ahead：Git Bash 改寫的 RemoteRoot 只拒絕不還原；發布 commit 丟掉原 commit 的內文與 trailer

## 現象

1. 從 Git Bash 呼叫 `synology-agent-script.ps1 -Action git-sync-upload-ahead -RemoteRoot /home/jenkins/agent-space-rumi` 時，MSYS 把參數改寫成 `C:/Program Files/Git/home/jenkins/agent-space-rumi`。wrapper（`script/synology-agent-script.ps1` 約第 604 行）已能認出這種改寫，但只印「is not a POSIX path … Set MSYS_NO_PATHCONV=1」並以「上游無法驗證」中止，呼叫端每次都得設 `MSYS_NO_PATHCONV=1` 重跑一次（2026-10-29 實際發生，第二次才發布 `0dbe319`）。
2. 發布 commit 的訊息由 wrapper 組成（約第 1176 行）：`sync: upload N file(s) …` 加上各本機 commit 的 subject（`git log --format=%s`）。本機 commit 的內文段落與 `Co-Authored-By` trailer 都沒帶上去。例：`0dbe319` 的訊息只剩 subject，原 commit 的 4 條說明與 trailer 遺失。

```reverify
manual: 讀 skill/synology-agent-script/script/synology-agent-script.ps1：(1) 遇到以 Git for Windows 安裝路徑開頭的 RemoteRoot 時，是否仍直接中止而不還原成 /home/...；(2) 組 commitMessage 時是否仍只取 %s（subject），不含 %b（內文與 trailer）。兩者都仍是 → 現象成立。
```

## 為什麼 agent 不在收尾直接處理

修改 wrapper 程式碼要走 `/project-run`（Contract／測試／gate），不在 session 收尾時做；收尾只負責把這兩個固定動作記下來。

## 建議下一步

1. wrapper 偵測到 RemoteRoot 以 Git for Windows 安裝根（例如 `C:/Program Files/Git`）開頭、後接 `/home/` 時，直接去掉前綴還原成 POSIX 路徑並印一行 NOTE，不中止；無法確定還原結果時才維持現行拒絕。
2. 組發布訊息時，每個本機 commit 帶完整訊息（`%B`），或至少保留內文與 trailer；多個 commit 時依序列出。
3. 兩項都補 tests/self 測試；走 `/project-run`。

## 再發生紀錄

- 2026-11-09：發布 agent-space-rumi 時現象 1 又發生一次，被改寫的 RemoteRoot 讓 NAS 那段被跳過；設 `MSYS_NO_PATHCONV=1` 後重跑才發布成功（`70b9880`）。此後的 `4b9d11b` 一開始就設了這個變數。

## 本地佇列

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-git-sync-upload-ahead-msys-path-and-commit-body-20261029.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| todo-git-sync-upload-ahead-msys-path-and-commit-body-20261029-split | `delegate/todo-git-sync-upload-ahead-msys-path-and-commit-body-20261029-split/out/` | 待回收 |

## 執行指示

（2026-11-27，/auto-project-run review-5）

# 第 1 段：upload-ahead 在 Git Bash 下的路徑轉換與 commit body 不再出錯

- 目標：upload-ahead 在 Git Bash 下的路徑轉換與 commit body 不再出錯。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 已裁決：（無）

## State Tracker

- 本地佇列：已回收 0、待回收 1、BLOCKED 0、取消 0；下一步：等佇列回收 todo-git-sync-upload-ahead-msys-path-and-commit-body-20261029-split
- 回收前不要自行製作
