# Auto1.lua 的 ADPro／Arknights／SevenKnights 分支在本機是死路徑

**狀態**：已結案（2026-12-08）
**發現日期**：2026-10-01

## 內容

`Auto1.lua` 主迴圈（約 :251-298）依序判斷 `ADProGo`／`ArknightsGo`／`GirlsFrontlineGo`／`SevenKnightsGo`。

事實（已核對）：
- `Auto1.lua:247`：非 Test 路徑下只設 `GirlsFrontlineGo=true; ArknightsGo=false`。
- `ADProGo`／`SevenKnightsGo` 唯一賦值處是 `MainInterface()` 的勾選框，而呼叫它的那行是註解（`--else MainInterface() end`，約 :244）。→ 在目前入口下這兩個 flag 為 nil，分支不會進入。
- 本機 `Ankulua\` 下沒有 `ADPro`／`Arknights`／`SevenKnights` 資料夾（只有 `GirlsFrontline`）；`wiki` 也記載 SevenKnightsReBirth 已退坑。
- 主迴圈結尾 `if (GirlsFrontlineGo or SevenKnightsGo) ... else break end`，實際只有 GirlsFrontline 在跑。
- `Auto2.lua`（2024-06-14）與 `Auto1.lua` 開頭一致，疑為舊副本，用途未查。

**未驗證**：實際由哪個入口（Auto1／Auto2／Maintain）被排程叫起、Ankulua App 內設定的是哪一支。

**disposition**：open（僅記錄，無風險；不處理也不影響執行）。

## 待使用者決定

- 要清理死分支嗎？還是保留當歷史（SevenKnights 已退坑、ADPro/Arknights 資料夾已不在）？
- `Auto2.lua`／`Maintain.lua` 還在用嗎？


## 結案（2026-12-08，/game-fix --all gf）
- 使用者裁示：Auto1 死分支、`Auto2.lua`、`Maintain.lua` 保留，結案。
