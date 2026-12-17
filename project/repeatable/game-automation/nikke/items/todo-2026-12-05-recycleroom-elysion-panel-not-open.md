# 2026-12-05 循環室 Elysion：點了循環室按鈕後面板沒開

專案目標：維護 Nikke 24h 點擊腳本，記錄異常、查原因，再決定修／接受／延後。

## 事實
- 04:37:58 `FrontlineBaseRecycleRoom_Elysion start` → 04:39:38 `Failed: 1753454523555.png` → 04:39:52 `unknown stage` → 04:40:45 轉到 Missilis。
- 失敗截圖 `0AutoLog\Detail\043938_1753454523555.p.png`：畫面是前哨基地（下方有「循環室」按鈕），循環室面板沒開。
- 函式 `FrontlineBaseRecycleRoomUpdateEnter`（FLOW `Enter_upgrade_tab`）。
- Elysion 當天有沒有升級成功：log 看不出。
- 出現次數：12-05 一次（12-04 同圖兩次屬舊的升級同步器函式）。

## 推測（未證實）
- 與 12-04 升級同步器同型：點擊前遊戲視窗失焦，第一下只取回焦點（`click_away=True`）。沒有截圖能證明焦點狀態。

## 構想（要修走 /game-fix）
- 先在各步與結束時記一行結果 log（Elysion 是否完成可判定），累積再次發生的樣本。
- 再發生時，依 12-04 升級同步器的做法：點之前先點標題列取回焦點。
## 2026-12-05 /game-fix --all：查詳細 log（更正上面兩點）
- Elysion 當天有升級：`Detail\Nikke_Nikke_2026-12-05_Log.txt` 04:39:45 `step failed (attempt 1)` → 04:39:55～04:40:04 重走 → 04:40:19 確認鈕 `1773938873653` Found，沒有 `WhileForceBreak`。現有重試自己救回來了。
- 每步 log 本來就有（詳細 log 的 `run <步驟>`／`step failed`／`WhileForceBreak`），不需另加。
- 晚班 19:12 Elysion 一次成功。
- 本輪不改程式；再次出現且重試救不回時，才依「點標題列取回焦點」處理。

## 2026-12-12 /game-fix --all 查證
12-05～12-12 只有 12-10 有 RecycleRoom ForceBreak（屬另一 item），Elysion 面板症狀未再現。
