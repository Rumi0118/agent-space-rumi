# ankulua-gf-stray-root-logs-audit（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/ankulua-gf-stray-root-logs-audit`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/ankulua-gf-stray-root-logs-audit/`（16 個文字檔）。
- 個資已換成佔位符。

---

# ankulua-gf-stray-root-logs-audit

## Contract        <- 執行前寫定，之後不得修改
objective: 對 live（`Ankulua\` 根目錄的兩個殘留 log 檔、Lua／SikuliX 原始碼的 `LogPath` 寫法與檔名組合、已知 log 工具的讀取路徑）逐項核對 ankulua-gf item `todo-stray-root-log-files.md` 的 10 個主張，並在該 item 追加查證記錄、更新狀態行；不刪、不搬、不改任何 log 檔，不改任何原始碼。
inherits: root `CONTRACT.md`；`project/repeatable/game-automation/ankulua-gf/agent/AGENT.md`（唯讀）；`commands/sikulix-maintain-method.md` 方法論 5（無證據不編因果、一個症狀一個 item）。專案類型：屬 `project/repeatable/game-automation/ankulua-gf/`（repeatable，無 `(done)` 收尾義務）。
revision: 2026-10-14 第 2 版（QA 計畫審核第 1 輪退回 D1–D6 後重寫：補寫入者候選證據 (h) 與表述界線、J1'' 重訂、標籤計數規則、絕對路徑、V1 補「原文第 19 行以追加段為準」、B-live S1≠S2 處理；此時尚無 Evidence，不需 `contract-amend:`）。同日 QA 第 2 輪有條件核准後補 E1–E5（標籤 grep 結果逐一列出、`RebootGun.py` LogPath 指向 Transformer 目錄、`_Log\.txt` 補充 grep、B-live 補 `Ankulua.py`、`RankCheck` 範圍 46–73）；此時仍無 Evidence，不需 `contract-amend:`。
amendment: 2026-10-15 執行時發現實測日已是 2026-10-15（`live_checks.txt` 開頭 run at 2026-10-15 01:58:59），Contract 原寫的 `2026-10-14` 追加段標題與 J3「（2026-10-14 實測）」標示會與實測日不符；已存在 Evidence（`evidence/` 尚未 commit，僅 B_item_check／S1／live_checks 等本機檔），故以 `contract-amend:` 只改這兩處日期為 2026-10-15（V1 標題「## 2026-10-15 查證記錄」、J3「（2026-10-15 實測）」），不動任何 outcome、基準、判準、disposition。
targets:
  - project/repeatable/game-automation/ankulua-gf/items/todo-stray-root-log-files.md
  - plans/ankulua-gf-stray-root-logs-audit/**

不納入 targets（刻意）：同專案 `runtime/PROCESS_LOG.md` 與 `STATE.md`——另有 session 正在持續追加（2026-10-14 續25 仍在改 Lua 與 PROCESS_LOG），本次不寫，避免競寫；本次紀錄由 item 追加段＋本 plan 承載，是否補 PROCESS_LOG／STATE 一行留給後續。

路徑常數（凍結，J2 一律用絕對路徑；A＝`<DROPBOX-ROOT>\Game\Ankulua`，S＝`<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new`，W＝`<LEGACY-BACKUP-REPO>`）：
  殘留檔：`A\0AutoLog2025-10-31_Log.txt`、`A\0AutoLogGirlsFrontline_Oct_31.txt`
  Lua：`A\Auto1.lua`、`A\Auto2.lua`、`A\Maintain.lua`、`A\GeneralFunction.lua`
  Python：`S\libs\common.py`、`S\RebootV4.sikuli\RebootV4.py`、`S\RebootV4.sikuli\RebootGun.py`、`S\Ankulua.sikuli\Ankulua.py`、`S\_archived\**\*.py`
  工具：`W\work-script\dropbox-game-bridge\push-log.ps1`、`W\work-script\game-log-query\game-log-query.ps1`、`W\work-script\game-scheduler\game-scheduler.ps1`（Dropbox 內另有 `<DROPBOX-ROOT>\Game\game-scheduler\game-scheduler.ps1`，兩處若不同分別列）

凍結基準（執行時任一項不符 → 停下，走 `contract-amend:` 後才可繼續；不得就地放寬）：
  B-item：ankulua-gf item 的 `sha256sum` ＝ `8377f92730a133b48f58c704dd4099e12a317aa83c18e9991e15aa6789906835`；`wc -l` ＝ 23；`tr -cd '\r' | wc -c` ＝ 0（LF）；mtime ＝ 2026-10-01 19:18:18。（該專案目錄對 workflow-backup git 本來就是整個 untracked，`git status --porcelain` 顯示 `?? project/repeatable/game-automation/ankulua-gf/`，這是開工前既有狀態、不是本次造成。）
  B-live（唯讀對象；S1＝第一筆寫入前、S2＝全部寫入後；各記 sha256、大小、`stat -c %y`）：
    兩個殘留檔（開工前已知 1432 B／mtime 2025-10-31 13:37:18；74 B／mtime 2025-10-31 21:04:50）：S1＝S2 必須成立。
    `Auto1.lua`、`Auto2.lua`、`Maintain.lua`、`GeneralFunction.lua`（開工前 mtime 依序 2026-05-29 18:53:51、2024-06-14 09:12:52、2020-10-08 16:59:03、2026-04-27 10:16:00）、`common.py`（2026-09-28 19:07:27）、`RebootV4.py`（2026-07-31 23:03:17）、`RebootGun.py`（2018-10-07 18:07:58）、`Ankulua.py`（2026-08-29 23:49:09）：共用檔、另有 session 在動 Lua。S1≠S2 時不直接停工，先查變動是否與本次無關（本次不寫它們，Wset 不含它們），證據註明變動前後 sha256 與判斷依據；追加段引用的行號以 S2 重驗一次，引用行內容改變時以 S2 為準並記入追加段。
    （同專案另有 session 正在修改 `GirlsFrontline*.lua`，不在本次讀取範圍，不納入 B-live。）

主張清單（凍結；item 內 10 個主張，C1–C10，行號對 B-item 檔）：
  C1（第 8 行）`Ankulua\` 根目錄（不在 `0AutoLog\` 內）有兩個 2025-10-31 的檔。
  C2（第 12 行）`0AutoLog2025-10-31_Log.txt`，1432 B，內容「未讀」。
  C3（第 13 行）`0AutoLogGirlsFrontline_Oct_31.txt`，74 B，兩行：`21:04:50_GirlsFrontline: 497 min _Reboot`／`12:47:14_RebootCheck not exist`。
  C4（第 15 行前段）檔名是 `0AutoLog` 直接接檔名、少一個 `/`。
  C5（第 15 行中段）現行 `GeneralFunction.lua` 的 `LogPath = rootPath.."0AutoLog/"` 帶斜線。
  C6（第 15 行中段）2025-10-31 之後根目錄沒有再出現同型檔案。
  C7（第 15 行後段）內容與「Reboot」有關，可能對應 RebootV4／Nox 重啟的歷史紀錄。
  C8（第 17 行）影響：無（只是殘留檔）。
  C9（第 19 行）disposition：open（建議 accept，除非使用者要清理）。
  C10（第 23 行）待使用者決定：刪除、移入 `0AutoLog\` 或維持原狀？
  N_C ＝ 10。

判準（凍結）：
  J1 disposition 定義：accept＝原文仍成立或屬使用者待決事項，不改；fix＝與 live 不符或可由 live 補足，在追加段寫出 live 值與來源，原文行保留不動（追加段用語寫成「現值更新／補充」，不寫成「原文有誤」）；defer＝live 證據不足以判定整題，寫明缺什麼、需要誰；defer 允許附上已收集到的事實，但不寫結論。
  J1'' 預先登記（凍結；稽核結果與此不符 → 停下走 `contract-amend:`，不得自行改判）：
    fix（補充現值或限制；原文行不動）：
      C2：「未讀」→ 補上實際內容（J2(b)：行數、行尾、首末時間戳、標籤計數）。
      C4：補充「檔名與現行／封存原始碼中 `str(LogPath)+…`（字串直接串接）寫法的對照」（J2(e)(h)）；只寫吻合的原始碼位置與字串運算推演，不寫「確定是它寫的」。
      C5：`LogPath = rootPath .. "0AutoLog/"` 的定義行在 `Auto1.lua`／`Auto2.lua`／`Maintain.lua` 第 7 行，不在 `GeneralFunction.lua`；`GeneralFunction.lua` 只使用 `LogPath`（J2(d)）；補一句 Lua 的 `LogPath` 帶尾斜線。
      C6：補充「根目錄現存非目錄項中符合 `0AutoLog*` 的只有這兩個」；並補「`RebootV4.py` 的 `RankCheck` 串接寫法仍在原始碼，但 `RebootV4.py:285` 的呼叫被註解；`RebootGun.py` 的 `LogPath`（第 6–7 行）指向 `Transformer` 目錄且帶尾分隔符，與 `Ankulua` 根目錄殘留檔無關（其 `RankCheck` 呼叫未註解，該檔 mtime 2018，不作為現行寫入點）；現行唯一同型串接且指向 `Ankulua\0AutoLog` 的是 `RebootV4.py:49`，呼叫被註解」——僅為事實，不推論為何 2025-10-31 之後無新檔。
      C7：補充兩個檔的命名與行格式分屬兩種寫法（1432 B：`<HH:MM:SS>_<標籤>_<訊息>`、檔名 `0AutoLog<日期>_Log.txt`；74 B：`<HH:MM:SS>_<Target>: <N> min _Reboot`／`<HH:MM:SS>_RebootCheck not exist`、檔名 `0AutoLog<Target>_<月>_<日>.txt`）及 CRLF 行尾；內容標籤逐一列出現行 `S`（不含 `_archived`）的 grep 結果：已找到者列 file:line，未找到者逐一列名並標「現行 `S` 未找到」（不視為 RED、不得省略、不得以「等」帶過；J2(h)）。「可能對應 RebootV4／Nox 重啟」由內容標籤與命名吻合支持；2025-10-31 當時的版本與實際執行者未知，不寫成已確定。
      C8：補充限制：只核了三支已知工具（push-log／game-log-query／game-scheduler）不讀根目錄；其餘讀取者未稽核；潛在寫入點（`RebootV4.py:49` 的 `RankCheck` 串接寫法）仍在原始碼中，呼叫端狀態同 C6（`RebootGun.py` 不指向根目錄，見 C6）。
    accept：C1、C3、C9、C10。
    defer：無。
  J2 live 證據與範圍（`evidence/live_checks.txt`，段名 (a)…(h)）：
    (a) 根目錄清單：`ls -la --time-style=full-iso`（非目錄項）、`find A -maxdepth 3 -name '0AutoLog*' -not -path '*/0AutoLog/*'`；兩個殘留檔與 B-live 其餘檔的 sha256、大小、mtime（S1）。
    (b) `0AutoLog2025-10-31_Log.txt` 全文（`cat -A`，確認 CRLF）；行數；首行與末行時間戳（檔內新到舊：首行＝最晚、末行＝最早）；標籤計數規則：行格式 `HH:MM:SS_<標籤>_<訊息>`，標籤限已知白名單（`restartNox`、`RebootCheck`、`CapturePic`、`close_all_explorer_windows`、`wait_click`、`clickAnkulua`），以前綴比對、長標籤優先，標籤含底線時不得以 `_` 切欄；計數合計必須＝行數，白名單外的行須列出並標「其他」。計數須能由貼上的全文重算。
    (c) `0AutoLogGirlsFrontline_Oct_31.txt` 全文（`cat -A`，確認行尾）。
    (d) Lua：`grep -n 'LogPath *=' A\*.lua`（根目錄一層）；`GeneralFunction.lua` 內所有使用 `LogPath` 的行（行號）；第 158 行 `LogPath..LogName..os.date(...)` 的命名組合式（Lua 的 `LogPath` 帶尾斜線）。
    (e) Python 側：`common.py` `init_paths` 的 `LogPath = os.path.join(...)`（末端無分隔符）與 `LogFile = os.path.join(LogPath, "%s_%s_Log.txt" ...)`；`S` 下所有 `.py`（含 `_archived`）的字串串接逐行清單：`grep -rnE 'str\(common\.LogPath\)|str\(LogPath\)|LogPath *\+'`（file:line），標出組成的檔名樣式；註明現行檔（`RebootV4.py`／`common.py`）與封存／舊檔（`_archived`、`RebootGun.py`）。補充 grep（變數名不叫 `LogPath` 的寫法）：`grep -rn '_Log\.txt'` 於 `S`（含 `_archived`），逐行列出 file:line 與其路徑變數名（例如 `module.py`、`sample.py`），供 C4 對 `0AutoLog<日期>_Log.txt` 樣式比對。2025-10-31 當時的 `common.py` 是否同為 `os.path.join` 未知（game repo 歷史從 2026-07-20 起），故只寫「現行原始碼吻合」。
    (f) 工具讀取路徑：`push-log.ps1`、`game-log-query.ps1`、`game-scheduler.ps1`（含 Dropbox 內那份）內與 `Ankulua`／`0AutoLog` 有關的路徑常數逐行（file:line）。
    (g) 既有紀錄：`STATE.md` 提到本 item 的行（第 98 行）；`grep -rn stray-root` 在 workflow-backup 內被其他檔引用的情形。
    (h) 寫入者候選的原始碼錨點（事實並列）：`RebootV4.py` 的 `RankCheck`（第 46–73 行，含 `f.close()` 與 `return`）逐行貼出（`FileCheck=str(common.LogPath)+(Target_<月>_<日>.txt)`、兩處 `f.write`）；`grep -n RankCheck` 於 `RebootV4.py`、`RebootGun.py`（含是否被註解）；`RebootGun.py` 第 6–7 行 `LogPath` 的值逐字貼出（指向 `Transformer` 目錄、帶尾分隔符，與根目錄無關）；由 `common.py:41` 的 `LogPath`（無尾分隔符）＋上述串接，以字串運算推出 `…\Ankulua\0AutoLogGirlsFrontline_Oct_31.txt`（標「推演」）；1432 B 檔白名單內每個內容標籤（`restartNox`、`RebootCheck`、`RebootCheck_CheckStart`、`RebootCheck_NoHomeIconRestart`、`clickAnkulua`、`close_all_explorer_windows`、`wait_click`、`CapturePic`（連同 "CapturePic Error"）、"Started Dropbox"／"Dropbox.exe terminated"）在現行 `S`（不含 `_archived`）的 `grep -n` 結果逐一列出，找不到者明記「現行 `S` 未找到」，不省略、不視為 RED（已知 live 事實：Dropbox 啟動邏輯 2026-07-31 已移除，見 `RebootV4.sikuli/CHANGELOG.md`）。此段證明「現行原始碼與檔名／格式吻合」，不證明「2025-10-31 誰寫了它」。
    本次不蒐集、不主張：2025-10-31 實際執行者與當時原始碼版本；為何當天寫成這樣；可否刪除；其他程式是否讀取根目錄；RebootV4 當年版本內容（game repo 歷史從 2026-07-20 起，追加段須寫此限制）。
  J3 新增文字邊界：只寫 J2 證據支持的事實，標明「（2026-10-15 實測）」與來源錨點（`live_checks.txt` 段名）。可寫：檔案現況、內容統計（含 CRLF）、命名規則對照、`LogPath` 定義位置、工具讀取路徑、「現行原始碼 `RankCheck`／`str(LogPath)+…` 與檔名及行格式吻合」及行號、呼叫端是否註解。不可寫：「確定是某程式／某版本寫的」、為何缺 `/` 的因果敘述、可安全刪除、已清理／處理類字樣；不替使用者決定刪除或搬移。禁用詞表 L_ban（機械 grep）：`已修復|已解決|修好|已解除|已恢復|已處理|已關閉|正常運作|功能正常|問題不存在|結案|停擺的原因`。命中時改寫措辭（含否定句誤報），不得改動詞表。
  J4 不改：兩個殘留 log 檔（不刪、不搬、不改內容）、所有 `.lua`／`.py` 原始碼、game repo 任何檔案與 commit、`STATE.md`、`runtime/PROCESS_LOG.md`、`agent/**`、wiki、`skills/**`、`CONTRACT.md`、`TAXONOMY.md`；item 除第 3 行（狀態行）與檔尾追加段外，第 1–2 行與第 4–23 行逐字保留。
  J5 範圍邊界：本 Contract 只核 item 的 C1–C10；不處理 `todo-untracked-diagnostic-images.md`、`todo-wiki-ankulua-section-stale.md` 等其他 item，不處理同專案進行中的 GirlsFrontline 修改。

outcomes:
  - id: O1
    kind: audit
    statement: 窮盡核對 item 的 10 個主張，依 J1 逐項判定 disposition，並蒐集 J2 (a)–(h) 的 live 證據原文。
    scope: |
      總量 ＝ 10 個主張（C1–C10，計數單位是「主張」，B-item 基準下）。範圍外聲明見 J2 末段、J5。
      checked 必須回報單一數字＝10，且判定表列數與該數字一致。
    verification: |
      evidence 內一張表（`evidence/audit_table.md`），每列＝主張編號／item 原文片段／live 核對（指向 `live_checks.txt` 段名）／依 J1 推出的 disposition＋一句理由。判定：列數＝10；C1–C10 各恰出現一次；disposition 與 J1'' 完全一致（fix＝C2、C4、C5、C6、C7、C8；accept＝C1、C3、C9、C10）；表內不得以「略」「同上」代替判定。`live_checks.txt` 須含 (a)–(h) 全部段落；(b) 的行數與標籤計數須能由 (b) 貼上的全文重算，且標籤合計＝行數；(h) 所引行號須與貼出的原文行一致。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: O1 中 disposition=fix 的每個主張（C2、C4、C5、C6、C7、C8）在 item 的追加段被更新；accept 的主張原文未動；不宣稱超出證據的結論。
    verification: |
      (V1) item：第 3 行（狀態行）改寫為反映查證結果；檔尾追加「## 2026-10-15 查證記錄」段，內含獨立標題或編號的 C2、C4、C5、C6、C7、C8（現值更新／補充）、待使用者決定（沿用原選項，不替使用者決定）、邊界聲明（「本次只核 C1–C10；2025-10-31 當時的版本與實際執行者未知；game repo 歷史從 2026-07-20 起；其他讀取者未稽核」），並明寫「第 19 行 disposition 為 2026-10-01 原文，以本追加段為準」。機械檢查：追加段內每個非空、非標題行都帶錨點〔…〕，無錨點行數為 0（逐行列表貼入 `evidence/item_anchor_check.md`，以 `grep -F` 判定）。內容符合 J3。
      (V2) 對 `evidence/item_before.md`（sha256 必須＝B-item）做 `diff`（貼入 `evidence/item.diff`）：除第 3 行與檔尾追加行以外每行完全相同；`git diff --no-index --numstat` 的刪行數＝1，增行數＝1＋追加行數；檔案仍為 LF（`tr -cd '\r' | wc -c` ＝ 0）。
      (V3) 負向檢查：對 `item.diff` 的 `>`／`+` 行 `grep -nE` L_ban 為空；原文第 1–2 行與第 4–23 行逐行與 `item_before.md` 相同。
      (V4) 殘留檔不動：兩個殘留 log 檔 S1＝S2（sha256、大小、mtime 全部相等）；其餘 B-live 檔依 B-live 規則處理；存 `evidence/V4_untouched.txt`。
      (V5) 邊界：evidence 記錄實際寫入路徑集合 Wset（逐次寫入彙整），Wset ⊆ targets 且與 J4 交集為空；`runtime/PROCESS_LOG.md`、`STATE.md` 的 `stat -c %y` 在本次寫入前後各記一次（若被他 session 改動，註明與本次無關）。
      (V6) 誠實聲明：evidence 與最終回報含 J2 末段未稽核範圍、J5、需要使用者裁示的項目（兩個殘留檔刪除／搬移／維持；是否補 PROCESS_LOG／STATE），不宣稱 2025-10-31 的寫入者或可刪除。**最終回報的文字**以同一個 L_ban 做 `grep -nE`，結果（應為空）貼入 `evidence/final_report_ban_check.txt`（回報文字先存成檔再 grep）。
completion: all outcomes GREEN

## 執行方式（Contract 區塊外；做法可調整，驗收標準不在此）
- commit 政策與順序：Contract 一寫定且 QA 核准，先 `git add plans/ankulua-gf-stray-root-logs-audit/`＋`git commit -- plans/ankulua-gf-stray-root-logs-audit/`，之後才寫入任何 target（NAS hook I-1-1）；Evidence、QA 紀錄各一次 path-limited commit，commit 不得帶入非 targets 檔案（I-1-6）。item 所在的 `ankulua-gf/` 對 workflow-backup 本來就是 untracked 目錄，本次不 `git add` 它。若 commit 被權限拒絕，停下回報，不繞過。
- 寫入前：先存 B-item／B-live 的 S1 並 `cp` item 到 `evidence/item_before.md`。
- 編輯方式：item 第 3 行單行 Edit；追加段用單次 Edit 接在檔尾。
- 若執行中取得新證據推翻 J1''，走 `contract-amend:`，不自行改判。
