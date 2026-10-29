# /auto-project-run 步驟 1 改由本地 AI 先把 items 濃縮成摘要表

**狀態**：待辦（前置：[todo-auto-project-run-step-scripts](todo-auto-project-run-step-scripts.md) 的盤點腳本）
**記錄日期**：2026-10-19
**來源**：使用者要求（`USER-PROMPT.md` 2026-10-19「/auto-project-run 交給本地 AI 和做成腳本兩件事都做」）

## 現象

`/auto-project-run` 步驟 1 要把每個 item 的內容讀過一遍，才能判斷「已完成／前提已不成立／待辦」。這是整個流程最吃上下文的地方：各專案 items 約 34～112 KB，換算約 1～3 萬 token。盤點腳本（前置 item）只能處理 metadata，item 在講什麼還是要讀原文。local-ai-delegate 實測同類「讀大檔分類」工作可以把主模型上下文降到約 1/9～1/10。

## 要做的事

1. **分批腳本**：依盤點清單的 bytes，把 items 分成每批不超過 20000 bytes、250 行的批次（任務大小上限，見 `local-project-run` SKILL），每批是一個任務目錄。單一 item 超過上限時只取開頭固定長度，並在摘要表註明「已截斷」。
2. **摘要任務範本**：每個 item 濃縮成固定欄位的一列：
   - slug
   - 目標（一句）
   - Done criteria 摘要
   - item 自稱的狀態
   - 依賴的機制／檔案路徑
   - 最後一則 Session Log 的日期
   - 這一列是否已截斷

   規則：不做判斷，只摘錄原文。
3. **合併腳本**：把各批結果合併成一張表。合併由腳本做，不由模型做。
4. 把流程接進 `commands/auto-project-run.md` 步驟 1：
   - 盤點清單加摘要表交給 Claude 判定。
   - 判定為「已完成／前提已不成立」、準備封存的項目，以及判斷不了的項目，必須回頭讀原文確認。不能只憑摘要就封存。

## 限制

- 分批腳本和合併腳本由 `/local-item` 上佇列交給本地／免費模型寫，check.sh 和假資料依 SPEC 3.2「切」由本地執行端寫，附對的樣本和錯的樣本，Claude 檢查。
- 摘要本身在每次執行 `/auto-project-run` 時才由本地 AI 做，用 `/local-item` 上佇列，本地 AI 真的辦不到時 Claude 才幫它（SPEC 2.6；依 2026-10-19 原 `/project-run-local` 追加需求第 2 點，該入口已由 `/local-item` 取代）。
- 摘要的 check.sh 只能驗格式：
  - 每個 item 剛好一列，slug 與盤點清單一致
  - 欄位都不是空的
  - 依賴路徑都出自原文

  內容對不對，腳本驗不出來，所以封存前回頭讀原文這條規則不能省。
- `commands/auto-project-run.md` 的修改由呼叫端做，不交給模型。

## Done criteria

- 分批、合併兩支腳本經 `/local-item` 上佇列產出，並由操作端回收時重跑 `check.sh` 通過。
- 用 token-saving 的 items 實際跑一次摘要：摘要表通過格式 check。另外抽查 3 項：摘要和原文沒有矛盾。
- 用 `delegate/_tools/token-window.py` 量 Claude 端用量，比較同一個專案在有摘要和沒有摘要時，跑一次 `/auto-project-run` 步驟 1 的差異，數字記進 Session Log。
- `commands/auto-project-run.md` 步驟 1 已改成先看摘要，並寫明封存前要回頭讀原文；agent-space-rumi 已發布。
- Session Log 記錄：成品、驗收結果、失敗原因、重試次數、Claude 端用量。

## State Tracker

- 目前階段：待辦，等前置 item 的盤點腳本。
- 「本地 AI 判斷與切 task」已於 2026-10-23 移交 [todo-local-dispatch-mechanism](/home/jenkins/agent-workspace/asset-maintain/token-saving/items/todo-local-dispatch-mechanism.md)，本項不再承接。第一階段 20 個 `ts-cls-*` 的回收紀錄與逐列檢查留在本項（`## 第一階段檢查`、`## 本地佇列`），作為該項的輸入；2 個 BLOCKED 的重切與第二階段由該項處理。
- 2026-10-23 使用者裁示「保留照跑」：第二階段 40 個 `ts-cut-*` 與 3 個 `ts-cls-*-mechanism-2` 已上佇列，各掛在自己的 item 下（本項的 6 個見 `## 本地佇列`），回收前不要自行製作；回收後的檢查由 [todo-local-dispatch-mechanism](/home/jenkins/agent-workspace/asset-maintain/token-saving/items/todo-local-dispatch-mechanism.md) 承接。2 個 BLOCKED 的 item 已併入 [todo-archive-mechanism](/home/jenkins/agent-workspace/asset-maintain/project-running-maintain/items/todo-archive-mechanism.md) 或移到 execute-item-tdd-maintain，原 task 未重切。
- 2026-10-23：第二階段回收 5 個 PASS、1 個 BLOCKED（已交回重寫）；佇列上待回收：`ts-cut-dig-11b`、`ts-dig-1`、`ts-dig-14`、`ts-dig-2`、`ts-dig-3`、`ts-dig-4`。回收前不要自行製作。
- 2026-10-23 派發機制改版進行中（步驟清單）：
  - 0～3 完成：local-queue v0.4.0 已發布 agent-framework upstream `356584c`。`/local-item` 一般模式改為收 → 報 → 分 → 切；SKILL 改為 Split／Cut／Stuck 三步，只分「本地／Claude」兩類，check.sh 由本地 AI 連同好樣本、壞樣本一起寫。
  - 4 完成：SPEC 依基礎概念改寫（A，agent-workspace `4ec745bb`）；B 由另一個 session 完成（`9ddce58a`）。
  - agent-framework 第一輪完成：C、D 與 local-ai-delegate v0.8.1、local-queue v0.4.1 發布 upstream `9e76c39`（execute-item audit `9ef8442c`），已 `/framework-install`。
  - agent-framework 第二輪完成：token-saving-check v1.4.0（ts-10、ts-2 拿掉次數上限、README 第 11 條、tests/self `cov-tsc-8`）發布 upstream `7ba8bbc`（execute-item audit `b9218463`），已部署（SKILL v1.4.0）。
  - 2026-10-24 完成：各步驟只寫工作、做事者原則只寫一次（local-queue、local-ai-delegate、local-project-run、token-saving-check、commands/local-item），發布 agent-framework upstream `3c2d78a`。
  - 2026-10-25 完成：使用者裁示「A、B 照這樣做，C 改 item 對齊 SPEC」。A（SPEC、STATE、簡報、佇列表規格頁的寫法）完成；C（dispatch、acceptance、archive 三份 item 對齊 SPEC，check-sh-author 以 dropped 封存）發布 agent-workspace `bbec1157`；B（local-queue v0.4.4：失敗的 task 加進失敗原因後換新 task id 重新上佇列，依賴它的列改 `--deps`；local-ai-delegate v0.9.2：本機 setup 不是 `OK` 時不委派、告知使用者並停下）走 /execute-division 兩個 branch 全綠，發布 agent-framework upstream `7e3069a`，已 `/framework-install`（41 項中 40 項 OK，`agent-knowledge-clone` DIRTY 是 `utils/claude-allow-click/` 別人的改動，與本項無關）。
  - 接手待辦（依序做；接手的 session 開本項即可）：
    1. 修 `/token-saving-check` ts-1 的 5 處 MISMATCH（機械工作，交本地佇列）：SPEC upstream 兩行改成目前的 project-run v3.10.2 @ agent-framework `3c2d78a`、local-ai-delegate v0.9.1；`STATE.md` 第 30 行連到 `archive/20261006-source-planning-docs/`（實際在 `sources/20261006-planning-docs/`）；`items/todo-auto-project-run-step-scripts.md` 連到 `todo-auto-project-run-archive-prefix-per-asset-set.md`（已封存為 `archive/done-auto-project-run-archive-prefix-per-asset-set/item.md`）；`items/todo-consolidate-spec-single-file/item.md` 連到 `todo-auto-project-run-local-ai-item-digest.md`（少了 `../`）。改完發布 agent-workspace。2026-10-24 已上佇列 `ts-cut-fix-1`（本地 AI 切出 `ts-fix-1`，產物 `out/fix.tsv`），回收前不要自行製作。2026-10-25：Worker 重開，`ts-cut-fix-1` 仍待處理；版本已再變（local-ai-delegate 已是 v0.9.3，task 輸入 `input/real/versions.txt` 寫的是 v0.9.1），回收後組 `ts-fix-1` 時先重跑 ts-1，把 `versions.txt`、`ts1.txt` 換成當下結果再上佇列。同日 `ts-cut-fix-1` 回報 BLOCKED（Mac mini，C1～C5 連兩輪同樣失敗，細節在 `.prl/mac-mini/round-2/`）：下一步把失敗原因加進 task、換新 task id 重新上佇列。
    2. 完成：token-saving-check v1.5.0 發布 agent-framework upstream `93d9954`（投影片比對改用 repo `slides/` 產生腳本的文字）。
    3. 重跑 `/token-saving-check`：fresh copy 要含 `SPEC.md`、`STATE.md`、`items/`、`archive/`、`slides/`（建議在 NAS 端一次打包取回，不要逐檔 read）；跑 ts-1，派新的局外 subagent 答 ts-2～ts-10。
    4. 修所有答 no 的地方（預期 SPEC 2.3 備註「量大」是自加門檻，ts-10 會答 no；簡報與佇列表規格頁可能有漂移，即原步驟 5），重跑到 TS PASS。
    5. 本項 State Tracker 與 Session Log 記 TS 結果。
