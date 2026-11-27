# todo：`synology-git-backend` v2.13.0 的其他部署副本尚未同步

來源：2026-10-07 `/project-run` 修復 backend（v2.13.0）後。

## 現象

v2.13.0 只落在 `skill/synology-git-backend/`。其他部署點仍是舊版：`06-utils/claude-tools/synology-git-backend.ps1`、本機 runtime 副本 `.claude/tools/synology-git-backend/`、claude-skills 遠端 `03-skills/tools/synology-git-backend/`（使用者 2026-10-07 說明：claude-skills 已停用只存查，此副本不需同步）。另外本資產目錄沒有追蹤中的 `.basehash`，README 仍寫 sidecar 同步 refresh。

## 為什麼 agent 不能直接處理

治理資產，須走 `/asset-set` + `/execute-division`。哪些副本仍在使用、哪些該移除，需使用者確認。

## 建議下一步

1. 只需處理 `06-utils` 與本機 runtime 兩處（claude-skills 已排除）：確認現況與版本，向使用者確認保留／移除。
2. 保留者同步到 v2.13.0；README 對齊 `.basehash` 現況。

## 追加 2026-10-22（來自 done-sgb-upload-guard-upstream-baseline-20261022）

- 本機 runtime 複製 `~/.claude/scripts/synology-git-backend/synology-git-backend.ps1` 仍是 `version = '1.6.0'`，沒有 `-TempWorktree`、沒有任何上游比對，也沒有 v2.22.0 的上傳守門（`-BaseCommit`）。
- 這份複製的上傳（write、write-commit、push-files、sync-upload-ahead、archive）可整檔蓋掉上游已發布的改動，repo 層無法強制，只能靠部署替換或移除；它的 allow rule 仍在，所以不能當作無害。
- 新版 backend 對舊複製的唯一保證是：呼叫端傳 `-BaseCommit`（包裝層 `git-sync-upload-ahead` v1.3.8 一律傳）時，舊複製會因未知參數失敗（fail-closed）；不傳該參數的直接呼叫沒有保護。
- 建議下一步新增：此複製取代為 v2.22.0 以上或移除（仍需使用者確認保留／移除）。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-backend-v2130-other-deployment-copies-sync-20261007.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-backend-v2130-other-deployment-copies-sy | `delegate/ts-cls-sasm-backend-v2130-other-deployment-copies-sy/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-backend-v2130-other-deployment-copies-sy executor=mac-mini reason=same failure: [C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp-sasm-backend-v2130-other-deployment-copies-sy | `delegate/sp-sasm-backend-v2130-other-deployment-copies-sy/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp-sasm-backend-v2130-other-deployment-copies-sy executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp2-sasm-backend-v2130-other-deployment-copies-sy | `delegate/sp2-sasm-backend-v2130-other-deployment-copies-sy/out/split.tsv` | 已回收 |
| todo-backend-v2130-other-deployment-copies-sync-20261007-split | `delegate/todo-backend-v2130-other-deployment-copies-sync-20261007-split/out/` | 待回收 |

2026-10-27 第 14 輪：ts-cls-sasm-backend-v2130-other-deployment-copies-sy BLOCKED，依 Stuck 把失敗原因寫進 task.md，改用 Split 格式以新 id 重上佇列。

## 執行指示

（2026-11-27，/auto-project-run review-5）

# 第 1 段：其他部署副本（含已停用 claude-skills repo 的 06-utils 副本）不再與現行 backend 分歧

- 目標：其他部署副本（含已停用 claude-skills repo 的 06-utils 副本）不再與現行 backend 分歧。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 做法：先查各副本是否仍被引用：仍被引用的同步到現行版本，沒有引用的依「退役舊資產交接」範疇退役（有疑慮就搬移後壓縮）。
- 已裁決：（無）

## State Tracker

- 本地佇列：已回收 1、待回收 1、BLOCKED 2、取消 0；下一步：等佇列回收 todo-backend-v2130-other-deployment-copies-sync-20261007-split
- 回收前不要自行製作

## Session Log

- 2026-10-27 collect ts-cls-sasm-backend-v2130-other-deployment-copies-sy BLOCKED secs=156 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 collect sp-sasm-backend-v2130-other-deployment-copies-sy BLOCKED secs=157 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 /auto-project-run 第 15 輪：sp-sasm-backend-v2130-other-deployment-copies-sy BLOCKED（[C4] 連兩輪 piece 非逐字或超出 6–120 字），加失敗原因與 input/lines.txt 後以 sp2-sasm-backend-v2130-other-deployment-copies-sy 重上佇列
- 2026-10-28 collect sp2-sasm-backend-v2130-other-deployment-copies-sy 已回收 secs=47 model=opencode/big-pickle J=605
- 2026-10-28 /auto-project-run 步驟 4：review sp2-sasm-backend-v2130-other-deployment-copies-sy：3 列全接受（皆 Claude），不切

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-backend-v2130-other-deployment-copies-sync-20261007.md | simply-1 | no | evidence: item:11, item:15, item:23; Synology-git-backend-SPEC.md:75 | deviation: The stop "the user must confirm keep or remove for each copy" has no source, because SPEC §4 already rules that old deployed copies are handled by updating the deployment.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## 2026-10-28 /auto-project-run 簡化檢查（simply-check）

simply-1 | no | evidence: items/todo-backend-v2130-other-deployment-copies-sync-20261007.md:11, :15, :23; Synology-git-backend-SPEC.md §4 (line 75) | deviation: The stop "向使用者確認保留／移除" for each copy has no source. SPEC §4 already rules that old deployed copies are handled by updating the deployment.

## 合併（2026-11-27，/auto-project-run review-3）

理由：同一件事：其他部署副本要同步或退役。以下 item 併入本項，各自要處理的內容：

- [todo-synology-git-backend-legacy-copy-retire](../archive/merged-synology-git-backend-legacy-copy-retire.md)：退役 ~/.claude/scripts 內舊版 synology-git-backend 副本
