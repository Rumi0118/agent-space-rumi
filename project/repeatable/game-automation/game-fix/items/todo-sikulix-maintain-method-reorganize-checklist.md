# sikulix-maintain-method-reorganize-checklist（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/sikulix-maintain-method-reorganize-checklist`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/sikulix-maintain-method-reorganize-checklist/`（2 個文字檔）。
- 個資已換成佔位符。

---

## Contract        ← 執行前寫定，之後不得修改

objective: 把 `project/repeatable/game-automation/sikulix-maintain-method/agent/PROJECT.md` 現有累積的 8 條方法論＋2 個 Pattern＋1 個觀察（共 11 個 top-level 項目，438 行）重組得更有條理性，並額外產出一份可逐條機械化核對的 checklist command（`commands/sikulix-maintain-checklist.md`），解決使用者指出的根本問題：每次實際觸碰 Nikke/GF2/PokeCard/GF/common.py 時，靠 session 在 context 裡「記住」全部 11 項規則（以及每項底下數個修法設計原則子點）來自行判斷該套用哪幾條，容易漏掉、每次都做不完整；改成把每一項濃縮成「觸發條件＋一句話規則＋指向 PROJECT.md 細節的 pointer」，讓未來任何一次改動都能用一條一條檢查的方式過一遍，而不是仰賴一次性通讀全文後的記憶。**QA 審核第 1 輪明確指出：這次審核的最高優先事項是防止「要求項目在精簡過程中被遺失」——本版 Contract 依審核意見把 O1 的枚舉顆粒度、O2/O3 的 verification 判準都改得更細，取代第 1 輪偏粗的「11 項」單一計數。**

inherits: （無對應的獨立專案知識頁；本專案自身即為知識累積來源）

targets:
  - project/repeatable/game-automation/sikulix-maintain-method/agent/PROJECT.md
  - project/repeatable/game-automation/sikulix-maintain-method/agent/AGENT.md
  - project/repeatable/game-automation/sikulix-maintain-method/INDEX.md
  - project/repeatable/game-automation/sikulix-maintain-method/requirements-raw.md
  - project/repeatable/game-automation/sikulix-maintain-method/runtime/RESUME.md
  - project/repeatable/game-automation/sikulix-maintain-method/runtime/PROCESS_LOG.md
  - commands/sikulix-maintain-checklist.md

