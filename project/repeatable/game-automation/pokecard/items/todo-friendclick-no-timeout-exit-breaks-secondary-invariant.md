# TODO — `friend_click` 沒有逾時出口，破壞 `SECONDARY_TIMEOUT < BACKTITLE_TIMEOUT` 不變量（2026-10-06 審計發現，待使用者裁示）

## 現況（純事實，出處：`plans/pokecard-morning-run-completion-regression/evidence/o1-audit.md`）

- 程式碼註解第 123 行的不變量：`SECONDARY_TIMEOUT`（14 分）必須嚴格小於 `BACKTITLE_TIMEOUT`（15 分），使 `BackTitle` 的重開機分支不會在 secondary phase 內觸發。
- HEAD（`cbdda75`）與 `6f132ef` 的 `handle_friend_click` 有 `FRIEND_CLICK_TIMEOUT`（13 分）逾時出口（轉 `STATUS_EXIT`、`secondary_timeout=True`）。**工作區（使用者未 commit 的 WIP）已刪除該常數與出口**，並重寫 `friend_click()`（移除 chunk 設計、新增 `ProcessFriendQueue` 步驟）；該 WIP 版本自 09-30 16:48:59 的 Detail log 起就在跑。
- 16 個 run 的 `friend_click` 階段耗時 24～208 分鐘；`friend_click timeout -> STATUS_EXIT` 全期間 0 次。無出口版本下，`friend_click` 是唯一可超過 15 分鐘的 phase，`BackTitle` 逾時分支（→`RunningCheck`→不通過則 `RebootRemote`→`acc["region"]=None`）在該 phase 可達。
- 10-06 09:32:10 是「視窗被蓋住」「friend_click 超過 15 分鐘」「`BackTitle` 逾時時 `RunningCheck` 失敗」第一次同時發生，緊接 09:38:48 `region=None` 例外（已由 [done-region-none-guard-in-game-run.md](done-region-none-guard-in-game-run.md) 的守衛處理）。
- 本項與 MuMu 商店視窗蓋住（環境，另見 [todo-mumu-store-window-covers-account2-startup-reboot.md](todo-mumu-store-window-covers-account2-startup-reboot.md)）依方法論 5 分開記錄，不合併。

## 待裁示

是否恢復／改值／接受無出口；是否 commit 使用者 WIP 的 `friend_click` 重寫（41 個 WIP hunk 之一）。純記錄，O2 沒有處理。若要處理，須使用者明確裁示並走 `/project-run`，並注意方法論 3（不用延長 timeout 取代精準度修正）。

## 追加（2026-10-23 B 輪，20:37–22:53）：無出口循環約 74 分鐘後被 Stop
**事實**：account2 自約 21:39 起停在 riend_click／ProcessFriendQueue，到 22:53:49 排程器 Stop-GameScripts 為止約 74 分鐘，沒有 riend_click timeout（程式碼無此出口）。排程器 22:41–22:51 多筆 screen unchanged 警告；22:04:53、22:07:13、22:31:43 三張截圖右窗皆為「他人的收藏」畫面。本項「riend_click 超過 15 分鐘」這次到了 74 分鐘；BackTitle 逾時分支在該 phase 的行為此輪沒有記錄（Stop 先發生）。10-23 A 輪、10-24 的 riend_click 階段則有往下走。完整整理見 [todo-run-20261023-24-selfpvp-runpool-stop-friendclick-crd-disconnect.md](todo-run-20261023-24-selfpvp-runpool-stop-friendclick-crd-disconnect.md)。
**不能說**：誰按 Stop；account2 為何不動（樣板、遊戲側畫面、ProcessFriendQueue 邏輯皆無證據）；不能說這是本項原有成因的重現，也不能說 Stop 前就已卡死以外的時間點。
**待裁示**：沿用本檔「是否恢復／改值／接受無出口」；新增證據是第一次記錄到人工 Stop 才結束的無出口循環。依方法論 3，不預設用 timeout 當修法；是否先加診斷（程式碼修改，規則 12 須先允許）等使用者裁示。


### 裁示結果(2026-11-10)
- 使用者在第 2 輪回答「以積極處理方向來說該怎麼規劃」→ 沒有選不處理。做法見 todo-phase-b-round2-active-plan-20261110.md 對應家族段：先唯讀查事實（原始碼逾時出口＋10-30 以後 log），有近期證據才排進階段 C，沒有證據只記最後發生日，不新增機制。此項 待裁示 視為已裁示。

## 2026-12-15 /game-fix --all pokecard（依 11-10 裁示：查原始碼與 10-30 以後 log）
- 10-30～12-14 `friend_click` 逾時相關異常 0 筆。最後發生日 10-06。
- 沒有近期發生證據 → 本輪只記最後發生日，不新增機制。
