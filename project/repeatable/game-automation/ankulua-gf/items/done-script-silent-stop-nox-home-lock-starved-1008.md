# GF 腳本「靜默停擺」：log 停寫、Nox 停在 Android 桌面，且 `Ankulua.py` 拿不到鎖（10-07 23:32、10-08 15:38）

**狀態**：待辦（open，**進行中**：2026-10-08 19:00 仍停擺）
**發現日期**：2026-10-08（第 5 次例行 review）
**這是第 5 種卡法**：不是 `GFTitle` 空轉，是腳本本身停了，沒有任何 log。

## 事實（log／量測，已驗證）

### A. 10-08 15:38 起（進行中）

- `GirlsFrontline_Oct_08.txt` 最後一行 `15:38:32 Snapshot Alert: ExitGameFail`，之後**沒有任何紀錄**；到 18:54 已 3 小時 16 分。
- 前一段：14:31:18 最後一次 `ExitGame end`；14:40 起每約 8 分鐘 `GFTitleGFExitGame` → `ExitGame Start` → `ExitGameFail`，共 8 次（14:40~15:38）。`GFTitleGFExitGame.png`（15:35）與 `ExitGameFail.png`（15:38）都是 2,508 位元組、md5 相同（`ed236b6462bb`）＝**同一張全白／全黑小圖**，和 10-03 18:55 起的白屏空轉同型（見 [todo-nox-white-screen-exitgamefail-since-1003-1855.md](todo-nox-white-screen-exitgamefail-since-1003-1855.md)）。
- 18:58 實測：Nox 行程都在（`Nox` PID 18076 起於 10-08 00:47），`NoxVMHandle` CPU 約 1.9% 單核（10 秒取樣）、私有記憶體 1,319 MB、WS 61 MB、可用 RAM 0.65 GB。用 `PrintWindow` 抓到 Nox 視窗：**停在 Android 桌面**（有 AnkuLua Pro2 與「少女前線」圖示，沒有遊戲、沒有 AnkuLua 懸浮窗）。截圖：`runtime/evidence/2026-10-08-log-review/1858_nox_window_android_home.png`。
- `Ankulua.py`（SikuliX 端）只在排程拿到 `RemoteRun_lock.txt` 時才跑，且只有三件事：Nox.exe 不在就重啟；桌面有 AnkuLua 圖示就點；有「開始」鈕就按。見 `Sikulix-new\Ankulua.sikuli\Ankulua.py:107-160`。
- 當天鎖的取得紀錄（`Ankulua_2026-10-08_Log.txt`）：11:34／11:39／11:44／11:49／11:54 每 5 分鐘一次 → **14:24:59（隔 2 小時 30 分）** → **17:59:54（隔 3 小時 35 分）**。間隔期間 `Semaphore detected, waiting` 每分鐘一行。排程器 log：`14:26:49 Triggered PokeCard`、`17:55:45 Stop-GameScripts: killed 6 process(es), semaphore cleared`、`17:56:03 Triggered PokeCard`、`17:58:04 killed 3`、`18:04:19 Triggered PokeCard`、`18:56:48 killed 3`、`18:56:52 Triggered PokeCard`。→ **PokeCard 連續占鎖約 3.5 小時**（14:26→17:55，鎖是否一直是 PokeCard 持有，我只由排程器「Triggered PokeCard」與 PokeCard log 推得）。
- 17:59:54 那次 `Ankulua.py` 11 秒就 `Script done`，**沒有** `Clicking Ankulua start button`、也沒有 `Desktop ankulua icon found`；Nox 此刻實際在 Android 桌面（有圖示）。為何沒點到：**未查**（可能是 Nox 視窗被其他視窗蓋住而 SikuliX 看不到；我抓螢幕時全螢幕是 Chrome 遠端桌面，Nox 在其下；這只是推測，無該刻截圖）。
- PokeCard 同期在重複 `BackTitle WhileForceBreak_Reboot`（`C:\Tools\Reboot.bat`，約每 20 分鐘一次，15:42、16:43、17:03…17:43 皆有）；那是另一個專案的失敗迴圈，這裡只記錄它與占鎖同時發生。

