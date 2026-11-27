---
status: todo
original_date: 2026-10-28
source: [[done-sgb-publish-contract-spec-20261020]] /project-run /gate-qa 第 3 輪備註與 QA 報告 F2–F12（2026-10-28 收尾）
---

# synology-git-backend 結果形狀與呼叫端問題（requested_paths、temp worktree、merge-ff、wrapper）

從 [[done-sgb-publish-contract-spec-20261020]] 收尾拆出（不影響該 item 的 DONE 判定）：

- FileMap 模式 `requested_paths` 為空白串接字串；`push-files` 的 `requested_paths`。
- `sync-upload-ahead -TempWorktree` 留下發布前內容的暫存樹；`merge-ff` 髒樹檢查早於 noop 判斷。
- 其他以雙引號組遠端命令的地方可能有 PS5.1 引號被吃掉的問題（逐一盤點）。
- F7：`nas-rev-sync` 在 stub backend 下的 `counts_known`；F2：wrapper `Invoke-Backend` 對非 0 exit 直接 throw。
- wiki-save／ingest／lint 的 `-Paths` 部分已在 [[todo-sgb-spec-callers-alignment-20261020]]。

## 簡化檢查（2026-10-28，/auto-project-run 第 15 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-sgb-result-shape-and-caller-issues-20261028.md | simply-1 | no | evidence: items/todo-sgb-result-shape-and-caller-issues-20261028.md:13,15; Synology-git-backend-SPEC.md §6 | deviation: `requested_paths` traces to SPEC §6. The speculative "可能有 PS5.1 引號被吃掉的問題（逐一盤點）" has no source. The wiki-save/ingest/lint bullet only points at todo-sgb-spec-callers-alignment-20261020 and could be deleted.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

- 2026-10-28 /auto-project-run 機制化：本項是機制缺口的症狀，機制 item 為 [todo-sgb-spec-callers-alignment-20261020](todo-sgb-spec-callers-alignment-20261020.md)。

## 2026-10-28 /auto-project-run 簡化檢查（simply-check）

simply-1 | no | evidence: item:11, item:13, item:15; Synology-git-backend-SPEC.md §6 | deviation: `requested_paths` traces to SPEC §6. The speculative "可能有 PS5.1 引號被吃掉的問題（逐一盤點）" has no source. The wiki-save/ingest/lint bullet only points at todo-sgb-spec-callers-alignment-20261020 and can be deleted.

## 本地佇列

2026-10-28 `/auto-project-run` 步驟 4 上佇列（Split）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-result-shape-and-caller-issues-20261028.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| sp3-sasm-sgb-result-shape-and-caller-issues-20261 | `delegate/sp3-sasm-sgb-result-shape-and-caller-issues-20261/out/split.tsv` | 已回收 |
| todo-sgb-result-shape-and-caller-issues-20261028-split | `delegate/todo-sgb-result-shape-and-caller-issues-20261028-split/out/` | 待回收 |

## 執行指示

（2026-11-27，/auto-project-run review-5）

# 第 1 段：sgb 回傳格式與呼叫端問題修正

- 目標：sgb 回傳格式與呼叫端問題修正。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 做法：動手前先依 `[[simply-check]]`「Fixing a no」刪掉 item 裡沒有出處的限制，再依剩下的內容做。
- 已裁決：（無）

## State Tracker

- 本地佇列：已回收 1、待回收 1、BLOCKED 0、取消 0；下一步：等佇列回收 todo-sgb-result-shape-and-caller-issues-20261028-split
- 回收前不要自行製作

## Session Log
- 2026-10-28 /auto-project-run 步驟 4：上佇列 sp3-sasm-sgb-result-shape-and-caller-issues-20261
- 2026-11-27 collect sp3-sasm-sgb-result-shape-and-caller-issues-20261 已回收 secs=44 model=opencode/big-pickle J=611
