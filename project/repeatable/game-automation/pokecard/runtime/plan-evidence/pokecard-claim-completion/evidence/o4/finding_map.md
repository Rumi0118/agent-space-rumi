# finding_map.md（O4a／O4b；E3–E5）

只陳述事實，不下因果結論。依據：Contract O4a（經 v2 跑 handle_daily_reward、取最後一個 pass 的逐步截圖＋DRv2End、逐張記錄）、C5（鎖）、C8／U3（青綠像素代理未標定）、R3、R4。

## 1. O4a 執行記錄

- 入口：`PokeCardTest.sikuli`（harness，未修改）→ `handle_daily_reward`（PokeCard.py:1399，保留 v2 呼叫＝R1）→ `daily_reward_v2`。PokeCard.py sha256 前後皆 `A14498D7B4F8B1CB18EBAE7D1268CBADA30FFA6327C77EBBFB374E0C6C723376`（diff＝0）。
- C5：run 前 java -r＝0、`RemoteRun_lock.txt` 不存在、無排隊者；log 行 `03:34:27 DRv2 waiting lock`→`03:34:28 lock created`→`03:36:51 lock deleted`→`lock released`。run 後 java -r＝0、lock 不存在、無排隊者。
- run 時間 03:34:27–03:36:51。log 摘錄：`o4a_log_excerpt.txt`。
- 兩帳號結果（log 原文）：
  - account1：`03:35:17 DRv2 pass0 visited=6 claims=0 notdone=0`；`03:35:33 DRv2 end total_claims=0 final_ok=True`；`03:35:40 handler account1 status=mail_receive -> True`；`DRv2 account1 -> True in 71s claimed=True`。
  - account2：`03:36:29 DRv2 pass0 visited=6 claims=0 notdone=0`；`03:36:45 DRv2 end total_claims=0 final_ok=True`；`03:36:51 handler account2 status=mail_receive -> True`；`DRv2 account2 -> True in 70s claimed=True`。
- 結束狀態：兩帳號皆 STATUS_MAIL_RECEIVE（預期的結束狀態）。沒有非預期結束狀態。
- 注意：log 的 `claimed=True` 與 `total_claims=0` 同時出現（log 原文並陳；本檔不解釋）。

### 1.1 截圖張數公式核對
公式：最後一個 pass 的 step log 行數 − (1 若最後一個 step 行為 seen=True 且 k≥3，即在 CapturePic 前 break；否則 0)；DRv2End 另計。

| 帳號 | step 行數 | 最後一行 seen=True 且 k≥3 | 預期步驟截圖數 | 實際檔數 | DRv2End | 相符 |
|---|---|---|---|---|---|---|
| account1 | 8（step0–7） | 是（step7 seen=True） | 8−1＝7 | 7（033447…033513） | 1（033533） | 是 |
| account2 | 8（step0–7） | 是（step7 seen=True） | 8−1＝7 | 7（033559…033625） | 1（033645） | 是 |

## 2. 逐張記錄（最後一個 pass＝pass0，唯一的 pass；16 張）

欄位：分頁名＝畫面實際顯示的分頁標題；可見列＝畫面可見的任務列；有可領項目＝畫面上是否有可按的「領取」列；「沒有可領取」字樣＝逐字是否出現；青綠像素數＝log `teal=` 值（DRv2End 無量測）；獨立欄＝「畫面上無任何待領取／達成列」（目視，與 teal 無關）。
圖檔為整個桌面（account1＝左視窗、account2＝右視窗）。檔名時間＝log 行時間。

### 2.1 account1

| # | 檔案（evidence\o4\） | log step | 分頁名（畫面） | 可見列 | 有可領項目 | 「沒有可領取」字樣 | 青綠像素數 | 畫面上無任何待領取／達成列 |
|---|---|---|---|---|---|---|---|---|
| 1 | 033447_account1DRv2p0s.png | step0 relx=117 seen=False | 無（面板空白，標題與分頁列皆空） | 0 | 無 | 無 | 0 | 是（畫面空白，無列可判） |
| 2 | 033452_account1DRv2p0s.png | step1 relx=304 seen=True | 無（同上，空白） | 0 | 無 | 無 | 0 | 是（畫面空白，無列可判） |
| 3 | 033456_account1DRv2p0s.png | step2 relx=460 seen=False | 任務一覽（標題；分頁列已顯示 一覽／每日／必得★★卡） | 0（清單區空白） | 無 | 無 | 0 | 是（清單區空白，無列可判） |
| 4 | 033500_account1DRv2p0s.png | step3 relx=428 seen=False | 必得1張★★卡牌擴充包任務 | 2（登入遊戲第3天 2/3；第4天 2/4），第5天列只露上緣 | 無 | 無（無此字樣） | 0 | 可見範圍內：是；全部領取鈕灰；第5天列以下未顯示（不可判） |
| 5 | 033504_account1DRv2p0s.png | step4 relx=428 seen=False | 復刻PROMO掉落活動2026任務 | 0（顯示「已達成所有任務」「已獲得所有報酬。」） | 無 | 無（出現的字樣是「已達成所有任務」） | 0 | 是；全部領取鈕灰 |
| 6 | 033508_account1DRv2p0s.png | step5 relx=428 seen=False | 復刻PROMO得卡挑戰活動2026任務 | 2＋1 露上緣（遊玩5次得卡挑戰 4/5；遊玩1次得卡挑戰 灰「已達成」；遊玩3次…上緣） | 無（未達成列為 4/5；灰「已達成」列不可按） | 無 | 0 | 可見範圍內：是；全部領取鈕灰；第3列以下未顯示（不可判） |
| 7 | 033513_account1DRv2p0s.png | step6 relx=428 seen=False | 特級任務 | 2＋1 露上緣（登入遊戲第1天；收藏11張草屬性的卡牌；收藏11張火屬性…上緣），兩列皆有鎖頭圖示＋灰「領取」鈕 | 有「領取」鈕但為鎖定外觀（需特級護照；「購買特級護照」鈕在畫面上） | 無 | 0 | 否：有（鎖定列，需特級護照）；全部領取鈕灰 |
| 8 | 033533_account1DRv2End.png | DRv2End（03:35:33） | 特級任務（同 #7） | 同 #7 | 同 #7 | 無 | 未量測 | 否：有（鎖定列，需特級護照）；分頁列已捲回左端（一覽／每日／必得★★卡） |

### 2.2 account2

