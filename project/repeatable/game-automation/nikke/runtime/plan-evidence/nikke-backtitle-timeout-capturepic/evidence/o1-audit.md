# O1 稽核 evidence（2026-10-07，編輯前執行；行號為編輯前行號，O2 之後 `Nikke.py` 的 :153 之後各行 +2）

指令：`grep -n '<pattern>' Nikke.py`／`libs/common.py`（路徑：`<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\`）。`checked` = 39 + 4 + 8 + 11 + 3 + 2 = **67**，全數逐項列出於下，實際計數與 scope 一致（無差異）。

## (a) `BackTitle(` — 39 處（`grep -c` = 39）
- def（1）：`:148`
- 被註解（2）：`:707`（`#    BackTitle()`）、`:1284`（`    #BackTitle()`）
- 有效呼叫（36）：`:198 :212 :228 :268 :286 :302 :305 :324 :327 :338 :341 :368 :382 :409 :495 :507 :597 :618 :628 :636 :641 :653 :673 :697 :703 :756 :835 :858 :919 :925 :948 :971 :976 :984 :1060 :1073`
- 影響分析（程式碼證明）：新增的 2 行位於 `def BackTitle()`（:148）函式體內 `while (1>0):` → `if time.time() - start_time > timeout:` 分支（:152，縮排 12 空格），只在該分支成立時執行；36 個呼叫點只呼叫 `BackTitle()`，不傳參數、不讀回傳值，函式簽名與非 timeout 路徑完全沒變 → 36 個有效呼叫、1 個 def、2 個註解**皆不受影響**（new line 只多一次截圖，再接原本的 `ExitAPP()`）。
- disposition：無 finding，**accept**。

## (b) `ExitAPP(` — 4 處（`grep -c` = 4）
- `:139`：`EnterGame()`（`:89`）第二個 while 內，`Start Game over time` 後呼叫（與本次無關）
- `:153`：`BackTitle()` timeout 分支內的呼叫 → 解析到本檔 `:1258 def ExitAPP()`（Nikke.py 區域定義，Python 呼叫時才解析）
- `:1258`：`def ExitAPP()`：`savelog('ExitAPP','Start')` → 畫面上找 `1729579032719.png` 右鍵 → `pic_click 1729579070985.png` 確認；失敗超過 10 次或找不到圖就 `utility.RebootRemote()`；也就是會**改變畫面**
- `:1319`：模組層級的主流程呼叫（與本次無關）
- 結論：截圖插在 `ExitAPP()` 之前，捕捉到的是 `ExitAPP()` 改變畫面前的狀態，這正是診斷要的；`ExitAPP` 本身未改動。
- disposition：**accept**。

## (c) `CapturePic(` — 8 處
- `Nikke.py` 5 處：有效 4（`:385 _GetRewardOpenFail`、`:397 _GetResourceQuickSkip`、`:626 _FriendSendGiftWhileForceBreak`、`:696 _PVPchampion Fail`）＋被註解 1（`:1103`）
- `libs/common.py` 3 處：`:199 def CapturePic(item)`、`:354`、`:402`（`pic_click` 失敗路徑）
- `CapturePic` 行為（開檔核對 `common.py:199-217`）：整段在 `try/except Exception` 內；`item` 若含 `_` 先 `split("_",1)` 對後半取 `os.path.basename`；`content = item[0:22]`；`capture(Screen())` → `shutil.move` 到 `LogPath\Detail\<content>.png`；`except Exception` 只 `savelog(1,"CapturePic","CapturePic Error: ...")`（只記 log、不再拋出）。**保護範圍僅 Python 層 `Exception`；Java 層例外沒有證據被攔住** → finding F-1，disposition **accept**（殘餘風險，已寫在 Contract）。
- 檔名長度：`HHMMSS`(6) + `_`(1) + `BackTitleBreak`(14) = 21 ≤ 22，不會被 `[0:22]` 截斷；`time`（`import os,time` :4）與 `common`（:13）在 `Nikke.py` 皆已 import；先例 `:626` 為同款寫法。
- disposition：無其他 finding。

## (d) `sikulix-maintain-checklist.md` 11 組
| 組 | 適用？ | 理由 |
|---|---|---|
| 1 註解紀律 | 適用 | 新增註解只留一行指標 `# plans/nikke-backtitle-timeout-capturepic（2026-10-07）：…`；`PROJECT.md` §9 補一列索引（O4）；觸碰段落無既有長註解 |
| 2 detect_stage check-fallback | 不適用 | `BackTitle()` 是一般函式，不是 FLOW 步驟 |
| 3 精準度優先於延長 timeout | 不適用 | 沒有改 timeout 值（`15 * 60` 原樣），也不是圖片點擊失敗的修法 |
| 4 find／exist | 不適用（精神相關） | 沒有新增 `pic_click`／`exists` 檢查點；本次是補失敗畫面證據，精神與規則 4「預期畫面要有失敗截圖」一致 |
| 5 不編因果 | 適用 | 只處理這一個症狀；F2、F13（PeopleAsk 截圖）、Java 例外記錄、遠端桌面對話框都不併入；文件不寫根因 |
| 6 HEAD 快照隔離 | 適用 | `Nikke.py` 有使用者未 commit WIP（`MissionSpeEndDate`、`MissionSpeMissionRepeat`），O3 採 HEAD 快照隔離，不帶尾端 pathspec |
| 7 使用者範例先查出處 | 不適用 | 使用者沒有給程式碼範例；先例已用 grep 在 `Nikke.py:626` 找到真實出處 |
| 8 簡化≠減少 state | 不適用 | 沒有動 FLOW |
| 9 成功後單次確認閘 | 不適用 | Nikke 單帳號 `BackTitle()` 沒有 `acc` 參數、沒有 `if XXX(): if BackTitle(acc)` 結構，確認閘邏輯未動 |
| 10 跨帳號長呼叫 | 不適用 | Nikke 單帳號，沒有多帳號主迴圈 |
| 11 `method="find"` 誤套 | 不適用 | 沒有新增 click 鏈 |

## (e) 共用檔案與跨 session（3 項）
- (e1) 已於本次執行開頭呼叫 `Skill("game-sikulix-index")` 並讀 `README.md`（`game-shared-change-guard.md` §0）。
- (e2) `ListAgents` 輸出：peers = `game-scheduler.ps1 版本分岔同步 [e3818f]`（idle）、`GF2 日誌失敗記錄 [151129]`（idle）、`魚缸換水和陽台儲水系統 [dd400d]`（idle）、`Pokecard 遊戲自動化確認 [df867f]`（Remote Control，offline）。本任務只改 `Nikke.py`，不碰 `libs/common.py`、`game-scheduler.ps1`，§A 無需通知。
- (e3) `git status --short -- libs/common.py game-scheduler/game-scheduler.ps1`（編輯前，見 `baseline-g4.txt`）：`libs/common.py` 乾淨；` M game-scheduler/game-scheduler.ps1`（他人 WIP，與本變更無關）→ finding F-2，disposition **accept**。

## (f) `git diff -U0 -- Nikke.py`（編輯前）— 2 個 hunk（`baseline-g4.txt`）
1. `@@ -36 +36 @@`：`MissionSpeEndDate = datetime.date(2026,10,1)` → `(2026,10,8)`
2. `@@ -42 +42 @@`：`MissionSpeMissionRepeat = Pattern("1790416638956.png").similar(0.80)` → `Pattern("1790941405289.png").similar(0.90)`
- 皆為使用者 WIP，**accept**（原樣保留，不納入本次 commit）。

## Findings 彙總
| id | 內容 | disposition |
|---|---|---|
| F-1 | `CapturePic` 只保證攔住 Python 層 `Exception`，Java 層例外未證實 | accept（殘餘風險，已在 Contract 與 item 記錄） |
| F-2 | `game-scheduler.ps1` 已有他人未 commit 修改 | accept（與本變更無關、不碰） |
| F-3（O2 時發現） | Jython 負向對照回報 `SyntaxError: mismatched input…`，不是 Contract 寫的 `IndentationError` 字樣；檢查仍有效（壞檔無 `COMPILE_OK`、錯誤訊息指到縮排行） | accept（Contract 字樣誤差，不影響「證明檢查有效」的目的） |
| F-4 | 3 個已追蹤文件有他人 WIP＋item 檔 untracked，無法隔離 commit | defer 給使用者（只改工作區，已在 Contract「文件 commit 政策」） |
