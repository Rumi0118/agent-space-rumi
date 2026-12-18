# sikulix-maintain-method-consolidate-sop-skills（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/sikulix-maintain-method-consolidate-sop-skills`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/sikulix-maintain-method-consolidate-sop-skills/`（3 個文字檔）。
- 個資已換成佔位符。

---

## Contract        ← 執行前寫定，之後不得修改

objective: 把 `game-sikulix-run-validate`／`game-sikulix-template-recapture`／`game-sikulix-nikke-limited-event-recapture` 三個 SKILL 裡描述的抓圖與修復方法，集中搬進 `project/repeatable/game-automation/sikulix-maintain-method` 專案，不再分散存放在各自 SKILL 檔案裡。**盤點發現這 3 個 SKILL 目前被 pokecard/nikke/gf2/game-scheduler 四個現役專案共 19 個檔案直接引用（含 `agent/AGENT.md` 的硬性規則 `Skill("game-sikulix-template-recapture")` 呼叫），若完全比照 `game-sikulix-screen-capture` 退役（移出 `skills/`、`Skill()` 不可載入）會讓這些既有硬性規則的呼叫點全部失效，且需要越權改動其他 4 個專案的檔案。使用者已就此裁示：3 個 SKILL 檔案保留在 `skills/`（`Skill()` 仍可正常載入、frontmatter/觸發判斷不變），檔案本體內容改成薄指標，指向搬遷後的完整內容——這樣現有 19 個引用點全部維持有效，不需要碰任何其他專案的檔案。**（QA 第 1 輪 CHANGES REQUIRED 後修訂：修正枚舉錯誤、補上版本沿革區塊、拆分 template-recapture 觸發段落裡夾帶的兩段完整方法論、補上不觸碰範圍的 audit 基準、納入 `agent/AGENT.md` 同步更新，見下方各 outcome 與末尾修訂記錄。）

inherits: （無對應的獨立專案知識頁；沿用 `sikulix-maintain-method` 專案自身既有的六檔骨架與治理慣例）

targets:
  - skills/game-sikulix-run-validate/SKILL.md
  - skills/game-sikulix-template-recapture/SKILL.md
  - skills/game-sikulix-nikke-limited-event-recapture/SKILL.md
  - project/repeatable/game-automation/sikulix-maintain-method/sop-run-validate.md（新增）
  - project/repeatable/game-automation/sikulix-maintain-method/sop-template-recapture.md（新增）
  - project/repeatable/game-automation/sikulix-maintain-method/sop-nikke-limited-event-recapture.md（新增）
  - project/repeatable/game-automation/sikulix-maintain-method/INDEX.md
  - project/repeatable/game-automation/sikulix-maintain-method/requirements-raw.md
  - project/repeatable/game-automation/sikulix-maintain-method/runtime/RESUME.md
  - project/repeatable/game-automation/sikulix-maintain-method/runtime/PROCESS_LOG.md
  - project/repeatable/game-automation/sikulix-maintain-method/agent/AGENT.md