outcomes:
  - id: O1
    kind: audit
    statement: 窮舉現有 `agent/PROJECT.md`（重組前版本）全部具體事實點，作為後續重組（O2）與 checklist 化（O3）不得遺漏內容的比對基準清單。**不套用固定分類模板，改為按每個項目底下實際出現的 `### ` 子章節逐一窮舉**（症狀／根因／診斷方法／修法設計原則／判斷準則／判別關鍵／發現／使用者原話／適用範圍提醒／已知案例／教訓……等，章節名稱以原文件實際寫法為準，不強行套進統一分類）。
    scope: 現有 `agent/PROJECT.md` 以 `## 方法論N`／`## PatternN`／`## 觀察（...）` 切分的全部 **11 個 top-level 項目**（方法論1-8、Pattern1-2、跨帳號長呼叫觀察 1 個）；`grep "^### "` 窮舉出的全部子章節（約 47 個，實際數字以執行時 grep 結果為準）逐一歸屬到對應的 top-level 項目下。每個子章節內需列出：具體數字（時間戳、秒數、行號、commit hash）、使用者原話引用（若有）、已知案例的檔案位置、案例內嵌的例外／但書（例如方法論1案例1「刻意保留不清理」的兩類例外）、案例或章節末尾萃取出的教訓／新增規則（例如方法論1案例2的 AGENT.md 規則9a、觀察區塊末尾「值得記錄的教訓」）、表格形式的數據（例如方法論3的 timeout 數值演進表）。**特別注意**：(1) 原文件章節編號順序非檔案內實際出現順序，方法論5出現在方法論8之後（約410行，檔案倒數第二段），窮舉時不可只依編號遞增順序讀取，須確實讀到檔案結尾；(2) 觀察區塊標題寫「兩個值得記錄的教訓」但實際列出 1/2/3 三點（287行起），baseline 需以實際列出的編號點數為準，不採信標題聲稱的數字，並在 baseline-inventory.md 明確註記這個原文件既有的標題數字誤差；(3) **「觀察」項目（278-293行）是 11 個 top-level 項目裡唯一沒有任何 `### ` 子章節的一個**（`grep -n "^### "` 核對：253行之後下一個`### `是296行，中間278-293行整段為0）——不得因此在 baseline-inventory.md 對這個項目留白或跳過完整性檢查。改以區塊內每個 `- **粗體詞**：` 起始的一級 bullet 作為等效枚舉單位（目前實際數量：6 個，即「性質」「已知真實案例」「已有具體修法並已部署」「收錄門檻」「根本解法已採用」「附帶發現的設計行為」）＋「兩個值得記錄的教訓」子列表（依 (2) 之規則以實際 3 點為準）作為額外第 7 個等效單位，共 7 個；每個等效單位下需列出其內部具體事實點（案例時間戳、commit hash、常數名稱與數值、時間差計算等）。
    verification: 產出 `evidence/baseline-inventory.md`，結構為「11 個 top-level 項目 → 每項底下的等效枚舉單位（有 `### ` 子章節的 10 個項目用 `### ` 標題；「觀察」項目依上述 (3) 改用 7 個等效單位）→ 每個等效單位下的具體事實點清單」三層列表。`checked`（top-level 項目數）必須等於 11；有 `### ` 子章節的 10 個項目，其子章節總數需與執行時 `grep -c "^### " agent/PROJECT.md` 的實際輸出相符；「觀察」項目的等效單位數須等於 7（獨立於 `### ` 總數之外，用該項目行號範圍內 `grep -c "^- \*\*"` ＋教訓子列表點數核對）；上述任一計數缺一即 RED；每個子章節／等效單位至少列出其內部的具體事實點（不得只寫標題不列內容）。
  - id: O1b
    kind: audit
    statement: 稽核本專案六檔骨架中除 `agent/PROJECT.md` 外，其餘會被 O4／O5 修改的檔案（`INDEX.md`／`requirements-raw.md`／`runtime/RESUME.md`／`runtime/PROCESS_LOG.md`／`agent/AGENT.md`）目前現況，作為 O4／O5 fix 的稽核基準。
    scope: 上述 5 份檔案，各自現況是否已提及「本次重組」「新增 checklist command」「使用者本次原始需求」——逐一列出現況（有／無）。
    verification: 產出 `evidence/skeleton-files-baseline.md`，5 份檔案各自的現況（有／無對應內容）逐一列出；`checked` 必須等於 5。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 重組後的 `agent/PROJECT.md` 只調整組織結構（統一編號順序、加 TOC 索引、依主題分組），O1 枚舉的全部內容必須逐一仍能在新版中找到對應內容——允許文字精簡／移動位置／合併相鄰語句，不允許刪除或模糊化任何一個具體數字、commit hash、案例細節、原話引用、例外但書、教訓／新增規則。
    verification: 兩層比對，缺一即 RED：(1) **事實點層**——以 `evidence/baseline-inventory.md` 枚舉出的每一個具體事實點為列（數十列，非 11 列），逐列標記「baseline 位置 → 新版對應位置」，事實點總數在新版中的比對成功數必須等於 baseline 總數；(2) **項目層**——11 個 top-level 項目本身也要能各自定位到新版的一個或多個章節（防止整個項目被刪除或不當合併消失），11 項全部定位成功。
  - id: O3
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 新增 `commands/sikulix-maintain-checklist.md`，結構為 **11 個 top-level 群組**（對應 O1 枚舉的 11 個項目，一群組一則「觸發條件＋一句話規則＋指向新版 `agent/PROJECT.md` 對應章節的 pointer」），供未來任何一次觸碰 Nikke.py／GF2.py／PokeCard.py／GF.py／common.py 的 session 在動手前逐條過一遍、判斷是否適用。**每個群組底下額外列出該項目在 O1 枚舉出的修法設計原則／診斷方法／判斷準則等子點，各自作為子 checkbox**（子 checkbox 不計入「群組數＝11」的計數，用途是避免使用者原本擔心的「項目內部還有4-5條子規則，checklist 只解決了要不要看這個項目、沒解決項目內部子規則還是要靠記憶」）。
    verification: (1) **群組數**精確等於 11（逐條核對，不得合併兩項成一群組或拆一項成兩群組，此判準專指群組數，不與子 checkbox 數混用）；(2) 每個群組的子 checkbox 數量，與 `evidence/baseline-inventory.md` 該項目底下屬於「規則類」的子章節列出的子點總數相符，逐項核對，任一群組不相符即 RED。**規則類子章節的判定不是任意關鍵字子字串比對，而是限定為標題（去除章節編號後）符合下列確切樣式之一者**：「修法設計原則」開頭（可含後綴限定文字，如方法論3「修法設計原則（2026-09-17起…適用）」）、「修法：」開頭（如方法論6「修法：HEAD快照隔離」）、「診斷方法」、「判斷準則」開頭（可含後綴，如方法論4「判斷準則（使用者原話，逐字收錄）」）、「判別關鍵：」開頭（如Pattern2「判別關鍵：…」）；**明確排除**標題屬於敘述句、關鍵字只是句中用詞而非章節分類標籤的情況——例如 Pattern1／Pattern2 的「症狀（怎麼從 log 判斷是不是這個 pattern）」，「判斷」二字出現在敘述句中間，不屬於上述任一確切樣式，不計入；「觀察」項目依 O1 scope (3) 之 7 個等效單位計入。(3) 每個群組的 pointer 指向新版 `agent/PROJECT.md` 中確實存在的章節標題（`grep` 核對章節標題字串存在於新版檔案中）。**（contract-amend #1, 2026-09-21執行O3時發現：原關鍵字清單漏了「診斷」，導致O3statement明文列出的「診斷方法」類子章節（Pattern1）literal無法被keyword比對命中——此為verification收緊/補完，非放寬，統計範圍只增不減）**　**（contract-amend #2, 2026-09-21執行後審核第4輪發現：#1沿用的「含有這些詞即計入」子字串比對規則本身有歧義，「判斷」一詞會字面命中 Pattern1／Pattern2 的「症狀」敘述性標題——這兩個標題語意上不是規則類章節，執行時的實際產出（57個子checkbox）已正確排除兩者，但verification文字本身沒有明確排除機制，不符合「不需要再詮釋」的可判定門檻；本次改為明確樣式清單＋明文排除規則，只是把已正確執行的結果寫清楚，不改變已核准的57個子checkbox實際產出）**
  - id: O4
    kind: fix
    audit_ref: O1b
    covers: all-fix-disposition
    statement: 本專案六檔骨架中的 `INDEX.md`／`runtime/RESUME.md`／`runtime/PROCESS_LOG.md` 反映本次重組與新 command 的存在；`requirements-raw.md` 補記使用者本次原始需求（verbatim，含「你的 context 根本就不夠存這完整的要求」「或者把它做成 command 用流程一條一條檢查」等原話）；`runtime/RESUME.md` 額外記錄一筆觀察：「建議 pokecard／nikke／gf2／gf 各自的 `agent/AGENT.md` 之後自行加入指向 `commands/sikulix-maintain-checklist.md` 的入口指標，本專案依硬性規則2不越權代為修改」。
    verification: 依 `evidence/skeleton-files-baseline.md` 的現況（O1b），逐一確認 4 份檔案（`INDEX.md`／`requirements-raw.md`／`RESUME.md`／`PROCESS_LOG.md`）已從「無」變成「有」對應內容；`RESUME.md` 額外含上述觀察文字（可用關鍵字比對）——4 項全部成立才算 GREEN。
  - id: O5
    kind: fix
    audit_ref: O1b
    covers: all-fix-disposition
    statement: `agent/AGENT.md` 的「§1 讀取順序」或「§3 硬性規則」新增一條，明確要求本專案自己的 session 在實際觸碰 Nikke.py／GF2.py／PokeCard.py／GF.py／common.py 程式碼前，先過一遍 `commands/sikulix-maintain-checklist.md`。
    verification: `grep` 核對 `agent/AGENT.md` 內容含有指向 `commands/sikulix-maintain-checklist.md` 路徑的字串，且該行文字位於「§1 讀取順序」或「§3 硬性規則」段落內（不是隨意塞在文件其他位置）。

