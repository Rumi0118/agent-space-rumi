# TODO — MuMu商店視窗蓋住 account2，BackTitle 15分鐘 escalation 後整台遠端重開機（2026-10-04 00:24–00:44發現）

## 現況

10-03遊戲日第2輪（00:18:19啟動）：
```
00:19:00–00:24:09  啟動兩個MuMu視窗（EnterGame OPEN 308s，find_games found=2）
00:24:09–00:34:01  account2 一直 home；account1 enter、Enter_battle fail ×12（00:26–00:33）
00:33:33  截圖 003333_BackTitle_timeo.png
00:34:01  find_games TIMEOUT expected 2 got 1 → BackTitle WhileForceBreak_Reboot #1 → Reboot.bat（遠端整台重開）
00:39:27  Reboot完成，00:40 重啟兩個MuMu，00:44:14 OPEN 245s
```
`003333_BackTitle_timeo.png`（已開檔）：account2 位置被一個大的 **「MuMu商店」視窗**（Illusion Connect: Re 的商店頁）蓋住；account1 視窗右半也被蓋。

## 因果鏈（程式碼+log 對照）

`BackTitle(acc)` 在 account2 的 region 內找不到 HOME 標記，也沒有任何清單項目能處理「MuMu商店」視窗（現有「MUMU 的強制廣告」關閉只在 `region` 為 None 時才跑，`PokeCard.py:308-313`；region 內的 `1790755161824/1790755102280` 是遊戲內廣告）。account2 的 `status_time` 在 00:18:20 起算，15 分鐘後（00:33:20）`BackTitle` escalation 觸發，截圖後 `RunningCheck()` 因為只找到1個遊戲視窗回傳 False → `RebootRemote()` → 整台遠端重開約5分鐘 + 重啟兩個MuMu約4分鐘。

## 與使用者問題的關係

這是「00:18 啟動，01:11 才進 friend_click」的主要耗時來源之一：啟動5.2分 + 蓋窗卡10分 + 重開機5分 + 重啟4分 ≈ 26分（00:18→00:44），之後第4、5勝各約10分（含 account2 一次 `ENTER timeout 10min`，00:56:15，原因未查），01:10:10 達 5/5，01:11:02 進 friend_click。

## 待查證（尚未確認，不是結論）

1. MuMu商店視窗誰開的、為何出現（MuMu 自己彈的廣告？）——沒有證據。
2. 這種視窗是否反覆出現（目前僅此一次樣本）。
3. 該視窗是否可用現有 `1785172034659.png`（MuMu強制廣告關閉鈕）關掉：`003931_P(1785172034659.png`（00:39:31）顯示重開機後該鈕有被觸發，但那是另一個畫面。
4. 00:46–00:56 account2 `ENTER timeout` 的原因（獨立問題，未查）。

## 待裁示

純記錄，未修復。

## 2026-10-04 補查（QA 審核發現，已親自開檔核對）：不是單一樣本，且有第二種放大視窗

`Detail\` 共有17張 `*_BackTitle_timeo.png`，原本只看了其中幾張。`154942_BackTitle_timeo.png`（10-03 15:49，已開檔）顯示**兩個** MuMu 視窗都被放大成含「Google Play」分頁的大視窗（分頁列為 Android Device｜Pokémon｜Chromium｜Google Play），不是 MuMu商店 分頁。10-03 另有的 `WhileForceBreak_Reboot` 三次：

| 時間 | find_games 結果 | 畫面 |
|---|---|---|
| 15:50:12 | `expected 2 but got -1`（找不到任何視窗） | 兩視窗皆被 Google Play 放大（154942） |
| 15:56:33 | `expected 2 but got -1` | 未逐張核對 |
| 00:34:01（10-04） | `expected 2 but got 1` | account2 被 MuMu商店 放大（003333） |

所以上方「僅此一次樣本」不成立：放大視窗至少有兩種（MuMu商店、Google Play），且 3 次 escalation 裡只有 1 次是「只缺一個視窗」。

## 2026-10-04 處置（涵蓋範圍）

[`plans/pokecard-backtitle-home-recover-unify`](../../../../../plans/pokecard-backtitle-home-recover-unify/pokecard-backtitle-home-recover-unify.md) **不涵蓋**本項：標準關閉鈕錨點 `1780566611497.png` 對 `003333`（商店蓋窗）與 `154942`（Google Play 放大）皆為 0 個匹配，且 15 分鐘 `RunningCheck()` 失敗路徑維持原本的 `RebootRemote()`（只移除 `STATUS_EXIT`）。三筆歷史 `WhileForceBreak_Reboot`（15:50:12 account1 Google Play 放大、15:56:33 account2 零視窗、00:34:01 account2 商店蓋窗）沒有一筆被新階梯第一階涵蓋，記為 defer。若要涵蓋，需另外新增放大視窗的關閉樣板（`MARKER＋targetOffset`）。

## 2026-10-04 再2次整機重開（遊戲日10-03，10:14／10:20，啟動階段）

- **10:14:26** `find_games TIMEOUT: expected 2 but got -1` → `WhileForceBreak_Reboot #1`（account 呼叫者 `home`）。`101353_BackTitle_timeo.png`（已開檔）：**兩個視窗都被放大**——account1 側為「MuMu商店」分頁、account2 側為 Google Play 分頁（與 `154942` 同型，這次多了商店）。
- **10:20:40**（此項已另立 [todo-crd-not-on-screen-local-desktop-reboot.md](todo-crd-not-on-screen-local-desktop-reboot.md)，因畫面不是 CRD 內的放大視窗，屬不同症狀；下方文字為當時記錄保留）整機重開完成（`EnterGame Reboot.bat` 10:19:53、`OpenRemote` 10:20:09）後 `find_games` 又 `got -1` → 第二次 `WhileForceBreak_Reboot #1`（另一帳號的計數）。`101955_BackTitle_timeo.png`（已開檔）：畫面是**本機桌面**（SikuliX IDE 與命令列視窗在前景，CRD 視窗不在畫面），與 `155542` 同型。
- 影響：這輪 RunSelfPVP 啟動階段從 09:58:41 到 10:31:21（`EnterGame OPEN 270s`）共約33分鐘，其中兩次整機重開（約12分鐘）。
- 歷史累計：放大視窗類（商店／Google Play）至少4次（10-03 15:50、10-04 00:34、10:14，另 `154942`/`003333`）、本機桌面（CRD不在畫面）類2次（15:56、10:20）。均不在 `plans/pokecard-backtitle-home-recover-unify` 第一階涵蓋範圍（維持 `RebootRemote()`）。

## 2026-10-05 再2次整機重開（啟動階段，遊戲日10-05）

- **15:49:17** `find_games TIMEOUT: expected 2 but got -1` → `WhileForceBreak_Reboot #1`。`154848_BackTitle_timeo.png`（已開檔）：account1 側被放大成「MuMu商店」分頁的大視窗；account2 側視窗標題是「Android Device-1」，畫面是 Android 桌面（遊戲沒有在跑）。
- **16:11:50** `find_games TIMEOUT: expected 2 but got 1` → `WhileForceBreak_Reboot #2`（account 計數第2次）。`161121_BackTitle_timeo.png`（已開檔）：account1 側在「對戰」分頁（`Enter_battle` 卡住類，已有第10條規則）、account2 側被放大成「MuMu商店」分頁的大視窗。
- 本輪啟動階段 15:33:40 → 16:22:57（`EnterGame OPEN 271s`）共約49分鐘，含3次整機重開（15:49、15:55 本機桌面見 [todo-crd-not-on-screen-local-desktop-reboot.md](todo-crd-not-on-screen-local-desktop-reboot.md)、16:11）。
- 累計：放大視窗（商店／Google Play）至少6次（10-03 15:50、10-04 00:34、10:14，10-05 15:49、16:11，另 `154942`／`003333`）。均不在 `plans/pokecard-backtitle-home-recover-unify` 第一階涵蓋範圍（維持 `RebootRemote()`）。

## 2026-10-05～10-06 再出現 3 次（放大的 MuMu 商店／Google Play 視窗蓋住遊戲視窗 → `find_games` 只找到 1 個視窗 → `RebootRemote`）

三次都是 `RunningCheck`／`find_games` 「expected 2 but got 1」→ `BackTitle WhileForceBreak_Reboot #1` → `Reboot.bat`（每次整台遠端機重開，單次約 5 分鐘＋重啟兩帳號約 5 分鐘），截圖都已開檔：
- **10-05 20:25:56**（Google Play）：`202529_BackTitle_timeo.png`——account1（左）是放大的 MuMu 視窗、分頁停在「Google Play」商品頁（魔力寶貝）；account2（右）在私人對戰賽房間。20:25:57 `Reboot #1`、20:31:24 重連、20:32:22／20:34:21 重新啟動兩帳號、20:37:01 `EnterGame OPEN 283s`。
- **10-06 08:49:24**（MuMu商店）：`084924_BackTitle_timeo.png`——account2（右）被放大的「MuMu商店」視窗（航海王：新世界頁）蓋住；account1（左）在「他人的收藏」。08:49:51 `Reboot #1`。
- **10-06 09:31:42**（MuMu商店）：`093142_BackTitle_timeo.png`——account1（左）被放大的「MuMu商店」視窗（Illusion Connect: Re）蓋住；account2（右）在遊戲首頁。09:32:10 `Reboot #1`；之後 09:38:48 腳本例外終止，見 [todo-friendclick-region-none-exception-after-reboot.md](todo-friendclick-region-none-exception-after-reboot.md)。

