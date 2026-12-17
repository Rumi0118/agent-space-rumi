# todo — 10-04 晚上 `OpenRemote wait fail` ×3，使用者手動 Stop 後重新啟動 GF2

狀態：觀察中（1 筆；為什麼遠端連不上沒有證據）
發現日期：2026-10-06（`/game-log-review gf2` 補查 NAS 封存的 10-04 log）

## 事實

`GF2_2026-10-04_Log.txt`（NAS 封存）當天有 3 次 `GF2_Start`、2 次 `GF2_End`：06:39:09～07:36:38（早上，正常）、21:10:08（**沒有 End**）、21:26:23～22:24:42（有 End）。

| 時間 | 來源 | 事件 |
|---|---|---|
| 21:03:57～21:04:00 | scheduler | `GF2 evening reset: cleared done signal` |
| 21:08:57 | scheduler | `Triggered GF2 (PID=14684)`；21:10:08 `GF2_Start` |
| 21:10:26、21:13:15、21:16:02、21:18:51 | GF2 主 log | 四次 `OpenRemote ClickRemote`，其間 21:12:31、21:15:20、21:18:07 各一次 `OpenRemote wait fail`（約每 3 分鐘一圈，沒進到 `GF2_Start` 之後的任何一個遊戲步驟） |
| 21:19:05 | scheduler | `Scheduler paused`；21:19:09 `GameScheduler stopped`；21:19:34 `Stop-GameScripts: killed 2 process(es), semaphore cleared` |
| 21:26:03 | scheduler | `Scheduler resumed` |
| 21:26:23 | GF2 主 log | `GF2_Start`（再一次）；scheduler 沒有對應的 `Triggered GF2`，21:29:31 印 `WARNING: orphan lock + untracked java.exe. Use Stop button.`——表示這輪不是 scheduler 啟動的（人工啟動），之後 `GF2 skip: already running`（21:29:32 起）直到 22:24 |
| 22:24:42 | GF2 主 log | `GF2_End`；22:29:32 起 scheduler `GF2 skip: done today` |

`OpenRemote()`（`libs/utility.sikuli/utility.py:46-73`）：遠端桌面分頁沒開時點 Chrome 圖示、等分頁出現，等不到就印 `OpenRemote wait fail` 並 `return False`。

## 不是結論的部分

- 21:10～21:18 為什麼遠端分頁開不起來：沒有截圖、沒有其他 log。
- 手動 Stop／重新啟動是使用者做的（log 的 Stop 動作＋untracked java.exe），但原因 log 沒有寫。
- 跟 09-30 F11（`items/done-f11-0930-4hr-silent-hang.md`，09:53:27 `OpenRemote ClickRemote` 後靜默）同樣牽涉 `OpenRemote()`，**只是函式相同，沒有證據顯示同一個原因**，不合併。

## 下一步

不動程式。若再發生，優先查 `OpenRemote` 失敗時遠端桌面分頁／Windows 當下的畫面（`wait fail` 目前不會自動截圖）。

## 2026-10-07 中午輪再出現 1 筆（`/game-log-review gf2`）

- 先回原始碼確認標籤：`utility.sikuli/utility.py` `OpenRemote()`：`for attempt in range(10)`，每圈 `exists(Enter_chrome_BX303-1.png, 10)`，10 圈都沒找到才 `write_log('OpenRemote wait fail')` 並 `return False`；找到就跳出。
- 事實：12:51:07 `GF2_Start` → 12:51:23 `OpenRemote ClickRemote` → 12:51:25 `[wait] Found …Enter_chrome_icon-1.png` → **12:53:26 `OpenRemote wait fail`**（距 ClickRemote 約 2 分 3 秒）→ 12:53:27 `EnterGame_StartGF2Launcher` → 12:53:31 `EnterGame_StartGame` → 12:53:38 `[exist] Found 1722237985536.png`，之後整輪正常跑完（`GF2_End` 13:53:32）。**這次只出現 1 次，下一步就往下走**，與 10-04 晚上（連 3 次 wait fail、使用者手動 Stop）形態不同；為什麼這次一開始找不到、之後又過了，沒有證據（沒有 Detail 截圖）。
- 本機主 log 計數：10-06 0 筆、10-07 1 筆；NAS 10-02／10-03／10-05 各 0 筆、10-04 3 筆。仍是零星發生，無因果結論。
## 裁示結果（2026-11-11（/game-fix --all 階段 B））
使用者選「全部改成 done，並把舊證據封存到 OldData (Recommended)」：本 item 改名 done-、舊證據依規則 9 封存；再現則重新開案。
