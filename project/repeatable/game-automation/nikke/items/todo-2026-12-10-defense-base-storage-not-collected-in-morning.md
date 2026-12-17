# 早上保管箱（防禦前哨基地「獲得獎勵」）沒有領

## 症狀（2026-12-10 使用者貼圖：保管箱容量 100%）
- 排程收菜 `GetRewardDefense()` 呼叫兩次（`Nikke.py` 主流程「收菜」），早上都沒領到。

## 證據（12-10 log＋截圖）
- 05:16:16、05:22:40 `GetRewardDefense_Start`；`Detail\051553_GetRewardOpenFa.png`、`052154_GetRewardOpenFa.png`、`052742_GetRewardOpenFa.png` 與 `052200_1722241833191.p.png` 全是遊戲「LOADING…」畫面（14%、84%）。
- 根因：`GetRewardOpen()` 的 5 分鐘逾時是 `break`（跳過，違反規則 10）；`GetRewardDefense()` 之後直接點「獲得獎勵」，找不到就 `Failed: 1722241833191.png`，沒復原也沒重試，整輪收菜被跳過。
- 同一段清晨遊戲載入極慢，也是 GetHeart／回收室「進入鈕沒反應」的候選原因（見 `todo-2026-12-10-recycleroom-template-failures-2h.md`）。

## 修法（12-10 /game-fix --all，規則 6、10、18）
- 新增 `GetRewardDefenseNew()`：state flow（Defense → Collect），防禦頁沒開成功或獲得獎勵鈕沒點到就 `BackTitleNew` 復原後重試，不設次數上限、不跳過；主流程兩處 `GetRewardDefense()` 改呼叫新版。舊 `GetRewardDefense()` 保留。
- known-good 快照：scratchpad `Nikke.before-defensecollect.py`。

## 2026-12-10 單跑結果（最終版 GetRewardDefenseNew）
- 19:33:25 `SingleRun_DefenseCollectStart` → 19:37:58 `GetRewardDefense_Start` → 19:38:47 `SingleRun_DefenseCollectEnd`，中間無 `Failed: 1722241833191.png`、無 `GetRewardDefenseFlowFail`；19:38:47 ExitAPP → 19:38:55 鎖刪除；`#SINGLERUN`=0。
- 晚間正式跑（接進主流程後）21:29:19 與 21:30:02 兩次 `GetRewardDefense_Start` 同樣無 Failed 行。
- 未驗證：載入畫面卡住時 `while True` 重試分支（早上才會遇到，等明早 04:10 排程）。

## 2026-12-14 /game-fix --all
- 早班防禦段卡約 57 分的彈窗與載入問題記在 `todo-2026-12-11-morning-defense-popup-wont-open.md`，本輪已改 `GetRewardDefenseNew`／新增 `GetRewardOpenNew`。單跑領取後倉庫 0.0%。慢載入早上的情況尚未實跑看到。
