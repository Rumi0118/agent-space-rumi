# [長期] 縮短 GF2 每日流程總耗時（2026-11-16 建立）

## 目標
加快流程，減少「從開始到結束」花費的總時間（單輪 GF2 排程跑，從 `GF2_Start` 到 `GF2_End`／`ExitAPP`）。

## 性質：永遠持續改進（不是「待結案」項目，是「每輪都要推進」項目）
- 「不結案」只代表檔名不改 `done-`，**不代表可以不做**。每次 `/game-fix --all`、`/game-log-review` 都必須推進一輪：量測→挑點→改或只記錄→記進「輪次記錄」。沒推進就是漏做。
- 不需等自然事件、不需鎖、不需使用者裁示的量測，一律自己做，不列為「等待中」。
- 只有使用者明說「可以結束」才改 `done-`。
- 一輪一輪做：每輪量測 → 挑一個最大耗時點 → 改（或只記錄）→ 驗證 → 記錄 → 下一輪。

## 每輪做法
1. 量測：取近幾日 GF2 log（本機＋NAS 封存），算 Start→End 總時間與各功能段耗時（相鄰 log 標籤的時間差），列出最耗時前幾名；區分「固定等待（sleep／wait）」「重試空轉」「失敗後救援循環」「正常操作」。
2. 挑點：只挑有證據的最大耗時段；一輪最多改一至兩處，避免同時動太多無法歸因。
3. 改法優先順序：消除重試空轉與重複進出頁面 ＞ 以「看到畫面就進行」取代固定 sleep ＞ 合併重複導航 ＞ 縮短等待（需證據）。
4. 驗證：改完實跑，比對該段耗時前後；成功＝該段耗時下降且功能結果不變（確認事件仍出現）。
5. 記錄：在下方「輪次記錄」append 一列（日期、基線、改動、前後耗時、結果）。

## 限制（不可違反）
- 縮短等待只能在證據顯示操作仍安全後做；不盲砍 sleep（memory：never_cut_delay_wait_sleep_for_speed）。
- 逾時只能重試不能跳過（game-fix 規則 10）；加速不得以略過功能換取。
- 沒許可不改使用者程式碼：新做法另建 `XxxNew`，接進主流程需使用者許可（使用者另有指示者除外）。
- 動手前 known-good 快照；改完 ExitAPP、拔 #DBG/#TMP、清測試截圖（封存 OldData）。
- 每次改動不得讓排程時段延誤其他腳本（共用 RemoteRun_lock.txt）；整體目標是縮短持鎖時間。
- 不說「已加速」，除非實跑看到前後耗時對照。

## 基線（2026-11-21 第 0 輪量測；NAS 11-01～11-20 ＋本機 11-21，腳本與原始表見 `items/evidence-total-runtime-baseline-20261121/`）
- 量法：`GF2_Start`→`GF2_End` 為一輪；區段＝相鄰 `<Func>_Start` 標籤時間差（鎖等待在 Start 之前，不計入）。11-05 11:08～14:08 的短輪是測試單跑，不計。
- 正常輪總時間：早輪約 62～70 分、晚輪約 50～60 分（11-07～11-15）。異常長輪：11-16 77／74、11-17 84、11-18 72／96、11-19 128、11-21 早輪 114 分（後三者含 BackTitle 15 分鐘逾時重開救援，屬「觸發原因」問題，見 guild-noenter item，不是本 item 的優化對象）。
- 各區段（跨 44 輪）中位數分鐘／總和：Mission 13.7／598、LivingRoom 13.6／582（含 OpenRemote＋EnterGame）、LimitEvent 7.4／402（內含 EventCoinSpend、BossWeekly 起算前）、Market 8.3／355、GetReward 6.3／316、PeakWeekly 3.4／184、BossWeekly 2.5、Guild(New) 約 1～2。
- 觀察（事實，未判因果）：`Market` 內 `MarketListBuy` 六次（Furniture/Guild/Scheduling/Info/Mind/Prople），11-20 兩輪每次「buy not found」都剛好間隔約 60 秒（19:28:00→29:00→30:00→31:01→32:01→33:02），共約 6 分鐘／輪；11-01～11-21 共 255 次 `buy not found`，只有少數日子出現 `buy success`（每週商店，不是每日都有東西可買）。原始碼 `GF2.py:1091 MarketListBuy` 每次都先 `MarketEnter()`（`EnterPage`＋再點進市場）、再 `sleep(5)`＋`exists(...,10)`，即每個商品分頁都重新從首頁導航一次。
- 不能說：那 60 秒是哪一段（`EnterPage`、`MarketEnter` 的 `exists(,14)`、固定 `sleep(5)`、`exists(,10)`）佔多少，尚未有子步驟時間；不能說可以直接縮短等待（規則：縮短等待要有證據）。

## 輪次記錄
| 輪 | 日期 | 基線（總時間／最耗時段） | 改動 | 前後對照 | 結果 |
|---|---|---|---|---|---|
| 0 | 2026-11-21 | 正常早輪約 62～70 分／晚輪約 50～60 分；最耗時段 Mission＋LivingRoom 各約 14 分；Market 內 6×約 60 秒「buy not found」約 6 分／輪 | 無（只量測） | — | 基線建立；選定第 1 輪目標＝`MarketListBuy` 重複進出市場（優先順序「消除重複進出頁面」），修法候選：進一次市場後只切分頁（另建 `MarketListBuyNew`，規則 6），需實跑量前後對照 |

## 待裁示
無。

## 第 1 輪進度（2026-11-21，同日 /game-fix --all）
- 已做：known-good 快照 D:\GameKnownGood\GF2\2026-11-21_2318（260 檔，依據 11-21 晚輪乾淨結束）；GF2.py 新增 MarketListBuyAllNew()（只新增、Market() 仍呼叫舊 MarketListBuy，未接主流程）：進一次市場、點一次清單分頁，之後只切商品分頁；買到東西後或分頁不在畫面時才重新進入（重試，不跳過）。
- 未做／未驗證：尚未實跑（RemoteRun_lock.txt 被 Nikke 與另一 session 的 FinderScan 持有，23:17）；py_compile 因本機 python 為 stub 無法跑，語法待單跑確認。不能說已加速。
- 下一步（鎖空時）：用 GF2Test.sikuli 只跑 MarketListBuyAllNew()，對照舊版六次約 6 分鐘；成功＝六個分頁各有 uy success／not found log 且總時間下降，再接進 Market() 並登記晉升追蹤（規則 6、11）。

## 處理結果（2026-11-22，`/game-fix --all gf2`）
- `Market()` 的六次 `MarketListBuy(...)` 已換成 `MarketListBuyAllNew()`（一次進市場、切六個分頁；買成功後才重進）。舊 `MarketListBuy` 保留（規則 6、11）。
- Live 實跑（test runner，最後交付版 `BackTitle()`→`Market()`）：22:25:38 `Buy List` → 22:27:54 完成，六個分頁（Furniture/Guild/Scheduling/Info/Mind/Prople）各約 21 秒、依序走完，無逾時、無 Exception，鎖於 ExitAPP 後 22:28:36 釋放。
- **未驗證**：本次六項皆 `buy not found`（當週已買過），「買成功→重進市場再切下一頁」的分支沒有 live 證據。等下次每週重置後的排程日觀察到 `buy success` 才算驗證；狀態：已接入、觀察中（規則 11：每週功能連續 2 次實際執行），不稱已修復。

## 2026-11-23 /game-log-review GF2（Market live 證據）
- 事實：11-23 正式輪 `MarketListBuyAllNew` 的 buy success 出現 3 次（Guild／Scheduling／Info），無例外、無 Fail。是 buy-success 分支第一次在正式輪被 log 看到（只有 log 標籤，沒開購買畫面）。
- 週功能晉升：每週功能需連續 2 次實際執行（規則 11）；11-23 算第 1 次（含 buy-success 路徑），下一次實際執行再看。
- 11-23 整輪 92 分鐘，其中約 22 分鐘是上述 CRD 灰畫面停滯，非 Market 造成。

## 本專案唯一的效率主 item（2026-11-24 使用者：「那就把每個遊戲的改善專案都各自統整成一個如何？」）
- 本檔是此專案改善效率的主 item。`/game-log-review` 每次 review 的「跑的時間」記在下方「review 跑的時間」；`/game-fix` 最後結案報告的效率成效取自下方「結案成效」（規則來源見 `skills/game-fix/history/requirements-raw.md` 558）。
- 同主題的 10-22 規劃（S1–S4）已併入本檔最下方「附錄」（2026-11-27）；另有 `done-runtime-efficiency-redundant-navigation.md`（多餘 BackTitle／重複導航，獨立 item 保留）。

