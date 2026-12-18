# 使用者原始總目標「兩個帳號都確認收取成功」——尚未在同一輪達成

**狀態**：待辦（持續追蹤中，由專屬Contract自己的O3負責最終判定）
**記錄日期**：2026-09-03（首次建立）；持續更新中

## 內容

使用者原始需求「兩個帳號的每日任務都要確認收取成功」，由`plans/pokecard-daily-collection-verified/`自己的O3負責最終判定（要求兩帳號各自一組獨立截圖證據鏈）。這是一個跨多個子Contract的總體驗收目標，不因任何單一子Contract（`friendclick-*`/`dailyget-*`/`secondarytimeout-*`/`enterbattle-*`/`timeout-inflation-revert`等）關閉GREEN而自動達成。

截至2026-09-17，該Contract自己記錄了一個**尚待裁示的新發現**（O1稽核範圍之外）：`friend_click()`765-775行的`else`分支，把「佇列已處理完、正常結束」跟「畫面暫時沒渲染/真的卡住」這兩種語意不同的情況用同一套`BackTitle(acc); return False`處理，可能把已完成的進度誤判成失敗整包丟棄——是否另開Contract處理，待使用者裁示。

歷史上各子Contract的O3累計證據：2026-09-14曾有兩帳號同一輪各自完整跑完（account2四張截圖齊全，account1因FLOW設計行為缺MRDone但邏輯上仍算完成），但2026-09-13/14/15多輪也持續出現至少一個帳號卡住的案例。截至最新記錄，總目標仍未在同一輪穩定達成。

## 2026-09-19 最新一輪：兩帳號再次都卡住，各自不同卡點（首次出現的新型態）

18:10:44 `RunSelfPVP(5)`啟動，兩帳號各自19:01/19:04達成5/5後進入`friend_click→daily_get→daily_reward→mail_receive`收尾鏈路，這次兩帳號都沒能走完：

- **account1**：19:05:51進入`friend_click`，卡到19:17:50觸發`SECONDARY_TIMEOUT`（14分鐘）放棄。即時截圖（`191750_account1FCStuck.png`）顯示卡住當下**account1其實停在正常首頁**，不在好友清單/申請面板畫面——代表`friend_click()`這輪從未成功停留在申請清單面板內，反覆首頁↔嘗試進入之間彈跳，屬於既有F10類型「friend_click卡住」家族的又一次復發，未查證是哪個環節導致沒能進面板。
- **account2**：接續卡在`daily_get`，19:32:22逾時放棄。即時截圖（`193222_account2DGStuck.png`）顯示卡住當下account2畫面停在**商店的儲值/購買寶可金塊畫面，載入圈圈轉不出結果**（`daily_get()`的`EnterShopRedeemPanel`步驟本來就是設計上要點開商店找免費禮物，但這次商店卡在購買虛擬貨幣的分頁、一直loading，導致預期的免費禮物標記`1780569123868.png`從未出現）——**這是先前完全沒記錄過的新卡點型態**，且涉及帳號商店/儲值畫面，需要留意（目前只是卡在loading，程式碼裡沒有任何一步會點擊確認購買，暫無誤觸真實金流的風險，但畫面本身值得記錄留意）。

兩者都是有界timeout自行放棄（沒有無限迴圈），但代價是**這輪兩帳號的daily_reward/mail_receive完全沒有機會被嘗試**——`RunSelfPVP()`最終判定`daily_reward NOT locked`。截圖與完整log時間軸見上方對話記錄，待裁示是否要開新Contract分別根查這兩個卡點。

## 2026-09-19 續：兩個卡點已修復（根本解法），O3待下次真實排程驗證

上述兩個卡點已由[plans/pokecard-friendclick-dailyget-state-precision-redesign](../../../../plans/pokecard-friendclick-dailyget-state-precision-redesign/pokecard-friendclick-dailyget-state-precision-redesign.md)處理，O1審核確認account1根因是跨帳號主迴圈飢餓（不是friend_click()自身圖片/邏輯問題）、account2根因是daily_get()自身遇到商店異常畫面（不是飢餓造成）。O2修復：`friend_click()`40-loop改分段chunk設計（commit `ba1fbd1`，採用`sikulix-maintain-method`「觀察：跨帳號長呼叫佔用單執行緒主迴圈」章節提出的根本解法，不再是加寬timeout margin）；`daily_get()`新增商店卡在「購買寶可金塊」錯誤畫面的主動偵測+回收（commit `b90b893`）。詳見[items/done-friendclick-dailyget-state-precision-redesign.md](done-friendclick-dailyget-state-precision-redesign.md)。

**本文件先前提到的「`friend_click()`765-775行的`else`分支語意混淆」這個舊發現，已解決**：該問題正是本次Contract處理的核心（(a)/(b)/(c)/(d)四分支拆分，用`acc["fc_dragged_total"]`跨呼叫持久化取代區域變數），已隨本次修復一併處理，不再是獨立待辦。`daily_reward()`/`mail_receive()`本身的跨帳號飢餓風險評估、`mail_receive()`橫向滑動促銷包裹（見`items/todo-mail-receive-unswipeable-promo-pack.md`）、`RunSelfPVP(5)`後無條件`RebootRemote()`（見`items/done-runselfpvp-unconditional-reboot-workaround.md`）均**不在本次範圍**，維持獨立追蹤。

**使用者原始總目標「兩個帳號都確認收取成功」仍未結案**：本次修復是否讓兩帳號能穩定走完全鏈路，需等下次真實排程（O3，目前RED）——若這次執行佇列本來就是空的（沒有需要拖曳的friend_click項目、或沒有遇到daily_get商店異常畫面），O3記為「未觸發，無法判定」，不代表修復失敗，也不代表總目標已達成。


### 裁示結果(2026-11-10)
- 使用者在第 2 輪回答「以積極處理方向來說該怎麼規劃」→ 沒有選不處理。做法見 todo-phase-b-round2-active-plan-20261110.md 對應家族段：先唯讀查事實（原始碼逾時出口＋10-30 以後 log），有近期證據才排進階段 C，沒有證據只記最後發生日，不新增機制。此項 待裁示 視為已裁示。

## 2026-12-15 /game-fix --all pokecard：12-14 排程輪逐帳號核對

| 帳號 | 特級任務 | 商店每日禮物 | 禮物盒 |
|---|---|---|---|
| account1 | 190532 DRv2End | **沒有截圖**（log 19:02:41 `daily_get done`） | 191551 MRDone：沒有可領取的道具 |
| account2 | 190059 DRv2End | 192912 DGDone：已兌換 | 192954 MRDone：沒有可領取的道具 |

- 缺口：實際領取路徑 `_claim_free_gift` 先 `BackTitle` 才到 DGDone 拍照點，永遠拍不到。已在 `BackTitle` 前補 `CapturePic DGDone`（PokeCard.py，未實跑）。
- 結案條件：下一輪排程兩帳號各有 DGDone＋MRDone 截圖、內容顯示已兌換／已領完。
- simply-1（daily_get 補拍 DGDone，2026-12-15）| yes | deviation: （空）
