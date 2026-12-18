# TODO — account2 被「MuMu商店」分頁蓋住，`Close MUMUADV` 點 1149 次畫面沒變、`EnterGame()` 一直沒被呼叫，卡約 3 小時 20 分（2026-10-08 發現，純記錄，未修）

使用者 17:55 前後反映「卡好幾個小時了吧」，並自行停掉重跑（新 run 17:56:27 起）。本項記錄舊 run（14:27:03 啟動）的事實。

## 時間線（主 log／detail log，已核對）

```
14:27:05–14:27:19  OpenRemote；14:27:55 launching account1、14:29:58 launching account2
14:32:36           EnterGame OPEN 284s
14:32:36–14:42:41  account2 一直 home；account1 約 14:39 起在私人房 battle_self_ready，account2 「not ready」
14:42:41           find_games TIMEOUT: expected 2 but got 1 → BackTitle WhileForceBreak_Reboot #1
14:42:44           RunCMD cmd: C:\Tools\Reboot.bat；14:48:09~14:48:32 "EnterGame Reboot.bat XXX"
14:48:20 起        每輪（約 7 秒）account2 run → "Close MUMUADV"（共 1150 行，14:48:20→17:55:10，每小時 99／364／366／321）
之後每 ~20 分鐘    account2 home timeout -> recover → WhileForceBreak_Reboot #2…#10（15:02:41、15:22:44、15:42:51、16:02:52、16:22:57、16:42:59、17:03:00、17:23:03、17:43:05）→ RunCMD Reboot.bat
17:55:22           Failed: P(1785172034659.png)（整段 stall 中唯一一次 Failed）
~17:55             使用者停掉；17:56:27 新 run 起
```

- `RunCMD Fail` 本日 0 行；14:32:36 之後主 log 沒有任何 `EnterGame launching／OPEN／retry`、`OpenRemote` 行。
- account2 的「Close MUMUADV」那一行出現時，account1 同輪是 `battle self ready`、account2 `not ready`，雙方都沒前進，直到使用者停掉。

## 畫面證據（已開檔）

| 檔案 | 時間 | 畫面 |
|---|---|---|
| `144214_BackTitle_timeo.png`（含 `144241_RebootRemote.png` 同型） | 14:42 | 左窗 account1＝私人房（密碼已設、「對戰！」亮）；**右窗 account2 被放大的「MuMu商店」分頁蓋住**（航海王：新世界頁；分頁列 Android Device｜Pokémon｜MuMu商店） |
| `162256_BackTitle_timeo.png`／`162257_RebootRemote.png` | 16:22 | 同上，右窗仍是同一商店頁 |
| `174304_BackTitle_timeo.png` | 17:43 | 同上，商店頁沒變（遠端時鐘 02:42→04:22→05:43，確認不是凍結的舊圖） |
| `175522_P(1785172034659.png` | 17:55:22 | 右窗**商店分頁已不在**，account2 在遊戲標題畫面（「點擊畫面開始遊戲」）上方跳出 MuMu 對話框「拖出標籤需要先開啟『應用程式保護活動』，是否開啟？」（開啟／暫不開啟）；分頁列剩 Android Device｜Pokémon 外加一個灰掉的 M… |

3 個 `*_BackTitle_timeo`／`RebootRemote` 截圖都是在 `Reboot.bat` 送出**之前**拍的，所以沒有任何一張是「某次 `Reboot.bat` 之後」的畫面。

## 程式碼對照（只讀，`PokeCard.py:330-342`）

`BackTitle(acc)` 在 `acc["region"]` 為 None 且非 force 時：先 `pic_click(Pattern("1785172034659.png").targetOffset(67,0), method="wait", delay=5)`；點到 → 寫 `Close MUMUADV` → `return False`；**點不到才**走 `EnterGame()`。每次 `RebootRemote` 前會 `acc["region"] = None`（:360）。

`1785172034659.png` 樣板（已開檔）＝「MuMu商店 ✕」分頁標籤（`similar 0.7`、offset +67,0＝標籤右側）。

對照 log：14:42:41 第 1 次 `RebootRemote` 之後 region 為 None，每輪樣板都 Found（detail log `Found: P(1785172034659.png) S:0.7 T:67,0` 共 1149 行，1 行 Failed），每輪都走 `Close MUMUADV` 並 return；`EnterGame()` 沒被呼叫（14:32:36 後無任何 EnterGame 行）。三個時間點畫面顯示商店分頁沒被關掉。因此事實上是：**樣板每輪都匹配、點擊每輪都送出，但畫面沒有變化，而因為「點到＝return」這個分支，流程沒有機會走到 `EnterGame()`／重啟視窗**。

## 尚不知道（不下結論）

