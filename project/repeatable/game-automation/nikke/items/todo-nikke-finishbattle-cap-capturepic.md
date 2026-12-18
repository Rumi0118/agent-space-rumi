# nikke-finishbattle-cap-capturepic（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/nikke-finishbattle-cap-capturepic`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/nikke-finishbattle-cap-capturepic/`（16 個文字檔）。
- 個資已換成佔位符。

---

## Contract        <- 執行前寫定，之後不得修改
objective: (1) 在 `Nikke.py` 的 `FinishBattle()` 迴圈 100 輪上限分支（`if tmp>100:`）、`savelog(...WhileForceBreak)` 之前補一次 `common.CapturePic(...)`，讓下一次 `FinishBattle_WhileForceBreak` 重現時留下當下畫面；只加診斷截圖，不改上限值、不改任何控制流程與回傳值、不判斷根因。(2) 把本機即將被封存的 10-07 事證截圖 `230805_BackTitleBreak.png` 複製到 nikke 專案的 `runtime/evidence/` 並附 MANIFEST。
使用者指示的詮釋（必須如實記錄）：使用者下的是 `/project-run 照你建議的做`；上一輪回報列了 5 個待裁示事項但沒有逐項標「建議」，因此本 Contract 把「建議的做」詮釋為：回報中「(1) 補 `FinishBattle()` 診斷 CapturePic」與「(5) 複製 `230805_BackTitleBreak.png` 保存事證」兩項（皆為診斷／保存、不改流程、可回復）；**其餘三項（docs commit、push `b8f9548`、F17 捲到底截圖、BackTitle 諮詢頁行為修改）回報時明說「待你決定」，不屬於「建議的做」，本任務不做**。若使用者的原意不同，由使用者在最終回報後糾正，本任務不擴大範圍。
inherits: project/repeatable/game-automation/nikke/items/todo-2026-10-08-finishbattle-100-cap-0531-0542.md（事實與選項(1)來源）；plans/nikke-backtitle-timeout-capturepic（同型先例，Contract／閘門／Jython 檢查手法）；commands/sikulix-maintain-method.md（規則1 註解只留一行指標、規則4 預期畫面要有失敗截圖、規則5 不編因果）；commands/sikulix-maintain-checklist.md（11 組）；commands/game-shared-change-guard.md（§0 先讀 game-sikulix-index、§A 共用檔案通知、§C 不得過早宣稱已修好、§D 診斷收斂不追旁支）
選題依據（為什麼只做這兩項）：(a) 同檔案已有三個一模一樣的先例，其中 `Nikke.py:628` 是同一種「`WhileForceBreak` 分支內補截圖」（`common.CapturePic(str(time.strftime('%H%M%S'))+"_FriendSendGiftWhileForceBreak")`），`Nikke.py:154` 是上一輪同型診斷（commit `b8f9548`）；(b) `CapturePic` 本身整段在 Python `try/except Exception` 內（`libs/common.py:199-217`），且被 `pic_click` 失敗路徑真實使用；(c) 新增只發生在每次撞到 100 輪上限時（NAS／本機 log 近 8 天共 7 次，10-05 ×5、10-08 ×2），對正常路徑零影響；(d) 不碰 `libs/common.py`、不需看畫面、不涉及使用者已裁示 defer 的 F2；(e) Jython 語法可用 `D:\Tools\sikulixide-2.0.5.jar` 的 `org.python.util.jython` 對檔案做 `compile()`（不執行）驗證；(f) 事證複製是純複製、不刪原檔、可回復
不做（out-of-scope，記錄不處理）：F2 `InfinitePassGetCheck`（使用者 2026-08-29 裁示先記錄不修）；F13 `PeopleAsk` timeout 補截圖；10-03 型 Java 例外記錄；`BackTitle()` 停在 諮詢 頁的行為修改（含 return-check）；F17 貼文頁捲到底截圖；push game 倉 `b8f9548`；commit 任何 workflow-backup 文件（除 `plans/nikke-finishbattle-cap-capturepic/**`）；`NikkeCheck.py`／`NikkeArkCap.py`／`PokeCard.py`／`GF2.py` 各自的函式；`libs/common.py`；`game-scheduler.ps1`（他人 WIP）；使用者在 `Nikke.py` 工作區已有的未 commit 設定修改（`MissionSpeEndDate`、`MissionSpeMissionRepeat`，必須原樣保留）；`FinishBattle()` 撞上限的根因判斷與修法（含：回傳 `None` 時呼叫端 `TribeTower()` `:755-756` 會再呼叫一次，這是**程式碼事實**，僅記錄、不推論為這兩次上限的原因）；O1 若發現其他 fix 類 finding，不新增 outcome，只記為 out-of-scope（Doctrine 8）
已知殘餘風險（accept，非 finding）：(R1) `CapturePic` 只保證攔住 Python 層 `Exception` 並寫 log；Java 層例外是否被攔住沒有證據，本 Contract 只主張「新增行風險低」。(R2) 新增行會增加上限分支的耗時（一次螢幕擷取，通常 <1 秒），相對 11 分鐘的上限等待可忽略。(R3) 檔名剛好 22 字元（`HHMMSS_FinishBattleCap`），恰在 `item[0:22]` 截斷上限邊界，不被截斷；日後若改名須重算。(R4) 同一分鐘內若連續撞上限，檔名會因 `HHMMSS` 精度到秒而互不覆蓋（上限之間約 11 分鐘），不構成風險
文件 commit 政策：`nikke/STATE.md`、`nikke/agent/PROJECT.md`、`nikke/runtime/PROCESS_LOG.md` 在工作區已有其他 session／先前未 commit 的修改，兩個 `items/todo-2026-10-0[68]-*.md` 與 `items/todo-2026-10-08-finishbattle-100-cap-0531-0542.md` 為 untracked 或帶有本 session 稍早（10-08 log-review）尚未 commit 的修改，HEAD 版缺對應列，快照隔離與 `--only` 兩條路都會污染他人內容或做不出來；類比 `commands/game-log-review.md`「邊界」章節（文件異動不自動 commit、等使用者確認）。本任務對這些文件**只改工作區、不 commit**，明確交給使用者決定；`runtime/evidence/2026-10-07-backtitle-timeout/`（新目錄）同樣只放工作區、不 commit；本任務只 commit `plans/nikke-finishbattle-cap-capturepic/**`
執行順序（凍結）：(0) 先做路徑限定的 Contract commit（`git add plans/nikke-finishbattle-cap-capturepic/` ＋ `git commit -m ... -- plans/nikke-finishbattle-cap-capturepic/`，只含此目錄；QA 核准後、任何其他動作之前）；(1) O1 盤點（含 G4 基線）；(2) **O5 先做**（該 png 是唯一有時效的項目，本機約保留 2 天會被 `push-log.ps1` 封存）；(3) O2 → O3；(4) O4；(5) 寫 Evidence 並做 Evidence commit（晚於 Contract commit）
targets:
  - <DROPBOX-ROOT>/Game/Sikulix.dota.v1.4/Sikulix-new/Nikke.sikuli/Nikke.py
  - <DROPBOX-ROOT>/Game/Ankulua/0AutoLog/Detail/230805_BackTitleBreak.png（唯讀，複製來源）
  - project/repeatable/game-automation/nikke/agent/PROJECT.md
  - project/repeatable/game-automation/nikke/items/todo-2026-10-08-finishbattle-100-cap-0531-0542.md
  - project/repeatable/game-automation/nikke/items/todo-2026-10-06-backtitle-15min-timeout-after-infinitepass.md（屬 O5，只追加 1 行指標；untracked 檔，以 scratchpad 複本 diff 核對）
  - project/repeatable/game-automation/nikke/STATE.md
  - project/repeatable/game-automation/nikke/runtime/PROCESS_LOG.md
  - project/repeatable/game-automation/nikke/runtime/evidence/2026-10-07-backtitle-timeout/**
  - plans/nikke-finishbattle-cap-capturepic/**
outcomes:
  - id: O1
    kind: audit
    statement: 動手前窮盡盤點本次改動的影響面與規則符合性：(a) `Nikke.py` 內所有 `FinishBattle(` 出現處（定義、有效呼叫、被註解者）與函式體全文，確認新增行只在 `if tmp>100:` 分支執行、回傳值與呼叫端行為不變；(b) `Nikke.py`＋`libs/common.py` 內所有 `CapturePic(` 出現處（確認簽名、檔名截斷規則 `item[0:22]`、例外處理範圍）；(c) `sikulix-maintain-checklist.md` 11 組逐組判斷適用與否；(d) 共用檔案與跨 session 檢查三項；(e) game-automation repo 的 `Nikke.py` 未 commit 修改範圍；(f) 新檔名長度計算；(g) 事證來源檔的存在與指紋
    scope: |
      (a) `FinishBattle\(` 共 12 處＝1 個 `def`（:711）＋10 個有效呼叫（:669、:755、:756、:766、:776、:781、:834、:916、:917、:918）＋1 個被註解掉的（:915）；
      (b) `CapturePic\(` 共 9 處＝`Nikke.py` 6 處（5 個有效呼叫 :154、:387、:399、:628、:698 ＋1 個被註解掉的 :1105）＋`libs/common.py` 3 處（`def` 於 :199、呼叫於 :354、:402）；
      (c) 11 個群組（`sikulix-maintain-checklist.md` 全部）；
      (d) 3 項：(d1) evidence 載明已 `Skill("game-sikulix-index")`（`game-shared-change-guard.md` §0）；(d2) 1 次 `ListAgents` 輸出（§A；若該工具在 session 中不可用，改用 `list_sessions` 或在 evidence 明寫「工具不可用」及改用的替代方式，仍算 1 項）；(d3) 1 次 game-automation `git status` 對 `libs/common.py` 與 `game-scheduler.ps1` 的檢查，預期：`libs/common.py` 乾淨、`game-scheduler.ps1` 已有他人未 commit 修改，本任務不碰兩者，記為 accept；
      (e) `git diff -U0 -- Sikulix.dota.v1.4/Sikulix-new/Nikke.sikuli/Nikke.py` 的全部 hunk（路徑必須是 repo 相對路徑；錯路徑會回 0 hunk），起草時為 2 個（`MissionSpeEndDate`、`MissionSpeMissionRepeat`），口徑一律 `-U0`；另在同一項內列 `git status --short -- Sikulix.dota.v1.4/Sikulix-new/Nikke.sikuli/` 全文，並記一筆 accept finding：`Nikke.html`（SikuliX 鏡像檔，已追蹤、工作區已有大幅未 commit 修改）、3 個被刪 png、未追蹤 png 皆為使用者／他人 WIP，與 `.py` 本就不同步，不納入本 commit、不改動；
      (f) 1 項：`HHMMSS_FinishBattleCap` 長度計算（6＋1＋15＝22）與 `CapturePic` 截斷規則逐步對照；
      (g) 1 項：`230805_BackTitleBreak.png` 來源檔存在，記錄大小（起草時 2236991 bytes）、mtime（10-07 23:08）與 sha256（起草時 `daf70b819f1a14e1da3582e2ec367ab1d09822d55e3f927a164235c5a9766542`）
    verification: evidence 的 `checked` 等於 (a)12＋(b)9＋(c)11＋(d)3＋(e)當下 `-U0` hunk 數（起草時為 2）＋(f)1＋(g)1＝39，且逐項列出枚舉（Grep 指令與輸出行號清單、11 組逐組「適用／不適用＋一句理由」、`ListAgents` 輸出、hunk 清單）；(a) 要逐一分類每個 `FinishBattle(` 為「def／有效呼叫／被註解」，並以函式體全文證明：`if tmp>100:` 分支原本只有 `savelog` 與 `break`，`break` 後函式沒有 `return`、因此回傳 `None`，新增行不改變這條路徑，且列出 `:755-756`（`if (not FinishBattle(...))` 會因 `None` 再呼叫一次）作為程式碼事實，不推論為成因；(b) 必須寫明 `CapturePic` 的保護範圍（Python 層 `Exception` 被攔住並寫 log，Java 層未證實列 R1 accept）；(f) 要逐字對照 `common.py` 的 `item.split("_",1)`、`os.path.basename(rest)`、`item[0:22]`；任一項實際計數與 scope 不符時要在 evidence 明寫差異與原因；每個 finding 都有 disposition（fix／accept／defer）
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: `Nikke.py` 的 `FinishBattle()` 上限分支在 `if tmp>100:`（現 :716）與 `savelog(1,'FinishBattle','WhileForceBreak')`（現 :717）之間恰好新增 2 行：一行指標註解 `# plans/nikke-finishbattle-cap-capturepic（2026-10-08）：撞上限前補診斷截圖`、一行 `common.CapturePic(str(time.strftime('%H%M%S'))+"_FinishBattleCap")`（縮排皆 12 個空格，與同分支 `savelog`／`break` 相同）；除此之外該檔案內容與改動前逐字相同（包含使用者既有的 2 處未 commit 修改）；上限值 `100`、`savelog(...)`、`break`、迴圈其餘部分與函式回傳值全部不變
    verification: (1) 編輯前**立即**把現行 `Nikke.py` 複製到 scratchpad 作為 before 快照並記錄其 sha256（起草時為 `35fe0ee0ef40b1977d15f2acb80014e2e97217e0c39cfc0e9b1b06f365554d21`，若不同須查明原因並如實記錄），改動後用 `diff` before vs after，輸出只有上述 2 個新增行、0 個刪除行，行號落在 `if tmp>100:` 與 `savelog(...)` 之間；(2) Jython 語法檢查：沿用 `plans/nikke-backtitle-timeout-capturepic/evidence/jy_compile.py`（內容 `compile(open(f,'rb').read(), f, 'exec'); print('COMPILE_OK')`，複製進本 plan 的 `evidence/` 並記其 sha256 與原檔一致）；指令 `java -cp D:\Tools\sikulixide-2.0.5.jar org.python.util.jython <script> <file>`；before 與 after 各跑一次，原文入 evidence 且皆印出 `COMPILE_OK`；另對一個刻意把新增行縮排弄錯的暫存檔跑同一指令作負向對照，必須「沒有 `COMPILE_OK` 且輸出含 `Error`」（上一輪實測錯誤類別為 `SyntaxError` 而非 `IndentationError`，以此口徑為準）；(3) 位元組層檢查：改動後 CR(0x0D) 數仍為 0、LF 數恰好比改動前多 2、新增行不含 tab、新增 2 行的縮排以 `awk 'match($0,/^ */){print RLENGTH}'` 量得皆為 12；(4) 新增檔名長度 22 字元，不超過 `CapturePic` 的 22 字元截斷上限，evidence 列出計算（含 `item[0:22]` 邊界說明）；(5) 本次不得宣稱「根因已解決」或「已修復」，evidence 只能寫「診斷已部署、尚未被真實上限觸發、截圖效果未驗證」，直到某次真實 `FinishBattle_WhileForceBreak` 之後在 `0AutoLog\Detail\` 看見對應 `*_FinishBattleCap.png` 才可補寫驗證結果（列為後續觀察，不阻擋本 Contract 完成）
  - id: O3
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 在 game-automation repo 產生一個**只含本次 2 行**的獨立 commit（`git show --stat` 為 1 個檔案、2 insertions、0 deletions），使用者在 `Nikke.py` 的 2 處未 commit 設定修改在 commit 之後仍完整保留在工作區（採 `sikulix-maintain-checklist.md` 群組 6「HEAD 快照隔離」手法：`git show HEAD:<path>` → scratchpad 套用同 2 行 → `git hash-object -w` → `git update-index --cacheinfo` → `git commit` 不帶尾端 pathspec），且工作區其他任何檔案不被納入此 commit、不被改動；**不 push**；game 倉為多 session 共用（起草時 pokecard session 正在並行 commit，HEAD＝`7e97299`、`ahead 2`），故所有 commit 前閘門與 commit 本身必須在同一條 shell 指令內連續執行（含 `git show HEAD:<path>` 快照、套用 2 行、G1、G2、G5、`hash-object`、`update-index`、G3、`git commit`，中間不得穿插其他指令）
    verification: 【commit 前必過閘門，任一項不過就不得 commit，改為停下記錄】(G1) `git diff --cached --name-only` 在 `update-index` 之前為空；(G2) scratchpad 的「HEAD＋2 行」版本與工作區 `Nikke.py` 做 `diff`，結果必須恰好等於 evidence 記錄的那 2 處 WIP（`MissionSpeEndDate`、`MissionSpeMissionRepeat`），不得有第 3 處差異（同時防止 WIP 在快照到編輯之間被使用者再改動，也防止 HEAD 在期間被他人推進後夾帶差異）；(G3) `update-index` 之後 `git diff --cached --name-only` 只有 `Sikulix.dota.v1.4/Sikulix-new/Nikke.sikuli/Nikke.py`，且 `git diff --cached` 只含那 2 個新增行；(G4) 在 O2 編輯**之前**記錄基線到 evidence：`git status --short` 全清單、repo 相對路徑的 `git diff -U0 -- <Nikke.py>` 全文（此時應只有 2 處 WIP）、`git status -sb` 的 ahead 數、`git log --oneline -5`、`git rev-parse HEAD`、`git rev-parse HEAD:<Nikke.py>`（起草時 blob＝`9cabd0ccb8a839e354e782a09da18aec77e44bda`，HEAD＝`7e9729958a0881ba5ddc3201b0afc8e5291674e8`）；(G5) 同一條指令內、`update-index` 之前一刻再執行 `git rev-parse HEAD:<Nikke.py>`，必須等於快照取用時（`git show HEAD:<path>` 同一刻）的 blob id，且等於 G4 記錄的 blob；不相等代表他人在期間 commit 了 `Nikke.py`，**中止、不 commit**、記錄並重做快照。【commit 後】(0) `git diff --name-only <G4 記錄的 HEAD> <新hash>^` 不含 `Nikke.py`，若新 commit 的 parent 不是 G4 記錄的 HEAD（他人並行 commit 了其他檔案），evidence 逐條註明該些 commit 的 hash 與其檔案清單；(1) `git show --stat <hash>` 恰好 1 個檔案、`2 insertions(+)`，且 `git show <hash>` 的新增行與 O2 的 2 行逐字相同；(2) commit 後 `git diff -U0 -- <Nikke.py>`（工作區 vs 新 HEAD）恰好只剩 G4 記錄的那 2 處 WIP，逐字相同；(3) 本 commit 的 `git show --stat` 不含任何其他檔案；`git status --short` 與 G4 記錄相比，若有差異只能是 `Nikke.py` 的 diff 縮小，或明確可歸因於他人並行動作的條目（例如他人的 commit 讓某些檔案消失於清單），evidence 要逐條註明；(4) 沒有執行 `git push`；`git status -sb` 的 ahead 數比 G4 記錄多（含他人並行 commit 時註明），並以 `git merge-base --is-ancestor <本hash> HEAD` 佐證本 commit 在 HEAD 祖先鏈上；(5) commit 訊息說明這是診斷-only 並指向 `plans/nikke-finishbattle-cap-capturepic`
  - id: O4
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: nikke 專案文件同步（不使用 MEMORY；只改工作區、依「文件 commit 政策」不 commit）：(a) `agent/PROJECT.md` §9「程式碼修復索引」表格新增 1 列（程式碼位置＝`Nikke.py` 的 `FinishBattle()` 上限分支實際行號、item 檔案＝`../items/todo-2026-10-08-finishbattle-100-cap-0531-0542.md`、一行摘要、commit＝O3 的 hash）；(b) `items/todo-2026-10-08-finishbattle-100-cap-0531-0542.md`：檔頭狀態行改為「診斷已部署、未驗證；根因未知」，「可能的方向」段落把選項(1)改寫為已實作的現況並保留選項(2)，不再含「尚未實作」「未裁示」，並追加一段寫明「尚未被真實上限觸發、效果未驗證、下次重現時去哪裡看（`0AutoLog\Detail\*_FinishBattleCap.png`，沒有圖就查主 log 有無 `CapturePic Error`）」，同時記錄程式碼事實「上限 `break` 後回傳 `None`，`TribeTower()` `:755-756` 會因此再呼叫一次」並明寫「不能因此推論 10-08 兩次上限的成因」；(c) `STATE.md` **只改待辦索引中該 item 的那一列（起草時為 :91）**，改為診斷已部署的現況，不得出現「已修復」「已解決」；`STATE.md` :25 的 10-08 逐日表列屬歷史記錄，**不動**；(d) `runtime/PROCESS_LOG.md` append 本次 `/project-run` 一節；(e) 本 Contract 的 Evidence 寫入 `plans/nikke-finishbattle-cap-capturepic/`（本 `.md` 的 Evidence 段落與 `evidence/` 子目錄），並以路徑限定 commit 只含 `plans/nikke-finishbattle-cap-capturepic/`（含 `.md` 與 `evidence/`），Contract commit 早於 Evidence commit
    verification: 【編輯前基線】對 4 個文件（PROJECT.md、item、STATE.md、PROCESS_LOG.md）各存一份編輯前複本到 scratchpad，記錄各自 sha256、`git status --short` 狀態與 `git diff --shortstat`；【編輯後逐項】(a) `agent/PROJECT.md` §9 表格列數比基線多恰好 1 列，該列 commit 欄位等於 O3 的 hash、程式碼位置行號與改動後 `Nikke.py` 實際行號一致（開檔核對）；(b) item 檔新段落含字串「尚未被真實」「`_FinishBattleCap`」「`:755-756`」，檔頭狀態行含「診斷已部署」且全檔不含「未動手」「已修復」「已解決」「尚未實作」「未裁示」（Grep 計數 0；若有歷史引用逐筆說明）；(c) `STATE.md` 該列已更新，不含「未動手」「已修復」「已解決」；(d) `PROCESS_LOG.md` 新增段落含日期 2026-10-08 與 `plans/nikke-finishbattle-cap-capturepic` 路徑；(e) 每個文件的編輯前複本 vs 編輯後 `diff` 只含本任務新增／修改的行（逐檔列出全文 diff），證明未動到他人 WIP 與本 session 稍早 log-review 的既有內容以外的行；(f) Evidence commit：`git diff --cached --name-only` 在 commit 前只含 `plans/nikke-finishbattle-cap-capturepic/` 底下的路徑，commit 後 `git show --stat` 只含該目錄；Contract 區塊在 Evidence 出現後未被修改（記錄 Contract 區塊 sha256 前後一致）；(g) Evidence 內載明「文件已改工作區、未 commit，待使用者決定」（可 grep），並記錄每個文件編輯後的 sha256 與 diff 全文
  - id: O5
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 把 `230805_BackTitleBreak.png` 複製（不是搬移）到 `project/repeatable/game-automation/nikke/runtime/evidence/2026-10-07-backtitle-timeout/230805_BackTitleBreak.png`，並在同資料夾新增 `MANIFEST.md`（比照 `runtime/evidence/2026-09-04-buynormal/MANIFEST.md` 的「來源／封存日期／觸發」寫法），記錄：來源完整路徑、複製前後 sha256 與大小、擷取時間（檔名時間 10-07 23:08:06；`Nikke.py:154-157` 的執行順序是 `CapturePic`→`ExitAPP`→`savelog`，故對照主 log 的 `ExitAPP_Start`（23:08:06），而 `BackTitle_WhileForceBreak` 實際記在 23:08:14、晚約 8 秒；MANIFEST 要引用這兩行主 log 原文，開檔核對後逐字貼入）、畫面內容的事實描述（開檔看過後只寫看得見的：諮詢 清單頁、0/10 等；不寫成因）、對應 item（`todo-2026-10-06-backtitle-15min-timeout-after-infinitepass.md`）；並在該 item 檔追加一行指向此資料夾的指標。**原檔不刪、不改**
    verification: 複製後目的檔 sha256 與 O1(g) 記錄的來源 sha256 相同（逐字相同）、大小相同；來源檔複製後仍存在且 sha256 不變；`MANIFEST.md` 含來源路徑、兩個 sha256、10-07 23:08 字樣、對應 item 檔名，且畫面描述前須實際開啟該 PNG（用 Read 看圖，evidence 記錄所見）；BackTitle item 檔為 untracked、無 git diff 可用：編輯前先複製到 scratchpad 並記 sha256，編輯後以 `diff` 核對恰好 1 個新增行、0 個刪除行，並記錄編輯後 sha256（此檔屬 O5，不列入 O4 的 4 檔基線）；整個資料夾只放工作區、不 commit；MANIFEST 全文不含「已修復」「已解決」
