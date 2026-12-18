# skill-index-pokecard-desc-fix（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/skill-index-pokecard-desc-fix`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/skill-index-pokecard-desc-fix/`（19 個文字檔）。
- 個資已換成佔位符。

---

# skill-index-pokecard-desc-fix

## Background（僅供閱讀脈絡，非 Contract 義務段落，不受 doctrine #7 凍結）

使用者下達 `/project-run 再選一個有把握的項目處理`（第四次）。本案處理 `TODO.md` 第 120 行起的待辦「修正 game-sikulix-index PokeCard 描述錯誤」。選這項的理由：錯誤主張（`LimitEndDate`）可用 grep 在程式碼與 git 歷史上直接證偽，修正只動兩個檔案的三處，且不採信 TODO 內「正確描述」裡無法驗證的部分。

**起草時已核對的事實（O1 要重新獨立核對，不採信此處自述）**：
- `skills/game-sikulix-index/SKILL.md`：第 5 行 `version: v1.3.4`；第 52 行 `| \`PokeCard.py\` | Pokemon TCG Pocket | Active | CRD to remote laptop, MUMU emulator on laptop; includes LimitEndDate guard |`。工作樹 CRLF（`git ls-files --eol`：`i/lf w/crlf`）、檔尾無換行、`git diff --stat` 無差異。sha256 `0f951a27…fefe`。
- `TODO.md`：sha256 `0d7f11d9…016d`，LF；第 120 行標題 `- [ ] **[遊戲點擊][Claude] 修正 game-sikulix-index PokeCard 描述錯誤**`（無 `<model>` 標記），第 121–124 行內文，第 125–126 行空白，第 127 行是下一個無關項目。`- [x]` 21 條、`- [ ]` 75 條。
- Game repo（`<DROPBOX-ROOT>\Game`，HEAD `d274376`）：`grep -rn LimitEndDate --include=*.py` 0 命中；`git log -S'LimitEndDate' --all` 無 commit。`PokeCard.py` 無 `handle_selfpvp_s*`（`plans/pokecard-selfpvp-s2-fix.md:104` 記載已於 commit `1e8f64f` 移除）。
- `PokeCard.py`（工作樹，該檔為 modified）：`RunPool(target, win_target, run_account1, run_account2)` 約第 1269 行，帳號依序各跑一次 `Game_run()`；`RunSelfPVP(win_target)` 約第 1292 行，把所有帳號設 `target="self_pvp"` 後呼叫一次 `Game_run()`；`accounts` 字典約第 65 行（`account1`、`account2`）。
- TODO 內「正確描述」寫「navigation 已並行化（selfpvp_s1~s4）」——這與上一點矛盾（程式碼已無 `handle_selfpvp_s*`），本案**不採用**該句，只寫經程式碼核對得到的描述。
- TODO 內「PURPOSE.md 先修正描述」：`asset-set` 現行規範沒有 PURPOSE.md，是 README.md；`skills/game-sikulix-index/README.md` 全文無 `LimitEndDate`／`limit`，故不需改 README。版本號規則見 `skills/asset-set/SKILL.md` 第 177 行（更新即 bump，無 CHANGELOG）。

**「已解決」判準**：SKILL.md 不再含 `LimitEndDate`，且 PokeCard 列的每個新增陳述都能在 `PokeCard.py` 指出對應行；版本號 +1 patch；TODO 該項標為完成並註明依據。

**project/ 治理判斷（步驟 0.5）**：單次待辦維護，有明確終點；不建 `project/` 目錄，Contract 放 `plans/skill-index-pokecard-desc-fix/`。不寫入 MEMORY（§0.6）。

**範圍外、本 Contract 不處理**：`plans/pokecard-selfpvp-optimization.md:66` 的待辦 bullet（歷史計畫檔，不改）；`game-sikulix-index` 其他列；`PokeCard.py` 與 Game repo（唯讀，不動）；`TODO.md` 其他項目；`USER-PROMPT.md`（本次修正由 TODO 驅動，非使用者針對該 asset 的新原文）。執行中發現的問題記入範圍外清單，disposition 填 `defer`。

