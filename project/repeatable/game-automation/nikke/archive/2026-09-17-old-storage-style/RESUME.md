# RESUME — 最權威進度／下一步

> **最後更新**：2026-09-17（新增「待辦事項」章節：09-16/09-17 log fail 快速掃描，見文末）；上次實質進度更新為 2026-09-12（跨 session 協作，common.py F15/F16）
> 這頁是進度的唯一權威。與其他文件不符時以本頁為準。
> **「現在狀態」表格是 2026-08-29 的基準快照，之後的異動看下方 Findings（F12-F16）跟「待使用者決定」，不要誤以為系統現況等於這張表**

---

## 現在狀態

| | |
|---|---|
| 專案階段 | 骨架剛建立，尚未進行任何 `Nikke.py` 改動 |
| Nikke 執行狀態 | **健康**。08-20~08-28 每天都有 `Nikke_End`，9 天零 `Exception Error` |
| 校對當下 | 2026-08-29 00:37，Nikke 沒在跑、`RemoteRun_lock.txt` 不存在；今日（08-29 04:00）該輪尚未開始 |
| 未 commit 變更 | **有**（見 F4） |
| 限時活動 | `MissionSpeEndDate = 2026-09-11`，剩 **13 天** |

### 近 9 天 log 摘要

| 日期 | Start | Nikke_End | Exception | RebootRemote |
|---|---|---|---|---|
| 08-28 | 1 | 1 | 0 | 0 |
| 08-27 | 2 | 2 | 0 | 1 |
| 08-26 | 3 | 2 | 0 | 0 |
| 08-25 | 6 | 2 | 0 | 1 |
| 08-24 | 3 | 1 | 0 | 1 |
| 08-23 | 2 | 2 | 0 | 3 |
| 08-22 | 2 | 2 | 0 | 3 |
| 08-21 | 3 | 1 | 0 | 1 |
| 08-20 | 2 | 2 | 0 | 0 |

> Start > End 是正常的（排程重試 + watchdog 重啟）。**08-25 的 6 Start / 2 End** 相對偏高，但當天仍有完成，暫不列 finding。

---

## 下一步

**完整、最新的優先序清單見下方「待使用者決定」章節（2026-09-07 整理），這裡不重複維護兩份清單。**

**2026-09-09 新增長期專案**：使用者要求系統性整理所有 `wait`-method `pic_click` 逾時失敗（這類方法用在確定連續步驟，失敗必為真問題，不像 `exist` 掃描噪音；**明文禁止改成 `exist` 規避偵測**），逐日累積追蹤、一個一個修到穩定。詳見 `runtime/wait-click-reliability-tracker.md`。09-08 這輪資料已收集：`BalalinkPostClick`/`Balalink` 合計 21 次最高頻，其次是 `FrontlineBaseRecycleRoomUpdateEnter`/`FrontlineBaseRecycleRoom` 合計 14 次。

唯一不需要使用者決定、可以直接做的：F6（09-11 前限時活動到期提醒）到時間自然會知道，不用現在處理。

---

## Findings（session 1 校對產出）

disposition：`fix` 修 / `accept` 接受現狀 / `defer` 延後 / `open` 未決

