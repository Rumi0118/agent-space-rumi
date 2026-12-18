# TODO — 改寫 `EnterGame()`：能偵測 account1／account2，並可用 `EnterGame(acc)` 操作特定帳號，不再混用（2026-10-04 使用者裁示）

## 使用者裁示（原話整理）

改寫 `EnterGame()`，讓它：
- 有辦法**偵測 account1 跟 account2**（目前哪個視窗在運行）；
- 用法和其他函式一樣，可以用 **`EnterGame(acc)` 操作特定帳號**，而不是像現在「混用」。

## 目前程式碼現況（`PokeCard.py`，約260-303行，2026-10-04 已讀）

- `EnterGame()` 無參數：先 `RunningCheck()`（`find_games` 數量 ≥ enable 帳號數）通過就 return；否則對**每個 enable 帳號**依序 `utility.RunCMD(acc["path"], 50)` 啟動，再 `RunningCheck(600)`。
- 「偵測哪個帳號視窗在運行」的邏輯只存在於函式尾端的重試段：`findAll("1783245393016.png")`，以 `m.getX() < 800` 判 account1，否則 account2，並同時設定該帳號 `region`，再只對缺的帳號重試 `RunCMD`。前半段的啟動不會先做這個偵測，所以會對仍在運行的視窗再啟動一次（對「已在運行的實例再啟動」的行為沒有證據）。
- 呼叫點（HEAD，2026-10-04）：`BackTitle()` 的 `not region` 分支（約310行）、`Game_run()`（約1153行）、`OpenGame()`（約1236行）、`MaintainAccount()`（約1244行），皆無參呼叫。
- `RunningCheck()`／`find_games()` 以所有 enable 帳號都有 `region` 才回傳；timeout 時不清除舊 `region`。

## 設計時已查證的注意事項（QA 審核，供動手時對照，不是已定案設計）

1. 整機重開（`RebootRemote()`）後，`BackTitle()` 只會把**呼叫者**的 `region` 設 None；若 `not region` 分支改成 `EnterGame(acc)` 且只啟動 `acc`，另一帳號的視窗（整機重開後也不在了）就永遠不會被啟動，之後可能互相輪流觸發整機重開。無參版目前會一次啟動所有缺窗的 enable 帳號，這個行為要保留（或讓 `EnterGame(acc)` 也能補啟動其他缺窗的 enable 帳號）。
2. 偵測用的 `x<800` 判定是以「兩個視窗一起啟動時的位置」為依據（10-03 account1 X 約 503–506，account2 約 1114）；只重啟單一 MuMu 實例後視窗是否落回原位沒有證據。
3. 偵測函式若會順手清除各帳號 `region`，會讓後續 `ExitAPP` 在 `region=None` 時退回全螢幕搜尋；偵測只應設定找到的帳號，不清除別人的 `region`。
4. `Game_run`、`OpenGame`、`MaintainAccount` 三處既有無參呼叫的語意要維持不變（所有 enable 帳號）。
5. 與 [todo-backtitle-home-unify-restart-window-then-reboot.md](todo-backtitle-home-unify-restart-window-then-reboot.md) 相依：該項「有問題只重開視窗」需要本項提供的「只啟動缺窗／指定帳號」能力。

## 流程備註

- `PokeCard.py` 工作區有使用者未 commit WIP（commit 用 HEAD 快照隔離）；commit／push 前先問使用者；需走 `/project-run`。
- 要求最小幅度修改。

## 待裁示

純記錄，尚未動手。建議先做本項（`EnterGame` 偵測／指定帳號），再做 [todo-backtitle-home-unify-restart-window-then-reboot.md](todo-backtitle-home-unify-restart-window-then-reboot.md)。

## 2026-10-04 處置：已實作（commit 與 O3 待辦）

走 `/project-run` 完成：[`plans/pokecard-entergame-detect-per-account`](../../../../../plans/pokecard-entergame-detect-per-account/pokecard-entergame-detect-per-account.md)，摘要見 [done-entergame-detect-per-account.md](done-entergame-detect-per-account.md)。上方「設計時已查證的注意事項」第 1 點（整機重開後只啟動呼叫者）已落實為「`BackTitle()` 的 `not region` 分支維持無參 `EnterGame()`」。已 commit `eb38844`（push origin+nas）；**O3 待觀察。**


### 裁示結果(2026-11-10)
- 使用者在第 2 輪回答「以積極處理方向來說該怎麼規劃」→ 沒有選不處理。做法見 todo-phase-b-round2-active-plan-20261110.md 對應家族段：先唯讀查事實（原始碼逾時出口＋10-30 以後 log），有近期證據才排進階段 C，沒有證據只記最後發生日，不新增機制。此項 待裁示 視為已裁示。


## 2026-11-24 /game-fix --all pokecard 重新判定
- 現況：`PokeCard.py:336 def EnterGame(acc=None)`——`acc` 為 None 時用 `accounts` 內啟用的全部帳號，否則只處理指定帳號；log 也有逐帳號訊息（`EnterGame retry missing: ['accN','accN']` 等）。要求已實作，對應 [done-entergame-detect-per-account.md](done-entergame-detect-per-account.md)（STATE.md 第 112 行已寫「已實作」）。本項是同一要求的舊 todo。
- 依現況收尾，檔名改 `done-`。

## 已搬至（2026-12-05 領域規則掃描）

- agent/PROJECT.md §9
