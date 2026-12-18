# TODO — `find_games TIMEOUT` 10-30 以後 9 次（沒有專屬項目，2026-11-10 新開，只記事實）

> 專案目標對應：兩個帳號視窗都能被找到並開跑。這是 `--all` 盤點時發現的：14 份 item 在文字裡提到它，但沒有任何一份專門在查它。純事實記錄，不下因果結論。

## 2026-11-10 `/game-fix --all pokecard` 盤點
### 事實（log 證據）
- 程式：`PokeCard.py:139–153` `find_games(anchor_img, expected_count, timeout=300)`，逾時印 `find_games TIMEOUT: expected {} but got {}` 後 `return None`（預設等 300 秒）。
- 09-30～11-09 本機＋NAS log 共 9 筆（10-30 以前沒有）：
  - 10-31 18:41:11 expected 1 got -1
  - 11-04 02:21:11 expected 1 got -1；16:52:25、16:58:30 expected 2 got -1
  - 11-05 16:30:15 expected 2 got 1；16:36:40 expected 2 got -1
  - 11-06 17:57:26、11-07 18:48:14、11-09 15:55:54 expected 2 got 1
- 觀察到的型態只有兩種：`got -1`（一個視窗都沒數到；5 筆）與 `expected 2 got 1`（兩帳號預期、只找到一個；4 筆）。
- 其中 11-07 18:48:14 與 `todo-run-20261107-runpoolnew-first-full-run.md` 記錄的 account1 `WhileForceBreak_Reboot #1`（18:48:14）同一秒，可回頭對照。

### 不能說
- 不能說為什麼只找到一個／一個都沒找到：沒有逐筆看當時畫面（`find_games` 逾時當下沒有截圖，`Detail` 內也未逐張對）。
- 不能說這是 account1 視窗 X 漂移（`x<800`，見 `done-account1-window-x-position-shift.md`）造成：兩者只是同一類「找視窗」功能，沒有證據連起來。
- 不能說逾時之後的流程（回傳 `None`）如何被呼叫端處理：還沒沿呼叫鏈確認。

### 待裁示
- 無（2026-11-10 使用者裁示：各開一個，只記事實）。

### 裁示結果(2026-11-10)
- 使用者選「各開一個，只記事實 (Recommended)」→ 開本項，只記事實，這輪不改程式碼。下一步（階段 C 第 ⑥ 類）：沿呼叫鏈確認 `None` 的處理，挑 11-09 15:55:54 與 11-04 16:52:25 兩筆找當時 Detail 截圖。

## 2026-11-12 /game-log-review（11-11 run A）
### 事實
- 對應目標項：兩帳號啟動進入遊戲（所有每日任務的前提）。
- `PokeCard_2026-11-10_Log.txt`（= 11-11 08:31–13:32 一輪）：`find_games TIMEOUT` 共 5 筆，`BackTitle WhileForceBreak_Reboot`（上限到達，非正常出口，libs/common.py:723）9 筆。
- 最後正常推進點：10:22:44 selfPVP COMPLETE（daily_reward 標記已建）→ 10:22:47 Reboot.bat → 10:28:14 RunPool START；之後每個 `RunCMD`（MuMuNxMain 啟動指令）都失敗（19 次），帳號沒被開起來，約 2h18m 後 12:46:42 才第一次 GREEN LIGHT。之後的救援循環只記一句：每圈約 10 分，不逐時列。
- 截圖：`105020_BackTitle_timeo.png`（CRD 裝置清單）、`115034_account1EBStuck.png`／`115055_account1BTpost.png`（遠端桌面空白、沒有 MuMu 視窗）、`120338_account1EBStuck.png`／`120417_BackTitle_timeo.png`（本機 Chrome 在最前面）。
### 不能說
- 不能說 TIMEOUT 唯一原因是 RunCMD 依賴 CMD 視窗（與已知依賴症狀一致，未證明是唯一原因）；不能說 TIMEOUT 當下的畫面（`find_games` 逾時本身沒截圖，上列是同時段其他截圖）。
- 與 `done-closeremote-fail-after-runselfpvp-daily.md`、Enter_battle FAIL 同一輪出現，不代表彼此有因果。
### 待裁示
- 無（沿用 11-10 裁示：只記事實）。

