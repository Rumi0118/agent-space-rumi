# 11-28 早輪第一輪調度室「一鍵領取」找不到 4 圈 → 沒產生 GF2Send → 排程器整輪重跑（多花約 50 分）

建立：2026-11-28 08:5x（`/game-log-review gf2`）。狀態：未結案；review 不改程式。與舊 `done-livingroom-operations-room-claim-force-break-rerun.md`（10-02 同型）分開記，新發生一次。

## 事實（來源：主 log `GF2_2026-11-28_Log.txt`、Detail `GF2_2026-11-28_Log.txt`、`game-scheduler_2026-11-28_Log.txt`）
- 第一輪 06:18:48 起（`EnterGame_LoginOk laps=3`）。Detail：`1753837787588.png`（一鍵領取）在 06:23:24、06:24:06、06:24:53、06:25:40 各一次 `Not Found`（每次伴隨 `GF2Send ... not exists`），06:26:27 第 5 次 `Not Found` 後主 log `Get operations room force break`。
- 第一輪 07:22:09 `GF2_End` 時 `GF2Send_2026-11-28_Log.txt not exists`；排程器 07:26:22 `GF2 finished` 同一 tick 又 `Triggered GF2`。
- 第二輪 07:27:44→08:17:53（約 50 分）：07:31:02 `1753837787588.png` 一次就 `Found`，07:31:12 `GF2Send created`；08:17:52 `detected`，之後排程器 `GF2 skip: done today`。
- 時間：第一輪約 63 分、第二輪約 50 分，早輪合計約 113 分；11-27 早輪單輪 10:37→12:01 約 84 分。
- 06:23~06:26 之間沒有截圖（Detail 06:22:32 `LRDaily8s.png` 之後下一張是 06:27:28 `DispatchPageIn`）；06:21:26 的 `BackTitleStuck2.png` 畫面是遊戲載入 96%，與一鍵領取無關。

## 不能說
- 不能說一鍵領取找不到的成因（沒有該段畫面）；與 10-02 那次是否同因未證實。
- 不能說第二輪有害：它完成了當天內容並產生完成檔；影響只有多佔用 RemoteRun_lock 約 50 分（其間 Ankulua 07:26 觸發後的等待沒量）。

## 後續
- 要處理走 `/game-fix gf2`；先補該段畫面存證（目前沒有），再判斷。
## 補充（2026-11-28 22:2x，第二次 review）
- 先前懸而未決的「排程器 05:01:22 `Triggered GF2 (PID=6476)`、GF2 log 卻 06:18:48 才開始」已解：`Nikke_2026-11-28_Log.txt` 顯示 Nikke 04:04:56 持鎖、06:18:35 `RemoteRun_lock.txt deleted`，GF2 06:18:48 取得鎖；05:01→06:18 是正常排隊等鎖（約 77 分），與調度室找不到無關。
- 晚輪（19:25:04→20:13:42，約 48.6 分）沒有出現同症狀：`GF2Send` 於 19:28:27 `detected`，且該輪 `Get operations room already finish`。

## 2026-12-02 10:2x /game-log-review gf2（再現）
- 12-02 早輪 08:35:23 起：08:45:42 `Room end`→`GF2Send not exists` ×4（08:45:42/46:02/46:20/46:38）→08:46:57 `Get operations room force break`→08:47:24 `Get dispatch revenue reawrd`。`GF2Send` 沒建立，GF2 本輪 09:43:08 結束時 `not exists`，排程器 09:44:12 重新觸發 GF2（09:44:49 起排鎖）。
- 畫面存證：Detail `084742_DispatchGuardFa.png`（調度畫面、一鍵領取鈕在畫面上、畫面上方有 Chrome「「Claude」已開始為這個瀏覽器偵錯」橫幅）；08:51:08 截圖同樣有橫幅，08:52:35 沒有。
- 事實限制：橫幅與找不到一鍵領取同時出現，但只觀察到時間重疊；有橫幅時內容下移約 56 px 是量到的（本日截圖），是否導致模板不符未驗證。本機另一個 session（Gmail 篩選器規則整理）用過 claude-in-chrome 工具，是否為橫幅來源未查證。
- 不能說：不能說橫幅是成因；不能說已修。要處理走 `/game-fix gf2`，先確認 08:45 前後橫幅是否存在（目前只有 08:47 起的截圖）。

## 2026-12-02 11:2x 使用者裁示：影響等級（原話）
- 使用者：「這個狀況對於整體時間花費影響非常大／他沒有完成等於整個流程要重跑／至少就要多花一個小時／對於有一個 item 負責要處理加速流程／是嚴重的拖累」。
- 已知發生：11-28（重跑約 50 分）、12-02（排程器 09:44:12 觸發重跑）；10-02 另有同名舊 item（`done-livingroom-operations-room-claim-force-break-rerun.md`）。不能說發生率，樣本不足。
- 方向（待 `/game-fix gf2` 實跑驗證，非已修）：`GF2.py:343–362` 迴圈 `tmp>3` 即 `force break` 放棄，等於逾時跳過；規則 10（使用者 2026-11-12「我接受逾時重試，不接受逾時跳過」）要求逾時只能復原重試。出處只有這一條，沒有其他附加限制。

