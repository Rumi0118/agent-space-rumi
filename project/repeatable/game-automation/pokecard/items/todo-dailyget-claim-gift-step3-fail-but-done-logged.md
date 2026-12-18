# TODO — account1 每日禮物沒有確實領取：`_claim_free_gift()` step3 失敗仍記 `daily_get done` 並回 True（2026-10-10 發現）

## 現況（純事實，2026-10-11 使用者回報後查 log＋截圖）

使用者 2026-10-11 回報「檢查發現 account 1 每日禮物沒有確實領取完成」，並附手機畫面：account1 的「商店／兌換處」每日禮物區，「免費」按鈕仍在、右上有紅色驚嘆號。

2026-10-10 run（15:02:11–17:27:07）detail log，account1 `daily_get` 的實際序列：

- 17:13:25 / 17:13:53 / 17:14:31：三次 `ClaimFreeDailyGift fail`（`run EnterShopRedeemPanel` Found 後，`P(1780569059301.png) S:0.8` 10 秒 Not Found）。account2 在 17:08:44 / 17:10:11 / 17:11:38 也各有一次同款 `ClaimFreeDailyGift fail`，之後 17:13:05 成功。
- 17:15:15 第四次：`detect EnterShopRedeemPanel` → `1780569059301` Found（17:15:20）→ step2 `1780563002355.png`（禮物圖）`[wait] Found`（17:15:24）→ step3 `1780563024597.png`（OK 按鈕）`[wait] Failed`（17:15:34，10 秒）→ 17:15:43 `daily_get done`。
- 截圖 `Detail\171534_1780563024597.p.png`（step3 失敗瞬間）：account1 視窗仍在商店畫面，**沒有確認對話框**，「免費」按鈕與紅色驚嘆號仍在。
- 其後 account1 沒有再進 `daily_get`（flow_done=True）。

對照 2026-10-09 run（NAS）：account2 16:47:58/16:48:02、account1 16:48:51/16:48:55，step2、step3 皆 Found，各自 `daily_get done`。

程式碼（`PokeCard.py` `_claim_free_gift()`，約 869–876 行）：`step2`、`step3` 的回傳值被存進變數但沒有任何判斷，之後無條件 `BackTitle(acc)` → `write_log('daily_get done')` → `return True`。所以 step3 失敗也會被當成「已領取」，外層 `flow_done` 為 True，`daily_get()` 回 True，不重試。

## 尚未查證（不是結論）

- step2 click 後為何沒有跳出確認對話框（click 沒生效／對話框延遲超過 10 秒／畫面其他狀態），沒有證據。
- 17:13–17:14 三次 step1 Not Found 與 17:15 這次 step3 Failed 是否同一原因，沒有證據，分開記錄。
- 今天（10-11）這個「免費」未領取的狀態是否就是 10-10 這次遺留，還是 10-11 的 run 又發生，需查 10-11 log（本機 0AutoLog 目前無 10-11 檔）。

## 待裁示

是否修 `_claim_free_gift()`（例如 step3 失敗時回 False 讓 flow 重試）——動手前須先過 `sikulix-maintain-checklist.md`（群組 3、5），尚未做。使用者尚未裁示。

## 2026-10-11 處理經過（`/project-run`，Contract：`plans/pokecard-dailyget-claim-gift-confirm-guard`）

使用者裁示「用 /project-run 處理」後，Contract 經 QA 計畫審核 4 輪核准（commit `1169f9b`）。上方「待裁示」中的「檢查清單群組 3、5 尚未做」已於本次做完，逐組結果在 Contract `evidence/checklist_11.md`。

**改動（只有一處，`PokeCard.py`，遊戲 repo 未 commit）**：`_claim_free_gift()` 在 `step3 = ...` 之後、`BackTitle(acc)` 之前新增指標註解一行與 `if not (step2 and step3): return False` 一行；沒有舊行被改動或刪除（O2 diff：`<` 0 行、`>` 2 行）。

