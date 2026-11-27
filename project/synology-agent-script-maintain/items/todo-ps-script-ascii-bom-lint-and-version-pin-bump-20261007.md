# todo：PS 腳本非 ASCII／無 BOM 檢查，與版本釘選測試的機械式 bump

來源：2026-10-07 `/close-check-rumi` 步驟 1（Intent 2，固定動作）；對應 project-running-maintain 的 cov-tests item 執行過程。

## 現象
1. 無 BOM 的 .ps1 內含 CJK 字面，Windows PowerShell 5.1 會以 ANSI 解碼，regex／字串比對靜默失敗或解析錯誤；本輪檢查腳本因此被迫改用 `[char]0x..` 或 `\uXXXX`。
2. SKILL 版本號 bump（v2.12.1→v2.12.2）時，5 支版本釘選自測腳本需逐支改 regex；用 bash sed 改會吃掉 `\.` 反斜線轉義，悄悄把判定放寬（本輪 QA 才抓到）。

## 為什麼不是 LLM 工作
兩者皆為固定機械動作：(1) 掃描 .ps1 是否含非 ASCII 位元組且缺 UTF-8 BOM，是純位元組檢查；(2) 版本釘選字串的替換是固定樣式取代，應以腳本保證轉義正確並輸出 diff，不該每次由 LLM 臨場拼 sed／python。

## 建議下一步
- 在 `synology-agent-script` 加 `ps-lint-encoding` action（掃描指定路徑，列出非 ASCII 且無 BOM 的 .ps1，exit 非 0）。
- 加 `bump-version-pin` action（輸入舊／新版本，取代指定測試檔內的 `v<old 轉義>` 並印 diff，且驗證取代後 regex 仍含反斜線）。
- 兩者先寫 RED 測試再實作；與 [[todo-bash-powershell-escaping-20260910]] 互相參照。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-ps-script-ascii-bom-lint-and-version-pin-bump-20261007.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-ps-script-ascii-bom-lint-and-version-pin | `delegate/ts-cls-sasm-ps-script-ascii-bom-lint-and-version-pin/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-ps-script-ascii-bom-lint-and-version-pin executor=mac-mini reason=same failure: [C2] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp-sasm-ps-script-ascii-bom-lint-and-version-pin | `delegate/sp-sasm-ps-script-ascii-bom-lint-and-version-pin/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp-sasm-ps-script-ascii-bom-lint-and-version-pin executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp2-sasm-ps-script-ascii-bom-lint-and-version-pin | `delegate/sp2-sasm-ps-script-ascii-bom-lint-and-version-pin/out/split.tsv` | 已回收 |

2026-10-27 第 14 輪：ts-cls-sasm-ps-script-ascii-bom-lint-and-version-pin BLOCKED，依 Stuck 把失敗原因寫進 task.md，改用 Split 格式以新 id 重上佇列。
| ct-sasm-psl-1 | `delegate/ct-sasm-psl-1/out/task/` | BLOCKED（PRL BLOCKED task=ct-sasm-psl-1 executor=mac-mini reason=retry cap: 3 rounds ran but gave a wrong or failed result; this task has done-criteria=6 expected-output-lines=80; hint: one behavior per task; add the failure reason to task.md, rewrite or split the task and put it back on the queue） |
| ct-sasm-psl-2 | `delegate/ct-sasm-psl-2/out/task/` | BLOCKED（PRL BLOCKED task=ct-sasm-psl-2 executor=mac-mini reason=same failure: [C3][C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| todo-ps-script-ascii-bom-lint-and-version-pin-bump-20261007-split | `delegate/todo-ps-script-ascii-bom-lint-and-version-pin-bump-20261007-split/out/` | 待回收 |

## 執行指示

（2026-11-27，/auto-project-run review-5）

# 第 1 段：PS 腳本 ASCII／BOM lint 與版本釘選在改版時一起更新

- 目標：PS 腳本 ASCII／BOM lint 與版本釘選在改版時一起更新。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 已裁決：（無）

## State Tracker

- 本地佇列：已回收 1、待回收 1、BLOCKED 4、取消 0；下一步：等佇列回收 todo-ps-script-ascii-bom-lint-and-version-pin-bump-20261007-split
- 回收前不要自行製作

## Session Log

- 2026-10-27 collect ts-cls-sasm-ps-script-ascii-bom-lint-and-version-pin BLOCKED secs=160 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 collect sp-sasm-ps-script-ascii-bom-lint-and-version-pin BLOCKED secs=143 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 /auto-project-run 第 15 輪：sp-sasm-ps-script-ascii-bom-lint-and-version-pin BLOCKED（[C4] 連兩輪 piece 非逐字或超出 6–120 字），加失敗原因與 input/lines.txt 後以 sp2-sasm-ps-script-ascii-bom-lint-and-version-pin 重上佇列
- 2026-10-28 collect sp2-sasm-ps-script-ascii-bom-lint-and-version-pin 已回收 secs=127 model=ollama/qwen3.5-9b-16k J=582
- 2026-10-28 /auto-project-run 步驟 4：review sp2-sasm-ps-script-ascii-bom-lint-and-version-pin：3 列接受；本地列 1、2 切成 ct-sasm-psl-1、ct-sasm-psl-2
- 2026-11-27 collect ct-sasm-psl-1 BLOCKED secs=1831 model=ollama/qwen3.5-9b-16k J=
- 2026-11-27 collect ct-sasm-psl-2 BLOCKED secs=504 model=ollama/qwen3.5-9b-16k J=
