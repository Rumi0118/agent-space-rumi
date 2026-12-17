# AGENT — 新 session 進入點

> 接手 Game Scheduler 專案的第一份文件。**照順序做完再動手。**

---

## 0. 開場檢查（每個新 session）

1. 讀本頁。
2. 讀 `../runtime/RESUME.md` —— 現在做到哪、下一步是什麼。
3. 若這次要動排程器或遊戲腳本 → `Skill("game-sikulix-index")`（系統規定的第一步，唯一豁免是使用者明說不用讀）。
4. 若這次要動 `game-scheduler.ps1` → 再讀 `PROJECT.md` §2（觸發規則）、§4（改版流程）、§5（排查順序）。
5. 非瑣碎工作 → 依 `CONTRACT.md` 開 `plans/<name>/`，先寫 Contract 再動 targets。

## 1. 真相優先序

```
D:\Dropbox\ImageShare\Dropbox\Game\game-scheduler\SKILL.md   ← 源碼本體，唯一權威
  > PROJECT.md（本專案，2026-08-28 對源碼逐行校對）
  > llm-wiki/wiki/game-automation-system.md
  > skills/game-scheduler-index、skills/game-sikulix-index
```

**兩支 index SKILL 目前有 5 處與源碼不符**（tick 間隔、觸發條件表、21 點行為、RebootV4 狀態、log 流頻率），
細節見 `PROJECT.md` §6 待辦 D1–D3。**在那些項目修掉之前，不要直接引用它們的數字。**

## 2. 這台機器的硬事實（最容易誤判的四件事）

1. **家用機沒裝 Dropbox 客戶端**。`D:\Dropbox\...` 是純本機資料夾，路徑名是歷史遺留。
2. **SikuliX 的 java.exe 跑在本機**（Rumi_v4），透過 Chrome Remote Desktop 視窗操控遠端筆電 ASUS-BX303U 的畫面。kill java 不需要遠端連線；kill 本機 java 不會關掉遠端 MuMu。
3. **CRD 視窗沒開時截圖是靜默失敗**——截到的是家用機自己的桌面，不報錯但內容是錯的。
4. **log 時間不可信**，本機讀到的可能延遲 2+ 小時。判斷腳本是否在跑用 java process 的 `CreationDate` 或 lock file 是否存在。

## 3. 動手前的紅線

- **對電腦操作之前，先確認目標是哪一台，搞清楚才動手**（使用者 2026-12-02：「重開機不能開錯台／你搞錯電腦搞錯很多次了／對電腦操作之前先確認你是要對 claude desktop PC 操作還是要對 遠端筆電操作／先搞清楚再動手」）。兩台是：Claude Desktop PC（本機 Rumi_v4，java／SikuliX／排程器在這台跑）與遠端筆電 ASUS-BX303U（透過 CRD 畫面操控）。點擊、打字、按快捷鍵、執行指令、開關程式、重開機都適用。**重開機只能開遠端筆電。**
  - 本機執行的指令（PowerShell、`shutdown`、`os.system`、`RunCMDexe`）只作用在本機。
  - SikuliX 的點擊與打字作用在本機螢幕上，只有 CRD 畫面在前景且取得焦點時才會進遠端；Win 鍵等系統鍵可能被本機接走。
  - 案例：2026-12-02 13:22 我的測試把本機強制重開（見下方「遠端重開機：事實與設計」）。
- **停 SikuliX 前先問使用者**，即使是已知重複發生的「空白 IDE 搶焦點」也一樣。
- **NIKKE 與 PokeCard 同時在跑時停 NIKKE，不可清 `RemoteRun_lock.txt`**；只 kill CommandLine 含 `Nikke.sikuli` 的 java PID。
- **改 `SKILL.md` 後一定要跑 `deploy.ps1`**，且必須看到「=== 部署完成 ===」才算交付。
- **git 不准 `add -A` / `add .`**（game-automation repo 與 workflow-backup 都是）。
- **不要在即時環境跑探測腳本驗證改動**——semaphore 不保護 Detail 資料夾的檔案寫入，2026-07-27 曾因此延誤當輪排程。正確做法是部署後等真實排程跑完再查 log。

## 4. 常用指令

停止 / 啟動（agent 專用介面，不需要點 tray）：
```powershell
powershell -ExecutionPolicy Bypass -File "D:\Dropbox\ImageShare\Dropbox\Game\game-scheduler\gs-stop.ps1"
powershell -ExecutionPolicy Bypass -File "D:\Dropbox\ImageShare\Dropbox\Game\game-scheduler\gs-start.ps1" -Game PokeCard
```

