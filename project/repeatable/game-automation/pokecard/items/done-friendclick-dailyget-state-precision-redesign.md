# friend_click() 40-loop 分段chunk化（根本解法）+ daily_get() 商店錯誤畫面偵測

**狀態**：O1/O2 GREEN，O3 RED（待下次真實排程驗證）
**記錄日期**：2026-09-19
**Contract**：[plans/pokecard-friendclick-dailyget-state-precision-redesign](../../../../plans/pokecard-friendclick-dailyget-state-precision-redesign/pokecard-friendclick-dailyget-state-precision-redesign.md)

## 背景（一句話）

2026-09-19事故：account1 `friend_click()`被account2的40-loop連續佔用主迴圈598秒飢餓掉，撞780秒`FRIEND_CLICK_TIMEOUT`離場（`sikulix-maintain-method`「觀察：跨帳號長呼叫佔用單執行緒主迴圈」章節記錄的既知模式第4次復發）；account2接續卡在`daily_get()`，商店打開後停在「購買寶可金塊」付費儲值分頁而非免費禮物分頁，撞840秒`SECONDARY_TIMEOUT`離場——先前未記錄過的新卡點型態。使用者裁示「盡可能把timeout拿掉」，要求投入該章節先前deferred的根本解法。

## 修復內容

- **`friend_click()`**：789-802行原本一次跑滿40次的拖曳迴圈改成有界chunk設計（`FRIEND_CLICK_CHUNK_SIZE=8`），單次呼叫只處理8次就交還控制權，讓`Game_run()`round-robin能在佇列處理過程中持續穿插另一帳號。用`acc["fc_dragged_total"]`跨呼叫持久化欄位取代785行區域變數`dragged_count`，明確拆分(a)佇列清空且累計>0完成/(b)達chunk上限交還控制權/(c)累計仍0且找不到佇列真的卡住/(d)導覽本身失敗（僅欄位為0時才清空）四種分支，避免重演Pattern 1「成功被誤判丟棄」同款bug。782-784行捲動邏輯改冪等設計（先捲回頂部再捲固定量），避免多輪chunk疊加捲動把佇列項目捲出可見範圍造成假陽性完成。`FRIEND_CLICK_TIMEOUT`(780秒)數值不變，繼續作為最後一道防線。commit `ba1fbd1`。
- **`daily_get()`**：從`193222_account2DGStuck.png`裁出新樣板圖`1789823221157.png`（「購買寶可金塊」文字本體），`EnterShopRedeemPanel`這個FLOW step新增對這張圖的偵測，偵測到就記錄log+CapturePic存證+主動呼叫`BackTitle(acc)`離開，取代原本被動等`SECONDARY_TIMEOUT`(840秒)才發現離開錯誤畫面的設計。無連線環境可做`find_all`驗證，改用視覺核對裁圖內容替代，明確記錄此限制。commit `b90b893`。

両commit已push origin+nas，三方HEAD核對一致（`b90b893a839ca98379cad683dc52e6c36b234c97`）。git-isolation手法比照`pokecard-timeout-inflation-revert`/`pokecard-capturepic-battle-not-found-overwrite`先例，未夾帶工作區既有WIP（含`todo-runselfpvp-unconditional-reboot-workaround.md`記錄的`utility.RebootRemote()`那行）。

## O3（尚未驗證，RED）

依賴下次真實排程：(a) 若某帳號friend_click遇到佇列有多筆待處理項目，核對chunk化是否真的生效（單次呼叫不再佔用主迴圈近600秒，另一帳號有拿到自己的呼叫）；(b) 若daily_get遇到O2新增的商店錯誤畫面情境，核對是否比等SECONDARY_TIMEOUT更快離開重試；(c) 兩帳號是否有任一輪成功走完全鏈路。詳見Contract O3與`items/todo-daily-collection-verified-overall-goal.md`。

## 已搬至（2026-12-05 領域規則掃描）

- agent/PROJECT.md §11
