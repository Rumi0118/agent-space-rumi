# 12-04 `CombatEnterFail`：進不了模擬作戰關卡（2 次，各接一次 `GFMoniQuickError`）

**狀態**：待辦（open）
來源：2026-12-05 補查 12-04 log（只讀 Lua／log／截圖，未改碼、未跑腳本）。只查了本機現存的 12-04、12-05 主 log；12-05 查詢當下 0 次。

## 事實
- 11:17:09 → 11:17:24 `GFMoniQuickError`；16:40:34 → 16:40:51 `GFMoniQuickError`。
- 程式：`GirlsFrontlineMission.lua:164-165` 進關迴圈第 6 次仍看不到目標圖就截圖並 `break`；呼叫端 `Moni.lua:78-79` 接著照樣呼叫 `GFMoniQuick`，找不到 `CombatMoni367StartCombatCheck.png` 就記 `GFMoniQuickError`（`Moni.lua:56,64`）。
- 截圖 `0AutoLog\Detail\GirlsFrontlineCombatEnterFail.png`（最後一次，16:40）：停在「經驗特訓」關卡清單，沒有進到作戰設置頁；上方顯示超導動能 0。

## 不能說
- 為何點不進關卡；11:17 那次的畫面；11:17 的呼叫端是否同一行。

## 2026-12-08
- 本日 CombatEnterFail 4 次，全在 Auto 74 路徑（09:29～09:48），發生在 `GFCombatEnterAutoNew` 接進主流程之前；09:47 快照是任務清單空白。Moni 路徑本日 0 次。
- 仍存在：通用 `GFCombatEnter`（Mission.lua 164-165）第 6 次看不到目標圖仍 `break` 跳過（違反 game-fix 規則 10）。其他呼叫端（Moni／Mission／Spe／Limit／Gray／Backup）要改走 state flow 版需在能重現的畫面上單跑；能量為 0 時無限重試會卡住，出口條件要用畫面證據（例如能量 0）。下次發生時先留該次快照。

## 2026-12-08 裁示（收尾提問）
- 通用 `GFCombatEnter` 的跳過出口：使用者選「下次發生再改 (建議)」，本輪不動（效力只有本輪）。下次發生時留當下畫面，分清「能量 0」與「卡住」：能量 0 才放棄，卡住回主頁重試。
- 裁示效力只有這一輪（2026-12-08 使用者：「任何跳過先不改的裁決／效力都只有一輪喔」）。下一輪 `/game-fix` 不論有沒有再發生，都要處理本項或重新提問。

## 2026-12-08 晚：共用函式盤點與建議（使用者：「進關卡我記得是共通函式／你蒐集完內容再重新給建議」）

事實：
- `GFCombatEnter` 呼叫端：Mission（52／66／81）、Moni（SkillBook／CloudMap／Combine）、Backup、Spe、Limit、Gray。Auto 已另走 `GFCombatEnterAutoNew`。
- 12-07／12-08 log 的失敗次數／呼叫次數：Mission 1/30、Moni 0/16、Backup 0/13、Spe 0/7、Limit 與 Gray 沒被呼叫。
- 22:38 失敗截圖是**主頁**：倉庫滿 → `GunPowerup` → `GFTitle` 回主頁，第 6 次就 `break`；呼叫端照樣在主頁做 `GFMissionPosiRun`／長按（`GFMissionLongClickFail` 22:39、22:41）。
- 「做不到」的畫面依據，現有樣板：Backup＝`BackupMissionRunnung.png`（函式內已用）；Moni＝`CombatMoniEnergyOut.png`（「模擬作戰點數不足」，`Moni.lua` 已用）。
- 12-08 `CombatMoniFail` 截圖：點數 0 時仍進得到作戰設置頁。12-04 那次停在關卡清單、超導動能 0，原因未確認。

建議（未實作）：另建 `GFCombatEnterNew`（state flow，舊函式保留）給 Mission／Moni／Backup／Spe：
1. 沒到目標畫面：`GFMissionGunFull` → `GFTitle` 回主頁 → 重進，不用次數放棄（game-fix 規則 10）。
2. 只在看到上列兩張「做不到」畫面時跳出。
3. Limit／Gray 維持走舊函式：目前沒被呼叫、無法單跑驗證（game-fix 規則 7）。
4. 各類型單跑到目標畫面確認後接上。

代價：若出現上面沒涵蓋的「做不到」情況，會一直重試，排程停在該步驟，要靠截圖查出來補依據。

