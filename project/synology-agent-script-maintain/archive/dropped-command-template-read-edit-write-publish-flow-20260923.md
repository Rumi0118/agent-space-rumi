---
source: session-20260923
source_heading: "使用者要求：把 read-edit-write-publish 流程記錄成 command 範本"
original_date: 2026-09-23
status: todo
---

- [ ] **把「read → 本機編輯 → write → publish」流程固化成一個 command 範本**：2026-09-23 session（agent-framework `README.md` 責任範圍段落改寫任務）示範了一套完整流程：(1) `synology-git-backend.ps1 -Action read` 把遠端 governed repo 的目標檔案抓到本機暫存路徑，同時側錄一份 `.basehash` baseline；(2) 用 Edit/Write 工具在本機暫存路徑上改內容，跟 git 完全無關；(3) `-Action write -Force` 把改好的內容寫回遠端 working tree（尚未 commit）；(4) `-Action publish -Paths <逐一列出的確切檔名，逗號分隔>` 在遠端主機上做 `git add -- <paths>` → `git commit` → `git pull --rebase origin` → `git push origin`，全程包在一個 remote mutex 鎖裡。這套流程的優點：全程透過 SSH 操作遠端裸 repo，本機不需要 clone；`-Paths` 用確切檔名而非目錄前綴，可以精準只帶自己這次的改動，不會掃到其他 session 同時在改的檔案，也不會被其他 session 干擾（若目錄前綴混進去，`publish` 的 noise-guard 會把每個巢狀檔案都當「範圍外雜訊」拒絕，需要逐一展開成確切檔名——這是本次踩到的既有陷阱，非新發現）。使用者明確要求把這個流程記錄成一個 command，作為以後「修改遠端 governed repo 的檔案並 push」的處理範本，供其他任務重複套用，而不是每次臨時現想。
  - 範本至少要涵蓋：identity 參數（RemoteHost/Port/SshUser/SshKey/RemoteRoot）依目標 repo 決定、read 階段可批次抓多檔、編輯階段純本機操作、write 用 `-Force`（同一輪內 baseline 未過期時）、publish 的 `-Paths` 必須逐一列出確切檔名、commit message 慣例。
  - 這個 command 本身該怎麼落地（走 asset-set 的 `command` class、放在哪個 repo、是否需要對應的 `SKILL.md`/`README.md`/`USER-PROMPT.md` 三件套）尚待裁決，本項目目前只記錄需求與流程範本內容本身，不代表已經建立成 command。
  - **2026-10-05 補充（第二次佐證，`C--ClaudeCode` session，`agent-workspace/asset-maintain/close-step-maintain` 併入 `asset-maintenance` 任務）**：再次完整示範同一套流程，規模較大——單次 `publish` 一併處理 8 份新檔案（5 份 `archive/done-*.md` + 3 份 `items/todo-*.md`）+ `STATE.md` 更新 + 2 份舊檔刪除（`close-step-maintain/README.md`、`close-step-maintain/STATE.md`），`-Paths` 正確逐一列出 10 個確切檔名（含 2 個刪除路徑），一次 publish 成功（commit `407747c`），未重蹈「目錄前綴不遞迴」陷阱。佐證範本本身已足夠涵蓋「多檔案＋刪除混合」這種較複雜的單次 publish 場景，不需額外補充範本內容；尚未落地成 command 這件事本身未變。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-command-template-read-edit-write-publish-flow-20260923.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-command-template-read-edit-write-publish | `delegate/ts-cls-sasm-command-template-read-edit-write-publish/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-command-template-read-edit-write-publish executor=mac-mini reason=same failure: [C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp-sasm-command-template-read-edit-write-publish | `delegate/sp-sasm-command-template-read-edit-write-publish/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp-sasm-command-template-read-edit-write-publish executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp2-sasm-command-template-read-edit-write-publish | `delegate/sp2-sasm-command-template-read-edit-write-publish/out/split.tsv` | 已回收 |

2026-10-27 第 14 輪：ts-cls-sasm-command-template-read-edit-write-publish BLOCKED，依 Stuck 把失敗原因寫進 task.md，改用 Split 格式以新 id 重上佇列。

## 2026-10-27 使用者裁示

2026-10-27 `/auto-project-run` 第 13 輪步驟 4：同輪對同類裁示題，使用者回答「依照 SPEC 處理」，並指示「不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩」「遇到缺口先自己走現成的工具，不把工作轉給使用者」。本項原寫「需使用者裁示」的下一步，改由 `/project-run` 依 `Synology-git-backend-SPEC.md` 與本專案核心文件自行決定，不再回頭問使用者。

## State Tracker

- 本地佇列：已回收 1、待回收 0、BLOCKED 2、取消 0；下一步：處理 BLOCKED

## Session Log

- 2026-10-27 collect ts-cls-sasm-command-template-read-edit-write-publish BLOCKED secs=186 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 collect sp-sasm-command-template-read-edit-write-publish BLOCKED secs=182 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 /auto-project-run 第 15 輪：sp-sasm-command-template-read-edit-write-publish BLOCKED（[C4] 連兩輪 piece 非逐字或超出 6–120 字），加失敗原因與 input/lines.txt 後以 sp2-sasm-command-template-read-edit-write-publish 重上佇列
- 2026-10-28 collect sp2-sasm-command-template-read-edit-write-publish 已回收 secs=37 model=opencode/big-pickle J=695

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-command-template-read-edit-write-publish-flow-20260923.md | simply-1 | no | evidence: items/todo-command-template-read-edit-write-publish-flow-20260923.md:8-9; SPEC §3 EXECUTE, §4 upload guard | deviation: The template's `write -Force` step with a `.basehash` baseline goes against SPEC §3 (no `-Force` as a general fix) and SPEC §4 (every upload must give `-BaseCommit`).
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## 2026-10-28 /auto-project-run：前提已不成立

前提已不成立：範本的 `write -Force`＋`.basehash` 流程已被 SPEC §4 的 `-BaseCommit` 上傳守門（v2.22.0）、SKILL 動作選擇表與 README 的 sync-upload-ahead 做法取代，且 `-Force` 當通用解法違反 SPEC §3。
