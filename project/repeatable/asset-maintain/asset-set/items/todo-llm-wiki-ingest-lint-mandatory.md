# llm-wiki-ingest-lint-mandatory（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/llm-wiki-ingest-lint-mandatory`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/llm-wiki-ingest-lint-mandatory/`（19 個文字檔）。
- 個資已換成佔位符。

---

## Background（僅供閱讀脈絡，非 Contract 義務段落，不受 doctrine #7 凍結）

- 來源：`TODO.md` 第 578 行待辦「llm-wiki ingest SOP 加強制 lint 語氣」`<haiku>`（2026-08-22 ingest 後 `wiki-save-skill.md` 成為孤兒頁，原因是 Ingest SOP 沒有強制 Lint 的語氣）。待辦指定的修法：在 `llm-wiki/.claude/CLAUDE.md` 的 Ingest SOP 第 3 步後加一句「每次 ingest 完成後必須立即執行 Lint（Step 3.f 之後），確認無孤兒頁再回報。」
- 起草時（2026-10-15）實測現況：
  - `llm-wiki/.claude/CLAUDE.md` 108 行（sha256 前 16 碼 `e84f522ce950b4a8`），`## Operation: Ingest` 的 Steps 1–4 沒有任何一處提到 Lint；Lint 只是獨立的 `## Operation: Lint`（觸發詞 "run lint"）。
  - `llm-wiki/wiki/log.md` 最後一筆 `[LINT]` 是 2026-08-27，其後還有 4 筆 `[INGEST]`（2026-09-02、09-08、09-09 兩筆），之後沒有 Lint 紀錄。
  - `wiki/` 下 21 頁（不含 `index.md`、`log.md`）目前都出現在 `index.md`。
  - `TODO.md` 第 578 行是該待辦標題行（`grep -n -F -x` 唯一命中）；第 665 行是另一待辦內文，也含相近字串，不是目標。
- 0.5 治理判斷：單一檔案、有明確終點、做完不會重複 → 屬 `one-shot` 性質的小改動；不另建 `project/` 目錄（同本 repo 前幾次 `/project-run` 的 audit／小修作法），判斷依據記在此處。
- 範圍外（不在本案做）：實際跑一次 Lint（會往 `log.md` 追加 `[LINT]` 行，是另一個 operation）；修改 `index.md` 或任何 wiki 頁；修改 `skills/wiki-save/SKILL.md`（它明文規定不自動跑 ingest，與本案無衝突）；改 `Operation: Lint` 本身。
- 「Step 3.f 之後」在 SOP 裡是每個檔案的子步驟，而 Lint 是整個 wiki 的檢查，所以插入位置取「第 3 步整個迴圈之後、第 4 步 Report 之前」（改前 `CLAUDE.md` 第 54 行為空行、第 55 行為第 4 步 Report；新增 2 行插在第 54 行之後；細節見 O2 (c)）。
- 執行順序（對應 I-1 第 1 條）：C0 只含本檔的 Contract commit → C1 只含 `llm-wiki/.claude/CLAUDE.md` 的 commit → C2 含 `TODO.md` 與 `plans/llm-wiki-ingest-lint-mandatory/**` 的 commit。三者之間不得夾入本案其他 commit。
- 所有 `cmp <(...)` 與 `diff` 命令在 Git Bash 執行。

## Contract
（執行前寫定，之後不得修改）

objective: 讓 `llm-wiki/.claude/CLAUDE.md` 的 Ingest SOP 明文要求「ingest 完成後必須立即執行 Lint、確認無孤兒頁再回報」，並把 `TODO.md` 對應待辦標為完成；除這兩處外不動任何檔案。

inherits: `todo-management` 的 staging 規則（修改在 session scratchpad 的 staging 副本完成，不對 `TODO.md` 用 Edit／Write；`cp` 寫回前以 sha256 守門）；`TODO.md` 的 `- [x]` 完成慣例（保留 `<haiku>`、Notes 逐字不動）。