### B. 10-07 23:32 的同型停擺

- `GirlsFrontline_Oct_07.txt` 最後一行 `23:32:57 PicFound: MissionWhiteCheck02.png`（白圖任務中，`White step: 4`），**之後無任何紀錄**。
- 10-08 00:43:10 `Ankulua.py` 取得鎖後 `Nox.exe process not found, restarting Nox`（00:43:50 `Started Nox`）→ 00:47:12 點到桌面 AnkuLua 圖示、00:47:33 完成。→ **Nox 行程在 23:32~00:43 之間消失**（誰關的、何時關的：**不知道**）。
- `Ankulua.py` 在 10-07 22:40 之後到 00:43 沒有取得鎖（1 小時 50 分）。
- 排程器 00:44:51 有一行 `ERROR Pause: 由於另一個處理序正在使用檔案 …game-scheduler_2026-10-08_Log.txt`，之後 00:49~02:44 每 5 分鐘 `Tick skipped (paused)`。
- GF 主 log 下一行是 **02:48:33 `Script Load`**。00:47 到 02:48 之間 GF log 沒有任何紀錄；`Ankulua.py` 在這段**沒有**「Clicking Ankulua start button」。**02:48 的腳本是誰啟動的：不知道**（排程器當時處於 paused，推測是人工，無證據）。→ 這次空窗約 3 小時 15 分（23:32→02:48）。

### C. 同日其他事實（與停擺分開）

- 10-08 `GFChange3Fail` 3 次（07:41、07:56、08:20），各接 `Change Team Reset`；截圖（07:41）是梯隊 10 只有 Zas M21、其餘 4 格「＋選擇角色」＝**已知的預期狀態**（見 [todo-change3fail-chain-precedes-leader-empty.md](todo-change3fail-chain-precedes-leader-empty.md)）。3 次之後**無** `TeamInStartfail`、無 `GFTitle` 空轉；自 10-04 13:19 後第一次再出現。
- 10-06 13:00 後～10-07 全日：ExitGame 16、13 次，皆有 `ExitGame end`；`ExitGameFail` 0；無 Runtime Error。10-07 沒有 `GFChange3Fail`。

## 與其他 item 的關係（不編成單一因果）

- 這是**新型態**：先前 4 種卡法都有 log 在寫（`GFTitle` 空轉）。本次 log 停寫，不是 `GFTitle` 無出口。
- A 段的前半（14:40~15:38 `ExitGameFail`＋全白小圖）與 10-03 白屏同型；之後為何連 `ExitGameFail` 的 log 也不再出現，**不知道**（腳本被關？AnkuLua 被 Android 結束？Nox 凍結？）。Nox 現在能回到桌面，表示不是一直全白。
- 「`Ankulua.py` 拿不到鎖」放大了停擺時間，但**不是**停擺的起因（15:38 停擺時，鎖是否被持有未查；17:59 拿到鎖時也沒把腳本拉起來）。
- 是否與 Claude desktop 負載有關：**無量測**（同 [todo-claude-desktop-load-sensitivity.md](todo-claude-desktop-load-sensitivity.md)）。

## 待查（唯讀，不改 Lua；未做）

1. 17:59:54 那次 `Ankulua.py` 為何沒點 AnkuLua（需當時截圖；該次無截圖）。
2. 15:38 腳本停止的原因（AnkuLua 端 log？Nox 端 log 在 Nox 資料夾，未查）。
3. 10-07 23:32~00:43 Nox 行程為何消失（Windows 事件檢視器 Application log 或 Nox 的 `NoxVMSVC` 記錄，未查）。
4. 02:48 是誰啟動腳本（問使用者）。
5. PokeCard 占鎖時間分佈（跨專案，只記錄不處理）。

