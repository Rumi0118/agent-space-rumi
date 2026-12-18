# final_report.md — pokecard-claim-completion（Contract v3.2；未完成結案版）

記錄時間：2026-11-01 16:51（O4a 判定跑與 QA 第四輪更正後的未完成結案版）。語言：繁體中文。只陳述事實。這一版取代 13:30 的重做版（`baseline\final_report.md.before_rework` 仍是 04:10 的舊版）。

## 0. 置頂：未驗證清單與本次修改

**狀態：O4a RED，計畫不能宣告完成，依使用者裁示「擱置，如實以未完成結案」。本次修改 PokeCard.py 0 項。**

### 未驗證清單（O4a 判定跑後新增，最先列出；完整內容見 `unverified.md` U27–U33）

| # | 項目 | 狀態 |
|---|------|------|
| U27 | O4a 判定跑：account2 從未顯示任務面板 | 未驗證；本次無法驗證（不得寫成「無可領取」） |
| U28 | O4a 判定跑：account1 的 g | 未決；採保守 RED（較嚴解讀不是事前規則） |
| U29 | 殘留視窗 F-R7 | 未驗證（account2 視窗在 AfterExit 圖仍殘留；CloseRemote 之後未驗證） |
| U30 | manifest 差異：`PokeCardProbeO4a.py` 在 Contract 目標檔之外，39 變 40 | 未解決；C9 與 O7 字面 RED |
| U31 | 收尾驗證標準失效 | 已確定；`CLOSE_VERIFIED_BY_CHECKS` 不可採信 |
| U32 | 領取次數兩端分開 | account1 實領 5 次（事實）；account2 `total_claims=1` 無圖佐證（未驗證） |
| U33 | 判定跑的揭露 | POSTWALK 未執行、handler 為 ProbeO4a 等價行、RESET、使用者新一輪不採用 |

### 先前的未驗證清單（U1–U26；完整內容見 `unverified.md`，全表共 U1–U33）

| # | 項目 | 狀態 |
|---|------|------|
| U1 | 信箱探測 6 次試驗 | 已執行 6/6；「有可領項目」首屏 0 次，部分仍未驗證 |
| U2 | 任務面板 pre 截圖 | 已執行；有可領項目時的畫面沒有 |
| U3 | 青綠像素代理 T | 未標定（亮態樣本 0 筆） |
| U4 | 信箱現況是否有可領項目 | 6 次皆無；無法重現 10-30 型態 |
| U5 | 探針 live 行為 | 部分已驗證；有已知缺陷 |
| U6 | t1、t2、t6 首屏空白 | 未驗證 |
| U7 | **O6b** 商店每日禮物領取路徑 | N/A-未驗證（R3） |
| U8 | **O5b** 信箱領取路徑（合格 run 0／3） | N/A-未驗證（R3） |
| U9 | **O4b** 任務面板領取路徑 | N/A-未驗證（R3） |
| U10 | O4a 步驟圖與 log 序號對應、`visited=6` | 未驗證 |
| U11 | account2 紅色「!」徽章 | 未驗證 |
| U12 | 特級任務分頁鎖定列 | 未驗證 |
| U13 | O1／O2／O3 的處置（O1 17＝1 fix＋16 defer；O2 38＝2 fix＋19 accept＋17 defer；O3 3 defer＋4 accept） | 未解決；fix 不代表領取路徑已驗證 |
| U14 | 原標「不適用」的 16 條 | 已依 Contract 處置（改標依據「無」成為 finding，accept，R4）；不再待裁示 |
| U15 | 無 E0 的 MEMORY 前快照 | 偏離揭露 |
| U16 | 額外 2 次 live run 與探針編輯 | 偏離揭露 |
| U17 | py3 `compile()` 通過不等於 Jython 通過 | 限制揭露 |
| U18 | E2 探針缺陷 F2／F3 | 未修，accept |
| U19 | 舊 `manifest_after.txt`（42 條）與正式 C9 比對 | 揭露 |
| U20 | R3 題幹未逐項點名 O4b／O5b／O6b，本計畫為解讀 | 揭露（解讀）；另有更嚴讀法會使三者 RED |
| U21 | live run 結束沒有關閉自己開的遊戲視窗與 CRD 分頁 | 已確定的疏漏（見第 6 節） |
| U22 | O4a 為 RED | 未驗證；2026-11-01 判定跑後仍 RED（見 U27–U33），使用者裁示擱置 |
| U23 | O7 原判 GREEN（承載者 O4a 為 RED；依 QA 第二輪裁定） | 揭露；manifest 字面差異（U30）使 O7 字面 RED，待使用者裁示或 Contract 修訂 |
| U24 | 邊界案例 B1（O1-07）、B2（O1-02／L955） | 待協調者裁示，本計畫維持 defer |
| U25 | O1-17 timeout 行在主 log 的行號由 L2797 變為 L2955 | 原因未查明 |
| U26 | 10-30 PokeCard log 與截圖重做時只在 NAS | 揭露 |