**驗證現況**：
- O1（稽核）：`pic_click` 結果指派 2 處（皆在 `_claim_free_gift`）＋ `done`／`complete` 的 `write_log` 11 處，共 13 處逐一判定；`daily_reward`（907）與 `mail_receive`（961）的 done 紀錄本來就被各自的 `pic_click` 結果守住；其餘為流程訊息。
- O2（靜態）：diff、還原測試、guard 位置、語法（Jython `compile`）、`def` 數量、註解前後文、註解長度皆通過。
- O3（邏輯層模擬，不是真實遊戲）：修前快照在 step3 失敗（S2）與 step2 失敗（S3）都重現「回傳 True＋記 `daily_get done`＋`BackTitle` 1 次」，修後同情境回傳 False、不記 done、`BackTitle` 0 次；step3 失敗但「已兌換」出現（S4）回傳 True 且不記 done。這只證明程式邏輯，不證明遊戲畫面行為。
- O5（真實 run）：尚未有修後的 PokeCard 執行，維持 RED。分類腳本以 10-10 detail log 做過基線對照（`daily_get` 8 個 tick：R1 1、R2 6、R4 1，R4 為 17:15:15 account1；R1 為 17:13:05 account2）。PokeCard 為手動觸發，由使用者決定何時跑。

**預先聲明的 findings（F1–F6）**：
- F1：step2／step3 任一失敗時 `_claim_free_gift()` 回 False；外層再以 `pic_click(已兌換)` 判斷，已兌換則走既有推進路徑（此路徑不會記 `daily_get done`，屬預期）。disposition：accept。
- F2：若領取確實持續失敗，account 停在 `daily_get` 重試至 `SECONDARY_TIMEOUT`（14 分鐘）→ `STATUS_EXIT`＋`secondary_timeout`；`RunSelfPVP` 結尾跳過 `daily_reward` 鎖、再跑一次 `RunSelfPVP(5)`（每輪重設 `secondary_timeout`，整體等待可能遠長於 14 分鐘），仍未鎖則 `utility.RebootRemote()`（整台遠端重開機），且該帳號後續 `daily_reward`、`mail_receive` 被跳過。舊行為是假完成並往下推進。已在改檔前向使用者揭露。disposition：accept。
- F3：step2 的樣板 `1780563002355.png` 與 10-10 17:15:34 截圖中商店「每日禮物」區塊圖樣相同，step2 的 `[wait] Found` 可能比對到商店本身而非確認對話框，單獨 Found 不能證明對話框出現。本次不改樣板。disposition：defer，**待使用者裁示**是否重抓樣板（須先遵守檢查清單群組 3：精準度優先於延長 timeout）。
- F4：外層 `pic_click(已兌換, sec=10, delay=3)` 為預設 `exist` 方法，會點擊「已兌換」標籤一次；每個失敗 tick 比修前多出 step2＋step3＋外層約 30 秒。disposition：accept（O3 S4 驗證外層核對被執行）。
- F5：`DGDone` 截圖（`region.exists(已兌換, 0)` 零等待）只在「已兌換」當下可見時才拍；成功路徑內 `BackTitle(acc)` 已離開商店，通常拍不到。disposition：defer，**待使用者裁示**。
- F6：step2 Found 但 step3 Failed 時可能有殘留對話框；下一個 tick 的 `detect_stage` 若判成 unknown stage 會走 `BackTitle` 回收再重跑。本次不改 `BackTitle`，待 O5 觀察。disposition：accept／觀察。

**觀察（純事實，分開記錄，不推論）**：10-10 基線 log 中 `BackTitle WhileForceBreak_Reboot` 3 次（15:17:56／15:24:11／15:51:16）與 `EnterGame Reboot.bat` 3 次、`*_RebootRemote.png` 截圖 3 張在時間上相鄰，表示 BackTitle 內部重開機也會留下同樣的 `RebootRemote` 截圖與 `Reboot.bat` 痕跡；因此 O5 掃到這些痕跡時，需對照 `WhileForceBreak_Reboot` 行判斷來源，不能單憑 `RebootRemote` 截圖歸給 F2 的下游鏈。

**仍未查證（沿用上方，未因本次改動而改變）**：step2 click 後為何沒有跳出確認對話框；17:13–17:14 三次 step1 Not Found 是否同因；使用者手機畫面（09:53）是 10-10 遺留或 10-11 新發生。

**待裁示（本次新增）**：F3 是否重抓 step2 樣板；F5 是否調整 `DGDone` 截圖點；使用者何時手動觸發 PokeCard 以取得 O5 的真實 run（觸發前請知悉 F2：領取持續失敗時可能多等並走到整台遠端重開機）。

## 2026-10-12 O5 真實 run 觀察（`/game-log-review pokecard`，唯讀 log，純記錄）