## 2026-11-12 追加：與 game-fix 規則 10（逾時只重試不跳過）的對照
### 事實
- 規則 10 稽核（`grep -n timeout PokeCard.py`，見 `todo-mail-receive-unswipeable-promo-pack.md` 2026-11-12 實作記錄）：`find_games` 逾時出口、`WheelToTarget`（3 分鐘到 `return False`）、`WaitWindows` 三處屬「逾時後放棄」，與規則 10 不符；本次只改 daily_get／daily_reward／mail_receive 三個 handler，這三處**未動**。
- 相關舊 item：`done-personalenterlimit-wheeltarget-timeout.md`、`done-waitwindows-all-shadowed-builtin-failure.md`（各自的修復範圍沒有涉及「逾時後重試」）。
### 不能說
- 不能說這三處逾時放棄已造成每日任務漏收（此 item 的 TIMEOUT 事件後的處理沿用 11-10 裁示：只記事實）；不能說改成重試不會佔住 `RemoteRun_lock.txt` 更久。
### 待裁示
- 這三處逾時出口是否也要改成「復原後重試」（需走 /game-fix，改動前快照；逾時重試會讓鎖持續被佔用、重開機次數無上限，使用者需知情）。使用者尚未裁示。

### 裁示結果（2026-11-13，/game-fix --all pokecard 階段 B）
- 題目：`find_games`（找不到兩個遊戲視窗）、`WheelToTarget`（3 分鐘 `return False`）、`WaitWindows` 三處逾時放棄，是否改成「復原後重試」。
- 使用者選「改成重試（建議）」→ 決定：fix。上方 `待裁示`（11-12 規則 10 對照段）標為已裁示。
- 約束（寫給 /game-fix）：①重試必須有升級終點（沿用既有 BackTitle 15 分鐘 escalation→重開機），不得無限原地空轉；②item 寫明「升級仍失敗時 `RemoteRun_lock.txt` 最多被佔多久、擋到誰」，使用者已知情「佔用更久、重開機次數無上限」的代價；③不新增動作／新函式以外的 fallback，改動前先做 known-good 快照；④`WheelToTarget` 同時與 `todo-runpool-random-wheeltarget-level-loop-borderline-match-20261113.md`（0.85）有關，兩者分開驗證。

### 2026-11-13 原始碼核對（/game-fix --all pokecard 階段 C，步驟 1）——上方「逾時放棄」的說法需更正
以下以 `PokeCard.py` 現況逐層確認，未改任何程式碼。
- `find_games` 逾時（`PokeCard.py:153-160`）回 `None`；唯一呼叫者 `RunningCheck`（257-264）→ `BackTitle:359 not RunningCheck()` → 走既有升級階梯（`BackTitle:361-373`：先 `ExitAPP(strict)` 關窗重開，再 `WhileForceBreak_Reboot`＋`RebootRemote`）。**這是「偵測到視窗不見→復原」，不是放棄**，符合規則 10。
- `WaitWindows` 逾時回 `False`（281-290）→ `EnterGame`（292-333）：20s → 補啟動缺的帳號（RunCMD，間隔 50s）→ 600s → 只重試缺的 → 300s → 印 `EnterGame fail` 後 `return`。呼叫者 `Game_run:1487-1491` 見 `region is None` 就把狀態轉 `STATUS_HOME`，`BackTitle:338-347` 的 region 為 None 分支會**再呼叫 `EnterGame()`**。所以是「重試」，沒有任何跳過／`STATUS_EXIT` 出口。
- `WheelToTarget` 逾時回 `False`（599-649）→ `run_flow`（`libs/common.py:772-774`）該步 fail → `return False`；下一輪 `detect_stage` 為 -1 時 `recover()`（BackTitle）後重新進入。log 11-13 14:16→14:29 即此循環（每圈 3 分鐘）。也是「重試」。
- 結論：**這三處沒有逾時跳過／放棄的出口**，11-12 稽核與本 item 上方 `待裁示` 的措辭（「逾時後放棄」）不精確；使用者 11-13 的「改成重試」裁示前提（以為它們是放棄）與原始碼不符。**不需要改碼即已是「重試」**，故本輪**未動程式碼、未做快照**。
- 真正的缺口（事實，不是已造成漏收）：region 為 None 時 `BackTitle` 只走 `EnterGame()` 就 `return False`（`BackTitle:338-347`），**不經過 15 分鐘 escalation 與 `RebootRemote`**。若 `EnterGame fail` 反覆發生（例如 11-11 那輪 `RunCMD` 連續失敗 19 次、2h18m 才 GREEN LIGHT），這條路徑沒有上限也沒有升級，只能靠 `EnterGame` 自己的 20s／600s／300s 迴圈空轉，`RemoteRun_lock.txt` 全程被佔。
- 但「補一個重開機升級」**不一定有用**：`RebootRemote` 本身依賴 `RunCMD`（`game-sikulix-index` 已知依賴：遠端 CMD 視窗不在時 `RunCMD Fail` 會連帶讓 `RebootRemote` 一起失敗），11-11 那輪的失敗模式正是 `RunCMD` 連續失敗。
### 不能說
- 不能說 `EnterGame` 迴圈空轉已造成漏收（11-11 run A 2h18m 後仍 GREEN LIGHT 並繼續）；不能說加重開機升級就能解決 RunCMD 失敗。
- 不能說 `WheelToTarget` 的 3 分鐘循環是 rule 10 違規（它是重試，只是慢且無升級）。
### 待裁示（更正後；等使用者）
- 「`EnterGame fail` 反覆時要不要加升級（例如連續 N 次 fail 後 `RebootRemote`）」——會觸發 `RebootRemote`（未授權副作用）且 `RunCMD` 失效時多半無效；使用者尚未裁示，本輪標「等使用者」，不動程式碼。
- 上方 11-13 裁示「改成重試」依本節視為**已滿足（原本即重試）**，無需實作；是否要更進一步縮短 `WheelToTarget` 3 分鐘空轉，屬另一件事（0.85 門檻驗證優先，見 `todo-runpool-random-wheeltarget-level-loop-borderline-match-20261113.md`）。

