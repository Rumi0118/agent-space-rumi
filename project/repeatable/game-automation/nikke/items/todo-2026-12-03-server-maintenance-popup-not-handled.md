# todo — 伺服器維護中時腳本不認得維護通知

專案目標：維護 Nikke 24h 點擊腳本，記錄異常、查原因，再決定修／接受／延後。

## 2026-12-03 觀察
- 10:06 手動單跑（測 PVPchampionCheckNew／InterceptionBOSSNew）進不去遊戲，使用者：「遊戲在維修進不去」。
- 畫面（`0AutoLog\Detail\Nikke_Maintenance_20261203_101000.png`）：遊戲視窗跳「通知／正在維護中，請稍後再試。2026-12-03 10:00:00 ~ 17:00:00 (UTC+8)」＋「確認」鈕。
- log：10:08:00 `EnterGame_StartGame` 之後沒有任何新行，到 10:10 手動停掉為止。
- 程式位置：`Nikke.py` `EnterGame()` 的 `StartGame` 迴圈與 `BackTitle()` 沒有辨識維護通知；`BackTitle` 15 分鐘逾時會走 `ExitAPP()` 再重進，維護期間會一直重複（推論，未實跑到逾時）。
- 收尾：停掉自己的 java 後，用暫時行跑 `ExitAPP()`（10:12:02 `ExitAPP_Start`、10:12:11 鎖刪除），暫時行已移除。

## 待處理
- 排程若落在維護時段要怎麼做（辨識通知後關遊戲、放鎖、不建完成檔，讓下一輪排程重試），需使用者裁示後再實作（規則 10：不得逾時跳過）。
- 今天晚班在 17:00 之後，不受影響。

## 裁示 2026-12-04（/game-fix --all 階段 B）
使用者選「關遊戲放鎖，下一輪再試（建議）」：認到「正在維護中」通知 → `ExitAPP()` → 放鎖、不建當天完成檔，排程下一輪重跑。


## 2026-12-04 實作（未接線）
- 新增 `Nikke.py` `MaintenanceCheckNew()`（`MaintenanceNotice.png`；命中→截圖 `*_Maintenance`→`ExitAPP()`→`exit(0)`，鎖由主流程 `finally` 釋放、不建完成檔）。只做過編譯檢查。
- 尚未接進 `EnterGame()` 的 `StartGame` 迴圈：live 要等下次維修才看得到，本輪收尾時問是否先接。

## 2026-12-05 /game-fix --all：對照 Nikke.py 現行程式
- 上面「未接線」已過時：`MaintenanceCheckNew` 已接在 StartGame 迴圈開頭（Nikke.py:186，另有 :960）。維修畫面的 live 觸發尚未看到。

## 2026-12-12 /game-fix --all 查證
12-05～12-12 無維修畫面觸發。