completion: all outcomes GREEN

## 修訂記錄
- 2026-10-08 QA 第 1 輪不核准後修訂（Evidence 尚未存在）：D1 O5 補 BackTitle item（untracked）編輯前複本＋diff 核對，並在 targets 註明屬 O5；D2 O3 補 G5（commit 前一刻 HEAD:Nikke.py blob 必須等於快照時與 G4 記錄）、同一條指令範圍明列、commit 後 (0) 檢查 parent 之間不含 Nikke.py；D3 O5 時間改對照 `ExitAPP_Start` 23:08:06，並要求 MANIFEST 引用兩行主 log 原文；D4 O1(e) 補 `Nikke.sikuli/` 狀態清單與 accept finding；D5 O4(c) 明定只改 STATE.md :91、:25 不動；D6/D8 新增「執行順序（凍結）」：Contract commit 先、O5 先於 O2/O3、Evidence commit 最後；D7 O1(d2) 補工具不可用 fallback。

## Evidence
執行日期 2026-10-08（Contract commit `b5de23e` 之後）。證據檔都在 `plans/nikke-finishbattle-cap-capturepic/evidence/`。依「執行順序（凍結）」實際順序：(0) Contract commit `b5de23e` → (1) O1（含 G4 基線，編輯前）→ (2) O5 → (3) O2 → O3 → (4) O4 → (5) 本 Evidence 與 Evidence commit。

