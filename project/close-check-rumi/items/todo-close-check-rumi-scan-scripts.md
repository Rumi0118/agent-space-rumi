# /close-check-rumi 收尾掃描做成唯讀腳本（四個 repo 三層狀態＋本機殘留）

**狀態**：待辦
**記錄日期**：2026-10-19
**來源**：使用者要求（`USER-PROMPT.md` 2026-10-19「/close-check-rumi 也一樣規劃：哪些改用腳本、哪些改用本地 AI」）
**相關**：[todo-close-check-rumi-reverify-script](/home/jenkins/agent-workspace/asset-maintain/token-saving/archive/done-close-check-rumi-reverify-script.md)、[todo-close-check-rumi-reverify-local-ai-convert](/home/jenkins/agent-workspace/asset-maintain/token-saving/archive/dropped-close-check-rumi-reverify-local-ai-convert.md)

## 現象

`/close-check-rumi`（agent-space-rumi `commands/close-check-rumi.md`）每次執行，Claude 都逐一下 git／ssh 指令來確認狀態：

- **步驟 2**：四個 repo（agent-framework、agent-knowledge、agent-workspace、agent-space-rumi），每個要看三層 HEAD（本機 clone／NAS working tree／上游），再逐檔判斷 NAS 端的未提交異動是誰的。
- **步驟 1 Intent 3／4**：找本機殘留（`C:\ClaudeCode\tmp` 底下的目錄、scratchpad 大檔、背景程序），並確認內容是否已到 NAS。

這些規則在 command 裡都已寫成固定判準，不需要判斷：

- 近期 mtime 的檔案，視為他人 WIP
- 本機純落後，就 ff
- DIVERGED 時先建備份分支再對齊

結果每輪都要花幾十個工具呼叫，產生的待辦也大量重複。close-check-rumi 專案 43 個待辦中有 20 個是同一類（synocam watchdog WIP 跳過、本機 clone DIVERGED 已備份），每次都由 Claude 手寫。

## 要做的事

1. **repo 狀態腳本（唯讀）**：對四個 repo 輸出一張表，內容包括：
   - 每層的 HEAD，以及 ahead／behind
   - `git status` 每個檔案的 mtime、最近一次相關 commit
   - 依 command 步驟 2 判準給出的分類：可 commit／他人 WIP／未追蹤雜訊
   - 建議動作：ff／建備份分支加對齊／跳過並記待辦

   能沿用 `synology-agent-script` 的 `git-sync-status` 就沿用，不要重寫。
