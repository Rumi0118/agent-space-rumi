# dispositions.md（O1／O2／O3 全部 finding 的處置；2026-11-01 依 QA 不核准整段重做）

依據：Contract C1／R1／R4（逐字題幹與答案見 `rulings.md`）。處置只有三種：fix、accept（接受現狀；不改）、defer（擱置；附下一步診斷）。
成因三件套（O5a 凍結定義）＝同一時間點的 (1)一張截圖 (2)一行 log (3)一個可被證偽的預測；三者齊備才可選 fix，缺任一則依 R4 只能 defer／accept。
本檔 §1.1–§1.3 是這次重做的核心：逐一檢查每個 timeout finding 的 Stuck 截圖是否存在，並對存在者實際開圖、讀 log 行、寫預測、與 O4a 結果對照。

## 0. 彙總

- O1：19 列 episodes 中 17 個 finding（2 列『一次完成』為非 finding）→ fix 1（O1-17）、defer 16（O1-01…O1-16）、accept 0。
- O2：58 條出口中 38 個 finding → fix 2（L1014、L1394）、accept 19、defer 17。
  - 原 22 個 finding 加上 16 條原標「不適用」但理由不在 Contract O2 封閉清單內者（13 條「呼叫者指示」、3 條「本人擴充」）。這 16 條已改標依據「無」、可證明領完「否」，各附程式碼原文與 grep 證明（`exits.txt` 對應條目；見 §2 列表的「來源」欄），成為 finding，處置 accept（R4）；其中 L1014 與 955 另依 §1.2、§1.3 處置。
  - 仍標「不適用（非完成判定）」的 10 條，理由皆在封閉清單內（helper 回傳截圖／數值、timeout 早退的空 return、狀態賦值且同函式另有判定列）。
- O3：F1–F7 → 3 defer、4 accept（§3）。
- fix 的 3 筆（O1-17、O2 L1014、O2 L1394）屬同一組三件套（§1.2），修法由既有 `daily_reward_v2` 承接（R1「保留 v2 呼叫」）；本計畫不新增任何 diff；PokeCard.py 等既有 .py diff＝0；R2 不需要、未取得。
- 邊界案例（本人停手、待協調者裁示，不自行改碼）：O1-07（MRStuck 截圖存在）、O1-02／L955（DGWrong 截圖存在）。詳見 §1.3。

## 1.1 Stuck／Wrong／完成截圖存在表（對每個 timeout finding 逐一檢查）

