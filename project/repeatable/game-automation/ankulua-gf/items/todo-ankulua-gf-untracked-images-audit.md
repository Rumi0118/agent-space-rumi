# ankulua-gf-untracked-images-audit（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/ankulua-gf-untracked-images-audit`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/ankulua-gf-untracked-images-audit/`（20 個文字檔）。
- 個資已換成佔位符。

---

# ankulua-gf-untracked-images-audit

## Contract        <- 執行前寫定，之後不得修改
objective: 對 live（game repo 的 `git status`、`GirlsFrontline\image\` 目錄、`GeneralFunction.lua` 的 `SnapshotCore`、`0000.png` 與其引用處、`.gitignore`、`agent/AGENT.md`）逐項核對 ankulua-gf item `todo-untracked-diagnostic-images.md` 的 11 個主張，並在該 item 追加查證記錄、更新狀態行；不 `git add`／commit／清理 game repo 任何東西，不刪、不搬、不改任何圖檔與原始碼。
inherits: root `CONTRACT.md`；`project/repeatable/game-automation/ankulua-gf/agent/AGENT.md`（唯讀；規則 1：禁 `git add -A`）；`commands/sikulix-maintain-method.md` 方法論 5（無證據不編因果、一個症狀一個 item）。專案類型：屬 `project/repeatable/game-automation/ankulua-gf/`（repeatable，無 `(done)` 收尾義務）。
revision: 2026-10-15 第 1 版（沿用同專案 `plans/ankulua-gf-stray-root-logs-audit/` 的結構；該案日期寫死造成一次 `contract-amend:`，本案追加段標題日期改為「以 `live_checks.txt` 開頭 `run at` 的日期為準」，避免重蹈）。同日 QA 計畫審核第 1 輪退回 D1–D7 後出第 2 版：D1 診斷截圖集合排除 `0000.png`、D2 (a)(d) 背靠背並以 `comm` 對帳、D3 log 涵蓋期與 mtime 不重疊的硬規定、D4 Wtmp 子集、D5 三張機械禁用表、D6 圖片描述分機械層與目視層、D7 `commands_on_R.txt` 與 S1／S2 擴充；並採納 D8–D11。第 2 輪退回後出第 3 版：採納 R2-1 至 R2-5（V4 排除 evidence 重導行、`『』` 例外兩步判定、index mtime 判準、逐日 log 對應、quotepath＋basename）。第 3 輪退回後出第 4 版：採納 R3-1 至 R3-7（V4 git 正規式容許選項前綴並複查被排除行、V3 補第（二）步、白名單補 `show`／`rev-parse`、日期以日曆日排序、log 對應含年、本行補記）。此時尚無 Evidence，不需 `contract-amend:`。
amend（2026-10-15，`contract-amend:`）：第 1 次執行（Evidence 40e45fe）經 QA 執行後審核退回，缺陷 D1（V5：Wtmp 曾寫入 `/tmp`，不在 scratchpad 內）、D2（V5：`PROCESS_LOG.md`／`STATE.md` 寫入前未量）。本 Contract 的驗收標準（O1、O2、V1–V6、J1''–J5）一字不改、不放寬；處置為整個重新執行（redo），evidence 目錄各檔全部重建。唯一與基準有關的調整：第 1 次執行已改動過 item，redo 開工時先以 `evidence/item_before.md`（第 1 次已驗 sha256＝B-item）復原 item，故 B-item 的 mtime 欄位在 redo 不適用（復原後 mtime 必為復原時刻），改以 sha256、行數、LF、大小判定；redo 的 S1 另含 `PROCESS_LOG.md`／`STATE.md` 的 `stat`，在復原 item 與寫入任何 evidence 之前取得；`commands_on_R.txt` 改由 wrapper 逐次追加（不再事後整理）；所有暫存檔只寫 scratchpad。第 1 次執行的 evidence 仍在 git 歷史（40e45fe），此 redo 的缺陷說明見 `evidence/redo_note.md`。
targets:
  - project/repeatable/game-automation/ankulua-gf/items/todo-untracked-diagnostic-images.md
  - plans/ankulua-gf-untracked-images-audit/**

不納入 targets（刻意）：同專案 `runtime/PROCESS_LOG.md` 與 `STATE.md`——另有 session 持續追加；本次不寫，由 item 追加段＋本 plan 承載。STATE.md 第 92 行仍寫「99 張」，本次只在 evidence 記為範圍外發現，不改。

路徑常數（凍結，J2 一律用絕對路徑；R＝`<DROPBOX-ROOT>\Game`（game repo work-tree，git-dir `<GIT-DATA-ROOT>\game-automation.git`），A＝`R\Ankulua`，G＝`A\GirlsFrontline`，W＝`<LEGACY-BACKUP-REPO>`，I＝`W\project\repeatable\game-automation\ankulua-gf\items\todo-untracked-diagnostic-images.md`）：
  git 唯讀環境：`GIT_DIR=<GIT-DATA-ROOT>/game-automation.git`、`GIT_WORK_TREE=<DROPBOX-ROOT>/Game`、`GIT_OPTIONAL_LOCKS=0`（避免 `git status` 回寫 index）；只用 `status`／`diff`／`log`／`cat-file`／`check-ignore`／`ls-files`／`show`／`rev-parse`，不得用 `add`／`commit`／`checkout`／`reset`／`clean`／`rm`／`stash`。
  Lua：`A\GeneralFunction.lua`、`A\Auto1.lua`、`G\GirlsFrontlineMissionFunction.lua`、`G\GirlsFrontline.lua`、`G\GirlsFrontlineChangeTeam.lua`、`A\0ld Store\GeneralFunction250912.lua`
  圖：`G\image\`（含 `0000.png`、`Desktop.png`、`Desktop_orig_20180907.png`、全部 `00*.png`）
  設定／規則：`R\.gitignore`、`W\project\repeatable\game-automation\ankulua-gf\agent\AGENT.md`
  log：`A\0AutoLog\GirlsFrontline_*.txt`（本機）、`<NAS-SMB>\OldData\00 Old Game Log\Record\GirlsFrontline_*.txt`（NAS）

凍結基準（執行時任一項不符 → 停下，走 `contract-amend:` 後才可繼續；不得就地放寬）：
  B-item：`I` 的 `sha256sum` ＝ `e63a44ff56503b57b80c62641e6753d9c581cf112683b5fe2955f73d0cb3e7d3`；`wc -l` ＝ 21；`tr -cd '\r' | wc -c` ＝ 0（LF）；大小 1328 B；mtime ＝ 2026-10-01 19:17:52。（ankulua-gf 目錄對 workflow-backup git 本來就整個 untracked，這是開工前既有狀態。）
  B-live（唯讀對象；S1＝第一筆寫入前、S2＝全部寫入後；各記 sha256、大小、`stat -c %y`）：
    `0000.png`（開工前已知 143746 B、mtime 2026-07-21 20:10:44）、`Desktop.png`（2181 B、2026-10-09 01:14:11）、`Desktop_orig_20180907.png`（3395 B、2018-09-07）、`R\.gitignore`、`A\GeneralFunction.lua`、`A\Auto1.lua`、`A\0ld Store\GeneralFunction250912.lua`、`AGENT.md`：S1＝S2 必須成立。
    `G\GirlsFrontline.lua`（開工前 mtime 2026-10-14 09:40:07）、`G\GirlsFrontlineChangeTeam.lua`（2026-10-14 09:27:45）、`G\GirlsFrontlineMissionFunction.lua`（同目錄，同專案另有 session 在改 `GirlsFrontline*.lua`）：另有 session 在改，S1≠S2 時不停工，證據註明變動前後 sha256；追加段引用它們的行以 S2 為準。
    game repo 狀態（S1／S2，皆為唯讀 `stat`）：`<GIT-DATA-ROOT>\game-automation.git\index`、`HEAD`、`refs\heads\*` 的 mtime 與大小，加 `git rev-parse HEAD`。S1≠S2 時必須附前後 mtime 與兩個 hash，不得以「他人改的」一語帶過。判定：若某次「我的指令」前後量到的 `index` mtime 已改變，視為 RED；只有在兩次我的指令之間改變，才記為他 session 造成並附 mtime 區間。另在每次 `git status`／`git diff` 前後各記一次 `index` 的 mtime（`GIT_OPTIONAL_LOCKS=0` 只保證 status 不回寫 index，不保證其他子指令不 refresh）。
    `G\image\00*.png`：Ankulua 腳本正在運行，數量與清單會自行變動（`SnapshotCore` 本身會建立再刪除 `00*.png`）。因此所有計數只取 J2(a)／(d) 背靠背那一組原始輸出（存檔）為準，不用 S1／S2 比對，追加段註明「（<實測日> 單一時點快照）」。
    名詞定義（凍結）：診斷截圖集合 Sd ＝ `G\image\` 下符合 `00*.png` 的檔，**扣除 `0000.png`**（`0000.png` 是 tracked 且被修改的樣板圖，屬 C8，不屬 C4／C7 的診斷截圖）。所有「`00*` 數」「mtime 範圍」「雙副檔名」一律指 Sd；追加段須同時寫出「含 `0000.png` 的 `ls` 總數」與「Sd 數」並註明差 1 的原因。
    開工前觀察值（僅供 J1'' 判定依據，不是主張）：2026-10-15 02:1x 時 `git status --short -- Ankulua` 共 123 筆：`??` 119（118 筆為 `GirlsFrontline/image/00*`，1 筆為 `Desktop_orig_20180907.png`）、` M` 4（`GirlsFrontline.lua`、`GirlsFrontlineChangeTeam.lua`、`image/0000.png`、`image/Desktop.png`）；`ls image\00*.png` 為 119 筆（含 `0000.png`），Sd 為 118；Sd 的 mtime 最早 2026-07-27、最晚 2026-10-14 21:50。

主張清單（凍結；item 內 11 個主張 C1–C11，行號對 B-item 檔）：
  C1（第 1 行標題）「99 張未追蹤診斷截圖＋1 個已修改圖檔」。
  C2（第 8 行）`git status --short -- Ankulua` 共 100 筆：`??` 99、` M` 1（`GirlsFrontline/image/0000.png`）。
  C3（第 8 行）無任何 `.lua` 變更。
  C4（第 10 行前段）99 筆中 99 筆為 `GirlsFrontline/image/00*.png`（如 `00CombatEnterFail.png`、`00ExitGameFail.png`、`00GFMissionLongClickFail.png`）。
  C5（第 10 行中段）`00` 前綴與 `GeneralFunction.lua` `SnapshotCore` 一致：先把截圖存成 `image\00<Name>.png`，再 `os.rename` 到 log 資料夾。
  C6（第 10 行後段）`SnapshotCore` 只檢查 log 檔能否開啟，不檢查 rename 結果。
  C7（第 10 行後段）image 資料夾裡還留著 `00*.png`，原因未查（可能是歷史殘留，也可能是 rename 沒成功）。
  C8（第 11 行）`0000.png` 是被修改的樣板圖（`Auto1.lua` debugtest 內也有 `FindPicSet("0000.png")` 的註解呼叫），改了什麼未查。
  C9（第 13 行）disposition：open。
  C10（第 17–19 行）待使用者決定：這批 `00*.png` commit／`.gitignore`／清掉；`0000.png` 的修改是否有意、commit 或還原；（後續可另立）`SnapshotCore` rename 失敗是否殘留需實測。
  C11（第 21 行）提醒：commit 必須只 add 指定檔案，禁止 `git add -A`（見 `agent/AGENT.md` 規則 1）。
  N_C ＝ 11。

判準（凍結）：
  J1 disposition 定義：accept＝原文仍成立或屬使用者待決事項，不改；fix＝與 live 不符或可由 live 補足，在追加段寫出 live 值與來源，原文行保留不動（追加段用語寫成「現值更新／補充」，不寫成「原文有誤」）；defer＝live 證據不足以判定整題，寫明缺什麼、需要誰；defer 允許附上已收集到的事實，但不寫結論。
  J1'' 預先登記（凍結；稽核結果與此不符 → 停下走 `contract-amend:`，不得自行改判）：
    fix（補充現值或限制；原文行不動）：
      C1：標題數字為 2026-10-01 快照；補現值（以 J2(a) 單次輸出重算：`??` 數、其中 `00*` 數、非 `00*` 數、` M` 數）。
      C2：補現值：總筆數、`??` 與 ` M` 各幾筆、` M` 的檔名清單（開工前觀察為 4 筆，不只 `0000.png`）。
      C3：disposition 由 J2(b) 的結果決定：只有 ` M` 清單內仍有 `.lua` 檔時才是 fix（開工前觀察為 2 個）；若執行時 ` M` 內已無 `.lua`（例如他 session 已 commit），C3 變成原文成立，須停下走 `contract-amend:`，不得自行改判。fix 時補現值：被修改的 `.lua` 檔名與 `git diff --numstat`（開工前觀察 `GirlsFrontline.lua` 1/1、`GirlsFrontlineChangeTeam.lua` 4/2）；只寫行數與檔名、mtime，不解讀改了什麼意圖；註明這兩檔另有 session 在改、不屬本 item 的 `00*.png` 議題，不與之合併成同一原因。
      C4：補現值：`??` 中 `00*` 與非 `00*`（開工前觀察非 `00*` 有 `Desktop_orig_20180907.png`）的數量與檔名；Sd 的 mtime 範圍（最早／最晚，逐字貼 `ls` 輸出首尾；`0000.png` 不計入）與檔名含雙副檔名（`.png.png`、`.png_<HHMM>.png`）的筆數與兩個例子；item 所舉三個例名是否仍在 `image\`（逐一 `ls`，存在／不存在如實寫）。
      C6：補充 `SnapshotCore` 全函式（`GeneralFunction.lua:155–166` 範圍內的行，逐行貼出）：rename 之後緊接 `os.remove(FileFrom)`，兩者的回傳值都未檢查；`file == nil` 時走 `LogFile("Snapshot Fail: "..Name)`，不 rename 也不 remove；`A:save` 後有 `wait(5)`。只寫程式碼的字面事實，不推論殘留是哪條路徑造成。
      C7：補充（一）live 現存 Sd 的總數與 mtime 範圍（並寫出含 `0000.png` 的 `ls` 總數）；（二）在本機 `0AutoLog\GirlsFrontline_*.txt` 與 NAS `Record\GirlsFrontline_*.txt` 各檔對字串 `Snapshot Fail` 的 `grep -c` 結果（逐檔列出檔名與計數，列出檔案總數＝實際 `ls` 數，未讀到的檔明列），並寫出「這些 log 涵蓋的日期範圍（依日曆日排序的最早～最晚，不以 `ls` 字母序為準；檔名 `GirlsFrontline_<月>_<日>.txt` 無年份，年份假設為 `live_checks.txt` 開頭 `run at` 的年）」與「Sd 中 mtime 的日曆日（月、日）沒有對應 `GirlsFrontline_<月>_<日>.txt`（本機或 NAS 任一處）的張數」（Lua 以 `os.date("_%b_%d")` 命名，為日曆日；月份縮寫對照與逐日比對結果存 `evidence/recount.txt`；比對用 mtime 的完整日期（含年），mtime 的年不等於上述假設年者一律計入「無對應日期 log」）；`Snapshot Fail` 計數為 0 時，追加段須寫固定句「（`Snapshot Fail` 計數為 0 不構成對殘留原因的任何推論；沒有對應日期 log 的 Sd 張數沒有這項 log 證據）」；另 `Auto1.lua` 在 `ADProGo` 時 `LogName` 可能為 `GirlsFrontline2`，須 `ls` 本機與 NAS 的 `GirlsFrontline2_*.txt` 並如實記錄有無（有則一併 `grep -c`）；（三）`GeneralFunction.lua` 與 `0ld Store\GeneralFunction250912.lua` 的 `SnapshotCore` 是否同形（逐行貼出 `diff` 或 `grep -n`）。殘留原因維持「未判定」，不寫成已查明；不寫「歷史殘留」或「rename 失敗」任一為結論。
      C8：補現值：`0000.png` 在 HEAD 為 1796 B（`git cat-file -s`）、工作樹為 143746 B、工作樹 mtime 2026-07-21 20:10:44、HEAD 內該檔唯一 commit 為 `d835f5c`；所有 `*.lua` 內 `0000.png` 的引用行逐行列出（開工前觀察：`Auto1.lua:56` 註解（在 `function debugtest()` 範圍內，起止行須貼出）、`GeneralFunction.lua:470` 註解、`GirlsFrontlineMissionFunction.lua:60` 為未註解的 `local Pic="0000.png"`（後者 item 原文未提）、`0ld Store\GeneralFunction250912.lua:418` 為未註解的 `local PicB="0000.png"`；以執行時實測為準）；圖片描述分兩層：機械層（必填）＝工作樹檔與 HEAD 檔各自的像素寬×高、色彩型別（`file` 指令輸出）、sha256、大小；目視層（選填，最多一句）＝由 Claude 以 Read 工具開啟後的描述，必須加前綴「（Claude 目視，非機械判定）」與「sha256 = …」錨點，只能描述畫面上可辨識的物件，不得寫遊戲畫面名稱、來源、用途，不得寫「應該是／可能是」類推測。「改了什麼」只回答大小／mtime／機械層四項事實，不寫為何被改。
    accept：C5（`GeneralFunction.lua:157–162` 的 `A:save("00"..Name..".png")`、`FileFrom=…/image/00..Name..".png"`、`os.rename(FileFrom,FileTo)` 與 `Snapshot` 組 `FileTo` 於 log 資料夾，原文成立）、C9、C10、C11（`AGENT.md` 規則 1 的行須實際存在且為「禁止 `git add -A`／`git add .`」）。
    defer：無。
  J2 live 證據與範圍（`evidence/live_checks.txt`，段名 (a)…(i)）：
    (a) 時點與 git：開頭 `run at: $(date)`；(a) 與 (d) 必須在同一個指令區塊內背靠背執行（先 `git status`、緊接 `ls`），並各自記錄時間戳；`git status --short -- Ankulua`（原始輸出完整存入 `evidence/git_status_Ankulua.txt`，並貼入或引用）；計數一律由該檔以 `cut`／`grep -c` 重算：總筆數、`??`、` M`、`??` 中符合 `/image/00` 者、不符合者（逐行列出）、` M` 逐行列出。`git status --short`（整個 repo）筆數另記一個數字供範圍外備註（不分析）。
    (b) `.lua` 變更：` M` 的 `.lua` 逐一 `git diff --numstat -- <path>`；`stat -c %y`。
    (c) 例名存在性：`ls -l` 於 `00CombatEnterFail.png`、`00ExitGameFail.png`、`00GFMissionLongClickFail.png`。
    (d) `00*.png` 清單：`ls -l --time-style=long-iso` 全部 `G\image\00*.png`，原始輸出（含 `0000.png`）存 `evidence/ls_00png_raw.txt`；另存扣除 `0000.png` 的 Sd 清單 `evidence/ls_00png.txt`；總數（兩種各記）、Sd 的最早／最晚 mtime、雙副檔名模式（正規式 `\.png\.png$` 與 `\.png_[0-9]+\.png$`）的筆數與各兩例，皆由該檔重算。對帳：`git status` 一律加 `-c core.quotepath=false`（避免特殊字元檔名被加引號而產生假差集）；以 `comm` 比對「(a) 輸出中 `??` 且符合 `/image/00` 的檔名（取 basename）」與「Sd 檔名（basename）」兩個排序清單，差集（兩個方向）逐行存 `evidence/recount.txt`；差集為空則兩個數字必須相等；差集非空則追加段兩個數字都寫並列出差集檔名。
    (e) 原始碼：`A\GeneralFunction.lua` 第 150–180 行逐行貼出（含 `SnapshotCore`、`Snapshot`）；`grep -rn 'SnapshotCore'` 於 `A`（含 `0ld Store`）；`diff` 兩份 `SnapshotCore` 函式本體。
    (f) log：列出 `A\0AutoLog\GirlsFrontline_*.txt`、`A\0AutoLog\GirlsFrontline2_*.txt` 與 NAS `Record\GirlsFrontline_*.txt`、`Record\GirlsFrontline2_*.txt` 的檔名清單（`ls`，無檔者記 0 檔）；對每一檔 `grep -c 'Snapshot Fail'`（用 `-c`，不用 `head` 截斷）；記錄 log 涵蓋的日期範圍（依日曆日排序的最早～最晚檔名，不以 `ls` 字母序為準）。NAS 讀取失敗時如實記錄，不視為零。
    (g) `0000.png`：`sha256sum`／`stat` 工作樹檔；`git cat-file -s HEAD:Ankulua/GirlsFrontline/image/0000.png`；`git log --oneline -- <path>`；以 `git show HEAD:<path>` 輸出到 session scratchpad 的 `0000_HEAD.png` 後記 sha256 與 `file` 輸出（此暫存檔屬 Wtmp，見 V5；不入 evidence，不寫入 game repo）；`grep -n 'debugtest\|^end' A\Auto1.lua`（定位 `Auto1.lua:56` 所在函式起止行）；`grep -rn '0000\.png' --include=*.lua A`（含子目錄，排除 `0ld Store` 與否須如實標註：兩種都跑並分別列出）；`Auto1.lua:56` 與 `GirlsFrontlineMissionFunction.lua:56–66` 逐行貼出；兩張圖以 Read 開啟後的外觀描述（僅事實）。
    (h) `.gitignore` 與規則：`R\.gitignore` 中與 `Ankulua` 有關的行逐行貼出；`git check-ignore -v` 於 `00CombatEnterFail.png` 的結果（含「無規則命中」如實記）；`AGENT.md` 規則 1 所在行（`grep -n 'git add'`）逐字貼出。
    (i) 既有紀錄：`STATE.md` 提到本 item 的行（開工前為第 92 行）逐字貼出；`grep -rn 'untracked-diagnostic' W --include='*.md'`（排除本 plan 目錄）。
    本次不蒐集、不主張：這批 `00*.png` 是怎麼殘留的（原因）、是否可刪／可 ignore／可 commit、`0000.png` 為何被覆寫、被修改的兩個 `.lua` 的意圖、整個 repo 範圍外的 `git status` 項目、NAS 以外的封存位置。
  J3 新增文字邊界：只寫 J2 證據支持的事實，標明「（<實測日> 實測）」與來源錨點（`live_checks.txt`／`git_status_Ankulua.txt`／`ls_00png.txt` 的段名或檔名）。可寫：計數與分類、檔名、mtime、行號、原始碼字面行為、`grep -c` 結果、機械層圖片屬性（目視層依 J1'' C8 的限制）。不可寫：殘留原因的結論、可刪除／可 ignore／應 commit 的建議、任何「已清理／處理」類字樣；不替使用者決定。機械禁用表共三張（皆用 `grep -nE`）：
    L_ban：`已修復|已解決|修好|已解除|已恢復|已處理|已關閉|正常運作|功能正常|問題不存在|結案|停擺的原因`（原詞表，不得改動）。
    L_done（另增，與 L_ban 並列）：`已清理|已清除|已刪除`。
    L_adv：`建議(刪|清|commit|ignore|加入)|應(該)?(刪|清|commit|ignore|加入)|可(以)?(刪|清|ignore|commit)|安全(地)?刪|不影響`。
    L_cause：`因為|導致|造成|所致|由於|原因是|歷史殘留|rename 失敗`。
    命中時改寫措辭（含否定句誤報），不得改動詞表。唯一例外：引用 item 原文或原始碼字面時，被引用的片段必須整段包在 `『…』` 內；判定分兩步，兩步都須成立（機械判定，存 `evidence/V3_ban_check.txt`，列出每個命中行與兩步結果）：（一）把該行所有 `『[^』]*』` 片段刪掉後重跑同一張表，結果必須為空；（二）每一個 `『…』` 片段（以 `grep -o` 逐段取出）必須以 `grep -F` 逐字出現在 `evidence/item_before.md` 或 `evidence/live_checks.txt` 所貼的原始碼段內，任何一個片段找不到即 RED。同樣規則適用於 V6 對最終回報的檢查（片段須在 `item_before.md` 或 `live_checks.txt` 內逐字出現）。`<實測日>` 定義為 `live_checks.txt` 開頭 `run at:` 的 `YYYY-MM-DD`。
  J4 不改：`G\image\` 下任何檔（不刪、不搬、不改、不重新命名）、所有 `.lua`／`.py` 原始碼、game repo 任何 index／工作樹／commit／ref、`.gitignore`、`STATE.md`、`runtime/PROCESS_LOG.md`、`agent/**`、wiki、`skills/**`、`CONTRACT.md`、`TAXONOMY.md`；item 除第 3 行（狀態行）與檔尾追加段外，第 1–2 行與第 4–21 行逐字保留。
  J5 範圍邊界：本 Contract 只核 item 的 C1–C11；不處理 `todo-stray-root-log-files.md`、`todo-wiki-ankulua-section-stale.md` 等其他 item，不處理同專案進行中的 GirlsFrontline 修改，不處理整個 repo 範圍外的 `git status` 項目（Nikke／GF2／PokeCard／game-scheduler 的修改屬其他 session）。

outcomes:
  - id: O1
    kind: audit
    statement: 窮盡核對 item 的 11 個主張，依 J1 逐項判定 disposition，並蒐集 J2 (a)–(i) 的 live 證據原文。
    scope: |
      總量 ＝ 11 個主張（C1–C11，計數單位是「主張」，B-item 基準下）。範圍外聲明見 J2 末段、J5。
      checked 必須回報單一數字＝11，且判定表列數與該數字一致。
    verification: |
      evidence 內一張表（`evidence/audit_table.md`），每列＝主張編號／item 原文片段／live 核對（指向 `live_checks.txt` 段名或證據檔）／依 J1 推出的 disposition＋一句理由。判定：列數＝11；C1–C11 各恰出現一次；disposition 與 J1'' 完全一致（fix＝C1、C2、C3、C4、C6、C7、C8；accept＝C5、C9、C10、C11）；表內不得以「略」「同上」代替判定。`live_checks.txt` 須含 (a)–(i) 全部段落；所有計數須能由 `git_status_Ankulua.txt`／`ls_00png_raw.txt`／`ls_00png.txt` 的原始輸出重算（重算指令與結果貼入 `evidence/recount.txt`，與追加段數字逐一相等；Sd 與 `??` 的 `00*` 清單以 `comm` 對帳，差集依 J2(d) 處理）；所引行號須與貼出的原文行一致。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: O1 中 disposition=fix 的每個主張（C1、C2、C3、C4、C6、C7、C8）在 item 的追加段被更新；accept 的主張原文未動；不宣稱超出證據的結論。
    verification: |
      (V1) item：第 3 行（狀態行）改寫為反映查證結果；檔尾追加「## <實測日> 查證記錄」段，內含獨立標題或編號的 C1、C2、C3、C4、C6、C7、C8（現值更新／補充）、待使用者決定（沿用原選項的文字，但原選項中的數字「99 張」改為追加段的現值並標錨點，不替使用者決定）、邊界聲明（「本次只核 C1–C11；殘留原因未判定；被修改的 `.lua` 另有 session 在改、不在本 item 範圍；整個 repo 範圍外的 git status 項目未分析；NAS 以外封存位置未查」），並明寫「第 13 行 disposition 為 2026-10-01 原文，以本追加段為準」。C7 段另須含 J1'' 規定的固定句、log 涵蓋日期範圍與「無對應日期 log 的 Sd 張數」；C4／C7 段須同時寫出含 `0000.png` 的 `ls` 總數、Sd 數與差 1 的原因，以及 `comm` 對帳結果（差集為空或差集檔名）。圖片機械層屬性（寬×高、色彩型別、sha256、大小）為 C8 段必填；目視層只在 J1'' 的限制內可選填。機械檢查：追加段內每個非空、非標題行都帶錨點〔…〕，無錨點行數為 0（逐行列表貼入 `evidence/item_anchor_check.md`，以 `grep -F` 判定）。標題日期＝`<實測日>`。內容符合 J3。
      (V2) 對 `evidence/item_before.md`（sha256 必須＝B-item）做 `diff`（貼入 `evidence/item.diff`）：除第 3 行與檔尾追加行以外每行完全相同；`git diff --no-index --numstat` 的刪行數＝1，增行數＝1＋追加行數；檔案仍為 LF（`tr -cd '\r' | wc -c` ＝ 0）。
      (V3) 負向檢查：對 `item.diff` 的 `>`／`+` 行以 J3 的三張表（L_ban＋L_done、L_adv、L_cause）逐表 `grep -nE`，結果為空，或每個命中行在刪除 `『…』` 引用片段後重跑為空，且依 J3 第（二）步，每個 `『…』` 片段皆須以 `grep -F` 逐字出現在 `evidence/item_before.md` 或 `evidence/live_checks.txt`，任一找不到即 RED（逐行列於 `evidence/V3_ban_check.txt`）；原文第 1–2 行與第 4–21 行逐行與 `item_before.md` 相同。
      (V4) 唯讀不動：B-live 中要求 S1＝S2 的檔全部相等（sha256、大小、mtime）；game repo 狀態（`index`、`HEAD`、`refs\heads\*` 的 `stat`、`git rev-parse HEAD`）的 S1／S2 對照，S1≠S2 時依 B-live 規定附前後 mtime 與兩個 hash；`status`／`diff` 前後的 `index` mtime 紀錄；`evidence/commands_on_R.txt` 逐行記錄所有作用在 `R` 上的指令，且對該檔先排除「重導目標是本 plan 的 evidence 目錄」的行（`grep -v 'plans/ankulua-gf-untracked-images-audit/evidence/'`；evidence 目錄不屬 `R`，此排除是 V4 的一部分，列出被排除的行數與逐行內容），再 `grep -nE '(^|[ ;|&])git( [^|;&>]*)? (add|commit|checkout|reset|clean|rm|stash|restore|gc|update-index|tag|branch|merge|rebase|push|fetch|pull)( |$)|(^|[ ;|&])(rm|mv|cp|touch|tee|sed +-i)( |$)|>>? *[^ ]*(Game|Ankulua)'`（git 一支允許子命令前帶 `-c`／`-C` 等選項），結果為空；被排除的那幾行也須另跑同一正規式的 git 動詞支與 `(rm|mv|cp|touch|tee|sed +-i)` 支（不含重導目標支），結果同樣必須為空；`G\image\` 下任何檔未被我建立、刪除、改名（`commands_on_R.txt` 全為 J2／J1'' 白名單內的唯讀指令）。存 `evidence/V4_untouched.txt`。
      (V5) 邊界：evidence 記錄實際寫入路徑集合 Wset（逐次寫入彙整），其中 scratchpad 暫存檔（如 `0000_HEAD.png`）列為獨立子集 Wtmp。判定：`Wset 扣除 Wtmp ⊆ targets` 且與 J4 交集為空；`Wtmp` 的每一項位於本 session scratchpad 內，且 `Wtmp ∩ (R ∪ W) = ∅`。`runtime/PROCESS_LOG.md`、`STATE.md` 的 `stat -c %y` 在本次寫入前後各記一次（若被他 session 改動，註明與本次無關）。
      (V6) 誠實聲明：evidence 與最終回報含 J2 末段未蒐集範圍、J5、需要使用者裁示的項目（這批 `00*.png` 的處置、`0000.png` 的處置、是否補 STATE.md 第 92 行與 PROCESS_LOG），不宣稱殘留原因、不宣稱可刪除。**最終回報的文字**以 J3 的三張表做 `grep -nE`（命中行依 V3 的引用排除規則重跑），結果（應為空）貼入 `evidence/final_report_ban_check.txt`（回報文字先存成檔再 grep）。
completion: all outcomes GREEN

## 執行方式（Contract 區塊外；做法可調整，驗收標準不在此）
- commit 政策與順序：Contract 一寫定且 QA 核准，先 `git add plans/ankulua-gf-untracked-images-audit/`＋`git commit -- plans/ankulua-gf-untracked-images-audit/`，之後才寫入任何 target（NAS hook I-1-1）；Evidence、QA 紀錄各一次 path-limited commit，commit 不得帶入非 targets 檔案（I-1-6）；不 push。item 所在的 `ankulua-gf/` 對 workflow-backup 本來就是 untracked 目錄，本次不 `git add` 它。若 commit 被權限拒絕，停下回報，不繞過。commit 前先 `git diff --cached --stat` 確認只含本 plan 目錄（共用 index，他 session 可能有 in-progress 變更）。
- 寫入前：先存 B-item／B-live 的 S1 並 `cp` item 到 `evidence/item_before.md`。
- 編輯方式：item 第 3 行單行 Edit；追加段用單次 Edit 接在檔尾。
- 若執行中取得新證據推翻 J1''，走 `contract-amend:`，不自行改判。
