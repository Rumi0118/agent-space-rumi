# synology-git-backend 收到反斜線路徑參數時只印 PowerShell banner、不報錯

- 建立：2026-11-02（/close-check-rumi Intent 2：不需要 LLM 介入的固定動作）
- 類型：固定動作待腳本化
- Priority：中

## 現象

2026-11-02 asset-maintenance 的 /auto-project-run 與 /close-check-rumi 中，從 git-bash 呼叫 `synology-git-backend.ps1` 時，只要 `-LocalFile`／`-SshKey`／`-File` 這類參數用 Windows 反斜線（例如 `C:\tmp\apr-am\...`），輸出就只有 PowerShell 的 banner，沒有任何 `OK`／錯誤訊息，exit code 也看不出失敗（`verify-published` 一次、`write` 產生的 `C:/tmp/apr-am/restore$n` 雜檔一次）。改用正斜線（`C:/tmp/...`）同一個指令就成功。每次都要先懷疑是 backend 掛掉、再重試，浪費來回。

## 建議下一步

做成固定處理：backend 入口（或呼叫它的 wrapper）把路徑參數的 `\` 一律正規化成 `/`；無法正規化時以明確錯誤碼與訊息結束，不要靜默。是否動手、改在 backend 或 wrapper，由使用者另行裁示（本項只記錄這個固定動作存在）。

## 本地佇列

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-backslash-path-args-silent-banner-only-20261102.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| todo-sgb-backslash-path-args-silent-banner-only-20261102-split | `delegate/todo-sgb-backslash-path-args-silent-banner-only-20261102-split/out/` | 待回收 |

## 執行指示

（2026-11-27，/auto-project-run review-7）

# 第 1 段：synology-git-backend 收到反斜線路徑參數時，能正規化就正規化，不能就明確報錯

- 目標：synology-git-backend 收到反斜線路徑參數時，能正規化就正規化，不能就明確報錯。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 做法：在 backend 入口（參數解析處）處理：可安全轉成正斜線的路徑直接正規化，無法判斷的明確報錯並說明正確寫法；不能再只印 PowerShell banner 就結束；補對應測試並同步 SPEC。
- 本輪授權：使用者 2026-11-27 AskUserQuestion 回答「全部授權本輪改並發布（建議）」。
- 已裁決：
  - 使用者 2026-11-27 AskUserQuestion 回答「全部做，放進 synology-agent-script（建議）」；反斜線這項改在 backend 入口，無法正規化就明確報錯。

## State Tracker

- 本地佇列：已回收 0、待回收 1、BLOCKED 0、取消 0；下一步：等佇列回收 todo-sgb-backslash-path-args-silent-banner-only-20261102-split
- 回收前不要自行製作