## review 跑的時間（每次 `/game-log-review` 記錄）
- 2026-11-27 12:1x `/game-log-review gf2`（#6，log 實測）：10:04:27 使用者 Stop（`Stop-GameScripts: killed 7 process(es), semaphore cleared`）後，GF2 10:36:38 被排程器觸發、10:37:04 取鎖→12:01:10 `GF2_End`，整輪約 84 分（觸發後等鎖僅 26 秒）。其中 10:38:08 `StartGame`（×1）→10:47:10 進入 LivingRoom 約 9 分，期間 Detail log 可見約 1.5 分一圈的 OpenRemote／畫面偵測重複（約 6 圈），與 11-22、11-27 02:xx 的啟動器卡住同一段落，但這次自己過了；Water 10:55:46→10:57:57 約 2 分；PeakWeekly 本輪無記錄。11-27 早輪被卡的 GF2（原本 05:xx 起）實際延後到 10:36，延後約 5.5 小時（原因見 todo-gamefix-test-run-stuck-launcher-holds-lock-blocks-daily-1127.md）。
- 2026-11-27 09:5x `/game-log-review gf2`（#5）：唯讀查 log；11-27 早輪四個專案全被 game-fix 單跑持鎖擋住，GF2 正式輪 0 輪完成（無可量測的單輪時間）。
- 2026-11-27 `/game-log-review gf2`（#4，使用者回報澆花症狀）：本次只讀 11-24～26 澆花 log／截圖，沒有新排程輪；11-26 兩輪時間見 #3。
- 2026-11-26 `/game-log-review gf2`（#3，21:11 時點，log 實測）：11-25 晚輪 18:36:55→19:31:26 約 55 分、第三輪 23:14:02→23:59:38 約 46 分（21:12 觸發後等鎖約 2 小時，含 23:08 Stop 清鎖）、11-25 早輪見 #2；11-26 早輪等鎖 05:02:48→06:00:51 約 58 分、06:02:11→07:04:14 約 62 分（PeakWeekly 2 分 42 秒）；11-26 晚輪 18:40:34→19:29:43 約 49 分（PeakWeekly 2 分 55 秒）。四輪皆無 Fail／Exception、StartGame×1。
- 2026-11-25 `/game-log-review gf2`（#2，11-25 早輪，log 實測）：05:00:53 起等鎖→06:20:58 放行（約 80 分；鎖主 Nikke 04:03:01→06:20:57，約 137 分，不在 GF2 範圍）；06:22:54 StartGF2Launcher→07:27:54 GF2_End 約 65 分；PeakWeekly 2 分 51 秒（無覆蓋層）；Market 六項 buy not found。
- 2026-11-25 `/game-log-review gf2`（#1，11-24 三輪，log 實測）：早輪約 68 分（06:16:20→07:24:02）；晚輪 19:04:51 進遊戲→20:23:53 結束約 79 分，其中 PeakWeekly 新週期覆蓋層停滯 26 分 21 秒（19:40:26→20:06:47，見 peakweekly 1013 item）；第三輪（排程器重啟致晚間重置重做，見 todo-scheduler-restart-reruns-evening-reset-third-run-1124.md）22:28:02 進遊戲→23:17:49 結束約 50 分，無停滯。等鎖：早輪 72 分、晚輪 18:38→19:04 約 26 分、第三輪 20:55→22:28 約 93 分（鎖主未查，不在 GF2 處理範圍）。整輪運作時間（排除等鎖與覆蓋層停滯）：晚輪約 53 分、第三輪約 50 分。

## 結案成效（每次 `/game-fix` 最後結案報告前整理：本次改動對上方時間記錄的實際影響，沒量到就寫沒量到）
- （尚無）


---

