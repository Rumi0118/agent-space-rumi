# TODO — self_pvp 的 `battle` 狀態沒有任何逾時出口：帳號畫面離開對戰後空轉約80分鐘，另一帳號在 `battle_self_ready` 一直等（2026-10-05 發現；使用者手動停止）

## 現況（純事實）

遊戲日 10-05（15:33:40 啟動，`RunSelfPVP(5)`，18:00:22 排程器 `Stop-GameScripts`＝使用者手動停止）：

- 16:37:35 第2場 `battle self start`；16:39:29 account1 贏（`win count: 2/5`）。
- **16:37:40 起 account2 一直停在 `Status: battle`**，每約7秒一輪 `battle self BattleSurrender` → `[pic_click][exist] Not Found: 1778133451268.png` → `BattleResult fail, battle not found` → `BattleResult surrender fail`，並存一張 `*_battle_not_foun.png`；`Detail\` 內此型截圖 16:39:32–18:00 共 **886** 張。
- account2 的畫面（`163932_battle_not_foun.png`、`170507_battle_not_foun.png`、`180017_battle_not_foun.png`，皆已開檔）：16:39:32 為白屏（account1 同時出現「偵測到此帳號已透過其他裝置登入。將結束遊戲。」彈窗，見 [todo-duplicate-login-popup-account-kicked.md](todo-duplicate-login-popup-account-kicked.md)），17:05 與 18:00 都是**遊戲標題畫面**（Pokémon Pocket「點擊畫面開始遊戲」），兩張一模一樣。
- 同一時段 account1：16:39 贏後 `battle_end` → 16:52:29 `BattleReturn timeout BackTitle` → `home` → 17:04:39 重新建房設密碼 → 17:05:12 起 `Status: battle_self_ready` 一直印 `account2 not ready`，到 18:00 共 442 次（account2 的 `battle` 與 account1 的 `battle_self_ready` 約每6秒交錯一輪，`Status: battle` 443 次、`battle_self_ready` 442 次）。
- 本輪 win_count 停在 2/5，之後沒有任何進展；使用者 18:00:22 手動停止。

## 程式碼對照（已讀，`PokeCard.py`）

- `handle_battle()`（約1043行）：self_pvp 時 `self_pvp_win` 為 False 的帳號每次呼叫 `BattleSurrender(acc)`，之後 `BattleResult(acc)`；只有 `win in ("lose","win")` 才轉 `STATUS_BATTLE_END`，`"useout"` 轉 `STATUS_IDLE`；**沒有逾時判斷、沒有呼叫 `BackTitle`、沒有轉 `STATUS_HOME` 的路徑**。
- `BattleResult()`（約414行）：宣告了 `force_timeout = BATTLE_FORCE_TIMEOUT`（30分鐘）但**從未使用**；`status_time` 超過 `BATTLE_RESULT_TIMEOUT`（20分鐘）時只呼叫一次 `BattleSurrender(acc)`（同一行為，不改變狀態）；原本的 `STATUS_HOME` 逾時分支已被註解掉。
- `handle_battle_self_ready()`（約1070行）：只有兩個帳號都在 `battle_self_ready` 才會開始；另一帳號不在時印 `accountN not ready` 後 `return`，沒有等待上限。
- 對照其他狀態：`enter`（`ENTER_TIMEOUT` 10分鐘→`home`）、`home`（`HOME_TIMEOUT`）、各 secondary phase（`SECONDARY_TIMEOUT`）都有逾時出口；`battle` 沒有。

## 待查證（未確認，不是結論）

1. 16:39 account2 為什麼白屏→回標題畫面（遊戲被關？重啟？「已透過其他裝置登入」彈窗是 account1 窗，兩者關聯沒有證據）。
2. 若 `battle` 有逾時出口轉 `STATUS_HOME`，標題畫面能否由 `BackTitle()` 現有清單走回 HOME（10-03 之前重開機後的標題→HOME 流程是走 `BackTitle`，有實跑證據，但從 `battle` 狀態轉入的情境沒有）。

## 與既有 item 的關係

- [todo-selfpvp-surrender-battle-end-stall-13min.md](todo-selfpvp-surrender-battle-end-stall-13min.md)（10-02）是 `battle_end` 狀態空轉（畫面仍在對戰）；本項是 `battle` 狀態空轉（畫面已離開對戰），狀態與畫面都不同，依方法論 5 分開記錄。
- [todo-account2-stuck-on-profile-page-home-loop.md](todo-account2-stuck-on-profile-page-home-loop.md) 是 `home` 狀態卡住（已由 `plans/pokecard-backtitle-home-recover-unify` 處理）；`battle` 狀態不經過那條階梯。

## 待裁示

純記錄；使用者已指示用 `/project-run` 處理（見 `plans/` 下對應 Contract）。

## 2026-10-05 處置

使用者指示用 `/project-run` 處理，已完成 Contract［`plans/pokecard-battle-status-timeout-exit`］並在工作區修改（`handle_battle()` 逾時出口＋`handle_battle_self_ready()` 開戰重設 `status_time`），細節與限制見 [done-battle-status-timeout-exit.md](done-battle-status-timeout-exit.md)。**尚未 commit；O3 待觀察。**「待查證」第 1 項（account2 為何白屏）仍未查明；第 2 項（標題畫面能否由 BackTitle 走回 HOME）仍只有間接證據。

> 更正（2026-10-05，QA 執行後審核 R-4）：上文「程式碼對照」寫「各 secondary phase 都有逾時出口」只對 HEAD 成立；工作區 WIP 已刪除 `handle_friend_click` 的 `FRIEND_CLICK_TIMEOUT` 逾時分支（見 Contract `evidence/o1-audit.md`）。`handle_daily_get`／`daily_reward`／`mail_receive` 的逾時出口轉 `STATUS_EXIT`（設 `secondary_timeout=True`），不是 `STATUS_HOME`。


### 裁示結果(2026-11-10)
- 使用者在第 2 輪回答「以積極處理方向來說該怎麼規劃」→ 沒有選不處理。做法見 todo-phase-b-round2-active-plan-20261110.md 對應家族段：先唯讀查事實（原始碼逾時出口＋10-30 以後 log），有近期證據才排進階段 C，沒有證據只記最後發生日，不新增機制。此項 待裁示 視為已裁示。


## 2026-12-08 結案

- 30 分鐘出口 live 確認：18:23:42 `account2 battle timeout -> STATUS_HOME`，之後自我對戰打到 5/5。原「O3 待觀察」完成。相關：done-battle-status-timeout-exit.md。
