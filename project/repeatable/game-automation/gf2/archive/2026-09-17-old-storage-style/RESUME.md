# RESUME — 最權威進度／下一步

> **最後更新**：2026-09-17（session 10 補查 09-11~09-17 這幾天的 log fail：新增 F10（09-13 一輪卡死未正常結束）、`wait-click-fails.md` 補 09-11~09-15 共 12 筆、F3 更正 `SpecialEndDate1` 已被改期未過期；session 8 稽核 `sec=0` exist-check，PokeCard 轉知；session 7 查 wait-click fail；session 5 結案 F5；F9 見 session 3/4；其餘 finding 仍為 session 1 08-28 狀態，未重新校對）
> 這頁是進度的唯一權威。與其他文件不符時以本頁為準。

---

## 現在狀態

| | |
|---|---|
| 專案階段 | 骨架剛建立，尚未進行任何 GF2.py 改動 |
| GF2 執行狀態 | 09-07 兩輪、09-08 兩輪、09-09 一輪，**皆正常跑到 GF2_End**，`summary`／主 log 顯示 0 個真正 error、09-09 wait-click Failed 也是 0（08-27 舊回歸迴圈狀態未追查，見 F6，未知是否已自行恢復）。**09-17 session 10 補查 09-11~09-17**：`game-log-query.ps1` 主 log 層級（真正 error）0 筆、RunCMD Fail 0 筆；09-16／09-17 本機兩天 wait-click Failed 皆 0 筆；但 NAS 封存的 09-11~09-15 共查到 **12 筆 `[pic_click][wait] Failed`**（詳見 `wait-click-fails.md`），且 **09-13 有一輪（21:58:45 啟動）卡死未跑到 `GF2_End`**（見新 F10） |
| 未 commit 變更 | 有（見 F7）——跟本機工作區的抓圖殘留有關，跟本專案文件的 git 狀態無關 |
| 本機工作區（`C:\ClaudeCode\workflow-backup`）git 狀態 | 2026-09-10 稽核 `sec=0` 那筆 commit `656a1ab` 已 push GitHub 成功；**push NAS 仍卡在 `d14018d`（維持現狀，非本專案待辦）**——「Workflow backup project setup」session 回報：這件事 `project/repeatable/asset-maintain/backup-maintain/` 專案 09-09 已完整記錄過，使用者當時裁示「今天先不管」，這次是重複確認同一結論，已補寫進那個專案文件。之後要接手處理直接看那份文件，GF2 這邊不用重查 |
| 跨 session 待回覆 | 1 則仍待回覆：問 PokeCard 對 GF2 的 `sec=0` 稽核結果有沒有意見。（NAS `d14018d` 那則已收到回覆，見上列，結案；PokeCard 詢問 `common.py` detect_stage/run_flow WIP 歸屬那則已於 09-11~12 session 9 確認並回覆，非 GF2 WIP、無衝突，結案）|

---

## 下一步（依序）

1. **查 08-27 的 reboot 迴圈根因**（F6）— 唯一「系統實際壞掉」的訊號
2. 確認 08-28 09:14 那輪有沒有跑到 `GF2_End`
3. **查 09-13 卡死根因**（F10，新）— `StartGame` 之後靜默 54 分鐘無 log，性質類似 F6（流程卡死）但簽名不同（沒有 RebootRemote 迴圈，是完全靜默）
4. 處理 F3（`SpecialEndDate1` 今天 09-17 到期、`SpecialEndDate2` 仍過期，兩者都要裁示；另外 09-12 查到 `SpecialEnter1` 區塊 2 次 wait-click Failed，可能需要重抓圖）
5. 文件債 F1 / F2
5. **長期工程（2026-09-09 起）：wait-click Fail 逐步收斂**——見 `runtime/wait-click-fails.md`。目前只有一筆已查清根因（祝福次數已滿）尚未修，且發現「Failed 之後流程仍照樣宣稱 Complete」這個可能更廣泛的模式待查。跨遊戲進度看根目錄 `TODO.md` 同名項目 + `plans/game-wait-click-fail-reduction/game-wait-click-fail-reduction.md`（原 `sikulix-game-automation` 專案已拆解，追蹤改用 CONTRACT.md 格式）
6. **待使用者裁示（2026-09-10 起）：`sec=0` exist-check 稽核**——PokeCard 轉知的坑（`sec=0` 是零等待，不是 timeout 太短），稽核 GF2.py 18 處 `sec=0` 呼叫，5 處（`GetRewardClick()` 107-109、`BackTitle()` 161-167）風險較高，見 `runtime/sec0-exist-audit.md`。屬預防性 code review，沒有已知的實際失敗證據，改不改、什麼時候改，等使用者看過稽核結果決定