2. **本機殘留腳本（唯讀）**：列出以下內容的路徑、大小、mtime：
   - `C:\ClaudeCode\tmp` 底下的目錄
   - `C:\ClaudeCode\tmp\.trash\`
   - scratchpad 中超過 10 MB 的檔案

   另外比對 NAS 對應位置是否已有同雜湊的內容；有給 NAS 對應路徑才比對，沒有就標「未知」。
3. **待辦草稿**：把「他人 WIP 跳過」、「DIVERGED 已備份」這兩類重複待辦做成範本，由腳本填入檔案清單、mtime、備份分支名，產出三段式草稿。Claude 只需審草稿，不再每次手寫。
4. 把三支腳本接進 `commands/close-check-rumi.md` 步驟 1、2、5：
   - 先跑腳本，讀表
   - 會改動 git 或檔案的動作（commit、ff、建備份分支、刪除、`archive-move`）仍由 Claude 依表執行

## 限制

- 腳本只讀，不 commit、不 push、不刪檔。會改動的動作留給 Claude，避免規則寫錯造成不可逆的後果。
- 語言：Python 3 標準函式庫，純 ASCII；本機 Windows（python 3.12）要能跑；呼叫 ssh 時沿用既有連線參數。
- 落點：agent-space-rumi `skill/close-check-rumi-scan/`，腳本放在 `script/`、測試放在 `tests/`；manifest 加 `type: skill` 項目。最小 asset-set 外殼由呼叫端用 `/asset-set` 建。
- 腳本由 `/local-item` 上佇列交給本地／免費模型寫，三支各是一個任務：
  - 輸入用假資料：一份錄下來的 `git status`／`git log` 輸出、一份假目錄清單，不碰真實 repo。
  - check.sh 用預期分類逐列比對。
  - check.sh 和假資料依 SPEC 3.2「切」由本地執行端寫，附對的樣本和錯的樣本，Claude 檢查。

## Done criteria

- 三支腳本都經 `/local-item` 上佇列產出，並由操作端回收時重跑 `check.sh` 通過。
- 對四個真實 repo 跑 repo 狀態腳本。分類結果要和 Claude 依 command 規則人工判斷的結果一致，抽查最少 1 個有他人 WIP 的 repo。
- 對真實本機跑本機殘留腳本，列出的 tmp 目錄數與 `ls` 一致。
- `commands/close-check-rumi.md` 已改成先跑腳本，agent-space-rumi 已發布；`/space-verify` 顯示 OK。
- Session Log 記錄：成品、驗收結果、失敗原因、重試次數、Claude 端用量。另外比較一次改版前後的工具呼叫數或 context 增量。

## State Tracker

- 目前階段：待辦，尚未開始。
- 2026-10-23：第二階段回收 8 個 PASS、1 個 BLOCKED（已交回重寫）；佇列上待回收：`ts-cut-ccr-10b`、`ts-ccr-1`、`ts-ccr-2`、`ts-ccr-3`、`ts-ccr-4`、`ts-ccr-6`、`ts-ccr-7`、`ts-ccr-8`、`ts-ccr-9`。回收前不要自行製作。
- 2026-10-24：回收 `ts-ccr-1`、`2`、`3`、`4`、`6`（產物在 `delegate/<id>/out/`）；`ts-cut-ccr-10b` 已重切 `ts-cut-ccr-10c`；佇列上待回收：`ts-cut-ccr-10c`、`ts-ccr-7`（處理中）、`ts-ccr-8`、`ts-ccr-9`。回收前不要自行製作。
- 2026-10-25：已回收 `ts-ccr-7`、`ts-ccr-8`、`ts-ccr-9`。佇列上待回收：`ts-cut-ccr-10c`。 回收前不要自行製作。
- 2026-10-25（第 2 輪）：佇列上待回收：`ts-ccr-10`。 回收前不要自行製作。
- 本地佇列：已回收 18、待回收 0、BLOCKED 2、取消 0；下一步：處理 BLOCKED

## Session Log

- 2026-10-19：開項。/close-check-rumi 共拆成三項：本項是收尾掃描腳本，另外兩項是步驟 5 重驗腳本、本地 AI 轉換舊重驗方式。步驟 3、4、6 已經有腳本，這次不動。步驟 1 Intent 1、2、`/wiki-save`、步驟 7 回報都需要判斷，而且對話本來就在 Claude 的上下文裡，交給本地 AI 也省不到 token，所以維持由 Claude 做。
- 2026-10-23（/auto-project-run 步驟 4）：回收 `ts-cls-close-check-rumi-scan-scripts` PASS 108 秒 opencode/big-pickle J 1888；上佇列 9 個 `ts-cut-ccr-*`。
- 2026-10-23（/auto-project-run 步驟 4 回收）：回收 `ts-cut-ccr-1` PASS（secs=87，model=opencode/big-pickle，J=3464）、`ts-cut-ccr-2` PASS（secs=130，model=opencode/big-pickle，J=3020）、`ts-cut-ccr-3` PASS（secs=69，model=opencode/big-pickle，J=2870）、`ts-cut-ccr-4` PASS（secs=53，model=opencode/big-pickle，J=2563）、`ts-cut-ccr-6` PASS（secs=108，model=opencode/big-pickle，J=3049）、`ts-cut-ccr-7` PASS（secs=71，model=opencode/big-pickle，J=2419）、`ts-cut-ccr-8` PASS（secs=280，model=opencode/big-pickle，J=2359）、`ts-cut-ccr-9` PASS（secs=105，model=opencode/big-pickle，J=2889）；本機重跑各 task 的 check.sh 皆 rc=0（含組出的 task 空產物不過、ref 過、bad 不過）；組出 `ts-ccr-1`、`ts-ccr-2`、`ts-ccr-3`、`ts-ccr-4`、`ts-ccr-6`、`ts-ccr-7`、`ts-ccr-8`、`ts-ccr-9`，Claude 逐一讀過接受，`prl.sh lint` LINT PASS，已上佇列；`ts-cut-ccr-10` BLOCKED（secs=1569，model=ollama/qwen3.5-9b-16k，J=0）：三輪都在執行端失敗（big-pickle 90 秒無輸出、space-bunny／cat-jam exit 1），沒有產物，task 本身未被證明有錯。失敗原因加進 task.md，以 `ts-cut-ccr-10b` 交回本地 AI 重寫（空產物 rc=1，LINT PASS），已上佇列。本輪 J 合計 22633。
- 2026-10-24（/auto-project-run 步驟 4 回收）：`ts-ccr-1` PASS（secs=661，J=325）、`ts-ccr-2`（181，J=519）、`ts-ccr-3`（302，J=238）、`ts-ccr-4`（247，J=145）、`ts-ccr-6`（257，J=351），model 皆 ollama/qwen3.5-9b-16k。本機（Windows）重跑：`ts-ccr-1`、`ts-ccr-6` 直接 rc=0；`ts-ccr-2`、`3`、`4` 直接跑 rc=1，原因是 Windows python3 輸出 CRLF、check.sh 以整串字串比對，把 python3 輸出的 `\r` 去掉後 rc=0（產物與 check.sh 都未改），記入 [todo-local-acceptance-mechanism](/home/jenkins/agent-workspace/asset-maintain/token-saving/items/todo-local-acceptance-mechanism.md)。`ts-cut-ccr-10b` BLOCKED（免費模型三輪都不可用（space-bunny／cat-jam exit 1、big-pickle stall／timeout），全落到 9b），重切為 `ts-cut-ccr-10c`（重切）。本輪 J 合計 1578。
- 2026-10-25（/auto-project-run 步驟 4 回收）：回收 `ts-ccr-7` PASS（secs=217，J=179，CRLF）、`ts-ccr-8` PASS（secs=118，J=153，CRLF）、`ts-ccr-9` PASS（secs=194，J=426），model 皆 ollama/qwen3.5-9b-16k，本機重跑 check.sh rc=0，產物放到 `delegate/<id>/out/`（標 CRLF／UTF-8 的 task 在 Windows 直接跑 rc=1，原因是 python3 輸出 CRLF 或 cp950 編碼；以去 `\r`、`PYTHONUTF8=1` 重跑 rc=0，產物與 check.sh 未改，屬 [todo-local-acceptance-mechanism](/home/jenkins/agent-workspace/asset-maintain/token-saving/items/todo-local-acceptance-mechanism.md) 已記的缺口）。本輪 J 合計 758。
- 2026-10-25（/auto-project-run 第 2 輪步驟 4 回收）：回收 `ts-cut-ccr-10c` PASS（secs=2215，J=2648），本機重跑 check.sh rc=0；內層 task `ts-ccr-10` 組好後 LINT PASS、ref rc=0、bad rc=1，已上佇列。
- 2026-10-27 collect ts-ccr-10 已回收 secs=30 model=opencode/big-pickle J=515

## 本地佇列

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-workspace/asset-maintain/token-saving/items/todo-close-check-rumi-scan-scripts.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cut-ccr-1 | `delegate/ts-cut-ccr-1/out/` | 已回收 |
| ts-cut-ccr-2 | `delegate/ts-cut-ccr-2/out/` | 已回收 |
| ts-cut-ccr-3 | `delegate/ts-cut-ccr-3/out/` | 已回收 |
| ts-cut-ccr-4 | `delegate/ts-cut-ccr-4/out/` | 已回收 |
| ts-cut-ccr-6 | `delegate/ts-cut-ccr-6/out/` | 已回收 |
| ts-cut-ccr-7 | `delegate/ts-cut-ccr-7/out/` | 已回收 |
| ts-cut-ccr-8 | `delegate/ts-cut-ccr-8/out/` | 已回收 |
| ts-cut-ccr-9 | `delegate/ts-cut-ccr-9/out/` | 已回收 |
| ts-cut-ccr-10 | `delegate/ts-cut-ccr-10/out/` | BLOCKED（三輪都在執行端失敗（big-pickle 90 秒無輸出、space-bunny／cat-jam exit 1），沒有產物，task 本身未被證明有錯；改由 ts-cut-ccr-10b 重寫） |
| ts-cut-ccr-10b | `delegate/ts-cut-ccr-10b/out/` | BLOCKED（[C3] 缺 `# [C5]`、[C5] ref 的 skipped WIP mtime 不是 N/A；改由 ts-cut-ccr-10c 重寫，重切） |
| ts-ccr-1 | `delegate/ts-ccr-1/out/` | 已回收 |
| ts-ccr-2 | `delegate/ts-ccr-2/out/` | 已回收 |
| ts-ccr-3 | `delegate/ts-ccr-3/out/` | 已回收 |
| ts-ccr-4 | `delegate/ts-ccr-4/out/` | 已回收 |
| ts-ccr-6 | `delegate/ts-ccr-6/out/` | 已回收 |
| ts-ccr-7 | `delegate/ts-ccr-7/out/` | 已回收 |
| ts-ccr-8 | `delegate/ts-ccr-8/out/` | 已回收 |
| ts-ccr-9 | `delegate/ts-ccr-9/out/` | 已回收 |
| ts-cut-ccr-10c | `delegate/ts-cut-ccr-10c/out/` | 已回收 |
| ts-ccr-10 | `delegate/ts-ccr-10/out/` | 已回收 |