- 輸入：`Ankulua\0AutoLog\Detail\PokeCard_2026-10-11_Log.txt`（遊戲日 10-11 的檔，內含 10-12 這個 run；6438 行、md5 `0b4353f5b84b2e479403442f88f03ed0`）。run 11:23:18–13:28:57，使用者手動觸發，載入含 guard 的 `PokeCard.py`（mtime 10-11 10:25:52）。同檔另有 10-11 16:50:30 的 start，停在 16:52:06 `OpenRemote`、無 account tick（不計入；原因無證據）。
- 分類器 `check_claim_gift_ticks.py` 結果：`daily_get` 4 個 tick＝R1 2、R2 2、R3 0、R4 0、無法分類 0。完整輸出與逐行核對：Contract `evidence/O5_run_20261012.txt`。
- R1：account2 13:07:55（step1 Found → step2 Found → step3 Found → `daily_get done` 13:08:13）、account1 13:14:31（step2 13:14:40、step3 13:14:43、done）。
- R2：account2 13:06:28、account1 13:13:40，皆為 step1「免費」鈕 `Not Found`（`[exist]`）→ `ClaimFreeDailyGift fail`，沒有走到 step2／step3；兩者的下一個 `daily_get` tick 都是 R1（13:07:55、13:14:31）。兩個 R2 的起點都是 `unknown stage` → recover → `unknown after recover, start from step 0`。step1 失敗的成因沒有證據；與 10-10 17:13–17:14 的 step1 Not Found 是否同因，沒有證據。
- 沒有 `daily_get timeout`、沒有 `RunSelfPVP: secondary phase timed out`（F2 未觸發）；`DGDone` 截圖 0 張（F5：沒有畫面證據）；沒有「step2 Found＋step3 Failed」的 tick（F6 沒有可觀察的事件）。step2／step3 Failed 的失敗分支在真實 run 中**沒有被走過**，仍只有 O3 模擬覆蓋。
- 同 run 的 1 次 `WhileForceBreak_Reboot`（11:38:53）與 `Reboot.bat`（11:44:22）、`113853_RebootRemote.png` 屬同一事件，前一行 `find_games TIMEOUT: expected 2 but got 1`，截圖為 MuMu 商店分頁蓋住 account1 視窗（見 [todo-mumu-store-window-covers-account2-startup-reboot.md](todo-mumu-store-window-covers-account2-startup-reboot.md)），不是 F2 的逾時鏈。
- 範圍：O5 機械判準 (a)(b) 在 log 層成立；它只證明 log 輸出與 `_claim_free_gift` 回傳值的對應，**不證明遊戲內禮物確實領到**。Contract 的完成須待 QA 對 O5 複核，這裡不宣稱任務完成。禮物實況只能由使用者目視 account1／account2 的商店畫面旁證。

**待裁示（沿用）**：F3 是否重抓 step2 樣板；F5 是否調整 `DGDone` 截圖點。

## 2026-10-12 第二個修後 run（14:56:55–17:06:08，`/game-log-review pokecard`，純記錄）

- 輸入：`Detail\PokeCard_2026-10-12_Log.txt`（6740 行、md5 `44f8d48deb55fb0cbe9bb824a2d58279`）。分類器：R1 2、R2 2、R3 0、R4 0、無法分類 0；證據 `O5_run_20261012_run2.txt`（Contract `evidence/`）。
- R1：account2 16:54:50、account1 16:55:11（step1／step2／step3 皆 Found → `daily_get done`）。R2：account2 16:53:59、account1 16:54:24，皆為 step1 `Not Found`（進商店後 10 秒）→ `ClaimFreeDailyGift fail`，下一個 tick 約 4 秒內 step1 Found。
- **跨 run 計數（事實）**：10-12 兩個 run 共 4 個帳號的首次 `daily_get` tick 全是 step1 Not Found，4 個第二次 tick 全是成功；第二次 tick 起點是 `current stage = EnterShopRedeemPanel`，首次 tick 起點是 `unknown stage` → 從步驟 0 導航。step1 是 `[exist]`，失敗沒有截圖，失敗當下畫面無證據；成因不推論。
- F2 未觸發（`daily_get timeout` 0、`secondary phase timed out` 0、無 `Reboot.bat`）；`DGDone` 截圖 0；step2／step3 Failed 分支仍未在真實 run 被走過。
- 累計 2 個修後 run：R4＝0、R1＝4。範圍同前：只證明 log 與回傳值對應，不證明遊戲內禮物領到；Contract 完成待 QA 複核。