---

## Findings（session 1 校對產出）

disposition：`fix` 修 / `accept` 接受現狀 / `defer` 延後 / `open` 未決

| # | 位置 | 問題 | disposition |
|---|---|---|---|
| F1 | `skills/_inbox/game-sikulix-gf2/SKILL.md` | CODE INDEX 全面過期：寫 756 行實際 735；行號全偏移（`Market` 374→355、`LimitEvent` 389→370、`ExitAPP` 706→685）；`MarketOld` 已刪仍列 | **fix**（已在 `agent/PROJECT.md` §3 重生取代；原 skill 待決定修復或退役） |
| F2 | 同上 | frontmatter 只有 `version`，缺 `name`/`description` → `Skill()` 載不進來 | **open**（修復 promote？還是退役？待使用者決定） |
| F3 | `GF2.py:36,44` | ~~`SpecialEndDate1 = 2026-08-06`、`SpecialEndDate2 = 2026-08-26` 均已過期~~ **09-17 更正**：現在原始碼 `SpecialEndDate1` 已被改成 `2026-09-17`（今天到期，這段期間已處理過一次活動更新，區塊目前活動中，非靜默跳過）；`SpecialEndDate2` 仍是 `2026-08-26`，**這段依然過期**，持續靜默跳過。09-12 log 查到 `SpecialEnter1` 區塊（活動中那段）連續 2 次 `[pic_click][wait] Failed`（`1753840575956.png`），可能是活動畫面又改版，樣板該重抓 | **open**（`SpecialEndDate1` 今天 09-17 到期，即將需要決定新一輪要不要延期／重抓圖；`SpecialEndDate2` 那段是否要抓新活動仍待裁示） |
| F4 | 執行環境 | 校對當下 GF2 正在跑（PID 20412/11932，09:14:28，帶 `-r`）→ 不可改碼／重打包 | **accept**（正常運作，非缺陷；每次動手前重檢） |
| F5 | 執行環境 | 空白 SikuliX IDE（`javaw.exe -jar sikulix.jar` 無 `-r`）長期存活——08-28 校對時 PID 6508（16hr）、09-08 23:24 重查是 PID 13268（存活起於 09-05，已 3 天） | **accept**（09-08 補查結案，見下方 09-08 補記；不是缺陷，不用問使用者殺） |
| F6 | GF2 log | **08-27 零個 `GF2_End` + 6 次 `RebootRemote`**；對比 08-19~08-26 每天 1~3 個 End、0~1 次 Reboot。從 06:17 `LivingRoom_Room end` 之後進入 `BackTitle_WhileForceBreak_Reboot` 迴圈（08:27/08:43/09:04/09:25） | **fix**（**下一步 #1**） |
| F7 | git work-tree | `GF2.py`/`GF2.html` modified、10 張 png 已刪、3 張未追蹤（`1786325650000` 等＝`SpecialEnter1_2` 那組）＝ 上次手動抓圖抓到一半 | **open**（要 commit 還是還原？） |
| F8 | semaphore | GF2 執行中但 `RemoteRun_lock.txt` 不存在。commit `66221b6` 說「移除 game script 端 lock 呼叫」，wiki 說「呼叫仍保留、未落地」——兩者矛盾 | **defer**（屬排程層，歸 `../game-scheduler.md`；本專案只記錄） |
| F9 | GF2 log 2026-09-07 08:10~08:17 | `LimitEvent_Start`（08:12:20）前後出現 5 次 `[pic_click][wait] Failed`（3 次在 08:10:44~08:11:43，其實在 Guild 階段、`LimitEvent_Start` 之前；2 次在 08:16:57~08:17:19，`LimitEvent` 內），中間夾一次 `EnterPage_WhileForceBreak`（08:16:46），最終 `LimitEvent_No reward`（08:17:41）。使用者原話：「還有一些找不到圖的部分，需要檢查這個部分會不會影響到運作」。**09-08 補查結案**：用 `game-log-query.ps1` 對照同一天晚上那輪（21:37 LimitEvent_Start → 21:39 `Frontline pushing deployment`，無 `No reward` 分支）與隔天 09-08 那輪（06:33 LimitEvent_Start → 06:36 `Get frontline pushing reward`），兩輪的 `pic_click` 皆零 Failed、`GF2_End` 正常結束。**這裡能確認的只到「log 顯示流程走到 `No reward`/其他分支，且沒有 pic_click Failed 卡住」**——`Get reward`/`Frontline pushing deployment` 這幾行本身也是 log 文字，不是遊戲畫面上道具數量／活動進度真的增加的證據，沒有等效截圖佐證，依 AGENT.md §硬性規則7 不能寫成「確認拿到獎勵」。可確認的結論縮小為：08:10~08:17 那批 pic_click Failed **只出現一次、同一天稍晚與隔天同一分支都不再重現**，加上 `WhileForceBreak` 緊跟在後、`GF2_End` 仍正常收尾 → 判定是**單次自癒的暫時性卡頓**，不是圖片過期或改版（過期會每輪必重現，如 F3 那樣），與 F3 無關。運作影響僅止於「log 顯示」該次 LimitEvent 走了 No reward 分支，是否真的少拿到獎勵、要不要在意，仍未經畫面驗證 | **accept**（單次暫時性事件、非缺陷的判斷成立；但「有無實際少拿獎勵」未經畫面驗證，僅是次要且低風險的殘留問號，不影響本次 disposition。若之後 LimitEvent 重複出現同一組 Failed 圖或 No reward，才需重開 finding 查是否轉為 F3 型過期問題） |

