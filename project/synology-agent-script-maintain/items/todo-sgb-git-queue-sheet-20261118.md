# sgb 發布排隊：多台電腦搶 NAS 鎖時，用試算表分頁排隊並看得到誰拿到鎖

- 建立：2026-11-18（一般 session，使用者要求設計機制）
- 類型：新功能（synology-git-backend）
- Priority：高

## 使用者原話

> 現在有四個 session 都在等 git 上船卡住 / 其他三個都指向你 / 這件事情我們怎麼用機制處理? / 我想要在 https://office.synology.com/oo/r/16hxfbz5j4kWqgimnzrCbcQAGCzTOnHu#tid=13 / 裡面開一個分頁用來記錄誰準備要git 處理的排隊機制 / 可以參考 https://office.synology.com/oo/r/1AMaqSLfPRONg4ef2LGxvxiq22gFPl5l#tid=2 的運作方式 / 這樣可以避免多台同時搶一個資源，我也比較容易看到現在是誰拿到了鎖

> 這個會有多台電腦同時在運作 / 不會只有本地端 / 加上這個考量再給我方案

> （架構）試算表當排隊本體

> （看板欄位）不需要太複雜 / 主要目的是排好隊不要打架

> 要有個 result 欄位 / 記錄結果，例如正常結束 / 被誰誤推，被誰誤刪，被誰插隊卡住，等等各式各樣問題記錄 / 方便往後除錯改進

## 現況（2026-11-18 讀碼）

- `synology-git-backend.ps1` 的 `Enter-RemoteLock`（約 937 行）：每個 mutating action 各自在 NAS 拿 `/tmp/.sgb-lock-<RemoteRoot>` mkdir 原子鎖，owner 檔內容 `COMPUTERNAME:PID:epoch:rand8`；拿不到就退避重試，預設 `LockTimeoutSec = 90` 秒後 `LOCK_TIMEOUT`；owner 心跳超過 600 秒才可被搶。
- 缺口：
  1. 看不到誰持有、誰在等（只有逾時時錯誤訊息帶 owner）。
  2. 沒有先來後到，退避中的呼叫端誰先撞到誰拿。
  3. 鎖只涵蓋單次呼叫；要連續呼叫多次的工作（例如 2026-11-18 token-saving 2058 個路徑分 15 批上傳）每批之間會被他人插入 commit，反覆 `UPLOAD_BASE_STALE`。
- 參考表「本地 AI 背景運作表格」（`1AMaqSLfPRONg4ef2LGxvxiq22gFPl5l`）的「佇列」分頁（sh_2）：一列一個 task，狀態欄＋機器＋開始時間，`queue.py set_row` 每次寫入前重新以 id 找列（列只 append）；其安全靠同時只有一個 Worker，試算表寫入本身不是原子。

## 使用者裁示（2026-11-18）

1. 排隊本體放在試算表「常用資料紀錄」（`16hxfbz5j4kWqgimnzrCbcQAGCzTOnHu`）新分頁；要考慮多台電腦同時運作。
2. 排隊表讀寫失敗（Office 連不上、該機沒登入 synoagentcli）時，照樣只靠 NAS 鎖發布，印一行警告。
3. 持有者心跳逾時沿用 600 秒（與 NAS 鎖一致）。
4. item 放 synology-agent-script-maintain。
5. 看板從簡，目的只是排好隊不要打架。
6. 要有「結果」欄，記錄每次的結果（正常結束、被誰誤推、被誰誤刪、被誰插隊卡住等），方便日後除錯改進。

## 設計（待 Contract 定稿）

