# synology-git-backend 沒有「在 NAS 上執行命令」的動作，專案內的 NAS 端工具只能靠手動或另寫流程跑

來源：2026-10-26 project-run `synocam/synocam-web-ui-autotest` 的 `todo-archive-tooling-runtime-items-layout`（封存工具與一致性檢查支援 runtime/items 結構）分支 6 規劃時發現；該 item 的 Contract 準則 16 要求把這類缺口登記成 item。

現象：本專案的 `STATE.md` 與 item 在 NAS 的 agent-workspace 上，`archive_item.py` 這類工具要對「遠端的專案目錄」執行（改檔、移檔、重寫連結）。目前 `synology-git-backend` 只有 read / write / publish / sync 等檔案與 git 動作，沒有「在 NAS 上執行一條命令並取回輸出」的動作，也沒有「把遠端專案樹取成本機暫存副本、在副本上跑工具、再把變更逐檔寫回」的一條龍動作。agent 只能自己用 read 取檔、本機跑、再逐檔 write，每次都要重組一次流程；NAS 沒有 pwsh，本機沒有該專案的 clone，這條路線沒有被固化。

要做：由規則審查者決定補哪一種：(a) 後端新增「在 NAS 專案樹上執行允許清單內的命令」動作，並限定可執行的腳本與路徑；(b) 新增「取回專案副本、執行工具、寫回差異」的固化腳本，讓一致性檢查與封存工具走同一條路。補上後，`todo-archive-tooling-runtime-items-layout` 驗收實跑時手動組的流程可改用它。

範圍外：不在本次 `todo-archive-tooling-runtime-items-layout` 內修改 `synology-git-backend`；那個 item 只用現有動作（read、write、publish）完成實跑並記錄流程。相關：agent-workspace 的 `synocam/synocam-web-ui-autotest/runtime/items/todo-archive-tooling-runtime-items-layout/item.md`。

## 2026-10-27 移出（/auto-project-run）

原專案：project-running-maintain。本項要修改的是 synology-git-backend（新增 NAS 端命令執行動作或固化流程），屬 synology-agent-script-maintain 的範圍（synology-git-backend 是該專案維護的 asset），移往 `/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/`。

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-backend-lacks-nas-command-exec-action.md | simply-1 | no | evidence: item:7; STATE.md:213, STATE.md:255 | deviation: The rule "the rule reviewer decides between (a) and (b)" has no source, and option (b) duplicates the open items for the NAS consistency-check wrapper and the remote item archive, so it should be merged into them.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## 本地佇列

2026-10-27 `/auto-project-run` 第 14 輪步驟 4 上佇列（Split 分列）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-backend-lacks-nas-command-exec-action.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| sp-sasm-backend-lacks-nas-command-exec-action | `delegate/sp-sasm-backend-lacks-nas-command-exec-action/out/split.tsv` | 已回收 |
| todo-backend-lacks-nas-command-exec-action-split | `delegate/todo-backend-lacks-nas-command-exec-action-split/out/` | 待回收 |

## 執行指示

（2026-11-27，/auto-project-run review-5）

# 第 1 段：讓需要在 NAS 端執行指令的呼叫者有受控的入口，不必繞過 backend

- 目標：讓需要在 NAS 端執行指令的呼叫者有受控的入口，不必繞過 backend。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 做法：(a)(b) 兩種做法依 SPEC §邊界與 fail-closed 規則自行選一種，並寫明依據。
- 已裁決：（無）

## State Tracker

- 本地佇列：已回收 1、待回收 1、BLOCKED 0、取消 0；下一步：等佇列回收 todo-backend-lacks-nas-command-exec-action-split
- 回收前不要自行製作

## Session Log

- 2026-10-28 collect sp-sasm-backend-lacks-nas-command-exec-action 已回收 secs=133 model=ollama/qwen3.5-9b-16k J=710

## 分類檢查（2026-10-28，/auto-project-run 第 15 輪）

sp-sasm-backend-lacks-nas-command-exec-action 的 split.tsv 8 列，Claude 逐列對照原文，全部退回（review.tsv：`delegate/sp-sasm-backend-lacks-nas-command-exec-action/review.tsv`，review-check OK accepted=0 rejected=8）：第 1–4 列要改 backend 動作並依 SPEC 設計，是判斷工作，應為 Claude；第 5 列只說明補上後的用途；第 6–8 列是 simply-check 修正原則。本項無可切的本地列。

## 2026-10-28 /auto-project-run 合併

下列 item 與本項可一起處理，已併入本項（原 item 封存為 `merged-`）：
- [todo-remote-item-archive-one-command-via-backend-20261025](../archive/merged-remote-item-archive-one-command-via-backend-20261025.md)：遠端專案 item 封存一指令（拉樹→跑 archive_item.py→寫回）
- [todo-remote-run-workscript-nonbare-push-20260911](../archive/merged-remote-run-workscript-nonbare-push-20260911.md)：待辦 1 remote-run 腳本（待辦 2 non-bare push 限制已記於 sgb README.md:44）

## 2026-10-28 /auto-project-run 簡化檢查（simply-check）

simply-1 | no | evidence: item:7; STATE.md:262 (todo-remote-item-archive-one-command-via-backend-20261025); items/todo-fresh-project-copy-fetch-and-baseline-reread-20261022.md | deviation: "由規則審查者決定補哪一種" has no source and was overridden by the 2026-10-27 ruling 「依照 SPEC 處理」 recorded in sibling items. Option (b) duplicates the remote-item-archive and fresh-project-copy items, so merging replaces it. The earlier no was never fixed.

## 2026-11-13 連結（todo-archive-tooling-runtime-items-layout 總檢查）

本項是 `todo-archive-tooling-runtime-items-layout` Contract 準則 13 要求登記的缺口，由擁有 synology-git-backend 的本專案承接。該 item 的位置：`asset-maintain/asset-maintenance/items/todo-archive-tooling-runtime-items-layout/item.md`（agent-workspace，`## 驗收實跑紀錄` 記有它用現有 read／write／publish 動作手動組出的實跑流程）。「相關」行裡的 `synocam/.../runtime/items/...` 是 2026-10 的舊路徑，以本段為準。