| # | 檔案（evidence\o4\） | log step | 分頁名（畫面） | 可見列 | 有可領項目 | 「沒有可領取」字樣 | 青綠像素數 | 畫面上無任何待領取／達成列 |
|---|---|---|---|---|---|---|---|---|
| 9 | 033559_account2DRv2p0s.png | step0 relx=117 seen=False | 無（面板空白） | 0 | 無 | 無 | 0 | 是（空白，無列可判） |
| 10 | 033603_account2DRv2p0s.png | step1 relx=304 seen=True | 無（同上，空白） | 0 | 無 | 無 | 0 | 是（空白，無列可判） |
| 11 | 033608_account2DRv2p0s.png | step2 relx=460 seen=False | 任務一覽（標題；分頁列已顯示） | 0（清單區空白） | 無 | 無 | 0 | 是（清單區空白，無列可判） |
| 12 | 033612_account2DRv2p0s.png | step3 relx=428 seen=False | 必得1張★★卡牌擴充包任務 | 2（登入遊戲第3天 2/3；第4天 2/4），第5天列只露上緣；已達成的任務：7 | 無 | 無 | 0 | 可見範圍內：是；全部領取鈕灰；第5天列以下未顯示（不可判） |
| 13 | 033616_account2DRv2p0s.png | step4 relx=428 seen=False | 復刻PROMO掉落活動2026任務 | 0（「已達成所有任務」「已獲得所有報酬。」） | 無 | 無（出現的字樣是「已達成所有任務」） | 0 | 是；全部領取鈕灰 |
| 14 | 033620_account2DRv2p0s.png | step5 relx=428 seen=False | 復刻PROMO得卡挑戰活動2026任務 | 0（「已達成所有任務」「已獲得所有報酬。」） | 無 | 無（出現的字樣是「已達成所有任務」） | 0 | 是；全部領取鈕灰 |
| 15 | 033625_account2DRv2p0s.png | step6 relx=428 seen=False | 特級任務 | 2＋1 露上緣，鎖頭＋灰「領取」鈕（同 account1 #7） | 有「領取」鈕但為鎖定外觀（需特級護照） | 無 | 0 | 否：有（鎖定列，需特級護照）；全部領取鈕灰 |
| 16 | 033645_account2DRv2End.png | DRv2End（03:36:45） | 特級任務（同 #15） | 同 #15 | 同 #15 | 無 | 未量測 | 否：有（鎖定列，需特級護照）；分頁列已捲回左端 |

## 3. 補充：任務面板「一覽」「每日」分頁（O4a 的 14 張步驟圖沒有出現這兩分頁的清單內容）

補跑（唯讀）：`PokeCardProbeMail.sikuli` 的 `settle` 階段，run_id 20261101_033955，03:39:55–03:42:15。只開任務面板、點分頁、截圖，**沒有點任何領取鈕**。C5：run 前 java -r＝0、lock 不存在；run 後 java -r＝0、lock 不存在（`03:42:15 lock released`）、無排隊者；PokeCard.py sha 前後相同（`A14498D7…`）。面板開啟秒數：account1 9.5 s、account2 8.9 s。原始量測 `settle_raw.jsonl`（`teal_btn_rect`＝0，全部）。

| # | 檔案（evidence\o4\） | 分頁名（畫面） | 可見列／內容 | 有可領項目 | 「沒有可領取」字樣 | 青綠像素數 | 畫面上無任何待領取／達成列 |
|---|---|---|---|---|---|---|---|
| S1 | settle_account1_overview0.png | 任務一覽（等 25 s） | 推薦任務：必得1張★★卡牌擴充包任務 6/27；每日任務（CLEAR!）；復刻PROMO掉落活動2026（CLEAR!）；復刻PROMO得卡挑戰與特級任務卡片被截斷在畫面下緣 | 無 | 無 | 0 | 可見範圍內：是；下排兩張卡片只見上半（不可判） |
| S2 | settle_account1_daily.png | 每日任務（點 relx=304，等 15 s） | 「已獲得所有報酬。」「已達成今天的每日任務」；全部領取鈕灰 | 無 | 無（出現的字樣是「已達成今天的每日任務」） | 0 | 是 |
| S3 | settle_account1_overview1.png | 任務一覽（點 relx=117，等 15 s） | 同 S1（6/27；兩 CLEAR!；下排兩卡被截斷） | 無 | 無 | 0 | 可見範圍內：是；下排兩卡不可判 |
| S4 | settle_account2_overview0.png | 任務一覽（等 25 s） | 同 S1，但推薦任務為 7/27 | 無 | 無 | 0 | 可見範圍內：是；下排兩卡不可判 |
| S5 | settle_account2_daily.png | 每日任務 | 同 S2 | 無 | 無（同 S2 字樣） | 0 | 是 |
| S6 | settle_account2_overview1.png | 任務一覽 | 同 S4（每日任務倒數 10小時17分） | 無 | 無 | 0 | 可見範圍內：是；下排兩卡不可判 |
| S7 | settle_account1_lobby.png／settle_account2_lobby.png | 大廳（面板開啟前） | account2：右下「任務」圖示有紅色「!」徽章；account1：無 | 不適用 | 不適用 | 不適用 | 不適用 |

## 4. 事實彙總（finding；一律不下因果結論）