## 2026-10-23 分列逐列對照（/auto-project-run 步驟 4）

- 以 [todo-auto-project-run-local-ai-item-digest](../../space-install/items/todo-auto-project-run-local-ai-item-digest.md) 的「第一階段檢查」為準（2026-10-23 使用者裁示），本段是 /auto-project-run 另一份逐列結果，只作對照；已上佇列的 `ts-cut-*` 依本段的接受列切出。
- 回收：`ts-cls-close-check-rumi-scan-scripts` PASS，108 秒，opencode/big-pickle，J 1888。操作端重跑 check.sh rc=0，產物在 `delegate/ts-cls-close-check-rumi-scan-scripts/out/classify.tsv`。
- Claude 逐列對照原文檢查：
  - 接受：1、2、4、6、7、8、9；10 與 11 合成一個 task（`ts-cut-ccr-10`）。
  - 分錯：第 3 列分類依的是 command 步驟 2 的固定判準（mtime、路徑），沒有判斷，由 script 做；已改成 script 切。
  - 不另切：15（check.sh 逐列比對）已含在每個切出 task 自帶的 check.sh 裡。
  - 5 為「Claude」、12～14 為 「Claude」，正確。
- 已上佇列：`ts-cut-ccr-1`、`ts-cut-ccr-2`、`ts-cut-ccr-3`、`ts-cut-ccr-4`、`ts-cut-ccr-6`、`ts-cut-ccr-7`、`ts-cut-ccr-8`、`ts-cut-ccr-9`、`ts-cut-ccr-10`（見 `## 本地佇列`）。第二階段：每個被接受的列上一個本地 AI task（`ts-cut-<簡稱>-<列號>`），寫出 task 目錄（task.md 的主要段落、check.sh、假資料、參考實作、錯誤實作）；該 task 的 check.sh 驗證組好的 task 對空產物 rc≠0、套參考實作 rc=0、套錯誤實作 rc≠0。回收後 Claude 再跑 `prl.sh lint` 確認 LINT PASS，通過才把產出的 task `add` 上佇列。範本在 `delegate/_tools/cut-task/`。43 個 task 上佇列前都跑過 `prl.sh lint`，全部 LINT PASS。