**狀態用語**：診斷已部署、尚未被真實上限觸發、截圖效果未驗證、根因未知。**文件已改工作區、未 commit，待使用者決定**（`PROJECT.md`、兩個 item、`STATE.md`、`PROCESS_LOG.md`、`runtime/evidence/2026-10-07-backtitle-timeout/`）。任何倉都沒有 push。

### commit 清單
| 倉 | hash | 內容 |
|---|---|---|
| workflow-backup | `b5de23e` | Contract commit（只含 `plans/nikke-finishbattle-cap-capturepic/`） |
| game-automation | `d274376915d32fdd783b5c5a148a91f2ae536a1a` | `Nikke.py` 恰好 2 行（`1 file changed, 2 insertions(+)`），parent＝G4 記錄的 HEAD `7e97299`，未 push（`ahead 3`） |
| workflow-backup | 本 Evidence commit | 見 `git log -1 -- plans/nikke-finishbattle-cap-capturepic/`（hash 無法寫進自己的內容） |

### O1（audit）：checked = 12＋9＋11＋3＋2＋1＋1 = 39，實際計數與 scope 全部相符
- 全文：`o1-audit.md`；原始枚舉：`o1-enumerations.txt`（grep 輸出、`FinishBattle()` 函式體全文、`CapturePic()` 全文、22 字元計算）、`o1-d3.txt`、`baseline-g4.txt`。
- (a) `FinishBattle(` 12＝1 def＋10 有效呼叫＋1 被註解（:915）；`tmp>100` 分支原本只有 `savelog` 與 `break`，`break` 後沒有 `return`，回傳 `None`；`:755-756` 作為程式碼事實記錄，不推論為成因。(b) `CapturePic(` 9＝Nikke.py 6（5 有效＋1 註解）＋common.py 3；保護範圍＝Python 層 `Exception`（Java 層未證實，R1）。(c) 11 組：適用＝1、5、6，其餘不適用（逐組一句理由在 `o1-audit.md`）。(d1) 已載入 `game-sikulix-index`；(d2) 本 session 無 `ListAgents`，改用 `list_sessions`（已寫明）；(d3) `libs/common.py` 乾淨、`game-scheduler.ps1` 他人 ` M`，記 accept。(e) `-U0` 2 個 hunk（`MissionSpeEndDate`、`MissionSpeMissionRepeat`）＋`Nikke.sikuli/` 狀態全文（`Nikke.html` ` M`、3 ` D` png、多個 `??` png，accept）。(f) 22 字元，`item[0:22]` 剛好不截斷。(g) 來源 png 2236991 bytes、mtime 10-07 23:08:06、sha256 `daf70b81…6542`，與起草值相同。
- findings F1–F8 全部 accept（無 fix 類 finding，無新增 outcome）。