- 為何 1149 次點擊（offset +67,0）都沒關掉商店分頁：點到的位置不是 ✕、點了沒反應、還是點擊被別的元件吃掉——沒有「點擊前後」的畫面。
- 14:42–17:43 的 10 次 `Reboot.bat` 到底有沒有作用：log 只有 `RunCMD cmd: C:\Tools\Reboot.bat` 與 5 分鐘後的 `EnterGame Reboot.bat XXX`，沒有 `OpenRemote`／`CloseRemote`／`find_games` 後續；遠端桌面畫面在 17:43 仍是同一個商店頁，所以**至少沒有在 17:43 之前觀察到整機重開的跡象**（`Reboot.bat` 內容未讀，不下結論）。
- 17:55:22 為何商店分頁消失、出現「拖出標籤需要先開啟應用程式保護活動」對話框：可能與使用者介入停止當下的操作有關，**沒有證據**，不歸因。
- MuMu 為何自己開商店分頁（既有 item 的待查 1，仍未知）。
- 本項與 `todo-backtitle-home-unify-restart-window-then-reboot.md`（home 階梯）的關係：本次 `home timeout -> recover` 10 次都落到 `WhileForceBreak_Reboot`，`BackTitle recover: close window` 一次都沒出現（`ExitAPP(strict)` 錨點對商店蓋窗不匹配，見既有 item 10-04 處置段）；不合併。

## 與既有 item 的關係（只並列事實，不合併；方法論 5）

- [todo-mumu-store-window-covers-account2-startup-reboot.md](todo-mumu-store-window-covers-account2-startup-reboot.md)：同為「MuMu商店分頁蓋住 account2」。差別：舊樣本都是 15 分鐘 `RebootRemote` 一次就恢復（`find_games` 找到 1 窗→整機重開→重啟兩個 MuMu）；本次**第 1 次重開機後沒有恢復**，之後轉入 `Close MUMUADV` 空轉 3 小時。該 item 的待查 3（`1785172034659.png` 能否關掉這個視窗）在本次有一組觀察：樣板 Found 1149 次、畫面三個時間點未變——這是「點了沒關」的事實，不是原因。
- [todo-account2-stuck-on-profile-page-home-loop.md](todo-account2-stuck-on-profile-page-home-loop.md)：account2 卡 home 的另一種畫面，未逐項比對。

## 待裁示

純記錄，未改程式。選項（未擇定，且屬行為變更，需使用者裁示並先過 `sikulix-maintain-checklist.md`）：(a) 「點到＝return」分支加上限／確認點擊後畫面有變，否則落回 `EnterGame()`；(b) 找出為何 +67,0 的點擊沒關掉分頁（先抓點擊前後畫面，方法論 3 先分精準度／流程）；(c) 維持現狀。

## 新 run 觀察（17:56:27 起，唯讀）

17:56:36 account2 `home` + `BackTitle ad found`；17:57:24／17:57:55 account2 `enter`、17:57:39 account1 `enter`、`unknown stage`，到 17:58 為止沒有 `Close MUMUADV`。只記事實，尚無結論。

## 裁示結果(2026-11-10,/game-fix --all pokecard)
- 盤點事實:Close MUMUADV 最後一次 10-08(1150 筆),距今 33 天。
- 使用者選「只封存純證據檔 (Recommended)」→ 症狀型舊項目標為「觀察中、本輪不處理」,檔案留原地;待裁示標為已裁示。若症狀再出現,從本項續記。


## 2026-11-19 根因線索（game-fix，離線比對，未 live 驗證）
- 事實：`144214_BackTitle_timeo.png`（10-08 14:42，已開檔）商店分頁 ✕ 在 x=1340、y≈68；`1785172034659.png`＋`targetOffset(67,0)` 的落點在 x=1359（SikuliX `Finder` 對該截圖比對：樣板 rect 左上 (1214,54)、score 0.799、落點 (1359,67)），落在分頁右緣空白處。10 張歷史商店截圖上落點都偏右約 19 px。這與「Found 1149 次、畫面不變」一致。
- 不能說：這就是 10-08 唯一原因（沒有當時點擊前後畫面）。
- 已做：`BackTitle` 關分頁迴圈改用新樣板 `1794220000003.png`（見 todo-mumu-store-window-covers-account2-startup-reboot.md 2026-11-19 節）；本項所指的 `region` 為 None 分支（`PokeCard.py:386`）尚未改，待裁示（同上檔）。本項維持「觀察中」。

## 2026-12-15 /game-fix --all：現況
- egion 為 None 分支已在用新樣板 `1794220000003.png`（`PokeCard.py` 2026-11-19 註解處），上一節「尚未改」是舊寫法。
- 11-19 起 26 份 PokeCard log（本機＋NAS）`Close MUMUADV` 0 行。
- `region` 有值時的逾時路徑（`handle_home` `force=timed_out`）不受此分支影響。無待改項。