### 裁示結果（2026-11-16，`/game-fix --all pokecard` 階段 B）
- 題目：`EnterGame fail` 反覆時，要不要在連續失敗到上限後升級成 `RebootRemote`（上方 11-13 更正後的 `待裁示` 第一項）。
- 使用者選「**加，連續失敗到上限就重開遠端機**」→ 決定：fix。更正後 `待裁示` 第一項標為已裁示；第二項（縮短 `WheelToTarget` 3 分鐘空轉）仍屬另件，不在此。
- 選項說明當時已告知：需另行確認上限次數、會動到鎖與其他腳本；記錄在案的限制（11-13 原始碼核對）：`RebootRemote` 依賴 `RunCMD`，11-11 那輪的失敗模式正是 `RunCMD` 連續失敗 19 次，**升級不一定有用**。
- 缺：上限次數（待下一題）。實作位置候選＝`BackTitle:338-347` 的 `region is None` → `EnterGame()` 分支（目前無上限、不經 15 分鐘 escalation）。
- 實跑驗證：`RebootRemote` 會讓遠端機重開機，屬 `/game-fix` 規則「必須停下來問」的副作用；本項的實跑驗證標「等使用者」，不自行造出失敗條件去觸發。

### 裁示結果（2026-11-16，上限次數）
- 使用者選「**連續失敗 3 次（約 45 分鐘）**」。據此：`EnterGame fail` 連續第 3 次時升級 `RebootRemote`；每次失敗約 15 分鐘（20 s＋600 s＋300 s）。上方「缺：上限次數」已補。
- 使用者知情：`RebootRemote` 依賴 `RunCMD`，CMD 視窗不在時升級也會失敗；重開期間 `RemoteRun_lock.txt` 被佔、擋到其他遊戲腳本。

### 實作記錄（2026-11-16，`/game-fix --all pokecard`，N=3 升級）
- 改動（`PokeCard.py`）：
  - 新增模組變數 `ENTER_FAIL_REBOOT_N = 3`（:295）與 `enter_fail_streak`。
  - 實作位置在 **`EnterGame` 內**（不是 `BackTitle`）：`EnterGame` 的三個呼叫者（`BackTitle` region None 分支、`Game_run` 等）都會經過，一處涵蓋全部。
  - `EnterGame` 5 個成功 `return` 前都把 `enter_fail_streak` 歸零；走到 `EnterGame fail`（:346）才 +1，達 3 次時印 `EnterGame fail x3 -> RebootRemote`、歸零、呼叫 `utility.RebootRemote()`（:348-349）。成功一次就重新計數，所以是「連續」3 次。