部署：
```powershell
powershell -ExecutionPolicy Bypass -File "D:\Dropbox\ImageShare\Dropbox\Game\game-scheduler\deploy.ps1"
```

查誰在跑：
```powershell
Get-CimInstance Win32_Process -Filter "Name='java.exe'" | Select-Object ProcessId, CreationDate, CommandLine
```

## 5. 收尾（session 結束前）

1. 更新 `../runtime/RESUME.md`（進度／下一步／blocked）。
2. append `../runtime/PROCESS_LOG.md`（這次做了什麼、為什麼、留下什麼）。
3. 新需求原話 append 到 `../requirements-raw.md`。
4. 事實有變 → 同步 `PROJECT.md`；跨專案的事實 → 同步 wiki。

## 6. 關聯資產

| 類型 | 名稱 | 用途 |
|---|---|---|
| Skill | `game-sikulix-index` | 全系統索引，任何遊戲腳本任務的第一步 |
| Skill | `game-scheduler-index` | 排程器索引（**有過期內容，見 D1**） |
| Skill | `game-sikulix-run-validate` | 改完腳本後的執行／驗證 SOP |
| 文件 | game-fix `references/sop-template-recapture.md` | 畫面改版導致樣板圖失效時的重抓圖 SOP |
| Skill | `game-log-bridge` | log 三層封存架構（**description 有過期內容，見 D3**） |
| Wiki | `llm-wiki/wiki/game-automation-system.md` | 腳本層知識（原 `sikulix-game-automation` 專案已於 2026-09-09 拆解併入） |
| Command | `commands/game-shared-change-guard.md` | 改共用檔案前後的協作檢查流程 |
| Wiki | `llm-wiki/wiki/game-automation-system.md` | 全系統敘事 |
| Plan | `plans/game-scheduler-project-init/` | 本專案建立時的 Contract + 校對 evidence |

## 不建「改善效率」item（2026-11-26 使用者裁示）
game-scheduler 不需要改善效率 item。`/game-log-review game-scheduler` 的跑時間記在 `runtime/PROCESS_LOG.md`。原話見 `requirements-raw.md` 2026-11-26。

## 運作細節：「orphan lock + untracked java.exe」警告怎麼判讀（2026-11-27 查證）
- 這條警告＝鎖在、scheduler 沒追蹤的 java 還活著。**scheduler 只警告，不處理**（SPEC §6 區塊 8）；要清走 tray Stop／`gs-stop.ps1`。
- 2026-11-27 實例：警告 00:37–01:47 與 02:42–04:02，來源**不是排程腳本，是 game-fix 單跑測試**留下的鎖：Nikke_2026-11-26 log 的 `MissionSpe_Start mission`（00:32、00:54、01:04、01:18、01:35，單跑、無 `Nikke_Start`）；GF2_2026-11-26 log 的 `GF2_TestWaterNew5_Start`（02:37:54 建鎖，02:39:35 後 log 不再前進，沒有 ExitAPP／放鎖）。
- 該鎖一直擋到使用者 10:04 按 Stop：04:00 排程的 Nikke／Bahamut 等不到鎖，每份腳本等約 25 分鐘後結束（沒有 finish semaphore），scheduler 每 5 分鐘重觸發；Nikke 正常跑完變成 15:22（原本約 06:00）。
- 判讀：這是**單跑測試沒收尾**（違反 game-fix 規則 8(c)／回饋「單跑必 ExitAPP＋放鎖」），不是 scheduler 缺陷。scheduler 無法分辨「合法的手動／測試 java」與「遺留 java」，故不自動殺。
- 重現／確認方法：看 `game-scheduler_<日期>_Log.txt` 的 orphan 警告時間，對照各遊戲 log 在該時段有無 `RemoteRun_lock.txt created` 而沒有後續 `deleted`；最後一筆 log 時間之後鎖仍在＝遺留。

