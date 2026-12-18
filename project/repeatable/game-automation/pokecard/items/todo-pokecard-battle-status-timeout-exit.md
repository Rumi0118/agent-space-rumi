# pokecard-battle-status-timeout-exit（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/pokecard-battle-status-timeout-exit`，2026-12-19 轉入；狀態判定：plan 內有 RED outcome，未完成。
- 證據檔：`runtime/plan-evidence/pokecard-battle-status-timeout-exit/`（2 個文字檔）。
- 個資已換成佔位符。

---

# pokecard-battle-status-timeout-exit

## Background（僅供閱讀脈絡，非 Contract 區塊，不受 doctrine #7 凍結）

使用者 2026-10-05 指示：「剛剛卡很久哪在哪裡／試著處理一下／我手動把它停掉了／用 `/project-run` 處理」，並沿用既有裁示「最小幅度、不新增函式」（見 memory `feedback_minimal_change_respect_explicit_rulings`）。待辦 item：[`todo-selfpvp-battle-status-no-exit-when-game-left-battle.md`](../../project/repeatable/game-automation/pokecard/items/todo-selfpvp-battle-status-no-exit-when-game-left-battle.md)。

**事件摘要**（遊戲日 10-05，15:33:40 啟動，18:00:22 使用者手動 `Stop-GameScripts`）：16:37:40 起 account2 停在 `Status: battle`，每約 7 秒 `battle self BattleSurrender` → `battle not found`；畫面 16:39:32 account1 彈窗「偵測到此帳號已透過其他裝置登入。將結束遊戲。」、account2 全白（`163932`）；17:05 與 18:00 account1 在私人對戰賽房間、account2 在標題畫面「點擊畫面開始遊戲」（`170507`／`180017`）。account1 自 17:05:12 起 `battle_self_ready` 一直印 `account2 not ready`，`win_count` 停在 2/5。

**程式碼事實**（工作區 `PokeCard.py`，已讀）：`handle_battle()`（1043 行）只有 `BattleResult()` 回 `win/lose` 才轉 `STATUS_BATTLE_END`、`useout` 轉 `STATUS_IDLE`；沒有逾時判斷、沒有轉 `STATUS_HOME` 的路徑。`BattleResult()`（413 行）宣告 `force_timeout = BATTLE_FORCE_TIMEOUT` 但**從未使用**；`BATTLE_RESULT_TIMEOUT`（20 分鐘）逾時只重複呼叫 `BattleSurrender`。`enter`／`home`／secondary phases／`battle_end` 以工作區為準各有逾時出口或在 helper 內處理（對照表見 O1(B)），`battle` 沒有。

**QA 計畫審核第 1 輪（不核准）揭露的事實，已納入本版設計**：
1. 三個常數 `BATTLE_RESULT_TIMEOUT`／`BATTLE_FORCE_TIMEOUT`／`Battle_Return_TIMEOUT`（127–129 行）是使用者**未 commit 的 WIP**，HEAD 沒有（HEAD 只有 `BattleResult` 內區域變數 `force_timeout = 30 * 60`）。因此 HEAD 快照隔離 commit 必須把 `BATTLE_FORCE_TIMEOUT` 宣告這一行一併帶入，否則新區塊在 HEAD 基準上 `NameError`。這一行文字與工作區 128 行逐字相同、數值不變，不是新調參。
2. self_pvp 的 `status_time` 在 `handle_enter` 轉 `battle_self_ready` 時設定（1041 行），兩帳號開戰時（1094–1095 行）**沒有重設**。若 `battle_self_ready` 等夥伴超過 30 分鐘（當日 15:33–16:27 有 54 分鐘 home／重開機循環，`180017` 證明 account1 房間可等 55 分鐘以上），開戰第一個 tick 就會被新出口誤殺（QA 在 harness 實測復現：account1 立刻變 `home`，`BattleResult` 0 次）。既有的 20 分鐘 `BattleSurrender` 也用同一個過期基準（同類既有缺陷）。→ 本版在開戰處補 `status_time` 重設（2 行），讓基準變成「對戰開始時間」，同時消除誤殺與既有缺陷。這是為了讓新出口正確所必需的最小附帶改動，不是另立功能。
3. 本專案的 O3 判準必須排除「誤殺」造成的假陽性（見 O3）。