累計放大視窗（商店／Google Play）至少 9 次（前文至少 6 次＋本次 3 次），每次都在 `BackTitle` 的 15 分鐘 `RebootRemote` 分支（`ExitAPP` 標準錨點／`BackTitle` 清單認不得這種窗，詳見前文）。`plans/pokecard-backtitle-home-recover-unify` 的 home 階梯**沒有涵蓋**這個分支（記錄為 defer）。來源（為何 MuMu 會自己開商店／Google Play 放大視窗）仍未知。仍純記錄，待裁示。

## 2026-10-06 審計補記（`plans/pokecard-morning-run-completion-regression` O1）

- `got 1` 型態（視窗被蓋住使 `find_games` 只找到 1 窗→`RebootRemote`）自 **10-04 00:34:01** 才首見（09-30～10-03 15:56 的重開機皆為 `got -1`），早於 `eb38844`／`cbdda75` 進入工作區（≥10-04 09:35）；16 個 run 內共 7 筆（商店視窗 4、Google Play 分頁 2、無法判定 1），皆找不到可歸因的程式碼動作（`Close MUMUADV` 全為 0，`BackTitle ad found` 為常態出現）。
- 14 次 `BackTitle` 重開機中 13 次呼叫者 status 為 `home`、1 次為 `friend_click`（E2，緊接 `region=None` 例外，見 [done-region-none-guard-in-game-run.md](done-region-none-guard-in-game-run.md)）。
- 仍為環境／來源未知，O2 預先寫定不處理，待使用者裁示。

## 2026-10-08 並列事實（不合併）

- 另有一次「商店分頁蓋住 account2」沒有靠第 1 次重開機恢復：14:42:41 `WhileForceBreak_Reboot #1` 之後 `Close MUMUADV`（`1785172034659.png`＝MuMu商店 ✕ 標籤樣板）Found 1149 次、畫面不變，約 3 小時 20 分、共 10 次 `WhileForceBreak_Reboot`。詳見 [todo-mumu-store-tab-close-click-no-effect-endless-closemumuadv-3h.md](todo-mumu-store-tab-close-click-no-effect-endless-closemumuadv-3h.md)。本檔「待查證 3」在該次有一組觀察（樣板 Found 但分頁沒關），原因仍未知。

## 2026-10-10 重現（run 15:02:11 起，唯讀，純記錄）

輸入：主 log `PokeCard_2026-10-10_Log.txt`、detail log（md5 `28acd8f4ee3fb0ffbf07670b9b57e6a7`）、截圖已開檔。一個 run 內出現兩次「MuMu商店分頁蓋住遊戲視窗」，各自觸發 `Reboot.bat`（共 3 次 `WhileForceBreak_Reboot`；`RebootRemote` 字串 0 筆，3 次都在 `RunSelfPVP` 階段，friend_click 之前）：

| 時間 | log | 畫面（已開檔） |
|---|---|---|
| 15:07:46–15:17:56 | `EnterGame OPEN 292s` 後兩帳號輪流只有 `home`（約 35 秒一輪、10 分鐘）；15:17:56 `find_games TIMEOUT: expected 2 but got -1` → `WhileForceBreak_Reboot #1` → `Reboot.bat` | `151728_BackTitle_timeo.png`：**左右兩個遊戲視窗都被「MuMu商店」分頁蓋住**（封神紀元頁，分頁列 Android Device／Pokémon／MuMu商店） |
| 15:23:26–15:24:11 | 重開機後再次 `find_games TIMEOUT: expected 2 but got -1` → `WhileForceBreak_Reboot #1`（另一帳號的計數）→ `Reboot.bat`（15:24:14，15:29:39 完成） | 未開（`152326_BackTitle_timeo.png` 存在） |
| 15:35:36–15:51:16 | 兩次重開機後 `EnterGame OPEN 309s`；account2 約 15:42 進私人房設密碼、15:43:58 起 `battle self ready`，account1 `not ready`，每輪約 18 秒、約 7 分鐘；account1 自 15:35:53 起一直是 `home`；15:51:16 `find_games TIMEOUT: expected 2 but got 1` → `WhileForceBreak_Reboot #2` → `Reboot.bat` | `155048_BackTitle_timeo.png`：右窗 account2＝私人對戰賽房間（密碼已設、「對戰！」亮）；**左窗 account1 被「MuMu商店」分頁蓋住**（仙界飛升錄頁） |
| 15:56:46–16:01:58 | 第 3 次重開機後 account2 `ENTER timeout 10min -> STATUS_HOME`（16:01:58）；之後 16:04 起兩帳號進私人房 | — |

- 與 10-08 那次（[todo-mumu-store-tab-close-click-no-effect-endless-closemumuadv-3h.md](todo-mumu-store-tab-close-click-no-effect-endless-closemumuadv-3h.md)）**結果不同**：本次 `Close MUMUADV` 為 0 行，`1785172034659.png`（商店 ✕ 標籤樣板）只在 15:29:42、15:56:47 各 Failed 一次（皆在 `Reboot.bat` 之後，`region=None` 路徑的 `wait` 逾時，之後走 `EnterGame()`），沒有「點到→return」的無限迴圈。重開機後商店分頁沒有再出現。
- 兩次蓋住都在遊戲視窗啟動後的 `home` 階段；商店分頁**怎麼被開出來**、15:07 之前就在還是之後才出現，沒有證據（沒有逐輪截圖）。
- 時間代價（只量測）：`RunSelfPVP` 從 15:02:11 開始，第 1 場 `battle self start` 到 16:13:15 才發生，之前約 71 分鐘花在 3 次重開機與等待；run 總長 15:02:11–17:27:07。對照 10-09 run 的 `RunSelfPVP` 約 48 分鐘（15:23:51–16:11）。
- 仍為環境／來源未知，沿用 O2 預先寫定的「不處理，待使用者裁示」。同型事件本檔與 10-08 那份已各有記錄；本次不另開 item。

## 2026-10-12 重現（run 11:23:18 起，唯讀，純記錄）

- 輸入：detail log `PokeCard_2026-10-11_Log.txt`（md5 `0b4353f5b84b2e479403442f88f03ed0`，內含 10-12 run）、截圖 `113825_BackTitle_timeo.png`、`113853_RebootRemote.png` 已開檔。
- 11:38:53 `find_games TIMEOUT: expected 2 but got 1` → `BackTitle WhileForceBreak_Reboot #1` → 11:38:56 `RunCMD Reboot.bat`（`EnterGame Reboot.bat` 11:44:22）。畫面：左窗（account1）被「MuMu商店」分頁蓋住，右窗（account2）在私人對戰房。與 10-10 15:50 同型（`got 1`）。
- 本 run 只出現 1 次，重開機後未再出現；`Close MUMUADV` 無無限迴圈。商店分頁怎麼被開出來沒有證據（沒有逐輪截圖）。累計 10-08／10-10／10-12 三次同型，沿用「不處理，待使用者裁示」。

## 2026-10-13 重現（run 15:17:54 起，唯讀，純記錄）

- 輸入：detail log `PokeCard_2026-10-13_Log.txt`、截圖 `153336_RebootRemote.png`、`153947_RebootRemote.png`、`160306_RebootRemote.png` 已開檔。
- 15:33:36 `find_games TIMEOUT: expected 2 but got -1` → `BackTitle WhileForceBreak_Reboot #1` → `Reboot.bat`（`EnterGame Reboot.bat` 15:39:03）。截圖 153336：**兩個 MuMu 視窗都停在 Google Play 商店分頁**（遊戲分頁被擠到後面）。
- 15:39:47 再次 `find_games TIMEOUT: expected 2 but got -1` → `Reboot.bat`（15:45:13）。截圖 153947：遠端桌面只剩空桌面、沒有任何 MuMu 視窗（此時距上次 `EnterGame Reboot.bat` 僅 44 秒，是否尚未重新開窗沒有證據）。
- 16:03:05 `account1 home timeout -> recover` → `WhileForceBreak_Reboot #2` → `Reboot.bat`（16:08:34）。截圖 160306：account1 在標題畫面（`點擊畫面開始遊戲`），account2 視窗全白空白。
- 三次重開機使 `RunSelfPVP` 拖到 17:41:08 才結束（10-12 第一個 run 為 13:2x 完成，不同日不比較）。商店分頁來源仍無證據。累計 10-08／10-10／10-12／10-13 四次同型（本次第一張截圖屬此型；後兩張畫面不同，分開記錄、不併成同一原因）。

## 2026-10-14 重現（唯讀，純記錄）

