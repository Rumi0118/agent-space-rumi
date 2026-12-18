# todo-dropbox-bridge-stale-items（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/todo-dropbox-bridge-stale-items`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/todo-dropbox-bridge-stale-items/`（16 個文字檔）。
- 個資已換成佔位符。

---

# todo-dropbox-bridge-stale-items

## Background（僅供閱讀脈絡，非 Contract 義務段落，不受 doctrine #7 凍結）

使用者下達 `/project-run 再選一個有把握的項目處理`。承接前兩案 `plans/dropbox-game-bridge-readme-align`（README 對齊，內容 commit `756e092`；計畫 commit `0f69b82`）與 `plans/dropbox-game-bridge-changelog-align`（CHANGELOG 補 v1.3.1，內容 commit `15618ed`；計畫 commit `90897fa`）；兩案的範圍外發現（README 案 OS-3、CHANGELOG 案 OS-1／OS-2）都指出 `TODO.md` 有兩條待辦已過時。選這項的理由：事實來源是現況檔案與 git 歷史，可離線逐句核對；只動 `TODO.md` 兩個項目的標題行，不碰腳本、排程、README、CHANGELOG。

**起草時已核對的事實（O1 要重新獨立核對，不採信此處自述）**：
- `TODO.md` 共 802 行、78,959 bytes、LF（`git ls-files --eol`：`i/lf w/lf`，CR=0、無 BOM、檔尾 `\n`）、工作樹與 HEAD 相同（`git hash-object` 與 `git rev-parse HEAD:TODO.md` 皆 `d866ba68…`；`sha256sum` 為 `04db665f…`）。
- 兩個項目區塊：第 247–253 行 `[遊戲點擊][Claude] dropbox-game-bridge README.md 對齊現況`；第 255–259 行 `[遊戲點擊][Claude] dropbox-game-bridge CHANGELOG.md 補 v1.3.0`；各自後接一個空白行（第 254、260 行）。標題行形如 `- [ ] **…** <haiku>`。第 242 行 `[遊戲點擊][Human] 手動刪除 D:\DropboxRealSync` 是另一件事，不碰。
- 這兩個 TODO 項目是 `2db121a`（2026-08-23）新增的；該 commit 同時把 v1.3.0 條目寫進 CHANGELOG、並動過 README。所以 CHANGELOG 項目所列「降頻 2→10」「DropboxRealSync 廢棄」在前兩案之前就已寫入 v1.3.0；只有「`$dst` 改 `R:\CloudData`」是前案 `15618ed` 寫進 **v1.3.1**。README 的四個過時處由 `756e092` 對齊。這些是起草時的觀察，O1 必須重新核對。
- README 項目列了 4 個過時處（功能段 line 4–7、pull-scripts 程式碼區塊 line 32–38、使用方法 line 111「每 2 分鐘」、使用限制 line 125 提 DropboxRealSync）與一句「腳本本體已正確，文件未同步」；CHANGELOG 項目列了 3 個缺漏並寫「磁碟上最新條目仍是 v1.2.0」。
- `TODO.md` 已有「已完成但保留勾選」的慣例：18 條 `- [x]`、78 條 `- [ ]`。commit `2822420` 的做法是把標題改成 `- [x] **…**（…commit `…`…）`、拿掉 `<sonnet>` 標記並改寫 Notes。**本案刻意不同**：保留 `<haiku>` 標記、Notes 逐字不動（見 O2 (e)），理由是 Contract 要求其餘位元組全部不動，Notes 視為歷史紀錄。
- 前案 README 還有 2 條 defer（`dropbox-game-bridge-readme-align` 的 F-04、F-12）；因此 README 項目的完成註記只能說「對齊 TODO 所列四處」，不能寫成「README 全面對齊」。
- 工具資料夾 `work-script/dropbox-game-bridge/` 起草時有 14 個檔案（`find -type f`，含 `archive/v1.0.0/*`）；頂層腳本為 `push-log.ps1`、`pull-scripts.ps1`、`register-tasks.ps1`、`sync-both.ps1`、`_run-hidden.vbs` 共 5 支。

