# 週任務分頁從沒領（2026-12-10 使用者回報）

- 症狀：使用者 12-11 截圖，任務視窗「週任務」分頁有紅點，4 項「領取獎勵」未領（週點數 50/100）。
- log：`GetReward_GetAchievement` 22:18:28、09:02:28 都有跑，但沒有任何週任務相關紀錄。
- 原因：`GetDailyMissionAchievement()`（Nikke.py:1718）只開任務視窗、按一次「全部領取」（樣板 1722407987892／1722408019183，2024-07 切的），只領預設分頁；`週任務`、`主線任務`、`成就` 分頁沒切過去。專案文件與程式碼都搜不到週任務處理。
- 修法方向：做成 state flow 版 `GetDailyMissionAchievementNew`：依分頁紅點逐個分頁切過去按「全部領取」，紅點消失才算完。分頁樣板需 live 擷取（遠端機鎖空出來後單跑探查）。
- 驗證：未動程式、未驗證。

## 2026-12-11 10:22 白天單跑探查（probe15）
- 任務視窗（`GetDailyMissionAchievement` 的 `1722407987892.png` 點開）live 畫面：頂部四個分頁「每日任務／週任務／主線任務／成就」（約 x=830／925／1040／1155，y=253，1920 寬畫面座標），預設落在每日任務，該分頁有紅點；每日任務有 2 項「領取獎勵」可按、右下「全部領取」鈕。
- 確認：現行程式只在預設（每日）分頁按一次全部領取，其他三個分頁從未切過去，與 item 原判一致。分頁樣板要新切（文字會因狀態灰／亮不同，需用不依賴亮度的定位）。
- 清理：探查截圖已刪、鎖已放、SINGLERUN 0。

## 2026-12-11 19:35 /game-log-review nikke：成就分頁同樣沒領（使用者「成就沒有領」）
- 截圖（19:32）：任務視窗「成就」分頁（頂部該分頁有紅點），「通關極樂淨土之塔1010層」顯示 1/1、按鈕「領取獎勵」可按；挑戰累計 1012/1020（未達成）；底部「全部領取」亮著。
- log：晚班 `GetReward_GetMail` 18:29:52、`GetReward_GetAchievement` 18:30:49 都有進函式，之後沒有領取紀錄。對照既有原因：`GetDailyMissionAchievement()` 只在預設（每日）分頁按一次全部領取，「成就」分頁從未切過去，與本 item 原判一致，歸同一個修法（逐分頁切過去領）。
- 補充：成就分頁有「完成N個成就」累計獎勵列，單項領完後累計數會再變，可能需要在逐分頁領取後再看一次累計鈕。（假設，待 live 看）

## 2026-12-11 22:00–22:26 /game-fix 單跑
- 修法：新增 `GetDailyMissionAchievementNew`（state flow：Open → Daily → Weekly → Main → Achievement），已接進 `GetDailyMission` 的 FLOW。以「全部領取」樣板位置（1135,886）當錨點換算四個分頁（錨點 −305／−210／−95／+20，y 上移 633），每分頁用 `ClaimAllNew`（紅點在分頁 +50,−16）領到紅點消失。舊 `GetDailyMissionAchievement` 保留。
- 實證：四個分頁都點得到（截圖見週任務 CLEARED、成就分頁亮）；視窗開啟時停在上次的分頁，不一定是每日任務。最終版單跑 `GetDailyMission()`（Mail＋Achievement）22:22–22:26 完整跑完、無失敗截圖、ExitAPP 後放鎖。
- 未實證：領取路徑。單跑當時使用者已自己領掉（成就 1013/1020、週任務 CLEARED、四分頁無紅點、按鈕灰），沒有東西可領。`ClaimAllNew` 的領取行為已在聖誕 pass 實證，但本函式「某分頁有紅點時確實領掉」要等排程日有可領時看 log `MissionTab_claim all`。
- 狀態：未確認修復。


## 2026-12-12 /game-log-review（早班）
- 觀察第 1 天：05:40:31 `MissionTab_claim all`（領取路徑首次有 live log）。log 沒記是哪個分頁，也沒有領取後畫面，不能斷定是週任務或成就分頁。
- 狀態：觀察中。

## 2026-12-13 併入每日任務 item
- `GetDailyMissionAchievementNew` 已由 `GetDailyMissionTabsNew` 取代，事件名改變，本 item 的觀察檢查行移除；後續觀察見 `todo-2026-12-13-daily-mission-tab-never-claimed.md`。