- 2026-10-24：`ts-cut-dig-11b` BLOCKED，已重切 `ts-cut-dig-11c`；佇列上待回收：`ts-cut-dig-11c`、`ts-cut-fix-1`、`ts-dig-1`、`ts-dig-14`、`ts-dig-2`、`ts-dig-3`、`ts-dig-4`。回收前不要自行製作。
- 2026-10-25：已回收 `ts-dig-1`、`ts-dig-14`、`ts-dig-2`。佇列上待回收：`ts-cut-dig-11c`、`ts-cut-fix-1`、`ts-dig-3b`、`ts-dig-4b`。 回收前不要自行製作。
- 2026-10-25（第 2 輪）：佇列上待回收：`ts-cut-fix-1`、`ts-dig-3b`、`ts-dig-4b`、`ts-dig-11`。 回收前不要自行製作。
- 2026-10-26 卡住的問題（下一個 session 從這裡接）：
  1. 本機 setup 不是 OK：`/framework-install` 後 `local-ai-delegate-setup` 回 `REFUSED: UNREACHABLE`，重跑 verify 仍是 `SETUP_STALE`。連線正常，smoke 只用免費模型，失敗：Mac mini 上 `cat-jam-free` 回 `Unexpected server error`（err_157a5097），`big-pickle` 60 秒無回答，屬 opencode 免費模型服務端問題。依 local-ai-delegate SKILL，setup 不是 OK 前不委派（不 `queue.py add`）。免費模型恢復後重跑 `/framework-install`，OK 才繼續。
  2. `ts-dig-3b`、`ts-dig-4b` 第 2 輪 BLOCKED，已備好 `ts-dig-3c`、`ts-dig-4c`（task.md 加上失敗原因、換 task id，`prl.sh lint` LINT PASS），因第 1 點尚未上佇列；已存進 repo `delegate/ts-dig-3c/`、`delegate/ts-dig-4c/`（2026-10-26 close-check-rumi 備份），委派恢復後直接 `queue.py add` 這兩個目錄（失敗原因見 `## 本地佇列`）。
  3. `ts-cut-fix-1` 第 2 輪 BLOCKED，`ts-cut-fix-2` 先停：以 origin/master `10d1350d` 重跑 ts-1 為 MECHANICAL FAIL problems=20，與 task 輸入的 5 處已不同。原 5 處中 2 條連結與 local-ai-delegate 版本已由 [todo-ts1-mismatch-fix](/home/jenkins/agent-workspace/asset-maintain/token-saving/archive/merged-ts1-mismatch-fix.md) 修好；仍在的是 project-run 版本（SPEC v3.8.6、部署 v3.10.2）與 `STATE.md` 連到 `archive/20261006-source-planning-docs/`；新增 16 條連到 `todo-local-acceptance-mechanism.md` 的斷連結（另一個 session 在 `ab827b39` 封存為 `archive/done-local-acceptance-mechanism/item.md`，連結未改）與 `todo-free-models-unusable-fallback-all-to-9b.md` 連到 synocam 的 1 條。待使用者裁示：交給 [todo-ts1-mismatch-fix](/home/jenkins/agent-workspace/asset-maintain/token-saving/archive/merged-ts1-mismatch-fix.md) 統一處理（本項接手待辦 4 改為依賴它），或在本項依新的 20 處重切 `ts-cut-fix-2`（重產 `lines.tsv`、`versions.txt`、`ts1.txt` 與該列 piece）。
  4. 2026-10-26 使用者問「你現在在處理哪一個 item／你的目標是什麼」：本項目標是做完接手待辦並跑 `/token-saving-check` 到 TS PASS、記回本項；第 3 點的 ts-1 修正是為了 TS PASS 才列入，範圍與 [todo-ts1-mismatch-fix](/home/jenkins/agent-workspace/asset-maintain/token-saving/archive/merged-ts1-mismatch-fix.md) 重疊，屬本項範圍外，等使用者裁示。
- 本地佇列：已回收 30、待回收 0、BLOCKED 11、取消 5；下一步：處理 BLOCKED

## Session Log

