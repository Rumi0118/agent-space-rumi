# 已處理（靜態驗證完成，O3 待觀察）— `handle_battle()` 加逾時出口＋開戰重設 `status_time`

**日期**：2026-10-05
**Contract**：[`plans/pokecard-battle-status-timeout-exit`](../../../../../plans/pokecard-battle-status-timeout-exit/pokecard-battle-status-timeout-exit.md)
**對應待辦**：[done-selfpvp-battle-status-no-exit-when-game-left-battle.md](done-selfpvp-battle-status-no-exit-when-game-left-battle.md)
**狀態**：O1 GREEN、O2 靜態驗證完成；**PokeCard.py 修改在遊戲 repo 工作區，尚未 commit（待使用者授權）**；**O3 已於 2026-10-05 19:43 真實事件驗證（GREEN，單一事件；見文末 2026-10-06 一節）**。不得寫「已修復」。

## 摘要

使用者指示（2026-10-05）：「剛剛卡很久哪在哪裡／試著處理一下／我手動把它停掉了／用 `/project-run` 處理」，沿用「最小幅度、不新增函式」裁示。

改了兩處（共 9 個新增行、0 刪除行，`^def ` 仍 43，無任何常數數值變動）：

1. `handle_battle()`：`time.time() - acc["status_time"] > BATTLE_FORCE_TIMEOUT`（30 分鐘，嚴格大於）→ 寫 `<name> battle timeout -> STATUS_HOME`、轉 `STATUS_HOME`、重設 `status_time`、`return`，交給既有 `handle_home → BackTitle → handle_enter` 流程恢復並重新配對。所有 `target`（self_pvp／limit／pool／random）共用。
2. `handle_battle_self_ready()` 開戰分支（`find_all == 2`）：兩帳號 `status_time` 設為現在。原因：self_pvp 的 `status_time` 在轉入 `battle_self_ready` 時設定（等夥伴起點），開戰時不重設；若等夥伴 >30 分鐘，新出口會在對戰第一個 tick 誤殺合法對戰（QA 的 harness 實測復現；當日 15:33–16:27 有 54 分鐘 home／重開機循環，`180017` 證明房間可等 55 分鐘以上）。

驗證：Jython 2.7b3 `compile()`；離線 stub 測試（account1／account2 輪流，含邊界 1800／1801 秒、limit／pool、逾時後 `handle_home` 接手、開戰重設兩種對稱情境）ALL PASS；對 HEAD 原版與「只有(1)沒有(2)」各自 FAIL（證明測試有鑑別力）；14 個變異全數被抓到；對隔離 blob 重跑 ALL PASS；(g1)(g2) 兩條 sha256 等式成立。QA 計畫審核 4 輪（D1–D8、N1–N5）。完整 Evidence 見 Contract 的 `evidence/`。

## 要如實記錄的限制與風險

- **恢復時間最長約 30 分鐘（自對戰開始）**，不是即時；本事件若有此出口，約開戰後 30 分鐘就會恢復，而不是空轉到 18:00。
- **成因未涵蓋**：account2 為什麼 16:39 白屏、回標題畫面，以及 account1 同時出現「已透過其他裝置登入」彈窗，沒有證據關聯，見 [todo-duplicate-login-popup-account-kicked.md](todo-duplicate-login-popup-account-kicked.md)。
- **開戰重設連帶改變既有行為**：`BattleResult` 的 20 分鐘 `BattleSurrender` 與 `BattleReturn` 的 15 分鐘，基準由「等夥伴起點」變「對戰起點」。舊行為在等夥伴 >20 分鐘後開戰時，應贏的帳號一開戰就會被迫投降，是既有缺陷的連帶修正。
- 逾時轉 HOME 後，`BackTitle` 15 分鐘升級仍可能走到 `RebootRemote()`（整台遠端機器重開，影響另一帳號）；標題畫面能否由 `BackTitle` 清單走回 HOME 無離線驗證方式，只有當日 16:07–16:08 開機後的實際流程為間接證據。
- 非 self_pvp 目標沒有實跑證據。
- **commit 注意**：HEAD（`cbdda75`）沒有 `BATTLE_FORCE_TIMEOUT` 宣告（使用者 WIP），隔離 commit 必須另帶入該行（與工作區 128 行逐字相同），否則 `NameError`。與 `WaitWindows` 修復（也尚未 commit）互不依賴。

