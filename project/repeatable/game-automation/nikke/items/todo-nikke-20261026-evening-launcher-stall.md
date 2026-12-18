# nikke-20261026-evening-launcher-stall（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/nikke-20261026-evening-launcher-stall`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/nikke-20261026-evening-launcher-stall/`（21 個文字檔）。
- 未帶入：1 個圖片或超過 1 MB 的檔案，原件留在已封存的舊備份資料夾。
- 個資已換成佔位符。

---

# nikke-20261026-evening-launcher-stall

任務：處理 item [todo-2026-10-26-evening-launcher-not-starting-then-silent-hang](../../project/repeatable/game-automation/nikke/items/todo-2026-10-26-evening-launcher-not-starting-then-silent-hang.md)（2026-10-26 晚班 Nikke 遊戲不在、launcher 連試 13 次沒出現、重啟遠端兩輪、20:23:28 起 log 靜默至 23:02）。

governance 判定（project-run §0.5）：屬既有 repeatable 專案 `project/repeatable/game-automation/nikke/`，沿用，不建 one-shot；不需 close-one-shot。記錄一律寫該專案 items／STATE／runtime/PROCESS_LOG，不寫 MEMORY。

## 已發生的前置動作（事實，非本 Contract 義務；O1 必須把它們寫成「證據遺失」）
- 23:07 使用者指示停掉卡住的 Nikke：程序樹 cmd 15140／java 21160、18376 被終止，孤兒 `...\Ankulua\0AutoLog\RemoteRun_lock.txt`（19:41:19 建立）被手動刪除。
- 因此「卡住當下的 java 執行緒傾印」與「卡住當下的本機／遠端畫面」**已不可再取得**，不是「沒查」。
- 佐證：`Ankulua_2026-10-26_Log.txt` 有 `23:08:04 Script start.`、`23:08:04 RemoteRun_lock.txt created.`、`23:08:16 RemoteRun_lock.txt deleted.`、`23:08:16 Script done.`（已開檔看過）。
- 23:10:46 實測：`RemoteRun_lock.txt` Test-Path = False，無 java 行程。

## 共用基準（Contract 內各處引用）
- SKL＝`<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new`（腳本根目錄）；RUN＝`SKL\SKL`（內有 `runsikulix.cmd`、`Nikke.bat`；排程器實際用 `Nikke.bat`：`cd /d RUN` 後 `runsikulix.cmd -r ..\Nikke.sikuli`）；LOG＝`<DROPBOX-ROOT>\Game\Ankulua\0AutoLog`（由 `libs\common.py:41` `LogPath = BasePath\Ankulua\0AutoLog` 確認）；DETAIL＝`LOG\Detail`。
- 方法文件實際路徑：`<LEGACY-BACKUP-REPO>\project\repeatable\game-automation\sikulix-maintain-method\sop-default-fix-flow.md`、同目錄 `sikulix-maintain-checklist.md`、`sikulix-maintain-method.md`。
- 標記行：`SKL\Nikke.sikuli\Nikke.py:1649` 字串為 `# ----------------------------- game run`（2026-10-26 23:1x 實測）。

