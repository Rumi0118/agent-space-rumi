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

## State Tracker

- 本地佇列：已回收 0、待回收 1、BLOCKED 1、取消 0；下一步：等佇列回收 todo-skill-sync-orphan-verbs-f5-split
- 回收前不要自行製作

## Session Log
- 2026-10-28 /auto-project-run 步驟 4：上佇列 sp3-sasm-skill-sync-orphan-verbs-f5
- 2026-11-27 collect sp3-sasm-skill-sync-orphan-verbs-f5 BLOCKED secs=164 model=ollama/qwen3.5-9b-16k J=
