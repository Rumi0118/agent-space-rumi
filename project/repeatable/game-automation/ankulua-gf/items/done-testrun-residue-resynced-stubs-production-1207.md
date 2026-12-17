# TestRun.lua 殘留被 NAS 同步拉回，污染正式流程（2026-12-07 review 發現，agent 造成）

## 事實
- 12-06 的 GFExitGameNew 單跑用 `TestRun.lua`，內含假函式：`exists`、`Snapshot`（只寫 2508 bytes 假圖）、`CloseAllApp`（空函式）。
- `TestGuard.lua` 只還原 `Guarded` 清單（含 exists），**不還原 `Snapshot`、`CloseAllApp`**：測試後回主流程，整個腳本 session 都用假函式。
- 檔案刪不掉：game-scheduler `Invoke-SyncAndArchive` 的 Pull（`robocopy $nasGame $localGame /E /XO`）會把 `R:\CloudData\ImageShare\Dropbox\Game\Ankulua\TestRun.lua`、`TestRun_taken.lua` 拉回本機；Push 不 PURGE，本機刪除不會傳到 R:。
- 12-07 10:05 只刪了本機 `TestRun_taken.lua`，沒查 R:，清理不完整。

## 影響（12-07）
- 污染 session：10:08～18:26、20:49～review 當下(23:38，仍在)。
- `Snapshot` 假的：10:41 起的 Alert 圖都是 2508 bytes、log 沒有 `Snapshot Alert` 行（診斷圖全失效）。
- `CloseAllApp` 假的：ExitGame 只按 HOME，沒真的關遊戲。
- 18:26:09 `ExitGameFail: capture is white, scriptExit` 是**假的白畫面**（假圖大小被 `GFSnapIsWhiteNew` 判白）→ 停到 20:43 外層因 Ankulua 訊息框重開 Nox 才恢復（約 2h17m）。
- 20:47 重啟又吃到被拉回的 TestRun.lua。

## 清掉目前的污染（要使用者同意；與防再發分開）
- 本機與 R: 兩邊的 `TestRun.lua`、`TestRun_taken.lua` 封存到 OldData 後刪除，再重啟 AnkuLua 清掉假函式。

## 使用者裁示（2026-12-07 AskUserQuestion）
「先把這個問題記錄成 item
目標是避免同樣問題再次發生」

本次只記錄：未清檔、未重啟 AnkuLua（review 當下正式流程仍在污染 session，`TestRun.lua` 仍在本機與 R:）。

## 目標：同樣問題不再發生（12-07 依 /initiative 重寫）
使用者：「用 /initiative 驗證你的解法／看起來並沒有直接解決問題源頭／都是在背後補救」。
原三項（還原假函式、擋同步復活、清理查兩邊）都是污染進來後才補救，作廢。

**源頭**：`Auto1.lua:246`，正式入口每次啟動都讀 `TestRun.lua`，在正式的同一個 Lua session 跑測試，跑完直接接主流程（12-04 agent 提議、使用者裁示「用甲」「現在做」加的掛鉤，見 runtime/PROCESS_LOG.md:435）。

**解法（走 /game-fix）**
1. 拿掉 `Auto1.lua:246` 的測試掛鉤，正式入口不讀任何測試檔（殘留或被同步拉回的 TestRun.lua 不會被執行）。
2. 單跑改用獨立的測試入口腳本，跑完 `scriptExit`，不接主流程。AnkuLua 執行哪支由 `shared_prefs/AnkuLua.xml` 的 `exeFileName` 決定（現值 `Auto1.lua`，`autoRunScript=true`）；切換此值能否用來單跑＝**未實測的假設**，動手第一步先驗證。
3. `game-fix/references/sop-ankulua.md` 單跑段落、`agent/AGENT.md:45` 改成這個做法；`TestGuard.lua` 改由測試入口使用或封存。

驗收：本機放一個 TestRun.lua 後重啟 AnkuLua，正式流程照常、log 沒有 `TestRun Start`。

NAS Pull 讓刪除的檔案復活是另一個問題（game-scheduler item），不是本件源頭。

## 2026-12-08 處理中（game-fix --all gf）
- 污染實況：12-06 的測試檔把 `Snapshot`／`CloseAllApp` 換成假函式，NAS Pull 讓 `TestRun_taken.lua` 復活，污染到 12-07／12-08 的正式流程；12-08 已封存刪除。
- `Auto1.lua` 測試掛鉤已拿掉；新增 `TestMain.lua`（獨立測試入口）；`TestGuard.lua` 改由它使用，跑完 `GFExitGameNew`。
- 尚未單跑驗證；sop-ankulua.md、agent/AGENT.md:45 尚未改。

## 2026-12-09 結案（game-fix --all gf）
- 驗收達成：本機留有 `TestRun.lua`（12-08 22:45）時，正式腳本 12-09 02:09:58 重載後沒有 `TestRun Start`（log 僅 01:29、01:54 兩次單跑）。
- `sop-ankulua.md`、`agent/AGENT.md` 已是獨立入口做法。
- 本日封存並刪除本機與 R: 的 `TestRun.lua`、`TestRun_taken.lua`（`\192.168.14.14\OldData\gf-testrun-residue-2026-12-09`）。
