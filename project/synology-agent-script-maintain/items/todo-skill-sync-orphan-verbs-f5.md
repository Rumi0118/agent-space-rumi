# todo: skill-sync 孤兒動詞（第六案 F5）

**來源**：`asset-set/STATE.md` 原「待辦」段落
**狀態**：待辦

## 內容

- 待處理（副線，第六案 F5 記錄）：`skills-add` / `skills-sync-folder` / `skills-init` / `skills-show-config` 四個 `synology-git-tools` 動詞仍委派已消失的 `skillsManagerPath`，需另開分支處理

## 2026-10-28 移出（/auto-project-run 負責範圍檢查）

- 原專案：`/home/jenkins/agent-workspace/asset-maintain/asset-maintenance`。
- 判定依據：本專案 `TARGET.md` §1 只負責線 A（資產本體）與線 B（wiki save／ingest／lint），不含 synology-agent-script 的動詞。這四個動詞委派 `skillsManagerPath` 的程式碼在 agent-space-rumi `skill/synology-agent-script/script/synology-agent-script.ps1`（第 11、164、247 行），屬於 synology-agent-script-maintain 維護的 asset。
- 移往：`/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain`。

## 本地佇列

2026-10-28 `/auto-project-run` 步驟 4 上佇列（Split）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-skill-sync-orphan-verbs-f5.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| sp3-sasm-skill-sync-orphan-verbs-f5 | `delegate/sp3-sasm-skill-sync-orphan-verbs-f5/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp3-sasm-skill-sync-orphan-verbs-f5 executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| todo-skill-sync-orphan-verbs-f5-split | `delegate/todo-skill-sync-orphan-verbs-f5-split/out/` | 待回收 |

## 執行指示

（2026-11-27，/auto-project-run review-7）

# 第 1 段：移除 synology-agent-script 的 skill-sync 孤兒動詞

- 目標：移除 synology-agent-script 的 skill-sync 孤兒動詞。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 做法：移除 `skills-add`、`skills-sync-folder`、`skills-init`、`skills-show-config` 4 個動詞與 `skillsManagerPath` 設定；同步 SKILL／README 與測試；搜尋呼叫端確認沒有人還在用。
- 本輪授權：使用者 2026-11-27 AskUserQuestion 回答「全部授權本輪改並發布（建議）」。
- 已裁決：
  - 使用者 2026-11-27 AskUserQuestion 回答「移除這 4 個動詞（建議）」。

## State Tracker

- 本地佇列：已回收 0、待回收 1、BLOCKED 1、取消 0；下一步：等佇列回收 todo-skill-sync-orphan-verbs-f5-split
- 回收前不要自行製作

## Session Log
- 2026-10-28 /auto-project-run 步驟 4：上佇列 sp3-sasm-skill-sync-orphan-verbs-f5
- 2026-11-27 collect sp3-sasm-skill-sync-orphan-verbs-f5 BLOCKED secs=164 model=ollama/qwen3.5-9b-16k J=
