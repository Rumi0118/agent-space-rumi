# F11 — 8/31 冠軍競技場應援沒有成功

**狀態**：已結案（2026-11-30 /game-fix --all：現況 log 11-29 PVPchampion_Complete ×2、11-30 InterceptionBOSS battle 1–5 result:True，8/31 症狀未再出現；日後再出現另開新 item）
**發現日期**：2026-08-31

## 內容（原 `RESUME.md` F11 逐字保留）

`Nikke.py` `PVPchampion()`：**8/31 競技場的冠軍競技場應援沒有成功**。log 兩次都寫 `_Complete`，但各自幾分鐘後留下 `PVPchampion Fail` 截圖，方向與回報一致但截圖未判讀。證據見 `runtime/evidence/2026-08-31-interceptionboss-pvpchampion/MANIFEST.md`。

**disposition**：open（待使用者補充細節 + 打開截圖判讀）

## 待使用者決定

- 8/31 攔截戰跟競技場應援失敗，需要你補充細節才能繼續查（跟 [[done-interceptionboss-fail-0831-f10]] 一起）

## 2026-10-20 追加（`/game-log-review NIKKE`，22:58 補查）：今天 3 輪都有 `PVPchampion Fai` 截圖

### 事實
- `Detail\` 今天有 6 張 `PVPchampion Fai` 截圖：`071616`／`072031`（run1）、`122012`／`122423`（run2）、`191852`／`192328`（run3）；每輪 2 張，對應 `PVPchampion()` 對晉級賽、冠軍爭霸賽各呼叫 1 次 `PVPchampionCheck`。
- 原始碼（`Nikke.py:781-802`）：`PVPchampionCheck` 在 `pic_click(Pattern("1754296496001.png").similar(0.90), sec=28, method="exist")` 為 false 時才 `CapturePic(..."_PVPchampion Fail")`，true 才印 `PVPchampion_Complete`。今天三輪主 log 都**沒有** `PVPchampion_Complete`（只有 `PVP_Champion` 起始行：06:53:47、12:17:10、19:15:30），也就是 6 次都走 else 分支。
- 已開 2 張（run3 的 `191852`、`192328`）：畫面是晉級賽／冠軍爭霸賽頁面，頁面上顯示「**結束**」橫幅；樣板 `1754296496001` 的對應物在這兩張畫面中未見。
- 與本 item 原記錄（8/31 兩次 `_Complete` 但事後有 Fail 截圖）**方向不同**：今天是「根本沒有 `_Complete`」。分開記，不合併。

### 不能說
- 「結束」橫幅是否代表該賽事本週期已結束、所以沒有應援可點：這只是畫面字樣，**沒有遊戲規則證據**；也不能說樣板圖有問題或沒問題（run1、run2 的 4 張沒開）。
- 10-16～10-19 有沒有同樣的 Fail 截圖：沒有查（本機只保留約 2 天，NAS `Record\Detail\` 未查）。

### 待裁示（本次未動手、未詢問）
1. 這條 PVP 冠軍應援預期每天都成功嗎（需使用者確認遊戲內該賽事實際開放時段）；若「結束」是正常狀態，是否把 `exist` 為 false 改成正常出口 log（只改 log、不新增動作）。
2. 是否查 NAS `Record\Detail\` 10-16～10-19 的 `PVPchampion Fai` 數量。

## 2026-10-21 追加（`/game-log-review NIKKE`，11:1x 查核 run1）

### 事實
- 10-21 run1：`PVP_Champion` 05:06:24；`Detail\` 有 `050937`、`051347` 兩張 `PVPchampion Fai` 截圖（對應晉級賽、冠軍爭霸賽各一次 `PVPchampionCheck`），主 log **沒有** `PVPchampion_Complete`。
- 已開 `050937`：畫面為「晉級賽」頁，標題下有「**結束**」橫幅、TOP 16 對戰表；底部有「返回」「首頁」鈕與右下「獎勵資訊」「排名」；樣板 `1754296496001` 的對應物在畫面中未見。
- 與 10-20（3 輪共 6 張、無 `_Complete`、「結束」橫幅）同款；10-21 今天連續第二天出現。`051347` 沒開。
- 本機 `Detail\` 現存 10-20／10-21 共 6 張（`050937`、`051347`、`122012`、`122423`、`191852`、`192328`）；10-20 run1 的 `071616`／`072031` 已不在 `Detail\`（本次未查原因）。

### 不能說
- 「結束」橫幅是否代表該賽事本週期已結束、沒有應援可點：只有畫面字樣，沒有遊戲規則證據。
- 樣板圖是否有問題：`exist` 為 false 只能說「沒找到」，不能分辨是賽事結束還是樣板失效；冠軍爭霸賽那張（`051347`）沒開。
- 10-16～10-19 有無同樣的 Fail 截圖：仍未查 NAS。

### 待裁示（本次未動手、未詢問）
1. 這條 PVP 冠軍應援預期每天都成功嗎（需使用者確認賽事實際開放時段）；若「結束」是正常狀態，是否只把 `exist` 為 false 改成正常出口 log（只改 log、不新增動作）。
2. 是否查 NAS `Record\Detail\` 10-16～10-19 的 `PVPchampion Fai` 數量。

## 2026-10-21 run2 追加

### 事實
- run2 `PVPchampion Fai` 截圖 2 張（22:40:43、22:44:45）、無 `_Complete`。
- 22:40:43 截圖：「晉級賽」頁，標題下方顯示「結束」，下方有 獎勵資訊／排名 按鈕，TOP16 對戰圖；畫面無錯誤對話框。
- 與 10-21 run1 相同（晉級賽頁「結束」）。

### 不能說
- 不能說這是「正常的賽季結束跳過」或「腳本缺陷」：目前只有畫面事實。

### 待裁示
- 是否把「晉級賽顯示結束」視為預期跳過（需使用者確認遊戲賽程）；若是，候選＝降級該 log 為非失敗，動碼前須過 checklist。

## 2026-10-25 晚追加（F4，/project-run (done)nikke-20261025-evening-stall）

### 事實
- 主 log：20:00:00 `PVP_Champion`；錨點 `1782454331501.png` Failed 4 次（20:00:46、20:02:44 為 targetOffset(4,62)；20:05:02、20:06:58 為 (169,77)）；20:08:29 起進 MoneyBuy，無 `PVPchampion_Complete`（約 7.5 分鐘）。
- 截圖 `200314_PVPchampion Fai.png` 已開檔：競技場大廳，ROOKIE 0/5、SPECIAL 2/2，CHAMPION ARENA 顯示「COMING SOON !」。
- 錨點圖 `1782454331501.png` 開檔為「小組循環賽｜晉級賽｜冠軍爭霸賽」頁籤列，與上述大廳畫面不同。同一錨點 04:xx～05:xx 亦 4 次失敗。

### 不能說
- 不能說樣板過期或冠軍競技場功能關閉：兩者都沒有證據可分辨。

### 待裁示
- 冠軍競技場顯示 COMING SOON 時，是否讓 PVPchampion 直接跳過（新函式，須許可）。
## 2026-11-02 /game-log-review nikke 追加
- 事實：04:51:36 PVP_Champion 起，04:52:21、04:54:18、04:56:39、04:58:35 四次 `P(1782454331501.png) S: 0.7` wait Failed；截圖 045221/045418/045639/045835_P(1782454331501.png 與 045447/045906_PVPchampion Fai.png 存在於 Detail（未開圖查看）。05:00 起接 ArkRank，run 未中斷。
- 不能說：成因（錨點圖過期／畫面不同／時機）未查；與同時間 PVProokie_WhileForceBreak（04:50:34）是否相關無證據，分開看。
- 待裁示：開 2～3 張上述截圖確認畫面後再定。
## 2026-11-02 截圖確認（/game-fix 收尾追加）
- 事實：`045221_P(1782454331501.png`、`045906_PVPchampion Fai.png` 為競技場頁，冠軍競技場顯示「賽季開始之前 剩餘3天5小時」（賽季空檔）。因此當時錨點 Not Found 對應的是功能尚未開放，不是樣板過期證據。
- 不能說：賽季開放後錨點是否能命中（未驗）；其餘失敗日是否同因未查。
- 待裁示：賽季空檔期是否讓 PVPchampion 直接跳過（新函式／改動須許可）。

## 裁示結果（2026-11-06，/game-fix 檢查可收尾 item）
- 使用者原話：「不收，我要它跳過」。決定：賽季空檔期（COMING SOON）時 PVPchampion 直接跳過；`待裁示` 已裁示。下一步走 /game-fix 實作。

## 實作記錄（2026-11-06，/game-fix）
- 前提修正：使用者裁示的前提是「COMING SOON／賽季空檔」，但 11-05 起實際畫面是「小組循環賽進行中，晉級賽／冠軍爭霸賽頁籤未開放（鎖住）」。兩種「沒東西可做」都涵蓋：狀態 A（賽季開始之前，證據 11-02 `045906_PVPchampion Fai.png`）、狀態 B（頁籤鎖住，證據 11-05 `211014`／`211505_PVPchampion Fai.png`）。
- 改動（Nikke.py）：新增 `PVPchampionSkip(pic, similar, reason)`；`PVPchampionCheck` 在 `EnterArk()` 後先找 `1793000000012.png`（賽季開始之前，0.85）→ `skip preseason`，進頁籤後找 `1793000000011.png`（鎖住的晉級賽卡，0.90）→ `skip locked`；皆 `BackTitle()` 並回 True，`PVPchampion()` 回 True 時連冠軍爭霸賽也不做。找不到就走原流程（安全失敗）。新樣板：`1793000000011.png`、`1793000000012.png`。
- 快照：`D:\GameKnownGood\Nikke\2026-11-06_1153`。
- 6A：自己新增的兩段重複跳過區塊已抽成 `PVPchampionSkip`。
- 實跑：抽取前 `12:10:08 PVP_Champion → 12:10:49 skip locked`（約 41 秒，過去約 10 分鐘）。抽取後重跑 `12:25:43 PVP_Champion → 12:26:21 skip locked`（約 38 秒，遊戲已開、無 Failed、鎖釋放、exit 0）；先一次遊戲剛啟動的跑法因 EnterArk 等待逾時出現 3 個 Failed，之後仍走到 `skip locked`（啟動慢路徑，非本改動造成）。已 `ExitAPP()` 關遊戲，#TMP 已清、測試截圖已刪。
- 未驗：狀態 A（`skip preseason`）無 live 證據，目前賽季為小組賽；比對不到時走原流程。活躍賽季每次多一次 3 秒 `exists` 探測，成本最多約 12 秒。
- 狀態：狀態 B 已 live 驗證；狀態 A 待賽季空檔出現時驗證，故 item 暫不結案。

## 2026-11-09 /game-log-review nikke 追加
**事實**：11-09 早上 `04:54:37` PVPchampion Failed 1 次（run 乾淨結束）。未開截圖。**不能說**：成因。**待裁示**：無。

## 2026-11-12 使用者回報：冠軍競技場「應援」昨天跟今天都沒點成功
- 使用者原話：PVP 冠軍競技場可以按應援，昨天跟今天應援看起來都沒有點成功。
- 事實（log）：`PVPchampion_skip locked` 出現於 11-11 04:40:57、11-11 20:08:58、11-12 05:09:03（每輪都有，之前 11-06 已實作「賽季空檔／頁籤鎖住時跳過」）。三輪都沒有 `PVPchampion_Complete`。
- 事實（原始碼）：`PVPchampion()` 在 :878；是否含「應援」點擊尚未逐行確認。
- 不能說：①`locked` 是真的賽季空檔，還是誤判（遊戲裡其實可進入、應援可按）——尚無畫面證據；②應援有沒有被程式嘗試點擊。
- 待確認：請使用者說明遊戲裡冠軍競技場現在是否開放／應援按鈕在哪；之後對照 11-12 05:08–05:09 截圖與 `PVPchampionSkip` 判斷圖。
- 待裁示：無（先蒐集證據：核對 `locked` 判斷圖與當時畫面）。

## 11-12 修復（/game-fix 冠軍競技場應援沒點成功）
- 事實（原始碼）：`PVPchampionCheck` 原本 `if not Check(晉級賽): Check(冠軍爭霸賽)`；`skip locked` 用的 `1793000000011.png` 是暗掉的晉級賽卡，冠軍爭霸賽開放時它同樣會出現 → 兩輪都被當 locked 跳過（log 11-11/11-12 `skip locked` ×3、無 Complete）。
- 事實（改動）：`PVPchampion()` 兩個 pass 都跑，冠軍爭霸賽 pass 傳 `checkLocked=False`；確認鈕舊樣板 `1754296537554.png`（94x31）在目前視窗配不到（17:31:47 Failed，畫面上確認鈕其實亮著）→ 換成 `1793000000013.png`（從失敗截圖裁出，122x36）；`PVPchampion_Complete` 改為最後一步點到才記（原本最後一步失敗也會印，是假成功）。
- 事實（live 驗證）：11-12 17:36 單跑：`17:47:25 PVPchampion_Complete`，第三步無 Failed；點擊後截圖（已封存 `174723_PVPchampDbgAfte.png`）對話框關閉、藍企鵝旁出現 CHEER 標記；ExitAPP 17:48:38、鎖 17:48:47 釋放。
- 事實（6A）：dup-check `PVPchampionCheck` 無新增重複。
- 事實（規則10）：本函式 timeout 出口皆為「wait 失敗→無動作往下」；`1754626062761`／`1755568851442`／`1782454331501` 的 wait 失敗後仍往下點（慢啟動時 17:41 三連 Failed，之後 BackTitle），沒有 STATUS_EXIT／跳過，但也沒有重試復原。不在本次擴大處理。
- 不能說：①小組循環賽（冠軍爭霸賽未開）時第二 pass 會等 28 秒找應援鈕並留 Fail 截圖，尚未 live 驗證；②慢啟動時第一 pass 失敗路徑未改。
- 待裁示：①是否加「冠軍爭霸賽已亮」正向樣板以免未開放時空等 28 秒；②首輪慢啟動 wait 失敗後的重試（規則10）是否要補。
- 封存：測試截圖 17 張＋舊樣板 1754296537554.png → `\192.168.14.14\OldData\game-fix\nikke\2026-11-12\`（含 MANIFEST.txt）。known-good 快照 `D:\GameKnownGood\Nikke\2026-11-12_1648`。


## 裁示結果（2026-11-13，/game-fix --all）
使用者回答：「兩個都做」＝①加「冠軍爭霸賽已開放」正向樣板以免空檔期空等 28 秒；②首輪慢啟動 wait 失敗後補重試（規則 10）。做法：走 /game-fix；加樣板前先截圖確認畫面。待裁示已裁示。

## 2026-11-15 11:42 /game-fix --all 階段 C 進度
- 事實：本輪要做的兩件事（①冠軍爭霸賽「已開放」正向樣板 ②首輪慢啟動 wait 失敗後補重試）尚未動手。
- 事實：11:42 遠端機由 GF2 排程 run 佔用（java -r GF2.sikuli、RemoteRun_lock.txt 存在），不能同時實跑；不終止他人行程。
- 事實：目前賽季仍是小組循環賽（見 11-06／11-12 記錄），冠軍爭霸賽未開放，「已開放」的畫面現在抓不到；①的樣板要等開放那天才能截圖（條件客觀上做不到，非放棄）。②可先設計，等 GF2 結束後實跑驗。
- 不能說：①②任一已完成。

## 2026-11-15 22:58 /game-fix --all：②「進頁籤失敗重試」已實作（尚未 live 驗證）
- 事實：`PVPchampionCheck` 開頭改為最多 5 次迴圈：`EnterArk(force=(tryN>1))` → 賽季空檔跳過檢查 → 點兩個頁籤；成功就 break，失敗 `savelog 'enter retry N'` 後回標題重進。known-good 快照：`D:\GameKnownGood\Nikke\2026-11-15_2255`。
- 規則 10 說明：5 次都失敗時迴圈結束後會落入原流程（非跳過，但也非升級）；原流程失敗會走 `CapturePic _PVPchampion Fail` → `BackTitle()`，BackTitle 本身有 15 分鐘 escalation→重開機作為終點。最壞情況 `RemoteRun_lock.txt` 約被佔 5 × (EnterArk+2×14s 等待) ≈ 數分鐘，再加 BackTitle 最長 15 分鐘後重開機，期間擋住 GF2／PokeCard。
- 不能說：慢啟動情境尚無法按需重現，happy path 回歸測試前不能說已修復。
- 待驗證：單跑 `PVPchampion()` happy path 無回歸；之後排程實跑觀察是否出現 `enter retry`。

## 2026-11-15 23:21 ②重試單跑結果（happy path）
- 事實：單跑 `PVPchampion()`（23:06 鎖建立～23:20:55 鎖刪除，exit 0）。晉級賽回合 23:11:41 `PVPchampion_skip locked`；無 `enter retry` 行（進頁籤第 1 次成功，重試迴圈未觸發）；23:20:47 `ExitAPP_Start`，鎖已釋放。6A dup-check：`PVPchampionCheck` 無重複片段。`grep #TMP` 無輸出，檔尾開關已還原。
- 23:11:41～23:19:46 之間為冠軍爭霸賽回合，結尾留下 `PVPchampion Fai.png`（23:19:46）：畫面是冠軍爭霸賽淘汰賽圖，標題下方標示「結束」，無可點的應援。當天 04:47 與 19:18 已有 `PVPchampion_Complete`。證據已封存：`\192.168.14.14\OldData\game-fix\nikke\2026-11-15\Detail\231945_PVPchampion Fai.png`（含 MANIFEST）。
- 不能說：「結束」是每日時段截止還是整個賽事結束，未證實；慢啟動重試路徑沒有被觸發，所以重試本身尚未 live 驗證，**不能說已修復**，只能說 happy path 無回歸。
- 觀察：冠軍爭霸賽回合在「結束」狀態下耗約 8 分鐘（23:11:41→23:19:46）才走到 Fail，期間持有鎖（規則 10：這是既有等待，非跳過；候選：加「結束」正向樣板後提早判定，等同項目①，待下次賽程確認）。

## 2026-11-16 19:00 強制失敗重試路徑單跑（模擬，非真實慢啟動）

- 方法：暫時在 `PVPchampionCheck` 讓第 1 次進頁籤直接 `continue`（#TMP），單跑 `BackTitle→PVPchampion→ExitAPP`。
- log（18:43 啟動遊戲後）：18:46:41 `TMP forced fail try1` → 重進（`EnterArk(force=True)`）→ 18:48:34 `skip locked`（晉級賽，第 2 次嘗試成功進頁籤）；冠軍輪 18:50:09 同樣強制失敗 → 重進成功 → 18:54 冠軍頁出現「結束」，截圖 `185442_PVPchampion Fai.png`（已封存 NAS `game-fix/nikke/2026-11-16/`）；18:55:58 `ExitAPP_Start`，18:56:07 鎖已釋放。
- 結論（僅限此模擬）：第 1 次失敗後第 2 次重進路徑能走通並到達既有判斷點。**不能說已修復**：真實「慢啟動」尚未在正式排程出現過；冠軍輪「結束」問題（候選 1）仍待裁示。
- 收尾：#TMP 5 行已拔除（`grep "#TMP"` 無輸出，剩餘 #DBG 屬其他 item）；測試截圖已依規則 9 封存；遊戲已 ExitAPP。
- 觀察：此次單跑從 18:20 排隊到 18:56 結束，其中 18:20→18:43 在等鎖。

## 2026-12-03 /game-fix --all
- 新函式 `PVPchampionCheckNew(level, checkLocked=True)`（state flow；最後一步先認「結束」樣板 `PVPchampion_ended.png` → `skip ended`）已寫、編譯通過；尚未實跑、未接入。
- 12-03 晚班：21:07:56 `skip locked`（晉級賽輪）後，冠軍爭霸賽輪留下 `211214_PVPchampion Fai.png`。畫面是冠軍競技場總覽：小組循環賽進行中（剩 1 天 0 小時），晉級賽、冠軍爭霸賽卡都暗掉。11-13 裁示①（認冠軍爭霸賽是否開放）仍未做；這張圖有暗掉的冠軍爭霸賽卡（約 x1078–1218、y415–785）可裁樣板，亮起狀態的對照圖需另找（NAS 11-12 前後）以確認不會誤跳過。
## 2026-12-04 /game-log-review
- 04:52:37 `skip locked`（晉級賽輪）後，冠軍爭霸賽輪 04:53→04:57:49 照跑，`045645_PVPchampion Fai`：小組循環賽進行中（剩 17 小時）、晉級賽與冠軍爭霸賽卡暗掉。約 5 分鐘空跑，與 12-03 晚班相同。
- `PVPchampionCheckNew` 仍未實跑、未接入。構想：走 /game-fix 實跑它（目前賽事狀態正好是要認的未開放情境）。

## 2026-12-04 處理結果（/game-fix --all）
- 11-13 裁示「兩個都做」。第一項偏離：用「冠軍爭霸賽變暗卡片」樣板判定未開放（亮起狀態拿不到，沒做正向「開放中」樣板）。
- `PVPchampion()` 兩個呼叫改用 `PVPchampionCheckNew`；接線版單跑 09:55–10:01：`skip locked` 09:58:23、`skip champion locked` 10:00:16、ExitAPP 10:01:21、放鎖、無 `_PVPchampion Fai` 截圖。
- 未驗證：開放中完整流程、`skip ended`。觀察期自 2026-12-04。

## 2026-12-04 晚班
- `PVPchampion_skip locked` 20:30:36、`skip champion locked` 20:32:20。接線版排程首次看到。

## 2026-12-07 晚班 log-review：開放中、戰鬥期間的新畫面
- 21:14:26 `Failed: P(1754296515619.png)`、21:14:55 `Failed: P(1793000000013.png)`；這張卡沒有任何 `PVPchampion_*` 結果行（只有另一張的 `skip champion locked` 21:16:47），也沒有 `_PVPchampion Fai` 截圖。
- 截圖 `Detail\211426_P(1754296515619.png`、`211455_P(1793000000013.png`：「應援」視窗，右側已掛 CHEER，視窗寫「戰鬥期間無法變更應援對象」（32強 GROUP 2）。早班 05:02:35 已 `PVPchampion_Complete`，所以應援本身沒漏。
- 影響：兩個樣板各等滿約 28 秒；log 缺結果行，完成標記核對會誤列缺漏。12-03～12-06 log 沒有這兩個 Failed。
- 構想（未做，要修走 /game-fix）：進「應援」視窗後先認「戰鬥期間無法變更應援對象」，認到就關視窗並記一行 skip，不去點那兩個鈕（比照現有 `skip ...` 寫法）。

## 2026-12-08 /game-fix --all：戰鬥期間應援鎖定
- `PVPchampionCheckNew` 的應援段：進應援視窗後 5 秒內認到「戰鬥期間無法變更應援對象」（`PVPchampion_cheer_locked.png`，裁自 `Detail\211455_P(1793000000013.png` 同款視窗）就關視窗、印 `PVPchampion_skip cheer locked`，不再去等那兩個鈕。
- 離線比對：鎖定畫面 1.00、大廳 0.52。**未 live 驗**（只在戰鬥期間出現）。

## 2026-12-12 /game-fix --all 查證
8/31 應援症狀 11-30 起未再現；12-08 的戰鬥期間鎖定分支 12-10 21:50:38 live 印出 PVPchampion_skip cheer locked。
