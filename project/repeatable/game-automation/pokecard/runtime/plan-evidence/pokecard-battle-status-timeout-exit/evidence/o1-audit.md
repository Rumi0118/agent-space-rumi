# O1 審計 Evidence — pokecard-battle-status-timeout-exit

基準：修改前工作區備份 `PokeCard.py`，sha256 `e3fc2360c1de8b145962af1381628d6d2758d840f86f2c3169b2ed32c6fd607e`、1363 行（2026-10-05 18:33 開工前實測，與 Contract scope 一致）。commit 前 HEAD ＝ `cbdda75`；`git grep BATTLE_FORCE_TIMEOUT HEAD -- …PokeCard.py` 無輸出（rc=1），`*_TIMEOUT =` 的 HEAD 宣告只有 `ENTER_TIMEOUT`／`SECONDARY_TIMEOUT`／`FRIEND_CLICK_TIMEOUT`／`BACKTITLE_TIMEOUT`／`HOME_TIMEOUT`，**HEAD 不含** `BATTLE_RESULT_TIMEOUT`／`BATTLE_FORCE_TIMEOUT`／`Battle_Return_TIMEOUT`。

## (A) 69 條 (行, 字樣) 配對（行號為修改前備份）

字樣行數：`BATTLE_FORCE_TIMEOUT` 2、`BATTLE_RESULT_TIMEOUT` 2、`STATUS_BATTLE` 17、`handle_battle(` 1、`handle_battle_end(` 1、`handle_battle_self_ready(` 1、`["status_time"]` 29、`STATUS_HOME` 7、`Battle_Return_TIMEOUT` 2、`BattleResult(` 2、`BattleSurrender(` 3、`BattleReturn(` 2，合計 69；12 組合併 `grep -n` 輸出 69 行（逐行核對各只命中一種字樣）。

