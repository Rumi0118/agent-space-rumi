# RemoteReboot 04:04 實跑「RebootRemote step not confirmed」，遠端筆電可能沒重開（11-29）

建立：2026-11-29（`/game-log-review game-scheduler`）。狀態：未處理；只有事實記錄，review 不改程式，要修走 `/game-fix`。

## 事實（來源：`RemoteReboot_2026-11-29_Log.txt`、`game-scheduler_2026-11-29_Log.txt`）
- 04:04:37 `Daily 04:00 cleanup`、`Stop-GameScripts: killed 0 process(es)`、`Triggered RemoteReboot (PID=26312)`；04:04:57 RemoteReboot 建鎖、04:05:25 `OpenRemote Click-ASUS-BX303U`。
- 04:05:56 與 04:05:58 `[pic_click][wait] Failed`：`libs\utility.sikuli\1767841373487.png`、`1767841388816.png`。
- 04:05:59 `EnterGame RebootRemote step not confirmed: step4=None step5=None`。之後腳本仍走到 04:11:01 `RebootRemoteByChrome returned`、放鎖、`Script done`（約 6 分鐘）。
- 對照 11-28 13:28 單跑：log 只有 `EnterGame RebootRemote XXXX…`，沒有 not confirmed 行，13:35 同樣 returned／放鎖。
- 04:09:37 scheduler 見 `RemoteReboot running`，同輪仍觸發 Ankulua／Bahamut／Nikke（它們等鎖）；04:11:11 Bahamut 起跑，Bahamut 04:12:25 完成。後續 Nikke、GF2（05:04）、Ankulua 全日正常。

## 2026-11-29 /game-fix 查與修（狀態：已改、單跑通過；待 04:00 實排程驗證才可關閉）
- 原因（22:09 單跑重現並截圖 `…_RRNew_a0.png`，已清）：`OpenRemote` 點下清單後 CRD 還停在「ASUS-BX303U 連線中…」卡片，步驟 1~5 就開始點，後面的選單（Ctrl+Alt+Del 畫面、電源鈕、重新啟動）還沒出現，步驟 4、5 找不到圖。跟 04:05:32 那張「連線中…」截圖吻合。
- 修法：`utility.py` 新增 `RebootRemoteByChromeNew()`：步驟 1 圖等最多 60 秒，步驟 4、5 沒都確認就從頭重試，最多 3 輪（逾時重試不跳過，game-fix 規則 10）；舊 `RebootRemoteByChrome()` 保留。`RemoteReboot.py` 已改呼叫 New（規則 6：單跑成功後接進主流程）。
- 實跑：22:01 第一版單跑第一輪就印 `EnterGame RebootRemote XXXX…`；22:09 最終版（拿掉步驟截圖）第 0 輪重現失敗、第 1 輪重試成功，22:10:23 印 XXXX，22:15 放鎖。重試機制實際救回一次。
- 快照：`libs\archive\utility.py.known-good-before-RebootRemoteByChromeNew-1129`。dup-check：與舊函式重複 7 行，舊函式在晉升時移除即消除。
- 仍不能說：遠端筆電有沒有真的重開機（沒量開機時間）；04:00 排程環境下 New 是否通過。

## 2026-11-29 22:26 再單跑＋螢幕截圖量測（結果：仍不能說重開機成功）
- 使用者裁示（原話）：「遠端筆電有沒有真的重開機，我沒量開機時間，log 只證明三個點擊都成功」「要等明天 04:00 的實際排程通過，這個 item 才能關閉」「之後連續 5 個排程日都看到成功，再移除舊函式並正名」「你要真的有確定有確實重開機到才能給過／不要假 PASS」。
- 網路量測走不通：ASUS-BX303U（192.168.14.73）ping 與 135／445／3389／5985 全不通。
- 單跑 22:26:26–22:33:10：attempt 0 又失敗、attempt 1 步驟 4、5 通過，22:28:08 印 XXXX、22:33:10 放鎖。home 機每 20 秒螢幕截圖：22:28:09 CRD 停在 Ctrl+Alt+Del 畫面（沒看到重新啟動選單），之後 CloseRemote 關掉 CRD，截圖只剩 home 桌面。
- 結論：沒有任何畫面或時間證據顯示遠端真的重開（關掉 CRD 後看不到遠端）。**item 維持未通過。**
- 量測辦法（待做）：在 `sleep(300)` 之後重開 CRD 看遠端狀態——重開機成功＝遠端回到登入畫面（`1780297936792.png`）或桌面程式全被關閉／遠端開機時間（工作管理員「運作時間」）重新計時；結果要寫 log（印出量測值）並截圖留證。04:00 實排程同樣要看到該量測值才算過；之後連續 5 個排程日通過才做晉升收尾（規則 11）。

