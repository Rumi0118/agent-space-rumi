# sikulix-maintain-checklist 11 組逐組核對（2026-10-11）

對象：`PokeCard.py` `_claim_free_gift()` 新增 `if not (step2 and step3): return False`（Contract `plans/pokecard-dailyget-claim-gift-confirm-guard`）。
來源：`commands/sikulix-maintain-checklist.md` 群組 1／11 至 11／11（開檔逐組讀過觸發條件與一句話規則）。

| 群組 | 名稱 | 適用性 | 結論／理由 |
|---|---|---|---|
| 1 | Contract 修復的程式碼註解紀律 | 適用 | 程式碼只留一行指標註解 `# plans/pokecard-dailyget-claim-gift-confirm-guard（2026-10-11）：<摘要>`，摘要 13 字（≤15，O2 (7) 以腳本量測）；完整推導在 Contract。註解前一行為 `step3 = ...` 程式碼、後一行為 guard 程式碼（AGENT.md 規則 9a，O2 (6) 貼出前後文）。 |
| 2 | `detect_stage()` check-fallback 導致 FLOW 步驟被呼叫兩次 | 不適用 | 沒有調整任何 FLOW 步驟的等待時間或參數，`ClaimFreeDailyGift` 本來就有獨立 `check`（`1780563047420.png`），本次只改 action 函式 `_claim_free_gift` 的回傳條件，不新增也不移除 `check`。 |
| 3 | 精準度優先於延長 timeout | 適用 | 本次不是延長任何 timeout：step2／step3 的 `sec=10` 維持原值，只讓失敗結果不再被忽略。F3（step2 樣板疑似比對到商店本身）屬「精準度」問題，依本規則先記錄、defer 給使用者裁示是否重抓樣板，不用拉長 timeout 掩蓋。 |
| 4 | 預期出現用 `pic_click(method="find")`，不確定用裸 `region.exists()` | 不適用 | 沒有新增或修改任何 `check`／`action` 內的「確認某圖存在」檢查點；`DGDone` 零等待 `region.exists` 為既有寫法，F5 只記錄、不修改。 |
| 5 | 多個同時症狀分開記錄，不編成單一因果故事 | 適用 | 本次兩個同時間窗症狀（17:13–17:14 step1「免費」鈕 Not Found；17:15 step3 Failed 仍記 done）在 item 分節獨立記錄，不假設同因；O5 分類器將 step1 失敗（R2）與假完成（R4）分開計。`todo-dailyget-blank-screen-app-reload.md` 是不同症狀（loading skeleton 空白畫面），本次不修改、不加指標：它的成因與修法不在 `_claim_free_gift` 內，沒有證據顯示與本次症狀相關，硬連結只會製造因果故事。 |
| 6 | 跨程式碼庫 commit 用 HEAD 快照隔離處理未 commit WIP | 適用，但本次不 commit 遊戲 repo | `PokeCard.py` 工作區含使用者未 commit WIP（`git diff --stat HEAD` 87+／81−，見 `O2_precheck.txt`），本次改動 2 行不隔離 commit、遊戲 repo 不 commit，改動落在工作區留待使用者處置。workflow-backup 端共用 index 含其他 session 變更，依 Contract「commit 邊界」只 stage 明確路徑並對混有他人 hunk 的檔案隔離本次 hunk。 |
| 7 | 使用者給的程式碼範例，先查是不是真實出處 | 不適用 | 本次沒有使用者提供的程式碼範例。 |
| 8 | 「簡化寫法」跟「減少 FLOW state 數量」是兩件事 | 不適用 | 沒有簡化寫法、沒有改 FLOW step 數量或合併頁面。 |
| 9 | Pattern 1「成功後單次確認閘」 | 適用，但本次不是確認閘重試 | 該 Pattern 處理「成功後只做一次確認就放行」，修法是有界重試（如 `handle_daily_get()` BackTitle 有界重試，commit `2253264`）。本次不同：沒有新增重試次數或迴圈，而是讓 `_claim_free_gift` 在確認步驟失敗時回 False，交給 `handle_daily_get` 既有的逐 tick 重試與 `SECONDARY_TIMEOUT`；與既有 `handle_daily_get` BackTitle 有界重試互不重疊（那個管 `daily_get` 成功之後的 BackTitle，本次管成功之前的確認）。 |
| 10 | 觀察——跨帳號長呼叫佔用單執行緒主迴圈 | 適用，評為弱 | 失敗 tick 比修前最長多出 step2＋step3＋外層「已兌換」`pic_click` 各最多 10 秒（約 30 秒）佔用主迴圈，期間另一帳號等待；本次無可靠自動判準衡量其影響，只在 Contract F4 記錄，不為此新增機制。 |
| 11 | Pattern 2：`method="find"` 誤套進多 click 情境 | 不適用 | 沒有新增 `method="find"`；step2、step3 維持原本的 `method="wait"` 且各自點不同目標圖，未改成鏈式寫法。 |

統計：11 組已逐組核對；適用 6 組（1、3、5、6、9、10；其中 10 評為弱），不適用 5 組（2、4、7、8、11）。