**待裁示（新增）**：是否在 step1 失敗時加診斷截圖（程式碼修改；動手前須過檢查清單，尤其群組 3 精準度優先於延長 timeout）；F3、F5 沿用上方。

## 追加（2026-10-19 16:21–18:58 run）
該輪仍有本項 fail 行（17:40–17:47），但 17:47–17:50 兩窗畫面顯示每日任務「已獲得所有報酬」、禮物盒皆空；本項對應的入帳畫面沒有證據，log fail 是否為真失敗未確認。詳見 [todo-run-20261019-selfpvp-daily-run-ebsp-evidence.md](todo-run-20261019-selfpvp-daily-run-ebsp-evidence.md)。

## 追加（2026-10-20 15:12–17:21 run）
**事實**：Detail log 仍有本項 fail 行（gift 2 次；16:24–16:35）；16:30–16:36 兩窗畫面（`163043_account2DRClaim`、`163350_account1DRClaim`、`163612_account1MRDone`）顯示每日任務「已獲得所有報酬」、禮物盒皆「沒有可領取的道具」。這是 10-19 之後的第二次「log fail＋畫面已領完」樣本。程式碼自 10-19 起未變。證據整理見 [todo-run-20261020-selfpvp-daily-runpool-second-ebsp-sample.md](todo-run-20261020-selfpvp-daily-runpool-second-ebsp-sample.md)。
**不能說**：本項對應的入帳是否真的發生（沒有入帳畫面）；fail 行是真失敗還是誤判；`163043` 左窗禮物盒紅點是什麼（沒查）。
**待裁示**：在領取 fail 時加診斷截圖或補一張入帳畫面（程式碼修改；動手前須過 `sikulix-maintain-checklist.md`，尤其群組 3、5，且走 `/project-run`）；沿用上方既有待裁示。

## 追加（2026-10-21 17:32–21:02 run）
**事實**：Detail log 仍有本項 fail 行（gift 2 次；18:43:04、18:43:29；之後 `daily_get done` 18:44:01、18:44:22）。畫面：`184636_account2DRClaim`（18:46:36）左窗是「獲得道具」彈窗（兩個道具，數量 4、2）、右窗每日任務頁「已獲得所有報酬」且「全部領取」灰；`185238_account1MRDone`（18:52）兩窗禮物盒皆「沒有可領取的道具」。這是 10-19、10-20 之後的第三次「log fail＋畫面已領完」樣本，且第一次看到領取彈窗。程式碼自 10-19 起未變。證據整理見 [todo-run-20261021-selfpvp-daily-runpool-third-ebsp-sample.md](todo-run-20261021-selfpvp-daily-runpool-third-ebsp-sample.md)。
**不能說**：彈窗對應哪一個領取動作；本項對應的入帳是否真的發生（沒有逐項入帳畫面）；fail 行是真失敗還是誤判。
**待裁示**：沿用 10-20 追加的「領取 fail 時補診斷截圖或補入帳畫面」（程式碼修改；動手前須過 `sikulix-maintain-checklist.md` 群組 3、5，且走 `/project-run`）。

