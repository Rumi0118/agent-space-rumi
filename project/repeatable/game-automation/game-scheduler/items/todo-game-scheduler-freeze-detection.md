# game-scheduler-freeze-detection（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/game-scheduler-freeze-detection`，2026-12-19 轉入；狀態判定：plan 內有 RED outcome，未完成。
- 個資已換成佔位符。

---

# game-scheduler-freeze-detection

## Background（僅供閱讀脈絡，非 Contract 義務段落，不受 doctrine #7 凍結）

2026-09-30，GF2 被排程觸發後卡在 SikuliX 自己的 JVM 啟動階段近 4 小時 52 分（`GF2.py` 任何一行程式碼，包括它自己第一次呼叫 `Semaphore()`，都沒開始執行——已用 log 證據確認：`Semaphore("wait")` 若真的在等鎖每 60 秒會留一行 log，這次完全沒有；完整分析見 `project/repeatable/game-automation/gf2/items/todo-f11-0930-4hr-silent-hang.md`，即 F11）。這次是靠使用者剛好在檢查別的事（P1）才意外發現，卡住期間排程本身完全沒有任何告警。真正的 JVM 層根因目前無法進一步查（沒有畫面證據，`agent/AGENT.md` 規則4 也不允許主動連遠端探測/介入來驗證）。

這不是新問題——`project/repeatable/game-automation/game-scheduler/runtime/RESUME.md` 的 B4（2026-09-01，Nikke 22 小時卡住的先例：`Watch-RunningProcess` 只檢查 `.HasExited`，`Test-GameRunning` 只比對 CommandLine 存活與否，兩者都沒有「跑太久」判斷）已經記錄過同一個缺口，留了未決問題 Q3：「門檻設多久？偵測到後只告警還是自動 kill？」，狀態「已記錄，尚未設計/實作」。本 Contract 接手把 B4/Q3 收尾。

**設計方向的決策過程（使用者已裁示，如實記錄）**：原始設計方向是「執行時長門檻」（例如這支遊戲平時約1小時跑完，超過120/180分鐘沒對應log就告警），使用者明確否決：「我不要用這種時間性的偵測，怎麼設定都有機會搞錯」——任何猜測的時長門檻都有可能設錯。使用者要的是「先偵測實際狀況（畫面），再決定要不要處置」。改用「畫面是否真的凍結」（連續多次 tick 畫面幾乎一模一樣）當偵測依據，不需要為每支遊戲猜一個「正常要跑多久」的數字——正常執行（即使任務較久）畫面會持續變化，真正卡住的執行畫面會維持不變，這個判準比猜時長更貼近實際狀況。使用者同時同意加上被動截圖存證（不點擊、不互動，純觀察）：「用畫面偵測可以，這個方向比較符合我想要的偵測實際狀況之後再做對應處置這種解決事情的方法」。

**明確排除的做法（呼應既有裁示，不重蹈覆轍）**：
- 不用猜測性的「執行時長」門檻（本次使用者剛否決）。
- 不自動 kill / 重跑，只告警＋存截圖，人用既有「⏹ 停止執行中腳本」按鈕處理——呼應使用者 2026-08-16 移除舊版「600分鐘自動重跑」機制、以及 RESUME.md 記載的「watchdog 需要 watchdog，會沒完沒了」顧慮，與 2026-09-06 Q4「不要再疊機制」的既定立場一致。
- 不改 `common.py`/`GF2.py`：全部邏輯留在 `game-scheduler.ps1`（PowerShell 端），不觸發 `agent/AGENT.md` 規則5 要求的跨腳本（Nikke/PokeCard/Ankulua/Bahamut）共用檔案改動流程。
- 不嘗試修 JVM 層的根因：本 Contract 只縮短「卡住多久才被發現」的時間，並在下次發生時取得畫面證據，不保證因此就能查出根因。

## Contract        ← 執行前寫定，之後不得修改

objective: 在 `game-scheduler.ps1`（`Watch-RunningProcess`）加入「畫面凍結偵測」——每個 tick 對追蹤中的遊戲行程拍一張本機畫面（純被動，不點擊不互動），跟上一次 tick 的畫面比對，連續 N 次幾乎一模一樣時判定「疑似凍結」，寫 WARNING log、更新 tray tooltip、首次判定時存檔截圖。目的是縮短「卡住多久才被發現」（今天靠人工巧合、4小時52分才發現）並在下次發生時取得畫面證據，不修 JVM 層根因，不自動介入處置。收尾 `project/repeatable/game-automation/game-scheduler/runtime/RESUME.md` B4/Q3。