- 2026-10-19：開項，與 [todo-auto-project-run-step-scripts](todo-auto-project-run-step-scripts.md) 拆開，原因記在該項 Session Log。
- 2026-10-23：`/local-item` 回收第一階段：18 個 `ts-cls-*` PASS 已回收（重跑 `check.sh` 全 rc=0，模型 opencode/big-pickle 17 個、ollama/qwen3.5-9b-16k 1 個，耗時 47～313 秒，J 加總 27183）；2 個 BLOCKED（[C5] 片段不是逐字出自原文、[C2] 列數或欄數不對，big-pickle 卡住或答錯後本地 9B 連兩輪失敗）。逐列檢查：85 列標為「本地」的約一半可接受，判定見 `## 第一階段檢查`。另記：免費模型 space-bunny-free、cat-jam-free 每個 task 都 3 秒 exit 1。
- 2026-10-23：使用者確認分工：分派主體是 [todo-local-dispatch-mechanism](/home/jenkins/agent-workspace/asset-maintain/token-saving/items/todo-local-dispatch-mechanism.md)，`/local-item` 只是 Claude 端指令；本項拿掉派發範圍。第一階段檢查的「不值得切」19 列改判可接受（見該段更正）。
- 2026-10-23（/auto-project-run 步驟 4）：第二階段 40 個 `ts-cut-*`、3 個 `ts-cls-*-mechanism-2` 上佇列，`prl.sh lint` 全部 LINT PASS；切 task 工具在 `delegate/_tools/cut-task/`。
- 2026-10-23（派發機制改版）：
  - local-queue v0.4.0 發布 agent-framework upstream `356584c`，execute-item 全綠（audit `302179e9`）。
  - 部署副本 `~/.claude/commands/local-item.md` 仍是舊版（framework-verify `local-item-command:MISMATCH`），要跑 `/framework-install`。
  - local-queue 沒有 `tests/self`，是既有缺口。
  - 使用者對 SPEC 結論的更正：SPEC 不加歷程；不自己加重切次數上限；SPEC 是給 AI 的工作列表，Claude 是高階管理者，把本地 AI 用到極限，本地 AI 真的辦不到才動手；不減少功能目標的前提下簡化，不加限制。
  - 依此待改：A. SPEC 各處「Claude 主導／本地不做／上限 2 次」的寫法；B. [todo-local-dispatch-mechanism](/home/jenkins/agent-workspace/asset-maintain/token-saving/items/todo-local-dispatch-mechanism.md) 第 26 行；C. 範本 `claude-md/local-ai-delegate.md` 第 4、5 行；D. 已發布 v0.4.0 Stuck 的「two failed rewrites」也是自訂次數，走 /execute-division 升 v0.4.1 拿掉。C、D 併成一輪，發布 agent-framework 前請使用者裁示。
  - [dropped-local-queue-skill-check-sh-author](/home/jenkins/agent-workspace/asset-maintain/token-saving/archive/dropped-local-queue-skill-check-sh-author.md) 要改的「Claude writes check.sh」已在 v0.4.0 拿掉；該項這次不動。
- 2026-10-23（基礎概念，token-saving 這邊）：
  - A：SPEC 改寫發布 `4ec745bb`；gate-maintain 的 maintain-6 另開 project-running-maintain item 交另一個 session（`00681d0a`）；B 由該 session 完成 `9ddce58a`。
  - 第一輪：local-queue v0.4.1、local-ai-delegate v0.8.1、範本與 commands/README 發布 `9e76c39`；部署 local-item-command、gate-qa-command、claude-md-local-ai-delegate 為 OK，local-ai-delegate-setup PASS v0.8.1；agent-knowledge-clone 為 UNREACHABLE（與本次無關）。
  - local-ai-delegate 的 offline self-test 很慢（直接跑 `tests/run-all.sh` 28/28 PASS，耗時 12 分 44 秒），會讓 runner 逾時；不是失敗。
  - 第二輪 token-saving-check v1.4.0：it-1～it-3 GREEN，it-4 卡在 `script/__pycache__/` 待使用者刪除。
- 2026-10-23（token-saving 這邊，交接）：
  - 第二輪完成：`__pycache__` 依 close-check-rumi 做法移到本機 trash；根因是 `tests/self/cov-tsc-2.ps1` 以 `python -I` 跑腳本（`-I` 忽略 `PYTHONDONTWRITEBYTECODE`），已加 `-B`，乾淨樹連跑兩次 10/10 GREEN。發布 `7ba8bbc`，audit `b9218463`。
  - `/token-saving-check` 第一次跑：ts-1 MECHANICAL FAIL problems=5（見 State Tracker 接手待辦 1）；ts-2～ts-10 未跑。
  - 投影片匯出失敗：本機 synoagentcli 的 `vendor/syno-webapi-hub/openapi/docs/operations.json` 讀到約 1.38 MB 就 I/O error（疑似磁碟壞軌，待使用者 chkdsk），`office export` 報 Missing OpenAPI catalog。佇列表規格頁 `values get` 已成功。
  - 使用者指正：投影片比對（ts-8）來源是使用者裁示，但「必須線上匯出」是做法不是目標，卡在工具上停下整輪是自己給自己加限制；投影片文字改用 `slides/` 產生腳本取得（接手待辦 2）。逐檔 139 次 SSH read 取副本太慢，改一次打包取回。
  - 使用者裁示：寫回狀態，換 session 接手。
