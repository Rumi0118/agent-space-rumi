# EnterGame `StartGame` 開始鈕連點 101 次、16 分鐘進不了遊戲（使用者手動重開啟動器才動）

建立：2026-11-22（`/game-log-review gf2`，使用者回報「怎麼好像連遊戲都進不去」）。狀態：未結案，只有事實記錄。

## 事實（2026-11-22）

- 本輪 `08:15:10 GF2_TestMarketAllNew_Start`（排程器 08:13:49 `Triggered GF2` PID=7176；GF2.py 檔尾目前切到 `TestMarketAllNew`），`08:15:33 StartGF2Launcher`、`08:15:59` 第一次 `EnterGame_StartGame`。
- 之後 `EnterGame_StartGame` 每約 8～10 秒一行，共 101 行，直到 `08:31:07`；`08:32:19 GF2_TestMarketAllNew_InGame`。總計約 16 分鐘。
- 對照同日前 10 輪（06:35～08:05，皆 `TestMarketAllNew`）：每輪 `StartGame` 只有 1 行，`Start`→`StartGame` 約 50～90 秒，`StartGame`→`InGame` 約 1～2 分鐘。
- 使用者（2026-11-22 對話）：InGame 是他手動把啟動器重開後才開始動。
- 原始碼 `GF2.py:91-105`：`StartGame` 行＝找到開始鈕 `1753836463116.png` 並點擊；`tmp` 每次點擊歸零，迴圈只在 `LoginCheck()`（3 張圖）比到才跳出；`tmp>360` 的 ALT+F4 保險在開始鈕持續被找到時不會觸發。此迴圈沒有任何存圖。
- 這 16 分鐘沒有 GF2 畫面截圖（Detail 同時段只有少前1 `GirlsFrontline*.png`），沒有畫面證據。
- 11-21 的 `StartGame` 次數：早輪 2 次（跨 06:49～07:54，該輪是 Guild 卡住那件，見 guild-noenter item）、晚輪 1 次；只有本輪 101 次。

## 不能說

- 不能說成因：啟動器卡死、更新／維護、登入過期、網路，都沒有畫面證據。
- 不能說與 Nikke 啟動器登入過期（`nikke/items/todo-launcher-login-expired-reboot-loop-1027.md`）同因。
- 不能說它在不手動介入下永遠不會結束（保險只是不會在開始鈕被找到時觸發，沒實測）。

## 待裁示

1. 要不要在 `StartGame` 迴圈連點到一定次數時先拍一張存證（只拍照、不改流程），以便下次區分成因。
2. 連點次數過多時，是否要走 `RebootRemoteByChrome`／重開啟動器的復原重試（逾時只能復原重試、不得跳過）。

### 裁示結果（2026-11-22）
- 使用者選「拍照＋自動重開啟動器」：`StartGame` 連點到一定次數時拍存證，並自動重開遠端／啟動器再試。`待裁示` 第 1、2 點皆已裁示。
- 下一步：走 `/game-fix gf2`（次數門檻、重開方式、嚴守規則 6／9：先備份、不直接改原函式、另建 `EnterGameNew` 類測試）。本節只記錄，未改任何程式。

## 處理結果（2026-11-22，`/game-fix --all gf2`）
- 做法：新增 `EnterGameNew()`（`GF2.py` 約 107 行起），`StartGame` 連點滿 30 次 → `CapturePic(*_EnterGameStartLoop)` ＋關啟動器（同 `ExitAPP` 那張圖）＋重新呼叫自己（只重試不跳過）。舊 `EnterGame()` 保留。`BackTitle()` 的呼叫已改接 `EnterGameNew()`。known-good 快照 `D:\GameKnownGood\GF2\2026-11-22_1411`。
- 門檻 30 是我估的，無來源；正常情況 `StartGame` 只點 1 次（同日前 10 輪）。
- Live 實跑（test runner，最後交付版：`BackTitle()` → `EnterGameNew()`）：22:15:59 起，`22:16:42 StartGF2Launcher`、`22:17:05 StartGame`（1 次）、進標題畫面，`22:19:19 RunTest_Done`→`ExitAPP`，`22:19:59` 鎖釋放。快樂路徑已確認。
- **未驗證**：連點 30 次的卡住分支（自然無法重現）。以排程日觀察，看到 `StartGame stuck, restart launcher` 與 `*_EnterGameStartLoop.png` 才算驗證；依規則 11 晉升（連續 5 個排程日 `StartGame` 路徑正常）後舊 `EnterGame` 移除、`EnterGameNew` 正名。
- 重複片段檢查：`EnterGame`／`EnterGameNew` 開頭 24 行重複（66-90 vs 108-131），因規則 6 不改舊函式，等晉升時舊版移除即消除。
- 狀態：已接入主流程、觀察中（不稱已修復）。

