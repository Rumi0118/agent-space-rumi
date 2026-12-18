# O1 Evidence — 稽核 (A) 57 條配對 + 行為差異；(B) 實測

執行日期：2026-10-04。被稽核檔案：`git show HEAD:...PokeCard.py`（HEAD `6f132ef`），副本 `scratchpad\PokeCard_HEAD.py`。

## (A) 57 條「(行, 字樣)」配對逐筆判定

計數：`EnterGame(`=5、`RunningCheck(`=5、`find_games(`=3、`["region"]`=28、`"enable"`=16，合計 **57**（206 行同時命中 `["region"]` 與 `"enable"`，不重複行數 56）。

| # | 行 | 字樣 | 判定 | disposition | 說明 |
|---|---|---|---|---|---|
| 1 | 253 | `EnterGame(` | 影響 | fix | `def EnterGame()` 改為 `EnterGame(acc=None)` 並重寫本體 |
| 2 | 303 | `EnterGame(` | 無影響 | accept | `BackTitle()` `not region` 分支，維持無參；整機重開後另一帳號視窗也不在，無參版（目標＝所有 enable 帳號）會一併啟動缺窗者 |
| 3 | 1159 | `EnterGame(` | 無影響 | accept | `Game_run()` 開頭，無參語意不變（目標＝所有 enable 帳號） |
| 4 | 1241 | `EnterGame(` | 無影響 | accept | `OpenGame()`，同上 |
| 5 | 1249 | `EnterGame(` | 無影響 | accept | `MaintainAccount()`，同上（該函式先把非 `account` 的帳號 `enable` 設 False，無參＝只處理該帳號） |
| 6 | 244 | `RunningCheck(` | 無影響 | accept | `def RunningCheck(timeout=20)` 不修改 |
| 7 | 254 | `RunningCheck(` | 影響 | fix | `EnterGame` 開頭的檢查，改為 `WaitWindows(目標, 20)` |
| 8 | 267 | `RunningCheck(` | 影響 | fix | 啟動後等待，改為 `WaitWindows(目標, 600)` |
| 9 | 292 | `RunningCheck(` | 影響 | fix | 重試後等待，改為 `WaitWindows(目標, 300)` |
| 10 | 312 | `RunningCheck(` | 無影響 | accept | `BackTitle()` 15 分鐘 escalation 仍用 `RunningCheck`（數量＋殘留 region 判定），見差異 (h) |
| 11 | 129 | `find_games(` | 無影響 | accept | `def find_games` 不修改 |
| 12 | 248 | `find_games(` | 無影響 | accept | 註解行 |
| 13 | 249 | `find_games(` | 無影響 | accept | `RunningCheck` 內的呼叫，不修改 |
| 14 | 190 | `["region"]` | 無影響 | accept | `find_games` 內設定 region，不修改 |
| 15 | 206 | `["region"]` | 無影響 | accept | `find_games` 的缺窗判定：殘留非 None region 視為視窗存在（差異 (c) 的舊行為來源）；`find_games` 不修改 |
| 16 | 211 | `["region"]` | 無影響 | accept | `find_games` 內清除 region，不修改 |
| 17 | 280 | `["region"]` | 影響 | fix | 重試段內設定 region 的邏輯，抽成 `DetectWindows()`（幾何相同） |
| 18 | 300 | `["region"]` | 無影響 | accept | `BackTitle()` 讀取 region |
| 19 | 319 | `["region"]` | 無影響 | accept | `BackTitle()` escalation 將 region 設 None（交給下一 tick 的 `not region` 分支 → 無參 `EnterGame()`），不修改 |
| 20 | 352 | `["region"]` | 無影響 | accept | 其他 handler/函式讀取 `acc["region"]`（`DetectWindows` 只設定找到的帳號、型別與幾何同舊版，讀取端不受影響） |
| 21 | 371 | `["region"]` | 無影響 | accept | 其他 handler/函式讀取 `acc["region"]`（`DetectWindows` 只設定找到的帳號、型別與幾何同舊版，讀取端不受影響） |
| 22 | 411 | `["region"]` | 無影響 | accept | 其他 handler/函式讀取 `acc["region"]`（`DetectWindows` 只設定找到的帳號、型別與幾何同舊版，讀取端不受影響） |
| 23 | 424 | `["region"]` | 無影響 | accept | 其他 handler/函式讀取 `acc["region"]`（`DetectWindows` 只設定找到的帳號、型別與幾何同舊版，讀取端不受影響） |
| 24 | 442 | `["region"]` | 無影響 | accept | 其他 handler/函式讀取 `acc["region"]`（`DetectWindows` 只設定找到的帳號、型別與幾何同舊版，讀取端不受影響） |
| 25 | 458 | `["region"]` | 無影響 | accept | 其他 handler/函式讀取 `acc["region"]`（`DetectWindows` 只設定找到的帳號、型別與幾何同舊版，讀取端不受影響） |
| 26 | 466 | `["region"]` | 無影響 | accept | 其他 handler/函式讀取 `acc["region"]`（`DetectWindows` 只設定找到的帳號、型別與幾何同舊版，讀取端不受影響） |
| 27 | 473 | `["region"]` | 無影響 | accept | 其他 handler/函式讀取 `acc["region"]`（`DetectWindows` 只設定找到的帳號、型別與幾何同舊版，讀取端不受影響） |
| 28 | 514 | `["region"]` | 無影響 | accept | 其他 handler/函式讀取 `acc["region"]`（`DetectWindows` 只設定找到的帳號、型別與幾何同舊版，讀取端不受影響） |
| 29 | 524 | `["region"]` | 無影響 | accept | 其他 handler/函式讀取 `acc["region"]`（`DetectWindows` 只設定找到的帳號、型別與幾何同舊版，讀取端不受影響） |
| 30 | 532 | `["region"]` | 無影響 | accept | 其他 handler/函式讀取 `acc["region"]`（`DetectWindows` 只設定找到的帳號、型別與幾何同舊版，讀取端不受影響） |
| 31 | 572 | `["region"]` | 無影響 | accept | 其他 handler/函式讀取 `acc["region"]`（`DetectWindows` 只設定找到的帳號、型別與幾何同舊版，讀取端不受影響） |
| 32 | 624 | `["region"]` | 無影響 | accept | 其他 handler/函式讀取 `acc["region"]`（`DetectWindows` 只設定找到的帳號、型別與幾何同舊版，讀取端不受影響） |
| 33 | 660 | `["region"]` | 無影響 | accept | 其他 handler/函式讀取 `acc["region"]`（`DetectWindows` 只設定找到的帳號、型別與幾何同舊版，讀取端不受影響） |
| 34 | 678 | `["region"]` | 無影響 | accept | 其他 handler/函式讀取 `acc["region"]`（`DetectWindows` 只設定找到的帳號、型別與幾何同舊版，讀取端不受影響） |
| 35 | 721 | `["region"]` | 無影響 | accept | 其他 handler/函式讀取 `acc["region"]`（`DetectWindows` 只設定找到的帳號、型別與幾何同舊版，讀取端不受影響） |
| 36 | 794 | `["region"]` | 無影響 | accept | 其他 handler/函式讀取 `acc["region"]`（`DetectWindows` 只設定找到的帳號、型別與幾何同舊版，讀取端不受影響） |
| 37 | 837 | `["region"]` | 無影響 | accept | 其他 handler/函式讀取 `acc["region"]`（`DetectWindows` 只設定找到的帳號、型別與幾何同舊版，讀取端不受影響） |
| 38 | 883 | `["region"]` | 無影響 | accept | 其他 handler/函式讀取 `acc["region"]`（`DetectWindows` 只設定找到的帳號、型別與幾何同舊版，讀取端不受影響） |
| 39 | 927 | `["region"]` | 無影響 | accept | 其他 handler/函式讀取 `acc["region"]`（`DetectWindows` 只設定找到的帳號、型別與幾何同舊版，讀取端不受影響） |
| 40 | 969 | `["region"]` | 無影響 | accept | 其他 handler/函式讀取 `acc["region"]`（`DetectWindows` 只設定找到的帳號、型別與幾何同舊版，讀取端不受影響） |
| 41 | 1026 | `["region"]` | 無影響 | accept | 其他 handler/函式讀取 `acc["region"]`（`DetectWindows` 只設定找到的帳號、型別與幾何同舊版，讀取端不受影響） |
| 42 | 61 | `"enable"` | 無影響 | accept | account1 初始化 |
| 43 | 81 | `"enable"` | 無影響 | accept | account2 初始化 |
| 44 | 206 | `"enable"` | 無影響 | accept | `find_games` 內，不修改（與 #15 同行，故為 2 筆配對） |
| 45 | 247 | `"enable"` | 無影響 | accept | `RunningCheck` 內 `enable_count`，不修改 |
| 46 | 262 | `"enable"` | 影響 | fix | `EnterGame` 啟動迴圈 `if not acc["enable"]`：改為目標選取（`acc=None`＝所有 enable 帳號；`acc` 有值＝指定帳號，不看 enable），見差異 (g) |
| 47 | 283 | `"enable"` | 影響 | fix | 重試段缺窗名單，改以目標＋`DetectWindows` 計算 |
| 48 | 1163 | `"enable"` | 無影響 | accept | `Game_run` 迴圈跳過未啟用帳號 |
| 49 | 1184 | `"enable"` | 無影響 | accept | `Game_run` all-idle 判定 |
| 50 | 1196 | `"enable"` | 無影響 | accept | `RunPool` 開頭全部設 False |
| 51 | 1209 | `"enable"` | 無影響 | accept | `RunPool` 啟用當前帳號 |
| 52 | 1212 | `"enable"` | 無影響 | accept | `RunPool` 結束後停用 |
| 53 | 1221 | `"enable"` | 無影響 | accept | `RunSelfPVP` 啟用兩帳號 |
| 54 | 1240 | `"enable"` | 無影響 | accept | `OpenGame` 啟用兩帳號 |
| 55 | 1248 | `"enable"` | 無影響 | accept | `MaintainAccount` 只啟用指定名稱的帳號 |
| 56 | 1317 | `"enable"` | 無影響 | accept | 註解行 |
| 57 | 1318 | `"enable"` | 無影響 | accept | 註解行 |

