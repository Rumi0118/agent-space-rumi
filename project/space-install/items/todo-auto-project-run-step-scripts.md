# /auto-project-run 的機械步驟做成腳本（盤點清單＋封存）

**狀態**：待辦
**記錄日期**：2026-10-19
**來源**：使用者要求（`USER-PROMPT.md` 2026-10-19「/auto-project-run 交給本地 AI 和做成腳本兩件事都做」）
**後續**：[todo-auto-project-run-local-ai-item-digest](todo-auto-project-run-local-ai-item-digest.md) 依賴本項的盤點清單格式

## 現象

`/auto-project-run`（agent-space-rumi `commands/auto-project-run.md`）每次執行都由 Claude 親手做兩件純機械的事：

- 步驟 1 盤點：逐一開啟 `items/` 每一項，確認 prefix、標題、STATE.md 有沒有對應列、文中引用的檔案是否存在。實測各專案 items 加 STATE.md 約 50～200 KB（project-running-maintain items 112 KB、STATE 90 KB；token-saving items 99 KB），換算約 1.2～5 萬 token。
- 步驟 2 封存：把 `todo-` 改名成 `done-`、搬進 `archive/`、把 STATE.md 的列從待辦表搬到已完成表，再改寫指向舊路徑的連結。

這兩件事不需要判斷，結果可以用腳本驗收，卻佔掉主模型的上下文和步驟。

## 要做的事

1. **盤點腳本**：輸入專案根目錄，輸出一張機械清單，每個 item 一列：
   - 路徑、prefix（`todo`／`done`／`contract`／`plan`／`execute`／`qa`／其他）、標題（第一個 `#` 行）、bytes、行數
   - 在 STATE.md 待辦表／已完成表有沒有對應列
   - 文中引用的相對路徑是否存在
   - 文中出現的 commit hash（只列出，不驗）

   另列兩組：
   - STATE.md 指到、但檔案不存在的連結
   - 非 `todo-`／`done-` prefix 的項目（project-run 做到一半）
2. **封存腳本**：輸入專案根目錄、item slug、結案依據一句，依序：
   - 改名成 `done-<slug>`，搬進 `archive/`（資料夾形式整個搬）
   - 把 STATE.md 對應列從待辦表移到已完成表，摘要欄寫日期加結案依據
   - 把 STATE.md 和其他 item 裡指向舊路徑的連結改成新路徑

   封存腳本不做判斷：要封存哪一項、結案依據寫什麼，由呼叫端給。
3. 把兩支腳本接進 `commands/auto-project-run.md` 步驟 1、2：
   - 步驟 1：先跑盤點腳本，只讀清單；需要判斷時才開原文。
   - 步驟 2：用封存腳本搬檔。
   - 一致性檢查（`check-state-items-consistency.ps1`）維持封存前、封存後各跑一次。

## 限制

- 語言：Python 3 標準函式庫，純 ASCII。要能在 NAS（python3 3.11）和 Windows（python 3.12）兩邊執行，不能依賴 git 或網路。
- 落點：agent-space-rumi `skill/auto-project-run/`，腳本放在 `script/`、測試放在 `tests/`；`install/manifest/install-items.json` 加一個 `type: skill` 項目。asset-set 要求的最小外殼（README／SKILL／USER-PROMPT）由呼叫端用 `/asset-set` 建，不交給模型。這是預設落點，規劃時若發現更合適的位置，記在 Session Log。
- 腳本由 `/local-item` 上佇列交給本地／免費模型寫。盤點、封存各算一個任務；每個任務的 `input/` 放一份小型假專案（STATE.md 加幾個 item，含資料夾形式、斷鏈、非 todo prefix），`check.sh` 用預期輸出逐項比對。check.sh 和假專案依 SPEC 3.2「切」由本地執行端寫，附對的樣本和錯的樣本，Claude 檢查。
- `commands/auto-project-run.md` 的修改、manifest 和 asset-set 外殼由呼叫端做，不交給模型。

## Done criteria

- 兩支腳本都經 `/local-item` 上佇列產出，並由操作端回收時重跑 `check.sh` 通過。
- 用真實專案 token-saving 試跑：盤點清單的列數等於 `items/` 底下的項目數；斷鏈清單與 `check-state-items-consistency.ps1` 的 DANGLING 一致。
- 封存腳本在假專案上試跑後，一致性檢查沒有新增 ORPHANED／DANGLING。
- `commands/auto-project-run.md` 步驟 1、2 已改成呼叫腳本，agent-space-rumi 已發布；`/space-verify` 顯示新 skill 項目 OK。
- Session Log 記錄：成品、驗收結果、失敗原因、重試次數、Claude 端用量。