## 2026-10-24 對應機制（/auto-project-run 步驟 3）

- 2026-10-24（/auto-project-run 步驟 3）：本項佇列 task 反覆 BLOCKED 是兩個機制缺口的症狀：[todo-free-models-unusable-fallback-all-to-9b](/home/jenkins/agent-workspace/asset-maintain/token-saving/items/todo-free-models-unusable-fallback-all-to-9b.md)（免費模型不可用，全部落到 9b）、[todo-local-classify-precision-9b](/home/jenkins/agent-workspace/asset-maintain/token-saving/items/todo-local-classify-precision-9b.md)（9b 產出只過格式不過語意）。本項照常留在待辦。

## simply-check（2026-10-28，第 8 輪 /auto-project-run 步驟 1）

simply-1 | no | evidence: items/todo-close-check-rumi-scan-scripts.md:35, :46, :63, :68 vs :94-105 | deviation: Three limits have no SPEC section or user ruling behind them: "語言：Python 3 標準函式庫，純 ASCII" (line 46), the "scratchpad 中超過 10 MB" threshold (line 35) and "抽查最少 1 個" (line 56). The State Tracker is also stale: line 63 says "尚未開始", and line 68 says "BLOCKED 2；下一步：處理 BLOCKED" although both BLOCKED tasks were already replaced and collected (10c, ts-ccr-10).

