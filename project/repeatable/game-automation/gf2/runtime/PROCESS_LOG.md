# PROCESS_LOG — 逐 session 紀錄

> 新 session 往下 append。格式：日期 / 目標 / 做了什麼 / 產出 / 未完成。

---

## 2026-08-28 — session 1：專案建立 + 現況校對

**目標**：建立 GF2 long term project；把既有認知跟實際狀況校對。

**做了什麼**
1. 讀 `llm-wiki/wiki/index.md` → `game-automation-system.md`、`pic-click-migration.md`
2. 讀 `Skill("game-sikulix-index")` 與 parked 的 `skills/_inbox/game-sikulix-gf2/SKILL.md`
3. 實地校對 `GF2.py`（735 行、31 個函式、151 張圖）
4. 查 game-automation git log 與 `git status`
5. 比對 08-19 ~ 08-28 的 GF2 log（本機 2 天 + NAS 8 天）
6. 查 `Win32_Process` 確認 SikuliX 行程與 semaphore 狀態
7. 依使用者指定結構建立本專案資料夾

**產出**
- `project/longterm/gf2/` 六個檔案（INDEX / requirements-raw / agent×2 / runtime×2）
- 重生 GF2.py CODE INDEX（取代過期版本）
- 8 項 finding，記於 `RESUME.md`

**未完成 / 交棒**
- F6 的 08-27 reboot 迴圈根因未查（下一步 #1）
- F2 / F3 / F5 / F7 待使用者決定
- `TAXONOMY.md` 尚未補「longterm 可為目錄形式」的說明（見下）

**待辦：TAXONOMY 對齊**
`TAXONOMY.md` 對 `project/longterm/` 的格式欄寫「MD，不需日期前綴」，本專案是**目錄形式**。
`TAXONOMY.rules.json` 的 R6 只約束 `project/` 底下三個 bucket，未禁止目錄，**所以沒有違反 enforce 規則**，但文件描述需補一句。
改的話要同步兩份、commit 前綴 `taxonomy:`——尚未執行，等使用者確認。

---

## 2026-09-07 — session 2：使用者回報今日 log 異常（F9 建檔）

**目標**：使用者貼今日（09-07）log 片段，指出有「找不到圖」的部分，要求先查是否影響運作、並把這件事存進專案待辦。

**做了什麼**
1. verbatim append 使用者原話到 `requirements-raw.md`
2. 在 `RESUME.md` 新增 F9（`LimitEvent` 期間連續 pic_click Failed + `No reward`），標記 `open`
3. 更新「待使用者決定」清單、`最後更新` 日期

**產出**
- F9 finding（待查根因，未動手查）

**未完成 / 交棒**
- F9 根因未查（見 session 3）

---

## 2026-09-08 — session 3：查今日運作狀況 + F9 結案

**目標**：使用者要求檢查今天（09-08）GF2 跑的狀況，並把結果記回專案。

**做了什麼**
1. 用 `C:\ClaudeCode\work-script\game-log-query\game-log-query.ps1` 查 GF2 09-07/09-08 的 `summary`／`list-runs`／`search`（`pic_click`、`LimitEvent`、`Reboot|WhileForceBreak` 三組關鍵字）
2. 比對 09-07 兩輪（07:58~08:56、21:24~22:15）與 09-08 一輪（06:18~07:16）：三輪皆 `GF2_Start`→`GF2_End` 正常結束，0 個真正 error，也沒有 `RebootRemote`
3. 用同一天稍晚（21:37 LimitEvent）與隔天（06:33 LimitEvent）都成功拿到獎勵這點，判定 F9 的 pic_click Failed + `No reward` 是單次自癒的暫時性卡頓，不是圖片過期／改版（與 F3 無關）→ F9 disposition 改為 `accept`
4. 順手發現 `game-log-query.ps1` 的 `$NOT_FOUND_NOISE_PATTERN` regex 少算 `[pic_click][wait][HH:MM:SS] Failed:` 這種帶時間戳記括號的格式（不影響「真正 error」計數，只影響 noise 計數）；因為是跨專案共用 script，不在本專案動手改，改用 `spawn_task` 開一張獨立背景任務卡片交出去
5. 更新 `RESUME.md`：現在狀態、F9 disposition、額外觀察（記錄 log 工具的 regex 缺陷）、待使用者決定清單

**產出**
- GF2 09-07/09-08 運作狀況：正常，無需介入
- F9 結案（accept，附完整比對證據）
- 一張 `game-log-query.ps1` regex 修復的背景任務卡片（跨專案，非本專案待辦）

**未完成 / 交棒**
- F6（08-27 reboot 迴圈根因）、F2 / F3 / F5 / F7 仍 open，未在本 session 處理
- 08-27 那次舊回歸是否已自行恢復，未回頭查證（本次只看 09-07 起的新資料）

---

## 2026-09-08 — session 4：收到 Nikke session 轉知的驗證標準，補規則 + 回頭修正 F9 措辭

**目標**：另一個 Claude session（Nikke 專案）轉知使用者訂的新規則——宣稱「修復／驗證通過」前要有遊戲畫面上的實際狀態證據，不能只憑 `pic_click Found`／點擊成功的 log 下結論（Nikke 那邊今天才因為這樣被使用者當場糾正）。系統層 `sikulix-game-automation/agent/AGENT.md` 硬性規則 3 已補上這條，請 gf2 也記一份。

**做了什麼**
1. 核對 `d6682fc` 這個 commit 只動到 nikke + sikulix-game-automation 三個檔案，沒碰 gf2，確認我這邊的檔案不用先重讀再改
2. 在 `agent/AGENT.md` 新增**硬性規則 7**：驗證標準比照系統層，`Found` log 只證明點擊執行、不證明達成預期效果
3. 回頭檢查昨天（session 3）F9 結案的措辭——「同一天稍晚/隔天都拿到獎勵」這句本身也是純 log 推論（`Get reward`/`Frontline pushing deployment` 只是 log 文字，沒有畫面截圖佐證道具/進度真的增加），踩到跟 Nikke 一樣的坑，在 `RESUME.md` 補正：結論收斂為「log 顯示流程走到位、pic_click 零 Failed、且沒有重現」，「是否真的少拿獎勵」明確標記未經畫面驗證，disposition 維持 `accept`（不影響「非圖片過期」這個可用 log 客觀驗證的結論）

**產出**
- `agent/AGENT.md` 硬性規則 7（驗證標準）
- F9 措辭修正，符合新標準

**未完成 / 交棒**
- 同 session 3

---

## 2026-09-08 — session 5：PokeCard F10 諮詢 + 誤傳空白 IDE 風險，跟 game-scheduler 對齊後結案 F5

**目標**：PokeCard（另一個 session）傳訊問 F10（account1 連續三天卡 `friend_click`）打算「手動觸發＋全程監看＋卡住截圖」的做法是否恰當，順便問會不會跟 GF2 排程撞期。

**做了什麼**
1. 誠實告知 PokeCard：F9 是純 log 比對法，沒做過即時監看，這方法在「問題不重現」時才夠用，他們的情境該用即時監看+截圖，方向正確
2. 即時查證回答排程衝突問題：`Get-CimInstance` 查 java/javaw process、確認 `RemoteRun_lock.txt` 不存在、`game-log-query.ps1` 查 GF2 今天兩輪都已跑完（finish semaphore 存在）→ 23:24 當下無衝突
3. 查 process 時發現遠端機器上有個空白 SikuliX IDE（`javaw.exe -jar sikulix.jar` 無 `-r`，PID 13268，存活自 09-05）——**沿用本專案舊版 F5「搶焦點」框架**，回報給 PokeCard 當作風險提醒（並註明「殺不殺要先問使用者」）
4. 使用者本輪指示「跟 game-scheduler 討論 IDE，結論記回專案」，回頭核對 `../game-scheduler/runtime/PROCESS_LOG.md`，發現**使用者已於同一天 09-08 09:36 跟 game-scheduler 那個 session 澄清過**：這個 IDE 是使用者自己看 code/截圖用的工具，刻意開著，不是殘留異常，`game-scheduler` 已把「開著本身是問題」這個誤判更正掉——`agent/PROJECT.md` §8 記載的風險（打包衝突/點擊失準）只在「有人嘗試對同一份 `.sikuli` 打包部署、或它搶走滑鼠鍵盤控制權」時才成立
5. 本專案 F5 因此結案：`RESUME.md` 補一段「F5 結案補記」對齊 game-scheduler 的記錄，disposition 改 `accept`，移出「待使用者決定」清單
6. 回頭修正給 PokeCard 那則訊息裡的錯誤前提（cross-session 訊息）

**產出**
- F5 結案（`accept`，附 game-scheduler 對齊依據），不再需要使用者裁示殺不殺
- 誠實記錄了一次自己傳給 PokeCard 的過時資訊，並主動更正

**未完成 / 交棒**
- F6 / F2 / F3 / F7 仍 open
- PokeCard F10 根因本身不歸本專案管，留給 pokecard 專案自己追

---

## 2026-09-09 — session 6：wait-click Fail 長期工程啟動（GF2 這邊第一筆）

**目標**：使用者定調新政策——`method="wait"` 都是確定步驟，Failed 都是真問題不是雜訊，禁止改成 `exists` 迴避；要求先蒐集今天的 Failed 存進專案整理，之後逐步弄順流程。

**做了什麼**
1. 讀今天（09-08，當下時間 00:xx 屬於還沒變天）GF2 主 log，只有 1 筆 `[pic_click][wait] Failed`（22:00:43，`1755769139373.png`）
2. 查 `common.py:206` `CapturePic()` 原始碼，確認失敗當下有截圖存證（`Detail/<HHMMSS>_<pic>.png`），順便發現 `item[0:22]` 截斷會把檔名腰斬變成 `xxx.p.png` 雙副檔名的既有 bug（系統層，不在本專案動手）
3. 讀 `GF2.py:628-632` 原始碼 + 對應兩張樣板圖（`1755769090766.png`=「動態」分頁、`1755769139373.png`=「一鍵祝福」按鈕）+ 失敗截圖本身，確認根因：**當天祝福次數已達 3/3 上限，按鈕本來就不存在**，不是圖片過期或時機問題
4. 額外發現：這筆 Failed 之後，流程沒有中斷，`GetRewardClick()`+`savelog Complete` 照樣執行——`wait` 失敗目前不會真的中斷/標記失敗，只是被動吞掉，這個模式可能廣泛存在
5. 建立 `agent/AGENT.md` 硬性規則 8（wait Failed=真問題、禁止改exists的政策）、`runtime/wait-click-fails.md`（GF2 本地逐日追蹤表）、`runtime/evidence/2026-09-08-wait-click-fails/`（失敗截圖+兩張樣板圖+MANIFEST）
6. 使用者要求把這個目標也記到「專案的待辦」，查證後發現 `../sikulix-game-automation/` 那個 session 同一天已經做了系統層版本（5 支腳本、66 筆、含 GF2 這筆），且已寫進根目錄 `TODO.md`——不重複開一條，改成把 GF2 這邊查到的根因回填進他們的 catalog 檔案（`2026-09-08-waitclick-fail-catalog.md` GF2 那列），並在 `wait-click-fails.md` 頂部加上跟系統層的分工說明+互相連結

**產出**
- `agent/AGENT.md` 硬性規則 8
- `runtime/wait-click-fails.md`（GF2 本地追蹤表，第一筆已有完整根因）
- `runtime/evidence/2026-09-08-wait-click-fails/`（MANIFEST + 3 張圖）
- 回填 `../sikulix-game-automation/runtime/evidence/2026-09-08-waitclick-fail-catalog.md` GF2 列的根因
- `runtime/RESUME.md` 下一步補第 5 項

**未完成 / 交棒**
- GF2 這筆根因已查清但**還沒改程式碼**（`GetReward()` 缺祝福次數已滿的判斷分支）
- 「Failed 之後仍照樣宣稱 Complete」這個更廣泛的模式只在這一處觀察到，還沒盤點 GF2 其他函式是否也這樣
- 今天（09-09，calendar day）GF2 還沒開始跑（reset_hour=5，00:xx 還在昨天的 game-day），下次 session 查 log 記得從 09-08 之後的資料接著看

---

## 2026-09-09 — session 7：掃今日 wait-click fail（0 筆）

**目標**：使用者要求掃描今天的 wait-click fail，記錄問題到專案。

**做了什麼**
1. session 開頭 SessionStart hook 回報 pull 失敗（本地/遠端分岔），先跑 `workflow-backup-git.ps1 -Action pull` 同步，確認 already up to date 才繼續動檔案
2. 讀今天 `GF2_2026-09-09_Log.txt`：只跑了一輪（06:14:45～07:08:55，`GF2_End` 正常），**0 筆** `[pic_click][wait] Failed`
3. 順便核對昨天 F9-adjacent 根因判斷（祝福次數已滿）：今天這輪兩個 `GetRewardFriendHelp_Complete` 都正常跑到（07:05:04、07:07:09），包含昨天失敗的同一個區塊（`GF2.py:628-632`），佐證「次數沒滿時按鈕就點得到」的根因判斷
4. 查了 `plans/game-wait-click-fail-reduction/game-wait-click-fail-reduction.md`（前一個 session 已把系統層 wait-click 追蹤改成 CONTRACT.md 格式）——其 O1 的 `scope` 明確限定「2026-09-08 這個 game-day」，屬於已封存的稽核範圍，今天 0 筆的新資料不屬於 O1 範圍、也還沒有 O2（fix 驗證）可對應，**不動這份 CONTRACT 檔**，避免在別人的 Contract/Evidence 結構裡亂加東西撞到 I-1 規則
5. 把今天 0 筆的結果連同佐證記進 `runtime/wait-click-fails.md`；更新 `RESUME.md` 的最後更新日期

**產出**
- `wait-click-fails.md` 新增 2026-09-09 條目（0 筆，附帶佐證昨天根因判斷）

**未完成 / 交棒**
- GF2.py:630 的祝福次數判斷修復仍未動手（跟 session 6 一樣，這條本身不歸「掃描」任務處理）
- 之後哪天 GF2 又跑第二輪（比照 09-08 兩輪模式）且撞到同一問題，記得補記

---

## 2026-09-10 — session 8：稽核 `sec=0` exist-check（PokeCard 轉知的坑）

**目標**：PokeCard 傳訊轉知使用者要求——他們自己踩到 `common.pic_click(sec=0)` 是零等待即時檢查（不是 timeout 太短），已寫進 `skills/game-sikulix-template-recapture/SKILL.md`，請 Nikke/GF2 也評估自己腳本裡的同類呼叫，避免重複踩坑。

**做了什麼**
1. `grep -n "sec=0\b"` 核對 GF2.py，確認 18 處活躍呼叫（1 處已註解），跟 PokeCard 報的 19 筆吻合（含註解那行）
2. 逐一讀每處呼叫前後文，判斷是否包在有實質重試的外層迴圈裡（低風險）還是連續零等待、彼此無緩衝、前一步點擊可能觸發轉場（中高風險）
3. 分類結果：13 處包在 `EnterGame()`/`BackTitle()`/`FinishBattle()` 的重試迴圈裡，風險低；5 處（`GetRewardClick()` 107-109、`BackTitle()` 「Normal Check」161-167）是連續零等待鏈，風險中高，但 `BackTitle()` 這幾處有外層迴圈兜底（跟 PokeCard 案例的關鍵差異——PokeCard 那邊沒有外層迴圈接住），目前沒有已觀察到的實際失敗證據，屬預防性風險
4. 查 P1（GF2 是否在跑）：09-10 查證無 GF2 相關 java/javaw 行程，技術上可以動手，但依硬性規則 6（commit/push 前先問使用者），且這批屬於「還沒出事、主動防範」，不像 wait-click fail 已有 log 證據逼著修，選擇先記錄不直接改
5. 新增 `runtime/sec0-exist-audit.md`（完整逐項稽核表 + 建議修法）、`agent/PROJECT.md` 已知陷阱補一列、`RESUME.md` 下一步補第 6 項（待使用者裁示）

**產出**
- `runtime/sec0-exist-audit.md`（18 處逐項風險分級）
- `agent/PROJECT.md` 已知陷阱表新增 `sec=0` 條目
- `RESUME.md` 下一步第 6 項

**未完成 / 交棒**
- 5 處中高風險呼叫尚未修改，等使用者看過稽核結果決定要不要動手（若同意，修法已在稽核文件裡：比照同函式旁既有等待值改成非零 `sec`，不用動樣板圖）
- 沒有回頭去查 Nikke.py 那 41 處（不屬本專案範圍，留給 Nikke 自己的 session）

---

## 2026-09-11~09-12 — session 9：PokeCard common.py WIP 歸屬確認

**目標**：PokeCard（session `local_b46b67ca`）傳訊詢問：他們要改 `libs/common.py` 的 `detect_stage()`（讓它優先讀 `step["check"]`、沒有才退回 `step["action"]`），且在 work-tree 發現一份未 commit 的 `common.py` 修改內容剛好也是同一方向，想確認是不是 GF2 這邊留下的 WIP，會不會跟 GF2 衝突。

**做了什麼**
1. `git diff` 核對 work-tree `libs/common.py` 的未 commit 內容，確認跟 PokeCard 描述一致：`detect_stage()` 改成 `checker = step.get("check", step["action"])`；`run_flow()` 加了帶日文註解的 `idx==-1` restart-from-0 邏輯
2. grep 全部 `GF2.py` 找 `run_flow`/`detect_stage`，0 命中——GF2 完全沒用這套 FLOW/state 機制
3. 對照 `agent/PROJECT.md` CODE INDEX（GF2 實際用到的 common 函式只有 `pic_click`/`Semaphore`/`savelog`/`get_game_day`/`CheckDailyFinish`）與 `AGENT.md` 硬性規則 5（common.py 只讀不改）與本檔 8 個 session 紀錄（皆無動過 common.py），三方佐證這份 WIP 不是 GF2 留的
4. 回覆 PokeCard：確認非 GF2 WIP、對 GF2 無衝突、可以照他們方向改，建議去問 Nikke（`PersonalEnterSelfPVP()` 命名不像 GF2 風格）
5. PokeCard 後續回訊補充：最終決定的改動範圍擴大成「`detect_stage()` check 支援 + `run_flow()` idx==-1 restart-from-0」兩處配對一起改（不能只改一半，否則 `PersonalEnterSelfPVP()` 冷啟動會壞），純告知不需要我方再核對——因 GF2 本來就不用這兩個函式，範圍擴大對 GF2 仍然無感

**產出**
- 確認並回覆 PokeCard：GF2 與 common.py 這次改動（detect_stage + run_flow 兩處）無關、無衝突
- 本紀錄留存供之後回溯「為什麼沒有跟著改」

**未完成 / 交棒**
- 無新增待辦；純資訊性 cross-session 確認，GF2 專案現有 4 項待裁示（F2/F3/F7/sec=0 稽核）與下一步排序不受影響

---

## 2026-09-17 — session 10：使用者要求「查這幾天的 log，把 fail 的部分記錄成待辦」

**目標**：使用者要求檢查 GF2 這幾天的 log，把 fail 的部分記錄進本專案待辦，分條列項。

