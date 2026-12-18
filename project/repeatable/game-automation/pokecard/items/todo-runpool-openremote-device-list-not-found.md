# TODO — RunSelfPVP→RunPool 之間 CloseRemote 後 `OpenRemote wait fail` 連2次，RunPool 啟動卡約17分鐘（2026-10-02發現）

## 現況

10-02 這輪（16:28:43 啟動）RunSelfPVP COMPLETE 後走新加的 `CloseRemote()`（commit `6f132ef`），接著 `RunPool(limit,50)` account1 啟動時 `OpenRemote()` 連續失敗：

```
18:41:38 RunPool account=account1 START
18:41:40 OpenRemote ClickRemote
18:43:44 OpenRemote wait fail          ← 10次重試×約12秒，Enter_chrome_BX303-1.png（ASUS-BX303U清單項）始終沒出現
18:44:05 find_games TIMEOUT: expected 1 but got -1
18:45:05 RunCMD Fail: MuMuNxMain.exe -p jp.pokemon.pokemontcgp -v 0
18:45:13 OpenRemote ClickRemote
18:47:12 OpenRemote wait fail          ← 第2次同樣失敗
18:57:16 find_games TIMEOUT: expected 1 but got -1   ← 這段約10分鐘空轉
18:58:31 OpenRemote already open       ← 不明原因這時CRD分頁已開
18:58:52 EnterGame retry OK
```

從 RunPool 開始到 account1 真正進入畫面共約 **17 分鐘**，其中 18:47:12→18:57:16 是約10分鐘的 `find_games` 空等（CRD 根本沒開，不可能找到遊戲視窗）。之後 RunPool 正常跑完，19:01:52 GREEN LIGHT。

## 程式碼對照（`libs/utility.py` `OpenRemote()` 46-86行，已讀）

`OpenRemote()` 點 Chrome 圖示後最多10次等 `Enter_chrome_BX303-1.png`（裝置清單內目標機器項目），每輪未出現就點「重新載入」`1756267837785-1.png`。10次都沒等到 → `return False`。失敗後呼叫端沒有中止流程，往下走 `find_games`（長等待）與 `EnterGame`（`RunCMD` 需要遠端 CMD 視窗，CRD 沒開必然 fail）。

## 待查證（未確認，不是結論）

1. 失敗當下 CRD 裝置清單實際長什麼樣（機器離線？頁面沒載入？清單項目樣式改變？）——**沒有截圖**，這段時間 `Detail\` 沒有任何截圖（最近一張 `184133` 之後直到 `185853`）。
2. 與新加的 `CloseRemote()` 是否有關：`CloseRemote()` 剛關掉分頁後立刻重開，裝置清單可能需要較長時間才會顯示在線——但 10-01 同樣路徑（RunSelfPVP→CloseRemote→RunPool）沒有這個問題，單次樣本不能定因果（方法論5）。
3. 18:47→18:58 之間 CRD 是怎麼變成「already open」的（有人手動開？某次 `find_games` 重試內部又呼叫了 OpenRemote？）log 看不出。
4. 結構性缺口（不需等畫面即可確定）：`OpenRemote()` 回傳 False 後，呼叫端仍進入 `find_games` 10分鐘等待——這是浪費而不是根因，但可以在 OpenRemote 失敗時短路（直接重試 OpenRemote 或快速失敗），是否要做待裁示。

## 下次重演時該做什麼

OpenRemote wait fail 發生當下趁現場截全螢幕，看 CRD 裝置清單狀態；若清單有機器但沒被比對到 → 精準度問題（走 template-recapture）；若清單沒有機器/頁面沒載入 → 屬環境問題，才考慮等待策略。

## 待裁示

未修復、未評估優先順序。與 [todo-home-timeout-entergame-retry.md](todo-home-timeout-entergame-retry.md) 的 `EnterGame retry missing` 是同一鏈條的下游（本次也出現 `retry missing: ['account1']`），上游觸發點在這裡，但不合併處理。

## 補充（同日）

同輪稍早 16:29–16:34 `EnterGame OPEN 317s`（MuMu 啟動 5.3分鐘，`RunCMD`啟動MuMu後到視窗出現），是另一段較慢的啟動，與本項（CRD 裝置清單找不到）不同環節，不合併。

## 2026-10-04（遊戲日10-03）第2次出現（RunSelfPVP 啟動階段）

09:58:44 `OpenRemote ClickRemote` → 10:00:48 `OpenRemote wait fail`（約2分鐘），隨後 10:01:14 `EnterGame launching account1` 仍正常 `RunCMD`、10:06:08 `EnterGame OPEN 297s`——即 `OpenRemote` 失敗後流程沒有中止，但 CRD 看起來其實是可用的（`RunCMD` 成功）。與前次（RunPool 階段、之後 `find_games` 空等10分鐘）不同：這次沒有發生長時間空等。仍無當下截圖。


### 裁示結果(2026-11-10)
- 使用者在第 2 輪回答「以積極處理方向來說該怎麼規劃」→ 沒有選不處理。做法見 todo-phase-b-round2-active-plan-20261110.md 對應家族段：先唯讀查事實（原始碼逾時出口＋10-30 以後 log），有近期證據才排進階段 C，沒有證據只記最後發生日，不新增機制。此項 待裁示 視為已裁示。



### 裁示結果（2026-11-22 `/game-fix --all pokecard` 收尾）：本輪不動
- 使用者在收尾 AskUserQuestion 選「這輪先不動（Recommended）」（題目：CRD 裝置清單頁偵測修法，本輪是否動手）。
- 效力只有一輪。**程式碼沒動**，下次 `--all` 這項仍要重新處理。
- 與 `todo-crd-not-on-screen-local-desktop-reboot.md` 的偵測修法是同一類 CRD 復原問題，兩個 item 各自記錄這條裁示，不合併成因果故事。

### 2026-11-23 `/game-fix --all pokecard` 現況查證（只記錄，未改程式碼）
- 事實：逐日數 `OpenRemote wait fail`（本機 11-21、11-22；NAS 11-12～11-20；11-11 沒有 PokeCard log 檔）——11-12～11-22 全部 **0**。整個 10 月起有出現的日子：10-02（2）、10-03（1）、10-25、10-28、10-31、11-02、11-10 各 1；**最後一次 11-10**，之後連續 11 個有 log 的日子沒再出現。
- 不能說：不能說已修好（沒有改過任何程式碼，不知道為何近期不再發生）；不能說原因是裝置清單樣板圖或 `CloseRemote()`（至今沒有失敗當下的截圖）。
- 處理判斷：沿用 11-10 裁示的做法——症狀近期沒有再現，無法 live 驗證任何修法，也沒有失敗截圖可判斷是樣板圖還是環境，所以這輪不新增機制；保留原有「重演時趁現場截圖」的待辦。11-22 收尾「這輪先不動」的一輪效力已過，這是本輪重新處理後的結論，不是沿用舊裁示。
- 下一步（觸發條件）：log 再出現 `OpenRemote wait fail` 時，立即走 `/game-fix`，趁現場截全螢幕，再決定樣板圖或等待策略。