| # | 位置 | 問題 | disposition |
|---|---|---|---|
| F1 | `Nikke.py:37` + `:927` + `:929` | **`MissionSpe` 開關是死的**：37 行 `MissionSpe = True` 被 927 行 `def MissionSpe():` 覆蓋，929 行守門條件 `if MissionSpe and ...` 取到的是函式物件（永遠 truthy）→ 把它改成 `False` **不會**關掉活動，只有 `MissionSpeEndDate` 真的在擋 | **defer**（使用者 2026-08-29：先記錄不修） |
| F2 | `Nikke.py:246` | **`InfinitePassGetCheck()` 從未定義**（`Nikke.py` + `common.py` 全域搜尋皆無）→ 走到就 `NameError`。觸發條件：245 行 `while not exists("1734404442516.png", 5)` 成立時才進迴圈，所以**平常找得到圖就不會爆**（近 9 天 0 Exception 佐證）；但它正好在「畫面異常需要復原」時才觸發 | **defer**（使用者 2026-08-29：先記錄不修） |
| F3 | `SKL\Nikke.bat` | bat 跑的是 `runsikulix.cmd -r ..\Nikke.sikuli`（**資料夾模式**），`SKL\Nikke.skl` 停在 2026-08-20、`Nikke.py` 是 2026-08-28，兩者早已不同步但**不影響執行**。GF2 專案文件的「重打包 `.skl`」那步套到 Nikke 是多餘動作 | **open**（使用者未回覆；`Nikke.skl` / `Nikke.skl.bak` / 0 byte 的 `Nikke.zip` 是否清掉待決） |
| F4 | git work-tree | `Nikke.sikuli` 內 **25 張 png 未追蹤**、3 張已刪未 stage、`Nikke.py` / `Nikke.html` modified 未 commit。未追蹤的包含**現役限時活動圖**（`1786782558602` / `1786782585938` / `1787846804203` / `MissionSpeMissionEnter` / `MissionSpeMissionRepeat` 全部 untracked）→ 這些圖只存在本機，**沒有任何備份** | **open**（**下一步 #1**） |
| F5 | 執行環境 | 空白 SikuliX IDE 存活中（PID **6508**，`javaw.exe` 無 `-r`，2026-08-27 17:13:59 起，已 ~31hr）＝ 已知「搶焦點」問題。與 `../gf2/` RESUME F5 是**同一個行程** | **open**（殺掉要先經使用者同意；PID 可能已變動，需重查） |
| F6 | `Nikke.py:36` | `MissionSpeEndDate = 2026-09-11`，到期後 `MissionSpe()` 整段**靜默跳過、無 log 異常**——不會有任何錯誤訊號提醒你 | **accept**（到期前主動提醒；重抓圖走 `game-sikulix-nikke-limited-event-recapture`） |
| F7 | `Skill("game-sikulix-index")` v1.3.4 | 架構數字過期 4 處（RebootV4 狀態／tick 週期／semaphore skip vs queue／push-log 頻率），詳見 `agent/PROJECT.md` §7 | **fix**（使用者 2026-08-29 裁定以 wiki 為準；已在 PROJECT.md §7 標註。**SKILL 本身尚未修**） |
| F8 | `llm-wiki/wiki/game-automation-system.md` | 引用的 Nikke.py 行號全部偏移（`InfinitePass` 寫 240 與 262、實際 241；`ExitAPP` 寫 1253、實際 1252；`RecycleRoomUpdateEnter` 寫 519、實際 503）；且「本地重複定義 `ExistClickRandom`」寫成現況，實際是 **2026-07-20 已解決的歷史** | **fix**（已由 `agent/PROJECT.md` §3 CODE INDEX 取代；**wiki 本身尚未更正**） |
| F9 | `Nikke.py:916-917` | `MissionSpeEnter()` 的 `timeout = 5 * 60` 但註解寫「15 分鐘（秒數）」——註解與程式碼不符 | **accept**（純註解錯字，無行為影響；下次動這段時順手改） |
| F10 | `Nikke.py` `InterceptionBOSS()` | **8/31 攔截戰三次都沒跑成功**。log 內只找到 1 次呼叫（`01:24:51_InterceptionBOSS_Tuesday Skip`，skip 非 fail），與「三次」對不上，範圍可能涵蓋已消失的 08-30 檔。證據見 `runtime/evidence/2026-08-31-interceptionboss-pvpchampion/MANIFEST.md` | **open**（待使用者補充細節 + 核對次數落差） |
| F11 | `Nikke.py` `PVPchampion()` | **8/31 競技場的冠軍競技場應援沒有成功**。log 兩次都寫 `_Complete`，但各自幾分鐘後留下 `PVPchampion Fail` 截圖，方向與回報一致但截圖未判讀。證據見 `runtime/evidence/2026-08-31-interceptionboss-pvpchampion/MANIFEST.md` | **open**（待使用者補充細節 + 打開截圖判讀） |
| F12 | `Nikke.py` `Buy()` 系列：`BuyNormal()`/`BuyCheck()`（:287/:269）+ `BuyPVP()`（:306）+ `BuyJunk()`（:343） | **9/4 跟 9/7 兩天各自的排程都完整重現同一組失敗**，`BuyDiamond` 兩天都正常，**確認是持續性、可重現的問題，不是單日巧合**。9/7 詳細時間軸（Detail log 逐行核對）：`BuyNormal`——09:56:10 Found 1753634314360（BuyCheck#1 成功）→ 09:56:30 **Failed** 1753635008968（else分支確認按鈕）→ 09:56:48 **Failed** 1753634314360（BuyCheck#2 逾時）；`BuyPVP`——10:00:08 **Found** 1753634314360（購買按鈕成功點到）→ 隨即 `Buy check fail`（後面的 bare `exists()` 確認失敗）；`BuyJunk`——10:01:48 **Found** 1753634314360（同樣成功點到）→ 隨即 `Buy check fail`。跟 9/4 的模式逐項對應一致。9/4 曾推測 BuyNormal 根因是 `1776836303678.png` 促銷偵測分支沒認出「100% SALE」促銷格局——**查證 9/7 失敗當下的自動截圖（`095630_1753635008968.p.png`），今天商店第一格同樣是「信用點」100% SALE 免費促銷卡，理論沒有被推翻，反而增加一次獨立佐證**：連續兩次觀測到的失敗，都剛好是「普通商店第一格有 100% 免費促銷品」這個條件同時成立的日子，不確定是巧合（也許免費促銷品本來就常態存在）還是真的相關，但至少不能說促銷理論已經被否證。BuyPVP/BuyJunk 的「購買按鈕成功點到、之後 bare exists() 卻失敗」這個模式兩天完全一致，指向 `1753635463703.png`（PVP confirm 圖）/`1754356718710.png`（Junk confirm 圖）本身可能是**過期樣板**（點擊後畫面確實有變化，但變成的畫面跟這兩張舊圖不再匹配）的可能性提高，但仍缺畫面證據佐證。 | **根因確認（2026-09-07 20:11-20:20 這輪，新截圖給出決定性證據）**：`BuyCheckFail`（20:14:31、20:15:12）跟 `BuyPVPCheckFail`（20:19:00）三張截圖顯示——**失敗當下畫面上都有一個正常運作、可以點的「購買」確認彈窗**：第一張是「購買全部」批次結帳彈窗（信用點+簡介個性化禮包 2 項）、第二張是「購買道具」單品彈窗（信用點）、第三張是競技場商店的「購買全部」批次結帳彈窗（4 項）。**三種畫面都不是異常畫面，是遊戲正常的購買確認 UI，只是 `BuyCheck()`/`BuyPVP()` 用來判斷「確認彈窗出現了嗎」的樣板圖（`1753634549997.png`／`1753635463703.png`）已經跟現在的彈窗長相對不上，導致 `exists()` 永遠判斷失敗，腳本因此放棄，從未真的點下「購買」按鈕**。這不是促銷/座標/邏輯問題，是**樣板圖過期**，需要照 `game-sikulix-template-recapture` SOP 重新截圖這兩張（以及大概率 `1754356718710.png` BuyJunk 版也一樣過期）。證據見 `runtime/evidence/2026-09-04-buynormal/`（`201430_BuyCheckFail.png`／`201511_BuyCheckFail.png`／`201900_BuyPVPCheckFail.png`） | **fix 進行中——使用者已手動重抓部分樣板圖（2026-09-07 深夜，尚未 commit）**：對照工作區實際 diff（未憑轉述），使用者手動改了 `Nikke.py` 三處：①`BuyCheck()` 的確認圖 `1753634549997.png`→**新圖 `1788792084895.png`**（similarity 0.95→0.90），同時**移除了這次加的 `CapturePic`+`savelog('BuyCheck fail')` 診斷分支**；②`BuyNormal()` 的促銷偵測圖 `1776836303678.png`→**新圖 `1788792214474.png`**（這張不是 BuyCheck 的確認圖，是另一個判斷點，使用者一併換了）；③`BuyPVP()` 的確認圖 `1753635463703.png`→**新圖 `1788792297259.png`**（0.95→0.90），**移除了 `CapturePic` 但保留 `savelog`**。**`BuyJunk()` 的確認圖 `1754356718710.png` 沒有被換**，但一樣被移除了 `CapturePic` 診斷行——如果這張圖其實也過期，之後失敗會變回沒有截圖可查。三張新圖片檔（`1788792084895/1788792214474/1788792297259.png`）已存在資料夾但還沒查看內容確認裁切是否正確。**2026-09-08 05:15-05:23 這輪：log 顯示疑似成功，但使用者糾正「單憑 log 不足以證明真的修好」，需要遊戲端實際證據**（這條規則見下方 PROCESS_LOG 的教訓記錄）。原本我只憑 `pic_click` 的 `Found`/點擊記錄就直接寫「修好了」——**`Found X.png` 只代表畫面上找到那張圖並點下去，不代表點擊真的觸發了預期的遊戲行為**，這個推論跳躍被使用者當場擋下。