- 2026-10-23（/auto-project-run 步驟 4 回收）：回收 `ts-cut-dig-1` PASS（secs=84，model=opencode/big-pickle，J=2768）、`ts-cut-dig-2` PASS（secs=114，model=opencode/big-pickle，J=2349）、`ts-cut-dig-3` PASS（secs=93，model=opencode/big-pickle，J=3368）、`ts-cut-dig-4` PASS（secs=68，model=opencode/big-pickle，J=2305）、`ts-cut-dig-14` PASS（secs=63，model=opencode/big-pickle，J=2300）；本機重跑各 task 的 check.sh 皆 rc=0（含組出的 task 空產物不過、ref 過、bad 不過）；組出 `ts-dig-1`、`ts-dig-14`、`ts-dig-2`、`ts-dig-3`、`ts-dig-4`，Claude 逐一讀過接受，`prl.sh lint` LINT PASS，已上佇列；`ts-cut-dig-11` BLOCKED（secs=2626，model=ollama/qwen3.5-9b-16k，J=0）：三輪都在執行端失敗（big-pickle 90 秒無輸出、space-bunny／cat-jam exit 1），沒有產物，task 本身未被證明有錯。失敗原因加進 task.md，以 `ts-cut-dig-11b` 交回本地 AI 重寫（空產物 rc=1，LINT PASS），已上佇列。本輪 J 合計 13090。
- 2026-10-24：接手待辦 1 上佇列 `ts-cut-fix-1`：本地 AI 依 5 行原文、實際檔案清單與目前版本，切出 `ts-fix-1`（產物 `out/fix.tsv`，每行只換連結目標或版本）的 task 目錄與 check.sh（含好樣本、壞樣本）；空產物 rc=1，`prl.sh lint` LINT PASS。接手待辦 2 已由 token-saving-check v1.5.0（`93d9954`）完成。
- 2026-10-24（/auto-project-run 步驟 4）：`ts-cut-dig-11b` BLOCKED（免費模型三輪都不可用（space-bunny／cat-jam exit 1、big-pickle stall／timeout），全落到 9b；[C5] 兩輪、第 3 輪逾時），重切為 `ts-cut-dig-11c` 上佇列（重切）。本輪 J 合計 0。
- 2026-10-25（/auto-project-run 步驟 4 回收）：回收 `ts-dig-1` PASS（secs=1219，J=141）、`ts-dig-14` PASS（secs=126，J=216）、`ts-dig-2` PASS（secs=118，J=96），model 皆 ollama/qwen3.5-9b-16k，本機重跑 check.sh rc=0，產物放到 `delegate/<id>/out/`。本輪 J 合計 453。
- 2026-10-25（/auto-project-run 第 2 輪步驟 4 回收）：回收 `ts-cut-dig-11c` PASS（secs=97，J=2949），本機重跑 check.sh rc=0；內層 task `ts-dig-11` 組好後 LINT PASS、ref rc=0、bad rc=1，已上佇列。
- 2026-10-26：`/framework-install` 41 項中 40 項 OK，`local-ai-delegate-setup` UNREACHABLE（免費模型服務端錯誤），委派暫停。`ts-cut-fix-1`、`ts-dig-3b`、`ts-dig-4b` 第 2 輪 BLOCKED；`ts-dig-3c`、`ts-dig-4c` 已備好未上佇列；fresh ts-1 為 20 處 MISMATCH，ts-1 修正歸屬待裁示。細節見 State Tracker 2026-10-26。本輪 J 合計 0。
- 2026-10-27 collect ts-dig-11 已回收 secs=23 model=opencode/big-pickle J=84
- 2026-10-27（/auto-project-run 步驟 4）：`ts-dig-11` 產物 `out/summary.tsv` 3 列，Claude 對照輸入檢查全接受（review-check OK）。
- 2026-10-27（/auto-project-run 步驟 4）：依 2026-10-26 裁示上佇列 `ts-cut-fix-2`：以本輪快照重跑 ts-1（problems=20），`input/real/` 重產 19 處（18 條連到 `todo-local-acceptance-mechanism.md`／`archive/20261006-source-planning-docs/` 的斷連結、SPEC project-run v3.8.6→v3.10.2 @ agent-framework `e1da839`；原記的 `3c2d78a` 不是 v3.10.2 的 commit）；`todo-free-models-unusable-fallback-all-to-9b.md` 連到 synocam 那條是只取本專案子樹的快照造成，origin 上目標存在，不列入。`files.txt` 只列 archive/、sources/ 條目以符合 250 行上限；`prl.sh lint` LINT PASS、空產物 rc=1。回收前不要自行製作。
- 2026-10-27 collect ts-dig-3c-r 已回收 secs=27 model=opencode/big-pickle J=153
- 2026-10-27 collect ts-dig-4c-r 已回收 secs=24 model=opencode/big-pickle J=97
- 2026-10-27 collect ts-cut-fix-2 BLOCKED secs=2968 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-27（/auto-project-run 第 5 輪步驟 4）：Claude 檢查切 task 產物（body.md 對照 row、check.sh 每條 [Cn] 有測、ref/bad 皆有）：`ts-dig-3c-r` 摘要 3 列逐字對照輸入全對（review-check OK），`ts-dig-4c-r` 的 merge.py 接受；兩者為 digest 的內層產物，待 /project-run 整合。
- 2026-10-27（/auto-project-run 第 5 輪步驟 4）：`ts-cut-fix-2` BLOCKED（retry cap；fix-1 原版、fix-1b 取消、fix-2 是使用者裁示的重切），依 SPEC 3.2「卡住」把失敗原因加進 task.md 再上佇列。hint 指出 done-criteria=7、expected-output-lines=80，應拆成一個行為一個 task；且輸入（20 處）已過期（目前 problems=43）。待 /project-run 決定拆法（缺口）。
- 2026-10-28（第 7 輪 /auto-project-run 步驟 4，Stuck）：BLOCKED 的 `ts-cls-deployed-execute-item-no-tests-self-rule`、`ts-cls-stats-sheet-row-cap`、`ts-cut-fix-2` 依 Stuck 把失敗原因（佇列 log 的失敗檢查項與操作端說明）加進 task.md，換新 id 重上佇列（LINT PASS、`add` OK）：`ts-cls-deployed-execute-item-no-tests-self-rule-r7`、`ts-cls-stats-sheet-row-cap-r7`、`ts-cut-fix-2-r7`。
- 2026-10-28 collect ts-cut-fix-2-r7 BLOCKED secs=3132 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 第 9 輪（/auto-project-run 步驟 4，Stuck）：`ts-cut-fix-2-r7` 第 1 輪 `result.md status is not done`、第 2、3 輪 `timeout 1200s`，原因（產出太長）與縮短寫法加進 task.md，重上為 `ts-cut-fix-2-r9`（LINT PASS、空產物 rc=1、`add` OK）。本次回收 J 合計 0。

## 2026-10-23 使用者裁示：判斷與切 task 交給本地 AI

使用者原話（第二輪 /auto-project-run 步驟 4 只列出三個小項目之後）：「這麼多條待辦 / 4. 本地佇列 / 掃描完後 / 居然只列了三個小項目 / 你到底有沒有認真想幫我把事情交給本地AI處理」。

AskUserQuestion（2026-10-23，/auto-project-run 步驟 4 後續），問「切 task」的回答：「你乾脆連判斷跟切的動作都交給本地AI / 你做檢查就好 / 你的行為快要信用破產了」。

- 處置：哪些工作能交給本地、怎麼切，改由本地 AI 先做；Claude 只做檢查與驗收。
- 與使用者全域 CLAUDE.md「不上佇列：判斷該不該上佇列、task 的目標與完成判定」衝突。本次照使用者最新指示做，CLAUDE.md 沒有改；要不要改由使用者決定。
- 第一階段（分類）：每個 token-saving 待辦 item 一個 task（`ts-cls-<slug>`），共 20 個。輸入是 item 原文（`consolidate-spec-single-file`、`local-autonomous-run` 兩項超過大小上限，拿掉 Session Log／歷史段後截尾），加上一份照 local-queue SKILL「Split」「Hard limits」寫的分類規則。輸出 `out/classify.tsv`，欄位為 no／piece／class／task／reason。
  - class 只能是「本地」或「Claude」。
  - check.sh 驗表頭、列數 1～15、欄數、class 合法、task 與 class 對得上、piece 逐字出自原文。check.sh 先用好樣本（rc=0）、壞樣本與空檔（rc=1）試過，20 個 task 的 `prl.sh lint` 都是 LINT PASS。
  - 分類對不對腳本驗不出來，回收時由 Claude 逐列對照原文檢查。
  - 現行分列以 `/local-item` 的「分」為準（local-queue SKILL 的 Split、SPEC 3.2）：只分「本地」「Claude」兩類，產出 `out/split.tsv`（no／piece／label）；這裡的 `classify.tsv` 是當時的格式。
- 第二階段（切）：第一階段回收、檢查後，被接受的「本地」列再交給本地 AI 寫 task 目錄（task.md、check.sh、假資料，附參考實作與故意寫錯的實作）。機械驗收是 check.sh 對參考實作 rc=0、對錯誤實作 rc≠0，且 lint PASS。尚未上佇列。
- 上佇列前先確認 Mac mini Worker 狀態：`worker-ctl.sh status` 顯示 running，所以沒有重新拉起。

## 第一階段檢查（2026-10-23）

Claude 逐列看了 18 張表裡的 85 列標為「本地」的（第二階段的候選）；標為「Claude」的 116 列這次沒有逐列看。表格內 `#n` 是 `classify.tsv` 的 no。