## 2026-12-02 23:5x 補查：橫幅時間
- 另一個 session（14824d34，Gmail 篩選器整理）的 claude-in-chrome 呼叫涵蓋 08:40:58～08:50:40，包住本次失敗 08:45:42～08:46:57；使用者當天指出該橫幅讓畫面下移、按鈕點錯（`finance/gmail-filter-rules/requirements-raw.md` 2026-12-02 執行階段）。上方「是否為橫幅來源未查證」「08:45 前後是否存在」以此補上：呼叫時間重疊，加 08:47 起截圖有橫幅。
- 同日 R2（11:48:09）調度室成功、GF2Send 建立。
- 仍未驗證：橫幅下移是否就是模板比對失敗的原因。11-28 那次是否有橫幅沒查。
- 不論橫幅成因，`force break` 放棄即整輪重跑的問題仍在（`game-fix/items/todo-force-break-exit-skips-finish-file-rerun-20261202.md`）。

## 2026-12-03 10:0x /game-log-review gf2（同一早上連兩輪）
- R1：`1753837787588.png`（一鍵領取）06:16:24、06:17:13、06:18:01、06:18:50 `Not Found` → 06:18:50 `Get operations room force break`。
- R2：07:24:53、07:25:42、07:26:30、07:27:18 `Not Found` → 07:27:18 force break。
- R3：08:17:50 一次 `Found`，08:17:59 確認圖 `Found`、`GF2Send created`。三輪之間 `GF2.py` 沒改（mtime 11-28 00:08:38）。
- Claude Code 各 session transcript 裡，12-03 06:10~09:00 沒有 claude-in-chrome 工具呼叫（最後一段 00:00:56~00:23:20）；06:19:55 `DispatchPageIn` 截圖沒有偵錯橫幅。→ 12-02 的「橫幅重疊」不能解釋今天兩次；其他橫幅來源未查。
- 兩次失敗當下都沒有截圖，成因仍不知道。累計已記錄：11-28、12-02、12-03 兩次（另 10-02 舊 item）。
- 構想（走 `/game-fix gf2`）：①失敗當下存截圖，補成因證據（規則 1、initiative「資訊不足就想辦法補」）；②依規則 19，force break 出口視同逾時跳過，改成復原後再試。

## 2026-12-04 08:2x /game-log-review gf2
- 早輪 `GF2Send` 06:19:46 一次建成，無 `force break`。僅表示今天沒重現，沒有改過程式，原因仍未知。

## 2026-12-06 /game-log-review gf2
- 12-06 早輪 `GF2Send` 07:03:33 第一次建成，沒有重現；新加的 `_OpsClaimNotFound` 截圖分支沒走到。
- 12-05 23:25 單跑（當日已領過）`Detail\232551_OpsProbe.png`：點進調度室後是調度地圖頁（本週派遣次數 25/25），沒有彈窗也沒有一鍵領取鈕。這是「沒東西可領時」的畫面；失敗那幾次沒有截圖，不能說兩者相同。
- 待下一次失敗的 `_OpsClaimNotFound` 截圖與此比對。

## 2026-12-06 11:40 /game-fix 判斷
- 12-06 早輪 07:03:33 一次就領到並建立 `GF2Send`，`Detail` 下沒有 `*_OpsClaimNotFound` 截圖＝目前沒有失敗樣本。
- 失敗當下的 `_OpsClaimNotFound` 存證已在主流程（`LivingRoomNew` 領取 else 分支）。沒有失敗畫面前，不能判斷「找不到按鈕」是「沒東西可領」還是「畫面沒開」；若直接加 BackTitle＋重開機升級，「沒東西可領」時會白白重開遠端機，影響排程。
- 處置：維持觀察，等下次失敗的截圖再轉 state flow（規則 19 的目標不變：不得用 force break 跳過完成檔）。

## 2026-12-11 /game-fix --all gf2 處理（規則 10／19）
- 新增 `OpsClaimNew()`（state flow：OpsRoom→Claim→Confirm；外層最多 4 輪，失敗→BackTitle 重進，第 4 輪前 `RebootRemoteByChrome`，4 輪都不行才記 `Ops claim FAILED after 4 rounds incl. reboot` 並回 False），`LivingRoom()` 舊的 `while True`＋`force break` 已換成呼叫它（接入前備份在 scratchpad，經 initiative／simply-check：每個次數出處＝既有 4 次重試＋使用者「過久就重開機」）。
- 復原分支 live 驗證（強制讓偵測失敗的單跑 14:16→14:42）：`round 1/2/3 failed, BackTitle and re-enter`（14:22、14:26、14:29）→ `EnterGame RebootRemote`（14:30）→ 重連 `LoginOk`（14:37）→ `FAILED after 4 rounds incl. reboot`（14:41:50）→ ExitAPP→鎖 14:42:29 刪除。
- 最終版（接入後）單跑 `LivingRoom()` 14:44→14:54：GF2Send 已存在 → `GF2Send … detected`，後續流程完整、ExitAPP、鎖已放。
- **成功路徑（真的點到領取＋確認＋建 GF2Send）今天無法 live 驗**（GF2Send 已存在）；待下次排程輪出現 `Get operations room reawrd` 或 `GF2Send … lock`。狀態：觀察中，不稱已修復。