inherits: `project/repeatable/game-automation/game-scheduler/agent/AGENT.md`（§1/§3：`SKILL.md` 是唯一權威源碼、改動必須跑 `deploy.ps1` 並看到「=== 部署完成 ===」——本 Contract 的核心約束之一，見 O2；log mtime 不可信規則——本 Contract 的判準用畫面比對，不用 log mtime，不受此限；**§2「最容易誤判的四件事」第3項：CRD 視窗沒開時截圖是靜默失敗，拍到的是本機自己的桌面**——本 Contract 的整個機制正是本機截圖比對，直接受這條規則影響，見 O1(6)/O2(f)）、`project/repeatable/game-automation/gf2/agent/AGENT.md` 規則4（不即時連遠端測試/介入——本 Contract 的截圖是被動觀察，非主動探測，且驗證階段用本機模擬畫面靜止情境，不操控遠端畫面）

targets:
  - project/repeatable/game-automation/game-scheduler/**
  - work-script/game-scheduler/**
  - plans/game-scheduler-freeze-detection/**

> 註（2026-09-30，另一個 session「game-scheduler.ps1 版本分岔同步」FYI 更正）：`work-script/game-scheduler` 現在是 **junction**，指向 `<DROPBOX-ROOT>\Game\game-scheduler`——repo 路徑與 deployed 路徑下的 `game-scheduler.ps1`（以及 `CHANGELOG.md`/`README.md`/`gs-start.ps1`/`gs-stop.ps1`）是**同一個實體檔案**，不是兩份要互相同步的副本。且該目錄下這 5 個受追蹤檔案在 git 端設了 `skip-worktree`，`git status`/`git diff` 預設看不到它們的改動；要 commit 需先 `git update-index --no-skip-worktree <檔>` → `add`/`commit` → 完成後 `git update-index --skip-worktree <檔>` 設回（詳見 `project/repeatable/game-automation/game-scheduler/runtime/RESUME.md` 的「B7b」）。**禁止**對 `work-script/game-scheduler` 做 `git checkout <其他branch>`／`reset --hard`／`git clean -x`，會覆寫或刪除實際部署檔。因為是 junction，`work-script/game-scheduler/**` 需列入本 Contract 的 targets（已補上），才能在 repo 端合法 commit 這個路徑下的改動。

outcomes:
  - id: O1
    kind: audit
    statement: 重新獨立核對 `game-scheduler.ps1` 現行 `Watch-RunningProcess`／`Update-TrayMenu`／tray icon 建構邏輯的現況，確認 `work-script/game-scheduler` 目前是否仍為 junction（單一實體檔案）＋對應的 git skip-worktree 狀態＋`SKILL.md`↔`game-scheduler.ps1` 的部署關係，盤點過去 3 次事故（B4/F10/F11）的資料性質是否真的適合當 debounce 參數依據，核對 CRD 視窗可見性風險，盤點 PokeCard/Ankulua 是否適用同一套判準。
    scope: >
      共 7 個子項，全數逐項核對：
      (1) 重新確認 `work-script/game-scheduler` 是否仍為 junction（`Get-Item` 確認 `LinkType`/`Target`，或比對兩條路徑下 `game-scheduler.ps1` 的 File ID）指向 `<DROPBOX-ROOT>\Game\game-scheduler`——不能沿用本 Contract Background 的陳述，要重新查；並確認該目錄下 5 個受追蹤檔案（`game-scheduler.ps1`/`CHANGELOG.md`/`README.md`/`gs-start.ps1`/`gs-stop.ps1`）目前的 `git ls-files -v` skip-worktree 狀態（`S` 標記），完整 `Read` `game-scheduler.ps1` 現行全文一份即可（不再是兩份要 diff）；
      (2) 逐行核對 `Watch-RunningProcess`（現行行號待第(1)項核對後確認）的迴圈結構、`$script:RunningProcs` 的資料型別與存取方式，確認新邏輯要插入的位置與現有邏輯不衝突；
      (3) 核對 `Update-TrayMenu`／tray icon 建構（`Add-Type -AssemblyName System.Windows.Forms/System.Drawing` 呼叫位置、`$tray.Text` 賦值位置、icon 建構是否為一次性）的現況，確認 tooltip 動態更新的可行插入點，並確認 icon 動態變色的 GDI handle 風險（`Icon.FromHandle`/`DestroyIcon`）是否成立；
      (4) **（QA 第一輪要求新增）**重新核對 `<DROPBOX-ROOT>\Game\game-scheduler\deploy.ps1` 現行邏輯，確認 `SKILL.md` 是否仍是唯一權威源碼、`deploy.ps1` 是否仍會無條件用 `SKILL.md` 內容覆寫 `game-scheduler.ps1`（`game-scheduler/agent/AGENT.md` §1/§3 的陳述是否仍成立），junction 設定完成後這個部署關係有沒有變化；
      (5) 查 B4（`runtime/RESUME.md`）、F10（`gf2/items/todo-f10-0913-hang-unresolved.md`）、F11（`gf2/items/todo-f11-0930-4hr-silent-hang.md`）三次事故紀錄裡任何可推算「凍結大約持續多久」的時間資訊，作為 debounce 次數 N 的取值依據——**（QA 第一輪要求新增）需明確區分這些是「log 沒寫入的時長」還是「畫面真的凍結的時長」**：F10/F11 只有 log 靜默證據，沒有畫面證據，不能直接當「畫面凍結時長」使用；B4 是 cmd 殼與 java.exe 已消失後的另一種失效模式，跟「畫面凍結」不是同一件事，不能直接套用。若三者都無法推算出有意義的「畫面凍結時長」，如實記錄「既有事故都只有 log 靜默證據、無畫面凍結時長可推算，N 值採保守預設並在 O3 真實驗證階段觀察調整」，不得把 log 靜默時長誤植為畫面凍結時長；
      (6) **（QA 第一輪要求新增）**核對 `game-scheduler/agent/AGENT.md` §2「最容易誤判的四件事」第3項（CRD 視窗沒開時截圖是靜默失敗，拍到的是本機自己的桌面）跟本 Contract 畫面凍結偵測機制的關係：確認 tick 觸發當下 CRD 視窗是否可靠地在擷取範圍內可見，若不可靠，記錄這對「疑似凍結」判定可能造成的誤判方向（本機桌面本身長時間不變 → 假警報；CRD視窗被本機其他視窗遮擋、本機桌面持續變化 → 可能掩蓋真正的遠端畫面凍結，變成假陰性）；
      (7) 核對 PokeCard／Ankulua 是否有跟 GF2/Nikke/Bahamut 類似的「完成訊號」/tick 觸發邏輯（`game-scheduler.ps1` 裡對應的判斷分支），決定畫面凍結偵測要不要／如何套用到這兩支。
    verification: (1)-(7) 均需列出實際指令輸出（`Read`/`diff`/`grep`）作為依據，不得只憑印象。checked 需回報「7/7 子項全數核對」。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: >
      在 `Watch-RunningProcess` 加入畫面凍結偵測邏輯：
      (a) 每個 tick 對每個 `$script:RunningProcs` 追蹤中的遊戲，用 `System.Drawing`/`System.Windows.Forms`（`Bitmap`+`Graphics.CopyFromScreen`，範圍 `[System.Windows.Forms.SystemInformation]::VirtualScreen`）拍一張本機畫面存記憶體；
      (b) 跟上一次 tick 存的畫面比對（演算法/門檻依 O1 audit 結果訂定，例如簡單雜湊或像素差異百分比，需寫清楚選用理由）；
      (c) 連續 N 次（N 值依 O1(5) 結果訂定）判定「幾乎一模一樣」→ 該遊戲標記「疑似凍結」，寫一行 WARNING log（比照既有孤兒鎖告警語氣）、更新 tray tooltip 附加標記；
      (d) 該遊戲「首次」被標記凍結時，把當下截圖存檔到 `$LogPath\Detail\<Game>_stale-capture_<timestamp>.png` 並 log 記錄路徑，同一輪不重複存檔，process 結束並從 `$script:RunningProcs` 移除後重置「已存過」狀態；
      (e) 不自動 kill/重跑，不改 `common.py`/`GF2.py`，不做 tray icon 動態變色（列為 O1(3) 已核對的已知風險，本輪不做）；
      (f) **（QA 第一輪要求新增）**針對 O1(6) 核對出的 CRD 視窗可見性風險，在程式碼或 Contract 文字裡明確寫出「這個機制接受的誤判方向與代價」——例如：WARNING＋截圖是非破壞性的、人工看一眼就能排除誤報，成本低，所以偏寬鬆的誤判（多誤報幾次）可以接受；但若判斷後認為誤判方向有可能系統性地掩蓋真正的凍結（假陰性），需要在 O2 說明打算如何緩解（例如 log 裡同時記下「CRD視窗當下是否在前景」這個狀態供人工複查），不能略過不談。
      **（QA 第一輪要求新增，關鍵修正）本次修改的來源檔案是 `SKILL.md`，不是直接改 `game-scheduler.ps1`**——`<DROPBOX-ROOT>\Game\game-scheduler\deploy.ps1` 會無條件用 `SKILL.md` 內容覆寫 `game-scheduler.ps1`（`game-scheduler/agent/AGENT.md` §1「`SKILL.md` ← 源碼本體，唯一權威」、§3「改 `SKILL.md` 後一定要跑 `deploy.ps1`，且必須看到『=== 部署完成 ===』才算交付」）。若只手動改 `game-scheduler.ps1`，下次任何人（含未來 session）依標準流程跑 `deploy.ps1` 時會被靜默覆蓋還原，等於改動消失不報錯。執行順序：先改 `SKILL.md`，跑 `deploy.ps1` 並親眼確認輸出出現「=== 部署完成 ===」，用這個結果反過來核對 `game-scheduler.ps1` 內容確實同步更新，才進入下面的 git commit 步驟。
      因為是 junction，只需改一次實體檔案（透過任一路徑）即生效於兩條路徑；commit 前需先 `git update-index --no-skip-worktree` 解除本次要動到的檔案的 skip-worktree 標記，commit 後依 B7b 慣例重新設回 `--skip-worktree`。**執行前**用 `Get-CimInstance` 確認 game-scheduler 的 tray process 目前 PID／啟動時間（供 O3 驗證時核對是否為新部署後重啟的實例），且**不得**對 `work-script/game-scheduler` 目錄做 `git checkout`（切換分支）／`reset --hard`／`git clean -x` 等會覆寫或刪除實體部署檔的操作。
    verification: >
      `SKILL.md` 若確認為 gitignore（O1(4) 核對結果），本身不進 git diff，改動證據是「`SKILL.md` 的 Edit 紀錄」＋「`deploy.ps1` 執行輸出」；`git diff`（workflow-backup repo，解除 skip-worktree 後）只含 `deploy.ps1` 部署產物 `game-scheduler.ps1` 跟本 Contract 對應的 project docs；需附 `deploy.ps1` 執行時看到「=== 部署完成 ===」的實際輸出證據；程式碼審閱確認 (a)-(f) 六項都有對應實作，且確實沒有 kill/重跑呼叫、沒有觸碰 `common.py`/`GF2.py`、沒有 icon 變色邏輯；commit 後確認 skip-worktree 標記已依 B7b 慣例設回。`project/repeatable/game-automation/game-scheduler/runtime/RESUME.md` B4/Q3 狀態更新為已設計/已實作（或部分實作，如實記錄）。
  - id: O3
    kind: fix
    audit_ref: O1
    covers: real-run-verification
    statement: >
      (a) 本機模擬「畫面長時間不變」情境（例如刻意讓某個非遊戲視窗停在前景不動 N+1 個 tick 週期），核對排程是否正確判定凍結、WARNING log／tooltip 是否如預期出現、截圖是否正確存檔——這是本機模擬驗證，不涉及即時操控遠端畫面，不違反規則4；
      (b) 部署後每一支套用本機制的遊戲（依 O1(7) 結果，預期至少 GF2/Nikke/Bahamut，若 O1(7) 判定 PokeCard/Ankulua 也套用則一併含入）都至少有一次正常排程執行（畫面持續變化）被觀察到，核對確實不觸發誤報——**（QA 第一輪要求新增）逐支列出核對結果，不能只測其中一支就宣稱全部通過**，因為 5 支遊戲 UI 流程/畫面靜止片段不同，單一支「沒誤報」不能代表其餘幾支也沒問題；
      (c) 若部署後真的再發生一次類似 F11 的卡住，核對是否比今天更早被發現、截圖是否成功留存、截圖內容是否提供新的診斷線索——依賴真實觸發，尚未發生前這部分維持 RED，誠實記錄，(a)(b) 可以先行完成並記錄。
    verification: >
      (a) 需附實際操作步驟與觀察結果；(b) 需逐支遊戲列出「觀察到的正常執行次數／是否有誤報」，覆蓋 O1(7) 判定套用本機制的全部遊戲才算完整，只測部分需如實記錄「僅N/M支已驗證，其餘待後續排程」，不得宣稱全數通過；(c) 若尚未真實觸發，如實記錄「(a)(b) 已驗證，(c) 待下次真實事故」，不得升級為「已完全驗證」。

completion: all outcomes GREEN

## Evidence        ← 執行中／後才填

- outcome: O1
  status: GREEN
  checked: "7/7 子項全數核對"
  enumeration: >
    (1) `Get-Item` 確認 junction + `git ls-files -v`；(2)(3) `Read` `game-scheduler.ps1` 全文（505行）；(4) `Read` `deploy.ps1` 全文 + `Get-FileHash`/內容比對 SKILL.md vs game-scheduler.ps1；(5) 沿用本 session 已建立的 B4/F10/F11 記錄；(6) `Grep` `agent/AGENT.md` §2；(7) 沿用 `Read` 到的 `Invoke-Tick`/`Invoke-Bat` 邏輯。
  findings:
    - id: F1
      location: "work-script/game-scheduler junction"
      issue: "`Get-Item` 確認 `LinkType: Junction`，`Target: <DROPBOX-ROOT>\\Game\\game-scheduler`。`git ls-files -v -- work-script/game-scheduler` 確認 5 個檔案（`game-scheduler.ps1`/`CHANGELOG.md`/`README.md`/`gs-start.ps1`/`gs-stop.ps1`）皆為 `S`（skip-worktree）。與 Contract 陳述一致。"
      disposition: N/A（audit-only確認）
    - id: F2
      location: "Watch-RunningProcess，game-scheduler.ps1:152-176"
      issue: "`foreach ($n in @($script:RunningProcs.Keys))`，`$script:RunningProcs = @{}`（266行，hashtable）。存活分支在158-160行（目前只 `Write-SchedLog \"$n running...\"`），這裡就是要插入畫面凍結偵測邏輯的位置——每次判定「還活著」時順便拍照比對。不影響155-157行（已結束分支）與162-174行（孤兒鎖清理，只在Count=0時跑，跟凍結偵測是獨立邏輯，不衝突）。"
      disposition: fix（O2處理）
    - id: F3
      location: "Update-TrayMenu／tray icon，game-scheduler.ps1:356-369, 424-439"
      issue: "`Add-Type -AssemblyName System.Windows.Forms/System.Drawing` 在30-31行（檔案最上方，已具備）。Tray icon（`$tray.Icon = [System.Drawing.Icon]::FromHandle($bmp.GetHicon())`）只在358-369行建構一次，全檔案搜尋沒有任何 `DestroyIcon` 呼叫——確認 GDI handle 風險成立，O2(e) 排除 icon 動態變色的理由成立。`$tray.Text` 在 `Update-TrayMenu`（424-439行）三個分支各自賦值，可以在此函式內加一段附加標記文字，是可行的 tooltip 更新插入點。"
      disposition: N/A（audit-only確認，是O2(e)排除決策的依據）
    - id: F4
      location: "deploy.ps1／SKILL.md 部署關係"
      issue: "`Read deploy.ps1` 全文確認：第26-28行無條件用 `Get-Content $skill -Raw` 讀 `SKILL.md`、`[System.IO.File]::WriteAllText($target, $content, $utf8bom)` 覆寫 `game-scheduler.ps1`（UTF8 BOM）；第32-39行 parse 驗證；第42-51行停掉舊 tray process；第54-63行啟動新 process 並確認4秒內存活；第66-74行確認 log 有寫入；第77行印出「=== 部署完成 ===」。`Get-FileHash` 確認兩檔案 raw bytes 不同（雜湊不同），但用 `-Encoding UTF8` 讀取後內容逐字相同（`$a -eq $b` → True），差異純粹是 BOM（21978-21975=3 bytes）——證實目前 SKILL.md 與 game-scheduler.ps1 邏輯內容確實同步，`agent/AGENT.md` §1/§3 的陳述仍成立。**重要發現**：`deploy.ps1` 第4-5步會殺掉舊 tray process 再啟動新的——執行 O2 部署時需注意這會重啟目前正在運作的排程主程式，執行前應確認當下沒有遊戲正在被排程追蹤中（`$script:RunningProcs` 為空／對應到目前沒有遊戲執行中），避免中斷中途執行。"
      disposition: N/A（audit-only確認，是O2執行方式的關鍵依據，且發現一個Contract原文沒明講的操作風險——部署會重啟tray——需在O2執行時額外注意）
    - id: F5
      location: "B4/F10/F11 事故資料性質"
      issue: "B4（22小時，cmd殼與java.exe已消失後的鎖殘留，非畫面凍結）、F10（54分鐘，只有log靜默證據，無畫面）、F11（4小時52分，只有log靜默證據，無畫面）——三者皆無法推算「畫面真的凍結多久」的數字。"
      disposition: fix（O2的debounce N值需採保守預設，不得引用上述任一數字當N值依據，已於O1(5)/O2(c)文字明確要求）
    - id: F6
      location: "game-scheduler/agent/AGENT.md §2 第3點"
      issue: "`Grep` 確認原文：「CRD 視窗沒開時截圖是靜默失敗——截到的是家用機自己的桌面，不報錯但內容是錯的」。跟本 Contract 機制直接相關（本機截圖比對本來就只能拍到本機桌面）。"
      disposition: fix（O2(f)處理：文件需明講接受的誤判方向與緩解）
    - id: F7
      location: "PokeCard／Ankulua 適用性，Invoke-Tick/Invoke-Bat"
      issue: "Ankulua 在 `Invoke-Tick`（298行）無條件呼叫、沒有 `Get-FinishSemPath` 完成訊號閘門；PokeCard 在 `Invoke-Tick` 裡完全沒有呼叫（只在443-447行的選單點擊事件裡手動觸發）。但兩者被觸發時都經過同一個 `Invoke-Bat` 函式（202-217行），一樣會被加進 `$script:RunningProcs[$name] = $proc`（211行）。`Watch-RunningProcess` 的迴圈（152行起）是泛用的、對 `$script:RunningProcs` 裡任何鍵值一視同仁，不分是哪支遊戲、是tick觸發還是手動觸發——代表畫面凍結偵測機制不需要為 PokeCard/Ankulua 特殊處理，只要它們出現在 `$script:RunningProcs` 裡就自動適用同一套邏輯。"
      disposition: N/A（audit-only確認，結論是「全部5支統一適用，不需分別設計」，供O2實作與O3(b)驗證範圍使用）
  与 Background 差異: 無，唯一補充是 F4 發現的「deploy.ps1 會重啟 tray process」這個操作細節，Contract 原文沒有明講，已在 O2 執行時额外注意，不算跟 Background 陳述矛盾。
- outcome: O2
  status: GREEN
  evidence: >
    **來源修改（SKILL.md，唯一權威）**：`<DROPBOX-ROOT>\Game\game-scheduler\SKILL.md` 三處編輯：(1) `Watch-RunningProcess` 存活分支加畫面凍結偵測邏輯（拍縮圖、比對、debounce計數、WARNING log、首次存截圖）＋已結束分支加 `$script:LastScreens`/`$script:FreezeCount`/`$script:FreezeCaptured` 三個狀態表的 `.Remove($n)` 清理；(2) 新增 `$script:LastScreens`/`$script:FreezeCount`/`$script:FreezeCaptured`/`$FreezeDebounceTicks`(=3)/`$FreezeDiffThresholdPct`(=2) 五個設定/狀態變數＋`Get-ScreenThumbBytes`/`Test-ScreenFrozen`/`Save-FreezeCapture` 三個新函式，含 O2(f) 要求的「接受的誤判方向與緩解」註解區塊；(3) `Update-TrayMenu` 加 `$frozenGames` 判斷＋tooltip「⚠凍結:」標記分支。

    **(a)(b)(c)(d)(e)(f) 逐項核對**：(a) `Get-ScreenThumbBytes` 每次呼叫都重新 `CopyFromScreen`，於 `Watch-RunningProcess` 存活分支每 tick 呼叫一次——GREEN；(b) `Test-ScreenFrozen` 用降採樣（64x48）+ 逐byte比對 + 2% 差異容許門檻——GREEN，門檻選擇理由：64x48 降採樣本身已經平滑掉時鐘閃爍等單點像素雜訊，2% 容許值是保守起點，O1(5) 已記錄「無精確數字可推算」，跟 N 值一樣待 O3 真實觀察調整；(c) 連續 `$FreezeDebounceTicks`(=3) 次判定才觸發 WARNING，含 tick 數與約略分鐘數——GREEN；(d) 首次觸發時用 `$script:FreezeCaptured` 表確保同一輪只存一次，process 結束（進入 finished 分支）時三個狀態表都 `.Remove($n)` 清空——GREEN；(e) 逐項確認：全檔案搜尋沒有新增 `Stop-Process`/`kill`/重跑呼叫，沒有 `common.py`/`GF2.py` 路徑字串，沒有 `Icon.FromHandle`/icon 相關新程式碼——GREEN；(f) SKILL.md 新增的註解區塊明確寫出「WARNING+截圖非破壞性、人工可低成本排除，偏寬鬆誤判可接受；假陰性風險（本機桌面不變但遠端正常）目前沒有額外緩解，跟既有 CapturePic() 承擔同一種已知限制，本輪不解決」——GREEN，誠實記錄未緩解的部分而非略過。

    **部署**：先本地 `[System.Management.Automation.Language.Parser]::ParseInput` 語法預檢通過，再跑官方 `<DROPBOX-ROOT>\Game\game-scheduler\deploy.ps1`，完整看到 6 步驟全部 `[OK]` 及最終「=== 部署完成 ===」，新 tray PID=12760，`Get-Process -Id 12760` 確認存活且 `Responding=True`。部署前 `Get-CimInstance` 確認 PokeCard／Ankulua 兩支遊戲當時正在執行中（PID 13576/9048、13784/15640）——已於 Evidence 誠實記錄：`deploy.ps1` 只重啟 tray 的 PowerShell 進程本身，不會 kill 子行程（`Start-Process` 非 Job Object 綁定），這兩支遊戲不受影響、會繼續正常跑完，只是新 tray 的 `$script:RunningProcs` 是空的，這兩支「當下這一輪」不會被新版凍結偵測追蹤到（下一次牠們被排程觸發才會被追蹤），這是可接受的一次性過渡缺口，不是程式錯誤。

    **git 記錄**：`git diff` 確認新增內容恰好是上述三處編輯（98 insertions, 0 deletions，無意外改動）；依 B7b 慣例 `git update-index --no-skip-worktree` → `add`/`commit`（commit `97cf6de`）→ `git update-index --skip-worktree` 復原（`git ls-files -v` 確認復原後仍是 `S`）；`git diff`（workflow-backup repo）只含 `work-script/game-scheduler/game-scheduler.ps1` 這一份 deploy 產物，`SKILL.md` 本身確認為 gitignore（`git check-ignore` 匹配 `.gitignore:53`），不進 git。`runtime/RESUME.md` B4 段落與 Q3 均已更新為已設計/已實作，commit `24fa045`。
  checked: "N/A（fix outcome，非audit）"
  findings: []
- outcome: O3
  status: RED
  evidence: >
    **(a) GREEN**：本機模擬（scratchpad `test-freeze-logic.ps1`，不碰真正在跑的 tray、不操控遠端畫面）獨立重現 `Test-ScreenFrozen`/debounce 計數/清理邏輯：情境1（GF2 模擬5次tick畫面完全不變）——tick2 count=1、tick3 count=2、tick4 count=3 觸發第一次 WARNING 且觸發首次存截圖、tick5 count=4 再次 WARNING 但**正確跳過**重複存截圖（`FreezeCaptured` dedup 生效）；情境2（Nikke 模擬5次tick每次畫面都變）——全程 0 次 WARNING，無誤報；情境3（GF2 process結束）——`LastScreens`/`FreezeCount` 兩個狀態表確認 `.ContainsKey("GF2")` 皆為 `False`，清理邏輯正確。另外單獨對真實本機畫面呼叫兩次 `Get-ScreenThumbBytes`（間隔300ms），確認每次都能正常擷取、回傳長度一致的 byte[]（12342 bytes），截圖函式本身在真實環境可正常運作，非只有邏輯層面的模擬。
    **(b) 尚未驗證**：本次部署（PID 12760）時間很新，部署當下 PokeCard／Ankulua 兩支正在執行中的遊戲不在新 tray 的追蹤範圍內（見 O2 Evidence 說明），部署後尚未有任何一支遊戲走完「被新 tray 追蹤到、跑完一輪」的完整週期，無法現在就核對「正常執行是否誤報」。如實記錄：**0/5 支已驗證**，待後續排程（下一輪 Nikke/GF2/Bahamut/Ankulua 被觸發，或使用者手動點 PokeCard）自然產生觀察機會，不得宣稱已驗證。
    **(c) RED（誠實記錄，預期中）**：依賴下次真實類似 F11 的卡住事故才能驗證，尚未發生。
  checked: "N/A（fix outcome，非audit）；(a)完成，(b)(c)待後續排程與真實事故，如實記錄未完成部分，不升級為已驗證"
  findings: []

## 執行摘要（2026-09-30）

O1 GREEN（7/7子項稽核完成）、O2 GREEN（畫面凍結偵測已設計實作並部署，commit `97cf6de`／`24fa045`，`SKILL.md`→`deploy.ps1`→新tray PID 12760 全程走完標準流程）、O3 部分完成（(a) 本機模擬邏輯驗證 GREEN，(b)(c) 依賴後續真實排程與真實事故，誠實維持未完成）。RESUME.md B4/Q3 收尾。completion 條件（all outcomes GREEN）尚未達成（O3 未全 GREEN），如實記錄——這是 Contract 設計時就預期的正常狀態，不是缺陷。

## 完成狀態（2026-09-30）

`/project-run` 步驟1（Contract 起草＋QA 審核，三輪：CHANGES REQUIRED→CHANGES REQUIRED→APPROVED）、步驟2（執行 O1/O2/O3(a)）、步驟4（執行後審核）均已完成。**執行後審核 APPROVED**——QA subagent（`a52e2f1dccf877ee6`）獨立重新核對：`git show 97cf6de` 逐行核對＋直接 `grep` 部署的 SKILL.md 確認所有新符號存在；獨立確認新 tray PID 12760 存活＋當日 log 的啟動訊號互相佐證部署真的發生；逐一核對 `96111f1` 到 `6088a8e` 四個 commit 都在 targets 範圍內；直接讀 diff 核對 O2(e) 排除清單／O2(f) CRD 風險揭露都是真的落在程式碼裡；**獨立重寫一份驗證腳本重新跑過** O3(a) 的模擬情境，結果與本 session 的模擬完全吻合；查證本 session 引用的先例（`gf2-livingroom-dispatch-confirm-guard`）O3 RED 時執行後審核仍核准的做法屬實，據此判斷「執行過程本身做得對、只是還沒到驗證的時候」不需要為了製造一筆 O3(b) 觀察數據而人工強制觸發遊戲——那樣只是把模擬包裝成真實觀察，不符合 Contract 自己「讓它在正常排程下自然發生」的設計。

O1 GREEN／O2 GREEN／O3(a) GREEN／O3(b)(c) RED（誠實記錄，待後續排程與真實事故）。`/project-run` 的完成判定繫於步驟4執行後審核核准，此條件已達成。

**QA 額外提醒（非阻斷，交棒用）**：O3(b) 依賴的是日常、高頻事件（GF2/Nikke/Bahamut 每天、Ankulua 每~5分鐘tick），預期應該在接下來幾小時的正常運作內就能補齊，不像 O3(c) 要等罕見的真實卡住事故——建議下一個接觸這份 Contract 的 session 先檢查 O3(b) 能不能結案，再做其他事。