# 附錄：2026-10-22 縮短單輪時間規劃（2026-11-27 由原 item `todo-2026-10-22-speedup-run-duration-plan.md` 併入；原檔已封存 NAS `OldData\game-fix
ikke-gf2-items\`）


- 狀態：規劃階段，S1／S2 已做、S3 無資料、S4 候選已列；**未改任何程式碼**
- 來源：NIKKE session（`local_8351c040-245d-42de-af9e-5de77ce3662c`）轉述「Rumi 指示」要 GF2 比照 Nikke 做同樣規劃（優先）。該指示是 peer 轉述、非使用者本人在本 session 的話，待使用者確認
- 格式比照：`../../nikke/items/todo-2026-10-22-speedup-run-duration-plan.md`
- 證據檔：`../runtime/evidence/2026-10-22-speedup/`（`s1.js`、`s1-result.txt`、`s1-lines.txt`）

## 事實

- S1 範圍：NAS 封存＋本機主 log，2026-09-30～10-22，只取 Start 與 End 都有的 run，共 45 輪；排除 2 輪（09-30 09:53、10-04 21:10，有 Start 無 End）
- 單輪時長：平均 59.5 分，最短 46.6，最長 86.1（10-05 21:10）。>80 分的 3 輪：10-05 21:10（86.1）、10-13 22:44（83.1）、10-01 10:29（82.5）
- 歸因方法：每行 log 與下一行的時間差，算給「這一行」。所以一行代表「這行印出後到下一行之前」做的所有事（含等待、點擊、BackTitle），不是該函式本身耗時
- 依函式前綴，平均每輪分鐘（min–max）：Mission 9.2（3.4–17.8）、LimitEvent 5.9（0.8–9.4）、Market 5.9（5.4–9.8）、LivingRoom 5.4（2.6–20.8）、EnterGame 4.1（2.6–11.2）、PeakWeekly 3.2（2.4–16.3）、BossWeekly 2.6、MissionPVP 2.1、GetReward 2.0、GetRewardFriendHelp 1.9、Guild 1.5、ExitAPP 1.4
- 依單行（`s1-lines.txt`）平均每輪分鐘最大的幾行：`EnterGame_StartGame` 3.67、`Mission_FinishBattle success count` 3.33（n=35 輪，max 12.6）、`PeakWeekly_Start` 3.15、`unknown stage` 2.96、`LimitEvent_Start` 2.65、`BossWeekly_Start` 2.44、`LivingRoom_Get dispatch revenue reawrd` 2.13、`MissionPVP_Already complete` 2.10
- Market 的 5～6 個 `…buy not found` 每個約 1.0 分（min 1.0／max 1.5，非常穩定），合計約 5 分
- 原始碼固定等待（`GF2.py` 行號，工作區版）：
  - `FinishBattle` L167 `sleep(25)`＋L170 `sleep(14)`＝每場 39 秒固定
  - `MissionPVPEnter` L591、L593 各 `sleep(5)`＝每次 10 秒，Mission 流程至少呼叫 3 次
  - `PeakWeeklyEnter` L762、L764 各 5 秒，`PeakWeekly` 呼叫 2 次再加 L771 `sleep(5)`＝25 秒
  - `MarketListBuy` L436 `sleep(5)`＋L438 `exists(…,10)`，找不到時整整等 10 秒；每輪 6 次
  - `MarketSingleBuy` L427、`BuyResult` L399 各 5 秒
  - `EnterPage` L227 每圈 5 秒；`Guild` L339、L350 各 5 秒；`LivingRoom` L253、L255、L315、L327（8 秒）
  - `LimitEvent` L464 `wait(10)`、L489／L506 `sleep(14)`
  - `EnterGame` L87 `sleep(3)`、L93 `sleep(1)`
  - `common.pic_click` 每次點擊後有 `delay`（GF2 幾乎全是 `delay=3`），次數沒統計
- 第二輪蒐集（10-22，只讀）：
  - **`unknown stage` 不是真的未知畫面**：`Market` 兩個 `MarketEnterFree` 的 FLOW 兩步 `check` 都寫死 `lambda: False`（L371、L381），所以 `common.run_flow`（`libs/common.py:748`）每次都印 `unknown stage` 再呼叫 recover＝`MarketEnter()`。`Market_Week free` 後的 `unknown stage` 平均 2.54 分／輪（45 輪、1.8～3.5），`Daily free` 後只 0.25 分（那時已在商店）
  - 以 10-13 05:46:01～05:48:10 的 Detail 為例：這 2 分多是 `BackTitle()` 跑了 2 圈（每圈約 48 秒，期間印 `OpenRemote already open`、一串 `[pic_click][exist] Not Found`、其中 `1753837175128.png` 一次 15 秒），05:48:00 才進商店。只驗證這一個時間窗，其他天沒逐一看
  - 把 `unknown stage`／`Button found` 等通用行併回前一個有名字的行後，平均每輪分鐘：Mission 12.5、Market 8.8、LivingRoom 7.8、LimitEvent 5.9、EnterGame 4.4、PeakWeekly 3.3（`s2-result.txt`）。`Mission` 內 `Button found <= Mission success reflash list` 平均 1.63 分／輪（39 輪）
  - **S3 有資料**：`BackTitle` 迴圈本身雖無 log，但 Detail log 逐筆記錄 `pic_click`（`s3-result.txt`，43 輪有 Detail）。`GetRewardClick` 第一個探測 `1753837175128.png`（L106，`sec=14, method="exist"`）每輪出現約 42 次（30～78），43 輪合計 Not Found 1531／Found 286；它每個 Not Found 前的間隔幾乎都是 15 秒，**每輪約 9.5 分鐘**（568 秒），占單輪約 16%。Found 時距上一行的間隔 p50=4、p90=10、max=18 秒（含上一步的時間，不是純出現延遲）
  - 「BackTitle 家族」探測（BackTitle＋`EnterGame`＋`LoginCheck`＋`GetRewardClick` 用到的 21 張樣板，只算 `exist`）每輪約 659 次、前一行間隔合計約 35 分鐘。這是**上限**：`1753838850004.png`（FinishMission）也在 `FinishBattle` 迴圈內被呼叫、`1758791257304.png` 等也在別處用，沒拆開

- 第三輪蒐集（10-22，只讀；腳本 `s4.js`、`s5.js`，結果 `s4-result.txt`、`s5-result.txt`；Detail 共 44 輪、21 天）：
  - **BackTitle 一圈的時間**：從 `OpenRemote already open`（`EnterGame` 被呼叫）到該圈最後一個 `FinishMission` 探測（`1753838850004.png`），1044 圈，p10=37、p50=45、p90=52、max=129 秒，平均 46.7 秒；合計約 812 分鐘，平均每輪約 **23.7 圈、18.5 分鐘，約占單輪 31%**。圈的定義是我自己下的（見不能說）
  - **各函式前後的 BackTitle 圈數**（以主 log 最近一行的函式歸屬，平均每輪）：Mission 3.82、LimitEvent 3.66、LivingRoom 3.64、PeakWeekly 2.39、Market 2.36、EnterGame 2.14、BossWeekly 2.00、GetRewardFriendHelp 1.20、MissionPVP 0.93、ExitAPP 0.91
  - **Market 每周免費前的 2 圈 BackTitle 是常態**：42 輪能對上的 recover 區段，39 輪 2 圈、3 輪 3 圈，耗時 108～191 秒；前一行主 log 幾乎都是 `PeakWeekly_Start`（1 輪是 `EnterGame_StartGame`、1 輪是 `PeakWeekly_skip`）。`PeakWeekly()`（L767～777）結尾沒有回首頁的動作，之後 `MarketEnter()`→`EnterPage()` 發現不在首頁才走 BackTitle
  - **`1753837175128.png` 對話框出現延遲**：只挑「上一行是 LoginCheck 最後一個探測」的樣本（這時間隔只含該探測自己），Found 只有 10 筆，間隔 9、9、10、10、12、12、13、14、15、15 秒；Not Found 1044 筆，最短 14 秒。樣本少，且這 10 筆都在等了 9 秒以上才出現
  - **Mission 的 `Button found…` 約 1.6 分／輪**：`Button found` 後是點進戰鬥→`sleep(25)`→探測 `1753838636249.png`（Found 間隔 p50=29、p90=30 秒）→`sleep(14)`→才印 `Wait mission complete`，10-13 05:31:28→05:32:18 為 50 秒，其中固定 sleep 就 39 秒。`Mission_Start`→`NumberOCR` 之間（10-13 為 104 秒）包含 BackTitle、PVP 進入的 `sleep(5)`×2 等

## 不能說

- 不能說上面任何一個 sleep 可以砍掉或縮短：沒有量過「縮短後畫面是否仍就緒」，等待是否為遊戲載入所需未知
- 不能把「log 行間隔」直接當成該函式耗時；`Mission_FinishBattle success count` 3.33 分裡包含 FinishBattle 39 秒固定等待、戰鬥本身、換場，各占多少沒拆
- `unknown stage` 已歸屬（Market 的 recover，見第二輪蒐集）；`Button found in the specified region!` 只歸屬了 Mission 內的（reflash list 1.63 分）
- 不能說 Market 前 2 分鐘的 BackTitle 是「必要」或「多餘」：不知道為何那時不在可進商店的畫面，也沒看其他天的 Detail
- 不能說「35 分鐘／輪都是 BackTitle」：那個數字把別處呼叫同一張樣板的時間也算進去，且只是「距上一行的間隔」；也沒有逐圈 log 可以直接數 `BackTitle()` 被呼叫幾次、每次幾圈
- 不能說「一圈」就等於一次 `BackTitle()` 迴圈：我用 `OpenRemote already open` 當圈起點，`EnterGame()` 若在別處被呼叫也會算進去
- 不能說 PeakWeekly 結尾補一個回首頁動作就能省下 Market 那 2 圈：沒驗證補了之後 `EnterPage` 是否仍要走 BackTitle
- 不能說 `1753837175128.png` 的 14 秒可以縮短：它 Found 286 次，最長 18 秒（含上一步），表示晚出現的情況確實存在；縮短的後果（漏點該畫面）沒有量
- 不能說砍固定等待就會省對應秒數：`pic_click` 的 `delay=3` 與 sleep 可能疊加，也可能其中一個才是真正瓶頸

## 規劃

- S1 ✔ 逐步耗時（本檔「事實」）。後續待補：把 `unknown stage`／`Button found…` 依前後行歸屬回函式
- S2 ✔（初版）固定等待清單如上；待補：每個 sleep 在每輪實際執行次數（log 能數的才數）
- S3 ✔（初版）：用 Detail 的 `pic_click` 行算各樣板 Found／Not Found 次數與間隔。待補：逐圈歸屬（哪次 `BackTitle()` 呼叫、跑幾圈），需要在 `BackTitle` 加一行 log 或用前後函式 log 夾推
- S4 候選見下方待裁示（等待值可減少，但須先有證據證明運作不出錯；見待裁示的門檻）
- S5 若使用者挑定才動手，動手方式照 `skills/game-fix/SKILL.md`：① 完整過 `sikulix-maintain-checklist` 並做 known-good 快照；② **不直接改現有函式，先新建並存的 `XxxNew` 測試函式**（例如 `PeakWeeklyNew`），正式流程維持原樣；③ 檔尾 toggle 只跑該新函式（`#TMP`），看主 log＋Detail 截圖，沒成功就自己改自己跑到實跑看到成功；④ 驗證通過後才取代原函式、移除 `#TMP`／`#DBG`；⑤ 改後實跑量測，規則 7 之前不寫「已加速」。改 `GF2.py`／新圖 commit 前先問使用者（AGENT 規則 6）

## 與其他 item 的關係

- `todo-livingroom-break-room-not-enter-120s-wait.md`：LivingRoom max 20.8 分的離群值與它相關，勿混為同一原因
- `done-finishbattle-guild-150-loop-cap-1006.md`：FinishBattle 長尾可能和 150 圈上限有關，未證實
- Nikke 的同名 item：做法比照，數據不可互套

## S1 結果

| 項目 | 值 |
|---|---|
| 完整 run | 45 |
| 平均／最短／最長（分） | 59.5／46.6／86.1 |
| 最大前綴 | Mission 9.2、LimitEvent 5.9、Market 5.9、LivingRoom 5.4、EnterGame 4.1 |

完整表見 `../runtime/evidence/2026-10-22-speedup/s1-result.txt`、`s1-lines.txt`。

## 待裁示

**使用者裁示（10-23，兩段）**：① 不可以單純拿掉 delay／wait／sleep／timeout，否則遊戲操作可能失敗，本末倒置，早就要求避免。② 更正：**等待值不是不能減少，但必須先確定運作不會出錯**。所以等待值可以列為候選，條件是「先有證據證明有餘裕，再單一值逐個改、實跑驗證」，沒證據的不列為可做。