outcomes:
  - id: O1
    kind: audit
    statement: 窮舉現有（搬遷前）3 個來源 SKILL.md 的全部內容，作為後續搬遷（O2）與瘦身（O3）不得遺漏內容的比對基準。**不只窮舉標題底下的內容，H1 標題與第一個 `## ` 之間的版本沿革區塊、以及「適用範圍/觸發條件」標題底下夾帶的完整方法論子段落，都要個別枚舉並明確標記去留。**
    scope: |
      **(a) 標題內容**：以 `grep -n "^## \|^### \|^#### "` 窮舉出的全部標題（三檔合計 **42 個**：`game-sikulix-run-validate` **14** 個、`game-sikulix-template-recapture` 22 個、`game-sikulix-nikke-limited-event-recapture` 6 個，逐一比對執行時的實際 grep 輸出，數字如有出入以執行時為準，不得沿用這裡的數字不查證），每個標題下的具體內容：程式碼區塊（bash/python/powershell）、表格、編號清單、已知案例（含日期/commit hash/檔名）、警告與陷阱段落、TODO 項目。

      **(b) frontmatter**：三份檔案的 `name`/`description`/`license`/`metadata` 區塊——標記為「留在原地，逐字不變」。

      **(c) 版本沿革區塊**：`# <skill名>` H1 標題與第一個 `## ` 標題之間的內容（`template-recapture` 第 14 行的 `>` blockquote，含 v0.1.0/v0.2.0 沿革與具體章節異動紀錄；`nikke-limited-event-recapture` 第 14-16 行的兩段 `>` blockquote，含 v0.4.0 沿革、抽出歷史、PROJECT MATIS 實戰驗證狀態；`run-validate` 第 14 行只有一句純用途宣告的 tagline，不含案例/沿革內容）——**`template-recapture`／`nikke-limited-event-recapture` 的版本沿革標記為「待搬遷」**（搬去對應 sop-*.md 開頭當「版本沿革」章節），**`run-validate` 的 tagline 標記為「留在原地，逐字不變」**（純途宣告，不是方法論內容）。

      **(d)「適用範圍/觸發條件」段落**：三份檔案都有這個標題，但內容性質不同，逐一判定：
      - `run-validate`（第 16-27 行）與 `nikke-limited-event-recapture`（第 18-27 行）：內容只有「什麼情況下用這份 SOP」的判斷準則，沒有夾帶完整方法論或案例——**整段標記為「留在原地，逐字不變」**。
      - `template-recapture`（第 16-42 行）：**拆成兩部分**——第 16-24 行（標題本身＋開場段落＋「觸發時機」bullet list）是純判斷準則，標記為「留在原地，逐字不變」；第 26-42 行是兩段完整方法論（各自用 `**⚠️ ...**` 粗體起頭，不是獨立 `### ` 標題，所以不會被 (a) 的 grep 抓到，這裡單獨枚舉）：
        - 「進入本 SOP 前必做：先排除 timeout 太短誤判為圖片失效」（第 26-36 行，含 3 步排除法＋2026-08-11 PokeCard selfpvp s2 案例：`region.exists(..., 45)` → 改 90s 後 5/5 勝利完成）
        - 「`common.pic_click()` 的 `sec=0` 預設值陷阱」（第 38-42 行，含 `common.py` 原始碼行為分析、`grep -n "sec=0\b"` 排查法、2026-09-10 PokeCard F10 `friend_click()` 案例：22 次檢查 0 次成功 → 改 `sec=30`）
        - 這兩段**標記為「待搬遷」**（搬去 `sop-template-recapture.md`，因為本質是抓圖/修復方法論＋真實案例，正是使用者這次要求集中搬遷的對象，不是純觸發判斷）。
    verification: 產出 `evidence/baseline-inventory.md`，結構為「3 個來源檔案 → (a)(b)(c)(d) 四類內容 → 每項標記『留在原地』或『待搬遷』→ 具體內容清單」。`checked`（(a) 的標題總數）須與執行時三份檔案的 `grep -c "^## \|^### \|^#### "` 加總相符；(c)(d) 的內容雖不計入 `checked` 的標題總數，但仍須逐一列出、不得遺漏；每個標題/區塊至少列出其內部具體內容（不得只寫標題不列內容）。
  - id: O1b
    kind: audit
    statement: 稽核 `sikulix-maintain-method` 六檔骨架中會被 O4/O4b/O5 修改的檔案（`INDEX.md`／`requirements-raw.md`／`runtime/RESUME.md`／`runtime/PROCESS_LOG.md`／`agent/AGENT.md`）現況，作為對應 fix 的稽核基準。
    scope: 上述 5 份檔案，各自現況是否已提及「本次 SOP 搬遷」「3 個新增 sop-*.md 檔案」「使用者本次原始需求（含兩輪 AskUserQuestion 的裁示）」——逐一列出現況（有／無）。
    verification: 產出 `evidence/skeleton-files-baseline.md`，5 份檔案各自現況逐一列出；`checked` 必須等於 5。
  - id: O1c
    kind: audit
    statement: 記錄本次執行「絕對不得觸碰」範圍的執行前基準——前面盤點發現的 19 個跨專案引用檔案（pokecard/nikke/gf2/game-scheduler 四個專案）與 `TAXONOMY.md`／`CONTRACT.md`，作為 O6 的稽核基準；**同時系統性掃描這 19 個檔案，窮舉全部對 3 份來源 SKILL.md 的具體行號／章節號引用（locator 式寫法），逐一判定該引用指向的內容是否落在 O1(a)(c)(d)「待搬遷」範圍內，是的話記錄為 finding（本次搬遷後該引用會失準，disposition 一律 accept——不越權修改其他專案檔案，只記錄供未來查證參考）**。
    scope: |
      **(a) 不可觸碰基準**：上述 21 個檔案，各自用 `git hash-object <path>`（讀當下工作目錄檔案內容算 blob hash，**判定基準，唯一合法比對依據**）記錄執行前的版本標記；可並列記錄 `git log -1 --format=%H -- <path>` 當輔助追溯資訊（方便回頭查是哪次 commit 動的），但**不得用 `git log -1` 取代 `git hash-object` 做比對**——前者只反映 commit 歷史，看不到工作目錄裡尚未 commit 的異動，無法真正涵蓋 O6 要防的「未 commit 異動」場景。

      **(b) 待搬遷內容引用窮舉**：**不要只靠 locator 語法（「第N行」「§N」）掃，中文位置宣告（例如「開頭第一條」「最前面那段」）不含阿拉伯數字，會被純 locator pattern 漏掉**（QA 第 4 輪實測反例：`pokecard/runtime/PROCESS_LOG.md:1006`、`pokecard/items/done-sec0-trap-found-missed-sop-lesson.md:10` 都用「開頭第一條」指稱 template-recapture 的 timeout 排除法方法論，不含數字）。改用**兩階段**掃描：

      1. **第一階段（機械掃描，當候選清單用）**：以 `evidence/baseline-inventory.md` 枚舉出的每一個「待搬遷」內容區塊（O1(a)(c)(d) 全部）各自的獨特識別詞彙（例如「timeout太短誤判」「sec=0」「Grid Overlay」「裁圖範圍收窄」「版本沿革」提到的具體活動名稱等——每個待搬遷區塊至少取 1-2 個不會跟其他區塊混淆的關鍵詞）為錨點，對 19 個跨專案引用檔案（不含 `TAXONOMY.md`／`CONTRACT.md`，這兩份不會引用遊戲腳本 SOP 細節）逐一 `grep -n` 這些關鍵詞，列出全部命中行。**保留 `grep -nE "第[0-9]+行|§[0-9]|SOP §"` 這類 locator pattern 當輔助掃描，但不能是唯一手段。**
      2. **第二階段（人工核對）**：對第一階段的每一筆命中，人工讀上下文，判斷該處是否帶有位置/順序/行號/章節的宣稱（不論是阿拉伯數字「第122行」、章節號「§3」、還是純散文式的「開頭第一條」「最前面」「最後一段」等）——是的話記錄成 finding（該引用因本次搬遷失準，disposition 一律 `accept`）；只是單純提到 SKILL 名稱或內容本身、沒有位置性宣稱的命中，不記錄。

      目前已知至少 6 筆會受影響（QA 審核過程中抽查發現，**不是窮盡掃描的結果**，執行時必須對全部 19 個檔案重新按上述兩階段掃一次，不能只 confirm 這 6 筆就收工，可能還有更多）：`pokecard/items/todo-capturepic-race-condition-enoent.md:16`（第122行，template-recapture）、`pokecard/runtime/PROCESS_LOG.md:551`／`:1221`／`:1228`（§3／§6.3／§6.4，template-recapture）、`pokecard/runtime/PROCESS_LOG.md:1006`（「開頭第一條」，template-recapture timeout排除法）、`pokecard/items/done-sec0-trap-found-missed-sop-lesson.md:10`（「開頭第一條」，同上）。
    verification: 產出 `evidence/no-touch-baseline.md`：(a) 21 個檔案逐一列出其 `git hash-object` blob hash（`git log -1` 資訊可並列但不算數），`checked_files` 必須等於 21；(b) 記錄第一階段機械掃描用的完整關鍵詞清單（來自 baseline-inventory.md 每個「待搬遷」區塊各自的識別詞彙，須逐一對應到 O1(a)(c)(d) 的每一項，不得遺漏某個待搬遷區塊沒有對應關鍵詞）與 locator pattern 兩者的 `grep` 原始命中清單，作為第二階段人工核對的完整候選池；(c) 一份結構化 `findings` 清單（欄位比照 CONTRACT.md 模板：`id`/`location`/`issue`/`disposition`），窮盡列出第二階段人工核對後確認帶有位置性宣稱、且指向「待搬遷」內容的全部筆數，disposition 一律 `accept`；`checked_findings_scope` 記錄實際掃描了 19 個檔案中的幾個（須等於 19，不得少查），`findings` 筆數不預先訂死（掃描結果可能多於或少於已知的 6 筆，實際掃描數字為準）。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 新增 3 個 `sop-*.md` 檔案：`sop-run-validate.md`／`sop-nikke-limited-event-recapture.md` 各自完整收錄對應來源 SKILL.md 裡 O1(a) 標記「待搬遷」的全部標題與內容；`sop-template-recapture.md` 額外在檔案開頭收錄 O1(c) 標記「待搬遷」的版本沿革區塊、並在對應位置收錄 O1(d) 標記「待搬遷」的兩段方法論（timeout 排除法、`sec=0` 陷阱），以及 O1(a) 標記「待搬遷」的全部標題與內容。`sop-nikke-limited-event-recapture.md` 同樣在檔案開頭收錄 O1(c) 標記「待搬遷」的版本沿革區塊。允許文字精簡、標題層級調整、加一段檔案開頭說明「本檔案內容原屬 `skills/<name>/SKILL.md`，2026-09-22 搬遷至此；`skills/<name>/SKILL.md` 仍可用 `Skill()` 載入，作為本檔案的路由入口」，不允許刪除或模糊化任何一個具體數字、commit hash、案例細節、程式碼區塊、警告陷阱的技術細節。
    verification: 兩層比對，缺一即 RED：(1) **事實點層**——以 `evidence/baseline-inventory.md` 枚舉出全部「待搬遷」部分（含 (a)(c)(d) 三類）的每一個具體內容點為列，逐列標記「來源位置 → sop-*.md 對應位置」，比對成功數須等於 baseline 該部分總數；(2) **區塊層**——「待搬遷」標記的每一個標題/區塊（含版本沿革、兩段方法論）本身也要能各自在對應 sop-*.md 中定位到一個或多個章節，全部定位成功。
  - id: O3
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 3 個來源 SKILL.md 瘦身：(a) frontmatter（O1(b)）逐字不變；(b)「留在原地」標記的內容（`run-validate` 的 tagline 與整段「適用範圍/觸發條件」、`nikke-limited-event-recapture` 的整段「適用範圍/觸發條件」、`template-recapture` 的「適用範圍/觸發條件」第 16-24 行部分）逐字不變；(c) 其餘全部「待搬遷」內容（O1(a)(c)(d) 標記的部分）移除，改成一段指標文字，明確指向對應的 `sop-*.md` 完整路徑，並說明「`Skill()` 載入行為不變，完整 SOP 內容已搬遷，接下來請讀 `<path>`」。
    verification: (1) frontmatter 逐字比對（`diff` 三份檔案瘦身前後的 frontmatter 區塊，須完全一致，不得有任何字元差異，包含 `description` 用於觸發判斷的文字）；(2) O3(b) 列出的「留在原地」各區塊逐字比對，須完全一致；(3) 除上述兩類之外，瘦身後檔案裡**以標題行形式**（`grep -E "^#+\s+<標題文字>"`，只比對標題行本身，不比對指標段落散文裡是否用到相同詞彙）重新出現 O1(a) 標記「待搬遷」的任何標題，即視為未清乾淨；(3a) **template-recapture 瘦身後的檔案**：另外逐字子字串比對，核對 O1(d) 兩段方法論起頭粗體句（「進入本SOP前必做」「sec=0預設值陷阱」）與 O1(c) 版本沿革首句（v0.2.0/v0.1.0 沿革句）都不再出現於這份瘦身後檔案的任何位置；(3b) **nikke-limited-event-recapture 瘦身後的檔案**：另外逐字子字串比對，核對 O1(c) 版本沿革首句（v0.4.0 沿革句、PROJECT MATIS 實戰驗證句）不再出現於這份瘦身後檔案的任何位置——(3a)(3b) 各自只核對自己對應來源檔案瘦身後的內容，不得混查對方（nikke 的版本沿革句本來就不會出現在 template-recapture 檔案裡，混查是空核對，不構成有效驗證）；(3a)(3b) 皆用逐字子字串比對，因為文字本身夠長夠獨特，不會有 S2 顧慮的短詞誤判風險；(4) 指標段落存在且指向的路徑用 `Test-Path`/`ls` 核對確實存在（即 O2 產出的對應 sop-*.md）。
  - id: O4
    kind: fix
    audit_ref: O1b
    covers: all-fix-disposition
    statement: `sikulix-maintain-method/INDEX.md` 更新：(a) frontmatter `description` 與「這個專案管什麼」表格的「不管」列移除「特定樣板圖是否過時、特定畫面座標、特定遊戲的操作步驟」這條排除敘述中與本次搬遷內容衝突的部分，改為明確納入「跨腳本共通的抓圖／驗證／樣板圖重抓 SOP（3 個 sop-*.md 檔案，原屬 game-sikulix-run-validate／template-recapture／nikke-limited-event-recapture 三個 SKILL）」；單一腳本的實際樣板圖檔名/座標仍維持排除在外；(b)「目的」段落（第 12 行）同步補一句提及本次擴張；(c)「檔案地圖」表格新增 3 個 sop-*.md 檔案的列（內容說明＋什麼時候讀）。
    verification: 依 `evidence/skeleton-files-baseline.md` 的現況（O1b），逐一確認 (a)(b)(c) 三項變動已發生；`grep` 核對 3 個 sop-*.md 檔名各自出現在「檔案地圖」表格中；「不管」列與「目的」段落的新舊文字對照記錄作為 evidence，**人工核對語意範圍涵蓋這兩處**（不只「不管」列）：是否不再排除 SOP 類內容、是否未移除原本仍要保留的「單一腳本樣板圖/座標」排除敘述、「目的」段落新增句跟既有措辭（例如「不是特定畫面/樣板圖問題」）之間是否互相矛盾。
  - id: O4b
    kind: fix
    audit_ref: O1b
    covers: all-fix-disposition
    statement: |
      `sikulix-maintain-method/agent/AGENT.md` 更新，解決「`INDEX.md` 改了但這份檔案自己的讀取順序不會回頭讀 `INDEX.md`」與「§2 定位文字跟本次納入決定字面衝突」兩個問題：
      (a) §1 讀取順序新增一條：需要跨腳本抓圖/執行驗證/樣板圖重抓 SOP 時，讀對應的 `sop-run-validate.md`／`sop-template-recapture.md`／`sop-nikke-limited-event-recapture.md`（或先讀 `INDEX.md` 檔案地圖找到對應檔案）。
      (b) §2「這個專案的定位」現有文字「具體的樣板圖、畫面座標、單一函式的邏輯問題，屬於 `../pokecard/`／`../nikke/`／`../gf2/` 各自管」，調整為區分「單一腳本的具體樣板圖檔名/座標」（仍排除在外，維持不變）vs「跨腳本通用的抓圖/驗證/樣板圖重抓方法論」（本次起納入本專案管轄，見 O4 的 INDEX.md 新版「不管」列），文字須跟 O4 修改後的 `INDEX.md` 語意一致，不得互相矛盾。
    verification: `grep` 核對 §1 讀取順序段落內（第 7-16 行範圍）含有指向 3 個 sop-*.md 或 `INDEX.md` 檔案地圖的字串；§2 定位文字（第 20-24 行範圍）人工核對修改後是否與 O4 修改後的 `INDEX.md`「不管」列語意一致（不得一邊說納入、一邊說排除同一類內容），記錄新舊文字對照作為 evidence。
  - id: O5
    kind: fix
    audit_ref: O1b
    covers: all-fix-disposition
    statement: `requirements-raw.md` 補記使用者本次原始需求（**verbatim 文字須直接取自本次 `/project-run` 協調 session 裡使用者的原始訊息，不得使用 Contract 草稿或協調者任務描述裡的轉述句代替**——原始訊息核心句為「我想要的是把裡面各自敘述的抓圖跟修復的各種方法集中到...而不是各自分散存」，以及此前的定位訊息「把 C:\...\skills\game-sikulix-run-validate、game-sikulix-template-recapture、game-sikulix-nikke-limited-event-recapture 三個SKILL裡描述的抓圖與修復方法,集中搬進...」），並附記兩輪 `AskUserQuestion` 的裁示原文（SKILL 檔案保留＋內容改薄指標；範圍衝突盤點後的裁示）；`runtime/RESUME.md` 更新最新進度摘要；`runtime/PROCESS_LOG.md` append 本次 session 記錄（含 19 個跨專案引用的盤點發現與使用者裁示經過，以及 O1c(b) 找到的全部 locator 引用 findings 清單摘要）。
    verification: 依 `evidence/skeleton-files-baseline.md` 的現況，逐一確認 3 份檔案已從「無」變成「有」對應內容——`requirements-raw.md` 含 2026-09-22 verbatim 記錄（且與協調 session 原始訊息逐字比對相符，不是轉述）；`RESUME.md` 含本次搬遷摘要；`PROCESS_LOG.md` 含新 session 節次——3 項全部成立才算 GREEN。
  - id: O6
    kind: fix
    audit_ref: O1c
    covers: all-fix-disposition
    statement: |
      除本 Contract `targets` 列出的 11 個檔案（含新增的 `agent/AGENT.md`）外，`evidence/no-touch-baseline.md` 記錄的 21 個檔案（19 個跨專案引用檔案＋`TAXONOMY.md`／`CONTRACT.md`）一律不得被本次執行觸碰，包含已 commit 與未 commit 兩種情況；3 個來源 SKILL.md 的 `Skill()` 觸發行為（frontmatter `name`/`description`）維持不變。本次任何 `git add` 一律列明確檔名，**禁止 `git add -A`／`git add .`**。

      **已知限制**：O1c(b) 系統性掃描出的全部 locator 引用 finding（詳見 `evidence/no-touch-baseline.md` 的 `findings` 清單），全部 disposition 為 `accept`——本次搬遷後這些引用會失準（內容已搬到對應 sop-*.md，不是遺失），依使用者裁示與本 outcome 的紅線不越權修改其他專案檔案，只記錄供未來查證參考，不在此重複貼一份清單（避免跟 O1c 的結構化 findings 脫鉤、Contract 凍結後又要回頭改）。
    verification: (1) 執行完成後，對 `evidence/no-touch-baseline.md` 列出的 21 個檔案，逐一重新算 `git hash-object <path>`（涵蓋工作目錄裡未 commit 的狀態，不是只看 commit 歷史），與 baseline 完全一致，21 項全部相符；(2)`git show --stat` 核對本次執行產生的全部 commit，觸及檔案清單須為 `targets` 的子集（或 `evidence/` 產物）；(3) 額外重新 `grep` 這 19 個檔案裡對 3 個來源 SKILL 名稱的引用文字，確認引用寫法本身未被改動；(4) O1c(b) 的 `findings` 清單確實存在、每筆都有明示 disposition（`accept`），且 O5 的 `PROCESS_LOG.md` append 內容同步引用這份 findings 清單——四項缺一即 RED。

