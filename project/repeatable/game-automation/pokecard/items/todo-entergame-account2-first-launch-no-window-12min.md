# TODO — `EnterGame` 首次啟動 account2 後 12 分鐘沒有視窗，第二次啟動才成功（2026-10-06 16:19 發現，累計1次）

## 現況（純事實，不編因果）

2026-10-06 16:15:07 `PokeCard start`（`daily_reward NOT done -> RunSelfPVP(5)`），`EnterGame()` 流程：

| 時間 | 事件 |
|---|---|
| 16:17:04 | `EnterGame launching account1` → 16:17:05 `RunCMD ... MuMuNxMain.exe ... -v 0` |
| 16:19:03 | `EnterGame launching account2` → 16:19:05 `RunCMD ... MuMuNxMain.exe ... -v 1` |
| 16:21:12 起 | detail log 每約 2.3 秒一行 `[DetectWindows] Save Region account1 (292,26,516,965)`，只偵測到 account1（`WaitWindows(targets, 600)` 輪詢中） |
| 16:29:48 | 截圖（已開檔）：CRD 內只有 account1 一個 MuMu 視窗，停在遊戲標題畫面（Ver.1.7.5），右半邊 account2 位置是空桌面；沒有商店／Google Play 視窗覆蓋 |
| 16:31:13 | 600 秒到期，`EnterGame retry missing: ['account2']` → 16:31:15 再次 `RunCMD ... -v 1` |
| 16:31:34 | 截圖（已開檔）：遠端開始功能表搜尋框正在打字（`"C:\Program Files\Netease\` 後接自動補全灰字 `mumuplayer\nx_main\`），搜尋歷史有兩筆被截斷的 `"c:\program files\netease\mumuplayer\nx_mai…` |
| 16:34:24 | `EnterGame retry OK`，`account2 home`，run 繼續 |

對照：10-05 全日 9 次 `EnterGame OPEN` 皆 151–329 秒；本次 account2 第一次啟動後等了 12 分鐘才靠重試成功（總計 `16:19:03 → 16:34:24`，約 15 分鐘）。

## 時間損失（使用者 16:35 指出「效率不行」，以下為 log 算出的數字）

- 本次 account2：第一次啟動 16:19:05 → 重試成功 16:34:24，約 15 分鐘；重試那次自己只花約 189 秒（16:31:15 → 16:34:24，與 10-05 的 151–329 秒同量級）。
- 損失來源是第一次啟動沒開窗後，固定等滿 `WaitWindows(targets, 600)` 才重試；10-05 全日正常開啟最長 329 秒。若正常上限後就重試，約少等 4–5 分鐘（僅為算術，未驗證）。
- 縮短 600 秒屬於改常數數值，與使用者既有裁示「不改常數數值」衝突，且 329 秒的慢但正常案例有被誤判重複啟動的風險；未動。

## 待查證（未確認，不是結論）

1. 16:19:05 那次 `RunCMD` 之後 MuMu 是否真的啟動（有沒有 `MuMuNxMain` 進程、有沒有被別的視窗擋住）——當下沒有遠端進程資料，只有 CRD 畫面截圖。
2. 兩次 `RunCMD` 的輸入路徑相同（點遠端搜尋入口 → `slow_type` → Enter，[utility.py:105](../../../../../../../D:/Dropbox/ImageShare/Dropbox/Game/Sikulix.dota.v1.4/Sikulix-new/libs/utility.sikuli/utility.py)），第一次沒開窗、第二次開了，差異原因未知。
3. 與 [todo-mumu-store-window-covers-account2-startup-reboot.md](todo-mumu-store-window-covers-account2-startup-reboot.md)（MuMu 視窗被商店／Google Play 放大）、[todo-crd-not-on-screen-local-desktop-reboot.md](todo-crd-not-on-screen-local-desktop-reboot.md)（截圖是本機桌面）是**不同症狀**（本次 CRD 在畫面、無放大視窗），依方法論 5 分開記錄。

