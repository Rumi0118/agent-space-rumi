# todo — EnterGame 在 CRD「無法連線」下空轉 4 小時多（2026-12-02）

## 事實
- 04:04 RemoteReboot 後，04:11:50 啟動的排程實跑在 EnterGame 空轉到 08:34（約 4 小時 20 分）：`RemotePrepNew search icon not found` 與 `RunCMD Fail:C:\NIKKE_HMT\Launcher\nikke_launcher_hmt.exe` 各約 137 次交替，沒有任何狀態改變。
- 04:29 排程器 stale 截圖 `Detail\Nikke_stale-capture_20261202_042911.png`：CRD 視窗顯示「無法連線 — 你必須連上網際網路，才能繼續使用 Chrome 遠端桌面」，有藍色「重試」按鈕。→ 遠端是離線／斷線，不是輸入法或 Edge 問題。
- 08:17 走到強制 RebootRemote；08:34:23 `RemotePrepNew IME toggled to EN`、08:34:26 RunCMD 成功（遠端這時才恢復，RemotePrepNew 輸入法分支排程首次成功）。08:34:54 該次被停掉（Stop-GameScripts，8 個行程）。

## 問題
- 空轉：EnterGame 迴圈在「CRD 斷線」這個狀態沒有對應的復原動作（例如點「重試」），一直重試會失敗的 RemotePrepNew／RunCMD。
- RemotePrepNew 沒事可做時不留 log 的問題見 `todo-2026-12-01-remoteprepnew-no-log-when-nothing-to-do.md`；本次出現 `search icon not found` 是因為畫面根本不是遠端桌面。

## 處理方向（待 /game-fix）
- EnterGame 加「CRD 斷線」狀態的偵測與復原（點「重試」，樣板重抓），用 state flow（規則 18）；不加 timeout 當修法（/initiative）。
- 為什麼遠端這麼久才恢復（網路／遠端機）成因未查，列待查，不憑猜測。

## 不能說
- 不能說「點重試就會好」：沒有證據證明按了會恢復；08:34 恢復的原因（08:17 的 RebootRemote 還是遠端自己恢復）未判定。

## 2026-12-04 /game-fix
- 新增 `utility.CrdOfflineRetryNew()`（看到藍色「重試」就點，樣板 `CrdOfflineRetry.png` 裁自 12-02 stale 截圖，similar 0.95；離線比對原圖 1.0、其他畫面最高 0.79）。
- **尚未接線**：斷線狀態無法在本機重現，接線方式（EnterGame launcher 迴圈每圈先呼叫它與 `utility.OpenRemote()`）待使用者裁示。
- 不能說：點「重試」會讓連線恢復。

## 2026-12-05 /game-fix --all：對照 Nikke.py 現行程式
- 上面「尚未接線」已過時：`utility.CrdOfflineRetryNew()` 已接在 launcher 迴圈（Nikke.py:158）。斷線畫面的 live 觸發尚未看到。

## 2026-12-12 /game-fix --all 查證
CrdOfflineRetry 分支 12-05～12-12 未觸發（沒有斷線畫面）。
