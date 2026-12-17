# 正式輪開頭 OpenRemote 後遠端畫面全灰，BackTitle 卡 15 分鐘才走重開救援（11-23 早輪）

建立：2026-11-23（`/game-log-review GF2`）。狀態：未結案，只有事實記錄。與 `todo-entergame-icon-not-found-rebootremote-nikke-window-1026.md`、`todo-guild-noenter-backtitle-stuck-deploy-screen-1121.md` 分開記，不合併成單一因果。

## 事實（2026-11-23）
- 「第一個停住的點」：`06:13:44 OpenRemote Click-ASUS-BX303U` 之後，下一行 log 要到 `06:28:51` 才出現（中間 15 分鐘沒有任何 GF2 動作）。
- 前一個 Nikke 輪 `06:12:12 Nikke_End` 放鎖；GF2 `06:12:18` 偵測鎖、`06:13:19` 取得（等待約 1 分鐘，屬正常輪詢）。
- 截圖（已開圖）：`Detail\061601_BackTitleStuck2.png`（06:16）、`062830_BackTitleBefore.png`（06:28）、`062831_RebootRemoteByC.png`、`062851_1767841373487.p.png`：全是 Chrome 遠端桌面視窗，內容為一片均勻灰色（沒有遊戲／桌面），視窗標題列與下方工作列正常，時鐘分別 06:16、06:28。
- `06:28:51`、`06:28:53` `RebootRemoteByChrome` 的兩張圖 wait Failed（`libs\utility.sikuli\1767841373487.png`、`1767841388816.png`），`06:28:54 EnterGame RebootRemote step not confirmed: step4=None step5=None`。
- `06:33:56 BackTitle_WhileForceBreak_Reboot` → `06:33:58 OpenRemote` → `06:34:27` 連上 → `06:35:18 StartGF2Launcher` → `06:35:47 StartGame`（1 次）→ 之後正常跑完整輪，`07:45:05` 結束（全輪 92 分鐘，約 22 分鐘耗在這段）。
- 對照：11-18、11-19、11-21 的 log 也有 `BackTitleStuck2`／`WhileForceBreak_Reboot`／`step not confirmed` 行（11-18：2／3 行、11-19：2／1 行、11-21：2／1 行；11-21 已知是 Guild 卡住，見 guild item；11-18／11-19 成因這次沒逐日查）。11-20、11-22 正式輪無此行。

## 不能說
- 不能說灰畫面的成因（遠端機睡眠／鎖屏、CRD 連線未建立、遠端機當機、Nikke 輪結束後遠端機狀態……都沒有證據）。
- 不能說與 11-21 Guild 卡住或 10-27 `EnterGame RebootRemote` 同因。
- 不能說 `RebootRemoteByChrome` 在灰畫面下一定救不回來：這次 step 確認失敗後是靠 `WhileForceBreak_Reboot` 第二輪才回來。
- 15 分鐘等待是 `BackTitle()` 既有的逾時（規則 10：只能復原重試、不得跳過）；它是否可以縮短，沒有證據，不能直接改短（規則：縮短等待要先有證據）。

## 待裁示
（無需使用者裁示：缺的是資訊，不是決定。）下一步我自己補資訊——見「處理」。

## 處理（2026-11-23）
- 缺的資訊＝灰畫面期間遠端機實際狀態。補法：下次再出現時（BackTitleStuck2min 截圖已有）對照 `_BackTitleStuck2min` 的畫面是否全灰；若連續出現，再評估在 `OpenRemote` 後加一次「畫面全灰就先 `RebootRemote` 而非等 15 分鐘」的 `XxxNew`（現有證據只有 06:16 與 06:28 兩點皆灰，灰畫面是否會自己恢復尚無證據）。
- 本次未改任何程式。

## 2026-11-24 /game-fix --all GF2（規則 15 自檢）
- 刪除上方「處理」段原有的「120 秒」條件：該數字無使用者原話或 SPEC 出處（我自己加的）。修法方向要等灰畫面再現、取得 `_BackTitleStuck2min` 畫面證據後再提，提案時每個條件都要有出處。

## 2026-12-11 /game-fix --all gf2 查證
- 自 11-24 起查 NAS 歸檔＋本機 log：`WhileForceBreak_Reboot` 只有 11-24 20:02、12-09 21:10、12-11 12:47 三次；11-24 之後的「灰畫面」沒有再出現。12-09 那次前面是 `StartGame stuck, restart launcher`（見 entergame-startgame item），沒有截圖可判斷是不是灰畫面；12-11 12:47 那次是 CRD「重新載入」小視窗（見 crd-spinner-reload-toast item，已加 `CrdReloadToastNew`）。
- 12-11 Detail 的 `_BackTitleStuck2.png`（02:56、03:45 為 12-10 夜間 Scout／Test 單跑）逐張看過：02:56 是裝置清單頁加「工作階段已結束／重新連線」提示（OpenRemote 下一步 Click-ASUS-BX303U 正常接上，53 秒後進 Launcher）；03:45 是遊戲標題畫面「點擊開始」。都不是全灰。
- 處置：18 天沒有第二個全灰樣本；不改程式（現有證據仍只有 11-23 兩個時間點，加「全灰先重開機」會違反規則 15 的出處要求）。`_BackTitleStuck2min`／`_BackTitleBeforeReboot` 截圖維持，下次再灰時比對。

## 2026-12-13 /game-fix --all gf2：灰畫面第二次出現，已加偵測（尚未接進正式流程）
事實：
- 早輪 07:35:35 `OpenRemote Click-ASUS-BX303U` 之後到 07:50 沒有任何 GF2 動作；`Detail\073705_BackTitleStuck2.png`、`074959_BackTitleBefore.png`、`074959_RebootRemoteByC.png` 都是已連上的 CRD 視窗整片灰。`RebootRemoteByChrome` 步驟未確認（step4=None step5=None），之後 `CloseRemote`、重連，07:57:42 LoginOk。
- 11-23 與 12-13 兩次事件的 7 張截圖，取樣 324 點全部是 RGB(128,128,128)；同一偵測跑 987 張現存截圖只命中這 7 張。
- 17:28 實測：正常連線時點 ASUS 後第 8.0～11.5 秒也是全灰，所以單次判斷會誤判。

做法（`utility.py`）：`CrdGrayScreenNew()`（CRD 分頁在＋取樣點全灰）、`CrdGrayReconnectNew()`（進入 OpenRemote 時視窗已是灰的 → `CloseRemote()`，接著原流程重開），由 `OpenRemoteNew()` 開頭呼叫。`BackTitle` 的 15 分鐘重開機出口不動。出處：使用者 2026-10-03「有問題是重開視窗，過久就重開機」。正常連線的短暫全灰發生在 OpenRemote 內部點 ASUS 之後，不在進入時。

simply-check 第一次回 `simply-1 | no`：「連續兩次灰才重開」「10 秒等待」沒有出處 → 兩者都已刪。

重測時另抓到 `_OpenRemoteListNew` 的錯：新開的視窗清單還沒載完，只看到分頁工具列就當成功，沒點到 ASUS。改為只有「點圖示前視窗就存在」才走工具列捷徑。

實跑（17:39～17:43）：視窗未開、已開、最小化、關掉重開、灰畫面（替身函式）重開、第一次點圖示沒生效，6 種都停在已連線桌面（測試腳本與截圖封存 `\\192.168.14.14\OldData\00 Old Game Log\Record\gf2-test-20261213\`）。**真實灰畫面下是否救得回來尚未 live 驗證**；`OpenRemoteNew` 尚未接進正式 `OpenRemote`。
