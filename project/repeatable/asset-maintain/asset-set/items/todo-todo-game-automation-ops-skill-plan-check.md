# todo-game-automation-ops-skill-plan-check（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/todo-game-automation-ops-skill-plan-check`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/todo-game-automation-ops-skill-plan-check/`（20 個文字檔）。
- 個資已換成佔位符。

---

# todo-game-automation-ops-skill-plan-check

## Background（僅供閱讀脈絡，非 Contract 義務段落，不受 doctrine #7 凍結）

使用者下達 `/project-run 再選一個有把握的項目處理`（第七次）。承接 `plans/todo-repeatable-empty-stale` 與 `plans/todo-dropbox-bridge-stale-items` 的做法，本案處理 `TODO.md` 的待辦：`[遊戲點擊][Claude] 確認 game-automation-ops-skill 計畫是否完成 <haiku>`。選這項的理由：事實來源是現況檔案與 git 歷史，可離線逐句核對；只動 `TODO.md` 一個標題行。

**起草時已核對的事實（O1 要重新獨立核對，不採信此處自述）**：
- `TODO.md` 起草時 802 行、LF（`git ls-files --eol` 為 `i/lf w/lf`，CR=0）、與 HEAD 相同（`git status -s -- TODO.md` 無輸出）；`- [x]` 22 條、`- [ ]` 74 條。目標項目在第 261–265 行，第 266 行空白；標題行逐字為 `- [ ] **[遊戲點擊][Claude] 確認 game-automation-ops-skill 計畫是否完成** <haiku>`。Notes 三句：「game-automation-ops SKILL 已建立且在 skill list 出現，計畫文件可能已過時。」「確認計畫內容是否完整落地，若是則刪除；若有殘留事項則拆出新 TODO。」「計畫文件：workflow-backup/plans/game-automation-ops-skill.md」。
- 計畫檔現況：`plans/game-automation-ops-skill.md` 已不存在。歷史：`2db121a`（2026-08-23）加入、`96f22ae`（2026-08-23，「archive completed plan files to _retired」）自 `plans/` 刪除；封存副本在 `work-script/_retired/plans-2026-08-20/game-automation-ops-skill.md`（`<WORK-SCRIPT>` 是指向 `workflow-backup/work-script` 的 symlink；封存 commit `ab7340f`）。兩份內容去掉 CR 後 sha256 相同（`5ef0c480…60ec`，55 行）。
- SKILL 現況：`~/.claude/skills/game-automation-ops` 不存在；4 個檔案在 `skills/_inbox/game-automation-ops/`（`KNOWLEDGE.md`、`README.md`、`SKILL.md`、`USER-PROMPT.md`），frontmatter 只有 `version: v1.0.0`、缺 `name` 與 `description`；`game-sikulix-index` SKILL 工具表已標為 Parked。SKILL 建立於 `ef5575b`（2026-08-20）、停放於 `2807673`（2026-08-27）。`TODO.md` 第 617 行已有未完成待辦「4 個 skill frontmatter 損壞，停放在 _inbox 待修」，列名 `game-automation-ops`。
- 因此 TODO Notes 的「在 skill list 出現」與「計畫文件路徑」兩處與現況不符；計畫內容是否落地需逐項對照。

**「已確認」的判準（本案選定）**：這條待辦是「確認」型——目的是回答「計畫內容是否落地、有無殘留」。完成＝O1 把計畫每一個可核對的主張與 TODO 每一句主張對照現況判定完畢，並把結論與每個殘留項的處置（承接於既有未完成待辦／defer）寫進 evidence；**不等於**「計畫完整落地」。結論若是「部分落地」，標題行的完成註記只指向本案目錄，不宣稱「完整落地」。TODO 所寫的「若是則刪除」：計畫檔已不在 `plans/`，本案不刪除 `_retired` 封存副本（屬範圍外）。「若有殘留事項則拆出新 TODO」：本案**不新增**任何 `TODO.md` 項目；殘留項若已被既有未完成待辦承接，disposition＝accept 並引該待辦行號；否則 disposition＝defer，記入 evidence 並於最終回報使用者。

**與 `todo-management` skill 的取捨**：與前案相同——修改在 session scratchpad 的 `todo-staging.md` 完成，以守門＋`cp` 寫回，不對 `TODO.md` 用 Edit／Write 工具。