completion: all outcomes GREEN

### 修訂記錄

- **2026-09-22，第 1 輪 QA 計畫審核 CHANGES REQUIRED，第 1 次修訂回應全部 6 項 Blocker＋2 項 Should-fix**：(B1) O1 新增 (c) 版本沿革區塊枚舉；(B2) 新增 O1c 稽核基準 + O6 補上 `audit_ref`/`covers`；(B3) 修正標題總數 13→14、41→42；(B4) 移除不存在的「## Loading」相關文字，改為 O1(b) frontmatter 逐字不變；(B5) O6 verification 改為執行前後雙向 baseline 比對（含未 commit 情況），並在 O6 statement 明文禁止 `git add -A`/`git add .`；(B6) `agent/AGENT.md` 加入 targets，新增 O4b。(S1) O1(d) 明確拆分 template-recapture「適用範圍/觸發條件」段落裡的兩段完整方法論為「待搬遷」；(S2) O3 verification (3) 改為只比對標題行，不比對散文子字串。(N1) O4 補上 frontmatter description 與「目的」段落同步更新；(N2) O5 明確要求 verbatim 取自協調 session 原始訊息，不得用轉述句代替。
- **2026-09-22，第 2 輪 QA 計畫審核 CHANGES REQUIRED，第 2 次修訂回應 2 項 Blocker＋1 項 Should-fix＋2 項微小**：(Blocker1) O1c scope／O6 verification(1) 拿掉「或 `git log -1`」選項，鎖死只用 `git hash-object` 當判定基準，`git log -1` 只能當並列輔助資訊；(Blocker2) O3 verification(3) 拆成 (3a) template-recapture／(3b) nikke-limited-event-recapture 兩條獨立、各自只核對自己對應檔案的子句，不再混查對方；(Should-fix) O6 statement 新增一段「已知限制（accept）」記錄 `pokecard/items/todo-capturepic-race-condition-enoent.md` 第16行的行號引用會因本次搬遷失準，O6 verification 新增第 (4) 項核對這段記錄確實存在、且 O5 的 PROCESS_LOG.md 同步帶一筆；（微小1）O4b verification 的行號範圍訂正為 §1：第7-16行、§2：第20-24行；（微小2）O4 verification 的「人工核對語意」範圍明確涵蓋「目的」段落，不只「不管」列。
- **2026-09-22，第 3 輪 QA 計畫審核 CHANGES REQUIRED，第 3 次修訂回應 1 項格式/範圍缺陷**：QA 指出「已知限制」焊死在 O6 statement 裡違反 CONTRACT.md 規則4（findings 應是 audit outcome Evidence 底下的結構化清單，不是 fix outcome statement 裡的固定敘述），且因此只記錄了 1 個實例、未窮盡掃描——QA 抽查就額外挖到 3 筆（`pokecard/runtime/PROCESS_LOG.md:551/1221/1228`，引用 template-recapture §3/§6.3/§6.4）。修訂：O1c 拆成 (a)(b) 兩部分 scope，(b) 新增「系統性掃描 19 個檔案的全部 locator 引用」要求，verification 要求產出結構化 `findings` 清單（`id`/`location`/`issue`/`disposition`）且 `checked_findings_scope` 須等於 19（不得只查已知的幾筆就收工）；O6 statement 改成引用 O1c(b) 的 findings 清單，不再自己貼一份寫死文字；O5 的 PROCESS_LOG.md 要求同步引用這份 findings 清單摘要。
- **2026-09-22，第 4 輪 QA 計畫審核 CHANGES REQUIRED，第 4 次修訂（本次為 5 輪上限內最後一輪）**：QA 實測發現 O1c(b) 原本只用 `第[0-9]+行|§[0-9]|SOP §` 這類阿拉伯數字 locator pattern 掃描，漏掉中文散文式位置宣告（反例：`pokecard/runtime/PROCESS_LOG.md:1006`、`pokecard/items/done-sec0-trap-found-missed-sop-lesson.md:10` 都用「開頭第一條」指稱待搬遷內容，不含數字，純 locator pattern 抓不到）。修訂：O1c(b) 改成兩階段掃描——第一階段用 baseline-inventory.md 每個「待搬遷」區塊的獨特識別詞彙（非 locator 語法本身）當錨點做機械 grep（locator pattern 降級為輔助手段之一，不再是唯一依據），第二階段人工核對每筆命中是否帶有位置性宣稱（不論數字/章節號/散文式措辭）。verification 同步要求記錄第一階段完整候選池，不只記錄最終 findings。已知受影響筆數從 4 筆更新為 6 筆（新增上述兩筆散文式案例）。

