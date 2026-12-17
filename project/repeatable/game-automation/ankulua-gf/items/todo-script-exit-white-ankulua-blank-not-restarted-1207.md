# GF 腳本 12-07 06:24 因白屏 scriptExit 結束後，外層 5 分鐘一輪卻未重新啟動（停滯 3.7 小時以上）

**來源**：2026-12-07 `/game-log-review GF`（唯讀，未動程式、未跑腳本）。

## 證據
- `0AutoLog\GirlsFrontline_Dec_07.txt` 最新一行：06:24:01 `ExitGameFail: capture is white, scriptExit`（前面 05:12~06:21 約每 9 分鐘一輪 `GFTitleGFExitGame` 白屏重開，共 10 輪左右）。之後到 10:05 無任何 GF log。
- 10:05 adb 狀態：`127.0.0.1:62001` device、adb screencap 回傳正常（14474 byte）；畫面是 AnkuLua Pro2 的**空白白底介面**（只有標題列「AnkuLua Pro2」，沒有腳本清單／開始按鈕）；`mCurrentFocus=null`；遊戲 `tw.txwy.and.snqx` 不在行程清單。截圖：scratchpad `rv1.png`。
- 外層 `Ankulua_2026-12-07_Log.txt` 與 `game-scheduler_2026-12-07_Log.txt`：scheduler 每 5 分鐘 `Triggered Ankulua`，外層每次只留下 `Script start` → `Script done`（約 11~20 秒），今日沒有任何 `Clicking Ankulua start button`、`restarting Nox`、`Started` 之類的行。
- `Ankulua.py:167-193`（唯讀）：點開始鈕的前提是 `exists("1697446584877.png")` 找得到開始鈕；介面空白時找不到，整輪就什麼都不做。**這是讀碼推論，尚未 live 驗證。**

## 與既有 item 的關係
- 屬同一類「白屏」問題（見 `todo-nox-white-screen-exitgamefail-since-1003-1855.md`），但這次是**外層復原（12-05 接上、觀察中）沒有接住「AnkuLua 介面空白」這種狀態**；獨立記錄，不併入因果理論。

## 待 /game-fix 處理
- 確認 AnkuLua 介面空白的成因與可辨識特徵，再決定外層怎麼復原（復原後重試，不得跳過，規則 10）。

## 12-07 10:05~10:12 處理紀錄（/game-fix --all GF）
- 10:07 以 `am force-stop` + `am start -n ...MainActivity` 復原 AnkuLua（介面恢復為「將執行腳本 Auto1.lua」清單）；10:08:19 腳本自動起跑，10:12 已到 GFTitle Round 10（登入中）。**正式流程已恢復；根因修法尚未做。**
- 副作用：重啟被 AnkuLua 拾取了昨晚 21:54 遺留的 `TestRun.lua`（`TestGuard` 於 10:07:20 執行一次 `TEST white=true...`、10:08:02 `TEST forced-fail`），只多一次重開遊戲。`TestRun_taken.lua` 已從現役資料夾清除（備份 scratchpad `TestRun_taken_1207.lua`）。教訓：測試完要立即確認 `TestRun.lua` 不殘留（流程步驟 8/9）。
- 運行中基準：腳本跑著時 `dumpsys activity services com.appautomatic.ankulua.pro2` 有前景服務 `OverlayShowingService`、`mCurrentFocus` 為遊戲 `UnityPlayerActivity`。停滯當下的對照狀態沒抓到（我先 force-stop 才發現）；**判斷條件需要下次停滯的實測或另行重現後才能定**，不憑推測寫。

## 12-07 10:14~11:35 重現嘗試（Stop 檔）— 未取得證據

- 做法：建立 `0AutoLog\Keep\GirlsFrontlineStop.txt`（使用者原有停止機制），adb 輪詢 `OverlayShowingService` 數／ankulua 行程數／focus（`watch_exit.sh`）。
- 結果：80 分鐘內停止檔未被消耗（只在 `GirlsFrontline.lua:589`（任務週期尾）、`:599`（Round finish）檢查），期間狀態僅有 GetShareD 臉書分享（focus 暫為 com.facebook.katana）與一次 ExitGame（10:56:49，`RunFlow fail: fb`→`unknown stage`），基準維持 `svc=2 proc=1 focus=UnityPlayerActivity`。
- 另：Stop 路徑是 `GFExitGame(); scriptExit("Stop")`，與 06:24 的白畫面路徑（`ExitGameFail: capture is white, scriptExit`，沒有先成功 ExitGame）不同，即使消耗了也不一定重現同一狀態。
- 處置：11:35 已移除測試用停止檔（正式環境無殘留）。證據路線改為：下次自然發生時才有現場；需要先有「只記錄不處置」的診斷（待設計，不猜判斷條件）。
- 附帶發現（另案 getshared item）：10:54~10:57 GetShareD 臉書分享 `RunFlow fail: fb` → `unknown stage` → ExitGame（已記入觀察，尚未寫入 getshared item）。