## State Tracker

- 目前階段：待辦，未結案。封存腳本已交付；盤點腳本要的函式都已由本地佇列產出並回收到 `delegate/`（`item_meta.py` 用 `ts-inv-meta2` 版，`md_links.py`、`commit_hashes.py`、`state_links.py`），佇列已收尾。
- 還沒做：bytes／行數、連結存在檢查、斷鏈與非 todo prefix 兩組清單、組裝 main（由 Claude 寫）、放進 agent-space-rumi `skill/auto-project-run/`、接進 `commands/auto-project-run.md` 步驟 1、真實專案試跑。
- 2026-10-23：第二階段回收 4 個 PASS、3 個 BLOCKED（已交回重寫）；佇列上待回收：`ts-cut-stp-1b`、`ts-cut-stp-2b`、`ts-cut-stp-4b`、`ts-stp-10`、`ts-stp-11`、`ts-stp-3`、`ts-stp-5`。回收前不要自行製作。
- 2026-10-24：`ts-cut-stp-1b`／`2b`／`4b` BLOCKED，已重切 `-1c`／`-2c`／`-4c`；佇列上待回收：`ts-cut-stp-1c`、`ts-cut-stp-2c`、`ts-cut-stp-4c`、`ts-stp-10`、`ts-stp-11`、`ts-stp-3`、`ts-stp-5`。回收前不要自行製作。
- 2026-10-25：已回收 `ts-stp-10`、`ts-stp-3`、`ts-stp-5`。佇列上待回收：`ts-cut-stp-1c`、`ts-cut-stp-2c`、`ts-cut-stp-4c`、`ts-stp-11b`。 回收前不要自行製作。
- 2026-10-25（第 2 輪）：`ts-cut-stp-1c`、`2c`、`4c` **blocked**（下一步：失敗原因加進 task.md，換新 task id 再上佇列）。佇列上待回收：`ts-stp-11b`。 回收前不要自行製作。
- 本地佇列：已回收 12、待回收 0、BLOCKED 16、取消 1；下一步：處理 BLOCKED

## Session Log

- 2026-10-19：開項。拆成兩個 item（本項：腳本；[todo-auto-project-run-local-ai-item-digest](todo-auto-project-run-local-ai-item-digest.md)：本地 AI 摘要），原因：
  - 兩者驗收性質不同：腳本可以逐字比對；摘要只能驗格式。
  - 摘要依賴本項的清單格式。
  - 拆開後本項不會被摘要品質的風險卡住。
