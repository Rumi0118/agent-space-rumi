# todo-repeatable-empty-stale（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/todo-repeatable-empty-stale`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/todo-repeatable-empty-stale/`（22 個文字檔）。
- 個資已換成佔位符。

---

# todo-repeatable-empty-stale

## Background（僅供閱讀脈絡，非 Contract 義務段落，不受 doctrine #7 凍結）

使用者下達 `/project-run 再選一個有把握的項目處理`（第三次）。承接 `plans/todo-dropbox-bridge-stale-items`（把兩條過時待辦標為完成，commit `defb767`、其後一筆內容＋evidence commit）的做法，本案處理 `TODO.md` 裡另一條疑似過時的待辦：`[maintenance][Claude] project 的 repeatable 分類目前沒有成員`。選這項的理由：事實來源是現況目錄、`TAXONOMY.md`、`TAXONOMY.rules.json`、git 歷史與既有計畫紀錄，可離線逐句核對；只動 `TODO.md` 一個標題行，不碰 `project/`、`TAXONOMY.*` 或任何其他檔案。

**起草時已核對的事實（O1 要重新獨立核對，不採信此處自述）**：
- `TODO.md` 起草時共 802 行、79,338 bytes、LF（`git ls-files --eol`：`i/lf w/lf`，CR=0）、`git status --short -- TODO.md` 無輸出（工作樹與 HEAD 相同）、檔尾 `\n`；`- [x]` 20 條、`- [ ]` 76 條。
- 該項目區塊在第 677–681 行，第 682 行是空白行；快照範圍＝第 677–682 行共 6 行（`sed -n 677,682p TODO.md | wc -c` 為 617）。標題行逐字為 `- [ ] **[maintenance][Claude] project 的 repeatable 分類目前沒有成員** <haiku>`；後接 `  Notes:`，再 3 行內文（第 679–681 行）。第 683 行是下一個不相關的項目。
- 項目內容的主張：「2026-08-27 建立 project 三分類後，12 份內容全部落在 longterm（9）與 onetime（3），repeatable 是空的」；「這 12 份沒有一份符合（repeatable 的定義），我沒有硬塞」；「要確認的是：這個分類是否真的需要存在，還是三分法其實兩格就夠」，並列出若要保留的想法。
- 起草時觀察到的現況：`ls project` 只有 `one-shot` 與 `repeatable`；`project/repeatable/` 有 6 個領域（`asset-maintain`、`entertainment`、`finance`、`game-automation`、`home-assistant`、`home-life`）、21 個主題目錄；`TAXONOMY.rules.json` R6 的 `allowed` 為 `["one-shot", "repeatable"]`；`TAXONOMY.md` 第 18 行定義 `project/repeatable/<domain>/<topic>/` 為「持續存在或反覆執行的項目（含原本區分的『長期』與『可重複』兩種語意，2026-09-08 合併）」；commit `ad1364e`（2026-09-08，「taxonomy: project-bucket-restructure Checkpoint C」）把 `TAXONOMY.md` 改為兩桶；`plans/project-bucket-restructure/project-bucket-restructure.md` 開頭記載使用者 2026-09-08 已確認領域分類。`llm-wiki/wiki/index.md` 對 `repeatable`／`longterm`／`bucket` 無命中（wiki 沒有這個決策頁）。
- 起草時順帶看到：`TAXONOMY.md` 第 54 行寫「目前已有五個領域」，卻列了六個領域名稱，並接著寫「確認現有六個都不合適」。這與本項目無關，O1 要重新核對，記入範圍外清單，disposition 填 `defer`，本案不修。
- `TODO.md` 已有「已完成但保留勾選」的慣例（18 條起，現 20 條 `- [x]`）。本案沿用上一案的做法：保留 `<haiku>` 標記、Notes 逐字不動（見 O2 (e)），理由是 Contract 要求其餘位元組全部不動，Notes 視為歷史紀錄。