**執行順序與 commit**：本 Contract 先**單獨 commit**（pathspec 只含本 `.md`；先看 `git diff --cached --name-only`），之後才 commit evidence 與 `SKILL.md`、`TODO.md`（I-1）。commit 只是備份，QA 核准後直接做、用 pathspec、不 push、不詢問。

## Contract        ← 執行前寫定，之後不得修改

objective: `skills/game-sikulix-index/SKILL.md` 的 PokeCard 列不再含不存在的 `LimitEndDate` 守衛，改為經 `PokeCard.py` 核對的描述，版本號 bump 一個 patch；`TODO.md` 對應待辦標為完成並註明依據；兩個檔案其餘每一個位元組與改前相同，且不改動其他任何檔案。

inherits: `skills/asset-set/SKILL.md`（版本號寫在 frontmatter、更新即 bump、無 CHANGELOG）；`todo-management` skill 的 staging 規則（在 session scratchpad 的 `todo-staging.md` 修改，不對 `TODO.md` 直接 Edit／Write，以守門 `cp` 寫回）；`TODO.md` 的 `- [x]` 完成慣例（保留既有 Notes 逐字不動）

targets:
  - skills/game-sikulix-index/SKILL.md
  - TODO.md
  - plans/skill-index-pokecard-desc-fix/**

outcomes:
  - id: O1
    kind: audit
    statement: 本案所依據的每一個事實主張都已對現況重新核對並判定；有「可進 O2」或「defer」的結論與 finding。
    scope: 主張共 5 條（c1–c5），計數規則：主要事實來源共 4 項（下列 (1)–(4)，計入 `sources`）；`TODO.md`（c4 的被審對象）、`plans/pokecard-selfpvp-s2-fix.md`、`plans/pokecard-selfpvp-optimization.md` 與 `skills/game-sikulix-index/` 外的其他引用檔歸為輔助證據，不計入 `sources`，但仍須在 audit 檔逐行引用。主張：c1 `SKILL.md` 第 52 行含 `LimitEndDate`，而該功能在程式碼與歷史中不存在；c2 `RunSelfPVP(win_target)` 對所有帳號設 `target="self_pvp"` 後只呼叫一次 `Game_run()`；c3 `RunPool(target, win_target, …)` 讓帳號依序各自走 `Game_run()`；c4 TODO 內「navigation 已並行化（selfpvp_s1~s4）」在現行程式碼不成立（不採用）；c5 `game-sikulix-index` 目錄內除第 52 行外沒有其他 `LimitEndDate`／limit 守衛描述，README 不需改。來源：(1) `PokeCard.py` 工作樹；(2) Game repo git 歷史與 HEAD；(3) `skills/game-sikulix-index/` 目錄各檔；(4) `skills/asset-set/SKILL.md` 版本號規則。
    verification: 全部成立，缺一即 RED。(0) 基準快照，輸出全文存 `evidence/O1_baseline.txt`：`sha256sum TODO.md skills/game-sikulix-index/SKILL.md`；`git ls-files --eol TODO.md skills/game-sikulix-index/SKILL.md`；`perl -ne 'print "$.:", (/\r\n$/ ? "CRLF" : "LF"), ":$_" if $.==5||$.==52' skills/game-sikulix-index/SKILL.md | od -c`（**Git Bash 的 sed／awk／grep／cat -A 輸出看不到 CR，CR 一律以 od 或 perl 為準**）；`sed -n '120,127p' TODO.md | cat -A`（TODO.md 為 LF，可用）；`tail -c 20 skills/game-sikulix-index/SKILL.md | od -c`；`tr -cd '\r' < skills/game-sikulix-index/SKILL.md | wc -c` 與 `wc -l`、`wc -c`；`sha256sum skills/game-sikulix-index/{README,KNOWLEDGE,USER-PROMPT}.md`；`git status --short` 全文；`git -C "<DROPBOX-ROOT>/Game" rev-parse --short HEAD`、`sha256sum` 該 `PokeCard.py`、`git -C <Game> status --short -- Sikulix.dota.v1.4/Sikulix-new/PokeCard.sikuli/`；`grep -c '^- \[x\] ' TODO.md`、`grep -c '^- \[ \] ' TODO.md`；另存 `evidence/SKILL.before.md`（`cp` 位元組複本）與 `evidence/TODO.full.before.md`。第 52 行必須逐字等於起草所載字串、第 120 行標題必須逐字等於起草所載字串，否則停止並依「重取規則」處理：evidence 尚未 commit 時刪除舊 evidence 重跑 O1 並記入 Evidence；第二次仍不成立即停止並詢問使用者，不放寬標準；evidence 已 commit 則不覆寫、直接詢問使用者。(1) `evidence/O1_claims_audit.md`：c1–c5 各一節，每節含「命令全文 → 輸出 → 判定」。c1：`grep -rn LimitEndDate` 於 Game repo 全部 `*.py`（命中數須為 0）、`git -C <Game> log -S'LimitEndDate' --all --oneline`（須無輸出）、`grep -n LimitEndDate skills/game-sikulix-index/SKILL.md`（須恰在第 52 行）；另補查改名實作的可能：`grep -n -i -E 'enddate|end_date|expire|deadline|limit' PokeCard.py` 的**全部**命中逐行標「相關／無關」（相關＝與「限時終止日守衛」有關，例如依日期判斷活動是否結束；`PersonalEnterLimit`、`Enter_battie_limit` 這類對戰次數上限須讀碼確認後才標無關），並同樣對 `grep -rn -i -E 'enddate|end_date|expire|deadline' --include=*.py` 於 PokeCard.sikuli 目錄與 `common.py` 掃描；只要有任一「相關」命中，F-1 不得為 fix（改 defer 並說明）。若 git 歷史有 commit，則「從未實作」的說法不成立，須如實記錄，但只要現行程式碼無該功能，SKILL.md 現行陳述仍為假，finding 仍成立。c2：貼 `RunSelfPVP` 定義全文與行號（`grep -n` 定位後 `sed -n` 取整個函式）；逐句說明「對所有帳號設 `target="self_pvp"`」「只呼叫一次 `Game_run()`」各對應哪一行。c3：貼 `RunPool` 定義全文與行號，逐句說明「依序」「各自 `Game_run()`」對應哪一行；貼 `accounts` 字典鍵名與數量。c4：`grep -n 'handle_selfpvp_s' PokeCard.py` 須 0 命中，並貼 `plans/pokecard-selfpvp-s2-fix.md:104` 原文與 `git -C <Game> cat-file -t 1e8f64f` 的結果（無此物件則如實記錄，不影響 `grep` 的判定）。c5：`grep -rn -i -E 'LimitEndDate|limit' skills/game-sikulix-index/README.md skills/game-sikulix-index/SKILL.md skills/game-sikulix-index/KNOWLEDGE.md skills/game-sikulix-index/USER-PROMPT.md` 全部命中逐行列出並標記「相關／無關」；另貼 `skills/asset-set/SKILL.md` 第 177 行原文作為 bump 規則依據。(2) `evidence/O1_findings.md`：F-1「SKILL.md PokeCard 列含不存在的 LimitEndDate 守衛」disposition＝fix（僅當 c1 成立且 c2、c3 皆成立才可為 fix；任一不成立則 defer 並說明缺什麼，不進 O2）；F-2「TODO 內 `selfpvp_s1~s4` 並行化描述過時」disposition＝accept（不採用，僅記錄）；範圍外發現列 `evidence/O1_out_of_scope.md`，disposition 一律 defer（須含 `plans/pokecard-selfpvp-optimization.md:66` 與 `PokeCard.py` 為 modified 狀態各一條）。(3) `enumeration` 是 `evidence/O1_claims_audit.md`；evidence 的 `checked` 報 `claims=5`、`sources=4`，兩數須與實測相符。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: O1 中 disposition＝fix 的 finding 已落實：`SKILL.md` 僅第 5、52 行改變，`TODO.md` 僅第 120 行改變；其餘每一個位元組與改前相同；沒有任何其他檔案被改動。若 O1 為 defer（N＝0），兩個檔案一個位元組都不動。
    verification: 以下全部成立，缺一即 RED。N 指 O1 的 fix finding 數（0 或 1）；以下以 N＝1 敘述，N＝0 見 (h)。**時效說明**：(a)(g) 為寫回當下的一次性證據，輸出於執行當下存檔、事後不可重跑，第三方只核對存檔；(b)–(f) 以 `evidence/*.before.md` 為基準，對現況可重跑。(a) 原子守門寫回：每個檔案各一條命令，先比後寫，且位元組級寫回。TODO.md：`[ "$(sha256sum TODO.md | cut -d' ' -f1)" = "<O1_baseline.txt 記下的 TODO.md sha256>" ] && cp <staging> TODO.md && sha256sum TODO.md`。SKILL.md 同形（比對其基準 sha256）。命令全文與輸出存 `evidence/O2_guard.txt`；守門失敗即不寫回，依 O1 (0) 重取規則處理。寫回後 `sha256sum` 必須等於 `sha256sum <staging>`。(b) 流程合規：修改先在 session scratchpad 內完成——`todo-staging.md`（由 TODO.md 新複製，不得沿用先前內容）與 `skill-staging.md`（由 SKILL.md 以 `cp` 複製）；全程不對 `TODO.md` 與 `SKILL.md` 使用 Edit／Write 工具；`SKILL.md` 的行修改**只能用 perl 在 staging 上做**（Git Bash 的 GNU sed 會吃掉 CR，已實測會使整檔 CR 歸零，禁用 `sed -i`）：第 5 行用 `perl -i -pe 's/v1\.3\.4\r$/v1.3.5\r/ if $.==5' <skill-staging>`；第 52 行把新行文字（不含行尾）用 Write 工具寫成 scratchpad 小檔 `line52.txt`（不以換行結尾，或於讀入時 `chomp`），再用 perl 讀該檔整行取代第 52 行並補回行尾 `\r`（例：`perl -i -pe 'BEGIN{open F,"<","line52.txt";local $/;$n=<F>;$n=~s/[\r\n]+$//} $_="$n\r\n" if $.==52' <skill-staging>`；命令實際寫法可微調，但必須是 perl 且結果須通過 (c)(d)(e)(f)）；不得對 `SKILL.md` 本身用 Edit／Write；`evidence/O2_process.md` 記下 staging 路徑、複製命令、各步驟命令全文、改前改後各 staging 的 sha256。TODO.md 的新標題行以 Write 工具寫成 scratchpad 小檔 `line120.txt`（UTF-8 無 BOM、LF 結尾），再以 `{ sed -n '1,119p' <todo-staging>; cat line120.txt; sed -n '121,$p' <todo-staging>; } > <todo-staging2>` 併入（TODO.md 為 LF，sed 可用），之後以 staging2 作為 `cp` 來源；不從 Bash 呼叫 powershell.exe 輸出中文。(c) 只動預定的行：`diff -U0 evidence/SKILL.before.md skills/game-sikulix-index/SKILL.md`（全文存 `evidence/O2_diff_skill.txt`）恰兩個 hunk，舊側各為單一行 5 與 52，新側各為單一行；`diff -U0 evidence/TODO.full.before.md TODO.md`（存 `evidence/O2_diff_todo.txt`）恰一個 hunk `@@ -120 +120 @@`，新舊側各單行。Notes 行、空白行不得出現於任何 hunk。(d) 其餘逐字不動（位元組級，**SKILL.md 不得用 sed 比對，因 sed 會吃 CR**）：`cmp <(perl -ne 'print unless $.==5||$.==52' evidence/SKILL.before.md) <(perl -ne 'print unless $.==5||$.==52' skills/game-sikulix-index/SKILL.md) && echo IDENTICAL_SKILL`；另以 `perl -ne 'print "$.:", (/\r\n$/ ? "CRLF" : "LF"), "\n" if $.==5||$.==52' skills/game-sikulix-index/SKILL.md` 證明改後第 5、52 行仍為 CRLF（輸出須為 `5:CRLF` 與 `52:CRLF`）。TODO.md： `cmp <(sed '120d' evidence/TODO.full.before.md) <(sed '120d' TODO.md) && echo IDENTICAL_TODO`（bash 內執行，用 process substitution），輸出存 `evidence/O2_unchanged.txt`；另記兩檔改前改後行數（必須相同）與位元組數。(e) 內容固定範本。SKILL.md 第 5 行新字串逐字為 `version: v1.3.5`（加行尾 CR）；第 52 行新字串逐字為 ``| `PokeCard.py` | Pokemon TCG Pocket | Active | CRD to remote laptop, MUMU emulator on laptop; `RunSelfPVP(win_target)` runs self-PVP for all configured accounts in a single `Game_run()` loop (accounts interleaved); `RunPool(target, win_target, run_account1, run_account2)` runs the selected accounts one after another |``（加行尾 CR）；改後 `grep -c LimitEndDate skills/game-sikulix-index/SKILL.md` 須為 0；第 52 行的表格欄位數（以 `|` 分隔，不含程式碼區段內字元；本範本程式碼區段內無 `|`）須與第 51 行相同，貼 `awk -F'|' '{print NF}'` 對第 51、52 行的輸出。TODO.md 第 120 行新標題逐字等於固定字串，其中 `DATE` 是唯一可變處：`- [x] **[遊戲點擊][Claude] 修正 game-sikulix-index PokeCard 描述錯誤**（已完成 DATE：SKILL.md 第 52 行已更正並 bump v1.3.5，見 plans/skill-index-pokecard-desc-fix；Notes 中「並行化（selfpvp_s1~s4）」為舊描述，現行 PokeCard.py 已無 handle_selfpvp_s*，未採用）`。`DATE` 取自寫回當下 `date +%F`（命令與輸出存 `evidence/O2_format.md`），且新標題行中的 `DATE` 逐字等於該輸出；判定：以 `sed -E 's/已完成 [0-9]{4}-[0-9]{2}-[0-9]{2}：/已完成 DATE：/'` 正規化後與固定字串逐字相等，命令與結果存 `evidence/O2_format.md`。計數：`grep -c '^- \[x\] ' TODO.md` ＝ O1 基準值 +1、`grep -c '^- \[ \] ' TODO.md` ＝ 基準值 −1。(f) 換行與編碼（位元組級，禁止用 grep 檢查 CR）：SKILL.md——`git ls-files --eol` 仍為 `i/lf w/crlf`；`tr -cd '\r' < SKILL.md | wc -c` 改前改後相等（O1 (0) 已記改前值），且 `wc -l` 改前改後相等；`tail -c 1` 的 `od -c` 輸出改前改後相同（皆為 `.`，無新增結尾換行）；開頭 3 位元組不是 `ef bb bf`。TODO.md——`tr -cd '\r' < TODO.md | wc -c` 為 0；開頭不是 BOM；`tail -c 1` 仍為 `\n`。兩檔：改前改後 `wc -c` 之差，等於被改行（含行尾）新 `wc -c` 減舊 `wc -c` 之和；輸出存 `evidence/O2_eol.txt`。(g) 沒有其他檔案被改（一次性證據，於 O2 完成後且在任何 evidence 或目標檔 commit 之前執行並存 `evidence/O2_status.txt`）：(i) `git status --short` 於 O1 (0) 與 O2 完成後各取一份，兩者先各自排除路徑在 `plans/skill-index-pokecard-desc-fix/` 之下的行，剩餘差集只能是 ` M TODO.md` 與 ` M skills/game-sikulix-index/SKILL.md`（皆本案造成），或在某檔於 O1 (0) 已為 modified 時以 sha256 說明；他人 session 並行新增的異動出現在差集內時，須逐項貼出 mtime、`git diff --stat -- <檔>`（已 commit 者改貼 `git log -1 --format='%h %ad %s' -- <檔>`）與「內容與本案無關、本案未對該檔下過寫入命令」的說明，不得只憑自述；(ii) `git diff --cached --name-only` 不得含 `TODO.md`、`skills/game-sikulix-index/SKILL.md` 與 `plans/skill-index-pokecard-desc-fix/` 下任何路徑（他人已暫存者須列出，不算 RED）；(iii) Game repo 唯讀：`sha256sum` 該 `PokeCard.py` 與 O1 (0) 相同，`git -C <Game> status --short -- Sikulix.dota.v1.4/Sikulix-new/PokeCard.sikuli/` 與 O1 (0) 時相同（O1 (0) 同樣只記此範圍）（若有差異須說明為他人並行變動，並說明是否影響 c2、c3 的判定，影響則重做）；(iv) `skills/game-sikulix-index/README.md`、`KNOWLEDGE.md`、`USER-PROMPT.md` 的 `sha256sum` 與 O1 (0) 時相同（需在 O1 (0) 一併記錄）。(h) N＝0 時：兩檔 `sha256sum` 必須等於基準，`diff` 無輸出，O2 記為「無須修改（N＝0）」，由 O1 的 defer 紀錄承接，不得以放寬標準把項目改為 fix。

completion: all outcomes GREEN

## Evidence        ← 執行中／後才填
**Contract commit**：`f5198fa`（QA 第 2 輪核准後單獨 commit，早於任何 evidence 與目標檔 commit）。

**O1 audit（2026-10-15，詳 `evidence/O1_*`）**：
- (0) `O1_baseline.txt`：基準與 Contract 起草所載逐字相符（TODO sha256 `0d7f11d9…016d`；SKILL sha256 `0f951a27…fefe`，CR=261、行數 261、位元組 17765、檔尾無換行；第 5、52 行 `CRLF`）；快照 `SKILL.before.md`、`TODO.full.before.md`。未觸發重取規則。
- `O1_claims_audit.md`：c1–c5 全部證實（`LimitEndDate` 於 Game repo `*.py` 0 命中、`git log -S` 無 commit；`limit` 22 筆命中讀碼後相關＝0；`RunSelfPVP` 第 1292–1313 行單次 `Game_run()`；`RunPool` 第 1269 行起依序各帳號 `Game_run()`；`handle_selfpvp_s*` 0 命中）。`checked: claims=5 sources=4`。
- `O1_findings.md`：F-1 fix、F-2 accept、F-3 accept；`O1_out_of_scope.md`：OOS-1～3 defer。

**O2 fix（2026-10-15，N＝1，詳 `evidence/O2_*`）**：
- (a) `O2_guard.txt`：兩個檔案皆先比 sha256 再 `cp`，寫回後 sha256 等於 staging（TODO `4e1aeb44…cd9d`；SKILL `825be0be…ecc`）。
- (b) `O2_process.md`：staging 新複製；SKILL 只用 perl；未用 Edit／Write／`sed -i` 對目標檔。
- (c) `O2_diff_skill.txt`：2 hunk（`@@ -5 +5 @@`、`@@ -52 +52 @@`）；`O2_diff_todo.txt`：1 hunk `@@ -120 +120 @@`；`O2_diff_counts.txt`：各 hunk 的 `+`／`-` 行數相等。
- (d) `O2_unchanged.txt`：`IDENTICAL_SKILL`（perl 過濾後 cmp）、`IDENTICAL_TODO`；改後第 5、52 行 `CRLF`；SKILL 261→261 行、17765→17961 bytes；TODO 802→802 行、79553→79783 bytes。
- (e) `O2_format.md`：`NORM_EQUALS_FIXED`、`DATE_MATCHES_date_F`（2026-10-15）；`LimitEndDate` 命中 0；第 51、52 行 NF 皆 6；`[x]` 21→22、`[ ]` 75→74。
- (f) `O2_eol.txt`：TODO CR=0、無 BOM、檔尾 `\n`、byte 差 230＝第 120 行 byte 差 230；SKILL `i/lf w/crlf`、CR 261→261、檔尾無換行不變、byte 差 196＝第 52 行 byte 差 196（第 5 行等長）。
- (g) `O2_status.txt`：status 差集只有 ` M TODO.md` 與 ` M skills/game-sikulix-index/SKILL.md`；無暫存；Game repo `PokeCard.py` sha256 與狀態未變；README／KNOWLEDGE／USER-PROMPT sha256 與基準相同。
- 尚未 commit evidence 與目標檔；待 QA 執行後審核核准後依 I-1 順序 commit（pathspec、不 push）。

**結構化欄位（供 I-1 解析）**：
- outcome: O1
  checked: claims=5 sources=4
  enumeration: evidence/O1_claims_audit.md
  findings: F-1 (disposition: fix), F-2 (disposition: accept), F-3 (disposition: accept)
- outcome: O2
  audit_ref: O1
  evidence: evidence/O2_guard.txt, O2_process.md, O2_diff_skill.txt, O2_diff_todo.txt, O2_unchanged.txt, O2_format.md, O2_eol.txt, O2_status.txt
- QA：計畫審核第 2 輪核准；執行後審核核准（D-A 已補 `O2_format.md` 命令全文）。