### O5（fix）：GREEN（先於 O2/O3 執行）— `o5-copy.md`
- 複製（`cp`）`230805_BackTitleBreak.png` 到 `project/repeatable/game-automation/nikke/runtime/evidence/2026-10-07-backtitle-timeout/`：目的檔與來源皆 2236991 bytes、sha256 `daf70b819f1a14e1da3582e2ec367ab1d09822d55e3f927a164235c5a9766542`（逐字相同）；來源仍存在、sha256 未變。
- 已用 Read 開啟該 png 看圖後才寫 `MANIFEST.md`（sha256 `1b27f298…bdd`，2990 bytes）：含來源路徑、複製前後 sha256／大小、10-07 23:08 字樣、主 log 第 227/228 行原文兩行（`23:08:14_BackTitle_WhileForceBreak`、`23:08:06_ExitAPP_Start`）、對應 item 檔名、畫面所見（「諮詢」列表頁、諮詢次數 0/10 等，不寫成因）；全文不含「已修復」「已解決」。
- BackTitle item（untracked）：編輯前複本 sha256 `4c643fd2…b367`，編輯後 `01fa8bae…08d2`，`diff` 恰好 `+1／-0`（`56a57`），LF 未變。

### O2（fix）：GREEN — `o2-diff.txt`、`o2-jython.txt`、`jy_compile.py`
- 編輯前 before 快照 sha256 `35fe0ee0ef40b1977d15f2acb80014e2e97217e0c39cfc0e9b1b06f365554d21`（與起草值相同）；編輯後 `6e30e84214dbce1d1c9a114fe50fffcfa8268a689c963a341bc48a2ad0a63d31`。
- `diff` before vs after：恰好 `716a717,718`，2 個新增行、0 個刪除行（:717 指標註解、:718 `common.CapturePic(str(time.strftime('%H%M%S'))+"_FinishBattleCap")`）；去掉這 2 行後與 before 逐字相同（含使用者 2 處 WIP）；上限 `100`、`savelog`、`break` 原樣。
- Jython `compile()`：BEFORE＝`COMPILE_OK`、AFTER＝`COMPILE_OK`；負向對照（CapturePic 行縮排改 10 格）＝無 `COMPILE_OK`、輸出 `SyntaxError: mismatched input '' expecting DEDENT`。`jy_compile.py` sha256 `f3b543c7…8eb2` 與先例原檔一致。
- 位元組：CR 0→0，LF 1334→1336（+2）；新增行 tab＝0；縮排 `awk match(/^ */)` 皆 12；檔名 22 字元（`item[0:22]` 邊界，R3）。
- 診斷已部署、尚未被真實上限觸發、截圖效果未驗證。