## 運作細節：持鎖上限（v1.5.0，2026-12-14 使用者裁示，規格見 SPEC §4）
- 上限在 `SKILL.md` 的 `$LockCapMinutes`（Nikke 240、GF2 150 分）。持鎖者用「鎖檔 LastWriteTime 對 Nikke／GF2 log 的 `RemoteRun_lock.txt created.`（±2 秒）」認出；對不到（單跑、其他腳本）不動作。
- 超時：只停該遊戲行程 → 鎖保留 → `GS_REBOOT_TAKEOVER=1` 啟動 `RemoteReboot`（沿用鎖、結束放鎖）→ 啟動成功才把鎖檔時間改為現在。排在 04:00 清理之後。
- 被停的遊戲：`0AutoLog\Detail\game-scheduler_hold_<遊戲>.txt` 記下當時排隊的 java，全部結束且 `RemoteReboot` 不在才重跑。托盤手動執行不受此限。
- scheduler log 關鍵字：`Lock cap:`、`skip: lock-cap hold`。
- 接手後 `RemoteReboot` 自己掛掉：鎖時間已更新、對不到 log，留到 04:00 清理（或手動 Stop）。
- 2026-12-14 只做過 dry-run（假行程）與接手模式單跑（不碰遠端）；第一次真實超時要看：scheduler log、`boot=` 有變、排隊腳本先跑、被停的最後重跑。

## 運作細節：每日 04:00 清理（v1.4.3，2026-11-28 使用者裁示）
- 原話：「在凌晨四點把所有JAVA 停掉把鎖放掉，甚至把遠端筆電重開機」；「可以做一個 sikulix 來處理，utility 裡面有 reboot」。起因＝上節 11-27 單跑遺留鎖擋掉當天排程（SPEC §6 區塊 8 的 orphan 只警告，這條補上自動出口）。
- 機制：`Invoke-Tick` 在 "Tick start" 之後，`hour -eq 4` 且磁碟標記 `0AutoLog\Detail\game-scheduler_cleanup_<yyyy-MM-dd>.txt` 不存在 → 寫標記 → `Stop-GameScripts`（殺追蹤行程與 sikulix java、刪鎖）→ `Invoke-Bat "RemoteReboot"` → 本輪 return（不觸發其他遊戲，避免搶在重開機前拿鎖）。下一輪（5 分鐘後）起照常。標記寫磁碟：scheduler 重啟不會重做（對照 gf2 item 11-24 重啟重跑晚間 reset 的教訓）。
- `RemoteReboot.sikuli`（`Sikulix-new\RemoteReboot.sikuli\RemoteReboot.py`，bat 在 `SKL\RemoteReboot.bat`）：`Semaphore wait→lock` 自己持鎖 → `utility.OpenRemote()` → `utility.RebootRemoteByChrome()` → finally 放鎖。重開機走 CRD 畫面點擊（`RebootRemote()` 依賴遠端 `C:\Tools\Reboot.bat`，本機無此資料夾，不用）。
- 實測 2026-11-28 13:28–13:35：單跑完整跑完（OpenRemote→EnterGame RebootRemote→回傳→放鎖，約 6 分鐘，含 `RebootRemoteByChrome` 內 sleep 300）；同時段 Ankulua 持續 wait 鎖，放鎖後接續。**04:00 實際觸發尚待下次 04:00 看 log**：預期 `Daily 04:00 cleanup: stop java, release lock, trigger RemoteReboot`＋標記檔＋RemoteReboot log。
- 2026-11-29 04:04 實跑：清理（log＋標記檔＋放鎖）live 通過；重開機步驟 4、5 失敗（`step not confirmed`）。原因：`OpenRemote` 後 CRD 還在「連線中…」就開始點選單。修：`RemoteReboot.py` 改呼叫 `utility.RebootRemoteByChromeNew()`（等步驟 1 最多 60 秒、步驟 4、5 沒確認就從頭重試，最多 3 輪）；22:09 單跑最終版第 0 輪重現失敗、第 1 輪成功。舊 `RebootRemoteByChrome()` 保留，04:00 實排程連續通過後依晉升規則移除舊版並正名。遠端有沒有真的重開仍未量測。
- **驗收門檻（2026-11-29 使用者裁示）**：不能只憑「三個點擊都成功」的 log 判通過；要有遠端真的重開機的量測證據（開機時間／運作時間重新計時，或重開後回到登入畫面），再加 04:00 實排程連續 5 個排程日都成功才晉升。2026-11-29 22:26 單跑後 CRD 被 CloseRemote 關掉，無遠端證據，仍未通過；遠端 ASUS-BX303U（192.168.14.73）ping／常用 port 皆不通，不能用網路量測。
- `gs-start.ps1 -Game RemoteReboot` 可手動單跑（ValidGames 已加）；單跑會真的重開遠端筆電，約 6 分鐘（含 sleep 300）。