| 判定 | 列 |
|---|---|
| 可接受 | auto-project-run-local-ai-item-digest #1 #2 #3 #4；auto-project-run-step-scripts #1～5 #10 #11（同一支盤點腳本，切得太碎，第二階段併成少數 task）；close-check-rumi-scan-scripts #1 #2 #4 #6～11；queue-j-column-numeric #1 #2 #3 #5；worker-loop-runner-without-claude #1 #2；local-autonomous-run #1 #2 #5；project-run-local-improve-in-use #1 #2 #3 #5 #11；consolidate-spec-single-file #6；dedupe-after-delegate-skill #5 #6 #8 #9；token-saving-slides-visual-check #7 #10 #12；auto-project-run-skill-provenance-wording-stale #4；readme-goal-missing-worker-autonomy、readme-goal-not-standalone、readme-two-h2-headings 共 13 列；deployed-project-run-stale-asset-set-step-ref #1 |
| 應為「Claude」（已有腳本） | archive-link-rewrite-on-move 全部 7 列：`auto-project-run/script/archive_item.py` 已在搬檔後改寫全專案連結，`check-state-items-consistency` 已報 DANGLING |
| 應為 「Claude」（需要判斷，或屬 Claude 寫的 check.sh） | close-check-rumi-scan-scripts #3（判定可否 commit）、#15；auto-project-run-local-ai-item-digest #8～10（寫 check.sh）、#13 #14；worker-loop-runner-without-claude #4（是實測）；local-autonomous-run #6（即 `/local-item` 本身）；token-saving-slides-visual-check #11（`/token-saving-check` 需要 subagent）、#13；consolidate-spec-single-file #4 #9 #11 |
| 退回（拿驗收條件當成工作） | high-level-planning-long-running-integration 全部 6 列 |

更正（2026-10-23 同日）：初版另有一類「不值得切（一個 grep、幾行修改）」，套的是 SKILL 舊規則「省下的不抵維護成本就不切」，但使用者 2026-10-23 已裁示不得以「只有幾行」「省下的不抵維護成本」為由不切，所以那 19 列已改判可接受。

分類端的系統性問題（寫進正式分類範本時處理）：

1. 輸入沒有現成腳本清單，所以 leave 幾乎判不出來。
2. 分不清剩下的工作和 Done criteria／描述句。

## 本地佇列

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-workspace/asset-maintain/token-saving/items/todo-auto-project-run-local-ai-item-digest.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-archive-link-rewrite-on-move | `delegate/ts-cls-archive-link-rewrite-on-move/out/classify.tsv` | 已回收 |
| ts-cls-auto-project-run-local-ai-item-digest | `delegate/ts-cls-auto-project-run-local-ai-item-digest/out/classify.tsv` | 已回收 |
| ts-cls-auto-project-run-skill-provenance-wording-stale | `delegate/ts-cls-auto-project-run-skill-provenance-wording-stale/out/classify.tsv` | 已回收 |
| ts-cls-auto-project-run-step-scripts | `delegate/ts-cls-auto-project-run-step-scripts/out/classify.tsv` | 已回收 |
| ts-cls-close-check-rumi-scan-scripts | `delegate/ts-cls-close-check-rumi-scan-scripts/out/classify.tsv` | 已回收 |
| ts-cls-consolidate-spec-single-file | `delegate/ts-cls-consolidate-spec-single-file/out/classify.tsv` | 已回收 |
| ts-cls-dedupe-after-delegate-skill | `delegate/ts-cls-dedupe-after-delegate-skill/out/classify.tsv` | 已回收 |
| ts-cls-deployed-execute-item-no-tests-self-rule | `delegate/ts-cls-deployed-execute-item-no-tests-self-rule/out/classify.tsv` | BLOCKED；2026-10-28 第 7 輪：失敗原因加進 task.md，重上佇列為 ts-cls-deployed-execute-item-no-tests-self-rule-r7 |
| ts-cls-deployed-execute-item-no-tests-self-rule-r7 | `delegate/ts-cls-deployed-execute-item-no-tests-self-rule-r7/out/` | 取消（task.md 的格式不是 SPEC 3.2 的 no／piece／label 分列；該 item 的分列改由 /local-item 的「分」重上） |
| ts-cls-deployed-project-run-stale-asset-set-step-ref | `delegate/ts-cls-deployed-project-run-stale-asset-set-step-ref/out/classify.tsv` | 已回收 |
| ts-cls-high-level-planning-long-running-integration | `delegate/ts-cls-high-level-planning-long-running-integration/out/classify.tsv` | 已回收 |
| ts-cls-local-autonomous-run | `delegate/ts-cls-local-autonomous-run/out/classify.tsv` | 已回收 |
| ts-cls-project-run-local-improve-in-use | `delegate/ts-cls-project-run-local-improve-in-use/out/classify.tsv` | 已回收 |
| ts-cls-queue-j-column-numeric | `delegate/ts-cls-queue-j-column-numeric/out/classify.tsv` | 已回收 |
| ts-cls-readme-goal-missing-worker-autonomy | `delegate/ts-cls-readme-goal-missing-worker-autonomy/out/classify.tsv` | 已回收 |
| ts-cls-readme-goal-not-standalone | `delegate/ts-cls-readme-goal-not-standalone/out/classify.tsv` | 已回收 |
| ts-cls-readme-two-h2-headings | `delegate/ts-cls-readme-two-h2-headings/out/classify.tsv` | 已回收 |
| ts-cls-stats-sheet-row-cap | `delegate/ts-cls-stats-sheet-row-cap/out/classify.tsv` | BLOCKED；2026-10-28 第 7 輪：失敗原因加進 task.md，重上佇列為 ts-cls-stats-sheet-row-cap-r7 |
| ts-cls-stats-sheet-row-cap-r7 | `delegate/ts-cls-stats-sheet-row-cap-r7/out/` | 取消（task.md 的格式不是 SPEC 3.2 的 no／piece／label 分列；該 item 的分列改由 /local-item 的「分」重上） |
| ts-cls-token-saving-check-v130-governance-backfill | `delegate/ts-cls-token-saving-check-v130-governance-backfill/out/classify.tsv` | 已回收 |
| ts-cls-token-saving-slides-visual-check | `delegate/ts-cls-token-saving-slides-visual-check/out/classify.tsv` | 已回收 |
| ts-cls-worker-loop-runner-without-claude | `delegate/ts-cls-worker-loop-runner-without-claude/out/classify.tsv` | 已回收 |
| ts-cut-dig-1 | `delegate/ts-cut-dig-1/out/` | 已回收 |
| ts-cut-dig-2 | `delegate/ts-cut-dig-2/out/` | 已回收 |
| ts-cut-dig-3 | `delegate/ts-cut-dig-3/out/` | 已回收 |
| ts-cut-dig-4 | `delegate/ts-cut-dig-4/out/` | 已回收 |
| ts-cut-dig-11 | `delegate/ts-cut-dig-11/out/` | BLOCKED（三輪都在執行端失敗（big-pickle 90 秒無輸出、space-bunny／cat-jam exit 1），沒有產物，task 本身未被證明有錯；改由 ts-cut-dig-11b 重寫） |
| ts-cut-dig-14 | `delegate/ts-cut-dig-14/out/` | 已回收 |
| ts-cut-dig-11b | `delegate/ts-cut-dig-11b/out/` | BLOCKED（[C5] ref 行數 16≠15、欄數 7≠6、逾時；改由 ts-cut-dig-11c 重寫，重切） |
| ts-dig-1 | `delegate/ts-dig-1/out/` | 已回收 |
| ts-dig-14 | `delegate/ts-dig-14/out/` | 已回收 |
| ts-dig-2 | `delegate/ts-dig-2/out/` | 已回收 |
| ts-dig-3 | `delegate/ts-dig-3/out/` | BLOCKED（兩輪 [C2][C3]：item 條列行被當成 slug 列、第 2 行 3 欄≠7；改由 ts-dig-3b 重寫） |
| ts-dig-4 | `delegate/ts-dig-4/out/` | BLOCKED（兩輪 [C2]：merge.py 以目前目錄而非 list 檔所在目錄開檔；改由 ts-dig-4b 重寫） |
| ts-cut-fix-1 | `delegate/ts-cut-fix-1/out/` | BLOCKED（Mac mini，C1～C5 連兩輪同樣失敗；輸入已過時，重切範圍待裁示，見 State Tracker 2026-10-26 第 3 點） |
| ts-cut-dig-11c | `delegate/ts-cut-dig-11c/out/` | 已回收 |
| ts-dig-3b | `delegate/ts-dig-3b/out/` | BLOCKED（兩輪 [C2][C3]：done_criteria 每個條目換行，各自成為 summary.tsv 一行，第 2 行 3 欄≠7；已備好 ts-dig-3c，setup OK 後上佇列） |
| ts-dig-4b | `delegate/ts-dig-4b/out/` | BLOCKED（兩輪 [C3]：第 2 個以後的批次檔把表頭當資料列，輸出表頭重複；已備好 ts-dig-4c，setup OK 後上佇列） |
| ts-dig-11 | `delegate/ts-dig-11/out/` | 已回收 |
| ts-cut-fix-1b | `delegate/ts-cut-fix-1b/out/` | 取消（2026-10-26 使用者裁示依 20 處重切，由 ts-cut-fix-2 取代） |
| ts-dig-3c | `delegate/ts-dig-3c/out/` | 取消（setup 未 OK 時已上佇列又撤下；2026-10-27 setup OK 後以 ts-dig-3c-r 重上，非失敗） |
| ts-dig-4c | `delegate/ts-dig-4c/out/` | 取消（setup 未 OK 時已上佇列又撤下；2026-10-27 setup OK 後以 ts-dig-4c-r 重上，非失敗） |
| ts-dig-3c-r | `delegate/ts-dig-3c-r/out/` | 已回收 |
| ts-dig-4c-r | `delegate/ts-dig-4c-r/out/` | 已回收 |
| ts-cut-fix-2 | `delegate/ts-cut-fix-2/out/` | BLOCKED（PRL BLOCKED task=ts-cut-fix-2 executor=mac-mini reason=retry cap: 3 rounds ran but gave a wrong or failed result; this task has done-criteria=7 expected-output-lines=80; hint: one behavior per task; add the failure reason to task.md, rewrite or split the task and put it back on the queue）；2026-10-28 第 7 輪：失敗原因加進 task.md，重上佇列為 ts-cut-fix-2-r7 |
| ts-cut-fix-2-r7 | `delegate/ts-cut-fix-2-r7/out/` | BLOCKED（PRL BLOCKED task=ts-cut-fix-2-r7 executor=mac-mini reason=retry cap: 3 rounds ran but gave a wrong or failed result; this task has done-criteria=7 expected-output-lines=80; hint: one behavior per task; add the failure reason to task.md, rewrite or split the task and put it back on the queue）；2026-10-28 第 9 輪：執行端 delegate-report 的實際訊息加進 task.md，重上佇列為 ts-cut-fix-2-r9 |
| ts-cut-fix-2-r9 | `delegate/ts-cut-fix-2-r9/out/` | 待回收 |