- 2026-10-20：封存腳本（archive）依 project-run-local 規則拆成 6 個單一行為任務重跑，6 項皆在第 1 輪 PASS（免費模型 opencode/big-pickle，無 BLOCKED，合計約 11.5 分鐘），詳見 [done-project-run-local-task-size-by-output](/home/jenkins/agent-workspace/asset-maintain/token-saving/archive/done-project-run-local-task-size-by-output.md) 的 Session Log。組裝後的 `archive_item.py`（6 個函式檔加約 30 行呼叫端 main，純 ASCII、僅用標準函式庫）在假專案上通過：檔案型與資料夾型 item 各封存、完成列加入／待辦列移除、連結同步改寫、重跑已封存 slug 非 0 結束、consistency check 前後無 ORPHANED／DANGLING。腳本留在本機 `C:\ClaudeCode\scratch-tsl\archive_item.py`，尚未放進 agent-space-rumi `skill/auto-project-run/script/`（治理資產，須 /asset-set + /execute-division）。盤點腳本（inventory）本輪未做，驗收條件僅封存腳本部分有證據。（2026-10-22 註：此處的 `project-run-local` 規則與 `/local-queue-add` 是當時入口，已由 `/local-item` 取代；回寫機制已由 SPEC 3.2「收」取代，見 [`merged-worker-git-persistence-without-operator`](/home/jenkins/agent-workspace/asset-maintain/token-saving/archive/merged-worker-git-persistence-without-operator.md)。）
- 2026-10-20（續）：封存腳本已走 /asset-set + /execute-division 交付進 agent-space-rumi：新增 `skill/auto-project-run/`（README／USER-PROMPT／SKILL v0.1.0／`script/archive_item.py`／`tests/archive_item_test.py` 8 項全過）與 `install/manifest/install-items.json` 的 skill 項目，commit 8133896。尚未部署到 `~/.claude/skills/`（待 space-install），盤點腳本與 `commands/auto-project-run.md` 步驟 1、2 改呼叫腳本仍未做。限制：腳本綁定 STATE.md 完成索引的中文表頭（`| 項目 | 完成日期 | 說明 |`），表頭不同會報 header not found。
- 2026-10-21：盤點腳本的 3 個函式經 `/local-queue-add` 上表：`ts-inv-meta`（prefix 與標題）、`ts-inv-links`（相對連結）、`ts-inv-hashes`（commit hash）。Mac mini Worker `--max-tasks 3` 執行，3 個都在第 1 輪 PASS（opencode/big-pickle，各約 70～93 秒），本機重跑 check.sh 也全數通過；細節見 [todo-local-autonomous-run](/home/jenkins/agent-workspace/asset-maintain/token-saving/items/todo-local-autonomous-run.md) 的「2026-10-21 缺口 5 實跑」。產出目前只在試算表「產出」分頁，還沒組裝也還沒放進 agent-space-rumi，要等 [todo-worker-git-persistence-without-operator](/home/jenkins/agent-workspace/asset-maintain/token-saving/archive/merged-worker-git-persistence-without-operator.md) 的回寫機制。盤點腳本的其他部分（bytes／行數、STATE.md 對應列、連結存在檢查、斷鏈與非 todo prefix 兩組清單、組裝 main）還沒做。（2026-10-22 註：此處的 `project-run-local` 規則與 `/local-queue-add` 是當時入口，已由 `/local-item` 取代；回寫機制已由 SPEC 3.2「收」取代，見 [`merged-worker-git-persistence-without-operator`](/home/jenkins/agent-workspace/asset-maintain/token-saving/archive/merged-worker-git-persistence-without-operator.md)。）
- 2026-10-22（/auto-project-run 步驟 4，/local-item 收→切）：
  - 回收：`ts-inv-meta` PASS 90 秒、`ts-inv-links` PASS 72 秒、`ts-inv-hashes` PASS 93 秒，皆 opencode/big-pickle，J n/a（佇列 saved 欄為 n/a）。操作端重跑 check.sh 三個都 exit 0，產物放在 `delegate/<task-id>/out/`。
  - `ts-inv-meta` 的產物跟不上現況：prefix 少了 `dropped`／`merged`，資料夾 item 讀 `README.md` 而不是 `item.md`。不手改，重切成 `ts-inv-meta2`。
  - 新上佇列：`ts-inv-meta2`（prefix 與標題，8 個樣本）、`ts-inv-state`（STATE.md 表格列中的連結與所屬 `## ` 段落，供「STATE.md 有沒有對應列」與斷鏈清單用）。兩者 check.sh 都先用參考實作（exit 0）和舊版／錯誤實作（exit 1）試過，`prl.sh lint` LINT PASS。
  - 不切：bytes／行數、連結存在檢查、兩組清單、組裝 main，各只有幾行，省下的不抵維護成本，由 Claude 寫。
