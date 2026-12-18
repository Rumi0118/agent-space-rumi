# TODO — RunPool(limit) 體力用完後停在 `battle_end` 不前進（2026-11-06 08:30 那輪，log 在 09:41:53 結束）

> 專案目標對應：追蹤每日收取鏈跑完（兩帳號確認領到）。這項是「selfPVP＋每日任務之後的 RunPool(limit,50) 階段」第一個停止前進的點，與收取鏈本身無已證關係。

## 2026-11-06 /game-log-review pokecard

### 事實（log 證據）
- 這輪 08:30 起跑；09:17 selfPVP＋每日任務階段結束，`Reboot.bat` 後 RunPool(limit,50) 開跑。
- account1 最後一次正常推進：`09:39:18 PersonalEnterLimit: GREEN LIGHT - FLOW complete` → `09:39:19 account1 battle` → `09:39:20 BattleResult energy use out` → `09:39:25 Battle close` → `09:39:25 BattleResult: lose`。
- 之後 account1 一直是 `battle_end` 狀態：`account1 battle end` 每約 11 秒一次（09:39:27、09:39:38 … 09:40:23 …），Detail log 到 09:41:59 仍是同樣輪詢，主 log 最後一行 `09:41:53 account1 battle end`。
- 這段期間 Detail log 內：`1778061107345.png` 為 Found（09:41:56）；`P(1788410217108.png) S:0.96` 為 Found（09:41:50）；沒有 `Finish -> win count`、沒有 `enter`、沒有 `WIN TARGET REACHED`。
- 對照同類情況的正常處理：11-05 20:27 account2（`energy use out` 後約 4 秒 `Finish -> win count: 99/50`）、11-06 10:06 單跑 account1（約 4 秒 `Finish`，且 `1778061107345.png` 為 Not Found）。
- 這輪 log 沒有 `RemoteRun_lock.txt deleted`、沒有 `complete run`、沒有 Exception；log 為什麼停在 09:41:53 **不知道**（行程被終止、當機、或其他）。
- 畫面證據：**沒有**。`Detail` 在 09:37:05 之後到 log 結束之間沒有任何截圖（`exist` 探測 Not Found 不截圖）。

### 不能說
- 不能說卡住的原因：`1778061107345.png` 在這輪是 Found、在 10:06 正常案例是 Not Found，這個差異只是 log 事實，**沒有畫面佐證它代表什麼**。
- 不能說 log 停止的原因（誰終止、是否當機）。
- 不能說這跟 10:25 接進主流程的 `RunPoolNew` 有關：這輪跑的是接線前的舊 `RunPool` 版本，行為是否會重現未知。
- 不能說這跟 selfPVP 階段耗時、11-05 的三次 `WhileForceBreak_Reboot` 有因果；它們只是同一天的獨立觀察。

### 待裁示
- 是否在 `BattleResult`／`battle_end` 這一段加暫時性截圖（`#DBG`，只加截圖）等下次再發生時留下畫面證據？候選：(a) 加，(b) 先不加、等 `RunPoolNew` 正式跑再看有沒有重現。

### 裁示結果(2026-11-06)
- 使用者選「先加截圖偵測(Recommended)」→ 決定:fix(只加截圖的 `#DBG`,不新增動作／函式／fallback),之後走 `/game-fix` 處理;本 review 未動程式碼。`待裁示` 已裁示。

### 2026-11-08 /game-log-review 追加：11-07 15:06 那輪（RunPoolNew 第一次接進正式排程跑完）
- 事實：11-07 的 `RunPoolNew`（17:43→19:39:23 `COMPLETE target=limit`、`GREEN LIGHT complete run`、鎖已刪）跑完，**沒有**出現 11-06 08:30 那種「`energy use out` 之後一直輪詢 `battle_end`」的停滯。account2 18:28:03 `BattleResult energy use out` → 18:28:15 `Finish -> win count: 99/50`（約 12 秒，與 11-05 20:27、11-06 10:06 的正常案例同型）。account1 18:47:38 `win count: 7/50` 後出現 `BattleReturn timeout BackTitle`（18:47:39）與 `WhileForceBreak_Reboot #1`（18:48:14）；這次沒有逐行查 account1 能量用完的那一行是否也走了 `Finish`。
- 這是 `RunPoolNew`（並行版）的一輪，與 11-06 08:30 那輪的舊 `RunPool` 版本不同；兩者不能直接比較。
- 不能說：「停滯已不會再發生」——只有一輪未重現，`battle_end` 的 `#DBG` 截圖（11-06 裁示）是否已加進 PokeCard.py 本次沒確認；account1 的 `BattleReturn timeout` 與 `WhileForceBreak_Reboot #1` 是否同型也沒查，不能算已證的重現或未重現。
- 待裁示：無新增（延續 11-06 的「加 `#DBG` 截圖」裁示，等下次 `battle_end` 停滯出現）。