**回頭找實際遊戲端證據**：檢查 05:18:27 那張失敗當下自動存的截圖（`051827_1753635008968.p.png`，原本只是當作失敗證據存的，沒想到剛好是下一步的商店畫面），**直接看到「信用點」跟「簡介個性化禮包」兩張商品卡都顯示「SOLD OUT」**——這才是真正的遊戲端證據，證實 `BuyNormal()` 這次購買確實真的完成了，不是只有腳本自以為完成。**但 `BuyPVP`/`BuyJunk` 沒有等效的畫面證據**，只有跟 BuyNormal 同樣的 `pic_click Found` 記錄——照使用者剛立下的標準，**這兩個目前不能算已驗證**，只能算「log 顯示流程走完，遊戲端結果未確認」。 | **部分 accept，部分仍 open**：`BuyNormal()` 的購買**已有實際遊戲端證據**（SOLD OUT 截圖）確認完成；`BuyPVP()`/`BuyJunk()` 的購買**只有 log 推論，尚未有遊戲端證據**，不能宣稱已驗證修復。下一步：等下一輪 Buy() 執行時，主動找找看 PVP/Junk 商店有沒有類似「剛好被別的失敗截圖捕捉到」的畫面可以佐證，或考慮幫 `BuyPVP`/`BuyJunk` 也在成功分支後加一個確認截圖（目前只有失敗分支有截圖，成功分支完全沒有畫面留存）。`Nikke.py` 改動仍未 commit 到 game-automation repo，待使用者確認 |
| F13 | `Nikke.py` `FrontlineBaseGetHeartPeopleAsk()`（:441-459） | **9/5 卡死約 5.7 小時**：內層 `while`（:448）宣告了 `tmp=0` 但完全沒用到，沒有任何逾時/次數安全機制。畫面卡在心意值好友詢問彈窗（`1741590913591.png` 判斷式持續為真）時會永久卡住。實測：06:23:51 起完全無進度，semaphore 鎖著不放，`GF2` 從 05:01:50 排隊等鎖到至少 12:04（6+ 小時，今天完全沒跑）。外層 `FrontlineBaseGetHeart()`（:488-503）雖有 `runtime > 12` 次數型安全機制，但只在 `FrontlineBaseGetHeartStep()` **回傳後**才遞增，對單次呼叫卡死沒有保護力。約 12:03 該次卡死自行解開（原因不明，無截圖佐證），外層 WhileForceBreak 隨即觸發，semaphore 才釋放。**已修復**：拿掉死變數 `tmp`，改用跟同檔案 `MissionSpeEnter()`（:915-925）一致的 `time.time()` 寫法，5 分鐘沒解開就 `savelog(...,'WhileForceBreak')` + `break`。**尚未查證**：畫面為何卡住（bare `exists()` 沒有截圖機制，無法回溯畫面）；改動時發現這個函式在兩次讀取之間被別的東西動過（`1734406939128.png` 判斷式多了 `.similar(0.80)`），懷疑有人／另一個 session 同時在處理，尚未確認是誰 | **fix**（**已 commit `74c6273` 並 push origin+nas**（2026-09-07）；根因本身——彈窗為何卡住——仍 open） |
| F15 | `Nikke.py` 全檔 `pic_click(sec=0)`（`method="exist"` 預設）呼叫，共 41 處顯式 + 至少 1 處隱性（:220，`method`/`sec` 都用預設值） | **PokeCard 2026-09-09 傳來的坑，查證屬實後比對 Nikke.py**：`common.py:357-370` 確認 `method="exist"` 分支直接呼叫 SikuliX 原生 `reg.exists(target, sec)`，`sec=0`（預設值）是**單次即時檢查，完全沒有等待**，不是「timeout 設短」。這種呼叫緊接在「剛觸發畫面轉場」之後最危險。**逐一核對 Nikke.py 的 41+1 處後分類**：絕大多數（`LoginCheck`:81/83/85、`EnterGame` 內層 while:120-123/140、`BackTitle` 全域battery:160-192、`FrontlineBaseGetHeartPeopleAsk`:454/456、`FinishBattle`:715-723——已逐一核對，都在有 `tmp>N`/`while` 保底的重試迴圈裡）是**安全的**：sec=0 只是單次檢查，真正的「等待」由外層迴圈重複呼叫提供，不是危險模式。**確認至少 1 處真正高風險**：`BalalinkPostClick()`（:1183）`click(target)`（觸發轉場）→ `wait(5)`（固定死等）→ `common.pic_click(...,sec=0,method="exist",...)`（單次即時檢查，沒有 if 判斷失敗要不要重試）——如果實際載入時間超過固定 5 秒（CRD 環境本來就不穩定），這裡會靜默漏判，**剛好落在整份追蹤裡失敗率最高的 Balalink/go_back 區域**，很可能是那邊 wait-click fail 居高不下的部分原因。`OpenBoxItem2`（:1014/1019）用 `for range(N): pic_click(sec=0,method='wait'); wait(1)` 的有限重試模式，風險中等，未深入判斷。`EnterGame` launcher 升級分支（:109/112）是罕見路徑，未深入核對。 | **open**（下一步：`BalalinkPostClick`:1183 這處最值得先修——把固定 `wait(5)` 後的單次檢查改成有意義的等待/重試，不是簡單改大 `sec` 就結案，要搭配 Balalink 那邊既有的高失敗率一起看；其餘標記安全的不用動） |
| F14 | NIKKE 遊戲客戶端本身（非腳本邏輯問題） | **9/6 04:01 起 Nikke 卡死，最終查到的真正畫面：NIKKE 客戶端跳出「截入失敗，需重新啟動或進行資源修復」的錯誤彈窗，卡在資源載入 `[4/7]`**。時間軸：09:11 截圖正常（攔截戰介面）→ 11:38 截圖是 CRD 的「鎖定/登出」系統選單（中繼過渡狀態，可能是 EnterGame 重試過程中意外觸發，或遠端機器當下確實短暫鎖定）→ **12:14:32 截圖（`121432_P(1785172034659.png`）確認畫面已回到 NIKKE 視窗，但停在官方客戶端的「截入失敗」錯誤 dialog**，按鈕是「資源修復」/「重新啟動」。查到 13:17 主 log 仍停在 `11:59:00 EnterGame_StartGame` 沒有任何新進度，Detail log 持續每 13-16 秒跑一輪 `BackTitle()` 的全域樣板圖掃描（跟昨天調查 BuyNormal 時看到的同一組掃描清單），全部 Not Found——因為 `Nikke.py` 完全沒有任何樣板圖對應這個「截入失敗」錯誤 dialog，`BackTitle()` 沒有辨識、沒有點「重新啟動」的能力，只會無窮迴圈掃描下去。跟 PokeCard 那邊（session `local_b46b67ca`）合作查證過程：已排除 game-scheduler 殘留鎖清理、三支一次性測試腳本殘留 process。PokeCard 那邊順帶發現/修復了 `common.py` `Semaphore("lock")` 舊版非原子寫入的競態（改成 `os.open(O_CREAT\|O_EXCL)`，commit `01d900c`），但明確承認**不確定**能解釋這次的鎖轉移機制，那部分仍是謎（Nikke 自己 log 只有一筆更早、不相關的 `created.`，全程無 `deleted.`，鎖檔如何消失未解，優先度降低——反正真正卡住的是客戶端錯誤，不是鎖的問題）。 | **open**（下一步：①人工到遠端機器點「重新啟動」或「資源修復」解除卡住 ②長期：`Nikke.py` 加一個「截入失敗」dialog 的辨識+自動重啟處理，否則以後同樣情況又會無限卡住） |
| F16 | `libs/common.py` `detect_stage()`/`run_flow()`（共用檔案，非 Nikke.py） | **2026-09-11~12 PokeCard 主導的共用檔案改動，已 commit**：`detect_stage()` 改成優先讀 `step["check"]`、沒有才退回 `step["action"]`（修復 `PersonalEnterSelfPVP()` 的 check 欄位從未生效的既有 bug）；`run_flow()` 的 `idx==-1`（recover 後仍偵測不到任何步驟）不再直接 `return False`，改成從步驟 0 老實跑完整條 FLOW（兩者是配對設計，不能只採用一個，否則「呼叫時已站在起點、recover 是 no-op」的函式冷啟動會直接失敗）。**對 Nikke 的影響**：唯一用到 `run_flow` 的 `FrontlineBaseRecycleRoomUpdateEnter()`（:513-520）三步 FLOW 都沒有 `check` 欄位，`detect_stage` 退回 `action` 行為逐字不變；`run_flow` 的 restart-from-0 新分支經逐行推導（FLOW 三步全是導航點擊、無不可重複副作用；每步仍是 `method="wait"` 需真的找到圖才點擊，不是盲點座標；外層 `FrontlineBaseRecycleRoomUpdate()` 本來就有 `common.StepsRun` `tmp>5` 重試兜底）判定安全，已回覆 PokeCard 同意。**commit hash 對照**（PokeCard 一開始告知的 hash 錯誤，已查證更正）：common.py 本身改動在 `fb6ff71f9c3c6c107f09644a99621d132b8d0c06`；`43b1ad1f7b5c07cd8a26e6abaf4da53264b1148f` 是另一個獨立的下游 commit，只改 `PokeCard.py`，修的是這次改動在 PokeCard `friend_click()` 造成的真實迴歸（BackTitle 沒真的成功、restart-from-0 仍無條件跑了下一步，把帳號拖回卡住的子頁面，重演 2026-09-09 F10 事故）——這證實了我推導時擔心的風險類別在別的腳本上真的發生過，**沒有推翻對 Nikke 安全的結論**（`FrontlineBaseRecycleRoomUpdateEnter` 三步在 2026-07-27 commit `f187a67` 已驗證滿足「每個 stage 有獨立特徵圖」前提，PokeCard `friend_click` 踩到的是圖片跨畫面誤判，情境不同），但**只到程式碼推理層級，尚未有 Nikke 真實觸發 idx==-1-after-recover 這條少見路徑的 log/截圖驗證過** | **accept（common.py 改動本身），open（Nikke 這條少見路徑的被動驗證）**——下次 `FrontlineBaseRecycleRoomUpdateEnter` 真的走到 recover 後三張圖全部偵測不到這條路徑時，查一次 log/截圖確認實際行為符合推導，不要只憑這次的程式碼推理就當作已驗證修復（呼應 `commands/game-shared-change-guard.md` §C 驗證標準） |

