# todo：固化「從遠端取一份完整專案新副本」與「baseline 不符時重讀再推」兩個固定動作（2026-10-22）

## 現象
token-saving-check（2026-10-22 兩輪）每輪都要把 NAS 專案完整抓成新的暫存副本，全程用 synology-git-backend.ps1 的 list 加逐檔 read 手寫迴圈組成，反覆踩到同樣的坑：
- list 輸出每行帶 CR，不用 tr -d 去掉 CR，檔名就對不上，部分檔案抓不到。
- 迴圈裡呼叫 powershell 會吃掉迴圈的 stdin，只處理第一個檔案；要改用 fd 3 並加 </dev/null。
- 完整副本約 3 分鐘，要放背景；半套副本會讓檢查誤報 MISMATCH（缺 archive/TASK-FORMAT.md）。
- push-files 遇 baseline hash 不符被擋，強制旗標會被 hook 擋下；實際做法是重新 read 遠端版本到本地路徑、補回自己的改動、再正常推。每次都手動重做。

```reverify
manual: 固化後在 synology-git-backend 或 synology-agent-script 找到 fetch-tree、rebaseline 之類的 verb 才算解決；目前只能人工確認該 skill 的 action 清單
```

## 為什麼 agent 不能直接處理
close-session-check 規定「加入待辦」與「動手固化」是兩件事；verb 要放在 synology-git-backend 還是 synology-agent-script、強制旗標的授權邊界、是否允許自動重讀後覆蓋，需使用者裁示。

## 建議下一步
1. 新增 fetch-tree：給 repo 與子目錄，在背景一次抓完整目錄到指定空目錄，處理 CR、不吃 stdin，結束時輸出檔數與總雜湊供核對。
2. 新增 rebaseline：baseline 不符時重讀遠端到本地、列出與本地差異讓呼叫端決定，不使用強制旗標。
3. 參考：agent-workspace asset-maintain/token-saving/items/todo-token-saving-slides.md 的 Session Log。

## 追加（2026-10-24，/close-check-rumi 步驟 1 Intent 2）

- 再次發生：2026-10-23 token-saving digest item 的 `/token-saving-check` 重跑，fresh copy 用 synology-git-backend `read` 逐檔取回 139 個檔案（每檔一次 SSH），耗時長；使用者指正「是不是你的做法太直接暴力」。
- 本次確認的較省做法：在 NAS 端一次打包（例如 `git -C <repo> archive origin/master <subdir> | gzip`，或 `tar czf - <subdir>`），一次 SSH 串流回本機解到空目錄，再對檔數與 commit sha 核對。不需要逐檔 read，也不碰 CR／stdin 問題。
- 建議下一步第 1 點的 fetch-tree 以此實作：一次打包取回，輸出檔數、來源 commit sha。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-fresh-project-copy-fetch-and-baseline-reread-20261022.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-fresh-project-copy-fetch-and-baseline-re | `delegate/ts-cls-sasm-fresh-project-copy-fetch-and-baseline-re/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-fresh-project-copy-fetch-and-baseline-re executor=mac-mini reason=same failure: [C2] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp-sasm-fresh-project-copy-fetch-and-baseline-re | `delegate/sp-sasm-fresh-project-copy-fetch-and-baseline-re/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp-sasm-fresh-project-copy-fetch-and-baseline-re executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp2-sasm-fresh-project-copy-fetch-and-baseline-re | `delegate/sp2-sasm-fresh-project-copy-fetch-and-baseline-re/out/split.tsv` | 已回收 |

2026-10-27 第 14 輪：ts-cls-sasm-fresh-project-copy-fetch-and-baseline-re BLOCKED，依 Stuck 把失敗原因寫進 task.md，改用 Split 格式以新 id 重上佇列。

## 2026-10-27 使用者裁示

2026-10-27 `/auto-project-run` 第 13 輪步驟 4：同輪對同類裁示題，使用者回答「依照 SPEC 處理」，並指示「不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩」「遇到缺口先自己走現成的工具，不把工作轉給使用者」。本項原寫「需使用者裁示」的下一步，改由 `/project-run` 依 `Synology-git-backend-SPEC.md` 與本專案核心文件自行決定，不再回頭問使用者。

## State Tracker

- 本地佇列：已回收 1、待回收 0、BLOCKED 2、取消 0；下一步：處理 BLOCKED

## Session Log

- 2026-10-27 collect ts-cls-sasm-fresh-project-copy-fetch-and-baseline-re BLOCKED secs=182 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 collect sp-sasm-fresh-project-copy-fetch-and-baseline-re BLOCKED secs=147 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 /auto-project-run 第 15 輪：sp-sasm-fresh-project-copy-fetch-and-baseline-re BLOCKED（[C4] 連兩輪 piece 非逐字或超出 6–120 字），加失敗原因與 input/lines.txt 後以 sp2-sasm-fresh-project-copy-fetch-and-baseline-re 重上佇列
- 2026-10-28 collect sp2-sasm-fresh-project-copy-fetch-and-baseline-re 已回收 secs=100 model=opencode/big-pickle J=956
- 2026-10-28 /auto-project-run 步驟 4：review sp2-sasm-fresh-project-copy-fetch-and-baseline-re：2 列接受（Claude），不切

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-fresh-project-copy-fetch-and-baseline-reread-20261022.md | simply-1 | no | evidence: items/todo-fresh-project-copy-fetch-and-baseline-reread-20261022.md:15, :19, :38; SPEC §4 upload guard | deviation: The existing `read -Ref` / `-BaseCommit` upload guard can do what the proposed rebaseline verb does, and the line 38 ruling replaces the line 15 limit that waits for a user ruling.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## 合併（2026-10-28，/auto-project-run 第 15 輪）