| 行 | 字樣 | 所在位置 | 影響 | disposition |
|---|---|---|---|---|
| 110 | STATUS_HOME | 常數定義 | 無 | accept |
| 112、113、114、115 | STATUS_BATTLE（×4，含 `_END`／`_SELF_READY`／註解掉的 `_SELF`） | 常數定義 | 無 | accept |
| 127 | BATTLE_RESULT_TIMEOUT | 常數（WIP，HEAD 無） | 無，不帶入隔離 blob | accept |
| 128 | BATTLE_FORCE_TIMEOUT | 常數（WIP，HEAD 無） | **新區塊使用；隔離 blob 須帶入此行** | fix（O2(5)） |
| 129 | Battle_Return_TIMEOUT | 常數（WIP，HEAD 無） | 無，不帶入隔離 blob | accept |
| 338 | STATUS_HOME | `BackTitle` 內判斷 | 無 | accept |
| 339、346、348 | ["status_time"]（×3） | `BackTitle` 內；`BACKTITLE_TIMEOUT` 自己的基準 | 無（BackTitle 不改；逾時轉 HOME 時 status_time 已重設，避免 BackTitle 15 分鐘立即升級） | accept |
| 397 | BattleSurrender( | `def BattleSurrender` | 無 | accept |
| 413 | BattleResult( | `def BattleResult` | 無（不改本體） | accept |
| 414 | BATTLE_RESULT_TIMEOUT | `BattleResult` 區域變數 | 無 | accept |
| 415 | BATTLE_FORCE_TIMEOUT | `force_timeout = …` 從未使用的區域變數 | 無（保留；新出口改在 `handle_battle` 使用此常數） | accept |
| 427 | ["status_time"] | `BattleResult` 20 分鐘判斷 | **基準連帶改變**：由「等夥伴起點」變「對戰起點」（開戰重設後）。既有缺陷（等夥伴 >20 分鐘時，開戰即被迫投降）連帶修正 | accept（差異清單 C(b)） |
| 428 | BattleSurrender( | 同上，逾時呼叫 | 同上 | accept |
| 429、430 | ["status_time"]、STATUS_HOME | 註解掉的舊分支（`#` 開頭兩行） | 無（保留） | accept |
| 455 | BattleReturn( | `def BattleReturn` | 無 | accept |
| 456 | Battle_Return_TIMEOUT | `BattleReturn` 區域變數 | 無 | accept |
| 459 | ["status_time"] | `BattleReturn` 15 分鐘判斷 | 基準同樣由對戰起點起算（battle→battle_end 不重設 status_time；既有行為，開戰重設後基準較準） | accept |
| 460 | STATUS_HOME | `BattleReturn` 逾時轉 HOME | 無（既有出口，battle_end 已有出口，在 helper 內） | accept |
| 1001 | ["status_time"] | `handle_home` BackTitle 成功後重設 | 無（既有流程，逾時後的接手路徑） | accept |
| 1016 | ["status_time"] | `handle_enter`（self_pvp 達標→進 FRIEND_CLICK 前） | 無 | accept |
| 1020、1021、1022、1023 | ["status_time"]、STATUS_HOME ×2 | `handle_enter` ENTER 逾時轉 HOME | 無（既有出口；範本） | accept |
| 1028、1032、1036 | STATUS_BATTLE（×3） | `handle_enter` 內 limit／pool／random 進入戰鬥 | 無（status_time 同時設定，基準＝進入戰鬥，準確） | accept |
| 1029、1033、1037 | ["status_time"]（×3） | 同上 | 無 | accept |
| 1040 | STATUS_BATTLE_SELF_READY | self_pvp 轉 `battle_self_ready` | 無 | accept |
| 1041 | ["status_time"] | 同上；基準語意＝「進入等夥伴」起點 | **在 self_pvp 不等於對戰起點**；由開戰處重設補足 | fix（由 1094–1095 後的新增行處理） |
| 1043 | handle_battle( | `def handle_battle` | **新增逾時出口** | fix（O2(1)） |
| 1051 | BattleSurrender( | `handle_battle` self_pvp 分支 | 逾時時被 `return` 擋下，不再呼叫 | accept |
| 1055 | BattleResult( | `handle_battle` | 逾時時被擋下 | accept |
| 1060 | STATUS_BATTLE_END | `handle_battle` 結果→battle_end | 無 | accept |
| 1062 | handle_battle_end( | `def` | 無 | accept |
| 1065 | BattleReturn( | `handle_battle_end` | 無 | accept |
| 1067 | ["status_time"] | `handle_battle_end` 結束後重設 | 無 | accept |
| 1070 | handle_battle_self_ready( | `def` | 開戰分支內新增 2 行重設 | fix（O2(2)） |
| 1082、1085 | STATUS_BATTLE_SELF_READY（×2） | 等夥伴判斷 | 無（不加逾時，defer 於 C(d)） | accept |
| 1094、1095 | STATUS_BATTLE（×2） | **開戰處：只改 status，不重設 status_time** | 等夥伴 >30 分鐘時新出口會誤殺剛開始的對戰（QA 於 harness 實測復現） | fix（其後各加 1 行重設） |
| 1102、1110 | ["status_time"]（×2） | `handle_friend_click` | 無 | accept |
| 1116、1121、1134 | ["status_time"]（×3） | `handle_daily_get`（1116 為 SECONDARY 逾時判斷、1121／1134 為重設） | 無（secondary 狀態，有 SECONDARY_TIMEOUT） | accept |
| 1140、1145、1150 | ["status_time"]（×3） | `handle_daily_reward`（同上結構） | 無 | accept |
| 1156、1161 | ["status_time"]（×2） | `handle_mail_receive`（同上結構） | 無 | accept |
| 1183 | ["status_time"] | `handle_exit` self_pvp 未達標→重試 ENTER | 無 | accept |
| 1231、1256 | ["status_time"]（×2） | `RunPool`／`RunSelfPVP` 啟動初始化 | 無（battle 進入前必經設定，status_time 非 None） | accept |
| 1285 | ["status_time"] | `MaintainAccount` | 無 | accept |
| 1294、1296、1297、1298 | STATUS_HOME、STATUS_BATTLE、STATUS_BATTLE_END、STATUS_BATTLE_SELF_READY | `STATUS_HANDLER` 對照表 | 無 | accept |
| 1299 | STATUS_BATTLE_SELF | 註解掉的 handler | 無 | accept |

> 註：上表的列為群組列（`grep -n` 的 69 行逐行都落在某一列內，disposition 為 fix 者只有 128、1041、1043、1070、1094、1095 共 6 條；其餘 63 條皆 accept）。以 `grep -n` 原始輸出為準。

## (B) 19 項實測

主 log：`<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\PokeCard_2026-10-05_Log.txt`（207343 bytes）；Detail log：`…\Detail\PokeCard_2026-10-05_Log.txt`（646246 bytes）。時間窗 16:37:00–18:01:00，`HH:MM:SS` 前綴篩選。

| # | 項目 | 實測值 | 基準值 |
|---|---|---|---|
| 1 | 主 log `Status: battle$` | 556 | 556 |
| 2 | 主 log `Status: battle_self_ready$` | 444 | 444 |
| 3 | 主 log `account2 not ready` | 442 | 442 |
| 4 | 主 log `battle self BattleSurrender` | 545 | 545 |
| 5 | **Detail log** `BattleResult fail, battle not found` | 991 | 991 |
| 6 | `Detail\*_battle_not_foun.png`，檔名時間 16:39:00–18:01:00 | 982（全目錄 1007） | 982 |

3 張截圖（我自行開檔）：
- `163932_battle_not_foun.png`：左窗（account1）彈窗「偵測到此帳號已透過其他裝置登入。將結束遊戲。」＋OK 鈕；右窗（account2）整窗全白。桌面時間 下午 04:39。
- `170507_battle_not_foun.png`：左窗（account1）私人對戰賽房間（密語欄、「對戰！」鈕）；右窗（account2）Pokémon TCG Pocket 標題畫面（「點擊畫面開始遊戲」，Ver.1.7.5）。05:05。
- `180017_battle_not_foun.png`：同 170507 的畫面（account1 私人對戰賽房間、account2 標題畫面），06:00。account1 房間 55 分鐘以上仍存在。

10 列對照表（修改前備份為準）：

| 函式 | 逾時出口 | 位置 | 轉往 | 常數 |
|---|---|---|---|---|
| `handle_home` | 有 | 本體：`home_since` 超過 → `BackTitle(force)` 階梯 | 恢復成功→`STATUS_ENTER` | `HOME_TIMEOUT` |
| `handle_enter` | 有 | 本體（1020） | `STATUS_HOME` | `ENTER_TIMEOUT` |
| `handle_battle` | **無** | — | — | — |
| `handle_battle_end` | 有 | helper：`BattleReturn()`（459–461） | `STATUS_HOME` | `Battle_Return_TIMEOUT` |
| `handle_battle_self_ready` | 無（等夥伴無限） | — | 另一帳號脫離後自然恢復 | — |
| `handle_friend_click` | **無（工作區）**；HEAD 有（HEAD 1097：`> FRIEND_CLICK_TIMEOUT`，常數 HEAD 119）；工作區 WIP 已刪除該分支與常數 | — | — | — |
| `handle_daily_get` | 有 | 本體（備份 1117–1122／1141–1146／1157–1162，寫 `timeout -> STATUS_EXIT`、`secondary_timeout=True`） | `STATUS_EXIT` | `SECONDARY_TIMEOUT` |
| `handle_daily_reward` | 有 | 本體（同上結構） | `STATUS_EXIT` | `SECONDARY_TIMEOUT` |
| `handle_mail_receive` | 有 | 本體（同上結構） | `STATUS_EXIT` | `SECONDARY_TIMEOUT` |
| `handle_exit` | 無（`ExitAPP` 內部處理） | helper | — | — |

`BATTLE_FORCE_TIMEOUT` 在備份內只有兩行：128（宣告）與 415（`BattleResult` 內 `force_timeout = BATTLE_FORCE_TIMEOUT`，之後從未使用；備份內無其他引用）。

> 修正 Background 敘述：「secondary phases 都有逾時出口」對 `handle_friend_click` 在**工作區**不成立（WIP 已刪除），HEAD 才成立；`handle_battle` 無出口的結論兩者一致。

## (C) 新舊行為差異清單

- (a) `handle_battle` 新增逾時出口：`status_time` 嚴格大於 `BATTLE_FORCE_TIMEOUT`（30 分鐘）→ log、轉 `STATUS_HOME`、重設 `status_time`、`return`；所有 `target`（self_pvp／limit／pool／random）共用。
- (b) `handle_battle_self_ready` 開戰分支（`find_all == 2`）兩帳號 `status_time` 重設為現在。連帶：`BattleResult` 的 20 分鐘 `BattleSurrender` 與 `BattleReturn` 的 15 分鐘，其基準由「等夥伴起點」改為「對戰起點」（既有缺陷的連帶修正：舊行為在等夥伴 >20 分鐘後開戰，應贏的帳號一開戰即被迫投降）。
- (c) 不改 `BattleResult` 本體（未使用的 `force_timeout` 與註解掉的舊 `STATUS_HOME` 分支保留）。
- (d) 不在 `battle_self_ready` 另加逾時；夥伴帳號脫離卡死狀態後自然恢復（defer）。
- (e) 「連續 battle not found 次數」提早判斷屬精準度改善，defer。
- (f) 非 self_pvp 目標沒有實跑證據，accept；其 `status_time` 為進入戰鬥時設定，基準準確。
- (g) 逾時轉 `STATUS_HOME` 後 `handle_home → BackTitle → handle_enter → 重新配對` 為既有流程（靜態可達性分析：`STATUS_HANDLER[STATUS_HOME]`＝`handle_home`；`handle_home` 以 `home_since is None` 起算，BackTitle 成功轉 `STATUS_ENTER`；測試 6 以 stub 證明轉出狀態可被接手），**未經真實驗證**，標題畫面能否由 BackTitle 清單走回 HOME 屬 O3。
- (h) HEAD 沒有 `BATTLE_FORCE_TIMEOUT` 宣告，隔離 commit 須帶入 1 行（與工作區 128 行逐字相同），否則 HEAD 基準上 `NameError`；`BATTLE_RESULT_TIMEOUT`／`Battle_Return_TIMEOUT` 不帶入（隔離 blob 不使用）。

## 暫存檔清除

O1 使用的指令皆為唯讀 grep／awk／`ls`，備份 `PokeCard.pre.py` 及測試腳本在 session scratchpad（見 o2-implementation.md「清除」）。