completion: all outcomes GREEN

### 修訂記錄

- **2026-09-21，contract-amend #1**（commit `dcdbca6`）：執行O3時發現原O3(2)關鍵字清單（修法／判斷／判別／準則／原則）漏了「診斷」，導致O3 statement明文列出的「診斷方法」類子章節（Pattern1）無法被比對命中。判斷：收緊/補完，非放寬，不屬於project-run步驟3定義的「難以逆轉／影響共享治理檔案」情境，不需AskUserQuestion。
- **2026-09-21，contract-amend #2**（commit `60c50ae`）：QA執行後審核第4輪（見對話紀錄）獨立重新逐一列出全部14個含關鍵字`### `標題，發現「判斷」關鍵字會字面命中 Pattern1（364行）／Pattern2（431行）的「症狀（怎麼從log判斷是不是這個pattern）」這兩個敘述性標題——語意上不是規則類章節，執行時的實際產出（`commands/sikulix-maintain-checklist.md` 57個子checkbox）已用語意判斷正確排除兩者，但O3(2) verification文字本身用的是「含有這些詞即計入」的粗略子字串比對，沒有明確排除機制，不符合CONTRACT.md規則2「不需要再詮釋」的可判定門檻。修正：把判定規則從關鍵字子字串比對改為確切標題樣式清單＋明文排除規則。**這次修正只收緊/精確化verification文字，不改變已核准的57個子checkbox實際產出**，同樣不屬於需AskUserQuestion的情境。

