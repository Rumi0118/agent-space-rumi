---
source: close-check-rumi 收尾（asset-retirement-reference-sweep 發布過程，2026-10-19）
original_date: 2026-10-19
status: todo
---

## `sync-upload-ahead` 不處理行尾：本機 `core.autocrlf=true` 時，上傳的檔案以 CRLF 進 NAS 倉庫，整檔變成差異

**現象**：2026-10-19 發布 agent-framework 的 asset-set 變更時，本機工作 clone 因 `core.autocrlf=true` 把檔案轉成 CRLF，`sync-upload-ahead` 用 scp 原樣上傳，NAS 端 commit `601ca62` 讓 `skills/asset-set/SKILL.md` 顯示 823 行差異（實際只改 13 行）。倉庫的 blob 慣例是 LF（`USER-PROMPT.md` 例外，原本就是 CRLF）。事後靠手動把檔案轉回 LF 再各發一次修正（`04de450`、`bd2cd93`），歷史多了兩個修正 commit。腳本沒有任何警告。

重驗方式：`ssh -p 23231 root@rumi725p.synology.me 'cd /home/jenkins/agent-framework && git show --stat 601ca62 | tail -8'` 仍顯示 `SKILL.md` 數百行差異；以及 `grep -n -i 'crlf\|eol\|line ending' ~/.claude/skills/synology-git-backend/script/synology-git-backend.ps1` 仍找不到 `sync-upload-ahead` 路徑上的行尾檢查。

**為什麼 agent 不能直接處理**：要改的是 `synology-git-backend` 的行為（上傳前比對遠端 blob 的行尾、或在行尾與遠端慣例不同時拒絕或警告）。這是共用治理工具，改它有取捨：自動轉行尾可能破壞刻意使用 CRLF 的檔案（如 `USER-PROMPT.md`），所以要使用者決定是「警告」、「拒絕」還是「自動依遠端現有行尾轉換」。

**建議下一步**：在 `sync-upload-ahead` 的 baseline 預檢階段，對每個既有檔案比較「遠端 blob 是否含 CR」與「本機檔案是否含 CR」，不一致時先拒絕並列出檔案（零副作用，與現有預檢一致）；新檔案沿用同目錄檔案的慣例或警告。先加預檢拒絕，不做自動轉換。

## 2026-10-27 合併進來的 item

2026-10-27 `/auto-project-run` 第 13 輪把同一機制的下列 item 併入本項，已以 merged- 封存：