## 與程式碼的關係

`EnterGame` 的 600 秒 `WaitWindows` 與 300 秒重試是 `plans/pokecard-entergame-detect-per-account` 的既有設計，本次行為符合該設計（逾時 → 只重試缺窗帳號）；未動任何程式碼。

## 待裁示

純記錄，未修復。下次重演時趁現場確認遠端有沒有 `MuMuNxMain` 進程。


### 裁示結果(2026-11-10)
- 使用者在第 2 輪回答「以積極處理方向來說該怎麼規劃」→ 沒有選不處理。做法見 todo-phase-b-round2-active-plan-20261110.md 對應家族段：先唯讀查事實（原始碼逾時出口＋10-30 以後 log），有近期證據才排進階段 C，沒有證據只記最後發生日，不新增機制。此項 待裁示 視為已裁示。



## 2026-11-15 追加：同樣的「第一次啟動沒有視窗、等滿 12 分鐘」再發生（這次是 account1）
### 事實
- 17:19:27 / 17:23:22 兩個帳號先後走 `home timeout -> recover` → `ExitAPP closeMUMU` → `BackTitle recover: close window`（原因見 [todo-mail-receive-unswipeable-promo-pack.md](todo-mail-receive-unswipeable-promo-pack.md) 同日節）。
- account2：`EnterGame launching account2` 17:20:34 → `OPEN 144s`（17:22:58），正常。
- account1：`EnterGame launching account1` 17:24:21，`RunCMD ... MuMuNxMain.exe -p jp.pokemon.pokemontcgp -v 0` 17:24:22，之後 12 分鐘沒有 account1 視窗 → `EnterGame retry missing: ['account1','account2']` 17:36:28 → 兩個帳號重發 `-v 0`（17:36:29）、`-v 1`（17:38:26）→ `EnterGame retry OK` 17:40:29。整段約 16 分鐘。
- 截圖 `174033_BackTitle_timeo.png`（17:40）：account1 是空白 MuMu 視窗、account2 在寶可夢標題畫面；背後有 Edge 視窗，Bing 搜尋字串是 `"C:\Program Files\Netease\MuMu…MuMuNxMain.exe" -p jp.poke…`——也就是 RunCMD 要輸入的指令被打進了開始功能表搜尋框、變成網頁搜尋。`175036_account1MRDone.png`（17:50）背景仍有同一個 Edge 視窗。
- 與 10-06 本 item 原記錄同型（10-06 當時截圖也是指令打進搜尋框、第一次啟動 12 分鐘沒視窗、`retry missing` 後成功）。此項原本是單次樣本，現在是第二個日期。

### 不能說
- 不能說為什麼第一次 `RunCMD` 沒讓 MuMu 啟動：沒有在現場確認遠端有沒有 `MuMuNxMain` 進程，也沒有 RunCMD 輸入當下的截圖。
- 不能說 Edge/Bing 視窗是第一次還是第二次發送造成的（兩次都可能打進搜尋框）。
- 不能說已修復。這次 `WaitWindows(targets,600)` 也屬於「逾時後走重試」，符合規則 10（不是跳過），只是等待很久。

### 待裁示
- 現在有兩個日期的證據了：要不要在 `RunCMD` 送出 MuMu 啟動指令後補一張只加截圖的 `CapturePic`（不新增動作），下次發生時就能看到搜尋框當下的畫面？或接受目前行為（逾時重試能救回、代價約 16 分鐘）？需使用者裁示。

### 裁示結果（2026-11-15）
- 使用者選「先加截圖，等再發生（建議）」→ 決定：defer＋之後只加截圖（不新增動作／函式／fallback）。`待裁示` 已裁示。實作另走 `/game-fix`（快照＋規則 7：加了也不說已修復）。


