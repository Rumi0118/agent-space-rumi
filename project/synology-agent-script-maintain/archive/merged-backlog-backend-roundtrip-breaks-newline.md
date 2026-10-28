---
source: STATE.md
source_heading: "待辦 (sub-item: lines 344-358)"
original_date: n/a
status: todo
---

- [ ] **backend read → 編輯 → write 的往返會破壞換行，必須以 binary 方式處理**

  2026-08-30 實際事故一次：`TODO.md` 在 repo 內是 **CRLF**，用 Python 讀成文字再以
  `newline="\n"` 寫回，整份被轉成 LF。commit 表面 **+520 / -490**，實際內容只有 **+30 / -0**——
  980 行是換行雜訊，把 6 行真東西埋在裡面。事後另推一筆修回，history 留下「弄髒又擦掉」一組。

  這條 repo **兩種換行都有**（1153 LF / 317 CRLF），所以不能假設任一種。同一輪裡
  `TODO.md` 是 CRLF、`STATE.md` 是 LF，混在同一次編輯就會踩到。

  **正確做法**：以 bytes 讀取、偵測 `b"\r\n"` 決定 `nl`，全程用該 `nl` 組裝、再以 bytes 寫回；
  不要用文字模式的 universal newlines。Write 工具產出的是 LF，寫既有 CRLF 檔前要先轉換。

  **修法**：把「讀 → 編輯 → 寫」包成 backend 或 synology-git-tools 的一個動作，由它保換行，
  呼叫端只提供編輯邏輯。**判斷完成的方法**：對一個 CRLF 檔與一個 LF 檔各跑一次編輯，
  `git show --numstat` 與 `--numstat --ignore-all-space` 兩者結果必須相同。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-backlog-backend-roundtrip-breaks-newline.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-backlog-backend-roundtrip-breaks-newline | `delegate/ts-cls-sasm-backlog-backend-roundtrip-breaks-newline/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-backlog-backend-roundtrip-breaks-newline executor=mac-mini reason=same failure: [C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp-sasm-backlog-backend-roundtrip-breaks-newline | `delegate/sp-sasm-backlog-backend-roundtrip-breaks-newline/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp-sasm-backlog-backend-roundtrip-breaks-newline executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |

2026-10-27 第 14 輪：ts-cls-sasm-backlog-backend-roundtrip-breaks-newline BLOCKED，依 Stuck 把失敗原因寫進 task.md，改用 Split 格式以新 id 重上佇列。

## State Tracker

- 本地佇列：已回收 0、待回收 0、BLOCKED 2、取消 0；下一步：處理 BLOCKED

## Session Log

- 2026-10-27 collect ts-cls-sasm-backlog-backend-roundtrip-breaks-newline BLOCKED secs=198 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 collect sp-sasm-backlog-backend-roundtrip-breaks-newline BLOCKED secs=173 model=ollama/qwen3.5-9b-16k J=0

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-backlog-backend-roundtrip-breaks-newline.md | simply-1 | no | evidence: item:20; STATE.md:228; Synology-git-backend-SPEC.md:13 | deviation: The proposed new read-edit-write action in the backend or the retired synology-git-tools duplicates the open todo-sync-upload-ahead-eol item that the other EOL items were already merged into, and SPEC §2.1 forbids parallel wrappers.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## 封存（2026-10-28，/auto-project-run 第 15 輪）

併入 [todo-sync-upload-ahead-eol-20261019](../items/todo-sync-upload-ahead-eol-20261019.md)：backend 讀改寫來回破壞換行：同一行尾比對處理，不另開 read-edit-write 動作。