**「已解決」的判準（本案選定，理由）**：TODO 項目的目的是追蹤一個待確認的狀況；只要該主張所描述的狀況或待確認的問題，在現況檔案中已不存在或已有明確結論，就算已解決。因此：(1)「repeatable 是空的」以現況 `project/repeatable/` 底下有主題目錄且各含檔案為已解決；(2)「三分類」「longterm／onetime」這類描述 2026-08 結構的陳述，以現況 `project/` 已不存在該結構為已解決（被取代）；(3)「是否真的需要存在」這個問題，以 `TAXONOMY.md`／`TAXONOMY.rules.json`／計畫紀錄中已有明確結論為已解決。每一項都必須貼出現況原文與行號，不是只說「已解決」。

**與 `todo-management` skill 的取捨**：該 skill 對 `local-folder` 型寫法是「用 Write 工具寫入 TODO.md」，同時 Staging 段又規定「絕不對 TODO.md 直接 Read/Write/Edit」。本案採「session scratchpad 的 `todo-staging.md` 修改 → 以 `cp` 寫回」，不採 skill 中「Write 工具直接寫 TODO.md」那一路。

**project/ 治理判斷（`project-run` 步驟 0.5）**：單一檔案的待辦維護，有明確終點；不新建 `project/` 目錄，Contract 放 `plans/todo-repeatable-empty-stale/`（與前案相同）。

**修法設計**：
1. O1：快照該項目區塊原文與整個 `TODO.md`；逐行列出每一個事實主張，對照現況檔案與 git 歷史判定。只有「全部主張已解決」才建立一條 disposition＝fix 的 finding；否則整項 defer。
2. O2：對有 fix finding 的項目，依 staging＋`cp` 流程把標題行改為固定範本。其餘位元組不動。
3. 不改 `project/`、`TAXONOMY.md`、`TAXONOMY.rules.json`、其他計畫；不改其他任何 `TODO.md` 項目。

**範圍外、本 Contract 不處理**：`TODO.md` 其他疑似過時項目；`TAXONOMY.md` 第 54 行的「五個領域」字樣；任何 `skills/` 或 `project/` 檔案。執行中若在這些位置發現問題，記入範圍外清單，disposition 填 `defer`。

**執行順序與 commit**：本 Contract 先**單獨 commit**（pathspec 只含本 `.md`；先看 `git diff --cached --name-only`，避免撈到共用 index 內其他 session 的東西），之後才 commit 觸碰 `TODO.md` 的內容（I-1-1(b)）。使用者已明確指示 commit 只是備份、做完直接做、不要再問；因此兩個 commit 都由我在 QA 核准後直接執行，一律用 pathspec，不 push。

## Contract        ← 執行前寫定，之後不得修改

objective: 讓 `TODO.md` 中待辦項目「project 的 repeatable 分類目前沒有成員」，若經重新核對確認其全部主張已在現況解決，被標為完成並註明完成依據 commit；其餘每一個位元組與改前相同；若不合格則保持原樣並留下 defer 紀錄；且不改動任何其他檔案。

inherits: `todo-management` skill 的 staging 規則（修改在 session scratchpad 的 `todo-staging.md` 完成，不對 `TODO.md` 直接 Edit／Write；採「staging＋`cp` 寫回」，不採該 skill local-folder 段落的「Write 工具寫入」）；同 repo `TODO.md` 的 `- [x]` 完成慣例（保留 `<haiku>`、Notes 不動，與 `plans/todo-dropbox-bridge-stale-items` 相同）