- 2026-10-22（第二輪 /auto-project-run 步驟 4，/local-item 收）：回收 `ts-inv-meta2` PASS 204 秒、`ts-inv-state` PASS 136 秒，皆 opencode/big-pickle，J 加總 0（佇列 saved 欄為 0）。操作端重跑 check.sh 兩個都 exit 0。段內已無待處理 task，依 Finish 收尾（摘要表見 `## 本地佇列`）。
- 2026-10-23（/auto-project-run 步驟 4）：回收 `ts-cls-auto-project-run-step-scripts` PASS 83 秒 opencode/big-pickle J 3272；上佇列 7 個 `ts-cut-stp-*`。
- 2026-10-23（/auto-project-run 步驟 4 回收）：回收 `ts-cut-stp-3` PASS（secs=108，model=opencode/big-pickle，J=2861）、`ts-cut-stp-5` PASS（secs=164，model=opencode/big-pickle，J=2708）、`ts-cut-stp-10` PASS（secs=78，model=opencode/big-pickle，J=2366）、`ts-cut-stp-11` PASS（secs=100，model=opencode/big-pickle，J=3840）；本機重跑各 task 的 check.sh 皆 rc=0（含組出的 task 空產物不過、ref 過、bad 不過）；組出 `ts-stp-10`、`ts-stp-11`、`ts-stp-3`、`ts-stp-5`，Claude 逐一讀過接受，`prl.sh lint` LINT PASS，已上佇列；`ts-cut-stp-1` BLOCKED（secs=1374，model=ollama/qwen3.5-9b-16k，J=0）：兩輪 [C5]：check.sh 的預期數字與 ref 實際檔案的 bytes／行數不符。失敗原因加進 task.md，以 `ts-cut-stp-1b` 交回本地 AI 重寫（空產物 rc=1，LINT PASS），已上佇列；`ts-cut-stp-2` BLOCKED（secs=2654，model=ollama/qwen3.5-9b-16k，J=0）：[C3] 缺 `# [C5]`／`# [C6]` 行，第 3 輪 [C5] check.sh 從上層目錄複製檔案。失敗原因加進 task.md，以 `ts-cut-stp-2b` 交回本地 AI 重寫（空產物 rc=1，LINT PASS），已上佇列；`ts-cut-stp-4` BLOCKED（secs=497，model=ollama/qwen3.5-9b-16k，J=0）：兩輪 [C2]：body 提到的狀態檔沒放進內層 input。失敗原因加進 task.md，以 `ts-cut-stp-4b` 交回本地 AI 重寫（空產物 rc=1，LINT PASS），已上佇列。本輪 J 合計 11775。
- 2026-10-24（/auto-project-run 步驟 4）：`ts-cut-stp-1b`、`2b`、`4b` BLOCKED（免費模型三輪都不可用（space-bunny／cat-jam exit 1、big-pickle stall／timeout），全落到 9b），重切為 `-1c`、`-2c`、`-4c` 上佇列（重切）。本輪 J 合計 0。
- 2026-10-25（/auto-project-run 步驟 4 回收）：回收 `ts-stp-10` PASS（secs=186，J=510）、`ts-stp-3` PASS（secs=997，J=435，CRLF）、`ts-stp-5` PASS（secs=115，J=10），model 皆 ollama/qwen3.5-9b-16k，本機重跑 check.sh rc=0，產物放到 `delegate/<id>/out/`（標 CRLF／UTF-8 的 task 在 Windows 直接跑 rc=1，原因是 python3 輸出 CRLF 或 cp950 編碼；以去 `\r`、`PYTHONUTF8=1` 重跑 rc=0，產物與 check.sh 未改，屬 [todo-local-acceptance-mechanism](/home/jenkins/agent-workspace/asset-maintain/token-saving/items/todo-local-acceptance-mechanism.md) 已記的缺口）。`ts-stp-11` 佇列 PASS（secs=346，J=871）但Windows 操作端重跑 check.sh 失敗：產物用 `os.path`／`os.sep` 印出反斜線路徑；worker（macOS）上 PASS，fixture 抓不到路徑分隔符，記入 [todo-local-acceptance-mechanism](/home/jenkins/agent-workspace/asset-maintain/token-saving/items/todo-local-acceptance-mechanism.md)，視同 BLOCKED，重切為 `ts-stp-11b`。本輪 J 合計 955。
- 2026-10-25（/auto-project-run 第 2 輪步驟 4 回收）：`ts-cut-stp-1c`、`2c`、`4c` 重切仍 BLOCKED，失敗原因加進 task.md 再上佇列。
- 2026-10-26 collect ts-stp-11b BLOCKED 操作端重驗失敗
- 2026-10-27 collect ts-stp-11c-r BLOCKED 操作端重驗失敗
- 2026-10-27（/auto-project-run 第 5 輪步驟 4）：`ts-stp-11c-r` 操作端重驗 [C6]（新的斷連沒有回報）。11 → 11b → 11c 已是第 3 版（-r 只是重新上佇列、內容不變），失敗原因加進 task.md 再上佇列（維持 BLOCKED 直到重上）；這一列待 /project-run 決定改 task 範本或由 Claude 處理（缺口）。
- 2026-10-28（第 7 輪 /auto-project-run 步驟 4，Stuck）：BLOCKED 的 `ts-cut-stp-1c`、`ts-cut-stp-2c`、`ts-cut-stp-4c`、`ts-stp-11c-r` 依 Stuck 把失敗原因（佇列 log 的失敗檢查項與操作端說明）加進 task.md，換新 id 重上佇列（LINT PASS、`add` OK）：`ts-cut-stp-1c-r7`、`ts-cut-stp-2c-r7`、`ts-cut-stp-4c-r7`、`ts-stp-11c-r-r7`。
- 2026-10-28 collect ts-cut-stp-1c-r7 BLOCKED secs=402 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 collect ts-cut-stp-2c-r7 BLOCKED secs=726 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 collect ts-cut-stp-4c-r7 BLOCKED secs=967 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 collect ts-stp-11c-r-r7 BLOCKED 操作端重驗失敗
- 2026-10-28 第 9 輪（/auto-project-run 步驟 4，Stuck）：`ts-cut-stp-1c-r7`（`[C3]` 缺 `# [C5]`／`# [C6]`、`[C5]` ref 位元組數 55≠60）、`ts-cut-stp-2c-r7`（`[C2]` body 指名的輸入檔沒寫、`[C5]` ref 檢查 task/body.md、輸出不含 MATCH）、`ts-cut-stp-4c-r7`（`[C3]`、兩輪 result 非 done）各自把執行端實際訊息加進 task.md 並換成現行 shape.md（R1～R8），重上為 `-r9`；`ts-stp-11c-r-r7` 操作端重驗 `[C6] new dangling link was not reported` 第二次，原因是內層 check.sh 違反 R6，依 SPEC 3.2 回到切 task，以 `ts-cut-stp-11` 重切為 `ts-cut-stp-11-r9`。皆 LINT PASS、空產物 rc=1、`add` OK。本次回收 J 合計 0。

