# unverified.md -- 未驗證清單（C8）

2026-11-01 O4a 判定跑（run_id 20261101_143821）後更新：新增 U27–U33 並置頂；使用者裁示「擱置，如實以未完成結案」。E5 定稿後依 QA 不核准（2026-11-01）整段重做：U13、U14 重寫，U20–U26 新增。這份清單只列「事實上尚未驗證」的項目，不代表任何項目已有結果。本次對 PokeCard.py 的修改 0 項（既有 .py 亦 0 項）。R3 逐字裁示：「可以標未驗證（Recommended）」（evidence/rulings.md）。
條目編號 U1–U5 沿用第一次 E2 的編號；「改動註記」欄說明本次改了什麼。

## 置頂：O4a 判定跑後的未驗證清單（U27–U33；表格全文在表末）
1. **account2 從未顯示任務面板**（U27）：前景 Google Play 提示頁，成因未知。只能寫「本次無法驗證」，不得寫成「account2 無可領取」。
2. **account1 的 g 未決，採保守 RED**（U28）。
3. **殘留視窗 F-R7**（U29）：account2 視窗在 AfterExit 圖仍殘留，CloseRemote 之後未驗證。
4. **manifest 差異**（U30）：`PokeCardProbeO4a.py` 在 Contract 目標檔之外，39 變 40，C9 與 O7 字面 RED。
5. **收尾驗證標準失效**（U31）。
6. 領取次數兩端分開（U32）：account1 實領 5 次；account2 `total_claims=1` 無圖佐證。
7. 揭露（U33）：POSTWALK 未執行、handler 為 ProbeO4a 等價行、RESET、使用者新一輪不採用。

結論：O4a RED，計畫不能宣告完成，依使用者裁示擱置並以未完成結案。本次修改 PokeCard.py 0 項。

## 全部條目