## 2026-11-15 /game-fix --all：實作「先加截圖」（11-15 裁示）
### 事實
- 還原點 `D:\GameKnownGood\PokeCard\2026-11-15_2257\`。
- 改動：`EnterGame`（`PokeCard.py` 約 :316）第一次 `utility.RunCMD(accounts[name]["path"], 50)` 之後加一行 `common.CapturePic("{}_{}EnterLaunch".format(time.strftime('%H%M%S'), name))`。**只截圖**，不新增動作／函式／fallback；第二次（`retry missing`）的 `RunCMD`（約 :330）刻意沒動。因 `RunCMD` 按 Enter 後會睡 50 秒，截圖拍到的是「啟動指令送出約 50 秒後」的畫面（檔名被 `CapturePic` 截成 `…account1EnterLa.png`）。
- live（11-15 23:22–23:33 單跑）：`EnterGame launching account1` 23:22:19、`account2` 23:24:19，`EnterGame OPEN 264s`，兩張截圖都有產生並看過：
  - `232417_account1EnterLa.png`（account1 啟動 +50 秒）：左邊 MuMu 視窗已出現但內容空白（白底），尚未畫出遊戲。
  - `232617_account2EnterLa.png`（account2 啟動 +50 秒）：左邊 account1 視窗在寶可夢 TCG Pocket 標題畫面；右邊 account2 新視窗「Android Device-1」在 Android 桌面（尚未開遊戲）。
  - 兩張都能分辨「視窗有沒有出現、搜尋框有沒有被打字」，達到補證據目的。
- 已封存 `\<NAS-IP>\OldData\game-fix\pokecard\2026-11-15\Detail\`（MANIFEST 同目錄）。
- 保留理由：`EnterLaunch` 截圖保留在正式碼中，等「第一次啟動沒視窗」再發生時拿來判斷當下畫面（Edge/Bing 搜尋框、有無 MuMu 視窗）。

### 不能說
- **未 live 驗證失敗情境**：本次沒有重演「12 分鐘沒視窗」，只證明截圖會在正常啟動時產生。不能說已修復、也不能說成因（仍無證據）。
- 不能說 50 秒後的畫面一定能拍到搜尋框：若成因在 50 秒之後才發生，這張圖拍不到，需看實際重演。

### 待裁示
- 11-15 已裁示（先加截圖，等再發生），本次已實作；`待裁示` 結案。下次重演時看 `Detail\*_EnterLa*.png`，再決定要不要處理（含重開機升級仍「等使用者」）。


## 2026-12-15 `/game-log-review pokecard`（使用者：「開啟遊戲視窗的時候應該有錯誤／我看到 edge 被開出來了」）：第三個日期，這次有 `EnterLaunch` 截圖
唯讀查證，未改碼、未跑腳本。

### 事實
- 時間線（主 log `PokeCard_2026-12-15_Log.txt`）：
  - 15:53:27 `PokeCard start` → 15:54:16 `EnterGame launching account1` → 15:54:21 `detect Remote_ready` → 15:54:27 `RemotePrep done` → 15:54:28 `RunCMD cmd: …MuMuNxMain.exe -p jp.pokemon.pokemontcgp -v 0`。
  - 15:56:26 `EnterGame launching account2` → 15:56:36 `RunCMD cmd: … -v 1`。
  - 之後 600 秒沒有 `EnterGame OPEN`；16:08:47 `EnterGame retry missing: ['account1']`（只缺 account1，account2 視窗有開）→ 16:08:56 重送 `-v 0` → 16:11:55 `EnterGame retry OK` → 16:12:11 `PinWindow OK account1`。
  - 整段 `EnterGame` 15:54:16→16:11:55 約 17 分 39 秒；對照本 item 前述正常 `OPEN` 144–329 秒。
- **log 沒有任何錯誤行**：這段沒有 `RunCMD Fail`、沒有 `EnterGame fail`；`RunCMD cmd:` 被記成已送出。症狀只能從 600 秒後的 `retry missing` 與截圖看出。
- 截圖 `Detail\155625_account1EnterLa.png`（15:56:25，account1 第一次送指令之後）：遠端桌面上只有一個 Edge 視窗，Bing 搜尋字串是 `"C:\Program Files\Netease\MuMu…` 開頭（即 RunCMD 的指令）；Edge 上蓋著「使用建議的瀏覽器設定」對話框（按鈕：確認／稍後設定）；沒有任何 MuMu 視窗。工作列右側時間 15:56。
- 截圖 `Detail\155832_account2EnterLa.png`（15:58:33，account2 第一次送指令之後）：Edge 與同一個對話框仍在；右側 account2 位置（x≈1116～1634）出現 MuMu 視窗，內容空白；account1 位置沒有視窗。→ 同一分鐘、同一方法，account1 的指令變成網頁搜尋，account2 的指令開成功。
- 前一次 `EnterLaunch` 截圖 `235652_account1EnterLa.png`（12-14 23:56）：桌面乾淨，工作列沒有 Edge——Edge 是今天 15:54～15:56 之間才開出來的。
- Edge 沒被關掉：17:26 的截圖 `172620_account1MRDbgPr.png` 仍看得到同一個 Edge 視窗（Bing 結果＋對話框）在兩個遊戲視窗後面，距開出已 1.5 小時。
- 12-14 全日 `launching=17、OPEN=9、retry missing=0`、`RunCMD Fail=0`，12-14 七張 `EnterLaunch` 截圖檔名皆為正常啟動（只實際開了 12-14 23:56 那張確認桌面乾淨）。