- 2026-12-08 `simply-1 | yes`。附註：第 3 點出處加上 game-fix 規則 6；Limit／Gray 若維持舊函式，次數放棄出口仍在，本項不算結案。

## 2026-12-09 四路改走 `GFCombatEnterNew`（已接上、已實測）

裁示：AskUserQuestion「改使用中的四路 (建議)」。普通任務／模擬作戰／後勤支援／白色活動改走新版，8 個呼叫點已接；舊 `GFCombatEnter` 保留。
- 行為：沒到目標畫面就 `GFMissionGunFull` → `GFTitle` 回主頁重進，不用次數放棄；只在「後勤支援進行中」「模擬作戰點數不足」畫面跳出。
- 第一次單跑（01:30～01:51，五案例）：最後都到位。融合演習試了 3 次（模擬作戰頁沒載完就找分頁／圖示），已改成等到圖出現才點。白色活動試了 2 次（見下）。
- 最終版單跑（01:54～02:09）：融合演習、白色活動第一次就到位；後勤支援看到「進行中」畫面照出口跳出。普通任務、資料採樣這兩路在第一次單跑第一次就到位，其後只改了融合演習分支與後勤快照檔名。
- 02:09:58 正式排程以接線後版本載入。

**仍開著：**
- `Limit`、`Gray` 仍走舊版（第 6 次放棄），近兩天沒被呼叫、無法單跑。下一輪 `/game-fix` 要處理或重新提問。
- 白色活動第一次單跑 01:44:09 按「確認出擊」後，01:44:30 `GFCancelSet` 點掉一個有「取消」的視窗，停回章節圖；視窗內容沒有留圖。最終版單跑沒再出現。舊版呼叫的是同一段。
- 正式排程的確認事件：`Mission Enter:` 後沒有連續的 `RunFlow fail: entered`。連續 5 個排程日後移除舊版（Limit／Gray 處理完才能移除）。

## 2026-12-09 review
- 02:09:58～09:13 正式排程：融合／技能書模擬、52 關進關都走到 `RunFlow run entered`，沒有 `RunFlow fail: entered`；74 自律有到確認任務。特種、後勤支援進關尚未在正式排程看到。
- 高星回收：log 僅有的兩次 `Retire high star confirm`（12-08 23:04、23:34）在我單跑期間；正式排程尚未看到。

## 2026-12-09 裁示（只算本輪）
Limit／Gray 仍走舊 `GFCombatEnter`。使用者：「現在沒有開限時活動你也沒得改」。本輪不改，下一輪 game-fix 看活動是否開啟再處理或重問。

使用者同日改裁示：「灰域可以改」。本輪把 Gray 兩個呼叫點改走 `GFCombatEnterNew`；Limit 維持不改（沒開活動）。

12-09 10:55 結果：灰域 `GFCombatEnterNew("Gray",0,0)` 單跑成功（10:52:29～10:53:43，到灰域地圖），`GFMissionGary` 兩個呼叫點已改走新版。舊版失敗主因是到頁判斷圖 `MissionStep.png` 在灰域地圖上不存在，另載入超過 14 秒。呼叫點本身尚未實跑（要灰域出擊畫面）。細節見 `runtime/OPERATION-DETAILS.md`。

## 12-12 原因查到一部分（game-log-review，只讀截圖）
- 12-12 `CombatEnterFail` 5 次（07:32、07:51、07:55、08:47、09:08），各接 `RunFlow fail: entered`。
- 看了 0732、0755、0847、0908 四張（`0AutoLog\Detail\`，0751 沒看）：全部是同一個彈窗擋住後勤支援頁——「當前有資源即將到達儲存上限，超過上限的部分將無法獲取，是否繼續後勤支援？」取消／確定。
- 當時資源：人力 299764～299980（接近 300000）。
- 關聯：`todo-resource-balance-300k-1211.md`、`todo-logistics-mission-selection-by-stock-1211.md`、`todo-livingroomgo-logistics-popup-stall-1205.md`（彈窗快照未逐字比對是否同一個）。
- 建議（待 /game-fix）：進關 flow 認得這個彈窗（需裁圖建樣板）並在當步處理完再往下。按「確定」或「取消」是使用者的取捨（確定＝超出部分浪費；取消＝該隊不出後勤），動手前問。

使用者裁示（2026-12-12，只記錄、尚未實作）：遇到「資源即將到達儲存上限」彈窗**按「確定」照出**。