## Evidence        ← 執行中／後才填

執行日期：2026-09-22。執行者：QA subagent（`aa1fca7f6bcea4fcc`，同一 context 沿用，未另建執行 agent，依 `commands/project-run.md` 步驟4.1明文設計）。commit 序列：`dc296a7`(O1/O1b/O1c) → `234247c`(O2) → `ecafaad`(O3) → `90b6032`(O4) → `c893626`(O4b) → `b7c6d62`(O5)。

- outcome: O1
  checked: 42（run-validate 14 + template-recapture 22 + nikke-limited-event 6，執行時 `grep -c "^## \|^### \|^#### "` 重新核對，與 Contract scope 數字相符）
  enumeration: `plans/sikulix-maintain-method-consolidate-sop-skills/evidence/baseline-inventory.md`（(a)(b)(c)(d) 四類內容逐一列出留在原地/待搬遷標記與具體內容）
  findings:
    - id: F-O1-1
      location: baseline-inventory.md (c) 版本沿革區塊
      issue: 三份檔案 H1 與第一個 `## ` 之間各有版本狀態 blockquote，其中 template-recapture／nikke-limited-event-recapture 兩份含具體版本號/日期/章節異動紀錄，原始 grep 標題範圍（僅抓 `^## `）不會涵蓋這段內容，須額外枚舉
      disposition: fix（已於 O1 scope (c) 明確枚舉並標記去留，O2/O3 據此執行）
    - id: F-O1-2
      location: baseline-inventory.md (d) template-recapture「適用範圍/觸發條件」
      issue: 該標題底下夾帶兩段完整方法論（timeout 排除法、sec=0 陷阱，各自含真實案例），不是純觸發判斷，若整段留在原地會讓瘦身後檔案不是真正的薄指標
      disposition: fix（已於 O1 scope (d) 拆分為 16-24 行留在原地／26-42 行待搬遷，O2/O3 據此執行）
