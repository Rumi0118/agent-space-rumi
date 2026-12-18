# gf2-dispatch-milestone-state-flow（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/gf2-dispatch-milestone-state-flow`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/gf2-dispatch-milestone-state-flow/`（68 個文字檔）。
- 未帶入：19 個圖片或超過 1 MB 的檔案，原件留在已封存的舊備份資料夾。
- 個資已換成佔位符。

---

## Contract        <- 執行前寫定，之後不得修改
objective: 使用者 2026-10-17 裁示把 `GF2.py` `LivingRoom()` 派遣里程碑迴圈（四個里程碑點擊→確認鍵 `exist`→`dx == 355` 診斷區塊→`GetRewardClick()`）「改寫成 state flow 的方式」，並走 `/project-run`。改寫目標：迴圈體不再「依序盲點」，而是用本 repo 既有的 `FLOW = [{"name","check","action"}]` ＋ `common.run_flow()` 慣用法，把每個里程碑拆成明確步驟；其中對「物品詳情」彈窗這個已被實測蓋住對話框的畫面狀態，改成「看畫面有沒有彈窗→有才關、並記下是在哪個階段發現的」。其餘既有副作用（點擊、等待、存證、診斷）逐項保留，不新增領取動作。本案不宣稱任何領取結果。
授權範圍裁示（QA 第 1 輪 D3、第 2 輪 M1；2026-10-17 以 AskUserQuestion 詢問使用者）：本案新增的**唯一**新點擊是「彈窗存在時點該彈窗自己的關閉鈕 X」。問題原文：「state flow 改寫要不要讓程式在偵測到『物品詳情』彈窗時，點彈窗自己的 X 把它關掉？（這是遊戲內新增的點擊；不會點領取鈕）」，選項為「只偵測不點」與「偵測並關閉彈窗」。使用者回答（逐字）：`能夠確實把遊戲任務完成就可以了`。
  解讀與限度（照實寫）：使用者沒有逐字選任一選項，回答的標準是「能確實把遊戲任務完成」；關閉彈窗是較可能讓任務往完成走的選項（假說，未驗證；只偵測不點則不會讓畫面狀態改變），所以本案採「偵測並關閉彈窗」（`open`／`after-scroll`／`after-reward` 三階段 `do_close=True`，`after-claim` 仍只記 log＋存幀、不點）。這個解讀是推論，不是使用者逐字選了選項 2；已在回報中明說，使用者若要改回只偵測，退路是把三個階段的 `do_close` 改 `False`，S2／S3／S4／S5／S8 期望序列相應改成無點擊。本案仍**不**點捲動後可能出現的領取鈕，也不新增領取動作（使用者先前「選項 2 尚未授權」所指的領取鈕點擊維持未授權）。
  時序：`GF2.py` 是 folder mode，**本案不 commit，但改檔後下一次排程啟動就會生效**；因此本案執行 O3 前已取得上述裁示，且回報會明講「新點擊已上線在工作區」。
使用者原話（逐字，執行時 USER-PROMPT.md 必須逐字記入）：
  - 兩行：第一行 `把有問題的片段改寫成 state flow的方式`、第二行 `走 /project-run`
inherits: project/repeatable/game-automation/gf2/items/todo-livingroom-dispatch-confirm-optional-wait.md（2026-10-16／10-17 各節：第十二、十三次存幀觀察）；plans/gf2-livingroom-dispatch-weekly-claim（O3 的真實輪次 GREEN 條件，本 Contract 不改它、不宣稱它）；plans/gf2-dispatch-scroll-diagnostic-frame（本次要改寫的 `dx == 355` 診斷區塊的來源）；plans/gf2-dispatch-click-frame-and-capturepic-path（`_DispatchM%d` 存證的來源）。
0.5 治理桶判斷：屬既有 `project/repeatable/game-automation/gf2/`（沿用，不新建）。
起草時已讀到的事實（執行時 O1 重新核對，不符就登記 finding，不得改寫這裡遷就輸出）：
  (i) 里程碑迴圈現況在 `GF2.py:245-256`（`for dx in (31, 139, 247, 355)`；`pic_click(Pattern("1764309017387.png").targetOffset(dx,49), sec=10, method="wait", random_click=False)` 失敗就 `break`；`_DispatchM%d` 存證；確認鍵 `1764694778770.png` `method="exist", sec=10, delay=3`；`dx == 355` 時 `hover(Location(960, 560))`→`wheel(WHEEL_DOWN, 3)`→`sleep(1)`→`_DispatchScroll` 存證；`GetRewardClick()`），迴圈外 `:256` 是 `_DispatchClaimed` 存證、`:257-259` 是 else 分支、`:260` 是 `BackTitle()`。
  (ii) 「物品詳情／複合建材／庫存 574」彈窗在 `_DispatchClaimed` 畫面蓋住「本週派遣收益」對話框，不只出現在有診斷區塊的輪次：`evidence`（`plans/gf2-dispatch-scroll-diagnostic-frame/evidence/obs-20261016-1859/`）內診斷區塊部署**之前**的 `prev-1015-2327_DispatchClaimed.png`（10-15 23:27）與 `prev-1016-0629_DispatchClaimed.png`（10-16 06:29）同樣有該彈窗。所以彈窗不是診斷區塊的 `hover`／`wheel` 單獨造成的；它出現在 `_DispatchM355`（沒有彈窗）與 `_DispatchClaimed`（有彈窗）之間的哪一步，**目前沒有證據**。本案不編因果，改在流程內分階段偵測並存幀來取得證據。
  (iii) `GetRewardClick()` 的 4 個樣板圖（`1753837175128`、`1753840890885`、`1754361946024`、`1765280699141`）是「點擊空白處關閉／點擊任意位置繼續」文字條；確認鍵 `1764694778770.png` 是「領取」鈕。現有樣板圖中沒有任何一張能辨識「物品詳情」彈窗，所以改寫需要新增 1 張樣板圖。
  (iv) 彈窗畫面（全螢幕 1920x1080）：標題「物品詳情」約 x498–615、y308–340，標題左側有橘色豎條（約 x481–488），關閉鈕 X 約在 (1432, 324)；對話框自己的標題「本週派遣收益」約在 y248–280、自己的 X 約在 (1388, 263)，兩個 X 形狀相近，所以**不**為 X 另外裁樣板圖（會誤配對話框自己的 X，那個 X 會關掉整個對話框），改用「彈窗標題樣板圖 ＋ `targetOffset` 指向相對的 X 位置」。
  (v) `common.run_flow(FLOW, recover)`（`libs/common.py:748`）語意：先 `detect_stage` 由後往前呼叫每步的 `check`，全部為假則（以普通等級）寫 `unknown stage`、呼叫 `recover()`、再偵測一次，仍為假就從第 0 步全跑；任一步的 `action` 回傳假值就 `return False`。`GF2.py:317-343` 的 `MarketEnterFree` 已有「`check` 一律 `lambda: False`（沒有正向畫面標記）」的先例。
  (vi) 另有 `libs/common.py` 被 Nikke／GF2／PokeCard 共用：本案**不動** `common.py`。