檢查範圍：`<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\Detail\`（本機）與 `<NAS-SMB>\OldData\00 Old Game Log\Record\Detail\`（NAS）整個目錄，依檔名 `DGStuck`／`DRStuck`／`MRStuck`（以及 `DGWrong`）搜尋；時間窗為 O1 涵蓋的 10-30、10-31。檢查時間 2026-11-01（本機 10-30 的 PokeCard log 檔在重做途中已不在本機，改讀 NAS `<NAS-SMB>\OldData\00 Old Game Log\Record\` 的同名檔，兩邊大小與修改時間與先前相同：主 log 129436 B、Detail 456598 B）。

| timeout finding | 時間點 | 種類 | 檔案完整路徑 | 大小 | 結論 |
|---|---|---|---|---|---|
| O1-17／exits L1394 | 10-31 16:10:25 account1 | DRStuck | `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\Detail\161025_account1DRStuck.png`（本機） | 1771122 B | 存在 |
| 同上（NAS 副本） | | | `<NAS-SMB>\OldData\00 Old Game Log\Record\Detail\161025_account1DRStuck.png` | 不存在 | 本機有、NAS 無 |
| O1-07／exits L1410 | 10-30 16:42:50 account2 | MRStuck | `<NAS-SMB>\OldData\00 Old Game Log\Record\Detail\164250_account2MRStuck.png`（NAS） | 1491184 B | 存在 |
| 同上（本機） | | | `D:\…\Detail\164250_account2MRStuck.png` | 不存在 | 本機無（只在 NAS） |
| exits L1370（handle_daily_get timeout） | 無對應 O1 episode | DGStuck | 本機：不存在；NAS：不存在（兩邊整個 Detail 目錄 0 個檔名含 DGStuck） | — | 不存在 |

其他日期的 Stuck 檔（不在 O1 範圍內，不涉及任何 O1 finding）：NAS 有 `124919_account2DRStuck.png`（10-02）以及 MRStuck 8 張（10-01、10-08、10-07、10-23×3、10-26 等）；本檔不使用它們。

其他與 O1 finding 時間點相關的截圖（非 Stuck，但同樣逐一檢查）：

| finding | 種類 | 檔案完整路徑 | 大小 |
|---|---|---|---|
| O1-02／exits L955 | DGWrong（10-30 16:17:53 account1） | `<NAS-SMB>\OldData\00 Old Game Log\Record\Detail\161753_account1DGWrong.png` | 1762495 B（本機：不存在） |
| O1-04 | DRClaim（16:22:17 account1） | `<NAS-SMB>\OldData\00 Old Game Log\Record\Detail\162217_account1DRClaim.png` | 1465064 B |
| O1-05 | MRDone（16:24:04 account1） | `<NAS-SMB>\OldData\00 Old Game Log\Record\Detail\162404_account1MRDone.png` | 1627700 B |
| O1-06 | DRClaim（16:28:34 account2） | `<NAS-SMB>\OldData\00 Old Game Log\Record\Detail\162834_account2DRClaim.png` | 1564276 B |
| O1-08 | DGDone（10-30 sess2 10:46:23 account1；NAS 檔日期標 10-31） | `<NAS-SMB>\OldData\00 Old Game Log\Record\Detail\104623_account1DGDone.png` | 1927577 B |
| O1-09 | DRClaim（10:49:00 account1） | `<NAS-SMB>\OldData\00 Old Game Log\Record\Detail\104900_account1DRClaim.png` | 1753920 B |
| O1-10 | DGDone（10:49:51 account2） | `<NAS-SMB>\OldData\00 Old Game Log\Record\Detail\104951_account2DGDone.png` | 1273890 B |
| O1-11 | DRClaim（10:50:50 account2） | `<NAS-SMB>\OldData\00 Old Game Log\Record\Detail\105050_account2DRClaim.png` | 1274354 B |
| O1-14 | DRClaim（10-31 15:58:51 account2） | `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\Detail\155851_account2DRClaim.png` | 2033106 B |
| O1-16 | MRDone（10-31 16:01:28 account2） | `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\Detail\160128_account2MRDone.png` | 1721656 B |
| O1-01、O1-03、O1-12、O1-13、O1-15 | 該時間點的截圖 | 本機與 NAS 皆找不到對應檔名 | 不存在 |

## 1.2 同時間點三件套逐項判定（O1-17／L1394；並列出其餘有 Stuck／Wrong 截圖者）

### O1-17（10-31 account1 daily_reward，16:01:29–16:10:25，33 tick，結尾 timeout->STATUS_EXIT）

(1) 截圖：`161025_account1DRStuck.png`（1771122 B）。本人於 2026-11-01 開檔逐項看到：整個桌面含兩個 MuMu 視窗。左視窗（account1）顯示任務面板，標題「必得1張★★卡牌擴充包任務」，列表可見「登入遊戲（第3天）2/3」「登入遊戲（第4天）2/4」，第5天列只露上緣，「已達成的任務：5」；右下「全部領取」鈕為灰色；底部分頁列有「每日」「必得★★卡牌擴…」「復刻掉落活動」。畫面沒有「已獲得所有報酬。」字樣。右視窗（account2）顯示「禮物盒」，內文「沒有可領取的道具。」，「全部領取」灰色。
(2) log 行（同一時間點，`<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\Detail\PokeCard_2026-10-31_Log.txt`，檔案由新到舊）：
- L6370 `16:10:25_account1 daily_reward timeout -> STATUS_EXIT`（與截圖檔名時間 161025 同一秒）
- L6377 `16:10:23_ClaimAllRewardTracks fail`
- L6378 `16:10:23_[pic_click][exist] Not Found: 1780843837230.png`
- L6379 `16:10:13_[pic_click][exist] Found: 1780563265646.png`（灰色全部領取）
- L6380 `16:10:12_[pic_click][exist] Found: 1789211972755.png`
- 同樣一串（run ClaimAllRewardTracks→Found 1789211972755→Found 1780563265646→Not Found 1780843837230→ClaimAllRewardTracks fail）在 16:01:29–16:10:25 之間重複出現 32 次（L6392–L6393、L6381–L6395 為其中兩次）。
- 程式位置：PokeCard.py L1007 點 1789211972755、L1008 點灰色全部領取 1780563265646、L1013 `pic_click("1780843837230.png", sec=10)`、L1014 `return False`；1780843837230.png 是「已獲得所有報酬。」樣板；timeout 截圖在 L1393（DRStuck）、離開在 L1394。
(3) 可被證偽的預測（本人於 2026-11-01 寫下，寫在比對 O4a 結果之前）：
- 預測 P1：任務面板停在「必得」類分頁、列為未達成（2/3、2/4）、全部領取為灰色的狀態下，舊 `_claim_all_reward_tracks` 的唯一完成判定（樣板 1780843837230.png「已獲得所有報酬。」）不會出現，函式每輪回 False，直到 timeout。
- 預測 P2（可證偽處）：同一類畫面狀態（必得分頁、未達成列、全部領取灰色）交給 `daily_reward_v2`，v2 應在有限時間內離開該帳號（不 timeout），log 不出現 `ClaimAllRewardTracks fail`，且結束狀態為 STATUS_MAIL_RECEIVE。若 v2 在該狀態下同樣 timeout 或 log 出現 `ClaimAllRewardTracks fail`，預測即被證偽。

與 O4a 結果對照（`o4\finding_map.md` §1、§2；O4a 在 2026-11-01 03:34:27–03:36:51）：
- O4a 的 account1 step3 截圖（`033500_account1DRv2p0s.png`）是「必得1張★★卡牌擴充包任務」分頁，可見「登入遊戲（第3天）2/3」「第4天 2/4」，全部領取鈕灰色；與 DRStuck 畫面為同一類狀態（已達成數字不同：5 對 6；數字不同本檔不解釋）。
- v2 結果：`03:35:17 DRv2 pass0 visited=6 claims=0 notdone=0`，`03:35:33 DRv2 end total_claims=0 final_ok=True`，`03:35:40 handler account1 status=mail_receive -> True`；account2 同樣結束於 STATUS_MAIL_RECEIVE。O4a 的 run log 沒有 `ClaimAllRewardTracks fail`。
- 對照結論：P2 沒有被證偽；P1 的前半（舊函式的完成判定樣板在該畫面不存在）與截圖相符（畫面沒有該字樣）。
- 誠實限制（不影響上述對照，但不可略）：(a) O4a 只有 1 次 run、2 個帳號，是一個樣本；(b) v2 的 `final_ok` 靠青綠像素代理，該代理未標定（U3）；「v2 沒 timeout」不等於「v2 的完成判定正確」；(c) 必得分頁第5天以下的列在兩張截圖中都看不到（F-O4-6）；(d) P1 只說明舊函式為何無出口的機制，並未說明為何 10-31 該日畫面停在這個分頁而沒有往下一個分頁走，這部分本檔不下結論。

判定：三件套成立（(1) 截圖存在且已開檔、(2) log 行同秒存在、(3) 預測已寫出且經 O4a 對照未被證偽）。O1-17 的 disposition 由 defer 改為 **fix**，修法由既有 `daily_reward_v2` 承接（R1「保留 v2 呼叫」，PokeCard.py:1399），本計畫不新增 diff。此判定使 O2 的 L1394（timeout 出口）與 L1014（舊函式失敗出口，即 L6377/L6378 所對應的程式位置）也列 fix（同一組三件套）。需要改碼才能落實的部分：無（呼叫點已是 v2）。

### 同表其餘有 Stuck／Wrong 截圖的 finding

- O1-07／L1410（10-30 account2 mail_receive，16:28:45–16:42:50，35 tick，timeout）：見 §1.3 邊界案例 B1。
- O1-02／L955（10-30 account1 daily_get，DGWrong 16:17:53）：見 §1.3 邊界案例 B2。
- O1-15（10-31 account1 daily_reward，15:56:19–16:00:34，8 tick，done 後同帳號再入同函式）：該時間窗沒有自己的截圖（§1.1 最後一列）；其後的 `161025_account1DRStuck.png` 屬 O1-17（16:10:25，與 O1-15 不同時間點）。(1) 缺，disposition＝defer（R4），理由為「該時間點截圖不存在」。
- O1-03（10-30 account2 daily_reward，16:18:18–16:22:29，8 tick）：截圖不存在，defer（R4）。
- L1370（handle_daily_get timeout）：DGStuck 本機 0 張、NAS 0 張；沒有對應的 O1 daily_get timeout episode；defer（R4），理由「截圖不存在」。

## 1.3 邊界案例（本人停手；需協調者裁示）

B1. O1-07／exits L1410（MRStuck 存在）。
- (1) 截圖：`<NAS-SMB>\OldData\00 Old Game Log\Record\Detail\164250_account2MRStuck.png`（1491184 B）。本人於 2026-11-01 開檔：左視窗（account1）顯示「禮物盒」，「沒有可領取的道具。」，全部領取灰色；右視窗（account2；視窗對應依 O4a 的設定，左＝account1、右＝account2）顯示「橫向滑動來開封」，下方為 Pokemon TCG Pocket「高級擴充包 MEGA」（B4b）包裹畫面。
- (2) log 行（NAS `<NAS-SMB>\OldData\00 Old Game Log\Record\PokeCard_2026-10-30_Log.txt` L1530 `16:42:50_account2 mail_receive timeout -> STATUS_EXIT`；Detail `…\Detail\PokeCard_2026-10-30_Log.txt` L3775 同行，L3782 `16:42:48_ClaimAllMail fail`、L3783 `Not Found: 1782815449048.png`）。與截圖同一秒。
- (3) 預測：可以寫出——「若 mail_receive 停在橫向滑動開封畫面，點擊式動作無法離開；在含此類包裹的信箱狀態下，只含點擊的 `mail_receive_v2` 仍 timeout，含滑動動作者結束於 STATUS_EXIT 以外的狀態」。item `todo-mail-receive-unswipeable-promo-pack.md`（2026-09-18）記載過同型畫面。
- 本人不能把它升為 fix 的理由（事實）：落實需要 `mail_receive_v2`（O5a）且需 R2（未取得），並且需要信箱含這種包裹的狀態——E2 六次試驗全為無可領項目（`mail_probe\trial_table.md`），該狀態在現況無法重現，預測目前無從檢驗；另 item 記載使用者原話認為 CRD 滑動開封困難。
- 目前處置：defer（R4），理由寫「(1)(2) 成立、(3) 預測可寫但本計畫內無法檢驗」。若協調者判定三件套成立，O1-07（與 O3 重列的 mail_receive finding）須改 fix，連帶 O5a／O5b 的 covers 集合不再為空。本人已停手，未改碼。

B2. O1-02／exits L955（DGWrong 存在）。
- (1) 截圖：`<NAS-SMB>\OldData\00 Old Game Log\Record\Detail\161753_account1DGWrong.png`（1762495 B）。本人開檔：左視窗（account1）顯示載入中的商店骨架（灰色佔位球、中央載入圈、下方「購買寶可金塊」鈕）；右視窗（account2）為大廳。
- (2) log 行：NAS `…\Detail\PokeCard_2026-10-30_Log.txt` L5418 `16:17:53_account1 daily_get shop stuck at wrong panel -> recover`；主 log L1962 同行；L5406 `16:18:06_EnterShopRedeemPanel fail`。
- (3) 預測與已有檢驗：PokeCard.py:951 以 `Pattern("1789823221157.png").similar(0.85)` 判定「商店卡在錯誤分頁」；預測「此樣板在正常商店兌換面板同樣達 0.85」。E2 gift 探針（`o6\o6_record.md` §2.1）實測正常面板得 0.993／0.992，預測成立。此檢驗說明該檢測沒有鑑別力，但並未證明 16:17:53 當下命中的是哪一種畫面（截圖是載入中骨架）。
- 本人不能升為 fix 的理由：落實需要改 PokeCard.py:951 附近（既有函式），需 R2，未取得；規範亦要求遇需改碼時停手回報。
- 目前處置：defer（R4）；請協調者裁示是否判三件套成立。

B3. 其餘 O1 finding 的截圖（完成截圖）：O1-04、05、06、08、09、10、11、14、16 各有完成截圖（§1.1 表）。這些 episode 的結尾為「多tick完成」，本檔未對這些截圖建立成因主張，沒有可寫的預測；本人沒有逐張檢視它們（只確認檔案存在與大小）。若協調者要求逐張判定三件套，需另行處理。

B4. 重做期間的事實：先前一次對 MRStuck 的重開曾被拒；本次已成功開檔（上列 B1）。先前第一次檢視的描述未留存於證據檔，無法重建，本檔只採用本次的描述。

## 1. O1：episodes（17 個 finding；來源 `episodes.csv`，disposition 欄已同步）

下一步診斷的三件套說明：DG＝商店「免費」鈕可見（今日禮物未領）的那天，同一時間點取 (1)點完 OK 後、BackTitle 前的商店截圖 (2)`daily_get done` log 行 (3)預測「領取成功時截圖含已兌換樣板 1780563047420.png（相似度≥0.80）」，截圖仍顯示「免費」而 log 已寫 done 才成立（升 fix 需 R2）。
DR＝任務面板有可領項目（全部領取鈕亮）的那天，同一時間點取 (1)該分頁截圖 (2)`DRv2 pass… step…` log 行（含 teal 數）(3)預測「領取後該分頁無待領列、teal<30」，log `final_ok=True` 而截圖仍有待領列才成立（需 R2）。
MR＝信箱首屏有可領項目（全部領取亮）的那天，同一時間點取 (1)首屏截圖 (2)mail_receive log 行 (3)預測「領取後清單變『沒有可領取的道具。』（樣板 1782816052356.png≥0.70）」，log 判完成而截圖仍有項目才成立（需 R2）。

| 編號 | 來源檔 | session | 帳號 | 函式 | 首tick–末tick | tick數 | 結尾 | 截圖現況 | 處置 | 理由與下一步 |
|---|---|---|---|---|---|---|---|---|---|---|
| O1-01 | 2026-10-30 | s1@14:12:09 | account2 | daily_get | 16:16:17–16:17:07 | 2 | 多tick完成 | 不存在（§1.1） | defer（R4） | 該時間點截圖不存在，(1) 缺。下一步：DG。 |
| O1-02 | 2026-10-30 | s1@14:12:09 | account1 | daily_get | 16:16:42–16:19:02 | 4 | 多tick完成 | DGWrong 161753 存在（NAS，1762495 B） | defer（R4）；邊界案例 B2 | (1)(2) 成立，(3) 部分成立（預測已由探針檢驗，但只證明檢測無鑑別力）；升 fix 需改 PokeCard.py:951 與 R2，已停手，待裁示。下一步：DG。 |
| O1-03 | 2026-10-30 | s1@14:12:09 | account2 | daily_reward | 16:18:18–16:22:29 | 8 | done後同帳號再入同函式 | 不存在（§1.1） | defer（R4） | 該時間點截圖不存在，(1) 缺。下一步：DR；另需 done 行之後同帳號再入同函式時 handler 閘門回傳值與 STATUS 賦值當下的 log（v2 有 `DRv2 end …` 行，舊函式沒有）。 |
| O1-04 | 2026-10-30 | s1@14:12:09 | account1 | daily_reward | 16:19:43–16:21:38 | 5 | 多tick完成 | DRClaim 162217 存在 | defer（R4） | 結尾為多tick完成；本檔未對該截圖建立成因主張，無可寫的預測（B3）。下一步：DR。 |
| O1-05 | 2026-10-30 | s1@14:12:09 | account1 | mail_receive | 16:22:51–16:23:30 | 2 | 多tick完成 | MRDone 162404 存在 | defer（R4） | 同 O1-04（B3）。下一步：MR。 |
| O1-06 | 2026-10-30 | s1@14:12:09 | account2 | daily_reward | 16:23:14–16:28:19 | 17 | 多tick完成 | DRClaim 162834 存在 | defer（R4） | 同 O1-04（B3）。下一步：DR。 |
| O1-07 | 2026-10-30 | s1@14:12:09 | account2 | mail_receive | 16:28:45–16:42:50 | 35 | timeout->STATUS_EXIT | MRStuck 164250 存在（NAS，1491184 B） | defer（R4）；邊界案例 B1 | (1)(2) 成立；(3) 預測可寫但需 `mail_receive_v2`＋R2 且信箱狀態現況不可重現，本計畫內無法檢驗；已停手，待裁示。下一步：MR。 |
| O1-08 | 2026-10-30 | s2@10:07:49 | account1 | daily_get | 10:44:55–10:46:23 | 2 | 多tick完成 | DGDone 104623 存在 | defer（R4） | 同 O1-04（B3）。下一步：DG。 |
| O1-09 | 2026-10-30 | s2@10:07:49 | account1 | daily_reward | 10:47:36–10:48:47 | 2 | 多tick完成 | DRClaim 104900 存在 | defer（R4） | 同 O1-04（B3）。下一步：DR。 |
| O1-10 | 2026-10-30 | s2@10:07:49 | account2 | daily_get | 10:49:09–10:49:50 | 2 | 多tick完成 | DGDone 104951 存在 | defer（R4） | 同 O1-04（B3）。下一步：DG。 |
| O1-11 | 2026-10-30 | s2@10:07:49 | account2 | daily_reward | 10:50:01–10:50:40 | 5 | 多tick完成 | DRClaim 105050 存在 | defer（R4） | 同 O1-04（B3）。下一步：DR。 |
| O1-12 | 2026-10-31 | s1@14:33:13 | account2 | daily_get | 15:54:43–15:55:34 | 2 | 多tick完成 | 不存在（§1.1） | defer（R4） | 該時間點截圖不存在，(1) 缺。下一步：DG。 |
| O1-13 | 2026-10-31 | s1@14:33:13 | account1 | daily_get | 15:55:08–15:55:54 | 2 | 多tick完成 | 不存在（§1.1） | defer（R4） | 該時間點截圖不存在，(1) 缺。下一步：DG。 |
| O1-14 | 2026-10-31 | s1@14:33:13 | account2 | daily_reward | 15:56:15–15:58:12 | 5 | 多tick完成 | DRClaim 155851 存在 | defer（R4） | 同 O1-04（B3）。下一步：DR。 |
| O1-15 | 2026-10-31 | s1@14:33:13 | account1 | daily_reward | 15:56:19–16:00:34 | 8 | done後同帳號再入同函式 | 不存在（§1.1；其後的 DRStuck 屬 O1-17） | defer（R4） | 該時間窗沒有自己的截圖，(1) 缺。下一步：DR；另需 done 行後同帳號再入同函式時的閘門回傳值與 STATUS 賦值當下 log。 |
| O1-16 | 2026-10-31 | s1@14:33:13 | account2 | mail_receive | 15:59:03–16:00:55 | 4 | 多tick完成 | MRDone 160128 存在 | defer（R4） | 同 O1-04（B3）。下一步：MR。 |
| O1-17 | 2026-10-31 | s1@14:33:13 | account1 | daily_reward | 16:01:29–16:10:25 | 33 | timeout->STATUS_EXIT | DRStuck 161025 存在（本機，1771122 B） | **fix**（由既有 `daily_reward_v2` 承接，R1 保留；無新 diff） | 三件套成立，判定見 §1.2。 |

## 2. O2：出口（38 個 finding；來源 `exits.txt`，disposition= 欄已同步）

欄位「來源」：exits.txt 條目編號；標「重標」者原為「不適用」且理由不在封閉清單，現改標依據「無」、可證明領完「否」，exits.txt 該條目含程式碼原文（行號＋原文）與 grep 證明（第一組 G 命中、第二組領取後畫面檢查 grep）。

| 行 | 來源 | 程式碼原文 | 依據 | 處置 | 說明與下一步 |
|---|---|---|---|---|---|
| L955 | [01] 重標 | `955:            return False` | 無 | defer（R4）；邊界案例 B2 | 商店卡在錯誤分頁時的失敗路徑 return False（已呼叫 BackTitle）。這行與 O1-02 的 DGWrong 同一個時間點，三件套 (3) 只部分成立，見 §1.3 B2。 |
| L956 | [02] 重標 | `956:        return common.pic_click("1778643797854.png", region=region)` | 無 | accept（R4） | 導覽動作回傳 pic_click 的結果；該步驟的完成判定在 972 的 check，不在此 return。 |
| L960 | [03] 重標 | `960:            return False` | 無 | accept（R4） | 失敗路徑 return False（找不到 1780569059301.png）；回傳未完成。 |
| L964 | [04] 重標 | `964:        if not (step2 and step3): return False` | 無 | accept（R4） | 失敗路徑 return False（step2／step3 任一失敗）；回傳未完成。 |
| L966 | [05] | `966:        common.write_log('daily_get done')` | 無 | defer（R4） | 寫 `daily_get done` 的條件僅為 step2 and step3 的 pic_click 成功，式內無領取後畫面檢查。下一步：DG（見 §1）。 |
| L967 | [06] | `967:        return True` | 無 | defer（R4） | 與 966 同一閘門。下一步同 966（同一組三件套）。 |
| L988 | [10] 重標 | `988:    return False` | 無 | accept（R4） | 失敗路徑 return False（flow_done 假且已兌換樣板 1780563047420.png 點擊失敗）；是 986 條件的否定側，回傳未完成；出口本身沒有領取後畫面檢查，前置條件 981–987 有（exits.txt 第二組 grep）。 |
| L998 | [11] | `998:            common.write_log('daily_reward done')` | 無 | accept（R4） | 舊 daily_reward() 內的導覽步驟；handler 自 1399 起不再呼叫它（R1 保留 v2，見 §2.1）。接受現狀、不改。 |
| L1001 | [12] | `1001:        return True  # 找不到不算失敗…` | 無 | accept（R4） | 同 998（舊函式、不在目前執行路徑）；無條件 `return True`，註解載明語意。 |
| L1005 | [13] 重標 | `1005:            return False` | 無 | accept（R4） | 舊 `_claim_all_reward_tracks` 失敗路徑（X 鈕 1778061107345.png 不存在）；回傳未完成。 |
| L1014 | [14] 重標 | `1014:            return False` | 無 | **fix**（既有 v2 承接；R1 保留；無新 diff） | 舊 `_claim_all_reward_tracks` 失敗路徑（1780843837230.png「已獲得所有報酬。」10 秒內沒點到）。即 §1.2 O1-17 log 中 `Not Found: 1780843837230.png`／`ClaimAllRewardTracks fail`（Detail L6378／L6377）的程式位置。出口本身沒有領取後畫面檢查；控制條件 1013 以該樣板為唯一完成判定。處置依 §1.2 三件套。 |
| L1023 | [17] | `1023:            "check": lambda: bool(region.exists("1778061107345.png", 0)) or bool(acc.get("daily_reward_claimed")),` | 旗標 | accept（R4） | 舊 daily_reward() 的旗標 check；不在目前執行路徑。 |
| L1028 | [18] | `1028:            "check": lambda: bool(acc.get("daily_reward_claimed")),` | 旗標 | accept（R4） | 同 1023。 |
| L1033 | [19] 重標 | `1033:        return False` | 無 | accept（R4） | 舊函式失敗路徑（run_flow 回假）；回傳未完成。 |
| L1035 | [20] | `1035:    return BackTitle(acc)` | 旗標 | accept（R4） | 舊函式 `return` 前的旗標閘門；不在目前執行路徑。 |
| L1037 | [21] 重標 | `1037:def daily_reward_v2(account_name, acc):` | 無 | accept（R4） | G5 命中：函式定義行，不是 return；Contract O2 封閉清單沒有「函式定義」，故標「無」。變更歷史見 §2.1。 |
| L1066 | [25] 重標 | `1066:                return` | 無 | accept（R4） | `to_left` 迴圈內無值 return（列表不再移動時離開）；導覽輔助，不是 timeout 早退，不在封閉清單。 |
| L1075 | [26] | `1075:            return (0, True)` | 像素代理 | defer（R4） | v2 claim_page 的點擊前 `n<30` 出口：在任何點擊前回 done=True，只用青綠像素代理（T 未標定，U3）。下一步：取得全部領取亮態樣本以標定 T，並取同時點截圖＋`DRv2 … step…` log；預測「亮態時 n≥30、暗態 n<30」。 |
| L1093 | [27] | `1093:        return (done, btn_teal() < 30)` | 像素代理 | defer（R4） | 領取點擊迴圈後的像素檢查；T 未標定。下一步同 1075。 |
| L1098 | [28] | `1098:            common.write_log('daily_reward done')` | 無 | defer（R4） | v2 導覽步驟的 `daily_reward done` 只依 OK 鈕 pic_click；之後由 1100 exists(X,25) 判面板開啟。下一步：OK 彈窗實際出現日的同時點截圖＋log。 |
| L1133 | [31] 重標 | `1133:            return False` | 無 | accept（R4） | v2 `_claim_tabs` 失敗路徑（X 鈕不存在）；回傳未完成。 |
| L1139 | [32] 重標 | `1139:            common.write_log("DRv2 pass%d visited=%d claims=%d notdone=%d" % (p, nv, claims, notdone))` | 無 | accept（R4） | G2 假命中（子字串 notdone；Contract O2 已知假命中，仍計入）；此行只寫 log，不做判定。 |
| L1141 | [33] | `1141:                final_ok = True` | 像素代理 | defer（R4） | `final_ok=True` 依 `claims==0 and notdone==0 and nv>=2`，notdone 來自像素代理。下一步同 1075。O4a 結果見 `o4\finding_map.md`。 |
| L1147 | [34] 重標 | `1147:            return False` | 無 | accept（R4） | v2 失敗路徑（final_ok 假）；回傳未完成。 |
| L1148 | [35] | `1148:        acc["daily_reward_claimed"] = True` | 像素代理 | defer（R4） | 旗標賦值的閘門為 final_ok（像素代理）。下一步同 1141。 |
| L1149 | [36] | `1149:        return True` | 像素代理 | defer（R4） | 與 1148 同閘門。下一步同 1141。 |
| L1154 | [37] | `1154:            "check": lambda: bool(region.exists("1778061107345.png", 0)) or bool(acc.get("daily_reward_claimed")),` | 旗標 | defer（R4） | v2 OpenRewardTrackPanel 的 check 為 `exists(X) or 旗標`。下一步：旗標為真但面板未領完的實例（同時點截圖＋`DRv2` log）。 |
| L1159 | [38] | `1159:            "check": lambda: bool(acc.get("daily_reward_claimed")),` | 旗標 | defer（R4） | v2 ClaimAllTabs 的 check 只看旗標。下一步同 1154。 |
| L1164 | [39] 重標 | `1164:        return False` | 無 | accept（R4） | v2 失敗路徑（run_flow 回假）；回傳未完成。 |
| L1165 | [40] | `1165:    return BackTitle(acc)` | 旗標 | defer（R4） | 回傳值只反映回標題，取決於 1159 旗標。下一步同 1154。 |
| L1182 | [41] | `1182:            common.write_log('mail_receive done')` | 無 | defer（R4） | 寫 `mail_receive done` 的條件僅為 OK 鈕 pic_click；兩日 log 該行 0 次出現。下一步：MR；E2 六次試驗首屏皆無可領項目，無法重現。 |
| L1183 | [42] | `1183:        return True` | 無 | defer（R4） | FLOW action 無條件回傳（同 1182 路徑）。下一步同 1182。 |
| L1189 | [43] 重標 | `1189:            return False` | 無 | accept（R4） | 信箱失敗路徑（X 鈕不存在）；回傳未完成。 |
| L1193 | [45] 重標 | `1193:        return False` | 無 | accept（R4） | 信箱失敗路徑（樣板 1782816052356.png 沒點到，已點 X 鈕）；出口本身沒有領取後畫面檢查，前置條件 1190 有（成功側 1191 另列於 [44]）。 |
| L1370 | [49] | `1370:        acc["status"] = STATUS_EXIT` | 計時 | defer（R4） | handle_daily_get 計時離開（SECONDARY_TIMEOUT），非領取判定。DGStuck 本機 0 張、NAS 0 張（不存在，§1.1）；沒有 daily_get timeout 案例。 |
| L1394 | [52] | `1394:        acc["status"] = STATUS_EXIT` | 計時 | **fix**（既有 v2 承接；R1 保留；無新 diff） | handle_daily_reward 計時離開；O1-17 的 timeout 離開行，DRStuck 截圖存在（§1.1）。處置依 §1.2 三件套。此行本身仍是計時離開；修法承接者為 handler 1399 呼叫的 v2。 |
| L1399 | [54] | `1399:    if daily_reward_v2(account_name, acc):  # items/todo-daily-reward-rerun-20261031…` | 像素代理 | defer（R4）＋R1 | G5。使用者裁示 R1「保留 v2 呼叫」（逐字題幹見 `rulings.md`）。本次不碰 1399。原 finding 全文：「handle_daily_reward → daily_reward_v2 的呼叫點變更（1399）未取得使用者逐字許可（事實出處：items/todo-daily-reward-rerun-20261031 附加段）」；被呼叫端領取後判定為像素代理（1093／1141）。 |
| L1410 | [56] | `1410:        acc["status"] = STATUS_EXIT` | 計時 | defer（R4）；邊界案例 B1 | handle_mail_receive 計時離開；O1-07 的 timeout 離開行，MRStuck 存在於 NAS（§1.1）。(1)(2) 成立，(3) 預測可寫但本計畫內無法檢驗（§1.3 B1），待裁示。 |