## 2026-11-23 /game-log-review GF2（正式排程輪證據）
- 事實：11-23 正式輪 `06:35:18 StartGF2Launcher` → `06:35:47 EnterGame_StartGame`（只 1 行），之後正常進遊戲。是 `EnterGameNew` 第一個排程日的快樂路徑證據（晉升追蹤第 1 天）。
- 此輪 EnterGameNew 是在 BackTitle 重開救援（見 `todo-crd-gray-blank-screen-after-openremote-backtitle-stall-1123.md`）之後才被呼叫。
- 未驗證：連點 30 次分支（`StartGame stuck, restart launcher`、`*_EnterGameStartLoop.png`）本日未出現。

## 2026-11-27 第二次（`/game-log-review gf2`）
- 02:39:35 起 `EnterGame_StartGame` 之後再沒進遊戲；Detail 循環 `Found 1753836816430.png` 累計 1856 次、至 09:56 仍未停。畫面（02:52）遠端前景為 Chrome 的 pixiv 2 周年插畫比賽頁，蓋住啟動器。
- 影響與持鎖問題另記：`../../game-scheduler/items/todo-gamefix-test-run-stuck-launcher-holds-lock-blocks-daily-1127.md`。
- 兩次（11-22、11-27）都是啟動器階段；11-22 本輪是測試單跑，11-27 也是單跑（正式輪 11-23～11-26 皆正常進遊戲）。

## 2026-11-27 下午 /game-fix --all GF2 階段 A 查證：現有保險的缺口
- 正式流程用的是 `EnterGameNew`（`BackTitle()` 呼叫，GF2.py:262）；舊 `EnterGame` 已無呼叫點。
- 02:39 的 1856 次迴圈，Detail 重複的是 `Found 1753836816430.png`（圖是「確認」鈕，GF2.py:146 `pic_click(...,sec=0,method="exist")`），不是開始鈕 `1753836463116.png`。
- `EnterGameNew` 的 `clicks>=30` 只在「開始鈕被找到」時計數；開始鈕被 pixiv 頁蓋住、只剩「確認」鈕一直命中時，`clicks` 不增加，30 次保險不會觸發。這是現有保險沒涵蓋的卡法（事實；為何 `tmp>360` 的 ALT+F4 也沒解掉，未知）。
- **證據限制（initiative 自檢）**：「重複的是確認鈕」這點來自第二次 review 當時的摘錄；Detail 的 `GF2_2026-11-27_Log.txt` 現已換成新遊戲日內容，02:39 那段原始 log 目前讀不到，我無法在此重新核對。`tmp>360` 的 ALT+F4 為何沒解掉也未知（每圈 tmp 加 1，超過 360 後每圈都會送 ALT+F4）。以上推論力道只到「保險沒涵蓋」，不到「已確認成因」。
- 次數門檻 30 是我 11-22 估的，無來源；使用者裁示（11-22）只說「連點到一定次數」。
- 因此 11-27 的卡死不能算「EnterGameNew 的 30 次分支驗證失敗」，而是該分支根本沒涵蓋到。

## 2026-11-27 12:4x 追加（第三次觀察，`/game-log-review gf2` #6，Detail log 實測）
- 使用者 10:04 Stop 清鎖後，GF2 正式輪 10:38:08 `EnterGame_StartGame`（只點 1 次），但到 10:47:10 才進 LivingRoom，約 9 分。期間 Detail log 約每 1.5 分一圈：`OpenRemote already open` → 畫面偵測（多張圖 Not Found）→ 再 OpenRemote，共約 6 圈（10:40:08、10:41:29、10:42:51…）。最後自己過了，沒有人手介入。
- 與 11-22（連點 101 次）、11-27 02:37（單跑連點 1856 次）同一段落（啟動器／進遊戲），但型態不同：這次不是連點，而是 OpenRemote 重複。是否同一原因未知，不編因果。
- 沒有該段的截圖存證，與本 item 第 23 行的問題一致（仍待使用者裁示是否在此段拍照存證）。