**2026-09-06 補充（跟 PokeCard session 互相查證後）**：對方獨立重讀三張截圖 + log，確認判讀一致，且多查到 Nikke 自己的 `RebootRemote` 循環其實從 **09:57 就開始**、重複了至少 10 輪，11:38 那張 CRD 鎖定畫面只是這串循環裡剛好截到的一次重開機瞬間（不是獨立事件），但指出「11:59 進遊戲卡住『截入失敗』之後，連這個本來還活著的自動重試機制都沉默了 1h20min+」，要求查為什麼。

**回頭查 `EnterGame()`（Nikke.py:89-143）找到精確原因**：117 行 `StartGame` 之後進入 119 行 `while(1>0)` 迴圈，迴圈內容（120-123 行點的四張圖：`1722239436497`/`1722266522757`/`1723004924927`/`1784810316316`）**跟 Detail log 裡持續 Not Found 的那組圖完全對上**。這個迴圈的逃逸條件只有 `LoginCheck()` 成功、或偵測到標題畫面（127-131行），**逾時逃逸靠的是 132-139 行的 `tmp>360` 計數器**，超過才呼叫 `ExitAPP()`（進而觸發 `RebootRemote()`）。**2026-09-06 13:43 精確量測更正**：實際 Detail log 顯示這個迴圈（含它呼叫的 `LoginCheck()` 三張圖）完整一輪剛好 8 張圖、耗時 **21 秒**（非原估的 13-16 秒），`tmp>360` 實際約需 **126 分鐘**才會觸發，預計 **14:05 前後**自動跑到 `ExitAPP()`/`RebootRemote()`（若不人工介入）

