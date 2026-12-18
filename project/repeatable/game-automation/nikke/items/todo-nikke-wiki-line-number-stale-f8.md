# nikke-wiki-line-number-stale-f8（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/nikke-wiki-line-number-stale-f8`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/nikke-wiki-line-number-stale-f8/`（7 個文字檔）。
- 個資已換成佔位符。

---

# nikke-wiki-line-number-stale-f8

## Contract        <- 執行前寫定，之後不得修改
objective: 使用者下的是 `/project-run 選一個有把握的項目處理`。我選 Nikke 專案的 F8（`items/todo-wiki-line-number-stale-f8.md`）：`llm-wiki/wiki/game-automation-system.md` 內「現況式」的 Nikke.py 行號與已不成立的「Nikke.py 本地重複定義點擊函式」敘述過期。選它的理由（全部可自行核對、不需使用者操作）：(1) 只改一份 wiki 文字，不碰 `Nikke.py`／`common.py`／game repo（不觸發 AGENT.md P1 與規則 6）；(2) 真相來源是 live `Nikke.py` 的 `grep -n`，可逐條判定；(3) 不碰已裁示 defer 的項目（F2 `InfinitePassGetCheck` 仍未定義這個事實只被「引用」核對、不被修）。F7（`game-sikulix-index` SKILL 數字過期）與本項是同一個「要不要一併更正」待裁示，**本 Contract 不處理 F7**，維持 defer。

inherits: llm-wiki/SCHEMA.md（頁面 `updated:` 欄隨編輯更新；`log.md` 只記 INGEST／LINT／QUERY，本次是內容更正、不屬三者，不寫 log）；memory 規則「活的狀態勝過文件」（以 live `Nikke.py` 為準）。

判準（凍結）：
  J1 `Nikke.py:<數字>` 引用或「Nikke.py 現有本地定義」類主張算「現況式」＝以現在式描述目前程式碼；算「歷史紀錄」＝所在段落是帶日期的事件／改動敘述。**混合行**（同一行既有現況式指標、又有帶日期的歷史文字，例如行 443）：歸類為 fix，只改指標，帶日期的歷史文字原樣保留。每一列必須在 evidence 寫出所在段落標題與判斷依據。
  J2 現況式行號指標一律指向 `^def <函式名>` 那一行（不是呼叫點）；寫入的數字必須等於「寫入前一刻」對 live `Nikke.py` 跑 `grep -n "^def <函式名>"` 的輸出；寫入時一律附「（<D> 實測，行號會隨編輯漂移，以 `grep -n "^def <函式名>"` 為準）」類註記，不得只換數字。<D>＝執行當日 `date +%F` 的輸出（記入 evidence；起草日為 2026-10-14，若跨日則以執行日為準，frontmatter `updated:` 與 V5 同用 <D>）。
  J3 歷史紀錄的文字**一律不改**（它們在當時是真的；disposition=accept）。
  J4 不改 `Nikke.py`、`libs/common.py`、`game-sikulix-index` SKILL、`agent/PROJECT.md`、`wiki/index.md`、`wiki/log.md`。
  J5 行 409／412 類「現況式但已不成立」的主張：新文字必須含「live 無本地定義（`grep` 輸出 0，<D> 實測）」；原句中的歷史統計數字（`23`、`226`）與參數對照字串（`delay=2, click_away=True`、`delay=3`）必須仍在；**不得寫入任何日期型的「已於某日解決」字樣，除非 evidence 內附可核對的 git log／commit 佐證**（目前無此佐證，預設不寫日期）。
  J6 編輯方式：只用單行精準 Edit，保留 CRLF；不得整檔改寫。