- 分頁「git 排隊」，A～H：號碼牌（`COMPUTERNAME:PID:rand8`）｜機器｜repo（RemoteRoot）｜動作｜狀態（等待／持有／完成／逾時）｜進場時間（UTC）｜心跳（UTC）｜結果。
- 結果欄（裁示 6）：每列結束時寫一行「代碼＋對象」，對象一律寫對方號碼牌或 commit／作者，能指名就指名。初版代碼：
  - `OK`：正常結束（附發布的 commit）。
  - `FAIL:<sgb 錯誤代碼>`：sgb 本身失敗（如 `UPLOAD_BASE_STALE`、`SSH_UNREACHABLE`），附摘要。
  - `CUT_IN:<對方 owner>`：輪到自己時 NAS 鎖被不在表上（或排在後面）的人拿著——被插隊。
  - `PUSHED_UNDER:<commit 作者/訊息>`：持有期間上游多出不是自己的 commit——被誤推（整段持有中尤其要記）。
  - `ROW_LOST` ／ `ROW_CHANGED:<看到的內容>`：自己的列不見或被改——被誤刪／誤改。
  - `STOLEN:<對方號碼牌>`：自己持有中心跳逾時，鎖或列被人接手。
  - `STALE_TAKEOVER:<原持有者>`：自己把逾時列標「逾時」並接手時，在對方列寫的結果。
  - `SHEET_DOWN`：表讀寫失敗、退回只靠 NAS 鎖（寫不了表時改印在 sgb 輸出，下次寫得到時補記）。
  - `LOCK_TIMEOUT:<owner>`：放棄等待。
- 代碼清單只是初版；遇到沒有對應代碼的狀況寫 `OTHER:<描述>`，日後依累積紀錄再增代碼。
- 排隊：mutating action 進 `Enter-RemoteLock` 前 append 一列「等待」；之後每次寫入都重新以號碼牌找列（同 `queue.py set_row`）。
- 輪到：讀整表，同 repo、狀態為等待／持有且心跳在 600 秒內的列裡，自己是最上面一列才去拿 NAS 鎖；心跳過期的列由讀到的人標「逾時」。等待中定期更新自己的心跳。
- 持有：拿到 NAS 鎖後標「持有」；原本的 `Update-RemoteLockHeartbeat` 時順便更新心跳；`Exit-RemoteLock` 後標「完成」。
- NAS 鎖保留為最後保底：試算表非原子，兩台同時判定自己第一時仍由 mkdir 鎖互斥。
- 整段持有：新增 `queue-hold`／`queue-release` 動作回傳號碼牌，mutating action 帶 `-QueueToken` 時不另排隊，讓分批上傳整段不被插隊。
- 多台電腦：各台 Windows 都用 space-install 部署的同一份 sgb，改 sgb 即全涵蓋；各台需 synoagentcli 已登入，沒登入的退回只靠 NAS 鎖（裁示 2）。
- 已知限制：各機時鐘有偏差，600 秒判準容得下一般偏差；試算表列只 append 會越來越長，是否清舊列待 Contract 決定。

## 執行指示

# 第 1 段：sgb 排隊機制

依 `[[asset-set]]` + `[[execute-division]]` 修改 `agent-space-rumi/skill/synology-git-backend`（governed asset，不直接改）：先寫 Contract（上方設計＋裁示 1～5 為依據），再 TDD 實作、補 tests（含表讀寫失敗退回 NAS 鎖、兩列同 repo 依序、逾時列被跳過、`-QueueToken` 整段持有、結果欄每個代碼各一個情境），SPEC（`Synology-git-backend-SPEC.md`）同步，最後 /sgb-spec-gate。

## 待裁決

（無）

## State Tracker

| 日期 | 狀態 | 說明 |
|---|---|---|
| 2026-11-18 | OPEN | 開 item、記錄裁示 1～6 與設計（含結果欄代碼初版）；尚未動 sgb |
| 2026-11-18 | IMPLEMENTED | 第 1 段完成並發布 commit 40feca68（sgb v2.32.0）：新增 `git-queue-sheet.ps1`、`queue-hold`／`queue-release`、結果欄代碼 OK/FAIL/LOCK_TIMEOUT/CUT_IN/PUSHED_UNDER/ROW_LOST/ROW_CHANGED/STOLEN/STALE_TAKEOVER/SHEET_DOWN；SPEC 第 3 節補一行；放寬兩支 base 已 RED 的 self test 版本釘死。驗證：spec-gate 機械檢查 mismatches=0、self tests 33/33、offline 22/22（live 19 支未跑）；verify-published OK、NAS 主樹已 merge-ff。未做：/sgb-spec-gate 的 sgb-2..9 是非題、/gate-qa、實機多台試算表排隊。 |