### 遠端重開機：事實與設計（2026-12-02，以此為準；上面 11-28／11-29 的 `RebootRemoteByChrome(New)` 敘述是舊版）
- **12-02 04:05 實排程那次「重開」其實失敗**：電源選單重開被遠端未儲存的記事本擋住（使用者登入看到未儲存提示）。之後遠端停在鎖定畫面，Nikke 的 `OpenRemote`／`RunCMD` 連失敗約 4 小時 20 分、握鎖、拖延 GF2 約 3.5 小時。12-01 04:05 那次同樣未證實。
- **硬性限制（使用者 12-02）**：「確認一下 Game scheduler 裡面的重啟電腦／一律都是重啟遠端 CRD 的筆電／不是我們現在這台 claude desktop PC」。
- **SikuliX 送的 Win 鍵這次被本機接走，沒有傳進遠端。** 12-02 的鍵盤路線 `RebootRemoteForceNew`（Win 鍵→打 `shutdown /r /f /t 0`）因此把**本機**強制重開了（RemoteReboot log 13:22:19 issued；本機 System log 13:22:43 事件記錄服務停止、13:23:54 啟動）。該函式已刪。不得再用 Win 鍵開啟遠端功能表，也不得在沒有「輸入只會進遠端」的證明下用模擬鍵盤打關機指令。
- 現行 04:00 路徑：`RemoteReboot.py` → `utility.RebootRemoteByChromeNew()`（只用滑鼠點 CRD 側欄與遠端電源選單）。靠畫面比對，不是程式上的硬保證。
- 使用者裁示（12-02）：「我偏好強制重新啟動」→ 12-04 裁示「遠端開自動結束」：遠端 `HKCU\Control Panel\Desktop AutoEndTasks=REG_SZ 1` 已寫入（`reg query` 讀回確認），**12-04 實跑通過**。
  - 通過紀錄：先乾淨重開（`boot=20261204014002`），再開未存記事本、用 `RebootRemoteByChromeNew()` 按重開（01:48:46）→ `boot=20261204014909`，登入後桌面沒有記事本（畫面確認）。腳本沒改。未存內容會直接遺失。
  - **設定寫入後要重新登入（重開一次）才生效**：寫入後沒重新登入的兩次都被擋，重開過一次後就通過。重灌或換帳號要重寫一次並先重開一次。
  - 12-04 通過前的兩次（00:57、01:11）`boot=` 沒變，遠端停在「要儲存嗎」提示。
  - 被擋下的重開：選「不要儲存」只會關掉提示，記事本視窗還在（截圖當時）；要再按視窗 X 再選一次「不要儲存」。操作後要截圖確認視窗不在，不能點完就記成功（12-04 01:14 誤記一次）。
  - 重開被擋後遠端回到登入畫面，不代表有重開；第二次呼叫 `OpenRemote()` 會按「登入」。
  - 本機畫面被全螢幕視窗蓋住時 `OpenRemote` 會 `wait fail`（12-04 01:20–01:24，截圖當下是全螢幕遠端桌面），不代表遠端筆電離線。
- 使用者指出（12-02）：遠端遊戲全螢幕時工作列被蓋住，點不到搜尋框 → 不可依賴點擊工作列搜尋圖示。
- **判讀陷阱**：鎖定畫面（沒重開）也有完整工作列；真正開機後的登入畫面沒有工作列。不可用「看到工作列／搜尋圖示」或「看到登入畫面」當重開證據。證據要看重開前的殘留（例如測試用記事本）是否消失，或運作時間重新計時。
- 重開機測試殘留（記事本等）必須清掉，不留在遠端（game-fix 規則 8／新 item `game-fix\items\todo-test-leftovers-on-remote-not-cleaned-20261202.md`）。12-01 16:19 Nikke 測試 `RunCMD("notepad")` 疑為殘留源（未證實）。
- 狀態：重開證據已有（開機紀錄 `boot=` 改變：12-04 00:14、01:40、01:49）。驗收仍照 11-29 門檻，尚缺 04:00 實排程連續 5 日（看 `RemoteBoot_BX303.log` 約 04:0x 的 `boot=`）。
- Nikke.py:116 不檢查 `OpenRemote()` 回傳值（遠端不在就盲跑）屬 Nikke 專案，不在本專案處理。

