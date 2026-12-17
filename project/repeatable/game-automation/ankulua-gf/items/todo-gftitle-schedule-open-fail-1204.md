# 12-04 `GFTitleScheduleOpenFail`：排程面板打不開（9 次）

**狀態**：待辦（open）
來源：2026-12-05 補查 12-04 log（只讀 Lua／log／截圖，未改碼、未跑腳本）。只查了本機現存的 12-04、12-05 主 log；12-05 查詢當下 0 次。

## 事實
- 12-04 時間：16:50、17:40、18:09、19:44、20:20、21:07、21:40、22:27、23:30。
- 程式：`GirlsFrontline.lua:228-234` `GFTitleScheduleOpen()`：缺 `LivingRoomIconSchedule.png` 或 `GFTitleScheduleOpenCheck.png` 就 `GFTitle()`＋點 `TeamSchedule.png`，第 5 次仍缺則截圖並 `break`。
- 截圖 `0AutoLog\Detail\GirlsFrontlineGFTitleScheduleOpenFail.png`（只留最後一次，23:30）：主畫面大廳，排程面板沒有展開（左側時鐘頁籤可見）。
- 23:30:18 之後腳本繼續（23:30:33 起讀到 `Team :1~4 Running Disable`、23:30:52 進 Auto 74）。

## 不能說
- 頁籤沒點到、還是點到後樣板沒比中；其他 8 次的畫面。

## 12-06 交叉參考
同時段發現大廳畫面凍結（證據見 todo-combatpagefail-factorypagecheck-repeat-1203.md 的 12-06 段落），此項失敗可能同因；下次發生時先比對失敗當下前後 adb 截圖 md5 是否相同再判斷。

## 2026-12-08 單跑（13:48–13:51，剛登入完成的主畫面）
- 連續 3 輪：`ExistClickRandom: TeamSchedule.png` 回 true，點後 11～13 秒面板仍是收合（截圖 `Detail\GirlsFrontlineTestSched1~3.png`）。
- 結論：問題在點擊沒讓面板打開，不是開了之後樣板比不中。
- 13:50:49 起面板是開的（13:49:51 那次點擊之後），點擊偶爾有效。
- `TeamSchedule.png` 為 20×48（時鐘圖示一部分），隨機點在比中框內；頁籤在畫面左緣約 x 0–40、y 320–395。面板打開後頁籤移到 x≈755（`Detail\GirlsFrontlineTeamStatus.png`）。
- 下一步：主畫面上用 adb 分別試固定點位與右滑，每種各數次，比開啟成功率。

## 2026-12-08 根因與修正

### 實驗與證據
- adb 實驗：正常運作的大廳，在 x1–39、y328–389 隨機點 12 次，12/12 打開面板；`TeamSchedule.png` 比中 (3,336) 20×48（0.935）。點位與樣板沒有問題。
- 失敗時是**遊戲畫面凍結**，`CombatIcon` 仍看得到，所以 `GFTitle()` 回報正常、點擊全部無效：單跑 `TestSched1`／`TestSched3` 兩張（相隔 50 秒）位元組相同；活著的大廳每幾秒畫面就不同。
- 今天 24 次 `GFTitleScheduleOpenFail` 有 21 次落在 08:00–08:36；08:04–08:29 的多種失敗截圖是同一幀（只有 2 種 md5：246426b2／f26a728e），凍結至少 26 分鐘，08:30 `CombatPageFail` 重開遊戲才恢復。
- 登入後常見短暫停頓 60～120 秒後自行恢復（13:48、14:01、14:26）。

### 修正
- 另建 `GFTitleScheduleOpenNew()`（state flow：title → scheduleOpen，舊函式保留）。打不開超過 10 次（約 2 分鐘以上）→ 截圖 → `GFExitGameStateNew()` 重開再試，不跳過（做法同 `GFIntoPage`）。
- 單跑（`TestRun_sched.lua`）：正常 5/5（約 10 秒／次）、從工廠頁進場成功、擋住點擊 → 11 次後重開 → 打開（14:18:32–14:28:05）。
- 14:30 接進 6 個呼叫端（`GirlsFrontline.lua` 2、`GirlsFrontlineInfoRoom.lua` 3、`GirlsFrontlineLivingRoom.lua` `GFLivingRoomEnterNew` 1）；14:31:57 正式腳本載入新版。

### 完成條件
- [x] 單跑通過
- [x] 正式排程看到走過且成功（觀察 5 個排程日後晉升）（12-08 14:31:57 重載後到 16:51：`RunFlow run scheduleOpen` 7 次、`GFTitleScheduleOpenFail` 0、RunFlow fail 0）