**2026-09-06 15:41 驗證結果：自動重試機制確實有觸發，但沒有解決問題**。實際在 15:41:00 出現 `BackTitle_WhileForceBreak`（比估算的 14:05 晚，比原估的 126 分鐘門檻更長，確切原因未細究——不影響結論），接著 `ExitAPP`→`CloseRemote`→`OpenRemote`→`EnterGame` 整套重跑，15:42:26 又跑到 `EnterGame_StartGame`。**但 16:33 查證，Detail log 顯示又卡進同一組 8 張圖的迴圈**——代表單純重啟遊戲客戶端（RebootRemote 這條路徑）**不足以解決「截入失敗」這個資源損毀問題**，跟客戶端 dialog 本身建議的「重新啟動**或**資源修復」對應：光重新啟動沒用，很可能需要點「資源修復」才能真的解決，這個按鈕目前沒有任何自動化路徑會點到。**結論：這不會自己好，需要人工介入。** | **accept**（2026-09-06 23:44:38 這輪最終自己跑完 `Nikke_End`——從 08:46:05 卡到 23:44:38，總共 **~15 小時**，比正常 ~2 小時多了 7 倍，但確實靠既有的重試機制自己撐完，沒有真的無限卡死。9/7 07:56:34 新一輪正常啟動、正常進行中。因為最終有自己解決，這次不追加人工介入，**但 15 小時的異常延遲本身值得留意**——如果之後同樣的客戶端載入問題再發生，不確定下次是否也會這麼幸運自己恢復，`tmp>360`／`GetRewardOpen tmp>10` 這類計數器換算成的真實等待時間仍然過長，要不要把這些也比照 F13 改成時間制，留給使用者決定）——這正是「客戶端卡在截入失敗畫面時，自動重試機制形同沉默」的確切原因：不是機制被關掉或壞掉，是**計數器門檻換算成實際等待時間長到跟沒有一樣**，同一類陷阱在 PROJECT.md §6 已經記過一次（`FrontlineBaseGetHeartPeopleAsk` 的 `tmp=0` 完全沒用到；這裡則是有用到但門檻換算成真實時間太長，屬於同一大類「計數器保護在真實世界跟沒保護差不多」）。