## 2026-11-29 22:50 使用者目視單跑（結果：目視看起來有，仍無量測）
- 22:50:47 起跑，第 0 輪就成功（無失敗行），22:51:48 印 XXXX，22:56:50 放鎖、Script done。
- 使用者目視：「該點的頁面都有跳到，看起來應該有」——是目視觀察、不是開機時間量測。**item 維持未通過**，仍待量測版＋04:00 實排程＋連續 5 個排程日。

## 不能說（修前）
- 不能說遠端筆電有沒有重開：log 只有「步驟未確認」，沒有重開後的證據（沒量遠端開機時間）。
- 不能說兩張圖失敗的原因（遠端畫面當時的狀態沒截圖）；11-28 白天那次沒出現同一行，兩次差別未查。
- 04:00 清理的「停 java＋放鎖＋觸發」部分已 live 看到（log＋標記檔 `game-scheduler_cleanup_2026-11-29.txt`）；重開機部分未證實。

## 2026-12-02 實排程證據（/game-fix --all 階段 A）
- 04:04:30 RemoteReboot 起跑，04:05:36 印 XXXX（第 0 輪就成功，沒有 step not confirmed），04:10:40 放鎖。log 沒有「重開後」量測，CRD 關掉後就結束。
- **第一次有遠端真的重開機的畫面證據**：`Detail\045402_RebootRemoteByC.png`（04:54）CRD 內是遠端 Windows 登入畫面（ASUS／登入鈕，與 `1780297936792.png` 外觀相符）；`043321_RebootRemoteByC.png`（04:33）CRD 顯示「無法連線」。→ 遠端的確重開過，但重開後停在登入畫面、不會自己進桌面。
- 後果：04:11:50 Nikke 取鎖，04:12:43 `OpenRemote ClickRemote`，04:14:43 `OpenRemote wait fail`（清單等不到 ASUS-BX303U，約 2 分鐘）。`Nikke.py:116` 呼叫 `utility.OpenRemote()` 不檢查回傳值，腳本照跑 `StartNikkeLauncher`，之後 RunCMD Fail／search icon not found 連續 137 次到 08:34，持鎖約 4h20m，GF2 延後約 3.5 小時。12-01 沒有此現象。
- 04:35:16 `OpenRemote Click-ASUS-BX303U` 之後 CRD 連上了，但登入畫面沒被點掉（OpenRemote 只在連上瞬間點一次，連線畫面還沒出來就點空）。
- 結論：RemoteReboot 修到「點擊成功」不夠，04:00 流程缺「重開後遠端回到桌面」的確認與復原。這同時是量測缺口（使用者要求：有證據才給過）。
- 歸屬：`Nikke.py` 不檢查 OpenRemote 回傳值屬 Nikke 專案，另記到 nikke items；本專案做 RemoteReboot 重開後確認。

## 2026-12-02 12:20 已做／待做（game-fix 步驟 0、規則 6、18）
- 快照：`libs\archive\utility.py.known-good-before-ConfirmRemoteBackNew-1202`。
- 新增 `utility.ConfirmRemoteBackNew()`（規則 6：另建新函式）：重開後反覆 OpenRemote → 看遠端工作列搜尋圖（`RemoteTaskbarSearch.png`）確認回到桌面 → 沒看到就截圖、遇登入畫面點登入、最多 10 輪；確認時寫 log `desktop confirmed attempt N` 並截圖 `_RemoteBack_ok`（量測證據）。**尚未接進 RemoteReboot.py、尚未實跑**。
- 當下 12:11 GF2 持鎖執行中，不能在白天單跑真重開機（會中斷當日排程，違反「測試不得影響每天排程」）。待辦：①鎖空閒時先單跑 ConfirmRemoteBackNew（不重開，驗證桌面偵測）；②晚間輪結束後（或隔日 04:00 實排程）以 RemoteReboot 接上該函式實跑，看到 `desktop confirmed` 與截圖才算量測證據；③接入後連續 5 個排程日。
- 不得說「已修復」：無任何實跑。