**project/ 治理判斷（`project-run` 步驟 0.5）**：單一檔案的待辦維護，有明確終點；不新建 `project/` 目錄，Contract 放 `plans/todo-game-automation-ops-skill-plan-check/`。

**範圍外、本 Contract 不處理**：修復 `skills/_inbox/` 的 frontmatter 或把 SKILL 移回正式區；改 `SKILL.md`／`KNOWLEDGE.md` 內容；新增或修改 `TODO.md` 其他項目；刪除 `_retired` 封存檔；任何 `game-automation` 專案檔與遊戲 repo。執行中在這些位置發現問題，記入範圍外清單，disposition 填 `defer`。

**執行順序與 commit**：本 Contract 先**單獨 commit**（pathspec 只含本 `.md`；先看 `git diff --cached --name-only`，避免撈到共用 index 內其他 session 的東西），之後才 commit 觸碰 `TODO.md` 的內容（I-1-1(b)）。使用者已指示 commit 只是備份、不要再問；兩個 commit 在 QA 核准後直接執行，一律 pathspec，不 push。

## Contract        ← 執行前寫定，之後不得修改

objective: 讓 `TODO.md` 待辦「確認 game-automation-ops-skill 計畫是否完成」在計畫每一項可核對內容與該待辦每一句主張都已對照現況核對、殘留項都有處置之後，被標為完成並指向本案紀錄；`TODO.md` 其餘每一個位元組與改前相同；且不改動任何其他檔案。

inherits: `todo-management` skill 的 staging 規則（修改在 session scratchpad 的 `todo-staging.md` 完成，不對 `TODO.md` 直接 Edit／Write；採「staging＋`cp` 寫回」）；同 repo `TODO.md` 的 `- [x]` 完成慣例（保留 `<haiku>`、Notes 不動，與 `plans/todo-repeatable-empty-stale` 相同）

