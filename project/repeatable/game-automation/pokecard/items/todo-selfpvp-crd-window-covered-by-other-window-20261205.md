# TODO — 家中桌機遠端桌面視窗被其他視窗蓋住，self_pvp 看不到遊戲，空轉到 30 分鐘逾時（2026-12-05）

## 現況（純事實，log＋截圖）

- 2026-12-05 排程輪。16:24:47 `battle self start`。
- 16:25 起截圖拍到的是別的瀏覽器頁面，不是遠端桌面（例 `Detail\162526_battle_not_foun.png`、`171006_BackTitle_timeo.png`）。`17:12:31 BTbackpre` 時遠端桌面已回到畫面上。
- 16:54:54／55 兩帳號 `battle timeout -> STATUS_HOME`。
- 這段期間腳本沒有「看不到遠端桌面」的判斷，照 `battle` 狀態繼續找圖。
- 與同一輪 17:35 的錯誤框事件分開記（[todo-selfpvp-error-dialogs-not-clicked-in-battle-state-20261205.md](todo-selfpvp-error-dialogs-not-clicked-in-battle-state-20261205.md)）。

## 附帶事項

- 失敗截圖會拍整個螢幕，蓋在上面的視窗內容會一起存進 `Detail`（並同步到 R:）。清不清由使用者決定。
- 2026-12-05 使用者答 AskUserQuestion「含聊天截圖要不要刪」：「保留」。

## 裁示（2026-12-05）

- 使用者答 AskUserQuestion（遠端桌面被蓋住要怎麼處理）：「用 /initiative 處理，不要把問題丟給我處理」。

## 成因（2026-12-05 查 log＋截圖）

- 遠端桌面（CRD）是自己一個視窗、工作列有自己的圖示。蓋住後，`battle` 狀態沒有任何地方呼叫 `utility.OpenRemote()`，兩帳號空等到 30 分鐘 `battle timeout`（16:54），回首頁後再過約 15 分。
- 蓋住期間 `BackTitleGenericStep` 的點擊與 ESC 打在蓋住它的視窗上（17:00:40、17:01:16、17:04:10、17:04:47、17:07:40、17:08:14）。
- 腳本其實叫得回來：17:10:08 `BackTitle` 逾時 → `RunningCheck` → `OpenRemote ClickRemote` 點了工作列圖示，畫面回來。`OpenRemote` 接著找裝置清單入口（連線中的 session 沒有），約 2 分後 `OpenRemote wait fail`；那是另一個症狀，另記 [todo-openremote-wait-fail-on-live-session-20261205.md](todo-openremote-wait-fail-on-live-session-20261205.md)。

## 修法（依上面裁示，在前一步擋住）

- 新函式 `CrdFrontNew`：看不到遠端桌面視窗標題列按鈕（`utility.img("1753932378459-1.png")`）→ 點工作列圖示（`utility.img("Enter_chrome_icon-1.png")`）→ 確認標題列回來。`Game_run` 每圈開頭呼叫一次。
- 離線比對（本日截圖抽 128 張）：被蓋住期間 31/31 找不到標題列；正常 97/97 命中 0.84 (1764,11)。工作列圖示抽 16 張（蓋住 12、正常 4）最佳命中都是 1.00 (221,1061)。
- 影響：排程跑的時候家中桌機若正在用，遠端桌面會被叫回前面（現況是點擊與 ESC 打進使用者的視窗）。
- 實測：待畫面空出來單跑，看到「蓋住→叫回」才接進主流程。

## 單跑與接線（2026-12-06 02:14～02:15）

- 單跑（持鎖、不開遊戲、只開遠端桌面；`CrdFrontNew` 與接線的是同一段文字）：本來在前面 → True、不點擊；記事本最大化蓋住 → 叫回 True（log `back on screen=1`，截圖確認遠端桌面回到畫面）；最小化 → 叫回 True。跑完 `CloseRemote`、關記事本、放鎖。
- 已接入 `PokeCard.py`：新函式放在 `Game_run` 前，迴圈內 `CheckDayChanged()` 後呼叫；`COMPILE OK`，重複片段組數前後同為 15。
- 尚未在排程輪裡遇到真實的蓋住事件，**不能說已修復**。
- 已知範圍：每圈檢查一次；`friend_click` 這類長步驟（約 20 分）中途被蓋住，要等那一步結束才叫得回來。

## 2026-12-07 /game-log-review pokecard：`CrdFrontNew` 第一個排程輪樣本（18:02:41）
### 事實
- 18:02:36 `EnterGame Reboot.bat`（遠端機剛重開完）→ 18:02:41 `CrdFrontNew remote desktop not on screen -> click CRD icon`（`Detail\180241_CrdCovered.png`：本機桌面，前景是 Nox 少女前線視窗，工作列時間 6:02 PM 12/7）→ 18:02:43 工作列 CRD 圖示 Found 並點擊 → 18:02:48 `CrdFrontNew back on screen=0`（點後 3 秒內仍看不到標題列按鈕；log 的 `0` 是 False，**不是成功**）→ 18:03:15 `OpenRemote` 後標題列 Found。
- 同刻 GF（Nox，本機桌面）正在跑：`GirlsFrontline_Dec_07.txt` 17:50:36 `LivingRoomGo Start` → 18:01:36～18:02:46 `LivingRoom Click Good Fail` ×4 → 18:25:19 `ExitGame Start`、18:26:09 `ExitGameFail: capture is white, scriptExit`。排程器 log：17:39:25 `Triggered Ankulua (PID=6828)`，之後每 5 分鐘 `Ankulua skip: already running`（SikuliX 端在等鎖；Nox 裡的 Lua 腳本不需要鎖，仍在跑）。
### 不能說
- 不能說 Nox 視窗為什麼跑到 CRD 前面（誰叫出來、何時）：只有 18:02:41 一張截圖，前後沒有逐秒畫面。
- 不能說叫回有效：點圖示後約 3 秒內沒回來，剛好撞上遠端機重開後 CRD 重新連線，無法分辨是還沒連上還是點擊無效；18:03:15 找到標題列是 `OpenRemote` 之後。
- 「叫回後呼叫 `RemoteListReconnectNew`」這條路 0 次走到（`ok` 為 False）。
- 歸屬：Nox 視窗蓋住 CRD 的原因未建立，**不搬到 ankulua-gf**（規則 8 要有歸屬證據）；若之後證明是 GF 腳本／排程器行為再搬。
- 仍**不能說已修復**。確認事件要看到：被蓋住 → `back on screen=1`，且後續找圖恢復。

## 2026-12-15 /game-fix --all pokecard

- 12-09 23:14、12-10 23:57 各一次 `back on screen=0`，都在 `find_games TIMEOUT` → `Reboot.bat` 之後（遠端機重開中）。還沒有「被蓋住 → `=1`」的排程樣本，保留。
