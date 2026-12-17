# todo — MissionPVP 打完當日可打場次後，仍空轉約 3 分鐘才收尾（12-11 review 發現）

## 現象（`GF2_2026-12-11_Log.txt`，16:22:33 起的正式輪）
- 16:41:44 `Mission_Start`；16:43–16:46 打 1 場（`FinishBattle success count: 1`，`NumberOCR_17928` < 20000 → 挑第 2 欄）。
- 16:47:06 `PVP_PickSlot_pick slot x=290` → 16:47:18 至 16:49:18 連續 10 次 `Button found in the specified region!`（約 13 秒一次）→ 16:49:29 `EnterPVPBattle_WhileForceBreak` → 16:49:40 `pic_click Failed 1753844625145.png` → 16:50:16 `MissionPVP battle limit reached.`
- 空轉區間約 16:47:06→16:50:16＝3 分 10 秒。

## 與已封存 item 的關係（分開記，規則 3）
- `done-missionpvp-evening-limit-reached-idle-loop-1210.md` 的修法只在「進名單時已看到三個勾」才提早結束（12-11 03:47 單跑確認）。
- 本次進名單時沒有 `Already complete`／`skip battles`（今天是第一輪完整跑完 PVP，場次還沒打完），打到次數用完才發現，走的是另一條路徑；訊息也不同：這次是 `Button found`（舊症狀是 `Button not found`）。

## 狀態
- 只記錄，未改碼（review 唯讀）。成因與修法待 `/game-fix` 讀 `GF2.py` 的 `EnterPVPBattle` 迴圈後判斷，不預設加限制（規則 15）。
- 每天第一輪完整輪才會遇到；一天內第二輪之後會走已封存 item 的修法。

觀察檢查：起算=2026-12-11 天數=5 事件=MissionPVP_done

## 2026-12-13 /game-fix：成因與修改
- 成因：16:46:34 打贏 17928 後，16:47:06 選卡當下「挑戰成功」標記還沒出現（彈窗檢查與 `PVP_SlotDone` 都沒看到）→ 選到同一張已打過的卡；進場迴圈不再重看，點「作戰效能」10 次無效 → `WhileForceBreak` → `FinishBattle` 回 NoEnter → 誤記 `battle limit reached`，2/3 門票沒用。
- 離線比對：迴圈結束時的截圖上 `1793600000001.png` 0.999（340,502），迴圈內重查即可抓到。門票樣板 0/3 圖 1.000、2/3 圖 0.834、1/3 圖 <0.80。
- 修改：`MissionPVPNew`（已接 `Mission()`）。狀態：打場路徑未 live（當日已打完），待下次排程輪。

## 2026-12-13 /game-fix --all GF2
- simply-check 指出 `max_success`／`max_try` 次數上限沒有出處 → `MissionPVPNew` 已拿掉；結束條件只剩三勾／票券 0/3／刷新用盡，卡住超過 15 分走 `RebootIfStuck`。
- 單跑走到「今日已三勝，略過對戰」路徑（13:51:59）。對戰路徑要等明天早輪，未驗證。
觀察檢查：起算=2026-12-13 天數=5 事件=PVP daily progress complete|MissionPVPTail
