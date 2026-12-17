# F6 — `MissionSpeEndDate` 到期後靜默跳過，無異常訊號

**優先度**：高（2026-10-26 使用者裁示：新函式已建、尚未收尾）

**狀態**：待辦（2026-10-14 已依 live 逐項核對 C1–C8，現值與跳過狀態補於下方追加段；Q1「有沒有走 SKILL 換圖」defer、待使用者回答；是否換下一輪活動樣板圖與 EndDate 待使用者決定；本次記錄未 commit）
**發現日期**：2026-08-29

## 內容（原 `RESUME.md` F6 逐字保留）

`Nikke.py:36`：`MissionSpeEndDate = 2026-09-11`，到期後 `MissionSpe()` 整段**靜默跳過、無 log 異常**——不會有任何錯誤訊號提醒你。

**disposition**：accept（到期前主動提醒；重抓圖走 `game-sikulix-nikke-limited-event-recapture`）

## 待查（本項尚未關閉的原因）

`MissionSpeEndDate = 2026-09-11` 已過期 6 天（今日 2026-09-17），**尚未查證**：
- 到期前有沒有走 `game-sikulix-nikke-limited-event-recapture` 換下一輪限時活動的樣板圖／`EndDate`？
- 目前 `MissionSpe()` 是不是正在「靜默跳過」狀態（= 這段功能實際上已經停擺，但因為設計上就是靜默、log 完全看不出來）？

下次動這個專案時應優先核對 `Nikke.py:36` 現在的 `MissionSpeEndDate` 值是否已更新。

## 2026-10-14 查證記錄（`/project-run`，Contract：`plans/nikke-f6-missionspe-enddate-status/`）

範圍：本 item 第 8、10、14–16、18 行的 8 個主張（C1–C8）逐項對 live 核對；上方原文各行保留不動，以下為現值更新／補充，不代表原文有誤。逐項判定表：plan 的 `evidence/audit_table.md`；錨點縮寫：LC＝`evidence/live_checks.txt`，MD＝`evidence/missionspe_daily.md`〔audit_table.md〕。

### C1 現值更新（第 8 行 `Nikke.py:36`）
- （2026-10-14 實測）`Nikke.py:36` 工作樹值為 `datetime.date(2026,10,8)`〔LC (a1)〕。
- （2026-10-14 實測）game repo HEAD（d274376）的值為 `datetime.date(2026,10,1)`，與工作樹的差異是未 commit 的修改〔LC (a3)〕。
- （2026-10-14 實測）實際被執行的是工作樹，`SKL\Nikke.bat` 以 `-r ..\Nikke.sikuli` 啟動〔LC (b)〕。
- 歷史上的值：2026-09-07 的 commit 74c6273 為 9/11，2026-09-28 的 88845a0 為 10/1〔LC (a4)〕。
- 行號 36 仍是 `MissionSpeEndDate` 所在行〔LC (a1)〕。

### C3 補充（第 8 行「無 log 異常」）
- （2026-10-14 實測）跳過時 log 會印一行 `MissionSpe_skip`，不是完全沒有 log〔LC (c3)〕。
- 這一行自 initial commit d835f5c 就在程式碼裡〔LC (a6)〕。
- 09-11 之後的 log 快照內共有 14 筆 `MissionSpe_skip`（另有窗外的 06-25 檔 1 筆）〔MD「逐檔計數」、LC (d1)〕。
- 這一行只說明略過，仍不是錯誤訊號〔LC (c3)〕。

### C7 現況（第 16 行 Q2，以 log 為準）
- （2026-10-14 實測，快照 19:45:36）game_day 10-08～10-14 每天只有 `MissionSpe_skip`、沒有 `Start mission`〔MD「逐檔計數」〕。
- game_day 10-03～10-07 每天有 `Start mission`〔MD「逐檔計數」〕。
- 由守門條件 `game_day < MissionSpeEndDate` 推得 10-03～10-14 區間的生效 EndDate 為 2026-10-08，與工作樹現值一致〔MD「生效值推導」R3、LC (c3)〕。
- 10-02 同日出現 skip（05:30:58）與 Start（23:06:30），兩者不能由同一個 EndDate 產生，表示兩輪 run 啟動時讀到的值不同；不判定是誰、為何、何時改的〔MD「生效值推導」R2〕。
- 10-01 只有 skip，只能推得 EndDate ≤ 2026-10-01〔MD「生效值推導」R1〕。
- 09-11～09-30 兩處來源皆無 log 檔，沒有資料可回答該段期間的狀況〔MD 開頭說明〕。
- 「跳過」不等於「停擺」：是否構成功能停擺取決於遊戲內目前有沒有限時活動，本次未開遊戲、未查證〔MD「生效值推導」末段〕。

### C6 defer（第 15 行 Q1：到期前有沒有走 SKILL 換圖／EndDate）
- 缺少的證據：換圖與改 EndDate 是否依 `game-sikulix-nikke-limited-event-recapture` 執行的紀錄，或操作者的說明；需要使用者回答〔LC (a4)(a5)(a7)(a8) 只含 git 歷史與檔案 mtime，不含操作紀錄〕。
- 已收集的事實（不作結論）：EndDate 在 commit 74c6273（2026-09-07）為 9/11、在 88845a0（2026-09-28）為 10/1、工作樹為 10/8〔LC (a4)〕。
- 已收集的事實：這兩個 commit 都改了 MissionSpe 樣板圖變數行〔LC (a8)〕。
- 已收集的事實：`MissionSpeMissionRepeat` 現行引用的 `1790941405289.png` mtime 為 2026-10-02 19:43:25〔LC (a7)〕。
- 這些事實不能證明有沒有走該 SKILL〔LC (a4)(a7)(a8)〕。

### C8（第 18 行）
- 提醒仍成立；`MissionSpeEndDate` 現值見上方 C1〔LC (a1)〕。

### 範圍外發現（只記事實與指標；是否另開 item 待使用者決定）
- F-OOS-1：`Nikke.py` 工作樹相對 game repo HEAD 有未 commit 差異，涉及第 36 行 `MissionSpeEndDate`（10/1→10/8）與第 42 行 `MissionSpeMissionRepeat`（`1790416638956.png`／0.80→`1790941405289.png`／0.90）〔LC (a3)〕。既有紀錄見 `runtime/PROCESS_LOG.md` 第 953 行與 `items/todo-2026-10-06-backtitle-15min-timeout-after-infinitepass.md` 第 30 行。
- F-OOS-2：下列敘述與現況不同，本次不改：`STATE.md` 第 15、121 行；`agent/PROJECT.md` 第 124 行（`datetime.date(2026, 9, 11)`）、第 132／135 行（引用的行號 929／927，現為 939／937）；本 item 第 1 行標題「無異常訊號」（對照 C3）〔LC (a1)、LC (a6)〕。

### 待使用者決定
- C6／Q1：EndDate 與樣板圖是否依 SKILL 換過？〔LC (a4)(a8)〕
- 是否要換成下一輪限時活動的樣板圖與 EndDate（走 `game-sikulix-nikke-limited-event-recapture`）？〔LC (f1)〕
- `Nikke.py` 未 commit 的差異是否 commit（game repo 規則 6，需使用者同意）？〔`agent/AGENT.md` 規則 6、LC (a3)〕
- `STATE.md`、`agent/PROJECT.md` 的過期敘述是否更新？〔audit_table.md F-OOS-2〕

### 邊界聲明
- 本次只核 C1–C8；未開遊戲、未驗證目前是否有新活動；log 只查本機 0AutoLog 與 NAS Record 兩處，09-11～09-30 無檔〔MD 開頭說明、LC (d0)〕。
- 未改 `Nikke.py`、game repo、`STATE.md`、`agent/PROJECT.md`；本 item 與 `runtime/PROCESS_LOG.md` 只改工作區、未 commit〔evidence 的 `G1_game_repo_after.txt`、`post_edit_checks.txt`〕。
- 修改前全檔副本與 diff：plan 的 `evidence/item_before.md`、`evidence/item.diff`〔同左〕。

## 2026-10-15 使用者要求「更新活動任務」——已換新一輪活動（LITTLE WITCH TRICK）
**事實**（本次實測，走 `runtime/limited-event-recapture-SOP.md`）：
- 新活動＝LITTLE WITCH TRICK（劇情活動），2026-10-08 11:00～2026-10-28 22:59（UTC+8），10-15 畫面「剩餘13天」。同期另有 Most Beautiful Maid（10-08～10-28），未檢查其內部結構、未處理。
- `Nikke.py:36-45` 只改 `MissionSpe*` 變數：`MissionSpeEndDate`＝`datetime.date(2026,10,28)`（沿用「EndDate 當天不跑」慣例：舊活動 10/8 結束、EndDate＝10/8）；`Icon`＝`1792068300001.png`（大廳橫幅）、`EnterPage`＝`MissionSpeEnterPage.png`（覆蓋，活動 Logo）、`Mission`＝`1792068300002.png`（左上「劇情活動」標籤，改成純字串、拿掉舊 `targetOffset`）、`MissionEnter`＝`1792068300003.png`（Enter 南瓜）、`MissionRepeat`＝`Pattern("1792068300004.png").similar(0.90)`（關卡 EVENT 1-11）、`Challenge`＝`MissionSpeChallenge.png`（覆蓋，首頁「挑戰」鬼魂按鈕）。`DailyGet`／`DailyGetCheck` 沒動：新活動首頁沒有簽到印章與全部領取（「Daily Trick」是另一個活動）。
- 驗證：在 10 張實機截圖上用 `Finder.findAll` 逐張比對，6 張新圖都精確命中（1.00／0.98～0.99）且無跨頁誤中；`Repeat` 在 1-12 上有 0.85 的第二個命中，所以保留 `similar(0.90)`；既有 `ChallengeStageCleared.png` 在新活動「挑戰」頁命中 0.96，`ChallengeStageNew.png` 當天未出現（無新關卡，不能判定是否仍可用）。實機點擊「劇情活動」標籤與 Logo 皆無畫面變化（無副作用）；大廳橫幅點擊可進活動首頁。
- **未驗證**：快速戰鬥整段（今天 0/5 票，按鈕灰的）；`MissionSpe()` 整段尚未實際跑過一輪；活動首頁有無 Normal／Hard 之類切換未查。
- 舊圖：`MissionSpeEnterPage.png`／`MissionSpeChallenge.png` 原本就不在 game repo（untracked），覆蓋後舊活動版本沒有備份；其餘舊活動圖（`1789882497563.png` 等）原樣保留。
- 部署：生產是資料夾模式（`SKL\Nikke.bat` → `runsikulix.cmd -r ..\Nikke.sikuli`），不重新打包 `.skl`（`SKL\Nikke.skl` 為 2026-08-20 舊檔，與現行無關）。
- 未 commit（game repo 工作樹另有其他 session 的未 commit 變更；等使用者同意）。一次性偵察腳本 `NikkeEventRecon.sikuli` 已刪除，semaphore 已釋放。
- 回應「待使用者」：C6／Q1 仍未回答；`MissionSpeEndDate` 是否改 10/29（讓 10/28 當天也跑）交使用者。

