# O1 枚舉：(b) 分類、(d) 程式碼證明、(e) 11 組、(f) 四項、(g)(h) 指向

## (b) 7 個 `def CapturePic` 的路徑組裝方式（grep 原輸出見 O1_abc_grep.txt）

| # | 位置 | 路徑組裝 | 分類 |
|---|---|---|---|
| 1 | `Ankulua.sikuli/Ankulua.py:24`（組裝在 :29） | `str(common.LogPath) + "Detail\\" + ...`（缺分隔符號） | fix（O3） |
| 2 | `Bahamut.sikuli/Bahamut.py:24`（組裝在 :29） | 同上 | fix（O3） |
| 3 | `libs/common.py:199`（組裝在 :212） | `os.path.join(str(LogPath), "Detail", str(content) + ".png")` | **正確樣板**；共用檔，本任務唯讀 |
| 4 | `module.sikuli/module.py:7`（組裝在 :11） | `str(Path) + "Screenshot.png"`，簽名為 `CapturePic(Path)`，是另一種函式，不經 LogPath/Detail | 盤點分類，accept（非 Detail 串接，與本任務無關） |
| 5 | `RebootV4.sikuli/RebootGun.py:9`（組裝在 :15） | `str(LogPath) + str(content)+ ".png"`（連 Detail 都沒有） | F-2 defer |
| 6 | `RebootV4.sikuli/RebootV4.py:29`（組裝在 :36） | `str(common.LogPath)+ "Detail\\" + ...`（同型 bug） | F-1 defer |
| 7 | `sample.sikuli/sample.py:8`（組裝在 :14） | `str(FilePath) + str(content)+ ".png"`（範例檔，用 FilePath 不是 LogPath） | 盤點分類，accept（範例檔，非現役） |

註：#4、#7 的函式本體已以 sed 檢視（O1_b_module_sample.txt）。

## (a) 計數差異說明（必須明寫）

Contract (a) 指令逐字為 `grep -rnF --include=*.py -e 'Detail\\' . | grep -v '/_archived/'`，預期 5 列。
在 Git Bash 以腳本檔（`O1_abc_grep.sh`，內容與 Contract 逐字相同、沒有經過任何工具層跳脫）執行，**實際只有 3 列**：`Ankulua.py:29`、`Bahamut.py:29`、`RebootV4.py:36`。
原因：`-F` 為固定字串，`'Detail\\'` 在 sh 單引號內是「Detail 後接兩個反斜線」，與 Python 原始碼中 `"Detail\\"`（兩個反斜線）相符，但 EBFixTest 兩列是 raw string 內的單一反斜線 `Detail\171948_...`，兩個反斜線的 pattern 不會相符。Contract 預期的 5 列只有在 pattern 為「Detail 後接一個反斜線」時才成立。
另外，第一次以內嵌指令執行時（Bash 工具層會把 `\\` 縮成 `\`），曾得到 5 列；那次輸出不是指令逐字的結果，已被腳本檔版本取代，不作為證據。
補充執行 `O1_a_variant.sh`（單反斜線 `-F` 與 ERE `Detail\\+`），兩者都得到 5 列：`Ankulua.py:29`、`Bahamut.py:29`、`EBFixTest.py:17`、`EBFixTest.py:18`、`RebootV4.py:36`，分類如 Contract：Ankulua／Bahamut＝fix（O3）、RebootV4＝defer（F-1）、EBFixTest 兩列＝accept（F-3，寫死的正確絕對路徑 `...\0AutoLog\Detail\...png`，不是串接）。
差異結論：逐字指令 3 列＋變體補出的 EBFixTest 2 列＝Contract 預期的 5 列全數有枚舉與分類，沒有任何第 6 列。（a2）1 列、（b）7 列、（c）4 列與預期一致。

## (d) 程式碼證明（4 次迭代）

來源：`GF2.sikuli/GF2.py:245-250`（編輯後，編輯前少 :248）、`libs/common.py:199-217`（CapturePic）、`:219`（`pic_click` 簽名，`delay=None`）、`:307`（`if delay == None` 預設 0.5）、`:319`（`_do_click`，`sleep(delay)` 在 :333）、`:389-391`（`method="wait"` 分支、`reg.wait`）。

1. 4 次迭代：`dx` ＝ 31／139／247／355，對應 5／10／15／25 次里程碑（`for dx in (31, 139, 247, 355):`）。
2. `pic_click` 簽名 `delay=None`；`delay == None` 且 method 非 `while`／`click_all` 時 `delay = 0.5`。
3. `method="wait"`：`m = reg.wait(target, sec)`，找到後 `_do_click(m)`；`_do_click` 內 `click(...)` 之後 `sleep(delay)`（0.5 秒），回傳 True；`wait` 分支回傳 `m`（Match 物件，找到為真）。因此新增存證落在「里程碑點擊之後約 0.5 秒」。
4. 新增行位置（O2 編輯後 `sed -n 244,250p`，見 O2_after_checks.txt）：在 `if not common.pic_click(...dx,49..., method="wait", ...):` 與其下一行 `break` 之後、`common.pic_click("1764694778770.png", sec=10, method="exist", delay=3)` 之前；只有 `if not ...` 條件為假（點擊成功，未 `break`）時才會執行到新增行，所以「點擊成功後才存」；確認鍵 `pic_click`、`GetRewardClick()` 的先後順序不變（新增行插在兩者之前，不改動它們）。
5. 檔名：`HHMMSS_DispatchM<dx>` 長度 18／19／19／19，皆小於 22 字元截斷上限（`item[0:22]`）。`common.CapturePic` 的防呆：含 `_` 時以 `split("_",1)` 取前綴與後段，後段取 `os.path.basename`，`DispatchM31` 不含路徑字元，不受影響。
6. `common.CapturePic` 才是正確樣板：`os.path.join(str(LogPath), "Detail", str(content) + ".png")`（`libs/common.py:212`）。

## (e) `sikulix-maintain-checklist.md` 11 組逐組適用性

| 組 | 主題 | 適用？ | 理由 |
|---|---|---|---|
| 1 | Contract 修復程式碼註解紀律 | 適用 | 新增行註解只留一行指標 `# plans/gf2-dispatch-click-frame-and-capturepic-path（2026-10-15）：點擊後存證`；完整推導在 Contract；PROJECT.md 的索引表本 Contract 明訂不改 |
| 2 | `detect_stage()` check-fallback | 不適用 | 沒有碰 FLOW／`detect_stage`，`LivingRoom()` 是線性函式 |
| 3 | 優先修精準度而非延長 timeout | 不適用 | 沒有調 timeout／等待，只加診斷截圖與修路徑 |
| 4 | 預期出現用 `method="find"` | 不適用 | 沒有新增或修改檢查點；新增行是存證不是比對 |
| 5 | 多症狀分開記錄 | 適用 | 項目 (1) 診斷存證與項目 (2) Bahamut 路徑兩件事各自獨立、不編單一因果；RebootV4／RebootGun 同型各登記 finding |
| 6 | HEAD 快照隔離 | 適用（結論：不可行） | `GF2.py` 有 12 個未 commit hunk 且派遣區塊本身是未 commit 內容，隔離做不出來，故 GF2.py 不 commit（commit 政策 (ii)）；Bahamut／Ankulua 工作區乾淨，直接路徑限定 commit |
| 7 | 使用者範例先查真實出處 | 不適用 | 使用者沒有給程式碼範例；寫法對齊 `libs/common.py:212` 是從 codebase 取得的真實樣板 |
| 8 | 簡化寫法不等於減 state | 不適用 | 沒有 FLOW 簡化 |
| 9 | Pattern 1 成功後單次確認閘 | 不適用 | 沒有碰 `BackTitle` 確認閘 |
| 10 | 觀察：跨帳號長呼叫佔用主迴圈 | 不適用 | 沒有碰排程／多帳號 |
| 11 | Pattern 2 `method="find"` 誤套 | 不適用 | 沒有改 click 鏈 |