**「已解決」的判準（本案選定，理由）**：TODO 項目的目的是讓文件反映現況，不是規定改動必須落在哪個版本標題下。因此 CHANGELOG 項目的「缺漏」只要現況 CHANGELOG 的**任一版本條目**已記載該項變更，就算已解決；各項分別記在哪個版本，記錄於 `evidence/O1_claims_audit.md`，不寫進完成註記（註記為固定字串）；註記不得寫成「v1.3.0 已補齊」。

**與 `todo-management` skill 的取捨**：該 skill 對 `local-folder` 型寫法是「用 Write 工具寫入 TODO.md」，同時 Staging 段又規定「絕不對 TODO.md 直接 Read/Write/Edit」。本案採「session scratchpad 的 `todo-staging.md` 修改 → 以 `cp` 寫回」，不採 skill 中「Write 工具直接寫 TODO.md」那一路。記憶檔 `reference_todo_sync_target.md` 寫明寫入後 repo 慣例會自動 `git commit`（不 push）；本案仍依 `project-run` 流程，**commit／push 先問使用者**，且 Contract 單獨先 commit。

**project/ 治理判斷（`project-run` 步驟 0.5）**：單一檔案的待辦維護，有明確終點；不新建 `project/` 目錄，Contract 放 `plans/todo-dropbox-bridge-stale-items/`（與前兩案相同）。

**修法設計**：
1. O1：快照兩個區塊原文與整個 `TODO.md`；逐行列出每一個事實主張，對照現況檔案與 git 歷史判定。每個項目只有「全部主張已解決」才建立一條 disposition＝fix 的 finding；否則整項 defer。
2. O2：對有 fix finding 的項目，依 staging＋`cp` 流程把標題行改為固定範本。其餘位元組不動。
3. 不改 README、CHANGELOG、腳本、排程；不改第 242 行；不改其他任何 `TODO.md` 項目。

**範圍外、本 Contract 不處理**：`TODO.md` 其他疑似過時項目；第 242 行的手動刪除；任何 `skills/` 或 `project/` 檔案。執行中若在這些位置發現問題，記入 Evidence 範圍外清單，disposition 填 `defer`。

**執行順序**：本 Contract 先**單獨 commit**（pathspec 只含本 `.md`；先看 `git diff --cached --stat`，避免撈到共用 index 內其他 session 的東西），之後才 commit 觸碰 `TODO.md` 的內容（I-1-1(b)）。commit／push 需先問使用者。

## Contract        ← 執行前寫定，之後不得修改

objective: 讓 `TODO.md` 中兩個 dropbox-game-bridge 待辦項目（README 對齊、CHANGELOG 補記），凡經重新核對確認全部主張已在現況解決者，被標為完成並註明完成依據 commit；其餘每一個位元組與改前相同，不合格的項目保持原樣並留下 defer 紀錄，且不改動任何其他檔案。

inherits: `todo-management` skill 的 staging 規則（修改在 session scratchpad 的 `todo-staging.md` 完成，不對 `TODO.md` 直接 Edit／Write；採「staging＋`cp` 寫回」，不採該 skill local-folder 段落的「Write 工具寫入」）；同 repo `TODO.md` 的 `- [x]` 完成慣例（commit `2822420`，本案的偏離處見 O2 (e)）