**game-scheduler session 查完回報，跟交接時的假設不一樣**（2026-09-06）：
- 排除「pending queue 自動觸發」——現行 game-scheduler.ps1（v1.4.0，2026-08-30 部署）已經把 2026-08-25 那套排隊機制整個移除，`Invoke-Tick` 根本不會碰 PokeCard
- `[11:34:57] Triggered PokeCard` 這行 log 格式，程式碼裡只有兩個來源會寫：tray 選單點擊、或 `Invoke-Tick`（已排除）——**推論是有人手動點了 tray**，但這跟 PokeCard session 之前跟我說的「這個 session 沒有點過那個按鈕」對不上（那句話只排除了 AI session 自己觸發，沒有排除**使用者本人**手動點擊）
- common.py 的原子鎖修復（`os.O_CREAT|O_EXCL`）三方都查證一致存在，但沒人承認是自己主動去改的，來源不明（PokeCard session 說是他們改的，這點不衝突）
- 對方問：common.py 改完要不要重打包 .skl？（答案：不用——PokeCard 現在也是 folder mode 直接跑 `.sikuli` 資料夾，改完 `.py` 下次啟動就吃到新版，這點在 `game-sikulix-run-validate` SKILL 情境 B 已經確認過）；scheduler 層要不要加跨遊戲防呆當第二道防線？這是架構決定，留給使用者裁決
- **唯一使用者能回答的關鍵問題**：9/6 11:34 前後有沒有手動點過 tray「立即執行 PokeCard」？這決定了整件事是人為操作還是程式問題

**「game-scheduler 為什麼在 Nikke 還在跑時觸發 PokeCard」已交接**：2026-09-06 使用者指示交給另一個 session（`claudecode-ad`，session_id `local_70798725-6a0d-4797-a024-0437e8c75bec`，標題「Game scheduler project review」）查，不在本專案範圍內繼續追。本專案只需知道：這次同時跑起來**不是**造成 Nikke 卡死的根因（根因是客戶端截入失敗＋計數器門檻太高），兩件事是平行、非因果關係。結論會存在 `project/repeatable/game-automation/game-scheduler/`。

