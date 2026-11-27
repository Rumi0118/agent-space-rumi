---
status: todo
original_date: 2026-10-28
source: [[done-sgb-publish-contract-spec-20261020]] /project-run /gate-qa 第 3 輪備註與 QA 報告 F2–F12（2026-10-28 收尾）
---

# synology-git-backend 文件與訊息字面對齊（-Force、safe_next_action、autostash 歷史、AC6、--stat 陷阱）

從 [[done-sgb-publish-contract-spec-20261020]] 收尾拆出（不影響該 item 的 DONE 判定）：

- `-Force` 字面：Contract AC12 vs SPEC 的 `-Force` 處理（item AC18 CONFLICT 3，本輪 SPEC 優先、不改產品）；通用 `safe_next_action` 與「pass -Force」類訊息（QA F4、F5）；README／SKILL 的「wrapper always passes -Force」。
- `--autostash` 歷史文字：`synology-git-backend.ps1:36`、`:48`、`README.md:13`。
- AC6 字面 vs 範圍限定的 `git add -A -- <paths>`（讓 Contract 字面與實作一致）。
- companion 退役後遺失的 `--stat`／`--numstat` 截斷陷阱說明，補回 SKILL。
完成條件：上述各處字面與 SPEC 一致，`tests/self` 與 `check-sgb-spec.ps1` 仍綠。

## 簡化檢查（2026-10-28，/auto-project-run 第 15 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-sgb-docs-messages-wording-20261028.md | simply-1 | no | evidence: items/todo-sgb-docs-messages-wording-20261028.md:13,14-15; Synology-git-backend-SPEC.md §4, §6, §8 | deviation: The `-Force`, `safe_next_action` and autostash bullets trace to SPEC §4, §6 and §8. "AC6 字面…讓 Contract 字面與實作一致" rewrites a closed Contract and has no source. The completion condition "`tests/self`…仍綠" conflicts with the known 15-red tests/self baseline.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## 2026-10-28 /auto-project-run 簡化檢查（simply-check）

simply-1 | no | evidence: item:13, item:15; Synology-git-backend-SPEC.md §4, §6, §8 | deviation: The -Force, safe_next_action and autostash bullets trace to SPEC §4, §6 and §8. "AC6 字面…讓 Contract 字面與實作一致" rewrites a closed Contract and has no source. The completion condition "`tests/self`…仍綠" is not satisfiable as written, because the wrapper tests/self baseline is already red.

## 本地佇列

2026-10-28 `/auto-project-run` 步驟 4 上佇列（Split）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-docs-messages-wording-20261028.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| sp3-sasm-sgb-docs-messages-wording-20261028 | `delegate/sp3-sasm-sgb-docs-messages-wording-20261028/out/split.tsv` | BLOCKED（操作端重驗失敗：table call failed: values {"success":false,"error":{"code":"COMMAND_FAILED","message":"[OfficeSpreadsheet] data request failed: GET https://sheetapi.synology.inc/spreadsheets/1AMaqSLfPRONg4ef2LGxvxiq22gFPl5l/styles/%E8%BC%B8%E5%85%A5!A%3AC (user=rumilu) returned HTTP 502 Bad Gateway: Bad Gateway."}}） |

## 執行指示

（2026-11-27，/auto-project-run review-5）

# 第 1 段：sgb 文件與訊息措辭修正（含已併入兩項）

- 目標：sgb 文件與訊息措辭修正（含已併入兩項）。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 做法：動手前先依 `[[simply-check]]`「Fixing a no」刪掉 item 裡沒有出處的限制，再依剩下的內容做。 已關閉的 Contract 不改寫；tests/self 既有紅燈另由 self-tests-lint-reds 處理。
- 已裁決：（無）

## State Tracker

- 本地佇列：已回收 0、待回收 0、BLOCKED 1、取消 0；下一步：處理 BLOCKED sp3-sasm-sgb-docs-messages-wording-20261028

## Session Log
- 2026-10-28 /auto-project-run 步驟 4：上佇列 sp3-sasm-sgb-docs-messages-wording-20261028
- 2026-11-27 collect sp3-sasm-sgb-docs-messages-wording-20261028 BLOCKED 操作端重驗失敗

## 合併（2026-11-27，/auto-project-run review-3）

理由：同一批 sgb 文件／訊息措辭修正。以下 item 併入本項，各自要處理的內容：

- [todo-sgb-skill-wrapper-no-longer-refuses-on-lag-20261029](../archive/merged-sgb-skill-wrapper-no-longer-refuses-on-lag-20261029.md)：todo-sgb-skill-wrapper-no-longer-refuses-on-lag-20261029
- [todo-sgb-skill-hardcoded-paths-asset-set-section-4-20261029](../archive/merged-sgb-skill-hardcoded-paths-asset-set-section-4-20261029.md)：2026-10-29 /gate-qa note，非本 run 造成
