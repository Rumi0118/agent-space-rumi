# pokecard-entergame-detect-per-account（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/pokecard-entergame-detect-per-account`，2026-12-19 轉入；狀態判定：plan 內有 RED outcome，未完成。
- 證據檔：`runtime/plan-evidence/pokecard-entergame-detect-per-account/`（2 個文字檔）。
- 個資已換成佔位符。

---

# pokecard-entergame-detect-per-account

## Background（僅供閱讀脈絡，非 Contract 區塊，不受 doctrine #7 凍結）

使用者 2026-10-04 裁示：改寫 `EnterGame()`，讓它有辦法偵測 account1 跟 account2，且用法和其他函式一樣可以用 `EnterGame(acc)` 操作特定 acc，而不是像現在混用。待辦 item：[`todo-entergame-detect-accounts-and-per-account-launch.md`](../../project/repeatable/game-automation/pokecard/items/todo-entergame-detect-accounts-and-per-account-launch.md)（要求最小幅度）。本 Contract **只處理 `EnterGame`**；`BackTitle()`／`home` 逾時改寫是另一個 item（[`todo-backtitle-home-unify-restart-window-then-reboot.md`](../../project/repeatable/game-automation/pokecard/items/todo-backtitle-home-unify-restart-window-then-reboot.md)），依賴本項，不在本次範圍。上一輪為該另一項起草、已被使用者叫停的 `plans/pokecard-home-close-window-restart/`（未 commit）不是本 Contract 的依據。

現況（HEAD `PokeCard.py`，已讀；工作區 WIP 與 `EnterGame` 範圍無交集，僅行號差 +7）：
- `EnterGame()`（HEAD 253-296）無參數：先 `RunningCheck()`（`find_games` 數量 ≥ enable 帳號數）通過就 return；否則對**每個 enable 帳號**依序 `utility.RunCMD(acc["path"], 50)` 啟動，再 `RunningCheck(600)`。
- 「偵測哪個帳號視窗在運行」只存在於尾端重試段（HEAD 270-285）：`findAll("1783245393016.png")`，以 `m.getX()<800` 判 account1、否則 account2，並設定該帳號 `region`，若已無缺窗則靜默 return，否則對缺的帳號重試。前半段啟動不先偵測，會對仍在運行的視窗再 `RunCMD` 一次。
- 呼叫點（HEAD）：`BackTitle()` 的 `not region` 分支（303）、`Game_run()`（1159）、`OpenGame()`（1241）、`MaintainAccount()`（1249），皆無參。
- `Game_run()` 每次 `RunSelfPVP`／`RunPool` 的每個帳號回合開頭都會呼叫 `EnterGame()`，所以下一次正常排程跑就會走到新程式（O3 因此可在正常排程中判定）。

設計原則（回應使用者「最小幅度」）：只改 `EnterGame` 本身並新增 2 個小 helper（`DetectWindows`、`WaitWindows`）；**所有呼叫點維持不動**（`BackTitle()` 的 `not region` 分支維持無參——整機重開後只有呼叫者的 `region` 被清，另一帳號視窗也不在，無參版會一次啟動所有缺窗的 enable 帳號；若改傳 `acc` 另一帳號會永遠不被重啟）。`RunningCheck`、`find_games`、所有 `*_TIMEOUT` 常數都不動。

### QA 第 1 輪（不核准，D1-D10＋建議 R1-R6）的修訂摘要

