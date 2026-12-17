# GF2 活動改名為 MissionSpe（2026-12-09）

## 使用者原話
「把gf2的活動也改名叫missionspe」

## 做了什麼
- `GF2.py` 共 38 行：`LimitEvent`→`MissionSpe`（函式、呼叫、log 標籤），`Special{Enter,EndDate,StartDate,Repeat}…`→`MissionSpe…`。圖片檔名 `Special*.png` 未改。
- 同步文件：`agent/PROJECT.md`（含守門條件更正為實際的 `<=`／起訖日寫法）、`runtime/OPERATION-DETAILS.md`、skill `game-sikulix-gf2` 函式索引。歷史紀錄維持舊名。
- 改之前快照：`D:\GameKnownGood\GF2\2026-12-09_0923`。

## 驗證
- [x] Jython 整檔編譯通過、舊名殘留 0、改名後的變數都有定義。
- [x] 排程實跑 log 出現 `MissionSpe Start` 與 End、無 `NameError`（12-09 晚輪、12-10 早輪皆通過）。

## 結案條件
上面兩項都勾選。

## 2026-12-09 晚輪 log 證據（/game-log-review GF2）
- 21:22:58 `MissionSpe_Start` → 21:25:49 `Get frontline pushing reward` → 21:27:29 `MissionSpe_Complete MissionSpe daily mission` → 21:30:03 `MissionSpe_Guild end`；晚輪全程無 NameError／例外。排程日改名後第一輪實跑通過。

## 2026-12-10 12:45 結案（game-fix --all）
- 12-10 早輪 MissionSpe 10:14:39 → 10:17:15 乾淨執行、無 NameError／例外；連同 12-09 晚輪共兩輪實跑，兩項驗證皆勾選，符合結案條件。
- 注意：這只驗證改名沒壞；中篇物資尚未打（見 todo-f3-iliad-event-1120.md）。