計數核對：fix 2（1014、1394）＋accept 19（956、960、964、988、998、1001、1005、1023、1028、1033、1035、1037、1066、1133、1139、1147、1164、1189、1193）＋defer 17（955、966、967、1075、1093、1098、1141、1148、1149、1154、1159、1165、1182、1183、1370、1399、1410）＝38。

### 2.1 G5（L1399）專段

- 使用者裁示 R1（`rulings.md` 逐字）：「保留 v2 呼叫」。
- 原 finding 全文（exits.txt）：「handle_daily_reward → daily_reward_v2 的呼叫點變更（1399）未取得使用者逐字許可（事實出處：items/todo-daily-reward-rerun-20261031 附加段）」。
- 變更歷史（item 附加段）：2026-11-01 00:41 在 PokeCard.py 的 daily_reward() 與 mail_receive() 之間新增 daily_reward_v2()；00:50 把 handle_daily_reward 的呼叫由 daily_reward 改為 daily_reward_v2（1399 行）；item 載明此步驟未取得逐字許可，舊 daily_reward() 本體保留。
- 處置：defer（R4）＋R1 裁示（保留 v2）。本次 PokeCard.py 第 1399 行不動（diff＝0）。

## 3. O3：mail_probe findings F1–F7（來源 `mail_probe\trial_table.md` §5；本節未變動）

