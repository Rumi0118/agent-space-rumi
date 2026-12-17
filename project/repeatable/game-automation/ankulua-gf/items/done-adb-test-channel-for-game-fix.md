# GF 走 /game-fix 的測試管道（adb）

## 2026-12-04 起因
使用者：「這邊如果開始用game-fix會有一些限制，如果你沒辦法直接點擊nox 那就只能改完重開nox等game-scheduler定時重新跑起來，你要抓圖跟動手查流程也沒辦法直接動手，幫我用 /initiative 規劃看看有沒有什麼好方法」。

## 已實測（12-04 18:31，唯讀）
- Nox 在 Claude 桌面版所在的 PC；`D:\Program Files\Nox\bin\nox_adb.exe`，裝置 `127.0.0.1:62001`，Android 9，shell 是 root。
- `shell screencap -p /sdcard/x.png` → `pull` → `rm` 成功，1280x720 畫面正常，不動滑鼠。
- `Auto1.lua` 設 `setScriptDimension/CompareDimension(1280)`，螢幕 1280x720 → 截圖座標與腳本座標 1:1。
- Ankulua 目前選的腳本是 `Auto1.lua`（`shared_prefs/AnkuLua.xml` 的 `exeFileName`、`autoRunScript=true`）。
- 腳本資料夾在 Nox 內是 `/sdcard/Pictures/Dropbox/Game/Ankulua`（共享資料夾）。
- Git Bash 要設 `MSYS_NO_PATHCONV=1`，adb shell 要 `</dev/null` 並包 `timeout`。

## 未實測
- `input tap/swipe` 對遊戲、對 Ankulua 浮動按鈕是否有效。
- 用 adb 停止／啟動 Ankulua 腳本。
- 測試腳本執行中，SikuliX `Ankulua.py` 是否確實不介入。
- 裁圖當樣板能否被 Ankulua 認到。

## 規劃（尚未動工）
1. 先做上面四項可行性實測（會短暫碰到現役遊戲）。
2. 單跑入口二選一：(甲，建議) `Auto1.lua` 加一次性掛鉤：啟動時若有測試檔就改名取走並只跑它（改使用者程式碼，需許可）；(乙) 不改碼，改 Ankulua 選定的腳本再改回。
3. 手動查流程期間依現有規定持有 `RemoteRun_lock.txt`（`Ankulua.py` 先 wait／lock 才按 start；能否完全擋住介入未實跑）。

## 2026-12-04 裁示與可行性（只讀程式碼，未改）
使用者：「用甲 並在測試函式加定時跳出 如果是timtout跑失敗就接回原本主流程 這樣應該比較安全 幫我看這樣可行性」。
判斷：可行（Lua 層覆寫是否生效尚未實跑）。
- 掛鉤位置：`Auto1.lua` 第 251 行之後（`ProjectSetting("GirlsFrontline")` 完成、進 `while` 之前）；有測試檔就先改名取走再跑，只生效一次。
- 定時跳出：Ankulua 無法從外部中斷函式；測試期間覆寫全域 `wait/exists/click/find/keyevent/swipe/longClick/zoom`，超時就 `error()`，外層用 `xpcall` 接（`Auto1.lua` 已有 `GlobalErrorHandler`＋`xpcall`）。GF 腳本沒有 `:exists(` 這類 method 呼叫、沒有既有 `pcall`。
- `scriptExit`（GirlsFrontline.lua 3 處、Mission.lua 7 處）測試期間也要覆寫成 `error()`，否則整支腳本直接結束、接不回主流程。
- 單次長 `wait/exists` 要把秒數壓到剩餘時間內。
- 接回前：還原覆寫 → `GFExitGame()` 回桌面 → 主流程自己重開遊戲（12-04 07:34 重載後走到 `Desktop.png` 並進遊戲）。
- 蓋不到：Ankulua／Nox 當掉或白屏、完全不呼叫上述函式的迴圈。
- （佔位腳本構想已取消，併回 `RemoteRun_lock.txt`，見「規劃」3。）
- 第一個實測：測試檔只放等待迴圈、短時限，看 log 出現逾時後接回主流程。

## 2026-12-04 沿用既有測試開關
使用者：「而且我本來就有加測試的code在前面，有變數可以切換 雖然內容很亂」。
- 既有：`Auto1.lua` 第 44 行 `Test=nil`、第 45 行 `debugtest()`、第 246–247 行切換（`xpcall(debugtest, GlobalErrorHandler)`）。
- 現在若開 `Test`，實際執行到第 78 行 `scriptExit("Stop")`：GFInitial、GFTeamStatusCheck、GFResourceCount、GFFairyMade 後整支結束，不回主流程。
- 建議：掛鉤改放在第 246 行的切換點（取代上一節「251 行之後」）：有測試檔→跑受保護的測試檔後 `GirlsFrontlineGo=true` 回主流程；否則維持原本 `Test`／`debugtest` 行為。`debugtest` 內容不動。

