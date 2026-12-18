# AGENT — 新 session 進入點

> 接手 PokeCard 專案時，**這份第一個讀**。

---

## 1. 讀取順序

1. 本頁（硬性規則）
2. `../STATE.md` — **index**：已完成/待辦索引表，連結到`../items/*.md`；需要更早期的完整敘事時才查`../runtime/PROCESS_LOG.md`（逐session記錄，持續append）
3. 待辦事項有裁示空間時，讀對應的`../items/todo-*.md`
4. 要處理廣告分頁、跑測試副本、查「怎麼做」的運作細節時讀 `../runtime/OPERATION-DETAILS.md`（game-fix 規則 13）；要動手改碼時才讀 `PROJECT.md`（已收錄：§1 `MailRevealDismiss`、§2 `PersonalEnterLimitNew`、§3 `PinWindow`、§6 `EnterBattleSelfNew` 的運作邏輯；§7 自我對戰私人房、§8 換日／無活動出口、§9 帳號辨認與開窗、§10 FLOW 寫法的行為、§11 領獎與戰鬥的長時間出口；§12 已知 bug pattern、§13 停止／重啟、§14 Contract 修復索引）
5. 遊戲自動化全系統背景不清楚時：`Skill("game-sikulix-index")`

---

## 2. 動手前的必檢清單

| # | 檢查 | 不通過怎麼辦 |
|---|---|---|
| P1 | PokeCard 是否正在跑 | 正在跑就先看 log 判斷是否卡住（見 PROJECT.md 已知 bug pattern），不要盲改正在執行的邏輯；執行中的 java 不會載入改過的 `.py`，改完要比對行程啟動時間與檔案修改時間（舊行程那一輪跑的仍是舊碼） |
| P2 | Nikke/GF2/Bahamut/Ankulua 是否在等 semaphore 鎖 | PokeCard 是唯一沒有每日固定排程、manual-only 觸發的腳本，卡住時會擋住其他四支 |
| P3 | 工作區有無未 commit 變更 | `git status`，只 add 本次真正改到的檔案，禁止 `git add -A` / `git add .` |
| P4 | 是否會觸發 `RebootRemote()`（整台遠端 NB 重開機） | 會的話動手前跟使用者確認 |

```powershell
Get-CimInstance Win32_Process -Filter "Name='java.exe' or Name='javaw.exe'" | Select-Object ProcessId, CreationDate, CommandLine
```

判讀：命令列**有** `-r ..\PokeCard.sikuli` = PokeCard 正在執行中。

semaphore 檢查：`Test-Path "D:\Dropbox\ImageShare\Dropbox\Game\Ankulua\0AutoLog\RemoteRun_lock.txt"`；`LastWriteTime` 對照 PokeCard process 的 `CreationDate` 可判斷鎖是否為 PokeCard 持有超過正常時間。

---

## 3. 硬性規則（違反會出事）

1. **文件與原始碼衝突時，原始碼是真相**
   `llm-wiki/wiki/game-automation-system.md` 記載的修復不保證真的在源碼裡——2026-09-03 已證實一次「wiki 說已修復，源碼查無此機制」。改動前務必 grep 源碼確認現況，不要直接信文件。

2. **禁止 `git add -A` / `git add .`**
   work-tree 是活的遊戲資料夾，`git status` 永遠有一堆無關變更。只 add 本次真正改到的檔案。

3. **`pic_click()` 是唯一點擊入口**
   生產腳本不准寫死 `click(Location(x,y))`。

4. **不要用即時探測腳本連遠端驗證**
   semaphore 只保護「誰在操控畫面」，不保護「同時寫檔到 Detail 資料夾」。正確驗證方式：部署後被動等真實排程跑，事後查 log。

5. **`common.py` 是四支腳本共用的**
   改它會影響 Nikke / GF2 / GF。本專案內只讀不改；要改先升級到全系統層。

6. **改動要 commit / push 前先問使用者**（除非使用者已明確授權這輪操作）。
   **2026-10-23 起本機沒有 git，見規則 11；規則 2、6 暫時沒有可執行的對象。**

