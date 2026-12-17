# 11-27 game-fix 單跑卡在啟動器，持鎖超過 7 小時，擋住當天所有排程（GF2 正式輪、Ankulua、Nikke、Bahamut）

建立：2026-11-27 09:5x（`/game-log-review gf2`）。狀態：未結案；review 不改程式、不清行程。

## 事實（來源：`GF2_2026-11-26_Log.txt`、`Detail\GF2_2026-11-26_Log.txt`、`game-scheduler_2026-11-27_Log.txt`、Get-CimInstance java 清單）
- 02:37:14 `/game-fix --all` 對話啟動 `LivingRoomWaterNew5` 單跑（java PID 29756，`-r ..\GF2.sikuli`），02:37:54 `GF2_TestWaterNew5_Start` 取得 `RemoteRun_lock.txt`。
- 02:39:35 `EnterGame_StartGame` 之後主 log 沒有再前進；Detail log 只重複「點 `1753836816430.png` → 其他圖 Not Found」循環（09:56 仍在寫，`Found: 1753836816430.png` 累計 1856 次）。
- 02:52 螢幕截圖：遠端桌面前景是 Chrome 開著 pixiv「少女前線2 2 周年插畫比賽」頁，蓋住啟動器。「橫幅被連點開成瀏覽器分頁」只是從畫面推斷，沒有點擊座標證據。
- 持鎖期間：Ankulua（java 04:02:47）、Nikke（05:17:47）、Bahamut（07:47:46）相繼啟動，log 每分鐘 `Semaphore detected, waiting`；排程器每 5 分鐘 `GF2 skip: already running`（GF2 就是這個測試行程）。09:55 時四個 java 仍都在，鎖仍在。
- 結果：11-27 的早輪（GF2、Nikke、Ankulua、Bahamut）截至 09:55 都沒有正式執行。
- 02:4x 我（game-fix 對話）想結束該 java 並清鎖，被權限分類器拒絕，已請使用者用托盤 Stop；使用者回覆前此狀態一直持續。

## 不能說
- 不能說啟動器卡住的根因是 pixiv 橫幅（只有 1 張畫面）；與 `todo-entergame-startgame-click-loop-launcher-stuck-1122.md` 是否同因也未證實。
- 不能說 Nikke／Ankulua／Bahamut 等待完全由這個行程造成：它們各自開始等待的時間點只看到 04:03 起的 log，04:02 前的狀態沒查。

## 觀察
- 同型連點迴圈 11-22 是 101 次後遊戲才進去（使用者手動重開啟動器才動）；這次 1856 次仍未進，沒有任何自動復原出口。
- 單跑測試行程取得鎖後無人看管就卡住，影響整個排程（基礎想法「正式流程不能受影響」）。處理方式（單跑加看管、或單跑前確認啟動器狀態）屬 game-fix 流程議題，待裁示，這裡只記錄。

## 2026-11-28 裁示（`/game-fix --all GF2` 階段 B）
- 使用者原話：「我覺得在 game-scheduler 加一項，在凌晨四點把所有JAVA 停掉把鎖放掉，甚至把遠端筆電重開機，最簡單可以解決問題」。
- 處理歸屬：`game-scheduler.ps1`（共用、屬 game-scheduler 專案），不在本輪 GF2 範圍；GF2 這邊不改。後續走 `/game-fix --all game-scheduler`（規則 12 前置：動共用腳本前先讀 game-shared-change-guard）。
- 注意點（事實，供該專案處理時查）：11-27 Ankulua java 04:02:47 啟動；凌晨四點動作與其起跑時間相鄰，需對齊（未驗證，不編因果）。
- 本項對 GF2 的結果：不再在 run-test.ps1 或 GF2 加單跑逾時／看管機制；等 game-scheduler 的 04:00 清理上線。
- 11-28：game-scheduler 側的處理 item 已建：`../../game-scheduler/items/todo-daily-0400-kill-java-release-lock-reboot-remote-1128.md`。

## 2026-12-01 歸屬搬移
- 由 gf2 items/ 搬來（/game-log-review gf2 規則 8：歸屬其他專案的 item 搬到負責專案）；內容未改。

## 2026-12-03 結案（/game-fix --all game-scheduler）
- 依 11-28 裁示由每日 04:00 清理處理（停 java＋放鎖），該功能已上線並連續實跑。啟動器連點本身屬 GF2／Nikke 腳本，不在 game-scheduler。