**設計（最小幅度、不新增函式、不改任何常數數值）**：
- `handle_battle()` 開頭：`status_time` 超過 `BATTLE_FORCE_TIMEOUT` → log、轉 `STATUS_HOME`、重設 `status_time`、`return`，交給既有 `handle_home()`／`BackTitle()`／`handle_enter()` 恢復並重新配對。
- `handle_battle_self_ready()` 開戰處：兩帳號 `status_time` 設為現在。
- 不在 `battle_self_ready` 加逾時；不以「連續 battle not found」提早判斷（精準度改善，defer）。

**已知限制／風險（誠實記錄，非缺陷）**：
- 恢復最長約 30 分鐘（從對戰開始起算），不是即時；本事件若有此出口，約開戰後 30 分鐘就恢復，而非空轉到 18:00。
- 不涵蓋「畫面離開對戰」的成因（16:39 白屏／重複登入彈窗，見 [`todo-duplicate-login-popup-account-kicked.md`](../../project/repeatable/game-automation/pokecard/items/todo-duplicate-login-popup-account-kicked.md)）。
- 逾時轉 HOME 後，`BackTitle` 15 分鐘升級仍可能走到 `RebootRemote()`（整台遠端機器重開，影響另一帳號）——既有行為，本次只是新增一個進入點（R2）。`handle_enter` 逾時轉 HOME 的既有分支同樣不重設 `home_since`，若先前路徑留下舊值會直接走 force 關窗重開，路徑較重但非死循環（R3）。
- 標題畫面能否由 `BackTitle` 清單走回 HOME 無法離線驗證，只有當日 16:07–16:08 開機後的實際流程為間接證據，真正驗證留給 O3（R4）。
- 所有 `target`（`self_pvp`／`pool`／`limit`／`random`）共用同一出口；非 self_pvp 的 `status_time` 為進入戰鬥時設定，基準準確；非 self_pvp 目標沒有實跑證據。
- 方法論 3（精準度優先於延長 timeout）：本次補的是缺失的狀態機出口，不調整任何等待常數數值；現場證據（`170507`／`180017` 畫面已在標題）不屬精準度類問題，故不走 template-recapture。
- `BattleResult` 的 20 分鐘 `BattleSurrender` 基準因開戰重設而改變（由等待起點變成對戰起點）——這是既有缺陷的連帶修正，Evidence 須明列為行為差異。

## Contract        ← 執行前寫定，之後不得修改

objective: 為 `PokeCard.py` 的 `handle_battle()` 加上逾時出口（`status_time` 超過 `BATTLE_FORCE_TIMEOUT` 轉 `STATUS_HOME`），並在 `handle_battle_self_ready()` 開戰處重設兩帳號 `status_time`，使畫面已離開對戰的帳號不再無限空轉，且新出口不會誤殺剛開始的合法對戰。

inherits: `project/repeatable/game-automation/sikulix-maintain-method/agent/PROJECT.md`（方法論 1、3、5、6）；`project/repeatable/game-automation/pokecard/agent/AGENT.md` 規則 4、6、8、9、9a 與新增的已知 bug pattern。