F-O4-1：兩帳號 pass0 的 step0、step1 兩張截圖面板空白（無標題、無分頁、無清單）；step1 log 為 `seen=True`；面板在 log `panel opened=True` 後 7 秒（03:34:40→03:34:47）與 8 秒（03:35:51→03:35:59）才有第一張步驟截圖。
F-O4-2：「一覽」「每日」兩個分頁的清單內容在 14 張步驟截圖中沒有出現一次；step2 圖已有「任務一覽」標題與分頁列，但清單區空白；step3 圖起才出現「必得…」分頁內容。log 的 step 序號與畫面顯示的分頁相差一格（step3 圖＝必得、step4 圖＝復刻掉落、step5 圖＝復刻得卡挑戰、step6 圖＝特級）；此偏移原因未查明，本檔不下結論。
F-O4-3：log `visited=6`，其中包含畫面空白的快照（step0、step1）；log 的 `visited` 數字與畫面實際可辨識的分頁數（必得、復刻掉落、復刻得卡挑戰、特級＝4）不相同。
F-O4-4：兩帳號最後一個 pass 沒有任何亮態「領取」或「全部領取」鈕；全部領取鈕在所有載入完成的分頁皆為灰色；青綠像素 log 全 0。青綠代理未標定（U3、`teal_calibration.md`；沒有亮態樣本），因此「teal＝0」不能單獨作為「無可領」的依據；本表的判斷以畫面目視為準。
F-O4-5：特級任務分頁兩列帶鎖頭圖示的「領取」鈕（需特級護照，畫面有「購買特級護照」鈕）；兩帳號相同。屬 O4a 所謂「有無法領取項目」的類別。
F-O4-6：必得分頁（account1 已達成 6、account2 已達成 7）、復刻得卡挑戰（account1）的清單只顯示最上面 2–3 列；後面的列在步驟截圖中不可見。
F-O4-7：account2 的大廳「任務」圖示有紅色「!」徽章。時間序（皆為截圖事實）：E2 面板 pre 的大廳（約 03:17，`o4\pre_account2_lobby.png`）沒有；gift 階段起點的大廳（約 03:32，`o6\gift_account2_lobby.png`）有；O4a 前（03:34:47，`033447_account1DRv2p0s.png` 右視窗）有；補跑（`settle_account2_lobby.png`）有。出現的時間落在 03:17–03:32 之間；該區間內對該帳號做過的操作：E2 面板 pre（03:17–03:19，只開面板與截圖，未點領取）；E2 信箱試驗在 03:12–03:16（早於 03:17 那張大廳圖）。因果不明、本檔不下結論。面板內「主題收藏」鈕右上角也有紅色「!」（account2 的 step2 起各圖、補跑各圖可見；account1 無）。徽章代表什麼未知；本次沒有點開。
F-O4-8：handler 回傳 `-> True claimed=True` 與 `total_claims=0` 同時出現於 log（兩帳號）。
F-O4-9：面板開啟耗時：O4a 內 log `unknown stage` → `panel opened=True` 為 11 秒（03:34:29→03:34:40；03:35:41→03:35:51）；補跑內 9.5 s、8.9 s。

## 5. O4a：覆蓋集合、O1-17 對照、逐項核對與判定（2026-11-01 整段重做）

### 5.1 範圍與覆蓋集合

範圍：O1 中函式為 daily_reward 且 disposition＝fix 的 finding。O1 共 8 個 daily_reward finding（O1-03、04、06、09、11、14、15、17；來源 `..\dispositions.md` §1）。重做後 disposition＝fix 的列：**1 列（O1-17）**；其餘 7 列為 defer（R4），各自理由見 `..\dispositions.md` §1（O1-03、O1-15 為「該時間點截圖不存在」；O1-04、06、09、11、14 為「完成截圖存在，無成因主張可預測」）。

| O1 編號 | 日期／session／帳號 | tick 區間 | tick數 | 結尾 | disposition | 該時間點 Stuck／完成截圖 |
|---|---|---|---|---|---|---|
| O1-03 | 10-30 s1 account2 | 16:18:18–16:22:29 | 8 | done後同帳號再入同函式 | defer（R4） | 不存在 |
| O1-04 | 10-30 s1 account1 | 16:19:43–16:21:38 | 5 | 多tick完成 | defer（R4） | DRClaim 162217 存在 |
| O1-06 | 10-30 s1 account2 | 16:23:14–16:28:19 | 17 | 多tick完成 | defer（R4） | DRClaim 162834 存在 |
| O1-09 | 10-30 s2 account1 | 10:47:36–10:48:47 | 2 | 多tick完成 | defer（R4） | DRClaim 104900 存在 |
| O1-11 | 10-30 s2 account2 | 10:50:01–10:50:40 | 5 | 多tick完成 | defer（R4） | DRClaim 105050 存在 |
| O1-14 | 10-31 s1 account2 | 15:56:15–15:58:12 | 5 | 多tick完成 | defer（R4） | DRClaim 155851 存在 |
| O1-15 | 10-31 s1 account1 | 15:56:19–16:00:34 | 8 | done後同帳號再入同函式 | defer（R4） | 不存在（其後的 DRStuck 屬 O1-17） |
| O1-17 | 10-31 s1 account1 | 16:01:29–16:10:25 | 33 | timeout->STATUS_EXIT | **fix**（既有 `daily_reward_v2`，R1 保留） | DRStuck 161025 存在（1771122 B） |

disposition＝fix 的列數：**1**。O4a 覆蓋集合＝{O1-17}。不寫新程式（PokeCard.py diff＝0）；承接者是 PokeCard.py:1399 已呼叫的 `daily_reward_v2`（R1）。

### 5.2 O1-17 對本次 O4a 證據的對應

三件套與預測 P1／P2 全文見 `..\dispositions.md` §1.2。對應：

| 項目 | O1-17（10-31 16:10:25，DRStuck） | 本次 O4a（11-01 03:34–03:36） |
|---|---|---|
| 畫面分頁 | 必得1張★★卡牌擴充包任務；登入遊戲第3天 2/3、第4天 2/4；第5天列露上緣；全部領取灰；已達成的任務：5 | account1 #4（`033500_account1DRv2p0s.png`）：同分頁、同兩列 2/3、2/4、第5天列露上緣、全部領取灰；已達成的任務：6（數字不同，本檔不解釋） |
| log | 舊函式反覆 `ClaimAllRewardTracks fail`／`Not Found: 1780843837230.png`，32 輪後 `daily_reward timeout -> STATUS_EXIT` | v2：`DRv2 pass0 visited=6 claims=0 notdone=0`、`DRv2 end total_claims=0 final_ok=True`、`handler account1 status=mail_receive -> True`；run log 無 `ClaimAllRewardTracks fail` |
| 預測 P2（v2 在同類畫面下有限時間內離開、不出現 `ClaimAllRewardTracks fail`、結束 STATUS_MAIL_RECEIVE） | — | 未被證偽（account1、account2 各 1 次，樣本數 2） |

限制（與 `..\dispositions.md` §1.2 相同）：樣本只有 1 次 run；v2 的 `final_ok` 靠未標定的青綠代理（U3）；必得分頁第5天以下列未見（F-O4-6）；這個對照不說明 10-31 當日畫面為何停在該分頁。

### 5.3 Contract O4a verification 逐項核對

