---
status: todo
original_date: 2026-10-28
source: [[done-sgb-publish-contract-spec-20261020]] /project-run /gate-qa 第 3 輪備註與 QA 報告 F2–F12（2026-10-28 收尾）
---

# synology-git-backend 周邊過時產物清理（allow rule、wiki 頁、.basehash、agent-knowledge 被刪檔）

從 [[done-sgb-publish-contract-spec-20261020]] 收尾拆出（不影響該 item 的 DONE 判定）：

- QA F8：`settings.local.json` 過時 allow rule、過時 wiki 頁面（改規則檔走 permission-lifecycle，需授權）。
- QA F9：各處殘留的 stale `.basehash`、`*.remote-latest`。
- `agent-knowledge` clone 有 3 個 tracked 檔被刪（`utils/claude-allow-click`），原因未歸屬；追查為何反覆出現 tracked 檔被刪。

## 簡化檢查（2026-10-28，/auto-project-run 第 15 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-sgb-stale-artifacts-cleanup-20261028.md | simply-1 | no | evidence: items/todo-sgb-stale-artifacts-cleanup-20261028.md:13; TARGET.md 三個問題、三個 asset | deviation: Tracing why tracked files keep getting deleted from the `agent-knowledge` clone (`utils/claude-allow-click`) is outside the three assets TARGET.md assigns to this project. No SPEC section or user ruling covers it.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## 2026-10-28 /auto-project-run 簡化檢查（simply-check）

simply-1 | no | evidence: item:13; TARGET.md:5-11 (三個問題、三個 asset) | deviation: Tracing why tracked files keep getting deleted from the `agent-knowledge` clone (`utils/claude-allow-click`) is outside the three assets TARGET.md assigns to this project. No SPEC section or user ruling covers it.

## 本地佇列

2026-10-28 `/auto-project-run` 步驟 4 上佇列（Split）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-stale-artifacts-cleanup-20261028.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| sp3-sasm-sgb-stale-artifacts-cleanup-20261028 | `delegate/sp3-sasm-sgb-stale-artifacts-cleanup-20261028/out/split.tsv` | 已回收 |
| todo-sgb-stale-artifacts-cleanup-20261028-split | `delegate/todo-sgb-stale-artifacts-cleanup-20261028-split/out/` | 待回收 |

## 執行指示

（2026-11-27，/auto-project-run review-5／review-7）

# 第 1 段：清掉 synology-git-backend 周邊的過時產物（allow rule、wiki 頁、stale .basehash／*.remote-latest）

- 目標：清掉 synology-git-backend 周邊的過時產物（allow rule、wiki 頁、stale .basehash／*.remote-latest）。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 做法：allow rule 走 permission-lifecycle 修改；`agent-knowledge` tracked 檔被刪的追查依 simply-check 判定不屬本專案 TARGET，從本 item 刪掉（不另開機制）。
- 本輪授權：使用者 2026-11-27 AskUserQuestion 回答「全部授權本輪改並發布（建議）」（涵蓋 permissions-organize、sgb-spec-callers-alignment、sgb-stale-artifacts、scan-binary-blobs 四項動到共用 skill／設定的修改與發布）。
- 已裁決：
  （無）

## State Tracker

- 本地佇列：已回收 1、待回收 1、BLOCKED 0、取消 0；下一步：等佇列回收 todo-sgb-stale-artifacts-cleanup-20261028-split
- 回收前不要自行製作

## Session Log
- 2026-10-28 /auto-project-run 步驟 4：上佇列 sp3-sasm-sgb-stale-artifacts-cleanup-20261028
- 2026-11-27 collect sp3-sasm-sgb-stale-artifacts-cleanup-20261028 已回收 secs=88 model=opencode/big-pickle J=449
