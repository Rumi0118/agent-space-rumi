---
source: items/todo-git-sync-upload-ahead-force-not-forwarded-20261006.md（QA M-2 路徑 B/C，2026-10-07）
source_heading: "upload-ahead 在 NAS 端的 TOCTOU 與未提交工作樹變更看不到"
original_date: 2026-10-07
status: todo
---

## `git-sync-upload-ahead` 祖先檢查的兩個已知缺口（backend 層）

**來源**：Force 修復項的 QA（qa-coverage-verifier）M-2。路徑 A（fetch 失敗 fail-open）已於該項修掉；下列
兩個屬 backend `sync-upload-ahead` 層，Contract 明訂不改 backend，故另立：

- **B（TOCTOU）**：祖先檢查在 wrapper 端做，與 backend 取得 NAS 鎖並 scp 之間沒有鎖；檢查通過後若 peer
  推了新 commit，強制上傳仍可能以舊內容覆蓋。
- **C（未提交 WIP）**：檢查只看 `origin/<branch>`，看不到 NAS 工作樹同一路徑上尚未 commit 的變更；Force 後
  會被直接覆蓋。

SKILL.md 的 git-sync-* note 已如實記載兩個限制。

**建議方向**：backend `sync-upload-ahead` 在持鎖後、scp 前自行重做「遠端 HEAD 是否仍等於 wrapper 看到的
origin ref」與「目標路徑是否 dirty」檢查，任一不符即拒絕；加測試。範圍：`synology-git-backend`。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-upload-ahead-nas-toctou-and-uncommitted-wip-20261007.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-upload-ahead-nas-toctou-and-uncommitted | `delegate/ts-cls-sasm-upload-ahead-nas-toctou-and-uncommitted/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-upload-ahead-nas-toctou-and-uncommitted executor=mac-mini reason=same failure: [C2] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp3-sasm-upload-ahead-nas-toctou-and-uncommitted- | `delegate/sp3-sasm-upload-ahead-nas-toctou-and-uncommitted-/out/split.tsv` | 已回收 |
| todo-upload-ahead-nas-toctou-and-uncommitted-wip-20261007-split-2 | `delegate/todo-upload-ahead-nas-toctou-and-uncommitted-wip-20261007-split-2/out/` | 待回收 |

## 執行指示

（2026-11-27，/auto-project-run review-7）

# 第 1 段：upload-ahead 中途失敗時，NAS 工作樹不留下一半的變更

- 目標：upload-ahead 中途失敗時，NAS 工作樹不留下一半的變更。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 做法：修復方向參考 /git-fix；處理本項兩個缺口（祖先檢查 TOCTOU、未 commit 的 WIP）與已併入的 9e4f（雜訊時留下 uncommitted）；補測試並同步 SPEC。
- 本輪授權：使用者 2026-11-27 AskUserQuestion 回答「全部授權本輪改並發布（建議）」。
- 已裁決：
  - 使用者 2026-11-27 AskUserQuestion 回答「合併成一項
  並且可以參考 /git-fix 做修復方向」。

## State Tracker

- 本地佇列：已回收 1、待回收 1、BLOCKED 1、取消 0；下一步：等佇列回收 todo-upload-ahead-nas-toctou-and-uncommitted-wip-20261007-split-2
- 回收前不要自行製作

## Session Log

- 2026-10-28 collect ts-cls-sasm-upload-ahead-nas-toctou-and-uncommitted BLOCKED secs=155 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 /auto-project-run 步驟 4：上佇列 sp3-sasm-upload-ahead-nas-toctou-and-uncommitted-
- 2026-11-27 collect sp3-sasm-upload-ahead-nas-toctou-and-uncommitted- 已回收 secs=48 model=opencode/big-pickle J=315

## 合併（2026-11-27，/auto-project-run review-7）

理由：同一個機制缺口：上傳失敗或中途出事時，NAS 工作樹被留下一半的變更。使用者 2026-11-27 AskUserQuestion 回答「合併成一項
並且可以參考 /git-fix 做修復方向」。以下 item 併入本項，各自要處理的內容：

- [archive/merged-close-check-rumi-item-20261020-235000-9e4f-sgb-sync-upload-ahead-leaves-uncommitted-on-noise.md](../archive/merged-close-check-rumi-item-20261020-235000-9e4f-sgb-sync-upload-ahead-leaves-uncommitted-on-noise.md)：2026-10-25 自 close-check-rumi 移入（/auto-project-run 範疇檢查）：synology-git-backend：sync-upload-ahead 遇 publish-noise 拒絕時，已上傳的檔案留在 NAS 工作樹且沒有恢復路徑