D1 啟動前如何取得缺窗名單、D2 重試段「無缺窗靜默 return」承接、D3 新路徑不再產生 `find_games` 的 `Save Region` log（改由 `DetectWindows` 寫 detail log 作為 O3 觀察來源）、D4 補測試斷言（`DetectWindows` 回傳值、殘留 region 不算運行）、D5 假時鐘寫法（Jython 的 `time` 是 Java 內建模組，改為先 `exec` 再換掉 `g['time']`；以 `codecs` UTF-8 讀檔）、D6 `acc` 找不到／無目標帳號的行為、D7 O1 scope 加入 `"enable"` 16 行與必列行為差異、D8 固定 `Save Region` 36 行與總量、測試 X 值改用 match X（506／1117）、D9 diff 基準明定、D10 O3 `covers` 對齊前例並放寬 GREEN 條件。R1：刪除「2026-11-04 改 defer」條款，O3 維持 RED 追蹤到觀察到為止（前例作法）。R5：索引檔路徑寫明 `pokecard/agent/PROJECT.md`，並補 `done-*.md`＋STATE 已完成索引。R6：`WaitWindows` 的「全部在運行」明定為同一次輪詢內都找到。R2、R3、R4 列入 O1 findings（accept／記錄）。

### QA 第 2、3 輪（不核准，N1-N5、M1）與第 4 輪（核准）

N1 O1(A) 計數單位固定為「(行, 字樣)」配對 57 條（206 行同時含 `["region"]` 與 `"enable"`）；N2 stub 的 `RunCMD` 讓對應帳號視窗出現（`-v 0`→X=506、`-v 1`→X=1117）且 `sleep` 推進假時鐘；N3/N4 測試 7 改以 stub `WaitWindows` 決定性驗證並新增 7b；N5 O2(f) 改比對 `git diff -U0` 的 `+`/`-` 內容行；M1 `RunCMD` stub 可編程、測試 6 拆 6a/6b；另補 O1(A) 差異 (j)。第 4 輪 QA 核准（缺陷 0 項）。

已知限制：`x<800` 的帳號判定沿用現行寫法，單一 MuMu 實例重啟後（尤其單帳號 enable，如 `RunPool(run_account1=False)`）視窗是否落回原位沒有既有證據；`RunCMD` 依賴遠端預先開好的 CMD 視窗（已知脆弱點）；`PokeCard.py` 位於 `game-automation` repo，工作區有使用者未 commit WIP，commit 用 HEAD 快照隔離。

## Contract        ← 執行前寫定，之後不得修改

objective: 改寫 `PokeCard.py` 的 `EnterGame()`：能偵測 account1／account2 目前哪個視窗在運行，並以 `EnterGame(acc=None)` 的單一用法同時支援「所有 enable 帳號」與「指定帳號」，只啟動缺視窗的目標帳號。

inherits: `project/repeatable/game-automation/sikulix-maintain-method/agent/PROJECT.md`（方法論 1、3、6）；`project/repeatable/game-automation/pokecard/agent/AGENT.md` 規則 4、6、8、9、9a。