## 運作細節：腳本視窗最小化（v1.4.4，2026-12-01）
- `Invoke-Bat` 起 bat 的視窗：Ankulua＝Hidden，其餘＝Minimized（原 Normal）。原因：GF2 console 視窗蓋住 Nikke 的 CRD 畫面，11-20 SimNew、12-01 PVPchampion 失敗（Nikke session 提出、使用者已裁示；證據見 nikke item `todo-2026-11-20-simnew-start-fail-gf2-console-window-covers-button`）。
- 改動要同時進 `SKILL.md`（源碼本體）再 deploy；只改 `game-scheduler.ps1` 會被下次 deploy 蓋回。12-01 16:29 已同步 SKILL.md＋CHANGELOG 並部署（scheduler PID 13760；PID 24124 是 gs-watcher，不是重複的 scheduler）。
- 12-04 使用者裁示「跟排程器一致」：`gs-start.ps1` 非 Ankulua 也改 Minimized（v1.4.5，尚未實際啟動驗證）。agent 自己的臨時測試啟動用 Hidden。
- **待驗證**：晚間輪（17:30 起） Nikke／GF2 被觸發（log `Triggered`）後，console 視窗是最小化、沒蓋住 CRD。

## 運作細節：晚間 reset 標記寫磁碟（v1.4.3，2026-11-28 使用者裁示）
- 17:30 起每日一次清 Nikke／GF2 完成檔（2026-12-15 由 18:30 提前）。「今天已做」由記憶體變數 `$script:EveningResetDate` 改為磁碟標記 `0AutoLog\Detail\game-scheduler_evening_<yyyy-MM-dd>.txt`（reset 迴圈跑完才寫）。
- 起因：scheduler 重啟後記憶體變數歸零，18:30 後第一個 tick 再清一次，GF2 多跑第三輪（11-24 20:50 重啟、11-25 21:07 重啟；證據見 item `items/todo-scheduler-restart-reruns-evening-reset-third-run-1124`（12-01 由 gf2 搬入））。
- 狀態：2026-11-28 15:09 已部署；**12-03 live 驗證通過**：18:34:30 Nikke、GF2 各清一次、標記檔 `game-scheduler_evening_2026-12-03.txt` 18:34 寫出；23:23 重啟 scheduler 後沒有第二次。
- 注意：deploy 會重啟 scheduler，18:30 之後 deploy 在新機制下不會重清（舊機制會）。

## 運作細節：排程器啟動必須脫離 Claude 行程樹（2026-12-02）
- 12-02 09:56 Claude app 更新重啟把當時由 Claude 啟動的排程器（PID 13760）一起結束。`deploy.ps1` 第 5 步已改用 `Win32_Process.Create` 啟動（父行程為 WMI host）。手動重啟排程器也用同一方式，不要從 Claude session 用 `Start-Process`。排程器自己會清孤兒鎖（log：`Orphan lock cleared`），不需另外處理。
- 測試不得卡住使用者在跑的行程（2026-12-02 使用者：「你現在跳出視窗卡住我在跑的行程/會害我螢幕點擊跑不到/到時候可能又要重跑多浪費一個小時」）：測試用的 cmd/java 視窗不得跳到前景（比照 v1.4.4 隱藏/最小化視窗）。

