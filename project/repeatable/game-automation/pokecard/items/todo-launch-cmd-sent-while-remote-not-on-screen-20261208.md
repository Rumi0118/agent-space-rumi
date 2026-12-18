# TODO — 遠端桌面不在畫面上時就送出啟動指令，白等整段開窗逾時（2026-12-08）

## 現況（純事實，log＋截圖）

- 2026-12-08 16:52:51、16:54:01 `RunCMD Fail:`（兩帳號的 MuMu 啟動指令），之後 `EnterGame` 等視窗，約 17 分鐘後才恢復。
- 當時畫面是本機桌面／CRD 裝置清單，不是遠端桌面（`165259_account1EnterLa.png`、`165408_account2EnterLa.png`、`180454_account1EnterLa.png`）。
- 12-07 18:03–18:06 重開機後有同型現象。
- `utility.OpenRemote()` 只看工具列圖在不在就當作已開啟，CRD 裝置清單頁也有那張圖。

## 修法（2026-12-08，`/game-fix --all pokecard`）

- `LaunchAccountNew(name)`（state flow：`Remote_ready`→`Launch_cmd`），取代 `EnterGame` 裡兩處 `utility.RunCMD`。
- `Remote_ready` 以遠端工作列搜尋圖示 `1734311968999.png`（`utility.RunCMD` 自己用的那張）判定遠端桌面在不在；不在就 `utility.OpenRemote()` 後再等 60 秒（同 `RunCMD` 的等待秒數）。
- 離線比對（0.85）：上述 3 張非遠端畫面 0 命中；遠端桌面截圖 175550／182308 為 0.999。
- `libs\utility.py` 沒改。

## 確認事件

- 排程輪裡遠端不在畫面時出現 `RemoteReadyNew search icon=True`，之後 `EnterGame OPEN`。
- `#DBG` 截圖 `*_LaunchNoRemote`（晉升收尾時拿掉）。

## 2026-12-08 23:40–23:52 單跑（最後交付版）
- 兩個視窗：`current stage = Remote_ready` → `run Launch_cmd` → RunCMD，`EnterGame OPEN 280s`。正常路徑 live 確認。
- 這次遠端本來就在畫面上，`RemoteReadyNew`（遠端不在畫面時重開）沒走到，仍待自然發生（#DBG `LaunchNoRemote`）。

## 2026-12-14 記事：與共用 RunCMD 前置重疊（只記錄，未改碼）
- 共用 `libs\utility.sikuli\utility.py` 的 `RunCMDNew` 現在先跑 `RemotePrep` 步驟（`RemotePrepRecover`：找不到搜尋圖示就關 CRD 分頁、`OpenRemote` 重連再做一次前置）。
- 本檔的 `RemoteReadyNew`（`Remote_ready` 步驟：`OpenRemote` 後等搜尋圖示 60 秒）與上述前置重疊；是否收掉屬本專案遊戲內容，由 pokecard 處理。
- 來源：game-fix `items/done-shared-precondition-wired-to-one-script-only-20261214.md`。

## 2026-12-15 /game-fix --all pokecard：兩層前置都保留

- `utility.py` 的 `_OpenRemoteConnectNew` 點完裝置就返回，不等遠端畫面畫出來；`RemotePrep` 重連後只找搜尋圖示 3 秒。`RemoteReadyNew` 的 60 秒等待補的是這一段，不是單純重複，本輪不改碼。
- 主 log（12-14 遊戲日）`RemoteReadyNew`／`RunCMD Fail` 0 行，兩層的重連路徑都還沒自然發生。