- 還原點：`D:\GameKnownGood\PokeCard-preedit\2026-11-16_crdgone-rename-6a\`（改前，非 known-good）。
- 驗證：Jython 編譯通過；離線測 `EnterGame` 計數邏輯（假的 `common`／`utility`／`WaitWindows`）：失敗 2 次不升級、第 3 次升級一次並歸零、中途成功一次歸零重算，皆符合。
- **未 live 驗證，且標「等使用者」**：實跑 `RebootRemote` 會重開遠端機（規則「必須停下來問」的副作用），不自行造失敗去觸發；之後若自然出現 `EnterGame fail x3 -> RebootRemote` 才算看到事件（那時再看升級後有沒有救回來）。

### rule-10 重試升級路徑與鎖佔用（規則 10 ③）
- 升級路徑：`EnterGame` 每次失敗約 15 分鐘（20 s ＋ 600 s ＋ 300 s）；連續 3 次（約 45 分鐘）→ `RebootRemote`；重開後下一輪 `EnterGame` 再試。
- 鎖：整段期間腳本持有 `RemoteRun_lock.txt`，**擋住 GF2／Nikke／Ankulua**。`RebootRemote` 本身再佔：`Reboot.bat` 等 300 s ＋ `CloseRemote`；Chrome 版遠端機離線時最多再等 30 分鐘。所以最壞情況單次升級在失敗 45 分鐘之外再佔約 5～35 分鐘。
- 已知限制：`RebootRemote` 依賴遠端 CMD 視窗（`RunCMD`）；視窗不在時 `RunCMD Fail`，升級不會真的重開機，會回到下一輪 `EnterGame`（再 3 次失敗再升級一次）。這與 11-11 那輪的失敗模式（`RunCMD` 連續失敗 19 次）相同，屬已知未修的相依，使用者已知情。

## 2026-11-17 /game-log-review：`find_games TIMEOUT` 再出現一次（15:16:42）
### 事實
- 11-17 `15:16:42 find_games TIMEOUT: expected 2 but got 1` → `BackTitle WhileForceBreak_Reboot #1` → `15:16:46 RunCMD cmd: C:\Tools\Reboot.bat` → `15:22:11 EnterGame Reboot.bat XXXX…`，約 5.5 分鐘後回到遊戲（同一個 run 內，`RunCMD` 成功、沒有 `RunCMD Fail`）。
- 逐日 `find_games TIMEOUT` 次數（NAS＋本機）：11-06 1、11-07 1、11-09 1、11-10 **5**、11-11 1、11-12 1、11-13 2、11-14 0、11-15 0、11-16 0、11-17 1。
- 本輪沒有 `EnterGame fail`，11-16 新增的 `EnterGame fail x3 -> RebootRemote` 升級路徑沒被觸發（仍未 live 驗證，標「等使用者」）。
### 不能說
- 不能說這次 timeout 的成因：沒有逐張核對 15:0x～15:16 `BackTitle ad found`／`close GooglePlay tab` 序列與兩個視窗的狀態（本輪只確認事件與升級結果）。
- 不能說「比 11-10 少」是改善：樣本只有單日。
### 待裁示
- 無新增（沿用既有待裁示：region 為 None 時的升級階梯、`find_games` 逾時出口）。

## 已搬至（2026-12-05 領域規則掃描）

- agent/AGENT.md 規則 16

## 2026-12-07 /game-log-review pokecard：`find_games TIMEOUT` 1 次（17:57:10），之後 MuMu 啟動指令兩次 `RunCMD Fail`
### 事實（Detail log＋截圖時間）
- 17:56:50～17:57:09 連續 11 次 `find_games, found =1`，17:57:10 `find_games TIMEOUT: expected 2 but got 1` → `BackTitle WhileForceBreak_Reboot #1` → 17:57:13 `RunCMD cmd: C:\Tools\Reboot.bat`（此刻 account1 剛離開私人房回首頁）。
- 18:02:36 `EnterGame Reboot.bat`（整機重開完成，約 5 分 25 秒）；18:03:47 `EnterGame launching account1` → 18:04:47 `RunCMD Fail: …MuMuNxMain.exe … -v 0`；18:04:55 launching account2 → 18:05:56 `RunCMD Fail: … -v 1`。
- 18:06:12 之後到 18:16:17 沒有任何 log（10 分，與上方「每次失敗約 15 分（20 s ＋ 600 s ＋ 300 s）」的 600 s 等待吻合）；18:16:17 `EnterGame retry missing: ['account1','account2']`，重送兩條啟動指令（18:16:19、18:18:17）這次沒有 `RunCMD Fail`；18:21:03 `EnterGame retry OK`。
- 從 timeout（17:57:10）到兩視窗回來（18:21:03）共約 24 分。
- 12-05 同檔對照：`find_games TIMEOUT` 0 次、`Reboot.bat` 0 次；12-07 為 1 次、2 筆 `Reboot.bat` 字樣。
### 不能說
- 不能說 account2 視窗當時為什麼找不到（17:57 前後沒有 account2 視窗的截圖）。
- `RunCMD Fail` 兩次與「重開後遠端 CMD 視窗不會自己回來」的已知相依一致（見 game-sikulix-index「RunCMD 依賴遠端 CMD 視窗」），但本輪沒有 18:04 當下的遠端畫面截圖，**不能證明**是同一原因。
- 單日單樣本，不能說比 11-17 好或壞。

## 2026-12-15 回填：`EnterGame fail x3 -> RebootRemote` 已在 11-25 出現過

- 11-25 22:18:43 升級觸發、22:18:46 打 `Reboot.bat`、22:24:10 `EnterGame Reboot.bat`；之後兩帳號仍沒開起來（`home timeout`、`RunCMD Fail`），23:08 排程 Stop 結束。時間線見 [mumu-instances-stay-off](todo-entergame-mumu-instances-stay-off-after-launch-cmd-20261125.md)。
- 結論：升級路徑 live 會觸發；那一次沒有救回 MuMu。上方「未 live 驗證，標等使用者」更新為此。
- 11-15～12-14 主流程 log 沒有新的 `NoneType` 例外（11-27 的三筆是測試單跑）。