## 2026-12-04 開始實測（使用者答 AskUserQuestion「現在做 (建議)」）
- 19:21 known-good 備份 `D:\GameKnownGood\GF\2026-12-04_1921`（-Force：近期有 PosiRunError，不算嚴格完整跑完證據）。
- 草稿（尚未放進現役）：`TestGuard.lua`（新檔）、`Auto1.lua` 第 246 行改 3 行（pcall 包住掛鉤，載入失敗走原流程）、首次測試檔（只等待、時限 20 秒）。
- 狀態：等 GF2／Nikke／Ankulua 排隊跑完後取 `RemoteRun_lock.txt` 才部署。取鎖後要放鎖前先 `GFExitGame`（規則 8(c)）。

## 2026-12-04 21:40–22:05 實測結果（本節取代上面「未實測」清單）
| 項目 | 結果 | 證據（`GirlsFrontline_Dec_04.txt`／畫面） |
|---|---|---|
| 停止腳本 | `keyevent 25`（音量下）停不掉；`am force-stop com.appautomatic.ankulua.pro2` 可停 | log 停住、無行程 |
| 啟動腳本 | `am start -n com.appautomatic.ankulua.pro2/com.appautomatic.ankulua.MainActivity`，自動跑 `Auto1.lua`；有一次（21:50）停在空白畫面沒自動跑，再停啟一次就好 | 21:50 空白截圖、21:51:48 Script Load |
| 沒有測試檔 | 走原流程 | 21:42:16、21:57:06 |
| 時限 20 秒跳出→關遊戲→接回主流程 | 通過 | 21:54:50 TestRun Start、21:55:10 TEST_TIMEOUT＋ExitGame Start、21:55:55 back to main flow、21:55:56 GFInitial |
| 重啟不重跑 | 通過 | 21:57:06 沒有 TestRun |
| adb 裁圖當樣板 | 通過：認到 4 次，座標＝裁切位置 (40,142)、分數 0.968；換畫面後回 not found | 22:02:28 起 TestProbe |
| `adb shell input tap` | Ankulua 選單、桌面圖示、遊戲內「隱藏介面」都有反應 | 截圖前後比對 |
| 浮動按鈕點擊 | 未測（`hideStopButton=true`，停止改用 force-stop） | — |

- 第一版守衛沒跑到測試：`TestGuard.lua` 用了 `type()`，Ankulua 的 `type()` 是「輸入文字」指令，報 `Invalid method call. No such method.`；改 `typeOf()` 後通過。該錯誤原本被 `Auto1.lua` 的 `pcall` 吞掉，現在 `TestGuard.lua` 會寫 `TestRun error:` 到 log。
- **「持有 `RemoteRun_lock.txt` 擋排程」不成立**（取代「規劃」3）：非 SikuliX 行程建的鎖，game-scheduler 在沒有 `java -r` 時當孤兒鎖清掉（`game-scheduler.ps1` 約 189–196 行；本次 21:43:36 `Orphan lock cleared`）。期間 `Ankulua.py` 照跑（21:43:55、21:48:54、之後每 5 分鐘），本次測試沒看到它干擾。
- 現役保留：`Auto1.lua` 第 246 行掛鉤、`TestGuard.lua`（沒有 `TestRun.lua` 時不做事）。測試檔與裁圖已移出現役資料夾。
- 沒測：測試函式本身出錯、正常結束兩條路徑（與逾時共用收尾，但沒實跑）。

## 2026-12-05 補記：載入錯誤路徑（讀 `TestGuard.lua` 得出，未實跑）
- `TestRun.lua` 語法錯或回傳不對：錯誤在 `RunTestFile` 往外丟，`TestRunIfAny` 記 `TestRun error:` 後回 false；**不會執行 `GFExitGame`**，直接走原流程（`Test` 有開時走 `debugtest`）。測試檔此時已改名為 `TestRun_taken.lua`，不會重跑。
- `require("TestGuard")` 本身失敗：`Auto1.lua` 的 `pcall` 吞掉，log 沒有任何訊息。
- 現況不改碼；單跑前後看 log 有沒有 `TestRun Start`／`TestRun back to main flow`。

## 2026-12-08 本輪使用
- adb 截圖／重啟 Ankulua／TestMain 單跑在本輪多次使用成功；做法記在 `runtime/OPERATION-DETAILS.md`（單跑方法）與 `agent/AGENT.md`（Nox 觀察管道）。

## 2026-12-09 結案（/game-fix --all）
- 管道已成為常態做法：adb 截圖、am force-stop／am start、`TestGuard.lua` 單次測試、暫時腳本重現（12-09 持鎖＋換 `exeFileName`）都已實跑成功，做法已在 `runtime/OPERATION-DETAILS.md` 與 `agent/AGENT.md`。無未完成項。
