# nikke-flow-state-candidate-audit（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/nikke-flow-state-candidate-audit`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/nikke-flow-state-candidate-audit/`（13 個文字檔）。
- 個資已換成佔位符。

---

## Contract        <- 執行前寫定，之後不得修改
objective: 使用者下的是 `/project-run 選一個 todo 處理或者找一個能夠改成 FLOW STATE 的部分改進`。本 Contract 取後半句「找一個能改成 FLOW STATE 的部分」：(1) 窮盡稽核 `Nikke.py` 全部函式，依事先凍結的判準 C1–C6 判定哪些適合從「盲點序列」改成 `common.run_flow` 的 FLOW（一步一個頁面）；(2) 至多挑 1 個函式改成 FLOW，頁面數與點擊順序不變；(3) 若沒有任何函式同時滿足 C1–C6，則**不改程式碼**，稽核報告本身就是交付物（0 個 fix 合法，此時 O2/O3/O5 以「N/A（O1 fix 數＝0）」成立，且最終回報不得宣稱任何修復）。不碰任何已裁示或等待裁示的項目（見「不做」）。

使用者指示的詮釋（如實記錄）：使用者給了二選一（處理某 todo，或做 FLOW 改進）。依 `memory/feedback_do_before_asking`、`project-run` 步驟 0（範圍不明確先做最小盤點、不中斷詢問），本 Contract 選「FLOW 改進」。取捨理由：目前 Nikke 所有 open todo 若非「等使用者裁示」（`BackTitle()` 諮詢頁、F17 捲到底、F13 PeopleAsk 診斷、F2 已 defer、GetHeart 計數鏈、F4 未追蹤圖檔、F7/F8 wiki 與 skill 過期）、就是「被動等待重現」（FinishBattle 上限診斷、F16 殘留），或是與 FLOW 無關的純註解錯字（F9 `MissionSpe` 註解錯字，屬限時活動 WIP 範圍，且不是 FLOW 改進）；沒有一個可以在不踩已裁示事項的前提下動手。使用者若本意是其中某個待裁示 todo，改走該 todo 的裁示即可，本 Contract 不阻擋。

inherits: commands/sikulix-maintain-method.md（規則 1 註解只留一行指標、規則 4 預期畫面要有失敗截圖、規則 5 不編因果、規則 8「簡化寫法≠減少 FLOW state」）；commands/sikulix-maintain-checklist.md（11 組全部）；commands/game-shared-change-guard.md（§0 先載入 game-sikulix-index、§A 先 ListAgents、§C log 不等於遊戲內行為證明）；project/repeatable/game-automation/nikke/agent/AGENT.md（P1 Nikke 執行中不得改 `Nikke.py`、規則 6 commit／push 前先問使用者）；project/repeatable/game-automation/nikke/items/done-common-py-detect-stage-run-flow-f16.md（`detect_stage`／`run_flow` 現行語意）；plans/pokecard-friendclick-page-flow、plans/gf2-market-freeitem-flow-check-fix（同型 FLOW 改寫先例，含「真實 run 驗證」outcome 寫法）；plans/nikke-finishbattle-cap-capturepic（Contract／HEAD 快照隔離／Jython 檢查手法與 `evidence/o3-commit.sh`、`jy_compile.py` 腳本範本）。