targets:
  - plans/pokecard-entergame-detect-per-account/**
  - project/repeatable/game-automation/pokecard/**

> 註：實際修改的遊戲原始碼 `PokeCard.sikuli/PokeCard.py` 位於 `game-automation` repo，不受本 repo I-1 hook 保護，僅文字聲明、不列入 `targets`。

outcomes:
  - id: O1
    kind: audit
    statement: >
      (A) 窮盡列出修改前 HEAD 版 `PokeCard.py` 中與本次改動相關的行，逐行判定影響與 disposition，並列出新舊行為差異清單。
      (B) 以實測確認偵測依據成立：用 `Finder.findAll()` 一次性腳本回報 `1783245393016.png` 對指定截圖的匹配數，並核對歷史 `Save Region` log 的 X 座標落在 `x<800` 判定的正確側。
    scope: >
      (A) 對 HEAD 版 `PokeCard.py`（`git show HEAD:...`）以 `grep -n -F` 取下列五種字樣的所有行：`EnterGame(`(5)、`RunningCheck(`(5)、`find_games(`(3)、`["region"]`(28)、`"enable"`(16，含 2 行註解)，
      合計 **57 條「(行, 字樣)」配對**（HEAD 第 206 行同時含 `["region"]` 與 `"enable"`，所以不重複的行數是 56；計數單位固定為配對，Evidence 的 enumeration 須逐配對列出，206 行出現兩筆；2026-10-04 實測，執行時以實際 grep 為準，不符須如實回報）。
      (B) 截圖 3 張（均位於 `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\Detail\`）：`173918_BackTitle_timeo.png`（雙視窗標準）、
      `003333_BackTitle_timeo.png`（account2 被 MuMu商店放大視窗覆蓋）、`154942_BackTitle_timeo.png`（兩視窗皆被 Google Play 放大）；
      以及 `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\Detail\PokeCard_2026-10-03_Log.txt` 中所有 `[find_games] Save Region` 行（2026-10-04 實測 **36** 行，主 log 為 0 行）。
      (A)+(B) 合計檢查單位：57 + 3 + 36 = **96**。
    verification: >
      (A) 57 條配對逐筆有「影響／無影響」判定與 disposition（fix／accept／defer）。行為差異清單必須逐項列出並給 disposition，至少含：
      (a) 啟動由「全部 enable 帳號」改為「只啟動缺視窗的目標帳號」；
      (b) 等待由 `RunningCheck(600)`／`find_games` 改為 `WaitWindows`（`OpenRemote()` 呼叫次數與逾時語意新舊對照）；
      (c) 舊版 `find_games` 把「殘留的非 None `region`」算作視窗存在，新版必須本次 `findAll` 偵測到（修掉假陽性）；
      (d) 重試段「DetectWindows 後已無缺窗」舊版靜默 return，新版須維持；
      (e) `acc` 找不到、或無任何目標帳號時，舊版（畫面上沒有任何視窗時）空等約 620 秒，新版立即返回並寫 log；
      (f) `find_games` 的 detail log（`find_games, found =N`、`[find_games] Save Region`）與 `highlight` 不再出現在 `EnterGame` 路徑，改由 `DetectWindows` 的 detail log 取代；
      (g) `acc` 有值時不看 `enable` 旗標，與 `Game_run`／`RunPool` 的 enable 語意的關係；
      (h) 兩套「視窗在運行」判定並存：`BackTitle()` escalation 的 `RunningCheck`（數量＋殘留 region）與 `EnterGame` 的名單式判定；
      (i) 單帳號 enable（如 `RunPool(run_account1=False)`）下 `x<800` 判定的證據缺口（現有 10-03 樣本皆為雙視窗），記為 accept 並列入 O3 觀察項；
      (j) 第一次 `WaitWindows(20)` 失敗但緊接著 `DetectWindows` 已無缺窗時直接 return（HEAD 沒有此分支，舊版會對全部 enable 帳號 `RunCMD`）。
      (B) 3 張截圖 `1783245393016.png` 匹配數須為：`173918`＝2、`003333`＝1、`154942`＝0（QA 2026-10-04 已測得此組值，本 Evidence 須自行重測並貼輸出）；
      36 行 `Save Region`：`account1` 的 X < 800、`account2` 的 X ≥ 800，違反者逐筆列出。一次性腳本與暫存檔執行後清除，附清除後 `ls` 輸出。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: >
      O1 判定需要修的每一項均已落實於 `PokeCard.py`，且至少包含：
      (1) 新增 `DetectWindows()`：以 `1783245393016.png` 的 `findAll` 結果依 `m.getX()<800` 判 account1／account2，**只**為本次找到的帳號設定 `region`
      （幾何與 `find_games` 相同：`Region(m.getX()-3, m.getY()-3, 516, 965)`），**不清除**任何帳號的 `region`，並對每個設定的 `region` 寫一行 detail log
      `[DetectWindows] Save Region <name> (<x>,<y>,516,965)`；回傳**本次 `findAll` 找到**的帳號名集合（`findAll` 丟例外視為空集合）；殘留的舊 `region` 不算在運行。
      (2) 新增 `WaitWindows(names, timeout)`：先 `utility.OpenRemote()`，之後以裸 `sleep(1)`（非 `time.sleep`）間隔輪詢 `DetectWindows()`，**同一次輪詢內** `names` 全部都在回傳集合中即回 True，超過 `timeout` 秒回 False；`names` 為空回 True。
      (3) `EnterGame(acc=None)`：
      目標＝`acc is None` 時為所有 `enable` 帳號（依帳號名排序）；`acc` 有值時為 `accounts` 中 `a is acc` 的帳號（不看 `enable` 旗標）。`acc` 有值但不在 `accounts` 中、或目標為空時，寫 log 並立即 return，不呼叫 `RunCMD`。
      流程：先 `WaitWindows(目標, 20)` 為 True 即 return；否則呼叫一次 `DetectWindows()` 取得缺窗名單，**若已無缺窗則靜默 return（不呼叫 `RunCMD`、不寫 `EnterGame OPEN`）**，否則只對缺視窗的目標帳號依序 `utility.RunCMD(acc["path"], 50)`（log `EnterGame launching <name>`），
      再 `WaitWindows(目標, 600)`，成功寫 `EnterGame OPEN <秒>s` 並 return；
      逾時則 `DetectWindows()` 取得缺窗名單，**若已無缺窗則靜默 return（不寫 retry log、不呼叫 `RunCMD`）**，否則寫 `EnterGame retry missing: [...]` 並只對仍缺的目標帳號 `RunCMD`，
      `WaitWindows(目標, 300)` 成功寫 `EnterGame retry OK`，否則寫 `EnterGame fail`。既有 log 字串保持不變。
      (4) 所有 `EnterGame()` 呼叫點（`BackTitle`、`Game_run`、`OpenGame`、`MaintainAccount`）一律不修改；`RunningCheck`、`find_games` 與所有 `*_TIMEOUT` 常數數值不修改。
    verification: >
      (a) diff 基準：「修改前工作區備份」對「修改後工作區」，變動 hunk 僅限 `EnterGame` 函式本體與緊鄰其前的兩個新函式；`grep -c "^def "` 修改前 41（HEAD 與工作區皆 41）、修改後 43。
      (b) AGENT.md 規則 9a：`grep -n "plans/\|commit [0-9a-f]\{7\}"` 對本次新增／修改行的輸出，每個連續註解區塊 ≤1 行。
      (c) 語法檢查：`java -cp <Sikulix-new\sikulix.jar> org.python.util.jython <腳本>` 對修改後 `PokeCard.py` 做 `compile()`（只 compile，不載入執行；以 `codecs` UTF-8 讀檔），附輸出。
      (d) 離線 stub 測試：一次性 Jython 腳本，以 `codecs` UTF-8 讀入修改後 `PokeCard.py`，以 `sys.modules` 先放入 `sikuli`／`common`／`utility` 的 stub 模組（`from sikuli import *` 與 `import common`／`import utility` 解析到 stub，不載入真實模組），
      只 `exec` 最後一個 col-0 `try:`（主流程）之前的原始碼片段；stub 提供 `common.init_paths`、`LogPath`、`LogFile`、`write_log`、`pic_click`、`CapturePic`、`CheckDailyFinish`、`Semaphore`，
      `utility.RunCMD`／`OpenRemote`，`Region`、可鏈式呼叫 `.similar()`／`.targetOffset()` 的 `Pattern`、`FindFailed`、`findAll`、`sleep`、`wait`。
      假時鐘：**先 `exec` 片段，再把其 namespace 中的 `time` 換成自製假模組**（含 `time()`、`strftime()`、`sleep()`）；stub 的 `sleep()` 必須推進假時鐘；stub 的 `utility.RunCMD(path, idle)` 必須讓對應帳號的視窗出現（`-v 0` 路徑→之後 `findAll` 多回 match X=506，`-v 1` 路徑→多回 X=1117）；`RunCMD` stub 為可編程：可針對「每個帳號、第幾次呼叫」指定視窗出現或不出現（預設＝每次呼叫都讓視窗出現），不得直接指派 `time.time`（Jython 2.7b3 的 `time` 為 Java 內建模組，直接指派會 TypeError）。不碰螢幕、不需 semaphore。涵蓋並回報輸出：
      1. `EnterGame()` 無參＋兩帳號 enable＋兩視窗都不在：`RunCMD` 依序對 account1、account2 各呼叫一次。
      2. `EnterGame()` 無參＋兩視窗都在：`RunCMD` 0 次，立即 return。
      3. `EnterGame()` 無參＋account1 在、account2 缺：`RunCMD` 只對 account2 一次。
      4. `EnterGame(accounts["account2"])`＋兩視窗都不在：`RunCMD` 只對 account2 一次（不啟動 account1）。
      5. `EnterGame(accounts["account1"])`＋account1 在、account2 缺：`RunCMD` 0 次。
      6. 逾時重試（可編程 stub，account1 皆出現）：6a account2 第 1 次與第 2 次呼叫都不出現 → 先 `EnterGame launching` 兩帳號，逾時後走 `retry missing: ['account2']` 且只對 account2 第 2 次 `RunCMD`，最後 `EnterGame fail`；6b account2 第 1 次不出現、第 2 次出現 → `retry missing: ['account2']` 後 `EnterGame retry OK`。
      7. 逾時後 `DetectWindows` 發現已無缺窗（預設 stub：`RunCMD` 讓視窗出現）：初始 `findAll` 為空；`g["WaitWindows"]` 暫換為 stub，`WaitWindows(目標, 20)` 與 `WaitWindows(目標, 600)` 皆回 False → 第一次 `DetectWindows` 兩窗皆缺，對兩帳號各 `RunCMD` 一次（共 2 次）；`WaitWindows(…,600)` 回 False 後第二次 `DetectWindows` 看到兩窗 → 靜默 return；斷言 `RunCMD`＝2 次、無 `retry missing` log、無 `EnterGame OPEN` log（不依賴 `WaitWindows` 內部輪詢順序）。
      7b. 第一次 `WaitWindows(目標, 20)` 失敗（stub 回 False）但緊接著 `DetectWindows()` 已無缺窗：直接 return，`RunCMD` 0 次，無 `EnterGame OPEN` log。
      8. `DetectWindows()` 不清除 `region`且不把殘留 region 當在運行：account1 先有舊 `region`，`findAll` 只回 account2 的 match → 回傳 `{'account2'}`、account1 的 `region` 仍為舊值；此時 `WaitWindows(['account1'], 小逾時)` 回 False。
      9. x 判定（用 match X，非 region X）：match X=506 → account1、X=1117 → account2；`Region` 幾何為 (x-3, y-3, 516, 965)。
      10. `EnterGame("account1")`（字串）與 `EnterGame(<複製的 dict>)`：寫 log 並立即返回，`RunCMD` 0 次；無任何 enable 帳號的 `EnterGame()`：立即返回，`RunCMD` 0 次。
      一次性腳本清除後附 `ls`。
      (e) 獨立 QA subagent 重新讀取修改後原始碼，逐項核對 (1)-(4)，結果附 Evidence。
      (f) commit 採 HEAD 快照隔離：`git diff-tree -r --stat HEAD <commit>` 僅含 `PokeCard.py`；「commit 內該檔 blob 與工作區的 `git diff -U0`」其 `+`／`-` 內容行（忽略 `@@` 行號）逐行等於修改前工作區對 HEAD 的 `git diff -U0` 的 `+`／`-` 內容行（方法論 6 步驟 3，即使用者原有 WIP 逐字未變）；commit／push 前已向使用者確認。
      (g) 文件：`project/repeatable/game-automation/pokecard/agent/PROJECT.md`「Contract修復索引」補列本次修復；`items/` 新建 `done-entergame-detect-per-account.md`（Contract 連結＋濃縮摘要，並明寫「O3 真實驗證待觀察」）、
      `items/todo-entergame-detect-accounts-and-per-account-launch.md` 補處置說明、`STATE.md` 已完成索引與待辦索引更新、`runtime/PROCESS_LOG.md` append。
  - id: O3
    kind: fix
    audit_ref: O1
    covers: real-run-verification
    statement: >
      新程式在下次排程實際執行 `RunSelfPVP`／`RunPool` 時，`Game_run()` 開頭的 `EnterGame()` 在兩視窗都不在的情況下對兩帳號依序啟動、寫 `EnterGame OPEN`，之後帳號狀態推進到 `enter`／`battle`。
    verification: >
      以排程產生的 `PokeCard_<date>_Log.txt` 與 Detail log 為證據（AGENT.md 規則 8 例外：被驗證對象是腳本啟動流程本身），並附該時段至少 1 張 `Detail\` 截圖佐證遊戲視窗確實開啟。
      觀察項（觀察到才附記，不影響 GREEN 判定）：啟動後 `[DetectWindows] Save Region` 的 X 座標是否仍符合 `x<800` 判定；單帳號 enable 情境（如 `RunPool(run_account1=False)`）下的 `DetectWindows` 結果；兩視窗已在時不重複啟動（`RunCMD` 未被呼叫）。
      結案規則：觀察到「兩視窗都不在 → 依序啟動 → `EnterGame OPEN` → 狀態推進」才可 GREEN；尚未觀察到時 Evidence 的 O3 條目以 `status: RED` 標示並附「靜態驗證完成，真實驗證待觀察」（前例：`plans/pokecard-enterbattle-stuck-tab-recovery` 的 O3），
      不得寫「已修復」。
completion: all outcomes GREEN

## Evidence        ← 執行中／後才填

- outcome: O1
  checked: 96
  enumeration: >
    57 條「(行, 字樣)」配對（`EnterGame(` 5、`RunningCheck(` 5、`find_games(` 3、`["region"]` 28、`"enable"` 16）逐筆列於 `evidence/o1-audit.md`「(A)」表；
    3 張截圖的 `1783245393016.png` 匹配數；`Detail\PokeCard_2026-10-03_Log.txt` 的 36 行 `[find_games] Save Region`。57 + 3 + 36 = 96。
  findings:
    - id: F1
      location: PokeCard.py:253（HEAD）`def EnterGame()`
      issue: 無參數、對全部 enable 帳號啟動、偵測邏輯只在尾端重試段
      disposition: fix
    - id: F2
      location: PokeCard.py:254（HEAD）`if RunningCheck():`
      issue: 開頭檢查綁定「數量≥enable 帳號數」，無法針對指定帳號
      disposition: fix
    - id: F3
      location: PokeCard.py:267（HEAD）`RunningCheck(600)`
      issue: 啟動後等待同樣無法針對指定帳號
      disposition: fix
    - id: F4
      location: PokeCard.py:292（HEAD）`RunningCheck(300)`
      issue: 重試後等待同上
      disposition: fix
    - id: F5
      location: PokeCard.py:280（HEAD）重試段內設定 `region`
      issue: 偵測邏輯未共用，抽成 `DetectWindows()`
      disposition: fix
    - id: F6
      location: PokeCard.py:262（HEAD）啟動迴圈 `if not acc["enable"]`
      issue: 目標選取語意需區分「所有 enable 帳號」與「指定帳號」
      disposition: fix
    - id: F7
      location: PokeCard.py:283（HEAD）重試段缺窗名單
      issue: 需改以目標帳號＋`DetectWindows` 計算
      disposition: fix
    - id: F8
      location: 差異 (a) 啟動範圍（`evidence/o1-audit.md`）
      issue: 舊版對仍在運行的視窗也再 `RunCMD`
      disposition: fix（使用者裁示）
    - id: F9
      location: 差異 (c) 舊版 `find_games:206` 殘留 region 假陽性
      issue: 新版 `DetectWindows` 只認本次偵測到者
      disposition: fix（限 EnterGame 路徑）
    - id: F10
      location: 差異 (b)(d)(e)(f)(g)(h)(j)
      issue: 等待機制、重試段早退、無目標、log 變化、acc 不看 enable、兩套判定並存、新早退分支
      disposition: accept
    - id: F11
      location: 差異 (i) 單帳號 enable 下 `x<800` 判定證據缺口
      issue: 10-03 樣本皆雙視窗
      disposition: accept（列 O3 觀察項）
  status: GREEN
  note: (B) 實測：`1783245393016.png` 對 173918／003333／154942 為 2／1／0；36 行 Save Region 違反者 0。詳見 `evidence/o1-audit.md`。

- outcome: O2
  evidence: >
    O2(1)-(4) 已落實於 `PokeCard.py`（`DetectWindows`、`WaitWindows`、`EnterGame(acc=None)`；四個呼叫點、`RunningCheck`、`find_games`、`*_TIMEOUT` 未動）。
    verification (a) diff 僅限 EnterGame 區段、`def` 41→43；(b) 規則 9a 註解皆 ≤1 行；(c) `compile()` 語法檢查通過；(d) 離線 stub 測試（含 6a／6b／7／7b 與 QA 執行後審核補充的斷言）25 項 PASS／0 FAIL；
    (e) 獨立 QA subagent 兩次核對（執行後審核＋D1 複審）：D1（`DetectWindows` 重複呼叫）已修並以變異測試確認新斷言可抓到舊寫法，D1 關閉，無其他缺陷。
    (f) 已以 HEAD 快照隔離 commit 並 push（使用者於 2026-10-04 授權）：game-automation repo commit `eb38844`（父 `6f132ef`），`git diff-tree -r --stat` 僅含 `PokeCard.py`（45 插入、22 刪除）；
    commit blob 與修改前工作區（`PokeCard_pre-edit2_workspace.py`，已含該改寫）的 `diff -U0` 的 `+`／`-` 內容行共 147 行，與修改前工作區對 HEAD（`6f132ef`）的 `diff -U0` 的 147 行逐行相同（`cmp` 輸出 `A IDENTICAL`），即使用者原有 WIP 逐字未變；commit blob `compile()` 通過；origin／nas／本機 HEAD 三方一致（push 到 `cbdda75`，該 commit 為其後的 BackTitle 那份，`eb38844` 為其祖先）。
    (g) 文件已補：`pokecard/agent/PROJECT.md` 修復索引、`done-entergame-detect-per-account.md`、`todo-entergame-detect-accounts-and-per-account-launch.md` 處置說明、`STATE.md` 索引、`runtime/PROCESS_LOG.md`。
    詳見 `evidence/o2-implementation.md`；修改後 md5 `0cf133df880a16f149100b59d4ca4aad`。
  status: GREEN
- outcome: O3
  status: RED
  evidence: 第 2 個真實樣本成功（修復版，2026-10-04 10:01–10:31 兩次 `EnterGame` 依序啟動並 `OPEN`、狀態推進、11:29:02 鎖上 daily_reward，詳見 done 項目；但該版本尚未 commit，故暫不轉 GREEN）。第 1 個真實樣本失敗（2026-10-04 09:35，`WaitWindows` 的 `all()` 被 `runsikulix -r` 全域命名空間覆蓋，`all(): expected 0 args; got 1`，整輪 33 秒終止；修復 `set(names) <= running` 在工作區、尚未 commit，詳見 `evidence/o2-implementation.md`「事後更正」）。靜態驗證完成，真實驗證待觀察（需下次排程實際執行 `RunSelfPVP`／`RunPool`，且 `Game_run()` 開頭的 `EnterGame()` 在兩視窗都不在時依序啟動、寫 `EnterGame OPEN`、狀態推進後才可 GREEN；folder mode 須在下次程序重啟後生效）。