依 simply-check「Fixing a no」交由本 item 的 /project-run 處理：刪掉沒有出處的限制，或把使用者原話補進 USER-PROMPT.md，不新增機制補償。

## simply-check（2026-10-28，第 9 輪 /auto-project-run 步驟 1）

simply-1 | no | evidence: items/todo-close-check-rumi-scan-scripts.md:35, :46, :56, :59, :63, :68 vs :94-105 | deviation: Four limits are still there with no SPEC section or user ruling behind them: "語言：Python 3 標準函式庫，純 ASCII" (line 46), the "scratchpad 中超過 10 MB" threshold (line 35), "抽查最少 1 個" (line 56) and "比較一次改版前後的工具呼叫數或 context 增量" (line 59). The State Tracker is also stale: line 63 says "尚未開始", and line 68 says "BLOCKED 2；下一步：處理 BLOCKED" although both BLOCKED tasks were replaced and their replacements collected (10c, ts-ccr-10).

依 simply-check「Fixing a no」交由本 item 的 /project-run 處理：刪掉沒有出處的限制，或把使用者原話補進 USER-PROMPT.md，不新增機制補償。

## 2026-10-29 自 token-saving 移入（/auto-project-run 負責範圍檢查）

- 原專案：`/home/jenkins/agent-workspace/asset-maintain/token-saving`（原路徑 `items/todo-close-check-rumi-scan-scripts.md`）。
- 判定依據：本項要改的是 agent-space-rumi `commands/close-check-rumi.md`（步驟 1、2 改呼叫腳本）與 `skill/close-check-rumi-scan/`；close-check-rumi `README.md`「範圍」第一條為「`commands/close-check-rumi.md` 本身的規則調整、待驗證項目」，不在 token-saving 範圍。
- 使用者 2026-10-29 回答原文：「close-check-rumi 專案（建議）」。
- 移往：`/home/jenkins/agent-space-rumi/project/close-check-rumi/items/`（檔名不變）。可與 space-install 的 `todo-close-check-verify-one-shot-script-20261019.md` 一起看。
- 檔內原本的相對連結已改成 token-saving 的 NAS 絕對路徑。本項 18 個 task 已回收、沒有待回收；片段產物在 `/home/jenkins/agent-workspace/asset-maintain/token-saving/delegate/ts-ccr-1..10/out/`，尚未組裝。
