# 2026-12-11 早班 04:33 起卡 2h44m：GetRewardQuickNew 無限重試 + 防禦彈窗早上開不起來

## 症狀（使用者 12-11 08:34「畫面看起來不對勁」、「六點就應該跑完了」）
- 早班 04:13 開跑，04:33:24 `GetRewardDefense_GetResourceQuick` 之後只剩 `unknown stage`（04:33、04:48、05:01、05:11、05:25、05:36 … 07:09），一路到 07:17 才被排程接手重開登入器，之後又卡在登入器「正在運行」，08:37 我手動停掉 java（pid 2552）。
- 06:00 前應該跑完，實際整輪沒走完。

## 證據
- 每 ~10 分鐘一輪：`GetRewardOpenFail`（5 分鐘上限）→ `GetResourceQuickFlowFail` → `BackTitleNew`（`BackTitleHomeStuck`）→ 再來。截圖 04:36 / 04:40 / 05:08…07:16（Detail\ 下同名檔）。
- 04:40:11 失敗截圖＝遊戲 LOADING 23%；07:16 失敗截圖＝LOADING 3%（提示文字「派遣公告欄功能…」「各項建築偶爾會觸發意想不到的活動」＝進基地的載入畫面）。04:36 的畫面＝前哨基地地圖，右下「029%」保管箱，但防禦彈窗沒開。
- 12-10 早上同一段：05:09:54 `GetResourceQuick` → 05:15:59 `1722241301137.png` wait Failed → 05:16:15 `skip` → `GetRewardDefense_Start` 05:16:16 → 05:22:00 `1722241833191.png` Failed → 05:22:40 再來 → 05:27:48 Failed。也就是 12-10 早上防禦彈窗就沒開成功（＝使用者回報「早上保管箱沒有領」），當時舊版 `skip` 讓流程繼續往下走，只浪費 ~18 分鐘。
- 12-10 21:29 晚上同樣出現 `GetRewardOpenFail`，但截圖裡彈窗與「獲得獎勵」其實已開（`212911_GetRewardOpenFa.png`）。

## 成因（已證實的部分）
- 今天（12-10 白天）我把 `GetRewardQuickNew()` 改成 `while True` 無限重試（規則 10 重試不跳過），但沒有「確實開不起來」之外的出口，也沒有針對「遊戲在載入」做狀態判斷；防禦頁早上開不起來時，它就一輪 ~10 分鐘永遠重試，把 6 分鐘的浪費放大成 2h44m 的卡死。
- 未證實：為什麼早上防禦彈窗開不起來（`GetRewardOpen()` 每圈先跑 `BackTitleNew()` 再點 `1722241268872.png`，載入畫面期間 BackTitleNew 一直連點 home）。要用單跑逐步截圖查。

## 修法方向（尚未寫碼）
- 【推測，待 live 證實】載入期間連點 home 是否觸發重載。
- `GetRewardOpen()` 改 state flow：`在大廳 → 點前哨基地入口 → 防禦彈窗出現`，每步檢查結果、不盲點。
- 規則 10/19：保留重試，但「卡住超過一般時間」要走復原（ExitAPP 重進遊戲），不是原地 BackTitle 無限循環。
- `GetRewardDefenseNew()` 已於 09:10 刪除（回復舊版）。

## 狀態
- 2026-12-11 09:00 記錄；09:10 已回復舊版（見下），原症狀的根本修法未做。

## 2026-12-11 09:10 回復（使用者裁示：「那就先回復到犯錯之前的版本重來」）
- 還原：`GetRewardQuickNew()` 回到 3 次上限＋`return False`（12-10 13:40 快照 Nikke.before-quickflow.py）；主流程 `GetRewardDefenseNew()` ×2 改回舊版 `GetRewardDefense()`，`GetRewardDefenseNew` 函式刪除。
- 與快照唯一差異＝champion 應援 guard（另一個修法，保留）。
- 犯錯兩點：①12-10 14:31 我拿掉 3 次上限，違反使用者「在找到正確解法之前先不要拿掉次數」；②12-10 19:08 新增 `GetRewardDefenseNew` 的 `while True`。兩者都沒有「卡住就重開機」的出口，`BackTitleNew` 每圈重新計時，15 分鐘 ExitAPP 永遠不觸發。
- 之後重做時必須保留原本的「逾時重開」出口，先查早上防禦彈窗為何開不起來。