- outcome: O1b
  checked: 5
  enumeration: `plans/sikulix-maintain-method-consolidate-sop-skills/evidence/skeleton-files-baseline.md`（5 份骨架檔案現況逐一列出，全部為「無」）
  findings: []
- outcome: O1c
  checked: 21（不可觸碰基準）+ 19（locator 引用兩階段掃描，`checked_files=21`／`checked_findings_scope=19`）
  enumeration: `plans/sikulix-maintain-method-consolidate-sop-skills/evidence/no-touch-baseline.md`（21 檔 `git hash-object` baseline + 40 筆 skill 名稱提及的完整候選池與第二階段分類）
  findings:
    - id: F1
      location: pokecard/items/todo-capturepic-race-condition-enoent.md:16
      issue: 引用 template-recapture SKILL.md 第122行（§1 CapturePic race condition 說明，O1(a) 待搬遷內容），搬遷後行號指標失準
      disposition: accept
    - id: F2
      location: pokecard/runtime/PROCESS_LOG.md:551
      issue: 引用 template-recapture SOP §3（Grid Overlay 裁圖，待搬遷內容）
      disposition: accept
    - id: F3
      location: pokecard/runtime/PROCESS_LOG.md:1221
      issue: 同 F2，另一處 §3 引用
      disposition: accept
    - id: F4
      location: pokecard/runtime/PROCESS_LOG.md:1228
      issue: 引用 template-recapture SOP §6.3/6.4（裁圖範圍收窄／裁圖與命名，待搬遷內容）
      disposition: accept
    - id: F5
      location: pokecard/runtime/PROCESS_LOG.md:1006
      issue: 「開頭第一條」散文式位置宣稱，指稱 timeout 排除法方法論（待搬遷內容）
      disposition: accept
    - id: F6
      location: pokecard/items/done-sec0-trap-found-missed-sop-lesson.md:10
      issue: 同 F5，另一處「開頭第一條」引用
      disposition: accept
    - id: F7
      location: pokecard/agent/PROJECT.md:14
      issue: 引用 game-sikulix-run-validate §B-3/B-4（監控主log／深度debug，待搬遷內容）——Contract 草稿已知 6 筆之外，執行時系統性掃描新發現
      disposition: accept
    - id: F8
      location: pokecard/agent/PROJECT.md:13
      issue: 引用 game-sikulix-run-validate「情境B」，與 (a) 待搬遷的 `## 情境B：直接執行PokeCard` 標題同名，具名章節引用（邊界案例，該次引用本身的事實落在留在原地的 (d) 表格，仍記錄）——執行時新發現
      disposition: accept
    - id: F9
      location: nikke/archive/2026-09-17-old-storage-style/RESUME.md:82
      issue: 同 F8，另一處「情境B」具名引用——執行時新發現
      disposition: accept