## 12-07 23:40 review 更正
- 06:24:01 是真的白畫面（04:28～06:21 連續 GFTitleGFExitGame，Alert 紀錄正常，該 session 無測試假函式）。
- 18:26:09 是測試殘留造成的假白畫面，不算本症狀的自然發生案例（見 done-testrun-residue-resynced-stubs-production-1207）。但 18:26→20:43 同樣證明 scriptExit 後外層不會自己恢復。

## 2026-12-08 收尾
- 本日正式排程未發生。同日我手動重啟 Ankulua 時看過一次空白白畫面，再停啟一次即恢復。

## 2026-12-09 /game-fix：重現與修法
- 重現：持鎖擋排程，把 `exeFileName` 暫換成只呼叫 `scriptExit("Stop")` 的暫時腳本。結果＝正常的 `scriptExit` 會跳「訊息 Stop／好」對話框並留 ▶ 開始鈕，`OverlayShowingService`=2，外層既有的「Ankulua message」處理會接住；**不是**白底空白介面。→ 12-07 的空白介面是畫面全白（見 nox-white-screen item）的後果，不是 `scriptExit` 本身造成。已還原 `Auto1.lua`、刪暫時腳本、放鎖（約 14:18）。
- 依據事件：GF 自己在 `GFExitGameNew`／`GFExitGameStateNew` 截圖全白時寫 `ExitGameFail: capture is white, scriptExit` 然後結束腳本（`GirlsFrontline.lua:53,81`）；12-07 06:24 就是這一行後停滯 3.7 小時。
- 修法（外層 `Ankulua.py`，不用時間門檻）：`gfScriptExitedWhiteNew()` 讀 GF 主 log 最新一行，含該字串＝腳本已自己結束 → `restartAnkuluaNew()`（force-stop＋am start，12-07、12-08 手動這樣做都恢復）。腳本重起後 log 會有新行，不會重複觸發。known-good：`D:\GameKnownGood\GF\2026-12-09_1422\Ankulua.py`。
- 若重起後畫面仍全白：腳本會再寫一次該行，外層下輪再重起；這是 nox-white-screen item 的範圍（10-04 是 Nox 重啟才恢復），本次不升級到重開 Nox（沒有「AnkuLua 重起無效、Nox 重啟才有效」的證據）。
- 實測：14:20:29 在主 log 最上面插入一行 `TEST ExitGameFail: capture is white, scriptExit (game-fix injected)`，等排程外層處理（結果見下）。
- 實測結果（最後交付版）：第一次（14:20）注入時腳本還在跑，標記行立刻被新行蓋掉，無效；第二次先 force-stop AnkuLua，被既有的「行程不在」分支接住，沒測到新分支；第三次（14:46）新分支沒觸發——查出 Jython 的 `strftime("%b")` 在這台中文地區設定下回「12月」，路徑對不上，已改成固定英文月份清單。第四次（14:57:27 注入，AnkuLua 行程活著且腳本已 `scriptExit`）：**14:59:43 外層記 `GF script exited on white capture, restarting AnkuLua.`，15:00:26 GF `GFTitle Round 1`，腳本恢復**。
- 殘留：GF 主 log `GirlsFrontline_Dec_09.txt` 有 4 行 `TEST ExitGameFail: capture is white, scriptExit (game-fix injected…)`（不是自然發生，勿算入白畫面次數）；沒有刪，避免和腳本寫 log 競爭。暫時腳本 `TestExit.lua` 已刪、`exeFileName` 已還原 `Auto1.lua`、鎖已放。
- 觀察：自然發生時外層 log 會有 `GF script exited on white capture`；連續 5 個排程日無誤觸發即晉升。