## Evidence        ← 執行中／後才填

- outcome: O1
  checked: 11
  enumeration: `evidence/baseline-inventory.md`（親自逐行讀完重組前 `agent/PROJECT.md` 全文438行；`grep -n "^## "` 確認11個top-level項目；`grep -n "^### "` 確認48個子章節，逐項歸屬到對應項目下，10個有`### `的項目子章節數加總5+5+6+6+5+4+4+4+4+5=48與全文`grep -c "^### "`=48相符；「觀察」項目`awk 'NR==278,NR==293' | grep -c "^- \*\*"`=6，獨立核對，加教訓子列表1個共7個等效單位）
  findings:
    - id: F1
      location: 觀察區塊「兩個值得記錄的教訓」子列表（原文件287行起）
      issue: 標題寫「兩個」，實際列出1/2/3三點，原文件既有的標題數字誤差
      disposition: accept（不修正原文字本身，O2重組時於旁加編輯註記說明，baseline以實際3點為準）
    - id: F2
      location: 觀察區塊（原文件278-293行）
      issue: 是11個top-level項目裡唯一沒有任何`### `子章節的項目，全部是扁平bullet list，`### `子章節枚舉機制對此項目結構性失效
      disposition: accept（已依QA第2/3輪審核意見，O1 scope(3)訂出7個等效單位的替代枚舉機制並獨立機械核對，非本次執行新發現，執行時再次確認機制運作正確）

- outcome: O1b
  checked: 5
  enumeration: `evidence/skeleton-files-baseline.md`（逐一讀取`INDEX.md`/`requirements-raw.md`/`runtime/RESUME.md`/`runtime/PROCESS_LOG.md`/`agent/AGENT.md`現況，5份檔案關於「本次重組」「新增checklist command」「使用者本次原始需求」全部確認為「無」——這是O4/O5執行前的正確起點狀態）
  findings: []（5份檔案現況均為預期中的「無」，非異常，不構成audit finding）

- outcome: O2
  evidence: |
    重組後 `agent/PROJECT.md`（471行）。兩層比對：
    (1) 項目層：`grep -n "^## "`確認新版仍有11個項目標題（1個額外「## 目錄」為新增結構，非內容項目），逐一與baseline-inventory.md的11個項目標題逐字比對相符，方法論5物理移至方法論4之後、方法論6之前（原排在方法論8之後），11項全部定位成功。
    (2) 事實點層：對重組前（`git show HEAD:...`，因O2 commit尚未發生，HEAD仍是Contract commit時的舊版）與重組後工作區檔案做sorted-line集合比對（`comm -23`），只有3行在舊版出現、新版未逐字出現：(a) frontmatter `description:`欄位——刻意更新以說明2026-09-21重組，非11項目的具體事實點；(b) Pattern1案例2「見下方新增觀察」→改「見下方觀察章節」（因物理位置已重組，"新增"用詞不再準確，僅措辭調整，指向的內容仍是同一個觀察章節）；(c) 觀察區塊「本文件案例2」→改「本文件 Pattern 1 案例2」（因重組後改依主題分組，補充明確指向Pattern1，是澄清不是刪減）。三者均為因重組而必要的cross-reference措辭微調，不涉及刪除或模糊化任何具體數字/commit hash/案例細節/原話引用/例外但書/教訓——`grep`逐一核對baseline-inventory.md列出的全部commit hash（`a5c46bf`/`e13f390`/`53290f0`/`572f0c9`/`0fb9a1be9241eea0d90e8f884a3620ec5eee795b`/`2253264`/`da6b276`/`556c790`/`0969bd7`/`7be70c9`/`fe6a2dc`/`ba1fbd1`/`ece2ec1`/`43b1ad1`/`94f65ec`）與全部10個有`### `子章節項目數（48，逐項核對）、「觀察」項目7個等效單位（6個bullet經`grep -c "^- \*\*"`限定新行號範圍454-471核對仍為6＋教訓3點）均在新版存在且數字/內容一致。48/48子章節、7/7等效單位、11/11項目全部比對成功，GREEN。