### 2026-10-15 使用者更正 EndDate
使用者說明：活動通常週四更新、週三跑最後一天、週四沒得跑。10-28 為週三，故 `MissionSpeEndDate` 由 `2026-10-28` 改為 `2026-10-29`（`game_day < EndDate`：10-28 game_day 會跑、10-29 起跳過）。上段「EndDate＝10/28」以此為準。注意：10-28 22:59 活動結束後到 10-29 04:00（reset_hour）前 game_day 仍是 10-28，這段時間若觸發 run 會比對失敗，未處理。

## 2026-10-16 /game-log-review：新活動圖首次實跑（10-16 05:40～05:43）失敗，已找到一個成因並修正
**事實（log＋截圖）**：`MissionSpe` 05:40:26 Start → `05:41:14 Failed: 1792068300003.png`（MissionEnter）→ `05:41:20 Failed: P(1792068300004.png) S: 0.9`（Repeat）→ `05:41:28 Failed: 1778204300605.png` → `mission not run` → `05:42:20 Failed: MissionSpeChallenge.png` → `clear stage not found` → `dailyget`：`MissionSpeDailyGet` 沒有 Failed 行、`05:43:15 Failed: 1789883437649.png`（DailyGetCheck）。`MissionSpeEnter` 沒有 `timeout` 行。三張失敗截圖（`054114`／`054221`／`054315`）畫面都是**大廳**，不是活動首頁。
**成因（有證據）**：`MissionSpeEnter()` 的 `while not exists(MissionSpeMission)` 在大廳就判成立（Icon／EnterPage 從未被點），之後的步驟都在大廳上跑。`1792068300002.png`（56x22 深底白字的「劇情活動」標籤）用預設相似度 0.7 在失敗截圖大廳上得分 0.74（位置 487,930），是誤判；舊的 `MissionSpeDailyGet`（`1789883403393.png`）在同一大廳得 0.71，同樣是誤判（所以它沒有 Failed 行、卻接著 DailyGetCheck 失敗）。
**修正**：`Nikke.py:40` `MissionSpeMission = Pattern("1792068300002.png").similar(0.90)`。用 `Finder` 在 13 張截圖驗證：0.90 下 3 張大廳失敗截圖＋`01_home`＋`k3` 皆無命中；活動首頁／任務頁（`h1`、`h2`、`w1`、`t1`、`k4`）皆 1.00 命中。其他新圖在大廳失敗截圖上：`Icon` 1.00（只在大廳）、`EnterPage` 與 `MissionEnter` 在 ≥0.30 無命中、`Challenge` 最高 0.47。
**未驗證**：修正後的實跑（`MissionSpe()` 仍未在 live 完整走過；快速戰鬥需有票）。舊 `DailyGet` 在大廳的 0.71 誤判未動（未要求；該步驟在新活動本來就不存在）。

## 2026-10-16 實跑驗證（使用者指示「自己修改自己跑」；10:57～11:18 第 1 輪、12:08～12:18 第 2 輪，均 toggle 模式只跑 `MissionSpe()`）
**事實（Detail log＋截圖）**：
- 第 2 輪完整走完（exit 0、lock 釋放）：Icon→EnterPage→Mission(0.9)→MissionEnter→Repeat(0.9)→快速戰鬥 `1778204300605.png` 都 Found。`1778204311964.png` Not Found → log `mission not run`（當天第 1 輪已刷過，推測無票／已完成，**無截圖佐證**）。
- 挑戰分支：`MissionSpeChallenge.png` Found → `ChallengeStageNew.png` Not Found → `ChallengeStageCleared.png` find_all count 2（截圖＝挑戰頁 1-2、1-3 兩個「CLEAR STAGE」）→ 點最下面一個 → `1778204300605`／`1778204322415`／`1778206621858` 皆 Found。第 1 輪 11:12 曾出現一次 `clear stage not found`，第 2 輪沒重現，原因未查明（未加任何改動）。
- 進活動偶發：第 2 輪 12:15 一次 Icon Found 後 EnterPage Not Found，截圖是大廳（點了橫幅但沒進活動頁）；`MissionSpeEnter` 迴圈自動 BackTitle 重試，下一圈成功（多花約 20 秒）。迴圈本來就吸收這種情況，未改動。
- `MissionSpeDailyGet`（舊簽到圖）在新活動首頁仍誤判 Found（1789883403393.png）、`MissionSpeDailyGetCheck` wait 15 秒後 Failed——新活動沒有簽到（截圖＝活動首頁只有挑戰／紀錄保管所／商店／任務），依 `sop-nikke-limited-event-recapture.md` 該兩變數保留舊檔名、log 出現一行 Failed 屬已知可接受。
**結論**：新樣板圖與 `.similar(0.90)` 在 live 上通過；剩餘 Failed（DailyGet Check）為設計預期。快速戰鬥「有票時」的 `1778204322415` 路徑在本日第 1 輪有走過（Found），第 2 輪沒票沒走。
**收尾**：診斷用 `CapturePic`（`#DBG`）已移除；`Nikke.py` 檔尾 `MissionSpe()`／`exit(0)` 已改回註解。game repo `Nikke.py` 與新圖仍未 commit。

### 2026-10-16 收尾補充（使用者指出：toggle 實跑完忘了關遊戲）
toggle 模式 `exit(0)` 跳過完整流程尾端的 `ExitAPP()`，遊戲與 CRD 還開著。12:34 取消註解 `ExitAPP()`＋`exit(0)` 單跑：log `ExitAPP_Start`→`Found: 1729579070985.png`（關閉選單項）→`CloseRemote`（`1753932378459-3.png` Found），無 `Fail`／`RebootRemote`，lock 12:34:13 釋放；**沒有拍畫面確認遊戲確實已關**。已改回註解。
流程已整理成每週可照做的步驟：`runtime/limited-event-recapture-SOP.md`「每週更新流程」（含收尾關遊戲）與 `sop-run-validate.md` 情境 C 補註。

### 2026-10-18 追加（`/game-log-review nikke`；10-16～10-18 實排程結果，皆為事實）
- 挑戰段（`MissionSpe_challenge` 之後）各輪走過的分支：10-16 05:41 `clear stage not found`、11:08 起 `clear stage not found`（11:12:58）、12:12 與 20:57 無分支標記（走 `ChallengeStageCleared` 命中的分支）；10-17 run1（05:44:12）`new challenge`、run2（23:12）無分支標記；**10-18 04:05 那輪（06:16:31 進挑戰頁、06:17:17 `ChallengeStageNew` Not Found、06:17:22 `ChallengeStageCleared` find_all Not Found）→ `clear stage not found`（06:17:22），挑戰沒有打**。使用者回報「今天活動的挑戰沒完成」與此一致。
- 10-18 該輪 `MissionSpeChallenge` 本身 Found（06:17:01），所以進到了挑戰頁；之後兩張樣板（`ChallengeStageNew.png` 2026-07-26 裁、`ChallengeStageCleared.png` 2026-07-28 裁，都是 PROJECT MATIS 時期）都沒命中。
- **沒有畫面證據**：`exist`／`find_all` 失敗不留截圖，10-18 06:17 沒有任何一張挑戰頁截圖；因此不知道當時挑戰頁長什麼樣、為何兩張樣板都不中（10-16 也有 2 次同款 `clear stage not found`，同樣沒圖）。
- 同日 06:13～06:15 的 mission 段有走：`1778204300605`、`1778204311964`、`1778204322415` 皆 Found（快速戰鬥有票）。
- 沒有程式碼改動。若要查，需要在挑戰頁 `wait(10)` 後補一張 `CapturePic`（使用者 10-15 裁示可新增截圖、不可新增動作），待使用者決定。

## 2026-10-20 追加（`/game-log-review nikke`）

- 10-20 run1：`MissionSpe_challenge` 08:54:28 → `clear stage not found` 1 筆（08:55:22）→ `dailyget` 08:57:01。與 10-16（2 筆）、10-18（1 筆）同款，沒有畫面證據（該段無 `Failed` 截圖）；10-19 為 0 筆。未做任何改動。


優先級：**高**（2026-10-26 使用者指定：對應的新函式已建好、尚未收尾）；函式：`MissionSpeChallengeNew`
## 2026-10-21 run2 追加
### 事實
- run2 MissionSpe 正常跑完，無 `clear stage not found`。
### 不能說
- 不能說 F6 已解決，單輪正常不構成驗證。
### 待裁示
- 無。


