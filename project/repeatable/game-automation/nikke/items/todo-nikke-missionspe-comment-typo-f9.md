# nikke-missionspe-comment-typo-f9（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/nikke-missionspe-comment-typo-f9`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/nikke-missionspe-comment-typo-f9/`（6 個文字檔）。
- 個資已換成佔位符。

---

## Contract        <- 執行前寫定，之後不得修改
objective: 修正 `Nikke.py` `MissionSpeEnter()` 的註解與程式碼不符（F9）：`timeout = 5 * 60             # 15 分鐘（秒數）`（約 :976）→ 註解改為 `# 5 分鐘（秒數）`。只改註解文字、不改任何可執行內容、不改行數（1 行取代 1 行）。**這不是 STATE FLOW**：這是純註解錯字，沒有點擊流程可轉；使用者「如果是點擊流程最好是可以修改成 STATE FLOW」是條件式偏好，本任務不屬於點擊流程。
inherits: project/repeatable/game-automation/nikke/（agent/AGENT.md 硬性規則、PROJECT.md）；commands/sikulix-maintain-method.md；commands/sikulix-maintain-checklist.md（11 組）；plans/nikke-closeremotechrome-loop-cap、plans/nikke-interceptionboss-daily-lock（同型 Contract／Jython 編譯檢查先例）；既有紀錄 items/todo-missionspe-comment-typo-f9.md（disposition：accept，順手改，非緊急；使用者既有裁示範圍內）。
選題依據（為什麼這項「有把握」）：(a) 事實直接：`Nikke.py` 內 6 行 `timeout =`，5 行註解與數字一致，只有 :976（`5 * 60` 註解 `15 分鐘`）不一致；「數字是對的、註解錯」的依據是既有 item 與 PROJECT.md:100 已判定「註解錯」（使用者 2026-08-29 accept），加 O1(b) 證明 `timeout` 僅用於比較、無其他分鐘語意（`write_log('MissionSpeEnter timeout')` 字串不含分鐘數，不作為佐證）；(b) 純註解、不改執行語意，用 Jython 編譯＋diff（1 個 `<`、1 個 `>`、其餘 0 差異）可完整驗證；(c) 依本 session 先前的盤點（未列入本 plan 的 O1），`Nikke.py` 的 `while` 迴圈只有 `CloseRemoteChrome()` 缺上限（已於 plans/nikke-closeremotechrome-loop-cap 處理），其他選項（F2 `InfinitePassGetCheck` 未定義、BackTitle DEFEAT 結算頁、scheduler）都需要使用者裁示預期行為或新樣板，不是有把握的修正。**誠實界定**：這是低價值修正（無行為影響）；選它是因為其他候選沒有把握，不是因為它重要。F2 `InfinitePassGetCheck` 未定義價值較高（item 記載 10-05 07:20:08 真實觸發 `NameError`，約 3 小時 12 分的 run 被整輪重跑），但 item 自述需使用者決定 InfiniteEnter 失敗後的預期行為，故刻意避開、留待裁示，不是疏忽。**未判定**：5 分鐘是否為 `MissionSpeEnter` 想要的逾時值（若原意是 15 分鐘則要改數字而非註解）——本任務沿用既有 accept 裁示（改註解）。
使用者指示詮釋（如實記錄）：同一組引數的第 3 次 /project-run。**本任務未做 STATE FLOW 化**：沒有適合轉換的點擊流程候選（`plans/nikke-flow-state-candidate-audit` 判 0 個候選，且之後的 GetHeart 已另行轉換），本任務不推翻該判定。
不做（out-of-scope）：任何可執行行的修改；`MissionSpe` 其他 F1／F6 項目；`libs/common.py`；`Nikke.py` 工作區既有的所有未 commit 修改（必須原樣保留，含 InterceptionBOSS 5 行、CloseRemoteChrome 7 行）；任何 game 倉 commit／push（AGENT.md 規則 6）。
已知殘餘風險（accept）：(R1) 註解行含全形括號與中文，編輯後須以 Jython 編譯確認編碼未壞；(R2) 本修正無執行期效果可驗證，Contract 完成只代表「註解與程式碼一致」。
文件 commit 政策：只 commit `plans/nikke-missionspe-comment-typo-f9/**`（先 Contract、後 Evidence，路徑限定、不 push、commit 前 `git diff --cached --stat` 確認）；nikke 專案文件只改工作區、不 commit（工作區含其他 session 未 commit 修改，由使用者統一決定）；game 倉不 commit。
執行順序（凍結）：(0) Contract commit；(1) O1；(2) O2；(3) O3；(4) Evidence 與 Evidence commit。
targets:
  - <DROPBOX-ROOT>/Game/Sikulix.dota.v1.4/Sikulix-new/Nikke.sikuli/Nikke.py
  - project/repeatable/game-automation/nikke/items/todo-missionspe-comment-typo-f9.md
  - project/repeatable/game-automation/nikke/agent/PROJECT.md
  - project/repeatable/game-automation/nikke/runtime/PROCESS_LOG.md
  - project/repeatable/game-automation/nikke/USER-PROMPT.md
  - plans/nikke-missionspe-comment-typo-f9/**
outcomes:
  - id: O1
    kind: audit
    statement: 動手前窮盡盤點：(a) `Nikke.py` 全部 `timeout =` 行的數字與註解是否一致；(b) `MissionSpeEnter()` 函式體內 timeout 實際用法；(c) `sikulix-maintain-checklist.md` 11 組適用性；(d) `Nikke.py` 改動前基線；(e) Nikke 未在執行的前置檢查；(f) 既有 F9 紀錄
    scope: |
      (a) `grep -n 'timeout *=' Nikke.py` 起草時共 6 行（:120、:150、:389、:461、:976、:1206），逐行記錄「數字（分鐘）」與「註解分鐘」並判定一致／不一致；預期 5 一致、1 不一致（:976）；
      (b) 1 項：開檔讀 `MissionSpeEnter()` 全文，確認 `timeout` 是 `time.time() - start_time > timeout` 的比較對象、`break` 前寫 `MissionSpeEnter timeout`，無其他引用；
      (c) 11 組逐組「適用／不適用＋一句理由」；
      (d) 1 項：`Nikke.py` 的 sha256（起草參考值 `2546ce9132ba52d5effb30880bc5ef613739c19966b6e406ac8b4bb15d69628b`，實測不同只如實記錄為新基線，不 RED）、LF／CR 數、`git diff -U0`（game 倉相對路徑，工作目錄 `<DROPBOX-ROOT>\Game`）hunk 清單；
      (e) 1 項：`Get-CimInstance Win32_Process`（java／javaw）命令列檢查，必須沒有帶 `-r ...Nikke.sikuli` 者（空白 IDE `javaw -jar ...sikulix.jar` 不阻擋）；
      (f) 3 項：(f1) `items/todo-missionspe-comment-typo-f9.md` 全文；(f2) `agent/PROJECT.md` 內 `MissionSpeEnter` 列（約第 100 行，記 924，實際約 974）；(f3) `STATE.md` 待辦索引 F9 列（grep 定位，不修改）
    verification: evidence 的 `checked` 必須等於 (a)6＋(b)1＋(c)11＋(d)1＋(e)1＋(f)3＝23；總量固定，不得事後重算：任一項計數與 scope 不符（(a) 若不是 6 行、(d) 的 sha256 依上述規則不判 RED）須走 `contract-amend:` 修訂後再繼續；逐項列出枚舉（指令與輸出、各行原文）；(a) 若實測不是「5 一致、1 不一致」，如實記錄並重新判定 O2 範圍，不得照抄 Contract 敘述；每個 finding 都有 disposition（fix／accept／defer）；F-類 fix finding 至少含「`:976` 註解與數字不符」一條
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: `Nikke.py` 的 `MissionSpeEnter()` 內 `timeout = 5 * 60` 該行註解由 `# 15 分鐘（秒數）` 改為 `# 5 分鐘（秒數）`；其餘位元組與改動前相同（刪 1 行、增 1 行，行數不變）
    verification: (0) P1：編輯前一刻與編輯後一刻各跑一次 Win32_Process java 檢查，皆無 `-r ...Nikke.sikuli`，任一次有即 RED 並停手（編輯後才發現為熱編輯警示，不能撤銷編輯：須核對該 run 載入新舊版再決定是否重跑 Jython 編譯）；(1) 編輯前立即複製 `Nikke.py` 到 scratchpad 作 before 並記 sha256，與 O1(d) 基線比對，不一致即 RED 並走 `contract-amend:`；改動後 `diff before after` 輸出恰好 1 個 `<`、1 個 `>`（一組 `c` 變更），`<` 行為 `    timeout = 5 * 60             # 15 分鐘（秒數）`、`>` 行為 `    timeout = 5 * 60             # 5 分鐘（秒數）`（空白與縮排與 `<` 行逐字相同，只有註解的 `15` 變 `5`）；(2) Jython 語法檢查：沿用 `plans/nikke-closeremotechrome-loop-cap/evidence/jy_compile.py`（複製進本 plan `evidence/`，sha256 與原檔一致），指令 `java -cp D:\Tools\sikulixide-2.0.5.jar org.python.util.jython <script> <file>`；before 與 after 各跑一次皆 `COMPILE_OK`；(3) 位元組層：CR 數相同、LF 數相同（行數不變）、總位元組數 before−after＝1（少一個字元 `1`）、不含 tab 新增；(4) 語意：`diff` 證明只有註解尾端文字不同（`#` 之前的位元組逐字相同，可用 `cut -d'#' -f1` 比對該行）；(5) 本任務不得宣稱「已修復」「已驗證」，evidence 只能寫「註解已與程式碼一致、Jython 可編譯、無執行期行為變更」
  - id: O3
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: nikke 專案文件同步（只改工作區、不 commit、不寫 MEMORY）：(a) 在 `items/todo-missionspe-comment-typo-f9.md` 檔尾追加一節「2026-10-22 /project-run 追加」，含 `事實`／`不能說`／`待裁示` 三段（不改既有段落）；(b) `agent/PROJECT.md` 內 `MissionSpeEnter` 列（約第 100 行）的最後一格尾端附加「（2026-10-22 註解已改為 5 分鐘，見 plans/nikke-missionspe-comment-typo-f9；此列為改動前描述）」，表格列數不變；該列行號 924 為既有過期值，本任務不修；(c) `runtime/PROCESS_LOG.md` append 本次 `/project-run` 一節（標明第 3 次，同引數）；(d) `USER-PROMPT.md` 檔尾 append 1 段（標明「第 3 次 /project-run，同引數」），兩句引文逐字為「找一個有把握的問題修正」「如果是點擊流程最好是可以修改成 STATE FLOW」；(e) 不動 `STATE.md` 與其他 item
    verification: 編輯前先記錄上述 4 檔與 STATE.md 的 sha256 與複本；編輯後 diff：item 只有檔尾新增行、PROJECT.md 恰 1 行變更（`<`1／`>`1，僅該列尾端附加文字）、PROCESS_LOG 與 USER-PROMPT 只有檔尾新增行；任何其他差異即 RED（不得覆寫他人改動）；`STATE.md` sha256 前後相同；item 追加節含 `事實`（含 O1(a) 6 行對照表與改動前後原文）／`不能說`（含「無執行期行為變更，無可觀察效果」「F9 是否尚有其他註解不符：僅查了 timeout 行，未查其他註解」）／`待裁示`（無，或 STATE FLOW 化對照說明）；禁用詞檢查：四檔新增行 Grep「已修復」「已解決」「已驗證」「修復完成」「已修好」「已生效」計數 0；PROCESS_LOG 新增段落含日期 2026-10-22 與 `plans/nikke-missionspe-comment-typo-f9`；Evidence 內載明「文件已改工作區、未 commit；game 倉 `Nikke.py` 未 commit，待使用者決定」（可 grep）
completion: all outcomes GREEN

## Evidence        <- 執行中／後才填
- outcome: O1
  checked: 23  # (a)6 + (b)1 + (c)11 + (d)1 + (e)1 + (f)3
  enumeration: evidence/O1-enumeration.md（6 行 timeout 對照表、函式本文、11 組判斷、基線、P1、3 項既有紀錄）；evidence/O1-baseline-gitdiff-U0.txt（20 hunk）
  findings:
    - id: F-1
      location: Nikke.py:976 `MissionSpeEnter()` 註解「15 分鐘」，數字 `5 * 60`
      issue: 註解與程式碼不符（6 行 timeout 中唯一不一致）
      disposition: fix（O2）
    - id: F-2
      location: item 內文 :916-917、PROJECT.md:100 記 924
      issue: 行號已過期（實際 :976／:974）
      disposition: accept（PROJECT.md 該列附加說明，不修行號）
    - id: F-3
      location: MissionSpeEnter timeout 值
      issue: 5 分鐘是否為預期逾時值未判定
      disposition: accept（沿用 2026-08-29 accept 裁示）
  deviations: (d) game 倉 diff 為 20 hunk／84 insertions／35 deletions（run 2 的 O1 為 18 hunk／77），如實記錄為新基線；sha256 與起草參考值相同。
- outcome: O2
  evidence: |
    (0) P1：編輯前、後各一次 Win32_Process java 檢查，皆無 `-r ...Nikke.sikuli`（僅空白 IDE PID 4336 與 Ankulua 的 -r 行程）。
    (1) before sha256 2546ce91…628b 與 O1(d) 基線相同；after sha256 80d50a8d…b330；evidence/O2-diff.txt：恰 1 組 `976c976`，`<` 為 `    timeout = 5 * 60             # 15 分鐘（秒數）`，`>` 為 `    timeout = 5 * 60             # 5 分鐘（秒數）`。
    (2) Jython（jy_compile.py sha256 f3b543c7…8eb2 與原檔一致）：before COMPILE_OK、after COMPILE_OK。
    (3) 位元組：64644→64643（差 1）；CR 0→0；LF 1385→1385。
    (4) `cut -d'#' -f1` 比對 :976 前綴：PREFIX_SAME。
    (5) 狀態：註解已與程式碼一致、Jython 可編譯、無執行期行為變更；game 倉 `Nikke.py` 未 commit，待使用者決定。
- outcome: O3
  evidence: |
    編輯前 sha256（evidence/O3-sha.txt 的 pre 段）：item 0df16dbc…、PROJECT.md ff775d41…、PROCESS_LOG 728aea8c…、USER-PROMPT 7c578b5d…、STATE.md de12fbc9…。編輯後：item b95ba46b…、PROJECT.md 62db6849…、PROCESS_LOG a8e1f80f…、USER-PROMPT 34536c64…、STATE.md de12fbc9…（不變）。
    逐檔 diff（evidence/O3-diff.txt）：item +25/-0（檔尾新增）、PROJECT.md `<`1／`>`1（僅 :100 列尾端附加）、PROCESS_LOG +7/-0、USER-PROMPT +9/-0（CRLF 保留，CR 95→104）。禁用詞 Grep 四檔新增行計數 0（初次檢查 item 有 1 處在否定句中的字樣，已改寫後重查為 0）。PROCESS_LOG 新增段含 2026-10-22 與 plans/nikke-missionspe-comment-typo-f9。
    文件已改工作區、未 commit；game 倉 `Nikke.py` 未 commit，待使用者決定。