### O3（fix）：GREEN — `o3-gates.txt`、`o3-postcommit.txt`、`o3-extra.txt`、`o3-commit.sh`
- 快照→套用 2 行→G1→G2→G5→`hash-object`→`update-index`→G3→`git commit`（不帶尾端 pathspec）全部在 `o3-commit.sh` 同一次執行內連續完成。
- G4（編輯前，`baseline-g4.txt`）：HEAD `7e97299…`、`HEAD:Nikke.py` blob `9cabd0c…`、ahead 2、2 個 WIP hunk、cached 為空。G1 cached 空 PASS；G2 `diff(HEAD+2 行 vs 工作區)` 恰好等於 2 處 WIP PASS；G5 blob＝快照＝G4＝`9cabd0c…` PASS；G3 cached 只有 `Nikke.py`、`+2／-0` PASS。
- commit 後：(0) parent＝G4 HEAD `7e97299`，期間無他人並行 commit，`G4HEAD..parent` 不含 `Nikke.py`；(1) `git show --stat` 1 檔 `2 insertions(+)`，新增行與 O2 的 2 行 `cmp` 逐字相同；(2) 工作區 vs 新 HEAD `-U0` 恰好剩 2 處 WIP，與 G4 基線 hunk 逐字相同，工作區 `Nikke.py` sha256 仍 `6e30e842…3d31`；(3) `git status --short` 提交前後完全相同；(4) 未 push，`ahead 3`，`merge-base --is-ancestor` 成立；(5) 訊息為診斷-only，指向 `plans/nikke-finishbattle-cap-capturepic`，結尾含 Co-Authored-By。
- 觀察（accept）：與 G4 基線（20:23）相比，`Ankulua/GirlsFrontline/image/` 有 2 條 `??` 差異（他人／GF live Dropbox 改名），發生在基線與 commit 之間，與本 commit 無關（`o3-extra.txt`）。

