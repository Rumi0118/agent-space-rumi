# nikke-backtitle-timeout-capturepic（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/nikke-backtitle-timeout-capturepic`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/nikke-backtitle-timeout-capturepic/`（12 個文字檔）。
- 個資已換成佔位符。

---

## Contract        <- 執行前寫定，之後不得修改
objective: 在 `Nikke.py` 的 `BackTitle()` 15 分鐘 timeout 分支、`ExitAPP()` 之前補一次 `common.CapturePic(...)`，讓下一次 `BackTitle_WhileForceBreak` 重現時留下當下畫面；只加診斷截圖，不改 timeout 值、不改任何控制流程、不判斷根因
inherits: project/repeatable/game-automation/nikke/items/todo-2026-10-06-backtitle-15min-timeout-after-infinitepass.md（事實與「只加診斷不改流程」選項來源）；commands/sikulix-maintain-method.md（規則1 註解只留一行指標、規則4 預期畫面要有失敗截圖、規則5 不編因果）；commands/sikulix-maintain-checklist.md（11 組）；commands/game-shared-change-guard.md（§0 先讀 game-sikulix-index、§A 共用檔案通知、§C 不得過早宣稱已修好、§D 診斷收斂不追旁支）
選題依據（為什麼這項是「最有信心」）：(a) 同檔案 `Nikke.py:626` 已有一模一樣的先例（`WhileForceBreak` 分支內 `common.CapturePic(str(time.strftime('%H%M%S'))+"_FriendSendGiftWhileForceBreak")`）；(b) `CapturePic` 本身已被 `common.py:354,402` 的 `pic_click` 失敗路徑真實使用（2026-10-07 本機 Detail 有 21 張 `*_1778040700414.p.png`），且 `common.py:199-217` 整段在 Python `try/except` 內；(c) 新增只發生在每次 15 分鐘 timeout 時（近 6 天 2 次），對正常路徑零影響；(d) 不碰 `common.py`（共用檔案）、不需要看畫面、不涉及使用者已裁示 defer 的 F2；(e) Jython 語法可用 `D:\Tools\sikulixide-2.0.5.jar` 的 `org.python.util.jython` 對檔案做 `compile()`（不執行）驗證
不做（out-of-scope，記錄不處理）：F2 `InfinitePassGetCheck`（使用者 2026-08-29 裁示先記錄不修）；F13 `PeopleAsk` timeout 補截圖（另一個項目、另案裁示）；10-03 型 Java 例外記錄；`NikkeCheck.py`／`NikkeArkCap.py`／`PokeCard.py`／`GF2.py` 各自的 `BackTitle()` 定義；`libs/common.py`；`game-scheduler.ps1`（他人 WIP，與本變更無關）；使用者在 `Nikke.py` 工作區已有的未 commit 設定修改（`MissionSpeEndDate`、`MissionSpeMissionRepeat`，必須原樣保留）；`BackTitle` 15 分鐘 timeout 的根因判斷與修法；O1 若發現其他 fix 類 finding，不新增 outcome，只記為 out-of-scope（Doctrine 8）
已知殘餘風險（accept，非 finding）：`CapturePic` 只保證攔住 Python 層 `Exception` 並寫 log；Java 層例外是否被攔住沒有證據。因此本 Contract 只主張「新增行風險低」，不主張「不可能拋出」
文件 commit 政策：`nikke/STATE.md`、`nikke/agent/PROJECT.md`、`nikke/runtime/PROCESS_LOG.md` 在工作區已有其他 session／先前未 commit 的修改（起草修訂時實測合計 476 insertions／9 deletions），`items/todo-2026-10-06-backtitle-15min-timeout-after-infinitepass.md` 為 untracked，且 HEAD 版 `STATE.md` 沒有對應列可供快照隔離。理由：他人 WIP 與本任務編輯在同一檔無法隔離、HEAD 版缺對應列（`STATE.md`）／缺 §9（`PROJECT.md`）、item 檔 untracked，快照隔離與 `--only` 兩條路都會污染他人內容或做不出來；類比 `commands/game-log-review.md`「邊界」章節（文件異動不自動 commit、等使用者確認）。本任務對這 4 個文件**只改工作區、不 commit**，明確交給使用者決定（承認這與「文件改動應被追蹤」有張力）；本任務只 commit `plans/nikke-backtitle-timeout-capturepic/**`
targets:
  - <DROPBOX-ROOT>/Game/Sikulix.dota.v1.4/Sikulix-new/Nikke.sikuli/Nikke.py
  - project/repeatable/game-automation/nikke/agent/PROJECT.md
  - project/repeatable/game-automation/nikke/items/todo-2026-10-06-backtitle-15min-timeout-after-infinitepass.md
  - project/repeatable/game-automation/nikke/STATE.md
  - project/repeatable/game-automation/nikke/runtime/PROCESS_LOG.md
  - plans/nikke-backtitle-timeout-capturepic/**
outcomes:
  - id: O1
    kind: audit
    statement: 動手前窮盡盤點本次改動的影響面與規則符合性：(a) `Nikke.py` 內所有 `BackTitle(` 出現處（含定義與被註解者）；(b) `Nikke.py` 內所有 `ExitAPP(` 出現處（含定義，確認 timeout 分支呼叫的是哪一個 `ExitAPP`）；(c) `Nikke.py`＋`libs/common.py` 內所有 `CapturePic(` 出現處（確認簽名、截圖檔名截斷規則 `item[0:22]`、例外處理範圍）；(d) `sikulix-maintain-checklist.md` 11 組逐組判斷適用與否；(e) 共用檔案與跨 session 檢查三項；(f) game-automation repo 的 `Nikke.py` 未 commit 修改範圍
    scope: |
      (a) `Nikke.py` 的 `BackTitle\(` 共 39 處＝1 個 `def BackTitle`（:148）＋36 個有效呼叫＋2 個被註解掉的（:707、:1284）；
      (b) `Nikke.py` 的 `ExitAPP\(` 共 4 處（:139、:153、:1258 為 `def ExitAPP`、:1319）；
      (c) `CapturePic\(` 共 8 處＝`Nikke.py` 5 處（4 個有效呼叫＋1 個被註解掉的 :1103）＋`libs/common.py` 3 處（`def` 於 `:199`、呼叫於 `:354`、`:402`）；
      (d) 11 個群組（`sikulix-maintain-checklist.md` 全部）；
      (e) 3 項：(e1) evidence 載明已 `Skill("game-sikulix-index")`（`game-shared-change-guard.md` §0）；(e2) 1 次 `ListAgents` 輸出（§A）；(e3) 1 次 game-automation `git status` 對 `libs/common.py` 與 `game-scheduler.ps1` 的檢查，預期：`libs/common.py` 乾淨、`game-scheduler.ps1` 已有他人未 commit 修改，本任務不碰兩者，記為 accept（與本變更無關、無需 §A 通知）；
      (f) `git diff -U0 -- Nikke.py` 的全部 hunk，起草修訂時為 2 個（`MissionSpeEndDate`、`MissionSpeMissionRepeat`；預設 context 下合併成 1 個 hunk，2 insertions／2 deletions，口徑一律用 `-U0`）
    verification: evidence 的 `checked` 等於 (a)39＋(b)4＋(c)8＋(d)11＋(e)3＋(f)當下 `-U0` hunk 數（起草修訂時為 2）＝67，且逐項列出枚舉（Grep 指令與輸出行號清單、11 組逐組「適用／不適用＋一句理由」、`ListAgents` 輸出、hunk 清單）；(a) 要逐一分類每個 `BackTitle(` 為「def／有效呼叫／被註解」，並以程式碼證明新增行只在 `BackTitle()` 函式體內 `if time.time() - start_time > timeout:` 分支執行、呼叫點本身行為不變；(b) 必須寫明 timeout 分支呼叫的 `ExitAPP` 是哪個定義（行號）與它做什麼；(c) 必須寫明 `CapturePic` 的保護範圍：Python 層 `Exception` 被攔住並寫 log，Java 層例外未證實、列為 accept 的殘餘風險，並說明 `item[0:22]` 截斷對本次檔名長度的影響；任一項實際計數與 scope 不符時要在 evidence 明寫差異與原因；每個 finding 都有 disposition（fix／accept／defer）
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: `Nikke.py` 的 `BackTitle()` timeout 分支（原 `:152-155`）在 `ExitAPP()` 呼叫**之前**恰好新增 2 行：一行指標註解 `# plans/nikke-backtitle-timeout-capturepic（2026-10-07）：timeout 前補診斷截圖`、一行 `common.CapturePic(str(time.strftime('%H%M%S'))+"_BackTitleBreak")`（縮排與同分支 `ExitAPP()` 相同，皆 12 個空格）；除此之外該檔案內容與改動前逐字相同（包含使用者既有的 2 處未 commit 修改）；timeout 值 `15 * 60`、`ExitAPP()`、`start_time` 重設、`savelog(...WhileForceBreak)` 的內容與順序全部不變
    verification: (1) 編輯前**立即**把現行 `Nikke.py` 複製到 scratchpad 作為 before 快照（並記錄其 sha256），改動後用 `diff`／`git diff --no-index` before vs after，輸出只有上述 2 個新增行、0 個刪除行，行號落在 `if time.time() - start_time > timeout:` 與 `ExitAPP()` 之間；(2) Jython 語法檢查：檢查腳本內容凍結為 `compile(open(f,'rb').read(), f, 'exec'); print('COMPILE_OK')`（f 取自命令列參數），腳本存為 `plans/nikke-backtitle-timeout-capturepic/evidence/jy_compile.py`；指令 `java -cp D:\Tools\sikulixide-2.0.5.jar org.python.util.jython <script> <file>`；before 與 after 各跑一次，兩次輸出原文都入 evidence 且皆為 `COMPILE_OK`；另對一個刻意縮排錯誤的暫存檔跑同一指令作負向對照，必須產生 `IndentationError`（證明檢查有效）；(3) 位元組層檢查：改動後 CR(0x0D) 數仍為 0、LF 數恰好比改動前多 2、新增行縮排為空格不含 tab；(4) 新增檔名 `HHMMSS_BackTitleBreak` 長度 21 字元（6＋1＋14），不超過 `CapturePic` 的 22 字元截斷上限，evidence 要列出計算；(5) 本次不得宣稱「根因已解決」或「已修復」，evidence 只能寫「診斷已部署、尚未被真實 timeout 觸發、截圖效果未驗證」，直到某次真實 `BackTitle_WhileForceBreak` 之後在 `0AutoLog\Detail\` 看見對應 `*_BackTitleBreak.png` 才可補寫驗證結果（該驗證列為後續觀察，不阻擋本 Contract 完成）
  - id: O3
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 在 game-automation repo 產生一個**只含本次 2 行**的獨立 commit（`git show --stat` 為 1 個檔案、2 insertions、0 deletions），使用者在 `Nikke.py` 的 2 處未 commit 設定修改在 commit 之後仍完整保留在工作區（採 `sikulix-maintain-checklist.md` 群組 6「HEAD 快照隔離」手法：`git show HEAD:<path>` → scratchpad 套用同 2 行 → `git hash-object -w` → `git update-index --cacheinfo` → `git commit` 不帶尾端 pathspec），且工作區其他任何檔案（`GF2.py`、`Nikke.html`、被刪的 png、`game-scheduler.ps1` 等他人／使用者 WIP）不被納入此 commit、不被改動；**不 push**
    verification: 【commit 前必過閘門，任一項不過就不得 commit，改為停下記錄】(G1) `git diff --cached --name-only` 在 `update-index` 之前為空；(G2) scratchpad 的「HEAD＋2 行」版本與工作區 `Nikke.py` 做 `diff`，結果必須恰好等於 evidence 記錄的那 2 處 WIP（`MissionSpeEndDate`、`MissionSpeMissionRepeat`），不得有第 3 處差異（這同時防止 WIP 在快照到編輯之間被使用者再改動）；(G3) `update-index` 之後 `git diff --cached --name-only` 只有 `Nikke.sikuli/Nikke.py`，且 `git diff --cached` 只含那 2 個新增行；(G4) 在 O2 編輯**之前**記錄基線到 evidence：`git status --short` 全清單、`git diff -U0 -- Nikke.py` 全文（此時應只有 2 處 WIP，即 O1(f) 的基線）、`git status -sb` 的 ahead 數；另在 G3 與 `git commit` 之間不得插入其他指令（同一條 shell 指令內連續執行，縮小共用 index 的競態窗口）。【commit 後】(1) `git show --stat <hash>` 恰好 1 個檔案 `Nikke.sikuli/Nikke.py`、`2 insertions(+)`，且 `git show <hash>` 的新增行與 O2 的 2 行逐字相同；(2) commit 後 `git diff -U0 -- Nikke.py`（工作區 vs 新 HEAD）恰好只剩 G4 編輯前基線記錄的那 2 處 WIP，逐字相同；(3) 本 commit 的 `git show --stat` 不含任何其他檔案；`git status --short` 與 G4 記錄相比，若有差異只能是 `Nikke.py` 的 diff 縮小，或明確可歸因於他人並行動作的條目，evidence 要逐條註明（game repo 為多 session 共用，不要求清單全等）；(4) 沒有執行 `git push`，`git status -sb` 的 ahead 數比 G4 記錄恰好多 1（若期間有他人並行 commit，註明並以「本 commit 為 HEAD 祖先鏈上的新增」佐證）；(5) commit 訊息說明這是診斷-only 並指向 `plans/nikke-backtitle-timeout-capturepic`
  - id: O4
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: nikke 專案文件同步（不使用 MEMORY；只改工作區、依「文件 commit 政策」不 commit 這 4 個文件）：(a) `agent/PROJECT.md` §9「程式碼修復索引」表格新增 1 列（程式碼位置＝`Nikke.py` 的 `BackTitle()` timeout 分支實際行號、item 檔案＝`../items/todo-2026-10-06-backtitle-15min-timeout-after-infinitepass.md`、一行摘要、commit＝O3 的 hash）；(b) `items/todo-2026-10-06-backtitle-15min-timeout-after-infinitepass.md` 追加 2026-10-07 段落，寫明「已補診斷截圖、尚未被真實 timeout 觸發、效果未驗證、下次重現時去哪裡看（`0AutoLog\Detail\*_BackTitleBreak.png`）」，並維持「根因未知」；同時把檔頭狀態行改成「診斷已部署、未驗證」，不再含「未動手」；(c) `STATE.md` 待辦索引中該 item 的列改為診斷已部署的現況，原「（未動手）」措辭一併更新，且不得出現「已修復」「已解決」；(d) `runtime/PROCESS_LOG.md` append 本次 `/project-run` 一節；(e) 本 Contract 的 Evidence 寫入 `plans/nikke-backtitle-timeout-capturepic/`（本 `.md` 的 Evidence 段落與 `evidence/` 子目錄），並以路徑限定 commit 只含 `plans/nikke-backtitle-timeout-capturepic/`（含 `.md` 與 `evidence/`），Contract commit 早於 Evidence commit
    verification: 【編輯前基線】對 4 個文件各存一份編輯前複本到 scratchpad，並記錄 `git diff --shortstat`（3 個已追蹤檔）與 `git status --short`（item 檔 untracked）到 evidence；【編輯後逐項】(a) `agent/PROJECT.md` §9 表格列數比基線多恰好 1 列，該列 commit 欄位等於 O3 的 hash、程式碼位置行號與改動後 `Nikke.py` 實際行號一致（開檔核對）；(b) item 檔新段落含字串「尚未被真實」「`_BackTitleBreak`」，檔頭狀態行含「診斷已部署」且全檔不含「未動手」「已修復」「已解決」（Grep 計數 0；若既有歷史段落含「未動手」字樣，需逐筆說明為歷史引用並改為不衝突的措辭）；(c) `STATE.md` 該列已更新，該列不含「未動手」「已修復」「已解決」；(d) `PROCESS_LOG.md` 新增段落含日期 2026-10-07 與 `plans/nikke-backtitle-timeout-capturepic` 路徑；(e) 每個文件的編輯前複本 vs 編輯後 `diff` 只含本任務新增／修改的行（逐檔列出 diff），證明未動到他人 WIP；(f) Evidence commit：`git diff --cached --name-only` 在 commit 前只含 `plans/nikke-backtitle-timeout-capturepic/` 底下的路徑，commit 後 `git show --stat` 只含該目錄；Contract 區塊在 Evidence 出現後未被修改；(g) Evidence 內載明「4 個文件已改工作區、未 commit，待使用者決定」（可 grep），並記錄每個文件編輯後的 sha256 與編輯前複本 vs 編輯後的 `diff` 全文，供事後（他人可能覆寫或先 commit）對照；最終回報同樣標示此狀態
completion: all outcomes GREEN

## 修訂記錄
- 2026-10-07 QA 第 1 輪不核准後修訂（Evidence 尚未存在）：D1 O4 改為只改工作區不 commit 共享文件、僅 commit plans 目錄（HEAD 版 STATE.md 無對應列，無法快照隔離）；D2 O1(f) 改 `-U0` 口徑；D3 O1(e) 拆成 3 項並納入合計、改記 `game-scheduler.ps1` 他人 WIP 為 accept；D4 O1(a)(c) 補有效／註解分類；D5 O2 凍結 Jython 檢查腳本與負向對照；D6 O3 補 commit 前閘門 G1–G4；D7 O4 補檔頭狀態與 STATE「未動手」同步；D8 O3 放寬並行動作造成的誤判；D9 補 Java 層例外 accept。
- 2026-10-07 QA 第 2 輪不核准後修訂：N1 G4 改為編輯前基線並與 commit 後(2)一致、G3→commit 連續執行；N2 O4(e) 範圍統一為整個 plans 目錄；N3 文件 commit 政策改寫真實理由；N4/N5 O4(g) 改為 Evidence 可 grep 內容並記錄 sha256 與 diff。

## Evidence（2026-10-07 執行；Contract 區塊自此不得修改，之後只能以 `contract-amend:` 補修訂記錄）
狀態用語：**診斷已部署、尚未被真實 timeout 觸發、截圖效果未驗證**；根因仍未知；本任務不宣稱「已修復」「已解決」。逐字證據全在 `evidence/`。

### O1（audit）— `evidence/o1-audit.md`、`evidence/baseline-g4.txt`
- `checked = 67` ＝ (a)39 ＋ (b)4 ＋ (c)8 ＋ (d)11 ＋ (e)3 ＋ (f)2，與 scope 完全相符，無計數差異。
- (a) 1 def（:148）＋36 有效呼叫＋2 被註解（:707、:1284）；新增 2 行位於 `BackTitle()` 函式體 `if time.time() - start_time > timeout:` 分支內，36 個呼叫點行為不變。
- (b) :139（`EnterGame()` 內）、:153（`BackTitle()` timeout 分支，解析到本檔 `def ExitAPP()` :1258，會點 `1729579032719.png` 並可能 `RebootRemote`，會改變畫面）、:1258 def、:1319（模組層級主流程，緊接 `InfinitePass()` 之後，已開檔核對）。
- (c) `Nikke.py` 5 處（4 有效＋1 註解 :1103）＋`common.py` 3 處（def :199、:354、:402）；`CapturePic` 保護範圍＝Python 層 `Exception`，Java 層未證實（accept）；檔名 21 字元 ≤ 22，不被截斷。
- (d) 11 組逐組判斷（適用：1、5、6；其餘不適用，各附理由）；(e) e1 已 `Skill("game-sikulix-index")`、e2 `ListAgents` 輸出、e3 `libs/common.py` 乾淨／`game-scheduler.ps1` 他人 WIP；(f) 2 個 `-U0` hunk（`MissionSpeEndDate`、`MissionSpeMissionRepeat`）。
- Findings 與 disposition：F-1 Java 層例外未證實 → accept；F-2 `game-scheduler.ps1` 他人 WIP → accept；F-3 Jython 負向對照字樣為 `SyntaxError` 而非 Contract 寫的 `IndentationError`（檢查仍有效：壞檔無 `COMPILE_OK`、錯誤指到縮排行）→ accept（Contract 已凍結，不改文字，於此說明）；F-4 4 個文件無法隔離 commit → defer 給使用者。

### O2（fix）— `evidence/o2-verification.txt`、`evidence/compile-before-and-negative.txt`、`evidence/jy_compile.py`
- (1) before vs after diff：`152a153,154`，只有 2 個新增行、0 刪除；行落在 `if … > timeout:` 與 `ExitAPP()` 之間（現為 `Nikke.py:153-154`，`ExitAPP()` 現為 :155）。
- (2) Jython：before、after 皆 `COMPILE_OK`；兩個負向對照皆產生 `SyntaxError`（見 F-3）。
- (3) CR 0→0、LF 1332→1334（恰多 2）、新增行 0 個 tab；縮排：`o2-verification.txt` 當時記錄為 13（與 Contract 的 12 不符，當時用的計數指令口徑不明），已用 `awk match(/^ */)` 重算（`evidence/contract-block-sha.txt`）：:153／:154／:155 皆為 12 個空格，與同分支 `ExitAPP()` 相同、符合 Contract，以重算為準；(4) 21 ≤ 22。
- (5) 本次未宣稱根因已解決。after sha256：`35fe0ee0ef40b1977d15f2acb80014e2e97217e0c39cfc0e9b1b06f365554d21`（交付當下重算相同）。

### O3（fix）— `evidence/o3-gates.txt`、`evidence/o3-postcommit.txt`
- game-automation repo commit **`b8f9548b9f5944051cbf742c068cb028cbb2e48d`**（parent `a3c16bc`），`1 file changed, 2 insertions(+)`，新增行與 O2 逐字相同；G1（cached 為空）、G2（HEAD＋2 行 vs 工作區 diff 恰為 2 處 WIP）、G3 皆通過後才 commit。
- commit 後：工作區 vs 新 HEAD `-U0` 仍恰為 2 個 WIP hunk；`git status --short` 244 筆與基線清單完全相同；cached 為空；`## main...origin/main [ahead 1]`，**未 push**。