## 2026-10-23 分列逐列對照（/auto-project-run 步驟 4）

- 以本項的「第一階段檢查」為準（2026-10-23 使用者裁示），本段是 /auto-project-run 另一份逐列結果，只作對照；已上佇列的 `ts-cut-*` 依本段的接受列切出。
- 回收：`ts-cls-auto-project-run-local-ai-item-digest` PASS，56 秒，opencode/big-pickle，J 1607。操作端重跑 check.sh rc=0，產物在 `delegate/ts-cls-auto-project-run-local-ai-item-digest/out/classify.tsv`。
- Claude 逐列對照原文檢查：
  - 接受：1、2、3、4、11、14。
  - 不另切：8、9、10 是摘要 task 的 check.sh 檢查項，已含在 `ts-cut-dig-3` 要寫的 check.sh 裡；13 只是執行既有工具 `token-window.py`，沒有要寫的東西。
  - 5、6、7、12、15 分為 「Claude」，正確。
- 已上佇列：`ts-cut-dig-1`、`ts-cut-dig-2`、`ts-cut-dig-3`、`ts-cut-dig-4`、`ts-cut-dig-11`、`ts-cut-dig-14`（見 `## 本地佇列`）。第二階段：每個被接受的列上一個本地 AI task（`ts-cut-<簡稱>-<列號>`），寫出 task 目錄（task.md 的主要段落、check.sh、假資料、參考實作、錯誤實作）；該 task 的 check.sh 驗證組好的 task 對空產物 rc≠0、套參考實作 rc=0、套錯誤實作 rc≠0。回收後 Claude 再跑 `prl.sh lint` 確認 LINT PASS，通過才把產出的 task `add` 上佇列。範本在 `delegate/_tools/cut-task/`。43 個 task 上佇列前都跑過 `prl.sh lint`，全部 LINT PASS。

## 2026-10-23 第一階段回收數據與第二階段上佇列（/auto-project-run 步驟 4）

| task | secs | model | J |
|---|---|---|---|
| `ts-cls-archive-link-rewrite-on-move` | 96 | opencode/big-pickle | 1472 |
| `ts-cls-auto-project-run-local-ai-item-digest` | 56 | opencode/big-pickle | 1607 |
| `ts-cls-auto-project-run-skill-provenance-wording-stale` | 86 | opencode/big-pickle | 533 |
| `ts-cls-auto-project-run-step-scripts` | 83 | opencode/big-pickle | 3272 |
| `ts-cls-close-check-rumi-scan-scripts` | 108 | opencode/big-pickle | 1888 |
| `ts-cls-consolidate-spec-single-file` | 114 | opencode/big-pickle | 1735 |
| `ts-cls-dedupe-after-delegate-skill` | 139 | opencode/big-pickle | 2014 |
| `ts-cls-deployed-project-run-stale-asset-set-step-ref` | 99 | opencode/big-pickle | 540 |
| `ts-cls-high-level-planning-long-running-integration` | 69 | opencode/big-pickle | 982 |
| `ts-cls-local-autonomous-run` | 129 | opencode/big-pickle | 4762 |
| `ts-cls-project-run-local-improve-in-use` | 65 | opencode/big-pickle | 1498 |
| `ts-cls-queue-j-column-numeric` | 77 | opencode/big-pickle | 626 |
| `ts-cls-readme-goal-missing-worker-autonomy` | 179 | opencode/big-pickle | 1079 |
| `ts-cls-readme-goal-not-standalone` | 47 | opencode/big-pickle | 473 |
| `ts-cls-readme-two-h2-headings` | 191 | opencode/big-pickle | 813 |
| `ts-cls-token-saving-check-v130-governance-backfill` | 286 | opencode/big-pickle | 760 |
| `ts-cls-token-saving-slides-visual-check` | 313 | opencode/big-pickle | 1058 |
| `ts-cls-worker-loop-runner-without-claude` | 234 | ollama/qwen3.5-9b-16k | 2071 |
| 小計 | 2371 | PASS 18、BLOCKED 2 | 27183 |