| F10 | GF2 log 2026-09-13 | **一輪卡死未正常結束**：21:58:45 `GF2_Start`→`LivingRoom_Start`（21:58:45）→`EnterGame_StartGF2Launcher`（21:59:10）→`EnterGame_StartGame`（21:59:37）之後**完全靜默 ~54 分鐘**，無任何 log、無 `GF2_End`；直到 22:53:47 下一輪嘗試啟動時偵測到 semaphore 仍被佔用而等待，22:54:55 才「Semaphore released」拿到鎖繼續，22:54:56 開新一輪並於 23:46:50 正常 `GF2_End`。期間主 log 沒有 Exception/Traceback，`errors` 動作抓不到（不是文字層級錯誤，是流程卡死不動），是從 Start/End 配對比對才發現的結構性異常 | **open**（根因未查：疑似遠端連線／GF2 啟動器在 `StartGame` 之後卡住；當天靠下一輪排程自然接手，未造成整天空窗，但卡死原因不明，且卡死期間 semaphore 被佔用會擋住其他遊戲腳本的 CRD 操作） |

### F5 結案補記（2026-09-08 session 5，跟 `../game-scheduler/` 對齊）

09-08 晚間查 PokeCard F10 諮詢時，重新看到這個空白 IDE（現在是 PID 13268），一度把它當「搶焦點」風險回報給 PokeCard。回頭核對 `../game-scheduler/runtime/PROCESS_LOG.md` 才發現：**使用者已於同一天 09-08 09:36 跟 game-scheduler 那個 session 澄清過**——這個 process 是使用者自己用來看 code／截圖的工具，是刻意開著的，不是殘留或異常，`game-scheduler` 那份文件已經把「開著本身就是問題」這個誤判更正掉了。

