# todo-taskpanel-per-tab-completion-judgement-20261101 — 任務面板逐分頁「領完」判定（拆自 todo-daily-reward-rerun-20261031 的症狀 2）

> 姊妹 item（症狀 1，獨立記錄）：[done-taskpanel-slow-open-20261101.md](done-taskpanel-slow-open-20261101.md)
> 來源 item：[todo-daily-reward-rerun-20261031.md](todo-daily-reward-rerun-20261031.md)
> 證據：`plans/pokecard-claim-completion/evidence/`（`o4/finding_map.md`、`o4/teal_calibration.md`、`dispositions.md`、`unverified.md`、`o8/finding_item_map.md`）。

## 事實

使用者裁示（原 item 2026-10-31 23:35）：各分頁（每日／必得擴充包／復刻掉落／復刻得卡挑戰…）各自判斷領完，不共用單一判準（不只靠「已獲得所有報酬」彈窗，也不靠按鈕亮暗）；橫向分頁不固定，不能寫死清單。

現行程式（`daily_reward_v2`，PokeCard.py；呼叫點 1399 經使用者 R1 裁示「保留 v2 呼叫」）：
- 以「全部領取」鈕區域的青綠像素數（`r<100,g>140,b>130`）判斷可領／已領；`final_ok=True` 條件為 `claims==0 and notdone==0 and nv>=2`；`daily_reward_claimed` 旗標以 `final_ok` 為閘門（O2 L1075、L1093、L1141、L1148、L1149、L1159、L1165 皆 defer）。
- 青綠門檻 T **未標定**：目前所有取樣皆為暗態，沒有任何亮態樣本（`o4/teal_calibration.md`、unverified U3）。

本次 O4a（2026-11-01 03:34–03:36，經 handler → v2，PokeCard.py diff＝0）：
- 兩帳號：`pass0 visited=6 claims=0 notdone=0`、`DRv2 end total_claims=0 final_ok=True`、handler 回傳 True、結束狀態 STATUS_MAIL_RECEIVE。log 同時有 `claimed=True` 與 `total_claims=0`（F-O4-8，原文並陳）。
- 逐張畫面（14 張步驟圖＋2 張 DRv2End）目視：所有已載入分頁的「全部領取」皆灰，可見範圍內沒有可按的「領取」；特級任務分頁兩列帶鎖頭的「領取」（需特級護照，畫面有「購買特級護照」鈕，F-O4-5）。
- 唯讀補跑（settle）補到「一覽」「每日」：兩帳號「每日」顯示「已獲得所有報酬。」「已達成今天的每日任務」，「一覽」顯示兩個 CLEAR!。
- 14 張步驟圖沒有出現「一覽」「每日」清單內容；log 的 step 序號與畫面分頁差一格；`visited=6` 含兩張空白快照，畫面可辨識的分頁為 4 個（F-O4-2、F-O4-3；原因未查明）。
- 「必得」（account1 已達成 6、account2 已達成 7）與「復刻得卡挑戰」（account1）的清單只見最上 2–3 列，其下方列未見（F-O4-6）。
- account2 大廳「任務」圖示與面板內「主題收藏」鈕有紅色「!」徽章；account1 無。徽章在 03:17 大廳截圖沒有、03:32 起有（F-O4-7）。
- 處置（`dispositions.md`）：O1 daily_reward 共 8 個 finding（O1-03、04、06、09、11、14、15、17）中，O1-17（主 item 為原 item E）取得同時間點三件套（DRStuck 截圖、同秒 timeout log、預測 P2 經 O4a 對照未被證偽），處置 fix，由既有 `daily_reward_v2` 承接（R1，無新 diff）；其餘 7 個（O1-03、04、06、09、11、14、15）defer（R4；截圖不存在，或僅有完成截圖而無成因主張可預測）。
- O2 以本 item 為主 item 的 finding 共 12 筆：L1066、L1133、L1139、L1147、L1164 改標依據「無」成為 finding，accept（R4；原標「不適用」的理由不在 Contract 封閉清單）；L1075、L1093、L1141、L1148、L1149、L1159、L1165 defer（R4）。另 L1014、L1394（fix，與 O1-17 同一組三件套）、L1037（accept）、L1399（G5，defer＋R1）分屬 item E／C，本 item 僅參照。舊 `daily_reward()` 內 L998、L1001、L1005、L1023、L1028、L1033、L1035 accept，主 item 為 C（handler 自 1399 起不再呼叫舊函式）。

## 不能說
- 不能說領取路徑已驗證：本次畫面從頭到尾沒有可領項目，「可領→領取→畫面清空」在 PokeCard.py 版沒走過（O4b N/A，R3，unverified U9）。只有 DRv4（測試檔）版在 account2 觀察過 5 次真實領取。
- 不能說 `teal=0` 等於「無可領」（代理未標定）；本次的「無可領」以目視為準，且「必得」「復刻得卡挑戰」下方列未見。
- 不能說鎖定列（特級）是否可領、是否影響完成判定。
- 不能說紅色「!」徽章代表什麼、為何在 03:17–03:32 間出現（未點開）。
- 不能說 step／畫面差一格或 `visited=6` 計數的原因。
- 不能說正式排程已修好；v2 接進呼叫點後尚未被排程實際跑過一輪（含有東西可領的情況）。

## 待裁示
- G5（呼叫點 1399）：使用者已裁示 R1「保留 v2 呼叫」；本次未碰 1399。
- O4a 判 RED（重做後）：最後一個 pass 的 16 張圖不足以證明每個分頁皆「無可領取」（一覽／每日未出現、必得與復刻得卡挑戰下方列未見），見 `o4/finding_map.md` §5.4。
- 依 R4 擱置。要繼續需要：任務面板有亮態「全部領取」的那天，同一時間點的 (1) 分頁截圖 (2) `DRv2 pass… step…` log 行（含 teal 數）(3) 預測「領取後該分頁應無待領列、teal<30」，才可標定 T 並判斷 `final_ok`。
- 完成判準要涵蓋哪些畫面特徵、橫向分頁的做法：沿用 10-31 23:35 的使用者裁示，無新裁示。

## 裁示結果(2026-11-10,/game-fix --all pokecard)
- 使用者選「這輪不處理 (Recommended)」→ 標為「效率類、之後再說」並移出本輪;不改程式碼;待裁示標為已裁示(延後)。


## 已搬至（2026-12-05 領域規則掃描）

- agent/AGENT.md 規則 17

## 2026-12-15 結案（/game-fix --all pokecard）

先前缺的是亮態樣本與「可領→領取→清空」的 live；正式流程 log 已有（NAS `PokeCard_2026-12-05`～`12-13`）：
- 領取點擊 72 次：點前 teal 最小 926，成功 69 次、領完後 teal ≤1（門檻 30）；3 次 30 秒未清、下一下清掉。
- `DRv2 end` 19 輪：18 輪 `final_ok=True`；12-06 16:59 一輪 `False`（五趟各領到 1 筆、趟數用完），同任務立即重進，17:04:26 `total_claims=6 final_ok=True`。
- 12-14 兩帳號收尾截圖（`190532_account1DRv2End`、`190059_account2DRv2End`）：停在鎖住的特級分頁，「全部領取」灰。
- 逐分頁各自判斷、分頁不寫死清單：現行 `walk_pass` 即如此；裁示已在 [AGENT.md 規則 17](../agent/AGENT.md)。
- 程式未改。需護照的特級鎖定列不可領。