**2026-09-07 補充**：F14 那輪最終在 23:44:38 自己跑完 `Nikke_End`（08:46:05 起卡了 ~15 小時），9/7 07:56:34 新一輪正常啟動中。F14 disposition 已改為 `accept`（見上方表格），不再需要人工介入，但計數器門檻過長這個根本問題還在，見下方「待使用者決定」。

### 額外觀察（未列為 finding）

- `Nikke.bat` 最後一行是 `echo [%date% %time%] Done. >> D:\GF2.txt`——**Nikke 寫進 GF2 的檔案**，疑似從 GF2.bat 複製貼上的殘留。wiki 有記載此現象，目前無實害。
- `Nikke.py` mtime 為 2026-08-28 00:09，晚於最後一次相關 commit（`df35731`）。使用者未說明是誰改的，內容差異未逐行比對——處理 F4 時一併確認。

---

## 待使用者決定（2026-09-07 整理，取代舊清單）

**長期進行中專案（2026-09-09 使用者定案，優先度最高、持續進行，非一次性待辦）**：
0. **系統性清零 `wait`-method `pic_click` 逾時失敗**：這類方法用在確定會發生的連續步驟，失敗必為真問題，不是正常噪音。**明文禁止改成 `exist` 規避偵測**。這是跨腳本工程（涵蓋 Nikke/GF2/PokeCard/Ankulua/Bahamut 全部 5 支腳本），不是 Nikke 專屬——追蹤文件已從已拆解的 `sikulix-game-automation` 專案搬到 `plans/game-wait-click-fail-reduction/game-wait-click-fail-reduction.md`（CONTRACT.md 格式，含 evidence）。**待辦本身記在這裡（本專案 RESUME.md），不依賴 `TODO.md`**——使用者 2026-09-09 表示 `TODO.md` 準備廢除，之後這類長期工程的追蹤要落在各專案自己的 `RESUME.md`/`PROCESS_LOG.md`，不要假設 `TODO.md` 會繼續存在或被同步維護。本專案（Nikke）自己不重複維護一份 wait-click 清單，直接去讀那份系統層文件；Nikke 09-08 佔 60 筆（23 個相異目標）為五支腳本中最多，最高頻是 `go_back()`（`Nikke.py:1146` 附近，sec=1，13 筆連續同一次卡住）。

**跟 9/6-9/7 卡死事故直接相關（新，優先看這幾條）**：
1. **F13 — 修復要不要 commit 到 game-automation repo**？程式碼已改（`FrontlineBaseGetHeartPeopleAsk` 改用 5 分鐘 timeout），本機檔案已生效，但沒進 git，其他機器/備份看不到
2. **F14 的根本問題要不要修**：`EnterGame()` 的 `tmp>360`、`GetRewardOpen()` 的 `tmp>10` 這兩個計數器換算成真實等待時間都過長（126 分鐘／隨 BackTitle 耗時而定），跟 F13 是同一類陷阱。這次靠運氣在 15 小時內自己恢復，要不要主動比照 F13 全部改成時間制？
3. **F13 附帶發現**：改動時這個函式一度被別的東西同時修改過（`.similar(0.80)`），沒查出是誰——如果之後還遇到類似「檔案在我讀取之間變了」的情況，可能代表有另一個 session 在同時處理 Nikke.py，需要留意會不會互相覆蓋
4. **F12 — Buy() 系列失敗，部分修復（未完全驗證）**：`BuyNormal()` 已有實際遊戲端證據（商店截圖顯示 SOLD OUT）確認購買成功；`BuyPVP()`/`BuyJunk()` 目前只有 log 推論，還沒有遊戲端證據，**不能算已驗證**。待決：`Nikke.py` 工作區改動要不要現在 commit？要不要幫 BuyPVP/BuyJunk 的成功分支也補截圖，才能真正驗證這兩個

**舊清單（2026-08-29 校對，尚未回覆，仍然有效）**：
5. F4 — 25 張未追蹤 png（含現役活動圖）要 commit 還是還原？
6. F3 — Nikke 部署確定不需打包 `.skl`？`Nikke.skl` / `.bak` / 0 byte `.zip` 要不要清掉？
7. F5 — 空白 IDE 要不要殺？（PID 已知會變動，需重查現在的 PID）
8. F1 / F2 — 何時修？（目前 defer）
9. F7 / F8 — `game-sikulix-index` SKILL 與 wiki 的錯誤要不要一併更正？
10. F10 / F11 — 8/31 攔截戰跟競技場應援失敗，需要你補充細節才能繼續查

