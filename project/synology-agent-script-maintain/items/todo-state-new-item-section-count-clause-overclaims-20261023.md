---
status: todo
original_date: 2026-10-23
source: /project-run 2026-10-23 todo-state-table-header-count-not-maintained-20261022 gate qa round 3 note
---

# STATE.md「新項目記錄方式」段的計數句比實際保證多

gate qa 第 3 輪 note（不影響結果）：`STATE.md` 的 `## 新項目記錄方式` 在 -FixOrphan 那一條結尾寫「所以搬列、補列後不必手改表頭計數」。這句對「搬列」只有在走 `archive_item.py`（它會改計數）或事後被 `COUNT-MISMATCH` 抓到時才成立；手動搬列仍要靠一致性檢查／-FixOrphan 補正。
處理方向：把句子改成只描述腳本實際保證的部分（補列與 -FixOrphan 會改計數、手動搬列由檢查抓到）。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-state-new-item-section-count-clause-overclaims-20261023.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-state-new-item-section-count-clause-over | `delegate/ts-cls-sasm-state-new-item-section-count-clause-over/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-state-new-item-section-count-clause-over executor=mac-mini reason=same failure: [C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp3-sasm-state-new-item-section-count-clause-over | `delegate/sp3-sasm-state-new-item-section-count-clause-over/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp3-sasm-state-new-item-section-count-clause-over executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| todo-state-new-item-section-count-clause-overclaims-20261023-split | `delegate/todo-state-new-item-section-count-clause-overclaims-20261023-split/out/` | 待回收 |

## 執行指示

（2026-11-27，/auto-project-run review-5）

# 第 1 段：STATE「新項目記錄方式」的計數條款不再過度宣稱

- 目標：STATE「新項目記錄方式」的計數條款不再過度宣稱。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 已裁決：（無）

## State Tracker

- 本地佇列：已回收 0、待回收 1、BLOCKED 2、取消 0；下一步：等佇列回收 todo-state-new-item-section-count-clause-overclaims-20261023-split
- 回收前不要自行製作

## Session Log

- 2026-10-28 collect ts-cls-sasm-state-new-item-section-count-clause-over BLOCKED secs=160 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 /auto-project-run 步驟 4：上佇列 sp3-sasm-state-new-item-section-count-clause-over
- 2026-11-27 collect sp3-sasm-state-new-item-section-count-clause-over BLOCKED secs=204 model=ollama/qwen3.5-9b-16k J=
