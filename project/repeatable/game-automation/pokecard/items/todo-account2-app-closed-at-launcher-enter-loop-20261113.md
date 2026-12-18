# account2 遊戲 App 沒在跑（停在 MuMu 桌面）＋ `enter`→`unknown stage` 空轉約 16 分鐘（2026-11-13 手動 run）

目標對應：維護 PokeCard 點擊腳本，追蹤 log 異常並決定 fix／accept／defer。本 item 是 11-13 16:26:58 手動啟動的 run（`RunSelfPVP(5)`，勝場 0）「第一個停止前進的點」。

## 事實
1. run 背景：16:26:58 `PokeCard start.`（使用者手動啟動，15:35 我停掉的是上一輪；見 `todo-runpool-random-wheeltarget-level-loop-borderline-match-20261113.md`）；17:16:30 以例外結束（另見 `todo-friendclick-region-none-exception-after-reboot.md` 11-13 節）。
2. 主 log（`PokeCard_2026-11-13_Log.txt`）：16:54–17:10 每約 2 分鐘一圈固定序列 `account1 battle self ready` → `account2 not ready` → `account2 enter` → `unknown stage`（17:04:28→17:04:31、17:06:27→17:06:30、17:08:26→17:08:29、17:10:26→17:10:29…），約 16 分鐘，account1 一直停在 `battle_self_ready`，account2 沒有走到下一個 status。
3. 截圖（`Detail\`，`HHMMSS_account2EBSP.png`＝`Enter_battle` 失敗時的整個螢幕）：
   - 16:54:50：左視窗（account1）停在遊戲標題畫面「點擊畫面開始遊戲」；右視窗（account2）整片白。
   - 16:59:10：左視窗 account1 在首頁；右視窗標題列是「Android Device-1」，內容是 MuMu 的 Android 桌面（有「Pokémon Card」圖示，**遊戲 App 沒有開著**）。
   - 17:04:56（`170456`）、17:08:54（`170854`）：左視窗 account1 在私人對戰室（密語已填、有「對戰！」鈕）；右視窗仍是 Android 桌面。
4. 結論範圍只到：至少 16:59→17:08 期間，account2 的 MuMu 視窗在 Android 桌面、遊戲 App 沒有開；`Enter_battle` 每圈都失敗（它找的是遊戲內對戰分頁圖示，Android 桌面上不會有）。
5. 17:11:00 `find_games TIMEOUT: expected 2 but got 1` → `BackTitle WhileForceBreak_Reboot #1` → 17:11:02 `Reboot.bat`（見 `todo-find-games-timeout-recurring-20261110.md` 11-13 節）。

## 不能說
- 不能說 account2 的 App 為什麼不在前景：何時被關、是自己崩潰、被 MuMu 商店／其他視窗動作擠掉、或 `ExitAPP`／`BackTitle recover: close window` 類動作造成——主 log 這段沒有關閉動作的紀錄，沒有證據。
- 不能說這跟 16:36–16:42 的 account1 `home` 空轉（見 `todo-mumu-store-window-covers-account2-startup-reboot.md` 11-13 節）有因果；兩段時間不同、受影響的帳號不同，無證據連結。
- 不能說 `unknown stage` 後的 `BackTitle` 為何 16 分鐘都沒讓 account2 重新開 App：`BackTitle` 逾時／`force` 條件的實際走向這段沒有 log（沒有 `BackTitle_timeout` 以外的標籤可對）；未驗證。
- 不能說 `find_games` 只認到 1 個視窗是因為 account2 在 Android 桌面（找的樣板與 anchor 圖的關係未核對）。

## 待裁示
- 是否先加診斷（只加截圖，不新增動作）：在 `unknown stage` 後或 `EnterGame` 沒有重新啟動 account2 時，記錄「account2 視窗當下是什麼畫面」；或先不處理，等下次再發生。需使用者決定；若要動程式碼走 `/game-fix`（含 known-good 快照）。

### 裁示結果（2026-11-13，/game-fix --all pokecard 階段 B）
- 使用者選「先加截圖，等再發生（建議）」→ 決定：defer＋只加診斷截圖。`待裁示` 標為已裁示。
- 約束：只加 `common.CapturePic(...) #DBG`，不新增動作／函式／fallback（使用者 10-15 規定）；位置＝`enter`→`unknown stage` 循環中帳號畫面不在遊戲內時；實作走 /game-fix（快照、單跑確認不影響正常路徑、事後依規則拔除或寫明保留理由）。

## 2026-12-05 `/game-fix --all pokecard`：裁示要的畫面記錄現有程式已涵蓋，本輪不改程式碼
- `enter` 循環：`EnterBattleSelfNew` 呼叫 `Enter_battle(acc, stuck_capture_label="<帳號>EBSP")`，每次失敗都截全螢幕；90 秒放棄時另有 `#DBG` `<帳號>EBGiveUp`（`PokeCard.py:657-673`）。
- `BackTitle` 返回鍵路徑：`#DBG` `BTbackpre`／`BTbackpost`（`PokeCard.py:406`、`413`），可看到按返回前後 account2 視窗的畫面。
- 尚未解的是「`BackTitle` 為何沒重開 App」，要等再發生時用上述截圖對照。主 log 的「`enter`→`unknown stage` 連續圈數」不能拿來判斷是否再發生（11-14～12-04 每天都有 3～11 圈，對戰房正常等待也長這樣），判斷要看 `EBSP` 截圖是不是 Android 桌面。