7. **NIKKE 與 PokeCard 同時在跑時，停 PokeCard 不能只清鎖了事**
   若鎖是 PokeCard 持有且要重啟，先確認沒有其他腳本正倚賴這個鎖的狀態；恢復流程見 PROJECT.md「停止／重啟」章節。

7a. **清鎖檔不等於「PokeCard 會優先拿回鎖」**（2026-09-03 實測教訓）
   `Semaphore("wait")` 是每 60 秒獨立 poll，清鎖那一刻是**所有**正在等待的腳本（Nikke/GF2/Bahamut/Ankulua，只要它們已經在跑、卡在 wait 迴圈）一起有機會搶到，不是「原本卡住的那支優先」。實測清 PokeCard 的鎖後，GF2（等最久）先搶到並正常跑起來，PokeCard 自己的新 process 正確偵測到鎖已被佔用並乖乖排隊——**這是正確行為，不是碰撞**，但預測「誰會先跑」不能假設是被修的那支。重啟前若要預告接下來會發生什麼，只能說「會有一支已等待中的腳本拿到鎖」，不能斷言是哪一支。

8. **宣稱「修好了」之前，要有獨立驗證，且驗證標準要看目標系統的實際狀態，不能只看腳本自己的 log**（2026-09-08 更新，完整判準同步 `commands/game-shared-change-guard.md` §C）
   自己讀完 code 覺得對，不算數，至少要有獨立 subagent 重新推導一次邏輯。但「部署後看到新 log 行為改變」本身也不夠嚴謹——`pic_click Found`/點擊成功、`write_log` 自己寫的「COMPLETE」「GREEN LIGHT」這類 log，只證明「腳本執行了某個動作、腳本認為自己成功了」，**不證明遊戲端真的發生了預期效果**（購買完成、戰鬥真的贏了、獎勵真的入帳）。要有遊戲畫面上的實際狀態證據（文字、數值、狀態標記）才能算驗證過。
   **例外**：如果要驗證的 bug 本質是「腳本/檔案系統層級的機制對不對」（例如 semaphore 鎖有沒有搶成功、log 訊息本身是不是就是該 bug 的直接症狀），log 才是恰當且直接的證據，不需要遊戲畫面佐證——這種情況下 log 不是「遊戲行為的代理指標」，而是被驗證對象本身。判斷關鍵：這個 log 訊息跟我要驗證的東西之間，有沒有可能出現「log 這樣寫，但實際不是這樣」的落差；有落差可能性的，一律要遊戲畫面佐證。
   使用者已明確指出過去修復宣稱與實際不符的先例，此規則不可跳過。

9. **任何 Contract 修復要動 PokeCard.py 之前，先讀 `skills/game-fix/references/patterns-and-methods.md`「方法論 1：Contract修復的程式碼註解紀律」**（2026-09-14 新增，使用者直接指出 PokeCard.py 被塞爆長篇註解的問題）
   程式碼裡的 Contract 修復註解只留一行（`# plans/<contract-name>（日期）：<摘要>`），完整推導/證據留在 Contract 檔案，不要複製進程式碼；每次修復完，在 `PROJECT.md`「Contract 修復索引」表格補一筆（位置/Contract名稱/摘要/commit hash），不要只塞註解不建索引。這條規則沒有「小修復可以例外」——連一行常數的修改，只要理由值得寫超過一行註解，就代表這個理由該進索引表格跟Contract，不是塞進程式碼。

9a. **規則9只靠記得會失效，收工前要實際跑一次核對**（2026-09-21新增，教訓：2026-09-14建立規則9後，索引表格確實有持續更新，但inline註解精簡這個動作沒有同步執行，導致同款膨脹問題2026-09-21重演，`friend_click()`開頭一度堆到18行純註解才開始寫第一行code）
    收工前對本次新增/修改的行內註解，跑：`grep -n "plans/\|commit [0-9a-f]\{7\}"` 找出本次touch到的區塊，逐一核對每個連續註解區塊（`^\s*#`往前往後擴展）是不是≤1行。不是空泛宣稱「有精簡」，要附這個grep的實際輸出當Evidence。

