---
source: STATE.md
source_heading: "2026-10-02 新增待辦（`/close-check-rumi` 步驟 1 收尾掃描 Intent 2）：`git-sync-status` 等新動作缺少 4 個目標 repo 的集中設定"
original_date: 2026-10-02
status: todo
recovery_note: 本檔案原始內容於盤點時發現已從 items/ 遺失（STATE.md 待辦索引表仍連結此檔名，但磁碟上不存在），2026-10-06 `/project-run` 盤點依 STATE.md 索引表本列摘要文字逐字重建，原始更完整的內文（若曾存在）已不可考。
---

## 2026-10-02 新增待辦（`/close-check-rumi` 步驟 1 收尾掃描 Intent 2）：`git-sync-status` 等新動作缺少 4 個目標 repo 的集中設定，每次呼叫都要手動帶 RepoName/ClonePath/RemoteRoot/Branch，建議 consolidate 成設定檔查表模式

（本段為 STATE.md 索引表原文逐字重建，2026-10-06 發現本檔案遺失時僅能以此為準，詳見上方 `recovery_note`。）

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-repo-registry-config-for-sync-actions-20261002.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-repo-registry-config-for-sync-actions | `delegate/ts-cls-sasm-repo-registry-config-for-sync-actions/out/classify.tsv` | 已回收 |
| todo-repo-registry-config-for-sync-actions-20261002-split | `delegate/todo-repo-registry-config-for-sync-actions-20261002-split/out/` | 待回收 |

## 執行指示

（2026-11-27，/auto-project-run review-5）

# 第 1 段：sync 類 action 從 repo registry 設定取 repo 資訊（含 branch 預設值）

- 目標：sync 類 action 從 repo registry 設定取 repo 資訊（含 branch 預設值）。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 已裁決：（無）

## State Tracker

- 本地佇列：已回收 1、待回收 1、BLOCKED 0、取消 0；下一步：等佇列回收 todo-repo-registry-config-for-sync-actions-20261002-split
- 回收前不要自行製作

## Session Log

- 2026-10-27 collect ts-cls-sasm-repo-registry-config-for-sync-actions 已回收 secs=209 model=ollama/qwen3.5-9b-16k J=1272
- 2026-10-27 /auto-project-run 第 14 輪：ts-cls-sasm-repo-registry-config-for-sync-actions 回收（PASS，操作端重跑 check.sh 通過）；review.tsv 15 列全部退回：14 列是複製標題／歷史文字而非工作，第 2 列「consolidate 成設定檔查表模式」需設計設定檔格式並改 backend 動作，屬 Claude；沒有本地列，不切新 task。

## 2026-10-28 /auto-project-run 合併

下列 item 與本項可一起處理，已併入本項（原 item 封存為 `merged-`）：
- [todo-four-repo-three-layer-sync-script-20261016](../archive/merged-four-repo-three-layer-sync-script-20261016.md)：四個 repo 三層同步檢查＋本機 ff 收斂（需要 repo 清單，即本項的 registry）

## 再次出現

- 2026-11-23（/git-fix session）：又手寫 `C:	mp\gitfix\wr.ps1`／`be.ps1`，在腳本裡寫死 repo→ClonePath（agent-workspace 在 `C:/ClaudeCode/agent-workspace`，其他在 `~/.claude/<repo>`）與 RemoteRoot 對照，才能反覆呼叫 git-sync-*／git-delete-branches／nas-rev-sync。

## 合併（2026-11-27，/auto-project-run review-3）

理由：branch 預設值屬 repo registry 設定的一部分。以下 item 併入本項，各自要處理的內容：

- [todo-git-sync-actions-branch-default-to-repo-main-20261119](../archive/merged-git-sync-actions-branch-default-to-repo-main-20261119.md)：git-sync-* action 不帶 -Branch 就 throw，應預設為 repo 主分支