## 2026-11-01 Contract pokecard-claim-completion：daily_get 處置與商店兌換處唯讀觀察（PokeCard.py 未改）
證據：`plans/pokecard-claim-completion/evidence/`（`o6/o6_record.md`、`dispositions.md`、`o8/finding_item_map.md`）。
**事實**
- O1 的 daily_get finding 共 6 個（O1-01、02、08、10、12、13，皆 2～4 tick 完成）全部 defer（R4）。其中 O1-01、12、13 該時間點沒有截圖；O1-08、10 有 DGDone 完成截圖（無成因主張可預測）；O1-02 在 `161753_account1DGWrong.png`（NAS）有截圖，列為邊界案例 B2（見 `dispositions.md` §1.3）：該截圖與 L955 偵測行同時存在，本計畫判三件套不成立、維持 defer，若要判成立須動 PokeCard.py:951 的偵測樣板（需 R2，未取得）。2026-11-01 重做後 DGStuck（timeout 截圖）本機與 NAS 皆不存在。
- O2 的 L955（上述邊界案例）、L966、L967（`daily_get done` 的條件僅為 step2 and step3 的 pic_click 成功，式內無領取後畫面檢查）與 L1370（handle_daily_get 計時離開）defer（R4）；L956、L960、L964、L988 改標依據「無」成為 finding，accept（R4；原標「不適用」的理由不在 Contract 封閉清單）。daily_get 在 O2 共 8 筆（4 defer、4 accept）。
- 已知線索核對（Select-String -SimpleMatch）：Detail log `ClaimFreeDailyGift fail` 10-30 共 5 筆、10-31 共 2 筆，主 log 兩日 0 筆；這 7 筆時間戳都落在 6 個 daily_get episode 的 tick 區間內。Detail 行不帶帳號，不斷言屬於哪個帳號。`_claim_free_gift` 已有 `if not (step2 and step3): return False`（PokeCard.py:964）。
- 唯讀 pre（03:31–03:33，只開商店兌換處、只截圖、沒點「免費」）：兩帳號「每日禮物」區按鈕皆為「已兌換」（已兌換樣板 1780563047420.png 相似度 account1 0.984／account2 0.989；「免費」鈕樣板 0.767／0.772＜0.80；目視一致）。→ 今日免費禮物已領過，領取路徑 N/A、未驗證（unverified U7）。
- 附帶事實：`_enter_shop_redeem_panel` 的「卡在錯誤分頁」樣板 `1789823221157.png`（內容為「購買寶可金塊」鈕）在正常的兌換處主頁面亦命中（0.993／0.992，≥0.85）；該偵測只在 FLOW check 失敗時才被 action 呼叫，本身不構成錯誤，僅記錄（defer）。
- 開商店到面板樣板（1780569123868.png）出現：account1 23.8 s、account2 22.8 s（探針等待上限 25 s；兩次單點觀測）。
**不能說**
- 不能說 daily_get 領取路徑已驗證或已修；不能說 7 筆 `ClaimFreeDailyGift fail` 屬於哪個帳號；不能說 22.8／23.8 s 是常態；不能說 1789823221157.png 的命中造成了任何失敗。
**待裁示**
- 依 R4 擱置。要繼續需要商店「免費」鈕可見（今日禮物未領）的那天，同一時間點取得 (1) 點完 OK 後、BackTitle 前的商店截圖 (2) `daily_get done` log 行 (3) 預測「領取成功時截圖含已兌換樣板 1780563047420.png（相似度≥0.80）」。

## 2026-11-01 O4a 判定跑（run_id 20261101_143821）：本 item 的 daily_get 路徑未被走過（PokeCard.py 0 修改；擱置）
證據：`plans/pokecard-claim-completion/evidence/o4/finding_map.md` §8、`unverified.md` U27–U33。
**事實**
- 11-01 14:38:21–15:06:08 的 O4a 判定跑（`PokeCardProbeO4a`，只呼叫 handle_daily_reward 的 v2 流程）：log slice 中沒有 `daily_get`、`ClaimFreeDailyGift` 行（只有狀態字樣 `status=mail_receive`）。daily_get 領取路徑本輪沒有被走過，狀態不變（N/A、未驗證，U7）。
- 同一輪的結果（供對照）：account1 v2 實領 5 次；account2 任務面板從未顯示（前景 Google Play 提示頁，成因未知）；O4a RED；account2 視窗在 AfterExit 圖仍殘留；PokeCard.py 修改 0 項；使用者裁示「擱置，如實以未完成結案」。
**不能說**
- 不能說 daily_get 領取路徑有修復結論或已驗證；不能說這一輪對 daily_get 有任何證據。
**待裁示**
- 沿用上一節（依 R4 擱置）；合法出口見 `todo-daily-reward-rerun-20261031.md` 同日節（fix 需 R2＋三件套；重跑須新計畫）。


### 裁示結果(2026-11-10)
- 使用者在第 2 輪回答「以積極處理方向來說該怎麼規劃」→ 沒有選不處理。做法見 todo-phase-b-round2-active-plan-20261110.md 對應家族段：先唯讀查事實（原始碼逾時出口＋10-30 以後 log），有近期證據才排進階段 C，沒有證據只記最後發生日，不新增機制。此項 待裁示 視為已裁示。