| # | Contract 要求 | 本次證據 | 結果 |
|---|---|---|---|
| a | run log 節錄：時間連續，含 `PokeCardTest handler … status=mail_receive -> True` 兩帳號各一行 | `o4a_log_excerpt.txt`；兩帳號各一行（§1） | 滿足 |
| b | 最後 pass 的逐步截圖＋`DRv2End` 截圖 | account1 7＋1、account2 7＋1，共 16 張 | 滿足 |
| c | 截圖張數公式，差額逐一解釋 | §1.1：8−1＝7，兩帳號與實際檔數相同 | 滿足 |
| d | 每張截圖逐張開檔，依固定欄位記錄（分頁名、可見列數、是否有可按、是否有「沒有可領取」字樣、青綠像素數） | §2 共 16 列 | 滿足 |
| e | 獨立檢查欄「畫面上無任何待領取／達成列」與像素法並列；兩法不一致即 finding | §2 最後一欄；不一致者：#7、#8、#15、#16（像素 0，獨立欄「否：有鎖定列」）→ F-O4-5 | 滿足（不一致已記為 finding） |
| f | statement：兩帳號皆結束於 `STATUS_MAIL_RECEIVE` | 兩帳號皆是（§1） | 滿足 |
| g | statement：最後一個 pass 的**每個分頁**，畫面呈現「無可領取」（可見列中無「領取／達成」可按項目，或出現「沒有可領取」字樣） | §2 的 16 列：獨立欄 3 列為無條件「是」（#5、#13、#14）；6 列為面板空白／清單區空白（#1、#2、#3、#9、#10、#11），畫面上沒有任何分頁內容可判；3 列為「可見範圍內是，其下方列不可判」（#4、#6、#12）；4 列為特級分頁，有鎖定的「領取」鈕（#7、#8、#15、#16）。「一覽」「每日」兩分頁的清單在最後一個 pass 的任何一張圖都沒有出現（F-O4-2），只在另一次唯讀補跑（§3，不是最後一個 pass）看到 | **不滿足** |

### 5.4 判定

**O4a＝RED。** 理由：要件 g 不滿足——最後一個 pass 的 16 張圖中，只有 3 張（#5、#13、#14）能無條件判為「無可領取」，其餘不能達到 Contract statement 要求的程度（6 張空白、3 張只見上方列、4 張有鎖定的「領取」鈕、「一覽」「每日」未出現）。Contract 的 outcome 只有 GREEN／RED 兩態，沒有「有限制的 GREEN」條款；先前的「GREEN（有限制）」寫法作廢。要件 a–f 滿足；這些不改變 g 的結果。

不重跑：重做 O4a 需要新的 live run，依協調者指示（不開新 live run；遊戲視窗與 CRD 不動）本次不做。若之後同意再跑，腳本須在 finally（釋放鎖之前）呼叫 `ExitAPP(acc)` 與 `utility.CloseRemote()`。

先前在 §4 與 final_report 記錄的 F-O4-1…F-O4-9 事實不變；它們是 g 不滿足的來源。

## 6. O4b：N/A 判定（重做後重新檢視）

- 判準（Contract C8 兩法）：(a) 機器法：青綠像素代理＝0（兩帳號全部步驟）。但代理未標定（沒有亮態樣本，`teal_calibration.md`、U3），依 C8「T 視為未標定、不得用於 N/A」，本節不以像素數作為 N/A 的依據；機器法只採「樣板＋各分頁可見列無『領取／達成』」的部分。(b) 目視法：直接開 §2、§3 圖檔——所有已載入的分頁，可見範圍內沒有可按的「領取」；特級分頁為鎖定列（需特級護照）。
- E2 的面板 pre 截圖（`o4\pre_*`，03:17–03:19，早於 O4a 約 15 分鐘）：兩帳號已載入分頁的「全部領取」皆灰色、特級為鎖定列、一覽出現（account1 pre s3：兩個 CLEAR!），逐張目視記錄見 `teal_calibration.md` §3；當時亦無可領項目。
- 兩法一致結論：現況沒有可領項目（受限於 F-O4-6：「必得」「復刻得卡挑戰」兩分頁列表下方未見；「一覽」「每日」已於補跑中確認為 CLEAR!／已獲得所有報酬）。
- O1-17 重判為 fix 之後，本節維持原結論：O1-17 的畫面（必得分頁、2/3、2/4、全部領取灰）是「沒有可領取項目」的狀態，不是「有可領→領取→畫面清空」；該 fix 的領取路徑沒有被走過，O4b 仍是 N/A。
- N/A 成立條件：R3（逐字：「可以標未驗證（Recommended）」，`..\rulings.md`）✔；`..\unverified.md` 條目（U9、U3、U6、U20）✔；兩法一致 ✔（受 F-O4-6 限制）。R3 題幹沒有逐項點名 O4b／O5b／O6b，本計畫的適用為解讀（U20）。另有一種更嚴的 C8 讀法（T 未標定即 N/A 的機器法無法成立）會使本節 RED；本人採用「T 不用、其餘部分一致」的讀法，並在 U20 揭露，供協調者裁示。
- O4b 的「領取路徑」**未驗證**：本次沒有走過「可領→領取→畫面清空」；描述一律用「N/A-未驗證」，不得寫成已修好或完成領取驗證。

## 7. O4a 判定跑的事前登記（2026-11-01 13:57 寫入；寫在任何判定跑結果出現之前）

依據：QA 第三輪裁定（協調者轉達）。腳本：`<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\PokeCardProbeO4a.sikuli\PokeCardProbeO4a.py`（新檔；PokeCard.py、common.py、舊 probe 皆未改）。

### 7.1 參數與次數
- 判定跑只跑 1 次。參數固定：PREWARM=False、POSTWALK=True（自取得鎖起超過 25 分鐘就不再開始或繼續 POSTWALK，直接進收尾）、EXIT_STRICT=True。
- PREWARM=True 不作判定跑；若要補充跑，須使用者同意、使用另檔、並在檔名與紀錄標「補充，非判定」。
- 若 g 為 RED：如實回報 RED，不換參數重跑；另列 fix（需 R2，由使用者逐字許可才可改 PokeCard.py）與 defer 兩個選項。

### 7.2 證據角色
- g 的證據只來自 v2 自己在最後一個 pass 的逐步截圖與 `DRv2End` 截圖（經目視逐張判讀）。POSTWALK 的截圖不作為 g 的證據。
- POSTWALK 只有三種用途：（a）分頁清單（g 的分母）；（b）兩法（目視與青綠像素）不一致時的目視旁證；（c）O4b N/A 的補強。

### 7.3 逐張判讀規則（跑前固定）
- 空白、部分載入、錯位（畫面與 log 步驟對不上）的圖，一律不算「呈現無可領取」，記為 finding。
- 鎖定灰「領取」鈕（有鎖頭圖示、需特級護照）：欄位記為「有，灰／鎖定，不可按」，不併入「無」；並附判斷依據（鎖頭圖示、灰色鈕、購買特級護照鈕在畫面上，逐張寫明看到什麼）。
- POSTWALK 若看到可領項目，而 v2 最後一個 pass 判 claims==0：記為 finding。