## 待使用者決定

- 目前腳本**仍停擺**：要不要由使用者在 Nox 點 AnkuLua 啟動（我沒動 Nox）？
- 防護選項（皆未做）：卡死偵測（A，新監控腳本，不改 Lua）、`Ankulua.py` 加「鎖等待過久時略過」（改的是 SikuliX 端，不是你的 Lua，但仍需另外同意＋完整過 `sikulix-maintain-checklist`）。

## 補充（2026-10-08 20:15）：使用者手動啟動後「沒有在動」

- 使用者 20:09 啟動腳本。主 log `20:09:00 Script Load`→`20:09:07 ResourceCount Start`，之後主 log 不再有行；**Detail log** 顯示 `20:09:21 GFTitle Start`，每約 25 秒一輪 `GFTitle Round N`（20:14 已 Round 17），每輪 `GFHelpMode`＋`CancelSet`＋`GFTitle LV4`。Nox `NoxVMHandle` CPU 96%（停擺時 1.9%）。→ **腳本有在跑，是卡在 `GFTitle`（`GFResourceCount`→`GFIntoPage`→`GFTitle`，`GirlsFrontline.lua:235-241,124`），Nox 仍停在 Android 桌面、沒有開遊戲**。主 log 看起來「沒動」是因為 `GFTitle` 的輪次只寫 Detail。
- `GFTitle` 開遊戲的唯一路徑：桌面上比對到 `Desktop.png`（「少女前線」圖示文字 65×21，`GirlsFrontline.lua:139,156-159`）才點圖示。同一張樣板也是 `GFExitGame()` 判定「回到桌面」的依據（找不到 3 次 → `ExitGameFail`）。
- 離線比對（.NET，灰階 NCC，我自己的抓圖，非 Ankulua 的比對器）：`Desktop.png` 對 Nox 桌面最佳 **0.852**（位置 329,416），門檻是 0.85，**幾乎在邊緣**。並排放大：文字相同，但**樣板背景近黑、現在背景是飽和的深藍紫**。→ 假設：桌面背景色與建樣板時不同，使 `Desktop.png` 比對分數落在門檻附近而時過時不過；這與 14:40~15:38 的 8 次 `ExitGameFail`（同樣依賴 `Desktop.png`）一致。**這只是假設**：未驗證 Ankulua 實際分數；未確認背景何時改變（10-08 02:48~14:31 期間 ExitGame 有 `end`，表示當時比得到）。
- 未做：沒有點 Nox、沒有改樣板或 Lua。使用者手動點開遊戲即可讓 `GFTitle` 繼續（由使用者決定）。

## 補充（2026-10-08 21:13）：使用者回報「點過了」之後仍卡
- 21:11~21:13 Detail log 仍是 `GFTitle Round 14→18`（每輪約 25 秒）；主 log 最後仍是 21:07:33 `ExitGameFail`（20:29／20:41／20:54／21:05 共 4 次 `GFTitleGFExitGame`→`ExitGameFail`，加上 20:19 那次共 5 次）。
- 21:13 `PrintWindow` 抓 Nox：**仍在 Android 桌面、遊戲沒開**（`少女前線` 圖示在，桌面背景為深藍紫）。截圖 `runtime/evidence/2026-10-08-log-review/2113_nox_after_manual_tap.png`。→ 使用者的手動點擊沒有讓遊戲留在前景（原因未查：可能點到時間點不對／遊戲啟動後被腳本的 ExitGame 關掉，無證據）。
- 仍未改任何 Lua／樣板／Nox。

