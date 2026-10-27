# todo：backend 寫入前先 -Action read 的基準守衛與「改名＋STATE 編輯」單一 commit 的固定動作

來源：2026-10-16 `/close-check-rumi` 步驟 1 Intent 2（不需 LLM 介入的固定動作，只記錄、未動手）。

## 內容
1. 以 synology-git-backend 寫入既有檔案前，必須先對同一檔案做一次 `-Action read` 取得基準（baseline），否則 hook／腳本會擋下。本 session 多次因此被擋後才補讀。固定動作：寫入 wrapper 在偵測到沒有基準時自動先 read，或在擋下訊息直接印出要先跑的 read 指令。
2. 「`git mv` 改名／封存＋同一檔 STATE.md 索引列編輯」需要同一個 commit。`sync-upload-ahead -DeletePaths` 可處理改名，但與 STATE 編輯要分兩步呼叫；固定動作：提供單一動作同時接受 rename 配對與 STATE 內容，產生一個 commit。
3. 與 [[todo-publish-changed-files-wrapper-and-allow-rule-sync-20261016]] 相關，可併案處理。

## 重驗方式
`grep -n "read" ~/.claude/skills/synology-git-backend/synology-git-backend.ps1` 仍沒有「缺基準時自動 read」邏輯即成立；`-Action` 清單仍無 rename+edit 單一動作即第 2 點成立。

## 為什麼 agent 不能直接處理
修改 synology-git-backend 腳本屬 governed asset，須走 asset-set＋execute-division；且本 command 收尾階段不可擅自改共用腳本。

## 建議下一步
新 session 以 /asset-set 開案，先讀 wiki synology-git-backend 條目，再依上述兩點各開 branch。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-backend-read-before-write-guard-and-rename-state-one-commit-20261016.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-backend-read-before-write-guard-and-rena | `delegate/ts-cls-sasm-backend-read-before-write-guard-and-rena/out/classify.tsv` | 待回收 |