targets:
  - TODO.md
  - plans/todo-repeatable-empty-stale/**

outcomes:
  - id: O1
    kind: audit
    statement: `TODO.md` 中該項目區塊的每一個事實主張，都已對照現況檔案與 git 歷史核對並分類；該項目有「全部已解決（進 O2）」或「defer」的判定與 finding。
    scope: 範圍＝O1 開始時存下的區塊原文快照 `evidence/TODO.before.md` 的全部行（含空白行；起草時為第 677–682 行共 6 行，以快照 `wc -l` 實測為準）。事實來源共 4 項（計數規則）：(1) `project/` 現況目錄（`ls project`、`find project/repeatable -mindepth 1 -maxdepth 1 -type d`、`find project/repeatable -mindepth 2 -maxdepth 2 -type d`，以及每個主題目錄內的檔案數）合算 1 項；(2) `TAXONOMY.md` 與 `TAXONOMY.rules.json` 現況合算 1 項；(3) git 歷史中決定完成依據的 commit（見 verification (4) 的選取規則）合算 1 項；(4) `plans/project-bucket-restructure/project-bucket-restructure.md` 現況 1 項。
    verification: 全部成立，缺一即 RED。(0) 快照完整性（本機 `core.autocrlf=true`，故比對來源要明寫，且以下命令的輸出全文存檔）：先執行 `[ "$(sed -n 677p TODO.md)" = '- [ ] **[maintenance][Claude] project 的 repeatable 分類目前沒有成員** <haiku>' ] && echo TITLE_OK`，輸出存檔，不是 `TITLE_OK` 即停止並依下述重取規則處理；`evidence/TODO.before.md` 是 O1 開始當下 `TODO.md` 第 677 行至第 682 行的原始位元組複本（`sed -n 677,682p TODO.md`）；另存整個 `TODO.md` 為 `evidence/TODO.full.before.md`；`evidence/O1_snapshot_hash.txt` 記下並比對：(i) `git hash-object TODO.md` 等於 `git rev-parse HEAD:TODO.md`；(ii) `sha256sum TODO.md` 等於 `git show HEAD:TODO.md | sha256sum`；(iii) `TODO.full.before.md` 的 `sha256sum` 等於 (ii) 的值；(iv) `tr -cd '\r' < TODO.md | wc -c` 為 0；(v) 同時存下 O1 開始時 `git status --short` 全文，以及 `sha256sum TAXONOMY.md TAXONOMY.rules.json plans/project-bucket-restructure/project-bucket-restructure.md` 的輸出，供 O2 (g) 對照。**重取規則（有終止條件）**：任一項 (i)–(iv) 或 `TITLE_OK` 不成立，代表工作樹有別人的未 commit 改動或行號已移動；只要本案 evidence 尚未 commit，就刪除舊 evidence、重新取得快照並重跑整個 O1，並把這件事寫進 Evidence；**重取後仍不成立（第二次失敗）即停止本案、詢問使用者**，並以一條 finding 記錄原因，不得沿用舊快照、不得放寬標準；若 evidence 已經 commit，則不得覆寫，直接停止詢問使用者。(1) `evidence/O1_claims_audit.md` 對快照每一行有一列「行號 → 內容性質（標題／Notes 標頭／事實主張／問題／空白）→ 若為事實主張或待確認問題，逐字引用並判定 已解決／仍成立／無法判定 → 對照的來源與行號」，每一條快照行至少一列（同一行含多個主張時可拆成子列，須在表尾報「快照行數」與「列數」兩個數字，列數不得少於快照行數）。判定規則（先於判定寫定）：該主張所描述的狀況或待確認的問題在現況中**已不存在或已有明確結論**才算「已解決」，必須貼出現況檔案中對應位置的原文與行號；仍存在者「仍成立」；現況無從核對者「無法判定」。標題行與 Notes 標頭、空白行不算事實主張，但須標明。(2) 必含的主張核對（各自至少一列，且不得因起草時的觀察就採信，必須現在對現況重新執行命令）：(a)「repeatable 分類目前沒有成員／repeatable 是空的」——貼出 `find project/repeatable -mindepth 1 -maxdepth 1 -type d` 的領域清單與個數、`find project/repeatable -mindepth 2 -maxdepth 2 -type d` 的主題清單與個數，並對每個主題目錄貼出 `find <主題目錄> -type f | wc -l`，只要至少一個主題的檔案數 ≥1，即足以推翻「repeatable 是空的」；檔案數為 0 的主題逐一另記為觀察，不影響判定；(b)「三分類」「longterm（9）與 onetime（3）」——貼出 `ls project` 與 `ls -d project/longterm project/onetime 2>&1` 的輸出，並貼 `TAXONOMY.rules.json` R6 的 `allowed` 原文與行號；(c)「這 12 份沒有一份符合 repeatable 的定義」——貼出 `TAXONOMY.md` 現況對 `repeatable` 的定義原文與行號（起草時第 18 行），說明該定義已含「長期」語意（2026-09-08 合併）；(d)「這個分類是否真的需要存在，還是兩格就夠」——貼出已有結論的出處：`TAXONOMY.md` 的兩桶表格、`TAXONOMY.rules.json` R6／R9 作為最終結論出處；另貼 `plans/project-bucket-restructure/project-bucket-restructure.md` 中記載使用者確認領域分類的原文與行號（起草時為第 8 行附近「領域分類（使用者 2026-09-08 已確認）」），以及該計畫 objective／第 4 行載明的 one-shot／repeatable 兩桶目標與其 Checkpoint C 的執行結果原文與行號；不得宣稱使用者確認了「兩桶」本身，只能照原文陳述（確認的是領域分類）。並說明結論是什麼（保留 `repeatable`，與 `one-shot` 共兩桶）；(e) 「若要保留，可以想想有哪些既有內容其實屬於它」——這是選項不是主張，標明為選項，並貼出現況已落地的領域／主題清單作為對照。(3) 閘門（可判定條款）：該項目內**任一**主張為「仍成立」或「無法判定」，該項目整項 disposition＝defer，不進 O2，並說明還缺什麼；**全部**事實主張與待確認問題皆「已解決」，則建立一條 finding（id `F-1`，內容「此待辦已過時」，disposition＝fix），O2 以它為驅動。(4) 完成依據 commit 集合由本 outcome 決定，存 `evidence/O1_commit_basis.md`。選取規則（集合固定為下列三類各取一個 commit，由命令唯一決定，不得增減，不留裁量）：甲、`project/repeatable/` 第一次出現檔案的 commit：`git log --reverse --diff-filter=A --format='%h %ad %s' --date=short -- 'project/repeatable/*/*/*'` 輸出的**第一行**（git pathspec 的 `*` 會跨 `/`，故此命令取到的是 repeatable 底下任何深度的第一個新增檔，起草時為 `2a24af6`，2026-09-02，屬舊平面結構時期；仍列入，因其意義是「repeatable 第一次非空」，不得改取其他行），以 `git show --stat <hash>` 證明；乙、把 `TAXONOMY.md` 改為 one-shot／repeatable 兩桶的 commit（起草時為 `ad1364e`），以 `git log -S'"one-shot"' --reverse --format='%h %ad %s' --date=short -- TAXONOMY.rules.json` 輸出的第一行取得，並用 `git show <hash> -- TAXONOMY.md` 貼出對應 hunk；丙、讓 `project/longterm/`、`project/onetime/` 不再存在、內容併入 `repeatable/<domain>/<topic>` 與 `one-shot` 的 commit：`git log --reverse --format='%h %ad %s' --date=short -M --name-status -- project/longterm/.gitkeep project/onetime/.gitkeep` 輸出中**狀態為 `D` 的那個 commit**（起草時為 `88a313b`，2026-09-08，Checkpoint A；`A` 的那個是 2026-08-27 建立，不列），以 `git show --stat -M <hash>` 證明。若兩類或三類落在同一個 commit 則合併只列一個；上述三類以外的任何 commit 一律不列，不需也不得另行判斷其是否「使主張得以解決」。每個完成依據雜湊都用 `git cat-file -t <hash>` 確認為 commit；雜湊一律以 `git rev-parse --short=7 <hash>` 取 7 碼，並依 `git log --reverse` 的先後（由舊到新）排列，同日 commit 以該輸出順序為準。另須用 `git log -1 --format=%ad --date=short <乙的雜湊>` 的輸出證明「2026-09-08」這個日期與乙相同（完成註記會寫出此日期）。(5) `enumeration` 是 `evidence/O1_claims_audit.md`；evidence 的 `checked` 報 `lines=<快照行數>`、`sources=4`，兩個數都必須與實測相符。(6) 全檔掃描：`grep -n -i -E 'repeatable|longterm|onetime|三分類|三分法' TODO.md` 的**全部**命中行逐一列出並標記「屬於本項目區塊（第 677–681 行）／其他」，「其他」每一行標為「無關」或「佐證」（例如某項目的 Notes 引用 `project/repeatable/...` 路徑作為既有主題的佐證）並說明，或建立 finding；存 `evidence/O1_other_mentions.md`。(7) 範圍外發現另列 `evidence/O1_out_of_scope.md`，disposition 一律 `defer`，不列入 O2；須含對 `TAXONOMY.md` 第 54 行「五個領域」字樣的重新核對結果（貼出該行原文與實際列出的領域個數）。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: O1 中 disposition＝fix 的 finding 所指的項目，在 `TODO.md` 中其標題行已改為固定範本（`- [x]` 加完成註記）；`TODO.md` 其餘每一個位元組與改前相同；沒有任何其他檔案被改動。disposition＝defer 時一個位元組都沒動。
    verification: 以下 8 項全部成立，缺一即 RED。N 指 O1 的 fix finding 數（0 或 1）。**時效說明**：(a)(g) 是寫回當下的一次性證據，輸出於執行當下存檔、事後不可重跑，第三方只核對存檔內容；(c)(d)(e)(f) 以 `evidence/TODO.full.before.md` 為基準、對 `TODO.md` 現況比對，在 commit 前後都可重跑。(a) 原子守門寫回：寫回與守門合成**同一條**命令，先比後寫：`[ "$(sha256sum TODO.md | cut -d' ' -f1)" = "<O1_snapshot_hash.txt (ii) 記下的 sha256sum 那 64 碼>" ] && cp <staging> TODO.md && sha256sum TODO.md`；命令全文與輸出存 `evidence/O2_guard.txt`。守門失敗（不相等）時不寫回，依 O1 (0) 的重取規則處理（有終止條件）。寫回後立即再算的 `sha256sum TODO.md` 必須等於 `sha256sum <staging>`。(b) 流程合規：修改先在 session scratchpad 的 `todo-staging.md` 完成（由 `TODO.md` 複製而來，不得沿用上一案留下的內容），全程不對 `TODO.md` 使用 Edit／Write 工具；`evidence/O2_process.md` 記下 staging 檔路徑、複製進 staging 的命令、改前與改後 staging 的 `sha256sum`。(c) 只動預定的行：`diff -U0 evidence/TODO.full.before.md TODO.md`（輸出全文存 `evidence/O2_diff.txt`）的 hunk 個數恰為 N，hunk 形式為 `@@ -677 +677 @@`（舊側與新側各為單一行，行號相同），且 L 必須是快照標題行行號（起草時為 677）；`+` 行數與 `-` 行數（不含 `---`／`+++` 標頭）各等於 N。Notes 行、空白行一律不得出現在任何 hunk 內（沒有例外條款）。(d) 其餘逐字不動：執行 `cmp <(sed '677d' evidence/TODO.full.before.md) <(sed '677d' TODO.md) && echo IDENTICAL`（需在 bash 內執行，用到 process substitution；實際命令全文）並把含 `IDENTICAL` 的整行輸出存 `evidence/O2_unchanged.txt`；另記改前改後總行數（必須相同）與位元組數。(e) 固定標題行範本。原標題行為（逐字）`- [ ] **[maintenance][Claude] project 的 repeatable 分類目前沒有成員** <haiku>`；新標題行必須逐字等於下列固定字串，其中 `DATE` 與 `HASHLIST` 是唯二的可變處，`<haiku>` 與其餘全是字面：`- [x] **[maintenance][Claude] project 的 repeatable 分類目前沒有成員**（已完成 DATE：commit HASHLIST；project 分類已於 2026-09-08 重整為 one-shot／repeatable 兩桶且 repeatable 已有成員；下列 Notes 為 2026-08 撰寫時的歷史描述） <haiku>`。`DATE` 取自寫回當下 `date +%F` 的輸出（命令與輸出存 `evidence/O2_format.md`），形式 `YYYY-MM-DD`，且新標題行中的 `DATE` 必須逐字等於 `O2_format.md` 內存下的 `date +%F` 輸出；`HASHLIST` 是 `evidence/O1_commit_basis.md` 標為完成依據的 7 碼雜湊，依該檔排列順序以全形頓號 `、` 連接，集合與順序都必須與該檔完全相同（逐一比對，不多不少），Contract-only commit 不得出現。判定方法（機械）：取新標題行，以 `sed -E 's/已完成 [0-9]{4}-[0-9]{2}-[0-9]{2}：commit [0-9a-f]{7}(、[0-9a-f]{7})*；/已完成 DATE：commit HASHLIST；/'` 正規化後，必須與上列固定字串逐字相等（`[ "$norm" = "<固定字串>" ]`，命令與結果存 `evidence/O2_format.md`）；另用 `HASHLIST` 抽出的雜湊集合與 `O1_commit_basis.md` 逐一比對。計數：`grep -c '^- \[x\] ' TODO.md` 必須等於改前實測值加 N、`grep -c '^- \[ \] ' TODO.md` 必須等於改前實測值減 N（改前數字以 `TODO.full.before.md` 以同一組命令實測為準，起草時為 20 與 76）。(f) 換行與編碼（位元組級，禁止用 grep 檢查 CR）：`tr -cd '\r' < TODO.md | wc -c` 為 0；`head -c 3 TODO.md | od -An -tx1` 不是 `ef bb bf`；`tail -c 1 TODO.md | od -An -c` 仍為 `\n`；改前改後 `wc -c` 之差，等於被改標題行（含行尾換行）新 `wc -c` 減舊 `wc -c`；中文以 UTF-8 寫出，用 Write 工具寫 staging 的新文字、或用 PowerShell 工具寫 UTF-8 無 BOM，不從 Bash 呼叫 powershell.exe 輸出中文；存 `evidence/O2_eol.txt`。(g) 沒有其他檔案被改（一次性證據，於 O2 完成後、且**在任何 `TODO.md` 或 evidence 的 commit 之前**執行並存檔 `evidence/O2_status.txt`）：(i) 重跑 `sha256sum TAXONOMY.md TAXONOMY.rules.json plans/project-bucket-restructure/project-bucket-restructure.md`，輸出與 O1 (0)(v) 存下的改前輸出完全相同；若有差異（這三個是熱檔，他人可能並行修改），須逐檔貼出：該檔 mtime、`git log -1 --format='%h %ad %s' -- <該檔>`、`git diff --stat -- <該檔>`，證明非本案造成且本案未對該檔下過任何寫入命令，並說明該差異是否影響 O1 任何「已解決」判定；若影響，依 O1 (0) 的重取規則重做（evidence 尚未 commit 時），不得放寬標準；若不影響，差異記為他人並行變動、不算 RED；(ii) 取 O1 (0)(v) 的 `git status --short` 與 O2 完成後的 `git status --short`，兩者**先各自排除路徑在 `plans/todo-repeatable-empty-stale/` 之下的行**，剩餘部分的差集只能是 ` M TODO.md`（N≥1 時）或空（N＝0 時）；他人 session 在這段時間內新增的異動若出現在差集內，須對每一項逐一貼出：該檔 mtime、`git diff --stat -- <該檔>` 的輸出（已被 commit 的改貼 `git log -1 --format='%h %ad %s' -- <該檔>`）、以及內容與本案無關的說明，並說明本案未對該檔下過任何寫入命令，不得只憑自述；(iii) `git diff --cached --name-only` 不得含 `TODO.md` 與 `plans/todo-repeatable-empty-stale/` 下的任何路徑（他人已暫存的檔案不在此限，須列出但不算 RED）；(iv) 以 `git diff --name-only` 與 `git ls-files --others --exclude-standard` 列出的檔案中，屬於本案（`TODO.md` 與 `plans/todo-repeatable-empty-stale/`）以外、且為本案造成者，數量為 0（判定同 (ii)）。(h) N 的情形：N＝1 時上述各項照做；N＝0 時 `TODO.md` 必須完全沒變（`sha256sum` 等於 O1 快照、`diff evidence/TODO.full.before.md TODO.md` 無輸出），(a)(c)(e)(f) 以「未寫入、無差異」的實測輸出作為證據，O2 的結果記為「無須修改（N＝0）」，由 O1 的 defer 紀錄承接；此情形下不得以放寬標準把項目改為 fix。

completion: all outcomes GREEN

## Evidence        ← 執行中／後才填
**O1 audit（2026-10-15 完成，詳 `evidence/O1_*`）**：
- 快照 (0)：`TITLE_OK`、(i)–(iv) 皆成立（見 `O1_snapshot_hash.txt`，HEAD `459580a`，sha256 `df83dc37…d286`，CR=0）；未發生重取。
- `O1_claims_audit.md`：快照 6 行，列數與來源數見該檔表尾；(a)–(e) 已逐項對現況重跑命令；全部主張「已解決」→ F-1（此待辦已過時，disposition＝fix）。
- `O1_commit_basis.md`：完成依據 HASHLIST ＝ `2a24af6、88a313b、ad1364e`（甲／丙／乙，三類無重疊）；乙日期 2026-09-08。
- `O1_other_mentions.md`：全檔掃描命中行已逐一標記；`O1_out_of_scope.md`：OOS-1（`TAXONOMY.md` 第 54 行「五個領域」實列六個），disposition＝defer，未修。

**O2 fix（2026-10-15 執行，N＝1，詳 `evidence/O2_*`）**：
- (a) `O2_guard.txt`：守門命令（sha256 等於 O1 快照）通過後 `cp`，寫回後 `sha256sum TODO.md` ＝ `0d7f11d9…016d` ＝ staging。
- (b) `O2_process.md`：staging 為由 TODO.md 新複製；改前 sha256 `df83dc37…`、改後 `0d7f11d9…`；TODO.md 未經 Edit／Write。
- (c) `O2_diff.txt`：唯一 hunk `@@ -677 +677 @@`，`+`1 行、`-`1 行。
- (d) `O2_unchanged.txt`：`IDENTICAL`；行數 802→802；位元組 79338→79553。
- (e) `O2_format.md`：DATE ＝ `2026-10-15`；正規化後逐字等於固定範本（`NORM_EQUALS_FIXED`）；HASHLIST 與 `O1_commit_basis.md` 相同；`- [x]` 20→21、`- [ ]` 76→75。
- (f) `O2_eol.txt`：CR＝0、無 BOM、檔尾 `\n`、檔案位元組差 215 ＝ 標題行新舊位元組差 215。
- (g) `O2_status.txt`：三個熱檔 sha256 與 O1 相同；status 差集新增只有 ` M TODO.md`；無暫存；於任何 commit 之前執行（HEAD `b45dba2`）。
- 尚未 commit TODO.md 與 evidence；待 QA 執行後審核核准後依 I-1 順序 commit。