- `ts-cls-deployed-*` 兩項的 item 已移出 token-saving，`ts-cls-archive-link-rewrite-on-move`、`ts-cls-stats-sheet-row-cap` 的 item 已併入 [todo-archive-mechanism](/home/jenkins/agent-workspace/asset-maintain/project-running-maintain/items/todo-archive-mechanism.md)，都不切第二階段。
- 第二階段：每個被接受的列上一個本地 AI task（`ts-cut-<簡稱>-<列號>`），寫出 task 目錄（task.md 的主要段落、check.sh、假資料、參考實作、錯誤實作）；該 task 的 check.sh 驗證組好的 task 對空產物 rc≠0、套參考實作 rc=0、套錯誤實作 rc≠0。回收後 Claude 再跑 `prl.sh lint` 確認 LINT PASS，通過才把產出的 task `add` 上佇列。範本在 `delegate/_tools/cut-task/`。43 個 task 上佇列前都跑過 `prl.sh lint`，全部 LINT PASS。
- 第二階段由模型寫 check.sh，與 local-queue SKILL「Claude writes `check.sh` and any fake data」不同；這是照 2026-10-23 使用者裁示與 `commands/auto-project-run.md` 步驟 4 第 3 點做的，由 Claude 回收時驗參考實作與錯誤實作把關。使用者已裁示以 command 為準，見下一段。

- 2026-10-23 AskUserQuestion（/auto-project-run 步驟 6 發布前，發現另一個 session 已於 `d97053e6` 回收同一批並寫了「第一階段檢查」）：
  - 問「已上佇列的 40 個 ts-cut-*（第二階段）怎麼處理？」，使用者選「保留照跑」。
  - 問「digest item 上兩份第一階段逐列檢查怎麼並存？」，使用者選「以遠端那份為準」。
  - 問「local-queue SKILL 寫「Claude writes check.sh and any fake data」，command 步驟 4.3 則交給模型寫。以哪個為準？」，使用者選「以 command 為準，開 item 改 SKILL」，開 [dropped-local-queue-skill-check-sh-author](/home/jenkins/agent-workspace/asset-maintain/token-saving/archive/dropped-local-queue-skill-check-sh-author.md)。

## 2026-10-23 對應機制（/auto-project-run 步驟 3）

- 症狀之一：判斷與切要靠 Claude 讀完整 item。機制面見 [todo-local-dispatch-mechanism](/home/jenkins/agent-workspace/asset-maintain/token-saving/items/todo-local-dispatch-mechanism.md)（分列與切由 `/local-item` 交給本地 AI，Claude 只檢查）；本項仍留在待辦。

## 2026-10-23 基礎概念與檢查（使用者裁示）

使用者原話：

- 「A 要改，基礎方向有偏離 / 1. SPEC 不要加歷程 / 2. Claude 重切，上限 2 次 不要那邊自己硬加次數自己搞自己 / 不減少該功能目標的前題下簡單化，不要自己加限制 / 3. 2.2 路徑 B 表第 77 行 切 task、寫 check.sh：Claude 主導；Worker 不做 本地 AI 分列 / 5.1 第 272 行 本地模型不切分、不訂驗收標準 本地 AI 分列 / 還有好幾個 / 主要目標是要寫上列表給 AI 工作，不是在那邊多限制只能誰做 / 基礎要求就是你是高階管理者 / 你負責把本地AI功能用到極限，他真的辦不到你再動手幫他 / 不減少該功能目標的前題下簡單化，不要自己加限制」
- 「我準備把剛剛處理 A 的概念，依照基礎概念為準，不要自己發行限制 / 這個檢查加到 toke-saving-check，避免以後偏移 / 另外 / /home/jenkins/agent-framework/commands/gate-maintain.md / 也有類似的概念檢查在裡面 / 幫我兩邊處理邏輯互補整理成一致 / 先給我你整理的結論」
- 「可以 照這個做 / 先記錄到 item / 你負責做 token-saving 這邊 / gate-maintain 存成 item 給我 prompt，我叫另外一個 session 做」

共同原則（token-saving 與 gate 用同一句核心）：不減少該有的目標或驗證，在這個前提下簡單化；不自己加 SPEC 或使用者裁示以外的限制或機制（次數上限、「只能由誰做」的條文，或用刪題、合併就能替代的題目、腳本、規則）。token-saving 再加一層：能交本地 AI 的工作都交給它，Claude 只檢查、做最終驗收，本地 AI 真的辦不到才動手。安全類硬規則（執行端不持 git 憑證、本地端不改 Contract 也不決定最終驗收、不可逆動作前讀原文確認）有 SPEC 出處，不算自加限制。

互補分工：gate 的 qa-21 看本次 diff（已有）；`/gate-maintain` 加 maintain-6 看現狀（另一個 session 做，見 project-running-maintain `todo-gate-maintain-no-self-added-limits-question-20261023`）；`/token-saving-check` 加 ts-10 看現狀，token-saving 的 diff 由 qa-21 涵蓋。

本 session 要做（token-saving 這邊）：

1. A：SPEC 照上述原則改寫，不加歷程段與日期註記、不寫次數；2.6 改寫成共同原則加 token-saving 那一層（ts-10 的出處）；2.2、2.3、3.1、3.2、3.3、3.5、4.3、5.1、9、10 的「Claude 切／重切、上限 2 次、本地模型不切分、幾行的小任務」等改成給本地 AI 的工作列表與卡住步驟。
2. B：`todo-local-dispatch-mechanism` 第 26 行同樣改法，不寫次數。
3. agent-framework 一輪（/execute-division，發布前請使用者裁示）：C 範本 `claude-md/local-ai-delegate.md` 第 4、5 行；D local-queue SKILL 卡住步驟拿掉「two failed rewrites」（v0.4.1，`tests/run-all.sh` 同步）；token-saving-check 加 ts-10、ts-2 拿掉「within the cap」（v1.4.0，README 加 bullet，command 題號範圍同步）。
4. 跑 `/token-saving-check` 到 TS PASS。

## 2026-10-24 對應機制（/auto-project-run 步驟 3）

- 2026-10-24（/auto-project-run 步驟 3）：本項佇列 task 反覆 BLOCKED 是兩個機制缺口的症狀：[todo-free-models-unusable-fallback-all-to-9b](/home/jenkins/agent-workspace/asset-maintain/token-saving/items/todo-free-models-unusable-fallback-all-to-9b.md)（免費模型不可用，全部落到 9b）、[todo-local-classify-precision-9b](/home/jenkins/agent-workspace/asset-maintain/token-saving/items/todo-local-classify-precision-9b.md)（9b 產出只過格式不過語意）。本項照常留在待辦。
- 2026-10-25（A～D）：A 完成；C 發布 agent-workspace `bbec1157`；B 發布 agent-framework `7e3069a`（local-queue v0.4.4、local-ai-delegate v0.9.2；第一次上傳被 baseline guard 擋，依使用者「用 synology-git-backend 處理」以 origin/master 重讀、重套後走一般上傳，未用強制旗標），`/framework-install` 後 Verify 40/41 OK。D 等 `ts-cut-fix-1`：Mac mini Worker 停了一段時間，使用者已重開；`ts-cut-dig-11c` 已 PASS 並由另一個 session 回收。另記：local-ai-delegate offline selftest 約 6 分鐘、最後一行是 `PASS` 不是 `GREEN`；slides `build.js` 換行由 CRLF 改 LF；local-ai-delegate README 第 5 行「最後 Claude 自己做」可能與 SPEC 2.3 衝突，未處理。

