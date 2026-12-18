# TODO — 「配對錯誤」／「即將結束先前未正常結束的對戰」彈窗，BackTitle 20 分鐘沒點掉（2026-10-05 19:43–20:03，單次樣本）

## 現況（純事實）

接 [todo-selfpvp-matchmaking-searching-opponent-30min.md](todo-selfpvp-matchmaking-searching-opponent-30min.md)：19:43:07 兩帳號轉 `STATUS_HOME` 後：
- 19:43:09 起兩帳號交替 `home`（約每 45 秒各一次），每次 log 都是 `[pic_click][exist] Not Found: P(1790755161824.png)…`、`Not Found: 1778643843124.png`、`Found: 1780456418811.png`（模板內容是「謝謝！」鈕）→ `BattleReturn PassClick thanks` → `Not Found: 1778061107345.png`；無 `home timeout`、無 `BackTitle recover`。
- 截圖 `195825_BackTitle_timeo.png`（19:58，距轉 HOME 15 分鐘，`BackTitle` 的 15 分鐘 `BACKTITLE_TIMEOUT` 升級截圖）：**兩個視窗仍是同兩個彈窗**（account1「即將結束先前未正常結束的對戰」＋OK；account2「配對錯誤…沒有找到對戰對手」＋OK），OK 鈕都沒被點。
- 20:03:24 account2 `home timeout -> recover`（`HOME_TIMEOUT` 20 分鐘，`plans/pokecard-backtitle-home-recover-unify`）→ `ExitAPP closeMUMU` → `BackTitle recover: close window`；20:06:51 account1 同樣；20:04:20／20:07:41 `EnterGame launching`、20:10:20 `EnterGame OPEN 160s`。之後正常（20:45 起打完 3/5→5/5，20:56 達標）。

## 程式碼對照（`BackTitle()`，已讀）

清單中有 `1782186046130.png`→點 `1782186057673.png`（「取消」鈕，對應「尋找對手」畫面）、`1779956027163.png` 系列（多個彈窗的關閉鈕）等；這兩個彈窗（「配對錯誤」、「先前未正常結束的對戰」）的 OK 沒有對應的偵測／點擊分支。`PassClick` 偵測到的 `1780456418811.png`（「謝謝！」）在這兩個彈窗畫面中的匹配結果與畫面不符（畫面上沒有「謝謝」），原因未查（相似度門檻或誤匹配，未驗證）。

## 未確認（不是結論）

- 兩個彈窗的 OK 是否會被 `1779956027163.png`（現有關閉鈕模板）點到——log 顯示沒有被點，未驗證模板為何不匹配。
- `1780456418811.png` 在彈窗畫面「Found」的實際匹配位置。

## 待裁示

純記錄。方法論 3：這屬「畫面判斷精準度」類，若要處理走 template-recapture 補彈窗 OK 的偵測，不是加長 timeout。與使用者先前「最小幅度」裁示相容的做法需另議。

## 裁示結果(2026-11-10,/game-fix --all pokecard)
- 盤點事實:09-30～11-09 全部 PokeCard log 無「配對錯誤」。
- 使用者選「只封存純證據檔 (Recommended)」→ 症狀型舊項目標為「觀察中、本輪不處理」,檔案留原地;待裁示標為已裁示。若症狀再出現,從本項續記。


## 2026-12-08 `/game-fix --all pokecard`：接上處理（保留到 live 確認）

- 兩個框的 OK 鈕現有樣板就認得（10-05 `195825_BackTitle_timeo.png`：0.93），缺的是認框的條件。
- 框清單抽成 `ERROR_DIALOG_PAIRS`，`BackTitle` 與 `handle_battle_new2` 共用：配對錯誤、連線異常、重複登入、未正常結束的對戰（新樣板 `pvp_unfinished_battle_text.png`，來源圖 1.000、12-08 抽 15 張其他畫面 0 誤中）。
- live 尚未遇到，不能說已修復。

## 2026-12-15 /game-fix --all pokecard

- 共用清單 `ERROR_DIALOG_PAIRS` 的配對錯誤框在對戰狀態路徑 live 確認（12-15 00:10，見 selfpvp-error-dialogs item）；`BackTitle` 路徑還沒遇到。