targets:
  - plans/pokecard-battle-status-timeout-exit/**
  - project/repeatable/game-automation/pokecard/**

> 註：實際修改的遊戲原始碼 `PokeCard.sikuli/PokeCard.py` 位於 `game-automation` repo，不受本 repo I-1 hook 保護，僅文字聲明、不列入 `targets`。

outcomes:
  - id: O1
    kind: audit
    statement: >
      (A) 列出修改前工作區 `PokeCard.py` 備份中下列 12 種字樣的所有行，逐筆判定本次改動的影響與 disposition。
      (B) 以實測／開檔確認事件事實與各狀態逾時出口對照。
      (C) 列出新舊行為差異清單。
    scope: >
      **基準凍結**：「修改前工作區備份」＝ `PokeCard.py` sha256 `e3fc2360c1de8b145962af1381628d6d2758d840f86f2c3169b2ed32c6fd607e`、1363 行（2026-10-05 實測）。
      執行開始時先驗證 sha256；不符則停止，重新取基準並重新送審 Contract，不得在 Evidence 內調整 scope 數字。
      (A) `grep -n -F` 對備份取下列字樣的所有行，計「(行, 字樣)」配對，合計 **69**（各字樣行數：`BATTLE_FORCE_TIMEOUT` 2、`BATTLE_RESULT_TIMEOUT` 2、`STATUS_BATTLE` 17、`handle_battle(` 1、`handle_battle_end(` 1、`handle_battle_self_ready(` 1、`["status_time"]` 29、`STATUS_HOME` 7、`Battle_Return_TIMEOUT` 2、`BattleResult(` 2、`BattleSurrender(` 3、`BattleReturn(` 2；12 組合併 `grep -n` 為 69 行，每行只命中一種字樣，不重複 69）。
      (B) 5 項 log 統計 ＋ 1 項截圖張數 ＋ 3 張截圖 ＋ 10 列對照表，共 **19** 項，定義如下：
      - 5 項 log 統計（時間窗一律 16:37:00–18:01:00，`HH:MM:SS` 前綴；來源與比對方式如下，數字為 2026-10-05 基準值，僅供對照、不作為通過條件；Evidence 回報實測值，若因 log 被封存而不同須寫明原因）：
        1. 主 log `PokeCard_2026-10-05_Log.txt`，行尾精確等於 `Status: battle`（regex `Status: battle$`）：基準 556。
        2. 同一主 log，`Status: battle_self_ready`（regex `Status: battle_self_ready$`）：基準 444。
        3. 同一主 log，`account2 not ready`：基準 442。
        4. 同一主 log，`battle self BattleSurrender`：基準 545。
        5. **Detail log** `Detail\PokeCard_2026-10-05_Log.txt`（`common.write_log(..., "detail")` 只寫 Detail），`BattleResult fail, battle not found`：基準 991。
      - 1 項截圖張數：`Detail\` 內 `*_battle_not_foun.png`，檔名時間 16:39:00–18:01:00，以 `ls` 實測（基準 982）；不引用「約 886」（那是 17:54:05 的累計）。
      - 3 張截圖（逐張如實回報內容）：`163932_battle_not_foun.png`（account1 彈窗「偵測到此帳號已透過其他裝置登入」＋account2 全白）、`170507_battle_not_foun.png`、`180017_battle_not_foun.png`（account1 私人對戰賽房間＋account2 標題畫面）。
      - 10 列對照表（**以修改前工作區備份為準**）：`handle_home`、`handle_enter`、`handle_battle`、`handle_battle_end`、`handle_battle_self_ready`、`handle_friend_click`、`handle_daily_get`、`handle_daily_reward`、`handle_mail_receive`、`handle_exit`；欄位：逾時出口有／無、出口位置（函式本體內／helper 內如 `BattleReturn()`，helper 內視為「有」並標註）、轉往狀態、使用的常數。`handle_friend_click` 須單獨註記：HEAD 有 `FRIEND_CLICK_TIMEOUT`（HEAD 119 行）逾時分支，工作區 WIP 已刪除。
      (C) 1 份差異清單。
      合計檢查單位：69 ＋ 19 ＝ **88**，另加 (C) 清單。
    verification: >
      (A) 69 條配對逐筆有「影響／無影響」與 disposition（fix／accept／defer）；`["status_time"]` 29 條中，開戰處（1094–1095 行附近）與 `handle_enter` 轉 `battle_self_ready`（1041 行附近）必須各自明確標註基準語意與 disposition。
      (B) 19 項逐項回報實測值；對照表確認 `handle_battle` 為「無」；確認 `BATTLE_FORCE_TIMEOUT` 在備份內只在 `BattleResult()` 被賦值給從未使用的區域變數 `force_timeout`；確認 HEAD 不含 `BATTLE_FORCE_TIMEOUT`／`BATTLE_RESULT_TIMEOUT`／`Battle_Return_TIMEOUT` 三個常數宣告（附 `git grep` 輸出）。
      (C) 差異清單至少含：(a) `handle_battle` 新增逾時出口，所有 `target` 共用；(b) 開戰處兩帳號 `status_time` 重設，並說明對 `BattleResult` 20 分鐘 `BattleSurrender` 基準的連帶改變；(c) 不改 `BattleResult` 本體（未使用的 `force_timeout` 與註解掉的舊分支保留）；(d) 不在 `battle_self_ready` 另加逾時；(e) 「連續 battle not found 次數」提早判斷屬 defer；(f) 非 self_pvp 目標實跑證據缺口，accept；(g) 逾時轉 `STATUS_HOME` 後 `handle_home → BackTitle → handle_enter → 重新配對` 為既有流程，Evidence 只寫「靜態可達性分析」，不得寫成已驗證；(h) `BATTLE_FORCE_TIMEOUT` 宣告需隨本次 commit 帶入 HEAD 基準的原因與處理。
      一次性腳本與暫存檔執行後清除，附清除後 `ls` 輸出。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: >
      O1 判定需要修的每一項均已落實於 `PokeCard.py`，且至少包含：
      (1) `handle_battle(account_name, acc)` 在 `common.write_log(account_name + " battle")` 之後、`if acc["target"] == "self_pvp":` 之前，加入：`time.time() - acc["status_time"] > BATTLE_FORCE_TIMEOUT`（**嚴格大於**）時，
      `common.write_log("{} battle timeout -> STATUS_HOME".format(account_name))`、`acc["status"] = STATUS_HOME`、`acc["status_time"] = time.time()`，然後 `return`（不再執行 `BattleSurrender`／`BattleResult`）。
      (2) `handle_battle_self_ready()` 在 `accounts["account1"]["status"] = STATUS_BATTLE`／`accounts["account2"]["status"] = STATUS_BATTLE` 之後，各加一行 `accounts["accountN"]["status_time"] = time.time()`（共 2 行）。
      (3) 不新增函式（`^def ` 數量前後相同）；不改任何 `*_TIMEOUT` 常數數值；除 (1)(2) 外不改 `BattleResult`、`handle_battle_end`、`handle_battle_self_ready`（其餘邏輯）、`handle_home`、`BackTitle`、`ExitAPP`、`EnterGame` 的程式邏輯。
      (4) 註解：(1) 的區塊與 (2) 的區塊各最多 1 行，格式 `# plans/pokecard-battle-status-timeout-exit（2026-10-05）：<摘要>`（AGENT 規則 9a：每個連續註解區塊 ≤1 行）。
      (5) 隔離 commit 基準（HEAD）沒有 `BATTLE_FORCE_TIMEOUT` 宣告：隔離 blob 須加入該常數宣告 **1 行**，文字與工作區 128 行逐字相同（`BATTLE_FORCE_TIMEOUT = 30 * 60  # 30 分鐘（秒數）`），放在 HEAD 既有 `*_TIMEOUT` 常數區塊內。此行是使用者 WIP 內容的一部分被帶入，不是新常數、不改數值；`BATTLE_RESULT_TIMEOUT`、`Battle_Return_TIMEOUT` 不帶入（隔離 blob 不使用它們）。
    verification: >
      (a) 工作區 diff 基準：「修改前工作區備份（sha256 見 O1 scope）」對「修改後工作區」，變動 hunk 僅限 `handle_battle` 與 `handle_battle_self_ready` 開戰處；`grep -c "^def "` 前後相同（43）。
      (b) AGENT 規則 9a：`grep -n "plans/\|commit [0-9a-f]\{7\}"` 對本次新增行的實際輸出附 Evidence，每個連續註解區塊 ≤1 行。
      (c) 新增程式行 builtin 檢查：列出新增行使用的全部呼叫（僅允許 `time.time()`、`common.write_log()`、`str.format()`），新增行不得含 `all(`／`any(`／`sum(`／`len(`／`max(`／`min(`（`runsikulix -r` 全域命名空間可能覆蓋 builtin，見 `agent/PROJECT.md` 已知 bug pattern）；附 `grep` 輸出。
      (d) 語法檢查：`java -cp <Sikulix-new\sikulix.jar> org.python.util.jython <腳本>` 對修改後 `PokeCard.py`（與隔離 blob）以 `codecs` UTF-8 讀檔做 `compile()`，附輸出。
      (e) 離線 stub 測試：一次性 Jython 腳本，以 `codecs` UTF-8 讀入被測檔，先以 `sys.modules` 放入 `sikuli`／`common`／`utility` stub，只 `exec` 最後一個 col-0 `try:` 之前的片段；exec 後把 `time` 換成假模組（`time()` **回傳可由測試設定的固定值**，同一測試內不自行前進；不得直接指派 `time.time`）；`BattleSurrender`、`BattleResult` 換成記錄呼叫次數的 stub；`handle_battle`、`handle_battle_self_ready`、`handle_home` 使用真實程式碼；`handle_battle_self_ready` 所需的 `accounts`、`common.pic_click`（回 2）、`common.CheckDailyFinish`、region `exists` 一併 stub；不碰螢幕、不需 semaphore。exec 前注入 0 參數 `all` 僅作為通用防呆（對本次新程式碼無鑑別力，鑑別由 (c) 負責）。
      account1 與 account2 輪流作呼叫者，涵蓋並回報輸出（逾時測試只使用字面秒數，如 `31*60`，不讀取常數，使其可在 HEAD 基準上也能被執行並因行為失敗）：
      1. `target="self_pvp"`、`status_time` 為 31 分鐘前：`status` 變 `STATUS_HOME`、`status_time` 重設為現在（不等於舊值）、`BattleSurrender` 與 `BattleResult` 皆 0 次、log 含 `battle timeout -> STATUS_HOME`。
      2. 同上但 `self_pvp_win` 為 True／False 各一次，結果相同。
      3. 邊界：`status_time` 恰為 1800 秒前不逾時（走舊路徑），1801 秒前逾時。
      4. 未逾時（5 分鐘前）：`self_pvp_win=False` → `BattleSurrender` 1 次、`BattleResult` 1 次；`self_pvp_win=True` → `BattleSurrender` 0 次（log 含 `wait another BattleSurrender`）、`BattleResult` 1 次；`BattleResult` 回 `"win"`／`"lose"` → `STATUS_BATTLE_END`，回 `"useout"` → `STATUS_IDLE`，回 `None` → 維持 `STATUS_BATTLE`。
      5. `target` 為 `"limit"`／`"pool"`：逾時時同樣轉 `STATUS_HOME`；未逾時行為與舊版相同。
      6. 逾時後下一個 tick：`handle_home` 以 `home_since is None` 起算並呼叫 `BackTitle`（stub 回 True 時進 `STATUS_ENTER`），證明轉出的狀態可被既有流程接手。
      7. **開戰重設（D2 防線）**：兩帳號皆 `STATUS_BATTLE_SELF_READY`、`account1.status_time` 為 40 分鐘前、`account2.status_time` 為 10 秒前，呼叫真實 `handle_battle_self_ready`（`find_all` 回 2）開戰：兩帳號 `status` 皆 `STATUS_BATTLE`、兩帳號 `status_time` 皆等於當下假時間；緊接 `handle_battle(account1)`：不逾時、`BattleResult` 1 次、`status` 維持 `STATUS_BATTLE`（不是 `STATUS_HOME`）。另測 account2 為 40 分鐘前的對稱情境。
      8. **基準失敗證明**：對 `git cat-file blob HEAD:...`（HEAD 原版，無任何本次改動）以 monkey-patch 補上 `BATTLE_FORCE_TIMEOUT` 常數後執行測試 1，必須失敗（`status` 仍為 `STATUS_BATTLE`、`BattleSurrender` 被呼叫）；對「只有 (1)、沒有 (2)」的版本執行測試 7，必須失敗（account1 變 `STATUS_HOME`），證明測試 7 能鑑別 (2)。
      9. **隔離 blob 驗證（D1 防線）**：對實際要 commit 的隔離 blob 重跑測試 1–7，全部 PASS，且過程無 `NameError`／`KeyError`。
      10. 變異測試：至少 10 個單點變異（移除逾時分支、`>` 改 `>=`、改用 `BATTLE_RESULT_TIMEOUT`、轉成 `STATUS_IDLE`、轉成 `STATUS_BATTLE_END`、逾時後不 `return`、不重設 `status_time`、只對 `self_pvp` 生效、移除開戰重設的 account1 行、移除開戰重設的 account2 行），逐一對修改後檔案重跑測試 1–7，全數被抓到；0 個倖存。
      一次性腳本清除後附 `ls`。
      (f) 獨立 QA subagent 重新讀取修改後原始碼與隔離 blob，逐項核對 (1)–(5)，結果附 Evidence。
      (g) commit 採 HEAD 快照隔離：commit 前向使用者確認（AGENT 規則 6；確認內容須明列兩點：隔離 blob 另帶入 `BATTLE_FORCE_TIMEOUT` 宣告 1 行；以及 `handle_battle_self_ready` 開戰處的 2 行 `status_time` 重設及其對 `BattleResult` 20 分鐘基準的連帶改變）；Evidence 記錄 commit 前 HEAD sha；`git diff-tree -r --stat HEAD <commit>` 僅含 `PokeCard.py`；blob 為 LF（`tr -cd '\r' | wc -c` 為 0）。
      隔離 blob 常數宣告位置固定為 HEAD 既有 `BACKTITLE_TIMEOUT = ...` 那一行**正下方**，只加這 1 行、不加空行。
      「使用者其餘 WIP 逐字未變」以下列兩條**雜湊等式**判定（皆須成立，附指令與輸出）：
      (g1) 修改後工作區，刪去本次新增行（常數宣告不在工作區新增範圍內；新增行 ＝ O2(1)(2)(4) 的區塊程式行、2 行重設、至多 2 行註解）後，sha256 等於修改前備份 `e3fc2360c1de8b145962af1381628d6d2758d840f86f2c3169b2ed32c6fd607e`。
      (g2) 隔離 blob，刪去「常數宣告 1 行＋同一組本次新增行」後，其 sha256 等於 commit 前 HEAD 的該檔 blob sha256。
      輔助檢查（不單獨作為判定）：P ＝「修改前備份對 commit 前 HEAD」、Q ＝「隔離 blob 對修改後工作區」，各以 `git diff --no-index -U0 --ignore-cr-at-eol` 取 `+`／`-` 內容行（忽略 `@@` 行號），**各自排序後逐行比對**（不依 diff 輸出順序），Q 等於 P 扣除恰好 1 行 `+BATTLE_FORCE_TIMEOUT = 30 * 60  # 30 分鐘（秒數）`。
      本次 commit 與上一輪 `WaitWindows` 修復無先後依賴（兩者互不含對方內容），`WaitWindows` 修復若尚未 commit，仍屬 P 與 Q 共有的 WIP 行。
      (h) 文件：`project/repeatable/game-automation/pokecard/agent/PROJECT.md`「Contract修復索引」補列本次修復；`items/` 新建 `done-battle-status-timeout-exit.md`（Contract 連結＋濃縮摘要，並明寫「O3 真實驗證待觀察」「恢復時間最長約 30 分鐘（自對戰開始）」「成因未涵蓋」「開戰重設連帶改變 `BattleResult` 20 分鐘基準」）；`items/todo-selfpvp-battle-status-no-exit-when-game-left-battle.md` 補處置說明；`STATE.md` 已完成索引與待辦索引更新；`runtime/PROCESS_LOG.md` append；`pokecard/USER-PROMPT.md` verbatim append 使用者本次指令（「剛剛卡很久哪在哪裡／試著處理一下／我手動把它停掉了／用 /project-run 處理」）。
  - id: O3
    kind: fix
    audit_ref: O1
    covers: real-run-verification
    statement: >
      下次排程實際出現「帳號在 `battle` 狀態、畫面已不在對戰、超過 `BATTLE_FORCE_TIMEOUT` 仍未取得對戰結果」時，log 顯示新出口被執行（`<name> battle timeout -> STATUS_HOME`），之後該帳號 `home` → `enter`（依既有流程）並回到可用狀態。
    verification: >
      以排程產生的 `PokeCard_<date>_Log.txt` 與 Detail log 為證據（AGENT 規則 8 例外：被驗證對象是腳本狀態機的逾時出口本身）。**GREEN 需同時滿足**：
      (i) **確為卡死而非誤殺**：以 `<name> battle timeout -> STATUS_HOME` 的時間為 T，在 T 之前最後 10 分鐘內（`self_pvp_win=True` 帳號與非 self_pvp 目標在對戰頭 20 分鐘不呼叫 `BattleSurrender`，故視窗取逾時前最後 10 分鐘，此時兩種帳號皆已進入 `BattleResult` 的投降階段）：Detail log 該帳號每個 tick 皆出現 `BattleResult fail, battle not found`（Detail log 該行無帳號標記，歸屬以「往前找到最近的一個 `<name> battle` 行」判定，二者之間可夾有 `battle self BattleSurrender`、`[pic_click]… Not Found` 等行，且 `self_pvp_win=False` 帳號每 tick 可有兩行 `battle not found`；或以同視窗內的 `*_battle_not_foun.png` 截圖開檔證實畫面不在對戰，截圖檔名無帳號標記，以開檔後左窗／右窗判定帳號），且視窗內無 `BattleResult: win`／`BattleResult: lose`／`Battle win`／`Battle defeated`／`Battle close`／`Battle draw`／`Finish -> win count` 出現（以這些固定字樣 grep，不用 `win`／`lose` 子字串）；缺此證據的 timeout 事件不計入 GREEN，須在 Evidence 標註為「疑似誤殺」並另立 item。
      (ii) 恢復：事件之後，該帳號的任一張 `Detail\` 自動截圖（時間戳晚於 `battle timeout` log）開檔確認為遊戲畫面（非標題／白屏）；或該時段沒有此類截圖時，事件之後 log 出現該帳號遊戲畫面比對成功的訊號（如 `[pic_click][find] Found: pvp_s1_ready_wanfa.png`、`battle self ready`；`Enter_battle OK` 僅 limit 目標有），並在 Evidence 明寫無截圖的原因；Detail log 的 `Found:` 行沒有帳號標記，須往前找到最近的一個 `accountN run.` 行判斷歸屬。
      觀察項（觀察到才附記，不影響 GREEN）：實際從 `battle` 開始到逾時的時間、非 self_pvp 目標是否也觸發、逾時後是否走到 `RebootRemote()`。
      結案規則：觀察到上述 (i)(ii) 才可 GREEN；尚未觀察到時 Evidence 的 O3 條目以 `status: RED` 標示並附「靜態驗證完成，真實驗證待觀察」（前例：`plans/pokecard-enterbattle-stuck-tab-recovery`），不得寫「已修復」。事件發生頻率不可控，O3 可能長期 RED，屬已知（R5）。
completion: all outcomes GREEN

## Evidence        ← 執行中／後才填

- outcome: O1
  checked: 88
  enumeration: >
    69 條「(行, 字樣)」配對（12 字樣：`BATTLE_FORCE_TIMEOUT` 2、`BATTLE_RESULT_TIMEOUT` 2、`STATUS_BATTLE` 17、`handle_battle(` 1、`handle_battle_end(` 1、`handle_battle_self_ready(` 1、`["status_time"]` 29、`STATUS_HOME` 7、`Battle_Return_TIMEOUT` 2、`BattleResult(` 2、`BattleSurrender(` 3、`BattleReturn(` 2）逐筆列於 `evidence/o1-audit.md`「(A)」表；
    (B) 19 項：5 項 log 統計（556／444／442／545／991）＋1 項截圖張數（982）＋3 張截圖（我自行開檔核對）＋10 列對照表。69 + 19 = 88。基準 sha256 `e3fc2360c1de8b145962af1381628d6d2758d840f86f2c3169b2ed32c6fd607e`、1363 行，開工前驗證相符。
  findings:
    - id: F1
      location: PokeCard.py:1043（備份）`def handle_battle`
      issue: 無逾時出口、不轉 `STATUS_HOME`；畫面離開對戰後無限空轉
      disposition: fix
    - id: F2
      location: PokeCard.py:1094-1095（備份）開戰處 `STATUS_BATTLE` 設定
      issue: 不重設 `status_time`，等夥伴時間被算進 battle 逾時，F1 修復會誤殺合法對戰
      disposition: fix
    - id: F3
      location: PokeCard.py:128（備份）`BATTLE_FORCE_TIMEOUT` 宣告
      issue: HEAD 沒有此宣告（使用者 WIP），隔離 commit 須帶入 1 行
      disposition: fix
    - id: F4
      location: PokeCard.py:427-428、459（備份）`BattleResult`／`BattleReturn` 逾時判斷
      issue: 基準連帶由等夥伴起點變對戰起點（既有缺陷的連帶修正）
      disposition: accept
    - id: F5
      location: PokeCard.py:415（備份）`force_timeout = BATTLE_FORCE_TIMEOUT`
      issue: 從未使用的區域變數
      disposition: accept（不動）
    - id: F6
      location: 差異清單 (d)(e)(f)(g)（`evidence/o1-audit.md`）
      issue: `battle_self_ready` 不加逾時、連續 not found 提早判斷、非 self_pvp 無實跑證據、轉 HOME 後既有流程的可達性只有靜態分析
      disposition: defer（(d)(e)）／accept（(f)(g)）
    - id: F7
      location: `handle_friend_click`（工作區 vs HEAD）
      issue: 工作區 WIP 已刪除 `FRIEND_CLICK_TIMEOUT` 分支，Background「secondary phases 都有逾時出口」只對 HEAD 成立
      disposition: accept（不屬本次；已於 `evidence/o1-audit.md` 註記）
  status: GREEN
  note: (B) 實測值與 QA 基準值完全一致；3 張截圖：163932＝account1 重複登入彈窗＋account2 全白；170507／180017＝account1 私人對戰賽房間＋account2 標題畫面。

- outcome: O2
  evidence: >
    O2(1)(2)(4)(5) 已落實於工作區 `PokeCard.py`（9 個新增行、0 刪除行；`^def ` 43→43；CR 0；無常數數值變動）；(3) 符合。
    (a) hunk 僅限 `handle_battle`／`handle_battle_self_ready` 開戰處；(b) 規則 9a 兩個單行註解區塊；(c) 新增行只用 `time.time()`／`common.write_log()`／`str.format()`，`grep` 無 `all(`／`any(`／`sum(`／`len(`／`max(`／`min(`；
    (d) Jython `compile()` 對工作區與隔離 blob 皆 OK；(e) 離線 stub 測試 1–7 對工作區 ALL PASS，測試 9（隔離 blob）ALL PASS，測試 8（HEAD 原版 FAIL、只有(1)的版本測試 7 FAIL），測試 10（14 個變異全部被抓到，X1 為恆等替換）；
    (g1)(g2) sha256 等式成立、P/Q 排序後差異恰為常數宣告 1 行；詳見 `evidence/o2-implementation.md`。
    (f) 獨立 QA subagent 執行後審核（2026-10-05）：自行重跑 harness（工作區、自行重做的隔離 blob `iso_mine.py` 與 `tiso.py` 逐位元組相同）測試 1–7 全 PASS、測試 8 兩項 FAIL 如預期、10 個變異＋4 個額外變異全被抓到；(g1)(g2)、P/Q 重算成立；69 配對與 (B) 19 項重量一致；唯一缺陷 E1（`o1-audit.md` 對照表 3 列「轉往」誤寫 `STATUS_HOME` 類，實為 `STATUS_EXIT`）已更正，R-1／R-3／R-4 已處理。
    **尚待：(g) 隔離 commit（需使用者授權）；commit 後清除暫存檔並附 `ls`（備份與測試檔在 (g) 驗證前保留）。** (h) 文件已補（PROJECT 索引、`items/done-battle-status-timeout-exit.md`、todo 處置、STATE、PROCESS_LOG、USER-PROMPT）。
  status: RED
  note: 靜態驗證完成；O2 在 commit 並經 QA 執行後審核前不轉 GREEN。

- outcome: O3
  status: GREEN
  evidence: >
    2026-10-06 log-review 核對第一次真實事件（遊戲日 10-05 第 2 輪，18:58:42 排程；工作區版本實跑）：19:13:05 `battle self start`，**19:43:07 `account1`／`account2` `battle timeout -> STATUS_HOME`**（30m02s）。
    (i) 確為卡死而非誤殺：19:33:07–19:43:07 視窗內兩帳號各約 52–53 個 `battle` tick，Detail log `BattleResult fail, battle not found` 155 行，勝負固定字樣（`BattleResult: win|lose`／`Battle win|defeated|close|draw`／`Finish -> win count`）0 行；`191311_battle_not_foun.png`（兩視窗停在「正在尋找對戰對手……」）、`194303_battle_not_foun.png`（「配對錯誤」「即將結束先前未正常結束的對戰」彈窗）開檔確認畫面不在對戰。
    (ii) 恢復：事件後截圖 `201224_pvp_s1_ready_wa.png`（account2 右窗為遊戲「對戰」畫面）、`204143_pvp_s1_ready_wa.png`（account1 左窗私人對戰賽房間、account2「對戰」畫面）開檔為遊戲畫面；log 20:45:50 `battle self start`、20:56:39 `win count: 5/5`。
  note: >
    限制（如實）：觸發的卡死型態是配對停滯（兩視窗「正在尋找對戰對手」），不是「畫面離開對戰」；轉 HOME 後兩帳號在彈窗上又停 20 分鐘（BackTitle 未點掉彈窗，另立 item），靠 `HOME_TIMEOUT` 的 `home timeout -> recover`（20:03:24／20:06:51）關窗重開才恢復，總停滯約 57 分鐘；單一事件，非 self_pvp 目標與「畫面離開對戰」型態仍無實跑證據。
    詳見 `project/repeatable/game-automation/pokecard/items/done-battle-status-timeout-exit.md`「2026-10-06 O3 第一次真實事件」。Contract 整體 `completion: all outcomes GREEN` 仍待 O2（commit）。