適用 3 組（1、5、6），不適用 8 組，共 11 組。

## (f) 四項

- (f1) 已於本次執行開頭呼叫 `Skill("game-sikulix-index")`（載入成功，內容含 Critical Rules：`git add` 只 stage 指定檔案、pic_click 為唯一點擊入口、RebootV4 不是障礙）。
- (f2) `ListAgents` 工具在本 subagent 的工具集合中不存在（`ToolSearch` 查詢 `ListAgents` 只回 `SendMessage`），**偏離 Contract**；替代證據：`mcp__ccd_session_mgmt__list_sessions` 輸出 11 個其他 session（皆 `isRunning:false`，最近活動 `Nikke 日誌檢查與失敗記錄` 02:34:22Z＝本機 10:34:22），再加以檔案層佐證：`GF2.py` 編輯前 mtime 2026-10-09 16:23:39、`Bahamut.py`／`Ankulua.py` mtime 2026-08-29 23:49:09；`git diff -U0` 基線 GF2.py 12 hunk（2026-10-09 起的既有內容）、Bahamut／Ankulua 0 hunk；`git status --short -- <兩個目錄>` 為空。結論：沒有同儕 session 正在動這三個檔案的證據。
- (f3) `git status --short -- Sikulix.dota.v1.4/Sikulix-new/libs/common.py` 輸出為空（見 O1_g_baseline.txt），本任務不碰。
- (f4) 空白 SikuliX IDE：PID 8416 `javaw.exe -jar ...\SKL\sikulix.jar`（無 `-r`），建立 2026-10-13 11:21:13，仍在（見 O1_f4_processes.txt）。disposition＝accept：與本任務無關；本任務不跑 SikuliX 腳本、不使用遊戲視窗，故不構成對本任務的干擾；依 game-sikulix-index「終止前必須先問使用者」，不終止、不詢問。

## (g) 基線

見 `O1_g_baseline.txt`、`O1_baseline_diff_U0_GF2.txt`（12 hunk，全文）、`O1_baseline_diff_U0_Bahamut.txt`／`_Ankulua.txt`（0 hunk，空檔）、`O1_G4_status_before.txt`（`git status --short` 263 行）。

## (h) Bahamut 活證據

見 `O1_d_h_sources.txt`：`Bahamut_2026-10-15_Log.txt` 第 6、7 行兩筆 `CapturePic Error: [Errno 13] Permission denied: '...\Ankulua\0AutoLogDetail\040639_Bahamut.png'`（04:06:40）與 `...\040607_Bahamut.png`（04:06:09）。`Detail\` 目錄中沒有這兩個檔名。