判準（凍結；稽核逐函式套用；C1–C6 全部成立才可列 disposition=fix）：
  C1 函式內有 ≥3 個連續導覽步驟，且各步驟目標畫面彼此不同（不是同一頁重複點）；「畫面不同」必須由稽核者用 `Read` 實際開啟各步驟的 PNG 判斷並在 evidence 逐張記錄觀察，不得只憑檔名；
  C2 每一步的「到達該頁」標記圖（定義依 C3(d)）都已存在於 `Nikke.sikuli/` 資料夾（用 `ls` 核對，不需新截圖／新裁圖；本 session 無法遠端截圖）；
  C3 改成 FLOW 後：(a) 步驟數＝原本的真實頁面數，合併或拆分步驟＝不合格（方法論 8）；(b) 點擊順序與每次點擊的圖／參數（`targetOffset`／`similar`／`sec`／`delay`／`click_away`）逐一不變；(c) 原有的 `savelog` 失敗標記字串與位置語意全部保留（不得消失或改字）；(d) check 語意：每步的 `check` 圖＝該步 action 點擊**成功之後**才會出現的畫面標記（`detect_stage` 命中 idx 後 `run_flow` 從 idx+1 繼續，所以 check 命中＝該步已完成），**不得是該步自己要點擊的按鈕圖**（點擊前就在畫面上，會讓該步被誤判為已完成而跳過點擊）。證明方式＝逐步列出：action 圖檔名、check 圖檔名、該 check 圖的來源（是下一步的點擊圖，或某個後續畫面）；最後一步的到達標記若不在原函式的圖內，須指出借用哪張既有圖與其所在畫面，找不到＝C3 不成立。**stage 圖唯一（僅限本 FLOW 內）**：`detect_stage` 只掃描當前這個 FLOW，所以只要求本 FLOW 的各 stage 之間——任兩個 stage 的 check 圖不得相同，也不得在另一個 stage 的畫面上同時可見（現有範例：`FrontlineBaseRecycleRoomUpdate` 的兩個 stage 共用同一張 `Item` 圖，見 `Nikke.py:513-515` 註解與 `PROJECT.md:83`），有重複＝C3 不成立。check 圖或 action 圖也出現在**其他函式**（例如 `FrontlineBaseLevelUp` 的 `1753454523555.png` 也用於 `FrontlineBaseRecycleRoomUpdateEnter`）不影響本 FLOW 的判定，不構成 C3 不成立，僅在 evidence 記一行以供參考；(e) 失敗路徑語意：寫出原函式在第 k 步失敗時的後續行為（原函式多半忽略 `pic_click` 回傳值而繼續下一步）與 FLOW 的行為（`run_flow` 在第一個失敗步驟即回傳 False）之間的全部差異，逐項列出；函式尾段（FLOW 之後的 `GetRewardClick`／收尾點擊／`BackTitle()` 等）在 `run_flow` 回傳 False 時仍須照原樣執行，不得被短路，否則 C3 不成立；(f) `recover` 參數：`run_flow(FLOW, recover)` 在 `detect_stage` 回 -1 時會呼叫 `recover()`（`common.py:748` 起），而函式起手時畫面多半沒有任何到達標記，所以**每次正常 run 都會走 recover**。`recover` 必須在正常路徑上與原函式既有的起手動作完全重合（例如原函式 FLOW 前已有 `FrontlineBaseEnterBase()`，則把它當 `recover` 並移出 FLOW 之前的位置，擇一）；不得既保留原起手呼叫又另傳 `recover`，造成正常 run 多執行一次（例如多一次 `exists(...,45)` 最壞多等 45 秒並進入 `BackTitle()` 迴圈），否則 C3 不成立；
  C4 盲點序列規模（可由程式碼數出，不使用 log 次數當判準）：函式內有 ≥3 個以 `method="wait"` 並**明確寫出** `delay=` 的盲點步驟（未寫 `delay=` 而走預設值者不計），其 Σ delay ≥30 秒，列出算式與行號。**C4 衡量的是「FLOW 在中途被打斷後重入時可跳過的固定等待」，不是正常 run 的省時**——C3(b) 要求 `delay` 不變，所以正常 run 省 0 秒；evidence 與 STATE 用語不得把 C4 稱為時間收益。log 證據只作為排序輔助資訊，不是 C4 的成立條件；
  C5 不屬於「不做」清單，且不在使用者 WIP hunk 範圍內（起草時 WIP 為 :36、:42 兩處，皆在第 49 行之前）；
  C6 冪等性與不可逆動作：(a) 每個 FLOW 步驟必有獨立的 `check`，且 `check` 一律為零等待裸 `exists(<圖>, 0)`（保留原 `region=`），不得點擊、不得等待、不得用 `pic_click(method="find")`（探測週期每次都會截圖，檢查表群組 4）；action 側不得用 `method="find"` 取代需要真點擊的步驟（群組 11）；(b) 若函式含購買／消耗／升級等不可逆步驟，須先寫出「FLOW 在中途恢復重入時，該步驟不會被重複執行」的理由（對應到 `detect_stage` 從尾往頭掃、只會重做尚未到達的步驟），寫不出理由＝C6 不成立。
不做（out-of-scope，記錄不處理；稽核仍逐函式分類，但 disposition 固定為 defer 或 accept，不得為 fix；若稽核發現其中某項其實是最佳候選，只能記錄在 finding，不得改）：
  - F2 `InfinitePass`／`InfinitePassGetCheck`（使用者 2026-08-29 裁示先記錄不修）、`InfiniteEnter`（`BackTitle()` 迴圈＋`savelog(1,'InfinitePass','enter fail')`，見 `items/todo-1780481669791-infinitepass-location-lead.md`、`items/todo-2026-10-06-backtitle-15min-timeout-after-infinitepass.md`）；
  - `BackTitle()`（停在 諮詢 頁的行為待裁示；也是全域回復入口）；
  - `FinishBattle()`／`TribeTower()`（上限診斷剛部署、觀察中）；
  - `FrontlineBaseGetHeart`／`FrontlineBaseGetHeartStep`／`FrontlineBaseGetHeartPeopleAsk`（`finish + 1` 計數鏈與 F13 待裁示）；
  - `FrontlineBaseRecycleRoomUpdateEnter`／`FrontlineBaseRecycleRoomUpdate`／`FrontlineBaseRecycleRoom`（現有註解 `Nikke.py:511-526` 與 `PROJECT.md:83` 已決定「維持 `StepsRun`——兩個 stage 共用同一張圖」，既有延後決定）；
  - F12 購買系列 `Buy`／`BuyCheck`／`BuyNormalStep`／`BuyNormal`／`BuyPVP`／`BuyDiamond`／`BuyJunk`／`MoneyBuy`／`MoneyBuyStep`／`CloseLevelUpBuy`（不可逆購買，`items/todo-buy-series-f12.md` 待處理）；
  - F10 `InterceptionBOSS`／`InterceptionBOSSin`（`items/todo-interceptionboss-fail-0831-f10.md`）；F11 `PVPchampion`／`PVPchampionCheck`（`items/todo-pvpchampion-fail-0831-f11.md`）；
  - `BalalinkPostClick`／`Balalink`（F17 待裁示）；`MissionSpe*`（限時活動，使用者 WIP；含 F9）；
  - `EnterGame`／`LoginCheck`／`ExitAPP`／`CloseRemoteChrome`（遠端連線層，非遊戲頁面流程）；
  - `libs/common.py` 與 `game-scheduler.ps1` 本身（共用檔案，本 Contract 不改；`detect_stage`／`run_flow`／`StepsRun` 只讀）。
