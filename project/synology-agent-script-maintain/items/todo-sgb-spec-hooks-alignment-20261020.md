---
status: todo
original_date: 2026-10-20
source: todo-sgb-publish-contract-spec-20261020 使用者裁示 (a)（2026-10-20）
---

# permission-lifecycle／version-check hooks 對齊 Synology Git Publish Contract

從 [[todo-sgb-publish-contract-spec-20261020]] 拆出（該 item 本輪只做 backend 本體＋測試＋gate）。內容即該 item D 節 Plan (13)，證據見 A2 #19～#23：

- permission-lifecycle `hook-pretooluse-block.ps1` 的 `-Force` 規則改為解析參數，不再整串文字比對（唯讀 grep 提到 `-Force` 被擋、`//home/...` 不吃豁免、第二個 `-Force` token 疑似誤擋；2026-10-20 寫 item 的 heredoc 也被擋）。
- `-Action remove` 納入檢查，或修正 `space-install.md:37` 的描述。
- version-check hook：決定註冊並修 fail-open，或退役。
- 不擴大 allow rule。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-spec-hooks-alignment-20261020.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-sgb-spec-hooks-alignment | `delegate/ts-cls-sasm-sgb-spec-hooks-alignment/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-sgb-spec-hooks-alignment executor=mac-mini reason=same failure: [C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp3-sasm-sgb-spec-hooks-alignment-20261020 | `delegate/sp3-sasm-sgb-spec-hooks-alignment-20261020/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp3-sasm-sgb-spec-hooks-alignment-20261020 executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |

## 2026-10-27 使用者裁示

2026-10-27 `/auto-project-run` 第 13 輪步驟 4：同輪對同類裁示題，使用者回答「依照 SPEC 處理」，並指示「不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩」「遇到缺口先自己走現成的工具，不把工作轉給使用者」。本項原寫「需使用者裁示」的下一步，改由 `/project-run` 依 `Synology-git-backend-SPEC.md` 與本專案核心文件自行決定，不再回頭問使用者。

## 執行指示

（2026-11-27，/auto-project-run review-7）

# 第 1 段：permission-lifecycle／version-check hooks 對齊 Synology Git Publish Contract

- 目標：permission-lifecycle／version-check hooks 對齊 Synology Git Publish Contract。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 做法：依 `Synology-git-backend-SPEC.md` §7、§8.6 逐條處理本項列出的 hooks 問題（含已併入的 version-check fail-open 與 heredoc 誤擋）；前置條件「先等 backend 依 SPEC 改完」已滿足（STATE 已記 backend v2.24.1 對齊），已刪除；不擴大 allow rule。
- 本輪授權：使用者 2026-11-27 AskUserQuestion 回答「全部授權本輪改並發布（建議）」。
- 已裁決：
  - 2026-10-27 使用者回答「依照 SPEC 處理」，見本項「## 2026-10-27 使用者裁示」。

## State Tracker

- 本地佇列：已回收 0、待回收 0、BLOCKED 2、取消 0；下一步：處理 BLOCKED ts-cls-sasm-sgb-spec-hooks-alignment,sp3-sasm-sgb-spec-hooks-alignment-20261020

## Session Log

- 2026-10-28 collect ts-cls-sasm-sgb-spec-hooks-alignment BLOCKED secs=157 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 /auto-project-run 步驟 4：上佇列 sp3-sasm-sgb-spec-hooks-alignment-20261020
- 2026-11-27 collect sp3-sasm-sgb-spec-hooks-alignment-20261020 BLOCKED secs=522 model=ollama/qwen3.5-9b-16k J=

## 2026-10-28 /auto-project-run 合併

下列 item 與本項可一起處理，已併入本項（原 item 封存為 `merged-`）：
- [close-check-rumi-item-20261022-110000-a3c9-pretooluse-hook-false-positive-git-url-in-heredoc](../archive/merged-close-check-rumi-item-20261022-110000-a3c9-pretooluse-hook-false-positive-git-url-in-heredoc.md)：hook-pretooluse-block.ps1:107-125 以字串比對誤擋含 git.synology.inc 的指令，訊息仍指向已退役的 rumilu/claude-skills

## 2026-10-28 /auto-project-run 簡化檢查（simply-check）

simply-1 | no | evidence: items/todo-sgb-spec-hooks-alignment-20261020.md:16; STATE.md:179; Synology-git-backend-SPEC.md §7, §8.6 | deviation: The prerequisite "先等 backend 依 SPEC 改完" is already met (STATE.md:179 closes backend v2.24.1 as aligned with the Contract), so deleting it loses nothing. The other bullets trace to SPEC §7 and §8.6.

## 合併（2026-11-27，/auto-project-run review-3）

理由：同一份 SPEC 與 hooks 對齊工作（version-check hook 的 fail-open 是其中一條）。以下 item 併入本項，各自要處理的內容：

- [todo-sgb-version-check-hook-always-failopen](../archive/merged-sgb-version-check-hook-always-failopen.md)：synology-git-backend 的 version-check hook 因缺 identity.local.json 永遠 fail-open