**跟 Nikke 無直接關係，但共用環境值得知道**：
- PokeCard session 9/7 通知：`common.py` 的 `Semaphore`/`CheckDailyFinish` 又改過兩次（`141b5e4`/`26f6253`），對方稱不影響 Nikke，我方尚未親自驗證
- game-scheduler 那邊在查「9/6 11:34 PokeCard 為什麼在 Nikke 還在跑時被觸發」，唯一卡住的問題是**你有沒有印象當時手動點過 tray「立即執行 PokeCard」**——這個只有你能回答，回答了那條調查才能結案
- **F16（新）**：`common.py` `detect_stage()`/`run_flow()` 2026-09-12 由 PokeCard 改動並 commit（`fb6ff71`），已逐行推導確認對 Nikke 安全，見上方 Findings 表；只剩「Nikke 真實觸發這條少見路徑時被動驗證」這一項待辦，不影響現行運作

---

## 待辦事項（2026-09-17 這幾天 log fail 檢查，新增，尚未深查根因）

> 只是快速掃過 `Ankulua\0AutoLog` 現存的 Nikke log（Dropbox 上只留 09-16、09-17 兩天，更早的已依三層封存規則轉進 NAS，這輪沒查）用 `game-log-query.ps1` 的 `summary`/`list-runs`/`show-run`/`hotspots` 撈出來的原始現象，**沒有像上面 F 系列一樣逐行推根因**，先條列記錄，等使用者要不要排進去查。

1. **09-16 23:07:57 這輪 run 疑似被靜默中止，沒有 `Nikke_End`，也沒有 Exception/Traceback**：卡在 `FrontlineBaseRecycleRoom` 流程反覆 `pic_click(wait)` Failed（00:05~01:33 約 1.5hr，`1753454920453.png` 14 次、`1753454523555.png` 10 次、`1753454475275.png` 4 次、`1753454853886.png` 3 次、`1753454862074.png` 2 次、`1722241833191.png` 2 次），log 最後一行停在 `01:33:06_detect Enter_recycle_room` 後就沒有任何新行，09-17 04:05:50 才重新開一輪乾淨跑完。**跟 F14（8/31 截入失敗卡死）不同的是這次連 `BackTitle`/`RebootRemote` 這類自動重試訊號都沒看到**——比較像行程本身被終止（排程層 kill？watchdog 重啟？），而不是卡在畫面裡動彈不得。待查：01:33 之後是誰/什麼機制終止了這個行程；這幾張 `1753454xxxxxx.png` 回收室/升級分頁樣板圖已經在 `plans/game-wait-click-fail-reduction/` 09-08 那輪被標記「這條流程本身失敗率偏高」，這次是同一根因的新一輪佐證，不是新問題，但這次額外多了「run 沒有正常結束」這個新現象，那份系統層追蹤沒有涵蓋 run 層級的異常結束，只算單筆 Failed 次數。
2. **`FrontlineBase_PeopleCheck fail` 連續重試兩輪，靠 `WhileForceBreak` 兜底才跳出**：09-16 23:19:17~23:22:00（15 次）、23:25:20~23:28:00（12 次），`GetHeartStep`→`PeopleCheck fail` 反覆直到強制跳出，沒有卡死，但頻率偏高，值得懷疑判斷用的樣板圖或流程跟目前畫面對不上。
3. **`1780481669791.png` 的 wait-Failed 兩天都重現，且都緊接著同一個後續動作**：09-16 06:06:20 前一次、09-17 05:41:41 前一次，Failed 之後下一行都是 `Infinite Enter`。這張圖在系統層追蹤（`plans/game-wait-click-fail-reduction/evidence/2026-09-08-waitclick-fail-catalog.md` 第 40 行）09-08 那輪就出現過，但當時標「呼叫位置：待查」——這次多出的線索是「緊接 `Infinite Enter`」，很可能屬於 `InfinitePass()` 相關函式，可以回頭補進那份系統層文件的待查欄位。
4. **`1778550144057.png` wait-Failed 4 次（09-16 2 次＋09-17 2 次）**，都出現在上一項 `1780481669791.png` Failed 之後沒多久。系統層追蹤已知這張圖是 `Balalink()`（`Nikke.py:1247`/`1250`）用的，但這次觀察到的情境是接在 Infinite 流程附近，跟 catalog 記錄的 Balalink 情境對不上——不確定是同一張圖被多處共用、還是這次判讀有誤，需要對照 `Nikke.py` 原始碼確認呼叫點。
5. **`1778037886190.png` wait-Failed 這兩天又出現（約 5 次）**：這是既有 F1（`go_back()`，`Nikke.py:1146`，`sec=1`）已經記錄在案的問題，這裡只是提醒它還在發生，**不算新 finding，不用重複處理**，照系統層長期工程的排程走。
6. 這輪查的 2 天內**沒有出現任何 `Exception`/`Traceback`/`no attribute`/`Error:` 字樣的真正例外**（`game-log-query.ps1 -Action summary` 兩天都回報 `Real errors: 0`），所有 fail 都是 pic_click 層級的 Failed/Not Found 或流程自訂的 `_fail` 訊息，不是腳本崩潰。
