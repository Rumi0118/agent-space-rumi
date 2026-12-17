# 2026-12-06 CRD 已關閉後，重開機／返回大廳流程仍在本機桌面上比對與點擊

來源：2026-12-06 `/game-log-review nikke`。只記錄，未改程式。
相關起因：`todo-2026-12-06-entergame-gray-crd-idle-loop.md`（是否與 `todo-2026-12-04-exitapp-rightclick-opens-taskbar-menu.md` 同因未判定）。

## 事實
- 04:38:06 第一次重開流程後 CRD 分頁已關（`utility.py:204` `CloseRemote()`）。
- 之後 EnterGame 沒進到遊戲仍往下走：04:43:36 起比對遊戲圖、04:44:04 `ExitAPP_Start`。
- `Detail\044403_BackTitleBreak.png`、`044416_1767841317272.p.png`：畫面是本機桌面（少前 Nox 視窗停在「快速製造契約」確認框），不是遠端。
- 04:44:15 重開步驟 1 圖 `1767841183440.png`（很小的箭頭圖）在本機畫面上 Found 並點擊；步驟 2～5 Failed。
- 04:44:23、04:49:24 `CloseRemote fail`。

## 風險
- 重開步驟是用來操作遠端的 Ctrl+Alt+Del／重開機；比中本機畫面時點到的是使用者的電腦。本次沒有看到造成後果的證據。

## 構想（要修走 /game-fix）
- `utility.RebootRemoteByChrome()` 開頭先呼叫 `utility.OpenRemote()`（分頁在就只印 log，不在就重新連線）再繼續。依據：使用者 2026-10-03 裁示「有問題是重開視窗，過久就重開機」。

## 2026-12-06 simply-check
- simply-1 | no | 沒出處的部分：`reboot-clicks` 構想中「utility.py 是共用檔，改法照 game-shared-change-guard」，以及可併進 `utility.OpenRemote()` 的工具列另行確認。`gray-crd` 構想有出處。
- 2026-12-06 已修：上述兩處從構想中刪除／合併。

## 2026-12-06 規則 18 對照（使用者 20:40 指出漏掉；見 game-fix `todo-fix-plan-omitted-state-flow-rule18-20261206.md`）
- 重開機是 5 步連續點擊（utility.py `RebootRemoteByChrome`／`RebootRemoteByChromeNew`），屬多步驟函式；`RebootRemoteByChromeNew`（utility.py:183）目前是 for 迴圈，不是 `run_flow`。
- 處理：併入 `todo-2026-12-06-launcher-logging-in-state-falls-into-reboot-branch.md` 的 state flow（重開機是最後一個、有「確實做不下去」證據才進入的狀態；步驟 4、5 沒確認不 `CloseRemote`、不 `sleep(300)`）。併入前現行接線不動。出處：規則 18、規則 6、規則 10。

## 2026-12-06 /game-fix --all：已接線（排程實跑未驗）
- `Nikke.py` EnterGame 在 `utility.RebootRemoteByChrome()` 前加 `utility.OpenRemote()`（RebootRemoteByChrome 為 GF2 等共用，未改它）。OpenRemote 已由 12:37 單跑驗證可重開被關的分頁；此處接線處編譯通過，未單跑 EnterGame 該分支。等排程實跑遇到該分支的 log 才算確認。

## 2026-12-12 /game-fix --all 查證
OpenRemote 前置已接線；12-07～12-12 Reboot 相關紀錄 12-09、12-11 各 1，未再有點到本機的回報。