- 輸入：detail log `PokeCard_2026-10-13_Log.txt`（內含 10-14 上午手動 run，遊戲日 reset_hour=14）、`PokeCard_2026-10-14_Log.txt`；截圖 `125603_RebootRemote.png`、`151216_BackTitle_timeo.png`、`151245_RebootRemote.png`、`151911_RebootRemote.png` 已開檔。
- **12:56:03**（手動 `RunPool pool` 單帳號視窗）：`find_games TIMEOUT: expected 1 but got -1` → `WhileForceBreak_Reboot #1` → `Reboot.bat`。此前 account2 從 12:37 起連續約 49 個 `account2 home` tick（約 19 分鐘）；12:40:58 有 1 次 `BackTitle ad found`。截圖 125603：account2 視窗停在 Google Play 商店分頁（「魔力寶貝：重返法蘭」，Pokémon 分頁仍在左側），左半是空桌面。
- **15:12:45**（14:56:57 起的 run，距啟動 15 分 48 秒）：`find_games TIMEOUT: expected 2 but got -1` → `Reboot.bat`（`EnterGame Reboot.bat` 15:18:13）。此前兩帳號交替 `Status: home` 共 35 個 tick（15:02:04–15:12:15），期間 15:02:28、15:04:03 各一次 `BackTitle ad found`。截圖 151245／151216：兩窗都在 Google Play 分頁，左「魔力寶貝：重返法蘭」、右「錫葛尼斯：紅月再臨」（右窗另有 Chromium 分頁）。
- **15:19:11**（距上次 `EnterGame Reboot.bat` 僅 58 秒）：再次 `find_games TIMEOUT: expected 2 but got -1` → `Reboot.bat`（15:24:37）。截圖 151911：遠端桌面空桌面、沒有 MuMu 視窗。
- 與 10-13 的序列（15:33:36 兩窗商店分頁→15:39:47 空桌面，距 run 啟動各 15 分 42 秒與約 22 分）形式相同。累計 10-08／10-10／10-12／10-13／10-14（兩處）同型；商店分頁頁面內容都是遊戲類 app 頁（魔力寶貝、錫葛尼斯），不是 Pokémon 本身。
- **共現事實**：每次商店分頁事件之前的同一 run 都有 `BackTitle ad found`（`PokeCard.py:364–366`，`1790755161824.png` 以 `targetOffset(-216,394)` 點擊「MUMU 的強制廣告」，之後 `1790755102280.png` 沒點到才印這行）；但 `ad found` 在沒有商店分頁的時段也大量出現（10-13 16:20–16:31 約 6 次、10-14 15:31–15:45 約 8 次，之後都正常走下去），所以只是共現、不能區分。商店分頁是否由廣告點擊開出：**沒有證據**（`ad found` 當下沒有截圖，商店分頁出現當下也沒有截圖）。
- 純記錄：未動程式。若要查來源，需要在 `ad found` 點擊後與重開機前各留一張 `CapturePic`，屬改程式，須先過 `sikulix-maintain-checklist.md`、經使用者裁示。

## 2026-10-15 補記：10-14 晚間兩個 run（`/game-log-review`，第 7 次商店分頁重開機）

- 事實（主 log `PokeCard_2026-10-14_Log.txt`、`game-scheduler_2026-10-14_Log.txt`）：19:29:20 啟動的 run（鎖 created）在 20:23:49 被排程器 `Stop-GameScripts: killed 6 process(es), semaphore cleared` 終止；20:24:57 該 tick 只 `Triggered Ankulua`；20:25:49 又一次 `Stop-GameScripts: killed 3 process(es)`；20:25:52 `Triggered PokeCard (PID=15812)`；20:26:05 新 run 的 `RemoteRun_lock.txt created`、`PokeCard start`。誰/什麼觸發這兩次 Stop-GameScripts：**排程器 log 沒寫原因，沒有證據**。
- 事實：新 run 20:26:05 起 account1 `launching`（20:26:40）；20:29:10 有 1 筆 `BackTitle ad found`；之後 `find_games TIMEOUT: expected 1 but got -1`（20:41:49）→ `BackTitle WhileForceBreak_Reboot #1` → 20:41:52 `RunCMD C:\Tools\Reboot.bat` → 20:47:17 `EnterGame Reboot.bat` 完成。截圖 `204149_RebootRemote.png`（先前已開：Google Play 分頁可見）。距 run 啟動約 15 分 44 秒。
- 事實：重開機前該 run 有 38 筆 `Status: home` tick；重開機後 `ad found` 出現於 20:59:49、21:22:54、21:23:38、21:52:50、22:03:44，run 於 22:11:26 `RemoteRun_lock.txt deleted.` 乾淨結束，同日 `Exception` 0 筆。
- 與前述序列的差異（只列）：本次 `expected 1 but got -1`（單窗），先前 10-13／10-14 下午為 `expected 2 but got -1`（雙窗）；本次只有 1 次重開機，沒有緊接的第二次（空桌面）。因窗數不同是否同因，沒有證據。
- 累計商店分頁／重開機事件：10-08、10-10、10-12、10-13、10-14 12:56、10-14 15:12、10-14 20:41。`ad found` 與事件共現、不能區分、商店分頁來源仍**無證據**（見上）。
- 未動程式、未連遠端。

## 2026-10-16 補記：10-15 15:04、10-16 16:12 兩次 `find_games TIMEOUT`（`/game-log-review`，第 8、9 次重開機事件）

- 10-15 15:04:02（14:48 run 的 RunSelfPVP 段）：`find_games TIMEOUT: expected 2 but got 1` → `BackTitle WhileForceBreak_Reboot #1` → 15:04:05 `Reboot.bat` → 15:09:31 `EnterGame Reboot.bat` 完成；之前 account1 持續 `not ready`／`home`，account2 `battle self ready`。重開機後 15:10:47 起重啟兩窗，15:15:54 `OPEN 309s`，15:15:55 account2 `ENTER timeout 10min -> STATUS_HOME`。**該次沒有緊接的第二次重開機**。本機沒有該時段的截圖（`RebootRemote.png` 只有 10-16 的兩張），所以不能說當時是否為商店分頁。
- 10-16 16:12:23（RunPool(limit) 的 account2）：account2 `home` tick 每約 19 秒連續出現 16:05:52–16:11:53；16:06:15 有 1 筆 `BackTitle ad found`；16:12:23 `find_games TIMEOUT: expected 1 but got -1` → `BackTitle WhileForceBreak_Reboot #1` → 16:12:26 `Reboot.bat` → 16:17:49 `EnterGame Reboot.bat` 完成（5 分 23 秒）。`161223_RebootRemote.png`：**單一 MuMu 視窗，分頁列最右為 Google Play，頁面是魔力寶貝（chuang games）商店頁**，兩個遊戲視窗不在。重開機後只重啟 account2（16:18:58 launching、16:21:05 `OPEN 131s`），16:23:54 `GREEN LIGHT - FLOW complete`、16:24:11 `RunPool COMPLETE target=limit`。
- 共現事實：10-16 事件前 6 分鐘有 `ad found`，與前面一致，只是共現。商店分頁來源仍**無證據**。
- 累計事件：10-08、10-10、10-12、10-13、10-14（12:56、15:12、20:41）、10-15 15:04、10-16 16:12。其中有截圖證實商店分頁的：10-08、10-10、10-12、10-13、10-14 12:56／15:12、10-16 16:12（10-14 20:41 先前已記；10-15 15:04 無截圖）。
- 未動程式、未連遠端。

## 2026-10-17 補記：17:01 第 10 次 `find_games TIMEOUT`（使用者問「今天為什麼跑這麼久」時查 log 發現）

- 10-17 run（16:45:32 起）：16:50:43 `OPEN 280s` 後 account1 `home` 與 account2 `home`/`enter` 交替；16:51:03、16:57:13 各 1 筆 `BackTitle ad found`；16:59:52–17:00:33 account2 `battle self ready`、account1 `not ready`；17:01:02 `find_games TIMEOUT: expected 2 but got 1`（`found =1` 連續 12 次）→ `WhileForceBreak_Reboot #1` → 17:01:05 `Reboot.bat` → 17:06:29 完成（5 分 24 秒）。
- `170102_RebootRemote.png`：**左側 MuMu 視窗分頁列為 Android Device／Pokémon C…／Google Play，目前在 Google Play 的魔力寶貝類商店頁（解憂夢幻島）**；右側視窗為 account2 的「私人對戰賽」密語頁。也就是 account1 的遊戲視窗被 Google Play 分頁蓋住，與先前事件同型。
- 重開機後 17:07:24 重啟 account1、17:09:23 重啟 account2，17:12:01 `OPEN 280s`、17:12:02 account2 `ENTER timeout 10min -> STATUS_HOME`，17:14:39 才進入第一場自戰。
- 累計 10 次事件，有截圖證實商店分頁者：10-08、10-10、10-12、10-13、10-14（12:56、15:12、20:41）、10-16 16:12、10-17 17:01（10-15 15:04 無截圖）。商店分頁來源仍無證據。

