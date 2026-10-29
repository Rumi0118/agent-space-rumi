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
| sp3-sasm-sgb-docs-messages-wording-20261028 | `delegate/sp3-sasm-sgb-docs-messages-wording-20261028/out/split.tsv` | 待回收 |

## State Tracker

- 本地佇列：已回收 0、待回收 1、BLOCKED 0、取消 0；下一步：等佇列回收
- 回收前不要自行製作

## Session Log
- 2026-10-28 /auto-project-run 步驟 4：上佇列 sp3-sasm-sgb-docs-messages-wording-20261028