targets:
  - TODO.md
  - plans/todo-dropbox-bridge-stale-items/**

outcomes:
  - id: O1
    kind: audit
    statement: `TODO.md` 兩個項目區塊的每一個事實主張，都已對照現況檔案與 git 歷史核對並分類；每個項目都有「全部已解決（進 O2）」或「defer」的判定與 finding。
    scope: 範圍＝O1 開始時存下的兩個區塊原文快照 `evidence/TODO.before.md` 的全部行（含空白行；起草時為第 247–260 行共 14 行，以快照 `wc -l` 實測為準）。事實來源共 4 項（計數規則：`work-script/dropbox-game-bridge/README.md` 現況 1 項；`work-script/dropbox-game-bridge/CHANGELOG.md` 現況 1 項；該資料夾頂層**全部**腳本檔〔`find work-script/dropbox-game-bridge -maxdepth 1 -type f \( -name '*.ps1' -o -name '*.vbs' \)`，起草時 5 支，以實測個數為準並記入 evidence〕現況合算 1 項；git 歷史中 `2db121a`、`756e092`、`15618ed` 三個 commit 的完整訊息與對上述檔案的 diff 合算 1 項）。
    verification: 全部成立，缺一即 RED。(0) 快照完整性（本機 `core.autocrlf=true`，故比對來源要明寫，且以下命令的輸出全文存檔）：`evidence/TODO.before.md` 是 O1 開始當下 `TODO.md` 第 247 行至第 260 行的原始位元組複本（`sed -n 247,260p TODO.md`；`TODO.md` 是 LF）；另存整個 `TODO.md` 為 `evidence/TODO.full.before.md`；`evidence/O1_snapshot_hash.txt` 記下並比對：(i) `git hash-object TODO.md` 等於 `git rev-parse HEAD:TODO.md`；(ii) `sha256sum TODO.md` 等於 `git show HEAD:TODO.md | sha256sum`；(iii) `TODO.full.before.md` 的 `sha256sum` 等於 (ii) 的值；(iv) `tr -cd '\r' < TODO.md | wc -c` 為 0；(v) 同時存下 O1 開始時 `find work-script/dropbox-game-bridge -type f -print0 | sort -z | xargs -0 sha256sum` 與 `git status --short` 的全文，供 O2 (g) 對照。**重取規則（有終止條件）**：任一項 (i)–(iv) 不成立，代表工作樹有別人的未 commit 改動；只要本案 evidence 尚未 commit，就刪除舊 evidence、重新取得快照並重跑整個 O1，並把這件事寫進 Evidence；**重取後仍不成立（第二次失敗）即停止本案、詢問使用者**，並以一條 finding 記錄原因，不得沿用舊快照、不得放寬標準；若 evidence 已經 commit，則不得覆寫，直接停止詢問使用者。(1) `evidence/O1_claims_audit.md` 對快照每一行有一列「行號 → 內容性質（標題／Notes 標頭／事實主張／路徑／空白）→ 若為事實主張，逐字引用該主張並判定 已解決／仍成立／無法判定 → 對照的來源與行號」，列數等於快照 `wc -l`。判定規則（先於判定寫定）：該主張所描述的缺漏或錯誤在現況檔案中**已不存在**才算「已解決」，必須貼出現況檔案中對應位置的原文與行號（不是只說「已修」）；仍存在者「仍成立」；現況無從核對者「無法判定」。CHANGELOG 項目的「缺漏」以**任一版本條目已記載該項變更**為已解決，須貼出記載它的條目標題（例如 v1.3.0 或 v1.3.1）與行號；「磁碟上最新條目仍是 v1.2.0」以 `grep -n '^## v' CHANGELOG.md` 的第一個標題是否新於 v1.2.0 判定。路徑行（`路徑：…`）與標題行不算事實主張，但須標明。(2) 必含的主張核對（各自至少一列，且不得因前案 Evidence 說已對齊就採信，必須現在對現況重新 `grep`／讀行）：README 項目的 4 個過時處與「腳本本體已正確，文件未同步」；CHANGELOG 項目的 3 個缺漏（降頻 2→10、`$dst` 改 `R:\CloudData`、DropboxRealSync 廢棄）與「最新條目仍是 v1.2.0」。「腳本本體已正確」的核對範圍是 scope 所列**全部**腳本檔：對每一支列出是否出現 `DropboxRealSync`、`$dst`、`$src`、`/XD` 與 Push 間隔的相關行並逐行讀；Push 間隔的來源是 `register-tasks.ps1` 內的宣告，本案只核對檔內宣告、不查系統實際的排程器狀態，並在 evidence 明寫這個界線。README 的 line 111、line 125 是 TODO 撰寫當時的行號，現況行號已不同，須以內容找到對應位置並說明；README 現況中含「2 分鐘」或 `DropboxRealSync` 的行（起草時第 23、38 行）須逐一說明為何不算「仍描述 DropboxRealSync 為目的地」。(3) 閘門（可判定條款）：同一項目內**任一**主張為「仍成立」或「無法判定」，該項目整項 disposition＝defer，不進 O2，並說明還缺什麼（本案不替它補做 README／CHANGELOG 的修改，那超出 targets）；同一項目內**全部**事實主張皆「已解決」，則為該項目建立一條 finding（id 形如 `F-n`，內容「此待辦已過時」，disposition＝fix），O2 以這些 fix finding 為驅動。若兩個項目都 defer，O2 的預期結果見 O2 (h)。(4) 完成依據 commit 集合由本 outcome 決定，存 `evidence/O1_commit_basis.md`：對每個進 O2 的項目，以 `git log --format='%h %ad %s' -- <該項目所指檔案>` 列出動過該檔的全部 commit，並標明哪些是「完成依據」＝其 `git show <hash> -- <檔案>` 的 diff 內含使某個主張得以解決的新增文字（逐一貼出該 hunk 與對應主張）；只動計畫檔、沒動該檔的 commit（`0f69b82`、`90897fa`）不得列為完成依據；每個完成依據雜湊都用 `git cat-file -t <hash>` 確認為 commit、並以 `git show --stat <hash> -- <檔案>` 證明確實動過該檔；雜湊一律以 `git rev-parse --short=7 <hash>` 取 7 碼，並依 `git log --reverse --format=%h -- <檔案>` 的輸出順序（由舊到新）排列，同日 commit 以該輸出順序為準。(5) `enumeration` 是 `evidence/O1_claims_audit.md`；evidence 的 `checked` 報 `lines=<快照行數>`、`sources=4`，兩個數都必須與實測相符。(6) 全檔掃描：`grep -n -i -E 'dropbox|GameLogBridge|push-log|pull-scripts|CloudData' TODO.md` 的**全部**命中行逐一列出並標記「屬於第 247–253 行區塊／屬於第 255–259 行區塊／屬於第 242 行 Human 項目／其他」，「其他」每一行標為「無關」並說明（例如是 GF2 的舊路徑）或建立 finding；存 `evidence/O1_other_mentions.md`。(7) 範圍外發現另列 `evidence/O1_out_of_scope.md`，disposition 一律 `defer`，不列入 O2。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: O1 中每一條 disposition＝fix 的 finding 所指的項目，在 `TODO.md` 中其標題行已改為固定範本（`- [x]` 加完成註記）；`TODO.md` 其餘每一個位元組與改前相同；沒有任何其他檔案被改動。disposition＝defer 的項目一個位元組都沒動。
    verification: 以下 8 項全部成立，缺一即 RED。N 指 O1 的 fix finding 數（0、1 或 2）。**時效說明**：(a)(g) 是寫回當下的一次性證據，輸出於執行當下存檔、事後不可重跑，第三方只核對存檔內容；(c)(d)(e)(f) 以 `evidence/TODO.full.before.md` 為基準、對 `TODO.md` 現況比對，在 commit 前後都可重跑。(a) 原子守門寫回：寫回與守門合成**同一條**命令，先比後寫：`[ "$(sha256sum TODO.md | cut -d' ' -f1)" = "<O1_snapshot_hash.txt (ii) 記下的 sha256sum 那 64 碼>" ] && cp <staging> TODO.md && sha256sum TODO.md`；命令全文與輸出存 `evidence/O2_guard.txt`。守門失敗（不相等）時不寫回，依 O1 (0) 的重取規則處理（有終止條件）。寫回後立即再算的 `sha256sum TODO.md` 必須等於 `sha256sum <staging>`。(b) 流程合規：修改先在 session scratchpad 的 `todo-staging.md` 完成（由 `TODO.md` 複製而來），全程不對 `TODO.md` 使用 Edit／Write 工具；`evidence/O2_process.md` 記下 staging 檔路徑、複製進 staging 的命令、改前與改後 staging 的 `sha256sum`。(c) 只動預定的行：`diff -U0 evidence/TODO.full.before.md TODO.md`（輸出全文存 `evidence/O2_diff.txt`）的 hunk 個數恰為 N，每個 hunk 都是 `@@ -L +L @@` 形式（舊側與新側各為單一行，行號相同），且 L 必須是快照中對應項目的標題行行號（起草時為 247 與 255）；`+` 行數與 `-` 行數（不含 `---`／`+++` 標頭）各等於 N。Notes 行、路徑行、空白行一律不得出現在任何 hunk 內（沒有例外條款；若 O1 認為 Notes 需要修改，該項目就是 defer）。(d) 其餘逐字不動：令 `Ls` 為 (c) 列出的標題行號集合，執行 `cmp <(sed '<Ls>d' evidence/TODO.full.before.md) <(sed '<Ls>d' TODO.md) && echo IDENTICAL`（`<Ls>` 形如 `247d;255d`；實際命令全文）並把含 `IDENTICAL` 的整行輸出存 `evidence/O2_unchanged.txt`；另記改前改後總行數（必須相同）與位元組數。(e) 固定標題行範本。原標題行為（逐字）`- [ ] **<標題>** <haiku>`；新標題行必須逐字符合下列兩個固定字串之一，其中 `DATE` 與 `HASHLIST` 是唯二的可變處，`<haiku>` 與其餘全是字面：README 項目＝`- [x] **[遊戲點擊][Claude] dropbox-game-bridge README.md 對齊現況**（已完成 DATE：commit HASHLIST；計畫 plans/dropbox-game-bridge-readme-align；對齊 TODO 所列四處；下列 Notes 為 2026-08 撰寫時的歷史描述） <haiku>`；CHANGELOG 項目＝`- [x] **[遊戲點擊][Claude] dropbox-game-bridge CHANGELOG.md 補 v1.3.0**（已完成 DATE：commit HASHLIST；計畫 plans/dropbox-game-bridge-changelog-align；補記 TODO 所列三項於 CHANGELOG 現有條目；下列 Notes 為 2026-08 撰寫時的歷史描述） <haiku>`。`DATE` 取自寫回當下 `date +%F` 的輸出（命令與輸出存 `evidence/O2_format.md`），形式 `YYYY-MM-DD`，且新標題行中的 `DATE` 必須逐字等於 `O2_format.md` 內存下的 `date +%F` 輸出；`HASHLIST` 是 `evidence/O1_commit_basis.md` 標為完成依據的 7 碼雜湊，依該檔排列順序以全形頓號 `、` 連接，集合與順序都必須與該檔完全相同（逐一比對，不多不少），Contract-only commit 不得出現。判定方法（機械）：取新標題行，以 `sed -E 's/已完成 [0-9]{4}-[0-9]{2}-[0-9]{2}：commit [0-9a-f]{7}(、[0-9a-f]{7})*；/已完成 DATE：commit HASHLIST；/'` 正規化後，必須與上列對應固定字串逐字相等（`[ "$norm" = "<固定字串>" ]`，命令與結果存 `evidence/O2_format.md`）；另用 `HASHLIST` 抽出的雜湊集合與 `O1_commit_basis.md` 逐一比對。註記不得出現 O1 未核對的陳述，README 項目不得寫成「README 全面對齊」，CHANGELOG 項目不得寫成「v1.3.0 已補齊」。計數：`grep -c '^- \[x\] ' TODO.md` 必須等於改前 18 加 N、`grep -c '^- \[ \] ' TODO.md` 必須等於改前 78 減 N（改前數字以 `TODO.full.before.md` 以同一組命令實測為準）。(f) 換行與編碼（位元組級，禁止用 grep 檢查 CR）：`tr -cd '\r' < TODO.md | wc -c` 為 0；`head -c 3 TODO.md | od -An -tx1` 不是 `ef bb bf`；`tail -c 1 TODO.md | od -An -c` 仍為 `\n`；改前改後 `wc -c` 之差，等於每個被改標題行（含行尾換行）新 `wc -c` 減舊 `wc -c` 的總和；中文以 UTF-8 寫出，用 Write 工具寫 staging 的新文字、或用 PowerShell 工具寫 UTF-8 無 BOM，不從 Bash 呼叫 powershell.exe 輸出中文；存 `evidence/O2_eol.txt`。(g) 沒有其他檔案被改（一次性證據，於 O2 完成後、且**在任何 `TODO.md` 或 evidence 的 commit 之前**執行並存檔 `evidence/O2_status.txt`）：(i) 對整個 `work-script/dropbox-game-bridge/` 執行 `find … -type f -print0 | sort -z | xargs -0 sha256sum`（處理中文與空白檔名），輸出與 O1 (0)(v) 存下的改前輸出完全相同（含 `README.md`、`CHANGELOG.md`、`PURPOSE.md`、腳本、`.lnk`、`archive/`）；若出現差異，須以該檔 mtime 與 `git log -- <檔案>` 逐項證明不是本案造成（他人 session 並行修改），且本案未對該檔下過任何寫入命令，不得靜默略過；(ii) 取 O1 (0)(v) 的 `git status --short` 與 O2 完成後的 `git status --short`，兩者**先各自排除路徑在 `plans/todo-dropbox-bridge-stale-items/` 之下的行**，剩餘部分的差集只能是 ` M TODO.md`（N≥1 時）或空（N＝0 時）；他人 session 在這段時間內新增的異動若出現在差集內，須逐項說明不是本案造成（mtime 與 `git diff` 內容為證）；(iii) `git diff --cached --name-only` 不得含 `TODO.md` 與 `plans/todo-dropbox-bridge-stale-items/` 下的任何路徑（他人已暫存的檔案不在此限，須列出但不算 RED）；(iv) 以 `git diff --name-only` 與 `git ls-files --others --exclude-standard` 列出的檔案中，屬於本案（`TODO.md` 與 `plans/todo-dropbox-bridge-stale-items/`）以外、且為本案造成者，數量為 0（判定同 (ii)）。(h) N 的情形：N＝2 時上述各項照做；N＝1 時 (c)(e) 的個數相應為 1，另一個項目須有 defer 紀錄，且其區塊在 (d) 的 `cmp` 內逐字相同；N＝0 時 `TODO.md` 必須完全沒變（`sha256sum` 等於 O1 快照、`diff evidence/TODO.full.before.md TODO.md` 無輸出），(a)(c)(e)(f) 以「未寫入、無差異」的實測輸出作為證據，O2 的結果記為「無須修改（N＝0）」，由 O1 的 defer 紀錄承接；此情形下不得以放寬標準把任何項目改為 fix。

completion: all outcomes GREEN

## Evidence        ← 執行中／後才填
執行日期 2026-10-14。計畫審核共 4 輪（第 3 輪因我的 Write 失敗而送了舊檔，視為作廢但照實計入），QA 於第 4 輪核准。證據檔都在 `plans/todo-dropbox-bridge-stale-items/evidence/`。

### O1（audit）— GREEN

- scope：`evidence/TODO.before.md` 全部 14 行（`TODO.md` 第 247–260 行）。
- checked：`lines=14`、`sources=4`（README 現況；CHANGELOG 現況；頂層腳本 5 支〔`_run-hidden.vbs`、`pull-scripts.ps1`、`push-log.ps1`、`register-tasks.ps1`、`sync-both.ps1`〕；commit `2db121a`／`756e092`／`15618ed`）。
- enumeration：`evidence/O1_claims_audit.md`（14 列＝快照 `wc -l`）。
- (0) 快照完整性：`evidence/O1_snapshot_hash.txt`。(i)(ii)(iii) 相等（`git hash-object` 與 `HEAD:TODO.md` 皆 `d866ba68…`；`sha256` 皆 `04db665f…`），(iv) CR＝0，第一次取得即成立，未重取。
- 逐項判定：README 項目的 5 項主張（功能段、pull-scripts 區塊、使用方法「每 2 分鐘」、使用限制、「腳本本體已正確，文件未同步」）與 CHANGELOG 項目的 4 項主張（降頻、`$dst` 改 `R:\CloudData`、DropboxRealSync 廢棄、最新條目仍是 v1.2.0）全部為「已解決」，無「仍成立」或「無法判定」。
- 界線：Push 間隔只核對 `register-tasks.ps1` 內的 `-IntervalMinutes 10` 宣告，未查系統排程器實際狀態。
- 完成依據 commit：`evidence/O1_commit_basis.md`。README＝`756e092`；CHANGELOG＝`2db121a、15618ed`（由舊到新）。`0f69b82`、`90897fa` 只動計畫檔，不列。
- 全檔掃描：`evidence/O1_other_mentions.md`，14 個命中行全部分類（無關 4、第 242 行 Human 項目 2、README 區塊 5、CHANGELOG 區塊 3）。
- 範圍外發現：`evidence/O1_out_of_scope.md`（OS-1～OS-3），disposition 皆 defer。
- 改前基線：`evidence/O1_before_state.txt`（目錄雜湊與 `git status --short`）。

findings：

| id | 項目 | 內容 | disposition |
|---|---|---|---|
| F-1 | README 對齊現況（第 247 行） | 此待辦已過時，全部主張已在現況解決 | fix |
| F-2 | CHANGELOG 補 v1.3.0（第 255 行） | 此待辦已過時，全部主張已在現況解決（分記於 v1.3.0 與 v1.3.1） | fix |
| OS-1 | 第 242 行 Human 項目 `手動刪除 D:\DropboxRealSync` 仍待辦 | 屬人工動作，不在本案 | defer |
| OS-2 | README 尚有前案 F-04、F-12 兩條 defer | 非 TODO 所列主張，故完成註記只寫「對齊 TODO 所列四處」 | defer |
| OS-3 | 兩個 TODO 項目由 `2db121a` 新增，與同 commit 的 v1.3.0 條目建立時是否已過時無從判斷 | 與本案（只判現況）無關 | defer |

N＝2。

### O2（fix）— GREEN（audit_ref: O1；covers: all-fix-disposition，即 F-1、F-2）

- (a) 原子守門寫回：`evidence/O2_guard.txt`。守門比對通過，exit 0；寫回後 `sha256sum TODO.md` ＝ staging 的 `df83dc37f5abce10df911e019b272958fb8e8555380f1f677d5797c806f9d286`。
- (b) 流程合規：`evidence/O2_process.md`（staging 路徑、複製命令、改前 `04db665f…`、改後 `df83dc37…`）。全程未對 `TODO.md` 使用 Edit／Write。
- (c) `evidence/O2_diff.txt`：2 個 hunk，`@@ -247 +247 @@` 與 `@@ -255 +255 @@`，`+` 2 行、`-` 2 行。
- (d) `evidence/O2_unchanged.txt`：`cmp <(sed '247d;255d' …) <(sed '247d;255d' …)` 輸出 `IDENTICAL`；總行數 802 → 802，位元組 78,959 → 79,338。
- (e) `evidence/O2_format.md`：`date +%F`＝`2026-10-14`；兩行正規化後與兩個固定字串逐字相等（PASS）；README 的 HASHLIST＝`756e092`、CHANGELOG 的 HASHLIST＝`2db121a、15618ed`，與 `O1_commit_basis.md` 相同；`- [x]` 18 → 20、`- [ ]` 78 → 76；禁用語（「README 全面對齊」「v1.3.0 已補齊」）命中 0。
- (f) `evidence/O2_eol.txt`：CR＝0；開頭三位元組為 `23 20 e5`（非 BOM）；檔尾 `\n`；位元組差 +379＝兩行標題的新舊 `wc -c` 差（169 → 548）。`git ls-files --eol`：`i/lf w/lf`。
- (g) `evidence/O2_status.txt`（commit 前取得）：(i) 目錄雜湊 14 檔與改前完全相同（`evidence/O2_dir_after.txt`）；(ii) 排除本計畫資料夾後的 `git status` 差集，屬本案者只有 ` M TODO.md`，另有 4 筆為其他 session 並行工作，已逐項以 mtime 與 commit 紀錄說明（見該檔）；(iii) `git diff --cached --name-only` 為 0 個檔案；(iv) `work-script/dropbox-game-bridge/` 內 tracked 檔變更 0 個。
- (h) N＝2，各項照做。

未動：`README.md`、`CHANGELOG.md`、5 支腳本、`PURPOSE.md`、`.lnk`、`archive/`、`TODO.md` 第 242 行與所有 Notes／路徑／空白行。

commit 與 push：commit 依使用者指示由我直接做（只用 pathspec，Contract 先單獨 commit），不 push。