## 2026-12-02 更正（使用者 12-02 指正，推翻上面「第一次有遠端真的重開機的畫面證據」）
- 使用者原話：「他是重開機失敗／登入進去發現他沒有重開，跳出記事本未儲存的提示」。
- 04:54 截圖 `045402_RebootRemoteByC.png` 的登入畫面底部有完整工作列與執行中程式圖示 → 是被鎖定的原桌面，不是重開後的登入畫面。**遠端沒有重開機**：遠端上有記事本未儲存的視窗，擋住關機。
- 因此 04:05:36 的 XXXX（三個點擊成功）仍不等於重開機；12-01 04:05 的 XXXX 同理未證實。「01:12-02 Nikke 空轉」的原因要改成：重開失敗、遠端被鎖定，Nikke 沒看到桌面（OpenRemote 後 RunCMD 的搜尋圖點不到）。
- 我新增的 `utility.ConfirmRemoteBackNew()` 判斷有誤：鎖定畫面的工作列也有搜尋圖，會誤判「桌面已確認」＝假 PASS。**該函式作廢，不得接入**，待依下面方向重做。
- 待查／方向：重開機要能處理「應用程式擋關機」（記事本未儲存）；確認重開成功要用不會被鎖定畫面騙到的證據（遠端運作時間重新計時／開機後原先開著的程式全消失）。

## 2026-12-02 simply-check（全新唯讀子代理）與處理
- 答覆原文：`simply-1 | no | evidence: the target item line 54 (2026-12-02 「待查／方向」) against the user rulings quoted at item lines 20 and 50 and agent/AGENT.md:97; SPEC.md has no RemoteReboot or reboot-confirmation section | deviation: (1) 「要能處理『應用程式擋關機』」 is a new mechanism with no source. (2) 「開機後原先開著的程式全消失」 is unsourced and overlaps 「運作時間重新計時」. (3) 「最多 10 輪」等次數沒有出處；ConfirmRemoteBackNew 已作廢，應刪不是留。`
- 處理：①`utility.py` 的 `ConfirmRemoteBackNew` 已刪（連同 10 輪上限）；②刪掉「程式全消失」證據，保留使用者 11-29 點名的「運作時間重新計時」；③(1) 的出處補上：使用者 12-02 裁示原話「我偏好強制重新啟動」（AskUserQuestion 答覆：遠端未儲存的記事本內容寧可丟掉也要重開成功）。

## 2026-12-02 事故：我的鍵盤重開版把本機重開了
- 使用者原話：「確認一下 Game scheduler 裡面的重啟電腦／一律都是重啟遠端 CRD 的筆電／不是我們現在這台 claude desktop PC」。
- 證據：RemoteReboot log 13:22:19 `RebootRemoteForceNew shutdown /r /f issued`，之後無任何行；本機 System log 13:22:43 id=6006、13:23:54 id=6005；排程器 13:24:29 重新啟動、13:25:00 清孤兒鎖。
- 原因：Win 鍵被本機接走，指令打進本機開始功能表。我沒有先驗證按鍵送到哪裡就寫入 04:00 排程路徑並實跑。
- 處理（23:5x）：`RemoteReboot.py` 還原成快照（呼叫 `RebootRemoteByChromeNew`，比對 0 差異、測試碼移除）；`utility.py` 刪除 `RebootRemoteForceNew`。還原後未實跑。
- 未解：遠端遇未儲存程式仍可能擋住重開；「強制重新啟動」尚無安全做法。

## 2026-12-03 04:00 實排程檢查（10:01 只讀 log／截圖；使用者：「今早四點應該有跑過／你檢查一下」）
- 04:04:30 排程觸發；04:04:52 取鎖；04:05:29 印 XXXX（第 0 輪）；04:10:32 returned／放鎖。
- 重開前截圖 `040501_RRNew_a0.png`：遠端桌面沒有開著的程式，沒看到記事本未儲存視窗（12-02 的阻擋物當下不在）。
- 之後流程正常：04:13:11 連上 ASUS-BX303U、04:13:29 RunCMD 成功、04:14:31 進 Nikke；當日 Nikke／GF2 的 `RunCMD Fail|OpenRemote wait fail|search icon not found` 共 0 次（12-02 Nikke 275 次）。
- 不能說遠端真的重開：04:05:29 之後到 04:13 沒有任何遠端畫面或開機時間量測。`043014_1734405466597.p.png` 的遠端工作列跟重開前分不出差別。