**「可以減少」的證據門檻**（每個等待值都要過，缺一個就不動）：
1. 該步驟「畫面實際出現的延遲」要有足夠樣本（隔離掉前後步驟的時間，不能用整段間隔推）。最大值（不是平均）還要留明顯餘裕，例如新等待值 ≥ 2 倍的觀測最大延遲
2. 要分得出情境（例如剛登入後 vs. 一般畫面），同一個等待值在不同情境的延遲可能差很多
3. 一次只改一個值，改完實跑，log 要看到該步驟仍然 Found、沒有新增 `Failed`／`WhileForceBreak`，才能說「未退步」；在實跑之前不寫「已加速」（規則 7）
4. 點擊類等待要有「確認閘」（點完先確認畫面已是可操作狀態才進下一步），閘要足以防止畫面還沒就緒就誤點；縮短後要多日觀察，沒有新增 `Failed`，才算驗證通過
5. 固定 `sleep` 要先說明它在等什麼，若要換成偵測樣板，須不違反規則 8，並過 `sikulix-maintain-checklist`

**目前已有的證據與判斷**（Detail 43 輪，`lat-result.txt`、`lat2.js`）：

- `GetRewardClick` 的 `1753837175128.png`（`sec=14`，L106）：
  - 前一步是一般 Found 點擊時（含該點擊自己的 `delay=3`），Found 間隔多為 3～6 秒、最大 10 秒（n=65 加 31 加 25 等）
  - 前一步是 LoginCheck 最後一個探測（剛登入情境）時，Found 間隔 9～15 秒（n=10）
  - 判斷：**剛登入情境有晚出現的證據，14 秒不能動；一般情境的樣本延遲小，但這個函式在 `BackTitle` 每圈都會呼叫，兩種情境共用同一個值**，要縮短必須能分辨情境，目前不能說安全
- Market `MarketListBuy` 的 `exists("1773071952285.png",10)`（L438）：Found 時距上一行 10～13 秒，扣掉 `sleep(5)` 和 hover，畫面出現延遲約 5～8 秒，離 10 秒上限餘裕只有 2～5 秒，**不夠，不列為可減**
- `FinishBattle` 的 `sleep(25)`＋`sleep(14)`：已知後面的探測 `1753838636249.png` 在 Found 時距上一行 p50=29、p90=30、max=36 秒，表示 25 秒 sleep 之後還要再等約 4 秒才出現；**還沒量到進場畫面最早何時可見，不能說可減**
- 其餘 `sleep(5)`（PVP、PeakWeekly、Guild、EnterPage 等）：還沒有隔離的延遲樣本，沒證據，不動

**候選**（皆為可能、省多少只有上限、未實測）：

1. **`PeakWeekly` 結束時回到首頁**：Market 前固定多走 2 圈 BackTitle（42 輪都有，每輪約 2 分），不動任何等待值。待確認離開要點哪幾次、`EnterPage` 之後是否仍走 BackTitle
2. **BackTitle 圈數偏高的函式**（Mission 3.82、LimitEvent 3.66、LivingRoom 3.64 圈／輪）：先查它們前一個函式結束在哪個畫面，找出可在原函式內就位的
3. **`MarketEnterFree` 兩個 FLOW 的 `check` 寫死 `lambda: False`**：每次都印 `unknown stage` 並 recover；代價主要是第 1 項的 BackTitle，併入第 1 項評估
4. **在 `BackTitle` 加每圈 log**：不改行為，之後可直接數圈數與呼叫者，也能收「情境分開的出現延遲」樣本，是第 5 項的前置；須使用者同意才動 `GF2.py`
5. **等待值縮短**：只有在 (4) 之類的分情境延遲資料齊備、過上面四條門檻後，才一個一個提出；目前沒有任何一個等待值達到門檻

下一步（只讀，不需裁示）：對每個 BackTitle 圈數偏高的函式查前一個函式結束的畫面；並用現有 Detail 為上面第 5 項的候選等待值補「分情境的出現延遲」樣本。

## 修改規範對照（10-23，讀完 maintain-method／checklist／guard／AGENT／三份 SOP 後補）

動手前必過（尚未做任何一項，因為還沒有使用者挑定的候選）：

1. AGENT P1～P3：確認 GF2 沒在跑（`java -r`）、無空白 IDE、`git status` 只 add 自己改的檔。
2. `Skill("game-sikulix-index")` 已載入（10-23）；`sikulix-maintain-checklist` 11 組動手前逐條過；`known-good.ps1 -Action snapshot -Script GF2` 先做快照（要有當日完整跑完的 log 證據）。
3. method §2：第 3 項候選會動 `MarketEnterFree` 的 FLOW `check`。`check` 被 `detect_stage` 呼叫、`action` 被 `run_flow` 呼叫，改 `action` 前先確認 `check`／`action` 是否共用同一函式，新參數只進 `action`。
4. method §3／checklist 群組 3：等待縮短屬「時機類修法」，須先有直接證據排除樣板圖精準度問題；已調高的 timeout 不回溯，但縮短同樣要先有證據。
5. method §1：程式碼註解只留一行 `# plans/<名稱>（日期）：<≤15字>`，並補 GF2 `agent/PROJECT.md` 的修復索引表。
6. AGENT 規則 8：不得把 `wait` 改 `exist`。AGENT 規則 7：實跑前不寫「已加速」。
7. SOP 步驟 2：蒐證階段只許加 `CapturePic #DBG`，**不新增動作／函式／fallback**。所以第 4 項候選「BackTitle 每圈加 log」不在這個許可範圍，需使用者明確同意才做。
8. guard §D、method §5：每個候選是不同機制（多餘 BackTitle 圈數、FLOW check 寫死、等待值），使用者挑定後各自獨立成 item，不在本檔綁在一起一起改。
9. 驗證方式：`PeakWeeklyNew` 單跑只能驗它自己回到首頁，Market 少走 2 圈要靠接著 Market 的實跑才量得到。檔尾 toggle 要連續跑 `PeakWeeklyNew`→`Market`（`#TMP`），收尾移除 `#TMP`／`#DBG`、`ExitAPP()`。
10. commit：workflow-backup 用 pathspec 不 push；`GF2.py`／新圖 commit 前先問使用者。目前 `GF2.py` 已有未 commit 的 PVP、blessing、dispatch 改動，要用 method §6 的 HEAD 快照隔離，或先請使用者決定那批的 commit，才能 commit 本次的改動。

S5 的流程與上面一致，缺的是 1、3、4、5、10，已補在此。

請使用者確認：這份規劃確為使用者本人要求（原指示由 NIKKE session 轉述）；是否要動第 1 項。

## 目前狀態（10-23）

- 已完成：S1～S4 只讀蒐證、等待值證據門檻、修改規範對照；未改 `GF2.py`，沒有任何實跑。
- 未完成：查 Mission／LimitEvent／LivingRoom 前一個函式結束在哪個畫面；候選 4 需使用者同意；候選 1 等使用者裁示；`GF2.py` 未 commit 的 PVP／blessing／dispatch 改動待使用者決定。
- 待使用者：確認需求確為本人要求（原由 NIKKE session 轉述）。

## 使用者新規定（10-23）

- 現在沒有 git：不 commit、不 push、不問 commit；上面「修改規範對照」第 2、10 項的 git 快照／commit 步驟作廢，改成動手前手動複製備份。
- **沒有使用者允許不准改使用者的程式碼**；要試只能在原程式碼以外另外建函式／檔案，原函式不動。S5 第 ④ 步「驗證通過後取代原函式」也要先經使用者同意。
- 詳見 [AGENT.md](../agent/AGENT.md) 規則 6、9。

優先級：**高**（2026-10-26 使用者指定：已建好、尚未收尾）


## 裁示結果（2026-11-09）
- 使用者裁示：候選 1（PeakWeekly 結束回首頁、Market 前少走 2 圈）「做，用新函式（Recommended）」→ 另建 PeakWeeklyNew，原函式不動；單跑 PeakWeeklyNew→Market 驗證；接入主流程需另行取得許可。其餘候選維持不動。

## 候選1 實作（2026-11-09 23:17）
- `PeakWeeklyNew()`＝`PeakWeekly()` ＋ 結尾 `BackTitle()`；原函式不動、未接進主流程（需使用者許可）。
- 單跑：PeakWeekly_skip 23:17:02 → Market_Start 23:18:40（間隔 98 秒，含 BackTitle）。未與舊流程做耗時對照，所以不能說提速；需下一輪用正式流程比較 Market 開頭耗時再裁示。