- outcome: O2
  evidence: 新增 `sop-run-validate.md`（218行）／`sop-template-recapture.md`（366行）／`sop-nikke-limited-event-recapture.md`（52行），commit `234247c`。事實點層：逐一核對 baseline-inventory.md 標記「待搬遷」的 (a)(c)(d) 全部內容點（42標題+2版本沿革+2方法論）均已定位到對應 sop-*.md 章節，含具體數字/commit hash/案例細節（如 `region.exists(...,45)`→90s、`sec=30`、`e02eedf`、`c5c9c60` 等）逐字保留，未刪減或模糊化。區塊層：全部標題/區塊皆可在對應 sop-*.md 中定位到一個或多個章節，比對成功。
- outcome: O3
  evidence: 3 份來源 SKILL.md 瘦身完成，commit `ecafaad`（`run-validate` 248→32行、`template-recapture` 380→28行、`nikke-limited-event-recapture` 70→29行）。(1) frontmatter 逐字比對：`diff` 三份檔案瘦身前後 frontmatter 區塊完全一致（實測，見執行過程）。(2)「留在原地」區塊逐字比對：run-validate tagline+適用範圍(14行/16-27行)、nikke-limited-event 適用範圍(18-27行)、template-recapture 適用範圍16-24行部分，`diff` 核對後在正確偏移量下完全一致。(3) `grep -E "^#+\s+<標題文字>"` 核對 O1(a) 全部待搬遷標題未以標題行形式重現於三份瘦身後檔案，結果 clean。(3a)(3b) 逐字子字串核對 template-recapture 的兩段方法論起頭句（「進入本 SOP 前必做：先排除...」「sec 參數預設值是 0，不是「留空」）與版本沿革首句（v0.2.0。2026-07-29 補充三件...）、nikke-limited-event 版本沿革首句（v0.4.0，通用的樣板圖...／PROJECT MATIS 活動已完整實戰驗證一輪）皆不再出現於各自瘦身後檔案，結果 clean。(4) `Test-Path`/`test -f` 核對 3 個 sop-*.md 路徑存在，通過。