另有 C7 範圍外項目：排程／真實主流程（含 timeout 路徑、`daily_reward_claimed` 旗標跨日）未驗證；驗證僅限測試 harness 與探針。

### 本次修改 PokeCard.py 0 項／fix 的承接

**本次修改 PokeCard.py 0 項。** 對 PokeCard.py、PokeCardTest.py、PokeCardProbe.py、libs\common.py 及任何既有 .py 的修改為 0（13:2x sha256 重驗相同、`fc /b` 無差異、行數 1617＝1617；O4a 判定跑後 PokeCard.py sha256 再核對仍為 `A14498D7…23376`）。新增的程式檔共 2 個：探針 `PokeCardProbeMail.sikuli\PokeCardProbeMail.py` 與 `PokeCardProbeO4a.sikuli\PokeCardProbeO4a.py`（後者在 Contract 目標檔之外，見 U30）。R2 不需要、未取得。

disposition＝fix 共 3 筆（O1-17、O2 L1014、O2 L1394），屬同一組三件套，由既有 `daily_reward_v2`（R1「保留 v2 呼叫」，PokeCard.py:1399）承接，**沒有新 diff**。fix 只代表處置，不代表領取路徑已驗證。

**這次真實的結論：現況無可領項目、成因無直接證據（O1-17 除外，其三件套只對到舊函式的完成判定樣板在該畫面沒有出現、v2 在同類畫面不 timeout；10-31 該日畫面為何停在該分頁不下結論）、已記錄並擱置。** 本報告沒有任何領取路徑的修復結論，也不宣稱使用者的問題已有解法。

**結論：O4a RED，計畫不能宣告完成，依使用者裁示「擱置，如實以未完成結案」。** O4a 判定跑（run_id 20261101_143821）兩帳號分開記載：account1 在 v2 實際領取 5 次（對遊戲狀態的寫入；log 每次 teal 由約 945–953 降到 0、ok=True），但最後 pass 的 g 未決、採保守 RED；account2 從未顯示任務面板（前景 Google Play 提示頁，成因未知，本次無法驗證，不是「無可領取」），log 的 `total_claims=1` 沒有任何圖佐證，v2 回 False。收尾：account1 視窗已關；account2 視窗在 AfterExit 圖仍殘留，CloseRemote 之後未驗證，log 的 `CLOSE_VERIFIED_BY_CHECKS` 不可採信。manifest 多出 `PokeCardProbeO4a.py`（39 變 40），C9 與 O7 字面為 RED；O7 原依 QA 第二輪判 GREEN，字面讀法改記 RED，待使用者裁示或 Contract 修訂。沒有任何領取路徑的修復結論。

## 1. Findings 與處置數量（重做後）

| 範圍 | 數量 | 處置 |
|---|---|---|
| O1 | 17 | 1 fix（O1-17）、16 defer、0 accept |
| O2 | 38 | 2 fix（L1014、L1394）、19 accept、17 defer |
| O3 | F1–F7 | 3 defer（F1、F5、F6）、4 accept（F2、F3、F4、F7） |

