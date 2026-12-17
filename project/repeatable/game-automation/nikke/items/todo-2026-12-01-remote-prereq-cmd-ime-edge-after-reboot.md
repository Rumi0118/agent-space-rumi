# 遠端重開後的前置條件：英文輸入法、Edge 蓋住視窗（原標題含「CMD 視窗」，該部分已更正）

狀態：已實作、觀察中（0/5，Nikke）｜日期：2026-12-01｜來源：/game-fix --all nikke 實測（獨立 item，不與 launcher 轉圈 item 合併）

## 症狀與證據
- 12-01 12:07、12:24、12:33、13:05、13:18、13:31、13:55 的單跑停在 EnterGame_StartGame 前後，BackTitle 15 分鐘逾時。
- 兩個獨立原因（逐一用畫面確認）：
  1. 遠端重開後輸入法停在注音，`RunCMD` 打進 Windows 搜尋框的字被轉成注音，launcher 沒啟動。
  2. 遠端重開後 Edge 自動啟動並最大化在最前面，launcher／遊戲視窗開在它後面，影像比對只看到 Edge。把 Edge 最小化後視窗露出，腳本照常往下走（14:16 起）。
- **更正（12-01 16:20）**：原先認為「遠端缺 CMD 視窗」，實為誤讀：`RunCMD` 的樣板 `1734311968999.png` 是遠端工作列搜尋（放大鏡）圖示，指令打進搜尋框執行，不需要 CMD 視窗（`RunCMD("notepad")` 實測開出記事本；先前 `echo prep_ok` 打進搜尋框是開 Bing，不是 CMD）。

## 修法
`utility.RemotePrepNew()`（libs\utility.sikuli\utility.py，新函式；使用者裁示「新建函式在 utility」）：最小化 Edge → 點桌面對焦 → 點遠端搜尋圖示 → 輸入法不是英就 Shift → Esc。樣板 `RemoteEdgeMin.png`、`RemoteTaskbarSearch.png`、`RemoteImeEn.png` 都只在遠端畫面固定區域內比對。接入點：`Nikke.py EnterGame()` 的 launcher 啟動迴圈、`RunCMD` 之前。

## 進度
- 2026-12-01 16:19 測試：先切成中文輸入法，RemotePrepNew 記 `Edge minimized`、`IME toggled to EN`，之後 `RunCMD("notepad")` 開出記事本。
- 2026-12-01 16:21–16:24：接入 EnterGame 後單跑 EnterGame→ExitAPP 通過（該次 Edge／輸入法原本正常，未走修正分支）。
- 觀察期：連續 5 個排程日 log 沒有因 Edge／輸入法停在 EnterGame 才算驗證完成。GF2、PokeCard 同樣走 RunCMD，尚未接入。
- 12-02 05:09 排程：遠端若被重開（例如 ExitAPP 無遊戲視窗），之前會卡住的組合現在由 RemotePrepNew 處理。
- 單跑教訓：遠端沒有遊戲視窗時 ExitAPP 會重開遠端。

## 2026-12-02 觀察
- 08:34:23 排程實跑首次看到 `RemotePrepNew IME toggled to EN`，隨後 RunCMD 成功（輸入法分支排程首次成功）。同日 04:14–08:34 的失敗是 CRD 離線，見 `todo-2026-12-02-enter-game-crd-offline-retry-button-idle-loop.md`，與本修法無關。

## 2026-12-04 /game-fix --all nikke 現況
12-03 04:00 之後的排程沒有出現前置條件類失敗；CMD／Edge 分支無新事件。

## 2026-12-12 /game-fix --all 查證
12-05～12-12 每日有 RemotePrep 紀錄，12-07 起無 RunCMD Fail。

（舊觀察檢查行 12-14 作廢，見文末）

## 2026-12-14
- 5/5 已滿。`RemotePrepRecoverNew` 沒有對應舊版要移除；它在共用的 `utility.py`，改名會動到共用檔，本輪不改名。

## 2026-12-14 改接到共用入口（取代上一段「不改名」與「GF2、PokeCard 尚未接入」）
使用者原話：「RemotePrepRecover 他不是應該串在 openremote 嗎?／為什麼只有 NIKKE 在用／這樣不合理」「這一類的要放在共用的地方，要讓他通用」。
- `RemoteEdgeMin()`（看到最小化鈕才點）接在 `OpenRemote` 流程最後一步：所有走 `OpenRemote` 的腳本都有。
- 打字前置（`RemotePrepRecover`：Edge／輸入法／搜尋圖示找不到就重連）接在 `RunCMD` 第一步：所有打指令的呼叫端（Nikke、PokeCard、Reboot.bat）都有；`RunCMD` 回傳 False＝重連後仍操作不了。`RemotePrepRecoverNew` 已改名 `RemotePrepRecover`，Nikke 不再自己呼叫。
- 對焦點由畫面中央 (900,650) 改為遠端工作列空白處 (1100,1016)，避免點進遊戲視窗。
- 觀察重新起算：連續 5 個排程日 RunCMD 成功、無 `RunCMD Fail`。

觀察檢查：起算=2026-12-15 天數=5 事件=StartNikkeLauncherEnter
- 2026-12-14 simply-check：`simply-1 | no`（`RemotePrep` 內第二次 `RemoteEdgeMin()` 多餘，可刪）。同日已刪，`RemoteEdgeMin` 只在 `OpenRemote`。
- 2026-12-14 最後版單跑（15:50–16:11）：`RemotePrep done` → `RunCMD cmd:` 兩次（15:51、16:08），`StartNikkeLauncherEnter` → `StartGame` → `RunTest_Done` → 放鎖。Edge 有跳出時最小化、`RunCMD` 失敗重連兩條分支沒有觸發。PokeCard／GF2／RemoteReboot 走同一段的結果待各自實跑。

## 2026-12-14 /game-log-review：共用前置步驟在排程實跑
- Nikke 晚班 20:24、21:40 `RemotePrep done`→`RunCMD`；PokeCard 17:51、17:53、19:12 同樣有。
- GF2、RemoteReboot 當天 log 沒有這兩行，尚未看到。