### 2026-11-08 /game-log-review 追加：11-08 那輪（RunPoolNew）
- 事實：account1 `21:37:09 BattleResult energy use out` → `21:37:18 Finish -> win count: 99/50`（約 9 秒）；account2 `21:47:58 energy use out` → `21:48:27 Finish -> 99/50`（約 29 秒）。兩個帳號都沒有停滯，與 11-07 那輪同型。
- 不能說：「停滯已不會再發生」（連續兩輪未重現而已）。`battle_end` 的 `#DBG` 截圖是否已加進 PokeCard.py：本次用 grep 找 `BEdbg|battle_end…CapturePic` 得 0 筆，只能說「沒找到」，不能據此說沒加（關鍵字不一定對）。
- 待裁示：無新增。

## 裁示結果(2026-11-09,item 狀態盤點)
- 事實:11-09 grep PokeCard.py 的 CapturePic,未見 battle_end／BattleResult 相關的 #DBG 截圖(只有 BackTitle OK 對話框的 392/394 兩行 #DBG);11-07、11-08 連兩輪未重現停滯。
- 使用者選「戰鬥結束停滯:加截圖」→ 決定:沿用 11-06 裁示(只加 #DBG 截圖),本輪走 /game-fix。這是加偵測,不是修復,不能說停滯已解決。本次只記錄,尚未動程式碼;依序走 /game-fix,每個 item 各自一輪,不合併。

## 2026-11-09 /game-fix（第 3 輪：battle_end 加 `#DBG` 截圖）
- 做法：`handle_battle_end` 加 3 行 `#DBG`：`acc["bedbg"]` 計次，第 1、6、30 次輪詢各拍一張 `_<帳號>BEDbg`；離開 `battle_end` 時計數歸零。只加截圖，沒有新動作／函式／fallback。快照 `D:\GameKnownGood\PokeCard\2026-11-09_1207\`。
- 事實（單跑 account1，`RunPool(target="random", win_target=1)`，12:39 起）：12:53:58 `battle` → 12:54:10 `Battle win`／`win count: 1/1` → 12:54:15、12:54:25、12:54:33、12:54:37 四次 `account1 battle end` → 12:54:41 `Finish -> win count: 1/1` → 12:54:43 `WIN TARGET REACHED 1/1`。`battle_end` 約 26 秒走完，沒有 Exception（log 內唯一一筆 12:29:58 TypeError 是上一輪 `MailDbgTest` 驅動漏設 `status_time`，已修）。
- 截圖：只拍到第 1 次（`125415_account1BEDbg.png`），畫面是「VS 隨機對戰(精英) 勝利！ 點擊來繼續」結果頁；第 6、30 次沒觸發，因為只輪詢 4 次就離開。證據：`items/evidence/battle_end_result_screen_dbg_20261109.png`。
- 結論範圍：**偵測程式碼 live 驗證可執行、截圖機制有效**。這輪是「贏了」走 `Finish`，不是 11-06 的「能量用完」情境，也沒有停滯。
- 不能說：停滯已修復或不會再發生（本輪根本沒進停滯）；不能說第 6、30 次的截圖點有效（沒觸發）；不能說「勝利結果頁」與 11-06 停滯時的畫面相同。
- 保留 `#DBG`（3 行）的理由：等下次 `battle_end` 停滯（>6 次輪詢）時留下畫面；出現並看過畫面後再拿掉。
- 殘留：無（ExitAPP 13:15:14、鎖 13:15:16 已刪、測試驅動 `#TMP` 已拔、測試截圖已清；PokeCard.py 與快照只差 3 行 `bedbg` ＋ 第 2 輪 3 行 `mrdbg` ＋ 下述 OK 對話框 2 行被拿掉）。
- 待裁示：無新增。

## 2026-11-12 追加：能量用完後 account1 `battle_end` 停滯 15 分鐘（第一次拍到畫面）
### 事實（主 log `PokeCard_2026-11-11_Log.txt`，10:44 起那輪；Detail 截圖）
- account1：12:19:44 `battle` → 12:19:45 `BattleResult energy use out` → 12:19:48 `Battle close`／`BattleResult: lose` → 12:19:53 起 `battle_end`，之後一直在 `battle_end`，直到 **12:34:43 `BattleReturn timeout BackTitle`**（`Battle_Return_TIMEOUT=15*60`）→ home → 重載（使用者看到的載入畫面）→ 12:36:05 `WIN TARGET REACHED 99/50` → idle。
- 截圖（`#DBG` BEDbg 第 1、6、30 次輪詢，這次全部觸發；證據：`items/evidence/battle_end_stall_121953／122057／122609_20261112.png`）：
  - 12:19:53／12:20:57／12:26:09 三張，account1（左視窗）都是**牌組頁，按鈕是「恢復」而不是「對戰！」**，沒有勝負結果頁；右上計時 07小時04分 → 07小時03分 → 06小時58分（隨時間遞減）。
  - 同三張的右視窗 account2：牌組頁，「對戰！」按鈕在，自動 ON，按鈕旁有 ◆1；12:20:57 那張按鈕顏色偏淡（像按下／載入中）。
- account2：12:19:40 起 `battle`，之後每約 13 秒一次 `BattleResult battle start`，約 17 分鐘沒有任何勝負結果；12:36:59 `BattleResult surrender` → 12:37:11 `Battle defeated` → 12:37:16 `BattleReturn timeout BackTitle`（battle_end 逾時）→ home。
- 對照 11-07／11-08：能量用完後 4～29 秒內就 `Finish -> 99/50`（`BattleReturn` 看到結束畫面圖）。這次 `battle_end` 沒有看到 `1779454087100.png`／`1780300945077.png`，`PassClick` 空轉到逾時。
- 使用者 12:35 回報「畫面卡很久」時看到的是 15 分逾時前後的載入畫面；之後恢復動作是逾時機制，不是人為或我的操作造成（我只做唯讀 log／截圖）。
### 不能說
- 不能說為何能量用完後畫面停在牌組頁「恢復」、沒有進結果頁（`Battle close`／`lose` 是 `BattleResult` 的判斷，截圖顯示其實沒有結果頁）。
- 不能說 account2 的「對戰！」為何 17 分鐘都沒真正開戰（◆1 是什麼、自動 ON 的影響都沒證據）。
- 不能說與 11-06 那次是同一機制（11-06 沒有截圖）；不能說已修復或之後不會再發生。
- 不能說兩個帳號的停滯互相有因果（同時發生，無證據）。
### 待裁示
- 是否追查 account2 為何按「對戰！」開不了戰（需查 `BattleResult` 對該頁的判斷與點擊，另看 ◆1 意義）。
- 能量用完後 `battle_end` 是否要在看到「恢復」按鈕時直接判定結束（縮短 15 分鐘等待）。依「縮短等待須先有證據」的既定原則，需要至少再一次同畫面證據；且不新增函式／fallback 須使用者同意。
- 殘留：BEDbg 三行 `#DBG` 仍留在 PokeCard.py（這次已出現並看過畫面）；使用者裁示前不拿掉，也不動程式碼。

## 2026-11-12 /game-log-review 追加：14:33→17:01 這輪能量用完 → 正常結束（對照）
### 事實（`PokeCard_2026-11-12_Log.txt`）
- 16:54:32 `RunPoolNew START target=limit win_target=50`；17:01:17／17:01:20 兩個帳號各 `BattleResult energy use out`。
- 17:01:27 account2、17:01:30 account1 `Finish -> win count: 99/50`，17:01:31／:32 `WIN TARGET REACHED 99/50`，17:01:36 `RunPoolNew COMPLETE`，17:01:38 鎖釋放。能量用完到 Finish 為 4～10 秒，沒有停滯。
- BEDbg 截圖 `170123_account2BEDbg.png`、`170127_account1BEDbg.png`（本輪沒有 15 分鐘 battle_end 空轉）。
### 不能說
- 不能說 12:19 那次停滯已修：這次與那次是不同輪、不同畫面時序，這次沒有出現「恢復」按鈕卡住，不代表原因消失；也沒有證據說 12:19 的 account2 開戰失敗與這輪有關。
### 待裁示
- 沿用上一節兩項（追 account2 開戰失敗、「恢復」出現時縮短 battle_end 等待），沒有新增；停滯是否頻繁需要更多輪次樣本。

### 裁示結果（2026-11-12，/game-log-review 結束後詢問）
- 使用者選「先不追，等再發生」：account2 12:19–12:37 開戰失敗與「恢復」時縮短 battle_end 等待兩項皆 defer；`待裁示` 已裁示。下次再出現 battle_end 停滯時再補證據。