## 2026-10-25 追加（/game-log-review nikke，使用者回報「MissionSPE 的挑戰沒有完成」）
**事實**
- 10-25 主 log：`MissionSpe_Start mission` 06:00:51 → `challenge` 06:05:02 → `clear stage not found` 06:05:50 → `dailyget` 06:07:18。程式（`Nikke.py` `MissionSpe()` 挑戰分支）：`MissionSpeChallenge` 點擊後，`ChallengeStageNew.png` 未命中、`ChallengeStageCleared.png` find_all 為空時才印該行，之後直接 `BackTitle()` 進 dailyget，挑戰未進行。
- 同日該段無任何 `Failed` 截圖（`exist`／`find_all` 失敗不留圖）；06:00–06:08 的 Detail 只有 055857／055904／060815 三張（別的函式），沒有挑戰頁畫面。
- 同款記錄：10-24 20:28:41 `clear stage not found`；本 item 前述 10-16、10-18、10-20 亦有。
**不能說**
- 不能說挑戰頁當時長什麼樣、兩張樣板為何不中：沒有畫面證據（與 10-18 結論相同）。
- 不能說是「挑戰次數已用完」或「活動頁面不同」：未證實。
**待裁示**
- 是否在 `clear stage not found` 分支加一張診斷截圖（只在失敗分支、查明後依 SOP 7.5 拔除）以取得挑戰頁畫面；需使用者允許後另建函式嘗試。

## 2026-10-25 11:44 試驗：MissionSpeChallengeNew（使用者裁示「兩個都修改流程處理」）
**改動**：另建 `MissionSpeChallengeNew()`＝原挑戰段原樣搬出＋兩張診斷截圖（`_MissionSpeChalPage` 每次進挑戰頁拍一張 #DBG；`_MissionSpeChalNone` 只在 `clear stage not found` 時拍）；`MissionSpe()` 的內聯挑戰段已換成這個呼叫。
**事實（單跑，11:44:40～11:48:50）**
- 本次走 `ChallengeStageCleared` 命中分支，沒有 `clear stage not found`、沒有 `new challenge`。
- 截圖 `114522_MissionSpeChalPage`：挑戰頁有 WARNING 字幅，1-4／1-5／1-6 三個「CLEAR STAGE」按鈕、1-7 鎖定，右上 1/1。
- 06:05 的失敗仍未重現，沒有失敗當下畫面。
**不能說**
- 不能說 06:05 失敗的成因（頁面未載完？關卡數不同？樣板問題？）；只知道正常畫面長這樣。
**待裁示／後續**
- 觀察排程實跑：出現 `clear stage not found` 時看 `_MissionSpeChalNone` 與同次 `_MissionSpeChalPage`。查明（或決定不查）後依 SOP 7.5 拔掉兩張截圖；`_MissionSpeChalPage` 每日一張，沒有失敗的日子可先拔。

## 2026-11-02 追加（使用者：「有新活動，幫我更新 MissionSpe()」）— 已完成實跑驗證
**事實**
- 01:07 先存 known-good 快照 `D:\GameKnownGood\Nikke\2026-11-02_0106`（376 檔）。
- **更正**：01:12 第一次偵察結論「沒有限時任務活動」是**錯的**（偵察走了活動頁／輪播橫幅，沒走程式實際進入路徑 BackTitle → 大廳 `MissionSpeIcon`）。新活動 **MARIA-n**（Project SILVER GUN 劇情）入口橫幅在大廳 作戰出擊 右下方，開放 2026-10-29 00:00 ～ 2026-11-19 03:59（UTC+8）。教訓已寫進 `sop-nikke-limited-event-recapture.md`「偵察必須走程式實際的進入路徑」。
- 活動結構：點橫幅→活動啟動畫面（MARIA-n 標誌）→活動首頁（STORY I／STORY II(鎖)／挑戰／小遊戲／簽到印章／商店）；STORY I → 關卡頁 ENTER → 關卡清單 Event 01-011（快速戰鬥）；有簽到（簽到印章→TO THE END POINT 頁）。
- 變數已改：`MissionSpeEndDate = datetime.date(2026,11,19)`；Icon `1793000000001`、EnterPage `1793000000002`、Mission `1793000000003`(.similar(0.90))、MissionEnter `1793000000004`、MissionRepeat `1793000000005`(.similar(0.90))、Challenge `1793000000006`、DailyGet `1793000000007`（簽到印章按鈕）；DailyGetCheck 沿用 `1789883437649`。
- 離線 Finder 驗證：7 張新圖在目標頁 1.000、其他頁（大廳／啟動／首頁／STORY／關卡清單／挑戰／簽到）無 ≥0.7 誤中；舊 DailyGet `1789883403393` 在新活動首頁 0.861 落在錯誤位置（點到地面）→ 換新圖。
- 實跑（toggle 只跑 `MissionSpe()`）：第 1 輪 Mission／Enter／Repeat／Challenge／DailyGet 全 Found，DailyGetCheck Failed（因 DailyGet 誤點，截圖 `015856_1789883437649.p.png`）；換 DailyGet 後第 2 輪 `1793000000007` 與 `1789883437649` 皆 Found；僅剩 `1778204322415` Failed 1 筆（挑戰關已通關、進入戰鬥鈕灰，截圖 `020521_`，第 1 輪同步驟已 Found 執行過），`mission not run`（無票）。
- 實跑遇到：遊戲標題畫面換成活動圖「TOUCH TO CONTINUE」，`BackTitle()` 不認得而空轉約 6 分鐘，手動點一下後續跑。使用者裁示重截，已處理（見下）。
- 標題畫面重截（11-02 02:2x）：從標題截圖裁 `1793000000008.png`（TOUCH TO CONTINUE，214x28）。離線 Finder：3 張標題截圖 0.911~1.000，其餘 21 張畫面最高 0.524（無誤中）。Nikke.py `LoginCheck()` 末尾新增一段 `Pattern("1793000000008.png").similar(0.90)`（與前三張同型，僅加圖）。
- 實機驗證（ExitAPP → BackTitle 一次性腳本，鎖已釋放、腳本已刪）：234 秒通過、回到大廳。**但標題畫面是被舊圖 `1722239680008` 命中的，新圖未被觸發**；新圖在更前面的迴圈都 Not Found（當時還在載入）。所以：新圖離線通過、實機未證明獨立有效。
- 開放問題：先前空轉 6 分鐘時標題畫面明明完整顯示，這次舊圖卻能命中；離線 Finder 對 stuck2.png 則舊圖 none。推測與標題文字亮度脈動/淡入時點有關，未證實。
- 收尾：toggle 已還原（`#MissionSpe()`、`#exit(0)`）、已 `ExitAPP()`、`NikkeRecon2.sikuli` 已刪、鎖已釋放。`Nikke.py` 內既有 `#DBG`（line 1187，10-25 試驗碼，非本次新增）保留。
**不能說**
- 不能說排程實跑已驗證（只有手動 toggle 實跑）；STORY II 開放後是否影響 Mission 樣板（STORY I 文字差異）未驗。
- 未提交 game repo（`Nikke.py` 與新圖），待使用者同意。

## 2026-11-06 /game-log-review：MISSION 暫停的排程實跑驗證
### 事實
- 11-05 晚班（21:44）、11-06 早班（05:47）排程實跑都印 `MissionSpe_mission end date skip`，並照常跑挑戰與 DailyGet；11-06 挑戰印 `new challenge`。（`MissionSpeMissionEndDate = 2026-11-05` 暫停分支排程實跑已看到兩次。）
- 11-04 07:11:19 `MissionSpeEnter` 逾時一次；`clear stage not found` 在 11-05 05:36、21:45 各一次（沒打，無畫面證據，與 10-16／10-18 同款）。
### 不能說
- 不能說 MISSION 新內容樣板已就緒：使用者要先看新活動內容，MISSION 部分還沒重抓。
- 11-04 Enter 逾時與 clear stage not found 成因未查。
### 待裁示
- 使用者看完新內容後（約三天）重抓 MISSION 圖並把 `MissionSpeMissionEndDate` 設為下一個週四。

## 2026-11-08 /game-log-review nikke 追加（11-07 MissionSpe 新活動畫面）
**事實**
- 11-07 21:48:01 `mission end date skip`（暫停中，符合現況）、`challenge` 照跑；21:55:29、22:05:03 兩次 `MissionSpeEnter timeout`、21:56:08 `clear stage not found`。截圖 `215608_MissionSpeChalN.png`：活動地區為新活動 MARIA-n（STORY I／II、挑戰、小遊戲、簽到印章、商店，剩餘 11 天），與舊樣板畫面不同。
- 11-07 05:29 的前一輪未見 timeout（對照 11-07 21:48 起才出現）。
**不能說**：每個 timeout 對應哪個樣板（只看 1 張）；新活動內容使用者尚未審視。
**待裁示**：使用者看過新活動內容後，重抓 MISSION／挑戰樣板並設定 `MissionSpeMissionEndDate`（沿用既有待辦，MISSION 暫停中、不做 live 測試）。

## 裁示結果（2026-11-08）
- 使用者原話：「還沒，等我看完」。決定：MISSION 繼續暫停，不重抓圖、不做 live 測試；等使用者看完新活動再走限時活動重抓圖流程。待裁示 已裁示。

## 裁示結果（2026-11-08 追加）
- 使用者請求「MissionSPE() story 2可以幫我更新了」（附活動關卡列表截圖）＝看完新活動、解除「MISSION 暫停到 MARIA-n 審視完」的裁示。據此走限時活動重抓圖流程（/game-fix）。