## Contract
objective: 查證 10-26 晚班三個獨立症狀（遠端遊戲被關、launcher 不出現、20:23:28 後靜默）各自有哪些 log／原始碼／畫面證據，並以一個只診斷的 O2 探針新函式（不接線）單跑取得「launcher 指令送出後遠端畫面」的證據；另依 2026-10-27 使用者授權（「做b」），O4 新增靜默傾印看門狗並以一行接進主流程，讓下次卡住時查得到卡在哪；三個症狀的成因無法由現有證據判定者一律 defer，不宣稱任何一個已處理。
inherits: project/repeatable/game-automation/nikke/（agent/AGENT.md、PROJECT.md、STATE.md）；project/repeatable/game-automation/sikulix-maintain-method/ 的 sop-default-fix-flow.md、sikulix-maintain-checklist.md、sikulix-maintain-method.md
targets:
  - plans/nikke-20261026-evening-launcher-stall/**（含 evidence/**）
  - project/repeatable/game-automation/nikke/items/todo-2026-10-26-evening-launcher-not-starting-then-silent-hang.md
  - project/repeatable/game-automation/nikke/STATE.md
  - project/repeatable/game-automation/nikke/runtime/PROCESS_LOG.md
  - <DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\Nikke.sikuli\Nikke.py（只在 :1649 標記行之前新增連續函式區塊（O2 探針與 O4 看門狗），以及 O4 授權的主流程一行呼叫）
  - <DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\NikkeLauncherProbeTest.sikuli/**、NikkeStallWatchdogTest.sikuli/**（暫時單跑資料夾，測完刪除）
  - <DROPBOX-ROOT>\Game\Ankulua\0AutoLog\Detail\*_StallDump.txt（O4 傾印檔）
  - <DROPBOX-ROOT>\Game\Ankulua\0AutoLog\Detail\**（單跑產生的 log 與截圖）
  - <DROPBOX-ROOT>\Game\Ankulua\0AutoLog\RemoteRun_lock.txt（單跑建立並釋放，結束時須不存在）
  - D:\GameKnownGood\Nikke\**（known-good.ps1 快照）
  - 單跑可能寫入的日標記 `Nikke_*` 檔（若新增，列入 Evidence 並說明；預期零新增，因新函式不呼叫 CheckDailyFinish）
outcomes:
  - id: O1
    kind: audit
    statement: 三個症狀各自的可得證據被窮盡列出並寫進 `evidence/O1-findings.md`：Q1＝10-26 17:46:00～19:41:19 遠端遊戲／遠端桌面分頁為何不在；Q2＝19:42～20:18 兩輪 launcher 迴圈（RunCMD cmd 共 27 次）的畫面證據與 EnterGame／RunCMD／OpenRemote 原始碼條件；Q3＝20:23:28 後第一個未印 log 的呼叫（BackTitle :186 起）的原始碼層面可能阻塞位置。
    scope: 三項，總量固定如下（Evidence 開頭以指令重跑確認，數字不符即停下回報，不得改 scope 來湊數）：
      (S1) 頂層 log 檔 7 個＝`Get-ChildItem LOG -File | ? Name -match '2026-10-26'` → Ankulua_、Bahamut_、game-scheduler_、GF2_、Nikke_、PokeCard_（皆 `_2026-10-26_Log.txt`）與 `game-sync_2026-10-26.log`（含 game-sync，不排除）。
      (S2) 截圖 20 張＝`Get-ChildItem DETAIL -File -Filter *.png | ? LastWriteTime -ge '2026-10-26 19:41:00' -and -le '2026-10-26 20:30:59'`（23:1x 實測 20；非遞迴；以 LastWriteTime 為準）。
      (S3) 函式 8 個，逐一讀、寫行號：utility.py `CloseRemote:40`、`OpenRemote:46`、`RunCMD:105`、`RebootRemoteByChrome:128`；Nikke.py `EnterGame:89`、`BackTitle:148`；common.py（路徑 `SKL\libs\common.py`）`pic_click:219`；另加 utility.py `RunCMDexe:88`。
    預寫 disposition（執行前先定，Evidence 只能核對、不得事後改成 fix 來湊 O2）：Q1 無證據可判成因 → defer；Q2 無畫面證據、單跑只能補一次 → defer（O2 結果不得被讀成成因）；Q3 無執行緒傾印（已被終止，見前置）→ 只列「原始碼層面可能性」，不斷言實際卡點 → defer。
    verification: (1) Evidence 以指令輸出證明 S1=7、S2=20、S3=8（enumeration 貼檔名／行號清單）；checked 必須等於這三個數字；(2) `O1-findings.md` 含 Q1／Q2／Q3 三節，每節固定小標「事實／不能說／證據遺失」，沒有證據者明寫「沒有證據」；Q3 明寫「沒有執行緒傾印可用，只列原始碼層面可能性」；(3) 每條事實後附 `檔名:行號` 或 `檔名＋HH:MM:SS`，QA 抽樣至少 6 條開檔核對（Q1、Q2、Q3 各至少 2 條）；(4) 禁語：`O1-findings.md` 對 `Select-String '已修復|已解決|已排除|問題解決|完成確認|根因|原因是'` 命中 0；(4b) S2 的 20 張在 Evidence 分兩組列出：Nikke 相關 8 張（195600、195621、195622、200225、200230、201736、201756、201759 開頭者，以實測清單為準）與 GF2 相關 12 張（`GirlsFrontline*`，19:46～20:30）；GF2 組標「與 Nikke 症狀的關係：不能說」；Q3「事實」記：Nikke 靜默期間（20:23:28 後）Detail 仍有 GF2 截圖（20:25:43、20:28:26、20:28:42、20:30:24、20:30:34），不據此推論原因；Q2「事實」記 `RunCMD need check` 每輪被命中（附 log 行）。(5) 「證據遺失」節列出：java 執行緒傾印、卡住當下畫面（23:07 終止所致）、`method="exist"` 失敗無截圖。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: Nikke.py 在 :1649 標記之前新增一個診斷用新函式 `LauncherStartProbeNew()`，未接進主流程；以暫時單跑資料夾 `NikkeLauncherProbeTest.sikuli` 單跑一次，取得 launcher 指令送出後的遠端畫面證據。
    新函式規格（寫死，執行不得擴張）：
      (1) 只呼叫：`exists`、`common.CapturePic`、`savelog`、`utility.RunCMD`（恰一次）。對照生產路徑 `Nikke.py:100` `utility.RunCMD(r"C:\NIKKE_HMT\Launcher\nikke_launcher_hmt.exe",10)`：指令字串與 idle=10 相同。不呼叫 EnterGame／BackTitle／RebootRemote／RebootRemoteByChrome／CloseRemote／ExitAPP／RunCMDexe／OpenRemote（OpenRemote 由單跑 harness 呼叫，不在新函式內）。
      (2) 流程：先判斷與 EnterGame :93 對齊的「遊戲已在跑」條件——`exists("1722238017424.png")`（預設等待，同 :93）為真，或 `exists("1722237985536.png",0)` 為真（launcher 已在）→ 記 `LauncherProbe PreExisting`、不送指令、回 `"pre"`（終態 S3）；否則 `CapturePic` 一張前態（保留理由：證明送指令前遠端是何畫面）→ `RunCMD` 一次 → `exists("1722237985536.png",10)`（N=10，對應生產路徑 `Nikke.py:101` `common.pic_click("1722237985536.png", sec=10, method="exist", delay=2, click_away=True)`）→ 不論有無都 `CapturePic` 一張後態（保留理由：O1-Q2 缺「指令後畫面」）→ 記 `LauncherProbe Found/NotFound` → 回 `"found"` 或 `"notfound"`。零迴圈、零重試。已知差異（Evidence 明寫）：探針用 `exists`，不做 `delay=2` 與 `click_away=True`，故探針不會像生產路徑那樣點掉 launcher 周邊；只觀察出現與否。
      (3) 截圖張數：新函式內 CapturePic 恰 2 處。
      (4) 已知 RunCMD 內部副作用（utility.py:105–:126，屬預期，不算異常）：先 `pic_click("1734311968999.png", sec=60)`（最長等 60 秒）；找不到 → 記 `RunCMD Fail:<cmd>`、不輸入；找到 → sleep 3、`slow_type`、sleep 3、Enter、sleep(idle)；結尾兩個 `exists(...,3)`：`1778741708239.png`／`1783776995195.png` 找到會記 `RunCMD need check` 並點擊。10-26 晚班主 log 每輪 `RunCMD need check` 即此二圖被命中（O1-Q2 的「事實」必須明寫「每輪被命中」並附 log 行）。
    單跑前置條件（缺一不單跑；任一不成立就停下回報、不重試、不終止任何行程）：
      (a) `Test-Path LOG\RemoteRun_lock.txt` = False，且 `Get-CimInstance Win32_Process` 無帶 `-r` 的 sikulix java（排程器的 Nikke／Ankulua 沒在跑）；lock 存在就不單跑、不等待（`common.Semaphore(file,"wait")` 是無逾時的 `while exists: sleep(60)`，common.py:623–:629，故 harness 不呼叫 `wait`）。harness 寫法：先 `Semaphore(semaphore_file,"exists")`，為真就 `savelog` 後直接結束（不強殺、不刪 lock）；為假才 `Semaphore(...,"lock")`（原子 `O_CREAT|O_EXCL`）→ 新函式 → `finally` 內 `"release"`。排程器每 5 分鐘一次，單跑持有 lock 期間它會記 `skip`（依據：`game-scheduler_2026-10-26_Log.txt:14` `[23:06:42] Nikke skip: already running`）；單跑結束後用 `game-scheduler_2026-10-26_Log.txt` 核對單跑期間沒有 Nikke／Ankulua 被啟動，輸出貼 Evidence；
      (b) 改 Nikke.py 前後各查一次：無「不帶 `-r` 的 `sikulix.jar`」java／javaw（SikuliX IDE 未開）；有則 `CloseMainWindow()` 正常關閉，出現存檔提示就停下問使用者，不強殺；兩次輸出貼 Evidence；
      (c) 快照：`& "<WORK-SCRIPT>\sikulix-known-good\known-good.ps1" -Action snapshot -Script Nikke -Date 2026-10-26`，Evidence 記實際資料夾名與被輪替刪除的最舊快照；
      (d) 遠端現況：harness 的 `OpenRemote()` 成功；程式判定＝新函式內的 `pre` 分支（`1722238017424.png` 或 launcher 圖已存在就不送指令），另外我開啟前態畫面檔核對；任一顯示遠端已有 launcher／遊戲，結果記為 S3 並詢問使用者；
      (e) 改檔與單跑之間若 Nikke.py 的 LastWriteTime 被他人改動，重做 verification (a)。
    單跑終態（先寫定）：S1＝回 `found`（launcher 出現）；S2＝回 `notfound`（指令後 10 秒仍無 launcher，兩張截圖皆存在，且 log 無 `RunCMD Fail:`）；S3＝前置 (a)(d) 不成立、回 `pre`、或單跑 log 出現 `RunCMD Fail:`（Run 對話框圖 60 秒找不到＝沒輸入指令），皆視為未送出指令（回報使用者，不算 O2 完成，不重試）。S1、S2 皆為 GREEN；兩者「能說／不能說」：只能說「這一次單跑指令後遠端畫面如截圖」，不能說這就是 19:42–20:17 失敗的原因，也不能說 launcher 現在沒問題。
    verification:
      (a) 比對（在 O2 改檔完成、O4 尚未改檔的狀態下做）：兩邊 `Get-Content -Encoding UTF8` 後有序 `fc.exe /n`（原始快照 `D:\GameKnownGood\Nikke\<快照名>\Nikke.sikuli\Nikke.py` vs 現行）：零刪除、零修改，新增行為單一連續區塊且結尾行號 < 現行 game run 標記行；Evidence 寫「現行行數＝快照行數＋新增行數」兩數字與算式；標記字串 `# ----------------------------- game run` 位於新增區塊之後，且其後每一行與快照零差異。此狀態確認後立即存 `evidence/Nikke.after-O2.py` 作 O4 的比對基準；O4 改檔後，O2 的區塊須仍與基準一致（由 O4(a) 的 fc 證明）；
      (b) `Select-String "#TMP|#DBG"` 命中行集合與快照相同；`Select-String "CapturePic"` 現行筆數＝快照筆數＋2，新增的 2 筆各在 item 寫保留理由（SOP 7.5）；
      (c) 不接線：`Select-String "LauncherStartProbeNew" Nikke.py` 命中恰 1（僅 `def` 行）；新函式區塊內 `Select-String "RebootRemote|CloseRemote|ExitAPP|RunCMDexe|EnterGame|BackTitle|OpenRemote|while "` 命中 0；`RunCMD(` 命中恰 1；
      (d) 編譯／啟動：單跑指令＝`Start-Process cmd -ArgumentList '/c cd /d RUN & call runsikulix.cmd -r ..\NikkeLauncherProbeTest.sikuli > <scratchpad>\probe_out.txt 2>&1' -WindowStyle Hidden`（`runsikulix.cmd` 位於 RUN，與排程器 Nikke.bat 同款；帶 `-r` 的 java 不算 IDE，與 (b) 的檢查條件一致）；Evidence 貼實際展開後的絕對路徑（RUN、scratchpad 不得留占位字串）；`Start-Process` 立即返回，故先等到主 log 出現 `LauncherProbeTest End` 且無帶 `-r` 與 `NikkeLauncherProbeTest` 的 java 行程，才讀 `probe_out.txt`；判定＝`probe_out.txt` 無 `SyntaxError|Traceback`，且 log 出現下一項；
      (e) 單跑 log：主 log 與 Detail 出現 `LauncherProbeTest Start` 與 `LauncherProbeTest End`（含 Result 值；Detail 檔名依 `Nikke_<savelog 第二參數>_<日期>_Log.txt` 規則，以實際產生為準，用 `Get-ChildItem` 差集列出）；`DETAIL` 下有該次 2 張截圖，實際用 Read 開啟看過，Evidence 寫畫面所見（桌面／launcher／遊戲／錯誤框）；
      (f) 收尾：單跑結束後 `Test-Path LOG\RemoteRun_lock.txt` = False；暫時資料夾刪除後**連續每 5 秒輪詢 `Test-Path` 60 秒（12 次）全為 False**（Dropbox 同步曾還原已刪資料夾，見 10-26 參考計畫 G1），輸出貼 Evidence；改檔後 IDE 檢查結果貼 Evidence；遠端機單跑後狀態（launcher／遊戲是否仍開著）寫進 Evidence 並告知使用者；告知使用者可重新開啟 SikuliX IDE；
      (g) 單跑前 `Get-ChildItem LOG\Detail` 篩今日 Nikke 單跑檔的清單與單跑後差集寫進 Evidence，證明新增的只有預期檔案；`SKL\NikkeMissionFlowTest.sikuli`（既有，Dropbox 還原所致，非本次新增、非本計畫 targets）與其他舊 `*Test.sikuli` 不動，差集中註明。
  - id: O4
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    authorization: 2026-10-27 使用者在「（Q3）要不要加診斷，讓下次卡住時查得到卡在哪」的選項中回覆「做b」＝授權新增診斷函式並接進主流程（僅此一處接線，不含 O2 的探針、不含任何修法）。
    statement: 針對 Q3（20:23:28 後靜默、事後無執行緒傾印）：Nikke.py 在 :1649 標記之前新增一個連續新函式區塊 `StallWatchdogNew(stall_sec=900, poll_sec=30)`；它啟動一條 daemon 執行緒，每 `poll_sec` 秒檢查 `common.LogFile` 與 `common.LogDetailFile` 兩個檔的 LastWriteTime（取較新者，以 `getattr(common, ..., None)` 讀取、檔不存在視為無資料）；若距今超過 `stall_sec`，就把「全部 Java 執行緒堆疊（`java.lang.Thread.getAllStackTraces()`，用 `.entrySet()` 迭代，並列出每條執行緒的 `isDaemon()`）」與「Jython 各執行緒目前行（`sys._current_frames()` 加 `traceback.format_stack`，`hasattr` 不成立就在檔內寫明「無法取得 Python frames」）」寫進 `LOG\Detail\<HHMMSS>_StallDump.txt`；同一段靜默最多傾印 2 次（約 `stall_sec` 與 `2*stall_sec`），之後任一檔的 mtime 變新就重新計算。**看門狗不呼叫 `savelog`／`write_log`，不寫 `LogFile`／`LogDetailFile`，只寫自己的傾印檔**（原因：`savelog` 是「讀整檔、插第一行、整檔覆寫」且無鎖〔common.py:77–:90、:130–:137〕，兩個執行緒同時寫會吃掉主程式的一行 log；同時避免看門狗自己的寫入重置靜默計時）。主流程只多一行呼叫 `StallWatchdogNew()`，放在 `common.Semaphore(semaphore_file, "lock")` 之後、`savelog(1,'Nikke','Start...` 之前。不改任何既有函式；整個執行緒本體包在 try/except，例外時把例外文字寫進傾印檔後結束該執行緒、不中斷主程式；不點、不截圖、不呼叫任何遊戲操作，不殺行程。
    新函式規格（寫死，執行不得擴張）：只用 `os.stat`（包在 try/except，取不到視為無資料；不使用 `os.path.exists`）／`time`／`threading`／`sys`／`traceback`／`java.lang.Thread`／`open(...,'w')`；區塊內 `Select-String "exists\(|click|pic_click|CapturePic|RunCMD|Semaphore|savelog|write_log|exit|kill|taskkill"` 命中 0（`exists\(` 同時涵蓋 SikuliX `exists(` 與 `os.path.exists(`）；執行緒必須 `setDaemon(True)`；函式名在 Nikke.py 出現恰 2 次（`def` 行與主流程呼叫行）。已知限制（寫入 item「不能說」）：看門狗從 `Semaphore lock` 之後啟動，涵蓋不到 lock 之前的無限等待（例如被 Ankulua 擋住）。
    單跑前置條件：同 O2 (a)(b)(c)(e)（lock 不在且無 `-r` java、IDE 檢查、快照、改檔期間 LastWriteTime 檢查）；不需 OpenRemote、不碰遠端。**執行時序（O2、O4 同一個空檔時，順序寫死）**：1 原始快照；2 改 O2 區塊（改檔前後各做 IDE 檢查）；3 O2(a)～(c) 的 fc 比對，存 `evidence/Nikke.after-O2.py` 作「O2 後基準」；4 O2 探針單跑（含 O2 的收尾）；5 才改 O4（區塊＋一行接線；改檔前後再各做一次 IDE 檢查，並重新確認 lock 不在、無 `-r` java）；6 O4(a)(b)(c)，對「O2 後基準」比對；7 O4 的能力預檢與 harness 單跑。O2 的 (e)「LastWriteTime 被他人改動」只在步驟 2～4 之間檢查，步驟 5 的改檔是本計畫自己的改動，不算違反。Evidence 寫兩段算式（O2：原始＋O2 區塊行數；O4：O2 後基準＋O4 區塊行數＋1）。若 O2 單跑因前置不成立而未做，O4 的基準退為步驟 3 之後的狀態並在 Evidence 說明。實作時 O4 區塊的註解與識別字避免出現 `exit` 字樣（禁用正規式會命中）。
    單跑前先做**能力預檢**（5 秒 harness，不碰遠端）：實測 `hasattr(sys,'_current_frames')`、`java.lang.Thread.getAllStackTraces()` 可迭代、`threading.Thread.setDaemon` 可用，輸出貼 Evidence；`_current_frames` 不可用時 S1 改用下方「受限 GREEN」條件。
    單跑方式：暫時資料夾 `NikkeStallWatchdogTest.sikuli`，harness 沿用 O2 的 `exec Nikke.py 至標記行` 與 `Semaphore exists→lock→release`；階段 A：以 `stall_sec=60, poll_sec=10` 呼叫，並在 90 秒內每 20 秒 `savelog` 一行（活動中）；階段 B：之後靜默（只 `time.sleep`，不 savelog）150 秒；最後 `savelog End` 並 release。預期：階段 A 零傾印；階段 B 恰 2 個傾印檔（約 60 秒與 120 秒時）；兩者不符就是 S3，回報、不重試。
    終態：S1＝階段 A 零傾印且階段 B 恰 2 個傾印檔，且傾印含 Python frame 中 harness 的 `time.sleep` 行（證明傾印看得到卡在哪行）；S1-受限（亦視為 GREEN，須在 item 記為「受限」）＝`sys._current_frames` 不可用，傾印的 Java 堆疊含 main 執行緒的 `Thread.sleep`，且 Evidence 明寫無法取得 Python 行號；S3＝其他任一情形。S1 只能說「在這次人為靜默下，傾印可以抓到主執行緒所在位置」，不能說解決了 20:23 的卡住，也不能說知道它的成因。階段起算點：harness 在階段 A 開頭、階段 B 開頭各用 `time.time()` 記一個時間並寫進 harness 自己的輸出檔（不用 savelog 以外的共用 log），Evidence 以傾印檔名時間對照。
    verification:
      (a) 比對：O4 改檔後，「O2 後基準」`evidence/Nikke.after-O2.py` vs 現行有序 `fc.exe /n`，零刪除、零修改；新增行恰為「標記行之前的 O4 區塊」＋「主流程一行呼叫」兩處；標記行字串之後除該一行外每行與基準零差異；寫「現行行數＝O2 後基準行數＋O4 區塊行數＋1」；若只做 O4（O2 未做），基準改為原始快照；
      (b) 不改既有函式：基準內存在的每個 `def` 行與其函式本體皆零差異（由 (a) 的 fc 輸出證明）；`#TMP|#DBG` 集合與原始快照相同；`CapturePic` 筆數不因 O4 而增加；
      (c) 規格計數：函式名恰 2 次；區塊內禁用字串命中 0（見上）；呼叫行位於 `Semaphore ... "lock"` 之後、`Start` 之前（`Select-String -Context` 貼出前後 2 行）；
      (d) 單跑 harness：指令形式同 O2(d)；`probe_out.txt` 無 `SyntaxError|Traceback`；Evidence 列階段 A／B 的傾印檔清單（檔名含時間），階段 A 零、階段 B 恰 2；
      (e) 傾印內容：用 Read 開啟其中一個傾印檔，Evidence 寫所見（Java 執行緒清單含 main 與看門狗執行緒、看門狗 `isDaemon()` 為 True、Python frames 是否取到、harness 的 sleep 行是否出現）；
      (f) 不誤報與收尾：harness 結束後 60 秒內 `Get-CimInstance Win32_Process` 查無命令列含 `NikkeStallWatchdogTest` 的 java（證明 daemon 執行緒不阻止 JVM 結束）；`Test-Path LOG\RemoteRun_lock.txt` = False；暫時資料夾刪除並 12×5 秒輪詢全為 False；主 log／Detail 無新增 `Exception`；
      (g) 接線可執行性（修 P1）：(g1) 以 `compile(<整份 Nikke.py 內容>, 'Nikke.py', 'exec')` 檢查全檔語法（含標記之後），輸出貼 Evidence；(g2) harness 從實際 Nikke.py 以 `Select-String` 抽出接線那一行（該行在 `try:` 內，帶 4 個空格縮排），先 `.strip()` 去縮排再在 harness 內 `exec`（預設 900/30 不會觸發傾印），Evidence 貼出抽出的原行與去縮排後的字串，確認只差空白，並驗 `threading.enumerate()` 含看門狗執行緒，證明這一行字面上可執行（函式名、參數、縮排皆正確）；不另做全流程試跑（避免佔用遠端／lock）；item「待裁示」明寫「接線後第一次排程實跑尚未驗證」；
      (h) 該一行呼叫的位置與函式內 try/except 實際存在於檔案（開檔貼行）；
      (i) 門檻誤報分析：用 10-26 的 `Nikke_2026-10-26_Log.txt` 與 `Detail` 檔，列出所有「連續 >900 秒主 log 與 Detail 都無新行」的區段（無則寫無，附計算方式與指令輸出）；若有，說明部署後該區段會產生誤報傾印（無害：只多一個檔）並判定可接受；
      (j) 傾印檔與封存：實際查日常封存腳本（`push-log.ps1`／`game-log-bridge`）對 `Detail\*.txt` 的處理，Evidence 寫查到的行為，不假設；
      (k) 授權留痕：item 與 Evidence 寫明使用者原話「做b」及其所回應的選項內容（「Q3：要不要加診斷，讓下次卡住時查得到卡在哪」，原對話 2026-10-27）。
  - id: O3
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: O1 的每個 finding、O2 與 O4 的結果寫進 item（追加節含「事實／不能說／待裁示」三小節）、STATE.md、runtime/PROCESS_LOG.md；全程不宣稱已處理任何症狀；O2 探針不接線、停用原函式、其他修法的決定只出現在 item 的「待裁示」，沒有執行；O4 的接線依授權已執行，記為「診斷已接進主流程、第一次排程實跑尚未驗證」，不寫成修好。
    verification: (1) 三個檔案各以 `Select-String 'nikke-20261026-evening-launcher-stall'` 命中 ≥ 1（錨點）；item 追加節含小標「事實」「不能說」「待裁示」；STATE.md 有 2026-10-26 晚列追加本次 review 結果，PROCESS_LOG 有「日期＋本次條目」節；(2) 禁語檢查：追加前先存 `evidence/pre-<檔名>.txt` 副本，以追加前後內容差（只比新增行）對 `已修復|已解決|已排除|問題解決|完成確認|根因` 命中 0（「原因是」不納入，避免否定句誤中；文中一律用「成因」並只寫「不能說」）；(3) item 的待裁示列出 O1/O2 各 finding 的 disposition（Q1/Q2/Q3 預期 defer，說明理由）；(4) O2 探針不接線；除 O4 授權的那一行呼叫外，Nikke.py 中標記字串 `# ----------------------------- game run`（含）之後的所有行與快照對應段落零差異（沿用 O2(a)／O4(a)）；(5) 未寫入 MEMORY：開工前先記錄 `<USER-HOME>\.claude\projects\C--ClaudeCode\memory\` 目錄與 `MEMORY.md` 的 LastWriteTime 基準寫進 Evidence，收尾時再比對無變動。
completion: all outcomes GREEN

## Evidence（2026-10-27 執行；原始檔都在 `evidence/`）
- **O1（audit）**：`evidence/O1-enumeration.txt`（S1／S2／S3 計數與指令輸出）、`O1-findings.md`（Q1／Q2／Q3 證據與 disposition＝defer）、`O1-live-observation-2314-run.md`、`live_231756_local_screen_during_0113-run.png`。已寫進 item 的 10-27 O1 節。
- **O2（探針，不接線）**：
  - (a) 原始快照 `D:\GameKnownGood\Nikke\2026-10-26_2335`＝1702 行；O2 區塊 15 行（1649–1663）；算式 1702＋15＝1717；基準存 `Nikke.after-O2.py`。
  - (b) `#TMP|#DBG` 命中現行 2＝快照 2；`CapturePic` 現行 18＝快照 16＋2（新增 2 筆在探針前後各一，作為前後態截圖，單跑結束後 Detail 內保留 2 張，見 O2-run.md）。
  - (c) `LauncherStartProbeNew` 全檔命中 1（僅 def 行）；O2 區塊（1649–1663）內 `RebootRemote|CloseRemote|ExitAPP|RunCMDexe|EnterGame|BackTitle|OpenRemote|while ` 命中 0；`RunCMD\(` 命中 1。
  - (d)(e)(f)(g) 見 `O2-run.md`、`O2-preconditions.txt`：主 log 00:40:24 Start～00:41:28 End `Result found`；無 SyntaxError／Traceback；後態截圖為 NIKKE 的 UAC 對話框（只能說這一次單跑）；Detail 新增只有 2 張 png；暫時資料夾刪除後 12×5 秒輪詢曾全 False（輸出見 O2-run.md），但事後 Dropbox 又還原（見下方「暫時資料夾」）；lock 不存在；遠端遺留 UAC 對話框已列入 item 待裁示。`O2-fc.txt` 為亂碼輸出，非判定依據，判定以 `Nikke.after-O2.py` 與 ReadAllLines 行數算式為準。
- **O4（看門狗，已接一行）**：
  - (a) 算式：O2 後基準 1717＋O4 區塊 67＋接線 1＝1785；現行檔與 `Nikke.after-O4.py` 逐字相同；標記行由 1664 移到 1731，其後僅多接線一行（1738）；基準內每一行零刪除、零修改（詳 `O4-precheck.txt`）。
  - (b) 既有函式零差異；`#TMP|#DBG` 2＝快照 2；`CapturePic` 18，不因 O4 增加。
  - (c) `StallWatchdogNew` 全檔恰 2 次（def＋呼叫）；O4 區塊（1664–1730）禁用字串 0；接線前後文：
    ```
    1736:     # 建立 semaphore 檔案，表示這個程序正在執行
    1737:     common.Semaphore(semaphore_file, "lock")
    1738:     StallWatchdogNew()
    1739: 
    1740:     #PVPchampion()
    ```
    呼叫位於 `Semaphore lock`（1737）之後、`savelog(1,'Nikke','Start`（1755）之前。
  - (d) harness 單跑（stall_sec=60、poll=10）：`O4-harness-out.txt`——A 階段（100 秒，每 20 秒一行 log）傾印 0；B 階段（靜默 150 秒）傾印恰 2（`004745_StallDump.txt`、`004845_StallDump.txt`）。
  - (e) 傾印內容（已開檔看）：Java 執行緒清單含 MainThread（`Thread.sleep`）與看門狗執行緒、標 daemon；Python frames 取得，可見 harness `time.sleep(150)` 行。終態 S1。只能說「在人為靜默下傾印看得到主執行緒位置」，不代表 20:23 成因已知。
  - (f) harness 結束後 60 秒內無殘留 java；lock 不存在；主 log 無新增 Exception、lock 不存在、java 0（輸出見 `O-closing-checks.txt`）；暫時資料夾見下方「暫時資料夾」。「harness 結束後 60 秒內無殘留 java」當時為執行者即時查，無輸出檔，降級為自述；之後以 `O-closing-checks.txt` 的 java=0 為準。
  - (g) g1 全檔 `compile` OK；g2 抽出接線行原為 `    StallWatchdogNew()`、去縮排後 `StallWatchdogNew()`，`exec` 後執行緒 1→2、新執行緒 daemon=True（`O4-harness-out.txt` 前 6 行）。
  - (h) try／except 位於 1675／1694／1704／1706／1719／1720／1724，`setDaemon(True)` 在 1728，接線行 1738。
  - (i) `O4-i-gaps.txt`：10-26 run 之內連續 >900 秒主 log 與 Detail 皆無新行的區段只有 20:23:28～23:12:02（症狀 3 本身；只用主 log 重算則起點為 20:17:59，見 `O4-i-gaps-method.txt`），其餘長空檔在 run 與 run 之間（看門狗未啟動）。
  - (j) `push-log.ps1` 對 Detail 用 `robocopy /MOV /MINAGE:1`、無檔案類型過濾，`*_StallDump.txt` 會隨截圖封存到 NAS。
  - (k) 授權留痕：使用者原話「做b」（2026-10-27），回應選項「Q3：要不要加診斷，讓下次卡住時查得到卡在哪」；已寫入 item。
- **O3**：item 追加 10-27 O2／O4 節（事實／不能說／待裁示）、STATE.md 10-26 晚列更新、PROCESS_LOG 新增條目；錨點 `nikke-20261026-evening-launcher-stall` 命中 item 6／STATE 1／PROCESS_LOG 3；新增文字禁語檢查（已修復|已解決|已排除|問題解決|完成確認|根因）命中 0；`pre-item.txt`、`pre-STATE.txt`、`pre-PROCESS_LOG.txt` 為追加前副本；memory 目錄與 MEMORY.md LastWriteTime 皆為 2026-10-25T23:32:45，與 `O3-memory-baseline.txt` 相同（未寫入 MEMORY）。
- IDE（無 `-r` 的 java）檢查：收尾時命中 0，使用者可重新開啟 SikuliX IDE。
- **暫時資料夾（O2(f)／O4(f) 未達成，如實記錄）**：`NikkeLauncherProbeTest.sikuli`、`NikkeStallWatchdogTest.sikuli` 刪除後被 Dropbox 反覆還原（QA 第 6 輪於 00:59:56 發現兩者都在，內只有各自的 `.py`）。01:00:06 再刪並輪詢 48×5 秒：`O-cleanup-poll.txt`（01:01:51 第 21 次又出現，再刪後至結束 27 次全 False）；`O-cleanup-poll2.txt`（90×5 秒，第 23 次 01:06:18、第 29 次 01:06:48、第 90 次 01:11:54 各又出現一次，每次都已再刪；檔共 97 行）。結論：**輪詢全 False 的條件在 Dropbox 環境下不能達成，兩個資料夾可能再出現**，已寫進 item，交使用者處置；不能寫成「已刪」。
- **自述降級**：「IDE 全程確認未開」只有收尾時的輸出（`O-closing-checks.txt`：無 `-r` 的 java＝0），過程中各次檢查的輸出未另存，降級為自述。禁語與錨點計數、memory 時間戳的收尾輸出見 `O-closing-checks.txt`（錨點 item 6／STATE 1／PROCESS_LOG 3，memory 目錄與 MEMORY.md 皆 2026-10-25T23:32:45，主 log 00:40 後 Exception 0）。
- **偏差留痕**：首次單跑指令寫法失敗後改寫（見 O2-run.md；Contract (d) 的指令格式以實際成功的寫法為準）；O4 階段 A 實跑 100 秒（Contract 寫 90 秒）；`O2-fc.txt` 亂碼，不作依據。`O4-i-gaps.txt` 的計算方式見 `O4-i-gaps-method.txt`（依主 log 時間軸重算：20:17:59→23:12:02 為 run 內唯一 >900 秒段，Detail 檔補上後起點為 20:23:28）。
- **targets 之外的異動說明**：`libs\utility.sikuli\utility$py.class`（00:44:55）是 Jython 自動編譯快取，`utility.py` 未動；`workflow-backup\commands\game-log-review.md`（00:05:28）是本 session 依使用者指示（「在 /game-log-review 加上依照專案目標處理」）所改，非本計畫 outcome；O1 verification (3)「事實抽查」另無單獨紀錄，以 `O1-findings.md` 各事實逐條附行號／時間為準。

### 標準格式（CONTRACT.md）
```
outcome: O1
checked: S1=7（頂層 log）、S2=20（截圖，Nikke 8／GF2 12）、S3=8（函式）
enumeration: evidence/O1-enumeration.txt
findings:
  - id: Q1  location: Nikke_2026-10-26_Log 17:45:46～19:41:19、game-scheduler 18:36:43、GF2_2026-10-26_Log 18:38:36～18:45:25、utility.py:128 RebootRemoteByChrome
    issue: 遠端遊戲為何不在；僅有「GF2 18:39:19 重啟遠端」的時間事實，成因無證據；17:46～18:39 無畫面（證據遺失）
    disposition: defer
  - id: Q2  location: Nikke.py:93/:100/:101/:104–:106、utility.py:105–:126、10-26 19:42～20:17 兩輪 RunCMD cmd 27 次
    issue: launcher 圖未出現；指令後無截圖；23:13 被動觀察與 O2 單跑（UAC 對話框）各只代表一次
    disposition: defer（改記到 todo-2026-10-27-entergame-launcher-not-appearing）
  - id: Q3  location: Nikke.py:185–:186（BackTitle）、20:23:28 最後 Detail 行
    issue: 之後 log 靜默至 23:12；無執行緒傾印；O4 看門狗只提供下次的證據
    disposition: defer
outcome: O2  evidence: (a)(b)(c) 上列 O2 條目；(d)(e)(g) O2-run.md；(f) 未達成，見「暫時資料夾」
outcome: O4  evidence: (a)–(k) 上列 O4 條目；(f) 資料夾項同上
outcome: O3  evidence: 上列 O3 條目
```
## 修訂記錄
- 第 5 輪核准條件（QA 有條件核准）：Q1 (g2) 抽出接線行先 `.strip()`；Q2 O4 執行時序寫死 7 步（O2 單跑在 O4 改檔之前，O4 改檔前後另做 IDE 檢查）；次要提醒採納（區塊避用 `exit` 字樣；item 待裁示寫「Q3 成因仍 defer，O4 只提供下次卡住時的證據」）。
- 第 5 輪（回應 QA 第 4 輪 P1～P8）：P1 接線行納入驗證（全檔 `compile`＋harness `exec` 抽出的接線行並驗執行緒存在）；P2 O2(a) 明定在 O4 改檔前比對並存 O2 後基準、O4 對該基準比對、兩段算式；P3＋P6 看門狗不呼叫 `savelog`、不寫兩個共用 log，只寫傾印檔（同時消除 log 競態與自我重置計時）；P4 禁用字改為 `exists\(`、改用 `os.stat`；P5 objective 更新並於 (k) 留授權原話；P7 加 java 行程結束檢查與 `isDaemon()` 傾印；P8 加能力預檢與「S1-受限」；其他意見：新增 (i) 門檻誤報分析、(j) 封存腳本實查、item 註明 lock 之前不涵蓋、階段起算點寫明。
- 第 4 輪（2026-10-27，使用者授權「做b」）：新增 O4（Q3 診斷：`StallWatchdogNew` 靜默傾印執行緒堆疊，含一行主流程接線）；O3 statement／(4) 配合改為「O2 探針不接線、O4 依授權接一行」；targets 補 `NikkeStallWatchdogTest.sikuli/**`、`LOG\Detail\*_StallDump.txt`、Nikke.py 主流程一行；原 O1／O2 不變。Evidence 區段尚未寫入，故本次為一般修訂，不需 `contract-amend:`。
- 第 3 輪核准條件修正（QA 有條件核准）：N1 harness 改 `Semaphore exists`→`lock`→`release`，不用無逾時的 `wait`；次要 1–3（scheduler log 行 :14、絕對路徑、單跑結束判定）已併入。
- 第 3 輪（回應 QA 第 2 輪 D1–D5＋次要 1–6）：單跑指令改為 `RUN\runsikulix.cmd -r`（`runsikulix.cmd` 在 `SKL\SKL`，QA 所指「SKL 下無此檔」是路徑名稱混淆，已把 SKL／RUN 分開定義）並指定 stdout 檔；EnterGame 對照行號更正為 :100–:101（pic_click sec=10 method=exist delay=2 click_away=True），探針差異明寫；`pre` 分支加 `1722238017424.png`（:93）條件；RunCMD 內部副作用（60 秒等待、need check 點擊、`RunCMD Fail:` 歸 S3）寫入規格；S2 分 Nikke 8／GF2 12 兩組；harness 沿用 Semaphore wait/lock/release、lock 在就不單跑、wait 逾 60 秒停下、用 scheduler log 核對；次要意見 1–6 全採納（O3 禁語移除「原因是」、錨點改標記字串、memory 基準時間）。
- 第 2 輪（回應 QA 第 1 輪 D1–D7）：scope 寫定為 S1=7／S2=20／S3=8 並附指令；targets 補 Detail、lock、快照、日標記；O2 補快照、fc 有序比對、#TMP/#DBG 與 CapturePic 基線、IDE 檢查、編譯判定、不接線計數、新函式規格寫死（只呼叫 RunCMD 一次、等待秒數對齊 EnterGame）、單跑前置與終態 S1/S2/S3、60 秒輪詢刪除；O1 預寫 disposition＝defer、Q3 與證據遺失明寫；O3 擴充禁語並加錨點；補 inherits 完整路徑、game-sync 納入、Ankulua 23:08 log 佐證、標記字串更正（`# ----------------------------- game run`，:1649）。
