# 12-04 `CombatMoniFail*`：模擬作戰快速掃蕩失敗（6 次）

**狀態**：待辦（open）
來源：2026-12-05 補查 12-04 log（只讀 Lua／log／截圖，未改碼、未跑腳本）。只查了本機現存的 12-04、12-05 主 log；12-05 查詢當下 0 次。

## 事實
- `CombatMoniFailCombatMoni`：14:06、16:35、17:31；`CombatMoniFailMoniCombine`：14:07、17:33、18:02。
- 程式：`GirlsFrontlineMoni.lua:55-62` `GFMoniQuick`：按 6 次加號、按確認後找不到 `CombatMoniQuickCheck2.png` 就截圖、`LogFileCount(99, 名稱)`、回傳 false。
- `LogFileCount(99, …)` 是次數加 1（`GeneralFunction.lua:241-242`），所以**失敗也算一次執行**；`Moni.lua:72` 以 `CombatMoni<3` 決定當天要不要再跑。
- 截圖（各只留最後一次）`0AutoLog\Detail\GirlsFrontlineCombatMoniFailCombatMoni.png`（17:31，高級訓練）與 `…FailMoniCombine.png`（18:02，開發調節操練）：作戰設置頁，掃蕩耗材全部是 0、次數 0、「智慧掃蕩」呈灰色。

## 不能說
- 耗材 0 是否就是失敗原因、是否屬於當天動能用完的正常狀況；其他 4 次的畫面。

## 2026-12-08 查證（/game-fix --all gf）
- 同一天 04:38、04:56 兩關（高級訓練、開發調節操練）都 `CombatMoni_Finish`；12:32、12:36 同兩關才 Fail，畫面掃蕩耗材全 0、「智慧掃蕩」灰色＝當日耗材已用完，沒有可掃的次數。
- 12-07 同樣型態：00:25、00:29 兩次 Finish 後，當天沒有 Fail。
- 結論：耗材用完的正常狀態，不改程式。收尾。