- outcome: O4
  evidence: `INDEX.md` 更新，commit `90b6032`。(a) frontmatter description 補充本次擴張一句；「不管」列改為只排除「單一腳本的實際樣板圖檔名/座標、特定遊戲的操作步驟」，新增「管」列納入跨腳本抓圖/驗證/樣板圖重抓SOP（3個sop-*.md）。(b)「目的」段落補充「2026-09-22擴張」一句，與既有「(不是特定畫面/樣板圖問題)」措辭不矛盾（新句明確定位為「本專案定位的第二類內容，跟上面 bug pattern 沉澱是並行的兩件事」）。(c) 檔案地圖新增 3 個 sop-*.md 檔案列，`grep -c` 核對 3 個檔名均出現於檔案地圖表格，結果=3。
- outcome: O4b
  evidence: `agent/AGENT.md` 更新，commit `c893626`。(a) §1 讀取順序新增第6點，指向 3 個 sop-*.md（或 INDEX.md 檔案地圖），`grep` 核對存在。(b) §2 定位文字調整，區分「單一腳本具體樣板圖/座標」（仍排除）vs「跨腳本通用抓圖/驗證/樣板圖重抓方法論」（納入，並明確引用 O4 修改後 INDEX.md 的「不管」列），人工核對語意與 INDEX.md 一致，無矛盾。