## 2026-11-27～28 處理結果（`/game-fix --all GF2`，使用者裁示「可以，開始做」）
- 做法：新增 `EnterGameNew2()`（GF2.py:107 起）——啟動器等待迴圈**每一圈**都計數（不限命中哪張圖），滿 30 圈→`CapturePic(*_EnterGameStartLoop)`＋關啟動器＋重新呼叫自己（只重試不跳過）。舊 `EnterGameNew()` 已移除，`BackTitle()`（GF2.py:263）改接 New2。known-good 快照 `D:\GameKnownGood\GF2\2026-11-27_0234`。
- 門檻 30 無來源（沿用 11-22 估值；使用者只說「一定次數」）；正常登入約 2 圈，待從實際擷取的證據調整。不宣稱找到成因。
- Live 單跑：EnterGameNew2 23:55:45 `StartGF2Launcher`→23:56:11 `StartGame`×1→23:56:47 `LoginOk laps=2`；最後交付版 `BackTitle()` 00:02:07→00:03:04 `LoginOk laps=2`，`ExitAPP_Start` 00:04:40，鎖 00:05:16 刪除。
- **未驗證**：滿 30 圈分支（須排程日自然出現 `StartGame stuck, restart launcher`＋`*_EnterGameStartLoop.png`）。狀態：已接入主流程、觀察中，不稱已修復。晉升追蹤見 `../STATE.md`。
- 單跑過程發現（已寫入 `runtime/OPERATION-DETAILS.md`）：入口放大鏡圖剛 OpenRemote 後可能未命中、殘留測試資料夾被 `pull-scripts.ps1` 從 R: 還原。
## 2026-12-09 晚輪（19:20 排程輪，/game-fix --all gf2 期間；畫面＋log 實測）
- 事實：20:49:20 持鎖開跑 → 20:51:19 `StartGame` → 20:56:58 `StartGame stuck, restart launcher`（**滿 30 圈分支第一次 live 觸發**）。之後 log 靜默到 21:05:14（約 8 分鐘），`BackTitleBefore`→`RebootRemoteByChrome`；Ankulua 全程在等鎖、GF2 排程器顯示 already running。
- 畫面（`Detail\210514_BackTitleBefore.png`，亦即 20:57～21:05 的畫面）：遊戲停在「提示：資源更新完畢，需要重新啟動遊戲」＋深色「確認」鈕。`1753836816430.png`（舊確認鈕）比不到這顆鈕，所以 30 圈全是空轉。
- 使用者提醒「你沒有看畫面」：我先前看 log/進程就回報「沒有卡住」，是沒看畫面的錯。
- 這輪我 21:05 在彈窗上點過一次確認（座標 979,738），同時腳本自己 21:05:14 進 BackTitle 救援，兩者先後不明，不歸功任何一方。
- 修法（使用者 `/game-fix` 授權；快照 `D:\GameKnownGood\GF2\2026-12-09_2107`）：新樣板 `gf2-update-restart-confirm.png`（取自該彈窗按鈕 320×52，離線對兩張不同背景的彈窗截圖皆 1.0），`EnterGameNew2` 迴圈內加一行 `pic_click(...,sec=0,method="exist")`；Jython compile 通過。點下後遊戲關閉，回到啟動器開始鈕，由原迴圈接手。
- 未驗證：下次出現該彈窗時 log 應不再出現 `StartGame stuck`，且 `LoginOk`。滿 30 圈分支的「關啟動器後遞迴」之後 8 分鐘靜默的原因未查（無截圖），仍待觀察；不稱已修復。

晉升完成，原觀察檢查（起算／天數／事件）：起算=2026-12-07 天數=5 事件=EnterGame_LoginOk

## 2026-12-11 晉升收尾（規則 11）
- 觀察 5/5（`EnterGame_LoginOk`）。舊 `EnterGame` 已移除（無呼叫者），`EnterGameNew2`→`EnterGame`，重複片段隨之消除。舊檔封存 `OldData\gf2-promotion-20261211\`。
- 最後交付版單跑 14:05–14:06：`StartGF2Launcher`→`StartGame`→`LoginOk laps=2`。
- **未驗證仍在**：滿 30 圈卡住分支（`StartGame stuck, restart launcher`＋`*_EnterGameStartLoop.png`）尚未自然出現；出現時回來補驗。
- **更正上一段**：「滿 30 圈卡住分支尚未出現」不對。12-09 20:56:58 log 有 `EnterGame_StartGame stuck, restart launcher`（當時函式名 `EnterGameNew2`，邏輯同現在的 `EnterGame`），分支確實觸發過。但重啟 launcher 之後仍沒進遊戲，21:05 起 `[pic_click][wait] Failed` → `RebootRemote step not confirmed` → 21:10:39 `BackTitle_WhileForceBreak_Reboot`，21:12 才 `LoginOk laps=2`，該輪進遊戲共約 23 分鐘。結論：分支會走到，但「重啟 launcher」本身沒救回那次，最後靠 15 分鐘重開機。該次卡住的畫面沒有截圖，原因未知；待下次再出現，用 `*_EnterGameStartLoop.png` 取證。

## 2026-12-13
- 主流程晉升完成；只剩卡住分支等自然出現。
觀察檢查：起算=2026-12-12 天數=1 事件=EnterGame_StartGame\sstuck

## 2026-12-16 live 事件（/game-log-review gf2）
- 12-16 早輪 `EnterGame_StartGame` 連 25 行（09:45:11～09:49:43，每約 10 秒一行），沒有出現 `StartGame stuck, restart launcher`，約 09:50 自行進入遊戲（`RemoteEdgeMin` 之後）；比平常多約 4.5 分。卡住分支未觸發（未滿其門檻）。
- 觀察事件 `EnterGame_StartGame stuck` 仍未自然出現。
