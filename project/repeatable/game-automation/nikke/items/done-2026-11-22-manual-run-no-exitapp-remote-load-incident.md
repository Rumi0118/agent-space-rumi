# 2026-11-22 手動單跑 Nikke 未收尾（無 ExitAPP）佔用遠端機，波及後續腳本

> 類型：重大作業失誤（session 自己造成）。嚴重性：高——遠端機上 Nikke 殘留會吃 CPU／記憶體並蓋住畫面，拖累其後所有腳本。
> 來源：`/game-fix --all NIKKE` 階段 C，RecycleRoomNew 驗證。使用者 2026-11-22 要求做成 item，之後想怎麼改進。

## 事實（log／截圖證據）
1. 2026-11-21 23:06:10，我用 PowerShell `Start-Process` 手動啟動 `runsikulix -r ..\Nikke.sikuli`（目的：只測 `FrontlineBaseRecycleRoomNew`）。當時 PokeCard 排程剛在 23:05:07 放鎖，我的單跑 23:06:10 取鎖。
2. 測試開關（`#TMP`）在啟動後約 30 秒被我還原。JVM 是延遲讀 `Nikke.py`，所以讀到的是還原後的檔，單跑變成**完整每日主流程**，不是只跑 RecycleRoom。
3. 這輪 23:06:10～00:12:57 佔用遠端機約 66 分鐘。期間 `23:09:09 EnterGame RebootRemote step not confirmed`、`23:17:29 EnterGame RebootRemote`、`23:23:16 ExitAPP_Fail`、`23:23:23 EnterGame RebootRemote Fail`（0AutoLog\Nikke_2026-11-21_Log.txt 66–74 行）。
4. 結尾：最後一行 `00:12:50 TribeTower_Enter: 1`，`00:12:57 RemoteRun_lock.txt deleted`。其後的 GetDailyMission～InfinitePass、`ExitAPP()`（Nikke.py:2144）、`Nikke_End` **都沒有 log**。中斷原因不明，log 無 `Exception Error`，排程器 log 無終止記錄。
5. 結果：遠端機工作列留下 2 個執行中的 NIKKE 圖示（PokeCard session 以 00:16:13、00:18:10 的 Detail 截圖比對確認，視窗被 MuMu 蓋住）。
6. 00:13:45 PokeCard（另一 session 手動單跑）取鎖開跑。到 00:21:28 沒有 Fail／Exception／Reboot，但 `EnterGame OPEN` 花 413s（同日前面 133～261s）——**偏慢，不能歸因於 Nikke 殘留**。
7. 排程器自 23:13 起每 5 分鐘 `WARNING: orphan lock + untracked java.exe`（手動啟動的 java 不在其追蹤）；00:13:49 `Tick skipped (paused)`。
8. 我當時回答使用者「兩者沒同時跑、是接力」，**只看了鎖時間戳，沒有查結尾有無 ExitAPP**；使用者追問後才發現。後續又以「PokeCard 持鎖、不能動遠端機」為由暫不處理，被使用者否定。

## 根因（流程層面，事實推論）
- A. 測試啟動走「手動單跑完整腳本」，沒有保證「結尾一定 ExitAPP＋釋放」的機制（game-fix 步驟 4 要求測試結尾 `ExitAPP()` 並釋放鎖，我沒做到）。
- B. 還原測試開關的時機沒有以「log 已出現 `Start`」為條件（本 item 之前只寫在 session 摘要，未入文件）。
- C. 啟動前沒有檢查排程時段與其他 session 的單跑（PokeCard 當晚是接力，不是我獨占）。
- D. 回報時只用「鎖有沒有重疊」判斷，沒有把「遊戲殘留／遠端機負載」當成判準。

## 不能說
- 不能說 Nikke 殘留造成 PokeCard 的 413s（缺證據）。
- 不能說中斷原因（`TribeTower` 後 7 秒停止）是什麼。
- 不能說遠端機當下 Nikke 一定還在跑（只有圖示證據，無視窗標題）。

## 待處理（本輪）
- [ ] 補收尾：確認並關閉遠端機上殘留的 Nikke（只含 `ExitAPP()` 的單跑，取鎖→關→釋放）；結果追加到本 item。
- [ ] 查 00:12:50 後中斷的原因。
- [ ] 重做 RecycleRoomNew 驗證前，先決定下方改進方案。

## 待裁示（改進方向，由使用者決定）
1. 禁止手動單跑完整 `Nikke.py` 做功能測試；改用「單功能測試入口」，進入點寫死 `try/finally`：結尾必走 `ExitAPP()`＋釋放鎖。
2. 測試切換改成「啟動器」自動處理：不再手動還原 `#TMP`，由測試入口本身指定要跑的函式，不改正式檔。
3. 啟動前檢查清單寫進 game-fix SOP：鎖不在、無 `java -r`、不在排程時段、其他 session 不在單跑。
4. 結束檢查：每次單跑後，log 必須有 `ExitAPP_Start` 無 `Fail`，且 `Nikke_End`／測試結束標記存在，否則視為未收尾、立刻處理。
5. 回報「有沒有衝突」時，判準增加「遠端機上有無遊戲殘留」。

## 回指
- game-fix 規則 8（收尾清理）、步驟 4／7；memory `feedback_killing_java_leaves_orphan_lock`（同類殘局）。

## 2026-11-22 09:23 補收尾：ExitAPP-only 殘留檢查
- 做法：`NikkeExitOnlyTest`（取鎖→OpenRemote→找 Nikke 工作列圖示→有則關→截圖→放鎖），09:23:31～09:24:06。
- 結果：`closed 0, icon left=False`，exit 0，鎖已放。截圖 `092403_ExitOnlyTestEnd.png` 已封存 OldData `game-fix\nikke\2026-11-22\test_screenshots\`。
- 不能說：這是 11-22 09:23 的狀態；其間排程 05:49 run 與本輪單跑都有 ExitAPP，**不能回推 11-21 23:06～00:12 殘留當時的程度**，也不能說殘留是被哪一次關掉的。
- 「待處理（本輪）」第一項（補收尾）完成；第二項（00:12:50 後中斷成因）、第三項（改進方案 1–5）仍未處理，待裁示不變。

## 2026-12-04 /game-fix --all nikke 現況
本輪多次單跑都以 `ExitAPP()` 收尾後放鎖。00:12:50 那次的成因沒有新證據；改善選項併入收尾提問。

## 2026-12-04 結案
- 使用者裁示：「結案，不加新機制（建議）」。
- 00:12:50 之後中斷的成因：未查明。