| # | 處置 | 事實 | 說明／下一步診斷 |
|---|---|---|---|
| F1 | defer（R4） | t1、t2、t6 的 `_pre` 清單區為空白；同三列的 `_panel` 與 `_pre` 檔案 hash 相同。 | 下一步：開信箱後等待 ≥10 s 再取首屏（或連續取 3 張）確認空白是否持續；需要一個同時有截圖（空白）＋log（panel_secs）＋預測（『再等 N 秒後清單出現』）的樣本才可成因化。 |
| F2 | accept（R4） | 腳本內 `pre` 量測在 `_pre` 截圖之後才執行，6 列 empty_match 全 True，與 F1 三列存檔截圖（空白）不一致。 | 接受：探針為一次性診斷腳本，缺陷已揭露；分類以存檔截圖＋離線 NCC 為準；不修（範圍外、R4）。 |
| F3 | accept（R4） | claim 探針相似度 0.5 在 t1、t2、t3、t6 比對到「領取紀錄」分頁並點擊（唯讀頁）。 | 接受：探針缺陷已揭露（unverified.md U5）；4 次點擊落在唯讀紀錄頁，未見遊戲狀態變更；不修（範圍外）。 |
| F4 | accept（R4） | t4、t5 的 claim 點擊落在灰色「全部領取」，30 秒內清單文字不變。 | 接受：與空信箱一致，無需處置。 |
| F5 | defer（R4） | 「全部領取」鈕在 t1、t2、t6 的 `_pre` 首屏沒有出現（空白），而 `pre` 量測當下已有 claim 比對分數。 | 下一步同 F1（需同時點截圖＋量測）。 |
| F6 | defer（R4） | `claim_teal` 於 6 列 pre 與 60 個 post 取樣皆為 0；沒有已知亮態，T 無法標定。 | 下一步：取得「全部領取」鈕亮態的實例（信箱或任務面板有可領項目時）才能標定 T；未標定前 T 一律「像素代理未標定」（unverified.md U3）。 |
| F7 | accept（R4） | 開信箱到面板出現 2.3–5.5 s；沒有超時（>10 s）。 | 接受：無異常，無需處置。 |
