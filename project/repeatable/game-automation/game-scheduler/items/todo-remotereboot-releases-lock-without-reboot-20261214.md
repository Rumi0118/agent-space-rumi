# todo — RemoteReboot 沒有重開成功也照樣放鎖

建立：2026-12-14（使用者：「把風險都記錄下來／看需要記錄成 item 處理還是原本的 item 排除」）。狀態：未處理；只做記錄。

## 事實（原始碼，2026-12-14 讀 `Sikulix-new\RemoteReboot.sikuli\RemoteReboot.py`、`libs\utility.sikuli\utility.py`）
- `utility.OpenRemote()` 回傳失敗時，只寫 `OpenRemote failed, reboot not issued.`，接著 `finally` 放鎖。
- `utility.RebootRemoteByChromeNew()` 3 輪都沒確認時回傳 `False`；`RemoteReboot.py` 不看回傳值，仍寫 `RebootRemoteByChrome returned.`、放鎖。

## 影響
- 04:00 清理與持鎖超時接手共用這支腳本。沒重開就放鎖，排隊腳本會在沒回復的遠端上跑。
- 持鎖超時那次，被停掉的遊戲也沒有回復遠端（沒有 `ExitAPP`），與 game-fix 規則 8(c)、10（逾時只能重試、不能跳過）及使用者 2026-12-14「強制重開機把狀態回復」不符。

## 目前有沒有發生
- `RemoteBoot_BX303.log`：12-04 到 12-14 每天 04:05–04:06 都有新的 `boot=`，04:00 流程連續 11 天重開成功。
- 持鎖超時情境尚未發生過；那種情境下遠端已經異常，`OpenRemote` 能不能成功沒有資料。

## 建議方向（未實作）
- 確認重開步驟成功才放鎖；沒成功就在腳本內重試（game-fix 規則 10）。

## 2026-12-17 log review 補充（只記錄）
- 12-17 04:00 清理：`[04:00:17] Triggered RemoteReboot (PID=11660)`；`RemoteReboot_2026-12-17_Log.txt` 04:00:35 開始、04:01:15 `EnterGame RebootRemote`、04:06:17 `RebootRemoteByChrome returned.`、放鎖。但 `RemoteBoot_BX303.log` 12-17 只有 07:10、14:30、16:48 的 `boot=`，**04:0x 沒有新的 `boot=`**。
- 這是 12-04 起連續 11 天（到 12-15 04:04）每天 04:05 有 boot 之後的第一次沒有。12-16 04:00 排程暫停整夜（無清理），不算缺。
- 上面「目前有沒有發生」的「沒有」已不成立：沒重開成功就放鎖這件事 12-17 發生過一次，症狀與本項「事實」一致；原因（OpenRemote 失敗或 3 輪沒確認）log 沒寫，未確認。
- 04:05 排程隨即觸發 Nikke／GF2／Bahamut／Ankulua，在沒回復的遠端上跑；Nikke 04:05→06:45、GF2 →08:10 結束（完成與否未查）。

## 2026-12-17 更正與補查（/project-run 挑此項，只讀）
- 更正上段：12-17 RemoteReboot log 04:01:15 有 `EnterGame RebootRemote XXXX`，依 `RebootRemoteByChromeNew()` 該行只在第 4、5 步都確認後才印，所以「按重開」已確認，**不是**第 3 輪都沒確認；原症狀「沒重開也放鎖」在這天沒有直接證據。
- 事實：`RemoteBoot_BX303.log` 是遠端每次使用者登入寫一行（見 AGENT.md 148 行）。12-17 04:0x 沒有新行，下一行是 07:10 `boot=20261217070912`；04:09:52 起 Nikke 連上遠端（`OpenRemote Click-ASUS-BX303U` 04:11:01）也沒新增行。
- 未知：04:0x 遠端是否真的重開（卡在提示、或重開後沒自動登入），或 07:09 的開機是誰觸發。04:00 前後的畫面截圖（`*_RRNew_a0`）尚未找到。
- 下一步（需要證據才動）：找 04:00 截圖與遠端事件記錄；沒有證據前不改 RemoteReboot.py／utility。
- 截圖補查：`Detail\040048_RRNew_a0.png`（04:00:48，重開前）顯示遠端桌面仍開著兩個 PokeCard 模擬器視窗，時鐘 04:00；重開後沒有遠端畫面的截圖（04:07 的 Bahamut 截圖是本機）。重開是否發生仍無證據；要判斷只能等下一個 04:00 看 `boot=` 是否出現，或下次 04:00 前後另取遠端畫面。