O2 由 22 增為 38：原標「不適用」的 16 條（13 條「呼叫者指示」、3 條「本人擴充」）理由不在 Contract O2 封閉清單內，已改標依據「無」、可證明領完「否」，成為 finding，處置 accept（R4）；其中 L955 另列邊界案例（defer），L1014 隨 O1-17 三件套為 fix。仍標「不適用」的 10 條理由皆在封閉清單內。O1 的 mail_receive 3 筆（O1-05、07、16）於 O3 重列，計一次。

O8 主 item 小計（`o8\finding_item_map.md`）：O1＝A 3、B 6、P 7、E 1；O2＝A 5、B 8、C 8、E 3、P 12、S 2；O3＝A 7。D 僅參照。

## 2. Defect 1：每個 timeout／Stuck／Wrong finding 的逐項表

Stuck 截圖存在性（完整路徑與大小見 `dispositions.md` §1.1）：

| finding | 截圖 | 存在 | 大小 |
|---|---|---|---|
| O1-17／L1394（10-31 16:10:25 account1） | DRStuck `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\Detail\161025_account1DRStuck.png` | 本機存在（NAS 副本不存在） | 1771122 B |
| O1-07／L1410（10-30 16:42:50 account2） | MRStuck `<NAS-SMB>\OldData\00 Old Game Log\Record\Detail\164250_account2MRStuck.png` | NAS 存在（本機不存在） | 1491184 B |
| L1370（handle_daily_get timeout） | DGStuck | 不存在（本機 0、NAS 0；兩邊 Detail 目錄 0 個檔名含 DGStuck） | — |
| O1-02／L955（10-30 16:17:53 account1，Wrong 類） | `<NAS-SMB>\OldData\00 Old Game Log\Record\Detail\161753_account1DGWrong.png` | NAS 存在 | 1762495 B |

三件套逐項（我自己開圖、讀 log、先寫預測再對照 O4a）：

| finding | (1) 截圖內容 | (2) 同時間 log 行 | (3) 預測與 O4a 對照 | 處置 |
|---|---|---|---|---|
| O1-17／L1014／L1394 | 左視窗（account1）任務面板「必得1張★★卡牌擴充包任務」，第3天 2/3、第4天 2/4，全部領取灰色，無「已獲得所有報酬。」字樣；右視窗禮物盒「沒有可領取的道具。」 | Detail L6370 `16:10:25_account1 daily_reward timeout -> STATUS_EXIT`（與檔名 161025 同一秒）；L6377 `ClaimAllRewardTracks fail`；L6378 `Not Found: 1780843837230.png`；同一串在 16:01:29–16:10:25 重複 32 次 | 先寫預測 P1（舊函式的唯一完成判定樣板不會出現）、P2（同類畫面交給 v2 不 timeout、不出現 ClaimAllRewardTracks fail、結束於 STATUS_MAIL_RECEIVE）。O4a account1 step3 為同類畫面，v2 結果 `claims=0 final_ok=True`、無 fail 行、兩帳號結束於 STATUS_MAIL_RECEIVE。P2 未被證偽；P1 前半與截圖相符 | **fix**（既有 v2 承接，R1，無新 diff） |
| O1-07／L1410 | 左視窗禮物盒「沒有可領取的道具。」；右視窗（account2）促銷包裹「橫向滑動來開封」 | NAS 主 log L1530、Detail L3775 `16:42:50_account2 mail_receive timeout -> STATUS_EXIT`；L3782 `ClaimAllMail fail` | 預測可寫（只含點擊的 mail_receive_v2 仍 timeout），但沒有 `mail_receive_v2`、需 R2、信箱狀態現況不可重現，無法對照 | **defer**；邊界案例 B1，交協調者 |
| O1-02／L955 | 左視窗載入中的商店骨架（灰色佔位球、載入圈、下方「購買寶可金塊」鈕） | NAS Detail L5418 `daily_get shop stuck at wrong panel -> recover`；L5406 `EnterShopRedeemPanel fail` | 預測「樣板 1789823221157.png 在正常面板同樣達 0.85」已由探針實測 0.993／0.992，成立；只證明檢測無鑑別力，不證明 16:17:53 命中的是哪種畫面 | **defer**；邊界案例 B2（升 fix 需改 PokeCard.py:951 與 R2），交協調者 |
| L1370 | DGStuck 不存在 | 無對應 O1 episode | 無法寫 | **defer**（截圖不存在） |

