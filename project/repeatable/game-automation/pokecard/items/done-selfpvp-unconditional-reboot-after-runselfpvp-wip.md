# 工作副本 `PokeCard.py` 的 main 在 `RunSelfPVP(5)` 後無條件 `RebootRemote`（與 git HEAD 的「條件式」不同），10-16 run 實際多花 5 分 25 秒（2026-10-16 發現）

> 純事實記錄。`PokeCard.py` 是使用者 WIP，我不改；是否為有意為之請使用者裁示。

## 事實

- git HEAD（遊戲 repo，`git diff` 的 `-` 側）：`RunSelfPVP(5)` 後 `if not CheckDailyFinish('daily_reward', "exists"): utility.RebootRemote()`，只在 daily_reward 沒鎖上時才重開機（對應 [done-runselfpvp-conditional-reboot.md](done-runselfpvp-conditional-reboot.md)）。
- 工作副本（mtime 2026-10-16 16:43:53，`PokeCard.py:1371–1373`）：`RunSelfPVP(5)` → `utility.RebootRemote()`（無條件）→ `utility.CloseRemote()` → `RunPool(limit,50)`。`git diff --stat`＝88 增／82 減（10-13、10-14 記錄為 87／79）。
- 10-16 14:16 run（載入 13:59:26 版）：15:51:07 `RunSelfPVP COMPLETE`，同秒 `PokeCard_daily_reward_2026-10-16_Log.txt created`（daily_reward 已鎖）；15:51:10 `RunCMD C:\Tools\Reboot.bat` → 15:56:35 `EnterGame Reboot.bat` 完成（**5 分 25 秒**）→ 15:56:41 `CloseRemote fail` → `MAIN: RunSelfPVP done -> RunPool(limit,50)`。`155107_RebootRemote.png` 顯示重開機前兩個視窗都在空「禮物盒」頁（沒有商店分頁）。
- 10-15 14:48 run（載入版本未直接確認）：16:42:23 `RunSelfPVP COMPLETE` → 16:42:26 `MAIN: RunSelfPVP done` 只隔 3 秒，沒有 Reboot.bat。
- 工作副本與 HEAD 的差異還包含 `friend_click` 的 chunk 化邏輯、`FRIEND_CLICK_TIMEOUT`／`FRIEND_CLICK_CHUNK_SIZE` 被移除、`handle_friend_click` 的逾時段被移除（已在 [todo-friendclick-slow-efficiency-measurement.md](todo-friendclick-slow-efficiency-measurement.md) 與 `plans/pokecard-friendclick-check-region-scope/evidence/HEAD_vs_wip_1780562428575.txt` 記過的 WIP 範疇；本次 diff 讀過但未逐項比對與 10-14 的差別）。

## 使用者裁示（2026-10-17，逐字摘要）
- **無條件 reboot 是刻意的 workaround**：每日收取完理論上要能 exit game 把視窗關掉，然後 `RunPool` 再一次開一個遊戲帳號開始運行；但**不明原因遊戲視窗就是不關**，只好乾脆 reboot，免得殘留 account2 無窮迴圈跑一整天都跑不完。
- **能解決根本問題就能拿掉這個 workaround。**

## 程式碼事實（2026-10-17 唯讀核對 `PokeCard.py` 與遊戲 repo 歷史；不是成因結論）
- `handle_exit` 的 self_pvp 分支（`PokeCard.py:1205–1223`）：`win_count >= win_target` 時只設 `STATUS_IDLE`，**沒有呼叫 `ExitAPP`**，註解寫「保留 MuMu 視窗，RunPool 接著用」；其他 target 才走 `ExitAPP(acc)`。這與使用者預期的「每日收取完會 exit game 關視窗」不同——**程式碼對 self_pvp 正常打完是刻意不關視窗**。
- 歷史：該註解的原型由 commit `f7d9a52`（作者日期 2026-08-25，內容含 08-22 session 修復）加入（當時是 self_pvp 一律 `STATUS_IDLE` 後 return，不呼叫 `ExitAPP`）；現行版本多了 `win_count>=win_target`／`reboot_count>3` 的分支。
- 另有 `36a7f3e`（2026-09-20）把 `RebootRemote()` 改為「`daily_reward` 未鎖才重開」（commit 訊息記載 3 次一晚的無條件重開被視為多餘）；`6f132ef`（2026-09-30）在 `RunSelfPVP(5)` 與 `RunPool` 間加 `CloseRemote()`（訊息記載：使用者回報 RunPool 開兩個帳號視窗時 CRD 撐不住雙開，且 RunSelfPVP 的視窗還開著）。
- 非嚴格版 `ExitAPP(acc)` 是沒有次數上限的 `while True`（嚴格版 `strict=True` 上限 5 次）。
- 10-17 detail log 核對（`ExitAPP`／`exit` 行）：自我對戰區段 `account2 exit` 18:25:32、`account1 exit` 18:30:11 **前後沒有任何 `ExitAPP` 行**（與 self_pvp 分支不呼叫 `ExitAPP` 一致）；`ExitAPP` 只出現在 `RunPool(limit)`：20:10:41 `account1 exit`→`ExitAPP start`→`closeMUMU`×2（20:10:42、20:10:43）→`finish` 20:10:44，之後 20:11:14 `EnterGame launching account2`；20:44:52 `account2 exit`→`closeMUMU`×2→`finish` 20:44:55。所以 `ExitAPP` 本身在 `RunPool` 路徑可用（各 2 次點擊、約 3 秒）。