## 運作細節：遠端開機紀錄（2026-12-03，用來驗證遠端有沒有真的重開）
- 使用者原話：「在遠端電腦的"啟動資料夾"加一個 bat 讓他開機存一個 log 檔／就可以驗證了」「可以像本地端的 R:\ 一樣／把 192.168.14.14 掛載起來，一樣放在 ImageShare\Dropbox\Game\Ankulua\0AutoLog 底下」。
- 看哪裡：`0AutoLog\RemoteBoot_BX303.log`（D: 與 R:\CloudData\...）。每次使用者登入遠端寫一行 `日期 時間 pc=ASUS-BX303U boot=<開機時間 yyyyMMddHHmmss>`。判斷重開看 `boot=` 有沒有變，不是看有沒有新行。檔案是附加在最後（舊在上、新在下）。
- 沒有新行不能直接判定沒重開（未檢查：登入當下 R: 沒連上就寫不進去）。啟動資料夾只在登入時執行，停在登入畫面不會寫。
- 檔案：原始檔 `work-script\game-scheduler\remote-bootlog\bootlog.bat`；遠端安裝位置是使用者啟動資料夾。重裝＝把它放到 `R:\RemoteBoot\`，在遠端執行 `cmd /c copy /y R:\RemoteBoot\bootlog.bat "%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup"`。
- 前提：遠端把 R: 掛到 `\\192.168.14.14\download` 並記住認證（使用者 2026-12-03 親手做）。
- 鏡像：`GameLogBridge_Push` 每 10 分鐘把 D: 的 0AutoLog /MIR 到 R:。只寫在 R: 的新檔要先經雲端同步回 D: 才不會被刪；12-03 23:01 寫入，23:07 檢查（23:05 鏡像之後）D:、R: 都在。
- 最後版本實跑：12-03 23:27:11 在遠端寫出一行 `boot=20261203201545`（截圖 `Detail\232734_BootLogInstall.png`，無錯誤視窗；遠端留有兩個檔案總管視窗）。
- 安裝實績：12-03 23:01:13 寫出第一行 `boot=20261203201545`。「開機自動寫入」已驗證：12-04 00:15:27 在沒有執行任何安裝腳本時自動寫出 `boot=20261204001433`。
- 同一筆也是首次量到「CRD 點擊重開」真的重開遠端：本機 Nikke 腳本 log 00:14:15 印 `EnterGame RebootRemote XXXX`（截圖 `Detail\001347_RebootRemoteByC.png`），18 秒後（00:14:33）是遠端新的開機時間。這是 Nikke 觸發的那次，不代表 04:00 流程已驗收。

## 運作細節：Chrome 持鎖自動擋（2026-12-04 使用者裁示「加自動擋」）
- Claude 設定 `~\.claude\settings.json` 的 PreToolUse（matcher `mcp__claude-in-chrome__.*`）→ `~\.claude\hooks\chrome-lock-guard\block-chrome-while-locked.ps1`：`RemoteRun_lock.txt` 存在就拒絕呼叫 Claude in Chrome 工具。
- 12-04 持鎖時實際呼叫 `list_connected_browsers` 被拒（live）。12-04 01:35 沒鎖時同一呼叫放行（回傳 `[]`＝沒有已連線的瀏覽器，非被擋）。
## 運作細節：本機 Windows 10 終止支援通知自動關閉（v1.5.1，2026-12-14）

使用者：「想辦法讓它不要跳出來」「想辦法在他跳出來之後把它關掉」。
- 通知＝`RUXIMIH.exe` 的全螢幕視窗 `Campaign Manager`。
- `Close-WinEolNotice` 在每輪 tick（5 分鐘）的 `Tick start` 之後、觸發遊戲之前送 WM_CLOSE（不點按鈕），log `WinEOL notice close sent`；暫停排程時不檢查。
- 使用者裁示：不設獨立短週期檢查（「每十秒看一次太耗資源了／在 game-scheduler 有排程跑起來的時候再順便檢查就好」）；不改系統設定（「沒必要不太想改系統」）。
- 本機 2026-12-14 未註冊 ESU。item：`items/todo-local-pc-win10-eol-fullscreen-popup-blocks-clicks-20261214.md`。

## 運作細節：凌晨 01 時補跑 PokeCard 每日收取（v1.5.2，2026-12-15）

- 使用者：「如果pokecard每日收取還沒有完成／在凌晨一點讓他跑起來／他平常都會跑兩個多小時／應該可以在四點的排程前跑完」。
- `Invoke-Tick` 在 `hour -eq 1` 且 `Get-FinishSemPath "PokeCard" 14 "daily_reward"`（即 `Detail\PokeCard_daily_reward_<遊戲日>_Log.txt`；`Get-FinishSemPath` 第三參數 `$title` 可省略）不存在時 `Invoke-Bat "PokeCard"`；放在 Ankulua 之前。遊戲日 14 時換日（`PokeCard.py` `reset_hour=14`），所以凌晨 01 時看的是前一個日曆日的記號。
- 已在跑由 `Test-GameRunning` 擋重複；等鎖由 PokeCard 自己負責。已完成 log `PokeCard skip: daily reward done`。
- 狀態：2026-12-15 20:1x 已部署；乾跑判斷（12-16 01:10 → 遊戲日 12-15，記號存在 → 跳過）；**跳過分支已 live 看到**（12-17 01:00–01:55 每 tick `PokeCard skip: daily reward done`，同時段 PokeCard 手動跑著）；**觸發分支尚未 live 看到**，要等某天 01 時記號不存在。
- 04:00 的清理會停掉所有 sikulix java；PokeCard 若跑過 04:00 會被停掉（使用者預期 04:00 前跑完）。