10. **使用者要求修正／改良某個函式 → 預設走 `skills/game-fix/SKILL.md`**（2026-10-18 使用者裁示，原話見 `../USER-PROMPT.md`）
    toggle 單跑該函式蒐集 log＋截圖、自己改自己跑，迴圈到實跑看到成功為止，不做一半停下來問「怎麼驗」。**這是規則 4 的例外**：規則 4 針對「另寫即時探測腳本」；本規則是 SOP 情境 C 的檔尾 toggle 單跑（先確認 `RemoteRun_lock.txt` 不存在、跑完還原 toggle、`ExitAPP()` 收遊戲）。只在會觸發 RebootRemote 等未授權副作用、需人手操作遠端機、客觀上做不到時才停下來回報。PokeCard 的檔尾區塊與 Nikke 形狀不同，單跑函式需要 `acc` 與已開的遠端視窗／遊戲，2026-10-19 已實跑確認可行：檔尾 toggle 自己取鎖（`Semaphore wait/lock`）→`accounts["account2"]["enable"]=False`→`EnterGame()`（約 2 分 10 秒開窗）→`BackTitle` 迴圈（自己重設 `status_time`，避免逾時走到 `RebootRemote`）→函式；`exit(0)` 後 `finally` 會釋放鎖；收尾用 `ExitAPP(acc)`＋`utility.CloseRemote()` 單跑關遊戲。範例見 `items/todo-run-20261018-rerun-full-timeline-and-bt-diag-evidence.md`「單跑量測」。
    **2026-10-23 受規則 12 限制**：toggle 單跑要改檔尾區塊（＝改使用者的程式碼），在使用者重新允許前不得照此執行；試驗改走規則 12 的「另外建函式」。

11. **本機沒有 git（2026-10-23 使用者告知：「我把git刪掉了」）**
    - 2026-10-23 實查：`git` 在 PowerShell／Bash 都找不到、`C:\Program Files\Git` 不在；`workflow-backup\.git` 與 `D:\GitData\game-automation.git` 資料夾仍在（只是沒有程式可操作）。Bash 工具也因此壞掉（回報 `Top-level not found: C:\Program Files\Git\bin`），改用 PowerShell／Read／Grep／Edit。
    - 不得嘗試任何 git 操作（commit／diff／status／log／push／重裝），不得自行刪除 `.git` 資料夾。
    - 「commit 當備份」「`git diff` 當 Evidence」「`git add` 前先 diff」「Contract 先 commit 再 Evidence」等流程，暫時都做不到；要留紀錄就把檔案原樣存進 `plans/<name>/evidence/`（例如改前／改後的整份副本與 sha256），並明講「未 commit」。
    - 使用者何時恢復 git 由使用者說了算，沒說之前一律視為沒有 git。

12. **沒有使用者允許，不准改使用者的程式碼；要試，在原程式碼以外另外建函式來試（2026-10-23 使用者裁示，原話見 `../USER-PROMPT.md`）**
    - 「程式碼」＝遊戲腳本與共用庫（`PokeCard.py`、`libs/common.py`、其他 `.py`／`.skl`／`.bat`／`.ps1`）。改它們任何一行之前，先得到使用者**這一次**的明確允許；過去 Contract 或其他規則的授權不延伸。
    - 試驗用另外建的函式，**不得修改既有函式本體**，也不得動既有函式的呼叫點、toggle 或檔尾區塊。試驗函式放哪（獨立檔案或同檔新增）使用者未指定——未指定前不寫進 `PokeCard.py` 本檔（本檔新增也算改檔），要放時先問。
    - 本規則優先於規則 4（只有「不另寫探測腳本」的部分衝突，以本規則為準：另外建的試驗函式是使用者明示允許的形式）、規則 10（toggle 單跑要改檔尾，見上）、規則 6 的授權。
    - 範圍：本專案（pokecard）。Nikke／GF2／GF 與 `game-fix` skill（原 sikulix-maintain-method）共用文件**未被改動**；使用者若要全系統套用，需另行指示。
    - 已存在、未經使用者逐項允許的改動不在這裡回退：`PokeCard.py` 工作副本現有的兩份 Contract 修改（`pokecard-enterbattle-fail-20261021-step2-reclick` 的 O2、`pokecard-selfpvp-password-state-flow` 的 O2）保持原樣，是否保留／還原等使用者裁示，見 `../archive/2026-10-30-done-items/todo-selfpvp-password-state-flow-passive-observation.md`「待裁示」。