## 不能說
- 「視窗不關」使用者經驗的來源：**無證據**。可能是上述 self_pvp 路徑本來就不關、也可能是某次 `ExitAPP` 卡住／不收斂、或其他原因；目前沒有哪一次的 log／截圖被指認為「該關沒關」的樣本。
- 重開機本身是否讓 RunPool 更穩：無證據（只有 10-16、10-17 兩個樣本，都是 5:25）。

## 待使用者／待查
- 已答：無條件重開機是刻意的 workaround（見上）。
- 待查（唯讀）：找一個「該關沒關」的 log 樣本（`RunSelfPVP` 結束後視窗殘留、或殘留 account2 無窮迴圈）；以及 `CloseRemote`／`EnterGame` 在 `RunSelfPVP`→`RunPool` 交接時的行為。需要使用者同意或提供那次的日期。

## 2026-10-17 補記（區段 D：第 2 個樣本；總覽見 [todo-run-time-breakdown-20261017-overview.md](todo-run-time-breakdown-20261017-overview.md)）

- 10-17 手動 run（載入工作副本 mtime 16:43:53，`PokeCard.py:1369–1375` 仍是無條件 `RebootRemote()`）：18:30:11 `RunSelfPVP COMPLETE`，同秒 `PokeCard_daily_reward_2026-10-17_Log.txt created`（daily_reward 已鎖）→ 18:30:14 `RunCMD C:\Tools\Reboot.bat` → 18:35:39 `EnterGame Reboot.bat` 完成（**5 分 25 秒**，與 10-16 的 5:25 相同）→ 18:35:43 `CloseRemote fail`→`MAIN: RunSelfPVP done -> RunPool(limit,50)`。
- 重開機之後 RunPool account1 又經過 `launching account1` 18:36:32→`OPEN 129s` 18:38:38→第一場戰鬥就緒 18:42:03（6:20）；這段啟動時間有多少是重開機造成（若不重開，視窗本來就在）：無證據，不下結論。
- 效率規劃（僅規劃）：HEAD 的條件式是「`daily_reward` **未**鎖才重開」，本次重開當下已鎖，照 HEAD 這次不會重開，上界可省 5:25。**但使用者已裁示（見「使用者裁示」）重開是為了防視窗殘留，所以不能單純改回 HEAD 條件式；要先解決「視窗不關」的根本問題。**
- 累計樣本：10-16、10-17 各 1 次 5:25；10-15 無重開機（見上）。


### 裁示結果(2026-11-10)
- 使用者在第 2 輪回答「以積極處理方向來說該怎麼規劃」→ 沒有選不處理。做法見 todo-phase-b-round2-active-plan-20261110.md 對應家族段：先唯讀查事實（原始碼逾時出口＋10-30 以後 log），有近期證據才排進階段 C，沒有證據只記最後發生日，不新增機制。此項 待裁示 視為已裁示。


## 2026-11-24 /game-fix --all pokecard 重新判定（使用者取消 11-16「全部保留不動」裁示後）
### 事實（現況，以 live 為準）
- 本項說工作副本 `RunSelfPVP(5)` 後無條件 `RebootRemote`、與 git HEAD 的條件式不同。現在工作副本該行是註解（約 1931 行），無條件重開機不存在；11-22 17:59:50、11-23 18:19:41 `RunSelfPVP COMPLETE` 後直接 `RunPool(limit,50)`，沒有 `Reboot.bat`。
- 兩種版本（無條件／條件式）的差異已不存在，沒有需要再核對的 WIP。
### 結果
- 依現況收尾，檔名改 `done-`。
