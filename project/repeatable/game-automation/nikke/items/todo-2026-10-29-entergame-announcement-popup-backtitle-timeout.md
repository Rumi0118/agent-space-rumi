# 2026-10-29 EnterGame 進遊戲後停在公告視窗，BackTitle 15 分鐘逾時

專案目標：維護 Nikke 24h 點擊腳本，記錄異常、查原因，再決定修／接受／延後。

## 事實
- 10-29 run（`Nikke_Start` 10:40:25；09:31:52 scheduler 觸發，10:38～10:40 仍在等 `RemoteRun_lock.txt`）。
- 第一個停止前進的點：`10:53:42 EnterGame_StartGame` 之後主 log 再無進度，直到 `11:14:03 ExitAPP_Start` → `11:14:11 BackTitle_WhileForceBreak`（約 20 分鐘）；之後 11:14:34 重新開 launcher、11:15:38 StartGame、11:21:20 `detect Enter`，往下正常跑到 13:50:32 `Nikke_End`。
- 截圖 `111401_BackTitleBreak.png`（11:14:02，NAS `Record\Detail`）：遊戲已在大廳，**「公告」視窗（活動公告／系統公告）蓋在畫面上**，未被關閉。（同資料夾的 `110012_BackTitleBreak.png` 是 10-22 的舊檔，與本次無關。）
- 之前 10:43:08 `EnterGame Launcher Upgrade`、10:43:22 `Upgrade Finish`，10:51:40 才再次 `StartNikkeLauncher`（兩次 `RunCMD` nikke_launcher_hmt.exe：10:51:43、10:52:45）。
- 原始碼：`BackTitle()` 的 in-loop 點擊清單沒有針對公告視窗的項目（以 10-28 讀碼為準，本次未重讀）。

## 不能說
- 不能說公告視窗是 BackTitle 唯一的阻擋原因：截圖只有 11:14:02 一張，11:00 前後沒有畫面證據。
- 不能說公告視窗每天都會出現（只此一例）；是否與當日有新公告／launcher 升級有關未驗證。
- 不能說 launcher 升級造成它。

## 待裁示
- 查 `EnterGame` 結尾流程／`BackTitle` 是否有關閉公告視窗的樣板（公告右上 X），沒有就考慮新增處理（需使用者同意改 Nikke.py）。
- 與既有 EnterGame 問題分開記錄，見 [[todo-2026-10-27-entergame-launcher-not-appearing]]、[[todo-launcher-login-expired-reboot-loop-1027]]。

## 裁示結果（2026-11-09，重新載入新版 /game-fix 後統一詢問）
使用者回答：「只加截圖，先不改行為（Recommended）」（問題：BackTitle 卡在不認得的畫面〔廢鐵商店／競技場失敗結算頁／啟動後公告視窗／活動頁〕15 分鐘才放棄）。做法：不改行為；/game-fix 時先核對 BackTitle 逾時當下已有的 BackTitleBreak 截圖是否已足夠，不足才只加截圖。待裁示已裁示。

## 2026-12-04 /game-fix --all nikke 現況
12-02～12-04 沒有復發。依 11-09 裁示只在復發時取證。

## 2026-12-12 裁示
使用者對「結掉或繼續掛著」答：「繼續掛著」（等復發取證；本輪不改）。
