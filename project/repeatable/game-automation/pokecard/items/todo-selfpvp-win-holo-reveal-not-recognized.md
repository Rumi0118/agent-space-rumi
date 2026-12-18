# TODO — self_pvp 勝利後「稀有卡獲得」畫面未被辨識，account2卡死於STATUS_BATTLE（2026-09-17發現）

## 更新（2026-09-17，事後）：原始畫面證據已遺失，截圖命名bug已修復，辨識修復仍待下次重現

`plans/pokecard-capturepic-battle-not-found-overwrite/`（[items/done-capturepic-battle-not-found-overwrite.md](done-capturepic-battle-not-found-overwrite.md)）的 O1 audit 核對出：下方「現況」段落提到的即時截圖 `0AutoLog/Detail/battle_not_found.png`，在事故本身尚未解除前就被同一支 process 自己更晚一次 `BattleSurrender()` 失敗**自我覆蓋**——核對該檔案目前 mtime 為 `2026-09-17 21:14:49.98`（早於事故 21:15:26 解卡時點僅 37 秒），目前實際內容是另一場「VS 空虛大巨人 / 戰敗」畫面，不再是 20:4x 當下觀察到的「勝利!+瑪納霏holo獲得」畫面。**這份原始畫面證據已永久遺失**，`game-sikulix-template-recapture` SOP 要求的「先有可用真實畫面證據才能動手裁圖」這個前提不成立。

造成覆蓋的根因（`CapturePic("battle_not_found")` 是全檔唯一不帶時間戳記的呼叫點）已在該 Contract 修復並部署（commit `26cccc6`），下次同症狀連續觸發不會再互相覆蓋。**但本項 todo 真正要解的問題——「稀有卡獲得」特效畫面本身的辨識修復（新增/調整樣板圖或相似度門檻）——尚未處理**，需等這個畫面下次真實重現、留住新的截圖證據後，另開新 Contract 處理。本項不刪除，繼續待辦。

## 現況（2026-09-17 20:4x 即時診斷，process仍在跑，尚未修復）

`RunSelfPVP(5)`（17:06:20啟動）account1於17:46:01達成4/5後，**之後3小時完全沒有任何一方再有`Finish -> win count`紀錄**。

即時截圖（`0AutoLog/Detail/battle_not_found.png`）證實：
- account1（左視窗）已回到「私人對戰賽」房間設定畫面，等待account2一起進入`battle_self_ready`
- account2（右視窗）畫面顯示**「勝利!」+ 稀有卡（瑪納霏holo）獲得特效展示畫面**，底部有「點擊來繼續」提示——**account2其實已經贏了**，卡在等待被點擊繼續的畫面

## 根因

`handle_battle()`→`BattleSurrender()`/`BattleResult()`（`PokeCard.py:371-420`）依序檢查的圖片全部`[pic_click][exist] Not Found`：
`1778133451268.png`(投降鈕)、`1778062207441.png`／`P(1778143464557.png) S:0.8`(勝利判定)、`1778060669371.png`(戰敗判定)、`1778648527681.png`、`1778061107345.png`——**每一張都找不到**，account2因此永遠卡在`STATUS_BATTLE`，`handle_battle`每輪重複呼叫`BattleSurrender()`（因`self_pvp_win`一直是False）卻毫無進展，account1也因此永遠等不到account2一起`battle_self_ready`。

`1778062207441.png`/`1778143464557.png`兩張既有勝利判定圖本身內容就是「勝利!」文字（已核對，見下），但比對到的實機畫面是**「稀有卡獲得」特效版的勝利畫面**（额外疊加卡片展示、光效、閃亮邊框），可能因為：
- 特效遮蔽/亮度改變導致相似度低於門檻（`1778143464557.png`用`similar(0.80)`，`1778062207441.png`用預設相似度）
- 或這個「稀有卡獲得」畫面跟普通勝利畫面版位不同，「勝利!」文字位置/大小有差異

**這正是使用者2026-09-17要求優先處理的「圖片點擊精準度」類型問題**（見[../USER-PROMPT.md](../USER-PROMPT.md) 2026-09-17條目），不是timeout問題——目前完全沒有任何timeout機制能解開這個卡點，因為`BattleResult()`裡兩個win圖檢查用的是`sec`預設0/pic_click本身找不到，不會因為等更久而解決。

## 連帶影響（P2等級，即時性）

Semaphore鎖從17:06:20持有至今（20:4x仍未釋放），`Ankulua.sikuli`process（17:08:32啟動）每60秒log一次「Semaphore detected, waiting for it to be released...」，**已排隊等待超過3小時完全沒有機會執行**。

## 待裁示

1. **立即解法**（使用者有實機畫面存取權，我沒有遠端桌面點擊工具）：使用者直接在account2視窗點擊畫面繼續，讓卡住的process自然往下走，先解放Ankulua等待中的其他腳本。
2. **根本修復方向**（待使用者裁示是否現在開一個Contract處理）：
   - 找到／截取這個「稀有卡獲得」特效版勝利畫面的專屬template圖，補進`BattleResult()`的勝利判定分支（不要調整timeout，調的是辨識目標圖本身）
   - 或放寬既有兩張勝利圖的相似度門檻（需先確認是相似度不足還是版位錯位，不能用猜的）

（原本這裡的第3點——是否建立通用的「連續N次辨識落空」主動告警機制——是一個獨立於這次具體事故的一般性構想，已拆分成 [done-unrecognized-screen-alert-mechanism.md](done-unrecognized-screen-alert-mechanism.md)，不在本項下面合併討論。）


### 裁示結果(2026-11-10)
- 使用者在第 2 輪回答「以積極處理方向來說該怎麼規劃」→ 沒有選不處理。做法見 todo-phase-b-round2-active-plan-20261110.md 對應家族段：先唯讀查事實（原始碼逾時出口＋10-30 以後 log），有近期證據才排進階段 C，沒有證據只記最後發生日，不新增機制。此項 待裁示 視為已裁示。

## 2026-12-15 /game-fix --all pokecard（依 11-10 裁示：查原始碼與 10-30 以後 log）
- 12-08 18:23 的 `battle timeout`：同一時段 account1 一直停在 `battle self ready`、account2 停在 `battle`，log 認不出與稀有卡畫面有關（畫面未逐張查）；12-13 兩筆屬 `todo-selfpvp-battle-start-click-not-registered-20261213`。本項畫面紀錄最後在 09-17。
- 沒有近期發生證據 → 本輪只記最後發生日，不新增機制。
