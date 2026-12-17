# 2026-12-06 啟動段：CRD 分頁開著但遠端畫面全灰，RunCMD 空轉 18 分鐘

來源：2026-12-06 `/game-log-review nikke`。只記錄，未改程式、未跑腳本。

## 事實
- 04:17:22 `StartNikkeLauncher`；04:19:07～04:36:49 `RemotePrepNew search icon not found` 13 次＋`RunCMD Fail` 13 次（約 90 秒一輪）→ 04:37:06 `WhileForceBreak`。
- `Detail\043742_RebootRemoteByC.png`：CRD 視窗內容整片灰色。04:19～04:36 之間沒有截圖。
- 04:38:04、04:44:22 兩次 `RebootRemote step not confirmed`；`RemoteBoot_BX303.log` 當天只有 `boot=20261206040618`，兩次都沒有真的重開。
- 04:49:27 `OpenRemote ClickRemote`（重新連線）→ 04:50:11 `RemotePrepNew done` → 04:50:12 RunCMD 成功 → 04:51:18 `StartGame`。
- 啟動到 `StartGame` 35 分鐘（12-05 早班約 3 分鐘）。
- 迴圈每圈的 `utility.OpenRemote()` 看到工具列就印 `already open`，不會重連。

## 推測（未證實）
- 04:19～04:36 畫面一直是灰的（只有 04:37 一張截圖）。

## 不能說
- 不能說 04:19 就重開分頁一定會好；只看到 04:49 重新連線後正常。
- 灰畫面的成因未查。

## 構想（要修走 /game-fix）
- `RemotePrepNew()` 回 False（看不到遠端工作列）那一圈：`CloseRemote()`，讓下一圈的 `OpenRemote()` 重新連線；這一圈不打 `RunCMD`。依據：使用者 2026-10-03 裁示「有問題是重開視窗，過久就重開機」。

## 2026-12-06 simply-check
- simply-1 | no | 沒出處的部分：`reboot-clicks` 構想中「utility.py 是共用檔，改法照 game-shared-change-guard」，以及可併進 `utility.OpenRemote()` 的工具列另行確認。`gray-crd` 構想有出處。
- 2026-12-06 已修：上述兩處從構想中刪除／合併。

## 2026-12-06 規則 18 對照（使用者 20:40 指出漏掉；見 game-fix `todo-fix-plan-omitted-state-flow-rule18-20261206.md`）
- `RemotePrepRecoverNew` 是一般程式碼（RemotePrepNew 失敗→關→開→再做一次），多步驟且含復原分支，屬規則 18 範圍。
- 處理：併入 `todo-2026-12-06-launcher-logging-in-state-falls-into-reboot-branch.md` 的 `EnterGameLauncherNew` 第一個狀態「遠端就緒」（check＝遠端工作列搜尋圖示在；action＝RemotePrepNew；recover＝CloseRemote→OpenRemote）。併入前現行接線不動。出處：規則 18、規則 6。

## 2026-12-06 /game-fix --all：已實作並接線（排程實跑未驗）
- utility 新增 `RemotePrepRecoverNew()`（RemotePrepNew 失敗→CloseRemote→OpenRemote→再做一次前置）。單跑 12:37：一般路徑 True、重連路徑 open=True prep=True、鎖釋放、exit 0。
- 已接進 `Nikke.py` EnterGame 迴圈（前置成功才 RunCMD；失敗時不跑 RunCMD，沿用原 tmp 計數）。編譯通過。
- 限制：無法造出「灰畫面時 RemotePrepNew 回 False」的情境，觸發重連那一段沒有 live 證據；等下次真的卡住的 log。這項目不算已修復，觀察期自接線日起。

## 2026-12-12 /game-fix --all 查證
重連分支 12-07～12-12 未觸發，無 live 證據。
