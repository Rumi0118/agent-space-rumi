# todo — 晚輪 MissionPVP 對戰次數已用完，仍空轉約 5 分鐘才得知（12-10 發現）

## 現象（2026-12-10 晚輪 log，`GF2_2026-12-10_Log.txt`）
- 早輪 10:22–10:37 已打完 3 場（`FinishBattle success count: 3`）。
- 晚輪 19:06:36 `Mission_Start` → 19:07:38 `MissionPVP_Already complete`（1544 行，列表檢查）→ 19:08:00 刷新名單 → 19:09:00 `PVP_PickSlot_pick slot x=570`。
- 19:09:21–19:12:06 連續 11 次 `Button not found in the specified region.`（約 18 秒一次）→ 19:12:17 `EnterPVPBattle_WhileForceBreak`（`GF2.py:1589`，`tmp>10`）→ 19:12:28 `pic_click Failed 1753844625145.png` → 19:13:05 `MissionPVP battle limit reached.`（`GF2.py:1609`，FinishBattle 回 `NoEnter`）。
- 空轉區間 19:08:37 → 19:13:05 約 4.5 分鐘；每天晚輪都會再來一次（晚輪由排程 18:34 evening reset 清完成檔後重跑，屬設計內）。

## 原因（程式位置）
`GF2.py:1586–1601`：`less` 分支在找不到「挑戰」鈕時重試最多 10 次（每次 `region.exists(..., 5)` + `highlight(2)` 等待），次數用完才 `WhileForceBreak` 再進 `FinishBattle`，由它回 `NoEnter` 才得知今日次數已用完。次數已用完這件事，畫面上在進入名單時就可能已有線索，目前沒有在迴圈前判斷。

## 狀態
- 只記錄，未改碼（review 唯讀）。
- 候選方向（待 `/game-fix` 時依規則 15 找出處再定，不預設加限制）：在進入單場挑戰迴圈前先辨識「今日次數已用完」的畫面，已用完就直接結束 MissionPVP；需先用實機看晚輪名單畫面確認有無可辨識的次數指示。
- 與 `todo-longterm-speedup-total-runtime.md` 相關（晚輪省時項目）。

## 2026-12-11 /game-fix 修法與實跑驗證
- 線索其實一直在：`MissionPVPEnter`（`GF2.py:1543`）進名單時就辨識三個勾勾（樣板 `1753949595368.png`，相似度 0.90）並寫 `Already complete`，只是沒拿去結束迴圈。12-10 晚輪 19:07:38 已有這行，之後仍空轉到 19:13:05。
- 修法（最小幅度，無新樣板、無新門檻）：`MissionPVPEnter` 看到勾勾回傳 `True`、否則 `False`；`MissionPVP` 迴圈開頭進列表時收到 `True` 就寫 `PVP daily progress complete, skip battles` 並 `break`，照常走 `MissionPVPTail`。
- 改前快照：`D:\GameKnownGood\GF2\2026-12-11_0342`（證據：12-10 log 有 `GF2_End`）。
- 實跑（單跑 登入→MissionPVP→ExitAPP，最終版）：03:47:11 `Already complete` → `PVP daily progress complete, skip battles`，無任何 `Button not found`；03:48:15 Tail 正常；03:48:28 `MissionPVP_done`；03:49:53 ExitAPP 後放鎖、`GF2Test_End`。
- 未覆蓋：「勾勾未出現、正常打 3 場」的路徑沒有改動，這輪沒有重現（當下已是完成狀態）。晚輪 18:34 重置後第一輪若 3 勾已消失，行為與舊版相同。
- 預期效益：晚輪省約 4.5 分鐘（12-10 空轉區間 19:08:37→19:13:05）。待明晚晚輪 log 看到 `skip battles` 才算排程實測確認。
- 收尾：單跑副本、截圖、測試腳本已清；dup-check 無涉及本次改動。