## 未完成

- **O3**：下次排程出現「`battle` 狀態、畫面已不在對戰、超過 30 分鐘」時，需同時滿足：(i) 逾時前最後 10 分鐘 Detail log 該帳號每 tick 有 `BattleResult fail, battle not found` 且無勝負字樣（排除誤殺）、(ii) 事件後帳號回到遊戲畫面。事件頻率不可控，O3 可能長期 RED。
- 隔離 commit 與 push：待使用者授權（需向使用者明列「帶入常數宣告 1 行」與「開戰處 2 行重設」兩點）。

## 2026-10-06 O3 第一次真實事件（log-review 核對；Contract Evidence 同步）

遊戲日 10-05 第 2 輪（18:58:42 排程；修改在 18:33 進工作區，folder mode 下次啟動生效）：19:13:05 開戰、**19:43:07 兩帳號 `battle timeout -> STATUS_HOME`（30m02s）**，新出口真實觸發。依 Contract O3 判準核對：
- (i) 確為卡死而非誤殺：19:33:07–19:43:07 視窗內兩帳號各約 52–53 個 `battle` tick，Detail log `BattleResult fail, battle not found` 155 行，勝負字樣 0；`191311_battle_not_foun.png` 顯示兩視窗停在「正在尋找對戰對手……」、`194303_battle_not_foun.png` 顯示「配對錯誤」「即將結束先前未正常結束的對戰」彈窗（成因與彈窗處理見 [todo-selfpvp-matchmaking-searching-opponent-30min.md](todo-selfpvp-matchmaking-searching-opponent-30min.md)）。✔
- (ii) 恢復：事件後截圖 `201224_pvp_s1_ready_wa.png`（account2 右窗在遊戲「對戰」畫面）、`204143_pvp_s1_ready_wa.png`（account1 左窗在私人對戰賽房間、account2 在「對戰」畫面）；log 20:45:50 `battle self start`、20:48:19／20:52:25／20:56:38 `Battle win`、20:56:39 `win count: 5/5`。✔

**但恢復並非靠新出口本身快速完成**：轉 HOME 後兩帳號在「配對錯誤」彈窗上停了 20 分鐘（`BackTitle` 沒點掉彈窗，見 [todo-backtitle-matchmaking-error-dialogs-not-dismissed-20min.md](todo-backtitle-matchmaking-error-dialogs-not-dismissed-20min.md)），直到 `HOME_TIMEOUT` 20 分鐘的 `home timeout -> recover`（20:03:24／20:06:51）→ 關窗重開 → `EnterGame`（20:10:20 OPEN）才恢復，總停滯 19:13→20:10（約 57 分鐘），其中新出口讓腳本在 30 分鐘後轉入 home 階梯；相較 18:00 手動停止前的無限空轉，確實有出口。

**狀態**：O3 觀察條件滿足（單一事件、卡死類型為配對停滯而非「畫面離開對戰」）；O2 仍待 commit（工作區版本實跑）。恢復時間、成因均如上述限制。

## 已搬至（2026-12-05 領域規則掃描）

- agent/PROJECT.md §11

## 2026-12-08 第一次「畫面已離開對戰」型事件（使用者問「是不是卡住了」時現場核對）

- 17:53:28 `battle self start`；account2 17:53:40 起 `BattleResult fail, battle not found`（正常等開戰時也會有），17:55:39 對手贏；account2 畫面 17:55:50 出現其他裝置登入彈窗（見 todo-duplicate-login-popup-account-kicked.md），18:19 為遊戲標題畫面。account1 停在私人房 `account2 not ready`。
- **18:23:42 `account2 battle timeout -> STATUS_HOME`**（開戰後 30 分 14 秒）→ `home` → 18:26:07 `Status: enter`，18:26:30 導覽圖示 `1778119210457.png` Found。
- O3 判準：(i) 逾時前持續 `battle not found`、該帳號無勝負字樣；(ii) 事件後回到遊戲畫面。兩條都符合。標題畫面可由現有 `BackTitle` 走回（原 item「待查證」第 2 項有直接證據）。單一事件。
- 代價：約 30 分鐘（17:53→18:23）才轉出；`handle_battle()` 在逾時前沒有辨識「標題畫面／其他裝置登入彈窗」的分支。