### 7.4 揭露性偏離
- harness 差異：PokeCardTest.py 在 handle_daily_reward 之後寫 `PokeCardTest handler %s status=%s -> %s`；本次 harness 是不同的腳本，寫的是等價行 `ProbeO4a handler %s status=%s -> %s`（名稱不假冒 PokeCardTest）。比對 log 時，這兩個前綴是同一件事在不同 harness 的對應行。
- 重置：腳本在每個帳號呼叫 handle_daily_reward 之前，把 `acc["daily_reward_claimed"]` 重置為 False，並把 `acc["status"]` 設為 STATUS_DAILY_REWARD（與 PokeCardTest.py 相同的三行）。腳本會在 log 寫出重置前的值（`RESET` 行）。
- 大廳證明：PREWARM=False 時，每個帳號在 `V2 START` 之前各拍一張視窗大廳圖與一張整螢幕圖（`LOBBY_PROOF` 行）。

### 7.5 收尾判讀規則
- 關窗成敗看 `close_btn_after`（False 才算按鈕消失）與收尾時 `DetectWindows` 是否還列出帳號視窗，不只看 ExitAPP 的 RETURN。
- strict 用滿 5 次仍有關閉鈕，或 DetectWindows 仍列出帳號視窗：log 寫 `CLOSE_INCOMPLETE`（收尾未完成），runs.md 也如實寫「收尾未完成」，不寫「已關」。
- CloseRemote 之前會補一張整螢幕 CapturePic（檔名含 `ProbeO4aAfterExit`）作為 ExitAPP 之後的狀態證據。

### 7.6 執行前條件
- `RemoteRun_lock.txt` 不存在，且沒有他人的 java -r 在等鎖，才啟動。Semaphore wait 沒有逾時，鎖被持有時不啟動。
- 執行指令：`cd /d SKL` 然後 `cmd /c ".\runsikulix.cmd -r ..\PokeCardProbeO4a.sikuli"`。跑完回報 java -r 清單、鎖、等待者，並確認遠端沒有殘留 MuMu／CRD。

## 8. O4a 判定跑結果（run_id 20261101_143821；2026-11-01 14:38:21 啟動，15:06:08 釋放鎖）

只分析這一輪。使用者於 15:07:55 手動啟動的新一輪 PokeCard 的任何內容（log 行、Detail 截圖、java／鎖狀態）不採用。已核對：`rerun\20261101_143821_mainlog_slice.txt` 最後一行時間 15:05:31、`_detaillog_slice.txt` 最後一行 15:05:42，兩份都沒有 15:06:00 以後的行。揭露：收尾後我另做了三個唯讀動作（列 java 行程、讀 `RemoteRun_lock.txt` 的修改時間、在 Detail 目錄找檔名含 AfterExit 的檔）；只採用其中一個檔：`150559_ProbeO4aAfterEx.png`（修改時間 15:06:00，屬本輪，已複製為 `rerun\20261101_143821_150559_ProbeO4aAfterExit.png`）。其餘結果不寫入證據。

### 8.1 時間軸與 log 連續性
- 14:38:21 RUN_START（PREWARM=False、POSTWALK=True、EXIT_STRICT=True）；14:38:22 `lock acquired`（無等待）；14:38:26 `DetectWindows -> []`，呼叫 `EnterGame()`；14:56:19 `after EnterGame DetectWindows -> ['account1','account2']`（約 18 分鐘，account2 在其中重試過一次；詳細在 detail slice）；14:59:27 `ready=True`。
- account1：14:59:28 `LOBBY_PROOF anchor_present=True`、`RESET account1 daily_reward_claimed=False -> False ; status=idle -> STATUS_DAILY_REWARD`、`V2 START`；15:03:23 `DRv2 end total_claims=5 final_ok=True`；15:03:30 `ProbeO4a handler account1 status=mail_receive -> True`，`V2 END ... secs=241`。
- account2：15:03:31 `LOBBY_PROOF anchor_present=True`、`RESET account2 ...`、`V2 START`；15:05:42 `DRv2 end total_claims=1 final_ok=False`、`ClaimAllTabs fail`、`ProbeO4a handler account2 status=daily_reward -> False`，`V2 END ... secs=130`。
- POSTWALK：account1 在 15:03:30 判 `1508s since lock > cap 1500s` 而跳過；account2 在 15:05:42 判 `1640s ... > cap 1500s` 而跳過。`rerun_steps.jsonl` 沒有產生（POSTWALK 才會寫它）。
- 連續性：account1 V2 區間（14:59:28 至 15:03:30）每相鄰兩行最大間隔 23 秒（15:01:01 的 pass1 結束行到 15:01:24 的 pass2 step0 行）；其餘最大 18 秒（15:00:12 的領取等待 16 秒）。account2 V2 區間（15:03:31 至 15:05:42）最大間隔 8 秒。pass 與 pass 之間的間隔沒有 log 行，本檔只記數字，不解釋。
- handler 行：Contract 寫的是 `PokeCardTest handler ... status=mail_receive -> True` 兩帳號各一行；本次是不同 harness 的等價行 `ProbeO4a handler`（§7.4）。account1 符合（`-> True`）；account2 為 `status=daily_reward -> False`，不符合。
- 重置揭露：兩帳號 V2 START 前 `daily_reward_claimed` 都被重置為 False（log 的 RESET 行，重置前值亦為 False）。

### 8.2 截圖張數公式（Contract O4a：張數＝step 行數 −（1 若最後一步 seen=True 且 k>=3））
| 帳號／pass | step 行數 | 最後 step | 公式 | 實際逐步圖 | DRv2End |
|---|---|---|---|---|---|
| account1 pass4（visited=6 claims=0 notdone=0，即 Contract 的「最後一個 pass」） | 7（step0–step6） | step6 `seen=True`，k=6 | 7−1＝6 | 6（150239、150243、150247、150252、150257、150301） | 1（150322） |
| account2 pass4（visited=1；不是合格 pass） | 4（step0–step3） | step3 `seen=True`，k=3 | 4−1＝3 | 3（150522、150527、150532） | 1（150541） |
| account2 pass0（參考） | 5 | step4 `seen=True`，k=4 | 5−1＝4 | 4（150349、150353、150358、150408）另有 DRv2Claim 1 張（150403） | 無 |