部署事實（起草時快照，執行時以活的狀態為準）：`SKL\GF2.bat` 是 `runsikulix.cmd -r ..\GF2.sikuli`（folder mode），工作區 `.py` 與 `.sikuli` 資料夾內的 PNG 就是部署版，改檔即生效於下一次啟動。起草時實測：java／javaw 行程有 Nikke 與 Ankulua 的 run 與沒有 `-r` 的空白 SikuliX IDE（PID 以當時為準，不得擅自終止）；鎖檔 `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\RemoteRun_lock.txt` 內容只有 `lock`、不記錄持有者，所以持有者一律用編輯前的行程列表（P1）判斷。
已知殘餘風險（accept，非 finding）：(a) 本案所有驗證都是**離線**的（讀碼、離線樣板比對、stub 單元測試、Jython 編譯），不是真實輪次；改寫後的流程在真實遊戲上是否有效、彈窗是否真的被關掉、領取鈕是否出現或被點到，**都沒有驗證**，要等下一輪真實輪次；真實輪次的領取結果屬 `plans/gf2-livingroom-dispatch-weekly-claim` O3（仍 RED），本 Contract 不含、不改、不宣稱它；(b) 滾輪經 Chrome 遠端桌面是否有效沒有證據（沿用 `dx == 355` 診斷區塊，逐字保留）；(c) 彈窗關閉後，對話框第 4 列領取鈕是否可見、是否在可視範圍外，仍是未驗證假說；本案**不**去點捲動後可能出現的領取鈕（使用者選項 2，尚未授權）；(d) 離線樣板比對只能證明「在已存的畫面裡不誤配」，不能證明零誤配；(e) 彈窗若關不掉，後續確認鍵 `exist`（`sec=10`）可能仍找不到、下一個里程碑點擊也可能被彈窗擋住，行為與現況相同，預期不會更糟（未驗證），也沒有被驗證會變好；(f) 流程順序與存證畫面的行為差異（見下方「行為差異揭露」）；(g) 其他物品的「物品詳情」彈窗，其寬度與 X 位置沒有證據，`targetOffset(883,0)` 只用「複合建材」彈窗驗證，別種彈窗可能點偏。
行為差異揭露（QA 第 1 輪 D4、D5）：
  - 流程順序（每個里程碑；`[新]`＝本案新增的步驟，其餘為原有副作用 a1–a10 逐字保留）：里程碑點擊(a2) → `_DispatchM%d` 存證(a3) → `[新]` 彈窗探測＋關閉（階段 `open`） → 確認鍵 `exist`(a4) → `[新]` 彈窗探測，**只記 log＋存幀、不點**（階段 `after-claim`，放在 `hover`／`wheel` 之前，用來分辨彈窗是在捲動之前就在、還是捲動之後才出現） → （僅 `dx == 355`）`hover`(a5) → `wheel`(a6) → `sleep`(a7) → `_DispatchScroll` 存證(a8) → `[新]` 彈窗探測＋關閉（階段 `after-scroll`；非 `dx == 355` 的里程碑沒有捲動，這個階段緊接在 `after-claim` 之後） → `GetRewardClick()`(a9) → `[新]` 彈窗探測＋關閉（階段 `after-reward`）；迴圈結束後 `_DispatchClaimed` 存證(a10)。與現行順序的差異只有 4 個新增探測步驟。
  - `_DispatchClaimed` 與 `_DispatchScroll` 兩張存證畫面的內容會改變：彈窗會在這兩次存證之前被關掉（`open`、`after-scroll` 階段），所以新的 `_DispatchScroll`／`_DispatchClaimed` 畫面**不再等同**先前 3 輪觀察到的畫面；「彈窗出現過」的證據改由 `_DispatchPopup` 存幀與 `dispatch popup found at <階段>` log 行承擔。比對新舊輪次的存證時不得把兩者當同一種畫面。
  - log：`run_flow` 每個里程碑會寫 1 行普通等級 `unknown stage`（每輪 4 行，進主 log）；detail log 每個里程碑另有 `check`／action 行（8 步 FLOW：`detect_stage` 被呼叫 2 次各寫 8 行 `check`，加 `unknown stage`、`unknown after recover`、8 行 `run`，約 26 行／里程碑；以 S1 stub 實測行數入 evidence）；`MarketEnterFree` 已有同樣行為，`sop-run-validate` 把 `unknown stage` 列為觀察訊號，所以後續 log review 要把它當預期輸出而不是異常，並在 item 追加節寫明。
  - 時間：沒彈窗時每次探測等 `exists` 的 1 秒，每個里程碑 4 次、每輪 16 次，約多 16 秒。
