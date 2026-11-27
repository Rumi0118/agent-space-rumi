# 試算表寫入前後匯出比對每次手寫一支 openpyxl 比對腳本

- 建立：2026-11-03（/close-check-rumi Intent 2：不需要 LLM 介入的固定動作）
- 類型：固定動作待腳本化
- Priority：中

## 現象

synocam-web-ui-autotest 寫試算表工作副本時，規則要求寫入前後各匯出一次 xlsx 比對，確認只有預期儲存格變動。2026-10-30～11-02 同一組工作中，這個動作做了 19 輪（本機暫存 `before*.xlsx`／`after*.xlsx` 各 19 份），每一輪都手寫一支幾乎相同的 `cmpNN.py`（openpyxl 逐工作表逐格比對、把差異座標寫進 `cmpNN.txt`），再另外 cat 結果檔；只有檔名不同。比對結果是否等於預期格集合，也是人工看。

## 建議下一步

做成固定工具：輸入 before／after 兩個 xlsx 與預期變動格清單（例如 `Q43:T44`），輸出實際變動格，並在「實際 ≠ 預期」時以非 0 結束。匯出步驟（synoagentcli 匯出）可一併包進去。是否動手、放在哪個 skill 的 script，由使用者另行裁示（本項只記錄這個固定動作存在）。

## 本地佇列

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sheet-write-before-after-export-diff-20261103.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| todo-sheet-write-before-after-export-diff-20261103-split | `delegate/todo-sheet-write-before-after-export-diff-20261103-split/out/` | 待回收 |

## 執行指示

（2026-11-27，/auto-project-run review-7）

# 第 1 段：試算表寫入前後匯出比對有固定 action

- 目標：試算表寫入前後匯出比對有固定 action。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 做法：在 synology-agent-script 新增 action：寫入前後各匯出一次，輸出儲存格差異；取代每次手寫 openpyxl 比對腳本；補測試並更新 SKILL。
- 本輪授權：使用者 2026-11-27 AskUserQuestion 回答「全部授權本輪改並發布（建議）」。
- 已裁決：
  - 使用者 2026-11-27 AskUserQuestion 回答「全部做，放進 synology-agent-script（建議）」。

## State Tracker

- 本地佇列：已回收 0、待回收 1、BLOCKED 0、取消 0；下一步：等佇列回收 todo-sheet-write-before-after-export-diff-20261103-split
- 回收前不要自行製作