已知殘餘風險（accept，非 finding）：(R1) 靜態驗證與 Jython 編譯通過 ≠ 真實執行正確（`game-shared-change-guard.md` §C：log 不等於遊戲內行為證明）；有 fix 時狀態用語固定為「靜態驗證通過、尚未真實 run 驗證」，O5 未轉綠前不得出現「已修復／已解決／完成」。(R2) `detect_stage` 的 check fallback 會讓沒有獨立 `check` 的步驟 action 在探測時被呼叫（檢查表群組 2）——由 C6(a) 擋住。(R3) 稽核可能得到 0 個 fix，這是合法結果。(R4) 本 Contract 內的數字（58 個 `^def`、11 組、6 項、11 個日期）與起草時 `Nikke.py` sha256＝`6e30e84214dbce1d1c9a114fe50fffcfa8268a689c963a341bc48a2ad0a63d31` 都是起草值；O1 開頭一律重算並與此比對，任一不同代表檔案已被其他 session 改動，**停止執行並重審**，不得自行改數字。(R5) O5 的失敗歸因只限被選函式自己的時間窗，與 `items/todo-2026-10-06-backtitle-15min-timeout-after-infinitepass.md` 等相鄰 todo 不做因果推定、分開記錄（方法論 5）。
文件 commit 政策：`nikke/STATE.md`、`agent/PROJECT.md`、`runtime/PROCESS_LOG.md` 與相關 item 在工作區已有其他 session／先前未 commit 的修改，本 Contract 只改工作區、不 commit（待使用者決定）；只有 `plans/nikke-flow-state-candidate-audit/` 做路徑限定 commit：Contract commit 先於任何觸碰 `targets` 的動作，Evidence commit 在其後，兩者不同 commit（CONTRACT I-1）。遊戲倉 commit 受 AGENT.md 規則 6 約束：**commit 前必須取得使用者在 chat 的明確同意**，未取得則 O3 維持未完成並在最終回報詢問；絕不 push。
執行前閘門（凍結，全部通過才可進入 O1 之後任何寫入動作）：(P1) Nikke 未在執行：`Test-Path <DROPBOX-ROOT>\Game\Ankulua\0AutoLog\RemoteRun_lock.txt` 回 False（此鎖與 PokeCard 共用；若為 True 則停下回報，**不得刪鎖**，AGENT.md 規則 7），且 `Get-CimInstance Win32_Process | Where-Object { $_.CommandLine -match 'Nikke' -and $_.Name -match 'java|sikulix' }` 回 0 筆；(P2) `Skill("game-sikulix-index")` 已載入（§0）；(P3) `ListAgents` 已執行（§A）；(P4) 重算 `Nikke.py` sha256 與 O1(e1) 基線比對，不同則停下重審；(P5) game repo 指令一律 `export GIT_DIR=<GIT-DATA-ROOT>/game-automation.git`、`export GIT_WORK_TREE=<DROPBOX-ROOT>/Game`，路徑用 repo 相對 `Sikulix.dota.v1.4/Sikulix-new/Nikke.sikuli/Nikke.py`（錯路徑回 0 hunk），`git show HEAD:<path>` 同。
執行順序（凍結）：(0) 路徑限定的 Contract commit（`git add plans/nikke-flow-state-candidate-audit/` ＋ `git commit -- plans/nikke-flow-state-candidate-audit/`，不加其他 pathspec）；(1) 閘門 P1–P5 與 O1 稽核（含基線）；(2) 依 O1 結果決定 fix 清單（0 或 1 個）；(3) O2→（取得使用者同意後）O3→O5 觀察（僅在有 fix 時）；(4) O4 文件同步；(5) Evidence 與 Evidence commit。
targets:
  - <DROPBOX-ROOT>/Game/Sikulix.dota.v1.4/Sikulix-new/Nikke.sikuli/Nikke.py
  - project/repeatable/game-automation/nikke/agent/PROJECT.md
  - project/repeatable/game-automation/nikke/STATE.md
  - project/repeatable/game-automation/nikke/runtime/PROCESS_LOG.md
  - project/repeatable/game-automation/nikke/items/todo-nikke-flow-state-candidates.md
  - plans/nikke-flow-state-candidate-audit/**
outcomes:
  - id: O1
    kind: audit
    statement: 動手前窮盡稽核 `Nikke.py` 的 FLOW 適用性與證據基礎，每一項都要有可核對的枚舉與 C1–C6 判定。
    scope: |
      (a) `Nikke.py` 全部 `^def ` 共 58 個（起草時 `grep -c "^def " Nikke.py`＝58；行號見 `grep -n "^def "`）：每個函式一列，欄位＝函式名、行號範圍、C1／C2／C3／C4／C5／C6 各「成立／不成立／N/A＋一句理由」、分類（FLOW 候選／已是 FLOW／不適用／不做清單）、disposition（fix／accept／defer）；
      (b) `sikulix-maintain-checklist.md` 11 組各一列「適用／不適用＋一句理由」，共 11；
      (c) 現有 FLOW 相關程式 6 項：`Nikke.py` 內 `FLOW = [`（1）、`run_flow(` 呼叫（1）、`StepsRun(` 呼叫（1），加 `libs/common.py` 內 `def detect_stage`／`def run_flow`／`def StepsRun`（3），各記錄行號與現行語意；
      (d) log 資訊 11 個日期：2026-10-01、02、03、04、05、06、07、08、09、10、11 各解析一次（≤10-08 用 NAS `<NAS-SMB>\OldData\00 Old Game Log\Record\Nikke_<日期>_Log.txt`，10-09 起優先 NAS、沒有則用本機 `Ankulua\0AutoLog`，10-11 為當日未完日誌；缺檔也算檢查過，但記為 accept finding 並寫明缺哪天）；每日記子字串 `_Nikke_Start`（其後尚有文字，不得用整行相等或行尾錨定）／`_Nikke_End` 的次數（log 行格式為 `HH:MM:SS_<item>_<message>`，不得以裸 `_Start`／`_End` 子字串比對，否則誤中 `BalalinkPostClick_End` 等）、`Failed:` 總數與按樣板圖分組前 5、以及 `Nikke.py` 內 `savelog(` 的**字串字面值**訊息（只取程式碼部分的呼叫；`#` 之後的註解內容不取，例如 :192 整行為註解、:937 為 `def MissionSpe()` 後接註解，只有註解內有 savelog 字樣）在該日主 log 出現的次數（精確比對、大小寫敏感；動態訊息如 `'Enter: '+str(tmp)`、`'switch to:'+str(name)`、`label`、`"visited: "+…` 以固定前綴比對並註明）；使用中的本機日誌（10-10、10-11）讀取當下記錄行數與 sha256 作為快照。此項只提供排序輔助資訊與基線，**不作為 fix 的成立條件**（C4 為靜態判準）；
      (e) 基線 4 項：(e1) `sha256sum Nikke.py`、`git rev-parse HEAD`（起草時 `d274376915d32fdd783b5c5a148a91f2ae536a1a`，領先 origin 3）、`git diff --cached --name-only`（須為空）、`git diff -U0 -- Sikulix.dota.v1.4/Sikulix-new/Nikke.sikuli/Nikke.py` 的全部 hunk 清單（起草時 2 個：`:36 MissionSpeEndDate`、`:42 MissionSpeMissionRepeat`；若不同須如實記錄）；(e2) evidence 載明已 `Skill("game-sikulix-index")`（§0）；(e3) 1 次 `ListAgents` 輸出（§A；工具不可用時改記替代方式，仍算 1 項）；(e4) 閘門 P1 兩個指令（`Test-Path` 與 `Get-CimInstance`）的原始輸出。
    verification: evidence 的 `checked` 等於 (a)58＋(b)11＋(c)6＋(d)11＋(e)4＝90，且逐項列出枚舉產物（函式表檔案、逐日解析輸出、grep 輸出、hunk 清單、閘門輸出）。O1 開頭先重算 (a)(b)(c)(d) 的總量，與上列不同＝停止並重審（R4）。判定規則：(1) (a) 的 58 列必須全部有 C1–C6 欄位，缺一列即 RED；(2) 凡 C1–C6 全部「成立」且分類非「不做清單」者，disposition 才可為 fix，且 **fix 總數不得超過 1**；有多個符合者，依「C4 靜態等待加總秒數大者優先、同分取呼叫頻率高者（grep 呼叫端數）」選 1 個，其餘 defer 並寫明排序依據；(3) 凡 C1–C6 有任一「不成立」，不得為 fix；「不做清單」函式的 disposition 只能 defer 或 accept 並寫明對應的待裁示／已裁示來源檔；(4) C4 的算式必須引用 `Nikke.py` 實際行號與參數，不得只寫結論；(5) C2 的「標記圖已存在」要用 `ls` 逐一核對檔案實際存在（不是看程式碼字串）；(6) 稽核表須有一條 accept／defer finding 指向 `items/todo-infinitepassgetcheck-undefined.md`（`InfinitePassGetCheck` 是被呼叫但未定義，58 列內無此 def）；(7) 被選為 fix 的函式必須**已有**自己的 `start` 標記（例如 `savelog(1,'<函式名>','start')`），否則不得為 fix（O5 需要它界定時間窗，本 Contract 不新增標記）；(8) 若被選為 fix 的函式需新增任何 `savelog` 標記，須先 `grep -c` 確認該字串在 `Nikke.py` 內唯一（否則 log 計數混淆）；本 Contract 預設**不新增**標記（C3(c)）。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 對 O1 中 disposition=fix 的函式（0 或 1 個）完成 FLOW 改寫並靜態驗證。若 O1 沒有 fix，本 outcome 以「N/A：O1 fix 數＝0，`Nikke.py` sha256 與 O1(e1) 相同」成立（此為條件式成立，不是修復）。有 fix 時須同時成立：(a) FLOW 步驟數與原函式導覽頁面數相同、點擊順序與每次點擊的圖／參數逐一相同（before／after 對照表）；(b) 每個步驟都有獨立 `check`，符合 C6(a)；(c) 註解只有 1 行指標 `# plans/nikke-flow-state-candidate-audit（2026-10-11）：<不超過 15 字>`（群組 1）；(d) 函式簽名、回傳值語意、所有呼叫端行為不變，或差異全部列出並在 O1 中已有對應 finding；(e) 原有 `savelog` 失敗標記字串全部保留（C3(c)）；(f) C6(b) 的重入理由已寫入 evidence。
    verification: (1) 編輯前**立即**複製現行 `Nikke.py` 到 scratchpad 並記 sha256（須等於 O1(e1) 記錄值；不同要停下查明）；(2) 改動後 `diff` before vs after，只出現該函式範圍內的行，行號落在 O1 記錄的函式範圍；若 O1 fix 數為 0，`sha256sum Nikke.py` 與 (1) 相同；(3) Jython `compile()` 檢查通過（沿用 `plans/nikke-finishbattle-cap-capturepic/evidence/jy_compile.py`），**且附一個故意語法錯誤的負向對照回 `SyntaxError`**；(4) before／after 步驟對照表（原頁面數＝FLOW 步驟數；逐步列出 action 圖檔名、check 圖檔名與來源（C3(d)）、第 k 步失敗時的原行為與 FLOW 行為（C3(e)）、`recover` 與原起手動作的對應（C3(f)）、`targetOffset`／`similar`／`sec`／`delay`／`click_away` 參數）逐項相同，對不上即 RED；(5) 11 組檢查表逐組「適用／不適用＋理由」寫入 evidence（群組 2、4、8、11 為必適用，另須回答群組 3、5 是否牽涉）；(6) 呼叫端清單（`grep -n` 該函式名）逐一確認回傳值用法沒變，列出行號；(7) `savelog(` 字串前後 `grep` 比對：before 的失敗標記字串集合 ⊆ after。
  - id: O3
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 僅在 O2 有實際程式碼改動時：取得使用者在 chat 的明確同意（AGENT.md 規則 6）後，在 game-automation repo 產生一個只含該函式改動的獨立 commit，使用者在 `Nikke.py` 的未 commit WIP（起草時 2 個 hunk）在 commit 後仍完整保留在工作區，且不 push。O2 無改動時，本 outcome 以「N/A：遊戲倉沒有新 commit（`git rev-parse HEAD` 與 O1(e1) 基線相同）」成立。有改動但尚未取得使用者同意時，本 outcome 為未完成（RED），不得略過。
    verification: 【commit 前】(G0) 使用者同意的 chat 原文引用於 evidence；(P1) 重驗 Nikke 未在執行。【commit 前閘門，任一項不過就不 commit、停下記錄】(G1) `git diff --cached --name-only` 在 `update-index` 之前為空；(G2) scratchpad 的「HEAD＋本次改動」版本與工作區 `Nikke.py` 做 `diff`，結果恰好等於 O1(e1) 記錄的 WIP hunk，不得有額外差異；(G3) commit 前一刻 `git rev-parse HEAD:<path>` 的 blob 等於做快照時記錄的 blob；(G4) 路徑一律用 repo 相對路徑，commit 不加 trailing pathspec；遊戲倉 `core.autocrlf=true`，`git hash-object` 一律加 `--no-filters`（或走 stdin），並在 evidence 記錄 `git ls-files --eol -- <path>` 輸出；流程照 `evidence/o3-commit.sh` 範本與檢查表群組 6 全部步驟。【commit 後】`git show --stat` 只有 `Nikke.py` 1 個檔案、insertions／deletions 與 O2 diff 的行數一致；`git diff -U0 -- <path>` 的 hunk 清單與 O1(e1) 完全相同（WIP 保留）；`git status -sb` 仍為 `ahead` 且沒有 push；commit message 末行為 `Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>`。
  - id: O4
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: nikke 專案文件同步（不使用 MEMORY；只改工作區、不 commit）：(a) 新增 `items/todo-nikke-flow-state-candidates.md`，記錄 O1 的候選排序、每個 defer 的理由與解除條件、`被動等待觀察`欄（有 fix 時：下次真實 run 要核對的 log 標記與預期；沒有 fix 時寫明 0 個候選）；(b) `agent/PROJECT.md` §9 程式碼修復索引在有 fix 時新增 1 列（行號對照改動後 `Nikke.py`、commit＝O3 hash 或「未 commit」），無 fix 時不新增；(c) `STATE.md` 待辦列與一行狀態（用語固定為「稽核完成」「靜態驗證通過、尚未真實 run 驗證」或「0 個候選」，不得出現已修復／已解決）；(d) `runtime/PROCESS_LOG.md` 新增一節（目標／做了什麼／結果／未完成）。
    verification: 【編輯前基線】4 個既有文件各存編輯前複本到 scratchpad 並記 sha256；每個檔案**實際編輯前一刻**再算一次 sha256 與複本比對，不同（其他 session 同時在改）則先重做基線並在 evidence 註明；【編輯後逐項】(a) 新 item 存在且含 O1 全部 fix／defer 的函式清單（與 O1 函式表逐列一致）；(b) 無 fix 時 `PROJECT.md` 與基線逐字相同，有 fix 時只比基線多恰好 1 列且 commit 欄等於 O3 hash（或明載「未 commit」）；(c) `STATE.md` 與基線 diff 只含上述一列／一行，且新增行 `grep -n "已修復\|已解決"` 為 0 筆；(d) PROCESS_LOG 只在檔尾新增一節，既有內容 diff 為 0 行刪除。四個檔案的 `git status --short` 與編輯前狀態相比，只多出本次修改，不新增其他檔。
  - id: O5
    kind: fix
    audit_ref: O1
    covers: real-run-verification
    statement: 僅在 O2 有實際程式碼改動時：改動後 Nikke 排程**首次真實執行並跑到該函式**的 log 中，觀察到 (i) 該函式的 `start` 標記、(ii) 該函式的 FLOW 步驟依預期順序進行，且在時間窗內沒有 `Failed:`／`WhileForceBreak`。時間窗**一律以 `HH:MM:SS` 時間戳判定，不得用行序**（`Nikke.py:62-66` 的 `savelog` 在檔案已存在時把新行插入索引 0，主 log 是新行在上）：窗＝[該函式 `start` 標記行的時間戳, 下一個函式第一個 `savelog` 行的時間戳)；同一份 log 有多個 start 時各自成窗；時間戳相同的行歸入窗內並註明；跨午夜須註明所屬日期；evidence 貼出窗的兩個端點原文與窗內全部 `Failed:`／`WhileForceBreak` 行（或「窗內 0 行」）。（`Failed:` 行只有圖檔名、沒有函式名，不得用圖名 grep 全檔，圖名可能被其他函式共用）、(iii) 該函式後續的函式照常往下執行（run 乾淨結束）。在觀察到之前，本 outcome 維持未完成（RED／pending），整份 Contract 不得宣稱完成。**有 fix 時本 session 的結束狀態＝PENDING**（O5 未轉綠，且 O3 可能待使用者同意）：最終回報必須明寫待完成項與下次要看的 log 標記，不得以重試或放寬標準湊成全綠，也不得用「已修復／已解決／完成」用語。O1 fix 數＝0 時，本 outcome 以「N/A：無程式碼改動，無需真實 run 驗證」成立。
    verification: 有 fix 時 evidence 引用真實 run log 原文行（日期＋時間戳＋原文）逐項對應 (i)(ii)(iii)，並註明 log 只是代理指標、不等於遊戲內行為證明（`game-shared-change-guard.md` §C）；若該函式含不可逆動作（C6(b)），另列該動作未被重複執行的 log 依據。沒有真實 run 的 log 原文＝RED，不得以靜態驗證代替。無 fix 時 evidence 為「O1 fix＝0」一行，並指向 O2 的 sha256 相等證據。
completion: all outcomes GREEN

## Evidence        <- 執行後追加；上方 Contract 區塊未修改（追加前後該區塊逐字相同）

日期：2026-10-11　執行者：subagent af47ec2fcc5a035b4（主 session「Nikke 日誌檢查與失敗記錄 [b9c749]」所派）
狀態用語：稽核完成；0 個候選；fix＝0；`Nikke.py` 無任何改動。不宣稱已修復／已解決／完成。使用者與 QA 的執行後審查尚未進行。

### E0. 執行順序與結果一覽

| 步驟 | 內容 | 結果 |
|---|---|---|
| ① 閘門 P1–P5 | Nikke 未在執行、skill、ListAgents、sha256、git 環境變數 | 通過（P1 與 ListAgents 為重跑，見 E7 誠實聲明） |
| ② O1 稽核 | 58 函式表＋11 組檢查表＋6 項 FLOW＋11 日 log＋4 項基線 | checked＝90（58＋11＋6＋11＋4） |
| ③ 決定 fix | 漏斗：C4 通過 5 列→其中 3 列屬「不做」清單→剩 LevelUp、SimulationRoomBattle→兩者皆有不成立項 | fix＝0 |
| ④ O2 | 無 fix | N/A（O1 fix＝0） |
| ⑤ O3 | 無 fix | N/A（O1 fix＝0）；未建立、未執行 `o3-commit.sh`；未 commit、未 push |
| ⑥ O4 | 文件同步 | 見 E4 |
| ⑦ O5 | 無 fix | N/A：無程式碼改動，無需真實 run 驗證 |

### E1. O1 稽核（outcome → verification → evidence）

| 子項 | 數量 | 驗證方式 | 證據檔（`evidence/`） |
|---|---|---|---|
| (a) 58 個 `^def` 函式表 | 58 | 每列 C1–C6＋分類＋disposition；以腳本重算列數、分類數、disposition 數 | `o1-a-function-table.md`（§1 函式表、§1.1 統計、§8 複核）、`o1-a-table-selfcheck.txt`、`o1-a-structure-count.txt`（C4 的行號與參數計數）、`o1-a-c4-count.txt`、`o1-a-c2-ls.txt`（C2 的 `ls` 核對） |
| (b) 檢查表 11 組 | 11 | 逐組「適用／不適用＋理由」 | `o1-b-checklist.md` |
| (c) FLOW 相關 6 項 | 6 | `grep -n` 行號與現行語意（`Nikke.py` 3 項＋`common.py` 3 項） | `o1-c-flow-items.txt` |
| (d) log 11 個日期 | 11 | `_Nikke_Start`／`_Nikke_End` 子字串、`Failed:` 總數與前 5 名、savelog 字串字面值次數 | `o1-d-log-parse.txt`、`o1-d-savelog-literals.txt`、`o1-d-levelup-windows.txt`（LevelUp 窗口，以 `HH:MM:SS` 判定、不用行序） |
| (e) 基線 4 項 | 4 | (e1) sha256、HEAD、staged 為空、hunk 清單；(e2) skill；(e3) ListAgents；(e4) P1 兩指令輸出 | `o1-e-baseline.txt` |
| 合計 | 90 | 58＋11＋6＋11＋4 | 上列各檔 |

函式表統計（`o1-a-table-selfcheck.txt`）：
- 分類：FLOW 候選 2（`FrontlineBaseLevelUp`、`SimulationRoomBattle`）、已是 FLOW 1（`FrontlineBaseRecycleRoomUpdateEnter`）、不適用 23、不做清單 32。
- disposition：fix 0、defer 30、accept 28。
- C4 成立的 5 列：`FrontlineBaseGetHeartStep`（Σ delay 60）、`FrontlineBaseLevelUp`（84）、`PVPchampionCheck`（30）、`SimulationRoomBattle`（30）、`MissionSpe`（80）。其中 `GetHeartStep`、`PVPchampionCheck`、`MissionSpe` 在「不做」清單（C5 不成立）。
- 58 列編號 1..58 各出現一次（腳本複核為 True）；腳本抓到的 63 列＝58 函式列＋§6 排序 5 列，後者不計入統計。

判定規則 1–8 的逐項對照見 `o1-a-function-table.md` §7：
- (1) 58 列都有 C1–C6。
- (2)(3) fix 數 0，沒有「C1–C6 全成立」的函式。
- (4) C4 算式皆引用 `Nikke.py` 行號與參數。
- (5) C2 以 `ls` 核對（`o1-a-c2-ls.txt`）。
- (6) `InfinitePassGetCheck` 呼叫但未定義，記為 finding F-1，指向 `items/todo-infinitepassgetcheck-undefined.md`。
- (7)(8) 無被選為 fix 的函式，故不適用；本稽核未新增任何 `savelog` 標記。

### E2. 候選判定的依據（為何 fix＝0）

唯一通過 C4 且 C5 成立的真候選是 `FrontlineBaseLevelUp`（`Nikke.py` L581–600，6 個 `sec=14, delay=14, click_away=True` 的 wait 步驟，Σ delay＝84 秒）。詳見函式表 §3。

| 判準 | 結果 | 理由 |
|---|---|---|
| C1 | 成立 | 前 3 步為 3 個不同畫面（PNG 逐張 Read，見 §3.2） |
| C2 | 不成立 | S4（toggle）與 S5（自動選擇）沒有「點擊後」專屬標記圖；本 session 無法遠端截圖／裁圖 |
| C3 | 不成立 | 6 步形式無法為 S4／S5 建立唯一 check；改成 4 stage 需合併同頁步驟，頁面數等價（C3(a)）無法證明 |
| C4 | 成立 | 6 個明寫 `delay=14`，Σ＝84 秒（只衡量重入時可跳過的固定等待，不是正常 run 的省時） |
| C5 | 成立 | 不在「不做」清單，不在 WIP 範圍（WIP 在 :36、:42） |
| C6 | 不成立 | (a) S4／S5 無法寫零等待 check；(b) toggle 非冪等、「開始增強」為消耗動作，寫不出重入理由 |

`SimulationRoomBattle`（L762–798）：C1 不成立（三個分支的「確認」裁圖外觀相同）、C3 不成立、C6 不成立；規則 7 不成立（自己的 `start` savelog 在 L763 被註解）；主流程 L1313 已註解、0 個活躍呼叫端。disposition＝accept。

未放寬 C1–C6；未為了湊出 1 個 fix 而改判。

### E3. Findings 與 disposition（各自分開記錄，不合併因果）

| # | Finding | disposition |
|---|---|---|
| F-1 | `InfinitePassGetCheck` 在 L249 被呼叫但未定義 | defer（既有 `items/todo-infinitepassgetcheck-undefined.md`，使用者 08-29 裁示先記錄不修） |
| F-2 | `SimulationRoom` L1313 已註解、0 個活躍呼叫端，`SimulationRoomBattle` 在正式排程下不可達 | accept（只記錄） |
| F-3 | `FrontlineBaseGetHeart` L501 `finish + 1` 為無作用運算式 | defer（既有 `items/todo-frontlinebasegetheart-finish-never-increments-loop-exhausts-cap.md`） |
| F-4 | `FrontlineBaseLevelUp` 在 10-01～10-11 的 log 有 4 個早晨窗口（10-02 05:37:19、10-04 06:15:26、10-06 05:43:09、10-07 05:50:07）各出現同一組 5 筆 `Failed:`，其餘 15 個窗口 0 筆；失敗截圖皆為前哨基地的基地頁。不推定因果、不延長 timeout | defer（被動觀察，記在新 item） |
| F-5 | `GetHeartStep`、`PVPchampionCheck`、`MissionSpe` 通過 C4 但屬「不做」清單 | defer（只記錄） |
| F-6 | 本機 10-11 04:41 的 captures（`044115_1753454523555.p.png`、`044142_1753454475275.p.png`）停在好友對話框；Contract 外觀察，不推定與任何函式有因果 | defer（只記錄） |
| F-7 | `FrontlineBaseRecycleRoomUpdateEnter` 現有 FLOW 的 3 個 stage 沒有 `check` 欄位（既有決定，屬「不做」清單） | defer（既有 `items/todo-f16-recover-path-passive-verification.md`） |
| F-8 | `SimulationRoomBattle` 自己的 start 標記在 L763 被註解 | accept（只記錄） |

每個 finding 都有 disposition（fix 0／accept 2／defer 6）。

### E4. O4 文件同步（只改工作區，未 commit，未使用 MEMORY）

編輯前基線複本在 scratchpad `flowaudit\docbase\`；每個檔案實際編輯前一刻已重算 sha256，與基線相同（記錄於 `o4-edit-log.txt`）。

| 檔案 | 編輯前 sha256 | 編輯後 sha256 | 變更 |
|---|---|---|---|
| `items/todo-nikke-flow-state-candidates.md` | 不存在 | 新增檔（70 行、CRLF） | defer 30 與 accept 28 的函式名逐一核對皆在檔內；新檔對「已修復／已解決」0 筆 |
| `STATE.md` | `2ce173cf…66ddb` | `dd890702…47da2a` | diff 恰好 2 行新增（21a22、119a121）、0 行刪除；新增行 0 筆「已修復／已解決」；CRLF 保持（CR 139＝LF 139） |
| `agent/PROJECT.md` | `379ce18b…2c563` | `379ce18b…2c563` | 逐字相同（無 fix，不新增 §9 列） |
| `runtime/PROCESS_LOG.md` | `ce43147b…cc78` | `9b3cff87…7ba767` | 檔尾新增 1 節（17 行）、0 行刪除；原 131392 bytes 前綴以 `cmp` 確認逐位元組相同；新增行 0 筆「已修復／已解決」 |

`git status --short`（workflow-backup，限 nikke 目錄）編輯前後比對：新增的只有 `?? items/todo-nikke-flow-state-candidates.md`（本次建立）；`STATE.md`、`runtime/PROCESS_LOG.md` 在編輯前已是 ` M`（含他人未 commit 修改），編輯後仍是 ` M`。比對時另出現 ` M USER-PROMPT.md` 與 `?? runtime/evidence/2026-10-07-backtitle-timeout/`；兩者的 mtime 分別是 2026-10-01 與 2026-10-08，早於本次執行，不是本程序建立（基線檔只存了前 29 行，所以比對時顯得為新增）。詳細輸出：`o4-baseline-gitstatus.txt`、`o4-edit-log.txt`。

### E5. O2／O3／O5 的 N/A 證據（O1 fix＝0）

- O2：`Nikke.py` sha256 於稽核結束時重算＝`6e30e84214dbce1d1c9a114fe50fffcfa8268a689c963a341bc48a2ad0a63d31`，與 O1(e1) 基線相同。
- O3：遊戲倉 `git rev-parse HEAD`＝`d274376915d32fdd783b5c5a148a91f2ae536a1a`，與 O1(e1) 基線相同，沒有新 commit。沒有向使用者取得 commit 同意，也沒有需要；未建立也未執行 `evidence/o3-commit.sh`；未 push。
- O5：O1 fix＝0，無程式碼改動，無需真實 run 驗證。
- 唯讀檔：`libs/common.py` sha256 仍為 `fd26317ef65f665b148d23a00e73e0c232e562b13a138b5636ffe2eb54050fec`；遊戲倉 `git status` 對 `Nikke.py` 仍只有使用者原本的 WIP 修改（` M`，hunk 為 :36、:42，未動）；`game-scheduler.ps1` 的 ` M` 是稽核前就存在的狀態，本程序未碰。

### E6. 靜態驗證通過（0 個候選）的範圍

本次是純靜態稽核（讀碼、`ls`、`grep`、讀 PNG、解析 log）。沒有改 `Nikke.py`，所以沒有 Jython `compile()` 檢查與負向對照可跑；沒有真實 run 觀察，也不需要。所有「log 觀察」只是代理指標，不等於遊戲內行為證明（`game-shared-change-guard.md` §C）。

### E7. 誠實聲明與未涵蓋項

1. P1 與 `ListAgents` 的「session 開頭原始輸出」在 context 壓縮後未保留；`o1-e-baseline.txt` 記的是 2026-10-11 15:35 與 15:41 的重跑輸出（結果與基線一致，但不是開頭那次的原始輸出）。
2. C1 的 PNG 判讀只涵蓋漏斗內的函式與外觀相近的函式（函式表 §0、§4）；其餘函式的 C1 判定來自程式碼結構與已讀過的圖，不是逐張開圖。
3. `Failed:` 窗口只給出時間與圖檔順序，不給因果推論（F-4）。
4. 新 item 檔 `items/todo-nikke-flow-state-candidates.md` 用 CRLF，同資料夾其他 item（例如 `todo-infinitepassgetcheck-undefined.md`）是 LF；只是換行風格不同，未改成一致。
5. O4 的 `STATE.md`、`runtime/PROCESS_LOG.md` 與其他 session 的未 commit 修改共存於同一工作區，未 commit，是否 commit 待使用者決定。
6. Evidence commit（執行順序 (5)）本程序沒有做：本程序不 commit；`plans/nikke-flow-state-candidate-audit/evidence/` 與本節都在工作區、未進 git。

### E8. PENDING／被動觀察

- 沒有 fix，所以沒有「下次真實 run 要核對的 log 標記」。
- 被動觀察（記在新 item）：若之後要重啟 `FrontlineBaseLevelUp` 的 FLOW 化，先看 `FrontlineBaseLevelUp_start` 之後同一窗口內第一筆 `Failed:` 是否仍為 `1753454523555.png`，並取得該次失敗當下的截圖（時間窗以 `HH:MM:SS` 判定，主 log 新行在上）。這是觀察建議，不是因果推定。
- 解除 `FrontlineBaseLevelUp` defer 的條件：(1) 取得 S4、S5 點擊後的畫面截圖；(2) 新增「使用消耗道具」開關狀態圖（新裁圖須使用者同意）；(3) 使用者裁示「開始增強」的重入語意；(4) 另立 Contract。

### E9. 執行後審核補記（2026-10-11，只追加，不改上方任何已 commit 的文字）

執行後審核（同一 executor subagent，唯讀）結論：**核准**；fix＝0、0 個候選成立；`Nikke.py`、`common.py` sha256 不變；commit 順序 81d14cc（Contract）早於 9464b98（Evidence）。以下為其提出、須補記的措辭與限制：

1. **D1（E2／E3 與函式表 §3 對 `FrontlineBaseLevelUp` C6(b) 的措辭過度）**：上文「toggle 非冪等」「next 按鈕點擊前就可見」是推論，不是觀察——全程沒有增強頁 S4／S5 點擊後的截圖。`1777959815126.png`（S4）看起來是關閉狀態的開關，點擊走 `targetOffset(38,-1)`、log 相似度 0.7，重複點擊是否冪等無法由現有證據判定；`1777960070810.png`（開始增強）是灰階裁圖，也可能只在狀態改變後才出現。**更正後的立場：C6(b) 在無增強頁截圖下無法驗證，不列為決定性理由；決定性理由只有 C2（資料夾內無任何「到達該頁」標記圖）與 C3(d)（標記不得是該步自己的按鈕）。** fix＝0 的結論不變。
2. **D2（C1 覆蓋缺口）**：函式表 49 列的 C1 用「結構」或 N/A† 判定，沒有逐張 Read PNG。採用的解讀：O1 規則 (1) 只要求每列有 C1–C6 欄位；C1「畫面不同」只在要把 C1 判為「成立」時才需要 PNG 證據，而 <3 次點擊（結構上不可能成立）與 C4 已為 F 的函式，在連言判準下 C1 是否被判讀不影響 disposition。這仍是對 Contract C1 字面的覆蓋缺口，不是已補齊。
3. **D3**：P1／`ListAgents` 為重跑輸出（E7 第 1 點），原始輸出已不可補回；維持揭露。
4. **D4**：F-4 引用的 NAS 失敗擷圖（`053939_1753454523555.p.png`）只以路徑＋檔名＋時間記錄，沒有複本進 evidence。
5. **E7 第 6 點已過時**：Evidence commit 已由 controller 以 path-limited 方式做成（`9464b98`，14 檔，僅 `plans/nikke-flow-state-candidate-audit/` 之下）；該 commit 未 push。
6. 審核未驗證項目（照實列出）：`RemoteRun_lock.txt` 在 `Nikke.sikuli` 與 `Ankulua\0AutoLog` 兩處都查無檔，故僅為「無任何刪除指令的證據」，不是「已驗證未被動」；`TAXONOMY.md`／`CONTRACT.md`／`game-shared-change-guard.md` 未逐條對照；11 日 log 解析未逐日重跑（只核對結構與樣本）。