## 2026-10-26 使用者裁示：ts-1 修正在本項依 20 處重切

- 2026-10-26（/auto-project-run 步驟 7）：State Tracker「卡住的問題」第 3 點，使用者裁示「digest 項內依 20 處重切」：不交給 [todo-ts1-mismatch-fix](/home/jenkins/agent-workspace/asset-maintain/token-saving/archive/merged-ts1-mismatch-fix.md)，在本項以目前 origin/master 重跑 ts-1 的 20 處重產 `lines.tsv`、`versions.txt`、`ts1.txt` 與該列 piece，由本地 AI 重切 `ts-cut-fix-2`。第 4 點的範圍疑問同時定案（ts-1 修正屬本項）。重切依第 1 點等本機 setup OK 後上佇列。


- 2026-10-27（/auto-project-run 步驟 4）：`/framework-install` 後 `local-ai-delegate-setup` 為 OK；先前擱置的 task 在佇列上已是「取消」（`queue.py add` 拒絕重複 id），以新 id `ts-dig-3c-r`、`ts-dig-4c-r` 重上佇列（內容不變，`prl.sh lint` LINT PASS）。 補記 `ts-cut-fix-1b`／`ts-dig-3c`／`ts-dig-4c` 三列（collect 對帳 MISSING-IN-ITEM）。

## 2026-10-27 /token-saving-check 重跑 ts-1（problems=43）

- 2026-10-27（/simply-check 上線後的 /token-saving-check）：以 origin/master `feea5055` 的專案副本重跑 `check-token-saving.py`，MECHANICAL FAIL problems=43（10-26 裁示時為 20）。依 /token-saving-check 步驟 6，屬本項 `ts-cut-fix-2` 範圍的漂移記在這裡、該次不修。分布：`relative-links: SPEC.md` 1、`relative-links: STATE.md` 1、`relative-links: items/todo-archive-mechanism.md` 2、`relative-links: items/todo-auto-project-run-step-scripts.md` 3、`relative-links: items/todo-close-check-rumi-scan-scripts.md` 2、`relative-links: items/todo-dedupe-after-delegate-skill.md` 2、`relative-links: items/todo-free-models-unusable-fallback-all-to-9b.md` 1、`relative-links: items/todo-local-autonomous-run.history.md` 5、`relative-links: items/todo-local-autonomous-run.md` 6、`relative-links: items/todo-local-dispatch-mechanism.md` 2、`relative-links: items/todo-queue-j-column-numeric.md` 1、`relative-links: items/todo-readme-goal-missing-worker-autonomy.md` 1、`relative-links: items/todo-readme-goal-not-standalone.md` 1、`relative-links: items/todo-readme-two-h2-headings.md` 1、`relative-links: items/todo-token-saving-slides-visual-check.md` 1、`relative-links: items/todo-worker-loop-runner-without-claude/item.md` 11、`state-items-consistency: ORPHANED` 1、`upstream-versions: upstream project-run` 1。
- 新增的部分：`items/todo-worker-loop-runner-without-claude/` 改成資料夾形式後，`item.md` 內 11 條同層相對連結（`todo-*.md`、`../archive/*`）少一層 `../`；`todo-local-autonomous-run.history.md` 5 條；`todo-free-models-unusable-fallback-all-to-9b.md` 連到 synocam 專案的跨專案連結（副本只含本專案，是否算斷連結待判）；`items/README.md` 被一致性檢查判為 ORPHANED。`STATE.md` 的 `archive/20261006-source-planning-docs/` 實際位置是 `sources/20261006-planning-docs/`。SPEC 開頭上游仍寫 project-run v3.8.6，部署為 v3.10.4。
- `ts-cut-fix-2` 的輸入（20 處）已過期，重切前要以當時的 origin/master 重產。

## simply-check（2026-10-28，第 8 輪 /auto-project-run 步驟 1）

simply-1 | no | evidence: items/todo-auto-project-run-local-ai-item-digest.md:39, :44; SPEC.md §2.6, §3.2 | deviation: Done criteria line 44 fixes a spot-check count ("抽查 3 項"), and neither the SPEC nor the user's words give that number. Line 39 adds an "only the caller may edit `commands/auto-project-run.md`, not the model" clause. That clause has no source: the SPEC §3.2 hard limit only covers change decisions made by scripts and the read-the-original check before irreversible actions. SPEC §2.6 forbids adding "只能由誰做" clauses.

依 simply-check「Fixing a no」交由本 item 的 /project-run 處理：刪掉沒有出處的限制，或把使用者原話補進 USER-PROMPT.md，不新增機制補償。

## simply-check（2026-10-28，第 9 輪 /auto-project-run 步驟 1）

simply-1 | no | evidence: items/todo-auto-project-run-local-ai-item-digest.md:39, :44; SPEC.md §2.6, §3.2 | deviation: Line 44 still sets a fixed spot-check count ("另外抽查 3 項"), and neither the SPEC nor the user's words give that number. Line 39 still says "`commands/auto-project-run.md` 的修改由呼叫端做，不交給模型", an "only X may do this" clause with no source: the SPEC §3.2 hard limits cover only script-decided changes and reading the original before irreversible actions, and §2.6 forbids such clauses. Both lines are unchanged since the 2026-10-28 round-8 no.

依 simply-check「Fixing a no」交由本 item 的 /project-run 處理：刪掉沒有出處的限制，或把使用者原話補進 USER-PROMPT.md，不新增機制補償。

## 2026-10-29 自 token-saving 移入（/auto-project-run 負責範圍檢查，拆開處理）

- 原專案：`/home/jenkins/agent-workspace/asset-maintain/token-saving`（原路徑 `items/todo-auto-project-run-local-ai-item-digest.md`）。
- 判定依據：本項混了兩件事。(a) 分批／摘要／合併腳本與改 `commands/auto-project-run.md` 步驟 1：space-install `README.md`「範圍」寫明 `commands/auto-project-run.md` 與 `skill/auto-project-run/`「2026-10-28 使用者裁示納入」。(b) 2026-10-26 裁示留在本項的「修 /token-saving-check ts-1（SPEC 版本行與斷連結）」：改的是 token-saving 自己的 `SPEC.md` 等檔，與 token-saving 的 `items/todo-token-saving-check-20261028-spec-stale-and-project-run-version-drift.md` 改同一批檔。
- 使用者 2026-10-29 回答原文：「拆開處理（建議）」（選項說明：(a) 摘要那半整份移到 space-install；(b) ts-1 那半併入 token-saving 的 todo-token-saving-check-20261028，兩邊都留紀錄）。
- 處置：本檔移往 `/home/jenkins/agent-space-rumi/project/space-install/items/`（檔名不變），space-install 只承接 (a)。(b)（含 `ts-cut-fix-2` 系列 task）已寫進 token-saving 的 `items/todo-token-saving-check-20261028-spec-stale-and-project-run-version-drift.md` 文末，本專案不再處理。
- 檔內原本的相對連結已改成 token-saving 的 NAS 絕對路徑。本地 AI task 檔留在 `/home/jenkins/agent-workspace/asset-maintain/token-saving/delegate/<task-id>/`（摘要那半的產物如 `ts-dig-1/out/batch.py`、`ts-dig-3c-r/out/summary.tsv`、`ts-dig-4c-r/out/merge.py`）；佇列表上的列 B 欄仍是舊路徑。