targets:
  - llm-wiki/wiki/game-automation-system.md
  - project/repeatable/game-automation/nikke/items/todo-wiki-line-number-stale-f8.md
  - project/repeatable/game-automation/nikke/runtime/PROCESS_LOG.md
  - plans/nikke-wiki-line-number-stale-f8/**

文件 commit 政策：只有 `plans/nikke-wiki-line-number-stale-f8/` 路徑限定地 commit（Contract 一次、Evidence 一次）；wiki 頁、F8 item、PROCESS_LOG 只改工作區、**不 commit**（`nikke/runtime/PROCESS_LOG.md` 與其他 session 的未 commit 修改混在同一檔，commit 與 push 一律等使用者）。因 wiki 頁不進 repo，Evidence 附 `evidence/wiki.diff`（修改前後全檔 diff）與 `evidence/wiki_before.md`（修改前全檔副本）供審查。commit 訊息尾端依本 session 附加 Co-Authored-By 行。
commit 順序（凍結）：(0) Contract 一寫定且 QA 核准，**先**執行 `git add plans/nikke-wiki-line-number-stale-f8/`＋`git commit -- plans/nikke-wiki-line-number-stale-f8/`（plans 目錄目前是 untracked，必須先 add）；之後 `git show --stat HEAD` 須只含 `plans/nikke-wiki-line-number-stale-f8/nikke-wiki-line-number-stale-f8.md`、不含 `evidence/*`；且 `git show HEAD:plans/nikke-wiki-line-number-stale-f8/nikke-wiki-line-number-stale-f8.md | grep -c "^#\{2\} Evidence"` 輸出 0、`grep -c "^#\{2\} Contract"` 輸出 1（Contract commit 內不得含 Evidence 區塊標題）；(1) 才開始任何 target 寫入；(2) 全部執行與 QA 後，再一次路徑限定的 Evidence commit。

執行前閘門（凍結，全部通過才可寫入任何 target；任何一項不過→停下，只做 O1、O2 標 RED 並回報）：
  P1 `git status --porcelain -- llm-wiki/wiki/game-automation-system.md` 為空；記錄該檔 `sha256sum` 為 H0。
  P2 `grep -c "Nikke\.py:[0-9]" llm-wiki/wiki/game-automation-system.md` ≥ 5（起草時＝5：行 421／443／578／580／589，共 6 個單一引用）。＝5 → 繼續；>5 → 多出的併入 scope 並在 evidence 說明；<5 → 先走 `contract-amend:` commit 說明原因再繼續（scope 不得悄悄縮小）。同時以 O1 scope (c') 的 regex 量測並記錄非 (a) 命中筆數 N_c（起草時實測＝5：行 261 `.py:105`（utility）、378 `.py:296`（PokeCard）、484 `第 24`（SKILL.md）、492 `line 1028`（PokeCard）、691 `行 24`；全為非 Nikke），N_c 以 P2 當輪實測為準，不同於 5 時如實記錄並據以調整 checked。
  P3 記錄 `sha256sum` 與 `stat` mtime of live `Nikke.py`（S0）。S0 必須在 O1 結束、O2 第一筆寫入前、全部寫入後各再量一次（S1、S2），三者 **sha256 與 mtime** 必須都相同；任一不同→視為行號基準變動，重做 O1。
  P4 修改前把 wiki 全檔複製到 `plans/nikke-wiki-line-number-stale-f8/evidence/wiki_before.md`（用 `cp`，不經任何轉碼），並 `sha256sum wiki_before.md` 必須＝H0。
  P5 記錄執行前 game repo `git --git-dir=<GIT-DATA-ROOT>/game-automation.git --work-tree=<DROPBOX-ROOT>/Game status -s` 全文（G0）及 workflow-backup 對 `Nikke.py` 以外 J4 路徑的 `git status --porcelain`（W0）。

outcomes:
  - id: O1
    kind: audit
    statement: 窮盡稽核 `game-automation-system.md` 內所有 Nikke.py 行號引用、其他寫法的行號引用，以及「Nikke.py 本地重複定義／bare 呼叫」類現況式主張，逐條對 live `Nikke.py`（及 `libs/common.py` 與 Nikke.sikuli／libs 下非 `_archived` 的 `.py`）判定正確／過期／歷史／已不成立。
    scope: |
      總量 ＝ (a) + (b) + (c')，其中：
      (a) 行號引用 6 個單一引用（`grep -on "Nikke\.py:[0-9-]*"`：行 421 `Nikke.py:240`；443 `Nikke.py:1253`；578 `Nikke.py:519-541` 與 `Nikke.py:569-583`；580 `Nikke.py:519`；589 `Nikke.py:262`）；
      (b) 現況式主張 2 條：行 409（「本地重複定義 ExistClickRandom／WaitClickRandom／WhileClickRandom …」）與行 412（「bare 呼叫與 common. 呼叫行為不同」段，仍以現在式提「本地 bare 版」）；
      (c') 其他寫法的行號引用：`grep -onE "(L|line |第 ?)[0-9]{2,4}|\.py:[0-9]+|行 ?[0-9]+" llm-wiki/wiki/game-automation-system.md` 的每一**筆**命中（起草時共 11 筆），扣除與 (a) 重複的 6 筆（`.py:240`、`.py:1253`、`.py:519`×2、`.py:569`、`.py:262`）後的筆數 N_c（P2 實測，起草時＝5，全為非 Nikke），逐筆分類 Nikke／非 Nikke，確認沒有漏網的 Nikke 行號；若出現 Nikke 行號則併入 fix／accept 判定。
      checked 必須回報**單一數字**＝ 6 + 2 + N_c（起草預期 13），且 enumeration 表列數與該數字一致。
    verification: |
      evidence 內一張表，每列＝wiki 行號／原文片段／J1 分類（現況式｜歷史紀錄｜混合｜非 Nikke）＋段落標題與依據／live 核對指令與當輪實際輸出（原文，不得自述）／判定（正確｜過期｜歷史｜已不成立）／disposition（fix｜accept）。列數＝6+2+N_c。(b) 兩條的判定須分開寫：空的 `ClickRandom` grep 只證明「函式定義已不在」；對 412 這類描述行為差異的句子，判定與 disposition（fix｜accept）須寫明理由，不得以空 grep 直接推論整段行為描述已不成立。
      另須記錄當輪輸出：`grep -n "^def InfinitePass\b\|^def ExitAPP\|^def FrontlineBaseRecycleRoomUpdateEnter\|^def FrontlineBaseRecycleRoomUpdate\|^def FrontlineBaseRecycleRoom" Nikke.py`；`grep -n "InfinitePassGetCheck" Nikke.py`（判定行 421「呼叫未定義函式」是否仍成立：需有呼叫行、無 `def`）；`grep -rn "ClickRandom" <Nikke.sikuli 與 libs 下、排除 _archived 的 .py>`（判定 409、412：輸出為空才可判「已不成立」，若非空則該主張不得判已不成立，並如實列出）。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: O1 中 disposition=fix 的每一條在 wiki 內被更正，歷史紀錄行與其他內容未被改動；專案記錄（F8 item、PROCESS_LOG）同步，且不宣稱超出證據的結論。
    verification: |
      (V1) 對每個 fix finding：該行修改後全文貼入 evidence；現況式行號等於寫入前一刻 live 輸出的 `^def` 行號，且附 J2 註記；409／412 的新文字滿足 J5（含 grep 0 筆註記，`23`／`226`／`delay=2, click_away=True`／`delay=3` 仍在，無無佐證的日期）。
      (V2) `grep -n "Nikke\.py:240\|Nikke\.py:1253" llm-wiki/wiki/game-automation-system.md` 輸出為空。
      (V3) 以 P4 的 `wiki_before.md` 與修改後全檔做 `diff`：除了 O1 判為 fix 的行與 frontmatter `updated:` 一行外，其餘每一行完全相同（`diff` 輸出貼入 `evidence/wiki.diff`，且 evidence 逐 hunk 對照 fix 清單）。寫入前再量一次 wiki `sha256sum` 必須＝H0（否則停下重做 O1）。
      (V4) `git diff --numstat -- llm-wiki/wiki/game-automation-system.md` 的新增／刪除行數＝（fix 行數＋1）；`file llm-wiki/wiki/game-automation-system.md` 輸出仍含 `CRLF`，與修改前相同（貼修改前後兩次輸出）；`git diff --stat` 貼入 evidence。
      (V5) frontmatter `updated:` 為 <D>（執行當日，與 J2 同值）。
      (V6) `items/todo-wiki-line-number-stale-f8.md` 追加一段 <D> 記錄：列出已更正的行與改法、列出 accept 的歷史引用（含行號）、明寫「F7（`game-sikulix-index` SKILL）未處理、仍待使用者」；該 item 的「狀態」行改成「wiki 內現況式行號與不成立主張已於工作區更正（未 commit）；歷史紀錄行刻意不改；F7 未處理」。追加段落與狀態行不得含「已修復／已解決／完成／修好／已修好」（在引號內原文引用舊文不算）：`grep -n` 這些詞於追加段落的輸出為空，或每一命中都在引號內並由 evidence 逐筆說明。
      (V7) `runtime/PROCESS_LOG.md` 追加 `## <D> F8 wiki 行號更正（/project-run）` 一節，含目標／做了什麼／產出／未完成。
      (V8) 未 commit 與 J4 邊界：貼 `git status --porcelain -- llm-wiki/wiki/game-automation-system.md project/repeatable/game-automation/nikke/items/todo-wiki-line-number-stale-f8.md project/repeatable/game-automation/nikke/runtime/PROCESS_LOG.md`（wiki 與 item 為 ` M`，PROCESS_LOG 本就是 ` M`）及 `git log -1 --format=%h -- <各路徑>` 與執行前相同（無本次 commit）；J4 路徑（`wiki/index.md`、`wiki/log.md`、`game-sikulix-index` SKILL、`agent/PROJECT.md`）的 `git status --porcelain` 與 W0 相同；`Nikke.py` 與 `libs/common.py`（game repo 內）：sha256 修改前後相同，且 `git status -s -- <兩路徑>` 的狀態碼與 G0 中同兩路徑的狀態碼相同；G0／結束時 game repo `git status -s` 全文各貼入 evidence 作附件（其他 session 可能同時編輯，不以全文 diff 為判定準則）；`Nikke.py` 的 sha256 與 mtime 在 S0＝S1＝S2。
completion: all outcomes GREEN

## Evidence
執行日 <D>＝2026-10-14（`date +%F`）。Contract commit：`7628373`（只含本檔，執行前）。附件目錄：`evidence/`（`wiki_before.md`、`wiki.diff`、`live_greps.txt`、`G0.txt`／`G1.txt`、`W0.txt`／`W1.txt`）。

執行前閘門：P1 wiki `git status --porcelain` 為空，H0＝`6def6154584304242a77fa4fde78a8f8447404ed472b45865995c52636efd55e`；P2 `grep -c "Nikke\.py:[0-9]"`＝5、(c') 11 筆命中扣 (a) 6 筆後 N_c＝5；P3 `Nikke.py` S0＝S1＝S2：sha256 `6e30e84214dbce1d1c9a114fe50fffcfa8268a689c963a341bc48a2ad0a63d31`、mtime `2026-10-08 20:28:29.594903500 +0800`；P4 `wiki_before.md` sha256＝H0（相同）；P5 G0 260 行（`evidence/G0.txt`）、W0＝` M agent/PROJECT.md`（其他 session 的既有修改）。

- outcome: O1
  checked: 13
  enumeration: 下表（13 列＝6＋2＋5）；live 指令與輸出原文在 `evidence/live_greps.txt`。
    | # | wiki 行 | 原文片段 | 分類（段落標題） | live 核對輸出 | 判定 | disposition |
    |---|---|---|---|---|---|---|
    | 1 | 421 | `Nikke.py:240` | 現況式（`undefined-function-infinitepassgetcheck（pre-existing bug）`，無日期） | `244:def InfinitePass():`；`249: InfinitePassGetCheck()` 且 `def InfinitePassGetCheck` 0 筆 | 行號過期（240→244）；「呼叫未定義函式」仍成立 | fix |
    | 2 | 443 | `Nikke.py:1253` | 混合（`exitapp-rightclick-no-timeout（已修復）`；行內含 2026-08-14 歷史敘述） | `1262:def ExitAPP():` | 行號過期（1253→1262） | fix（只換指標，歷史敘述不動） |
    | 3 | 578 | `Nikke.py:519-541` | 歷史紀錄（`Nikke 加速計畫（2026-07-27，第一輪試行）`） | `511:def …RecycleRoomUpdateEnter`、`528:def …RecycleRoomUpdate` | 歷史（當時行號，現況已漂移） | accept |
    | 4 | 578 | `Nikke.py:569-583` | 歷史紀錄（同上） | `562:def FrontlineBaseRecycleRoom():` | 歷史 | accept |
    | 5 | 580 | `Nikke.py:519` | 歷史紀錄（同上） | `511:def …RecycleRoomUpdateEnter` | 歷史 | accept |
    | 6 | 589 | `Nikke.py:262` | 歷史紀錄（同上；引用 07:11:09 當時的 log） | `244:def InfinitePass():` | 歷史 | accept |
    | 7 | 409 | 「`Nikke.py` 本地重複定義了 `ExistClickRandom`…」 | 現況式（`本地重複定義點擊函式`，現在式） | `grep -rn ClickRandom`（Nikke.sikuli、libs，排除 `_archived`）輸出 0 筆 | 已不成立（函式定義已不在） | fix |
    | 8 | 412 | 「本地 bare 版（`click + sleep(2) + click(100,100)`）對應 `delay=2, click_away=True`…」 | 現況式（`bare 呼叫與 common. 呼叫行為不同`），為遷移對照規則 | 同上 0 筆（只證明本地定義已不在，不證明對照規則本身錯） | 描述對象已不在；對照規則本身未驗證 | fix（只加註與「舊」字，不改規則內容） |
    | 9 | 261 | `utility.sikuli/utility.py:105` | 非 Nikke（`RunCMD 依賴 CMD 視窗`） | 不在 `Nikke.py` scope，未核對 | 非 Nikke | accept（無 finding） |
    | 10 | 378 | `PokeCard.py:296-304` | 非 Nikke（`BackTitle() → RebootRemote()`） | 同上 | 非 Nikke | accept（無 finding） |
    | 11 | 484 | `SKILL.md 第 24-29 行` | 非 Nikke（`Invoke-Tick queue fix（2026-08-26）`） | 同上 | 非 Nikke | accept（無 finding） |
    | 12 | 492 | `PokeCard.py（line 1028 附近）` | 非 Nikke（`PokeCard.py 缺少 Semaphore("wait")（已修復 2026-08-25）`） | 同上 | 非 Nikke | accept（無 finding） |
    | 13 | 691 | `行 24`（「24hr 運作」，非行號） | 非行號（`Notes`） | 同上 | 非 Nikke 且非行號 | accept（無 finding） |
  findings:
    - id: F1
      location: wiki 行 421
      issue: `Nikke.py:240` 過期，live `def InfinitePass` 在 244
      disposition: fix
    - id: F2
      location: wiki 行 443
      issue: `Nikke.py:1253` 過期，live `def ExitAPP` 在 1262
      disposition: fix
    - id: F3
      location: wiki 行 409
      issue: 以現在式陳述「Nikke.py 本地重複定義 ExistClickRandom…」，live 無任何 `ClickRandom`（grep 0）
      disposition: fix
    - id: F4
      location: wiki 行 412
      issue: 「本地 bare 版」仍以現在式出現，live 無本地定義
      disposition: fix
    - id: F5
      location: wiki 行 578、580、589（共 4 個引用）
      issue: 歷史敘事中的 `Nikke.py:519-541`／`569-583`／`519`／`262` 與 live 行號不同
      disposition: accept
  備註：P2 實測 N_c 與起草值一致（5），checked 無需調整。#9–#13 未對 live 核對（非 Nikke，超出 scope），僅分類。

- outcome: O2
  evidence:
    - V1：修改後全文見 `evidence/wiki.diff`（`>` 行）。行 421 → `Nikke.py:244，2026-10-14 實測，行號會隨編輯漂移，以 grep -n "^def InfinitePass\b" 為準`；行 443 → `Nikke.py:1262，…以 grep -n "^def ExitAPP" 為準`；行 409 開頭加「（歷史狀態；live 無本地定義（`grep` 輸出 0，2026-10-14 實測；範圍：…））」並將「本地重複定義了」改為「曾本地重複定義」，`23 次`／`226 處` 仍在（`sed -n 409p | grep -c "23 次.*226"`＝1）；行 412 加「（對照規則；live 無本地定義（`grep` 輸出 0，2026-10-14 實測），僅供對照舊程式碼使用）」並將「本地 bare 版」改為「舊本地 bare 版」，`delay=2, click_away=True`／`delay=3` 仍在（`grep -c 'delay=2, click_away=True.*delay=3'`＝1）；無日期型「已於某日解決」字樣。
    - V2：`grep -n "Nikke\.py:240\|Nikke\.py:1253"` 輸出空。
    - V3：`diff wiki_before.md wiki` 恰 5 個 hunk（`25c25`、`409c409`、`412c412`、`421c421`、`443c443`），`<`／`>` 共 10 行，對應 frontmatter `updated:` 與 F1–F4，其餘行相同；寫入前 wiki sha256 再量＝H0。
    - V4：`git diff --numstat` ＝ `5	5`（fix 4 行＋1）；`file` 修改前後皆含 `with CRLF line terminators`；`git diff --stat`：`1 file changed, 5 insertions(+), 5 deletions(-)`。
    - V5：`updated: 2026-10-14`。
    - V6：`items/todo-wiki-line-number-stale-f8.md` 第 3 行狀態改為「wiki 內現況式行號與不成立主張已於工作區更正（未 commit）；歷史紀錄行刻意不改；F7 未處理」；追加「## 2026-10-14 更正記錄」段，列已更正行與改法、accept 的歷史引用（578／580／589）、明寫 F7 未處理；對狀態行與追加段 `grep -n "已修復\|已解決\|完成\|修好"` 輸出空。
    - V7：`runtime/PROCESS_LOG.md` 追加 `## 2026-10-14 F8 wiki 行號更正（/project-run）`（目標／做了什麼／產出／未完成）。
    - V8：`git status --porcelain` 三個 target 皆 ` M`；`git log -1 --format=%h`：wiki `2940597`、item／PROCESS_LOG `0a047c8`（無本次 commit）；J4 路徑 W0＝W1（`diff` 為空）；`libs/common.py` 無狀態碼，`Nikke.py` 為 ` M`（與 G0 相同）；game repo `git status -s` G0＝G1（`diff` 為空）；`Nikke.py` sha256 與 mtime S0＝S1＝S2。

- QA 記錄：計畫審核第 1、2 輪未核准、第 3 輪核准（E1–E7 已套用）；執行後審核（同一 subagent，`SendMessage` resume）核准，Contract 五項義務皆成立。審核者另提兩條非阻擋建議（item 第 10 行矛盾字樣補註、PROCESS_LOG 回填 QA 結果與附件清單），已於工作區處理；Contract 區塊自 `7628373` 零刪改。close-one-shot 不適用（`commands/close-one-shot.md` 明寫不處理 `project/repeatable/`）。