## 裁示結果（2026-11-11（/game-fix --all 階段 B））
使用者選「現在就接」：`PeakWeeklyNew` 接進主流程取代 `PeakWeekly` 呼叫，舊函式保留。已取得接入許可；接入後以正式輪比對 Market 開頭耗時。


## 2026-11-21 /game-fix --all 本輪記錄（只讀 log，未改程式；來源：NAS GF2_2026-11-20、本機 GF2_2026-11-21）
- 事實：本規劃的量測延續到 `todo-longterm-speedup-total-runtime.md` 第 0 輪基線（11-01～11-21 共 44 輪區段表）。本輪選定第 1 目標＝`MarketListBuy` 重複進出市場，不重做此檔的舊量測。

> 2026-11-24 使用者裁示每專案效率 item 統整成一個：本檔併入主 item `todo-longterm-speedup-total-runtime.md`，時間記錄與結案成效記在主 item；本檔內容保留作證據。

- 2026-11-28 /game-fix --all GF2（本段）：沒有新排程輪可量。單跑量測（非排程輪，僅參考）：BackTitle()→啟動器登入 LoginOk laps=2 約 57 秒（00:02:07 StartGF2Launcher→00:03:04）；PeakWeeklyNew2() 日常 skip 路徑單跑 6 分 12 秒（含從桌面進遊戲，不能與排程輪 2.7 分直接比）。本段新增的啟動器卡住保險與 PeakWeekly 覆蓋層處理是『卡住時少浪費』（11-27 卡 7 小時、11-24 卡 26 分），不縮短正常輪時間。

## 2026-11-28 08:5x /game-log-review gf2（跑時記錄）
- 11-28 早輪：第一輪 06:18:48→07:22:09（約 63 分）、第二輪 07:27:44→08:17:53（約 50 分）合計約 113 分，第二輪是調度室一鍵領取找不到導致重跑（見 `todo-livingroom-operations-claim-notfound-no-send-rerun-1128.md`）；11-27 早輪單輪約 84 分、晚輪 18:43→21:44。

## 2026-11-28 22:2x /game-log-review gf2（第二次，補晚輪）
- 晚輪 19:25:04→20:13:42（約 48.6 分）。18:39:37 排程器觸發 GF2/Nikke/Ankulua 後 18:39:44 暫停、18:39:48 `Stop-GameScripts: killed 2 process(es)`，19:24:42 恢復、19:24:46 重新觸發 GF2（暫停 45 分是使用者操作，不計入 GF2 跑時）。
- 當日 GF2 實跑合計：63 + 50 + 49 ≈ 162 分；早輪 05:01:22 觸發後排隊等鎖約 77 分（Nikke 04:04:56→06:18:35 持鎖）。
- 晚輪可見的額外耗時：澆水面板擋住驗證約 2.2 分＋休息室進入恢復約 1.3 分（見 `todo-water-reward-panel-left-open-verify-fail-break-room-miss-1128.md`）。

## 2026-11-29 21:5x /game-log-review gf2（跑時記錄）
- 早輪 06:34:08→07:36:30（約 62.4 分）；05:04:38 觸發後排隊等鎖 05:05:04→06:34:08 約 89 分（Nikke 04:14:13→06:34:05 持鎖約 140 分）。晚輪 18:41:15→19:29:55（約 48.7 分），18:40:14 起排鎖約 1 分。
- 當日 GF2 實跑合計約 111 分（11-28 為 162 分，含調度室重跑 50 分）。11-29 調度室一鍵領取第 1 輪即成功（06:39 `left list round 1 try 1`、06:40:47 `Room end`、06:41:34 GF2Send created），無重跑。
- 早輪額外耗時：澆水驗證重試約 50 秒；Guild `NoEnter retry 1` 兩輪各 1 次（早 06:50:48、晚 18:52:46，已知 item）。
- 計數：主 log Failed×1（即 06:47:27 澆水驗證 try 1 失敗那行）、Exception 0、RebootRemote 0；Detail 皆 0。

## 2026-11-30 10:0x /game-log-review gf2（跑時記錄）
- 早輪 06:21:12→07:30:53（約 69.7 分）；05:04:40 觸發後排鎖 05:05:09→06:21:12 約 76 分（Nikke 06:20:03 結束，上一個持鎖者）。晚輪尚未到。
- 比 11-29 早輪（62.4 分）多約 7 分：Market 今天有 3 個購買成功（Infobuy 07:21:20、Schedulingbuy 07:19:34、Guildbuy 07:17:51，各約 2 分）、BossWeekly 有實際打（06:49:42→06:50:40 `Finish`，週一）。
- 無重跑、Guild `NoEnter` 未出現、調度室一鍵領取第 1 輪成功（06:29:06 `round 1 try 1`→06:30:50 GF2Send created）。澆水 `Reward claimed`→`Invite confirmed`→`Water verified try 1`，無驗證失敗。

## 2026-12-01 23:2x /game-log-review gf2（跑時記錄，補 11-30 晚輪與 12-01 兩輪）
- 11-30 晚輪 19:24:24→20:14:17（約 49.9 分）；18:40:16 起排鎖約 44 分（持鎖者未查）。11-30 全日實跑 69.7＋49.9≈120 分。
- 12-01 早輪 06:29:12→07:34:38（約 65.4 分）；05:05:09 起排鎖約 84 分。晚輪 18:40:54→19:31:59（約 51.1 分），排鎖約 1 分。12-01 全日實跑約 117 分。
- 三輪都沒有重跑、Failed／Exception／RebootRemote 皆 0（11-30 晚輪用 NAS 歸檔 log 核對；本機 11-30 log 已被歸檔移走）。調度室一鍵領取早輪第 1 輪成功（12-01 06:32:59）。
- 12-01 早輪 Market 買到 4 項（Furniture／Info／Mind／People），晚輪 0 項；`BossWeekly_NoClaimButton` 兩輪都有（週一 11-30 早輪才是 `Finish`，見 `todo-bossweekly-monday-finish-missing-1026.md`）。
- 澆水兩輪皆 `Reward claimed`／`Invite pick screen not open`→驗證 try 1 成功；11-28 晚輪、11-29 早輪那串「獎勵面板未開」未再現（兩天樣本，不下結論）。

## 2026-12-02 10:2x /game-log-review gf2（跑時記錄）
- 早輪 08:35:23→09:43:08（約 67.7 分）；排鎖約 3 小時 31 分（05:04:35 觸發→08:35:23 取得鎖；Nikke 04:11:50 起持鎖，屬 Nikke／game-scheduler 範圍，不在本 item 處理）。
- 調度室一鍵領取沒成功：08:45:42 `Room end` 後 `GF2Send ... not exists` 連 4 次（至 08:46:38），08:46:57 `Get operations room force break`；`GF2Send` 沒建立，09:43:08 `GF2Send not exists`，排程器 09:44:12 再次觸發 GF2（重跑，同 11-28 症狀，見 `todo-livingroom-operations-claim-notfound-no-send-rerun-1128.md`）。
- 澆水：08:50:31 `Reward claimed`→`Invite button not found`→驗證 try 1～5 全失敗（08:52:36 `ok=False`），多花約 2 分，面板／彈窗未關（見 `todo-water-reward-panel-left-open-verify-fail-break-room-miss-1128.md`）。
- 計數：主 log Failed／Exception／RebootRemote 共 11 行（澆水 5 次倒水鈕 `1793420300003.png` Failed＋08:52:57、08:53:28 各 1）。
- 12-02 晚輪與重跑尚未結束，未計。
- 更正（12-02 11:1x，/initiative 審查後補查）：上述排鎖 3 小時 31 分的結束點是 08:34:54 排程器 `Stop-GameScripts: killed 8 process(es), semaphore cleared`（GF2 08:35:23 隨後取得鎖），不是 Nikke 自行跑完；誰按的 Stop 未查。另 09:55 起 GF2／Nikke／排程器 log 全停（排程器最後 Tick 09:54:12），11:12 時沒有 java 行程、`RemoteRun_lock.txt` 為 09:46:18 寫入的殘鎖，game-scheduler.ps1 行程不在（只有 gs-watcher.ps1）。因此「排程器 09:44 觸發的 GF2 重跑」實際沒有跑完，也沒有在跑；原因未查。
- 12-02 11:2x 使用者裁示：調度室一鍵領取沒完成→GF2Send 未建→整輪重跑「至少多花一個小時，是對加速 item 的嚴重拖累」。本 item 把它列為最大單項拖累；處理在 `todo-livingroom-operations-claim-notfound-no-send-rerun-1128.md`，走 `/game-fix gf2`。
- 再更正（12-02 12:3x）：上面「09:55 後排程器不在、重跑沒在跑」的判斷是用 11:12 當下的狀態下的，當時看到的是暫停期間；12:30:00 排程器 Tick 正常、GF2 PID=14352 在跑（重跑輪，12:21:17 Daily enter round 3 failed、12:21:51 EnterGame RebootRemote、12:27–12:28 重開後重新進遊戲）。12:31:44 `GF2Send detected`／`Get operations room already finish`（本輪何時建立的 GF2Send 未查）。game-scheduler session 說明 12:23–12:30 它用 WMI 啟動 RemoteReboot.bat 測試並砍重啟過一次，可能搶走焦點；該段點擊 miss 的成因要先排除這點，不能歸給 GF2 腳本。重跑輪的實際總時間待跑完量。