## 2026-10-22 /auto-project-run 補記

- 已交付的 `archive_item.py` 寫死 `archive/done-`，跟不上 asset-set v0.27.0 新增的 `merged-`／`dropped-`。這部分由機制 item 處理：[done-auto-project-run-archive-prefix-per-asset-set](/home/jenkins/agent-workspace/asset-maintain/token-saving/archive/done-auto-project-run-archive-prefix-per-asset-set/item.md)。

## 本地佇列

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-workspace/asset-maintain/token-saving/items/todo-auto-project-run-step-scripts.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-inv-meta | `delegate/ts-inv-meta/out/item_meta.py` | 已回收（已被 ts-inv-meta2 取代） |
| ts-inv-links | `delegate/ts-inv-links/out/md_links.py` | 已回收 |
| ts-inv-hashes | `delegate/ts-inv-hashes/out/commit_hashes.py` | 已回收 |
| ts-inv-meta2 | `delegate/ts-inv-meta2/out/item_meta.py` | 已回收 |
| ts-inv-state | `delegate/ts-inv-state/out/state_links.py` | 已回收 |
| ts-cut-stp-1 | `delegate/ts-cut-stp-1/out/` | BLOCKED（兩輪 [C5]：check.sh 的預期數字與 ref 實際檔案的 bytes／行數不符；改由 ts-cut-stp-1b 重寫） |
| ts-cut-stp-2 | `delegate/ts-cut-stp-2/out/` | BLOCKED（[C3] 缺 `# [C5]`／`# [C6]` 行，第 3 輪 [C5] check.sh 從上層目錄複製檔案；改由 ts-cut-stp-2b 重寫） |
| ts-cut-stp-3 | `delegate/ts-cut-stp-3/out/` | 已回收 |
| ts-cut-stp-4 | `delegate/ts-cut-stp-4/out/` | BLOCKED（兩輪 [C2]：body 提到的狀態檔沒放進內層 input；改由 ts-cut-stp-4b 重寫） |
| ts-cut-stp-5 | `delegate/ts-cut-stp-5/out/` | 已回收 |
| ts-cut-stp-10 | `delegate/ts-cut-stp-10/out/` | 已回收 |
| ts-cut-stp-11 | `delegate/ts-cut-stp-11/out/` | 已回收 |
| ts-cut-stp-1b | `delegate/ts-cut-stp-1b/out/` | BLOCKED（[C5] ref 沒印 bytes、[C3] 缺 `# [C5]`／`# [C6]`、[C5] ref 讀錯路徑輸出 0；改由 ts-cut-stp-1c 重寫，重切） |
| ts-cut-stp-2b | `delegate/ts-cut-stp-2b/out/` | BLOCKED（三輪 [C2] body 提到 input/item.md 但內層沒有；改由 ts-cut-stp-2c 重寫，重切） |
| ts-cut-stp-4b | `delegate/ts-cut-stp-4b/out/` | BLOCKED（三輪 [C5] ref 的 result.txt 兩行、要求一行；改由 ts-cut-stp-4c 重寫，重切） |
| ts-stp-10 | `delegate/ts-stp-10/out/` | 已回收 |
| ts-stp-11 | `delegate/ts-stp-11/out/` | BLOCKED（佇列 PASS，但 Windows 重跑 check.sh 失敗：印出 `items\notes\missing.md` 反斜線路徑；改由 ts-stp-11b 重寫） |
| ts-stp-3 | `delegate/ts-stp-3/out/` | 已回收 |
| ts-stp-5 | `delegate/ts-stp-5/out/` | 已回收 |
| ts-cut-stp-1c | `delegate/ts-cut-stp-1c/out/` | BLOCKED（下一步：把失敗原因加進 task.md，換新 task id 再上佇列）；2026-10-28 第 7 輪：失敗原因加進 task.md，重上佇列為 ts-cut-stp-1c-r7 |
| ts-cut-stp-1c-r7 | `delegate/ts-cut-stp-1c-r7/out/` | BLOCKED（PRL BLOCKED task=ts-cut-stp-1c-r7 executor=mac-mini reason=same failure: [C3][C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-3/), rewrite or split the task and put it back on the queue）；2026-10-28 第 9 輪：執行端 delegate-report 的實際訊息加進 task.md，重上佇列為 ts-cut-stp-1c-r9 |
| ts-cut-stp-2c | `delegate/ts-cut-stp-2c/out/` | BLOCKED（下一步：把失敗原因加進 task.md，換新 task id 再上佇列）；2026-10-28 第 7 輪：失敗原因加進 task.md，重上佇列為 ts-cut-stp-2c-r7 |
| ts-cut-stp-2c-r7 | `delegate/ts-cut-stp-2c-r7/out/` | BLOCKED（PRL BLOCKED task=ts-cut-stp-2c-r7 executor=mac-mini reason=retry cap: 3 rounds ran but gave a wrong or failed result; this task has done-criteria=6 expected-output-lines=80; hint: one behavior per task; add the failure reason to task.md, rewrite or split the task and put it back on the queue）；2026-10-28 第 9 輪：執行端 delegate-report 的實際訊息加進 task.md，重上佇列為 ts-cut-stp-2c-r9 |
| ts-cut-stp-4c | `delegate/ts-cut-stp-4c/out/` | BLOCKED（下一步：把失敗原因加進 task.md，換新 task id 再上佇列）；2026-10-28 第 7 輪：失敗原因加進 task.md，重上佇列為 ts-cut-stp-4c-r7 |
| ts-cut-stp-4c-r7 | `delegate/ts-cut-stp-4c-r7/out/` | BLOCKED（PRL BLOCKED task=ts-cut-stp-4c-r7 executor=mac-mini reason=retry cap: 3 rounds ran but gave a wrong or failed result; this task has done-criteria=6 expected-output-lines=80; hint: one behavior per task; add the failure reason to task.md, rewrite or split the task and put it back on the queue）；2026-10-28 第 9 輪：執行端 delegate-report 的實際訊息加進 task.md，重上佇列為 ts-cut-stp-4c-r9 |
| ts-stp-11b | `delegate/ts-stp-11b/out/` | BLOCKED（佇列 PASS，但 Windows 重跑 check.sh 仍失敗 [C2]：產物還是用 os.path 組路徑、印出反斜線；改由 ts-stp-11c 重寫，重切，check.sh 加一條「須用 as_posix 或 posixpath」的靜態檢查，讓 macOS worker 也抓得到） |
| ts-stp-11c | `delegate/ts-stp-11c/out/` | 取消（setup 未 OK 時已上佇列又撤下；2026-10-27 setup OK 後以 ts-stp-11c-r 重上，非失敗） |
| ts-stp-11c-r | `delegate/ts-stp-11c-r/out/` | BLOCKED（操作端重驗失敗：[C6] new dangling link was not reported）；2026-10-28 第 7 輪：失敗原因加進 task.md，重上佇列為 ts-stp-11c-r-r7 |
| ts-stp-11c-r-r7 | `delegate/ts-stp-11c-r-r7/out/` | BLOCKED（操作端重驗失敗：[C6] new dangling link was not reported）；2026-10-28 第 9 輪：原因在 task 本身（check.sh [C6] 用 mktemp 把系統暫存目錄路徑交給 python3，Windows 操作端讀不到，違反 shape.md R6），回到切 task 重切為 ts-cut-stp-11-r9（內層 ts-stp-11-r9） |
| ts-cut-stp-1c-r9 | `delegate/ts-cut-stp-1c-r9/out/` | 待回收 |
| ts-cut-stp-2c-r9 | `delegate/ts-cut-stp-2c-r9/out/` | 待回收 |
| ts-cut-stp-4c-r9 | `delegate/ts-cut-stp-4c-r9/out/` | 待回收 |
| ts-cut-stp-11-r9 | `delegate/ts-cut-stp-11-r9/out/` | 待回收 |