## 2026-11-05 02:05–02:31 account2 在 RunPool(limit) 開頭 `home` 約 15 分鐘後 `find_games TIMEOUT`（game-log-review pokecard）
### 事實
- 主 log `PokeCard_2026-11-04_Log.txt`（檔名日期為 run 起始日 11-04）：01:03:20 `RunPool START target=limit`，account1 做完（`RunPool account=account1 DONE`）後 02:02:49 `RunPool account=account2 START`；02:05:27 `EnterGame OPEN 129s`；之後 account2 `Status: home` 持續到 02:20:41（約 15 分 14 秒），其間只有 02:06:20 一筆 `BackTitle ad found`。
- 02:21:11 `find_games TIMEOUT: expected 1 but got -1` → `BackTitle WhileForceBreak_Reboot #1` → 02:21:14 `RunCMD C:\Tools\Reboot.bat` → 02:26:38 `EnterGame Reboot.bat` 完成（5 分 24 秒）；02:26:43 `pic_click wait Failed: P(1785172034659.png)`（MUMU 強制廣告關閉圖）；02:27:31 重啟 account2，02:29:40 `OPEN 131s`，02:30:55 一筆 `ad found`，02:31:06 起進 `enter`，02:31:44 第一場 limit 戰鬥。從 `OPEN` 到第一場戰鬥約 26 分鐘。
- 截圖：`Detail\020528_BackTitle_timeo.png`（02:05:28，MuMu 視窗上是萬聖節魔力寶貝廣告，有「立即下載」）；`Detail\022041_BackTitle_timeo.png`（02:20:41，同一視窗在 Google Play 的魔力寶貝：重返法蘭頁面）；`022111_RebootRemote.png` 存在但本次未開。
- 型態與本 item 上列 10 筆相同：單窗 `expected 1 but got -1`、重開機前一段時間 `home`、Google Play 分頁蓋住遊戲視窗、重開機前有 `ad found`。
### 不能說
- 不能說哪一次點擊把 Google Play 開出來：`02:05:28` 時已經是廣告畫面，`02:06:20` 的 `ad found` 發生在其後約 52 秒，截圖間（02:05:28 → 02:20:41）沒有其他畫面證據；也不能說 `ad found` 的點擊是原因（先前已記共現不能區分）。
- 不能說 02:05:27 之前的 account1→account2 交接時，遊戲視窗已是廣告狀態（沒有該時段截圖）。
- 不能說累計次數（10-17 之後的事件沒有重新逐日計數；本次是這個型態的一筆新樣本，不是第 11 次的定論）。
### 待裁示
- 與上方既有「待裁示」相同（是否在 `ad found` 點擊後與重開機前留截圖查來源；是否讓 `home` 超過一定時間就先關掉 Google Play 分頁而不是等到 15 分鐘的 `find_games TIMEOUT`）。本次補一筆代價：11-05 這一次從 `OPEN` 到第一場 limit 戰鬥約 26 分鐘（其中 `home` 空等約 15 分鐘、`Reboot.bat` 5 分 24 秒、重啟 account2 到 `OPEN` 約 2 分鐘）。

## 2026-11-05 16:19–16:36 手動正式 run（起 16:14:21）：開頭兩帳號 `home` 約 11 分鐘 → Reboot；重開機後空桌面再 Reboot（game-log-review pokecard）
### 事實
- 主 log `PokeCard_2026-11-05_Log.txt`：16:19:28 `EnterGame OPEN 257s` 之後兩帳號都是 `home`，沒有下一個功能的 log；16:30:15 `find_games TIMEOUT expected 2 but got 1` → Reboot #1（約 16:30）。這是這輪「第一個停止前進的點」。
- 截圖 `Detail\162943_BackTitle_timeo.png`（16:29，已開）：account1 的 MuMu 視窗被 Google Play「魔力寶貝」商店頁蓋住（與本 item 10-14／11-05 02:05 同型）；account2 視窗停在「雖結束了遊戲，但道具已正常獲得／OK」對話框。未開：`163015_RebootRemote.png`、`163547_BackTitle_timeo.png`。
- Reboot #1 後 16:36:40 `find_games TIMEOUT expected 2 but got -1` → 第二次重開機；截圖 `163641_RebootRemote.png`（已開）是空桌面（看不到兩個 MuMu 視窗）。與本 item 10-14「空桌面第二次重開機」同型。之後 `164214_P(1785172034659.png`（MUMU 強制廣告關閉圖找不到）後繼續往下跑。
- 16:36–16:50 之間同樣有 `BackTitle ad found`（16:50:07）與兩帳號 `home` 輪流，直到 16:50:29 account1 才進 `Enter_battle`。
### 不能說
- 不能說 Google Play 頁是被哪個點擊打開的（與 02:05 那次相同：無證據）。
- 不能說 account2 視窗的「OK」對話框為何出現、為何開頭階段沒被處理（見 [done-selfpvp-private-room-newui-20261029.md](done-selfpvp-private-room-newui-20261029.md) 同日節，另列）。
- 不能說這次 `home` 空等的 ≈11 分鐘（16:19:28→16:30:15）與 02:05 那次的 ≈15 分鐘是同一機制，只能說畫面型態相同。
- 不能說第二次重開機的空桌面成因；只有一張截圖。
### 待裁示
- 與本 item 上方「待裁示」相同（開頭 `home` 偵測要不要提早、遇到商店頁要不要先關）。補一筆代價：這輪從 16:14:21 起算，16:50:29 才第一次進戰鬥（約 36 分鐘、2 次 Reboot.bat），0 勝。

### 裁示結果（2026-11-05）
- 使用者選擇：「先關掉蓋住的頁面」（只處理 Google Play 頁蓋住 MuMu 視窗這一件，其他先不動）。
- 下一步：fix，走 `/game-fix`。空桌面第二次重開機、開頭 `home` 等待時間長度這兩件使用者沒選，維持待裁示。本次只記錄，沒動程式碼。
- 上方 11-05 16:19 節 `待裁示` 標為已裁示（僅限 Google Play 頁）。