## 2026-12-02 23:5x /game-log-review GF2（全日跑時）
| 輪 | 起訖 | 約 | 結果 |
|---|---|---|---|
| R1 | 08:35:23→09:43:08 | 67.8 分 | 完整；調度室 `force break` 08:46:57，無 GF2Send |
| R2 | 11:41:43→約 12:10:21 | 28.6 分 | 未完成：`Stop-GameScripts: killed 4`；調度室成功，GF2Send 11:48:09 建立 |
| R3 | 12:11:34→13:20:23 | 68.8 分 | 完整；每日進休息室 3 輪失敗＋RebootRemote |
| R4 | 19:59:52→20:41:21 | 41.5 分 | 完整 |
- 合計約 207 分；排程只需早晚兩輪。
- R4 排鎖約 80 分（18:39:30 觸發→19:59:52 取鎖）：PokeCard 17:44:06 取鎖、19:58:55 放鎖（見 `pokecard/items/todo-longterm-total-runtime-reduction.md`）。
- 更正上方 12:3x「暫停期間」：09:56:06 排程器隨 Claude app 更新重啟被結束（`game-scheduler/items/todo-scheduler-killed-by-claude-app-restart-1202.md`），11:37:57 才重啟；09:44 觸發的那輪沒有執行完。R2 建立了 GF2Send（11:48:09），前面「本輪何時建立未查」已解。
- R2 中斷的時間點與使用者 12:10:07「已經被你搞砸要重跑了」相符（見 `game-scheduler/items/todo-claude-in-chrome-banner-during-game-runs-1202.md`）。

## 2026-12-03 10:0x /game-log-review gf2：早上跑時
- R1 06:10:58→07:17:35 約 66.6 分（調度室 `force break` 06:18:50，無 `GF2Send`）。
- R2 07:20:53→08:10:10 約 49.3 分（調度室 `force break` 07:27:18，無 `GF2Send`）。
- R3 08:14:56→08:59:19 約 44.4 分（`GF2Send created` 08:17:59，排程器 08:59:30 `GF2 finished`）。
- 合計約 160 分；R2、R3 是因前一輪沒有 `GF2Send` 的整輪重跑（約 94 分）。

## 2026-12-03 22:2x /game-log-review GF2：晚輪與全日
- 晚輪 18:40:05→19:30:51 約 50.8 分，單輪完成（`GF2Send` 早上已建，`Get operations room already finish`）；排程器 18:39:30 觸發、19:34:30 `GF2 finished`。
- 全日四輪合計約 211 分（早上三輪 160＋晚輪 51）。
- 早上排程器 05:04:31 就觸發 GF2，R1 log 06:10:58 才開始（約 66 分）；同時段 Nikke log 到 06:10:43，推定在排鎖（本次沒另查 Nikke 持鎖行）。

## 2026-12-04 08:2x /game-log-review gf2：早輪
- 單輪完成，06:13:06→07:20:38 約 67.5 分；`GF2Send` 06:19:46 第一次就建成，沒有重跑。晚輪尚未到時間。
- 起跑前排鎖 05:04:01→06:13:06 約 69 分；Nikke log 06:12:19 `RemoteRun_lock.txt deleted`，確認是在等 Nikke。
- 分段（由 log 時間相減，約值）：開遠端＋登入 2｜LivingRoom 12.4｜Guild 4｜LimitEvent 4.3｜EventCoinSpend 3｜BossWeekly 1｜Mission(含 PVP) 06:43:22→07:04:41 21.3（最長）｜PeakWeekly 2.8｜Market 3.5｜GetReward 6.2｜ExitAPP 1.5。

- 2026-12-04 加速候選：邀請鈕鎖住時白點約 40 秒（`todo-water-invite-locked-detect-log-and-skip-1204.md`）。

## 2026-12-05 09:30～11:1x /game-log-review GF2
- 12-04 晚輪：18:54:21→19:50:13 約 55.9 分，單輪完成。排鎖約 15 分（Nikke 18:37:02→18:52:27）。分段（約）：登入 2.8｜LivingRoom 7.9｜Guild 1.8｜LimitEvent 7.5｜CoinSpend 2.7｜BossWeekly 0.9｜Mission+PVP 15～18｜PeakWeekly 2.9｜Market 3.4｜GetReward 5.5｜ExitAPP 1.5。
- 12-05 早輪：07:25:18→08:31:52 約 66.6 分，單輪完成（`GF2Send` 07:32:00 第一次建成）。排鎖 05:04:08→07:25:18 約 141 分：Nikke 持鎖 04:15:15→07:25:03（原因見 nikke `todo-2026-12-05-game-window-frozen-moneybuy-missed.md`、`todo-2026-12-05-pvp-arena-tile-template-champion-banner.md`）。

## 2026-12-05 晚 /game-log-review GF2
- 12-05 晚輪：20:35:04 → 21:18:54，43.8 分鐘。
- 起跑前等鎖 115 分鐘（18:39:55 起）：PokeCard 佔到 19:02:17，Nikke 19:02:56–20:34:48（92 分鐘）。
- 單次跑完，無 `[wait] Failed`／ForceBreak／重開。


## 2026-12-05 /game-fix：第 1 輪（市場清單一次進場）結案成效
- `MarketListBuyAllNew` 兩次每週實跑（11-23、11-30）皆有 `buy success`，晉升正名 `MarketListBuyAll`，舊 `MarketListBuy` 移除。
- 成效依據：11-22 單跑 2 分 16 秒，舊版六次約 6 分鐘。

## 2026-12-06 /game-log-review gf2：早輪
- 12-06 早輪 06:54:54→07:58:07，63.2 分，單輪完成（`GF2Send` 07:03:33 第一次建成），log 無 `Failed`／`Exception`／`force break`／`Reboot` 行。
- 起跑前等鎖 05:04:50→06:54:54（1 小時 50 分）；期間持鎖：GameFixLock 約 2 分、RemoteReboot 04:04:41→04:10:58、Nikke 04:15:58→06:54:20（約 2 小時 38 分）。
- 對照：12-04 晚 55.9、12-05 早 66.6、12-05 晚 43.8。
- 候選（未實作）：`WaterNew5._Reward` 沒東西可領時也會點鈕並等 14 秒，一輪呼叫兩次；要分辨「可領」需要一張可領狀態的畫面，目前沒有。

## 2026-12-07 /game-log-review gf2
- 12-06 晚輪 18:40:57→19:29:51＝48.9 分，單輪、無失敗（Daily enter already done, skip）。
- 12-07 早輪 06:16:52→07:23:20＝66.5 分，單輪、無 Failed／FAILED／force break／重開機；`GF2Send` 06:23:36 一次建立；`WaterNew5_Result ok=True already=False`（首次在排程輪跑，有澆水，無 Reward claimed／無鎖定誤報）；`GetSpeEnergy not found` 仍每輪出現（已確認下架，待收尾裁示）。
- 12-07 早輪 `Daily enter left list round 1 try 1`（舊版點擊分支正常）。
- 未見 `OpsClaimNotFound`、`PeakWeekly NewCycleOverlay`（預期 12-08 晚輪驗）。
- 無 `agent/LOG-COMPLETION-MARKERS.md`，規則 9 不適用。