收尾摘要（2026-10-22，`list --item` 的佇列欄位）：

| task id | 佇列狀態 | machine | secs | model | J |
|---|---|---|---|---|---|
| ts-inv-meta | PASS | SNQdeMac-mini.local | 90 | opencode/big-pickle | n/a |
| ts-inv-links | PASS | SNQdeMac-mini.local | 72 | opencode/big-pickle | n/a |
| ts-inv-hashes | PASS | SNQdeMac-mini.local | 93 | opencode/big-pickle | n/a |
| ts-inv-meta2 | PASS | SNQdeMac-mini.local | 204 | opencode/big-pickle | 0 |
| ts-inv-state | PASS | SNQdeMac-mini.local | 136 | opencode/big-pickle | 0 |
| 小計 | PASS 5 | | 595 | | 0（3 筆 n/a） |

## 2026-10-23 更正

- 2026-10-22 Session Log 的「不切：bytes／行數、連結存在檢查、兩組清單、組裝 main，各只有幾行，省下的不抵維護成本，由 Claude 寫」是 Claude 自行判斷，違反「預設上佇列」。使用者已裁示判斷與切 task 改交給本地 AI（原話與做法見 [todo-auto-project-run-local-ai-item-digest](todo-auto-project-run-local-ai-item-digest.md) 2026-10-23 段）。本項剩下的工作改由 `ts-cls-auto-project-run-step-scripts` 分類，回收前不要自行製作，該行作廢。