## 2026-12-03 23:0x 開機紀錄 bat 已安裝（驗證方法）
- 10:13 第一次安裝失敗（遠端沒存 NAS 帳密，跳認證視窗；腳本仍寫 done，done 只代表跑到結尾）。使用者掛好 R: 後 23:00 重裝成功，截圖 `Detail\230138_BootLogInstall.png`。
- 基準行：`23:01:13 pc=ASUS-BX303U boot=20261203201545`。遠端最後開機 12-03 20:15:45（是哪個動作造成未查）。
- 下一步：下次 04:00 清理後看 `RemoteBoot_BX303.log` 有沒有 `boot=` 約 04:0x 的新行。運作細節見 `agent/AGENT.md`「遠端開機紀錄」。
## 2026-12-03 simply-check（開機紀錄 bat）
- `simply-1 | no`：遠端另存歷史檔、install.bat、AGENT「帳密不由 agent 輸入」三處沒有出處。同日刪除三處；重裝實跑結果見下一段。

## 2026-12-03 23:27 最後版本實跑
- 修正後的 `bootlog.bat`（只附加一行到 R:）已在遠端重裝並執行：R: 紀錄檔新增 `23:27:11 pc=ASUS-BX303U boot=20261203201545`；截圖 `Detail\232734_BootLogInstall.png` 無錯誤視窗。遠端舊的 `%USERPROFILE%` 歷史檔有下 del 指令（結果沒有單獨確認）。
- 尚未驗證：開機時自動寫入；04:00 重開後看有沒有 `boot=` 約 04:0x 的新行。
- 23:29 同步檢查：D:、R: 的紀錄檔都有 23:01、23:27 兩行。


## 2026-12-04 開機紀錄自動寫入
- 00:15:27 遠端自行寫出 `boot=20261204001433`（當時沒跑安裝腳本）。
- 00:14:15 Nikke log `EnterGame RebootRemote XXXX`，18 秒後遠端開機：CRD 點擊重開首次有量測證據（Nikke 觸發，非 04:00 流程）。
- 使用者裁示（強制重開）：「遠端開自動結束 (建議)」→ AutoEndTasks=1 + 開著未存記事本實際重開一次驗證。

## 2026-12-04 01:35 驗證結果：未通過
- `AutoEndTasks=1` 已寫入遠端並讀回。
- 00:57、01:11 兩次開著未存記事本重開，`boot=` 維持 `20261204001433`；01:30 截圖 `013053_AECsecond.png` 是「要儲存對 未命名 的變更嗎」（測試截圖已於收尾清掉）。第二次原本要先做乾淨重開，但記事本沒關掉（腳本誤記 `notepad dismissed`），所以實際仍是帶記事本重開。
- 尚未測過：重新登入後（乾淨重開一次）設定是否生效。
- 01:33 遠端記事本已關閉（截圖確認桌面乾淨），遠端登入中。
- 04:00 後查 `RemoteBoot_BX303.log` 有沒有約 04:0x 的新 `boot=`。

## 2026-12-04 01:56 強制重開通過（取代上段「未通過」）
- 使用者裁示「現在驗」。乾淨重開 → `boot=20261204014002`；開未存記事本（畫面確認）→ 01:48:46 按重開 → `boot=20261204014909`；登入後桌面無記事本（畫面確認）。
- 結論：遠端 `AutoEndTasks=1` 有效，需寫入後重新登入一次。
- 本項剩下：04:00 實排程連續 5 日，每日看有沒有約 04:0x 的 `boot=`（12-04 起算，尚 0 日）。

## 04:00 排程驗收累計
- 12-04：1/5。排程 log `[04:03:36] Triggered RemoteReboot (PID=9260)`；開機紀錄 `boot=20261204040514`。
- 12-05～12-14（2026-12-14 查 `RemoteBoot_BX303.log`）：每天 04:05–04:06 都有新的 `boot=`，累計連續 11 天，5 天門檻已達。
- 剩下：晉升收尾（game-fix 規則 11：移除舊 `RebootRemoteByChrome()`、`New` 正名）尚未做。