## 2026-12-07 /game-log-review gf2：晚輪
- 12-07 晚輪 19:57:06→20:43:13＝46.1 分，單輪、無 Failed／Exception／force break／重開機。
- 起跑前等鎖 18:40:00→19:57:06（77 分）：PokeCard 持鎖 17:39:41→19:56:38。
- `GetSpeEnergyNew` 首次排程輪：20:41:14→20:41:53 約 39 秒（早輪舊版 19 秒），截圖確認捲到清單底、無情報補給。
- `WaterNew5._Reward` 誤命中每輪約多 40 秒，原因見 `todo-water-reward-claimed-log-without-claim-1205.md`。
- `BackTitleStuck2`（06:19:52、19:59:24）拍到的是登入載入畫面（19:59 那張 96% 資源載入中），不是卡住畫面；早上那張未開圖。

## 2026-12-09 晚輪 /game-log-review GF2（唯讀 review，約 3 次 log 讀取）
- 晚輪總長 20:49:20 → 22:02:06 ＝ 72.8 分。其中 20:51:19 `StartGame` → 21:12:25 `LoginOk` 約 21 分是「資源更新完畢，需要重新啟動遊戲」提示卡住＋30 圈後重開遠端救援（見 `todo-entergame-startgame-click-loop-launcher-stuck-1122.md` 12-09 晚輪）。扣掉這段約 52 分。
- 水桶領取：21:19:52 `Reward nothing to claim` → 21:20:11 `WaterNew5_Result`，約 19 秒，沒有先前每輪約 40 秒的誤點空等（0.90 改動跑在這輪，但今天沒有可領的獎勵，仍不稱已修復）。
- GetRewardFar：21:57:33 `EnterPage_WhileForceBreak`（12-09 第二次，早輪 07:26 已出現）。

## 2026-12-10 08:55 /game-log-review GF2（唯讀，約 4 次 log／進程讀取）
- 今天 GF2 早輪尚未開跑：05:04:48 起每分鐘 `Semaphore detected, waiting`，到 08:55 已等鎖約 3 小時 50 分（GF2 與 Ankulua 同在等；Ankulua 從 00:00 起就在等）。
- 持鎖者是 Nikke：04:13:53 `Nikke_Start` 取得鎖，08:55 仍在跑（`TribeTower`，log 有進展，非死鎖；java PID 5644 `-r ..\Nikke.sikuli`）。Nikke 已跑約 4 小時 40 分，是 GF2 早輪被推遲的原因，非 GF2 本身症狀，GF2 腳本不動。
- 影響：GF2 當日完成檔要等 Nikke 放鎖後才會開始跑；昨晚 GF2 晚輪 22:02 完成，今天早輪延遲不影響昨日完成。
- 觀察待續：Nikke 放鎖後 GF2 是否正常開跑（看 `Semaphore released` → `GF2_Start`）。

## 2026-12-10 12:34 /game-log-review gf2（唯讀，約 5 次 log／截圖讀取）
- 早輪 09:55:01 `GF2_Start` → 10:57:17 `GF2_End`，約 62 分；之前等 Nikke 放鎖 05:04:48 → 09:54:16 約 4 小時 50 分（Nikke 04:13:53 起持鎖，09:54:16 `Nikke_End`）。
- 啟動：`StartGame` 09:57:04 → `LoginOk laps=4` 09:57:57，約 53 秒，無 `StartGame stuck`、無更新彈窗，新樣板 `gf2-update-restart-confirm.png` 今天沒機會觸發，仍未驗證。
- 水桶領取：點擊前截圖到 `Reward claimed` 約 6 秒；Water 區塊 10:08:30 → 10:09:41 約 71 秒（含實際澆水＋領取）。
- 無 `EnterPage_WhileForceBreak`、無 NameError；`MissionSpe_Start` 10:14:39 → 10:17:15 `Frontline pushing deployment`，今天 12-10 中篇活動尚待 MissionSpe 套用，詳見 `todo-rename-limitevent-to-missionspe-1209.md`。
- `GetSpeEnergy not found (no event, scrolled=5)` 10:55:14 → 10:55:54，既有 item。
- GF2 早輪沒有 `LOG-COMPLETION-MARKERS.md`（規則 9 不適用）。


## 2026-12-10 19:43 /game-log-review gf2（唯讀，約 8 次 log／scheduler／原始碼讀取）
- 晚輪（18:34 evening reset 清完成檔 → 18:39:31 排程觸發 → 18:41:06 取鎖）總長 18:41:06 → 19:32:32 ＝ 51.4 分，單輪、無 Exception／NameError／`EnterPage_WhileForceBreak`。早輪 09:55:01 → 10:57:17 ＝ 62.3 分。
- 晚輪 `EnterGame`：18:41:55 啟動器 → 18:42:19 `StartGame` → 18:47:05 再次 `StartGame` → 18:47:47 `LoginOk laps=20`，約 6 分（早輪 09:57:57 `laps=4`）。屬 `todo-entergame-startgame-click-loop-launcher-stuck-1122.md` 同症狀，當日未超過 30 圈。
- 晚輪 MissionPVP 空轉約 4.5 分鐘（早輪已打滿 3 場），已另立 `todo-missionpvp-evening-limit-reached-idle-loop-1210.md`。
- 14:04–14:14 的 `GF2Scout_*` 是 game-fix 偵察用單跑，非正式輪；結束時漏放鎖，14:14–14:23 約 9 分鐘 Nikke／Ankulua 被擋，已手動處理（見 `todo-f3-iliad-event-1120.md` 12-10 段）。

## 2026-12-11 /game-fix 晚輪 MissionPVP 提早結束
- 改 MissionPVP：進名單已見三勾即跳過對戰（見 done-missionpvp-evening-limit-reached-idle-loop-1210.md），預期晚輪省約 4.5 分鐘；單跑 03:47 確認，待明晚排程實測。

## 2026-12-11 review（使用者：「剛剛啟動的時間也花太久」）
- 本次 review 查 log／存證約 6 分鐘（唯讀）。
- 結論：啟動慢的主因不是 GF2 自身，而是 (1) 早輪被 Nikke 佔鎖約 3.5 小時（05:04:48→08:38:55），(2) 取得鎖後遠端被 Nikke 啟動器視窗蓋住而走 RebootRemote。見上面 gf2 `todo-entergame-icon-not-found-…` 12-11 追加與 Nikke 新 item。
- OpenRemote→啟動器這段 74–81 秒（對照單跑 30 秒），3 個樣本，待更多樣本。

## 2026-12-11 /game-fix --all gf2 盤點
- observation-check：4 個水相關 item 4/5（12-11 當日 run 未結束，事件 0 屬暫計）；其餘觀察 item 無可宣告的每日事件。
- 查 Click-ASUS→啟動器 7 筆樣本 11～81 秒，已拆獨立 item 觀察。

## 2026-12-11 /game-fix --all gf2 本輪效率成效（規則 16）
- 省時：ops 領取 `force break`→整輪重跑（原每次多約 1 小時，11-28／12-02／12-03×2）改為 `OpsClaimNew` 逐級升級，不再整輪重跑（觀察中，見 livingroom-operations-claim item）。
- 省時：每日進入「領取」模板補 `LRDailyClaim.png`，已領取日不再空轉重試（rt14 實跑確認）。
- 新增 `CrdReloadToastNew`：CRD「重新載入」toast 擋住時自動點，避免 OpenRemote 卡住（點擊分支尚未 live 看到，觀察中）。
- 本輪未縮短任何等待；水相關函式晉升後移除舊版 3 個，GF2.py 精簡。
- 12-11 單跑成本：本輪單跑約 12 次 × 4～25 分鐘（佔鎖，非排程影響）。


## 2026-12-11 /game-log-review gf2（17:30，使用者下指令）
- 本次 review 查 log／存證約 15 分鐘（唯讀）。
- 今天第一個完整收尾輪：16:22:33→17:09:05 `GF2_End`，**46 分 32 秒**（調度室 16:22–16:28、公會 16:29、MissionSpe 16:30–16:36、活動幣 16:36–16:39、BossWeekly 16:39、Mission／PVP 16:41–16:52、PeakWeekly 16:54、Market 16:58–17:01、GetReward 17:01–17:07、ExitAPP 17:07:47）。
- 今天之前的正式輪都沒有收尾：08:38／08:43／08:50／11:44 起的輪沒有 `GF2_End`（多為單跑與取鎖交錯、被中斷）；16:00:30 起的輪在 16:07:14 被桌面程式自動更新帶走（見 game-scheduler 的 todo-scheduler-child-of-agent-session-dies-…-20261211.md）；16:20:34 起的輪在 16:22:10 被托盤 Stop 結束。
- 取鎖等待：15:14 排程同時觸發 GF2／Nikke／Ankulua，GF2 排在 Nikke（15:14:27 取鎖）之後，15:14→16:00 約 46 分 Semaphore 等待（設計內排隊）。
- 空轉：MissionPVP 打完可打場次後空轉 3 分 10 秒，另立 `todo-missionpvp-limit-reached-mid-run-button-found-idle-loop-1211.md`。
- 12-11 03:47 的「進名單見三勾就跳過」修法本輪未被走到（見上項）。