- outcome: O3
  evidence: |
    新增 `commands/sikulix-maintain-checklist.md`。
    (1) 群組數：`grep -c "^## 群組"` = 11，精確等於11，未合併未拆分。
    (2) 子checkbox數：`grep -c '^\- \[ \]'` = 57，逐群組`awk`核對分布為 4/3/5/7/5/6/4/4/10/7/2（依方法論1-8、Pattern1、觀察、Pattern2順序），與`evidence/baseline-inventory.md`新增的「O3(2)子點計數表」逐項相符（該表依leaf-level規則計算，並已透過`contract-amend`commit補上O3(2)關鍵字清單漏掉的「診斷」一詞，使Pattern1的「診斷方法」子章節能被正確計入，否則Pattern1會少計入4-5個子點）。
    (3) pointer核對：11個群組的pointer文字，逐一以`grep -Fc`核對於新版`agent/PROJECT.md`中確實逐字存在（11次核對全部回傳1，無缺漏無誤植）。
    (4)（contract-amend #2 補充）明確排除項核對：全文含關鍵字的`### `標題共14個，其中Pattern1「症狀（怎麼從log判斷是不是這個pattern）」與Pattern2「症狀（怎麼從log判斷是不是這個pattern）」兩個標題雖字面含「判斷」二字，但屬敘述句中的一般用詞、不符合O3(2)修正後的確切樣式清單（不以「修法設計原則／修法：／診斷方法／判斷準則／判別關鍵：」起頭），已排除、不計入子checkbox——這兩個標題排除後，實際計入的規則類子章節為12個（8個修法設計原則＋1個修法：HEAD快照隔離＋1個診斷方法＋1個判斷準則＋1個判別關鍵），加上「觀察」項目的7個等效單位，與`commands/sikulix-maintain-checklist.md`實際的57個子checkbox分布（4/3/5/7/5/6/4/4/10/7/2）核對一致，執行時的實際排除判斷與修正後的verification文字現在完全吻合。
    三項判準（連同(4)補充排除說明）全部GREEN。

- outcome: O4
  evidence: |
    依`evidence/skeleton-files-baseline.md`基準，4份檔案逐一核對已從「無」變成「有」：
    `grep -c "sikulix-maintain-checklist.md" INDEX.md` = 2（檔案地圖新增一列＋讀取順序更新一句）；
    `grep -c "2026-09-21" requirements-raw.md` = 1，且verbatim原話「你的context根本就不夠存這完整的要求」與「或者把它做成command用流程一條一條檢查」逐一grep核對均存在；
    `grep -c "重組完成＋新增 checklist command" runtime/RESUME.md` = 1（最上方新增摘要段落）；
    `grep -c "建議跨專案入口指標" runtime/RESUME.md` = 1（跨專案觀察，依硬性規則2未越權代改其他專案檔案，僅記錄建議）；
    `runtime/PROCESS_LOG.md`新增「2026-09-21：`agent/PROJECT.md` 重組 + 新增 checklist command」完整session節次。
    4項全部成立，GREEN。

- outcome: O5
  evidence: |
    `grep -n "commands/sikulix-maintain-checklist.md" agent/AGENT.md` 命中第14行，位於「## 1. 讀取順序」區塊內（新增第5點，在第4點`Skill("game-sikulix-index")`之後，「## 2.」區塊之前），明確要求觸碰Nikke/GF2/PokeCard/GF/common.py程式碼前先過一遍checklist command。GREEN。