## 2026-11-09 /game-fix MissionSpe 換 STORY II（MARIA-n）
**事實**
- 新路徑：活動大廳（`MissionSpeMission` 3D 地圖）→ 點「STORY II」按鈕 → 直接進入入口頁（花體 Enter）→ 點 Enter → 關卡列表（1-07～1-12，REPEAT 圖示在 1-09、1-11）。**點按鈕後不需要點場景標籤**（第一次單跑加了標籤步驟，30 秒逾時但後續照常通過；移除後驗證）。
- 新樣板（`Nikke.sikuli\`）：`1793000000013`（STORY II 按鈕）、`1793000000015`（花體 Enter，取代粗體 ENTER `…004`）、`1793000000016`（REPEAT 圖示，取代 `…005` 舊 STORY I 標籤）。離線 Finder（0.85）：013 只命中大廳圖 1.00、015 只命中入口頁、016 只命中關卡列表（1.00／0.98 兩處）；舊 STORY I 樣板 `…003` 不命中 STORY II 按鈕。
- `MissionSpeMissionEndDate` 設為 2026-11-12（下一個週四）。
- 單跑（手動 toggle，3 次）：run2 REPEAT 逾時（Enter 在入口頁載入動畫期間被點、沒生效，截圖仍停在入口頁）→ 按鈕後等待由 10 改 20 秒；run3（03:20～03:28）STORY II 按鈕／Enter／REPEAT 全部命中、無 Failed，`mission not run`（今天票 0/5，`快速戰鬥`／MAX 預期不出現）。每次都 `ExitAPP` 並釋放鎖。
**不能說**
- 不能說 MISSION 整段已 live 成功：有票時 REPEAT 之後的 `快速戰鬥`→MAX→`進行戰鬥`（舊 STORY I 樣板 `1778204300605`／`1778204311964`／`1778204322415`）是否適用 STORY II 未驗；REPEAT 圖示有 2 處（1-09、1-11），pic_click 取最佳匹配、點哪一個未控。
- 同輪挑戰段 `clear stage not found`（03:24:53）與 `1778204322415` Failed 與本次換圖無關，沿用本 item 既有症狀，成因未查。
**待裁示**：無。待有票日（`MissionSpe` 排程實跑）看 `mission not run` 是否消失、有無 Failed。

## 2026-11-09 /game-log-review nikke 追加（早上排程首次跑 STORY II）
**事實**
- 11-08 晚：MISSION 因舊結束日被跳過（換 STORY II 前）；挑戰段 `01:24` `clear stage not found`。
- 11-09 早上排程：MISSION 段 `05:33:38 → 05:37:22`（3 分 44 秒），無 Failed、無 `mission not run`。log 沒有 Found 行、也沒有該段截圖，所以不能直接證明快速戰鬥有跑。
- 挑戰段：`05:38:43` 截圖 `053843_MissionSpeChalP.png` ＝ MARIA-n 活動大廳（挑戰入口有紅點）；`05:39:04` `new challenge` 後 Failed `1778204322415.png`，截圖 `053904_1778204322415.p.png` ＝「1-5 CHALLENGE」頁，下方「快速戰鬥」按鈕為灰色、「進入戰鬥」為藍色可按，上方一欄顯示「1-4 CLEAR STAGE」。
**不能說**
- 不能說 MISSION 快速戰鬥已 live 成功（只有「沒有失敗」的間接證據）。
- 不能說 `1778204322415` Failed 的原因：截圖顯示該頁快速戰鬥是灰色，但「灰色是因為尚未通關 1-5、還是別的條件」沒有證據；與 `clear stage not found` 是同一件事還是兩件事也未查。
**待裁示**：挑戰段（新活動挑戰頁）要不要重抓樣板／調整流程——先決定是否處理（修／接受／延後）。

## 裁示結果（2026-11-09）
- 挑戰頁 `1778204322415` 失敗（快速戰鬥灰色）：使用者選「先查原因再決定」。決定：defer 處置，先經 `/game-fix` 查灰色成因再決定修／接受。待裁示已裁示。

## /game-fix 挑戰頁 `1778204322415` 灰色成因查證（2026-11-09 19:4x，依裁示「先查原因再決定」；未改程式碼、未實跑）
**事實**
- 樣板 `1778204322415.png` 打開看＝藍底「進行戰鬥」（快速戰鬥確認視窗裡的按鈕），不是挑戰頁上的「快速戰鬥」按鈕；`1778985410326.png`＝「進入戰鬥」。
- 原始碼 `Nikke.py:1240-1244`（`new challenge` 分支）：點完新關卡字幅後直接 `pic_click("1778204322415.png", sec=10, method="wait")`→`pic_click("1778985410326.png"…)`→`wait(10)`；這分支裡**沒有任何一步先點「快速戰鬥」**。對照 cleared 分支（`:1252-1255`）是 `1778204300605`（快速戰鬥）→`1778204322415`（進行戰鬥）。
- 11-09 05:38:53 `new challenge` → 05:39:04 `Failed 1778204322415`（等 10 秒）→ 之後 `1778985410326` 沒有 Failed → 05:42:36 進入 dailyget（流程往下走完）。
- 截圖 `053904_1778204322415.p.png`（開啟確認）：「1-5 CHALLENGE」頁，列表顯示 `1-4 CLEAR STAGE`；「快速戰鬥」鈕是灰色、「進入戰鬥」是藍色；獎勵三格都標「首次」（首通獎勵）。
**判讀**
- 這次 Failed 的直接原因：`new challenge` 分支在沒點「快速戰鬥」的情況下等「進行戰鬥」確認鈕，該按鈕此時畫面上不存在，所以必定等滿 10 秒失敗並留一張截圖。這由原始碼＋截圖可直接對上，不是樣板圖精準度問題。
- 快速戰鬥鈕灰色：畫面上「首次」獎勵標記＋這是新關卡（1-4 已 CLEAR、1-5 未打）與「新關卡尚未通關所以不能快速戰鬥」相符，但「灰＝未通關」是遊戲規則推論，沒有遊戲文件或第二個案例佐證。
- 流程本身沒壞：下一步「進入戰鬥」有成功。影響只有每次出現新關卡就白等 10 秒＋留一張失敗截圖。
**不能說**
- 不能說 `new challenge` 分支是從何時起多這一步（舊版面是否曾有不同流程）：沒查 git 歷史，也沒查過往 `new challenge` 日的 log 是否每次都 Failed。
- 不能說進入戰鬥之後的戰鬥是否打完／領到首通獎勵（這段沒查）。
**待裁示**（要改使用者既有程式碼，需許可）
- (a) 接受現況（每次新關卡白等 10 秒＋1 張失敗截圖）；(b) 把 `:1242` 這行的 `wait`→`exist`（不留截圖、不空等；可先以 `MissionSpeNew` 並存版試）；(c) 直接移除 `:1242` 這行（需先看過往 `new challenge` 日確認這行從來沒 Found 過）。

## 裁示結果（2026-11-10（/game-fix --all 第二輪））
使用者回答：「接受現況（Recommended）」（new challenge 分支空等 10 秒「進行戰鬥」必定 Failed）。不改程式；本項本輪結案為「接受」，之後若影響排程時間再開新 item。待裁示已裁示。

## 2026-11-11 log-review：挑戰分支 `clear stage not found`（使用者回報「今天 MISSIONSPE 的挑戰沒成功」）
**事實**
- 11-11 主 log：`05:24:18 Start mission` → `05:27:10 challenge` → `05:28:07 clear stage not found` → `05:29:35 dailyget`。走到 `MissionSpeChallengeNew()`（Nikke.py:1238-1264）的「沒有新關卡、`find_all("ChallengeStageCleared.png")` 沒有結果」分支，沒有點任何一關。與使用者回報一致。
- 截圖 `Detail\052807_MissionSpeChalN.png`（程式在這個分支才留的圖）：畫面確實在「挑戰關卡」頁，可見 `1-4 CLEAR STAGE`、`1-5 CLEAR STAGE` 兩個帶白框的按鈕、右邊灰色勾圈，`1-6`/`1-7` 為 ACCESS DENIED，剩餘 7 天。也就是目標按鈕「看得見」，但比對沒成功。
- 樣板 `ChallengeStageCleared.png`（檔案日期 07-28）是只有橘色 `CLEAR STAGE` 文字、不含白框的小圖。
- 近日同一分支次數（NAS＋本機主 log，數 `clear stage not found`）：11-05 ×3、11-07 ×1、11-08（檔）×2、11-11 ×1；同期 `new challenge` 分支：11-06、11-09 各 1。即這個比對**不是第一次失敗，近 7 天至少 4 天發生**，其餘日期（例如 11-07 05:29、11-09 02:56）走到 `challenge` 後沒有 `not found`，代表比對有時成功。
- 主 log 沒有 `ChallengeStageCleared.png` 的 `[pic_click][find_all]` 行（find_all 的 Found/Not Found 日誌只對其他圖出現），所以「比對分數」沒有數據。
**不能說**
- 不能說為什麼這次比對失敗：畫面上文字看得見，樣板與畫面的縮放、顏色、按鈕狀態（亮／暗、動畫中）差異都沒量過，沒有第二張「成功日」同位置截圖對照（成功日不留圖）。
- 不能說這是樣板過期（07-28）還是時機（頁面剛載入、按鈕動畫）：兩種都沒證據；依方法論 3 先查精準度，不先加時間。
- 不能說「今天的挑戰沒做」的實際影響：沒查遊戲內今日挑戰次數／獎勵是否已領（只有 log 證明沒點關卡）。
- 與 11-10 裁示「接受現況」的 `new challenge` 空等 10 秒是不同症狀，分開記錄，沒有因果關係。
**待裁示**（要動 `MissionSpeChallengeNew()` 或樣板圖，需許可；走 /game-fix）
- (a) 先蒐集證據：在失敗當下多留一張「帶比對分數」的診斷（只加 `#DBG` 截圖／log，不加動作）；(b) 重抓 `ChallengeStageCleared.png`（含白框、最小必要範圍）並對 11-05～11-11 的失敗截圖逐張驗證再換；(c) 接受現況（偶爾白跑，隔次補）。

## 裁示結果（2026-11-11 log-review 後）
使用者選「先蒐集證據 (Recommended)」：失敗當下多留診斷（只加 #DBG 截圖／比對分數 log，不加動作），下幾輪看出原因再決定修法。待裁示已裁示；實作走 /game-fix（動 MissionSpeChallengeNew 前先過 checklist＋known-good 快照）。

## /game-fix --all 處理（2026-11-11 17:0x，裁示「先蒐集證據」）
- 快照：`D:\GameKnownGood\Nikke\2026-11-11_1703`。
- 改動：`MissionSpeChallengeNew()` 的 `clear stage not found` 分支，在原有 `_MissionSpeChalNone` 截圖後加 4 行 `#DBG`：以 `similar(0.3)` 找 `ChallengeStageCleared.png`，log 最高分與位置（只診斷，不點、不加動作）。
- 未實跑：`RemoteRun_lock.txt` 由 PokeCard 持有（java -r PokeCard 與 Ankulua 都在跑），本輪不搶鎖。要等下次排程的 MissionSpe 遇到該分支才有數據。
- 這些 #DBG 刻意保留到取得 ≥2 次失敗的分數資料為止（不套步驟 8 立即拔除）；無「已修復」。