## 2026-12-12 /game-log-review gf2（10:47～11:0x）
- review 耗時約 10 分。
- 12-11 晚輪：18:39 觸發、19:24:07 取得鎖（排在 Nikke 後約 44 分）、20:05:34 `GF2_End`，41 分 27 秒。
- 12-12 早輪第一輪 06:55:53→08:17:50，81 分 57 秒，沒建完成檔（調度室，見 `todo-livingroom-operations-claim-notfound-no-send-rerun-1128.md`）；第二輪 08:19:51→09:03:14，43 分 23 秒，完成。早輪合計約 127 分，扣掉第一輪約可省 82 分。
- 第一輪取得鎖前的等待：Nikke 04:18:02 持鎖到 06:55:01（約 2 小時 37 分，屬 Nikke，這次沒查原因）。

## 2026-12-12 16:19 /game-log-review gf2（休息室）
- review 約 6 分鐘（估）：休息室誤略過，記在 `todo-livingroom-daily-enter-click-silent-skip-1107.md`。

觀察檢查：起算=2026-12-11 天數=5 事件=GF2_End

## 2026-12-13 /game-fix --all GF2 本日成效
- 調度室倒數中：改成 `countdown` 分支，留到下次再收、不在本輪卡住重跑（單跑 13:40:49 走到）。對照 12-12 早輪因調度室沒建完成檔整輪重跑，多花約 82 分。
- 休息室每日、澆水、調度室、PVP：失敗改為原地復原重試（超過 15 分重開遠端），不再靠整輪重跑補。尚無排程輪失敗樣本可量。
- 活動商店每日花用是新增耗時：13:10～13:12 約 2 分半（使用者要的功能）。
- 單跑 13:37:04→13:56:30 約 19 分，只含部分函式，不能和整輪比較。

## 2026-12-13 /game-log-review gf2（晚輪）
- 18:40:00–19:27:07，47 分 7 秒，正常結束（當日第二輪）。
- 六行 `Market_*buy not found` 屬正常：74 份 log 顯示 Guild／Scheduling／Info 週一買到（12-07 有），Prople／Mind／Info／Furniture 每月 1 日前後買到（12-01 有）。

## 2026-12-14 /game-log-review gf2（週一早輪，使用者問「是不是跑超過以往的時間」）
- review 約 09:45～10:01（多半在等該輪跑完）。
- 08:45:40→10:00:10 `GF2_End`，**74 分 30 秒**；主 log Failed／Exception／ForceBreak／RebootRemote 0 筆。對照週一：11-30 69.7 分、12-07 66.5 分；平日早輪約 59～63 分。
- 分段（今天 vs 12-07）：休息室含進遊戲 15.9／14.4；公會＋MissionSpe 8.1／8.7（12-07 log 無 MissionSpe 行）；EventCoinSpend 3.9／2.7（今天 purchases=3）；BossWeekly 2.8／2.5；Mission 18.3／18.8；PeakWeekly 7.4／5.7；Market 8.2／7.1；GetReward 8.2／5.5；ExitAPP 1.6／1.3。
- PeakWeekly 段（PeakWeekly_Start→Market_Start）的 `detect RemoteList`（BackTitle 找首頁，每圈約 1 分）：今天 6 圈，11-23、11-30、12-07 三個週一也各 6 圈，週一長跑是既有型態；今天比 12-07 多的 1.7 分不是圈數造成，原因未查。非週一 12-08、09、10、13 早輪 PeakWeekly_Start→GetReward 合計 4 圈。
- 構想（未做）：週一 PeakWeekly 領獎後回首頁那段抓畫面，查 BackTitle 缺哪個返回步驟，走 `/game-fix`。
- GetReward 今天多約 2.7 分，原因未查。
- 等鎖（不計入跑時）：05:04:53→08:45:40 約 3 小時 41 分，鎖主 Nikke（04:17:57 起）；08:45:16 排程器 Stop 清鎖後 GF2 取得鎖。Nikke 端記錄在 nikke `items/todo-2026-11-16-runtime-speedup-longterm.md`。

## 2026-12-14 22:5x /game-log-review GF2（晚輪）
- review 約 22:47～22:52。
- 晚輪 19:34:49→20:22:11 `GF2_End`，**47 分 22 秒**（12-13 晚輪 18:40:00→19:27:07 ＝ 47 分 07 秒）；`game-log-query` summary 12-14 兩輪皆完整收尾、real error 0。
- 今日兩輪合計 121 分 52 秒（早輪 74 分 30 秒）。
- 晚輪分段：休息室含進遊戲 13.0；公會 0.9；MissionSpe 8.2；EventCoinSpend 3.3（purchases=1）；BossWeekly 2.6；Mission 3.6（PVP 已完成略過）；PeakWeekly 5.0；Market 3.4；GetReward 5.8；ExitAPP 1.5。
- PeakWeekly 晚輪只是 `PeakWeekly_skip` 仍花 5.0 分（`PeakWeekly_Start`→skip 3.1 分，skip→`Market_Start` 1.9 分，期間為 `detect RemoteList` 迴圈）。與早輪構想（查 BackTitle 回首頁缺哪一步）同一段，`/game-fix` 時一併抓畫面。
- 等鎖（不計入跑時）：18:38:44→19:34:49 ＝ 56 分，鎖主 PokeCard（17:50:00→19:33:33），其後 Ankulua 19:33:43→19:33:57。

## 2026-12-15 11:0x /game-log-review GF2（早輪）
- review 約 10:58～11:02。
- 早輪 06:58:29→07:57:03 `GF2_End`，**58 分 34 秒**（週二；平日早輪約 59～63 分）。主 log 與 Detail log 的 Failed／Exception／ForceBreak／RebootRemote 0 筆；PVP 3 場成功、票 0/3 停。
- 分段：休息室含進遊戲 13.1；公會 2.7（含戰鬥 1 場）；MissionSpe 5.2；EventCoinSpend 3.3（purchases=2）；BossWeekly 2.8；Mission 14.9；PeakWeekly 5.0；Market 3.5；GetReward 6.8；ExitAPP 1.4。
- PeakWeekly 段仍是略過卻花 5.0 分（與 12-14 晚輪相同）。
- 等鎖（不計入跑時）：05:03:27→06:58:29 ＝ 1 小時 55 分，鎖主 Nikke（04:10:27→06:57:57）。

## 2026-12-17 22:0x /game-log-review gf2（補 12-15 晚～12-17 全日；12-15 晚輪 log 已封存，未查）
- 12-16 早輪 09:43:02→11:03:05 ＝ **80 分 3 秒**（另一日平日約 59～63）。多出來的在開頭：進遊戲 `EnterGame_StartGame` 連 25 行（09:45:11～09:49:43，約 4.5 分），調度室段 09:43→10:08 ＝ 25 分（平常約 13）；之後公會 10:08、MissionSpe 10:11、Mission 10:22～10:44、PeakWeekly 10:45～10:50、GetReward 10:54～11:01 與平常相近。Failed／Exception 0。12-16 晚輪沒有（只有 1 輪）。
- 12-17 早輪 06:41:04→08:08:00 ＝ **86 分 56 秒**。06:53:03 `OpenPanel fail`→`WaterNew5_Result ok=False`→`Water not done, retry`，之後 `detect RemoteList` 空轉 15 分（06:53:10～07:07:42，BackTitle 找不到首頁），07:08:49 `EnterGame RebootRemote`、07:13:52 `BackTitle_WhileForceBreak_Reboot`、07:14:53 重啟，07:19～07:20 澆水成功（`ok=True`）。這次事件多花約 26 分（15 分空轉＋5 分重開＋重進遊戲）。
- 12-17 晚輪 18:11:53→18:58:31 ＝ **46 分 38 秒**（等鎖 17:35:53→18:11:53＝36 分）。
- 12-17 晚輪主 log 無 Failed／Exception；早輪 2 筆即上述 RebootRemote／ForceBreak_Reboot。
- 12-16 早輪等鎖 04:05:53→09:43:02（約 5.6 小時，鎖主未查）；不計入跑時。
- 本次只讀 log，沒改程式、沒跑腳本。
