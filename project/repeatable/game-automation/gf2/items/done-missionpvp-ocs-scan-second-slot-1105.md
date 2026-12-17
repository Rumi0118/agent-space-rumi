# todo — 實兵演練 OCS 掃描：除了最左邊第一位，也掃第二位（2026-11-05 使用者需求）

狀態：進行中（/game-fix）
來源：使用者 2026-11-05 原話——「實兵演練會重新整理頁面然後去 OCS 打低戰力的目標。因為這部份看運氣能不能重新整理出低戰力，有時候運氣不好就沒辦法完成每日需要的兩場，所以我希望這部分做兩份改進：1. 把原本只抓最左邊第一位的 OCS 掃描，改成掃左邊數來第一位和第二位　2. 和收取派遣獎勵一樣，沒有完成今日目標就先不要上今天全部完成的檔案LOCK，這樣就會重試到完成每日兩場的目標」

## 原始碼事實（2026-11-05 讀）

- `GF2.py:649 PVP_NumberOCR()`：`Region(290,580,100,30)` 讀數字，`>20000` 回 `"greater"`（刷新列表）、否則 `"less"`（打），讀不到 `"none"`（log `PVP OCS fail`）。只讀第一位。
- `GF2.py:692 MissionPVP()`：`"less"` 時在 `Region(290,380,100,230)` 內點 `1753844501937.png`（第一位的戰鬥鈕）再 `FinishBattle("1753844625145.png")`。
- 每日完成檔：`GF2.py:909-910` 只有 `GF2Send` 存在才 `CheckDailyFinish('GF2', "lock")`；MissionPVP 沒有參與這個判斷。

## 裁示結果（2026-11-05，/game-fix 開工前詢問）

1. 需求 1（掃第一位＋第二位）：第二位標準「跟第一位一樣」＝戰力 ≤20000 才打；第一位不合格再看第二位，兩位都不合格才刷新。**執行**。
2. 需求 2（沒打滿兩場就不寫今日完成檔）：使用者表示「想不到方法判斷『今天兩場有沒有打完』，就先不做了」。**本次不做、不改完成檔邏輯**；`待裁示` 結案。

## 實作與驗證（2026-11-05，/game-fix）

快照：`D:\GameKnownGood\GF2\2026-11-05_1107`。改動（`GF2.py`）：新增 `PVP_SLOT_X=[290,570]`、`PVP_SlotDone(x0)`（樣板 `1793600000001.png`＝「挑戰成功」綠條，偵察截圖 `PVPList` 裁出）、`PVP_PickSlot()`；`PVP_NumberOCR(x0=290)` 加參數；`MissionPVP()` 改用 `PVP_PickSlot()` 並以所選位置的 X 當點擊區域。偵察截圖顯示卡片間距 280px、已打過的卡片灰階並蓋「挑戰成功」（這也是 11-04 09:01 `EnterPVPBattle WhileForceBreak` 的可能成因，未驗證）。

單跑結果：
- 第一輪單跑遇到遊戲「GF2_Exilium.exe 沒有回應」，進不了列表，作廢（`PVP OCS fail` 兩筆是卡住畫面）。
- 第二段（11:30 起，遊戲重啟後）：log `NumberOCR_3238` → `PVP_PickSlot pick slot x=290` → `Button found in the specified region!` → `MissionPVP battle limit reached`（今日 0/3 票已用完）→ 正常 `ExitAPP`、鎖釋放。
- **已驗證**：第一位流程不退步、`PVP_PickSlot` 可執行。
- **未驗證**：第二位被選中的路徑、`PVP_SlotDone` 在實機判到已打過的卡片（今天票已用完，沒有機會）。不能說「已修復」；下一輪正式排程後查 log 有無 `PVP_PickSlot` 的 `already done`／`pick slot x=570`。

需求 2：使用者裁示不做（見上）。測試碼 `#TMP` 已移除、測試截圖已清。

## 正式排程觀察（2026-11-12 補記，/game-fix --all 階段 C）
11-11 06:33:03 `NumberOCR_2716` → `number less then 20000` → `PVP_PickSlot pick slot x=570`（第二位）→ 06:33:16 `Button found` → 06:34:25 `FinishMission Mission complete`。第二位選中路徑 live 觀察到成功。`PVP_SlotDone` 判斷已打過卡片的畫面仍未直接觀察（06:38、06:43 皆選 x=290）。


## 裁示結果（2026-11-20）
使用者答「依照 /game-fix 規範處理」→ 依 --all 階段 A 類①（已解決／被超車）改 done-；待裁示已裁示。


已搬至 `agent/AGENT.md` 硬性規則 11／12（2026-11-22 領域規則掃描）。
