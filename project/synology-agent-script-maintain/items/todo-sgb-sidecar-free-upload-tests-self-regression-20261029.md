# synology-git-backend v2.26.0 的 sidecar-free 行為只有 Live 測試，`tests/self` 沒有對應檢查

來源：2026-10-29 `todo-sgb-sync-upload-ahead-auto-read-baseline-20261021` 的 /gate-qa qa-21 note。新行為（帶 `-BaseCommit` 時不看 `.basehash`）只由 Live 測試 `tests/sidecar-free-upload.tests.ps1` 覆蓋，`run-offline.ps1` 列為 SKIP-LIVE、`run-self-tests.ps1` 不含它。要做：在 `tests/self/` 加一個不連 NAS 的靜態檢查（四個上傳動作的守門呼叫都帶 `-not $BaseCommit` 條件），走 /asset-set + /execute-division。

## 執行指示

（2026-11-27，/auto-project-run review-5）

# 第 1 段：免 sidecar 上傳有回歸保護

- 目標：免 sidecar 上傳有回歸保護。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 做法：動手前先依 `[[simply-check]]`「Fixing a no」刪掉 item 裡沒有出處的限制，再依剩下的內容做。 若刪減後只剩 live 測試，改成「live-only、不做離線檢查」註記即可結案。
- 已裁決：（無）

## State Tracker

- 2026-10-29：建立，未開始。
- 本地佇列：已回收 0、待回收 1、BLOCKED 1、取消 0；下一步：等佇列回收 todo-sgb-sidecar-free-upload-tests-self-regression-20261029-split
- 回收前不要自行製作

## 2026-10-29 /auto-project-run 簡化檢查（simply-check）

simply-1 | no | evidence: items/todo-sgb-sidecar-free-upload-tests-self-regression-20261029.md:3 (source is a /gate-qa qa-21 note; it says the live test tests/sidecar-free-upload.tests.ps1 already covers the behavior); Synology-git-backend-SPEC.md §4 line 75 and §8 item 6 ask for the behavior and a baseline test, not an offline duplicate | deviation: the new offline static check in tests/self/ (that every upload guard call carries `-not $BaseCommit`) has no SPEC section or user words behind it. A "live-only, not checked offline" note could replace it, because the existing live test already does the verification the SPEC asks for. The "走 /asset-set + /execute-division" route also has no source.

## 本地佇列

2026-10-29 `/auto-project-run` 步驟 4 上佇列（Split）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-sidecar-free-upload-tests-self-regression-20261029.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| sp3-sasm-sgb-sidecar-free-upload-tests-self-regre | `delegate/sp3-sasm-sgb-sidecar-free-upload-tests-self-regre/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp3-sasm-sgb-sidecar-free-upload-tests-self-regre executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| todo-sgb-sidecar-free-upload-tests-self-regression-20261029-split | `delegate/todo-sgb-sidecar-free-upload-tests-self-regression-20261029-split/out/` | 待回收 |

## State Tracker

- 本地佇列：已回收 0、待回收 1、BLOCKED 0、取消 0；下一步：回收
- 回收前不要自行製作

## Session Log

- 2026-10-29 /auto-project-run 步驟 4：上佇列 sp3-sasm-sgb-sidecar-free-upload-tests-self-regre
- 2026-11-27 collect sp3-sasm-sgb-sidecar-free-upload-tests-self-regre BLOCKED secs=288 model=ollama/qwen3.5-9b-16k J=