### 與前兩個日期的對照
- 10-06 account2 第一次沒開、11-15 account1 第一次沒開、12-15 account1 第一次沒開：三次的畫面特徵相同（指令字串出現在 Bing 搜尋）。11-15 item 當時寫的「不能說 Edge/Bing 是第一次還是第二次送出造成的」，今天以 `155625` 回答：account1 單獨送出一次之後就已經有 Edge，所以是那一次送出造成的。
- 沒開成功的是哪個帳號、是不是該輪第一次 `RunCMD`，三次不一致（10-06 是第二個、11-15 與 12-15 是第一個），不能據此推「第一次一定失敗」。

### 不能說
- 不能說為什麼這次的指令進了網頁搜尋、而 account2 同一分鐘進了啟動（仍沒有遠端進程或輸入當下的畫面）。
- 不能說 Edge 對話框是否影響後面遊戲的點擊（17:26 起截圖看 Edge 在視窗後面，這輪後續沒有因它出現的 log 異常，但沒有逐項核對）。
- 不能說已修復；沒有任何程式改動。

### 構想（未驗證，未經 simply-check，交 `/game-fix` 處理時再審）
- `RunCMDNew`（共用，遠端機層，12-14 使用者：「這一類的要放在共用的地方，要讓他通用」）送出 Enter 後，用 `OpenRemote` 已經在用的 Edge 判斷圖（`RemoteEdgeMin.png`）看遠端有沒有 Edge 視窗；有 → 判定這次指令沒送到、記 `RunCMD Fail`，沿用既有的 Edge 處理後重送一次。出處：規則 10（逾時只能復原重試，使用者 2026-11-12）、本 item 11-15 裁示「等再發生，再決定要不要處理」（現在已再發生）。
- 這個構想不縮短 600 秒（使用者既有裁示「不改常數數值」，見前述），而是讓失敗當下就被看出來；省下的時間是 600 秒等待，今天約 10 分鐘。
- 與 [todo-launch-cmd-sent-while-remote-not-on-screen-20261208.md](todo-launch-cmd-sent-while-remote-not-on-screen-20261208.md)（遠端沒在畫面上就送指令）是不同症狀，依方法論 5 分開記錄；今天 `detect Remote_ready`、`RemotePrep done` 都在 `RunCMD cmd:` 之前出現。

### 待裁示
- 無新增。下一步走 `/game-fix`（使用者下 `/game-fix` 即授權改碼）；是否採上述構想由 game-fix 的 simply-check 與單跑決定。
