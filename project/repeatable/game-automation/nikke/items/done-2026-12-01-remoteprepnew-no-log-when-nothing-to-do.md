# RemotePrepNew 沒事可做時不留 log，觀察期看不出它有沒有跑（2026-12-01，/game-log-review 發現）

## 事實
- `utility.RemotePrepNew()` 只在做事時寫 log（`Edge minimized`、`IME toggled to EN`、`search icon not found`）。12-01 19:32 晚班在 `RunCMD(launcher)` 前，log 沒有任何 `RemotePrepNew` 行（19:33:25 StartNikkeLauncher → 19:33:32 RunCMD）。
- 這代表：Edge 與輸入法正常（不需動作），或根本沒呼叫到，兩者在 log 上無法區分。
- 該函式的觀察期判準（STATE.md 0/5）要「log 沒有因 Edge／輸入法停在 EnterGame」，目前只能靠「沒有失敗」間接判斷。

## 不能說
- 不能說晚班有跑到 RemotePrepNew：log 沒證據。程式面接入點在 `Nikke.py EnterGame()` launcher 迴圈、RunCMD 之前（本 session 12-01 16:20 實跑過 EnterGame 路徑）。
- review 只記錄，不修改；要不要加一行「執行過、無需動作」的 log，走 `/game-fix`。

## 待處理
- 給修法時須附使用者原話或 SPEC 出處（規則 15）；候選：沒事可做時也寫一行 `RemotePrepNew ok`，目的只是讓觀察計數有確認事件。

## 2026-12-04 /game-fix
- `utility.RemotePrepNew()` 走到結尾一律多寫 `RemotePrepNew done`（有動作時前面仍有 Edge／IME 行）；觀察期以這行當確認事件。編譯通過，待實跑看到。

## 2026-12-04 晚班
- `RemotePrepNew done` 19:52:54、20:21:27（排程首次看到）。觀察期自 12-04 起算。

## 2026-12-11 /initiative 掃 log
- `RemotePrepNew done` 每日次數：12-04 15、12-05 9、12-06 7、12-07 4、12-08 11、12-09 14、12-10 11、12-11 40（早班迴圈，見 12-11 兩個 item）。觀察期 12-04 起 5 日已滿（12-08）。

觀察檢查：起算=2026-12-04 天數=5 事件=RemotePrepNew.done

## 2026-12-11 晉升收尾（/game-fix --all）
觀察期 5/5 已滿，已晉升：舊版移除（前線基地舊版兩支）、New 正名（函式名與 log 標籤去掉 New／FlowNew，事件改為去掉 New 後的名稱）、測試備註拿掉。最終版單跑 23:10–23:29（PVPSpecial battle 1/2、FrontlineBaseLevelUp finish、RemotePrep done、BalalinkLogin avatar not found、ExitAPP、鎖已放）。