## 2026-10-23 分列逐列對照（/auto-project-run 步驟 4）

- 以 [todo-auto-project-run-local-ai-item-digest](todo-auto-project-run-local-ai-item-digest.md) 的「第一階段檢查」為準（2026-10-23 使用者裁示），本段是 /auto-project-run 另一份逐列結果，只作對照；已上佇列的 `ts-cut-*` 依本段的接受列切出。
- 回收：`ts-cls-auto-project-run-step-scripts` PASS，83 秒，opencode/big-pickle，J 3272。操作端重跑 check.sh rc=0，產物在 `delegate/ts-cls-auto-project-run-step-scripts/out/classify.tsv`。
- Claude 逐列對照原文檢查：
  - 接受：1～5、10、11，對應 State Tracker「還沒做」的 bytes／行數、連結存在檢查、斷鏈與非 todo prefix 兩組清單，以及 Done criteria 的兩項比對。第 2 列的資料來源 `ts-inv-state` 已回收，新 task 只做「有沒有對應列」的判定。
  - 6～9、12～15 分為 「Claude」，正確（組裝 main、治理資產落點、command 修改、發布、真實試跑）。
- 已上佇列：`ts-cut-stp-1`、`ts-cut-stp-2`、`ts-cut-stp-3`、`ts-cut-stp-4`、`ts-cut-stp-5`、`ts-cut-stp-10`、`ts-cut-stp-11`（見 `## 本地佇列`）。第二階段：每個被接受的列上一個本地 AI task（`ts-cut-<簡稱>-<列號>`），寫出 task 目錄（task.md 的主要段落、check.sh、假資料、參考實作、錯誤實作）；該 task 的 check.sh 驗證組好的 task 對空產物 rc≠0、套參考實作 rc=0、套錯誤實作 rc≠0。回收後 Claude 再跑 `prl.sh lint` 確認 LINT PASS，通過才把產出的 task `add` 上佇列。範本在 `delegate/_tools/cut-task/`。43 個 task 上佇列前都跑過 `prl.sh lint`，全部 LINT PASS。

## 2026-10-23 對應機制（/auto-project-run 步驟 3）

- 封存腳本那一半由 [todo-archive-mechanism](/home/jenkins/agent-workspace/asset-maintain/project-running-maintain/items/todo-archive-mechanism.md) 收進 project-run 第 9 節，個人 `/auto-project-run` 改呼叫框架版；本項的盤點腳本照原計畫，仍留在待辦。

## 2026-10-24 對應機制（/auto-project-run 步驟 3）

- 2026-10-24（/auto-project-run 步驟 3）：本項佇列 task 反覆 BLOCKED 是兩個機制缺口的症狀：[todo-free-models-unusable-fallback-all-to-9b](/home/jenkins/agent-workspace/asset-maintain/token-saving/items/todo-free-models-unusable-fallback-all-to-9b.md)（免費模型不可用，全部落到 9b）、[todo-local-classify-precision-9b](/home/jenkins/agent-workspace/asset-maintain/token-saving/items/todo-local-classify-precision-9b.md)（9b 產出只過格式不過語意）。本項照常留在待辦。

## 2026-10-25 對應機制（/auto-project-run 步驟 3）

