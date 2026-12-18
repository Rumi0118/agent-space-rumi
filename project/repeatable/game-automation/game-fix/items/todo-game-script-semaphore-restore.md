# game-script-semaphore-restore（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/game-script-semaphore-restore`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 個資已換成佔位符。

---

# game-script-semaphore-restore

## Contract
objective: 把 running-lock（RemoteRun_lock）的 wait/lock/release 補回缺少的遊戲腳本，使「腳本自己等鎖」成立，作為後續移除 game-scheduler queue 層的前置條件
inherits: project/longterm/game-scheduler/agent/PROJECT.md
targets:
  - plans/game-script-semaphore-restore/**
  - project/longterm/game-scheduler/**
outcomes:
  - id: O1
    kind: audit
    statement: 五支現役腳本的 running-lock（RemoteRun_lock）持有狀況全數查明，缺漏處全部列出
    scope: 5 支腳本 —— Nikke.py / GF2.py / PokeCard.py / Bahamut.py / Ankulua.py
    verification: 對每支腳本 grep "Semaphore"，逐支判定 wait / lock / release 三者各自有無，結果列表且每個缺漏有 disposition
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: O1 中 disposition=fix 的腳本，其主流程具備 wait → lock → （流程）→ finally release 的完整結構，且檔案語法能被 Jython 執行
    verification: 每支改動檔 grep 出 wait/lock/release 三行皆存在且順序正確；實際觸發該腳本一次，log 出現該腳本自己的 Start 記錄且無 SyntaxError
completion: all outcomes GREEN

## Evidence
- outcome: O1
  checked: 5 / 5
  enumeration: |
    Nikke.py     wait=1292  lock=1294  release=1326（finally）  → 完整
    PokeCard.py  wait=1041  lock=1042  release=1084（finally）  → 完整（2026-08-25 補回）
    GF2.py       無任何 Semaphore 呼叫；line 32 只剩註解「# 設定 semaphore 檔案的路徑 RemoteRun_lock」
    Bahamut.py   只有 Semaphore(finish_path,"lock") @68 —— 那是每日完成標記，不是 running lock
    Ankulua.py   無任何 Semaphore 呼叫
  findings:
    - id: F1
      location: GF2.sikuli/GF2.py
      issue: running-lock 的 wait/lock/release 在 2026-08-08 Phase 2 被移除後從未補回，僅留 line 32 註解。GF2 目前可與 Nikke/PokeCard 同時操作同一個 CRD 畫面，與 2026-08-25 PokeCard 事故同型
      disposition: fix
    - id: F2
      location: Bahamut.sikuli/Bahamut.py
      issue: 無 running-lock。Bahamut 在本機開 Chrome 並送 F5 / Ctrl+W / Alt+F4 鍵盤事件，會搶前景視窗焦點，與其他腳本的畫面操作互相干擾
      disposition: fix
    - id: F3
      location: Ankulua.sikuli/Ankulua.py
      issue: 無 running-lock。但 Ankulua 每 5 分鐘觸發一次，若改用無 timeout 的 wait，鎖被長時間持有時會每 5 分鐘堆積一個阻塞中的 JVM
      disposition: defer
    - id: F4
      location: libs/common.py Semaphore()
      issue: wait 與 lock 非原子操作（TOCTOU）。多支腳本同時阻塞於 wait 時，鎖一釋放可能在同一個 60 秒輪詢窗內同時通過 wait 並各自 lock
      disposition: defer
- outcome: O2
  evidence: |
    ## 改動內容（三支腳本，同一組插入）

    | 腳本 | semaphore_file | wait | lock | finally release |
    |---|---|---|---|---|
    | GF2.py      | L33（補回被刪的定義，line 32 註解原本孤立） | L718 | L720 | L743-745 |
    | Bahamut.py  | L20 | L50 | L52 | L87-89 |
    | Ankulua.py  | L20 | L109 | L111 | L158-160 |

    插入樣式與 `game-sikulix-run-validate` § Semaphore 鎖章節的範本、以及 Nikke.py / PokeCard.py
    的既有實作完全一致：wait → lock →（主流程）→ finally release。
    改動前三支原檔已備份至 scratchpad `pre-semaphore-backup/`。

    ## 靜態驗證：Jython 語法檢查（三支皆通過）

    用 SikuliX 自帶的 Jython 直接 compile，只解析不執行：

        java -cp "...\SKL\sikulix.jar" org.python.util.jython -c "compile(open(r'<script>').read(),'x','exec')"

    結果：`SYNTAX OK: GF2` / `SYNTAX OK: Bahamut` / `SYNTAX OK: Ankulua`
    （stderr 的 `UnsupportedCharsetException: cp65001` 是互動式 console 安裝失敗的雜訊，非編譯錯誤）
    → 2026-08-08 那次「刪 release 留下空 finally / 巢狀 try 少 except」造成 SyntaxError 的同型風險已排除。

    ## 動態驗證：Ankulua 實跑（2026-08-29 23:51）

    前置：semaphore FREE、0 個 java、Nox.exe 執行中（走快路徑）、scheduler 暫停中（無干擾）
    執行：`cmd /c "...\SKL\Ankulua.bat"`（folder mode），exit code 0

    log 完整鎖循環：

        23:51:48_...RemoteRun_lock.txt wait.
        23:51:49_Semaphore released. Proceeding with execution.
        23:51:49_...RemoteRun_lock.txt created.
        23:51:49_Ankulua_Script start.
        23:52:00_Ankulua_Script done.
        23:52:00_...RemoteRun_lock.txt deleted.

    → wait / lock / finally release 三段全部生效，全程 12 秒。

## Out-of-scope 發現（不擴大本 Contract，另行記錄）

**`CapturePic` 路徑拼接缺分隔符**（`Bahamut.py:26`、`Ankulua.py:26`）

2026-08-29 07:50/07:51 Bahamut log：

    Exception_CapturePic Error: [Errno 13] Permission denied:
    '<DROPBOX-ROOT>\Game\Ankulua\0AutoLogDetail\075041_Bahamut.png'

`0AutoLogDetail` 少一個反斜線。程式碼是字串相接：

    New_spath = str(common.LogPath) + "Detail\\" + str(content) + ".png"

`common.LogPath` 結尾沒有路徑分隔符，因此拼出畸形路徑。

這與 wiki `Game Automation System` 記載的 Nikke 2026-07-28 事件
（`CapturePic Error: Permission denied`，檔名如 `042215_D:\Dropbox\Imag.png`，「根因未查證」）
**是同一類拼接問題**。修法：改用 `os.path.join(common.LogPath, "Detail", content + ".png")`。

disposition: defer —— 與本次 semaphore 工作無關，不擴大 Contract。已登記到專案 RESUME.md。

    ## 動態驗證：Bahamut 實跑（2026-08-29 23:52-23:54）

    執行：`cmd /c "...\SKL\Bahamut.bat"`（folder mode），exit code 0，歷時 76 秒

        23:52:49_...RemoteRun_lock.txt wait.
        23:52:50_Semaphore released. Proceeding with execution.
        23:52:50_...RemoteRun_lock.txt created.
        23:52:50_Bahamut_Script start.
        23:54:05_Bahamut_Script done.
        23:54:06_...RemoteRun_lock.txt deleted.

    收尾狀態：semaphore FREE、java 行程 0 個殘留。

    ## O2 完成狀態：**尚未 GREEN**

    | 腳本 | 語法 | 靜態結構 | 實跑 |
    |---|---|---|---|
    | Ankulua.py | ✅ | ✅ | ✅ 23:51 |
    | Bahamut.py | ✅ | ✅ | ✅ 23:52 |
    | GF2.py     | ✅ | ✅ | ⬜ **未執行** |

    O2 的 verification 要求「每支改動檔…實際觸發該腳本一次」。GF2 是完整每日流程，
    2026-08-29 23:54 當下未強制執行。**在 GF2 實跑並於 log 出現自己的 Start 記錄之前，
    O2 不得宣稱 GREEN。**

    關閉條件（三選一）：
    1. 使用者恢復排程 → GF2 當日 finish sem 不存在（21:02 evening reset 清除、23:17 那輪未寫回）
       → 下一輪 tick 自然觸發
    2. 手動 `cmd /c "...\SKL\GF2.bat"`
    3. 等 2026-08-30 reset_hour=5 之後的例行觸發

    驗證時要看的 log 特徵（`GF2_<date>_Log.txt`）：
    `RemoteRun_lock.txt wait.` → `created.` → `GF2_Start.` →（流程）→ `deleted.`

## Phase 2 交付位置說明（不在本 Contract 的 targets 內）

本 Contract 的 targets 只涵蓋 workflow-backup repo 內的路徑。Phase 2（移除 scheduler 的等鎖／排隊層，
game-scheduler v1.4.0）的產出在**另一個 repo**：`<DROPBOX-ROOT>\Game\game-scheduler\`
（game-automation，git-dir `<GIT-DATA-ROOT>\game-automation.git`），已於 2026-08-30 commit `7af41ac`
推送 origin + nas 雙遠端。

完整紀錄見 `project/longterm/game-scheduler/runtime/RESUME.md` 的 Phase 2 段與
`PROCESS_LOG.md` 的 2026-08-30 條目。此處僅留指標，不擴大本 Contract 的 outcome。
