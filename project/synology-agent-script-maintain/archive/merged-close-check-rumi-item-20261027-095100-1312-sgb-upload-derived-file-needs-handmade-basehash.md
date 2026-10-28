# sync-upload-ahead 上傳「由既有遠端檔案衍生」的新本機檔時要手動複製 .basehash

## 現象
- 2026-10-26 project-run 收尾，把 `STATE.md` 衍生出的新版本（本機檔名 `st4.md`，遠端路徑是既有的 `STATE.md`）用 `sync-upload-ahead -TempWorktree` 發布，被 baseline 防護拒絕，原因是本機檔 `st4.md` 旁沒有 `.basehash`。實際處理是手動把上一版的 `st3.md.basehash` 複製成 `st4.md.basehash` 再重跑才成功。
- 這是不需要判斷的固定動作：本機檔是從哪個遠端檔、哪個 commit 讀出再修改的，呼叫端早就知道（`read` 已回傳 ref-commit 與雜湊），卻要手動搬 sidecar。

```reverify
check: nas grep -F BaseFrom /home/jenkins/agent-space-rumi/skill/synology-git-backend/synology-git-backend.ps1
still-true-if: empty
```

## 為什麼 agent 不能直接處理
- 修法會動 backend 的 baseline 防護（`upload guard`），這是防止覆蓋他人改動的安全機制，放寬或新增參數都要走 `/asset-set` + `/execute-division` 與 sgb 規格檢查，收尾 session 不能直接改。

## 建議下一步
- FileMap 的每個項目新增選用欄位 `baseFrom`（遠端路徑加 commit）：未提供 sidecar 時，由 backend 對該遠端檔在指定 commit 的內容算出基準雜湊；仍不放寬 baseline 比對本身（基準與遠端現況不同照樣拒絕）。
- 驗收：不手動建 `.basehash`，用 `baseFrom` 發布一個衍生檔成功；基準已被他人改過時仍被拒絕。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/close-check-rumi-item-20261027-095100-1312-sgb-upload-derived-file-needs-handmade-basehash.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-close-check-rumi-item-20261027-095100-13 | `delegate/ts-cls-sasm-close-check-rumi-item-20261027-095100-13/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-close-check-rumi-item-20261027-095100-13 executor=mac-mini reason=same failure: [C2] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp-sasm-close-check-rumi-item-20261027-095100-13 | `delegate/sp-sasm-close-check-rumi-item-20261027-095100-13/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp-sasm-close-check-rumi-item-20261027-095100-13 executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp2-sasm-close-check-rumi-item-20261027-095100-13 | `delegate/sp2-sasm-close-check-rumi-item-20261027-095100-13/out/split.tsv` | 已回收 |

2026-10-27 第 14 輪：ts-cls-sasm-close-check-rumi-item-20261027-095100-13 BLOCKED，依 Stuck 把失敗原因寫進 task.md，改用 Split 格式以新 id 重上佇列。

## State Tracker

- 本地佇列：已回收 1、待回收 0、BLOCKED 2、取消 0；下一步：處理 BLOCKED

## Session Log

- 2026-10-27 collect ts-cls-sasm-close-check-rumi-item-20261027-095100-13 BLOCKED secs=162 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 collect sp-sasm-close-check-rumi-item-20261027-095100-13 BLOCKED secs=142 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 /auto-project-run 第 15 輪：sp-sasm-close-check-rumi-item-20261027-095100-13 BLOCKED（[C4] 連兩輪 piece 非逐字或超出 6–120 字），加失敗原因與 input/lines.txt 後以 sp2-sasm-close-check-rumi-item-20261027-095100-13 重上佇列
- 2026-10-28 collect sp2-sasm-close-check-rumi-item-20261027-095100-13 已回收 secs=253 model=opencode/big-pickle J=459

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/close-check-rumi-item-20261027-095100-1312-sgb-upload-derived-file-needs-handmade-basehash.md | simply-1 | no | evidence: item:16; Synology-git-backend-SPEC.md:75 | deviation: The proposed new FileMap field `baseFrom` for computing a base hash can be replaced by the existing -BaseCommit (SPEC §4: the guard compares against the declared base commit and does not rely on .basehash).
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## 再次發生（2026-10-28，/close-check-rumi）

- 2026-10-28 `/auto-project-run` 第 7 輪（token-saving）發布時，帶了 `-BaseCommit fd60482d -TempWorktree`，`sync-upload-ahead` 仍回 `FAIL Refusing to overwrite asset-maintain/token-saving/STATE.md : no baseline recorded for C:/ClaudeCode/apr-ts-20261028/.../STATE.md`。手動對 30 個本機檔寫 `.basehash`（取 `git archive fd60482d` 副本的 sha256）後才發布成功（commit e69f20aa）。
- 上面 2026-10-27 簡化檢查的答案寫「`-BaseCommit` 可取代 `.basehash`」（SPEC §4，`Synology-git-backend-SPEC.md:75`），與實際行為不符：目前實作在帶 `-BaseCommit` 時仍要求 sidecar。`/project-run` 處理本項時，先確認是實作未照 SPEC §4（修實作，不新增 `baseFrom`），還是 SPEC 描述有誤。

## 2026-10-28 /auto-project-run：併入

本項內容已併入 [todo-sgb-sync-upload-ahead-auto-read-baseline-20261021](../items/todo-sgb-sync-upload-ahead-auto-read-baseline-20261021.md)：衍生檔上傳要手動複製 .basehash（給了 -BaseCommit 仍因缺 sidecar 被拒，偏離 SPEC §4）。
