# todo — BackTitleNew 的 15 分鐘計時含啟動器卡住時間，剛開起來的遊戲又被關掉（2026-12-09）

## 事實
- 12-09 早上啟動器卡住，`LauncherCloseNew` 復原成功（09:40:43 → StartGame 09:42:36，見 `todo-2026-12-06-launcher-logging-in-state-falls-into-reboot-branch.md`）。
- `BackTitleNew()`（`Nikke.py:310`）的 `start_time` 從進函式起算，卡在啟動器的時間也算在內。
- 09:44:56 逾時：截圖 `094456_BackTitleBreak.png` 顯示遊戲已開起來、停在限時招募公告彈窗；09:44:58 `ExitAPP()` 把它關掉，多花一次重啟。

## 方向
- 遊戲重新啟動（StartGame）後重新起算，讓新開的遊戲有完整時間走到大廳（規則 6：另建 `XxxNew`）。

## 2026-12-09 修改
- `EnterGame()` 按下 StartGame 走完啟動流程時回傳 True；`BackTitleNew` 收到後重新起算 15 分鐘。編譯 OK，尚未 live（下次排程冷啟動即會走到）。