13. **實際動手修改／改良 PokeCard 的函式或樣板圖之前，先過 `game-fix` skill 的逐條核對表**（2026-10-25 補入口指標；2026-11-02 專案 sikulix-maintain-method 轉為 skill `skills/game-fix/`，路徑從 workflow-backup 根目錄起算；規則 9 管註解紀律、規則 10 管預設修函式流程，本條補其餘三份）。
    - 逐條核對表：`C:\ClaudeCode\workflow-backup\commands\sikulix-maintain-checklist.md`（11 組，不是只看有印象的幾條）
    - known-good 快照：`skills/game-fix/references/sop-known-good-snapshot.md`
    - 執行驗證 SOP：`skills/game-fix/references/sop-run-validate.md`
    - **優先序：本頁規則 11（本機沒有 git，known-good 改用手動複製備份；`sop-known-good-snapshot` 內提到 git 的步驟無效）與規則 12（未經使用者允許不改程式碼，試驗另建函式）優先於 sop 內的 git 快照／直接改函式／toggle／實跑步驟；sop 與本頁規則 4、11、12 衝突時一律以本頁規則為準。手動複製備份的目的地不得是 `PokeCard.py` 本檔或遊戲腳本資料夾內的新增檔（規則 12：本檔新增也算改檔）。**

14. **強制結束任何 `java -r` 程序（含排程中的 PokeCard／Ankulua）時，鎖的處理要在同一個動作內處理完，不得留到之後**（2026-10-30 事故：停掉持鎖的排程 PokeCard 後留下孤兒 `RemoteRun_lock.txt`，Ankulua 與之後每一輪排程都卡在 `Semaphore detected, waiting…`，`common.Semaphore("wait")` 沒有逾時，排程器有其他 `java -r` 在跑時不清鎖，只記警告）
    - **停程序一律用 `C:\ClaudeCode\work-script\game-java-stop\stop-java-with-lock.ps1`，不直接 `Stop-Process`／`taskkill`**（2026-10-30 新增）：`-ProcessId "<pid>,<pid>"` 與 `-Lock Release|Keep` 都是必填，`Keep` 還必須附 `-KeepReason`，所以不可能「只停程序、忘了鎖」；結尾印 REPORT 區塊供回報貼上。先用 `-DryRun` 看會停誰。
    - **沒有 `ExitAPP()` 不能放鎖（2026-11-22 使用者要求，取代下面「刪鎖」的單純寫法；通則見 game-fix SKILL 規則 8(c)）**：已持鎖且遊戲已開的 java，先在持鎖狀態做完 `ExitAPP()`（log 有 `ExitAPP finish` 無 Fail）才可 `-Lock Release`；`ExitAPP()` 做不到（遠端斷線、重開機中）就 `-Lock Keep` 並寫 `-KeepReason`、回報、記進 item `待裁示`；尚未持鎖、只在排隊的自己的 run，直接停 PID、不碰鎖檔。使用者說要重開遠端機／維護時，先停自己排隊中的 run。
    - **停之前**：先列 `java -r` 程序與 `RemoteRun_lock.txt` 狀態，判斷誰持鎖、誰在排隊；用 `AskUserQuestion` 問使用者「停掉之後鎖怎麼處理」（刪鎖＝排隊者馬上搶滑鼠；不刪＝之後每輪排程都卡住），答案出來才停。
    - **停之後立刻**：依使用者答案處理鎖；再列一次程序＋鎖＋最新 log 前幾行，確認排隊者有沒有往前走（log 不再出現 `Semaphore detected`）。
    - **測試要先防排程搶滑鼠**：我自己的 harness 不取鎖；測試期間排程器可能啟動新一輪 PokeCard 與 harness 搶滑鼠（2026-10-30 12:21 就啟動了一輪，當時只是被孤兒鎖擋住）。測試開始前說明這個風險，結束後同樣做上一條的檢查。
    - **每次實跑回報必附一行**：`java -r` 程序清單、鎖在不在、有沒有排隊者。不得只在回報裡寫「鎖還在」而不講後果。
    - 範圍：本專案；未動任何程式碼。要不要在排程器／`common.Semaphore` 加逾時或孤兒鎖偵測是程式碼改動，依規則 12 需使用者允許，另案討論。