判定表列數：57。其中 fix 7 筆（#1、#7、#8、#9、#17、#46、#47），accept 50 筆，defer 0 筆。

## 行為差異清單 (a)-(j) 與 disposition

| 差異 | 內容 | disposition |
|---|---|---|
| (a) | 啟動由「全部 enable 帳號」改為「只啟動缺視窗的目標帳號」（舊版對仍在運行的視窗也再 `RunCMD`，對已在運行實例再啟動的行為沒有證據） | fix（使用者裁示） |
| (b) | 等待由 `RunningCheck(600)`／`find_games` 改為 `WaitWindows`：`OpenRemote()` 最多 3 次（20／600／300 各 1 次，與舊版 3 個 `RunningCheck` 各 1 次相同）；逾時語意（20/600/300 秒）不變 | accept |
| (c) | 舊版 `find_games:206` 把殘留非 None `region` 視為視窗存在（假陽性）；新版 `DetectWindows` 只認本次 `findAll` 找到者 | fix（改善，限 EnterGame 路徑） |
| (d) | 重試段 `DetectWindows` 後已無缺窗：舊版靜默 return（HEAD 283-285），新版維持 | accept（維持） |
| (e) | `acc` 找不到（如傳字串／複製 dict）或目標為空：舊版（畫面無任何視窗時）空等約 620 秒；新版寫 log 並立即返回 | accept（改善） |
| (f) | `find_games` 的 detail log（`find_games, found =N`、`[find_games] Save Region`）與 `m.highlight(1)` 不再出現在 `EnterGame` 路徑；改由 `DetectWindows` 寫 `[DetectWindows] Save Region ...` detail log。已搜尋專案：`game-scheduler.ps1`、`PokeCard_probe.py`、`PokeCardCap.py`、`get_emulator_region` 皆不依賴該 log | accept |
| (g) | `acc` 有值時不看 `enable` 旗標（明確指定即目標）；`acc=None` 時仍以 `enable` 選目標，與 `Game_run`／`RunPool` 的 enable 語意一致 | accept |
| (h) | 兩套「視窗在運行」判定並存：`BackTitle()` escalation 的 `RunningCheck`（數量＋殘留 region）與 `EnterGame` 的名單式判定；本次不改 `RunningCheck`／`find_games`（範圍限定） | accept（另案 item 處理） |
| (i) | 單帳號 enable（如 `RunPool(run_account1=False)`）下 `x<800` 判定的證據缺口（10-03 的 36 行 `Save Region` 皆雙視窗；單視窗落在 x<800 時會被判成 account1） | accept，列入 O3 觀察項 |
| (j) | 第一次 `WaitWindows(20)` 失敗但緊接著 `DetectWindows` 已無缺窗時直接 return（HEAD 沒有此分支） | accept（新分支，stub 測試 7b 覆蓋） |