## 裁示結果(2026-11-06)
- 問題:開機後遇到空桌面時第二次重開(11-05 16:36:40 `got -1` → Reboot #2)要不要改。使用者原話:「開機後本來就應該會空桌面 重開機沒有空桌面表示重開機失敗了」。照原話記錄,不自行詮釋成修改項目;`待裁示` 已裁示,本 review 未動程式碼、無 fix 指示。

## 裁示結果(2026-11-09,item 狀態盤點)
- 使用者選「密語對不上離開房間 / Google Play 蓋視窗」→ 決定:沿用 11-05 裁示(只處理 Google Play 頁蓋住 MuMu 視窗),本輪走 /game-fix。空桌面第二次重開、home 等待時間仍維持原記錄,未新增指示。本次只記錄,尚未動程式碼;依序走 /game-fix,每個 item 各自一輪,不合併。

## 2026-11-09 /game-fix（第 4b 輪：關掉蓋住遊戲的 Google Play 分頁）
- 依據：11-05 裁示「先關掉蓋住的頁面」（只限 Google Play 頁）。空桌面第二次重開機、開頭 `home` 等待時間不在本輪範圍（無裁示）。快照 `D:\GameKnownGood\PokeCard\2026-11-09_1331\`（用 `-Force`：log 內唯一 Exception 是本 session 測試驅動 12:29:58 的 TypeError，已修；11-08 22:09 有完成標記）。
- 做法（5 行，`BackTitle` 在「首頁標記已在就 return True」之後、逾時判斷之前）：全螢幕零等待找 Google Play 分頁的 ✕，找到就點並寫 `BackTitle close GooglePlay tab`；**點完不 return**，仍往下走原本的逾時／重開機流程（避免 10-08 那種「點了沒效果、無限重點」不升級的情況）。
  - 樣板 `1794220000001.png`（「Google Play ✕」3 分頁寬度，142×30，點擊偏移 +56）、`1794220000002.png`（「Goog ✕」4 分頁寬度，106×30，偏移 +36），都含 Play 圖示與文字，不用單獨的 ✕（會誤點旁邊 Pokémon 分頁的 ✕）。相似度 0.85。
- 離線比對（SikuliX Finder，唯讀）：4 張封存截圖（11-05 02:20、10-16 16:12、10-16 16:29、10-17 17:01）A／B 各自對到自己那型：1.000／0.960／0.971／1.000，另一型 0.63–0.71（低於 0.85）；本機 Detail 60 張一般畫面兩張樣板皆 <0.5。點擊座標算術：樣板中心＋偏移＝該截圖的 ✕ 位置（519／1342）。
- live 單跑（驅動 `EnterGame()` → 兩帳號各呼叫 `BackTitle`，13:38–13:44）：兩帳號 `BackTitle -> False`（剛進遊戲尚未到首頁，走過新增區塊），沒有 Exception、**沒有** `close GooglePlay tab` 誤點；ExitAPP 13:44:48–54、鎖 13:44:54 已刪；`#TMP` 已拔、PokeCard.py 與快照只差這 5 行。
- 重複片段檢查：新增 5 行無重複；`BackTitle` 內既有 377–394 行有 4 組 4 行重複（`1780391987468`／`1780392001403`／`1779956027163`／`1788267355729` 的 exists＋wait 對），是使用者既有程式碼，只記「候選抽取：同結構×2、建議簽名 `_BackTitleStuckRule(region, check_pic, click_pic)`」，未改。
- 不能說：**不能說這個問題已修復。** 蓋住遊戲的分頁來源仍不明，無法讓它在需要時出現，所以「找到分頁→點到 ✕→分頁關掉→遊戲視窗露出」這條 live 路徑**沒有跑過**；已驗證的只有：樣板離線對得到、座標算得對、沒蓋住時不誤點、不影響原流程。點 ✕ 是否真的關掉分頁（10-08 曾有點了無效的紀錄）未知。
- 殘留：無（沒有產生 PokeCard 測試截圖；新增 2 張樣板圖是正式功能檔，保留）。
- 待裁示：無新增。下次排程再出現 Google Play 蓋住時，看 log 有沒有 `BackTitle close GooglePlay tab`、之後是否仍 `find_games TIMEOUT`，再判定有沒有效。

## 2026-11-15 追加（`/game-fix --all pokecard` 唯讀盤點；沒改程式、沒跑行程）
### 事實
- 11-13 起這個 item 相關的關鍵訊號：`find_games TIMEOUT` 11-13 ×2、`WhileForceBreak_Reboot` 11-13 ×2（11-10 ×5／×9 最多）；11-14 兩者皆 0（11-14 主要是我的單跑測試，非排程整輪）。
- 11-09 加進 `BackTitle` 的「關 Google Play 分頁」（`close GooglePlay tab`）：10-30～11-14 主 log 掃描，我在上面的掃描沒有數這個字串；是否曾在自然運行中觸發，**未查**（下一步用 `BackTitle close GooglePlay tab` 搜 11-09～11-14 即可）。
- 11-13 17:11:00 `find_games TIMEOUT` → `BackTitle WhileForceBreak_Reboot #1` → Reboot.bat → 17:16:26 `EnterGame` 後 17:16:30 `NoneType` 例外，該例外已另記於 [todo-friendclick-region-none-exception-after-reboot.md](todo-friendclick-region-none-exception-after-reboot.md)（11-13 追加，`PokeCard.py:853` 守衛已加，未 live 驗證）。是否由 MuMu商店／Google Play 蓋窗造成這次 find_games 逾時：未開截圖，沒有證據。

### 不能說
- 不能說 11-14 的 0 筆代表蓋窗問題消失：該日沒有排程整輪。
- 不能說「關 Google Play 分頁」有效或無效：沒有自然觸發證據。

### 待裁示
- 無新增。

### 2026-11-15 更正（同日稍後查完）
- 上一節「`close GooglePlay tab` 是否自然觸發：未查」已查：NAS 主 log 11-09 `BackTitle close GooglePlay tab` ×3（15:50:36、15:51:01、15:51:39，約 25–38 秒一次，每次後面緊接 account2 `home`）、11-10 ×1（08:40:40）；11-11、11-12、11-13、11-14 為 0。
- 只確認：該分支有被走到（11-09 那 3 次連續間隔很短，看起來每次點完仍沒離開 BackTitle，與 11-09 item 寫的「點完不 return」設計一致）。**沒有**開 11-09 15:50 與 11-10 08:40 之後的截圖，所以不知道分頁是否真的被關掉、也不知道這 4 次是誤點還是真的有分頁蓋住。
- 不能說：不能說 Google Play 蓋窗已被處理（4 次出現的畫面證據沒看）；也不能說是誤點。
- 待裁示：無新增；若要判定，下一步是對 11-09 15:50:36／15:51:01／15:51:39、11-10 08:40:40 前後各抓 Detail 截圖（NAS `Record\Detail\`）看。

## 2026-11-18 /game-log-review：MuMu商店分頁蓋住 account1（14:55，這輪「第一個停止前進的點」）＋`close GooglePlay tab` 自然觸發 3 次（16:58–16:59）
### 事實 A：14:55–15:13 開頭卡住
- 11-18 run 14:43:36 起。account2 停在 `battle self ready`，account1 反覆 `home`／not ready；沒有下一個功能的 log，這是這輪第一個停止前進的點。14:50:15 有一次 `BackTitle ad found`。
- 14:55:58 `BackTitle generic: back key (miss x7)`（通用階梯第一次 live 觸發），14:56:10 `home verify=0`（無效）。截圖 `145557_BTbackpre.png`、`145610_BTbackpost.png`（已開）：account1 的 MuMu 視窗被 MuMu商店（Google Play 頁）分頁蓋住，前後畫面一致。
- 14:59:31 `find_games TIMEOUT expected 2 but got 1` → `WhileForceBreak_Reboot #1` → 14:59:34 `RunCMD Reboot.bat` → 15:04:59 `EnterGame Reboot.bat`。截圖 `145859_BackTitle_timeo.png`、`145931_RebootRemote.png`（已開）同樣是商店分頁蓋住 account1。
- 到 account1 回到首頁約 15:13；約 14 分鐘＋兩帳號重新登入。重開機後 15:05:03 account2 `password marker mismatch`，另列於 [done-selfpvp-password-typed-wrong-20261114.md](done-selfpvp-password-typed-wrong-20261114.md)。
- 這次的蓋窗分頁類型與本 item 11-05 16:29、10-14 相同（Google Play 商店頁），但蓋住的是 account1（舊樣本多為 account2）。`1785172034659.png`（商店分頁 ✕）在這段沒有 `Close MUMUADV`，沒有進入 10-08 那種「點到＝return」空轉。
### 事實 B：`BackTitle close GooglePlay tab` 自然觸發
- 16:58:54、16:59:22、16:59:47 各一次（約 28／25 秒間隔，每次前後是 account2 `mail_receive`／`unknown stage` 或 account1 `home`）。這是 11-09 加的 5 行（`PokeCard.py:399-403`）第三次自然出現（11-09 ×3、11-10 ×1 見 11-15 更正節，11-18 ×3）。
- 該時間窗（16:58–16:59）`Detail\` 沒有截圖（最近的是 16:56:27／16:56:32 的 `MRDbg`、17:00:44 的 `account2MRStuck`），所以**沒有畫面證據**說明是哪個視窗、是真有分頁還是別處誤命中。17:00:44 的 `170044_account2MRStuck.png` 顯示 account2 在包裹畫面、無商店分頁。
- 與包裹畫面事件（16:51:44、17:00:44）在同一時間窗，只是時間接近，不歸因；包裹那邊另列於 [todo-mail-receive-unswipeable-promo-pack.md](todo-mail-receive-unswipeable-promo-pack.md)。
### 不能說
- 不能說 14:55 的商店分頁是被哪個點擊或哪次 `BackTitle ad found` 打開的（14:50:15 的廣告分支時間在前，但沒有畫面證據）。
- 不能說 `close GooglePlay tab` 有效或無效：這 3 次沒有點擊前後畫面。11-09 的 3 次也沒有看。
- 不能說通用階梯的返回鍵「對商店分頁無效」是 ESC 的問題還是焦點的問題：只有一次前後畫面一致的樣本。
- 不能說 14:55 事件與 16:58 事件相關。
### 待裁示（候選，未擇定；皆需先過 `sikulix-maintain-checklist.md`）
- (a) 在 `close GooglePlay tab` 命中時補一張前後 `#DBG` 截圖（只加截圖），下次自然發生時能知道分頁有沒有被關掉。
- (b) 通用階梯在「返回鍵無效（`home verify=0`）」之後，下一階嘗試關商店分頁（沿用既有 `1794220000001/2.png` 樣板），而不是等 15 分鐘 `find_games` 逾時重開機；需要先確認這輪 14:55–14:59 的 `close GooglePlay tab` 為何沒出現（樣板是否對得上該分頁寬度，目前沒查）。
- (c) 維持現狀。
### 11-18 §4 檢查清單核對（`sikulix-maintain-checklist.md`，候選 (a)(b)）
- 群組 3：(b) 是新增「復原動作」不是延長等待，符合規則 10（逾時只重試）；群組 5：本節 Part A（階梯無效）與 Part B（GooglePlay 三次自然觸發）已分開記錄，沒有合併成因；(b) 前要先查 14:55–14:59 為何沒觸發 `close GooglePlay tab`。未動手，等裁示。

## 裁示結果（2026-11-18，`/game-log-review` 結尾詢問）
- 題目：account1 被 MuMu 商店分頁蓋住、返回鍵無效、靠重開機救回（約 18 分），要怎麼處理。
- 使用者選擇：**先查原因再加關分頁步驟（建議）**。
- 據此（只記錄，未動手）：下一步走 `/game-fix`——先查 14:55–14:59 為何沒有觸發既有的 `close GooglePlay tab`（`PokeCard.py:399-403`），再讓階梯在 `verify=0` 後多一步關商店分頁、關不掉才進原有升級；新動作屬動使用者既有 `BackTitle` 程式碼，動手前須走 game-fix 流程（快照、檢查清單、實跑到成功）。上方 `待裁示` 標為已裁示。

## game-fix 處理（2026-11-19，`/game-fix --all pokecard`；裁示依據＝2026-11-18 使用者選「先查原因再加關分頁步驟」）
### 事實
- known-good 快照：`D:\GameKnownGood\PokeCard\2026-11-19_0859`（234 檔）。
- 步驟 1（讀原始碼與樣板圖）：`BackTitle`（`PokeCard.py:380-`）原本的關分頁迴圈只有 `1794220000001/2.png`（兩張都是「Google Play ✕」分頁）；「MuMu商店 ✕」樣板 `1785172034659.png`（156x27）只在 `region` 為 None 的 `if not region and not force` 分支（`PokeCard.py:386`）才會被點。11-18 14:55 蓋住 account1 的是 MuMu商店分頁（`145859_BackTitle_timeo.png`，分頁列 Android Device｜Pokémon｜MuMu商店），所以 `close GooglePlay tab` 沒有觸發——樣板根本不是這個分頁。
- 步驟 2（離線比對，SikuliX `Finder` 對歷史截圖，不碰遠端、不取鎖）：舊樣板 `1785172034659.png` 的 `+67,0` 落點距實際 ✕ 偏右約 19 px（11-18 截圖 ✕ 在 x≈630、落點 649；10-08 `144214_BackTitle_timeo.png` ✕ 在 x=1340、落點 1359，落在分頁右緣的空白處）。樣板圖裡 ✕ 與文字距離 41 px，實際三分頁版面只有 23 px（樣板截於較寬的分頁）。舊樣板在 10 張歷史截圖上分數 0.79–0.88（`0.85` 門檻下 4 張不過）。
- 新樣板 `1794220000003.png`（140x27，從 `145859_BackTitle_timeo.png` 裁 `(504,55)`，含圖示、文字與 ✕）在 10 張歷史截圖（10-04 `003333`、10-05 `154848`/`161121`、10-06 `084924`/`093142`、10-08 `144214`/`162256`/`174304`、10-10 `151728`/`155048`；左右兩個視窗位置都有）全數命中，分數 0.873–0.997，落點（`+56,0`）都在 ✕ 上（`144214` 已打開對照：✕ x=1340、落點 1340）。
- 改動（`PokeCard.py:399-404`，只動 `BackTitle` 的關分頁迴圈）：迴圈由 2 張 Google Play 樣板擴成 3 張，第 3 張＝`Pattern("1794220000003.png").similar(0.80).targetOffset(56,0)`，命中印 `BackTitle close MuMuStore tab`；新圖已放進 `PokeCard.sikuli\`。語法檢查：Python 3 `ast.parse`、SikuliX Jython `compile` 皆 OK。步驟 6A（`dup-check.ps1 -Function BackTitle`）：只有使用者既有碼 `PokeCard.py:431-448` 的 4 組 4 行重複，非本次新增、未抽取，記為候選。
- 清理：離線測試用 `PokeCardStoreTplTest.sikuli` 已封存到 `\<NAS-IP>\OldData\game-fix\pokecard\2026-11-19\`（含 MANIFEST.txt）並刪本機；此次沒有遠端實跑，沒有產生 `Detail` 測試截圖、沒有取鎖。
### 不能說
- **不能說「已修復」**：點擊真的能把分頁關掉，沒有 live 證據（需要遠端上實際出現 MuMu商店分頁，目前無法自己製造）。離線證據只證明「樣板對得上、落點在 ✕ 上」。
- 不能說 11-18 14:55 之後那 4 分鐘就是因此而多耗：沒有點擊前後畫面。
### 待驗證（我自己的觀察清單，不是使用者待辦）
- 下次自然 log 出現 `BackTitle close MuMuStore tab` 時，看緊接的下一張截圖（`BTbackpre`／`BackTitle_timeo`）分頁是否消失；失敗就回修。
### 待裁示（收尾集中問）
- `PokeCard.py:386`（`region` 為 None 分支）仍用舊樣板 `1785172034659.png` + `targetOffset(67,0)` + `Close MUMUADV`；這就是 10-08 「Found 1149 次畫面不變」的那條路徑，落點偏右 19 px。改成新樣板屬動使用者既有碼（規則 6），尚未動。

### 裁示結果（2026-11-19 收尾，`/game-fix --all` 結尾詢問）
- 問題：`BackTitle` 開頭「region 為 None」那一支（`PokeCard.py:390`，log `Close MUMUADV`）還用舊樣板 `1785172034659.png`（`+67,0` 落點偏右 19px）。使用者原話：「**依照 /game-fix處理**」→ 決定：fix（走 game-fix 流程）；`待裁示` 標為已裁示。
- 已做：該行改用 `1794220000003.png`（`similar 0.80`、`targetOffset(56,0)`，與同函式迴圈那組一致，離線 10 張歷史截圖落點皆在 ✕ 上）；舊呼叫留成註解一行（規則 6，要退回只改回這行）。`1785172034659.png` 因註解仍引用，不封存。
- **未 live 驗證**：這一支只在「找不到 MuMu 視窗（region 為 None）且被商店分頁蓋住」時走到，沒辦法人為重現；等自然發生時看 log `Close MUMUADV` 之後是否仍 `EnterGame`。不寫「已修復」。
- 詮釋註記：使用者沒選「保持原樣」或「只記錄」，故解讀為「照 game-fix 流程把它一併處理」，沿用迴圈那組的同一份離線證據。若使用者原意是別的，退回只需改回註解那一行。

## 2026-11-20 補（`/game-log-review pokecard` 第二輪：`1794220000003` wait-Failed）
### 事實
- Run D 內 `1794220000003.png`（MuMu 商店分頁 ✕）`wait` 失敗 2 次：18:27:03、18:30:42，兩次都緊接在 `ExitAPP`／closeMUMU 之後。
- 截圖：`182703_P(1794220000003`：左窗在 PROMO-C 包裹畫面、右窗已不在；`183042_P(1794220000003`：左窗不在、右窗空白載入中。兩張都沒有商店分頁。
- 對照原始碼：這是 `PokeCard.py:391`（`BackTitle` region 為 None 分支）找不到 ✕ → 回傳 False → `EnterGame()` 的路徑，也可能是 `:407` 迴圈第 3 個項目；兩者畫面都沒有商店分頁，所以是「正常不存在」的失敗，不是樣板不準。
- 「真的有商店分頁並點掉 ✕」的正向路徑，目前仍然沒有一次 live 看到。
### 不能說
- 不能說 11-19 的換圖修好了：正向路徑沒走過。
- 不能說這 2 次 wait-Failed 是問題：畫面證明沒有商店分頁，只是 `method="wait"` 在「正常不存在」時也會截圖留下失敗紀錄。
- 這 2 次 Failed 與 mail-pack 的 account1 失敗發生在同一段時間（ExitAPP→重啟），不代表有因果。
### 待裁示
- 無必須裁示。候選（只在之後要改這一行時考慮）：若程式碼要動，探測性質的檢查依 `sikulix-maintain-checklist.md` 群組 4 應改成保留 `region=` 的裸 `exists`，避免每次正常探測都截圖。本輪不提議改動。

## 2026-11-21 補（`/game-log-review pokecard`：`1794220000003` wait-Failed ×2）
### 事實
- 11-21 run 內 `1794220000003.png`（MuMu 商店分頁 ✕）`wait` 失敗 2 次：17:02:22、17:05:56，都緊接在 `mail_receive` 逾時 → `ExitAPP`／`BackTitle recover: close window` 之後（17:01:58／17:05:32）、`EnterGame` 重啟之前。
- 截圖：`170222_P(1794220000003.png`：左窗（account1）已關閉；右窗（account2）頂部分頁列是遊戲分頁＋✕，視窗內是「獲得道具」對話框（OK 鈕未按）。`170556_P(1794220000003.png`：左窗空白載入中、右窗已不在。兩張畫面都**沒有 MuMu 商店分頁**。
- 與 11-20 的 2 次相同型態：失敗時畫面無商店分頁。「真的有商店分頁並點掉 ✕」的正向路徑，至今仍沒有一次 live 看到。
### 不能說
- 不能說這 2 次是問題或樣板不準：畫面證明沒有商店分頁（探測性質的正常不存在）。
- 不能說 11-19 換圖已修好：正向路徑沒走過。
- 與 [card-reveal 卡住](todo-mail-receive-card-reveal-after-pack-open-stall-20261121.md) 同一段時間發生（ExitAPP→重啟），不代表有因果。
### 待裁示
- 無（沿用 11-20 補充段的觀察；若之後要改這一行，探測性質檢查依檢查清單群組 4 保留 `region=` 的裸 `exists`）。

## 2026-11-26 補（`/game-log-review pokecard`：`1794220000003` wait-Failed ×5）
### 事實（log：`PokeCard_2026-11-25_Log.txt`、`PokeCard_2026-11-26_Log.txt`；截圖：`Detail\`）
- 樣板 `1794220000003.png` 內容是「MuMu商店 ✕」分頁（讀樣板圖確認）；`PokeCard.py:431,447`（相似度 0.80、offset 56,0、`method="wait"`）。
- 11-25 遊戲日檔 4 次：21:32:50、21:56:40、22:26:43、22:57:38，**全部在 21:08 那輪 random 補打**（見 [EnterGame 未開機 item](todo-entergame-mumu-instances-stay-off-after-launch-cmd-20261125.md)）；11-26 遊戲日檔 1 次：16:06:35（account2 `home` 後 2 秒，promo-pack 復原之後）。08:28 那輪 0 次。
- 截圖（逐張看過）：
  - `213250_`（21:32:50）：遠端桌面上 MuMu 多開管理器，#0／#1 都「未開機」，背後有 NIKKE「正在登入遊戲…」視窗；**沒有商店分頁**。同一分鐘 log 有 `PinWindow: account1 window not found`（21:32:35）、`PinWindow: account2 window not found`（21:32:48）。
  - `215640_`（21:56:40）：遠端桌面被 NIKKE「正在登入遊戲…」視窗蓋住，看不到 MuMu／CMD 視窗；沒有商店分頁。
  - `222643_`、`225738_`（22:26:43、22:57:38）：畫面是**本機桌面**（Chrome 遠端桌面視窗不在畫面上；對照 log：兩次都緊接 `CloseRemote fail`，22:26:45、22:57:40 才 `OpenRemote ClickRemote`），沒有遠端畫面可比對。
  - `160635_`（11-26 16:06:35）：遠端桌面中間一個 MuMu 視窗顯示「禮物盒／沒有可領取的道具」，標題列有兩個分頁——第一個是 MuMu 圖示＋「A…」（截斷），第二個（作用中）是遊戲圖示＋✕；右半邊是空的桌面。第一個分頁的文字開頭是「A」，不是樣板的「MuMu商店」。
- 所以這 5 次都是「畫面上沒有『MuMu商店』分頁」的失敗（其中 2 次連遠端畫面都不在），與 11-20、11-21 兩節同型。「真的有商店分頁並點掉 ✕」的正向路徑，至今仍沒有一次 live 看到。
### 不能說
- 不能說 11-19 換圖修好了：正向路徑沒走過。
- 不能說這 5 次是樣板不準：4 次畫面證明沒有遠端畫面或沒有商店分頁；16:06:35 那張第一個分頁的標題是「A…」，不能斷定它不是商店分頁的另一種標題，也沒有證據它是。
- 不能說 21:32 的 NIKKE 視窗造成這些失敗，或造成 MuMu 未開機：只看到它在 21:32／21:56 的畫面裡，23:00 的截圖已不在。
- 不能說 16:06:35 與同時段 promo-pack 復原有因果：同一段時間發生，沒有證據。
### 待裁示
- 無（觀察項）。沿用前兩節的候選：若之後要改這一行，探測性質的檢查依 `sikulix-maintain-checklist.md` 群組 4 保留 `region=` 的裸 `exists`；本輪不提議改動，故沒有新的限制需要 simply-check。

## 2026-11-27 補（`/game-log-review pokecard`：使用者列三種處理廣告分頁的做法，要選「速度快穩定度高」的）
> 常駐事實已寫進 [agent/PROJECT.md](../agent/PROJECT.md) 第 5 節；本節是這次的比較與證據。只記錄，未改程式碼。

### 更正前面的記載
- 本 item 11-20／11-21／11-26 三節寫「『真的有商店分頁並點掉 ✕』的正向路徑，至今沒有一次 live 看到」：**這句要更正**。11-25 有一筆（下方），那三節講的是 `1794220000003` 的 wait-Failed，那 9 次失敗的畫面確實沒有商店分頁，這部分不變。

### 事實 A：11-25 的 MuMu商店分頁（log：`PokeCard_2026-11-25_Log.txt`；截圖：`Detail\`）
- 14:32:37 `BackTitle ad found` → 14:32:58 `generic: back key (miss x4)` → 14:33:09 `generic: home verify=0` → **14:33:18 `BackTitle close MuMuStore tab`**。從 `ad found` 到關分頁 41 秒。
- 截圖 `143257_BTbackpre.png`（14:32:58）：account2 有三個分頁，作用中的商店分頁停在「機動三國」App 詳情頁，視窗是橫向；`143309_BTbackpost.png`（14:33:09，back key 之後、關分頁之前）：仍是商店分頁，內容變成商店首頁。
- 關分頁之後：14:33:36～14:34:59 `Status` 在 `home`／`battle_self_ready` 之間來回；**14:34:14 又一次 `BackTitle ad found`（距第一次 97 秒）**；**14:35:00 `Status: enter`**。`143543_account2EBSP.png`（14:35:44）：account2 只剩兩個分頁，畫面是「對戰」頁。

### 事實 B：11-21 的 Google Play／Chromium 分頁（log：`PokeCard_2026-11-20_Log.txt`＝遊戲日 11-20 的檔，NAS `Detail\`；截圖：`003923_BTbackpre.png`、`003936_BTbackpost.png`）
- 00:34:04 `ad found` → **00:34:24 `close GooglePlay tab`** → 00:34:42～00:36:14 `Status: home` 持續 → 00:35:55 又一次 `ad found` → 00:36:35 `enter` → 00:37:35 `close GooglePlay tab` → 00:37:52 `enter`、00:38:24 `enter` → 00:38:57 `battle`；00:39:24 `generic: back key (miss x9)`、00:39:36 `home verify=0`、00:39:37 `battle`；00:40:14、00:40:40 又有 `ad found`。
- 截圖 00:39:23：account1 有第三分頁「G…」（Google Play）、視窗內容是空白載入圈；account2 有 Chromium 分頁（`app-ptcgp.pokemon-support.com` 說明頁）。00:39:36：account2 回到遊戲開頭畫面，第三分頁標題「C…」。
- 程式的關分頁樣板見 [PROJECT.md §5](../agent/PROJECT.md)「程式現況」。

### 推薦（依上面證據；程式現況見 [PROJECT.md §5](../agent/PROJECT.md)）
- **選 2（關分頁）**：使用者原話只要求「選一個速度快穩定度高的」（「先點廣告讓他開出來」是三種做法共用的前提）；2 是三種中唯一有 live 樣本的（事實 A：11-25 14:33:18 關分頁，約 100 秒後 14:35:00 出現 `Status: enter`；關分頁與 enter 的先後只有時間順序，中間沒有截圖，因果沒有證據）；3 沒有程式。
- 2 的證據只有「1 筆乾淨樣本＋1 段重複出現的樣本」，不是穩定證明。缺口：Chromium 分頁沒有 ✕ 樣板（事實 B）。
- 2026-11-27 simply-1 第十九次答 `no`，五點偏差已處理：①刪「唯一已在程式裡」（PROJECT.md:82 寫 BackTitle 已有整個重啟階梯，兩處矛盾）；②「畫面回來」改成「約 100 秒後出現 enter，沒有因果證據」；③刪「97 秒內又跳一次」缺口（`ad found` log 在沒有商店分頁時也大量出現，不能當成廣告又跳的證據，見本 item 10-14 節）；④刪「速度快」優勢論斷（2 的乾淨樣本 ad found→enter 約 143 秒，與 1 的 OPEN 148～394 秒同級，沒有比較出速度差）；⑤刪「3 沒有任何 live 樣本」的缺席論斷，只留「3 沒有程式」。

## 2026-11-27 補二（選項 2 的 live 驗證：Chromium 分頁樣板；做法細節見 [runtime/OPERATION-DETAILS.md](../runtime/OPERATION-DETAILS.md)）
- 使用者答（AskUserQuestion）：Q1「做選項 2（建議）」、Q2「用 /initiative 方針處理，還有疑問再問我」。依 game-fix 規則 6／7 以新樣板＋實跑驗證後接進 `BackTitle`。
- 新增樣板 `1794270000001.png`（Chromium 分頁，寬版，140x27）：互動測試分數 0.94，落點在 ✕ (668,67)，分頁關閉；沒有 Chromium 分頁時 `pic_click` 回 None，不誤點。
- 最終版 `BackTitle`（測試副本 `PokeCardAdTabFinal`＝`PokeCard.py` 前 1916 行＋臨時 main）實跑：account2 先確認有 Chromium 分頁（=1），log `17:01:08 BackTitle close Chromium tab`，之後分頁消失（=0），截圖 `170140_AdFinal_account.png` 右窗回到 2 分頁。account1 該次點「聯絡我們」後分頁開得比 8 秒慢，沒有取得樣本。
- **新發現：Chromium 分頁有兩種寬度**。測試後殘留的 account1 視窗是窄版（視窗 x240–1163，標題被截成「Chromiu」），寬版樣板分數 None；另裁窄版 `1794270000002.png`（124x27，`targetOffset(48,0)`）：同一畫面分數 1.0，點下去分頁關閉（17:18:28 `cleanup: narrow chromium present, click close`）。同一個畫面上寬版 None、窄版 1.0，沒有互相誤命中。
- **測試腳本的缺口（照實記）**：`PokeCardAdTabFinal` 的 `finally` 用舊 region 呼叫 `ExitAPP`，account1 的分頁殘留使視窗放大位移，舊 region 對不到 ✕，log 17:01:43 只有 `ExitAPP start`／`ExitAPP finish` 沒有 `closeMUMU`，視窗被留在遠端桌面（鎖已放）。這違反 game-fix 規則 14 的精神（ExitAPP 沒收乾淨就放鎖）；17:18 用同一支測試腳本重新偵測視窗後補收，`ExitAPP closeMUMU` 已執行，遠端桌面截圖確認沒有 MuMu 視窗。之後臨時 main 的 `finally` 改成先關殘留分頁、`DetectWindows` 後再 `ExitAPP`。
- 這個缺口同時說明：**位置式（region）流程在廣告分頁作用中時會失效**，所以 `BackTitle` 用整段「icon＋標題＋✕」比對、不依賴視窗 region。
- 接入：`PokeCard.py` `BackTitle` 的樣板迴圈現有 5 筆（Google Play 2 筆［3／4 分頁寬度］、MuMu商店 1 筆、Chromium 2 筆［寬、窄］）。晉升追蹤：連續 5 個排程日，或排程 log 出現真實的 `BackTitle close Chromium tab`（game-fix 規則 11）。
- **最終交付版 live 確認（2026-11-27 17:25～17:34，`PokeCard.py` 前 1916 行含兩個 Chromium 樣板）**：account1 在關分頁前窄版分數 0.86（寬版 None）→ log `17:32:50 BackTitle close Chromium tab` → 之後兩種樣板都 None；account2 寬版 0.95（窄版 None）→ `17:33:59 BackTitle close Chromium tab` → 之後都 None。收尾 `ExitAPP closeMUMU` 兩個帳號都執行，鎖放掉後遠端桌面截圖沒有 MuMu 視窗。同一種分頁在兩個帳號視窗各出現一種寬度，兩種樣板都需要。
- 清理：測試資料夾 `PokeCardAdTabTest.sikuli`（194 檔）、`PokeCardAdTabFinal.sikuli`（185 檔）已封存到 `<NAS-SMB>\OldData\game-fix\pokecard\PokeCardAdTab*.sikuli` 並核對一致；`Detail\*_AdTab_*`／`*_AdFinal_*` 42 張截圖已刪。**本機刪除後被 `pull-scripts.ps1` 從 `R:` 鏡像拉回兩次**，17:5x 把 `R:\CloudData\...\Sikulix-new\` 上的兩份與本機一併刪除（根因與做法見 `done-sikulix-folder-leftover-test-folders-pokecard-20261127.md`、`runtime/OPERATION-DETAILS.md` §3）。

## 2026-11-28 /game-log-review pokecard（11-27、11-28 遊戲日的 `BackTitle recover` 後 `1794220000003.png` wait-Failed ×3；只記錄，不改程式碼）
### 事實
- 三次 `BackTitle recover: close window` 之後各出現一次 `[pic_click][wait] Failed: P(1794220000003.png) S: 0.8 T: 56,0`：11-27 遊戲日 11:58:31（a2 復原）、12:05:48（a1 復原），11-28 遊戲日 16:37:34（a1 復原）。Failed 都在 `ExitAPP` 與 `BackTitle recover: close window` 之後約 13–35 秒（33、13、35 秒）。
- 三次之後都走到 `EnterGame OPEN`（165 s、145 s、139 s）並正常完成當天流程（兩個遊戲日皆 `GREEN LIGHT`）。
- 這三次復原的 log 區段（11-27 11:57–12:09、11-28 16:36–16:41）沒有 `BackTitle close …` 事件（兩份 log 中唯一的 `BackTitle close Chromium tab` 三筆是 11-27 17:01、17:32、17:33 的手動測試）：這三次沒有廣告分頁被點到。
- 兩個 Chromium 分頁樣板（`1794270000001`／`1794270000002`）自 11-27 17:32 起仍沒有排程 log 的 `BackTitle close Chromium tab` 事件。
### 不能說
- 不能說這三次 Failed 代表 MuMu 商店視窗存在：log 只有 wait 找不到，沒有截圖證明當下畫面沒有商店分頁；也不能說是良性（沒有逐一核對三次的畫面）。
- 不能說 Chromium 樣板已被排程驗證：目前只有 11-27 手動測試的 live 確認；排程日沒有觸發。
- 不能說已修復：沒有任何修改。
### 待裁示
- 無。晉升追蹤維持原計數；等排程 log 出現真實的 `BackTitle close Chromium tab`。

## 2026-11-29 /game-log-review pokecard（11-29 遊戲日 log 17:00–17:06；只記錄，不改程式碼）
### 事實
- `1794220000003.png` wait-Failed 兩筆，都在包裹復原的 `ExitAPP` 之後：
  - 17:01:24：account2 `ExitAPP` 17:00:50 完成後約 34 秒；對應截圖 `170124_P(1794220000003.png`。
  - 17:06:02：account1 `ExitAPP` 17:05:34 完成後約 28 秒；對應截圖 `170602_P(1794220000003.png`。
- 17:06:02 的截圖：account1 視窗不存在（桌面），account2 在寶可夢標題畫面（Ver.1.8.1）；沒有廣告／商店分頁。兩筆之後 `EnterGame OPEN` 都正常完成（159 s、180 s）。
- 17:01:24 的截圖（`170124_…`）的畫面內容沒有在這次記錄逐項描述；兩筆前後都沒有 `BackTitle close …` 事件。
### 不能說
- 不能說這兩筆 Failed 代表 MuMu 商店視窗存在：17:06:02 的畫面是「視窗已關閉」，是 `ExitAPP` 之後該有的狀態；wait 在視窗關閉後仍在找樣板圖。
- 不能說 Chromium 樣板已被排程驗證：本日沒有廣告分頁、沒有 `BackTitle close Chromium tab` 事件。
- 不能說已修復：沒有任何修改。
### 待裁示
- 無。晉升追蹤維持原計數；等排程 log 出現真實的 `BackTitle close Chromium tab`。

## 2026-12-01 補（`/game-log-review pokecard`：`1794220000003` wait-Failed ×1，11-30 遊戲日）
### 事實
- 19:11:49 `[pic_click][wait] Failed: P(1794220000003.png) S: 0.8 T: 56,0`：account1 包裹復原（19:10:38 `pack screen -> recover and retry`）後，19:11:18 `ExitAPP finish` → `BackTitle recover: close window`，約 31 秒後 wait 失敗；對應截圖 `191150_P(1794220000003.png`。
- 截圖內容：account1 視窗已不存在（左半是桌面）；右窗（account2）顯示遊戲內「高級擴充包 MEGA／圖鑑登錄數量 365」的畫面，上方分頁列是遊戲分頁＋✕，沒有商店分頁。
- 之後 19:14:33 `EnterGame OPEN 134s` 正常完成。同日沒有 `BackTitle close …` 的商店／Chromium 分頁事件。
### 不能說
- 不能說這筆 Failed 代表商店視窗存在：截圖裡沒有商店分頁。
- 不能說已修復：沒有任何修改。
### 待裁示
- 無。與 11-29 一樣，包裹復原的 `ExitAPP` 之後 wait 找不到商店 ✕；晉升追蹤維持原計數。

## 2026-12-03 寫入 /game-log-review pokecard（12-02 遊戲日；只記錄，不改程式碼）
- 17:50:59 排程以外的手動正式輪出現 `BackTitle close Chromium tab` ×1（17:50:35 `BackTitle ad found` 之後、account2 回合）。這是主流程第一次看到的真實事件（之前三筆是 11-27 的手動測試）；寬版或窄版哪一張樣板命中，log 不記。
- `1794220000003.png` wait-Failed ×2：19:38:26、19:42:04（截圖 `193826_P(1794220000003...`、`194204_P(1794220000003...`），分別在 `BackTitle recover: close window` 19:38:11、19:41:43 之後。
- 讀碼觀察（`PokeCard.py:431–432`）：`BackTitle` 在沒帶 `region`／`force` 時，先用 `method="wait"` 找這張 MuMu商店 分頁樣板，找不到就呼叫 `EnterGame()`。依這段程式碼，視窗剛關掉、沒有商店分頁時出現 wait-Failed 之後接 `EnterGame` 是預期走法；兩次之後都有 `EnterGame OPEN`（143 s／148 s）。
- 17:50:59 那筆沒有當下的截圖：只有 log 事件，分頁有沒有消失沒看到畫面；整輪只有這 1 筆。

## 已搬至（2026-12-05 領域規則掃描）

- agent/AGENT.md 規則 19

## 2026-12-11 `/game-log-review pokecard`（審 12-09、12-10 兩個遊戲日；唯讀，只記錄）
### 事實
- 兩個排程輪都出現同一條序列：account2 到 `battle_self_ready`（12-09 23:05:51、12-10 23:49:25），account1 一直 `home`／`not ready`，中間有 `BackTitle generic: back key (miss x5/x6)` 與 `home verify=0`；約 3 分鐘後 `find_games TIMEOUT expected 2 but got 1`（12-09 23:09:16、12-10 23:52:13）→ `BackTitle WhileForceBreak_Reboot #1` → `Reboot.bat`（23:09:18、23:52:15）→ 約 5.5 分後遠端回來（23:14:41、23:57:39）→ 重開兩個 MuMu（`EnterGame OPEN 290s`、`311s`）→ 之後兩輪都 `GREEN`（12-09 22:53:27→01:19:48，約 2h26m；12-10 23:36:36→02:06:10，約 2h30m）。
- 12-10 截圖（已開檔）：`234909_BTbackpre.png`（23:49:10）、`235144_BackTitle_timeo.png`（23:51:45）——account1 側是放大的 MuMu 視窗，分頁列 Android Dev／Pokémon／MuMu商店，內容是 MuMu商店的遊戲廣告頁（仙界飛升錄），比正常 account1 區域大且偏移；account2 在私人對戰房。
- 12-10 23:48:44–23:50:07 的 BackTitle 探測：`1794220000001/2/3.png`、`1794270000001/2.png`、`1794360000001.png` 全部 Not Found；整輪 `close MuMuStore tab` 只有 1 次（23:44:39，另一個畫面，樣板 `1794220000003.png` 當時命中）、`close GooglePlay` 0 次。
- 12-09 的同一事件**沒有截圖可看**（本機 Detail 只留 12-10，NAS `Record` 沒有 12-09 截圖），所以 12-09 是不是同一個畫面**未驗證**。
### 不能說
- 不能說 12-09 與 12-10 是同一原因：12-09 只有 log 序列相同，沒有畫面。
- 不能說樣板為何沒命中：視窗尺寸／位置不同、分頁寬度不同、`similar` 門檻都只是假設，沒有離線比對（沒對 `234909`／`235144` 跑 Finder）。
- 不能說已修復或壞掉：`1794220000003.png` 的正向路徑在 12-10 23:44:39 命中過一次，但當下沒有點擊前後畫面。
### 代價（只量測）
- 每輪約 3 分鐘卡住＋約 5.5 分重開機＋約 5 分重開兩個 MuMu 加重做 selfPVP 開局，合計約 11～16 分鐘。
### 待裁示（候選，未擇定）
- 先對 `234909_BTbackpre.png`／`235144_BackTitle_timeo.png` 離線跑樣板比對，看哪張樣板為何沒中；之後走 `/game-fix`。依 `/game-fix` 規則 6，另建 `XxxNew`，不改既有函式。

## 2026-12-12 `/game-log-review pokecard`（審 12-11 遊戲日；唯讀）
- 12-11 整輪沒有 `find_games TIMEOUT`、沒有整機重開，關廣告視窗 0 次。只有 1 天，不代表原因已排除。