### O4（fix）：GREEN（文件只改工作區、不 commit）— `o4-baseline.txt`、`o4-verification.txt`、`o4-diffs-full.txt`
- (a) `PROJECT.md` §9 表格資料列 5→6（多恰好 1 列）；新列：`Nikke.py:717-718`（開檔核對行號一致）、item＝`../items/todo-2026-10-08-finishbattle-100-cap-0531-0542.md`、commit＝`d274376`（與 game 倉實際 hash 一致）。
- (b) item：檔頭狀態行改為「診斷已部署、未驗證；根因未知…」；選項(1)改寫為已實作的現況、選項(2)保留；新增一節含「尚未被真實」「`_FinishBattleCap`」「`:755-756`」、去哪裡看（`0AutoLog\Detail\*_FinishBattleCap.png`，沒有圖查主 log `CapturePic Error`）、回傳 `None` 的程式碼事實與「不能因此推論 10-08 兩次上限的成因」。全檔「未動手／已修復／已解決／尚未實作／未裁示」Grep 計數皆 0。
- (c) `STATE.md` 只改 :91（`diff` 只有 `91c91`），:25 逐字未動；:91 不含「未動手／已修復／已解決」。
- (d) `PROCESS_LOG.md` 純追加 16 行（`944a945,960`）含 2026-10-08 與 `plans/nikke-finishbattle-cap-capturepic`。
- (e) 4 檔編輯前複本 vs 編輯後 diff 全文在 `o4-diffs-full.txt`；編輯後 sha256：`PROJECT.md` `379ce18b…c563`、item `ee1ac992…2ac2`、`STATE.md` `d6b170bf…b0ee`、`PROCESS_LOG.md` `be6f891f…89fc`。
- 觀察：`PROJECT.md` 也是 CRLF（Contract 只提 STATE.md），已以 CRLF 追加（231/231→232/232）；`STATE.md` CRLF 133/133 不變；`PROCESS_LOG.md` 以 LF 追加；item LF。