O1 全 17 筆的截圖現況與處置（逐筆見 `dispositions.md` §1）：

| 編號 | 截圖 | 處置 | 編號 | 截圖 | 處置 |
|---|---|---|---|---|---|
| O1-01 | 不存在 | defer | O1-10 | DGDone 存在 | defer |
| O1-02 | DGWrong 存在 | defer（B2） | O1-11 | DRClaim 存在 | defer |
| O1-03 | 不存在 | defer | O1-12 | 不存在 | defer |
| O1-04 | DRClaim 存在 | defer | O1-13 | 不存在 | defer |
| O1-05 | MRDone 存在 | defer | O1-14 | DRClaim 存在 | defer |
| O1-06 | DRClaim 存在 | defer | O1-15 | 不存在 | defer |
| O1-07 | MRStuck 存在 | defer（B1） | O1-16 | MRDone 存在 | defer |
| O1-08 | DGDone 存在 | defer | O1-17 | DRStuck 存在 | **fix** |
| O1-09 | DRClaim 存在 | defer | | | |

「完成截圖存在」的 defer 項（O1-04、05、06、08、09、10、11、14、16）只確認檔案存在與大小，沒有逐張檢視，也沒有成因主張可預測（`dispositions.md` §1.3 B3）。

## 3. 十三項 outcome 自評（只有 GREEN／RED）