三處公式與實際檔數都相同，無差額。account2 沒有任何 pass 滿足 `claims==0 且 notdone==0 且 visited>=2`（五個 pass：pass0 visited=2 claims=1；pass1 至 pass4 皆 visited=1），Contract 所指的「最後一個 pass」在 account2 不存在；下表把它實際跑的最後一個 pass（pass4）列出，供對照。時間對位：account1 圖內時鐘 15:02–15:03、account2 圖內時鐘 15:05，檔名時間與 log step 行同秒，6 張逐一對上 step0 至 step5 點的分頁（relx 117／304／460／428／428／428），沒有畫面落後一步的情形。

### 8.3 逐圖固定欄位表（目視；青綠欄是 log 的 teal 值，輔助用，不作判斷依據）
檔名前綴均為 `v2_capturepic\20261101_143821_`。

account1 pass4（最後一個合格 pass）：
| # | 檔 | step | 分頁 | 可見列數 | 是否仍有可按的領取／達成 | 「沒有可領取」字樣 | teal | 獨立欄：畫面上無任何待領取／達成列 | 判讀 |
|---|---|---|---|---|---|---|---|---|---|
| A1 | 150239_account1DRv2p4s | s0 | 一覽（任務一覽） | 磚 5：推薦任務 1（必得 9/27）、每日任務 CLEAR!、復刻PROMO掉落 CLEAR!、得卡挑戰與特級任務各被分頁列截掉下半 | 此畫面沒有領取鈕；可見磚無可按 | 無逐字；有兩個 CLEAR! | 0 | 可見範圍內是；下方兩磚被截，不可判 | 部分，不算無條件 |
| A2 | 150243_account1DRv2p4s | s1 | 每日 | 0 | 無；全部領取為灰 | 「已達成今天的每日任務」「已獲得所有報酬」（語意等價，非逐字） | 0 | 是 | 無可領取 |
| A3 | 150247_account1DRv2p4s | s2 | 必得1張★★卡牌擴充包任務 | 2 整列加 1 列上緣：登入遊戲第4天 3/4、第5天 3/5、第6天 | 可見列都是進度條未滿，無領取鈕；全部領取為灰 | 無 | 0 | 可見範圍內是；第6天以下沒有出現在圖內（清單未捲），不可判 | 部分，不算無條件（與 F-O4-6 同型） |
| A4 | 150252_account1DRv2p4s | s3 | 復刻掉落活動 | 0 | 無；全部領取為灰 | 「已達成所有任務」「已獲得所有報酬」 | 0 | 是 | 無可領取 |
| A5 | 150257_account1DRv2p4s | s4 | 復刻得卡挑戰 | 0 | 無；全部領取為灰 | 「已達成所有任務」「已獲得所有報酬」 | 0 | 是 | 無可領取 |
| A6 | 150301_account1DRv2p4s | s5 | 特級 | 2 整列加 1 列上緣：登入遊戲（第1天）、遊玩1次得卡挑戰、收集11張草屬性的卡牌 | 有，灰／鎖定，不可按。依據：每列都有鎖頭圖示、列內「領取」鈕為淡色低對比、全部領取為灰、畫面上方有「購買特級護照」鈕 | 無 | 0 | 否（有鎖定列） | 不併入「無」 |
| A7 | 150322_account1DRv2End | End | 特級（內容與 A6 相同；分頁列已被拖回最左：一覽／每日／必得…） | 同 A6 | 同 A6 | 無 | （無 teal 欄） | 否（有鎖定列） | End 圖顯示的是最後點的特級，不是一個「無可領取」畫面 |

account2 pass4（不是合格 pass；只列出實際畫面）：
| # | 檔 | step | 分頁 | 可見列數 | 是否仍有可按 | 字樣 | teal | 獨立欄 | 判讀 |
|---|---|---|---|---|---|---|---|---|---|
| B1 | 150522_account2DRv2p4s | s0（點一覽） | 不可判（沒有任務面板） | 0；account2 視窗的位置被另一個 MuMu 視窗（分頁 Android Device／Pokémon C…／Google Play；頁面「這項提示已失效」、<ACCOUNT-EMAIL>、「我知道了」鈕）蓋住；畫面左邊 account1 視窗在大廳 | 不可判 | 無 | 0 | 不可判 | 不是「呈現無可領取」，記為 finding |
| B2 | 150527_account2DRv2p4s | s1（點每日） | 同 B1 | 同 B1 | 同 B1 | 無 | 0 | 不可判 | 同 B1 |
| B3 | 150532_account2DRv2p4s | s2（點必得） | 同 B1 | 同 B1 | 同 B1 | 無 | 0 | 不可判 | 同 B1 |
| B4 | 150541_account2DRv2End | End | 同 B1 | 同 B1 | 同 B1 | 無 | — | 不可判 | 同 B1 |

account2 pass0 與 pass1 已逐張開啟的圖（時間序，供 8.6 的事實用）：150349（s0）account2 視窗只有空白面板與空的分頁列、左邊 account1 視窗在大廳；150353（s1）、150358（s2）同；150403（DRv2Claim）account2 位置已被標題「Android Device-1／Pokémon Card」的 MuMu 視窗蓋住，內容黑／灰；150408（pass0 最後一步）同位置換成「Android Device／Pokémon C…／Google Play」視窗，內容黑／灰；150420（pass1 s0）同。pass1 至 pass3 其餘各張未逐張開啟（檔案大小幾乎相同，約 1.43 MB），本檔不就那些圖下判讀。