## (B) 實測

### 1783245393016.png 對 3 張截圖（`Finder.findAll`，Jython 2.7b3，`java -cp sikulix.jar org.python.util.jython`）

```
173918_BackTitle_timeo.png count=2 matches(x,y,score)=[(1117, 29, 0.963), (506, 29, 0.956)]
003333_BackTitle_timeo.png count=1 matches(x,y,score)=[(509, 29, 0.981)]
154942_BackTitle_timeo.png count=0 matches(x,y,score)=[]
```
與 Contract 預期（2／1／0）逐一相符。

### 10-03 Detail log `[find_games] Save Region`（36 行）

```
account1：X=503 ×12、X=504 ×2、X=506 ×4（共 18 行，全部 < 800）
account2：X=1114 ×18（全部 ≥ 800）
違反者：account1 ≥ 800 的 0 筆；account2 < 800 的 0 筆
```
（log 內為 region X＝match X−3；截圖 match X 為 506／1117，與 503／1114 差 3，對 800 的判定無影響。）

### 清除

一次性腳本（`o1_finder.py`、`jy_probe.py`、`o2_stub_test*.py` 等）與 QA 變異測試暫存檔皆放在 session scratchpad（專案與遊戲目錄之外），定稿後已刪除。清除後 `ls`（scratchpad，僅剩 commit 隔離需要的兩份副本，commit 完成後再清）：

```
-rw-r--r-- 1 <HOME-MACHINE> 197121 55558 Oct  4 03:03 PokeCard_HEAD.py
-rw-r--r-- 1 <HOME-MACHINE> 197121 54606 Oct  4 03:03 PokeCard_pre-edit_workspace.py
```

遊戲目錄 `Sikulix-new\` 與 `PokeCard.sikuli\` 內未新增任何一次性檔案。（觀察：`Sikulix-new\EBFixTest.sikuli`、`PokeCard.sikuli\PokeCard.py.tmp.1092.1e32ba79a4a7` 為本次之前就存在的檔案——mtime 分別為 09-29 與 09-14——與本 Contract 無關，未動。）

### 最終清除（全部審核與 commit 完成後，2026-10-04）

兩個 game-automation commit 與逐行比對完成後，原先暫留的基準副本（`PokeCard_HEAD.py`、`PokeCard_pre-edit_workspace.py`、`PokeCard_pre-edit2_workspace.py`）、commit 用 blob／訊息檔與 QA 審核者暫存已全部刪除；session scratchpad `ls -la` 僅剩 `.`、`..`。