| Outcome | 自評 | 證據路徑（均在 `plans/pokecard-claim-completion/evidence/` 下） | 備註與邊界 |
|---|---|---|---|
| O1 | GREEN | `episodes.csv`、`episodes_report.txt`、`dispositions.md` §1 | 17 筆皆有處置（1 fix、16 defer）；O1-17 的 fix 由既有 v2 承接 |
| O2 | GREEN | `exits.txt`、`exits_table.md`、`dispositions.md` §2 | 38 筆皆有處置（2 fix、19 accept、17 defer）；16 條重標各附程式原文與 grep 證明 |
| O3 | GREEN | `mail_probe\trial_table.md`、`mail_probe\trials_raw.jsonl`、`dispositions.md` §3 | 起始分類：空信箱 3、其他 3、有可領項目 0、有無法領取項目 0；探針缺陷 F2／F3 未修（U18） |
| O4a | **RED** | `o4\finding_map.md` §5、§8；`o4\rerun\`（rerun_log.txt、rerun_summary.jsonl、log slice、v2_capturepic 48 張、AfterExit 圖）；舊證據 `o4\o4a_log_excerpt.txt` | 2026-11-01 判定跑（run_id 20261101_143821）：account2 明確 RED（從未顯示任務面板，本次無法驗證，不是「無可領取」）；account1 的 g 未決、採保守 RED（較嚴解讀不是事前規則）；handler 行為 ProbeO4a 等價行，不是原 PokeCardTest 輸出；POSTWALK 未執行；收尾殘留視窗 F-R7。不重跑 |
| O4b | GREEN | `o4\finding_map.md` §6、`o4\teal_calibration.md`、`rulings.md`（R3）、`unverified.md` U9、U20 | 走 N/A 路徑，T 未使用；邊界：R3 題幹未逐項點名 O4b（U20），更嚴的 C8 讀法下此項為 RED。描述一律為 N/A-未驗證 |
| O5a | GREEN | `o5\o5_record.md` | covers 為空集合（沒有 mail_receive 的 fix finding；無 `mail_receive_v2`）；附空集合核對表 |
| O5b | GREEN | `o5\runs_table.md`、`rulings.md`（R3）、`unverified.md` U8、U20 | 走 N/A 路徑；合格 run 0／3；同 O4b 的邊界 |
| O6a | GREEN | `o6\o6_record.md` §1 | covers 為空集合（daily_get 的 finding 皆 defer／accept；無 daily_get_v2） |
| O6b | GREEN | `o6\o6_record.md` §2、§3、`o6\gift_raw.jsonl`、`unverified.md` U7、U20 | 走 N/A 路徑：兩帳號今日免費禮物已兌換（樣板 0.984／0.989＋目視）；同 O4b 的邊界 |
| O7 | **RED（字面；manifest 39 變 40，F-R8／U30；原依 QA 第二輪判 GREEN）** | `o7\o7_record.md`（§9）、`o7\sha256_after.txt`、`o7\compile_out.txt`、`o7\manifest_after_recomputed.txt` | Contract O7（L180–187）只要求 fix finding 有 O4／O5／O6 outcome 明確承接，不要求該 outcome 為 GREEN；QA 第二輪裁定判 GREEN（本人原自評 RED）。O2 的 fix finding（L1014、L1394）與 O1-17 的承載者是 O4a（O4a 為 RED，見上列）。fix 且 0 diff：以既有 v2 承接，「以 diff 為證」只剩承載者聲明。其餘檢查（diff 0、sha、C9、compile）成立（U23） |
| O8a | GREEN | `o8\finding_item_map.md` | O1 17、O2 38、O3 7 逐筆對到單一主 item，小計核對無誤 |
| O8b | GREEN | 6 個 item（A、B、C、E、P、S）追加／新增 2026-11-01 段（事實／不能說／待裁示）；D 追加參照段 | 原 item 已拆為 S、P 兩個獨立 item 並互連 |
| O8c | GREEN | `memory_compare.txt`、`causal_words.txt`、`STATE.md` 新列、`runtime\PROCESS_LOG.md` 新條目 | 本報告置頂為未驗證清單，並有「本次修改 PokeCard.py 0 項」；MEMORY 前後 25 對 25 差異 0；無 E0 前快照（U15） |

註：O4b／O5b／O6b 的 GREEN 僅依 C8 的 N/A 路徑成立，不代表領取路徑已實測。O4a 為 RED（2026-11-01 判定跑後仍 RED），沒有改標準。O7 原依 QA 第二輪裁定判 GREEN，因 manifest 字面差異（F-R8、U30）改記字面 RED，待使用者裁示或 Contract 修訂。**O4a RED，計畫不能宣告完成。**

## 4. Live run 與 C5

**文件重做階段 0 次 live run**（只做文件與證據重做）；沒有啟動 SikuliX、遊戲視窗或 CRD；沒有碰他人的 java 或 lock。之後另有 O4a 判定跑 1 次（下表末列）。重做期間所讀的 10-30 PokeCard log 與 10-30 截圖都來自 NAS（本機已不在，U26）。

原 E2–E5 期間的 live run（前次報告，未變）：

| Run | 時間 | 內容 |
|---|---|---|
| E2 探針（第一次） | 約 02:48 | 視窗不在，6 次試驗未跑 |
| E2 探針（第二次） | 約 02:54 起 | 協調者選 B（`LAUNCH_IF_MISSING=True`），6 次試驗全部跑完，加 task 階段 pre 截圖 |
| gift（O6） | 03:31:57–03:33:00 | 唯讀；商店兌換處截圖 |
| O4a | 03:34:27–03:36:51 | 既有 harness 經 handler 至 `daily_reward_v2` |
| settle（O4a 補） | 03:39:55–03:42:15 | 唯讀；補「一覽」「每日」畫面 |
| O4a 判定跑 | 2026-11-01 14:38:21–15:06:08（run_id 20261101_143821；協調者授權 1 次） | PokeCardProbeO4a.py 經 handler 至 `daily_reward_v2`；account1 實領 5 次；account2 面板未顯示；POSTWALK 未執行；收尾見 §0 |

每次 live run 前後皆確認 `java -r` 0 個、`RemoteRun_lock.txt` 不存在、無等待者（逐次記錄見 `runs.md` §20 與各 run 的 log）。O4a 判定跑的啟動條件（鎖不存在、java -r 0）見 `runs.md` §29–§30；啟動後使用者在 15:07:55 另行啟動的一輪不屬本計畫、未採用。

## 5. O7 完整性重驗（本次重做，13:2x 唯讀）

- sha256 重驗相同：PokeCard.py `A14498D7B4F8B1CB18EBAE7D1268CBADA30FFA6327C77EBBFB374E0C6C723376`、PokeCardTest.py `4845FD77…`、PokeCardProbe.py `68AFD751…`、libs\common.py `FD26317E…`。
- PokeCard.py：`fc /b` 對 baseline 無差異；1617 行＝1617 行。
- C9：非目標 .py 39 條 manifest 與 `manifest_before.txt` 差異 0（重算時 libs\common.py 在 manifest 內，hash 與 before 相同）。這是 13:2x 當時的重算，當時 Sikulix-new 內尚無 `PokeCardProbeO4a.py`；QA 第四輪後的唯讀重算為 40 條，見第 7 節第 15、18 項與 U30。
- MEMORY：25 檔前後 25，雜湊差異 0（顯示名稱格式不同，雜湊相同）；本次未寫 MEMORY。
- 唯讀機器狀態（13:26）：`RemoteRun_lock.txt` 不存在；有他人的 java -r 行程 4 個（Nikke 2、Ankulua 2），不是本人的，未處理。

## 6. Live run 視窗未關的揭露（引自 `runs.md` 最後一節，協調者追加）

事實（log／截圖）：
- 我方最後一輪 probe（run_id=20261101_033955，settle）03:42:15 釋放鎖，腳本結尾沒有 ExitAPP／CloseRemote。
- Nikke 04:06:10 開始等鎖、04:09:10 取得鎖開跑；04:11:23 EnterGame_StartGame 後到 04:25:12 BackTitleBreak 之間 log 無推進。
- `Detail\042512_BackTitleBreak.png`：Nikke 視窗（LOADING 約 78%）後方可見兩個 MuMu 視窗的標題列與工作列 MuMu 圖示。
- 04:27、04:35、04:44 三次 EnterGame RebootRemote；04:27 截圖後方已無 MuMu 視窗。

已確定的疏漏：live run 結束沒有關閉自己開的遊戲視窗與 CRD 分頁。

使用者裁示（2026-11-01，對話原文）：「MuMu 視窗『造成』Nikke 卡頓是肯定的事情」。這是使用者對自己環境的確定判斷，不是本計畫從 log／截圖推出的結論；本計畫的證據本身沒有同時刻三件組，GF2 後續問題未查證。

協調者在本次重做的規則：不再開新的 live run（SikuliX、遊戲視窗、CRD 都不動）；若之後使用者同意再跑，腳本必須在 finally（釋放鎖之前）呼叫 ExitAPP(acc) 與 utility.CloseRemote()。O4a 的 RED 重做屬於需要 live run 的部分，依此規則停在 RED。

之後協調者授權 O4a 判定跑 1 次（run_id 20261101_143821），腳本在收尾呼叫 ExitAPP 與 CloseRemote；收尾結果見 §0（account2 視窗殘留，F-R7；`CLOSE_VERIFIED_BY_CHECKS` 不可採信）。

## 7. 偏離與限制清單（如實揭露）

1. 沒有 E0 的 MEMORY 前快照；`memory_before.txt` 取自 E3 開始（U15）。
2. 為補 O6／O4a 的畫面，在探針新增 gift、settle 兩個唯讀階段，並多跑 2 次 live run（U16）；皆未點任何領取鈕。
3. 探針缺陷 F2、F3 未修，accept（U18）。
4. O4a：RED（U22）；step／畫面差一格、`visited=6` 含空白快照，原因未查明（U10）；「必得」與「復刻得卡挑戰」下方列未見（F-O4-6）。
5. 青綠像素代理 T 未標定（U3）。
6. compile() 為 Blender Python 3.11.7；PokeCardProbe.py 帶 BOM，首次以 utf-8 解碼出現假失敗，改 utf-8-sig 後通過（U17）。`compile_out.txt` 原有的 `lines=` 欄位（1580／383）無法重現，已刪除；以 LF 計的真實行數為 PokeCard.py 1617、PokeCardProbeMail.py 394，舊的 1618 來自 `split('\n')` 多出的尾端空元素。
7. 舊 `manifest_after.txt`（42 條）與正式比對的 39 條不同（U19）。
8. 原 item E 為 BOM 加混合行尾（基線 11 行 CRLF），追加的段落維持 CRLF。
9. R3 題幹未逐項點名 O4b／O5b／O6b，本計畫為解讀（U20）；更嚴的 C8 讀法下三者為 RED。
10. exits.txt 的 [01] L955 原標「不適用」，重標依據「無」後處置為 defer（邊界案例 B2）；exits.txt 的 Counts 區塊為程式計算（accept 19、defer 17、fix 2）。改前副本在 `baseline\exits.txt.before_rework`。
11. 重做期間新增的工作腳本放在 scratchpad（`relabel_exits.py`、行數核對腳本），不屬證據目錄。
12. `runs.md` §25 列出本次重做的所有寫入目標。
13. O4a 判定跑（run_id 20261101_143821）：account2 任務面板從未顯示（U27）；account1 的 g 未決，採保守 RED（U28）；兩帳號的領取次數分開記載（U32）。
14. 殘留視窗 F-R7（U29）與收尾驗證標準失效（U31）：log 的 `CLOSE_VERIFIED_BY_CHECKS` 不可採信。
15. manifest：`PokeCardProbeO4a.py` 在 Contract 目標檔之外，39 變 40，C9 與 O7 字面 RED（U30）。QA 第三輪核可腳本時未發現，我設計時也沒有對照目標檔清單。
16. 判定跑的 harness 差異：handler 行為 `ProbeO4a handler` 等價行，不是原 PokeCardTest 輸出；V2 START 前有 RESET；POSTWALK 被 25 分鐘上限跳過（U33）。
17. 使用者 15:07:55 的新一輪不屬本輪，內容不採用；收尾後我做過唯讀的 java 行程列表、鎖檔修改時間查詢、Detail 目錄檔案時間搜尋，只採用 15:06:00 的 AfterExit 圖。
18. QA 第四輪處理時，為 F-R8 唯讀重算 manifest（Get-FileHash 與路徑比對），沒有寫入任何 .py 或 manifest；PokeCard.py sha256 重驗仍為 `A14498D7…23376`。

## 8. 需要協調者／使用者裁示（以及已有的裁示）

- 已有裁示：使用者（2026-11-01，經協調者轉述）「擱置，如實以未完成結案」。O4a 維持 RED；不重跑；計畫不宣告完成。
- 合法出口：（a）fix：需 R2（使用者逐字許可才可改 PokeCard.py）＋成因的三件套（截圖＋log 行＋可否證預測）；目前沒有。（b）重跑：須新計畫，且收尾要先有可信的驗證標準（U31）。（c）manifest：接受 `PokeCardProbeO4a.py` 帶來的 39 變 40 差異，需使用者明確裁示或 Contract 修訂（U30）；不移動檔案、不改 manifest。
- 仍待裁示：account1 g 對「清單只見上半」與「鎖定灰鈕」的定義（U28）；邊界案例 B1（O1-07）與 B2（O1-02／L955）（U24）；U20 的 R3 解讀。
- 先前的「是否同意再跑 live run」已由上列「擱置」取代。