## 補充（2026-10-09 01:08）：仍卡在 Android 桌面
- 自 20:09 手動啟動起，主 log 沒有任何 `BackToTitle`／`ExitGame end`；`GFTitleGFExitGame`→`ExitGameFail` 持續約每 10 分鐘一次（10-08 共 29 筆 ExitGameFail、10-09 至 01:07 已 7 筆）。01:07 仍在 `GFTitle Round 25`→`ExitGame Start`。
- 01:07 `PrintWindow`：Nox 仍在桌面、遊戲未開（`0108_nox_now.png`）。使用者回報「我開了」，但我查到時（01:07）看不到遊戲在前景；使用者點開的時間點與腳本關閉遊戲的先後未知。
- 仍未改任何 Lua／樣板／Nox。

## 動作（2026-10-09 01:15，使用者裁示）：重截 Desktop.png
- 使用者指示：用現在桌面背景重截一張，原本的也留著。
- 做法：`GirlsFrontline\image\Desktop.png`（65×21，2018-09-07）先備份為同資料夾 `Desktop_orig_20180907.png`；再以 Nox 視窗 PrintWindow 在 (329,416) 裁 65×21 存成新 `Desktop.png`。Lua 沒改（GFTitle 只認 `Desktop.png`，故只能用同名取代；`Desktop2.png` 81×24 對現在桌面僅 0.350，不堪用）。
- 新樣板為同一畫面自裁，自比對必為 ~1.0，**不代表實測會過**，需看 `GFTitle` 是否開得了遊戲。副本存於 evidence：`Desktop_orig_20180907.png`、`Desktop_new_20261009.png`。
- 風險：若桌面背景之後又變，仍可能不過；還原只要把備份複製回 `Desktop.png`。

## 還原（2026-10-09，使用者裁示）：新 Desktop.png 無效，已 revert
- 使用者回報換新樣板後仍卡住。已把 `Desktop_orig_20180907.png` 複製回 `Desktop.png`（md5 與原檔相同）。`Desktop_orig_20180907.png` 備份仍留在 image 資料夾。
- 結論：「Desktop.png 背景不同導致分數邊緣」的假設，**換樣板後沒有解決卡住**，該假設不成立或不是唯一原因。根因仍未知。

## 結果（2026-10-09 02:16）：使用者重啟 Nox 後恢復
- 使用者回報「把 NOX 重啟他就好了」。Nox 行程新起於 01:43（`NoxVMHandle` 01:43:15）。02:13:50 主 log 有 `BackToTitle, Use Time: 1min 46sec`，之後 `Moni Combat`、`Combine Combat`、`Equip Powerup` 正常進行；02:15 的 `GFTitle Round 5/6` 是正常的進圖回標題輪次，非空轉。
- 對照：換 `Desktop.png` 樣板無效（已還原），**重啟 Nox 有效** → 卡住的原因在 Nox／Android 端狀態（桌面點圖示無法啟動遊戲、`ExitGameFail`），不在樣板。10-08 15:38 起至 10-09 01:43 約 10 小時卡在 Android 桌面；與 10-03 18:55 白屏型（也是靠重啟解除）可能同類，**未證實**。
- 未知：Nox 為何進入「桌面點不開遊戲」的狀態（Nox 私有記憶體 1.3 GB、可用 RAM 0.65 GB 是 18:58 的量測，可能相關，無因果證據）。


## 2026-12-06 `/game-fix --all GF` 盤點結案。證據（全 log 09-30~12-06，本機＋NAS 共 68 天）：此症狀的特徵（單場／單輪長時間無進展、log 停寫）在 11-23 之後未再出現——逐日最長無 log 間隔只剩 12-02（630 分，另有 todo-nox-process-gone-script-not-reloaded-1202 追蹤）與 12-05（272 分，PC 睡眠 09:37→10:54）；`RemainCheck, Use Time` 自 11-20 起最大 13 分（本 item 當時 251 分）；Mission 52 每日 6 場正常。事件已結束；若未來同型再發，另開新 item。通用防護缺口由 todo-gftitle-no-escape-for-unknown-dialog 追蹤。