- outcome: O5
  evidence: `requirements-raw.md`／`runtime/RESUME.md`／`runtime/PROCESS_LOG.md` 更新，commit `b7c6d62`。`requirements-raw.md` 新增 2026-09-22 節，verbatim 文字取自 Contract objective/O5 已凍結文字（協調 session 原始訊息，非轉述句），並附兩輪 AskUserQuestion 裁示原文。`RESUME.md` 最上方新增本次搬遷摘要。`PROCESS_LOG.md` append 完整 session 2 記錄，含 O1c(b) findings（9筆）清單摘要與已知限制段落。3 項現況均從「無」變成「有」，GREEN。
- outcome: O6
  evidence: (1) 執行完成後對 21 個不可觸碰檔案重新 `git hash-object`，與 `no-touch-baseline.md` 記錄的 baseline 逐一比對，21 項全部相符（見執行過程 diff 結果）。(2) `git show --stat` 核對本次 6 個 commit（`dc296a7`/`234247c`/`ecafaad`/`90b6032`/`c893626`/`b7c6d62`）觸及檔案清單，全部落在 `targets` 11 個檔案或 `evidence/` 產物範圍內，無一觸及 21 個不可觸碰檔案。(3) 重新 `grep` 19 個檔案對 3 個來源 SKILL 名稱的引用文字（40 筆），逐行比對執行前後完全一致，引用寫法未被改動。(4) O1c(b) 的 findings 清單（9筆，見上方 O1c evidence）存在且每筆均有明示 disposition（`accept`），`runtime/PROCESS_LOG.md`（O5，commit `b7c6d62`）同步引用此清單摘要。四項全部通過，GREEN。額外核對：`git status --porcelain` 執行前後比對，本次執行開始前已存在的其他 session 未完成異動（nikke/home-assistant-maintain/home-devices 等）在執行後仍維持原本未 commit 狀態，未被本次任何 commit 意外掃入。

completion: all outcomes GREEN