15. **逾時／卡住只能復原後重試，不能跳過**（通則 game-fix 規則 10）。本專案使用者明確裁示可放棄的出口只查到下面兩個，其他不准比照：
    - 14:00 換日 → 強制 `ExitAPP` 結束（2026-11-16：「剛剛裁示幫我改一下　發現1400換日就強制結束exitapp()」；來源 `../items/done-date-changed-popup-ok-not-handled-20261116.md`）。
    - 沒有限時活動鈕 → 該項跳過（2026-11-16：「沒有活動鈕就是沒活動」；2026-08-16：「有就執行／沒有就跳過」；來源 `../items/todo-personalenterlimit-crd-gone-runpool.md`）。

16. **復原順序：先關窗重開，過久才重開遠端機，不跳 `STATUS_EXIT`，改動最小**（2026-10-04 使用者裁示；來源 `../items/done-backtitle-home-recover-unify.md`）。
    - 使用者接受的風險：復原一再失敗時帳號停在 `home` 並重複整機重開，期間持有鎖（同上）。
    - 認不得的畫面／廣告走通用階梯，不是每種畫面各加一段（2026-11-09 使用者選「照這個做」；來源 `../items/todo-backtitle-forced-ad-not-recognized.md`）。
    - `EnterGame` 連續失敗 3 次 → `RebootRemote`（2026-11-16 使用者選「加，連續失敗到上限就重開遠端機」；來源 `../items/todo-find-games-timeout-recurring-20261110.md`）。

17. **完成＝兩個帳號都確認實際收取成功**。使用者：「放不放寬標準都只是過程，實際上兩個帳號都確認收取成功才算完成」（`../items/done-completion-screenshot-reliability.md`）。
    - 看領完後的畫面狀態，不看按鈕亮暗：「按鈕亮著暗著不重要；重要是東西有領完，他才會顯示沒有東西可以領取」（`../items/todo-daily-reward-rerun-20261031.md`）。
    - 任務面板各分頁各自判斷領完；橫向分頁不固定，不能寫死清單（2026-10-31；`../items/done-taskpanel-per-tab-completion-judgement-20261101.md`）。

18. **經遠端桌面清輸入欄只用 BACKSPACE**：`Key.DELETE` 經 Chrome 遠端桌面會被打成 `.`（`../items/done-selfpvp-private-room-newui-20261029.md`）。

19. **遠端機開機後本來就應該是空桌面**。使用者：「開機後本來就應該會空桌面 重開機沒有空桌面表示重開機失敗了」（2026-11-06；`../items/todo-mumu-store-window-covers-account2-startup-reboot.md`）。
---

## 4. 收工前

- 完成一件事 → 在 `../items/` 新建 `done-<slug>.md`（Contract連結＋濃縮摘要，不複述Evidence已有的推導），並在 `../STATE.md` 的「已完成索引」表新增一列。腳本的運作邏輯另寫進 `PROJECT.md`，`done-` item 只留脈絡（item 封存後 agent 不會再看）
- 留下待使用者裁示的事項 → 在 `../items/` 新建 `todo-<slug>.md`，並在 `../STATE.md` 的「待辦索引」表新增一列
- 這個session做了什麼 → append `../runtime/PROCESS_LOG.md`（跟`STATE.md`/`items/`角色不同，時間順序視角，不要互相取代）
- 踩到新的雷 → 寫進 `PROJECT.md` 的已知 bug pattern
- 使用者講了新需求 → verbatim append `../USER-PROMPT.md`