Commit 政策：`GF2.py` 與新增的樣板圖都在 game-automation repo（`GIT_DIR=<GIT-DATA-ROOT>/game-automation.git`、work tree `<DROPBOX-ROOT>/Game`），`GF2.py` 有先前累積的未 commit 修改（起草時 `git diff -U0` 12 個 hunk），AGENT 規則 6：commit／push `GF2.py` 要先問使用者，所以本 Contract **不 commit `GF2.py`、不 commit 新增的 PNG、不 push**，執行完在回報裡問使用者；只 commit workflow-backup 內的 plans／專案文件（pathspec、不 push；該 repo 的 index 與其他 session 共用，且起草時已有他人的未 commit 修改，所以一律先 `git diff --cached --stat` 確認只含本案路徑才 commit），這類文件 commit 依使用者既有的「commit 只是備份、不要問」指示直接做。commit 順序固定為三段：(i) Contract-only commit（只含 `plans/gf2-dispatch-milestone-state-flow/gf2-dispatch-milestone-state-flow.md`，Evidence 區塊仍為「尚未執行」）→ (ii) 文件同步 commit（item／STATE／PROCESS_LOG／USER-PROMPT）→ (iii) Evidence commit（Evidence 區塊與 `evidence/` 檔案），用 `git log --name-status` 驗證；Contract commit 必須早於任何 targets 內其他檔案的修改與 commit。
targets:
  - <DROPBOX-ROOT>/Game/Sikulix.dota.v1.4/Sikulix-new/GF2.sikuli/GF2.py
  - <DROPBOX-ROOT>/Game/Sikulix.dota.v1.4/Sikulix-new/GF2.sikuli/gf2-itemdetail-title.png
  - project/repeatable/game-automation/gf2/STATE.md
  - project/repeatable/game-automation/gf2/USER-PROMPT.md
  - project/repeatable/game-automation/gf2/items/todo-livingroom-dispatch-confirm-optional-wait.md
  - project/repeatable/game-automation/gf2/runtime/PROCESS_LOG.md
  - plans/gf2-dispatch-milestone-state-flow/**
outcomes:
  - id: O1
    kind: audit
    statement: 動手前窮盡盤點改寫的影響面、既有副作用的保留、證據畫面、既有慣用法、名稱可用性、樣板圖可行性與規則符合性。
    scope: |
      grep 一律在 Git Bash 下、於 `<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new` 執行，evidence 逐字貼出指令與原輸出。起草時（2026-10-17）量到的數字寫在括號內，只是預期值；執行時以實際輸出為準，不符就登記為 finding（不得改寫預期值遷就輸出）。(f3) 例外：Detail 目錄的 PNG 數會隨時間變動，以執行時實測為準、不為此登記 finding。
      (a) 現行片段 10 項副作用，逐項寫「對應到新流程的哪一個步驟（或哪個函式）、是否逐字保留」，一項都不得沒有對應：a1 `for dx in (31, 139, 247, 355)` 迴圈與四個值；a2 里程碑點擊 `pic_click(Pattern("1764309017387.png").targetOffset(dx,49), sec=10, method="wait", random_click=False)` 與「失敗就 `break`」；a3 `_DispatchM%d` 存證；a4 確認鍵 `exist`（`sec=10, delay=3`，找不到不中斷）；a5 `hover(Location(960, 560))`；a6 `wheel(WHEEL_DOWN, 3)`；a7 `sleep(1)`；a8 `_DispatchScroll` 存證（只在 `dx == 355`）；a9 `GetRewardClick()`（4 個 `exist` 點擊）；a10 迴圈後 `_DispatchClaimed` 存證（迴圈外，必須完全不動）。再加一句：迴圈前的 `entered` 取得、`_DispatchPageIn` 存證、else 分支、`BackTitle()` 不在改寫範圍。另須附一張 a1–a10 的「改寫前順序／改寫後順序」對照表（順序以上方「行為差異揭露」為準，逐步標示新增的 4 個探測步驟與 a1–a10 的位置），入 `evidence/o1-audit.md`。
      (b) 證據畫面：`ls plans/gf2-dispatch-scroll-diagnostic-frame/evidence/obs-2026*/*.png` 全部（預期 13 張），逐張用 `Read` 開圖，寫「對話框有／無、物品詳情彈窗有／無」；不得只看檔名推測。
      (c1) `grep -rn --include=*.py -E 'run_flow\(|detect_stage\(' . | grep -v '/_archived/'`（預期 20 列），逐列列出；(c2) `grep -rn --include=*.py -E 'FLOW *= *\[' . | grep -v '/_archived/'`（預期 11 列），逐列列出；(c3) `grep -rn --include=*.py -E '"check": *lambda: *False' . | grep -v '/_archived/'`（預期 3 列），逐列列出，確認「check 一律 False」是既有先例而不是新發明。
      (d) 新程式碼會用到的 7 個名稱，逐一在 `GF2.py`／`common.py` 找到定義或匯入的列：`Pattern`、`exists`、`sleep`、`time`、`common.write_log`、`common.CapturePic`、`common.run_flow`。
      (e) 讀碼 7 項，各寫一句結論並附行號：e1 `pic_click` 接受 `Pattern(...).targetOffset(...)`；e2 `method="wait"` 找不到時回傳值；e3 `method="exist"` 找不到時回傳值；e4 `random_click=False` 的行為；e5 `run_flow` 在所有 `check` 為假時的步驟（`unknown stage`／`recover()`／從 0 全跑）；e6 `run_flow` 在 `action` 回傳假值時的行為；e7 `write_log` 的 `normal` 與 `detail` 兩種等級各寫去哪（`unknown stage` 是普通等級，會進主 log）。
      (f1) 樣板圖裁切規格：以 `evidence/obs-20261017/205336_DispatchScroll.png` 為來源（Java `ImageIO` 讀圖與像素掃描，不連遠端），寫出標題圖形的實際外接框、擬裁區域（起草估計 x478..620、y306..342，即 142x36，中心約 (549, 324)）、X 圖形的實際外接框，以及 `targetOffset` 的計算（預期約 (883, 0)）——共 1 項。(f2) 對 (b) 的 13 張畫面逐張做離線比對（預期 13 列）：有彈窗者必須得高分且位置一致；沒有彈窗者必須是低分。(f2b) 額外負樣本：`plans/*gf2*/evidence/**/*.png`，排除 `plans/gf2-dispatch-scroll-diagnostic-frame/evidence/obs-*`（已在 (b)）與本案自己的 `evidence/`（起草時 `find` 得 6 張：`gf2-livingroom-dispatch-weekly-claim/evidence/crop-milestones.png`、同目錄 `frames/pre-0928-230239_wait-failed.png`、`pre-0929-065112_wait-failed.png`、`pre-0929-211247_wait-failed.png`、`gf2-market-weekfree-tier-selected-check/evidence/1791303854742.png`、`template_selected_crop_from_1001_620_140_210x43.png`），執行時凍結清單；每張須 `Read` 開圖並判斷有／無彈窗，預期全部為「無」，得分必須 < 0.90（預期 6 列）。(f3) 對 `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\Detail\*.png` 全部逐張比對（起草時 417 張，會隨時間變動，**以執行時實測為準**）：O1 開頭先凍結清單與 sha256（`evidence/o1-f3-sha256.txt`，`sha256sum` 輸出，列數即 scope 總量），之後 (f3) 與 O2 重跑都只對這份凍結清單比對，之後新增的檔案不計入、不為此登記 finding；**每一張都要比對、不得抽樣**；列出最高分前 10 名與所有 ≥ 0.90 的列；**每一個 ≥ 0.90 的命中都必須 `Read` 開圖，判斷是「真彈窗」或「誤配」並寫明理由**。(f4) 真彈窗框必須全數命中：凍結清單內檔名含 `_Dispatch` 的**全部** PNG（起草時 14 張：`062551_DispatchPageIn`、`062553_DispatchM31`、`062625_DispatchM139`、`062655_DispatchM247`、`062727_DispatchM355`、`062740_DispatchScroll`、`062802_DispatchClaimed`，以及 `205143`～`205355` 對應的 7 張；執行時凍結）逐張 `Read` 開圖判斷有／無彈窗（不論比對分數高低，不得只開高分的）；判斷為「有」者，比對分數必須 ≥ 0.95 且位置與 (f1) 預期相差 ≤ 2 px。(f5) 同對話框、無彈窗的對照框必須為低分：`062727_DispatchM355.png`、`062553_DispatchM31.png`（Detail 內，起草時已確認存在）逐張 `Read` 確認無彈窗，且分數 < 0.90。(f6) 比對 API 與正向對照：使用 SikuliX jar 內的 `org.sikuli.script.Finder`（以 `BufferedImage` 建構、`find(Pattern(...).similar(0.50))` 取最高分那一筆，指令全文入 evidence；最高分低於 0.50 找不到時記為「<0.50」，視為低分）；比對前先做正向對照（樣板對它自己的來源畫面，必須得約 1.0 且位置為裁切原點）；來源圖任一邊小於樣板（142x36）時該張記為 `SKIP-SMALL`（仍計入 checked，註明尺寸，不得當作通過分數）；讀不出的檔案記為 `UNREADABLE`（仍計入 checked，須逐筆登記 finding）。
      (g) `agent/AGENT.md` §3 規則 1–8 與 §2 P1–P3 共 11 項，逐項寫「適用／不適用＋理由」，至少明確判斷：規則 3（禁止硬編碼 `click(Location(...))`：新流程不新增任何寫死座標的**點擊**，既有 `hover(Location(960, 560))` 非點擊且逐字保留）、規則 4（不遠端探測）、規則 6（commit／push `GF2.py` 先問）、規則 7（不宣稱「已修復」）。
      (h) `commands/sikulix-maintain-checklist.md` 11 組逐組「適用／不適用＋一句理由」。
      (i) 5 項：i1 已 `Skill("game-sikulix-index")`；i2 一次 `ListAgents` 輸出（判斷是否有同儕 session 在動 `GF2.py`，用 `git status`／mtime 佐證）；i3 閘門快照：`Get-CimInstance Win32_Process` 篩 java／javaw 的 CommandLine，與 `RemoteRun_lock.txt` 存在與否與內容；i4 `GF2.py` 編輯前基線：整份複製為 `evidence/GF2.py.before`、`git diff -U0 -- GF2.sikuli/GF2.py` 全文存檔（預期 12 個 hunk）、CR／LF／TAB 數（起草時 CR=0、LF=785、TAB=0，以執行時量到的為準）、sha256（起草時 `a072bfe9566385cab910c3ef1fa7851259f62817934cd94db7819651dcd3f5ac`，不符就停下登記，因為可能有別的 session 改過）；i5 `git status --short -- GF2.sikuli libs` 輸出。
      O1 須登記的 findings（每筆都要 disposition）：F-1 彈窗在診斷部署前（10-15 23:27、10-16 06:29）已出現，來源步驟未知＝accept（本案以分階段偵測＋存幀取得證據，不編因果）；F-2 `check` 一律 `lambda: False`，沒有正向畫面標記，行為上是「順序步驟＋一個依畫面條件動作的彈窗步驟」，是 `MarketEnterFree` 先例的弱型態，不是「觀察→轉移」迴圈＝accept；F-3 只新增 1 張標題樣板圖、關閉鈕用 `targetOffset` 相對定位而不另裁 X 樣板（避免誤配對話框自己的 X）＝accept；F-4 離線比對不等於實機，無法證明零誤配＝accept；F-5 彈窗關閉後領取鈕是否可見未知、本案不點捲動後的領取鈕＝accept；F-6 滾輪經遠端桌面是否有效沒有證據、steps=3 是估計值（沿用）＝accept；F-7 `GF2.py` 有 12 個既有未 commit hunk、新 PNG 為未追蹤檔，本案都不 commit＝accept；F-8 為了把多句動作放進 `FLOW` 的 `lambda`，需新增 2 個模組層函式（`DispatchPopupClose`、`DispatchScrollDiag`）＝accept；F-9 `run_flow` 每個里程碑會寫 1 行普通等級的 `unknown stage` 到主 log（每輪 4 行，`MarketEnterFree` 已有同樣行為）及約 26 行 detail log（以 S1 stub 實測為準），後續 log review 要把它當預期輸出而非異常＝accept；F-10 每個里程碑多 4 次 `exists(彈窗標題, 1)`，沒彈窗時各等 1 秒，每輪約多 16 秒＝accept；F-11 `agent/PROJECT.md` CODE INDEX 行號過時（沿用前案 F-5）＝defer（不在本案 targets）；F-12 授權範圍：本案新增「點彈窗自己的 X」這個新點擊，依 Contract 開頭「授權範圍裁示」處理（使用者回答 `能夠確實把遊戲任務完成就可以了`，未逐字選選項；採「偵測並關閉」是推論），退路是三階段 `do_close=False`；改檔後下一次排程啟動即生效（folder mode）＝accept（於回報明確告知）；F-13 `_DispatchScroll`／`_DispatchClaimed` 存證畫面內容因彈窗被提早關閉而改變，不可與前 3 輪畫面等同比較＝accept（item 追加節寫明）；F-14 `check` 一律 `lambda: False` 是 `MarketEnterFree`（`GF2.py:317-343`）先例的**弱型態**，是刻意取捨（沒有可靠的「步驟已完成」正向畫面標記），行為上等同「順序步驟＋依畫面條件動作的彈窗步驟」＝accept（與 F-2 合併記錄時須兩筆都有 disposition）；F-15 PNG 命名：依 llm-wiki `game-automation-system.md` 第 224–227 行的 `<game>-<element>.png` 慣例命名為 `gf2-itemdetail-title.png`；起草時 `GF2.sikuli/` 內沒有任何 `gf2-*.png`（只有數字檔名 PNG、`SpecialEnter1.png`），本檔是第一個；O1 (c) 時執行 `ls GF2.sikuli/gf2-*.png`，預期「無輸出」，連同 wiki 行號入 evidence，且 `GF2.py` 以檔名 `gf2-itemdetail-title.png` 引用（資料夾模式下 Pattern 以檔名在 `.sikuli` 資料夾找）＝accept；F-16 其他物品的彈窗寬度與 X 位置沒有證據，`targetOffset(883,0)` 只用複合建材彈窗驗證＝accept（殘餘風險 (g)）；F-17 `_DispatchPopup` 存幀檔名不含階段，同一秒的兩次存幀（`after-claim` 與 `after-scroll` 在非 `dx == 355` 的里程碑緊接）會被 `CapturePic` 的 `shutil.move` 覆蓋，只剩最後一張＝accept（以 log 行為準）。其餘 grep／讀碼／離線比對發現的問題逐筆登記，預期值與實際輸出不符也要登記。
    verification: evidence 的 `checked` 等於 (a)10＋(b) 實際張數＋(c1)＋(c2)＋(c3) 實際列數＋(d)7＋(e)7＋(f1)1＋(f2) 實際張數＋(f2b) 實際張數＋(f3) 凍結清單張數＋(g)11＋(h)11＋(i)5（(f4)(f5) 是 (f3) 內既有檔案的額外判斷，不重複計入 checked；起草時預期 10＋13＋20＋11＋3＋7＋7＋1＋13＋6＋417＋11＋11＋5＝535，以實際輸出為準），逐項列出枚舉（指令與原輸出、逐張畫面判斷、逐列 grep、逐名稱定義列、逐項讀碼結論、逐組判斷、逐張離線比對分數、`ListAgents` 輸出、基線數字與全文檔案路徑）；任一項缺漏、或 `checked` 與 scope 總量對不上即 RED；每個 finding 必須有 disposition（fix／accept／defer 之一）。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 在 `GF2.sikuli/` 資料夾新增樣板圖 `gf2-itemdetail-title.png`（命名依 `<game>-<element>.png` 慣例；來源與裁切區域依 O1 (f1)，預期 x478..620、y306..342 即 142x36；用 Java `ImageIO` 從存下的畫面檔裁切，不連遠端、不操作螢幕），**不修改、不覆蓋、不刪除任何既有 PNG**。這是新程式碼（O3）要用的唯一新資源，必須在 `GF2.py` 被改之前就位、驗證完。
    verification: 【編輯前】(P1) `Get-CimInstance Win32_Process` 篩 `java.exe`／`javaw.exe` 的 CommandLine，不得有含 `-r ..\GF2` 的行程，輸出原文入 evidence；`gf2-itemdetail-title.png` 事先不存在（`ls` 輸出入 evidence）。【編輯後】(1) 裁切指令（Jython 腳本全文）與輸出：寬高必須與 O1 (f1) 的規格相同、檔案存在、`sha256`、位元組數；(2) 用 `Read` 開出裁好的圖，內容必須是「橘色豎條＋物品詳情」標題，不可含彈窗內容文字以外的雜物；(3) 離線比對重跑：把 O1 (f2)、(f2b)、(f3)（凍結清單）、(f4)、(f5) 的比對再對**實際落地的檔案**（不是記憶體中的裁切）整批重跑，結果檔入 evidence；通過條件（兩條都要成立，缺一即 RED）：(甲) **真彈窗全數命中**——O1 (b)(f4) 判斷為有彈窗的每一張，最高分 ≥ 0.95 且位置與 (f1) 預期相差 ≤ 2 px；(乙) **零誤配**——凍結清單內每一張判斷為「沒有彈窗」的畫面（含 (f2b)、(f5) 與 (f3) 內所有未被判為真彈窗的檔案），最高分 < 0.90（0.90 就是 O3 程式碼裡的 `similar` 值）；(f3) 內任一個 ≥ 0.90 的命中都已 `Read` 開圖並分類為真彈窗或誤配，誤配數必須為 0，若有誤配就依 finding 流程處理（重裁，或在 O3 調高 `similar` 值並在 evidence 寫明，之後整批重跑），不得略過、不得以「誤配得分低於某閾值」之外的理由放行；`SKIP-SMALL`／`UNREADABLE` 項目不算通過分數，須各自登記 finding；(4) 落點檢查：對**每一張**判為真彈窗的畫面（O1 (b)(f4)，不只來源畫面），以「標題圖形比對位置的中心 ＋ `targetOffset`」算出落點，用像素掃描與 `zoom` 圖證明落點在**彈窗**自己的 X 圖形外接框內、且與對話框自己的 X（約 (1388, 263)）距離 > 100 px，`targetOffset` 的最終整數值寫入 evidence（O3 逐字使用這組值，預期約 (883, 0)）；(5) 既有檔案未動：`git status --short -- GF2.sikuli` 與 O1 (i5) 比對，只多一個 `?? GF2.sikuli/gf2-itemdetail-title.png`；(6) 編輯完成後再執行一次 P1 並入 evidence。
  - id: O3
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: |
      `GF2.py` 兩處修改，其餘逐字不變：
      (甲) 在 `GetRewardClick()` 與 `FinishMission()` 之間新增 2 個模組層函式。版面：原本 `GetRewardClick()` 的最後一行（`GF2.py:109`）之後有 1 個空白行（`:110`）再接 `def FinishMission():`（`:111`）；新增後依序為「`:109` → 原空白行 → `def DispatchPopupClose` 整段 → 1 個空白行 → `def DispatchScrollDiag` 整段 → 1 個空白行 → `def FinishMission():`」，即新增 11＋1＋7＋1＝20 行（`DispatchPopupClose` 11 行、`DispatchScrollDiag` 7 行，各自後接 1 個空白行），縮排 4 個空格，不新增其他空白行。`0.90` 與 `883, 0` 以 O1／O2 實測的最終值為準，寫入 evidence。（本區塊在 Contract 檔內為了 YAML `|` 縮排多縮 6 個空格；重建預期檔時必須先把每行開頭 6 個空格去掉，再取出程式碼。）
      ```
      def DispatchPopupClose(stage, do_close=True):
          # plans/gf2-dispatch-milestone-state-flow（2026-10-17）：偵測物品詳情彈窗並記下是在哪個階段發現的；do_close=True 才點彈窗自己的 X
          if exists(Pattern("gf2-itemdetail-title.png").similar(0.90), 1):
              common.write_log("[LivingRoom] dispatch popup found at " + stage, "detail")
              common.CapturePic(str(time.strftime('%H%M%S'))+"_DispatchPopup")
              if do_close:
                  common.pic_click(Pattern("gf2-itemdetail-title.png").similar(0.90).targetOffset(883,0), sec=10, method="wait", random_click=False)
                  sleep(1)
                  if exists(Pattern("gf2-itemdetail-title.png").similar(0.90), 0):
                      common.write_log("[LivingRoom] dispatch popup still present after close at " + stage, "detail")
          return True

      def DispatchScrollDiag():
          # plans/gf2-dispatch-scroll-diagnostic-frame（2026-10-16）：捲動後存證（原樣搬入 FLOW）
          hover(Location(960, 560))
          wheel(WHEEL_DOWN, 3)
          sleep(1)
          common.CapturePic(str(time.strftime('%H%M%S'))+"_DispatchScroll")
          return True
      ```
      (乙) 把 `LivingRoom()` 內 `for dx in (31, 139, 247, 355):` 迴圈的**迴圈體**（原 `GF2.py:246-255`，從 `if not common.pic_click(Pattern("1764309017387.png")...` 到 `GetRewardClick()`）換成下列內容（`for` 那一行、迴圈外的 `_DispatchClaimed` 存證、else 分支、`BackTitle()` 逐字不變；縮排 12 個空格起）：
      ```
                  # plans/gf2-dispatch-milestone-state-flow（2026-10-17）：每個里程碑改 FLOW；彈窗依畫面狀態偵測／關閉
                  FLOW = [
                      {
                          "name": "OpenMilestone",
                          "check": lambda: False,  # 沒有「這個里程碑已點過」的正向畫面標記
                          "action": lambda:
                              common.pic_click(Pattern("1764309017387.png").targetOffset(dx,49), sec=10, method="wait", random_click=False)
                              and (common.CapturePic(str(time.strftime('%H%M%S'))+"_DispatchM%d" % dx) or True), # plans/gf2-dispatch-click-frame-and-capturepic-path（2026-10-15）：點擊後存證
                      },
                      {"name": "ClosePopupAfterOpen", "check": lambda: False, "action": lambda: DispatchPopupClose("open")},
                      {"name": "Claim", "check": lambda: False, "action": lambda: (common.pic_click("1764694778770.png", sec=10, method="exist", delay=3) or True)},
                      {"name": "ProbeAfterClaim", "check": lambda: False, "action": lambda: DispatchPopupClose("after-claim", False)},
                      {"name": "ScrollDiag", "check": lambda: False, "action": lambda: dx != 355 or DispatchScrollDiag()},
                      {"name": "ClosePopupAfterScroll", "check": lambda: False, "action": lambda: DispatchPopupClose("after-scroll")},
                      {"name": "GetReward", "check": lambda: False, "action": lambda: (GetRewardClick() or True)},
                      {"name": "ClosePopupAfterReward", "check": lambda: False, "action": lambda: DispatchPopupClose("after-reward")},
                  ]
                  if not common.run_flow(FLOW, lambda: None):
                      break
      ```
      行為對照（O1 (a) 逐項核對）：里程碑點擊失敗＝`OpenMilestone` 回傳假值＝`run_flow` 回傳 `False`＝`break`（與原 `if not pic_click: break` 相同）；確認鍵找不到不中斷（`or True`，與原本相同）；`hover`／`wheel`／`sleep`／`_DispatchScroll` 只在 `dx == 355` 且相對順序與原本相同（確認鍵之後、`GetRewardClick()` 之前）；`GetRewardClick()` 仍在每個里程碑之後。行為差異＝4 個彈窗探測步驟（`open`、`after-claim`、`after-scroll`、`after-reward`；無彈窗時各等 `exists` 的 1 秒、不點擊、不存證；`after-claim` 即使偵測到也只記 log＋存幀、不點），完整順序與存證畫面的改變見上方「行為差異揭露」。`FLOW` 每個里程碑重建一次（`dx` 以閉包取值、立即執行，沒有延遲呼叫），`recover` 傳 `lambda: None`。
    verification: 【編輯前閘門】(P1) 同 O2，不得有含 `-r ..\GF2` 的行程，輸出原文入 evidence；O2 必須已 GREEN（樣板圖已就位）。【編輯後核對】(1) **位元組級比對**：用腳本由 `evidence/GF2.py.before` ＋ 上述 (甲)(乙) 兩段文字（以 O2 最終值代入；先去掉 Contract 檔內 `statement: |` 區塊每行開頭 6 個空格）重建「預期檔」，`cmp` 預期檔與實際 `GF2.py` 必須一致，輸出入 evidence；預期檔建構腳本全文入 evidence。**(甲)(乙) 必須同時、一次寫入**：先把完整預期檔寫成暫存檔，再以一次檔案取代（`mv`／`cp`）覆蓋 `GF2.py`，不得先改 (乙) 才補 (甲)，也不得分兩次編輯，避免任何時刻 `GF2.py` 引用尚未定義的函式；(2) `git diff -U0 -- GF2.sikuli/GF2.py` 與 O1 (i4) 基線比對：除了這兩處的新增／刪除行與位於其後各 hunk 的 `@@` 行號平移外，其餘 `+`／`-` 行逐字相同（列出差異清單）；hunk 總數必須由基線的 12 變成 13（(甲) 新增 1 個獨立 hunk；(乙) 位於既有 `@@ -233,3 +233,24 @@` 那個 hunk 內，不新增 hunk），若不是 13 要寫出原因；(3) 行尾與 tab：CR 0→0、TAB 0→0、LF 差值＝(甲) 新增 20 行＋(乙)（新增行數－被取代的 10 行：原 `GF2.py:246-255`）（寫出算式；起草時 (乙) 新增 19 行，預期 785＋20＋9＝814，以實際為準）；(4) Jython 編譯：用 SikuliX 自帶的 Jython（`java -cp D:\Tools\sikulixide-2.0.5.jar org.python.util.jython <jy_compile.py> <file>`，沿用 `plans/gf2-dispatch-click-frame-and-capturepic-path/evidence/jy_compile.py`）編譯 before／after，after 必須 `COMPILE_OK`，另跑一次縮排錯誤的負向對照必須報錯；這只驗語法，不驗名稱；(5) 名稱可用性：新程式碼的每個名稱對照 O1 (d) 的列，寫出對應 evidence 行；(6) **stub 單元測試**（Jython，離線，不連螢幕，不 `import` 專案任何 `libs`、不載入也不產生 `$py.class`）：測試腳本以**純文字**從實際落地的 `GF2.py` 取出 `def DispatchPopupClose` 到 `def FinishMission` 之間的文字（含兩個函式）與 `LivingRoom()` 內 `for dx in (31, 139, 247, 355):` 那一行（同樣從 `GF2.py` 實際文字取出，一併證明 a1）加上其下 `FLOW = [` 起到 `break`（`if not common.run_flow` 的下一行）止的迴圈體文字（先去掉共同縮排，並把迴圈體包在該 `for` 之內，因為迴圈體含 `break`），另從 `libs/common.py` 以純文字取出 `detect_stage` 與 `run_flow` 兩個函式的原文（它們內部呼叫不帶前綴的 `write_log`，所以命名空間必須同時提供全域 `write_log` 與 `common.write_log`，兩者寫入同一個記錄），一併用 `exec` 放進有 `exists`／`Pattern`（含 `.similar`／`.targetOffset` 鏈）／`sleep`／`hover`／`wheel`／`Location`／`WHEEL_DOWN`／`time`／假 `common`（`pic_click`、`CapturePic`、`write_log` 皆記錄呼叫，`run_flow`／`detect_stage` 用上述原文）／假 `GetRewardClick` 的命名空間，記錄呼叫序列與 log 行。假 `exists` 的狀態模型：彈窗從某個指定階段開始「可見」，並且一直可見，直到假 `pic_click` 收到帶 `targetOffset(883,0)` 的彈窗 Pattern 之後才變成不可見（S8 則設為點了仍可見）；目前階段由假 `write_log` 收到 `run ClosePopupAfterOpen`／`run ProbeAfterClaim`／`run ClosePopupAfterScroll`／`run ClosePopupAfterReward` 這類 `run <步驟名>` 行時更新（不用「第幾次呼叫 `exists`」，因為關閉後還有一次 `exists(…,0)` 重探測）。S2、S3、S5、S8 以 `dx=31` 跑，S4 以 `dx=355` 跑，S1 與 S6、S7 以四個 `dx` 全跑。驗 8 種情境：S1 全程無彈窗——每個里程碑的序列依序為 [里程碑點擊, `_DispatchM%d` 存證, 彈窗探測(`open`), 確認鍵 `exist`, 彈窗探測(`after-claim`),（僅 `dx == 355`：`hover`, `wheel`, `sleep`, `_DispatchScroll` 存證）, 彈窗探測(`after-scroll`), `GetRewardClick`, 彈窗探測(`after-reward`)]，去掉 4 次彈窗探測後與 O1 (a) 的原序列完全相同，並把 S1 的 detail log 行數、`unknown stage` 行數（每里程碑 1 行、共 4 行）記入 evidence；S2 彈窗在 `open` 階段出現——寫出 `dispatch popup found at open`、存 `_DispatchPopup`、點擊 `targetOffset(883,0)` 的 Pattern、關閉後再探測一次，之後的步驟照常；S3 彈窗在 `after-claim` 階段才變成可見（之前不可見）——`after-claim` 探測步驟本身寫 `dispatch popup found at after-claim`＋存 `_DispatchPopup`，且該步驟內**沒有任何點擊**（斷言只限這一步）；由於彈窗持續可見，下一個 `after-scroll` 步驟必須偵測到並點擊關閉（寫 `found at after-scroll`、點 `targetOffset(883,0)`），之後 `after-reward` 不再偵測到；S4 彈窗在 `after-scroll` 階段出現（`dx == 355`）——寫出 found 並點擊關閉，且 `_DispatchScroll` 存證發生在這次探測**之前**；S5 彈窗在 `after-reward` 階段出現——寫出 found 並點擊關閉；S6 里程碑點擊失敗——該里程碑只有 1 次點擊嘗試、之後無任何其他呼叫、迴圈整個中止（與原 `break` 相同）；S7 `dx == 355` 以外的三個里程碑沒有任何 `hover`／`wheel`／`_DispatchScroll`；S8 彈窗關閉後仍在——寫出 `still present after close at <階段>`、流程仍往下走。另加兩項斷言：(i) 在每個情境，`detect_stage` 呼叫各步 `check` 時，假物件的呼叫紀錄在 `check` 呼叫前後不變（證明 `check` 無副作用）；(ii) 每個情境的 log 行逐行與期望字串相等。8 個情境的腳本全文、期望序列、實際序列、`PASS`／`FAIL` 入 evidence，任一 FAIL 即 RED；(7) 編輯完成後立刻再執行一次 P1，確認編輯期間沒有 GF2 run 啟動；(8) 不 commit `GF2.py`（`git status` 顯示仍為 modified、`git log` 沒有新增 commit）。
  - id: O4
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 文件同步（只動 workflow-backup 內 GF2 專案文件）：(a) `items/todo-livingroom-dispatch-confirm-optional-wait.md` 追加「2026-10-17 派遣里程碑改 state flow」節：改了什麼（事實，含新樣板圖與兩個新函式）、**下一輪真實輪次後去哪看**（`<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\Detail\<HHMMSS>_DispatchPopup.png`、Detail log 的 `dispatch popup found at open|after-claim|after-scroll|after-reward` 與 `still present after close` 行，以及仍存在的 `_DispatchM%d`／`_DispatchScroll`／`_DispatchClaimed`；`_DispatchPopup` 存幀檔名不含階段，同一秒的兩次存幀會被覆蓋只剩最後一張，**階段以 log 行為準**）、判讀注意（`unknown stage` 每輪 4 行是預期輸出；沒有 `_DispatchPopup` 不等於領取成功，只代表那個彈窗標題沒被偵測到；偵測到並關閉也不等於領取；4 個階段中哪個階段首次偵測到彈窗是本案要取得的證據，但**不是**因果結論；`after-claim` 只記 log 不點；新的 `_DispatchScroll`／`_DispatchClaimed` 畫面因彈窗被提早關閉而**不等同**前 3 輪觀察到的畫面；每輪約多 16 秒）、「彈窗在診斷部署前就出現」這個事實與兩張畫面檔名、`GF2.py` 與新 PNG 仍未 commit；(b) `STATE.md` 狀態表新增 1 列，位置在「10-07 更正」列之後、「10-17 21:xx 第十三次」列之前（起草時為第 15 列之前，執行後新列成為第 15 列），比照既有列格式，事實為主、不寫肯定句的「已修復」「已領取」；(c) `runtime/PROCESS_LOG.md` 追加 1 節（保持 CRLF）；(d) `USER-PROMPT.md` 追加使用者 2026-10-17 兩行原話；(e) 以 pathspec 做 workflow-backup 本機 commit（三段順序見 Commit 政策，不 push），不 commit `GF2.py`、不 commit 新 PNG。
    verification: (1) 四個文件 `git diff --numstat` 各只有新增行、0 刪除；(2) 行尾不變：`PROCESS_LOG.md` 維持 CRLF 全檔（執行時重新量，新增後 CR 數＝LF 數＝總行數），其餘三檔 CR=0，用 `perl` 計數；(3) 肯定句用語檢查：對四個文件的**新增行**（`git diff -U0` 的 `+` 行）執行 `grep -n -E '已修復|已解決|已領取|領到了|領取成功|已驗證|修復成功|已完成領取'`，**逐一列出每個命中行**並標記是「否定／限定句」還是肯定句，肯定句數必須為 0；(4) USER-PROMPT 的新增條目：去掉每行開頭的 `> ` 後，引用行必須依序恰為 `把有問題的片段改寫成 state flow的方式`、`走 /project-run` 兩個字串（UTF-8），以 `perl`／`cmp` 逐行 byte 比對，輸出入 evidence；(5) STATE 列位置：用 `sed -n` 取出新列前後各一列，確認新列在「10-07 更正」列之後、「10-17 21:xx 第十三次」列之前；(6) item 追加內容逐項核對：上列 (a) 的 6 個要點（改了什麼、去哪看、`unknown stage` 預期、沒有彈窗存幀不等於成功、診斷前就出現的事實與檔名、未 commit）各自在新增行中找得到，列出行號；(7) 所有 git 指令一律寫明倉庫：workflow-backup 用 `git -C <LEGACY-BACKUP-REPO> ...`；game-automation 用 `git --git-dir=<GIT-DATA-ROOT>/game-automation.git --work-tree=<DROPBOX-ROOT>/Game ...`，路徑寫完整前綴，不依賴 shell 的 cwd；commit 的 `git show --stat`／`git log --name-status` 驗證三段順序 (i) Contract-only → (ii) 文件同步 → (iii) Evidence，每個 commit 只含 targets 內的 workflow-backup 路徑，不含他人 WIP（`git diff --cached --stat` 先確認）、不含 `GF2.py` 與新 PNG；(8) Contract commit 早於其他兩個 commit，且 Contract commit 不含 `evidence/` 檔案。
completion: all outcomes GREEN

## Evidence        <- 執行者填寫；Contract 區塊（上面）不得修改
執行日：2026-10-17 夜～2026-10-18。原始輸出都在 `evidence/`；每項寫「結果＋對應檔案」。**全部是離線驗證；真實輪次沒有跑過這段新程式。**

### O1 稽核 — checked = 550 ＝ scope 總量 550
- 明細與逐項判斷：`o1-audit.md`（findings F-1～F-25，每筆有 disposition）；grep 原文 `o1-greps.txt`；基線 `o1-gate-baseline.txt`、`GF2.py.before`、`GF2.diff-U0.before`（編輯前 12 個 hunk）。
- **550 與 Contract 起草時預期的 535 不同**：Contract 預期 f3 凍結清單 417 張 → 535；實測凍結清單 432 張（Contract 已註明 (f3) 張數隨時間變動）→ 535＋15＝550；表列加總 10+13+20+11+3+7+7+1+13+6+432+11+11+5＝550（`o1-audit.md` 第 23～25 行；先前口頭心算 549 是算錯，以表為準）。以實際列舉為準。
- 偏離與插曲（照實）：
  - F-20／F-23：Jython `Finder` 只在 1.1.0 jar（`Sikulix.dota.v1.4/.../SKL/sikulix.jar`）能跑，2.0.5 jar 報 "System must be 64-Bit"；第一次用路徑字串建 Finder 失敗，改以 1.1.0 jar 執行。
  - F-21：f3 首次執行因 `IIOException` 未被 `except Exception` 接住而提前結束（差 1 張），補跑剩餘檔案後 432 列完整（`o2-match-run.log`）。
  - F-22／F-25：凍結清單中 `GirlsFrontlineWait_Team9.png_2347.png`（O1 時發現）與 `GirlsFrontlineWait_Team1.png_0002.png`（O1 與 O2 之間被 `push-log` 歸檔到 NAS）在原路徑消失，記為 `VANISHED`，仍計入 checked；Team1_0002 改比對 NAS 副本（0.6049，`o2-f3-nas-team1-match.txt`，與 O1 分數相同），Team9_2347 為 GF1 Nox 檔、與 GF2 無關，皆登記 accept。
  - F-24：基線曾兩次嘗試（第一次用錯路徑），兩份都留在 `o1-gate-baseline.txt`。
- O1 結果：GREEN（checked 與 scope 對得上、每個 finding 有 disposition）。

### O2 樣板圖與點擊落點 — GREEN
- 新樣板 `gf2-itemdetail-title.png`：142×36、12492 bytes、sha256 `062943ef…310b`，自 `205336_DispatchScroll.png` 於 (478,306) 裁切（`o2-crop-output.txt`，與 `o1-template-candidate.png` 同 sha）。
- 命中：8 張真彈窗存證畫面全數於 (478,306) 命中，分數 ≥0.9996（`o2-f2-match.txt`、`o2-landing-result.txt`）；f3 活動目錄內另有同名複本 4 張亦命中（共 12 筆 ≥0.9，皆為這 8 張的原檔或複本）。
- 零誤配：其餘所有畫面（f2 13、f2b 6、f3 432、NAS 1）最高分 0.6596（`210647_BossWeeklyFail.png`），遠低於 0.90；0 UNREADABLE／SKIP-SMALL；2 VANISHED（見 O1 F-22／F-25）。
- 落點：`targetOffset(883,0)` → 落在 (1432,324)，在彈窗 X 外接框 (1416,308,1447,339) 內，在對話框 X 外接框 (1373,247,1403,278) 外，距離 54.4 px（`o2-landing-result.txt`）。
- **Contract 修訂（F-18，commit `397efd5`，`contract-amend:`）**：原 O2 (4) 的「與對話框 X 距離 >100 px」在幾何上不可能滿足（落點距對話框 X 中心約 75 px、距其外接框約 54 px），已改為「落點在彈窗 X 外接框內、在對話框 X 外接框外、≥30 px」；零誤配與全數命中的條件沒有放寬。經過記在 Contract 的「修訂記錄」。
- 編輯閘門 P1：`o2-P1-before.txt`、`o2-P1-after.txt`（無 `-r ..\GF2` 行程；空白 IDE PID 11052 未終止）。`o2-git-status.txt`：git 只多出新 PNG 一個未追蹤檔。
- O2 結果：GREEN。

### O3 改寫為 state flow — GREEN（離線）
- 編輯前閘門 `o3-P1-before.txt`、編輯後 `o3-P1-after.txt`：均無 `-r ..\GF2` 行程。
- 編輯方式：先建 `GF2.py.expected`（`o3-build-expected.sh`），`cmp` 一致後原子 `mv`；`o3-after-sha.txt`：sha256 `f950ec7e…6ef9`，CR=0、TAB=0、LF=814（= 785 + 20 + 9）。
- diff：`o3-diff-check.txt` hunk 12→13；`o3-diff-of-diffs.txt` 顯示新舊 diff 的差異只有「新增 `DispatchPopupClose`／`DispatchScrollDiag` 兩個函式」與「派遣迴圈內的原 8 個動作改為 FLOW 的 8 個步驟」，其餘 hunk 只有行號位移。
- Jython 編譯：`o3-jython-compile.txt`：編輯前後皆 COMPILE_OK。**負向對照第一次是 no-op（sed 打在錯的行 117，仍印出 COMPILE_OK，無效）**；改為把第 118 行 `sleep(1)` 縮排縮短後得到 IndentationError，符合預期。
- 名稱：`o3-names.txt`（`exists`、`hover`、`wheel`、`WHEEL_DOWN`、`Location`、`Pattern`、`sleep`、`time`、`common.*` 皆可解析）。
- 離線 stub 測試 `o3-stub-test.py`／`o3-stub-test.txt`：S1～S8 全 PASS（`SUMMARY: S1=PASS … S8=PASS`、`ALL_PASS`）。S1（無彈窗、四個里程碑）：事件 36＝原 8 動作序列 + 16 個 `exists` 探測，log 104 行（4 行 normal `unknown stage` + 100 行 detail）。S6：里程碑點擊失敗時只嘗試一次並中止迴圈（保留原 `break`）。S8：關閉後彈窗仍在 → 記 `still present after close` 並繼續往下走。每個 `check()` 都有副作用監看（violations=[]）。
  - **試跑時發現並修正兩個測試腳本的 bug**（不是程式碼 bug）：hover 記錄成 Location 物件而非其 repr；S8 最後事件斷言誤寫成 `exists(…,1)`，應為 `exists(…,0)`。修正後在 expected 與實際 `GF2.py` 兩份都 ALL_PASS（`o3-stub-test-dryrun-expected.txt` 是修正腳本後對預期檔 `GF2.py.expected` 的 dry-run 結果（修 bug 前的失敗輸出沒有保留）；`o3-no-commit.txt` 內有一行殘缺的「arithmetic LF」標題、無內容，LF 785→814 的算式以 `o3-after-sha.txt` 為準）。
- 不 commit：`o3-no-commit.txt`、`o3-git-status-after.txt`：`GF2.py` 仍為 ` M`，最近 commit 仍是 `8d53785`；新 PNG 未追蹤。LF 785→814。
- O3 結果：GREEN（離線）。

### O4 文件 — GREEN
- commit `652b237`（四個文件，無 `evidence/`，晚於 Contract commit `149084a`／`397efd5`）。檢查 `o4-checks.txt`：numstat 各檔只新增（STATE +1、USER-PROMPT +7、item +10、PROCESS_LOG +7）；PROCESS_LOG CR=860＝LF=860，其餘 CR=0；新增行的肯定句 grep 命中皆在否定句內（逐筆註解）；USER-PROMPT 原話與標準字串逐位元組相同（`o4-userprompt-canon.txt` vs `o4-userprompt-actual.txt`）；STATE 新列在第 15 行；item 指向的行號正確。
- commit 順序：`149084a`（Contract）→ `397efd5`（修訂）→ `652b237`（文件）→ 本 Evidence commit。

### 邊界與限度（照實寫）
- **真實輪次未驗證**：新 FLOW 還沒被真實輪次執行；`_DispatchPopup` 等存證要下一輪才會出現。彈窗出現時機、X 是否真的關得掉、關掉後領取鈕是否可見，都沒有證據。
- **新增的點擊是行為變更**：`DispatchPopupClose` 在偵測到彈窗時會點彈窗右上 X（`targetOffset(883,0)`）。使用者對「能否點 X」的回答是「能夠確實把遊戲任務完成就可以了」，並沒有選定選項；「偵測並關閉」是我的推論。退回只偵測的做法：`do_close=False`（`open`／`after-scroll`／`after-reward` 三處）。
- `GF2.py`（工作區已改、資料夾模式下次 GF2 啟動即生效）與新 PNG 皆**未 commit**（規則 6 要先問使用者）；沒有 push；`common.py` 未動；未終止任何行程。
- 沒有宣稱修復或領取；`plans/gf2-livingroom-dispatch-weekly-claim` 的 O3 仍 RED。

## 修訂記錄
- 2026-10-18 `contract-amend:`（Contract 區塊上方文字不改，修訂只記在此）
  - **缺陷**：O2 verification (4) 的「與對話框自己的 X（約 (1388, 263)）距離 > 100 px」在幾何上不可能滿足。實測（O1 (f1) 像素掃描）：彈窗 X 圖形外接框 x1416–1447／y308–339、對話框 X 圖形外接框 x1373–1403／y247–278；O2/O3 預期的落點 (549+883, 324)＝(1432, 324) 距對話框 X 中心 (1388, 263) 約 75 px、距其外接框最近點 (1403, 278) 約 54 px。兩個 X 本來就只相隔 60～80 px，沒有任何落在彈窗 X 內的點能距對話框 X > 100 px。這是起草時的估算錯誤，不是樣板或座標問題；O1 已登記為 F-18。
  - **取代條件**（只取代 O2 verification (4) 的第二個子條件，其餘（對每一張真彈窗畫面計算落點、落點在彈窗 X 外接框內、`targetOffset` 最終整數值入 evidence）不變）：落點必須「在彈窗 X 圖形外接框內，且在對話框 X 圖形外接框之外」，並把兩個外接框、落點、落點到對話框 X 外接框最近點的實測距離（px）逐張寫入 evidence；該距離須 ≥ 30 px（約為一個 X 圖形寬度，足以讓落點不會因 ±2 px 的比對位置誤差而進到對話框 X 內）。
  - **決策經過**：此修訂不擴大範圍、不放寬 O2 (3) 的零誤配與全數命中條件，只修正一個不可能成立的數值門檻；執行者在執行後審核送交 QA 時揭露，並在最終回報告知使用者。O3 的 `targetOffset(883,0)` 與 `similar(0.90)` 不受影響。