targets:
  - llm-wiki/.claude/CLAUDE.md
  - TODO.md
  - plans/llm-wiki-ingest-lint-mandatory/**

claude_line: > **強制**：每次 ingest 完成後必須立即執行 Lint（Step 3.f 之後），確認無孤兒頁再回報。

title_template: - [x] **[maintenance][Claude] llm-wiki ingest SOP 加強制 lint 語氣**（已完成 DATE：已在 llm-wiki/.claude/CLAUDE.md 的 Ingest 段 Step 3 與 Step 4 之間加入強制 Lint 說明，commit H；文字已加入，尚未在實際 ingest 觀察是否被遵守；審計與證據見 plans/llm-wiki-ingest-lint-mandatory；下列 Notes 為 2026-08 撰寫時的原始描述） <haiku>

outcomes:
  - id: O1
    kind: audit
    statement: Ingest SOP 現況是否缺少強制 Lint 要求，以及這個缺口在 `log.md` 與 `wiki/` 上留下的痕跡，都已逐項核對；每個缺口都有 finding 與 disposition。
    scope: 三個列舉集合，單位數在起草時固定，總量 9+4+21＝**34**。(S1) `llm-wiki/.claude/CLAUDE.md` 的 `## Operation: Ingest` 段（自該標題行起、到下一個 `---` 行止，起草時為第 17–57 行）內的 SOP 單位：Step 1、Step 2、Step 3 的子步驟 a、b、c、d、e、f、Step 4，共 **9** 單位；逐單位判定該單位文字是否要求或提到 Lint，預期 0 單位提到。(S2) `llm-wiki/wiki/log.md` 中最後一筆以 `[LINT]` 開頭的行之後的所有以 `[INGEST]` 開頭的行，共 **4** 單位（`awk '/^\[LINT\]/{n=0} /^\[INGEST\]/{n++} END{print n}' llm-wiki/wiki/log.md` 結果須為 4）；逐單位列出行號、日期、檔名，確認其後沒有 `[LINT]`。(S3) `llm-wiki/wiki/` 下除 `index.md`、`log.md` 以外的所有 `.md` 檔，共 **21** 單位（`ls llm-wiki/wiki/*.md | grep -v '/index.md$\|/log.md$' | wc -l` 須為 21）；逐單位判定 `index.md` 是否含 `(<檔名>)` 連結（只讀檢查，等同 Lint 第 1 步，不寫 `log.md`）。若任一命令取數不等於固定值，視為該集合在起草後變動，須先停下並記錄差異、依實測值逐單位核對、並在 Evidence 說明，不得悄悄改用新數字。
    verification: 全部成立，缺一即 RED。(0) 快照（含 O1 與 O2 共用的基準）：`evidence/O1_snapshot.txt` 記下當下 `git rev-parse --short=7 HEAD`、`sha256sum llm-wiki/.claude/CLAUDE.md TODO.md llm-wiki/wiki/log.md llm-wiki/wiki/index.md`、標題行行號 L（取自 `grep -n -F -x -- '- [ ] **[maintenance][Claude] llm-wiki ingest SOP 加強制 lint 語氣** <haiku>' TODO.md`，須恰 1 個命中，起草時 L＝578）、`grep -c '^- \[x\] ' TODO.md` 與 `grep -c '^- \[ \] ' TODO.md` 的實測值；並把 `llm-wiki/.claude/CLAUDE.md` 複製為 `evidence/CLAUDE.before.md`、`TODO.md` 複製為 `evidence/TODO.full.before.md`（位元組複本，複製後 `cmp` 無差異並存輸出）。若 `CLAUDE.md` 的 sha256 前 16 碼不是 `e84f522ce950b4a8`（起草後被他人改過），須停下，不繼續執行；要繼續只能先把差異記入 Evidence，再依 Contract 凍結規則走修訂（尚未有 Evidence 時回到起草重新送審，已有 Evidence 時走 `contract-amend:` commit），不得自行重新確認行號後照做。另前置條件：`git status --short -- TODO.md llm-wiki/.claude/CLAUDE.md` 的輸出須為空（兩檔工作樹無他人未提交修改），否則停下，輸出存 `evidence/O1_snapshot.txt`。若標題行命中 0 個，或該行已非待完成，停下並在 Evidence 說明，不繼續 O2。`CLAUDE.before.md` 在 C1 commit 之後即凍結，之後任何重做都不得覆寫它；`TODO.full.before.md` 僅在 TODO 守門失敗時允許重取（見 O2 (a)）。(1) S1：`evidence/O1_ingest_steps.md` 貼出 9 單位原文（含行號，取自 `CLAUDE.md`）與逐單位「是否提到 Lint」判定；同時存 `grep -n -i 'lint' llm-wiki/.claude/CLAUDE.md` 的全文輸出，並標出落在 S1 區間內的命中數（預期 0）。表尾 `units=9`。(2) S2：`evidence/O1_log_tail.md` 貼出 4 筆 `[INGEST]` 行的行號（行內檔名只取前 80 字元）與最後一筆 `[LINT]` 的行號；表尾 `units=4`。(3) S3：`evidence/O1_orphans.md` 貼出 21 頁逐頁判定與迴圈命令全文；表尾 `units=21 orphans=<n>`。(4) findings：`evidence/O1_findings.md`，m 定義為列出的 finding 總數（含 F-0），每條有 id／location／issue／disposition。必備 F-0（S1 命中數為 0 → SOP 缺強制 Lint 要求，disposition＝fix，驅動 O2；`fix` 型 finding 只有 F-0 一條）；S2 的 4 筆 Ingest 後無 Lint 為 F-1，disposition＝defer（跑 Lint 是另一個 operation，會寫 `log.md`，本案不做，於 `/project-run` 回報中交使用者裁示）；S3 若 orphans＞0，則每個孤兒頁一條 finding，disposition **只准 defer 或 accept**（修孤兒要改 `index.md`，不在 targets 內），並說明理由；orphans＝0 則記一行「S3 無 finding」。S1 命中數若大於 0，F-0 不成立（N＝0），改記實際命中並以 defer 或 accept 處置。(5) Evidence 區塊（`## Evidence`）須寫 `checked: 34`（＝9+4+21；若依 scope 的變動條款改用實測值，寫實測總和並說明）與 `enumeration:` 指向 `evidence/O1_ingest_steps.md`、`O1_log_tail.md`、`O1_orphans.md`、`O1_findings.md` 四個檔。(6) 範圍外觀察寫入 `evidence/O1_out_of_scope.md`，一律 defer，不處置；沒有則寫「無」。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: O1 中 disposition＝fix 的 finding（F-0）所指的缺口已補：`llm-wiki/.claude/CLAUDE.md` 在 Ingest 段 Step 3 與 Step 4 之間新增一句固定的強制 Lint 說明；`TODO.md` 第 L 行（L 見 O1 (0)）的標題行改為固定範本並標 `- [x]`；除這兩處外每個位元組不變，也沒有任何其他檔案被改動。F-0 未建立（N＝0）時 O2 記為無須修改。
    verification: 以下 8 項全部成立，缺一即 RED。N 指 O1 的 fix finding 數（0 或 1，因為 fix 型 finding 只有 F-0）。N＝1 時 (a)–(g) 全部適用；N＝0 時 (a)–(g) 不適用（不建 staging、不寫入、不 commit C1／C2 的修改部分），只做 (h)。**時效說明**：(a)(g) 是寫入當下的一次性證據，輸出於執行當下存檔、事後不可重跑；(c)(d)(e)(f) 以 `evidence/CLAUDE.before.md` 與 `evidence/TODO.full.before.md` 為基準對現況檔案比對，commit 前後都可重跑。(a) 原子守門寫入，兩個目標檔分開處理。`CLAUDE.md`：在 scratchpad 的 `claude-staging.md`（由 `CLAUDE.md` 新複製）完成修改，再 `[ "$(sha256sum llm-wiki/.claude/CLAUDE.md | cut -d' ' -f1)" = "<O1_snapshot.txt 記下的 CLAUDE.md 64 碼>" ] && cp <staging> llm-wiki/.claude/CLAUDE.md && sha256sum llm-wiki/.claude/CLAUDE.md` 寫回，命令全文與輸出存 `evidence/O2_guard_claude.txt`；守門失敗表示 `CLAUDE.md` 被他人改動，停下，不寫回，記錄差異後重做 O1 (0) 及 O1 的相關判定。`CLAUDE.md` 寫回後隨即以只含該檔的 pathspec commit（C1）；C1 之後 `CLAUDE.before.md` 凍結。`TODO.md`：C1 完成後才在 scratchpad 的 `todo-staging.md`（由 `TODO.md` 新複製）完成修改，再用同型守門命令（比對 O1_snapshot.txt 記下的 TODO.md 64 碼）寫回，命令全文與輸出存 `evidence/O2_guard_todo.txt`；`TODO.md` 是多 session 共用熱檔，守門失敗時允許只重做 `TODO.md` 這一側：重取 `evidence/TODO.full.before.md`、L、`[x]`／`[ ]` 兩個計數與其 sha256（寫進 `O1_snapshot.txt` 追加段並標註原因與時間），再重做 staging 與寫回；此重做不得動 `CLAUDE.before.md` 與 `CLAUDE.md`。(b) 流程合規：全程不對 `TODO.md` 與 `CLAUDE.md` 用 Edit／Write（staging 副本可用）；`evidence/O2_process.md` 記下兩個 staging 路徑、複製命令、改前與改後 staging 的 sha256。(c) 只動預定行：`diff -U0 evidence/CLAUDE.before.md llm-wiki/.claude/CLAUDE.md` 全文存 `evidence/O2_diff_claude.txt`，hunk 恰 N 個，且須為單一 hunk `@@ -54,0 +55,2 @@`（純新增 2 行，無刪除；改前第 54 行為空行、第 55 行為 `4. **Report** …`，改後 Report 在第 57 行），`+` 行恰 2 行、`-` 行 0 行。`diff -U0 evidence/TODO.full.before.md TODO.md` 全文存 `evidence/O2_diff_todo.txt`，hunk 恰 N 個，形式 `@@ -L +L @@`，`+` 與 `-` 行各恰 N 行。計數一律用 `grep -v '^--- ' <diff檔> | grep -c '^-'` 與 `grep -v '^+++ ' <diff檔> | grep -c '^+'`，不得用 `^-[^-]` 這類會誤排除內容以 `-` 開頭之行的樣式。(d) 其餘逐字不動（Git Bash）：`cmp <(sed 'Ld' evidence/TODO.full.before.md) <(sed 'Ld' TODO.md) && echo IDENTICAL`（L 代入實測值）；`cmp <(sed '55,56d' llm-wiki/.claude/CLAUDE.md) evidence/CLAUDE.before.md && echo IDENTICAL`；兩條命令全文與含 `IDENTICAL` 的整行存 `evidence/O2_unchanged.txt`，另記兩個檔改前改後的總行數與位元組數（`TODO.md` 行數須相同、`CLAUDE.md` 須恰多 2 行）。(e) 固定內容。`CLAUDE.md` 新增的 2 行須逐字為：第 55 行 `> **強制**：每次 ingest 完成後必須立即執行 Lint（Step 3.f 之後），確認無孤兒頁再回報。`，第 56 行為空行；`sed -n '54p;55p;56p;57p' llm-wiki/.claude/CLAUDE.md` 的輸出依序須為「空行、上述強制句、空行、`4. **Report** a final summary: N files ingested, M pages created, P pages updated, Q contradictions flagged.`」，輸出存 `evidence/O2_format.md`，並另用 `evidence/O2_expected_claude_line.txt` 與 `sed -n 55p` 的輸出做 `cmp`；該 expected 檔由本 Contract 檔的 `claude_line:` 行抽出（不從 Bash 手打中文）：`sed -n 's/^claude_line: //p' plans/llm-wiki-ingest-lint-mandatory/llm-wiki-ingest-lint-mandatory.md > evidence/O2_expected_claude_line.txt`，抽出後須恰 1 行、`tr -cd '\r' | wc -c` 為 0、結尾恰一個 `\n`。`TODO.md` 新標題行必須逐字等於 `evidence/O2_expected_title.txt` 的內容；該檔同樣由本 Contract 檔的 `title_template:` 行抽出並代入：`H=$(git rev-parse --short=7 C1)`、`D=$(date +%F)`，`sed -n 's/^title_template: //p' <Contract檔> | sed "s/已完成 DATE：/已完成 $D：/; s/commit H；/commit $H；/" > evidence/O2_expected_title.txt`（`DATE` 與 `H` 是範本中僅有的可變處），抽出後同樣須恰 1 行、CR 為 0、結尾恰一個 `\n`。staging 的組法（不用 Edit 改 `TODO.md` 本身）：`{ sed -n "1,$((L-1))p" TODO.md; cat evidence/O2_expected_title.txt; sed -n "$((L+1)),\$p" TODO.md; } > <todo-staging>`。判定（機械，存 `O2_format.md`，命令全文與輸出）：(1) `sed -n 'Lp' TODO.md` 與 `O2_expected_title.txt` 做 `cmp`；(2) 從新標題行以 `sed -n "Lp" TODO.md | sed -E 's/.*已完成 ([0-9-]+)：.*/\1/'` 抽出日期，須等於寫入當下 `date +%F` 的輸出；(3) 從新標題行以 `sed -n "Lp" TODO.md | sed -E 's/.*commit ([0-9a-f]+)；.*/\1/'` 抽出的雜湊，須等於 `git rev-parse --short=7 C1`（C1＝`git log -1 --format=%H -- llm-wiki/.claude/CLAUDE.md` 的結果，且該 commit 的 `git diff-tree --no-commit-id --name-only -r` 恰為 `llm-wiki/.claude/CLAUDE.md` 一個檔）；(4) 正規化：以 `sed -E 's/已完成 [0-9]{4}-[0-9]{2}-[0-9]{2}：/已完成 DATE：/; s/commit [0-9a-f]{7}；/commit H；/'` 處理新標題行，結果須與同法處理 Contract 檔 `title_template:` 行（`sed -n 's/^title_template: //p'`）後逐字相等（此項確認除 DATE／H 外與範本一字不差）；(5) 計數：`grep -c '^- \[x\] ' TODO.md` 等於 O1 (0) 記下的實測值加 N、`grep -c '^- \[ \] ' TODO.md` 等於實測值減 N（起草時為 23 與 73）。(f) 換行與編碼（位元組級，兩個檔都做，存 `evidence/O2_eol.txt`）：`tr -cd '\r' < <檔> | wc -c` 為 0；`head -c 3 <檔> | od -An -tx1` 不是 `ef bb bf`；`tail -c 1 <檔> | od -An -c` 與改前一致；改前改後 `wc -c` 之差，`TODO.md` 等於被改標題行新舊 `wc -c` 之差，`CLAUDE.md` 等於新增兩行的 `wc -c` 之和；中文只用 Write 工具寫 staging 或 expected 檔，不從 Bash 呼叫 powershell.exe 輸出中文。(g) 沒有其他檔案被改，以 commit 為單位判定，輸出存 `evidence/O2_status.txt`：(i) 各 commit 在其建立當下、commit 之前先看暫存區：C0 前 `git add -- <Contract檔>` 後 `git diff --cached --name-only` 須恰為該 Contract 檔一行；C1 前 `git add -- llm-wiki/.claude/CLAUDE.md` 後同命令須恰為該檔一行；C2 前 `git add -- TODO.md plans/llm-wiki-ingest-lint-mandatory` 後同命令須恰為 `TODO.md` 加上本案目錄下檔案。任一次暫存區含他人已暫存的路徑，不動他人暫存，改用 `git commit --only -- <pathspec>` 限定 commit 範圍並在 `O2_status.txt` 註明；以上輸出各以標題分段存入 `O2_status.txt`（C2 前的一段是一次性、事後不可重跑）。(ii) commit 後核對：`git diff-tree --no-commit-id --name-only -r <C0>`、`<C1>`、`<C2>` 的輸出，須分別恰為 Contract 檔、`llm-wiki/.claude/CLAUDE.md`、`{TODO.md}` ∪ 本案目錄下檔案；其中 C0 以 `git log --diff-filter=A --format=%H -- <Contract檔>`（取最舊一筆）取得，C1 以 `git log -1 --format=%H -- llm-wiki/.claude/CLAUDE.md` 取得，C2 以 `git log -1 --format=%H -- TODO.md` 取得；C0、C1 的輸出存入 `O2_status.txt`（C1 之後補存須在 C2 之前完成）；C2 自身的 commit 後輸出無法存入 C2，改貼在送 QA 執行後審核的訊息中，並須與 (i) 的 C2 前暫存區清單一致。三者聯集不得出現其他路徑，C2 之後不得再有本案的補充 commit（若 QA 執行後審核要求補件，走重做，不另加 commit 修補前三者）。(iii) 重跑 O1 (0) 的 `sha256sum llm-wiki/wiki/log.md llm-wiki/wiki/index.md`，與 O1 存下的輸出完全相同。(iv) 他人 session 並行存在的未提交異動不納入判定，也不得被本案的任何 commit 帶入——由 (i)(ii) 的核對保證。(h) N＝0 時兩個目標檔都必須完全沒變（`sha256sum` 等於 O1 快照、兩個 `diff` 無輸出），O2 結果記為「無須修改（N＝0）」，由 O1 的 defer 或 accept 紀錄承接，不得以放寬標準把項目改為 fix。

