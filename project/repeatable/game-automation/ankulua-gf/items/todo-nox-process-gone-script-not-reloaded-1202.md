# 12-02 Nox 行程消失後，GF 腳本約 10 小時沒有重新載入

**狀態**：待辦（open）
**發現日期**：2026-12-02（第28輪 log review，只查記錄、未改程式碼）

## 事實
- `Detail\GirlsFrontline_Dec_02.txt` 在 13:21:55（`GFMissionRemainCheck` 迴圈中）後無新行，下一行是 23:41:56 `Script Load`。
- `Ankulua_2026-12-02_Log`：13:25:25 `Nox.exe process not found, restarting Nox.`，13:26:07 `Started Nox.`，13:29:24 `Close explorer not found`。
- 排程器：13:25:00 觸發 Ankulua PID=9460，13:29:30 仍 running。

## 不能說
- Nox 為何消失、13:29 後 `restartNox_inner` 是否點到 Ankulua 啟動鈕、期間排程器各次執行情形，本輪未查。
- 23:41:56 的 `Script Load` 由誰觸發未知。

## 2026-12-05 再現（第32輪 review，唯讀）
- 起因這次已知：PC 09:37 電源關閉／睡眠（System log 1074、42），10:54:43 恢復。GF 主 log 09:37 之後停寫。
- 10:55:16 `Ankulua.py`：`Nox.exe process not found, restarting Nox`；10:59:08 `pic_click Failed 1737126850565.png`；10:59:32 結束。
- 10:59 截圖 `runtime/evidence/2026-12-05-nox-restart-script-not-loaded/105908_nox_wallpaper_only.png`：Nox 視窗只有 Android 桌布與時鐘，沒有任何 app 圖示、沒有 AnkuLua 面板。
- 10:59 之後的外層 log 沒有任何 `Clicking Ankulua start button`／`Desktop ankulua icon found`；下一次 GF `Script Load` 是 14:08:54（誰觸發未知）。約 3h13m 沒有 GF 腳本。
- `Ankulua.py` 找不到圖示也找不到開始鈕時沒有任何分支，直接 `Script done`（讀碼）。推論：這是每 5 分鐘都「成功結束」卻沒拉起腳本的原因；Nox 桌面為何沒有圖示：未查。

## 時間巧合（不是因果結論）
- System log disk id7「`\Device\Harddisk1\DR1` 有損壞區塊」：60 天內只有 12-02 13:26:35／39／44（Nox 13:26:07 啟動後）與 12-05 10:56:26（Nox 10:55:57 啟動後），正好是本 item 兩次「重啟 Nox 後腳本沒載入」。
- Harddisk1＝TOSHIBA MK1652GSX＝D:；Nox 虛擬磁碟 `D:\Program Files\Nox\bin\BignoxVMS\nox\nox-disk2.vmdk`（約 74 GB）在 D:。壞區塊是否落在這個檔案：未查。`Get-PhysicalDisk` 回報 Healthy。

## 構想（未實作）
- `Ankulua.py`：圖示與開始鈕都找不到時，重啟 Nox 後重試，不直接 `Script done`（依據 game-fix 規則 10「逾時＝復原後再試」）。與腳本正在執行時的畫面如何區分要先確認（執行中本來也沒有開始鈕）。改 SikuliX 端也要使用者許可。

## 外層 Ankulua.py 復原（2026-12-05 接進主流程；觀察期起算 12-05）
- 函式 `runNoxAdbNew`／`noxScreencapOkNew`／`startAnkuluaIfGoneNew`（`Ankulua.sikuli/Ankulua.py`）。Nox 行程在時：adb 截圖 0 byte → `restartNox_inner()`；否則 AnkuLua 行程不在（`ps` 有 system_server 但沒有 `com.appautomatic.ankulua.pro2`）→ `am start`。
- 實測：正常狀態連 3 次無誤判；停掉 AnkuLua 後跑正式 `Ankulua.bat`：22:07:01 偵測 → 22:07:10 Script Load → 22:07:19 Script Start。`restartNox_inner()` 單跑 22:01:44～22:06:17，22:06:24 腳本重新載入。
- 沒實跑到：「0 byte」分支本身（無法人為製造）。下次發生看外層 log `adb screencap returned 0 byte`。
- 改前版本：`D:\GameKnownGood\Ankulua-outer\2026-12-05_pre-recover\Ankulua.py`。
- 觀察期（game-fix 規則 11）：連續 5 個排程日無誤觸發、遇到症狀時有復原，才改名拿掉 New。

## 2026-12-08 收尾：復原路徑在正式環境成功一次
- 外層 log：04:10:45 `Nox.exe process not found, restarting Nox` → 04:11:25 `Started Nox` → 04:14:49 點 Ankulua 圖示 → 04:15:14 GF `Script Load`。