## 2026-11-12 log review 追加
- 事實：11-12 05:47 `Start mission`→`challenge`→`new challenge`（05:48:01）→ 05:48:11 `1778204322415` Failed → 05:52:08 `dailyget`。無 `clear stage not found`、無 `DBG best score`（`MissionSpeChallengeNew` else 分支的診斷行未被印出）。11-11 20:37–20:41 同樣 `1778204322415` Failed ×1。
- 不能說：挑戰有沒有成功打完、`ChallengeStageCleared` 比對分數都沒有證據。
- 待裁示：無（繼續等排程累積 DBG 證據）。


## 2026-11-13 MissionSpe 週四換圖（/game-fix 幫我更新 MissionSPE 的圖）

事實（log＋截圖）：
- 11-12 活動更新後 MISSION 段舊樣板失效，已全部重抓，新檔用唯一語意名：`MissionSpeHomeStory1.png`（STORY I，已進入主頁標記）、`MissionSpeStory2.png`、`MissionSpeStoryEnter.png`（ENTER 文字 235x85，不含 ⓘ）、`MissionSpeRepeat.png`（從 034758_MSRepeat 重切，離線比對自己卡片 1.000、鄰近 1-10 緞帶 0.562，舊圖在新版面 <0.5）、`MissionSpeChallengeBtn.png`、`MissionSpeSignIn.png`。
- live 驗證：11-13 05:46 排程 run 走完 MISSION（Story2→ENTER→REPEAT→快速戰鬥→確認）、挑戰、簽到，該段 log 無任何 Failed、無 `mission not run`（可見 05:46:24 Start mission → 05:49:16 challenge → 05:52:12 dailyget）。07:34–07:53 單跑再跑一次：REPEAT 命中，但當時 1-11 票數 0/5、快速戰鬥灰色 → `mission not run`、挑戰頁按鈕灰色 → `1778204322415` Failed，皆為「今日次數已用完」客觀做不到，不是樣板失效（截圖 074710_MSRepeat、074937_1778204322415.p）。簽到 07:51 無 Failed。ExitAPP 07:53:21，鎖 07:53:28 釋放。
- 收尾：`MissionSpeMissionEndDate` 改為 2026-11-19（已拔 #TMP）；MISSION 段 4 個 #DBG 截圖已拔；檔尾 toggle 已恢復註解。保留 `MissionSpeChallengeNew` 的 #DBG（11-11 裁示：至少 2 次失敗樣本前不拔，本次無失敗樣本）。dup-check 6A：MissionSpe 無重複區塊。測試截圖 28 張（_MSHome/_MSStory/_MSEnter/_MSRepeat）已封存 `\\192.168.14.14\OldData\game-fix\nikke\2026-11-13\MissionSpe\Detail\`（含 MANIFEST.txt）。

不能說：①`1778204311964`（快速戰鬥確認）與 `1778206621858` 的樣板是否仍有效，是靠 05:46 run 無 Failed 推論（兩者皆 exist 型，Not Found 不留 log），不是逐張截圖確認。②挑戰頁「新關卡／灰按鈕」路徑今日次數用完，未再驗。

踩雷／設計記錄：
- 樣板檔名撞名：數字檔名 `17930000000NN.png` 在 MissionSpe／PVPchampion／PersonalChallenge／PersonalChallengeNew 間重用，我 11-12 的工作覆蓋了 `013/015/016`，已改唯一語意名；REPEAT 原圖從快照 2026-11-12_1856 取回，`013/015` 原圖無法取回、已重抓。
- 裁圖含 ⓘ 圖示：pic_click 點隨機點，點到 ⓘ 開了「幫助」對話窗；ENTER 樣板只裁文字。
- `MissionSpeEnter()` 的 5 分鐘 timeout 從函式入口起算，BackTitle 啟動遊戲（約 4 分鐘）會吃掉預算。正式排程時遊戲已開，不影響；僅單跑測試要先 BackTitle。未改程式（待裁示：是否改成從進入主頁後才計時）。
- 單跑排隊：鎖被 GF2／Ankulua／Bahamut 佔用，測試排隊約 1 小時（06:34→07:41）。
未封存：Nikke.sikuli 內舊且未引用的 `MissionSpeChallenge.png`、`MissionSpeEnterPage.png`、`MissionSpeMission.png`、`MissionSpeMissionEnter.png`、`MissionSpeMissionRepeat.png`（尚未確認 Nikke.html 是否引用，留待下次確認再依規則 9 封存）。


## 裁示結果（2026-11-13，log review 後詢問）
- 問題：`MissionSpeEnter()` 5 分鐘逾時從函式進入就算，遇遊戲啟動約 4 分鐘會吃掉時間（僅單跑測試受影響）。
- 使用者回答：「依照 /game-fix 處理」。決定：走 game-fix 流程處理該逾時；依 game-fix 規則 10，逾時出口須為復原重試而非跳過，改法在動手前先看 `MissionSpeEnter` 現況。

**修改記錄（2026-11-13，/game-fix 處理，快照 `D:\GameKnownGood\Nikke\2026-11-13_1043`）**
- `MissionSpeEnter()`（Nikke.py:1227）：移除「5 分鐘後 `break`」；每圈仍先 `BackTitle()`（其 15 分鐘升級路徑最終重開機）再點活動圖示，直到 `MissionSpeMission` 出現。原本出口是 `write_log('MissionSpeEnter timeout')`＋`break`，屬 game-fix 規則 10 的「逾時跳過」。
- 最壞情況：活動圖示一直找不到時，這個迴圈不會自己結束，`RemoteRun_lock.txt` 會被一直佔住，擋到 GF2／Ankulua／Bahamut；唯一外部閘門是 `MissionSpe()` 開頭的 `game_day < MissionSpeEndDate`（目前 11-19）。換活動後若沒更新日期，會卡在這裡。
- 狀態：**尚未 live 驗證**。測試時 `RemoteRun_lock.txt` 由 PokeCard（09:50 起）持有、Ankulua 排隊中，等鎖空出來再單跑 MissionSpe。


## 裁示結果（2026-11-13，/game-fix --all）
使用者回答：「先維持不設上限」（問題：MissionSpeEnter 逾時只重試、卡住時可能長時間占鎖）。做法：不加總時間上限，維持規則 10 的重試；之後遇到實際卡住畫面再討論。待裁示已裁示。

## 2026-11-21 /game-fix 更新 missionspe（新活動 Sky On the Rock，進行中，未驗證）
### 事實
- 新活動 Sky On the Rock（劇情活動，11-19 起，畫面剩餘 11 天；結束日未在畫面確認）。活動首頁有 挑戰、商店、記錄保管所、任務（Achieve Flight 成就）；**沒有每日簽到**；記錄保管所＝舊活動相簿。
- 已新增圖（Nikke.sikuli）：MissionSpeSkyIcon.png（大廳橫幅）、MissionSpeSkyHome.png（商店鈕＝進入首頁標記）、MissionSpeSkyChallenge.png（挑戰鈕）、MissionSpeSkyLogo.png（未被引用）。
- Nikke.py 已改：MissionSpeEndDate=2026-12-03（依週四慣例推，未確認）、MissionSpeIcon/Mission/Challenge 指向新圖；MissionSpeMissionEndDate 維持 11-19（MISSION 段暫停）；EnterPage／DailyGet 圖沿用舊檔（本活動無對應畫面）。
- 單跑 17:48 `MissionSpe()`：log 只到 `MissionSpe_challenge`，之後約 34 分鐘無 log，18:22 BackTitle_WhileForceBreak→ExitAPP，截圖停在標題畫面（TOUCH TO CONTINUE）。
- 使用者 18:4x 中止並接手遊戲（要自己登入使用）；檔尾單跑開關已改回註解。
### 不能說
- 不能說新圖有效或無效：沒有 Failed／截圖指出是哪一步卡；為何回到標題畫面、BackTitle 為何停在標題畫面未離開，皆無證據。
### 待裁示
- 無（使用者說晚點再叫我繼續；續跑前需確認遊戲沒被使用者佔用）。