completion: all outcomes GREEN

## Evidence
### O1（audit）— GREEN

checked: 34
enumeration: evidence/O1_ingest_steps.md（S1＝9）、evidence/O1_log_tail.md（S2＝4）、evidence/O1_orphans.md（S3＝21，orphans＝0）、evidence/O1_findings.md
- 快照：evidence/O1_snapshot.txt（HEAD dca41bf；`CLAUDE.md` sha256 前 16 碼 `e84f522ce950b4a8`、`TODO.md` 標題行 L＝578、`[x]`＝23、`[ ]`＝73、兩檔 `git status` 為空；`CLAUDE.before.md`／`TODO.full.before.md` 與原檔 `cmp` 無差異）。
- findings 共 2 條：F-0 fix（S1 命中 0 → 已由 O2 處理）；F-1 defer（Ingest 後 4 筆無 Lint，跑 Lint 是另一個 operation，交使用者裁示）。S3 無 finding。
- 範圍外觀察：evidence/O1_out_of_scope.md（defer）。

### O2（fix）— GREEN

N＝1（F-0）。
- (a) 守門寫入：evidence/O2_guard_claude.txt、O2_guard_todo.txt（兩次 exit＝0，寫回後 sha256 與 staging 一致）。C1＝`4ce54e6`（只含 `llm-wiki/.claude/CLAUDE.md`），之後才處理 `TODO.md`。
- (b) 流程：evidence/O2_process.md（兩個 staging 路徑、組法、改前改後 sha256）；全程未對 `TODO.md`／`CLAUDE.md` 用 Edit／Write。
- (c) evidence/O2_diff_claude.txt：單一 hunk `@@ -54,0 +55,2 @@`，`-`＝0、`+`＝2；evidence/O2_diff_todo.txt：單一 hunk `@@ -578 +578 @@`，`-`＝1、`+`＝1。
- (d) evidence/O2_unchanged.txt：兩條 `cmp` 均 IDENTICAL；`TODO.md` 802→802 行、80086→80404 位元組；`CLAUDE.md` 108→110 行、4850→4967 位元組。
- (e) evidence/O2_format.md：`CLAUDE_LINE_OK`、`TITLE_OK`、日期 2026-10-15 與 `date +%F` 相符、雜湊 `4ce54e6` 與 C1 相符、`NORM_EQ`、`[x]`＝24、`[ ]`＝72。
- (f) evidence/O2_eol.txt：兩檔 CR＝0、無 BOM、結尾 `\n` 與改前一致；位元組差 `TODO.md` ＝318＝新舊標題行差、`CLAUDE.md` ＝117＝新增兩行。
- (g) evidence/O2_status.txt：C0＝`dca41bf`（只含本 Contract 檔）、C1＝`4ce54e6`（只含 `CLAUDE.md`）；`log.md`／`index.md` sha256 與快照相同（SHA_SAME）。C2 前暫存區清單與 C2 commit 後 diff-tree 見送 QA 執行後審核之訊息（C2 自身輸出無法存入 C2）。
- (h) N＝1，不適用。

### 備註
- 文字已加入，尚未在實際 ingest 觀察是否被遵守（驗證僅限文字內容與位置，非行為）。
- F-1 的 Lint 尚未執行。
- 標題格式（`## Contract` 標準）：本案符合 hook 規則 5；本機其他約 34 個 plan 使用非標準標題，見 evidence/O1_out_of_scope.md。