## 2026-12-12 10:5x /game-log-review gf2（再現，這次有失敗畫面）
- 早輪第一輪 06:55:53 起：`OpsClaimNew` 第 1～3 輪失敗（07:02:56、07:06:30、07:10:06）→ `RebootRemote`（07:10:33，07:18:02 重連 `LoginOk`）→ 07:23:01 `FAILED after 4 rounds incl. reboot`。復原分支第一次在正式輪自然走完。`GF2Send` 沒建立，08:17:50 `GF2_End`，08:19:51 整輪重跑。
- 畫面（Detail `070537_OpsClaimNotFoun.png`、`072300_OpsClaimNotFoun.png`）：確實停在調度室地圖；本週派遣次數 25/25；5 個點是 X；唯一進行中的「緊急談判」倒數 44分13秒（07:05）／26分51秒（07:22）；沒有「一鍵領取」鈕。
- 判讀：當下沒有可領的東西，所以按鈕不存在。倒數約 07:49 結束；第二輪 08:23:50 領到並建立 `GF2Send`，與此一致。與 12-05 `232551_OpsProbe.png`（25/25、無鈕）同樣畫面。
- 不能說：11-28／12-02／12-03 那幾次沒有畫面，不能說同因。
- 代價：第一輪 81 分 57 秒整輪白跑（其中調度室重試＋重開機約 23 分）。
- 構想（走 `/game-fix gf2`）：已確認停在調度室且沒有「一鍵領取」鈕＝沒東西可領 → 建 `GF2Send` 繼續，不重試、不重開機。依據：規則 10（2026-12-04「要跳出可以／但是要有 "確實沒辦法完成" 的證據」）。取捨：進行中的派遣完成後，晚輪因 `GF2Send` 已存在不會領，隔天早輪才領。

### 2026-12-12 使用者回答（AskUserQuestion，原話）
- 「因為昨天12點才收獎勵，他要20小時才會完成，我需要每天完成一次，所以才會沒有收到當天就不會完成」
- 含意：派遣一次 20 小時，昨天 12:00 才領（所以今天約 08:00 才好）；調度室領取每天要完成一次，當天沒領到，當天的任務就沒完成。上面「沒東西可領就建 GF2Send」的構想作廢。
- 修改後構想（走 `/game-fix gf2`，未實作）：停在調度室、沒有「一鍵領取」鈕且有倒數 → 不重試、不重開機、不建 `GF2Send`，先跑其他內容；`ExitAPP()` 前回調度室再領一次。以今天時間回推：倒數約 07:49 結束、第一輪 08:16 才收尾，回頭領可以領到，整輪不用重跑。收尾時仍未好則維持現行（不建完成檔、排程器再跑）。

觀察檢查：起算=2026-12-11 天數=5 事件=GF2_End

## 2026-12-13 /game-fix：倒數分支實作
- `OpsClaimNew` 依 12-12 裁示回 `countdown`；主流程 `ExitAPP()` 前再領一次。樣板 `gf2-dispatch-countdown-bar.png`（倒數畫面 0.999～1.000，其他截圖最高 0.948，門檻 0.97）。

## 2026-12-13 simply-check（GF2 本輪改動）＝no → 已處理
- 刪：外層 4 輪／內層 4 次放棄、`EscalateRetry`（第 3 輪重開機）、`claim_pic` 測試參數。改為失敗就 BackTitle 重試、累計 15 分鐘重開遠端機（沿用 BackTitle；使用者 2026-12-11「原本卡住一定時間不是會重開機然後繼續」）。成功 log `Get operations room reawrd` 移到成功分支。
- MissionPVP：刪 3 勝上限、10 次上限、`NoEnter`＝次數用完；結束只看三勾／門票 0/3／刷新用完，15 分鐘無進展重開。`Prep` 10 圈保留（沿用舊版，到圈數是回列表重選，不放棄）。
- 澆水：刪「走到澆水步驟就不重試」。F2 4 次、分頁 3 次（失敗交外層重試）與領獎／邀請／ESC 3 次為既有碼，本輪未改。
- `CrdReloadToastNew` 保留 `similar(0.90)`：使用者 2026-09-17「讓他圖片點擊更精準更確實」。
