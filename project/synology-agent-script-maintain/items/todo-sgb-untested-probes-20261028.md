---
status: todo
original_date: 2026-10-28
source: [[done-sgb-publish-contract-spec-20261020]] /project-run /gate-qa 第 3 輪備註與 QA 報告 F2–F12（2026-10-28 收尾）
---

# synology-git-backend 尚未測的探測（退化 -Paths／注入、15 個 action ssh 失敗、permission hook 提示）

從 [[done-sgb-publish-contract-spec-20261020]] 收尾拆出（不影響該 item 的 DONE 判定）：

- N1：退化的 `-Paths`（空、含空白、含 shell 特殊字元）與注入探測。
- 15 個 mutating action 在 ssh 失敗下的 stub 探測。
- 探測腳本含字面 `-Force` 會被 permission hook 擋；補一份不含該字面的探測寫法說明（不繞過 hook）。

## 2026-10-28 /auto-project-run 合併

下列 item 與本項可一起處理，已併入本項（原 item 封存為 `merged-`）：
- [todo-backend-v2130-test-gaps-and-remove-commit-scope-20261007](../archive/merged-backend-v2130-test-gaps-and-remove-commit-scope-20261007.md)：F2 staged 殘留略過、改名偵測退回（D＋??）、含 glob／` -> ` 檔名未測（F7 已由 publish-staged-deletion.tests.ps1 S5 覆蓋）
- [todo-sgb-log-ref-override-no-direct-test](../archive/merged-sgb-log-ref-override-no-direct-test.md)：`log -Ref` 覆寫沒有單獨斷言
- [todo-sgb-restore-nonhex-sha-branch-untested-20261022](../archive/merged-sgb-restore-nonhex-sha-branch-untested-20261022.md)：還原分支遇非 hex sha（'published commit sha unknown'，synology-git-backend.ps1:2194-2197）未測

## 2026-10-28 /auto-project-run 簡化檢查（simply-check）

simply-1 | no | evidence: item:11-13; Synology-git-backend-SPEC.md §7, §8 | deviation: The third bullet asks for a write-up on how to word probes so the literal `-Force` avoids the permission hook. SPEC §7 says a permission denial is reported, not rewritten around, so this has no source. The injection probes in N1 are not among the SPEC §8 contract tests.

## 本地佇列

2026-10-28 `/auto-project-run` 步驟 4 上佇列（Split）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-untested-probes-20261028.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| sp3-sasm-sgb-untested-probes-20261028 | `delegate/sp3-sasm-sgb-untested-probes-20261028/out/split.tsv` | 已回收 |
| todo-sgb-untested-probes-20261028-split | `delegate/todo-sgb-untested-probes-20261028-split/out/` | 待回收 |

## 執行指示

（2026-11-27，/auto-project-run review-5）

# 第 1 段：sgb 未測的探測補上測試

- 目標：sgb 未測的探測補上測試。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 做法：動手前先依 `[[simply-check]]`「Fixing a no」刪掉 item 裡沒有出處的限制，再依剩下的內容做。
- 已裁決：（無）

## State Tracker

- 本地佇列：已回收 1、待回收 1、BLOCKED 0、取消 0；下一步：等佇列回收 todo-sgb-untested-probes-20261028-split
- 回收前不要自行製作

## Session Log
- 2026-10-28 /auto-project-run 步驟 4：上佇列 sp3-sasm-sgb-untested-probes-20261028
- 2026-11-27 collect sp3-sasm-sgb-untested-probes-20261028 已回收 secs=149 model=ollama/qwen3.5-9b-16k J=163
