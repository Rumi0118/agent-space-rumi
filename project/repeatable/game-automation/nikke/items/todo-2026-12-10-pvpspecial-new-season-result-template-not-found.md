# 特殊競技場新賽季：戰鬥畫面開了但 `PVPspecial_result.png` 找不到，flow failed 3 tries

## 症狀（2026-12-10 /game-log-review，只記事實）
- 12-09 兩班都是 `PVPSpecialNew_skip offseason`；12-10 早班 07:42:16 起 `PVP_Special` 進場，賽季已開（畫面「剩餘 5 天 20 小時」）。
- 07:46:30、08:01:34 `Failed: PVPspecial_result.png`；08:05:11 `Failed: 1754626062761.png`；08:05:39 `PVPSpecialNew_flow failed 3 tries`；之後 08:21:40 因 BackTitle ForceBreak 走 ExitAPP 重開遊戲。
- `Detail\074630_PVPspecial_resu.png`：停在對戰預覽彈窗（ROUND 03、快速戰鬥 OFF、「進入戰鬥」鈕），沒有進戰鬥；整段 07:42→08:05 約 23 分，另加重開約 17 分。
- 日誌沒有任何 `PVPSpecialNew_battle N`，當天 2 場免費未打。

## 推測（未驗證）
- 賽季間期沒走過戰鬥流程，結果畫面樣板或「進入戰鬥」之後的步驟與現行畫面對不上；這是新賽季第一次走到。需要看 `PVPSpecialNew` FLOW 與該彈窗的對應步驟，不能只看 `PVPspecial_result.png`。

## 待辦
- `/game-fix` 處理。依規則 10：失敗要復原重試，不得跳過；依規則 18 以 state flow 處理。
- 這個賽季每天都會碰到，下一輪（12-10 晚班）會再出現同樣失敗，要在那之前處理或接受再浪費約 40 分。

## 12-10 12:37–12:47 修法與單跑（/game-fix --all）
- 改動：Nikke.py 新增 `PVPSpecialPlayBattleNew()`（按進入戰鬥後，240 秒內輪詢 result；途中再出現進入戰鬥就再按並重算 240 秒，log `next round`），`PVPSpecialNew().battles()` 改呼叫它。known-good 快照：scratchpad `Nikke.before-pvpspecial-rounds.py`。
- 單跑（BackTitleNew → PVPSpecialNew）：12:44:56 `battle 1`、12:46:35 `battle 2`，12:47:44 ExitAPP、12:47:53 放鎖。測試碼已移除。
- 注意：這次單跑沒有出現 `next round`，所以 12-10 早上失敗的真因（三回合預覽彈窗 vs 其他）仍未證實；單跑只證明現行版本能完成 2 場。保持 open，等排程日觀察（規則 7/11），是否再出現 `Failed: PVPspecial_result.png`。

## 根因證據補充（12-10 13:xx）
- `Detail\074630_PVPspecial_resu.png`（07:46:30，240 秒逾時當下）預覽彈窗的 ROUND 03 為選中狀態＝ROUND 01、02 已打完，流程停在「要再按進入戰鬥」，而舊碼只按一次就等 result。這與 `PVPSpecialPlayBattleNew()` 的「再出現進入戰鬥就再按」修法吻合。
- 12:44 單跑沒出現 `next round`（那場沒停在預覽），所以「再按」分支尚未在 live 驗證過；等排程日 log 出現 `next round` 後再收。
