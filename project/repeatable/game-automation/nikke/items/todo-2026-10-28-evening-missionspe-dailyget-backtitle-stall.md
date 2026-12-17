# 2026-10-28 晚 MissionSpe dailyget 之後 BackTitle 15 分鐘逾時，之後 ExitAPP／Reboot.bat 循環至 23:11 被停

來源：使用者「今晚又卡了很久」（2026-10-28 23:11 查）。專案目標：維護 Nikke 24h 點擊腳本，追蹤 fail／異常、查因，再裁示修／接受／延後直到收斂。

## 事實
- 本輪 `Nikke_Start` 19:34:20（排程 PID 15516，18:36:52 觸發，等 lock 見 [[done-2026-10-28-evening-semaphore-wait-57min]]）；`StartGame` 19:36:37 → `detect Enter` 19:39:58，之後功能依序前進：GetRewardDefense、Friend_SendGift、RecycleRoom（含既有 `1753454920453` 等 Failed）…、`PersonalChallenge_Start` 20:32:06 → `MissionSpe_Start mission` 20:32:26 → `mission not run` 20:33:47 → `challenge` 20:35:06（`1778204322415` Failed 20:36:11）→ **`MissionSpe_dailyget` 20:44:15（最後一個正常推進的 log）**。
- 之後主 log 沒有下一個功能；`BackTitle` 15 分鐘 timeout → `210037_BackTitleBreak.png`（21:00:38）→ `ExitAPP_Start` 21:00:38、右鍵關閉失敗 ×11 → `WhileForceBreak` → `RunCMD Reboot.bat` 21:01:55 → `EnterGame Reboot.bat` 21:07:23 → `BackTitle_WhileForceBreak` 21:07:27。此循環每圈約 22～23 分鐘，共 6 圈：21:00、21:22、21:45、22:08、22:30、22:53（`ExitAPP_Start` 時間），到 23:11 為止沒有再回到任何功能。
- 21:00:38 與 21:01:51（`RebootRemote` 截圖）兩張截圖：遠端遊戲視窗都停在「LITTLE WITCH TRICK」活動主頁（挑戰／紀錄保管所／商店／任務、Enter 鈕，左下有「返回」與首頁鈕），倒數「剩餘時間 1 小時 59 分鐘」→「1 小時 58 分鐘」，兩張相隔約 1 分 13 秒，畫面一致。
- `MissionSpe` 原始碼（Nikke.py:1224–1228）：`dailyget` log 之後依序 `MissionSpeEnter()`、`MissionSpeDailyGet`（wait 14 秒）、`MissionSpeDailyGetCheck`（wait 14 秒）、`BackTitle()`。20:44:15 之後主 log 沒有 `Failed: 1789883437649.png`（`DailyGetCheck`）：同一函式在 10-27 01:59:25、05:42:07、10-28 05:31:07 都有印這行 Failed，今晚沒有。
- `BackTitle`（Nikke.py:148–190）只在 `1773153628191.png` 且 `1722240300991.png` 同時存在時才結束，迴圈內的點擊清單（Nikke.py:163–189）沒有點活動頁的「返回」或首頁鈕的項目（用原始碼逐行核對的結果；沒有逐一核對各樣板圖內容）。
- `Detail\` 沒有 `*_StallDump.txt`（本次不是主 log 靜默超過 900 秒，每圈都有 ExitAPP 的 log）。
- 23:10:58 排程器 `Scheduler paused`，23:11:03 `Stop-GameScripts: killed 6 process(es), semaphore cleared`；本輪沒有 `Nikke_End`。誰按的未查。
- 相似症狀已有的 item（僅連結，未判定同因）：[[todo-2026-10-25-evening-interceptionboss-backtitle-ark-lobby-stall]]、[[todo-2026-10-22-backtitle-timeout-after-pvprookie-defeat-screen]]、[[todo-2026-10-22-backtitle-stuck-scrap-shop-after-buyjunk]]、[[todo-2026-10-06-backtitle-15min-timeout-after-infinitepass]]。

## 不能說
- 不能說 `DailyGetCheck` 這次是否 Found（沒有 Failed 行只代表 `pic_click` 沒印 Failed，沒有 `Found` 的 log）；不能說簽到彈窗當時有沒有出現、有沒有被處理。
- 不能說活動頁是 `MissionSpeEnter()` 進入後沒離開，還是 `DailyGetCheck` 之後才回到這頁；沒有 20:44～21:00 之間的截圖。
- 不能說 `BackTitle` 為何 15 分鐘都沒離開活動頁、也不能說與倒數 2 小時（活動將結束）有關；`MissionSpeEndDate` 設為 10-29（Nikke.py:36），畫面倒數顯示約 23:00 結束，兩者的關係未查。
- 不能說與 10-25 晚、10-22 的 BackTitle 逾時同因。
- 不能說「第一個停止點」之前的 20:44:15→20:45 之間是哪一步卡住（只知道最後一行 log）。

## 待裁示
- 是否為 `MissionSpe` 的 `dailyget`～`BackTitle` 段另建診斷函式（新函式、只加截圖，不改原函式；須許可），以取得 `MissionSpeEnter`／`DailyGetCheck` 之後當下的畫面。
- 是否讓 `BackTitle` 在 15 分鐘逾時前對「活動頁」再多一個 fallback（會動使用者原函式，須許可；本檔不建議在無畫面證據前處理）。
- 活動將於今晚結束（畫面倒數約 23:00），是否等活動結束後再看同樣問題是否消失（defer）。
- 處置建議：defer，等下次該段重現時取得診斷截圖。
## 2026-10-28 追加：ExitAPP → Reboot.bat 救援有沒有真的 reboot

事實：
- 原始碼：`ExitAPP`（Nikke.py:1538）右鍵關閉失敗 >10 次後呼叫 `utility.RebootRemote()`；`RebootRemote`（utility.py:122）＝截圖 `<HHMMSS>_RebootRemote` → `RunCMD("C:\Tools\Reboot.bat", 300)`（經 Windows 搜尋框輸入指令）→ 寫 log `EnterGame Reboot.bat XXX` → `CloseRemote()`。`EnterGame Reboot.bat XXX` 是 RunCMD 回來後無條件印的，不代表 reboot 成功。
- 本機 `C:\Tools\Reboot.bat` 不存在（可能在遠端機，未驗證）。
- 截圖 `212258_BackTitleBreak`（第 2 圈）與 `225258_BackTitleBreak`（第 6 圈）：遠端畫面仍是同一個萬聖節活動主頁，倒數 21:22 剩 1h37m → 22:52 剩 7m0s，剛好隔 90 分，倒數連續。若真的 reboot／重開遊戲，不會回到活動頁、倒數也不會連續。
- 只看了 21:00、21:22、22:52 三組截圖，其餘圈未逐張看。

不能說：
- 不能說 Reboot.bat 一定沒被執行：RunCMD 是打字進搜尋框，是否真的開出並執行、Reboot.bat 內容為何，沒有證據（未讀 RunCMD、遠端 Reboot.bat 未讀）。
- 只能說：Reboot.bat 流程跑完後遊戲畫面沒有被重置。

待裁示：
- 確認 RunCMD 輸入後的畫面（前後截圖）與遠端 C:\Tools\Reboot.bat 內容；用新函式 toggle 單跑驗證。
- 與「卡死點」（dailyget→BackTitle）分開處理，不併成同一個因果。

### 2026-10-28 處置（使用者指示）
- `ExitAPP`（Nikke.py:1551、1555）兩處 `utility.RebootRemote()` 改成 `utility.RebootRemoteByChrome()`；改前確認無 java 程序（IDE 已關）。
- 狀態：**未驗證**。伺服器維護中無法實測；待維護結束後以 toggle 單跑只呼叫 `RebootRemoteByChrome`，確認 5 張圖能找到、遠端真的重開。
- 風險：找不到 `1767841183440.png` 時只印 `EnterGame RebootRemote Fail`，不 reboot，之後仍回 BackTitle 循環。


## 2026-11-01：ExitAPP→RebootRemoteByChrome 改動的首次 log 證據
- 11-01 04:41 `ExitAPP_Fail` → `EnterGame RebootRemote Fail`：`RebootRemoteByChrome` 因 `1767841183440.png` 不存在（Chrome 遠端桌面視窗不在前景，截圖為本機桌面）而什麼都沒做，隨即 `CloseRemote fail`、BackTitle 繼續。這是新改動的 else 分支實際觸發；成功分支（ExitAPP 呼叫）尚無證據。
- 完整 04:11–04:50 序列與 EnterGame 路徑的三次 RebootRemoteByChrome 見 [[todo-launcher-login-expired-reboot-loop-1027]] 2026-11-01 節。
## 裁示結果（2026-11-09，重新載入新版 /game-fix 後統一詢問）
使用者回答：「只加截圖，先不改行為（Recommended）」（問題：BackTitle 卡在不認得的畫面〔廢鐵商店／競技場失敗結算頁／啟動後公告視窗／活動頁〕15 分鐘才放棄）。做法：不改行為；/game-fix 時先核對 BackTitle 逾時當下已有的 BackTitleBreak 截圖是否已足夠，不足才只加截圖。待裁示已裁示。

## 2026-12-04 /game-fix --all nikke 現況
12-02～12-04 主 log 沒有 dailyget 後的 BackTitle 逾時。依 11-09 裁示只在復發時取證。

## 2026-12-12 裁示
使用者對「結掉或繼續掛著」答：「繼續掛著」（等復發取證；本輪不改）。