`game-scheduler/agent/PROJECT.md` §8 記載的風險描述仍然成立、不衝突：`打包衝突`／`點擊失準` 只在**有人嘗試對同一份 `.sikuli` 打包部署，或它剛好搶走滑鼠鍵盤控制權**時才會真的撞到，不是「IDE 開著」本身就是問題。GF2 這邊唯一要延續的規則是 `AGENT.md` P2：**改 `GF2.py`／重打包 `.skl` 前，一律先檢查它在不在**——如果在，按 P2 先問使用者，不要自己決定殺掉；平常它單純開著不影響 GF2 運作，不需要通報或處理。

已回頭修正告知 PokeCard 那則訊息裡的錯誤前提（見 cross-session 訊息）。

### 額外觀察（未列為 finding）

- 08-28 log 中 06:13 的 `OpenRemote`/`EnterGame` **前面沒有 `GF2_Start`**，不符合腳本流程；wiki 記載 GF2 排程 05:00，實際 06:13 才動。證據不足以下結論，查 F6 時一併看。
- 2026-09-08 查 F9 時發現 `C:\ClaudeCode\work-script\game-log-query\game-log-query.ps1` 的 `$NOT_FOUND_NOISE_PATTERN`（`\[pic_click\]\[[a-z_]+\]\s+(Failed|Not Found)`）少算了實際 log 格式：`wait` 方法的行是 `[pic_click][wait][HH:MM:SS] Failed:`，方法名後多一組時間戳記中括號，導致正規表達式對不上，`summary`/`errors` 的「找不到雜訊」計數會少算（09-07 手動 `search` 到 6 筆 `pic_click` Failed，但 `summary` 回報該日 noise 為 0）。**不影響「真正 error」計數**（`$REAL_ERROR_PATTERN` 用的是另一組不相關的字樣），所以本次判讀今天/昨天「0 real errors」的結論仍可信；只是往後如果要用這支工具的 noise 數字做量化判斷，要先修這個 regex。這支 script 不屬於 gf2 專案（跨 Nikke/PokeCard/GF2 共用），已用 `spawn_task` 開一張獨立卡片交給背景 session 處理，本專案不動手改。

---

## 待使用者決定

1. F2 — `game-sikulix-gf2` skill 修復 promote，還是退役併入本專案？
2. F3 — `SpecialEndDate1` 今天 09-17 到期，新一輪活動要不要延期／重抓圖？`SpecialEndDate2`（08-26 起持續過期）那段要不要抓新活動？
3. F7 — 未 commit 的抓圖進度要 commit 還是還原？
4. **`sec=0` 稽核（09-10 新增，見 `runtime/sec0-exist-audit.md`）**——`GetRewardClick()` 107-109 行、`BackTitle()` 161-167 行這 5 處風險中高，要不要現在改成非零 `sec`？修法已備好（比照同函式旁既有等待值），只等裁示
5. **F10（09-17 新增）** — 09-13 那輪卡死 54 分鐘，要不要現在排查根因？還是先觀察有沒有重現再說（目前只出現一次，且當天靠下一輪排程自行接手，沒有造成整天空窗）
6. **wait-click Fail 新增 9 個位置（09-17 新增，見 `wait-click-fails.md` 09-12/09-14/09-15 表格）**——`Guild()` 283 行、`LivingRoom()` 226 行、`ExitAPP()` 701 行、`GetReward()` 602 行、`LimitEvent()` `SpecialEnter1` 區塊 397-398 行，根因都還沒查，要不要排入下一輪逐一根因排查？

（F9 已於 09-08 補查結案，disposition：accept。F5 已於 09-08 對齊 game-scheduler 結案，disposition：accept，不用使用者裁示）