### 8.4 g 判定（§7.3 事前規則；account1 有 §7.3 未登記的情形，見下）
- account1：**未決，採保守 RED**。pass4 的 6 個分頁中，每日、復刻掉落、復刻得卡挑戰 3 個是無條件「無可領取」（A2、A4、A5）。一覽（A1）與必得（A3）載入完成，但清單只拍到上半（捲動範圍受限，只見部分列），可見列沒有可按的領取／達成鈕，下方列不在圖內。特級（A6、A7）可見列的「領取」鈕為灰／鎖定（鎖頭圖示、需特級護照），不可按。
- 字面讀法：Contract 的文字是「可見列中無『領取／達成』可按項目」。照字面，A1、A3、A6、A7 都可以符合（可見列沒有可按項目；鎖定灰鈕不可按）；未見的下方列只是附註的限制。照字面讀，account1 的 g 不是明確 RED。
- 本檔對未登記情形（捲動範圍受限只見部分列、鎖定灰鈕）採較嚴解讀，這不是事前規則。§7.3 事前登記的是：空白、部分載入、錯位的圖不算「呈現無可領取」；鎖定灰鈕記為「有，灰／鎖定，不可按」，不併入「無」。A1、A3 是載入完成但清單沒有捲到底，不屬空白或部分載入；A6、A7 的鎖定灰鈕在 §7.3 只有記法，沒有寫它在 g 算過或不算過。上一輪 §5.3／§5.4 對同型圖的分類與此處的較嚴解讀相同，本檔只陳述，不拿它當依據。
- 這個未決不影響 O4a 的整體結果：account2 是明確 RED（下一條），O4a＝RED。
- account2：**RED（明確，不依賴上述解讀）**。沒有合格的最後 pass（五個 pass 中 pass1 至 pass4 的 visited 都是 1），pass4 的 3 張加 DRv2End 全部看不到 account2 的任務面板，v2 回 False，狀態停在 `daily_reward`。account2 是否有可領項目，本次無法驗證；不寫成「account2 無可領取」。
- 領取次數（與 g 判定分開記載）：account1 在 v2 實際領取 5 次（log `p0s2`、`p0s3`、`p1s0`、`p2s1`、`p3s0`，teal 約 945–953 降到 0、ok=True；F-R5），是對遊戲狀態的寫入。account2 的 log 記 `total_claims=1`（pass0 step2 之後的 claim click，F-R2），沒有任何一張圖顯示它領取前後的面板，這 1 次沒有圖佐證；本檔不把它當作已驗證的領取。
- POSTWALK 被時間上限跳過；g 沒有 POSTWALK 證據，也沒有拿它頂替（§7.2）。

### 8.5 Contract O4a verification 逐項（本輪）
| # | 要求 | 本輪證據 | 結果 |
|---|---|---|---|
| a | run log 節錄時間連續、handler 行兩帳號各一行（`status=mail_receive -> True`） | slice 與 rerun_log；account1 `ProbeO4a handler account1 status=mail_receive -> True`；account2 `ProbeO4a handler account2 status=daily_reward -> False`。**這兩行是 PokeCardProbeO4a 的等價行（§7.4），不是原 PokeCardTest 的輸出**；本輪沒有執行 PokeCardTest | 不滿足（account2）；account1 的 `-> True` 是等價行，不是原 handler 輸出 |
| b | 最後 pass 的逐步截圖加 DRv2End | account1 6＋1；account2 無合格 pass，有 3＋1（看不到面板） | account1 滿足；account2 不滿足 |
| c | 張數公式與差額 | 8.2；三處皆無差額 | 滿足 |
| d | 逐張固定欄位 | 8.3 共 11 列（A1–A7、B1–B4）加 pass0 與 pass1 的 6 張 | 滿足（account2 的欄位是「不可判」） |
| e | 獨立欄與像素法並列，不一致即 finding | A6、A7（teal 0，獨立欄「否」）、A1、A3（teal 0，獨立欄部分）；B1–B4（teal 0，獨立欄不可判） | 滿足（不一致已記為 F-R4、F-R3） |
| f | 兩帳號皆結束於 `STATUS_MAIL_RECEIVE` | account1 是；account2 否 | 不滿足 |
| g | 最後 pass 每分頁無可領取 | 8.4 | 不滿足：account2 明確 RED；account1 未決，採保守 RED |

**O4a＝RED（本輪）。** 依據是 account2（從未顯示任務面板，g 無從成立）；account1 的 g 未決，不影響這個結果。計畫不能宣告完成。不重跑、不換參數（§7.1）。C9／O7 的 manifest 字面差異另見 F-R8。

### 8.6 Finding 清單（三件套＝截圖＋log 行＋可否證預測；只有三件齊備才寫成因，否則只記事實）
- F-R1（account2 v2 回 False）：事實：`DRv2 pass1..pass4 visited=1`（step0 `seen=False`，step1 至 step3 `seen=True`），`final_ok=False`，`handler account2 status=daily_reward -> False`。截圖：B1–B4。可否證預測：未提出。三件套不齊備；不寫成因。
- F-R2（account2 的任務面板在逐步圖中只出現空白）：150349、150353、150358 為空白面板（空白圖，不算「呈現無可領取」）；150403 起 account2 位置被另一個 MuMu 視窗蓋住，之後每張都是。log 對位：pass0 step2 後 `p0s2 claim click teal 2814 -> 0 ok=True in 4s`（15:04:03），這個 claim 的那張圖（150403 DRv2Claim）看不到遊戲面板；account2 的 `total_claims=1` 沒有圖可以佐證。先前紀錄：本計畫 03:05 與 03:10 的 E2 第二次 run 也觀察到 MuMu 視窗被 Google Play 視窗蓋住（runs.md §15）。可否證預測：未提出。三件套不齊備；只記事實。
- F-R3（account2 無法用目視判斷 g）：B1–B4 全部不可判，與像素 teal 0 並列，不一致處即此 finding。
- F-R4（account1 g 的四張待解讀圖）：A1、A3 載入完成但清單只見上半（捲動範圍受限）；A6、A7 可見列的「領取」鈕為灰／鎖定。三件套：截圖有；log 有 `DRv2 pass4 visited=6 claims=0 notdone=0`、`final_ok=True`；預測不適用（這是判定規則的適用問題，不是成因）。g 的結論是「未決，採保守 RED」（8.4）；照字面讀，這四張可以符合 Contract 的「可見列中無可按項目」。與前一輪 F-O4-2、F-O4-5、F-O4-6 同型。
- F-R5（v2 在 account1 真實領取了 5 次）：log `p0s2`、`p0s3`、`p1s0`、`p2s1`、`p3s0` 各一次（teal 947／947／945／953／945 降到 0，ok=True）。這是對遊戲狀態的寫入，不是只讀。三件套不適用（事實記錄）。
- F-R6（POSTWALK 沒有執行）：兩帳號都因超過 25 分鐘上限（自取得鎖起）被跳過。EnterGame 約 18 分鐘，加 account1 V2 241 秒，account1 結束時已是 1508 秒。後果：沒有分頁清單（g 的分母只來自 v2 的 6 個分頁）、沒有 O4b 的補強、`rerun_steps.jsonl` 沒有產生。O4b 維持 §6 的 N/A-未驗證。
- F-R7（殘留視窗；成因未寫）：事實：`rerun\20261101_143821_150559_ProbeO4aAfterExit.png`（15:06:00，ExitAPP 兩帳號之後、CloseRemote 之前）account1 視窗已不在，圖上仍有一個 MuMu 視窗（前景分頁 Google Play），依 QA 第四輪判讀為 account2 視窗殘留。CloseRemote（15:06:01–15:06:08）之後沒有再拍整螢幕，其後狀態未驗證。證據只有這一張截圖：沒有 log 行直接指到這個視窗（log 的 `DetectWindows -> []` 與 `CLOSE_VERIFIED_BY_CHECKS` 只涵蓋帳號視窗與工具列樣板，見 8.7），也沒有可否證預測。三件套只有截圖一件；不寫成因。與 F-R2 的關係：B1 至 B4 與 pass0 後段圖中蓋住 account2 任務面板的視窗，分頁名稱與本圖相同（Android Device／Pokémon C…／Google Play）；這只是陳述兩處看到相同分頁名稱，本檔不就兩者是否為同一視窗、有無先後關係下判斷。
- F-R8（Contract 目標檔之外的新 harness；manifest 39 變 40）：事實：`PokeCardProbeO4a.sikuli\PokeCardProbeO4a.py`（sha256 `A9B71488D344CA2BED54DE98AE454C3653BFFBCD30AC845FF3DBA68C469C74C1`）是本輪新增的 harness，不在 Contract 列出的目標檔內。QA 第四輪處理時我唯讀重算（Get-FileHash 與路徑比對，沒有寫入任何檔）：Sikulix-new 下 *.py 現有 44 條；扣除 3 個 Contract 目標（PokeCard.py、PokeCardTest.py、PokeCardProbe.py）與先前已依 Contract 新增處理的 PokeCardProbeMail.py 後為 40 條；`manifest_before.txt` 是 39 條；多出的 1 條就是 PokeCardProbeO4a.py，其餘 39 條路徑與 hash 與 before 逐條相同（差異 0）。字面讀法：Contract 的 C9 與 O7 要求 manifest 0 差異，40 對 39 有 1 條差異，C9 與 O7 字面為 RED。這一點 QA 第三輪核可腳本時沒有發現（QA 第四輪指出）；我在設計與寫腳本時也沒有對照 Contract 的目標檔清單。處理：不把檔案移進 PokeCardTest.sikuli，不改 manifest。接受這個差異需要使用者明確裁示，或 Contract 修訂；在那之前，C9 與 O7 以字面 RED 記載。
- 這一輪沒有看到「POSTWALK 看到可領項目而 v2 判 claims==0」的情形（POSTWALK 未執行）。