**做了什麼**
1. `game-log-query.ps1` 查本機兩天（09-16、09-17）`summary`／`errors`／`hotspots`：真正 error 0 筆、wait-click Failed 0 筆
2. 本機 `0AutoLog` 只留 2 天份，09-11~09-15 已封存到 NAS（`\\192.168.14.14\OldData\00 Old Game Log\Record\`），改直接讀 NAS 原始檔案：`RunCMD Fail`（已知坑）0 筆；用 `Start`/`End` 配對比對抓出 **09-13 一輪卡死**（21:58:45 `StartGame` 後靜默 54 分鐘無 `GF2_End`，直到下一輪 22:54:56 才靠 semaphore 等待後接手）
3. grep NAS 五天份 `[pic_click][wait].*Failed`：共 12 筆，5 筆是已知根因（`GetReward()` 630 行「一鍵祝福」祝福次數已滿）、7 筆是新位置（`Guild()` 283、`LivingRoom()` 226、`ExitAPP()` 701、`GetReward()` 602、`LimitEvent()` `SpecialEnter1` 397-398 ×2）
4. 逐一用 `grep -n` 對照 `GF2.py` 找出每張失敗樣板圖的函式/行號，並讀前後文確認「Failed 之後仍照樣宣稱 Complete」的既有模式在這批樣本裡同樣成立（12 筆全部如此，無例外）
5. 查 09-12 `SpecialEnter1` 區塊失敗時意外發現 F3 記錄已過期——現在原始碼 `SpecialEndDate1` 已被改成 `2026-09-17`（今天到期），代表這段期間使用者已處理過活動更新，F3「兩段皆過期靜默跳過」的敘述不再準確，`SpecialEndDate2` 則仍是過期狀態
6. 寫入 `wait-click-fails.md` 新增 09-11~09-15 表格（12 筆 + F3 更正說明）；`RESUME.md` 新增 F10（09-13 卡死）、更正 F3、更新現在狀態/下一步/待使用者決定/最後更新

**產出**
- `wait-click-fails.md`：09-11~09-15 共 12 筆 wait-click Failed 逐項記錄（位置＋log前後文＋根因判讀）
- `RESUME.md`：新 finding F10（09-13 卡死 54 分鐘，open）、F3 更正（`SpecialEndDate1` 未過期）、下一步／待使用者決定清單更新

**未完成 / 交棒**
- F10 根因未查（下一步 #3）
- 7 筆新位置 wait-click Failed 根因都還沒查（下一步／待使用者決定 #6）
- F3：`SpecialEndDate1` 今天 09-17 到期，下次 session 要先確認到期後 `LimitEvent()` 該區塊會不會又變回靜默跳過、要不要因應新活動再延期
- 「Failed 之後仍宣稱 Complete」這個系統性模式仍只是觀察記錄，還沒有逐函式盤點修復計畫

---

## 2026-09-17 — session 11：儲存樣式統一遷移（GF2/Nikke/PokeCard 三專案對齊）

**目標**：使用者要求依照 `\\192.168.14.14\download\claude-skills\02-project\repeatable\asset-maintain\project-running-maintain` 的儲存樣式重整本專案；先問清楚套用範圍，使用者回覆「Nikke 和 pokecard 現在也同步在其他 session 處理一樣的事情，你們三個統一下做法」。

**做了什麼**
1. 讀範例（`README.md`/`STATE.md`/`USER-PROMPT.md`/`items/done-*.md`+`todo-*.md`/`archive/`），確認它是純治理/流程文件專案（無程式碼、無 agent/、無 PROCESS_LOG）
2. 用 `grep -rl` 查全 repo 對 `gf2/` 路徑的跨檔引用，找到兩處會被破壞的既有引用：`plans/game-wait-click-fail-reduction/game-wait-click-fail-reduction.md`（NAS hook 治理的 Contract/Evidence 檔，逐路徑引用 `runtime/wait-click-fails.md`）、`llm-wiki/inbox/session-20260910-0127-gf2-nas-hook-fix.md`（引用 `RESUME.md` F9、`sec0-exist-audit.md`）
3. 帶著這個發現用 `AskUserQuestion` 詢問套用範圍（只換進度追蹤層 vs 完全比照範例 1:1 重建 vs 先給對照表不動手），使用者回覆點出 Nikke／PokeCard 也在同步處理，要三方統一做法
4. `ListAgents` + `list_events` 查兩個平行 session：**Nikke 已完成**遷移（`README.md`+`STATE.md`+`USER-PROMPT.md`+`items/`+`archive/2026-09-17-old-storage-style/`，`agent/`／`runtime/PROCESS_LOG.md`／`runtime/evidence/` 維持原位不動），**PokeCard 進行中**（正在寫 items/ 檔案）。讀 Nikke 的 `README.md`/`STATE.md`/`archive/.../NOTE.md`/兩個 `items/*.md` 樣本，確認具體格式慣例
5. 依 Nikke 的樣式原封不動套用到 GF2：`INDEX.md` 拆成 `README.md`（目標/真相優先序）＋ `STATE.md`（檔案結構），`requirements-raw.md` → `USER-PROMPT.md`，`RESUME.md` 的 F1-F10 逐一拆成 `items/*.md`（6 done + 8 todo，含 2 個新增的 pointer 項目分別指向維持原位的 `wait-click-fails.md`／`sec0-exist-audit.md`，避免重複維護），`agent/AGENT.md` 的讀取順序（§1）與收工前檢查表（§4）同步更新指向新檔名
6. `git mv` 舊三檔（`INDEX.md`／`requirements-raw.md`／`RESUME.md`）進 `archive/2026-09-17-old-storage-style/`，寫 `NOTE.md` 說明遷移原因與哪些檔案刻意不動（`agent/`、`PROCESS_LOG.md`、`wait-click-fails.md`、`sec0-exist-audit.md`、`evidence/`）
7. 確認 `agent/PROJECT.md` 沒有對舊檔名的引用，不需要改

**產出**
- 新結構：`README.md`／`STATE.md`／`USER-PROMPT.md`／`items/`（14 個檔案）／`archive/2026-09-17-old-storage-style/`（3 個舊檔 + NOTE.md）
- 刻意不變：`agent/AGENT.md`（已更新內部路徑指向）、`agent/PROJECT.md`、`runtime/PROCESS_LOG.md`（本檔）、`runtime/wait-click-fails.md`、`runtime/sec0-exist-audit.md`、`runtime/evidence/`
- 只採用範例的儲存樣式（README/STATE/USER-PROMPT/items 分檔），沒有引入該範例所屬 `claude-skills` repo 的治理機制本身（QA subagent gate、`/project-run`、`execute-item`、synology-git backend）——那套跟 GF2 的 SikuliX 自動化領域無關，跟 Nikke 的判斷一致

**未完成 / 交棒**
- 尚未 commit（照 `agent/AGENT.md` 規則 6，commit/push 前要先問使用者）
- 未回頭去看 PokeCard 那邊完成後的最終結構是否跟 GF2/Nikke 完全一致（PokeCard 當下仍在執行中，未等它做完）

（後續：commit 因共用 git index 併發問題意外併入 PokeCard 的 `14efcc8`，內容核對無誤，詳見 cross-session 訊息記錄；PokeCard 後續已依使用者裁示重做成本樣式，見 `97f880e`）

---

## 2026-09-18 — session 12：Market「Week free」連續多日找不到免費項目

**目標**：使用者回報「這幾天跑的 log」有個 week free buy 到今天（週五）都還沒成功，認為應該週一就能成功，要求檢查。

**做了什麼**
1. `grep` GF2.py 找到 `Market()` 函式（`GF2.py:356-360`）裡 `common.savelog(1,'Market','Week free')` 這個 tag，確認是 `MarketEnterFree("1783304109419.png")` 這段每週免費項目領取邏輯（GF2 專屬，Nikke/PokeCard 都沒有這個 tag）
2. 讀 `MarketEnterFree()` 原始碼（`GF2.py:293-300`）確認判讀方式：`method="wait"` 點擊 Item 進分頁，再用 `exists()` 檢查免費項目是否可領，能領記 `Complete market daily buy`，不能領記 `No free items found.`——這兩句 Week free／Daily free 共用同一組字面訊息，要靠緊接在哪個 tag 後面判斷是哪一段
3. 本機只留 09-17/09-18 兩天，09-14~09-16 已封存到 NAS，比照上次做法直接讀 NAS 原始檔
4. 逐日核對 09-14（一）~09-18（五，今天）共 8 輪 GF2 run 的 Market 區塊：09-14~09-17 連續 7 次「No free items found.」，09-18 06:43 第 8 次才第一次「Complete market daily buy」
5. 排除法：確認 `1783304109419.png`（Item 本身）這 5 天完全沒有 `[pic_click][wait] Failed`（分頁點得進去），也確認 8 輪 `GF2_Start`/`GF2_End` 全數正常成對（沒有漏跑或卡死）——問題精準定位在「進分頁後的免費項目 exists() 檢查」連續 7 次判定沒有
6. 確認 `MarketEnterFree()` 的失敗分支沒有呼叫 `common.CapturePic()` 存證，這 7 次沒有對應截圖可回頭比對根因，依 `agent/AGENT.md` §硬性規則7 不能從 log 文字直接斷定「樣板圖過期」或「遊戲畫面本來就沒有」

**產出**
- `items/todo-market-weekfree-not-found-mon-thu.md`（新增，含完整逐輪比對表）
- `STATE.md` 現況快照＋待辦索引新增一列
- `USER-PROMPT.md` 補記本次使用者原話

**未完成 / 交棒**
- 根因未查（log 層級的證據已到頂——需要使用者補充「每週免費」在遊戲端實際的重置/解鎖邏輯，或下次抓包時用 `common.CapturePic()` 之類手法留存畫面證據才能繼續往下查）
- 09-14~09-17 這幾天的份是否已經永久錯過，還是今天的成功已經補領到，未經查證，需使用者判斷
- 尚未 commit（同上，先問使用者）

---

## 2026-09-18（續）— session 13：套用 sikulix-maintain-method 方法論4 加診斷儀器

**目標**：使用者澄清「把步驟改成用 STATE」是指 Week free buy 的步驟，並指向 `../sikulix-maintain-method` 專案作為範例跟處理方式的依據。

**做了什麼**
1. 讀 `../sikulix-maintain-method/agent/PROJECT.md` 全文，確認相關的是方法論4（預期會出現的 exists 改用 `common.pic_click(method="find")`，失敗自動截圖）與方法論3（間歇性失敗預設先假設精準度問題，不要直覺延長 timeout）
2. 核對 `MarketEnterFree()`（`GF2.py:294-303`）判斷免費項目是否存在的那個 `exists()` 呼叫是裸呼叫、失敗無截圖——正是上一節查根因卡住的關鍵缺口，也符合方法論4「預期會出現」判準（週一到週五每天都該能領到，不是不確定的探測）
3. P1 檢查：`Get-CimInstance Win32_Process` 確認遠端只有 `Ankulua.sikuli` 在跑，GF2 未執行，可以動 `GF2.py`
4. 改 `GF2.py:295` 一行：`exists(Pattern(...).similar(0.90),10)` → `common.pic_click(Pattern(...).similar(0.90), sec=10, method="find")`，`sec` 維持 10 不變（刻意不跟著方法論3 的舊直覺延長 timeout，因為現有證據不支持時機類假說，這次要修的正是「沒有證據」這個缺口本身）
5. 依 `game-sikulix-run-validate` SKILL：GF2 folder mode 直接生效，不用打包 `.skl`；依 `agent/AGENT.md` 規則4 不即時連遠端測試，被動等下次真實排程
6. 更新 `items/todo-market-weekfree-not-found-mon-thu.md`（新增「已加診斷儀器」節）、`STATE.md` 現況快照

**產出**
- `D:\...\GF2.sikuli\GF2.py`（game-automation repo）已改 1 行，diff 乾淨（`git status`/`git diff` 核對只動到這一處）
- `items/todo-market-weekfree-not-found-mon-thu.md`、`STATE.md` 同步更新

**未完成 / 交棒**
- game-automation repo 的 `GF2.py` 改動尚未 commit（依規則6 先問使用者，且是獨立於 workflow-backup repo 的另一個 git repo，要分開問）
- 尚未經真實排程驗證（folder mode 已生效，下次 GF2 跑到 `Market()` 才會知道結果）
- 根本問題（週一到週四為什麼連續 7 次找不到）本身還沒解，這次只是加上失敗自動截圖，下次再失敗時才有畫面證據可以判斷

---

## 2026-09-18（續2）— session 14：使用者更正方向，改成 PokeCard 風格 FLOW/STATE 重構

**目標**：使用者指出上一節的小改動沒抓到重點，要求比照 `PersonalEnterSelfPVP(acc)` 的 PAGE-based FLOW/STATE 設計重構，並指示去問 PokeCard 那個 session。

**做了什麼**
1. 讀 `PokeCard.py` `PersonalEnterSelfPVP()`（706-745行）與 `common.py` `run_flow()`/`detect_stage()`（727-769行）原始碼，看懂機制：`detect_stage` 從後往前找哪個 stage 的 `check` 通過、`run_flow` 只從該 stage 之後接著跑 `action`
2. 用 `SendMessage` 問 PokeCard session 三個實務問題（check 圖怎麼選、中間過場頁怎麼拆 step、`BackTitle` recover 假設），對方逐行核對原始碼回覆，包含一個負向 check 的既有踩坑案例（`ProcessFriendRequests`）跟一個 GF2 專屬的真實發現（`BackTitle()` 沒有 `return`，已核對確認屬實）
3. 用 Read 工具直接開啟 7 張相關樣板圖確認畫面文字（不是憑檔名猜）：臻品／週期／品質甄選×2（無法判斷差異）／免費／購買／商城
4. 查出第二個「沒有 return」的既有缺陷：`GetRewardClick()`（105-109行）也恆回傳 `None`，若直接用 `and` 串進 action lambda 會讓整個 FLOW 恆判定失敗——用 `(GetRewardClick() or True)` 迴避
5. 使用者確認範圍：只重構 `MarketEnterFree()`，`MarketEnter()` 內部導航（含兩張無法判斷差異的「品質甄選」樣板圖）不動
6. P1 檢查（`Get-CimInstance`）確認 GF2 未執行才動手；改寫 `MarketEnterFree()` 成 2-step FLOW（`Enter_ItemTab`＋`ClaimFree`，後者 `check=False` 迴避負向 check 陷阱）
7. `git diff` 核對改動乾淨，只動到這一個函式；更新 `items/todo-market-weekfree-not-found-mon-thu.md`（取代前一節的小改動記錄）、`STATE.md`

**產出**
- `GF2.py:294-316`（game-automation repo）`MarketEnterFree()` 改寫完成，**尚未 commit**
- 記錄了 GF2 兩個既有的「函式沒有 return」缺陷（`BackTitle()`、`GetRewardClick()`），這次都用局部規避處理，沒有回頭修函式本身（跨函式影響面較大，不在本次範圍）
- 誠實記錄了行為變化：`and` 串接後「Complete」訊息現在要求全部子步驟真的成功（原本找到免費 tag 就先記 Complete），順手修正了 `wait-click-fails.md` 已知的「Failed 之後仍宣稱 Complete」問題的其中一處，但沒有全面盤點

**未完成 / 交棒**
- 尚未 commit（game-automation repo，先問使用者）
- 尚未經真實排程驗證
- `MarketEnter()` 內部那兩張無法判斷差異的「品質甄選」樣板圖，若之後要繼續往 FLOW 方向擴大範圍，需要使用者協助判讀或想辦法取得畫面截圖
- `BackTitle()`／`GetRewardClick()` 沒有 `return` 這兩個既有缺陷本身沒有修，只是這次繞開了——留意未來若有其他地方想比照 PokeCard 的 guard 模式（`backtitle_ok` 那種），會先撞到同樣的缺口

---

## 2026-09-19 — session 15：09-18 FLOW 重構的 O3 真實驗證，發現回歸

**目標**：使用者回報「今天的 daily buy free 看起來失敗了」，要求收集資訊。

**做了什麼**
1. 讀今天本機 `GF2_2026-09-19_Log.txt` 主 log，找到 06:42:59~06:45:13 這段 Market 區塊，Week free 跟 Daily free 都記成 `No free items found.`
2. 讀 Detail log（`Detail/GF2_2026-09-19_Log.txt`，注意不是 `GF2_GF2_...` 那份，那份是空的）逐行重建 `detect_stage`/`run_flow` 的實際執行序列，精確比對兩段的差異
3. 找到 `method="find"` 帶來的兩張失敗截圖（`Detail/064311_P(1753839451945.png`、`064512_P(1753839451945.png`），用 Read 工具直接看畫面內容，不是憑 log 猜
4. 截圖確認兩個不同根因：Week free 那次 `MarketEnter()` 完全沒被呼叫（`Enter_ItemTab` check 在導航前就假陽性判定 True），畫面其實還停在 `PeakWeekly()` 的「極限峰值」screen；Daily free 那次 `MarketEnter()` 有正常執行，但畫面顯示 Market 分頁列（新手禮包／臻品禮包／重逢禮遇／週期禮包／常駐禮包）**全部分頁標籤同時常駐顯示**，目前選中的是新手禮包，`Enter_ItemTab` 誤判已完成而跳過真正的點擊
5. 判定根因：`check: exists(Item, 0)` 設計本身的前提（check 圖只在真的抵達該 PAGE 才出現）在這種「分頁列全部常駐」的 UI 型態下不成立，跟 PokeCard `PersonalEnterSelfPVP()` 的 PAGE 型態不同；Week free 額外疊加短小裁圖（臻品，2字）在無關畫面上的視覺誤判
6. 更新 `items/todo-market-weekfree-not-found-mon-thu.md`（新增「09-19 O3 驗證」節，含完整序列重建跟截圖出處）、`STATE.md`

**產出**
- 兩個根因都有截圖佐證，非推測（符合 `agent/AGENT.md` §硬性規則7）
- 確認影響範圍：跟 09-14~09-17 一樣是「沒領到」，不是卡死，`Market()` 後續的 `MarketListBuy()` 系列有正常繼續跑

**未完成 / 交棒**
- 尚未動手修——三個修法方向（`Enter_ItemTab` 也改 `check=False`／重新抓分頁內容專屬標記／其他）列在 `items/todo-market-weekfree-not-found-mon-thu.md`，待使用者裁示
- `GF2.py` 目前狀態還是 09-18 那版（有回歸的版本），尚未 commit，也還沒決定要不要在 commit 前先修好
- `MarketListBuy()` 系列（Furniturebuy/Guildbuy/Schedulingbuy/Mindbuy/Proplebuy）今天全部 `not found`，是另一個獨立現象，本次只順帶記錄沒有深入查

---

## 2026-09-19（續）— session 16：走 `/project-run` Contract 流程修復回歸

**目標**：使用者要求「先把狀況都記錄到專案，然後用 /project-run 利用 state 方式處理，統一作法不要這邊精簡那邊特例」——即用正式 Contract 流程（起草→QA審核→執行→QA執行後審核）取代前幾節的隨手處理方式。

**做了什麼**
1. `Skill("project-run")` 載入流程本身；起草 Contract `plans/gf2-market-freeitem-flow-check-fix/gf2-market-freeitem-flow-check-fix.md`（O1 audit 濃縮前兩節已查明的根因、O2 fix=`Enter_ItemTab` check 改 `False`、O3 待真實驗證）
2. 用 `Agent` 工具建立 QA subagent（`ae1b0fb3dab7a06ac`）跑 `/qa-execution-mode` 審核 Contract——**第一輪 CHANGES REQUIRED**：QA 獨立重新查 `git diff` 後抓到 O2 的 verification 宣稱「只差一行」是假的，工作區當時 09-18 的 FLOW 重構根本還沒 commit，git diff 實際上是一大坨
3. 查證工作區才發現第三種變更混在一起：`SpecialEndDate1`（09-17→10-07）等限時活動參數被**非本 session** 改過（不確定是使用者還是哪個 session），跟本次任務無關
4. 修 Contract：O2 改成兩個獨立 commit（git-isolation 手法，`git hash-object`+`update-index --cacheinfo`，比照 `pokecard-capturepic-battle-not-found-overwrite` 先例）——Commit A 只含 09-18 FLOW 重構、Commit B 只含這次的 check 修復，兩者都不動 Special* 變更；O1 補「4/4 子項」的 scope 總量陳述
5. `SendMessage` 把修正版送回同一個 QA subagent（resume，不新建）——**第二輪 APPROVED**，QA 自己重新核對 `git diff` 確認跟第一輪回報的狀況一致，且兩個提議的 commit 在目前 diff 形狀下可以乾淨切開
6. 執行：P1 檢查 GF2 未執行 → 從 HEAD 抽出乾淨 base → 疊加 09-18 FLOW 重構 → `hash-object`+`update-index --cacheinfo`+`commit` 產生 Commit A（`423913c`）→ 疊加 check=False 修復（含一行指標註解，符合方法論1的註解紀律）→ 同樣手法產生 Commit B（`efe3be4`）→ `git diff` 核對兩個 commit 合計不含 `Special` 字樣、`git status` 核對 Special* 與 `GF2.html` 執行後依然 dirty → push origin+nas，三方 HEAD 核對一致 → 同步修正工作區實際檔案（folder mode 會讀到的版本），核對此刻工作區跟新 HEAD 的差異只剩 Special* 那些不相關變更
7. 更新 `items/todo-market-weekfree-not-found-mon-thu.md`（追加修復記錄，含 commit hash 與 O1/O2/O3 狀態）、`STATE.md`（現況快照＋待辦索引）

**產出**
- game-automation repo 兩個乾淨 commit：`423913c`（補記 09-18 FLOW 重構）、`efe3be4`（今天的 check 修復），origin/nas/本地三方 HEAD 一致（`efe3be4e903a3eb5a49a283dfdc0d5b1172094c4`）
- 意外查明並記錄了 game-automation 工作區裡一份非本 session 的既有變更（`SpecialEndDate1` 續期），刻意不動、如實記錄，避免被誤認為是這次任務造成
- Contract 三個 outcome：O1 GREEN、O2 GREEN、O3 RED（誠實記錄，待下次真實排程）

**未完成 / 交棒**
- O3 尚未驗證——下次 GF2 排程跑到 `Market()` 後，查 log／Detail log 確認 `Enter_ItemTab` 的 action 每次都真的執行、`ClaimFree` 判定反映真實畫面
- `SpecialEndDate1` 等限時活動續期變更仍是 dirty、未 commit，屬於 [[todo-f3-special-event-dates]] 的範圍，不在本次處理
- `MarketListBuy()` 系列今天全部 `not found` 這個獨立現象仍未查（上一節已記錄，本節沒有進一步深入）
- Contract 執行後審核（`/project-run` 步驟4，把執行結果送回同一個 QA subagent 審核執行過程與結果）**尚未進行**——本節只完成了步驟1（Contract核准）跟步驟2（執行），下一步應該把 Evidence 補進 Contract 檔案後送審

---

## 2026-09-19（續2）— session 17：`/project-run` 步驟4 執行後審核，Contract 結案

**目標**：QA subagent（`ae1b0fb3dab7a06ac`）的執行後審核結果回來，完成 `/project-run` 最後一步。

**做了什麼**
1. QA 獨立重新核對 game-automation repo 兩個 commit 的內容/diff 範圍、workflow-backup repo 的 Contract/Evidence commit 順序（I-1 規則1/5：Contract 區塊逐位元組核對未被事後修改）、O1 的 log 序列從 Detail log 原始檔案獨立重新推導、兩張截圖內容、O3 現況——**執行後審核 APPROVED**，無新增 finding，唯一附帶觀察（`PROCESS_LOG.md` 順便補了 session 13-15 的遺漏記錄，超出 O2 字面範圍但內容核對無誤，QA 判定不需重做）
2. 在 Contract 檔案補「完成狀態」段落記錄審核結果，commit `538a6f2`

**產出**
- `/project-run` 四步驟（Contract 起草＋QA 審核→執行→QA 執行後審核）全部完成，Contract 依 `/project-run` 定義的完成判定正式結案（O3 本身維持 RED 待真實驗證，不影響本次 `/project-run` 執行的完成判定）

**未完成 / 交棒**
- O3 仍待下次真實排程驗證（同上）
- workflow-backup repo 目前只 commit 未 push（跟之前的習慣一致，等使用者確認）

---

## 2026-09-20 — session 18：依 sikulix-maintain-method 方法論5 重新整理 GF2 待辦

**目標**：PokeCard session 轉知使用者裁示——新方法論5（同時間出現的多個症狀，分開記錄成獨立項目，不要編成單一因果故事，`sikulix-maintain-method/agent/PROJECT.md` commit `80f22ab`）已在 PokeCard 那邊套用，使用者要求 GF2 這邊也照同一套方法論掃描自己的待辦項目。

**做了什麼**
1. 讀方法論5 全文，確認核心原則：一個症狀一個獨立 `items/todo-*.md`；記錄事實不夾帶未經證實的因果推論；真的同時發生但無關要明講；待辦索引表一列對應一個機制，發現夾帶其他獨立構想要拆出來
2. 逐一核對 GF2 現有 15 個 `items/*.md`（含已讀過的 F3、F10、wait-click-fail-reduction-pointer，另外檢查 F6/F7/F8/F2/sec0-pointer 行數規模排除明顯疑慮）
3. 找到唯一一處違規：`todo-market-weekfree-not-found-mon-thu.md` 混了兩個不同機制——(a) 09-14~09-17（重構前舊碼）連續找不到免費項目、成因未知的原始謎團（仍是待辦）；(b) 09-18 FLOW 重構＋09-19 自己造成的回歸＋已修復（O1/O2 GREEN）。雖然檔案內文字已經正確排除兩者的因果關聯，但同一份檔案混合「已解決／未解決」兩種狀態，`STATE.md` 索引表無法一列對應一個機制，容易誤以為兩者一起結案
4. 拆分：`git mv` 原檔到 `archive/2026-09-20-item-split/`（保留原始內容，非刪除）＋寫 `NOTE.md` 說明拆分原因；新建 `todo-market-weekfree-mon-thu-reset-logic-unknown.md`（原始謎團，待辦）與 `done-market-weekfree-flow-check-regression-fix.md`（FLOW 回歸修復，已完成），兩份文件互相在開頭註明「這是獨立問題，不要混為一談」
5. 更新 `STATE.md`：現況快照的 Market 相關列改指向新檔名並註明是獨立機制、待辦索引表拆成一列指向原始謎團、已完成索引表新增一列指向修復記錄
6. F10（`todo-f10-0913-hang-unresolved.md`）的「同一輪 session 一併查出的關聯資訊」段落核對過——只是「在哪裡查到的」的來源指標，沒有宣稱因果關係，不算違規，不動

**產出**
- 15 個 items 掃描完畢，1 個違規已拆分（2 個新檔 + 1 個歸檔），其餘 14 個維持原樣
- `plans/gf2-market-freeitem-flow-check-fix/gf2-market-freeitem-flow-check-fix.md`、`runtime/PROCESS_LOG.md`（本節）對舊檔名的歷史引用不回溯修改（比照 Nikke 儲存樣式遷移時的既有慣例）

**未完成 / 交棒**
- 尚未 commit（同上，先問使用者）
- 本次是相對淺的掃描（讀完整內容的只有明顯有疑慮的幾份，短檔案只看行數排除），若之後想要更嚴謹的稽核可以逐份完整重讀

---

## 2026-09-27 — session 19：例行查一週份 log，記錄運作狀態

**目標**：使用者要求「讀取log並記錄一下運作狀態」，查 09-20~09-27 這一週的 GF2 log。

**做了什麼**
1. `game-log-query.ps1 summary` 查本機兩天（09-26/09-27），發現今天有個 `[FINDING]` 標記「1 run 沒有正常 End」——核對 `list-runs` + 現在時間 + 最新一行 log 時間戳（差 11 秒），確認是**當下正在跑的那一輪**，不是卡死，排除誤判
2. NAS 封存 09-20~09-25 六天逐日查真正 error（`Exception|Traceback|no attribute|Error:`）跟 Start/End 配對，發現 09-21、09-24 兩天各只有 1 輪（其他天都是 2 輪）、且各有多筆 `CapturePic Errno 13` 錯誤——追下去發現這兩天都是 **F6（08-27 reboot 迴圈）同一種模式的重現**：`BackTitle_WhileForceBreak_Reboot` 反覆 3~4 次才脫困，單輪耗時暴增到 2 小時以上
3. 查 `utility.py` 原始碼找到 `RebootRemoteByChrome()` 定義，發現 5 個 `pic_click` 呼叫全部沒設 `sec`（預設零秒等待）——這是本次查 log 過程中新找到、有具體程式碼位置佐證的候選根因，寫進 F6 的 item
4. 順便確認 `CapturePic` Errno13 路徑拼接 bug（根目錄 `TODO.md` 原記錄為 Nikke 專屬）這次在 GF2 也有一模一樣的症狀，已在 F6 item 裡記錄跨腳本佐證
5. 統計整週 wait-click Failed：已知的一鍵祝福（`1755769139373.png`）本週再現 6 次（根因沿用）；新找到 2 個位置——`GetReward()` `GetRewardFar` 迴圈的 `1781015492220.png`／`1755575009965.png`（5 天出現）、`MissionPVP()` `FinishBattle()` 判定的 `1753844625145.png`（09-25 連續 3 次）
6. 找到 `1781015492220.png` 唯一存活的截圖（09-27 12:23），畫面是「拂曉之光補給包」六選一獎勵對話框——推測 `GetRewardFar()` 迴圈沒有處理這種需要手動選擇再確認的中間彈窗，這是本次唯一有畫面佐證的新位置
7. 查 09-20~09-27 這週 Market Week/Daily free 的行為，確認 `MarketEnterFree()` FLOW 修復的 O3（真實排程驗證）機制面完全正常（每次都正確出現 `unknown stage`，無假陽性），Week free 這次也留下截圖——確認分頁對了、只是真的沒有免費項目，把 O3 轉為 GREEN，Contract 三個 outcome 全部完成
8. 更新 `wait-click-fails.md`（新增本週表格）、`todo-f6-0827-reboot-loop-rootcause.md`（新增 09-21/09-24 重現＋新線索）、`todo-market-weekfree-mon-thu-reset-logic-unknown.md`（新增截圖證據）、`done-market-weekfree-flow-check-regression-fix.md`（O3 轉 GREEN）、`plans/gf2-market-freeitem-flow-check-fix/gf2-market-freeitem-flow-check-fix.md`（O3 Evidence 補上）、`STATE.md`

**產出**
- F6 從「完全未知」推進到「有具體、可驗證的候選機制」（`RebootRemoteByChrome()` 的 `sec=0`），且確認了一個跨腳本共用的既有 bug（CapturePic Errno13）在 GF2 也會發生
- Market FLOW 修復 Contract 正式全部結案（O1/O2/O3 皆 GREEN）
- 2 個新的 wait-click Fail 位置記錄在案，其中 1 個有畫面佐證

**未完成 / 交棒**
- F6 的 `sec=0` 修法還沒動手——是跨腳本共用的 `utility.py`，依規則5 要先走 `commands/game-shared-change-guard.md` 協作流程，且要先問使用者要不要修
- `GetRewardFar()` 的「六選一獎勵對話框」這個推論只有 1 張截圖佐證，還沒有第二個樣本確認
- `1753844625145.png`（`MissionPVP` `FinishBattle`）跟 `1755575009965.png` 都還沒有存活的截圖，根因未查
- 尚未 commit（先問使用者）

---

## 2026-09-27（續）— session 20：跟 PokeCard/Nikke 討論修法方向（討論階段，未動手）

**目標**：使用者要求（1）跟 PokeCard 討論 F6 修法方式，（2）一起看看有什麼可以提升 GF2 單輪執行效率，（3）走 `/project-run` 正式流程，但**明確要求先不要動手，討論完先給他看結果評斷**，（4）提醒不要重演剛才 Nikke 檔案被夾帶進 commit 的問題。

**做了什麼**
1. 查根目錄 `TODO.md` 既有的 3 條 GF2/Nikke BackTitle 效率待辦，逐一核對現況：「GF2 Guild()」跟「Nikke MoneyBuyStep」兩條**其實早就修好了**（08-24 commit `df35731`），TODO.md 沒勾掉——用 `todo-management` skill 補勾（commit `2822420`，用 `git commit ... -- TODO.md` 明確限定路徑，落實上次記錄的教訓）
2. 讀 `GF2.py` 確認「MissionPVPEnter() 加頁面狀態確認」這條仍然有效，並找到比原 TODO 描述更明確的案例：`MissionPVP()` 結尾背靠背呼叫兩次 `MissionPVPEnter()`（594/598 行）
3. `SendMessage` 給 PokeCard 討論兩個主題（F6 `sec=0` 修法、GF2 效率優化經驗），對方給出兩個重點：(a) 方法論3 精神是先鎖定精準失敗點才修、不要看到一批 `sec=0` 就全改；(b) BackTitle 精簡要用 check-based skip（`detect_stage`/`run_flow` 的 resume-skip 機制）而非直接刪除呼叫，並指出 Nikke 那個 session 剛好也在查同一支 `RebootRemoteByChrome()`（不同段落：他們查 `sleep(300)`，我方查 5 個 `pic_click` 的 `sec=0`）
4. 依 PokeCard 建議重新精確核對 09-21/09-24 兩次事故裡「哪幾個呼叫點」真的失敗（不是整條鏈）：call#4/#5（`373487`/`388816`）兩次事故 6/6 全失敗，call#2/#3 只在 09-21 那次失敗（4/6），call#1 從未失敗——推翻了「5 個全部補 sec」的粗略想法
5. `SendMessage` 給 Nikke 那個 session，附上這份精確數據協調範圍，避免兩邊對同一支共用檔案分頭提修改
6. Nikke 回覆：確認 `sleep(300)` 跟這幾個呼叫點有關（無論前面成不成功都照跑）；他們自己的樣本更極端（call#4/#5 19/19 全失敗、call#2/#3 只 2/19）——**兩支腳本獨立樣本互相印證，call#4/#5 合計 25/25 全失敗，是目前證據最紮實的候選**；Nikke 正確地沒有自行答應「由誰主導修法」，判斷這是跨專案分工決定，應該讓使用者裁示
7. 讀 `GetRewardClick()` 原始碼初步評估候選2（MissionPVP 背靠背呼叫）中間會不會彈出需要清理的畫面——四個呼叫都是 `method="exist"`（找到才點，不主動彈窗），像是「收拾已知彈窗」用途，但只是程式碼推論不是畫面證據，不能直接斷定安全
8. 新建 `items/todo-runtime-efficiency-redundant-navigation.md` 記錄效率討論全文；更新 `items/todo-f6-0827-reboot-loop-rootcause.md`（精確呼叫點數據 + Nikke 的印證數據）、`STATE.md`

**產出**
- 2 筆過期 TODO 補勾（`2822420`）
- F6 修法方向從「5 個全補 sec」精煉成「優先鎖定 call#4/#5，兩支腳本共 25/25 樣本佐證」，且主導權留給使用者裁示
- 效率優化 2 個候選（`LivingRoom()`、`MissionPVP()`）記錄在案，附 PokeCard 的 check-based 設計方向

**未完成 / 交棒**
- **全部都停在討論階段，依使用者指示沒有動手改任何 GF2.py 邏輯**
- F6 修法：主導權（GF2 session 還是 Nikke session）待使用者裁示
- 效率優化 2 個候選：要不要排進 `/project-run` 正式走 Contract，待使用者裁示
- `MissionPVP()` 候選 2 的「`GetRewardClick()` 會不會彈出需要清理的畫面」只有程式碼推論，沒有畫面證據
- 尚未 commit 本節文件（先問使用者）

---

## 2026-09-28（續）— session 21：Nikke 回報帳號登出結案，重新分級效率候選，`LivingRoom()` 兩處已執行

**目標**：Nikke 回報他們 09-26/09-27 事故的真正原因是帳號登出（不是樣板圖精準度），建議 GF2 確認 09-21/09-24 是否同一根因；使用者接著裁示：沒有實際看到畫面沒辦法判斷，先處理「確定安全又能增進效率」的部分，其餘等有機會看畫面再說，要求先給規劃。

**做了什麼**
1. 核對 GF2 自己兩次事故：`RunCMD Fail` 皆 0 次（Nikke 那次 33 次）、且都是 4 次左右觸發後自行恢復並正常繼續跑 Market（不是像 Nikke 卡一整天）——兩個關鍵差異，回覆 Nikke 不能直接套用「帳號登出」結論，F6 本身維持擱置待使用者確認
2. 重新檢視 `LivingRoom()`，把效率候選從原本籠統的「兩個函式」拆成 3 級：Tier 1（236-239行背靠背 BackTitle，邏輯必然安全）、Tier 2（230行 BackTitle，高信心但需 check）、Tier 3（`MissionPVP()`/F6，需要畫面驗證，擱置）——提出規劃給使用者評斷
3. 使用者核准 Tier 1+2 走 `/project-run`，且明確授權「QA核准後直接執行，不用再停下來問」
4. 起草 Contract `plans/gf2-livingroom-redundant-backtitle-removal/`，QA 兩輪審核：**第一輪 CHANGES REQUIRED**——抓到 Tier 2 的類比推論沒有涵蓋 224-230 行之間多出的物品彈窗步驟（226/227行），也指出一個原本沒論證到的緩解因子：`EnterRewardPage()` 內部 `EnterPage()` 有獨立自癒機制；**第二輪 APPROVED**，QA 親自重新開圖核對兩張新圖片內容、確認自癒機制的 check image 跟 guard 用的圖是不同圖（獨立驗證）
5. 執行：P1 確認 GF2 未執行 → 發現 game-automation repo 既有 `SpecialEndDate1` 等 WIP（非本 session）→ 依方法論6 HEAD快照隔離手法只 commit 這兩處修改，commit 前重新 `git status` 復查（TOCTOU防護，QA建議）→ commit `db5c140` → push origin+nas，三方 HEAD 一致 → 同步工作區實際檔案
6. 更新 Contract Evidence（O1/O2 GREEN、O3 RED）、`items/todo-runtime-efficiency-redundant-navigation.md`、`STATE.md`

**產出**
- game-automation repo commit `db5c140`：`LivingRoom()` 兩處多餘 `BackTitle()` 已移除/改條件呼叫
- Contract 兩份 commit（`918b9b3` Contract、待補 Evidence commit）
- F6 維持擱置，等待使用者確認 GF2 兩次事故是否同一根因（帳號登出）

**未完成 / 交棒**
- O3（真實排程驗證）維持 RED，需等下次 GF2 跑到 `LivingRoom()`，特別核對 `EnterRewardPage()` 有沒有觸發 `EnterPage()` 的重試訊號（判斷 Tier 2 guard 準確率）
- F6、`MissionPVP()` 候選仍擱置，等畫面驗證機會
- 尚未 push workflow-backup repo（未 push 是既有習慣，本地已 commit）

---

## 2026-09-28（續）— session 22：`/project-run` 執行後審核結案 + GF2.py 歷程註解清理

**目標**：QA 執行後審核回覆 APPROVED，Contract 正式結案；使用者接著要求「把狀態記錄回專案」並「把 GF2.py 裡面關於歷程記錄的註解也都改存回專案」。

**做了什麼**
1. QA 執行後審核 APPROVED（獨立重新核對 `db5c140` 內容、額外自己多跑一次全檔案 `BackTitle()` 掃描交叉驗證），Contract 補「完成狀態」段落，commit `7a5ac52`
2. 掃描 `GF2.py` 全檔案，用 `awk` 找出所有「2行以上連續註解區塊」，逐一核對分類：
   - 136-137、542-543 行：commented-out 候選程式碼（暫停呼叫的函式），非歷程記錄，依既有慣例（方法論1案例1備註）保留不動
   - 438-440 行：函式功能說明文件（`read_number_by_image_matching` 在做什麼），非 Contract/歷程敘事，不在清理範圍
   - 722-731 行：檔尾任務切換註解區塊，`agent/AGENT.md` 硬性規則2明文保護，不得碰
   - **295-296 行**：`MarketEnterFree()` 開頭的 2 行歷程記錄（09-18 FLOW 重構的設計理由、參考來源），違反方法論1「只留一行指標」——確認完整敘事已存在於 `items/done-market-weekfree-flow-check-regression-fix.md`，唯一需要處理的一處
3. P1 確認 GF2 未執行；依方法論6 HEAD快照隔離手法（工作區仍有既有 `SpecialEndDate1` 等 WIP），只 commit 這一行的修剪，改成單行指標格式（比照同函式內 300 行既有的正確範例）：`# gf2/items/done-market-weekfree-flow-check-regression-fix.md（2026-09-18）：FLOW/STATE設計`
4. commit `5c66551`，push origin+nas，三方 HEAD 一致；工作區實際檔案同步套用
5. 更新 `STATE.md`（現況快照、已完成/待辦索引表）

**產出**
- game-automation repo commit `5c66551`：`MarketEnterFree()` 歷程註解從 2 行精簡成 1 行指標
- `plans/gf2-livingroom-redundant-backtitle-removal/` 正式結案（`/project-run` 四步驟全數完成）
- 確認全檔案沒有其他違反方法論1的歷程記錄註解殘留

**未完成 / 交棒**
- O3（`LivingRoom()` 真實排程驗證）仍待下一輪
- F6、`MissionPVP()` 候選仍擱置
- 這次的註解清理是輕量級直接執行（單行、零行為影響），沒有另開新 `/project-run` Contract——如果之後同類清理規模變大，應評估是否要正式走 Contract 流程

## 2026-09-29~30 — session 23：`/project-run` 再次讀 log 找下一輪效率優化 + F11 卡死調查 + 跨 session 排錯

**目標**：使用者 `/project-run` 觸發「再次讀取今天 GF2 跑過的 log 並做下一輪效率優化」，過程中意外撞上 GF2 執行異常（F11），跟 Nikke session 交叉排錯後才回頭完成原目標。

**做了什麼**
1. 讀 09-28/09-29 log，用 09-29 兩次真實排程（21:11-21:16、06:49-06:54）的 Detail log 補上 `gf2-livingroom-redundant-backtitle-removal` Contract O3 的真實驗證證據（Tier1單次BackTitle、Tier2 guard正確跳過且231行`EnterRewardPage()`一次通過未觸發自癒重試），O3 RED→GREEN，Contract 完全結案
2. 同一次讀 log 發現新機制：`GF2.py:234`（派遣次數確認鍵）5次真實排程中3次白等滿10秒 Failed——根因是條件性UI被當成必然步驟，不是圖片過期/時機問題
3. 依 `agent/AGENT.md` 規則8（禁止把`wait`直接改`exist`）設計guard包裝修法，草擬 `plans/gf2-livingroom-dispatch-confirm-guard/` Contract，QA兩輪審核（第一輪CHANGES REQUIRED：O1枚舉錨點有陷阱、O2否定分支需留痕；第二輪APPROVED）
4. 執行O1（audit，6/6子項全數核對，含主log `LivingRoom_Start`+`Get dispatch revenue reawrd`枚舉驗證5次執行）：GREEN
5. 執行O2前依規P1檢查，發現GF2從05:00:59起持續執行、`0AutoLog`零log輸出（F11），O2暫緩，改記錄新待辦
6. 使用者貼出手動重跑 `runsikulix.cmd -r ..\GF2.sikuli` 卡在同一位置的終端輸出，對照 `runsikulix.cmd` 原始碼確認卡點在SikuliX自己的JVM啟動階段（比GF2.py任何一行都早）；發現閒置6天的空白SikuliX IDE（PID 6052）為候選根因，使用者裁示暫不處理
7. 使用者發現semaphore鎖狀態變化疑點，查`game-scheduler.ps1`（`Watch-RunningProcess`）確認是排程自己的孤兒鎖清理機制自動清的，非人為操作；同時發現GF2主log在卡死5小時後（09:53:06）才出現第一行（`Semaphore wait`），確認F11卡點確實早於搶鎖，且已排除`RemoteRun_lock.txt`是根因
8. 與Nikke session交叉排錯過程中，意外發現**`game-scheduler.ps1`在這台機器有兩份、內容不同步**：`workflow-backup` repo版（較新v1.3.5，scheduler獨佔鎖設計）跟 `D:\Dropbox\...\Game\game-scheduler\`部署版（實際在跑，舊版scheduler+script雙層鎖設計）——repo重構從未真正部署，已跟Nikke雙方對齊，記錄待處理
9. P1轉空後，依方法論6 HEAD快照隔離手法執行O2：`GF2.py:234`改guard包裝（4行），確認隔離後diff恰好等於工作區既有WIP，commit `8d53785`（game-automation repo），push origin+nas核對HEAD一致
10. 更新 `wait-click-fails.md`（3筆記錄`open`→`fixed`）、item檔案、`STATE.md`

**產出**
- workflow-backup repo commits：`ccae966`（O3證據+新finding）、`7fac9ef`/`1fb8fb4`/`7487d93`（dispatch-confirm-guard Contract起草+QA兩輪+O1執行）、`384bd84`（F11排除lock根因）
- game-automation repo commit `8d53785`：`GF2.py:234` guard修法
- `gf2-livingroom-redundant-backtitle-removal`：O3 GREEN，完全結案
- `gf2-livingroom-dispatch-confirm-guard`：O1/O2 GREEN，O3待真實驗證
- F11：已排除lock競爭，卡點窄化到「JVM啟動階段」+「`OpenRemote`附近再次卡住」兩段
- 發現並記錄 game-scheduler.ps1 repo/部署版本分岔問題（跨專案，未處理）

**未完成 / 交棒**
- `gf2-livingroom-dispatch-confirm-guard` O3：待下次真實排程，含guard真/假比例是否跟歷史40%/60%同量級的追蹤
- 待送 QA 執行後審核（本次尚未做，下次接手需完成 `/project-run` 步驟4才算任務完整結束）
- F11 剩餘的「`OpenRemote ClickRemote`後靜默2.5分鐘」根因未查，需畫面證據，比照F6擱置
- game-scheduler.ps1 repo/部署版本分岔問題未處理，需另外決定同步方向
- 閒置6天的空白SikuliX IDE（PID 6052）使用者裁示暫不關閉，狀態不明

## 2026-10-02 — session 24：`/game-log-review gf2`（10-01～10-02 例行查 log）

**目標**：使用者觸發 `/game-log-review`（沒帶參數，預設 gf2，補 STATE 最後記錄日 10-01 之後到今天）。依命令固定流程：讀 AGENT/PROJECT/STATE → `game-log-query` summary／list-runs／hotspots → 對照既有 items → 寫回 → 效率構想先過 `sikulix-maintain-checklist` 只出規劃、不動手 → 不自動 commit。

**做了什麼**
1. `git fetch` 確認本機=origin（0/0），STATE 最後日期 10-01。
2. summary／list-runs：4 輪全部有 `GF2_End`（10-01：10:29～11:52、21:10～21:57；10-02：05:59～06:56、07:00～07:48），real errors 0。
3. wait-Failed 4 筆（Detail log `grep`）：`1755769139373.png`×2（10-01 21:54:43、10-02 07:46:31，已知根因）、`1764433355552.png`（10-01 21:14:26）、`1754359655007.png`（10-02 07:41:14）。後兩筆開了 Detail 目錄裡的自動截圖：Fail 當下畫面上都沒有目標圖（皆為日活躍度報酬頁）；兩張已複製到 `runtime/evidence/2026-10-02-wait-click-fails/`＋`MANIFEST.md`。
4. 兩個 Fail 位置都在 09-14／09-15 已記過、這次各是第 2 筆；對照 log 時間差發現「一鍵領取→領取全部」成功案例本身偵測時間就貼近 `sec=10`（≈6 秒、≈10 秒），所以不能預設是「條件性元素」也不能預設是「純延遲」，兩種都記，沒有套用 `GF2.py:234` 的 guard 手法。
5. `LivingRoom()` guard 樣本又多 3 筆（10-01 21:14:40、10-02 06:07:58、07:05:00），累計 5/5 guard=false。
6. 順著 10-02 06:07:00 的 `Get operations room force break` 查到：收資源任務迴圈 4 圈都 Not Found 調度室一鍵領取，`GF2Send` 沒 lock，排程 06:58:57 於第 1 輪結束後 2 分鐘再觸發第 2 輪（07:00:05～07:48:44，約 48.6 分鐘，07:04:02 才 `GF2Send created`）。對照 10-01 的第 2 輪是排程 `evening reset: cleared done signal` 觸發，兩者起因不同。
7. hotspots 前 10 大空檔幾乎全是 `PVP_NumberOCR()`；逐筆量 10 次共約 8 分鐘（32~69 秒/次），並讀程式碼確認這段含 `highlight` 與 10 次 `findAll`（缺席樣板以 `except FindFailed: continue` 略過，全專案沒有設定 AutoWaitTimeout）。有數字資料的 5 筆呈現「相異數字越少越久」的相關性，未驗證因果。
8. 發現 Q3 季度壓縮（10-01）已把 09-28/09-29 的 NAS 原始 log 收進 `2607-09.exe`，`Record\` 已無原始檔，影響 Contract 引用路徑的可重現性，已在 dispatch 項目備註。
9. 寫回：新增 4 個獨立 items（`todo-livingroom-operations-room-claim-force-break-rerun`、`todo-livingroom-excess-points-popup-icon-not-found`、`todo-getreward-daily-claimall-not-found`、`todo-missionpvp-numberocr-slow-gap`，方法論5：各一症狀一檔，不寫成同一故事）；追加 `todo-livingroom-dispatch-confirm-optional-wait` 的驗證記錄表；改寫 `wait-click-fails.md` 過期的「2026-10-01」段（原本只寫上午那輪「零 Failed」，已更正）；Contract O3 補累計樣本；STATE 現況快照＋待辦索引。**依命令邊界，這次沒有 commit。**

**產出**
- 4 個新 items、1 個 evidence 資料夾（2 張截圖＋MANIFEST）、STATE／wait-click-fails／dispatch item／Contract Evidence／本檔更新。

**未完成 / 交棒**
- 全部變更尚未 commit，等使用者確認。
- `PVP_NumberOCR()` 的效率候選只有量測事實＋待驗證的相關性，尚未決定是否動手；動手前要再過一次 `sikulix-maintain-checklist` 全 11 組。
- 收資源任務 force break 導致整輪重跑：為何按鈕當下不存在、是否本來就是設計，需要畫面或使用者說明。
- `GF2.py:234` guard：仍缺 guard=true 的樣本與遊戲端實際領取證據，O3 維持 RED。

## 2026-10-04 — session 25：`/game-log-review gf2`（補 10-02 晚上～10-04）

**目標**：使用者再次觸發 `/game-log-review`（沒帶參數，預設 gf2）。依命令（含 2026-10-02 修訂的步驟 0.2：`git fetch --all`＋`git status -sb`，不用 `git pull --ff-only`）：本機=origin，STATE 最後日期 10-02；10-02 的寫回還沒 commit，這次接著疊加，沒有 commit。

**做了什麼**
1. `game-log-query` 只讀得到本機 10-04（10-02、10-03 已歸檔到 NAS `Record\`，工具不會讀 NAS），依步驟 1.4 沒有當成「沒異常」，改用 NAS 原始檔補查 10-02 晚上、10-03：10-02 21:10:13～21:56:50（evening reset 觸發）、10-03 07:25:08～08:25:19、10-04 06:39:09～07:36:38，皆 `GF2_End`，real error 0。
2. 10-03 晚上沒有第 2 輪 → 查 scheduler log：`20:53:02 Scheduler paused`～10-04 `00:18:02 Scheduler resumed`，21:03:57 的 evening reset 落在暫停內（沒有 GF2 問題，誰暫停的 log 沒寫）。
3. wait-Failed：10-02 21:54:32 一鍵祝福（已知根因）；10-03、10-04 零筆。`1764433355552.png`、`1754359655007.png` 兩個觀察項沒有新樣本。
4. guard 樣本再加 3 筆（10-02 21:16:08、10-03 07:34:21、10-04 06:46:19），累計 8/8 guard=false。
5. 收資源任務迴圈：10-03、10-04 第 1 輪都一次找到調度室一鍵領取 → 5 個「第 1 輪」樣本 4 次一次找到、1 次（10-02）force break。
6. `MissionPVP()` 空檔：讀 `GF2.py:526-595`＋`439-513`，並用 10-04 的主／Detail log 時間戳對照，確認「刷新鈕點擊→`Mission success reflash list`」剛好 14~15 秒（= `exists(...,14)` 上限），「`reflash list`→`NumberOCR_`」= 10＋3＋3×缺席樣板個數 ± 3 秒（相異數字 2~5 個四種都對得上）。原本 10-02 寫的「OCR 本身很慢」改寫成這個拆解，項目檔整份重寫（只改我自己 10-02 未 commit 的檔）。
6b. 量到免費刷新用完彈窗約在刷新鈕點擊後 5 秒內出現（僅 1 筆，不夠定縮短值）。
7. 寫回：`todo-missionpvp-numberocr-slow-gap`（重寫）、`todo-livingroom-operations-room-claim-force-break-rerun`／`todo-livingroom-dispatch-confirm-optional-wait`（追加）、`wait-click-fails.md`、Contract O3 tally、STATE 現況快照＋索引。**這次也沒有 commit。**

**產出**：上述檔案更新，沒有新增 item 檔案（這 3 天的新現象都歸入既有 item）。

**未完成 / 交棒**
- 10-02（我自己上一輪）＋本輪全部變更尚未 commit，等使用者確認。
- PVP 空檔的改善規劃只有建議（先加耗時 log），沒有動手；動手前要過 `sikulix-maintain-checklist` 全 11 組（本次沒有新增構想以外的程式碼修改）。
- guard=true 分支仍沒有樣本，O3 維持 RED；10-05（週一）早上第 1 輪是下一個對照點。
- 10-03 排程暫停是誰做的、為什麼：log 沒寫，沒有查。

## 2026-10-06 — session 26：`/game-log-review gf2`（補 10-04 晚上～10-06）

**目標**：使用者再次觸發 `/game-log-review`（沒帶參數，預設 gf2）。這次命令已改版：步驟 1.4 要求對每個日期的封存 log 逐日對 `_Start`／`_End` 數量（`game-log-query` 只看本機約 2 天）。本機=origin；10-02、10-04 的寫回仍未 commit，繼續疊加，沒有 commit。

**做了什麼**
1. `game-log-query` 只讀得到 10-06；10-04 晚上、10-05 已封存，直接用 PowerShell 讀 NAS `Record\`／`Record\Detail\` 的原始檔，逐日數 `GF2_Start`／`GF2_End`：10-04 Start 3／End 2（21:10:08 沒 End）、10-05 2／2、10-06 1／1。
2. 10-04 晚上多一次 Start：主 log＋scheduler log 對照，21:10 起 `OpenRemote wait fail` ×3，21:19 使用者從排程 Stop（`killed 2 process(es)`）、21:26 resumed 後 GF2 以 untracked java.exe 手動重啟，22:24:42 正常結束。
3. 10-05 晚上 `BackTitle_WhileForceBreak_Reboot`：先回 `GF2.py:141-169` 確認這個標籤是 `RebootRemoteByChrome()`（含 `sleep(300)`）跑完才印；Detail log 還原時間線（21:27:16 `Break room not enter` → `BackTitle()` 迴圈 15 分鐘 → 21:42:53 重開機 5 張圖全 Found → 21:48 恢復），唯一一張當時截圖是遊戲內自由視角場景。追加到 F6 item。
4. 針對 `Break room not enter`：逐日表列 09-30～10-06 共 12 輪（9 end、3 not enter 且是連續最近三輪），每次 not enter 要等滿 `exists(…,120)`；另量到 not enter 之後 `BackTitle()` 兩次 7 秒、一次 1494 秒（10-05 晚）。新 item。
5. 10-05 早上 2 筆 wait-Failed（`1764433355552.png` 07:33:47、新目標 `1753840933456.png` 07:49:27）：NAS `Record\Detail\` 找到截圖，兩張畫面中央都蓋著 Windows「遠端桌面連線：無法連線到遠端電腦」對話框；**因此更正 10-02 我寫的「`1764433355552.png` Fail 截圖無法排除圖示沒比對上」**（等滿 10 秒後才截圖，無彈窗就已排除；而 10-05 那筆是對話框遮住）。三筆 Fail 成因因樣本而異，不合併。量了 11 次該步驟的偵測時間（9 次成功 2~4 秒），並對 `1754359655007.png`（6 次成功 4~10 秒、1 次 Fail）做同樣的量測。
6. 10-06 06:35:50 `FinishBattle_WhileForceBreak`：回 `GF2.py:118-139` 確認是 150 圈上限（不是正常出口）；截圖顯示戰鬥 02/06 回合仍在進行；量 10-01～10-06 公會戰耗時 49~115 秒、這次 133 秒碰到上限。新 item。
7. `GF2.py:234` guard 又 4 筆樣本（10-04 21:32:09、10-05 07:34:00、10-05 21:23:49、10-06 06:28:33），累計 12/12 guard=false，10-05（週一）早上沒有重現修復前的「週一出現」。看出現機率偏離修復前很多，但現有證據分不出是遊戲端沒再出現還是 guard 漏判，見 dispatch item。
8. 查 scheduler log：10-05/10-06 各 48 筆 `Tick skipped (hour < 4)` 是例行凌晨靜默時段，不是暫停；10-05 18:00:22 有一次 `Stop-GameScripts: killed 6 process(es)`（其他遊戲，GF2 當時沒在跑，沒有影響）。
9. 更正過期敘述：`wait-click-fails.md` 與 STATE 先前「10-04 零筆 wait-Failed」只涵蓋 10-04 白天，已更正（10-04 晚上 22:21:32 有一筆一鍵祝福）。
10. 把 4 張證據截圖＋`214245_RebootRemoteByC.png` 複製到 `runtime/evidence/2026-10-06-wait-click-fails/`（目前沒有另寫 MANIFEST，內容見各 item 的路徑引用）。

**產出**
- 新增 4 個 item：`todo-remote-desktop-error-dialog-covers-screen-1005`、`todo-livingroom-break-room-not-enter-120s-wait`、`todo-finishbattle-guild-150-loop-cap-1006`、`todo-openremote-wait-fail-1004-evening`。
- 改寫／追加：`todo-livingroom-excess-points-popup-icon-not-found`（改寫，含更正）、`todo-getreward-daily-claimall-not-found`、`todo-livingroom-dispatch-confirm-optional-wait`、`todo-f6-0827-reboot-loop-rootcause`、`wait-click-fails.md`、Contract O3 tally、STATE。
- 沒有改任何程式碼，沒有 commit。

**未完成 / 交棒**
- 10-02、10-04、10-06 三輪的寫回全部尚未 commit，等使用者確認。
- guard 12/12 false：可行留證做法是 `else` 分支加 `CapturePic`（規劃，需使用者裁示；改碼前完整過 `sikulix-maintain-checklist` 11 組）。
- `Break room not enter` 的 120 秒、`MissionPVP()` 兩個 `exists` 空等、`FinishBattle` 150 圈上限：都只有規劃，沒量到直接數據，先加 log／截圖被動量測。
- 4 張證據截圖裡 `075013_OCSfail.png` 沒有逐張開來看（與 `074927_...png` 同尺寸）。
- 10-06 目前只看到早上那一輪（06:21:59～07:16:33）；晚上 evening reset 那輪還沒發生。

## 2026-10-06（續）— session 26b：使用者回報兩項遊戲端失敗（Market 每周免費、派遣次數獎勵）

**目標**：使用者說 `MarketEnterFree("1783304109419.png")`（每周免費購買）與 `# 收派遣次數獎勵` 兩項「剛剛在遊戲裡面用結果看是失敗的，連續兩天都失敗沒有收取」。依規則 7，遊戲端實際結果優先於 log 判讀。

**做了什麼**
1. Market：逐日、逐輪表列 Week free／Daily free 結果（09-30～10-06 共 12 個區塊，Week free 12/12 都 `No free items found`；Daily free 每天第一輪成功），並找到 `ClaimFree` 的 `find` 失敗時自動存的截圖（NAS＋本機 Detail 共 16 張），逐張看 Week free 結束時畫面：10-01、10-04 早上是臻品禮包頁；10-04 晚上、10-05、10-06 是精品推薦首頁。
2. 看樣板圖：`1783304109419.png`＝「臻品」、`1753839431793.png`＝「週期」、`1753839324111.png`＝「品質甄選」。10-05 22:23 的 Daily free 截圖顯示驚嘆號已移到臻品禮包分頁。
3. 離線比對：用 SikuliX 的 `Finder` 讀截圖檔（沒碰螢幕、沒連遠端，開始前確認沒有任何遊戲在跑，只有使用者既有的空白 IDE）。結果：「臻品」樣板在臻品禮包已選中時最佳比對是左側「精品推薦」0.754（真的分頁 <0.719）、沒選中時真的分頁 0.999、首頁上只剩左側選單 0.74；腳本與結果存進 `runtime/evidence/2026-10-06-market-weekfree/`。
4. 派遣次數獎勵：先找「點 前往 之後」有沒有任何當下畫面——Detail 資料夾沒有 `*1764309017387*`（修復前 3 次 Failed 也沒留，guard 的 else 不截圖）。無法判斷是 guard 假陰性還是更前一步沒進到該頁；O3 與派遣 item 已補使用者回報、維持 RED。
5. 寫回：新 item `todo-market-weekfree-tier-template-matches-left-menu`；追加 `todo-market-weekfree-mon-thu-reset-logic-unknown`（指向新項、標註舊結論只適用 09-14~09-27）、`todo-livingroom-dispatch-confirm-optional-wait`；Contract O3 evidence；STATE 快照＋待辦索引。**沒有改任何程式碼，沒有 commit。**

**產出**：1 個新 item、`runtime/evidence/2026-10-06-market-weekfree/`（7 張截圖＋模板＋離線腳本與結果＋MANIFEST）、上述追加。

**未完成 / 交棒**
- 兩項的修法都只有規劃（Market：限制搜尋區域／補「已選中」樣板當 check／提高相似度；派遣：A 加 `CapturePic` 存證、B 回退 guard、C 請使用者提供畫面），待使用者裁示；動手前要完整過 `sikulix-maintain-checklist` 11 組，走 P1＋HEAD 快照隔離。
- 點「臻品」樣板當下畫面是哪一種狀態、10-04 晚上起為何改變、臻品禮包頁現在有沒有免費項目、派遣次數頁實際長相：都沒有直接證據。
- 本輪與 10-02、10-04 的寫回全部尚未 commit。

## 2026-10-07 — session 27：Market 每周免費導航修復（`/project-run`，plans/gf2-market-weekfree-tier-selected-check）

**目標**：處理 `MarketEnterFree("1783304109419.png")`（Week free）「臻品」樣板在臻品禮包已選中／無分頁列時誤命中左側「精品推薦」的問題；一次只處理這一件，派遣次數獎勵不併入。

**流程**：Contract 起草 → QA 計畫審核（第 3 輪核准）→ 單獨 commit `089d2b7`（Contract 先於任何 evidence）→ O1 稽核 11/11 → O2 改碼 → QA 執行後審核核准（O1／O2 可核准、O3 維持 PENDING 符合 Contract）。

**做了什麼**
1. O1：21 組離線比對（15 對照舊結果全同、6 新基準）；重算 09-30～10-06 為 13 個 Market 區塊、13/13 `No free items found.`（item 原記 12，已更正）；新樣板 `1791303854742.png`（裁自 1001 截圖，排除驚嘆號）選 S=0.967；242/242 張非 Market 截圖 ≥S 命中 0；`Region(612,130,250,60)`；`pic_click`／`run_flow` 狀態矩陣手算。
2. O2：P1（無 java/javaw）→ 先放 png → 再改 `GF2.py`（原地、不重打包 `.skl`）；diff 僅 `MarketEnterFree` 與 Week free 呼叫行；compile OK；stub 測試 24/24（`run_flow`／`detect_stage` 取自 `common.py` 原始碼）；`common.py` sha256 不變。
3. 插曲（皆已記入 evidence）：套用腳本第一次因誤以為 GF2.py 是 CRLF 而中止（py 未寫入，png 已寫入屬冪等），實測為 LF-only 後重跑成功；stub harness 首次因 Jython 不接受括號式 `exec` 失敗，改 `exec x in env`；O1 報告「CRLF 761/761」寫錯，已更正；O2(h) 原以 mtime 當順序證據不成立，改引腳本步驟順序與逐字輸出。本機 `python` 是 Windows Store 空殼（靜默無輸出），文件寫回改用 Edit／heredoc。

**產出**：`plans/gf2-market-weekfree-tier-selected-check/`（Contract＋Evidence＋evidence/ 附件，含 stub／compile／apply 工具腳本）；`GF2.sikuli/GF2.py` 與新樣板（遊戲 repo，未 commit）；本檔、STATE.md、`agent/PROJECT.md`、item 檔寫回。

**未完成 / 交棒**
- **O3 PENDING**：等部署後（`GF2.py` mtime 00:29）第一個含 Market 區塊的真實排程輪次；判讀規則見 STATE.md 10-07 列與 Contract O3。未驗證前不得宣稱修復（規則 7）。
- `GF2.py`／新樣板 png 的 commit／push 待使用者同意（規則 6；HEAD 快照隔離，注意 `core.autocrlf=true` 與工作區 WIP 第 36、40-42 行）。
- 派遣次數獎勵（`todo-livingroom-dispatch-confirm-optional-wait`）另開下一輪，未處理。
- 已接受風險：已選中獨立樣本僅 1 張且皆點擊後拍；S 窗口窄；延遲渲染 >3 秒且已選中會如實 Failed。

## 2026-10-07 — `/game-log-review gf2`（補 10-06 晚上輪＋10-07 早上輪）

**目標**：例行 log 檢查；同時取 Market 每周免費修復（plans/gf2-market-weekfree-tier-selected-check）O3 的第一個部署後真實樣本。

**做了什麼**
1. 前置：讀 `AGENT.md`／`PROJECT.md`／`STATE.md`；`git fetch --all`＋`git status -sb`（workflow-backup `main...origin/main [ahead 2]`，origin 最新是 pokecard 的 `df3345a`）。
2. `game-log-query`：`summary` 兩日（10-06 兩輪、10-07 一輪，皆乾淨）、`list-runs`（10-06 06:21:59～07:16:33、21:11:00～21:59:07；10-07 06:09:53～07:02:00，Start／End 各 1:1）、`hotspots`（Top 5 空檔 47~51 秒，都落在 `number less/more then 20000` 日誌之前（PVP 數字 OCR 那段），既有 item `todo-missionpvp-numberocr-slow-gap`）。本機 `0AutoLog` 有這兩天，不需 NAS；另掃主 log／Detail：Exception／Traceback／Error 0、`RebootRemote` 0、`WhileForceBreak` 2（10-06 `FinishBattle`＝既有 item；10-07 `EnterPage`＝新）。未讀 game-scheduler 自己的 log。
3. **O3 首個樣本**：10-07 06:44:11 Week free 主 log `Complete market daily buy`（修復前 13/13 `No free items found.`）；Detail log 兩個 `run` 之間無 `pic_click`（探測命中）、`ClaimFree` 的 `find` 找到免費鈕並點擊＋確認；0 筆 wait-Failed。**成功路徑沒有截圖，畫面證據缺，不判 GREEN**；Evidence 寫入 Contract。10-06 21:45:55 修復前樣本截圖開圖＝精品推薦首頁。
4. **`EnterPage_WhileForceBreak` 10-07 06:58:13**：回 `GF2.py:171-182` 確認是 10 圈上限；`GetReward()` 第二個 `EnterPage`（遠航巡錄）；Detail 連 10 圈入口圖 Found 但標題從未出現；開 `065813_EnterPageError.png`＝主大廳；對照 10-06 早上正常、NAS 10-02～10-05 0 筆。新 item `todo-getreward-voyage-enterpage-force-break-1007.md`（單一樣本、原因無證據）。
5. wait-Failed：只有 10-06 21:56:42 一鍵祝福（已知根因，開圖確認 3/3），記入 `runtime/wait-click-fails.md`（rule 8）。
6. `BossWeeklyFail`：13 次 `BossWeekly_Start` 只有 10-05 一次 `Finish`，12 張 `BossWeeklyFail` 截圖；開 10-06 21:29／10-07 06:25 兩張，畫面是「9/9、已完成全部挑戰、消耗 0/1」。只記事實，沒建 item。

**產出**：Contract O3 Evidence（PARTIAL）、market item 追加、新 item、`wait-click-fails.md`、本檔、`STATE.md` 新列與待辦索引一列。未改程式碼、未 commit。

**未完成 / 交棒**
- O3 畫面證據：使用者遊戲端確認 10-07 臻品禮包每周免費是否已領；10-07 晚上輪次（預期約 21:10）取第二個樣本。O3 判 GREEN 前仍要走 QA 執行後審核。
- `GetRewardFar` 這次被跳過：10-07 晚上輪次看是否再出現 `EnterPage_WhileForceBreak`；請使用者看遊戲內「遠航巡錄」入口是否仍在。
- `GF2.py`／新樣板 png commit／push（規則 6）待使用者同意；workflow-backup 文件異動不自動 commit。
- 派遣次數獎勵（`todo-livingroom-dispatch-confirm-optional-wait`）另開下一輪，未處理。
### 2026-10-07 12:4x 使用者遊戲內回報（接續上方 log-review）
- 使用者回報：「活動每天三場資源」那段沒有成功 → 查到 `GF2.py:409` 條件 `game_day < SpecialEndDate1`（10-07 不含當天）靜默跳過，主 log 缺 `Complete LimitEvent daily mission`／`Guild end`；使用者再說「活動到 10/7 今天能動」→ 12:46 只改該行為 `<=`（見 `items/todo-f3-special-event-dates.md` 2026-10-07 段）。上一輪 review 把 10-07 早上輪判「乾淨」是漏看——只對錯誤關鍵字，沒核對「預期該出現的行」。
- 使用者回報「weekly buy 有成功」→ 補進 Market Contract Evidence（使用者遊戲內觀察，非我開的截圖；O3 是否 GREEN 交 QA 執行後審核裁定，未宣告完成）。
- 使用者回報「本周派遣次數還是沒有領取」→ 屬 `items/todo-livingroom-dispatch-confirm-optional-wait.md`（下一輪另案，未處理、未併入）。
- 未 commit／push；P2 空白 IDE（javaw 21232）未動，要殺須先問使用者。
- 待驗證：10-07 晚上輪次（約 21:10）LimitEvent 區塊；Market 第二樣本；`EnterPage_WhileForceBreak` 是否再現。
### 2026-10-07 14:2x `/game-log-review gf2`（第二次；中午輪 12:51:07～13:53:32）
**目標**：補檢 `<=` 改碼後的第一輪＋Market 第二樣本；按「預期行是否出現」而不只掃錯誤關鍵字查（早上漏看 LimitEvent 的教訓）。
**做了什麼**：讀 AGENT/PROJECT/STATE；主 log＋Detail 逐段對照。今天 2 輪（06:09:53～07:02:00、12:51:07～13:53:32），Start／End 1:1，0 筆 real error。
- LimitEvent：13:07:02 `Complete LimitEvent daily mission`、13:08:06 `Guild end` 出現；SpecialEnter1/2、SpecialRepeatPage/Enter 等全 Found、0 Failed。**畫面證據缺**，待使用者遊戲內確認，不宣稱已修復（→ `items/todo-f3-special-event-dates.md`）。
- Market 第二樣本：Week/Daily 皆 `No free items found.`；開圖 `133505_…`（臻品禮包已選中、無可見免費項）、`133525_…`（每日補給箱售罄）→ 非 RED（→ Contract Evidence、market item）。
- `EnterPage_WhileForceBreak` 第二次（13:47:54，`1754359440904.png` 10 Found、截圖 `134754_EnterPageError.png` 是主大廳；06:58:13 為第一次）→ 連兩輪，原因未知，已追加該 item，不編因果。
- `OpenRemote wait fail` ×1（12:53:26，之後續跑；10-07 共 1、10-06 0）→ 追加該 item。
- 派遣 guard 連 4 輪 false（10-06 06:28／21:17、10-07 06:16／12:57），無 `1764309017387` Found、無截圖，使用者回報仍沒領 → 追加該 item，**未處理，下一輪另案**。
- `wait-click-fails.md`：13:51:08 `1755769139373.png`（祝福 3/3，已開圖）新列。`BossWeeklyFail` 為 9/9、0/1 事實，非異常；`GetSpeEnergy not found` 正常。10:17／10:41 有兩張 `RebootRemote.png` 在 GF2 輪次之外，未歸屬。排程器 log 未讀。
**產出**：上述 items／Contract Evidence／`wait-click-fails.md`／`STATE.md` 新列／本節。無構想、未改程式碼、未 commit。
**未完成 / 交棒**：使用者確認三場資源是否實際領到、遠航巡錄入口是否還在；10-07 晚輪（約 21:10）看 LimitEvent 兩行、Market 第三樣本、EnterPage 是否再現；Market O3 QA 執行後審核；`GF2.py`（Market＋`<=` 兩個獨立 commit）與 `1791303854742.png` 待同意再 commit；P2 空白 IDE（javaw 21232）要殺須先問。
#### 14:4x 補查（接續上節；使用者說兩個確認項應可自行處理）
- 遠航巡錄入口：改用既有截圖／Detail 時序／離線 NCC 自查，結果追加在 `items/todo-getreward-voyage-enterpage-force-break-1007.md`「入口外觀自查」——兩張失敗截圖的大廳沒有可見的遠航巡錄入口；樣板無穩定命中；原因仍未知（無 10-06 大廳截圖可對照）。
- 三場資源是否領到：家用機現在沒有 CRD／Chrome，遠端畫面看不到；依 AGENT.md §3 規則 4 不連遠端探測，維持「畫面證據缺」，等 21:10 輪或使用者看。
- P2 補記：`java/javaw` 現在 0 個（先前 javaw 21232 已不在），不用再問殺不殺。

## 2026-10-07 22:5x /game-log-review gf2（第三次，晚上輪 21:50:09～22:38:52）

- **做了什麼**：`game-log-query` summary（今天 3 輪、3 輪乾淨、real errors 0）→ 讀晚上輪主 log 與 Detail → 開 4 張截圖（`220412_P(1787936062134`、`222103_P(1753839451945`、`223322_EnterPageError`，另對照 3 個 LimitEvent 樣板）→ 追加到對應 items → STATE 加一列。`git fetch --all` 完成，workflow-backup `ahead 7`、沒落後。
- **讀 log 的注意**：主 log 與 Detail 都是新→舊，區間要用「第一個」`21:50:09_GF2_Start` 切，用最後一個會切到凌晨 06:09 的 semaphore 等待行（本輪第一次切錯）。
- **產出**：[`items/todo-f3-special-event-dates.md`](../items/todo-f3-special-event-dates.md)（晚輪 `SpecialRepeatPage` wait Failed＋總覽頁畫面）、[`items/todo-getreward-voyage-enterpage-force-break-1007.md`](../items/todo-getreward-voyage-enterpage-force-break-1007.md)（第三輪）、[`items/todo-market-weekfree-tier-template-matches-left-menu.md`](../items/todo-market-weekfree-tier-template-matches-left-menu.md)（第三樣本）、[`items/todo-livingroom-dispatch-confirm-optional-wait.md`](../items/todo-livingroom-dispatch-confirm-optional-wait.md)（guard 第 5 輪）、STATE 一列。
- **結論（事實層）**：
  - 晚輪 LimitEvent 區塊進去了（`<=` 生效），但 SpecialRepeatPage（物資）wait Failed；截圖是活動總覽頁，各子活動與上／下篇按鈕標「已結束」。不能說三場資源領到，也不能說沒領到。
  - EnterPage 強制中斷連 3 輪，原因未知；晚輪大廳截圖仍沒有遠航巡錄入口。
  - Market：第三樣本沒有免費項目，導覽正確；O3 的 fallback 路徑仍未被真實輪次覆蓋。
  - 派遣 guard 連 5 輪 false，另案。
- **未完成／待決**：使用者遊戲內確認三場資源與遠航巡錄入口（`TODO.md` 已列）；新一檔活動要不要接；`GF2.py`＋`1791303854742.png` 的 commit 與 known-good 快照仍待使用者；Market O3 QA 執行後審核未送；`runtime/wait-click-fails.md` 本輪沒更新；排程器 log 未讀。
- **邊界**：沒改 `GF2.py`、沒 commit、沒連遠端。

## 2026-10-08 18:5x /game-log-review gf2（第四次，早上輪 06:13:55～07:13:01）

- **做了什麼**：`git fetch --all`（workflow-backup `ahead 8`、沒落後）→ `game-log-query` summary／list-runs → 讀 10-08 早上輪主 log（160 行）與 Detail（1115 行）→ 回 `GF2.py` 確認 `FinishBattle`（119-139）、`FinishMission` 呼叫點（133、169）、`LimitEvent` `No reward`（403）→ 開 3 張截圖（`062653_FinishBattle Fa`、`070757_EnterPageError`、`065533_P(1753839451945`）→ 追加到對應 items → STATE 加一列。
- **產出**：[`items/todo-finishbattle-guild-150-loop-cap-1006.md`](../items/todo-finishbattle-guild-150-loop-cap-1006.md)（第 2 筆）、[`items/todo-getreward-voyage-enterpage-force-break-1007.md`](../items/todo-getreward-voyage-enterpage-force-break-1007.md)（第四輪）、[`items/todo-market-weekfree-tier-template-matches-left-menu.md`](../items/todo-market-weekfree-tier-template-matches-left-menu.md)（第四樣本）、[`items/todo-livingroom-dispatch-confirm-optional-wait.md`](../items/todo-livingroom-dispatch-confirm-optional-wait.md)（guard 第 6 輪）、STATE 一列。
- **結論（事實層）**：
  - 1 輪乾淨、0 real error、0 `[wait] Failed`。
  - 公會戰 `FinishBattle_WhileForceBreak`：第 2 筆，與 10-06 同型（132 秒、截圖戰鬥還在進行、約 50 秒後才被 BackTitle 內的 `FinishMission` 偵測到）。沒有證據說明為何這兩天特別久，也不知道公會任務有沒有完成。
  - EnterPage 強制中斷連 4 輪、大廳截圖仍無遠航巡錄入口，原因未知。
  - Market 第四樣本、派遣 guard 第 6 輪：型態不變。
  - 14:42～17:43 的 `RebootRemote`／`BackTitle_timeo` 截圖：Detail 內 PokeCard 的 14:42:41 `BackTitle WhileForceBreak_Reboot #1` 與之對得上，屬 PokeCard；只核對 14:42 一筆，其餘時間點沒逐筆核對，排程器 log 未讀。
- **讀 log 的教訓**：Detail 資料夾與 PNG 共用於多專案，歸屬要用 Detail 內的 `*_Log.txt` 找「同一時間點的 Reboot／BackTitle 行」，不要靠截圖檔名猜。
- **未完成／待決**：使用者遊戲內確認三場資源與遠航巡錄入口（`TODO.md` 已列）；是否調整 `FinishBattle` 150 圈上限（新規則，需裁示）；`GF2.py`＋`1791303854742.png` 的 commit 與 known-good 快照仍待使用者；Market O3 QA 執行後審核未送；`BossWeeklyFail.png`（06:31:09）未開圖；`runtime/wait-click-fails.md` 本輪沒更新。
- **邊界**：沒改 `GF2.py`、沒 commit、沒連遠端。

## 2026-10-08 20:1x 派遣次數存證（使用者回報「每周派遣次數還是收取失敗」）
- **做了什麼**：讀 `GF2.py:229-241`、兩張樣板、10-08 06:19 Detail 時序 → 確認無 java GF2 在跑 → `known-good.ps1 -Action snapshot -Script GF2`（`D:\GameKnownGood\GF2\2026-10-08_2015`，213 檔）→ `GF2.py:238` else 分支加一行 `CapturePic`。
- **產出**：[`items/todo-livingroom-dispatch-confirm-optional-wait.md`](../items/todo-livingroom-dispatch-confirm-optional-wait.md) 追加一段。
- **未完成**：沒有 Contract／QA 審核（只加存證一行，未走完整 `/project-run`）；改動未 commit、未實跑；等 21:10 輪的 `*_DispatchGuardFalse.png` 才能設計真正修法。
- **邊界**：沒連遠端、沒 commit；`python` 語法檢查被自動模式擋下，改用 Read 目視縮排。
## 2026-10-09 13:2x /game-log-review gf2（第五次）
- **做了什麼**：讀 `AGENT.md`、排程器 log、10-09 主 log／Detail（Detail 檔名是 `GF2_2026-10-08_Log.txt`，跨到 10-09 04:59 才換檔——以 `GF2_2026-10-09_Log.txt` 只有 4 bytes 為準）；`game-log-query summary`（10-09 1/1、10-08 1/1，0 real error）；開圖 `061246_DispatchGuardFa.png`、`062432_BossWeeklyFail.png`、`064724_P(1753839451945.png`、`065738_1781015492220.p.png`；對 `061246_DispatchGuardFa.png` 做離線樣板比對（System.Drawing，只讀、搜索區 x60–500／y380–520，`1764308797771.png` 在 (112,423) score 0.999）並量「前往」鈕邊界。
- **產出**：[`items/todo-livingroom-dispatch-confirm-optional-wait.md`](../items/todo-livingroom-dispatch-confirm-optional-wait.md) 追加 10-09 段；Market／FinishBattle／EnterPage 三個 item 各追加一段；`runtime/wait-click-fails.md` 補 10-09 一列；`STATE.md` 新增 10-09 列；證據複本在 `runtime/evidence/2026-10-09-dispatch-guard-false/`。
- **未完成／待使用者**：派遣修法需要使用者先答 5／10／15 的領法；排程器暫停是否有意、02:32 手動觸發是誰；`FinishBattle` 上限；`GF2.py`（Market、`<=`、存證）＋`1791303854742.png` 的 commit；Market O3 QA 審核；遠航巡錄入口與三場資源的遊戲內確認；`TODO.md` 的 known-good 快照條目已過期（快照已做）。
- **邊界**：沒改 `GF2.py`、沒 commit、沒連遠端；離線比對只讀截圖與樣板。PokeCard RebootRemote 配對這次沒再查。

---

## 2026-10-09 — 派遣次數獎勵修法（plans/gf2-livingroom-dispatch-weekly-claim）
**目標**：設計並部署 LivingRoom「本週派遣次數」進頁失敗（20 次失敗、1 次 unknown、0 次成功）＋里程碑 5/10/15/25 未領的修法。
**做了什麼**：先過 `sikulix-maintain-checklist`；O1 離線盤點（含 NAS SFX `2607-09.exe` 以 7z 讀回 09-28/29 的守衛前基準、4 幀幾何、標題縮放 1.78、里程碑偏移、8 格矩陣、PID 前後）；Contract 經 QA 兩輪核准後 O2：原地改 `GF2.py` 派遣區塊（Y=245、DX=31/139/247/355、dy=49、2 次進頁重試、`_DispatchPageIn`／`_DispatchClaimed` 存證）。
**產出**：`plans/gf2-livingroom-dispatch-weekly-claim/evidence/`（`o1-report.md`、`o2-diff-vs-pre-edit.txt`、`o2-stubtest*.{py,txt}` 等）。
**驗證**：compile OK、8 案 stub OK、`targetOffset(141,266)` 在 189／206 逐字不動、`common.py` sha256 不變、`method="exist"`／`"wait"` 計數與改前相同；寫入時 P1 無含 GF2 的 java／cmd。
**未完成**：O3（RED）等真實排程輪次畫面；GF2.py（含使用者 WIP）與 workflow-backup 文件尚未 commit，待使用者裁示；排程器 10-08 21:10:56 暫停是否有意仍待回答。
## 2026-10-12 10:2x /game-log-review gf2（第六次）
- **做了什麼**：讀 `AGENT.md`／`STATE.md`、git fetch／status（workflow-backup 領先 origin 21、無分歧，沒 pull）；本機 0AutoLog 與 NAS 封存（10-09、10-10 主 log／Detail）逐日數 `GF2_Start`／`GF2_End`、Exception／Traceback、`RebootRemote`、`[wait]` Failed；排程器 log（10-11、10-12）；開圖 6 張派遣 PageIn（10-09 23:13、10-10 21:14、10-11 06:22、10-11 21:26、10-12 06:17）＋Claimed 幀（10-09 23:15、10-12 06:19，10-10 06:25／06:27 已在前段看過）、`064929_1753844625145.p.png`、`071221_1781015492220.p.png`。
- **產出**：[`items/todo-livingroom-dispatch-confirm-optional-wait.md`](../items/todo-livingroom-dispatch-confirm-optional-wait.md) 追加 2026-10-12 段；`runtime/wait-click-fails.md` 補 10-09～10-12 共 6 列；`STATE.md` 新增 10-12 列並更新派遣修法列的狀態欄。
- **結論（不是「已修復」）**：6 輪新碼進頁 6/6 靠第 2 次點擊、0 guard-false；領取未證實（沒有領取當下畫面、確認鍵從沒找到、Claimed 幀是物品詳情彈窗、手動領未排除）；O3 維持 RED，等 10-12 晚上輪對 06:17 的 5/25 做對照。
- **未完成／待使用者**：commit／push（GF2.py 含 WIP／Market／`<=`；Contract commit 先於 Evidence commit）；10-08 21:10:56 與 10-11 21:10:06 兩次排程器暫停是否有意；遊戲內里程碑領法；今晚輪前請勿手動領週獎勵。
- **邊界**：沒改 `GF2.py`、沒 commit、沒連遠端。`MissionPVP` 的 `1753844625145.png` 與補給包 `1781015492220.png` 只記畫面事實，沒查根因。
## 2026-10-13 10:xx /game-log-review gf2（第七次）
- **做了什麼**：沿用 10-12 的讀檔／git 狀態結果（workflow-backup 領先 origin、無分歧，沒 pull）；讀本機 0AutoLog（10-12、10-13 主 log／Detail／排程器 log）；數 `GF2_Start`／`GF2_End`、`Exception|Traceback|Error`、`RebootRemote`、`[wait][..] Failed`；開圖 `023821_DispatchPageIn`、`051301_DispatchPageIn`、`051447_DispatchClaimed`、`032018_1755769139373.p`、`053746_1753844625145.p`；對照 02:38 與 05:13 兩輪的派遣 log 序列。
- **產出**：`STATE.md` 新增 10-13 列（置於 10-12 列之前）；[`items/todo-livingroom-dispatch-confirm-optional-wait.md`](../items/todo-livingroom-dispatch-confirm-optional-wait.md) 追加 2026-10-13 段；`runtime/wait-click-fails.md` 補 10-13 共 3 列（祝福×1、PVP `1753844625145.png`×3、補給包 `1781015492220.png`×1，後者無截圖檔）。
- **結論（不是「已修復」）**：2 輪 Start／End 完整、0 Exception、0 `RebootRemote`；進頁累計新碼 8/8 靠第 2 次點擊；「5」在 02:38 PageIn 是綠勾，但 PageIn 在點擊前拍，所以不是 02:38 輪領的——來源是 10-12 06:17 輪的腳本或使用者手動，log 無法區分；05:13 PageIn 的「10」帶「!」是下一個樣本；確認鍵首次 Found（僅點在綠勾「5」上）意義未查。
- **中途更正**：寫 STATE 時一度寫成「02:38 輪點第 1 個里程碑後確認鍵 Found、『5』變綠勾與 02:38 點擊時序一致」，回頭核對 02:38 log 發現確認鍵四次全 Not Found、且 PageIn 在點擊之前，已改正（STATE／item 都已更新）。教訓：寫入文件前，每個 log 結論要對到實際 log 行，不憑對另一輪的印象。
- **獨立記錄**：10-12 晚上輪因 PokeCard 持有 semaphore（18:50:23～02:32:56）延後 5 小時 23 分才開始（21:10:10 觸發→02:33:31 `GF2_Start`），不是排程器暫停，屬 PokeCard。
- **未完成／待使用者**：commit／push（GF2.py 含 WIP／Market／`<=`；Contract commit 先於 Evidence commit）；是否手動領過週獎勵；10-08 21:10:56 與 10-11 21:10:06 兩次排程器暫停是否有意；遊戲內里程碑領法；PokeCard 為何一輪跑 7 小時以上。
- **邊界**：沒改 `GF2.py`、沒 commit、沒連遠端；`024025_DispatchClaimed.png` 沒開圖。
## 2026-10-14 00:1x /game-log-review gf2（第八次）
- **做了什麼**：讀 `AGENT.md`／`PROJECT.md`／`STATE.md`、git fetch／status（workflow-backup 領先 origin 21、無分歧，沒 pull）；讀本機 0AutoLog 的 10-13 日檔（涵蓋 10-13 05:00～10-14 05:00，含 21:10 觸發的晚上輪）主 log／Detail／排程器 log；數 `GF2_Start`／`GF2_End`、`Exception|Traceback|Error`、`RebootRemote`、`[wait][..] Failed`；開圖 `224907_DispatchPageIn`、`225109_DispatchClaimed`、`234025_RebootRemoteByC`、`000137_1781015492220.p`、`000511_1755769139373.p`；`024025_DispatchClaimed.png` 沒開。
- **產出**：新 item [`items/todo-peakweekly-new-cycle-overlay-reconnect-loop-1013.md`](../items/todo-peakweekly-new-cycle-overlay-reconnect-loop-1013.md)（PeakWeekly_Start 後卡約 16 分鐘＋RebootRemote，獨立症狀，不歸派遣）；`STATE.md` 新增 10-14 列（置於 10-13 列之前）＋待辦索引列；[`items/todo-livingroom-dispatch-confirm-optional-wait.md`](../items/todo-livingroom-dispatch-confirm-optional-wait.md) 追加 2026-10-14 段；`runtime/wait-click-fails.md` 補 10-14 共 2 列（補給包 `1781015492220.png`、祝福 `1755769139373.png` 3/3）。
- **結論（不是「已修復」）**：1 輪，Start＝End、0 Exception、1 次 RebootRemote（新症狀，已獨立記錄、未編根因）；22:49 PageIn 的「10」由「!」變綠勾，是第二個間接樣本——腳本 05:13 點過，但手動領未排除、也沒有領取當下畫面；首次進頁點擊失敗累計 9/9；確認鍵 4/4 Not Found；Claimed 幀仍是物品詳情（庫存 571）；O3 維持 RED。
- **獨立記錄**：本輪 21:09:55 觸發、22:44:18 才開始（semaphore 等待約 1 小時 34 分）；持有者是否為 Nikke 未逐行核對；新週期開啟 overlay 只在 23:40:25 有一張截圖，（10-14 更正：10-12 06:54 那 3 分多鐘是領取路徑的正常時長，見第九次節）。
- **未完成／待使用者**：commit／push（GF2.py 含 WIP／Market／`<=`；Contract commit 先於 Evidence commit）；是否手動領過週獎勵；「新週期開啟」overlay 是否需要點一下；10-08 21:10:56 與 10-11 21:10:06 兩次排程器暫停是否有意；遊戲內里程碑領法；下一個樣本是「15」。
- **邊界**：沒改 `GF2.py`、沒 commit、沒連遠端；改善構想僅列規劃（先取得迴圈內截圖證據，不延長 timeout）。

## 2026-10-14 10:xx /game-log-review gf2（第九次）
- **目標**：檢查 10-14 早上輪（06:18:09～07:20:33），對照既有 item，寫回。
- **事實**：1 輪，`GF2_Start`＝`GF2_End`；0 Exception／Traceback；0 `RebootRemote`；wait-Failed 1 筆（07:15:02 `1781015492220.png`，`GetRewardFar` 迴圈，截圖＝「拂曉之光補給包」六選一對話框，第 5 個畫面樣本）。GF2 05:04:55 觸發、06:18:09 才開始（Nikke 04:08～06:17 持有 semaphore）。
- **派遣**：進頁第 1 次點擊落空、第 2 次進（累計 10/10）；PageIn 15/25，「15」帶「!」；確認鍵樣板（「領取」）僅 06:25:01 第 1 次點擊後 Found，其餘 3 次 Not Found；`_DispatchClaimed` 停在物品詳情彈窗（複合建材 574，+3 無法歸因）。是否領到「15」待今晚 PageIn；O3 維持 RED，不是「已修復」。詳見 [[todo-livingroom-dispatch-confirm-optional-wait]] 第九次節。
- **中途更正**：前幾次紀錄把 10-12 06:54 的 PeakWeekly 3 分多鐘當成「停頓」。核對 NAS 10-11／10-12 log 與今日輪後，skip 路徑正常 2:24～2:49，領取路徑 3:34，每輪 `BackTitle` 探測約 45 秒、2～4 輪皆正常；已更正 STATE.md（2 處）、[[todo-peakweekly-new-cycle-overlay-reconnect-loop-1013]]（第 3、13 行＋補充節）、本檔第八次節。離群只剩 10-13 23:24 一次。
- **產出**：STATE.md 第九次列；dispatch item 追加第九次節；PeakWeekly item 更正＋補充；wait-click-fails.md 追加 10-14 07:15:02 列；本節。
- **未完成／待使用者**：commit／push（`GF2.py` 與 workflow-backup 文件；Contract commit 先於 Evidence commit）；是否手動領過週獎勵；「新週期開啟」overlay 是否需要點一下；10-08 21:10:56 與 10-11 21:10:06 排程器暫停是否有意；遊戲內里程碑領法；今晚 PageIn 檢查「15」。
- **邊界**：沒改 `GF2.py`、沒 commit、沒連遠端；改善構想僅列規劃。

## 2026-10-15 02:xx /game-log-review gf2（第十次）
- **目標**：補查 10-14 晚上輪（22:11:36～23:12:28），並核對上一節留下的「今晚 PageIn『15』」預測。
- **事實**：1 輪，`GF2_Start`＝`GF2_End`；0 Exception／Traceback；0 `RebootRemote`；wait-Failed 1 筆（23:09:58 `1755769139373.png`，已開圖＝每日祝福次數 3/3，已知根因）。GF2 21:09:55 起排隊、22:11:36 拿到鎖（PokeCard 主 log 鎖 20:26:05 `created`～22:11:26 `deleted`，相接 10 秒），23:12:28 釋放後 Nikke 23:12:44 起跑。
- **派遣**：進頁仍第 1 次落空、第 2 次進（累計 11/11）；22:16:23 PageIn 15/25、「5」「10」「15」皆綠勾、「25」灰，是點擊前快照；確認鍵 4/4 Not Found；`_DispatchClaimed` 停物品詳情彈窗（庫存 574，與 06:26 相同）。預測「15 仍是『!』則推翻」未發生；仍只能說時序一致，手動領未排除，O3 維持 RED。
- **其他**：PeakWeekly 22:51:40→22:54:43＝3:03，沒開圖、沒分析；`BossWeeklyFail` 截圖 `223311` 沒開。
- **產出**：STATE.md 第十次列；dispatch item 追加第十次節；wait-click-fails.md 追加 23:09:58 列；本節。
- **未完成／待使用者**：commit／push；是否手動領過週獎勵；「新週期開啟」overlay 是否要點；兩次排程器暫停是否有意；里程碑領法；「點擊後多存一幀」是否做。
- **邊界**：沒改 `GF2.py`、沒 commit、沒連遠端。

## 2026-10-15 08:xx /game-log-review gf2（第十一次）
- **目標**：補查 10-15 早上輪（06:35:22～07:37:06；上次只查到 10-14 晚上輪）。
- **事實**：1 輪，`GF2_Start`＝`GF2_End`；0 Exception／Traceback；0 `RebootRemote`；wait-Failed 1 筆（07:32:22 `1781015492220.png`，已開圖＝拂曉之光補給包六選一對話框，既有畫面）。GF2 05:05:18 起排隊，06:35:22 在 Nikke 鎖刪除後 5 秒拿到鎖。
- **派遣**：進頁仍第 1 次落空、第 2 次進（累計 12/12）；06:41:51 PageIn 20/25、「5」「10」「15」綠勾、「25」灰、無「一鍵領取」；確認鍵 4/4 Not Found（沒有「!」的輪次累計 4 輪全 Not Found）；`_DispatchClaimed` 停物品詳情彈窗（庫存 574，三次相同）。15→20 的原因沒查。
- **其他**：PeakWeekly 07:18:25→07:21:06＝2:41（skip，沒開圖）；Market／GetSpeEnergy 沿用既有；`NumberOCR` 相關 gap 沒分析。
- **產出**：STATE.md 第十一次列；dispatch item 追加第十一次節；wait-click-fails.md 追加 07:32:22 列；本節。
- **未完成／待使用者**：是否手動領過週獎勵；「新週期開啟」overlay 是否要點；兩次排程器暫停是否有意；里程碑領法；「點擊後多存一幀」是否做。（同第十次，尚未回答。）
- **邊界**：沒改 `GF2.py`、沒 commit、沒連遠端。

## 2026-10-15 使用者回覆 GF2 待答問題
- **目標**：把使用者對第十次／第十一次提出的問題的回答寫回，並查排程器暫停紀錄。
- **事實**：週獎勵沒有手動領過（答「沒有」）；「新週期開啟」覆蓋層要不要點→「不確定，印象中好像要」；排程器暫停→「不記得了」。排程器 log 查到 10-08 21:10:56（至 10-09 02:34:38）、10-09 20:56:06（至 23:05:56，先前沒列）、10-11 21:10:06（至 21:19:28）三次暫停，10-08、10-11 兩次暫停前緊接 `Stop-GameScripts`、10-09 那次沒有；log 不記操作者。
- **產出**：dispatch item 追加「使用者回覆」節；peakweekly overlay item 追加回覆；本節。
- **未完成**：O3 仍 RED（使用者回答「沒有手動領」不等於遊戲內確認，判定走 `/project-run` QA）；「點擊後多存一幀」待使用者裁示；overlay 是否要點待 10-27 前後新週期的截圖。
- **邊界**：沒改 `GF2.py`、沒連遠端。

## 2026-10-15 派遣點擊後多存一幀＋Bahamut／Ankulua 路徑修（plans/gf2-dispatch-click-frame-and-capturepic-path）
- **目標**：（1）`GF2.py` 派遣區塊 4 次里程碑點擊成功後各多存 1 幀診斷截圖；（2）`Bahamut.py`／`Ankulua.py` 的 `CapturePic` 路徑改 `os.path.join`，對齊 `libs/common.py`。
- **事實**：`GF2.py` 新增 1 行（`<HHMMSS>_DispatchM31／139／247／355`，落在里程碑點擊後約 0.5 秒），已改工作區、未 commit；`Bahamut.py:29` 已 commit `27ca60c`；`Ankulua.py:29` 因 Ankulua 執行中（PID 18988 起，10:10 起跑、約 11:19 結束後排程器 11:19:58 又起一輪、11:20:37 起才無 `-r ..\Ankulua` 程序），依等待協議等到閘門開啟後才編輯，已 commit `b225041`；兩個 commit 皆未 push。O1 稽核 checked＝41（`(a)` 逐字指令實得 3 列、變體補出 EBFixTest 2 列＝預期 5 列）；同型缺陷 `RebootV4.py:36`、`RebootGun.py:15` 登記為 finding（defer），不在本次範圍。
- **產出**：Contract `plans/gf2-dispatch-click-frame-and-capturepic-path/` 與 `evidence/`；STATE.md 錨點列、`items/todo-livingroom-dispatch-confirm-optional-wait.md`、`USER-PROMPT.md` 同步。
- **未完成**：診斷已部署，但尚未被含「!」里程碑的真實輪次觸發，存證效果未驗證；O3 仍 RED。Bahamut／Ankulua 路徑運算式已以 Jython 驗證，真實輪次尚未驗證（Ankulua.py 內沒有 CapturePic 呼叫點，只能驗證路徑運算式）。`GF2.py` 是否 commit 待使用者決定。
- **邊界**：不碰 `libs/common.py`、`RebootV4.py`、`RebootGun.py`、`PROJECT.md`；不 push；不啟動 GF2、不手動觸發排程。偏離 Contract：執行者工具集沒有 `ListAgents`，改以 list_sessions 加檔案 mtime／git 基線佐證沒有同儕 session 動這三個檔案。

## 2026-10-15 PROJECT.md 部署形式說法更正（plans/gf2-project-md-deploy-folder-mode）
- **目標**：把 `agent/PROJECT.md` 第 20 行（觸發列）與 §5 第 3、4 步的「`SKL\GF2.skl` 重打包」說法，更正為與實際相符的資料夾模式（`SKL\GF2.bat` 是 `runsikulix.cmd -r ..\GF2.sikuli`）。
- **事實**：改動前先盤點（27 項，計數與 Contract 預期全部相符）：5 支 `.bat` 都是 `runsikulix.cmd -r ..\<Name>.sikuli`；`game-scheduler.ps1` 內 `.skl` 計數 0；`SKL\*.bat`、`game-scheduler\*.ps1` 沒有任何檔引用 `GF2.skl`；`SKL\GF2.skl` 還在（1451801 bytes，2026-07-21 01:17）但不在執行路徑上。只改 `PROJECT.md` 3 行（`git diff --numstat` 3／3、2 個 hunk、全檔維持 CRLF 139／139、其餘 136 行逐行與改動前相同）；第 20 行同格「排隊不 skip」原樣保留。
- **產出**：Contract `plans/gf2-project-md-deploy-folder-mode/` 與 `evidence/`；`items/done-project-md-deploy-folder-mode.md`；STATE.md 已完成索引新增 1 列；`USER-PROMPT.md` 新增 2026-10-15 條目；本節。
- **未完成**：F-1（`PROJECT.md:20` 「排隊不 skip」過期）、F-2（`AGENT.md` P1／P2 字面）、F-3（`skills/game-sikulix-index/SKILL.md` 整檔 `.skl` 說法）、F-6（`gf2/README.md:9`「`.skl` 打包部署」）皆 defer；F-4（wiki:605 歷史敘述）、F-5（`SKL\GF2.skl` 殘留）accept。
- **邊界**：只動 workflow-backup 內 GF2 專案文件；沒改任何 `.py`、沒動 game-automation repo、沒刪 `GF2.skl`、沒 push、沒連遠端。

## 2026-10-15 README.md 部署形式說法更正（plans/gf2-readme-deploy-folder-mode）
- **目標**：把 `gf2/README.md` 第 9 行現行職責描述裡的「`.skl` 打包部署」，更正為與實際相符的資料夾模式部署（`SKL\GF2.bat` 是 `runsikulix.cmd -r ..\GF2.sikuli`）；這是前一個 Contract 登記的 F-6 defer 項目。
- **事實**：改動前先盤點（48 項，計數與 Contract 預期全部相符；(b) 35 列逐列分類 fix 1、defer 2、accept 32）：5 支 `.bat` 都是 `runsikulix.cmd -r ..\<Name>.sikuli`；`game-scheduler.ps1` 內 `.skl` 計數 0；`SKL\*.bat`、`game-scheduler\*.ps1` 沒有任何檔引用 `GF2.skl`；`SKL\GF2.skl` 還在（1451801 bytes，2026-07-21 01:17）但不在執行路徑上。只改 `README.md` 第 9 行一個短語（`git diff --numstat` 1／1、1 個 hunk、全檔維持 LF 24 行，其餘 23 行逐行與改動前相同，`SKL\GF2.bat` 反斜線保留）。另重新核對 F-1：排程器無排隊層屬實，但腳本自己在 `RemoteRun_lock` 等待，所以是機制歸屬不精確，不是行為錯誤。
- **產出**：Contract `plans/gf2-readme-deploy-folder-mode/` 與 `evidence/`；`items/done-readme-deploy-folder-mode.md`；STATE.md 已完成索引新增 1 列；`USER-PROMPT.md` 新增 2026-10-15 條目；本節。
- **未完成**：F-1（`PROJECT.md:20` 「排隊不 skip」機制歸屬不精確）、F-2（`AGENT.md` P1／P2 字面）、F-3（`skills/game-sikulix-index/SKILL.md` 整檔 `.skl` 說法）仍 defer，待後續處理；F-4（wiki:605）、F-5（`SKL\GF2.skl` 殘留）、F-6（`archive/**` 歷史副本）accept。本次只改文件，沒有遊戲畫面可驗證。
- **邊界**：只動 workflow-backup 內 GF2 專案文件；沒改任何 `.py`、沒動 game-automation repo、沒刪 `GF2.skl`、沒 push、沒連遠端。

## 2026-10-16 `/game-log-review gf2`（第十二次）：首批真實輪次的 `*_DispatchM*.png` 存幀
- **目標**：核對 10-15 晚上輪（23:19:52～00:19:11）與 10-16 早上輪（06:20:15～07:24:56）；重點是 2026-10-15 部署的點擊後存幀第一次在真實輪次被觸發，看它有沒有拍到「25」里程碑被領取的畫面。
- **事實**：兩輪 Start／End 皆完整；0 筆 Exception／Traceback、0 次 `RebootRemote`、0 次 `RunCMD Fail`。存幀有執行：每輪 6 張（`_DispatchPageIn`、`_DispatchM31`／`M139`／`M247`／`M355`、`_DispatchClaimed`），12 張已開圖。10-15 晚上 PageIn 20/25 無「!」；10-16 早上 PageIn 25/25，「25」未綠勾、帶橘色「!」，確認鍵 `1764694778770.png` 4/4 `[exist] Not Found`；兩輪的 `M139`／`M247`／`M355` 都只是「本週派遣收益」對話框，第 4 列被對話框下緣切掉；`_DispatchClaimed` 複合建材庫存兩輪都是 574（與 10-14、10-15 相同）。wait-Failed：10-15 晚上輪 1 筆（00:16:45 `1755769139373.png`），10-16 早上輪 0 筆。
- **產出**：`STATE.md` 新增「10-16 10:xx 第十二次」列；`items/todo-livingroom-dispatch-confirm-optional-wait.md` 追加 10-16 觀察段；`runtime/wait-click-fails.md` 追加 1 筆；本節。
- **未完成／限度**：6 張存幀沒有任何一張顯示「25」領取或獎勵入庫，但對話框遮住第 4 列、`Claimed` 拍的是複合建材而非 25 次獎勵，所以也不能反證「沒領」；`plans/gf2-livingroom-dispatch-weekly-claim` 的 O3 仍 RED。手動領仍未排除（尚未回答）。`GF2.py` 仍是未 commit 的工作區內容。次數 20→25 的原因不推定。
- **邊界**：只動 workflow-backup 內 GF2 專案文件；沒改任何 `.py`、沒動 game-automation repo、沒 push、沒連遠端。

## 2026-10-16 使用者回報「25」領取失敗
- 使用者回報 10-16 遊戲內「25」里程碑沒領到、前幾天的有領到；與 10-16 早上存幀（25 帶「!」、確認鍵 4/4 Not Found、第 4 列被對話框切掉、庫存 574 未增加）一致。細節見 `items/todo-livingroom-dispatch-confirm-optional-wait.md` 同日段；程式未動，O3 仍 RED。

## 2026-10-16 `/project-run`：派遣第 4 個里程碑（25）捲動後多存診斷幀（`plans/gf2-dispatch-scroll-diagnostic-frame`）
- **目標**：使用者裁示「先做第一個，加診斷存幀」；在 `GF2.py` `LivingRoom()` 派遣迴圈 `dx == 355` 確認鍵 `exist` 之後，捲動「本週派遣收益」對話框並多存 1 幀 `_DispatchScroll`，只做診斷存證。
- **做了什麼**：Contract 經 QA 3 輪核准（第 1 輪、第 2 輪各有缺陷，修正後第 3 輪核准）；先 commit Contract（`172d386`）；執行 O1 稽核 81 項、O2 在 `GF2.py:250-254` 插入 5 行、O3 同步文件。編輯前後各跑一次 P1：沒有 `-r ..\GF2` 行程（有 Nikke、Ankulua 的 run 與一個空白 SikuliX IDE PID 16184，未終止）。
- **驗證（事實）**：before／after `diff` 恰為 `249a250,254`；`git diff -U0` hunk 數仍 12（`@@ -233,3 +233,24 @@`）；LF 780→785、CR／TAB 仍 0；Jython 編譯 before／after 皆 `COMPILE_OK`、負向對照有錯誤。
- **未完成／限度**：存證效果未驗證（還沒有真實輪次跑過這 5 行）；滾輪經遠端桌面是否有效沒有證據；不點領取鈕（選項 2 尚未授權）；`GF2.py` 仍未 commit（規則 6，要問使用者）；`plans/gf2-livingroom-dispatch-weekly-claim` 的 O3 仍 RED。
- **邊界**：只動 `GF2.py` 與 workflow-backup 內 GF2 專案文件；沒動 `common.py`、沒連遠端、沒 push、沒終止任何行程。

## 2026-10-16 診斷存幀第一次真實輪次觀察（18:53–19:05）
- **目標**：使用者回報「派遣次數領取剛剛跑完還是失敗」，讀這輪 `_DispatchScroll` 等存幀與 Detail log 判讀。
- **做了什麼**：讀 `185951_DispatchM355`、`190003_DispatchScroll`、`190022_DispatchClaimed` 與 18:58–19:00 的 Detail log；對照沒有診斷區塊的 10-15 23:27、10-16 06:29 兩輪 `_DispatchClaimed`；把這些畫面複製到 `plans/gf2-dispatch-scroll-diagnostic-frame/evidence/obs-20261016-1859/`。
- **發現（事實）**：`_DispatchScroll` 與 `_DispatchClaimed` 都是「物品詳情／複合建材／庫存 574」彈窗蓋住對話框；舊兩輪（沒有診斷區塊）的 `_DispatchClaimed` 也是同一張，所以彈窗在診斷之前就存在。`18:59:51`～`19:00:03` 之間 Detail log 沒有任何點擊，彈窗由誰開的不明。
- **未完成／不知道**：滾輪有沒有捲動列表（被彈窗蓋住）；領取鈕是否在可視範圍外（假說未驗證）；25 為什麼沒領取。程式沒動、`GF2.py` 仍未 commit。

## 2026-10-17 `/game-log-review gf2`（第十三次）：10-17 早晚兩輪的診斷存幀
- **目標**：補看 10-16 晚上輪之後的 10-17 早上輪（06:18:58–07:25:30）與晚上輪（20:46:22–21:37:23），並看這兩輪的 `_DispatchScroll`。
- **做了什麼**：讀 STATE；`game-log-query summary` 只回 10-17（10-16 已封存），10-15／10-16 改解析 NAS `Record\`；讀 `062553_DispatchM31`、`062727_DispatchM355`、`062740_DispatchScroll`、`062802_DispatchClaimed` 與 `205324`／`205336`／`205355` 三張，並對照 Detail log 的 06:25–06:28、20:51–20:54。
- **發現（事實）**：兩輪 Start／End 2／2、Exception／Error 0、Failed 僅 1 筆；三輪帶診斷區塊的輪次畫面一致——M355 無彈窗、Scroll／Claimed 有「物品詳情」彈窗；庫存 574 不變；`hover` 座標落在第 2 列第一個獎勵圖示框內（只是重合，不是因果，因為沒有診斷區塊的兩輪也有同一張彈窗）。
- **產出**：`plans/gf2-dispatch-scroll-diagnostic-frame/evidence/obs-20261017/`（7 張存幀＋Detail log 節錄）、STATE 新列、item 2026-10-17 一節。
- **未完成／不知道**：彈窗是誰何時開的、滾輪有沒有捲動列表、領取鈕是否在可視範圍外、25 為什麼沒領；`plans/gf2-livingroom-dispatch-weekly-claim` 的 O3 仍 RED；`GF2.py` 未動、未 commit；下一步的診斷（加存幀定位彈窗時間點／先關彈窗再捲動）等使用者裁示，未授權。

## 2026-10-17 `/project-run`：派遣里程碑改 state flow（`plans/gf2-dispatch-milestone-state-flow`）
- **目標**：使用者要求把 `GF2.py` `LivingRoom()` 派遣迴圈中有問題的片段改寫成 state flow（`FLOW`＋`common.run_flow`），依畫面狀態判斷（主畫面／本週派遣收益對話框／物品詳情彈窗／領取獎勵畫面），而不是依序盲點。
- **做了什麼**：Contract 經 QA 計畫審核 3 輪核准（`149084a`）。O1 稽核（550 項，F-1～F-25）、O2 新增樣板圖 `gf2-itemdetail-title.png` 並對 451 筆存下的畫面離線比對（8 張真彈窗畫面 ≥0.9996〔含 4 個 Detail 副本共 12 筆〕，其餘最高 0.6596）與 8 張真彈窗畫面的落點檢查、O3 改 `GF2.py`（13 hunk、814 行、CR 0、TAB 0；Jython 編譯通過，負向對照報錯；8 個 stub 情境全數符合）。中途發現 Contract 的 O2(4) 距離門檻（>100 px）在幾何上不可能成立，走 `contract-amend:`（`397efd5`）改為「在彈窗 X 框內、在對話框 X 框外、距離 ≥30 px」，實測 54.4 px。
- **使用者裁示**：被問到流程能不能點彈窗 X，回答「能夠確實把遊戲任務完成就可以了」，沒有指定選項；「偵測並關閉」是我的推論，已記在 Contract 與 item。
- **產出**：`GF2.py`（未 commit）、`GF2.sikuli/gf2-itemdetail-title.png`（未 commit）、`plans/gf2-dispatch-milestone-state-flow/evidence/`、STATE 新列、item 一節、USER-PROMPT 兩行原話。
- **未完成／不知道**：全部離線，沒有實機跑過；彈窗 X 是否真的關得掉、彈窗出現在哪個階段、領取鈕是否在可視範圍外、25 為什麼沒領；`plans/gf2-livingroom-dispatch-weekly-claim` 的 O3 仍 RED。`GF2.py` 與新 PNG 的 commit 等使用者裁示（規則 6）。

## 2026-10-18 使用者回報「本周領取次數還是領取失敗」：查新 state flow 第一個真實輪次
- **目標**：看 06:49–07:52 那一輪（今天唯一一輪）新程式實際做了什麼。
- **做了什麼**：讀 Detail log 與 5 張存幀，存進 `plans/gf2-dispatch-milestone-state-flow/evidence/obs-20261018-0655/`；item 追加 2026-10-18 節；STATE 新列。
- **事實**：領取鈕樣板四個里程碑全 `Not Found`；彈窗只在 M355 的 `after-claim` 出現；X 點擊後 `_DispatchClaimed` 無彈窗；對話框 5/10/15 皆有勾、第 4 列以下看不到；`_DispatchScroll` 的滾輪是在彈窗蓋住時發的，不能判斷滾輪是否有效。
- **未完成／不知道**：待領取的列在哪、領取鈕是否在可視範圍外、彈窗為何只出現在 M355、為何出現在該時間窗；`plans/gf2-livingroom-dispatch-weekly-claim` 的 O3 仍 RED。未改程式。

## 2026-10-18 使用者要求用 `sikulix-maintain-method` 的單函式方法處理本週領取次數：單跑 `LivingRoom()`
- **目標**：蒐集並處理「本週派遣里程碑 25 領不到」。
- **做了什麼**：`GF2.py` 檔尾確有 `#LivingRoom()`／`#exit(0)` 切換行；Nikke 當時佔鎖（10:19 起的 Nikke 單跑測試遇 `RunCMD Fail`），依使用者「跟 NIKKE session 自己講、輪流處理」直接 `SendMessage` 給 Nikke 日誌檢查 session，它回報鎖 11:38:23 釋放；確認無 `-r ..\GF2` 行程後手動建鎖、單跑（11:43:20～11:55:22），再用 `ExitAPP()` 單跑關遊戲／CRD（11:55:42～11:56:34），兩行都還原為註解。
- **改動（行為變更 2 處，未 commit）**：`ProbeAfterClaim` 偵測到彈窗即點 X；新增 `ClaimAfterScroll`（只對 `dx == 355`）。改動前 `GF2.py` 副本在 `evidence/obs-20261018-1150/GF2.py.before-singlerun`。
- **事實**：M355 彈窗關掉後滾輪生效，第 25 列右側出現領取鈕、`ClaimAfterScroll` 點到、`_DispatchClaimed` 該列變綠勾；其餘里程碑與前一輪相同；無 Exception。
- **未完成／不知道**：完整排程輪次是否也成功（要等下一次里程碑 25 可領的輪次）；彈窗為何只在 M355 出現；`plans/gf2-livingroom-dispatch-weekly-claim` O3 仍 RED。`GF2.py`＋新 PNG 未 commit（待使用者回答）。

## 2026-10-18 使用者問「領取的部分已經改好是 state flow 的模式了嗎」→「要改／現在改」：派遣對話框改畫面狀態迴圈
- **目標**：把派遣里程碑領取改成真正依畫面狀態轉移（先前 FLOW 的 9 個 `check` 全是 `lambda: False`，只是形式）。
- **做了什麼**：新增 `DispatchDialogLoop()`（彈窗→關／領取獎勵畫面→`GetRewardClick`／領取鈕→點／都沒有→捲一次／`settled`，最多 6 輪）＋新樣板 `gf2-dispatch-dialog-title.png`；`LivingRoom()` 里程碑迴圈改 2 步 FLOW。離線驗證：樣板、stub、Jython 編譯。依 `sop-default-fix-flow.md` 單跑 `LivingRoom()`（14:39–14:47）、再 `ExitAPP()` 單跑（14:49:51–14:50:28），toggle 已還原。
- **事實**：每個里程碑 `scroll`→`settled`；本週 5／10／15／25 已全綠勾，沒走到 popup／reward／claim 分支；無 Exception、無 Fail。`ExitAPP` 首次從 bash 啟動 bat 失敗（未啟動），改 PowerShell 啟動後正常。
- **未完成／不知道**：三個分支實機能否領到（要下一個可領取週次）；彈窗只在 M355 出現的原因；O3 仍 RED。`GF2.py` 與 2 張新 PNG 未 commit（待使用者回答）。證據 `plans/gf2-dispatch-milestone-state-flow/evidence/obs-20261018-1440/`。

## 2026-10-19 `/game-log-review gf2`：補 10-18 兩輪（含 `DispatchDialogLoop` 上線後第一個完整排程輪次）
- **目標**：讀 10-18 06:49 與 21:43 兩輪，看新派遣迴圈在排程輪次的實際行為。
- **做了什麼**：`game-log-query` summary／list-runs／hotspots（本機只有 10-18）；主 log 抽 21:43 輪關鍵行；開 `214936_DispatchPageIn`、`215037_DispatchClaimed`、`074725_1781015492220.p.png`、`223118_1755769139373.p.png`；`wait-click-fails.md` 追加補記；item 追加一節；STATE 新列。
- **事實**：Start／End 2／2、0 Exception、0 `RebootRemote`、0 `RunCMD Fail`；2 筆 wait-Failed 皆已知位置。21:43 輪 PageIn 本週派遣 25/25、四個里程碑全綠勾；`OpenDialog`→各里程碑 `scroll`→`settled`；沒有 popup／reward／claim 狀態；`_DispatchClaimed` 無彈窗、四列綠勾。
- **未完成／不知道**：新迴圈的領取分支在排程輪次是否走得通（這輪沒有可領項）；O3 仍 RED。`GF2.py` 與 2 張新 PNG 仍未 commit（待使用者回答）。

## 2026-10-19 `/game-log-review gf2`：補 10-19 兩輪（本週重置後第一個有可領里程碑的輪次）
- **目標**：讀 10-19 06:44 與 18:59 兩輪，看新派遣迴圈在週重置後的實際行為。
- **做了什麼**：`game-log-query` summary／list-runs／hotspots；主 log＋Detail log 抽派遣段；開 `065130_DispatchPageIn`、`065135_DispatchM31`、`065155_P(1764309017387.png`、`065156_DispatchClaimed`、`190556_DispatchPageIn`、`190602_DispatchM31`、`190657_DispatchClaimed`、`070827_1753840933456.p.png`、`070912_OCSfail.png`、`072139_1753844625145.p.png`；比對 `wait-click-fails.md` 已知清單；讀 `sikulix-maintain-checklist.md` 群組標題；寫 wait-click-fails 補記、item 一節、STATE 新列。
- **事實**：Start／End 2／2、0 Exception、0 `RebootRemote`／`RunCMD Fail`；6 筆 wait-Failed／4 個位置。06:51 里程碑 5（5/25）被領取：log `dispatch dialog not shown`、截圖全螢幕「獲得道具」、19:05 綠勾；之後 `OpenDialog`（M139）因畫面停在領取畫面 wait 失敗 1 筆（新成因）。19:05 輪 scroll→settled ×4。07:08 PVP 遮罩「新週期 實兵演習」造成 `1753840933456.png` 失敗＋OCR fail（新畫面證據）。
- **未完成／不知道**：領取畫面怎麼關掉；週次 ≥10 時 `dialog not shown` 路徑會不會漏領；`DispatchDialogLoop` 內 `reward`／`claim`／`popup` 分支仍未被排程觀察；O3 仍 RED。改善構想 A／B 在 item，等使用者裁示。`GF2.py` 與 2 張新 PNG 仍未 commit（待使用者回答）。

## 2026-10-19 22:45 補記（第二次無參數 `/game-log-review`，只補同日 review 沒記到的一點）
- **事實**：10-19 早班 07:19:55 有 1 筆 `EnterPVPBattle_WhileForceBreak`。回 `GF2.py:630-646` 確認：這是內層等待迴圈 `tmp>10` 的 timeout 型出口（不是正常上限出口），同時有 `*_EnterEnterPVPBattle` 截圖。開 `071955_EnterEnterPVPBa.png`、`072139_1753844625145.p.png`：畫面是對手列表，第一個對手 挑戰成功、票券 2/3，流程之後繼續跑完。
- **不能說**：`1753844625145.png` 為何沒找到（無證據）。NAS 近 7 天只有 10-13 一次，頻率低。
- 單次、不影響結果，沒另開 item；若再出現再併入 `items/todo-missionpvp-numberocr-slow-gap.md` 同區段觀察。無程式碼改動。

## 2026-10-20 `/game-log-review gf2`（第三次）
- **目標**：補 10-20 一輪（09:30:04～10:28:51）。
- **做了什麼**：確認 Start／End 1／1、0 Exception／`RebootRemote`／`RunCMD Fail`；派遣段 log 走 `claim`→`reward`→`scroll`→`settled`（M31），M139／M247／M355 各 `scroll`→`settled`；開 `093653_DispatchPageIn`（週次 10/25、里程碑 10 有驚嘆號）、`093701_DispatchM31`、`093727_DispatchScroll`（10 已綠勾）、`093830_DispatchClaimed`（10 綠勾、15／25 未完成）；PVP 3 筆 `1753844625145.png` Failed 開 `100317_*.p.png`＝對手列表（已知）。
- **產出**：item 2026-10-20 一節、`wait-click-fails.md` 10-20 補記、STATE 新列。
- **未完成**：`popup` 分支與週次 15／25 未見；O3 維持 RED；改善構想 A／B 與 `GF2.py`／新 PNG commit 待使用者裁示。無程式碼改動。

## 2026-10-20 晚 `/game-log-review gf2`（第四次）
- **目標**：補 10-20 晚班（20:30:12～21:28:23）；依 2026-10-20 更新後的 skill，問題當場記進 item／runtime，待裁示集中寫在 item、不向使用者逐項詢問。
- **做了什麼**：確認 Start／End、0 Exception／Reboot；派遣段 log 與 `203506_DispatchPageIn`、`203609_DispatchClaimed`（週次 10/25，無可領項）；`212545_1755769139373.p.png`（祝福 3/3）；Market 晚班與 10-17～10-19 晚班記錄對照（相同型態）。
- **產出**：item 2026-10-20 晚一節（事實／不能說／待裁示）、`wait-click-fails.md` 10-20 晚補記、STATE 新列。
- **未完成**：`popup` 分支與週次 15／25 未見；O3 維持 RED；待裁示 3 項在 item。無程式碼改動。

## 2026-10-21 `/game-log-review gf2`（第五次）
- **目標**：補 10-21 早班（06:51:10～07:47:26）。
- **做了什麼**：確認 Start／End 1／1、0 Exception／Reboot；派遣段 log 與 `065820_DispatchPageIn`／`065850_DispatchScroll`／`065933_DispatchClaimed`（週次 15/25，15 由「!」變綠勾；log `claim`→`reward`）；PVP 3 筆 `1753844625145.png` Failed 開 `072343_*.p.png`＝對手列表（已知）。
- **產出**：item 2026-10-21 一節（事實／不能說／待裁示）、`wait-click-fails.md` 10-21 補記、STATE 新列。
- **未完成**：`popup` 分支與週次 25 未見；O3 維持 RED；待裁示在 item。無程式碼改動。

## 2026-10-22 `/game-log-review gf2`（第六次）
- **目標**：補 10-21 晚班（21:02:16～22:02:10）。
- **做了什麼**：確認 Start／End 2／2（全日）、0 Exception／Reboot；開 `210742_DispatchPageIn`（15/25，5／10／15 綠勾）、`210836_DispatchClaimed`、`215944_1755769139373.p.png`（祝福 3/3，已知）；派遣段 log 4 個里程碑 scroll→settled，無 claim／reward／popup。
- **產出**：item 2026-10-21 晚一節、`wait-click-fails.md` 10-21 晚補記、STATE 新列。
- **未完成**：`popup` 與週次 25 未見；O3 維持 RED；待裁示在 item。無程式碼改動。`git pull --rebase` 在這台失敗（本機 ahead 2＋dirty tree 含他人檔案），未處理。

## 2026-10-22 `/project-run`：好友祝福 3/3 改 STATE FLOW
- **目標**：把 10-21 晚 log review 查到的必然 wait-Failed（`1755769139373.png`，祝福次數 3/3）改成 STATE FLOW。
- **做了什麼**：Contract `plans/gf2-blessing-limit-state-flow/`（QA 4 輪核准；commit 73feef6、fd72005）；裁樣板 `gf2-bless-limit.png`；離線 379 張＋合成負向對照；`GF2.py:718-721` 換成 `run_flow`（834→837 行）；Jython 編譯＋stub 4 情境 PASS。
- **產出**：Evidence 在 plan；`wait-click-fails.md` 10-22 節。
- **未完成**：GF2.py／PNG 未 commit（規則 6）、未實跑；STATE 第 6 列沿用的 dispatch 待裁示不變。

## 2026-10-22 `/game-log-review gf2`（第七次）
- **目標**：補 10-22 早班（08:57:00～09:59:25），並檢查 3/3 STATE FLOW 部署後第一輪。
- **做了什麼**：確認 Start／End 1／1、0 Exception／Reboot；wait-Failed 4 筆（PVP 3、`1754359655007.png` 1，皆已知，已開圖）；`1755769139373.png` 0 筆但無 `detect BlessAll`，故 3/3 路徑未驗證；開 `090400_DispatchClaimed.png`（15/25，10／15 綠勾）。
- **產出**：STATE 新列、`wait-click-fails.md` 10-22 早補記、dispatch item 10-22 早班一節。
- **未完成**：3/3 路徑仍待實跑；`popup`／週次 25 未見；GF2.py／PNG 未 commit（規則 6）。無程式碼改動。

## 2026-10-22 `/project-run`：PVP `FinishBattle` 單次呼叫
- **目標**：修 `MissionPVP()` 的 if/elif 鏈每個條件各呼叫一次 `FinishBattle("1753844625145.png")`（NoEnter 呼叫 3 次、Lose 呼叫 2 次）。非點擊流程缺陷，不轉 STATE FLOW（理由在 Contract）。
- **做了什麼**：Contract `plans/gf2-pvp-finishbattle-single-call/`（QA 3 輪核准；commit 3c7e15e、46ad728、325f05c、dbd910a、7b24716）；O1 稽核 23 檔；`GF2.py` 655–662 換成 9 行；位元組級＋Jython 編譯（負向對照改 18 空格，Contract 原寫 20 空格不成立）＋stub 測試。
- **產出**：Evidence 在 plan `evidence/`；`wait-click-fails.md` 10-22 節補註。
- **未完成**：`GF2.py`／PNG 未 commit（規則 6）、未實跑；驗證點＝下次 `EnterPVPBattle_WhileForceBreak` 後該圖 Failed 應為 1 筆。

## 2026-10-22 `/project-run`（第三次）：找有把握的問題——無合格候選，未起草 Contract
- **目標**：再找一個有把握的修正（點擊流程優先轉 STATE FLOW）。
- **做了什麼**：盤點 STATE 待辦與 wait-click-fails open 列，逐一評估：(1) dispatch 區塊——已有 5 個 `gf2-dispatch*`／`gf2-livingroom-dispatch*` plan 且工作區 `GF2.py` 有未 commit 改動，再動會重疊；(2) `GetRewardFar` 迴圈 `1781015492220.png`（`GF2.py:704-706`）——23 檔只在 7 天出現（10-09、12、13×2、14、15、16、18），散發而非必然，僅 1～2 張截圖（六選一對話框），對話框該如何處理需遊戲端知識，信心不足；(3) Nikke `FinishBattle` 連續呼叫（`Nikke.py:966-968`）是不同階段的刻意連續呼叫，與 PVP 的重複呼叫缺陷不同，不處理；(4) 其餘為待使用者裁示或無畫面證據的項目。
- **產出**：本節；無程式碼改動、無新 plan。
- **未完成**：無新修正。若要繼續，需使用者裁示（例如 `GetRewardFar` 六選一對話框應選哪項）或先累積新的畫面證據。

## 2026-10-22 縮短單輪時間規劃（NIKKE session 轉述的指示，只讀＋文件）
- **目標**：比照 Nikke，做 GF2 單輪時間的 S1～S4 規劃。指示來自 peer session 轉述，非使用者本人在本 session 說的，待使用者確認。
- **做了什麼**：S1 解析 NAS＋本機主 log 共 45 輪完整 run（平均 59.5 分，46.6～86.1），依前綴與單行歸因；S2 列出 `GF2.py` 固定 sleep 行號；S3 發現 BackTitle 迴圈內無 log，算不出命中率；S4 候選與風險寫進 item 待裁示。
- **產出**：[items/todo-longterm-speedup-total-runtime.md](../items/todo-longterm-speedup-total-runtime.md)（附錄）、`runtime/evidence/2026-10-22-speedup/`。
- **未完成**：未改任何程式碼；未實測任何加速效果；`unknown stage`／`Button found…` 尚未歸屬回函式。

- **10-23 續（同節）**：使用者糾正「等待值可減但須證明不出錯」「先建新函式測試」「修改本來就有規範」。已讀 maintain-method／checklist／guard／AGENT／三份 SOP，把動手前檢查補進 item「修改規範對照」；補第二～四輪蒐證（BackTitle 1044 圈、p50 45 秒，約佔每輪 31%；Market 前固定 2 圈約 2 分）；候選共 5 項、皆未實作。commit 8eb80e7、730e957。待辦：查 Mission／LimitEvent／LivingRoom 前一函式結束畫面；等使用者確認需求來源與候選 1。

- **10-23 規則更新**：使用者裁示現在沒有 git（不 commit／不問）；沒有允許不准改使用者程式碼，要試只能另外建函式。已寫入 AGENT.md 規則 6、9 與 speedup item。

## 2026-10-23 `/game-log-review gf2`（第八次，唯讀）
- 目標：查 10-22 晚班與 10-23 早班 log，核對先前部署的 PVP 單次呼叫與祝福 3/3 兩項改動的第一批實跑證據。
- 做了什麼：讀主 log／Detail；對照 `GF2.py` 修改時間（10-22 17:25:55 < 晚班 Start 18:37:10）；對照 `GF2.py:70-77` 解讀 `RebootRemote`。未改任何程式碼、PNG；未動 STATE 以外的 item。
- 產出：`runtime/wait-click-fails.md` 2026-10-23 節；STATE.md 對應列。
- 結論：PVP 簽名符合預期（1 筆 Failed）；`detect BlessAll` 首次出現且無 Failed；皆單一樣本，`deployed-unverified`。`RebootRemote` 觀察 1 次。
- 未完成：兩項改動待更多樣本／遊戲內對帳；縮短單輪時間 item 仍待使用者確認需求來源與候選 1。
## 2026-10-24 `/game-log-review gf2`（第九次，唯讀）
- 目標：補查 10-23 晚班與 10-24 早班。結果：3／3 乾淨、0 wait-Failed；`detect BlessAll` 再現 1 次；無 PVP NoEnter 樣本。未改程式碼／PNG。
- 產出：`runtime/wait-click-fails.md` 2026-10-24 節；STATE.md 對應列。
- 未完成：兩項改動仍 `deployed-unverified`；縮短單輪時間 item 待使用者確認需求來源與候選 1。
## 2026-10-25 `/game-log-review gf2`（第十次，唯讀）
- 補查 10-24 晚班與 10-25 早班：3／3 乾淨、0 wait-Failed；`detect BlessAll` 再現（晚班累計 3 次）；無新 PVP NoEnter 樣本。未改程式碼／PNG。
- 產出：`runtime/wait-click-fails.md` 2026-10-25 節；STATE.md 對應列。
- 未完成：兩項改動仍 `deployed-unverified`；縮短單輪時間 item 待使用者確認。

## 2026-10-25 `/project-run` (done)gf2-agent-maintain-method-pointer
- 目標：補 `agent/AGENT.md` 缺的 sikulix-maintain-method 入口指標（pokecard 有、nikke 僅優先序提及、gf2 grep 為 0）。
- 做了什麼：QA 審核計畫 2 輪（第 1 輪 CHANGES REQUIRED、第 2 輪 APPROVED）；新增規則 10（位置：規則 8 之後、`---` 之前），含 4 個指標與「規則 6、9 優先」註明。刪除規則 10 區塊後檔案 SHA256 與修改前副本相同；4 個指標路徑存在；無控制字元。
- 產出：`plans/(done)gf2-agent-maintain-method-pointer/`；`agent/AGENT.md` 規則 10；STATE.md 對應列。
- 性質：純文件變更、未動程式碼／PNG、未做執行期測試。
- 執行後 QA 審核：APPROVED（獨立重算 SHA256 還原、指標路徑、控制字元皆符合）。

## 2026-10-26 `/game-log-review gf2`（第十一次，唯讀）
- 目標：補 10-25 晚班（沒跑完）與 10-26 早班。
- 做了什麼：讀主 log、排程器 log（10-25／10-26）；開圖 `061217_DispatchPageIn`、`061243_P(1764309017387.png`、`062732_1753840933456.p.png`；對照 `wait-click-fails.md` 10-19 補記與 dispatch item。
- 產出：`runtime/wait-click-fails.md` 2026-10-26 節；`items/todo-livingroom-dispatch-confirm-optional-wait.md`、`items/todo-peakweekly-new-cycle-overlay-reconnect-loop-1013.md` 各追加 2026-10-26 節；`STATE.md` 新增一列。
- 結論（事實）：10-25 晚班因手動 `Stop-GameScripts` 於 00:00:01 結束（最後推進點 `BossWeekly_Start` 23:58:33）；10-26 早班乾淨；2 筆 wait-Failed 皆與 10-19（上一個週一）同畫面型態。
- 未完成／未查：10-25 晚班 Detail log 缺；誰按 Stop 無記錄；`061244_DispatchClaimed`、`062818_OCSfail` 未開圖；里程碑 5 之後是否被領取（需下一輪 `PageIn`）。兩項改動維持 `deployed-unverified`，不寫「已修復」。

## 2026-10-26 封存與高優先標記
- 做了：3 份已完成計畫（gf2／pokecard／nikke-evening-stall）資料夾與 .md 改名加 `(done)` 前綴，專案文件引用同步；GF2 STATE 置頂列標高優先：`gf2-pvp-finishbattle-single-call`、`gf2-blessing-limit-state-flow`（皆 `deployed-unverified`）、提速 item（已加優先級行）。
- 未做：未改任何程式碼。

## 2026-10-27 `/game-log-review gf2`（第十二次，唯讀）

- 目標：檢查 10-26 晚班與 10-27 run。
- 做了什麼：解析主 log／Detail／排程器 log、NAS 歷史 Mondays，開關鍵截圖。
- 產出：新 item 2 份（BossWeekly 週一 Finish 缺席、EnterGame RebootRemote）；派遣 item 追加 claim 樣本；wait-click-fails.md 補記；STATE.md 新列。
- 結論（事實）：兩天 run 皆乾淨結束，0 wait-Failed；首次見到派遣 `claim` 分支（單一樣本，O3 不變）。
- 未完成：BossWeekly 10-26 缺 Finish 原因未知；RebootRemote 成因未驗證。
- 未查：10-26 早班 BossWeekly 當時畫面（已清除）。
## 2026-10-30
- 兩檔限時活動（忒彌斯棋局／夢中的永無島）偵察、換圖、改 EndDate，toggle 單跑 LimitEvent 走完兩區塊；細節見 items/todo-f3-special-event-dates.md。

## 2026-10-30（game-log-review 第十三次）
- 10-29：5 輪皆停在 EnterGame（見 EnterGame item 追加）。10-30 晚班首次跑新活動：活動一正常、活動二物資模式找不到（卡在限時開啟清單頁），見 todo-f3-special-event-dates.md。未改程式碼。

## 2026-10-31 — LivingRoom 進休息室修正＋澆水＋種植獎勵
- 目標：修進休息室（任務列需捲到底）、新增澆水、澆水頁左下「可領取獎勵」條件領取。
- 做了：`GF2.py` `LivingRoom()` 加 wheel 捲動、F2→栽培→前往→澆灌、有提示才領種植獎勵（新圖 `1793420300001~005.png`，Finder 離線驗證）；toggle 單跑兩輪 exit 0，無新增 Failed。
- 未完成／未驗證：澆水效果（待 11-01 05:00 後）、領獎分支的無人實跑（待下次出現）。細節見 `items/todo-livingroom-break-room-not-enter-120s-wait.md` 10-31 追加。

## 2026-11-01 `/game-log-review gf2`（第十四次，唯讀）
- 目標：補查 10-27～11-01（NAS 封存 10-27～10-30＋本機 10-31、11-01）。
- 做了什麼：逐日數 Start/End／Exception／Failed／RebootRemote／`Break room` 關鍵字；開截圖（11-01 澆水兩張、10-31 PVP／GetRewardFar／個人資訊頁、RebootRemote 自由視角）。未改程式碼。
- 產出：新 item `items/todo-livingroom-water-tab-template-1101.md`；`items/todo-livingroom-break-room-not-enter-120s-wait.md` 11-01 追加；`runtime/wait-click-fails.md` 2026-11-01 節；STATE.md 新列。
- 事實：10-29 Start/End 5/0（EnterGame 迴圈，舊症狀）；11-01 澆水栽培／澆灌 wait Failed、今日未澆水；`Break room not enter` 10-28 晚、10-31 晚各 1 次。
- 未完成：澆水效果、領獎分支仍未驗證；各項成因未判定，待裁示見各 item。
## 2026-11-01 `/game-log-review gf2`（第十四次補，唯讀；11:08～11:58 輪）
- 做了：解析本機 11-01 log（Start/End 2/2）、開 3 張截圖（栽培、活動二物資模式頁、個人資訊頁）。未改程式碼。
- 產出：water item 追加、f3 item 追加、wait-click-fails.md 補記、STATE 備註。
- 未完成：澆水效果／領獎分支未驗證；各 Failed 成因未判定。

## 2026-11-02 `/game-log-review`（使用者回報「剛剛檢查沒有澆水」）

- 查 11-01 晚班（19:19～20:14，1/1，無 Failed）與 11-02 早班（06:44～07:47，1/1）。
- 11-02 早班澆水區塊：栽培 Failed 06:53:50、澆灌 Failed 06:54:05（載入畫面 99%）、`Water end` 06:54:29；截圖證實當時「今日未澆水」。與 11-01 早班同型。
- 11-02 07:42:34 `1781015492220`、07:43:44 `1755244030359` Failed 未開圖。
- 寫入：[[todo-livingroom-water-tab-template-1101]] 追加節、wait-click-fails.md、STATE.md 列。未改程式碼；待裁示無新增。

## 2026-11-02（續）：/game-fix 專案轉為 skill

- 使用者指示：sikulix-maintain-method 專案整理成附 slash command 的 skill，command 為入口、內容在 skill；確認轉移後刪專案；流程新增「跑完關遊戲」「拿掉測試用 code 與測試用截圖」。
- 產出：skills/game-fix/（SKILL.md、CHANGELOG.md、references/、history/）；commands/game-fix.md 改為只載入 skill 的入口；8 份逐字搬遷檔 SHA256 與原檔一致；專案目錄已刪；nikke/gf2/pokecard 的 AGENT.md、3 個 game-sikulix-* skill、checklist／method command、known-good.ps1、TODO、STATE/items 的路徑已改指新位置（PROCESS_LOG／USER-PROMPT／plans／archive 的歷史文字不動）。
- GF2 澆水仍待辦：LivingRoomWaterNew() 兩行 #DBG 與 GF2WaterNewTest.sikuli 尚未拿掉（依新流程步驟 8、9，驗證結束時拿掉）；尚未取得「已澆水」畫面證據；未接進 LivingRoom()。

## 2026-11-02（再續）：BackTitle 補從休息室離開
- known-good 快照 `D:\GameKnownGood\GF2\2026-11-02_1203`（233 檔）後，於 `GF2.py` `BackTitle()` 加離開休息室處理（Esc＋P＋M 圖示守門、標題確認守門、最多 3 次），新增樣板 `1762055000002/3/4.png`。
- 驗證兩輪 `ExitAPP` 完成；細節見 `items/todo-livingroom-water-tab-template-1101.md` 午間追加。已清診斷腳本與診斷截圖。

## 2026-11-02（晚）：/game-log-review gf2
- 讀 11-02 本機 log（2 輪正式＋白天單跑窗）、取樣 3 張 GetRewardFar 截圖；澆水 item 與 GetReward item 各追加一節（事實／不能說／待裁示）；STATE 加一列。
- 未動程式碼。待裁示：`LivingRoomWaterNew` 接線、12:15 切不到栽培分頁、GetRewardFar 兩圖是否重抓。

## 2026-11-03：/game-log-review gf2 早上沒有澆水
- 讀 11-03 本機 log、Detail log、`GF2.py:324-361`、NAS 10 月封存 log（`not enter` 逐日計數）。
- 結論（事實）：早班 06:30:41 `Break room not enter`，澆水在該分支內所以沒跑。追加到 `todo-livingroom-break-room-not-enter-120s-wait`，STATE 加一列。補出 10-21、10-24 兩次先前未記。
- 未動程式碼。待裁示：`not enter` 分支加 CapturePic／經過秒數 log；是否重進休息室。
- 註：08:46 起 `RemoteRun_lock.txt` 由其他腳本持有，非 GF2（GF2 07:14 已結束）。

## 2026-11-03：/game-fix 澆水，用 state flow
- known-good 快照 `D:\GameKnownGood\GF2\2026-11-03_0932`；`GF2.py` `LivingRoom()` 澆水段改呼叫 `LivingRoomWaterNew()`，`_TabPlant` 加 3 次重試；以 `GF2WaterNewTest.sikuli` 單跑 3 次，第 3 次 `ok=True`，截圖為「澆灌中」畫面。
- 前兩次失敗（OpenPanel、TabPlant）原因未確認，細節與證據見 `items/todo-livingroom-water-tab-template-1101.md` 11-03 追加節與 `items/evidence-water-1103/`。
- 收尾：每次單跑 `ExitAPP`＋鎖釋放；`#DBG`、測試資料夾、測試截圖已清。
- 未完成：正式排程接線版 live 驗證（11-04 05:00 後）；`Break room not enter` 仍是獨立待辦。


## 2026-11-03：game-fix Break room not enter
- 以暫時腳本偵察（不動 GF2.py）：第 8 輪抓到 not enter，畫面為首頁、活動層鈕點了沒生效。`GF2.py` 新增 `LivingRoomEnter()` 並接進 `LivingRoom()`；單跑 16 輪皆一次進入，重試路徑未觸發。ExitAPP、鎖、測試資料夾、測試截圖皆已收。細節與不能說見 item 11-03 追加節與 `items/evidence-breakroom-1103/`。


## 2026-11-05：game-log-review GF2（11-04／11-05）
- 查 11-04、11-05 主 log／Detail log 與截圖；11-04 的 Detail log NAS 沒有，只用截圖。
- 記錄：領種植獎勵失敗（兩天截圖）、F3 對話框 wait-Failed（新）、21:25 灰屏 RebootRemote；寫入 3 個 item、`runtime/wait-click-fails.md`、STATE。證據複製到 `items/evidence-reward-1105/`。
- 未改程式碼。未完成：獎勵領取原因（需面板截圖）、F3 對話框成因、`LivingRoomEnter` 重試未驗證。
## 2026-11-05 下午：game-fix 澆水左下／右下
- 裁樣板 `1793600000002~6.png`，新增 `LivingRoomWaterNew2`（OpenPanel F2 重試、已澆水也進場景、領獎勵、邀請、跳過對話），單跑 4 次＋手動點跳過；接進 `LivingRoom()`（使用者同意）；`#TMP`／`#DBG`、測試截圖已清；dup-check 無重複。
- 未驗證：跳過對話的程式碼。副作用：邀請對話卡住導致單跑 14:30 `RebootRemote`（測試造成，已收尾、鎖已釋放）。
- 待記：BackTitle 在休息室鏡頭卡 ~14 分、ExitAPP 兩筆 wait-Failed（13:02:49、13:03:00）尚未寫進 `runtime/wait-click-fails.md`。

## 2026-11-06 log-review：澆水又失敗
- 查 11-06 GF2 log＋Detail 失敗截圖 `064755_1793420300003.p.png`：領獎勵後澆水場景已離開，澆灌／邀請都沒做，但 log 印 ok=True。
- 已寫進 `items/todo-livingroom-water-tab-template-1101.md`（11-06 節，含事實／不能說／待裁示）。
- 未做：沒改程式碼；成因未確認；待使用者裁示修法。

## 2026-11-06 game-fix：澆水失敗
- 快照 `D:\GameKnownGood\GF2\2026-11-06_0943`。單跑 4 輪（第 1 輪因 TMP 缺 BackTitle 沒進休息室），`#DBG` 截圖定位 ESC 退出澆水頁；再發現「一鍵領取」樣板誤匹配（score 0.84）。修 `_Reward` 的 ESC 判斷後 11:00 單跑澆灌 1/1。
- 收尾：`#DBG`／`#TMP` 全移除、dup-check 無重複、測試截圖已清（證據 6 張存 `items/evidence/`）、鎖已釋放、遊戲已 ExitAPP。
- 未完成：正式排程整段實測；`_Pour` 恆回 True 待裁示；「真的領到獎勵」路徑未走到；11-05 BackTitle／ExitAPP wait-Failed 紀錄仍待寫。

## 2026-11-06 game-fix（第二次）：`_Pour` 如實回報失敗
- 使用者裁示「改」；快照 1118；改 `LivingRoomWaterNew2._Pour`（pic_click 無結果→return False）；單跑 11:20～11:30 流程正常（already=True，澆灌分支未執行）；dup-check 無重複；#TMP 已拔；測試截圖已清；遊戲已 ExitAPP、鎖已釋放。
- 未驗證：return False 路徑（今日已澆水）。細節見 items/todo-livingroom-water-tab-template-1101.md。

## 2026-11-07 game-log-review：澆水（使用者回報「還是沒成功」）
- 查 11-07 主 log＋Detail log：`_Go` 失敗（`Go fail`），`_Pour` 未執行，`ok=False already=True`；Detail 無 06:17～06:22 截圖。結論只到「停在 Go 步驟」，成因未定。已寫進 item（事實／不能說／待裁示）。未動程式碼。
- 2026-11-07 補：使用者回報「進入休息室一次也失敗」→ 新 item `todo-livingroom-daily-enter-click-silent-skip-1107.md`（開頭每日任務列沒點到，靜默略過）。與澆水 `Go fail` 分開記錄。

## 2026-11-07 夜 game-fix 單跑（補截圖）
- 鎖被 PokeCard（15:06–19:39）、Nikke（19:40–22:41）輪流佔用，GF2 22:41 才取得；用排程器 18:38 啟動的那輪當單跑。
- 結果：水與每日任務「進去休息室一次」都成功，早上症狀未重現，成因未定；暫時碼與測試截圖已清；證據圖存 `items/evidence/`。
- 注意：#TMP 的 `exit(0)` 讓那輪沒寫 `GF2_End`，排程器 22:58 又觸發一輪（已載入舊碼，同樣在 LivingRoom 後結束）；暫時碼 23:0x 已移除，之後的排程輪為正式內容。

## 2026-11-08 `/game-log-review GF2`（00:2x）
- 目標：維護 GF2 點擊腳本，追蹤 log 失敗、查成因、決定修／接受／延後。
- 做了什麼：11-07 Start 4／End 2（22:41、22:58 為 #TMP exit(0) 輪，不寫 End）；23:18 正式輪 00:19 乾淨結束。3 筆 wait-Failed 都開了截圖：23:33:27／23:33:58 兩張休息室樣板＝走廊畫面、F3 沒開、無對話框（與 11-05 的對話框畫面不同）；00:12:01 領取全部＝每日訂單頁已是「已全部領取」。
- 產出：兩個 item 追加；證據圖 `items/evidence/2026-11-07_233327_1767585456836_corridor-no-dialog.png`；STATE 追加一列。
- 未完成：F3 沒開的成因（待裁示：失敗時留 CapturePic）；11-08 早上正式輪尚未觀察；備忘：另一個 hook 要求的 permission-lifecycle TODO 未處理。

## 2026-11-08 game-fix（領取全部 exists／F3 存證）
- 目標：落實使用者 11-08 裁示的兩項（領取全部先 exists 再點；F3 沒開才多拍一張）。
- 做了什麼：快照→兩處改動→暫時區塊單跑 `BackTitle/GetReward/ExitAPP`（第一次 `cmd` 找不到 `runsikulix.cmd` 未實跑，改 `.\runsikulix.cmd` 才跑）→拿掉 `#TMP`（grep 0）→刪單跑失敗截圖。
- 結果：流程與鎖正常；兩個新分支都沒被走到，未驗證。
- 未完成：觀察 11-08 早上正式輪；F3 存證要等下次 F3 沒開。

## 2026-11-08 早上正式輪 review
- 目標：驗證 11-08 game-fix 兩處改動在正式輪的表現。
- 做了什麼：讀 07:29～08:37 主 log、Detail log、`083242_1781015492220.p.png`；對照既有 item。
- 結果：乾淨結束；水成功；領取全部無 Failed 且 Complete 在；F3 無存證檔；`1781015492220.png` Failed 為既有條目。分支是否被走到無 log 證據。
- 未完成：再觀察 1～2 輪；每日列「進去休息室一次」本次未逐列核對。

## 2026-11-08 game-fix（下一個鈕 exists）
- 目標：處理 `1781015492220.png` 反覆 wait-Failed。使用者先選「重抓圖」，核對樣板後發現該圖是「下一個」不是「開啟」，再裁示改成先 `exists` 再點。
- 做了什麼：快照→改一處→暫時區塊單跑→拿掉 `#TMP`→刪測試截圖→寫回。
- 結果：流程與鎖正常；新分支未被走到，未驗證。
- 未完成：等下一個出現補給包視窗的正式輪。

## 2026-11-09 game-fix（休息室點擊存證）
- 目標：「進入休息室一次」log 顯示點了但沒完成，缺畫面證據。使用者選「點完多拍一張」。
- 做了什麼：快照→加 CapturePic→暫時區塊單跑→發現檔名被截成 22 字元→改短標籤→拿掉 `#TMP`→證據存 `items/evidence-livingroom-1109/`、刪測試截圖→寫回。
- 結果：流程與鎖正常；存證畫面仍在任務列表，原因未明；不說已修復。
- 未完成：下一輪正式輪看 `_LRDailyClicked`；另見 `1793420300001.png` Failed 尚無 item。

## 2026-11-09 逐條裁示後處理
- 做了什麼：快照 `2026-11-09_1216`→改三處（見 STATE）→F7 結案→永無島記錄→F2 skill promote 被 registry 擋。
- 未完成：單跑驗證（等鎖）；確認 GF2.py 無 `#TMP`；F2 skill 補 frontmatter＋改處置。

## 2026-11-09 `/game-fix --all`（第二輪）
- 做了什麼：F2 技能搬入 skills/ 並補 frontmatter（promote 完成）；F7 舊圖封存 NAS；10-27 晚班翻 log（無畫面證據，無結論）；F6/F10/F11 標「無再現，封存」。
- 改程式（皆未 live 驗證）：`DispatchDialogLoop` 加「獎勵畫面無對話框」分支；`MissionPVPEnter` 加新週期遮罩點掉（新圖 `gf2-pvp-newcycle-continue.png`）。
- 受阻：17:19 鎖由 PokeCard 持有，Ankulua、NikkeSimRoomNewTest 排隊中，不動他人行程，單跑驗證與 `PeakWeeklyNew` 延後。
- 未完成：單跑驗證全部未驗證改動；`PeakWeeklyNew`；各步驟收尾（6A、清測試碼／截圖）。

## 2026-11-09 23:00 單跑驗證（game-fix --all）
- 跑法：暫時區塊 LivingRoom→BossWeekly→PeakWeeklyNew→Market→GetReward→ExitAPP；23:00:34 鎖建立、23:31:16 刪除、exit 0，有 ExitAPP_Start。
- 結果：派遣一般對話框流程領取成功（新增「獎勵畫面無對話框」分支這次沒被走到，未驗證）；`_LRDailyClicked` 顯示休息室 1/1；BossWeekly 畫面為已完成全部挑戰；PeakWeekly 本輪 skip；Market 無免費項目、Failed 兩筆 `P(1753839451945.png`（未查）；GetReward 的 `1755244030359.png` 再次 Failed（既有 open 項，個人資訊頁）。
- 收尾：`#TMP` 全拔（grep 0）；6A 無本次新增重複；12 張測試截圖封存 NAS（MANIFEST）；BossWeekly 存證 CapturePic 移除。
- 未驗證：PVP 新週期遮罩、派遣無對話框分支、`_WaterGoFail`、`_EnterGameNoIcon`。

## 2026-11-10 `/game-fix --all`（第三輪）
- 盤點：11-10 尚無新正式輪 log、鎖檔不在、無 java -r；各 item 均為已處理／封存或等正式輪證據（PVP 新週期遮罩、dispatch 無對話框分支、_WaterGoFail、_EnterGameNoIcon、PeakWeeklyNew 與舊流程耗時對照）。
- 新查：11-09 Market `P(1753839451945.png` Failed×2＝畫面無免費項目（已開圖），併入 todo-market-weekfree-mon-thu-reset-logic-unknown.md，無需修。
- 未動程式碼、未實跑。

## 2026-11-10 `/game-log-review GF2`（11-10 正式輪）
- 目標：維護 GF2.py、追蹤 log 失敗、查因、決定 fix/accept/defer。
- 11-10 Start/End 1/1（06:15:52→07:19:07；Start 前等 Semaphore 約 72 分鐘，05:03→06:15，屬排程器／他腳本持鎖，非 GF2 問題）；0 Exception；鎖檔 07:19:07 釋放。
- 流程：LivingRoom 派遣 OpenDialog×3 領取正常、`Reward claimed`、水 `ok=True already=False`、`Invite pick screen not open`（既有略過）；Guild／LimitEvent 正常；BossWeekly `NoClaimButton`（已領完常態）；PVP 3 場成功、`Already complete`，未出現新週期遮罩分支；PeakWeekly_skip；Market Week free 無免費、Daily free 找到；GetRewardFar `1755575009965.png` ×11 Failed→force break（畫面＝遠航巡錄已全領，併入 todo-getreward-voyage-enterpage-force-break-1007.md）；`1755244030359.png` ×1 Failed（既有開放項）；`GetSpeEnergy not found`；ExitAPP 乾淨。
- 未驗證分支仍未觸發：PVP 新週期遮罩、派遣無對話框、_WaterGoFail、_EnterGameNoIcon。
- 另：NIKKE session 通知 `utility.py RebootRemoteByChrome` 只改 log 文字（step4/5 都成功才印 `EnterGame RebootRemote`，否則印 `step not confirmed`），本專案未 grep 該行，無需調整。

## 2026-11-11 `/game-log-review GF2`（11-10 晚上輪＋11-11 早上輪）
- 目標：維護 GF2.py、追蹤 log 失敗、查因、決定 fix/accept/defer。未改程式碼。
- 11-10 晚上輪：PeakWeekly 第二次 `PeakWeeklyEnter` 的 `BackTitle()` 停住約 15 分→RebootRemote→skip（23:42:23→00:07:21）。23:58 截圖＝新週期開啟覆蓋層，與 10-13 同；10-27 同形停頓畫面是重連失敗對話框，分開記。
- 11-11 早上輪：邀請確認鈕樣板 `1793600000005` 離線 Finder 比對失敗截圖 0.356（`…004` 為 1.000）；F3 沒開畫面為植物頁；Voyage ×11 force break 再現。
- 證據複製到 items/evidence/（4 張）：2026-11-10_235800_RebootRemoteByC_newcycle-overlay、2026-11-11_061248_1793600000005_invite-pick-confirm-visible、2026-11-11_061321_LivingRoomF3NotOpen_plant-page、2026-10-27_230145_RebootRemoteByC_reconnect-failed-dialog。
- 追加 item：peakweekly-new-cycle-overlay-reconnect-loop-1013、livingroom-water-tab-template-1101、livingroom-f3-leave-activity-dialog-1105、getreward-voyage-enterpage-force-break-1007。
- 待裁示：重裁確認鈕樣板；PeakWeekly 覆蓋層處理方式；Voyage 已全領正常出口。

## 2026-11-11 `/game-fix 澆水失敗`
- 做了什麼：確認鈕樣板重截（`1793600000007.png`），`_Invite()` 換用；離線 Finder 驗證 0.99999 對 0.356。
- 未完成：實機驗證（鎖被 PokeCard／Ankulua 佔用，且需邀請鈕可用）；F3 植物頁問題待下輪觀察。

## 2026-11-11 下午 — game-fix 進入休息室一次
- 使用者裁示：多等 8 秒再拍。改 `LivingRoom()` 加 sleep(8)+`_LRDaily8s`；13:38 單跑；結果見 item 11-11 game-fix 結果。ExitAPP/鎖/截圖封存完成。未宣稱已修復。

## 2026-11-11 下午 — /game-log-review GF2
- 14:31 正式輪 Start/End 1/1。休息室每日列領取成功（143501/143510 截圖）；`Break room enter retry 1` 首見；Voyage force break 今日第二次；Neverland SpecialSupply ×1 Failed（既有 item）。已追加 5 個 item 的 11-11 下午節，STATE 加列。

## 2026-11-12 `/game-fix --all GF2` 階段 C（第一段）
- 目標／做了什麼：(1) 新增 `GetRewardFarNew()`（迴圈條件相似度 0.88，修「已全領仍誤中沿途行動頁籤」造成的 force break ×11），單跑 01:07～01:13 成功但今天無可領項目，新迴圈未被執行，**未接主流程**，item 標等驗證。(2) `PeakWeekly()` → `PeakWeeklyNew()` 接進主流程最終 try（使用者 11-11 裁示；舊版保留），尚未實跑驗證。(3) 13 個 item 改名 `done-`（STATE.md 與互相連結已更新），專屬證據 `evidence-f7-old-captures` 封存到 `\192.168.14.14\OldData\game-fix\gf2\2026-11-12\`（2 檔 24593 bytes，驗證後才刪本機，含 MANIFEST）。(4) known-good 快照 `D:\GameKnownGood\GF2\2026-11-11_1735`。
- 未完成：MarketEnterFreeNew、派遣「領取畫面先領」、wait-click 7 處盤點、MissionPVP 連續進場對照、sec0 結案註記。

### 2026-11-12 階段 C（第二段）
- 結案 `done-sec0-exist-audit-pointer`（預防性觀察）；MissionPVP 第二位 11-11 06:33 正式排程已見 `pick slot x=570` 成功（補記）；背靠背 `MissionPVPEnter()` 仍在 911/915，等裁示。
- wait-click 唯讀盤點：Guild FinishBattle、LivingRoom 收過剩點數 12 天 0 次；SpecialEnter1（`1753840575956`）與 GetReward 每日（`1754359655007`）仍發生；ExitAPP 偶發。
- `MarketEnterFreeNew` 單跑：捲到底見「週週樂補給箱 已售罄」排在最末，印證領過換位置；未領路徑未驗證，未接主流程。測試碼已拔、截圖已封存。
- 開跑前遇 Nikke 持鎖，單跑自動排隊於 01:35 取得鎖，未碰他人行程。

### 2026-11-12 /game-log-review GF2
- 範圍：11-11 晚輪（18:44→19:40）、11-12 早輪（06:26→07:28）主 log＋`game-log-query` summary/hotspots（`-Project GF2 -Days 2`）。皆 Start/End 1/1、無 Exception/RebootRemote。
- 追加到 item：peakweekly-new-cycle（PeakWeeklyNew 首兩輪 skip）、getreward-voyage（force break 未重現）、market-weekfree（舊版仍 No free items）、getreward-daily-claimall、wait-click-fail-reduction-pointer（SpecialEnter1 11-11 晚仍發生、11-12 未）。STATE.md 表格加一列。
- 開兩張截圖（`152146_1755575009965.p.png` 遠航頁；`072428_1755244030359.p.png` 個人資訊頁灰鈕）核對。
- 待裁示：無新增（所有追加節的 `待裁示` 皆為「無」）；未動程式碼。

### 2026-11-12 /game-fix --all GF2：澆水左下角「可領取的獎勵」
- 目標：維護 GF2 點擊腳本，查 fail／異常並決定修、接受或延後。本項對應使用者回報「澆水左下角當前存在可領取的獎勵沒有完成」。
- 做了：known-good 快照 `D:\GameKnownGood\GF2\2026-11-12_1206`；`_Reward()` 暫加 4 行 `#DBG` 截圖與 `#TMP` 單跑；鎖被 PokeCard 持有約 3 小時，排隊後單跑兩次（13:45、14:00）。
- 結果：#1 領取成功（7/7 打勾）；#2 左下角變「再澆灌18天可領取」。使用者那次症狀未重現。
- 收尾：`#DBG`／`#TMP` 全拔（殘留 0，與快照逐行一致）；10 張截圖封存到 OldData `game-fix\gf2\2026-11-12\Detail\`。ExitAPP 正常、鎖已釋放。
- 未做／未結：沒有程式改動，所以不是「已修復」，只是「實測正常、症狀未重現」。`--all` 其餘項目（派遣領取畫面先領、PeakWeekly 停頓截圖、MarketEnterFreeNew／GetRewardFarNew／PeakWeeklyNew 正向路徑驗證、MissionPVP 連續進入）尚未處理。

### 2026-11-13 /game-log-review GF2（11-12 晚輪＋11-13 早輪）
- 目標：維護 GF2 點擊腳本，追蹤 log 的 fail／異常，逐項查成因後決定修、接受或延後。
- 做了：summary／list-runs／hotspots；11-12 20:07:28 無 End 的 run 對照排程器 log（20:30:31 Stop-GameScripts）；Voyage 與 `1755244030359` 各開截圖核對（頭／尾兩張）。
- 結果：11-13 早輪 Start/End 1/1、Exception 0；Voyage force break 重現（畫面為已全領的遠航頁）；`1755244030359` 無物可領畫面。20:07 那輪是托盤 Stop 終止。已追加 voyage、claimall 兩個 item 與 STATE 列。
- 未做／未結：沒動程式碼；20:33～22:48 是誰佔鎖未驗證；各項待裁示皆為「無」。
### 2026-11-13 /game-fix --all GF2：澆水又失敗（Phase C，item `todo-livingroom-water-tab-template-1101`）
- 目標：查今天 06:45 澆水失敗與「為什麼這麼不穩定」。
- 做了：known-good 快照 `D:\GameKnownGood\GF2\2026-11-13_1053`；`_Pour` 加 `#DBG` 疊拍；單跑（等 PokeCard 長跑釋放鎖後 15:44 取得；第一次因 `#TMP` 缺 `EnterGame()` 停在本機桌面，補上後重跑）；對照 6 張截圖。
- 結果：現行程式從乾淨起點澆水成功（0/1 → 黑畫面 → 獲得道具 → 1/1、再澆灌7天→6天）；使用者的 06:45 失敗未重現，成因未證明（該輪無截圖、缺 `Invite` log 行、25 秒空檔）。
- 收尾：鎖已釋放、ExitAPP 無 Fail；GF2.py 還原成快照版（殘留 0）；7 張測試截圖封存到 OldData `game-fix\gf2\2026-11-13\`，6 張證據副本留 `items/evidence-water-1113/`。
- 未做／未結：沒有程式改動，不是「已修復」。待裁示：是否讓正式流程驗證澆灌結果／留澆灌後截圖。`--all` 其餘項目（派遣領取畫面先領、PeakWeekly 停頓截圖、MarketEnterFreeNew／GetRewardFarNew／PeakWeeklyNew 正向驗證、SpecialEnter1、MissionPVP 連續進入）仍未處理。

## 2026-11-13 LivingRoomWaterNew3 實作（/game-fix --all，依裁示「加驗證＋重試」）
- 新函式 `LivingRoomWaterNew3`（GF2.py，緊接 LivingRoomWaterNew2 後；**未接進 LivingRoom()**，接入需使用者許可；New2 未動）。
- 做法：`_Pour` 最多 5 輪「點澆灌 → 驗證 → 沒過就重澆」；每輪驗證留截圖 `_WaterVerifyOk`／`_WaterVerifyNotYet`。5 輪都沒過回 False（log `WaterNew3_Result ok=False`）。
- 驗證方式更正：原案「重開栽培面板看紅條消失」**行不通**——澆水場景裡 F2 不開面板（run1 五輪都 `verify panel not open`，截圖 175300_WaterVerifyNoPa.png 顯示場景右下已是 1/1）。改偵測場景右下澆灌次數 `gf2-water-count-done.png`（「1/1」，50x32，自 175300 截圖裁出；與 0/1 舊證據圖平均色差 1.4 vs ~20，similar 0.92）。
- live 結果（run2，18:05~18:12）：`Water verified try 1`、`WaterNew3_Result ok=True already=True`、ExitAPP、鎖釋放。證據：evidence-water-1113/181007_WaterVerifyOk.png。
- **未驗證**：重澆路徑（驗證失敗→再澆）今天水已澆過，測不到；需明天 05:00 後實跑，或等 06:45 排程接入後觀察。故不寫「已修復」。
- 規則10：重試 5 輪有終點；仍失敗時該函式最多多佔鎖約 5×(10s 找鈕＋~10s 驗證＋GetRewardClick≈14s)≈3 分鐘，之後回 False，主流程繼續（休息室後段不被擋，但該日水沒澆成會在 log 看到 ok=False）。
- 6A：僅與 LivingRoomWaterNew2 重複 63 行（新舊並存，取代後消失），未抽取。
- 收尾：#TMP 已拔、GF2.py 與快照差異僅新增函式；6 張測試截圖封存 OldData（留 2 張證據）；GF2.py 中途曾被還原成帶測試碼版本（原因不明，疑 Dropbox 同步／舊檔覆蓋），已用快照還原。

## 2026-11-15 派遣「看到哪個畫面就處理哪個」實作
- 快照 2026-11-14_2145；改 LivingRoom() 派遣里程碑迴圈：開對話框前先領擋住的領取畫面、失敗同里程碑重試 3 次（規則 10）。
- 11-15 06:38 排程實跑正常路徑通過；週重置領取畫面路徑與重試行待 11-16 後 log 驗證，未標已修復。
- 另觀察：11-15 07:25 GetRewardFar `1755575009965.png` Failed ×11 後 force break，另案。

## 2026-11-15 使用者回報「實兵演練跟休息室都失敗」查證
- 休息室：06:35:54 該列被點到，但 `063554_LRDailyClicked.png`／`063603_LRDaily8s.png`（點後約 10 秒）都停在每日清單、0/1，沒轉場；水段另外進休息室也沒讓該列計入。已追加到 todo-livingroom-daily-enter-click-silent-skip-1107。
- 實兵演練：log 07:00–07:10 三場勝利＋領獎、使用者畫面該列 ✓，查不到失敗，已向使用者詢問所指為何。

## 2026-11-15 休息室每日進入：加驗證＋重點實作
- 依使用者裁示改 `LivingRoom()`（最多 3 次點擊＋轉場驗證），快照 2026-11-15_0923；單跑 09:25–09:38 第 1 次點擊即成功（`092951_LRDaily8s.png` 進入休息室），重試分支未觸發；ExitAPP、鎖釋放、`#TMP` 已移除。細節見 items/todo-livingroom-daily-enter-click-silent-skip-1107.md。未宣稱已修復，待排程實跑出現重試 log 才能確認。

## 2026-11-15 game-fix --all：GetRewardFarNew 單跑
- 快照 2026-11-15_1141；單跑 11:41–11:48，沒有可領項目、新迴圈未被走到，`#TMP` 已拔、ExitAPP／鎖正常。未接主流程、未宣稱已修。見 items/todo-getreward-voyage-enterpage-force-break-1007.md。

## 2026-11-15 澆水：可收穫狀態（LivingRoomWaterNew4）
- 做了：看 06:43/09:35 截圖→確認植物可收穫（新狀態）；使用者裁示「只略過並記 log」；新建 LivingRoomWaterNew4＋樣板 gf2-water-harvest-ready.png；離線比對＋live 單跑正常路徑成功；使用者裁示換進主流程，已接入 LivingRoom()。
- 產出：item 追加；測試檔封存 OldData。未完成：可收穫路徑 live 驗證（等排程）。

## 2026-11-15 情報購買每日（game-fix --all GF2）
- 目標：讓每日「情報購買」0/1→1/1。做了什麼：單跑探測 前往對話框(確認無效)、易物所→靜浪寶匣買第一項(成功購買，但每日仍 0/1)。產出：item todo-market-infobuy-daily-quest-1115.md 實測結果段；未新增函式、未接主流程。未完成：不知正確達成步驟，待使用者裁示。

## 2026-11-15 夜 活動幣每日花光
- 新增 EventCoinSpendNew，單跑 live 成功（purchases=4，兩間商店幣花到低於單價），已接 LimitEvent() 之後；6A 無重複；測試碼/截圖已清並封存。詳 items/todo-event-coin-daily-spend-1115.md。尚待排程日 log 驗證。

## 2026-11-15 深夜 --all 收尾（本輪）
- 完成：澆水 New4 已接（收成路徑待排程日驗證）、活動幣每日花光已接 LimitEvent 後（單跑 live 成功）。情報購買：使用者不處理，已標記。20:54 排程 GF2 正常跑完（21:50 GF2_End）；21:16 LimitEvent 活動連點 4 張圖 Failed（1753840552895/575956/599708），另記入 todo-f3-special-event-dates 待查。
- 待排程日 log 驗證：澆水收成、派遣領取畫面（週一 11-16）、休息室重試、EventCoinSpend 主流程首跑；GetRewardFarNew 未接；MissionPVP 連按待使用者裁示。

## 2026-11-16 新增長期 item
- 依使用者要求建立 items/todo-longterm-speedup-total-runtime.md（長期、不輕易完成、逐輪改進、目標縮短 GF2 從開始到結束的總耗時）；尚未做第 0 輪量測。

## 2026-11-16 `/game-fix --all gf2`
- 階段 A 盤點 21 條、階段 B 裁示（遠航換進主流程／MissionPVP 做新函式／個人資訊頁領取改看到才點）已寫回各 item。使用者追問收尾流程 → game-fix 新增規則 11＋步驟 11（晉升收尾）、STATE.md 建「晉升追蹤」表。
- 階段 C 改 GF2.py（快照 2026-11-16_1830）：①`GetRewardFarNew` 接入、②`1755244030359` 改 exist、③新增 `MissionPVPTailNew`（未接入）、④daily-enter／dispatch 的跳過式出口改成升級重試。Jython compile 通過；遠端機鎖被他人佔用，**全部未 live 驗證**，等排程輪。

## 2026-11-17 01:40 --all 複查（無新證據）
- 11-17 排程輪尚未跑（遊戲日 05:00 換日；本機 0AutoLog 只有 GF2_2026-11-16_Log.txt，已於 11-16 盤點）。鎖檔不存在、java 0。
- 11-16 的程式改動（LivingRoom 每日進入／派遣 4 輪含重開、GetRewardFarNew、1755244030359 看到才點、MissionPVPTailNew 未接入）依使用者 Q1 裁示由下一輪排程驗證，本輪不另行單跑。
- 晉升追蹤計數維持不變（WaterNew4=1、EventCoinSpendNew=1、PeakWeeklyNew=0、GetRewardFarNew=0）。
- hook 要求的 permission-lifecycle 稽核待辦已存在於 asset-maintain/backup-maintain/items（11-16 建立），追加 11-17 註記；pending-audit.json 已刪除。

## 2026-11-17 02:53 --all：MissionPVPTailNew 單跑與接入
- known-good 沿用 2026-11-16_1830（現行 GF2.py 與其雜湊不同＝含 11-16 未驗證改動，不重拍以免誤標）。
- 第一次單跑 `runsikulix.cmd` 因 cmd 路徑未加 `.\` 沒啟動（無鎖、無 java）；改 `.\runsikulix.cmd` 後成功。
- 單跑 log 見 items/todo-runtime-efficiency-redundant-navigation.md 2026-11-17 節。已以旗標接入 MissionPVP 檔尾，登記晉升追蹤。其餘 11-16 改動（LivingRoom 每日進入／派遣、GetRewardFarNew、1755244030359 先看再點）仍待排程輪 live 驗證。

## 2026-11-17 10:30 /game-log-review GF2（11-17 排程輪）
- 目標：維護 GF2.py，追蹤 fail／異常，決定 fix／accept／defer。
- 11-17 輪：06:27 Start → 07:29 End，62 分鐘；Start1／End1、Exception 0、Failed 0、RebootRemote 0。對照 11-16 早班（06:23 起、07:40 止，Failed 12：`1755575009965`×11＋`1755244030359`×1）。
- 11-16 改動 live 結果：LivingRoom `Daily enter left list round 1 try 1` 一次過；`GetRewardFarNew loop hits=0` 且無 wait-Failed；`1755244030359` 未再 Failed；`MissionPVPTailNew` 走到 `PVP get reward`→skip 分支；WaterNew4 ok；EventCoinSpend purchases=2。
- 晉升追蹤更新：WaterNew4=2、EventCoinSpendNew=2、GetRewardFarNew=1、MissionPVPTailNew=1、PeakWeeklyNew=0（11-17 仍只走 skip，新週期 11-24）。
- 不能說：GetRewardFarNew 是否真的領到獎只有 log 序列證據；PeakWeekly 領取分支未驗。
- 待裁示：無。

## 2026-11-17 11:05 --all 盤點（11-17 排程輪證據已入）
- 狀態：鎖不在、java 0；11-17 輪乾淨（Failed 0／Reboot 0／62 分鐘）。
- 階段 B：無待裁示題目（既有裁示仍有效；接入授權已於 11-17 移除）。階段 C：無可處理項目，未動程式碼。
- ⑤ 條件客觀上做不到：`MarketEnterFreeNew`（需「本週尚未領」那天才走得到未領路徑；11-17 週免費已領）→ 等該日單跑，驗證成功即依規則 6 直接接入並登記追蹤。
- 觀察中（等排程輪累積）：WaterNew4=2／EventCoinSpendNew=2（再 1 天達標）、GetRewardFarNew=1、MissionPVPTailNew=1、PeakWeeklyNew=0（11-24）。
- 長期項 todo-longterm-speedup-total-runtime 維持開啟（使用者未說結案）。

## 2026-11-17 `/game-log-review GF2`（使用者回報公會每日要務沒完成）
- 目標：追蹤 fail／異常，決定修／接受／延後。
- 查證：11-17 06:40:46 Guild 段 56 秒，無 `finished already`、無 `Wait mission complete`；對照 `FinishBattle` 的 `NoEnter` 靜默出口，序列相符但無畫面證據。11-10～11-16 對照皆正常。
- 產出：新 item `items/todo-guild-daily-mission-noenter-silent-skip-1117.md`（事實／不能說／規則 10 對照／待裁示）。未動程式碼。
- 未完成：今晚輪 Guild 是否補打待看；是否加留證截圖待裁示。

## 2026-11-17 12:15 /game-fix --all（GuildNew 收尾）
- GuildNew 依裁示改無上限重試＋15 分鐘重開機升級；單跑 12:10 自然走到 NoEnter retry 1 → 重進後正常結束，ExitAPP 與鎖釋放正常；#TMP 已拔、編譯 OK。
- NoEnter 畫面＝班組領取記錄頁；截圖存 items/evidence，Detail 原檔封存 OldData/game-fix/gf2/2026-11-17。
- 單跑期間 OpenRemote 連續 wait fail 約 8 分鐘（11:58–12:07），與本次改動無關，未介入。

## 2026-11-17 18:20 /game-fix --all gf2（盤點）
- 判準已改為連續 5 個排程日（使用者裁示）；追蹤表計數未變：LivingRoomWaterNew4 2/5、EventCoinSpendNew 2/5、GetRewardFarNew 1/5、MissionPVPTailNew 1/5、GuildNew 0/5、PeakWeeklyNew 0（11-24 新週期）。
- 11-17 log 12:15 後無新輪（單跑後最後一行為鎖釋放）；Exception 0、RebootRemote 0。
- 無未裁示的新 item（f3 的舊待裁示 11-09 已處理）。階段 B/C 無可動作項目，皆等自然事件／排程輪。

## 2026-11-18 /game-log-review GF2
- 範圍：11-17 晚輪（18:44–20:02）＋11-18 早輪（06:33–07:43）。Exception 0；RebootRemote 1（11-17 18:50:41，LivingRoom 觸發）。
- GuildNew：三次自然 NoEnter retry 1 皆復原；3 張 NoEnter 截圖一致停在「班組領取記錄」頁（假設未證實）。已追加 item。
- LivingRoom 每日進休息室：11-17 晚 4 輪＋RebootRemote 約 17 分鐘；19:01 截圖顯示該指標已 1/1 完成；11-18 早輪一次成功。已追加 item，待取得樣板在完成態的比對證據才能改。
- 晉升追蹤：WaterNew4 3/5、EventCoinSpendNew 3/5、MissionPVPTailNew 2/5、GuildNew 2/5、GetRewardFarNew 1/5（遠航區段兩輪未走到，不加計）、PeakWeeklyNew 0（11-24）。
- 未動程式碼；無新增待裁示（LivingRoom 的候選已寫進 item，待證據）。

## 2026-11-18 /game-fix --all gf2（LivingRoom 已完成狀態）
- 做了：LivingRoomNew（勾勾判斷＋滾輪後 sleep(2)）；單跑三次，第三次已完成路徑 live 通過；接入主流程；晉升追蹤登記 0/5。詳見 items/todo-livingroom-daily-enter-click-silent-skip-1107.md。
- 副作用：單跑 1 觸發一次 RebootRemote（已收）。
- 未完成：未完成路徑新版待排程早輪驗證；其他 item 依盤點等自然事件／無待裁示。

## 2026-11-19 澆水失敗調查
- 原因：邀請成功後的劇情跳過鈕樣板 …006 對該背景僅 0.66，沒點跳過、劇情蓋住澆灌鈕。修：New4 `_Invite` 改用 `gf2-story-skip.png`（離線 0.9999）。live 未驗，待排程輪遇到邀請劇情。晉升計數 LivingRoomWaterNew4 歸零。Break room timeout／06:54 RebootRemote 另案未查。

## 2026-11-20 伊利昂之圍活動更新
- 使用者要求：現打上篇物資、下篇開放後改打下篇。偵察＋抓 5 張樣板，GF2.py 設定 slot1=上篇（到 12/17）、slot2=下篇（12/18 起，目前 `SpecialEnter2_run=False`）。
- live 單跑 LimitEvent 兩次皆無 Failed；物資段耗時 ~97 秒為間接證據，未有進關截圖，不下「已修復」結論。
- 測試資料夾／截圖封存 OldData 2026-11-20；`#TMP/#DBG` 0 筆；鎖已釋放。
- 詳見 items/todo-f3-iliad-event-1120.md。未完成：下篇樣板（12/17 後）、活動硬幣商店是否適用。

## 2026-11-20 /game-log-review GF2
- 範圍：11-19 遊戲日兩輪（06:06–08:14、01:56–02:48）＋11-20 排程輪（05:57–07:04）。Exception 0；RebootRemote 僅 11-19 早輪既有 2 次（已另案）；11-20 輪 0 Failed。
- 新活動物資：11-20 排程輪 LimitEvent 物資段 89 秒、EventCoinSpend 買到 2 筆，間接證據一致；仍無進關畫面。
- 晉升追蹤：EventCoinSpendNew 5 候選、GuildNew 5 候選、MissionPVPTailNew 4、LivingRoomNew 1（未完成路徑首次排程輪走到）、WaterNew4 不計（邀請劇情路徑未走到）。已達標者留到收尾詢問。
- 新事實：11-19 02:13:55 `1753840012312.png` 單次 Failed（記於 todo-f3-iliad-event-1120）。

## 2026-11-20 晉升收尾 Guild / EventCoinSpend
- 目標：GuildNew、EventCoinSpendNew 晉升（舊版移除封存、去 New 後綴）。
- 做了：GF2.py 移除舊 Guild、GuildNew→Guild、EventCoinSpendNew→EventCoinSpend；compile OK；GF2Test 單跑兩函式成功（無 Failed/Exception）；測試資料夾與 log 封存 OldData（MANIFEST 已記）。
- 未完成：下篇（~12/17）物資範本待開放後擷取；story-skip 圖 0.75 待下次 Invite 實測；11-19 Break room timeout／RebootRemote 另查。


## 2026-11-20 /game-fix --all gf2（階段 A、B、C 前段）
- 盤點 21 個 todo：2 個類①改 done-（missionpvp-ocs-scan-second-slot、wait-click-fail-reduction-pointer，使用者答「依照 /game-fix 規範處理」）；情報購買不處理、longterm-speedup 不結案；其餘等事件／晉升追蹤中。
- 11-19 Break room timeout／RebootRemote 查證：劇情未跳過造成，已記進 water-tab 與 break-room 兩 item；無新程式改動。

- 收尾裁示：休息室 15 分鐘逾時不改（等 gf2-story-skip 驗證）。本輪 --all 結束；無程式改動。


## 2026-11-20 晚 `/game-log-review GF2`
- 目標：追蹤 GF2.py log 的 fail／異常。本輪看 18:48:27→19:40:17 晚輪（早輪已記）。
- 結果：乾淨 2／2、Failed 0、Exception 0、RebootRemote 0；無新症狀、無新 item、無待裁示。
- 晉升追蹤：同遊戲日不重複計；LivingRoomWaterNew4 邀請劇情路徑、PeakWeeklyNew 領取／新週期分支（11-24 才驗得到）、gf2-story-skip 仍待自然事件。
- 未完成：下篇（~12/17）物資換圖，等使用者叫。

## 2026-11-20 晚 /game-fix --all gf2（第二輪，差異盤點）
- 與當天上午 --all 相比：新資料只有 18:48→19:40 晚輪（Failed 0、Exception 0、RebootRemote 0）；items/ 19 個 todo 無新增、無新「待裁示」；晉升表無達標者（同遊戲日不重複計）。
- 結果：沒有可修項目（皆等自然事件：邀請劇情、11-24 新週期、~12/17 下篇）；不動程式、不跑遠端機、無新封存、無題目要問。

## 2026-11-21 `/game-log-review gf2`（使用者：今天跑快兩小時）
- 目標：追蹤 GF2.py 的 fail／異常；查 11-21 早輪為何比 11-20 長。
- 結果：多出約 47 分全在 Guild（07:10 戰鬥部署畫面 → `NoEnter` → `BackTitle()` 離不開 → 15 分鐘逾時重開機 ×2）。其餘功能耗時同 11-20。PokeCard 佔鎖 00:28→06:47 使 GF2 06:48 才 Start（不計入）。
- 記錄：新 item `todo-guild-noenter-backtitle-stuck-deploy-screen-1121.md`（待裁示 A/B/C）；STATE 加 11-21 列；11-19 02:13:55 單次 Failed 看了截圖，原因未定，不另開 item。
- 自我檢討（使用者問交棒是否合理）：`MarketEnterFreeNew` 接入與 live 驗證、11-19 Failed 查看、12/17 下篇提醒都是我的事，不該丟給使用者；休息室 15 分鐘逾時已由規則 10 定案；只有「可否改共用 FinishBattle／BackTitle」是使用者的決定。
- 未完成：`MarketEnterFreeNew` 需無鎖時段 live 跑（Nikke 目前佔鎖）；下篇 ~12/17 換圖提醒。

## 2026-11-21 晚 `/game-log-review gf2`
- 目標：追蹤 GF2.py log 的 fail／異常；順便看診斷截圖有沒有產生。
- 結果：晚輪 18:41:02→19:30:58（約 50 分）Start/End 1/1、Exception 0、RebootRemote 0、Failed 0；Guild `finished already`（不經 NoEnter）、EventCoinSpend purchases=0、PeakWeekly `skip` 約 3 分、Market 無免費。全日 2/2 乾淨。
- 診斷截圖：`_BackTitleStuck2min`／`_BackTitleBeforeReboot` 都沒產生（晚輪沒卡），符合預期；Guild 卡住事件仍只有早輪一次，證據仍待下次。
- 無新症狀、無新 item、無新待裁示（Guild 卡住 item 的 A/B/C 維持未裁示，等診斷截圖）。

## 2026-11-21 更正：長期加速 item 的字面與漏做
- 11-20 兩輪 `/game-fix --all` 都沒推進 `todo-longterm-speedup-total-runtime`（第 0 輪量測仍空白）：我把「不結案」讀成「這輪不用動」，並在晚輪寫「皆等自然事件」，但第 0 輪只讀 log，不需等任何事件。
- 已改字面為「永遠持續改進；每次 --all／log-review 都必須推進一輪，沒推進就是漏做」，GF2、Nikke（item＋STATE）、PokeCard（item＋STATE）三個專案的同類 item 一併改。ankulua-gf 沒有同類加速 item，未新增。

## 2026-11-21 /game-fix --all GF2
- 目標：19 個 todo item 全數盤點，長期加速 item 推進一輪。
- 做了：各 item 追加 11-20／11-21 log 證據（皆無新再現；Guild NoEnter 仍待證據，A/B/C 未裁示）；加速 item 第 0 輪基線（44 輪區段表，證據在 items/evidence-total-runtime-baseline-20261121/）＋ 第 1 輪目標選定 MarketListBuy 重複進出（六次約 6 分／輪）；快照 2026-11-21_2318；新增 MarketListBuyAllNew()。
- 未完成：MarketListBuyAllNew 未實跑（鎖被占）；#DBG 截圖仍在 BackTitle()；MarketEnterFreeNew、gf2-story-skip.png、11-24 PeakWeekly 皆等事件／鎖。
- 本輪沒有使用者裁示「本輪不動」的 item。

## 2026-11-22 `/game-log-review gf2`
- 目標：維護 GF2 點擊腳本、追蹤 log 異常；本次起因＝使用者回報「連遊戲都進不去」。
- 做了：查 11-21／11-22 log、排程器 log、行程與鎖；新增 item [[todo-entergame-startgame-click-loop-launcher-stuck-1122]]（08:15:10 輪 `StartGame` 連點 101 次約 16 分鐘，使用者手動重開啟動器後才 `InGame`）；`wait-click-fails.md` 追加 11-22 節；STATE 加一列。
- 裁示：使用者選「拍照＋自動重開啟動器」，已記入 item；尚未動 `GF2.py`，下一步走 `/game-fix gf2`。
- 事實：11-22 無完整排程輪（檔尾切 `TestMarketAllNew`，11 輪單跑，唯一 wait-Failed＝ExitAPP 階段已知項）；少前1（Ankulua）`GFExitGame` 截圖 11-21 08:32 起每約 8 分鐘一張未中斷，非本專案，未查。
- 未完成：成因（啟動器為何卡）無畫面證據；`PROCESS_LOG` 之外無其他待補。

## 2026-11-22 `/game-fix --all gf2`
- 目標：維護 GF2 點擊腳本、追蹤 log 異常；本輪前提＝每天排程正式流程要能跑完（測試不得影響）。
- 做了：`EnterGameNew()` 接入 `BackTitle()`、`MarketListBuyAllNew()` 接入 `Market()`；新建 test runner（臨時資料夾單跑→封存 OldData→核對後刪）；runner 初版缺 `finally` 放鎖致孤兒鎖（擋住 21:43 排程 Ankulua），確認 ExitAPP 完成後刪鎖並補 finally。
- 裁示（階段 B）：Iliad 12/17 換圖已在 TODO.md 第 466 行（不重複加）；Guild 卡住不改共用 FinishBattle／BackTitle，等有截圖證據；runner 照做，38 個舊測試資料夾保留至新機制驗證；等自然事件的 item（BossWeekly 週一 Finish、MarketWeekFree 正向、PeakWeekly 新週期）保持未結案。
- 驗證（live，最後交付版）：EnterGame 22:16:42 啟動器→22:17:05 StartGame×1→進標題；Market 22:25:38→22:27:54，六分頁無逾時，ExitAPP 後 22:28:36 鎖釋放。
- 未驗證：StartGame 30 次卡住分支、Market 買成功→重進分支。
- 未完成：item #23（掃已完成 item 是否埋了領域規則）。

## 2026-11-23 `/game-log-review GF2`
- 目標：維護 GF2 點擊腳本，持續追蹤 log 的 fail 與異常，查成因並決定修、接受或延後。
- 蒐集：本機 `GF2_2026-11-23_Log.txt`（187 行）、Detail 06:10–06:40 截圖（開圖 4 張）；對照 NAS 11-14～11-21 log 的 BackTitle 卡住行數。
- 第一個停住的點：06:13:44 OpenRemote 後 15 分鐘無動作；畫面為遠端桌面全灰。獨立成新 item `todo-crd-gray-blank-screen-after-openremote-backtitle-stall-1123.md`，成因不明、未改程式。
- 其他：EnterGameNew／Market 新增 live 證據已寫入各自 item 與 STATE 晉升表；BossWeekly 週一 Finish 出現，已寫入該 item（維持觀察到 11-30）。
- 不稱已修復任何事；未影響排程（唯讀）。
- 補（同日再跑一次 review，20:49）：11-23 晚輪 18:39:33→19:32:40（53 分鐘）全程無 Fail／Exception／BackTitle 卡住；StartGame×1（EnterGameNew 當日第 2 次、同一排程日不重複計）；BossWeekly_NoClaimButton（非週一情境不變）；MissionPVP 第二格 OCS 正常；PeakWeekly skip；Market 六項 buy not found（buy success 分支今晚未出現）。早輪灰畫面停滯今晚未重現，item 不變。

## 2026-11-24 `/game-log-review gf2`（08:33）
- 目標：維護 GF2 點擊腳本，持續追蹤 log 的 fail 與異常，查成因並決定修、接受或延後。
- 蒐集：`GF2_2026-11-24_Log.txt`（194 行）、同日 Nikke／Ankulua／Bahamut／scheduler log（只為找鎖主）；本輪無停滯截圖可開（無 Fail、無 BackTitle 卡住）。
- 第一個「進度停住」的點：05:04:16 GF2 被觸發後等鎖到 06:16:20（72 分鐘）；鎖主 Nikke 04:07:30～06:15:29。GF2 無法在 Nikke 放鎖前開始，是排程序列的結果，不是 GF2 故障；Nikke 128 分鐘的內容屬 Nikke 專案，這裡不處理，只記錄。
- 正面：EnterGameNew 第 2 個排程日 StartGame×1；EventCoinSpend purchases=3；無 Exception。
- 觀察點：今晚輪（~18:39）可能遇到 PeakWeekly／PVP 新週期覆蓋層（週期推算見 STATE）；若 log 出現 `NewCycleOverlay clicked` 即是 11-09 修法的第一次 live 證據。
- 不稱已修復任何事；唯讀，未影響排程。

## 2026-11-24 /game-fix --all GF2（Phase A 盤點）
- 結案：`gamefix-foundation-formal-flow-must-run-1122` → done-（已併入 game-fix）。
- 清理：移除 `Sikulix-new\GF2RunTest.sikuli` 殘留（與封存 `GF2RunTest_20261122_222146` 核對相符）；GF2 類 7 個舊測試資料夾封存到 `OldData\sikulix-test-archive\legacy_20261124\` 後移除（檔數、位元組核對）。Nikke／PokeCard 類不動（規則 2）。
- 規則 15 自檢：crd-gray item 的「120 秒」無出處，已刪。
- 其餘 item：log 無新症狀或需等自然事件（今晚 ~18:39 輪看 NewCycleOverlay／PeakWeekly；EnterGameNew 30 次分支、MarketListBuyAllNew 第 2 次每週執行、BossWeekly 11-30 Monday Finish），本輪無可動程式碼的項目，無新增裁示。

## 2026-11-25 /game-log-review gf2（11-24 晚輪與第三輪）
- 唯讀：未改 GF2.py／game-scheduler.ps1，未動排程。
- 發現 A：PeakWeekly 新週期覆蓋層造成晚輪停滯 26 分（證據追加在 peakweekly 1013 item）；覆蓋層處理只在 `MissionPVPEnter`。
- 發現 B（獨立 item）：排程器 20:50 重啟 → 記憶體變數 `EveningResetDate` 歸零 → 晚間重置再執行一次 → 第三輪 20:55 觸發（`items/todo-scheduler-restart-reruns-evening-reset-third-run-1124.md`）。重啟原因未知。
- 規則 7：跑的時間已記入 `items/todo-longterm-speedup-total-runtime.md`。
- 晉升追蹤：EnterGameNew 11-24 晚輪 `StartGame`×1（19:05:18）、但 20:03:59 另有一次（BackTitle 重開後的第二次進遊戲，各 1 行）、第三輪 22:28:32 ×1；30 次卡住分支仍未出現。MarketListBuyAllNew：11-24 晚輪 Market 的 buy success 沒查到（grep 無），不計第 2 次。

## 2026-11-25 /game-log-review gf2（#2，11-25 早輪）
- 唯讀。早輪 06:22:54→07:27:54 約 65 分，等鎖 80 分（Nikke 持鎖）；無 Fail／Exception；PeakWeekly 無覆蓋層停滯。時間已記入效率 item（規則 7）。
- 晉升追蹤：EnterGameNew StartGame×1，連續排程日第 3 天（11-23、11-24、11-25；需 5 天）。MarketListBuyAllNew 本日無 buy success，每週第 2 次實際執行仍待。

## 2026-11-26 /game-log-review gf2（#3）
- 唯讀。11-25 晚輪＋第三輪、11-26 早晚兩輪皆無 Fail／Exception；時間已記入效率 item（規則 7）。
- 第三輪問題第二次出現（11-25，排程器 21:07 重啟），已追加到獨立 item，11-26 未發生。
- 晉升追蹤：EnterGameNew StartGame×1 連續第 4 天（11-23～11-26，需 5 天）；MarketListBuyAllNew 本期仍無 buy success 證據（Market 六項 not found 同 11-24/25，不計第 2 次）。

## 2026-11-27 /game-log-review gf2（#4，使用者回報澆花兩個症狀）
- 唯讀。兩症狀各開獨立 item（規則 3）：左下獎勵早輪沒領、右下邀請人形未完成（盛放值 44＜45 鎖頭）。證據取自 11-26 早晚 `WaterVerifyOk` 截圖與 log、11-25 NAS 截圖。
- 建議（未實作）：澆水驗證後再領一次獎勵（另建 New5），待 `/game-fix` 裁示；邀請路徑等 11-27 早輪看 `Invite confirmed`。

## 2026-11-27 09:5x /game-log-review gf2（#5）
- 唯讀。發現 game-fix 單跑卡啟動器持鎖，擋住當天排程（見 item）。等使用者以托盤 Stop 清理；未由 review 清行程。

## 2026-11-27 12:1x `/game-log-review gf2`（#6）
- 唯讀。查 scheduler log／GF2 主 log／Detail。事實：10:04:27 Stop-GameScripts 清鎖（使用者操作）；10:36:38 觸發 GF2、10:37:04 取鎖、12:01:10 `GF2_End`；排程器 12:02 起 `GF2 skip: done today`。Water 見 STATE 與 todo-water-invite-locked-below-45-log-ambiguous-1126.md 追加段。
- 未做：沒有動程式、沒有清任何行程。`LivingRoomWaterNew5` 仍未驗證、未接主流程。

## 2026-11-27～28 `/game-fix --all GF2`：啟動器卡住保險（item: todo-entergame-startgame-click-loop-launcher-stuck-1122）
- 使用者裁示「可以，開始做」。新增 `EnterGameNew2()`（啟動器等待迴圈每圈計數、滿 30 圈拍照＋重開啟動器重試），移除舊 `EnterGameNew()`，`BackTitle()` 改接 New2。
- 單跑：EnterGameNew2 單獨 23:56:47 `LoginOk laps=2`；最後交付版 `BackTitle()` 00:03:04 `LoginOk laps=2`，`ExitAPP` 後 00:05:16 鎖刪除。dup-check：僅新舊 EnterGame 開頭 24 行重複（待晉升消除）。
- 未驗證：30 圈卡住分支。已清測試截圖與測試碼；殘留測試資料夾與 R: 還原問題寫進 OPERATION-DETAILS。
## 2026-11-28 PeakWeekly 覆蓋層（item: todo-peakweekly-new-cycle-overlay-reconnect-loop-1013）
- 新增未接入 `PeakWeeklyEnterNew`／`PeakWeeklyNew2`＋樣板 `gf2-peak-newcycle-title.png`；日常路徑單跑 skip 正常，覆蓋層分支待 12-08 前後新週期驗證。PVP 的繼續鈕圖不適用（覆蓋層沒有該字樣）。

## 2026-11-28 `/game-fix --all GF2` 階段 A 現況歸類（只讀 11-27 正式輪 log）
- 11-27 正式輪：早輪 10:37→12:01 End、晚輪 18:43→21:44 End；Failed 僅 2 筆且都在 23:5x 的 RunTest 單跑（測試），正式輪無 Fail／Exception／RebootRemote。澆水早輪 `Invite confirmed`、晚輪 `already=True`，PeakWeekly skip、Guild `finished already`、Market `Market_Complete`。
- 本輪有動手並 live 驗證快樂路徑：啟動器保險 `EnterGameNew2`（滿 30 圈分支未驗）；PeakWeekly 新週期覆蓋層 `PeakWeeklyNew2`（未接入、未驗，下次約 12-08）。
- 本輪裁示：單跑卡鎖由 game-scheduler 凌晨 04:00 兜底（屬 game-scheduler 專案）。
- 其餘 open item（LivingRoom／GetReward／Market／F3 等）沒有在 11-27 正式輪重現，也沒有新證據可推進；本輪未改動、未宣稱已修復。依各 item 既有判準等自然事件（BossWeekly 週一 11-30、澆水獎勵約 11-30、覆蓋層約 12-08）。
## 2026-12-06 `/game-log-review gf2`
- 12-06 早輪 06:54:54→07:58:07（63.2 分），無 Failed／Exception／force break／Reboot；`GetRewardFar`、`MissionPVPTail`、`MarketListBuyAll`、`PeakWeeklyNew2`（skip 分支）在正式排程走到。覆蓋層分支仍待 12-08。
- 12-05 23:16→23:29 單跑：`WaterNew5` ok、`LivingRoomDailyEnterNew` skip 分支、調度室與活動頁探測截圖；`ExitAPP` 完成、鎖已刪。`GF2RunTest.sikuli`（本機與 R:）殘留未清，併回 `/game-fix` 收尾。
- `GetRewardFriendHelp_Complete` 一輪兩次是兩個不同區塊用同一標籤，不是重複執行。
- 專案沒有 `agent/LOG-COMPLETION-MARKERS.md`，本次未做逐日完成標記核對。
- review 未改程式、未跑遊戲腳本。

## 2026-12-07 /game-log-review gf2
- 晚輪(12-06) 48.9 分、早輪(12-07) 66.5 分，皆無失敗。`WaterNew5` 首次於排程輪執行 ok=True（晉升觀察第 1 個排程日：早輪）。

## 2026-12-07 /game-fix --all：GetSpeEnergyNew
- 使用者裁示「用積極的方案處理」：不移出主流程，改為清單往下滑找情報補給、到底才記無活動。
- 新增 `GetSpeEnergyNew()`，主流程改呼叫；舊版保留。單跑 11:31:49→11:34:24 通過（無活動分支）。無活動時多約 19 秒。
- 活動清單行為（常駐備忘）：清單需往下滑，項目可能在可視範圍外；到底判斷用畫面不再變化。

## 2026-12-11 game-fix --all 單跑（BackTitle→GetRewardFar）
- 11:32 單跑：EnterGame_LoginOk laps=2、GetRewardFar_Get Action／Get All 皆出現、ExitAPP、鎖刪除、測試資料夾封存 OldData\sikulix-test-archive\GF2RunTest_20261211_113153 並清 R: 鏡像。航海季入口已回來（12-10 起正常），	odo-getreward-voyage-enterpage-season-gap-1209 的『下次消失』改等 21 天週期自然事件觀察。
- 同日 08:38～08:52 三輪 GF2 皆未到 End（EnterGame RebootRemote step4/5 未確認、utility 兩張圖 Failed、OpenRemote→launcher 間隔 74～81 s）；11:32 單跑同一路徑成功（間隔約 2 分內到 StartGame），歸 	odo-openremote-to-launcher-gap-varies-11-81s-1211 與 	odo-entergame-icon-not-found-rebootremote-nikke-window-1026 繼續觀察。


## 2026-12-11 /game-fix --all gf2
- 晉升：LivingRoomNew→LivingRoom、LivingRoomWaterNew5→LivingRoomWater、EnterGameNew2→EnterGame（舊版封存 OldData gf2-promotion-20261211）。
- 新增：OpsClaimNew（接入 LivingRoom，取代 force break）、EscalateRetry（重試升級共用）、CrdReloadToastNew（OpenRemote 開頭）、中篇活動接入、LRDailyClaim 完成判斷。
- 單跑驗證：rt14／rt15（強制失敗 4 輪＋重開遠端）／rt16／rt17 通過。
- 武器配件：唯讀試抓 12 件完成（trial-1211），待使用者核對門檻刻度。