以下 item 與本項為同一機制缺口，修好本項就一起解決，併入本項處理：

- [merged-nas-project-consistency-check-wrapper-20261009](../archive/merged-nas-project-consistency-check-wrapper-20261009.md)：NAS 專案一致性檢查入口：與 fresh project copy 的取回專案副本／重讀基準同一條路，一致性檢查在取回的副本上跑

## 追記（2026-10-28，close-check-rumi Intent 2）：baseline 過期後的三方合併又手做一次

- `/auto-project-run` 第 15 輪發布 `STATE.md` 時遇到 `UPLOAD_BASE_STALE`（另一個 session 的 f4b383d 新增了 README 索引列與一個新 item）。處理方式與本 item「rebaseline」所述相同、全程手動：重讀遠端 `STATE.md`，用 `git merge-file -p 我的版本 基準 遠端版本` 三方合併，保留自己的標題、重算各表項數，並補回合併時掉的 `archive/README.md` 列，再以 f4b383d 當 `-BaseCommit` 重發。
- 同一輪 agent-workspace 發布遇 `LOCK_TIMEOUT`（鎖由 10401-DT-010 持有），加 `-LockTimeoutSec 400` 重跑才成功。
- 純文字表格檔（如 `STATE.md`）的合併衝突仍須人判斷，故 rebaseline 只負責「重讀遠端、列出差異」這個固定部分，合併結果仍由呼叫端確認。

## 2026-10-28 /auto-project-run 簡化檢查（simply-check）

simply-1 | no | evidence: items/todo-fresh-project-copy-fetch-and-baseline-reread-20261022.md:15, :19, :42, :74; SPEC §4 | deviation: The existing `-BaseCommit` guard already rejects and prints the upstream changes, and `read -Ref` can re-read, so the proposed `rebaseline` verb can be replaced. The line 15 limit that waits for a user ruling is replaced by the line 42 ruling.

## 2026-10-29 /auto-project-run 合併

下列 item 與本項可一起處理，已併入本項（原 item 封存為 `merged-`）：
- [todo-snapshot-edit-publish-helper-20261028](../archive/merged-snapshot-edit-publish-helper-20261028.md)：沒有本機 clone 時「取快照→改→發布」的 helper（打包、orig diff、filemap、刪除清單）；其中 BASELINE_REFUSED→-Force 一步已由 v2.26.0 解決，不再需要

## 追加（2026-10-29，/close-check-rumi 步驟 1 Intent 2）

- 再次發生：project-running-maintain 的 `/auto-project-run` review 整輪在本機快照 `C:\tmp\prm1029\asset-maintain`（另做 `git init` 只為追差異）上改檔，發布 4 次，每次都手寫同一串：`git status --porcelain -uall` → Python 組 FileMap JSON（local／remote 對應）→ 寫 MessageFile → `sync-upload-ahead -TempWorktree -BaseCommit <上次 commit>` → `verify-published` → 快照 commit。單次 27～143 個檔案。
- 固化方向同建議下一步：給快照目錄與遠端子目錄，自動依差異產 FileMap／DeletePaths、帶上次發布的 commit 當 BaseCommit，發布後自動 verify-published 並把快照標為已發布。

## 追加（2026-11-09，/close-check-rumi 步驟 1 Intent 2）

- 第三次發生：agent-workspace `asset-maintain/token-saving` 的 `/auto-project-run` review（2026-11-03～11-09），在本機快照 `C:\Users\Synology\.claude\tmp\apr-ts-20261103` 用兩份副本（發布前 `cmp24`、修改後 `tip24`）以 Python `filecmp` 比對組 FileMap，另需排除不發布的目錄（22 個超限 cut 目錄）與 `__pycache__`，再 `sync-upload-ahead -TempWorktree -BaseCommit`。同一段腳本手寫十多版（`fm2.json`～`fm24.json`、`mkfm24.py`），最後一次 233 檔，發布 commit `e0364e8d`。
- 本次新增的需求：helper 需支援「排除清單」（不發布的子目錄／檔名樣式），以及「以兩份目錄比對」而非依賴 `git init` 追差異。
- 依 Session 收尾要求只記錄，不動手實作。

## 合併（2026-11-27，/auto-project-run review-3）

- merged：併入 [todo-publish-helper-sync-upload-ahead-lf-normalize-20261030](../items/todo-publish-helper-sync-upload-ahead-lf-normalize-20261030.md)；理由：同一個發布 helper 要處理的 EOL 正規化與重讀 baseline。