### 與 Contract 的差異（無改動 Contract）
- 無需 `contract-amend`。非偏差的小註記：`jy_compile.py` 實際內容是 `print('COMPILE_OK ' + f)`（Contract 括號內寫 `print('COMPILE_OK')` 為近似描述，判定口徑相同）；`PROJECT.md` 為 CRLF（Contract 未提）；他人並行造成的 `Ankulua/GirlsFrontline` 2 條 status 差異。
- Contract 區塊（前 57 行）sha256 在 Evidence 寫入前後比對見 `contract-block-sha.txt`。

### 殘餘問題／後續觀察
- 診斷效果未驗證：要等某次真實 `FinishBattle_WhileForceBreak` 之後在 `0AutoLog\Detail\` 看到 `*_FinishBattleCap.png`（沒有圖就查主 log 有無 `CapturePic Error`），屆時才能補寫驗證結果；根因未知；一次上限只截 1 張「撞上限當下」的畫面。
- R1（Java 層例外未證實）、R3（檔名剛好 22 字元）仍成立。
- 文件（含他人／先前 WIP）與 `runtime/evidence/2026-10-07-backtitle-timeout/` 未 commit；game 倉 `b8f9548`、`d274376` 未 push；以上待使用者決定。
- 使用者仍待決定（本任務未做）：docs commit、push game 倉、F17 捲到底截圖、`BackTitle()` 諮詢頁行為修改。