## 2026-11-21 20:49 單跑 #3 結果（接上方「進行中」節；快照 `D:\GameKnownGood\Nikke\2026-11-21_1730`）
### 事實
- 17:48 單跑停住與 19:33 單跑空轉的共同成因＝**`MissionSpeIcon` 樣板不符**：MissionSpeSkyIcon.png（整塊橫幅）在實際大廳只比到 0.888 且位置錯（191,888），所以 `MissionSpeEnter()` 每圈 BackTitle→找不到圖示→再來，無 Failed 行（單跑 #2 空轉逾 1 小時，我用 TaskStop 停掉並刪孤兒鎖）。證據：迴圈截圖 `*_MSEnterLoop.png`（共 114 張）全在大廳；離線 Finder 比對。
- 修法：改用從實跑大廳截圖裁的 `MissionSpeSkyIcon2.png`（「Sky On the Rock」字樣，100x62），`MissionSpeIcon = Pattern(...).similar(0.90)`。離線對 112 張實跑大廳截圖：最低 0.939、位置固定 (1205,795)；對活動首頁／挑戰頁／其他畫面不誤中（≤0.53）。
- 單跑 #3（20:49:21～20:54:26，exit 0，鎖建立→釋放）：`MissionSpe_challenge` 20:49:24→進活動 1 圈即成功→20:50:14 挑戰頁截圖（1-1 WARNING 關卡、票 1/1、剩餘 11 天）；log 無 `clear stage not found`、無挑戰段 Failed；20:52:16 `MissionSpe_dailyget`→`MissionSpeSignIn` Failed 20:53:06、`1789883437649` Failed 20:53:21（預期：本活動沒有簽到）→20:54:17 `ExitAPP_Start`。
- 6A `dup-check.ps1 -Function MissionSpe`：無重複區塊。`#DBG`（MSEnterLoop）已拔，檔尾 toggle 已還原（與快照 diff 只剩本次 5 行變數）。
- 封存：123 個檔（測試截圖、舊 SkyIcon.png、未引用 SkyLogo.png、Recon5/FT 測試腳本）→ `\192.168.14.14\OldData\game-fix\nikke\2026-11-21\`（MANIFEST.txt，大小驗證通過，原檔已刪）。
### 不能說
- 不能說挑戰「已打完」：單跑期間沒有挑戰後畫面或獎勵畫面，只確定流程走到挑戰頁並往下跑、無錯誤；票 1/1 是否被消耗沒有證據。
- 不能說 12-03 是活動結束日（畫面只有「剩餘 11 天」）。
- 不能說排程實跑通過（只有單跑）。
### 待裁示
1. dailyget 段本活動沒有簽到，每次排程會固定 Failed 2 次（約 30 秒）：要拿掉這段呼叫、還是保留？（動使用者既有程式碼）
2. MISSION 段（`MissionSpeMissionEndDate`＝11-19）是否重新抓圖恢復？
3. 活動結束日確認後是否更新 `MissionSpeEndDate`。

## 裁示結果（2026-11-21，收尾一次問完）
- 結束日：使用者原話「我規定裡面寫的不是說下一個星期四嗎…依照我之前要求的邏輯應該是 11/26」→ `MissionSpeEndDate` 已改為 `2026-11-26`（下一個週四；`game_day < 該日才跑`）。注意：畫面寫剩餘 11 天（約 12-02 結束），11-26 起整個 MissionSpe（含挑戰）會被跳過；若活動確實撐到 12-02，這幾天的挑戰不會跑。已知取捨，依使用者規則。
- dailyget 段：使用者選「保留不動」→ 每次排程仍會有 2 筆 Failed（約 30 秒～2 分鐘），不改程式碼。
- MISSION 段：使用者反問「恢復的意義是什麼？」，尚未選擇；目前維持暫停（`MissionSpeMissionEndDate`＝11-19，log 印 `mission end date skip`）。已向使用者說明：恢復＝重截快速戰鬥相關圖並把該日期填成下一個週四；本活動目前只確認有挑戰頁，是否有 MISSION 快速戰鬥內容未查。
- 以上「待裁示」1、3 已裁示；2 待使用者回覆說明後決定。

## 2026-11-21 規則補記（使用者要求「規則記在專案、不要記在 py 備註」「週四規則要有記錄」）
- 週四規則原本就有，但分散且互相矛盾：SOP 步驟 2 寫「EndDate＝週四當天」、11-05 節又寫「EndDate＝活動結束日、週四只動 MissionEndDate」，我照後者並自己推算結束日 12-03 → 被使用者糾正。
- 已整併為 SOP 單一準則段「日期填法（唯一準則）」；game-fix 新增規則 13（規則只記文件、py 只留一行指標）；nikke `agent/AGENT.md` 硬性規則加 3a 指向該準則。
- 仍未裁示（SOP 已標明遇到就問）：今天剛好週四算不算「下一個」；活動跨多週時每週四是否延後 `MissionSpeEndDate`。

## 更正（2026-11-21，使用者指出我誤解）
- 上一節「裁示結果」把 `MissionSpeEndDate` 改成 11-26 是**錯的**。使用者說明：只有 MISSION 段的時限是下一個週四；挑戰、簽到等其他段時限都是到活動結束。
- 正確：`MissionSpeEndDate`＝活動結束日隔天（剩餘 11 天 → 12-02 週三最後一天 → 12-03，與原填值相同，畫面未直接寫結束日，依此推算）；`MissionSpeMissionEndDate`＝下一個週四 11-26，但該段目前暫停（11-19），恢復時才填。已把 `Nikke.py` 改回 12-03。
- 根因：上一個 session 的 SOP 沒寫清楚「只有 MISSION 是週四」，且兩處寫法互相矛盾；已重寫 SOP「日期填法（唯一準則）」為兩列表，AGENT.md 3a 同步更新。

## 2026-11-21 22:30 單跑 #4：挑戰段是否真的打完（使用者：「missionspe 還沒處理完」）
### 事實
- 暫時加 `_MSChalPrep`／`_MSChalAfter` 兩張截圖，只跑 `MissionSpe()`＋`ExitAPP()`（22:30:22～22:40:05，exit 0，鎖釋放）。
- 挑戰頁截圖（22:34:55／22:35:21／22:35:42）：票數 **0/1**，「快速戰鬥」「進入戰鬥」皆灰；log `22:35:28 Failed: 1778204322415.png`（確認鈕）＝今天的票已用完、按鈕不可按，不是圖壞。
- 20:50 挑戰頁截圖票數為 1/1；兩者之間只有 20:49 單跑碰過挑戰段 → 20:49 那次應已打完並耗掉票。
- 測試碼已拔（Nikke.py 與測試前 diff 無差），6 張截圖封存 `OldData\game-fix\nikke\2026-11-21b\`。
### 不能說
- 不能說 20:49 一定是我的單跑打完：中間無打後畫面，也無獎勵畫面，是由「票 1/1→0/1」推得（使用者本人若同時間打過也會如此）。
- 不能說排程實跑通過；這條挑戰段在票用完後每天會有 1 筆 `1778204322415` Failed 屬預期（隔天重置才有票）。
### 待裁示
- 仍是：MISSION 段要不要恢復（使用者反問過意義，未答）。

## 裁示結果（2026-11-21 /game-fix --all 階段 B）
- 問題：MISSION（任務快打）段要不要恢復？使用者選「先偵察再決定」。做法：進遊戲看這個活動有沒有快打內容；有就恢復並實跑驗證，沒有就維持暫停，結果寫回本 item。上方該項 `待裁示` 已裁示。

## 偵察結果（2026-11-22 01:14–01:20，依裁示「先偵察再決定」）
- 走真實入口（`BackTitle` → 點 `MissionSpeSkyIcon2.png`，相似度 0.97）進 Sky On the Rock 活動主頁，剩餘 11 天（約 12-03 結束）。
- 主頁只有四個入口：**挑戰**（BOSS 挑戰卡，每日 0/1，1-1 CLEAR STAGE；現行 `MissionSpeChallengeNew` 在跑）、**任務**（Achieve Flight 成就清單，領獎用，不是關卡）、**紀錄保管所**（活動相簿，只有劇情回顧）、**商店**（PLANE SHOP）。
- **沒有 STORY／MISSION 快速戰鬥關卡入口**，舊版 `MissionSpeStory2`／`MissionSpeMissionEnter`／`MissionSpeMissionRepeat` 對應的內容在這個活動不存在。
- 結論：MISSION 段**維持暫停**（`MissionSpeMissionEndDate` 不動、不重截圖）。不是「還沒偵察」，是「活動本身沒有這段」。下個有 MISSION 關卡的活動再重新評估。
- 附帶：商店有「購買全部」鈕、活動幣餘額 480，供 `done-missionspe-event-shop-auto-exchange.md` 使用。
- 收尾：偵察腳本 `NikkeEventRecon`（ExitAPP 後放鎖，log 01:20:05 ExitAPP_Start → 01:20:12 lock deleted，此腳本的 ExitAPP 無 `finish` 行）。遠端工作列在偵察開始前就有 2 個 NIKKE 圖示，是 11-22 事故殘留還是正常 launcher 視窗未確認，見事故 item。
- **更正（2026-11-22，使用者糾正）**：上面「沒有 MISSION 段」的結論**作廢**。使用者指出主頁中央的大「Enter」（對應 `MissionSpeEnterPage`）就是進關卡的入口，我偵察時漏點。重新偵察中，結果追加在下方。

## 2026-11-22 /game-log-review nikke：還原 MISSION 後首次排程實跑（05:49～，11-22 排程）
### 事實（log＋截圖）
- `MissionSpeMissionEndDate`＝11-26 已生效，MISSION 段有執行。新圖三張都 wait Failed：`05:50:03 MissionSpeSkyEnterBtn`（0.9）、`05:50:34 MissionSpeSkyNormal`、`05:50:41 MissionSpeSkyRepeat`，`05:50:47 1778204300605` Failed，`05:50:53 mission not run`。
- 截圖 `Detail\055003_P(MissionSpeSky…png`、`055047_1778204300605.p.png`：遊戲**確實在活動首頁**（Sky On the Rock，大「Enter」可見，剩餘 10 天，吉他票 5/5）。所以 EnterBtn 失敗不是畫面不對，是樣板問題：`MissionSpeSkyEnterBtn.png` 是裁在籃子背景上的 Enter 字樣（偵察時就記為偏弱），0.90 比不中。Normal／Repeat 是在關卡頁，進不去所以後續連鎖失敗（Normal／Repeat 本身有效性未在本輪驗證）。
- 挑戰段（獨立症狀）：`05:52:03 challenge` → 截圖 `055249_MissionSpeChalP.png` 畫面是「活動相簿」頁（相框中的回憶、少女的突襲 A／B…），不是挑戰頁 → `05:53:00 clear stage not found`、`DBG best score 0.497 at (809,899)`。
- dailyget：`05:55:18 MissionSpeSignIn` Failed、`05:55:36 1789883437649` Failed（本活動沒有簽到，依 11-21 裁示保留，預期）。截圖停在活動首頁。
- 同日其餘：run 05:49 起、`Nikke_End` 06:33:09、`ExitAPP_Start` 06:14:20 早於鎖刪除，乾淨結束。
### 不能說
- 不能說挑戰段為何進到活動相簿（11-21 單跑 #3／#4 同一張 `MissionSpeSkyChallenge` 是進挑戰頁的）：本輪該段前一步（MISSION 失敗後）的點擊序列與 11-21 不同，但**沒有證據**證明 MISSION 失敗造成這個結果，兩者先分開記錄。
- 不能說 `MissionSpeSkyNormal`／`SkyRepeat` 圖是否有效（沒走到那一頁）。
- 不能說 MISSION 已恢復：目前是「還原後首次排程實跑失敗」，仍待 live 驗證。
### 待裁示
- 無（屬 game-fix 範圍：重裁 Enter 樣板（以含完整 Enter 字樣＋雲底、相似度可調）→ 單跑到 `MISSION` 成功，並同輪查挑戰段進相簿的成因；做完 ExitAPP 才放鎖）。

## 2026-11-22 /game-fix missionspe：換 Enter 樣板＋單跑實測（09:05～09:24）
### 做了什麼
- 動作：`MissionSpeSkyEnterBtn.png` 換成含完整「Enter」字樣＋雲底的裁切（163x70）。離線以 SikuliX Finder（門檻 0.40）對所有活動首頁截圖比對：≥0.999、無誤中其他畫面。舊圖封存 `\192.168.14.14\OldData\game-fix\nikke\2026-11-22\replaced_images\`（含 MANIFEST）。known-good 快照：`D:\GameKnownGood\Nikke\2026-11-22_0900`。
- 驗證：`Nikke.py` 檔尾 toggle 只跑 `MissionSpe()`＋`ExitAPP()` 單跑（09:05:55 起），跑完已還原，`grep "#TMP"` 無輸出（`MissionSpeChallengeNew` 內的 `#DBG` 依 11-11 裁示保留）。
### 事實（log＋截圖）
- MISSION 鏈 live 全部 Found：Enter（09:13:53）→Normal→Repeat→快速戰鬥→MAX→進行戰鬥→關閉，無 `mission not run`。
- 挑戰段：`09:15:49 challenge` → `MissionSpeSkyChallenge` Found（09:16:26）；截圖 `091636_MissionSpeChalP.png`＝挑戰頁 1-2 CHALLENGE STAGE（**不是活動相簿**）→ `ChallengeStageNew` Found → `09:16:42 new challenge` → `1778204322415.png` wait Failed（09:16:52；截圖 `091652_1778204322415.p.png`＝「進入戰鬥」面板、按鈕在畫面上、快速戰鬥灰）→ `1778985410326.png` Found（09:16:57）。
- dailyget：`MissionSpeSignIn`（09:21:31）、`1789883437649`（09:21:47）兩條 Failed，與 11-21 裁示一致（本活動無簽到，預期）。
- 收尾：`ExitAPP_Start` 09:22:42、無 Fail、`RemoteRun_lock.txt deleted` 09:22:50、exit 0、無 `java -r` 殘留。`ExitAPP()` 本身沒有 `finish` 標籤（只有 `Start`／`Fail`），所以以「無 Fail＋順序在放鎖前」判定。再跑 ExitAPP-only 殘留檢查（09:23:31～09:24:06）：`closed 0, icon left=False`，遠端機無遊戲殘留。
- 環境（單獨記）：09:07:14 `RunCMD Fail`、09:08:05 `EnterGame RebootRemote Fail`（單跑開始時遠端機上 Nikke 沒開，`RunCMD` 依賴預先開著的遠端 CMD 視窗，屬已知未修，見 game-sikulix-index）；下一圈自行恢復（09:09:29 launcher→09:10:35 StartGame）。
- 6A 重複檢查：`MissionSpe` 區（1319–1387）無重複；既有重複在 `FrontlineBaseGetHeart*`、`FrontlineBaseMission*`、`FrontlineBaseRecycleRoom`（使用者既有程式碼，只記不改）。
### 不能說
- 不能說「已修復」：目前是 MISSION 鏈單跑 live 看到 Found；排程實跑（11-23 起）尚未驗。
- 沒有畫面證據證明吉他票實際消耗、快速戰鬥結果或挑戰是否打完（無打後／獎勵畫面）。
- 活動相簿誤點（11-22 05:52）本輪未重現，成因不明；不能歸因於 Enter 樣板。
- `1778204322415` 在 new challenge 分支 Failed 的原因只知畫面是「進入戰鬥」面板，樣板用途與失敗成因未判定（11-21 記為票用完的預期失敗，本輪票面 1/1 仍 Failed，兩者不一致，沒有進一步證據）。
### 待裁示
1. `1778204322415` 在 new challenge 分支的 Failed（使用者既有程式碼）：要不要處理？
2. 活動相簿誤點：維持 `#DBG` 蒐證至 ≥2 次失敗樣本（11-11 裁示），本輪不動，除非使用者另有指示。

## 裁示結果（2026-11-22 /game-fix missionspe 收尾詢問）
- 使用者原話（`1778204322415` 在 new challenge 分支 Failed）：「有些活動在這兩個步驟中間會多一張圖要多一次點擊／有些活動不用／專案紀錄裡面沒有寫到這件事情嗎？／沒有的話要記錄在專案裡面」。
- **領域規則（使用者告知）**：「快速戰鬥 → 進行戰鬥」兩步之間，**是否多一張確認圖＋多一次點擊，依活動而異**：有些活動要、有些不用。所以 new challenge 分支的 `1778204322415`（進行戰鬥確認框的藍色按鈕）在「這個活動沒有這張確認框」時 Failed，**不等於樣板壞掉或流程錯誤**；換新活動時要先看該活動的挑戰流程有沒有這個中間步驟，再決定樣板與分支怎麼走。
- 查記錄的結果：程式面成因早已記在本檔「/game-fix 挑戰頁 `1778204322415` 灰色成因查證（2026-11-09）」（new challenge 分支沒有先點快速戰鬥，所以進行戰鬥確認框不會出現，空等 10 秒必 Failed）；**「各活動有無中間確認步驟不同」這條領域規則之前沒有記**，本節補上，並同步寫進 `STATE.md` 與限時活動重抓圖 SOP。
- 更正：上方 2026-11-22 節「不能說」末項把 11-21 的「票用完預期失敗」與本輪「票面 1/1 仍 Failed」寫成「兩者不一致」，措辭不準。本輪 Failed 的成因以 11-09 查證與上述領域規則為準（本活動 new challenge 分支沒有該確認框／本分支沒有先點快速戰鬥），與票數無關；票數與是否真的打完仍沒有畫面證據，不能說。
- 本項決定：維持 11-10 裁示「接受現況」，**不改 `Nikke.py`**（使用者未授權改程式）。上方 2026-11-22 節「待裁示」1 已裁示（以說明回應，沿用接受現況）。
- `#DBG`（活動相簿誤點蒐證）：使用者選「繼續保留（Recommended）」。待裁示 2 已裁示：`MissionSpeChallengeNew` 內 `#DBG` 保留，蒐證至 ≥2 次失敗樣本，本輪不動。
- 使用者選「先停在這裡」：`/game-fix --all` 的階段 B／C 與收尾總表本輪不繼續。

## 2026-11-27 /game-fix：MISSION 段隨 11-26 更新改版（修到關卡面板，最終確認事件待排程）
**事實（log＋截圖）**
- 11-26 更新後，舊 Enter 樣板 `MissionSpeSkyNormal.png`、舊重複樣板 `MissionSpeSkyRepeat.png` 在新關卡列表都不再 Found；新關卡列表預設開在 **Hard** 頁籤（Normal 灰），重複圖示改為蛋形刷新圖示。
- 新樣板（Nikke.sikuli，取自 `003901_1778204300605.p.png`）：`MissionSpeSkyHard.png`（84x78，Hard 頁籤，`.similar(0.90)`，借來確認進了列表）、`MissionSpeSkyRepeatEgg.png`（56x56，`.similar(0.90)`）。live：`P(MissionSpeSkyHard.png) S:0.9 Found`、`P(MissionSpeSkyRepeatEgg.png) S:0.9 Found`，快速戰鬥樣板 `1778204300605.png` 也 Found。
- `MissionSpeMissionEndDate` 依 SOP 設為下個週四 `2026-12-03`；`MissionSpeEndDate` 維持 12-03。
- 舊兩張樣板已複製到 `\192.168.14.14\OldData\00 Old Game Image\Nikke\`（cmp 核對無誤）後刪除本機。快照：`D:\GameKnownGood\Nikke\2026-11-27_0030`。
- 單跑（01:42，遊戲日 04:00 前）：點快速戰鬥後 MAX 樣板沒找到；除錯截圖顯示 1-9 EVENT 面板「快速戰鬥／進入戰鬥」兩鈕都灰（票費 1）。成因（次數用完／其他）**未判定**。
- 環境：首輪單跑 `OpenRemote wait fail`／`RunCMD Fail`（已知 CMD 視窗依賴，非本次改動）；第二輪使用者按托盤 Stop；第三輪正常。收尾 `ExitAPP` 01:50:09、鎖 01:50:22 刪除、無 java 殘留。測試 toggle／`#DBG` 已拔、測試截圖已清。
**不能說**
- 不能說「已修復」：快速戰鬥實際執行（MAX Found → 進行戰鬥點擊、無 `MissionSpe_mission not run`）沒有 live 看到，按鈕當時為灰。
**確認事件／下一步**
- 看 11-27 04:00 後的排程 MissionSpe：MAX Found、進行戰鬥被點、無 `mission not run`。若仍灰：查票數／關卡選擇（Event 09 vs 11）／是否該用 Normal 頁籤，另開調查，不憑猜測加限制。

## 2026-11-27 使用者回報：MISSION 打到第 9 關，應該打第 11 關（/game-fix 處理中）
**事實**
- 使用者看到 11-27 排程 MISSION 段（14:26:10 起，14:32:09 進挑戰；無 `mission not run`）打的是第 9 關，期望是第 11 關。
- 截圖 `003854_P(MissionSpeSky.png`（Hard 關卡列表）：Event 09／10／11／12 四列，**蛋形重複圖示只在 09 與 11 兩列**。上一輪我只拿蛋形圖示當 `MissionSpeMissionRepeat`（0.90），兩列都符合，pic_click 點到 09。除錯截圖 `014206_MSQuickDBG.png` 面板標題是 `1-9 EVENT` 也印證。
- 這是我 11-27 改版時漏掉的：SOP（`runtime/limited-event-recapture-SOP.md` 的 `MissionSpeMissionRepeat` 列）早寫明這個樣板要鎖定「特定關卡編號」，我卻只認圖示。
**改動**
- 新樣板 `Nikke.sikuli\MissionSpeSkyEvent11.png`（200x80，取自上圖 Event 11 列：數字「11」＋蛋形圖示）；`MissionSpeMissionRepeat` 改指它（.similar(0.90)）。快照 `D:\GameKnownGood\Nikke\2026-11-27_1510`。舊 `MissionSpeSkyRepeatEgg.png` 先保留，live 通過後再依規則 8 封存。
**不能說**
- 不能說已修好：`Event11` 樣板在 live 的比對（會不會誤中 09）還沒跑；快速戰鬥在 Event 11 上能不能按（票數）也沒看到。確認事件＝單跑 MissionSpe 看到 Found 的座標在 Event 11 列、面板標題 `1-11 EVENT`。
- 「要打哪一關」每週是否固定是 11：只有使用者這一句，下一次活動更新時依 SOP 重抓。

### 2026-11-27 15:25–15:40 單跑結果（Event 11 樣板）
- 單跑（toggle `BackTitle→MissionSpe→ExitAPP`）：`MissionSpeMissionRepeat` 點下去後面板標題截圖＝**`1-11 EVENT`**（選關正確，不再是 1-9）。快速戰鬥／進入戰鬥兩鈕灰（票 0/5，票費 1，當天已用完）→ 15:32:20 `mission not run`（預期）。
- 不能說：快速戰鬥在 Event 11 實際按得下去、MAX→進行戰鬥被點——今天沒票，驗不到；確認事件仍是下一個有票日的排程。
- 收尾：ExitAPP 15:40:05、鎖 15:40:16 刪除、無 java 殘留；toggle 與 `#DBG` 已拔（與快照 `2026-11-27_1510` diff 只剩樣板那行）；`MissionSpeSkyRepeatEgg.png` 已複製到 `\192.168.14.14\OldData\00 Old Game Image\Nikke\`、cmp 核對後刪本機。測試截圖 `153207_MSE11DBG.png` 已刪（看完才刪，證據只留文字）。
- 運作細節已整理到 `runtime/OPERATION-DETAILS.md`。

## 2026-12-02 空轉記錄（log-review）
- 15:09:17 起 MissionSpeEnter 在 `MissionSpeSkyIcon2.png` 找不到，空轉 2.5 小時以上；17:40 畫面活動倒數 10:19:27，活動未結束，EndDate 12-03 與畫面吻合。與 11-13「先維持不設上限」的關係與處理方向見 `todo-2026-12-02-missionspe-skyicon2-idle-spin.md`。

## 2026-12-03／12-04 /game-fix：新活動 A.C.P.U. Ho Ho Hold It!（MISSION 以外）
### 事實
- 換樣板：MissionSpeIcon／MissionSpeMission／MissionSpeChallenge／MissionSpeDailyGet／MissionSpeDailyGetCheck 改用 `MissionSpeAcpu*.png`（0.90）；`MissionSpeEndDate`＝2026-12-31。快照 `D:\GameKnownGood\Nikke\2026-12-03_2249`。
- 單跑 1（23:06–23:22）、單跑 2（23:25–23:38）：挑戰打完（0/1、1-1 CLEAR STAGE）、簽到 01 已領取。
- 重複進場探針（鎖 23:41:42 起，使用者回報「看起來卡住了」後停）：6 次進場中 5 次一下進去、1 次兩下。
  - 兩下那次：00:32:13 點橫幅後畫面是戰役地圖（野外），第二下成功。
  - 第 6 圈起卡在小遊戲 MECHA PATROL DRIFT 頁：BackTitle 約每 64 秒點首頁／返回無反應；手動長按這兩顆鈕也無反應（只試過這兩顆）；Finder 比對位置正確。
  - 該圈簽到點擊 00:34:20 Found，之後 BackTitle 在 00:34:51 命中 X `1734404568608`（簽到頁沒有這個 X；活動 3D 主頁左上小地圖有）。
- 收尾：只結束本次單跑 java，ExitAPP 後鎖 00:45:02 刪除；TEMPPROBE 行全拔、編譯通過。
- 證據：[evidence-2026-12-04-mspe-minigame-stuck](evidence-2026-12-04-mspe-minigame-stuck/)。
### 不能說
- 哪一下點擊把畫面帶進小遊戲（00:34:20～00:36:57 之間沒有截圖）。
- 橫幅點擊落到戰役地圖的原因。
- 小遊戲頁的返回／首頁為何不收點擊。
- 探針每圈只點簽到、沒點全部領取，與正式流程不同；正式流程兩次單跑未出現小遊戲卡住。
### 下一步（查成因的方法）
- 重跑探針時在每一次點擊前後各截一張圖，直接看是哪一下換頁。需佔遠端畫面約 40 分鐘以上，要避開排程班次。

## 2026-12-04 /game-log-review：12-03 非 MISSION 部分的排程驗證
- 早班 log：Icon Found 05:33:05、`MissionSpeAcpuChallenge` Found 05:33:34、`MissionSpeAcpuSignIn` Found 05:38:32、GetAll Found 05:38:47；無 `_BackTitleBreak`／HomeStuck；MISSION 依 end date 跳過（預期）。
- 只確認到樣板配對；簽到後沒有截圖。
- `1778204322415` 05:34:07 Failed，`053407_*` 畫面是「1-1 CHALLENGE REWARD」點擊繼續的過場。同圖 11-30(1)、12-01(2)、12-03(1) 也失敗過。構想（走 /game-fix）：這個過場出現時先點掉再找下一圖。

## 2026-12-04 /game-fix：挑戰段領獎過場
- 查證：05:33:51 走已通關分支，`1778204300605` 後直接出「1-1 CHALLENGE REWARD」過場（本活動沒有確認框），所以挑戰已完成；之後等 `1778204322415` Failed、`1778206621858` Not Found，過場留給下一段 BackTitle。
- 現有樣板 `1722255763597`（點擊任意處進行下一步）在過場命中 0.934。
- 新增 `MissionSpeQuickBattleNew()`（確認框／過場看到哪個處理哪個）。**尚未接線、未實跑**：當天票已用掉，只有下一次有票的班次能走到。

## 2026-12-05 /game-fix --all：對照 Nikke.py 現行程式
- 上面「尚未接線」已過時：`MissionSpeQuickBattleNew` 已接在 `MissionSpeChallengeNew` 過關分支（Nikke.py:1687）。尚無有票班次的 live 證據。

## 2026-12-05 /game-fix：A.C.P.U. MISSION 段（使用者：「幫我更新 MissionSPE 的 mission／期限跟慣例一樣到禮拜四」）
### 事實
- 路徑（`142630_PB0`～`142738_PB3`）：活動主頁 → 底部 STORY I → ENTER 頁 → Stage List（捲在底部，1-8～1-12）→ Event 1-11 → 面板（快速戰鬥／進入戰鬥，次數 3/5）。本活動沒有 Hard 頁籤。
- Nikke.py 改 4 行：`MissionSpeMissionEndDate`＝2026-12-10；`MissionSpeStory2`＝`MissionSpeAcpuStory1.png`；`MissionSpeMissionEnter`＝`MissionSpeAcpuEnter.png`；`MissionSpeMissionRepeat`＝`MissionSpeAcpuEvent11.png`（皆 0.90）。快照 `D:\GameKnownGood\Nikke\2026-12-05_1332`。
- 離線比對：三張在目標畫面 1.0；次高 Story1 0.777、Event11 0.794；`1778204300605.png` 在面板 0.969。編譯通過。
- 單跑結果記於下。

### 單跑結果（2026-12-05 15:02～15:20，改完的最後版）：成功
- log：15:03:11 `SingleRun_MsStart` → 15:13:52 `MissionSpe_challenge` → 15:18:00 `MissionSpe_dailyget` → 15:20:24 `SingleRun_MsEnd`＋ExitAPP → 15:20:32 鎖刪。沒有 `mission not run`／`mission panel not open`。
- 畫面：`1-11 EVENT` 面板（票 3/5）→ 快速戰鬥 MAX 3/3 → 結果頁有獎勵，背景票數 0/5。
- 挑戰：0/1（早班已打）；簽到：01～03 已領取、全部領取灰。
- 一次 `Failed: P(MissionSpeAcpuIcon.png)`（15:08:30，大廳有登入橫幅彈窗），重試通過。
- 觀察（改善效率用）：戰鬥結果頁停約 50 秒（15:10:55～15:11:47），之後 `BackTitleNew` 在關卡列表停約 80 秒（15:11:53～15:13:15）才往大廳；整輪含啟動登入約 17 分。
- 排程實跑尚未看到。
- 舊活動樣板（非 `MissionSpeAcpu*`）與 `MissionSpeFinderTest.sikuli`、本次測試截圖封存到 `\\192.168.14.14\OldData\game-fix\nikke\2026-12-05\`。

## 2026-12-12：本輪 STORY II，MISSION 到 12-17

使用者原話（附關卡列表截圖）：「幫我更新missionspe的mission，這一輪一樣到禮拜四，禮拜三跑禮拜四不跑」

- `MissionSpeMissionEndDate` 2026-12-10 → 2026-12-17；`MissionSpeEndDate` 維持 2026-12-31。
- 樣板換為 `MissionSpeAcpuStory2.png`／`MissionSpeAcpuEnter2.png`／`MissionSpeAcpuEvent11s2.png`；舊三張封存 `OldData\game-fix\nikke\2026-12-12\`。
- 單跑 17:53～18:00：三張新圖依序 Found → 快速戰鬥 → `1-11 EVENT` 結果頁 → 回大廳 → ExitAPP → 放鎖。
- 排程實跑未看到。觀察：12-13～12-16 有 `MissionSpe_Start mission` 且無 `mission panel not open`；12-17 起為 `mission end date skip`。
- 已知：進大廳前 `BackTitle` 逐一比對約 2～3 分鐘（舊行為，本次未改）。

## 2026-12-12 /game-fix --all 查證
12-05～12-12 每日有 MissionSpe 紀錄；本期結束日 12-17 起才會看到 mission end date skip。