## 2026-11-15 追加：`ClaimFreeDailyGift fail` 多次，但不是本 item 要等的那種日子
### 事實
- 第一輪：account2 `ClaimFreeDailyGift fail` 16:59:14、16:59:39，`daily_get done` 17:00:13；account1 `daily_get done` 17:00:39（兩者都是 action 路徑，`PokeCard.py:994` 印出）。
- 重啟後第二輪：account2 `ClaimFreeDailyGift fail` 17:47:32、account1 17:48:56、17:49:36；沒有 `daily_get done`。account2 17:48:28、account1 17:50:04 都出現 `detect ClaimFreeDailyGift`／`current stage = ClaimFreeDailyGift`（＝FLOW 的 check，`PokeCard.py:1004`，用「已兌換」樣板 `1780563047420.png`），隨後狀態前進到 `daily_reward`（account2 17:49:08、account1 17:50:19）。因 `run_flow` 在 check 命中時不再呼叫 action，所以這條完成路徑不會印 `daily_get done`（程式碼：`PokeCard.py:994` 只在 `_claim_free_gift` 內）。
- 截圖 `175004_account1DGDone.png`：account1 商店「每日禮物／免費道具組合」顯示「已兌換」。

### 不能說
- 不能說第二輪的 `ClaimFreeDailyGift fail` 是「免費按鈕沒按到」：當天第一輪已在 17:00 領過，第二輪 17:47 當下沒有截圖，「按鈕已不存在」只是由第一輪結果推得。
- 本 item 待驗證的三件證據（按 OK 後的商店截圖、`daily_get done` 行、帶 `1780563047420.png` ≥0.80 的成功截圖）今天仍湊不齊：第一輪沒有取到「免費按鈕可見」那一刻的截圖。
- 不能說已修復。

### 待裁示
- 無新增（沿用 R4 擱置）。

## 2026-11-22 `/game-fix pokecard 每日領取沒有成功`（只記事實，未改 `daily_get`）

**事實**
- 11-21 遊戲日：兩帳號 16:42–16:43 `daily_get done`（step2、step3 皆成功），獎勵頁 `DRv2 end total_claims=6 final_ok=True`。
- 11-21 17:15 account1 `171551_account1DGDone.png`：商店／兌換處「每日禮物」顯示「已兌換」。
- 11-21 17:19–17:20 account2 重跑：`ClaimFreeDailyGift` 的「免費」鈕（`1780569059301.png`）兩次各等 10 秒 Not Found、記 `ClaimFreeDailyGift fail`；第二次 17:20:14 「已兌換」鈕（`1780563047420.png`）Found，`daily_get` 回 True，17:20:26 進 `daily_reward`。重跑讓 account2 在 `daily_get` 多花約 73 秒（17:19:12→17:20:26）。
- 使用者回報的症狀是「今天 14:00 後還沒領」：新遊戲日 11-22 只跑過 `limit` 單跑（C-2），沒有每日流程；log 沒有任何 `daily_get`。

**不能說**
- 不能說這 73 秒是 bug：已兌換狀態下「免費」鈕本來就不存在，這是舊 item 2026-11-15 註記過的同款行為；要縮短它屬於新改動，需另案裁示。
- 不能說「每日領取沒有成功」是 `#TMP` 造成：沒有 log 顯示有人在 `#TMP` 存在時按了正式流程。事實只有：`#TMP` 區塊在主檔 `__main__`、會讓正式流程只跑 limit 就結束，已於 2026-11-22 拔除。
- 新一天 `免費` 鈕真正被點的 step2／step3 路徑，今天尚未 live。

**待裁示**：無（使用者：「你修好我手動執行」；下一步由使用者手動執行今日流程，看 log）。

## 2026-12-05 `/game-fix --all pokecard`：現況資料（不結案）

- 10-11 起的主 log（287 檔）：step2（`1780563002355.png`）`Found` 102 次、step3（`1780563024597.png`）`Found` 102 次，沒有 wait `Failed` → 沒有假的 `daily_get done`。
- guard 的 `Failed` 分支 live 沒走到，維持等自然觸發；不能說已修復。
- 原 F3／F5 待裁示已由 11-10 裁示涵蓋。
- `ClaimFreeDailyGift fail` 次數（11-27～12-04 逐日）：5、5、5、3、0、6、2、5；`daily_get done` 每個執行日 4 次。
- 舊觀察（10-12，本次沒有用現在的 log 重驗）：第一個 `daily_get` tick 的 step1 `Not Found`、第二個才成功。

## 已搬至（2026-12-05 領域規則掃描）

- runtime/OPERATION-DETAILS.md §4