targets:
  - TODO.md
  - plans/todo-game-automation-ops-skill-plan-check/**

outcomes:
  - id: O1
    kind: audit
    statement: 計畫檔的每一個可核對單位與 `TODO.md` 該項目的每一句主張，都已對照現況檔案與 git 歷史核對並分類；每個「未落地／部分落地／不一致」都有 finding 與 disposition。
    scope: 兩個列舉集合，各自報數。(S1) 計畫單位＝取自 `git show 96f22ae^:plans/game-automation-ops-skill.md`（去 CR 後 sha256 須為 `5ef0c480c9129ad916f632cc8f55223acbdb6644058d26be398b243398a560ec`）的：「## 目標」段落 1 單位；兩個表格（Bat 各遊戲差異、分工邊界）的每一個資料列（不含表頭與分隔列）；「遊戲特有 KNOWLEDGE」段落每一個以 `- ` 開頭的項目行；「Branch 1」段落每一個以 `- ` 開頭的項目行，以及「目標路徑：…」那一行 1 單位。S1 的來源已被 sha256 釘死，單位數由規則唯一決定，**固定為 24**（目標 1、bat 6、Nikke 3、GF2 2、共用 3、分工 4、Branch 1 的檔案 4、目標路徑 1）；實測數不等於 24 即 RED，不得以「在 evidence 說明」放行（僅當快照 sha256 對不上時才依重取規則處理）。(S2) TODO 單位＝該項目區塊（起草時第 261–266 行）中 Notes 三行所含的主張（拆成：①「SKILL 已建立」②「在 skill list 出現」③「計畫文件可能已過時」④「確認計畫內容是否完整落地」⑤「若是則刪除」⑥「若有殘留事項則拆出新 TODO」⑦「計畫文件路徑」）**固定為 7 單位**；若 `TODO.before.md` 的 Notes 與起草時引述不同（`TITLE_OK` 或快照比對不成立），依重取規則處理，不得改動單位數。
    verification: 全部成立，缺一即 RED。(0) 快照完整性（本機 `core.autocrlf=true`，故命令全文與輸出存檔）：先執行 `[ "$(sed -n 261p TODO.md)" = '- [ ] **[遊戲點擊][Claude] 確認 game-automation-ops-skill 計畫是否完成** <haiku>' ] && echo TITLE_OK`，輸出存檔，不是 `TITLE_OK` 即依下述重取規則；`evidence/TODO.before.md` ＝ O1 開始當下 `sed -n 261,266p TODO.md` 的位元組複本；另存整個 `TODO.md` 為 `evidence/TODO.full.before.md`；`evidence/O1_snapshot_hash.txt` 記下並比對 (i) `git hash-object TODO.md` 等於 `git rev-parse HEAD:TODO.md`；(ii) `sha256sum TODO.md` 等於 `git show HEAD:TODO.md | sha256sum`；(iii) `TODO.full.before.md` 的 sha256 等於 (ii)；(iv) `tr -cd '\r' < TODO.md | wc -c` 為 0；(v) 存下 O1 開始時 `git status --short` 全文、`git rev-parse HEAD`，以及 `sha256sum skills/_inbox/game-automation-ops/* skills/game-sikulix-index/SKILL.md` 的輸出（供 O2 (g) 對照）。**重取規則**：任一項 (i)–(iv) 或 `TITLE_OK` 不成立，且本案 evidence 尚未 commit，就刪除舊 evidence、重取快照、重跑整個 O1 並寫進 Evidence；重取後仍不成立（第二次失敗）即停止本案、詢問使用者，不得放寬標準；若 evidence 已 commit 則不得覆寫，直接停止詢問使用者。(1) 計畫快照：`evidence/plan.snapshot.md` 為 `git show 96f22ae^:plans/game-automation-ops-skill.md` 的輸出，另證明 `_retired` 副本去 CR 後 sha256 與之相同，並貼 `git log --format='%h %ad %s' --date=short --name-status -- plans/game-automation-ops-skill.md` 全文（含 `2db121a` A、`96f22ae` D）。(2) `evidence/O1_plan_claims.md`：S1 每個單位一列「單位編號 → 計畫原文 → 在 SKILL 現況的對應位置（檔案:行號，逐字引用）→ 判定（落地／部分落地／未落地／無法判定）」。判定規則（先於判定寫定）：對應位置須能逐項承載該單位的**全部要素**（例如 bat 資料列要素＝bat 名稱、cd /d、完整路徑、Done echo、特殊欄位；其中 cd /d 與完整路徑若由 SKILL 的「Standard bat pattern」統一承載則算落地，須引該處）才算「落地」；只承載部分要素為「部分落地」並列出缺的要素；找不到為「未落地」；現況無從核對為「無法判定」。必須用 `grep -n` 在 `skills/_inbox/game-automation-ops/` 重新執行取得行號，不得憑記憶或起草時的自述。其中「共用」第三條「Semaphore deadlock：2026-08-08 修復，scheduler 端移除先寫鎖，改由 process tracking 管理」須分別 grep `deadlock`、`先寫鎖`、`process tracking`、`semaphore` 四個詞並貼命中，逐要素判定。表尾報 `units=<n>`，須等於 S1 實測數。(3) `evidence/O1_todo_claims.md`：S2 每個單位一列「單位 → 逐字引用 → 現況證據（命令與輸出、檔案:行號）→ 判定（成立／不成立／已有結論／無法判定）」。必含：②「在 skill list 出現」——貼 `ls ~/.claude/skills/ | grep -c game-automation-ops` 與 `ls skills/_inbox/game-automation-ops/`、`head -5 skills/_inbox/game-automation-ops/SKILL.md`（證明缺 `name`／`description`）、`game-sikulix-index` SKILL.md 中標示 Parked 的原文與行號；⑦「計畫文件路徑」——貼 `ls plans/game-automation-ops-skill.md` 的輸出與 (1) 的 git 歷史；⑤「若是則刪除」——說明計畫檔已不在 `plans/`，不刪 `_retired` 副本（範圍外）。表尾報 `units=<n>`，須等於 S2 實測數。(4) 殘留與現況不一致的 finding：凡 S1 判定為部分落地／未落地／無法判定，或 S2 判定為不成立者，各建一條 finding（`F-1`…，依序編號），每條含：描述、證據指向、disposition（`accept`＝已被既有**未完成**待辦承接，須貼該待辦的行號與標題逐字及其內容中涵蓋此殘留的原句；`defer`＝未被承接，說明原因，不新增 `TODO.md` 項目；`fix`＝僅限「O2 標題行改寫」這一件事，由 F-0 專用）。另建 `F-0`「此待辦的確認工作已完成」disposition＝fix，驅動 O2；建立 F-0 的條件是 (2)(3) 所有單位都已判定且每個判定都有證據，缺任一即不得建立、整項 defer 並說明還缺什麼。(5) `evidence/O1_commit_basis.md`：完成註記所用三個 commit 由命令唯一決定，不得增減：H1＝`git log --reverse --diff-filter=A --format='%h %ad %s' --date=short -- skills/game-automation-ops/SKILL.md` 與 `git log --all --reverse --diff-filter=A --format='%h %ad %s' --date=short -- 'skills/game-automation-ops/*'` 輸出的第一行（起草時為 `ef5575b`），兩條第一行的 7 碼必須相同，不同即停止並詢問使用者；H2＝`git log --format='%h %ad %s' --date=short --diff-filter=D -- plans/game-automation-ops-skill.md` 的輸出（起草時為 `96f22ae`）；H3＝`git log --reverse --format='%h %ad %s' --date=short -- skills/_inbox/game-automation-ops/SKILL.md` 輸出的第一行（起草時為 `2807673`）。每個雜湊用 `git cat-file -t` 確認為 commit，以 `git rev-parse --short=7` 取 7 碼，並以 `git show --stat` 或等價命令證明其意義（建立／刪除／移動）。(6) 全檔掃描：`grep -n 'game-automation-ops' TODO.md` 全部命中行逐一列出並標記「屬於本項目區塊／其他」，「其他」標為「無關」或「佐證」並說明（存 `evidence/O1_other_mentions.md`）。(7) 範圍外發現另列 `evidence/O1_out_of_scope.md`，disposition 一律 `defer`，不列入 O2。須含對下列現況的重新核對：`skills/_inbox/game-automation-ops/SKILL.md` 的分工表引用的 `game-sikulix-skl-deploy` 與 `game-scheduler` 目前是否存在於 `skills/`（起草時前者不存在、後者在 `_inbox`）；以及 SKILL 的 per-game bat 表與 `<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\SKL\*.bat` 現況是否一致（逐檔貼 `Done`／`exit /b`／`pause` 相關行；若 bat 路徑不存在，記為「無法判定」，不阻擋）。(8) `checked` 報 `S1=<n> S2=<n> findings=<m>`：n 必須分別等於固定值 24 與 7；m ＝ F-0（若建立）加 F-1…F-k 的總條數，evidence 須逐條列出全部 finding id，m 必須等於該清單條數。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: O1 中 disposition＝fix 的 finding（F-0）所指的項目，在 `TODO.md` 中其標題行已改為固定範本（`- [x]` 加完成註記）；`TODO.md` 其餘每一個位元組與改前相同；沒有任何其他檔案被改動。F-0 未建立時一個位元組都沒動。
    verification: 以下 8 項全部成立，缺一即 RED。N 指 O1 的 fix finding 數（0 或 1）。**時效說明**：(a)(g) 是寫回當下的一次性證據，輸出於執行當下存檔、事後不可重跑；(c)(d)(e)(f) 以 `evidence/TODO.full.before.md` 為基準對 `TODO.md` 現況比對，commit 前後都可重跑。(a) 原子守門寫回：`[ "$(sha256sum TODO.md | cut -d' ' -f1)" = "<O1_snapshot_hash.txt (ii) 記下的 64 碼>" ] && cp <staging> TODO.md && sha256sum TODO.md`，命令全文與輸出存 `evidence/O2_guard.txt`；守門失敗時不寫回，依 O1 (0) 的重取規則處理；寫回後 `sha256sum TODO.md` 必須等於 `sha256sum <staging>`。(b) 流程合規：修改先在 session scratchpad 的 `todo-staging.md` 完成（由 `TODO.md` 新複製，不得沿用前案內容），全程不對 `TODO.md` 用 Edit／Write；`evidence/O2_process.md` 記下 staging 路徑、複製命令、改前與改後 staging 的 sha256。(c) 只動預定的行：`diff -U0 evidence/TODO.full.before.md TODO.md`（全文存 `evidence/O2_diff.txt`）的 hunk 恰 N 個，形式 `@@ -261 +261 @@`（舊新側各單一行，行號等於快照標題行行號），`+` 行與 `-` 行（不含標頭）各 N；Notes 行、空白行不得出現在任何 hunk 內。(d) 其餘逐字不動：`cmp <(sed '261d' evidence/TODO.full.before.md) <(sed '261d' TODO.md) && echo IDENTICAL`（bash 內執行，命令全文）並把含 `IDENTICAL` 的整行存 `evidence/O2_unchanged.txt`；另記改前改後總行數（必須相同）與位元組數。(e) 固定標題行範本。原標題行（逐字）`- [ ] **[遊戲點擊][Claude] 確認 game-automation-ops-skill 計畫是否完成** <haiku>`；新標題行必須逐字等於下列固定字串，其中 `DATE`、`H1`、`H2`、`H3` 是唯四可變處，其餘全是字面：`- [x] **[遊戲點擊][Claude] 確認 game-automation-ops-skill 計畫是否完成**（已確認 DATE：SKILL 建立於 commit H1、計畫檔移出 plans/ 於 commit H2、SKILL 因 frontmatter 損壞停放於 commit H3；計畫內容落地情況與殘留項目見 plans/todo-game-automation-ops-skill-plan-check；下列 Notes 為 2026-08 撰寫時的歷史描述） <haiku>`。`DATE` 取自寫回當下 `date +%F` 的輸出（命令與輸出存 `evidence/O2_format.md`），且新標題行中的 DATE 逐字等於該輸出；H1／H2／H3 必須逐一等於 `evidence/O1_commit_basis.md` 的 7 碼雜湊。判定方法（機械）：以 `sed -E 's/已確認 [0-9]{4}-[0-9]{2}-[0-9]{2}：SKILL 建立於 commit [0-9a-f]{7}、計畫檔移出 plans\/ 於 commit [0-9a-f]{7}、SKILL 因 frontmatter 損壞停放於 commit [0-9a-f]{7}；/已確認 DATE：SKILL 建立於 commit H1、計畫檔移出 plans\/ 於 commit H2、SKILL 因 frontmatter 損壞停放於 commit H3；/'` 正規化後與固定字串逐字相等（`[ "$norm" = "<固定字串>" ]`，命令與結果存 `O2_format.md`），並以 `grep -o` 抽出三個雜湊與 `O1_commit_basis.md` 逐一比對。計數：`grep -c '^- \[x\] ' TODO.md` 等於改前實測值加 N、`grep -c '^- \[ \] ' TODO.md` 等於改前實測值減 N（改前以 `TODO.full.before.md` 同命令實測為準，起草時為 22 與 74）。Contract-only commit 不得出現在 H1–H3。(f) 換行與編碼（位元組級）：`tr -cd '\r' < TODO.md | wc -c` 為 0；`head -c 3 TODO.md | od -An -tx1` 不是 `ef bb bf`；`tail -c 1 TODO.md | od -An -c` 仍為 `\n`；改前改後 `wc -c` 之差等於被改標題行（含行尾換行）新舊 `wc -c` 之差；中文用 Write 工具寫 staging 的新文字，或用 PowerShell 工具寫 UTF-8 無 BOM，不從 Bash 呼叫 powershell.exe 輸出中文；存 `evidence/O2_eol.txt`。(g) 沒有其他檔案被改（一次性證據，於 O2 完成後、且在任何 `TODO.md` 或 evidence 的 commit 之前執行並存 `evidence/O2_status.txt`）：(i) 重跑 O1 (0)(v) 的 `sha256sum skills/_inbox/game-automation-ops/* skills/game-sikulix-index/SKILL.md`，與 O1 存下的輸出完全相同；有差異須逐檔貼 mtime、`git log -1 --format='%h %ad %s' -- <檔>`、`git diff --stat -- <檔>`，證明非本案造成，並說明是否影響 O1 任何判定，影響則依重取規則重做；(ii) O1 (0)(v) 的 `git status --short` 與 O2 完成後的 `git status --short`，各自先排除路徑在 `plans/todo-game-automation-ops-skill-plan-check/` 之下的行，剩餘差集只能是 ` M TODO.md`（N＝1 時）或空（N＝0 時）；他人 session 並行新增的異動若出現在差集內，須逐項貼 mtime、`git diff --stat` 或 `git log -1`、與本案無關的說明，不得只憑自述；(iii) `git diff --cached --name-only` 不得含 `TODO.md` 與本案目錄下任何路徑（他人已暫存者列出但不算 RED）；(iv) `git diff --name-only` 與 `git ls-files --others --exclude-standard` 中，屬本案（`TODO.md` 與本案目錄）以外且為本案造成者，數量為 0（判定同 (ii)）。(h) N＝0 時 `TODO.md` 必須完全沒變（`sha256sum` 等於 O1 快照、`diff evidence/TODO.full.before.md TODO.md` 無輸出），O2 結果記為「無須修改（N＝0）」，由 O1 的 defer 紀錄承接，不得以放寬標準把項目改為 fix。

completion: all outcomes GREEN

## Evidence        ← 執行中／後才填

> 所有證據檔位於 `plans/todo-game-automation-ops-skill-plan-check/evidence/`。執行日：2026-10-15。

### O1（audit）— 結論：scope 逐項核對完畢，checked == scope total

checked: S1=24 S2=7 findings=5
enumeration: O1_plan_claims.md、O1_todo_claims.md、O1_findings.md（U15 的 semaphore 命中補列於 evidence/O1_semaphore_hits.txt）

- S1 計畫單位：24 單位（`O1_plan_claims.md` 表尾 units=24）。22 項落地、U15 部分落地、U24 未落地。
- S2 TODO 主張：7 單位（`O1_todo_claims.md` units=7）。T2、T7 不成立，其餘成立。
- 快照與基準：`O1_title_check.txt`（TITLE_OK）、`O1_snapshot_hash.txt`、`TODO.before.md`、`TODO.full.before.md`、`plan.snapshot.md`、`plan_history.txt`、`O1_commit_basis.md`（H1 ef5575b／H2 96f22ae／H3 2807673）。
- 範圍外觀察：`O1_other_mentions.md`、`O1_out_of_scope.md`（OOS-1/2/3，未處置、僅記錄）。
- findings 共 m=5（`O1_findings.md`）：

| id | disposition | 承接 |
|---|---|---|
| F-0 | fix | O2 改 `TODO.md` 標題行 |
| F-1 U15 Semaphore deadlock 部分落地 | defer | 無既有待辦承接；不新增待辦，於 `/project-run` 回報中交使用者裁示 |
| F-2 U24 目標路徑 `~/.claude/skills/game-automation-ops/` 不存在 | accept | `TODO.md:617/619/622` 既有待辦 |
| F-3 T2「在 skill list 出現」現況為否 | accept | `TODO.md:621` 既有待辦 |
| F-4 T7 計畫檔路徑過時 | defer | 完成註記改指向本案目錄 |

### O2（fix，N=1）

| 項 | 證據檔 | 結果 |
|---|---|---|
| (a) 原子守門寫回 | `O2_guard.txt` | 守門通過、exit=0；寫回後 sha256 `be555180…fdf53` 等於 staging |
| (b) 流程合規 | `O2_process.md` | staging 為由 `TODO.md` 新複製；`TODO.md` 全程未用 Edit／Write |
| (c) 只動預定行 | `O2_diff.txt` | 1 個 hunk `@@ -261 +261 @@`，`+` 1 行、`-` 1 行（標頭除外，以檔尾 recount 段為準）；檔中段 `minus=0` 是初次計數的 grep 樣式 `^-[^-]` 把舊行 `-- [ ] **…`（diff 前綴 `-` 接原行 `- [ ]`）排除所致的計數錯誤，已於同檔 recount 段更正 |
| (d) 其餘逐字不動 | `O2_unchanged.txt` | `IDENTICAL`；802 行→802 行；79783→80086 位元組 |
| (e) 固定範本 | `O2_format.md` | `NORM_EQUALS_FIXED`；DATE=2026-10-15=`date +%F`；H1/H2/H3 與 `O1_commit_basis.md` 相符；`[x]` 22→23、`[ ]` 74→73 |
| (f) 換行編碼 | `O2_eol.txt` | CR=0；開頭非 `ef bb bf`（`23 20 e5`）；結尾 `\n`；標題行位元組差 303 = 檔案位元組差 303 |
| (g) 無其他檔案被改 | `O2_status.txt` | skills 5 檔 sha256 與 O1 相同；排除本案目錄後 `git status --short` 差集僅 ` M TODO.md`；`git diff --cached --name-only` 不含 `TODO.md` 與本案路徑（僅他人暫存的一個 gf2 plan 檔） |
| (h) N=0 條款 | — | N=1，本項不適用 |

### 殘留項處置摘要
F-1、F-4 為 defer；F-2、F-3 為 accept；結論不是「計畫完全落地」，而是「計畫內容除 U15 部分、U24 外皆已落地於停放中的 SKILL」。