- 2026-10-25：`ts-stp-11` 的 Windows 路徑分隔失敗是 [todo-local-acceptance-mechanism](/home/jenkins/agent-workspace/asset-maintain/token-saving/items/todo-local-acceptance-mechanism.md) 的症狀（fixture 抓不到路徑分隔符）。本項照常留在待辦。

## 2026-10-26 /auto-project-run 步驟 4 回收與重切

- 2026-10-26（/auto-project-run 步驟 4）：`ts-stp-11b` 第二次在 Windows 重驗失敗（`items\notes\missing.md`），上一輪寫進 task 的斜線說明沒擋住；`ts-stp-11c` 除了失敗原因，check.sh 另加靜態檢查（產物須含 `as_posix` 或 `posixpath`），已確認對 11b 的舊產物判 FAIL。再失敗就把失敗原因加進 task.md 再上佇列。本機 setup 不是 OK，曾上佇列後已撤下，setup OK 後上佇列。回收前不要自行製作。


- 2026-10-27（/auto-project-run 步驟 4）：`/framework-install` 後 `local-ai-delegate-setup` 為 OK；先前擱置的 task 在佇列上已是「取消」（`queue.py add` 拒絕重複 id），以新 id `ts-stp-11c-r` 重上佇列（內容不變，`prl.sh lint` LINT PASS）。

## simply-check（2026-10-28，第 8 輪 /auto-project-run 步驟 1）

simply-1 | no | evidence: items/todo-auto-project-run-step-scripts.md:37, :41, :42, :44, :49-50 | deviation: Line 41's "Python 3 標準函式庫，純 ASCII" has no SPEC section or user words behind it. Lines 42 and 44 are unsourced "only X may do this" clauses: the asset-set shell, the command, and the manifest are "由呼叫端做，不交給模型", which runs against SPEC 2.6. Lines 37 and 49-50 make running `check-state-items-consistency.ps1` before and after a done condition, and no SPEC section or user ruling names that script.

依 simply-check「Fixing a no」交由本 item 的 /project-run 處理：刪掉沒有出處的限制，或把使用者原話補進 USER-PROMPT.md，不新增機制補償。

## simply-check（2026-10-28，第 9 輪 /auto-project-run 步驟 1）

simply-1 | no | evidence: items/todo-auto-project-run-step-scripts.md:37, :41, :42, :44, :49-50; SPEC.md §2.6 | deviation: Line 41's "Python 3 標準函式庫，純 ASCII" has no SPEC section or user words behind it. Lines 42 and 44 are unsourced "only X may do this" clauses ("由呼叫端做／建，不交給模型"), which run against SPEC §2.6. Lines 37 and 49-50 make the before-and-after `check-state-items-consistency.ps1` run a done condition, and no SPEC section or user ruling names that script.

依 simply-check「Fixing a no」交由本 item 的 /project-run 處理：刪掉沒有出處的限制，或把使用者原話補進 USER-PROMPT.md，不新增機制補償。

## 2026-10-29 自 token-saving 移入（/auto-project-run 負責範圍檢查）

- 原專案：`/home/jenkins/agent-workspace/asset-maintain/token-saving`（原路徑 `items/todo-auto-project-run-step-scripts.md`）。
- 判定依據：本項要改的是 `commands/auto-project-run.md` 步驟 1 與 `skill/auto-project-run/` 的盤點腳本。space-install `README.md`「範圍」最後一條寫明這兩者「2026-10-28 使用者裁示納入」；`USER-PROMPT.md` 2026-10-28 原話：「auto-project-run 到 /home/jenkins/agent-space-rumi/project/space-install」。
- 移往：`/home/jenkins/agent-space-rumi/project/space-install/items/`（檔名不變）。
- 檔內原本的相對連結已改成 token-saving 的 NAS 絕對路徑。本項的本地 AI task 檔留在 `/home/jenkins/agent-workspace/asset-maintain/token-saving/delegate/<task-id>/`；佇列表上的列（B 欄仍是舊路徑）留在原處，其中 `ts-cut-stp-1c-r9`、`ts-cut-stp-2c-r9`、`ts-cut-stp-4c-r9`、`ts-cut-stp-11-r9` 為 BLOCKED、未再上佇列，由本專案接手時決定。
- 另：close-check-rumi 的 `close-check-rumi-item-20261021-170500-7b2e-auto-project-run-step-scripts-unfinished` 追的是同一支盤點腳本（記載 10-21 已有一支 PASS 的 `inventory.py` 在 NAS zip 裡、未交付），可一起看。
