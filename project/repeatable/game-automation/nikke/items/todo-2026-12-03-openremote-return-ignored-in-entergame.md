# EnterGame 沒看 OpenRemote() 的回傳值（12-03）

建立：2026-12-03（game-scheduler 的 /game-fix --all 盤點時發現，歸屬 Nikke，依 game-fix 規則 2 放這裡）。狀態：只記錄，未改程式。

## 事實
- `Nikke.sikuli\Nikke.py:140` `EnterGame()` 呼叫 `utility.OpenRemote()` 不接回傳值，之後直接做 `RemotePrepNew()`／`RunCMD`。
- 相關現象：12-02 遠端停在鎖定畫面時 `OpenRemote`／`RunCMD` 連失敗約 4 小時、握鎖（見 game-scheduler agent/AGENT.md「遠端重開機：事實與設計」）。
- 12-03 19:50～20:28 另有失敗（ExitAPP_Fail、RebootRemote step not confirmed、RemotePrepNew search icon not found）；截圖 `Detail\195031_*`、`195035_*`、`200727_*`、`200740_*` 拍到的是本機桌面（Nox 在前景），不是 CRD。原因未查。

## 不能說
- 不能說 12-03 晚上的失敗就是因為沒看回傳值。
## 2026-12-03 23:42～12-04 00:21 再次發生（單跑啟動段約 33 分鐘後才真正重開遠端）
- 23:44:11 `EnterGame RebootRemote step not confirmed: step4=None step5=None`；截圖 `0AutoLog\Detail\234409_1767841373487.p.png`：CRD 側欄開著、遠端是 Ctrl+Alt+Del 畫面。
- 23:52:08 `OpenRemote wait fail`，23:52:11 仍接著跑 `StartNikkeLauncher`。
- 23:52～00:09 約每 65 秒 `RunCMD Fail:C:\NIKKE_HMT\Launcher\nikke_launcher_hmt.exe` ＋ `RemotePrepNew search icon not found`；00:10:02 `StartNikkeLauncher_WhileForceBreak`。
- 00:10:36 CRD 主機清單頁轉圈（「作業時間過長」，`001036_RebootRemoteByC.png`）；00:14:15 `EnterGame RebootRemote XXXX` 才重開成功，00:21:57 StartGame。

## 2026-12-04 /game-fix
- 與 `todo-2026-12-02-enter-game-crd-offline-retry-button-idle-loop.md` 的接線一起裁示：launcher 迴圈每圈呼叫 `utility.CrdOfflineRetryNew()`＋`utility.OpenRemote()`（分頁已開時是 no-op），失敗下一圈再試。未接線。

## 2026-12-05 /game-fix --all：對照 Nikke.py 現行程式
- 上面「未接線」部分過時：迴圈已呼叫 `utility.CrdOfflineRetryNew()`（Nikke.py:158）；裁示中的每圈 `utility.OpenRemote()` 沒有加（:158～160 只有 CrdOfflineRetryNew／RemotePrepNew／RunCMD）。
- 補充（12-05）：當時提問只含 `CrdOfflineRetryNew`，裁示不含每圈 `OpenRemote()`。

## 2026-12-05 /game-fix --all：每圈 OpenRemote 已加
- 使用者裁示「加（建議）」。`EnterGame` launcher 迴圈在 `CrdOfflineRetryNew()` 後加 `utility.OpenRemote()`（分頁已開時只印 log）。快照 `D:\GameKnownGood\Nikke\2026-12-05_2134`，編譯通過。
- **未實跑**：看 12-06 早班 `StartNikkeLauncher` 之後有沒有 `OpenRemote already open`、有沒有照常 `StartGame`。
- 本 item 原本的「第一次 OpenRemote 回傳值沒接」未改。

## 2026-12-06 /game-log-review：每圈 OpenRemote 實跑結果
- 迴圈內有 `OpenRemote already open`（04:17:25、04:18:56、04:49:58），04:49 那次之後照常 `StartGame`：新增那行有跑到、沒有擋到流程。
- 分頁開著但畫面灰時它幫不上，另記 `todo-2026-12-06-entergame-gray-crd-idle-loop.md`。

## 2026-12-12 /game-fix --all 查證
12-05～12-12 log 沒有可判斷此分支是否出過問題的紀錄（OpenRemote already open 0 次）；只能確認沒有新的回報。
