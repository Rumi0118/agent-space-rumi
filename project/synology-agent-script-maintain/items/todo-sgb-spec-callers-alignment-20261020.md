---
status: todo
original_date: 2026-10-20
source: todo-sgb-publish-contract-spec-20261020 使用者裁示 (a)（2026-10-20）
---

# synology-git-backend 呼叫端對齊 Synology Git Publish Contract

從 [[todo-sgb-publish-contract-spec-20261020]] 拆出（該 item 本輪只做 backend 本體＋測試＋gate）。內容即該 item D 節 Plan (14)，證據見 A2 #24～#30：

- `agent-framework/commands/wiki-save.md`、`wiki-ingest.md`、`wiki-lint.md` 的 publish 補 `-Paths`。
- `agent-folder-index-systematize/script/land-changes.ps1`：`-IgnoreNoise` 改用 `write-commit -IgnoreNoise`；local-clone 模式推到 NAS 非 bare repo 會被拒（2026-10-20 實例，見該 item 追記），改走 backend。
- `synology-agent-script.ps1` wrapper 停止寫死 `-Force`、移除自行重做的祖先檢查。
- `close-check-rumi.md:38` 繞過 backend 在 NAS 原生 commit/push。
- `commands/smb-update.md` 改指 junction 路徑。
- `todo-command-template-read-edit-write-publish-flow` 不再以 `write -Force` 為範本步驟。

前置：backend 依 SPEC 改完、新的呼叫契約（`-Paths` 必填、結果 JSON）定案後再做；跨 repo 部分依各 repo 規則發布。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-spec-callers-alignment-20261020.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-sgb-spec-callers-alignment | `delegate/ts-cls-sasm-sgb-spec-callers-alignment/out/classify.tsv` | 已回收 |
| todo-sgb-spec-callers-alignment-20261020-split | `delegate/todo-sgb-spec-callers-alignment-20261020-split/out/` | 待回收 |

## 執行指示

（2026-11-27，/auto-project-run review-5／review-7）

# 第 1 段：讓 synology-git-backend 的呼叫端都對齊 Synology Git Publish Contract（-Paths 必填、結果 JSON）

- 目標：讓 synology-git-backend 的呼叫端都對齊 Synology Git Publish Contract（-Paths 必填、結果 JSON）。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 做法：逐條改清單上 6 個呼叫端；前置條件已滿足（simply-check 指出），刪掉該段；`smb-update.md` 的實際位置由 run 自己找；跨 repo 部分依各 repo 規則發布。
- 本輪授權：使用者 2026-11-27 AskUserQuestion 回答「全部授權本輪改並發布（建議）」（涵蓋 permissions-organize、sgb-spec-callers-alignment、sgb-stale-artifacts、scan-binary-blobs 四項動到共用 skill／設定的修改與發布）。
- 已裁決：
  （無）

## State Tracker

- 本地佇列：已回收 1、待回收 1、BLOCKED 0、取消 0；下一步：等佇列回收 todo-sgb-spec-callers-alignment-20261020-split
- 回收前不要自行製作

## Session Log

- 2026-10-28 collect ts-cls-sasm-sgb-spec-callers-alignment 已回收 secs=145 model=ollama/qwen3.5-9b-16k J=889

## 2026-10-28 /auto-project-run 簡化檢查（simply-check）

simply-1 | no | evidence: items/todo-sgb-spec-callers-alignment-20261020.md:18; STATE.md:179; Synology-git-backend-SPEC.md §2.1, §3, §4 | deviation: The prerequisite "backend 依 SPEC 改完、新的呼叫契約（-Paths 必填、結果 JSON）定案後再做" is already met (STATE.md:179), so deleting it loses nothing. The six caller fixes trace to SPEC §2.1, §3 and §4.