### 8.7 收尾判讀（rerun_log.txt；QA 第四輪更正版，取代原稿）
- 經過（log）：15:05:45 `CLOSE_BEGIN`（鎖仍持有）。15:05:46 `ExitAPP(account1)` START `close_btn_before=True`；15:05:51 RETURN=True、`close_btn_after=False`。15:05:52 `ExitAPP(account2)` START `close_btn_before=False`；15:05:55 RETURN=False、`close_btn_after=False`。15:05:59 `DetectWindows -> []`。15:06:00 整螢幕 `ProbeO4aAfterExit` 已拍。15:06:01–15:06:08 `CloseRemote`：兩個樣板（`1753932378459-3.png`、`1753932378459-1.png`）從 True 變 False，log 判 `TEMPLATE_GONE`。15:06:08 `CLOSE_VERIFIED_BY_CHECKS`、`CLOSE_END`；鎖在 15:06:08 釋放。
- 收尾描述（取代原稿的「已關」類寫法）：**account1 視窗已關；account2 視窗在 AfterExit 圖仍殘留（前景分頁 Google Play），CloseRemote 之後狀態未驗證。**
- AfterExit 圖（15:06:00）目視：桌面圖示可見；左側沒有遊戲視窗；右側有一個 MuMu 視窗，三個分頁 Android Device／Pokémon C…／Google Play，前景為 Google Play 的「這項提示已失效」頁（<ACCOUNT-EMAIL>、「我知道了」鈕）。依 QA 第四輪的判讀，這是 account2 視窗殘留；單看這張圖，我無法確認該視窗屬於哪個帳號，只能確認它還在。harness 沒有在 `CloseRemote` 之後再拍整螢幕，CloseRemote 之後這個視窗是否還在，沒有證據。我之後沒有再去看螢幕（使用者的新一輪已在使用）。
- **`CLOSE_VERIFIED_BY_CHECKS` 不可採信。** 三項檢查各有缺口：（1）account2 的 `close_btn_before=False`，關閉鈕在 ExitAPP 之前就不存在；`close_btn_after=False` 是空過（vacuous pass），沒有檢查到任何東西。（2）`DetectWindows` 只偵測帳號視窗；`-> []` 只能說沒有帳號視窗被偵測到，不能說畫面上沒有其他 MuMu 視窗，它與 AfterExit 圖上殘留的視窗並存。（3）`CloseRemote` 樣板消失只證明遠端工具列不見了，不證明工具列之外的視窗已關。三項合起來，沒有任何一項檢查驗過「account2 視窗是否關了」。
- §7.5 規則的漏洞（事前登記的規則，本輪不改寫，只記漏洞）：§7.5 的 `CLOSE_INCOMPLETE` 條件是「strict 用滿 5 次仍有關閉鈕」或「DetectWindows 仍列出帳號視窗」。它沒有涵蓋「關閉鈕從頭就不存在」（`close_btn_before=False`）：這種情形下 ExitAPP 沒有東西可按，`close_btn_after=False` 自動成立，規則不會觸發 `CLOSE_INCOMPLETE`；它也沒有涵蓋非帳號視窗。本輪的結果是 log 寫 `CLOSE_VERIFIED_BY_CHECKS`、圖上仍有視窗，兩者並存。
- 結論：收尾驗證標準失效；本輪收尾不寫「已關」，只寫上面加粗的描述。殘留視窗記為 F-R7（8.6），不寫成因。

### 8.8 選項（O4a 為 RED）
- fix：需 R2，由使用者逐字許可才可改 PokeCard.py。範圍要先有 F-R1／F-R2 的成因三件套才能定；目前沒有，本檔不提出具體改法。
- defer：O4a 維持 RED，列入 `unverified.md`，final_report 寫「計畫不能宣告完成」，沿用 §5.4 的措辭。
- 使用者裁示（2026-11-01，經協調者轉述）：「擱置，如實以未完成結案」。據此：O4a 維持 RED，計畫不宣告完成，不重跑。
- 合法出口：（a）fix：需 R2（使用者逐字許可才可改 PokeCard.py），且先有成因的三件套（截圖＋log 行＋可否證預測）；目前沒有。（b）重跑：須新計畫，且收尾要先有可信的驗證標準（8.7）。（c）manifest：接受 F-R8 的 39 變 40 差異，需使用者明確裁示或 Contract 修訂；不移動檔案、不改 manifest。