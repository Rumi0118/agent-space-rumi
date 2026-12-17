# 首頁 Mission Pass：多個 pass 同時存在時逐一領任務與獎勵（新增步驟）

- 狀態：todo，下一次 `/game-fix nikke` 時新增步驟
- 建立：2026-12-08（使用者告知）

## 使用者原話（2026-12-08）
> 首頁右上角會有 mission pass 活動
> 如果同時有兩個 pass，會在左邊有個回轉圖示點開可以看到所有 pass 活動
> pass 裡面會有任務跟獎勵，任務累積夠了就可以領獎勵，所以要先領任務再領獎勵
> 我目前最多看到同時有三個 pass 活動同時來同時需要領取
> 不排除以後會更多

> 上面兩個記錄成兩個 item 等下一次 game-fix 的時候新增步驟項目

## 要做的事
- 從首頁右上角進 mission pass；有多個 pass 時用左邊的回轉圖示列出全部，逐一處理。
- 每個 pass 的順序：先領任務，再領獎勵。
- 數量不寫死：目前最多看到 3 個，之後可能更多。

## 動手前要補的資訊
- 單一 pass 與多 pass 兩種畫面、回轉圖示展開後清單的實際截圖。
- 現有 `InfinitePass` 目前處理了哪些部分。

## 2026-12-08 /game-fix --all
- 新增 `MissionPassClaimNew()`／`MissionPassVisitNew()`：看大廳橫幅與回轉圖示紅點決定要不要開，每個 pass 先任務頁後獎勵頁，用左側回轉圖示換下一個，數量不寫死。已接主流程。
- 踩雷：大廳橫幅每幾秒自動輪播，看到紅點到點下去之間若做別的事會開到別張。改成看到紅點立刻點；沒點到回 None 重看。
- 最終版 live：13:31:45 Start → 13:31:49 open pass → 13:32:02 claim all → 13:32:21 Done，大廳橫幅與回轉圖示紅點都消失。
- 狀態：觀察期自 2026-12-08；多個 pass 同時有紅點的整圈情境，等排程自然出現再核。

## 2026-12-08 追加需求：pass 變換的提醒與換圖
使用者原話：「pass 會常常變換／換了之後可能就要重新抓圖／這個活動變更提醒跟換圖機制也是要列入規劃」。

- 原本行為（讀碼）：新版型認不得時，`MissionPassVisitNew` 回 False、該橫幅記為看過，沒有任何 log 或截圖。
- 已改（備份 scratchpad `Nikke.py.before-passnotice`，編譯 OK，**尚未實跑**）：認不得時先記 `MissionPass_pass popup not recognized, recapture needed` 並拍 `*_MissionPassUnknown`；重試迴圈改用既有 `RetryUntilDoneNew`。
- 文件：AGENT.md 3k、LOG-COMPLETION-MARKERS、limited-event-recapture-SOP「Mission Pass 換活動」。
- simply-check（simply-1＝no）：(1) `ClaimAllNew` 60 秒上限沒有出處 → 待使用者裁示；(2) 認不得就略過沒有出處 → 待使用者裁示；(3) 手寫重試迴圈 → 已併入 `RetryUntilDoneNew`。- 裁示 2026-12-08：認不得新版型時，使用者答「跳過那個並提醒（建議）」（simply-check 第 (2) 點的出處）；現行程式即此行為。

### 60 秒上限（simply-check 第 (1) 點）
- 提問時使用者答：「用 /initiative 和 /simply-check 檢查你的處理方式／看看有沒有更適合的解法」。
- 改法（備份 scratchpad `Nikke.py.before-nocap`）：`ClaimAllNew` 蓋住時呼叫既有 `GetRewardClick()`，仍蓋住就回 False，由 `BackTitleNew` 復原後重來；60 秒與自寫計時拿掉。
- 驗證：編譯 OK；假畫面模擬三情境（正常領取／過場關得掉／關不掉）結果符合；**尚未實跑**。
- 邊界：若新版型讓分頁認得、領取鈕取樣點卻全暗，會反覆重來（改前也一樣），log 看得到連續的 `MissionPassVisitNew_retry`。
- 2026-12-08 第 (1) 點已處理（無出處的 60 秒上限已刪除）；重審 `simply-1 | yes`（Nikke.py:1719-1902），上一輪的 `no` 三點全部結清。
觀察檢查：起算=2026-12-08 天數=5 事件=MissionPass_claim

## 2026-12-12 /game-fix --all：5/5 已滿，晉升延後
同一組函式之後又改過（12-11 的後續 item 仍在觀察），等後續 item 觀察滿 5 天一起正名。