| # | 項目 | 狀態 | 事實／原因 | 改動註記（E2 第二次 run）／下一步 |
|---|------|------|------------|------------------------------------|
| U1 | O3 信箱探測 6 次試驗（2 帳號 x 3） | **已執行（6/6）；但「有可領項目」的首屏 0 次，部分仍未驗證** | 第一次 run（run_id 20261101_024825）因視窗不在而未跑；協調者裁示選 B（`LAUNCH_IF_MISSING=True`，用既有 `EnterGame()`），第二次 run（run_id 20261101_025413）6 次全部跑完，結果見 `mail_probe\trial_table.md`。起始分類：空信箱 3、其他 3（首屏清單空白）、有可領項目 0、有無法領取項目 0。 | 原「未執行」改為「已執行」。仍未驗證：t1、t2、t6 的首屏為空白（歸「其他」），其真實內容是否為空信箱未知；「首屏可見的無法領取項目」兩帳號皆為「首屏未見（僅首屏）」，不等於不存在。 |
| U2 | 任務面板 pre 截圖（O4 `evidence/o4/pre_*`） | **已執行（兩帳號各一輪）；內容有限** | 第二次 run 產生 `o4\pre_account{1,2}_*.png`（account1 open＋s0–s8＋lobby＋end；account2 open＋s0–s7＋lobby＋end）與 `pre_raw.jsonl`。兩法紀錄見 `o4\teal_calibration.md` §3。兩帳號所有已載入分頁的「全部領取」目視為灰色，沒有亮起按鈕。 | 原「未執行」改為「已執行」。仍未驗證：任務面板在「有可領項目」時的畫面（現況沒有）；開頭多步（open／s0／s1，account2 另有 s2）為空白或載入中畫面，這些步驟的 `seen` 與畫面內容不對應（事實，未下因果結論）。 |
| U3 | 像素代理 T（青綠門檻；`claim_teal`／`teal_btn_rect`） | **未標定（像素代理未標定）** | 標定需要同批截圖中已知「亮」與「暗」各至少一例。本批有多筆暗態，**亮態 0 筆**（所有取樣 teal=0，見 `o4\teal_calibration.md` §2）。 | 編號保留，狀態不變。分類只依樣板＋目視。下一步：出現亮態畫面時用同批取樣補標定。 |
| U4 | 信箱「現況是否有可領項目」 | **已得知：6 次試驗全為無可領項目的首屏（空信箱或空白）** | 依 Contract O3：**現況無可領項目，無法重現 10-30 型態。** 6 列起始分類無「有可領項目」。 | 原「未知」改為此結論。10-30／10-31 O1 的 mail_receive findings（`mail_probe\trial_table.md` §6）因此無法由本探針重現，處置為擱置（R4）。 |
| U5 | PokeCardProbeMail.py 的 live 行為 | **部分已驗證；有已知缺陷** | 已驗證：可載入、取得／釋放 RemoteRun_lock、`EnterGame()`＋`BackTitle` 啟動、開信箱、30 秒量測、回大廳（`ensure_lobby ok via X`）、任務面板分頁走訪全程跑完。 | 已知缺陷（事實，未修，範圍外）：(a) claim 探針相似度門檻 0.5，在 t1、t2、t3、t6 比對到「領取紀錄」分頁（score 0.643–0.651）並點擊；(b) `pre` 量測在 `_pre` 截圖之後執行，t1、t2、t6 的量測 `empty_match`=True 與存檔截圖（空白）不一致。「點擊真正的 `全部領取`（亮起狀態）」這條路徑仍從未跑過（沒有可領項目）。 |
| U6 | （新增）起始分類為「其他」的 3 列（t1、t2、t6）首屏空白的原因 | 未驗證 | `_pre` 與 `_panel` 檔案相同、清單區空白（NCC 0.517–0.521）；腳本量測同時刻 `empty_match`=True。原因未驗證，不下結論。 | 擱置（R4）。 |
| U7 | **O6b：daily_get（商店每日免費禮物）領取路徑** | **N/A，未驗證**（R3） | 兩帳號今日免費禮物皆已兌換（樣板 0.984／0.989＋目視「已兌換」，兩法一致，`o6\o6_record.md` §2）。「免費」鈕→領取→已兌換這條路徑本次沒有走過。 | 不得寫成已修好或完成領取驗證。下次有可領的當日免費禮物時重驗。 |
| U8 | **O5b：信箱領取路徑（合格 run 0／3）** | **N/A，未驗證**（R3） | 6 次試驗全部為無鑑別力（空信箱 3、其他 3；`o5\runs_table.md`）；沒有 `mail_receive_v2`（O5a 覆蓋集合為空）。「全部領取」亮態從未出現，從未點擊真正的可領項目。 | 不得寫成已修好或完成領取驗證。需要信箱首屏有可領項目的那天，且 3 次合格 run。 |
| U9 | **O4b：任務面板領取路徑** | **N/A，未驗證**（R3） | 兩帳號 O4a 實跑與補跑（一覽／每日）畫面皆無可領項目（`o4\finding_map.md` §2、§3、§6）。「可領→領取→畫面清空」本次未走過。 | 「必得」與「復刻得卡挑戰」兩分頁列表只見最上方 2–3 列，其下方列未見（F-O4-6）；目視結論受此限制。不得寫成已修好。 |
| U10 | O4a 步驟截圖與 log 序號的對應、`visited=6` 的計數 | 未驗證 | 14 張步驟圖中 step0／step1 為空白面板、「一覽」「每日」清單內容一次都沒出現；step 序號與畫面顯示的分頁相差一格（F-O4-2）；`visited=6` 含空白快照（F-O4-3）。同樣的偏移也在 E2 pre 出現。 | 原因未查明，不下結論；擱置（R4）。 |
| U11 | account2 大廳「任務」圖示與面板內「主題收藏」鈕的紅色「!」徽章 | 未驗證 | 徽章在 03:17 的大廳截圖沒有、03:32 起有；account1 無（F-O4-7）。徽章代表什麼未知，未點開。 | 因果不明；擱置（R4）。 |
| U12 | 特級任務分頁鎖定列（需特級護照） | 未驗證 | 兩帳號各兩列帶鎖頭的「領取」鈕，「購買特級護照」鈕在畫面（F-O4-5）。屬「有無法領取項目」類別；未驗證是否可領、是否影響完成判定。 | 擱置（R4）。 |
| U13 | O1／O2／O3 的 finding 處置（2026-11-01 重做） | **未解決**：O1 17 個＝1 fix＋16 defer；O2 38 個＝2 fix＋19 accept＋17 defer；O3 F1–F7＝3 defer＋4 accept | 逐條與 Stuck／Wrong／完成截圖存在表見 `dispositions.md` §1.1–§2。fix 3 筆（O1-17、O2 L1014、L1394）屬同一組三件套（DRStuck 截圖開檔、同秒 log、預測 P2 經 O4a 對照未被證偽），由既有 `daily_reward_v2` 承接（R1 保留），**本計畫沒有新 diff**；「fix」不代表領取路徑已驗證（O4b 為 N/A-未驗證，見 U9）。defer 項：`1789823221157.png` 樣板在正常商店面板亦命中（0.993／0.992）、商店面板樣板 22.8／23.8 s 才出現、F1／F5／F6、O1-05／07／16 等。 | accept 只代表「接受現狀」。defer 的下一步診斷寫在 `dispositions.md` 各列。DGStuck 截圖本機與 NAS 皆 0 張。 |
| U14 | exits.txt 原標「不適用」的 16 條（13 條「呼叫者指示」、3 條「本人擴充」） | **已依 Contract 處置** | 這 16 條的理由不在 Contract O2 封閉清單內，已改標依據「無」、可證明領完「否」，成為 finding（各附程式行與 grep 證明於 `exits.txt` 對應條目），處置 accept（R4）；其中 L955 另列邊界案例（defer），L1014 隨 O1-17 三件套為 fix。仍標「不適用」的 10 條理由皆在封閉清單內。O2 計數由 22 變 38。 | 不再需要使用者裁示分類歸屬。 |
| U15 | 無 E0 時的 MEMORY 前快照 | 未驗證 | `memory_before.txt` 是 E3 開始時取得（25 檔），不是 E0 開始前。E0 到 E3 之間 MEMORY 是否被他人更動，無法由本人確認。本人未寫 MEMORY。 | 揭露偏離。 |
| U16 | 額外 live run 與探針編輯 | 揭露（偏離） | 為了補 O6／O4a 的畫面，在 `PokeCardProbeMail.py` 新增 gift、settle 兩個唯讀階段，並多跑 2 次 live run（gift 03:31:57–03:33:00；settle 03:39:55–03:42:15）。皆唯讀、未點任何領取鈕、PokeCard.py diff＝0、C5 前後皆無 java／lock。 | 見 `o7\o7_record.md` §8。 |
| U17 | py3 `compile()` 通過 ≠ Jython 通過 | 揭露（限制） | 語法檢查用 Blender Python 3.11.7；PokeCard.py 與探針實際在 SikuliX／Jython 2.7 執行。探針靠 live run 驗證；PokeCard.py 未改。 | `o7\compile_out.txt`。 |
| U18 | E2 探針缺陷 F2／F3 | 揭露（未修） | F2：`pre` 量測在 `_pre` 截圖之後；F3：claim 相似度 0.5 點到「領取紀錄」分頁。 | accept（R4）；範圍外不修。 |
| U19 | E2 的 `manifest_after.txt`（42 條）與正式 C9 比對 | 揭露 | 舊檔多出 PokeCard.py／PokeCardProbe.py／PokeCardTest.py 3 條；正式比對用重算的 39 條（`o7\manifest_after_recomputed.txt`），與 before 差異 0。 | `o7\o7_record.md` §7。 |
| U20 | R3 題幹未逐項點名 O4b／O5b／O6b；本計畫為解讀 | 揭露（解讀） | `rulings.md` 逐字題幹問的是「環境無可領項目而無法驗證」的處理方式，沒有分別點名 O4b、O5b、O6b；使用者答案為「可以標未驗證（Recommended）」。本計畫把這個答案同時適用於三者，這是解讀。另一種更嚴的 C8 讀法：「T 未標定、不得用於 N/A」使機器法在沒有亮態樣本時無法成立，則 O4b／O5b／O6b 為 RED；本計畫採用「不使用 T、其餘部分一致」的讀法並標 GREEN（N/A-未驗證）。 | 需協調者或使用者確認解讀；O4b／O5b／O6b 的 GREEN 僅限 N/A 路徑，不代表領取路徑已實測。 |
| U21 | live run 結束沒有關閉自己開的遊戲視窗與 CRD 分頁 | 揭露（疏漏）；已確定 | 引自 `runs.md` 末節：最後一輪 probe（run_id 20261101_033955，settle）03:42:15 釋放鎖，腳本沒有 ExitAPP／CloseRemote；Nikke 04:06:10 開始等鎖、04:09:10 取得鎖，04:11:23 EnterGame_StartGame 後到 04:25:12 BackTitleBreak 之間 log 無推進；`Detail\042512_BackTitleBreak.png` 在 Nikke 視窗後方可見兩個 MuMu 視窗標題列；04:27、04:35、04:44 三次 RebootRemote，04:27 截圖後方已無 MuMu 視窗。使用者裁示（原文）：「MuMu 視窗『造成』Nikke 卡頓是肯定的事情」；`runs.md` 註記這是使用者對自己環境的判斷，不是本計畫從 log／截圖推出的結論，本計畫的證據本身沒有同時刻三件組。GF2 後續問題未查證。 | 之後任何 live run 須在 finally（釋放鎖之前）呼叫 ExitAPP(acc) 與 utility.CloseRemote()。本次重做 0 次 live run。 |
| U22 | O4a 為 RED：最後一個 pass 的 16 張圖不足以證明「每個分頁無可領取」 | 未驗證（RED） | 6 張面板空白、3 張只見上方列、4 張特級鎖定的「領取」鈕、「一覽」「每日」兩分頁未出現於最後一個 pass（`o4\finding_map.md` §5.3、§5.4）。兩帳號皆結束於 STATUS_MAIL_RECEIVE 這一項滿足。 | 重做需要新的 live run，依協調者指示未做；需使用者同意並照 U21 的收尾規則。2026-11-01 判定跑（run_id 20261101_143821）已執行 1 次，O4a 仍為 RED，見 U27–U33；使用者裁示擱置。 |
| U23 | O7 判 GREEN（承載者 O4a 為 RED） | 揭露（判定依 QA 第二輪裁定） | Contract O7（L180–187）只要求 fix finding 有 O4／O5／O6 outcome 明確承接，不要求該 outcome 為 GREEN。O1-17／L1014／L1394 的承載者是 O4a。fix 且 0 diff：以既有 v2 承接，「以 diff 為證」只剩承載者聲明。承載者 O4a 為 RED（U22），領取路徑仍未驗證。其餘 O7 檢查（C1–C3、C6、C9）見 `o7\o7_record.md`。 | O7 GREEN 不代表 O4a 通過；O4a RED，計畫不能宣告完成。2026-11-01 更新：manifest 字面差異（U30）使 C9 與 O7 字面為 RED，GREEN 判定待使用者裁示或 Contract 修訂。 |
| U24 | 邊界案例：O1-07／L1410（MRStuck 截圖存在）、O1-02／L955（DGWrong 截圖存在） | 待協調者裁示（本計畫維持 defer） | 兩案的 (1) 截圖與 (2) log 行成立；(3) 預測：O1-07 可寫但本計畫內無法檢驗（需 `mail_receive_v2`＋R2 且現況信箱無可領項目）；O1-02 部分成立（需改 PokeCard.py:951＋R2）。O1-07 的 MRStuck 右視窗為促銷包裹「橫向滑動來開封」畫面，與 item D 同型。細節 `dispositions.md` §1.3 B1、B2。 | 若判三件套成立，須改 fix 並重做 O5a／O5b 或取得 R2；本計畫沒有改碼。完成截圖（O1-04、05、06、08、09、10、11、14、16）只確認檔案存在與大小，未逐張檢視（B3）。 |
| U25 | O1-17 timeout 行在主 log 的行號由 L2797（`episodes.csv`）變為 L2955 | 未驗證（原因未查明） | 本次重做時以相同內容 `16:10:25_account1 daily_reward timeout -> STATUS_EXIT` 在 `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\PokeCard_2026-10-31_Log.txt` 讀到 L2955（檔案共 4264 行），Detail log 同行為 L6370。log 為新到舊排列，行號位移 158 行；本人沒有查證該檔在 E1 之後是否有新增內容。 | `episodes.csv` 的行號欄保留原值；內容比對以時間戳為準。擱置（R4）。 |
| U26 | 本機 10-30 的 PokeCard log 在重做途中已不在本機 | 揭露 | 10-30 的主 log 與 Detail log 改讀 NAS `<NAS-SMB>\OldData\00 Old Game Log\Record\` 的同名檔（主 log 129436 B、Detail 456598 B，與先前相同）；10-30 的 MRStuck／DGWrong 等截圖也只在 NAS。 | 無。 |
| U27 | O4a 判定跑：account2 從未顯示任務面板 | **未驗證；本次無法驗證** | run_id 20261101_143821：account2 的 v2 五個 pass 中 pass1–pass4 `visited=1`，逐步圖與 DRv2End 全部看不到 account2 任務面板；account2 位置被另一個 MuMu 視窗蓋住（前景分頁 Google Play「這項提示已失效」頁）。成因未知（只有截圖與 log 事實，沒有可否證預測）。v2 回 False，`ProbeO4a handler account2 status=daily_reward -> False`。 | 只能寫「本次無法驗證」；**不得寫成「account2 無可領取」**。見 `o4\finding_map.md` §8.3、F-R1–F-R3。 |
| U28 | O4a 判定跑：account1 的 g（最後 pass 每分頁無可領取） | **未決；採保守 RED** | A1、A3 清單只見上半（捲動範圍受限）；A6、A7 鎖定灰鈕。照 Contract 字面（可見列中無可按項目）可以符合；本檔採較嚴解讀，這不是事前規則（`o4\finding_map.md` §8.4）。 | 不影響 O4a 整體 RED（account2 明確）。需要使用者或 Contract 對這類圖明確定義。 |
| U29 | 殘留視窗（F-R7） | 未驗證 | AfterExit 圖（15:06:00）account1 視窗已關，account2 視窗仍殘留（前景分頁 Google Play）；CloseRemote 之後沒有再拍整螢幕，狀態未驗證。證據只有一張截圖，沒有 log 行、沒有可否證預測；不寫成因。 | `o4\finding_map.md` §8.6 F-R7、§8.7。 |
| U30 | manifest 差異（F-R8）：Contract 目標檔之外新增 `PokeCardProbeO4a.sikuli\PokeCardProbeO4a.py` | **未解決；C9 與 O7 字面 RED** | sha256 `A9B71488D344CA2BED54DE98AE454C3653BFFBCD30AC845FF3DBA68C469C74C1`；非目標 .py 清單 39 變 40，其餘 39 條差異 0。QA 第三輪核可腳本時未發現，我設計時也沒有對照目標檔清單。 | 不移動檔案、不改 manifest。接受差異需使用者明確裁示或 Contract 修訂。 |
| U31 | 收尾驗證標準失效 | **已確定失效** | log 的 `CLOSE_VERIFIED_BY_CHECKS` 不可採信：account2 `close_btn_before=False`，`close_btn_after=False` 是空過；`DetectWindows` 只偵測帳號視窗；CloseRemote 樣板消失只證明工具列不見。§7.5 的 CLOSE_INCOMPLETE 規則沒有涵蓋「關閉鈕從頭就不存在」。 | 之後任何 live run 的收尾，需另訂可驗證「畫面上沒有殘留視窗」的標準（含 CloseRemote 之後的整螢幕圖）。 |
| U32 | 領取次數：兩帳號分開 | account1 事實；account2 未驗證 | account1：v2 實領 5 次（log `p0s2`、`p0s3`、`p1s0`、`p2s1`、`p3s0`，teal 約 945–953 降到 0、ok=True），對遊戲狀態的寫入。account2：log `total_claims=1`，沒有任何圖佐證（claim 那張圖 150403 看不到遊戲面板）。 | 不把 account2 的 1 次寫成已驗證的領取。 |
| U33 | 判定跑的揭露（harness 與範圍） | 揭露 | （a）POSTWALK 兩帳號都被 25 分鐘上限跳過，沒有分頁清單與 O4b 補強證據；（b）handler 行是 `ProbeO4a handler` 等價行，不是原 PokeCardTest 輸出；（c）V2 START 前兩帳號 `daily_reward_claimed` 重置為 False（RESET 行）；（d）使用者 15:07:55 的新一輪不屬本輪，內容不採用。 | `o4\finding_map.md` §8.1、§8.6 F-R6。 |