- [merged-sgb-publish-lf-normalizes-crlf-files-20261022](../archive/merged-sgb-publish-lf-normalizes-crlf-files-20261022.md)
- [merged-queue-py-run-all-line-endings-flipped](../archive/merged-queue-py-run-all-line-endings-flipped.md)

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sync-upload-ahead-eol-20261019.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-sync-upload-ahead-eol | `delegate/ts-cls-sasm-sync-upload-ahead-eol/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-sync-upload-ahead-eol executor=mac-mini reason=same failure: [C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp3-sasm-sync-upload-ahead-eol-20261019 | `delegate/sp3-sasm-sync-upload-ahead-eol-20261019/out/split.tsv` | 待回收 |

## 2026-10-27 使用者裁示

2026-10-27 `/auto-project-run` 第 13 輪步驟 4：同輪對同類裁示題，使用者回答「依照 SPEC 處理」，並指示「不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩」「遇到缺口先自己走現成的工具，不把工作轉給使用者」。本項原寫「需使用者裁示」的下一步，改由 `/project-run` 依 `Synology-git-backend-SPEC.md` 與本專案核心文件自行決定，不再回頭問使用者。

## State Tracker

- 本地佇列：已回收 0、待回收 1、BLOCKED 1、取消 0；下一步：處理 BLOCKED

## Session Log

- 2026-10-28 collect ts-cls-sasm-sync-upload-ahead-eol BLOCKED secs=233 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 /auto-project-run 步驟 4：上佇列 sp3-sasm-sync-upload-ahead-eol-20261019

## 合併（2026-10-28，/auto-project-run 第 15 輪）

以下 item 與本項為同一機制缺口，修好本項就一起解決，併入本項處理：

- [merged-aw-local-clone-autocrlf-pushes-crlf-into-lf-files](../archive/merged-aw-local-clone-autocrlf-pushes-crlf-into-lf-files.md)：agent-workspace 本機 clone autocrlf 把 CRLF 推進 LF 檔：sync-upload-ahead 比對上游 blob 行尾，拒絕或正規化
- [merged-backlog-backend-roundtrip-breaks-newline](../archive/merged-backlog-backend-roundtrip-breaks-newline.md)：backend 讀改寫來回破壞換行：同一行尾比對處理，不另開 read-edit-write 動作

## 2026-10-28 /auto-project-run 合併

下列 item 與本項可一起處理，已併入本項（原 item 封存為 `merged-`）：
- [todo-upload-ahead-squash-messages-and-lone-cr-20261016](../archive/merged-upload-ahead-squash-messages-and-lone-cr-20261016.md)：孤立 CR 被轉成空行（synology-agent-script.ps1:985）；commit 訊息保留部分已在程式碼內（:994,1001）但無驗收
- [close-check-rumi-item-20261028-153500-c4e1-git-sync-upload-ahead-strips-cr-rewrites-crlf-files](../archive/merged-close-check-rumi-item-20261028-153500-c4e1-git-sync-upload-ahead-strips-cr-rewrites-crlf-files.md)：git-sync-upload-ahead 上傳前去掉 CR，CRLF 檔整檔改寫

## 2026-10-28 /auto-project-run 簡化檢查（simply-check）

simply-1 | no | evidence: items/todo-sync-upload-ahead-eol-20261019.md:13, :34 | deviation: The line 13 limit that the user must choose between warn, reject and auto-convert is replaced by the 2026-10-27 ruling at line 34, so it can be deleted.

## 2026-10-29 再現（/auto-project-run agent-workspace-maintain review 發布）

本機 commit `41f465a0` 經 `git-sync-upload-ahead` 發布為 agent-workspace `e98dd454` 後，兩檔與本機 blob 不同：

- `asset-maintain/agent-workspace-maintain/items/todo-01intro-install-update-repair-triad/item.md`：整檔行尾改變（`--ignore-cr-at-eol` 下無差異）。
- `asset-maintain/agent-workspace-maintain/items/todo-framework-lifecycle-selftest-baseline-reds-20261029/item.md`：第 822 行 gate 紀錄裡的字面 CR（`tr -cd "<CR>"`）變成真正換行，該行斷成兩行；這是他 session 的 gate 輸出，內容實際被改動。未再上傳修正（同一路徑會再改一次）。

重驗：`git -C C:/ClaudeCode/agent-workspace diff --ignore-cr-at-eol --stat 41f465a0 e98dd454 -- asset-maintain/agent-workspace-maintain`（本機分支 `backup/pre-sync-20261029-apr` 保留 `41f465a0`）。

## 2026-11-01 再次發生（/auto-project-run token-saving review 發布）

- 現象：用 `synology-git-backend.ps1 -Action sync-upload-ahead -TempWorktree -BaseCommit <sha>` 發布 agent-workspace 時，FileMap 的 `local` 指向本機 `core.autocrlf=true` worktree 的工作目錄檔，83 個 LF 檔（含 bash 的 `check.sh`）以 CRLF 進 upstream，commit `3607e1e5`。
- 修復：從 commit 用 `git show HEAD:<path>` 匯出 LF blob 到暫存目錄，FileMap 改指向它們，以 `-BaseCommit 3607e1e5` 重傳，得 `1dd711f9`；`verify-published` OK、tree 與本機 commit 一致。
- 固定動作（不需 LLM）：「給定 base..HEAD，產出 FileMap（指向 `git show` 匯出的 blob）＋ DeletePaths」是可腳本化的一步；本項修 `sync-upload-ahead` 時可一併提供（例如 local 為 clone 內追蹤檔時直接取 HEAD blob），或作為 wrapper 的前置 action。

## 合併（2026-11-27，/auto-project-run review-3）

- merged：併入 [todo-publish-helper-sync-upload-ahead-lf-normalize-20261030](../items/todo-publish-helper-sync-upload-ahead-lf-normalize-20261030.md)；理由：同一個發布 helper 要處理的 EOL 正規化與重讀 baseline。