### O4（fix）— `evidence/o4-baseline.txt`、`evidence/o4-verification.txt`、`evidence/o4-diffs-full.txt`
4 個文件已改工作區、未 commit，待使用者決定（本任務只 commit `plans/nikke-backtitle-timeout-capturepic/`）。
- 基線：3 個已追蹤檔合計 `476 insertions(+), 9 deletions(-)`（他人 WIP）；item 檔 untracked。
- (a) `agent/PROJECT.md` §9 列數 4→5，新列 :231 commit 欄為 `b8f9548`、位置 `Nikke.py:153-154`（已開檔核對）；(b) item 檔 `尚未被真實`＝2、`_BackTitleBreak`＝2、`未動手`／`已修復`／`已解決` 皆 0，檔頭狀態含「診斷已部署」；(c) `STATE.md` :89 該列已更新、禁用詞 0；(d) `PROCESS_LOG.md` 新增 1 節含 2026-10-07 與 `plans/nikke-backtitle-timeout-capturepic`；(e) 每個文件編輯前 vs 編輯後 diff 全文見 `o4-diffs-full.txt`（`o4-verification.txt` 內為截斷顯示，以 `o4-diffs-full.txt` 為準），只含本任務行（STATE 1 行改、PROJECT +1 列、PROCESS_LOG +16 行、item 狀態行＋追加段落）。
- (g) 編輯後 sha256：`STATE.md` `8dea5a21bf2d1fa3a6e07e9fcd1053e94e264fc92b350d9d5f442f2a8ad8746a`；`agent/PROJECT.md` `fe4597d5a2072dab3fcf1d98f2feb193e53c5e1826ede457c4d71721a8cde4fd`；`runtime/PROCESS_LOG.md` `4a7b719a7e38e3f479f0f6098d0c794acab598644527246ffd537c7acf459256`；item 檔 `33d044a1b71ecb4a9176187df7eb1370393e97d70fd995b059d7a472de487856`（交付當下重算皆相同）。若日後 sha 不同，代表他人已再編輯，以 `o4-diffs-full.txt` 對照。
- (f) Evidence commit 前置：Contract 三個 commit（73ac85f、5d64f5e、51f75f0）早於 Evidence；本段落寫入時 Contract 區塊原樣未動（寫入前後 Contract 區塊 sha256 一致，見 `evidence/contract-block-sha.txt`）。

### 後續觀察（不阻擋完成）
- 下次真實 `BackTitle_WhileForceBreak` 後，到 `0AutoLog\Detail\` 看是否有 `<HHMMSS>_BackTitleBreak.png`；沒有圖就查主 log 有無 `CapturePic Error`。在此之前，截圖效果視為未驗證。
