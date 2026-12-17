# F16 — `common.py` `detect_stage()`/`run_flow()` 改動（PokeCard 主導），對 Nikke 安全

**狀態**：已完成（common.py 改動本身已 commit 且推導確認對 Nikke 安全；Nikke 這條少見路徑的被動驗證仍 open，見 [[done-f16-recover-path-passive-verification]]）
**記錄日期**：2026-09-11（協作開始）／2026-09-12（結案）

## 內容（原 `RESUME.md` F16 逐字保留）

`libs/common.py` `detect_stage()`/`run_flow()`（共用檔案，非 Nikke.py）：**2026-09-11~12 PokeCard 主導的共用檔案改動，已 commit**：`detect_stage()` 改成優先讀 `step["check"]`、沒有才退回 `step["action"]`（修復 `PersonalEnterSelfPVP()` 的 check 欄位從未生效的既有 bug）；`run_flow()` 的 `idx==-1`（recover 後仍偵測不到任何步驟）不再直接 `return False`，改成從步驟 0 老實跑完整條 FLOW（兩者是配對設計，不能只採用一個，否則「呼叫時已站在起點、recover 是 no-op」的函式冷啟動會直接失敗）。

**對 Nikke 的影響**：唯一用到 `run_flow` 的 `FrontlineBaseRecycleRoomUpdateEnter()`（:513-520）三步 FLOW 都沒有 `check` 欄位，`detect_stage` 退回 `action` 行為逐字不變；`run_flow` 的 restart-from-0 新分支經逐行推導（FLOW 三步全是導航點擊、無不可重複副作用；每步仍是 `method="wait"` 需真的找到圖才點擊，不是盲點座標；外層 `FrontlineBaseRecycleRoomUpdate()` 本來就有 `common.StepsRun` `tmp>5` 重試兜底）判定安全，已回覆 PokeCard 同意。

**commit hash 對照**（PokeCard 一開始告知的 hash 錯誤，已查證更正）：`common.py` 本身改動在 `fb6ff71f9c3c6c107f09644a99621d132b8d0c06`；`43b1ad1f7b5c07cd8a26e6abaf4da53264b1148f` 是另一個獨立的下游 commit，只改 `PokeCard.py`，修的是這次改動在 PokeCard `friend_click()` 造成的真實迴歸——這證實了先前推導時擔心的風險類別在別的腳本上真的發生過，**沒有推翻對 Nikke 安全的結論**（`FrontlineBaseRecycleRoomUpdateEnter` 三步在 2026-07-27 commit `f187a67` 已驗證滿足「每個 stage 有獨立特徵圖」前提，PokeCard `friend_click` 踩到的是圖片跨畫面誤判，情境不同），但**只到程式碼推理層級，尚未有 Nikke 真實觸發 idx==-1-after-recover 這條少見路徑的 log/截圖驗證過**。

**disposition**：accept（common.py 改動本身），open（Nikke 這條少見路徑的被動驗證，見 [[done-f16-recover-path-passive-verification]]）——下次 `FrontlineBaseRecycleRoomUpdateEnter` 真的走到 recover 後三張圖全部偵測不到這條路徑時，查一次 log/截圖確認實際行為符合推導，不要只憑這次的程式碼推理就當作已驗證修復（呼應 `commands/game-shared-change-guard.md` §C 驗證標準）

## 協作過程摘要（原 `PROCESS_LOG.md` 2026-09-11~12 逐字保留）

**背景**：PokeCard 要把 `friend_click`/`daily_get`/`daily_reward`/`mail_receive` 四個函式改寫成 `FLOW=[{name,check,action}] + common.run_flow()` 宣告式設計，過程中發現 `detect_stage()` 現行 HEAD 版本沒讀 `check` 欄位，同時在工作區看到 `libs/common.py` 已有一份未 commit 的修改，內容剛好也是改這兩個函式，問是不是 Nikke 留下的 WIP，動手前先確認會不會衝突。

**做了什麼（照 `commands/game-shared-change-guard.md` §A 走）**：
1. 查證，不憑印象回答：`git diff`（完整路徑 `Sikulix.dota.v1.4/Sikulix-new/libs/common.py`）確認 WIP 內容跟對方描述一致
2. 對照 `agent/AGENT.md` 硬性規則 5（Nikke 本專案內 common.py 只讀不改）與全部 10 個 session 的 PROCESS_LOG，確認沒有任何一次是本專案動的
3. 查檔案 mtime（2026-09-07 09:17:44），發現剛好夾在 PokeCard 自己那天早上兩個 commit 之間——推論是對方自己那次 session 沒一起 commit 進去的殘留，不是 Nikke 的
4. 查 GF2.py 有沒有 `run_flow`/`detect_stage`/`FLOW=` 痕跡——完全沒有，排除 GF2
5. 逐一核對 Nikke.py 唯一用到 `run_flow` 的地方，確認對方的「舊 FLOW 行為不變」分析正確
6. 額外發現對方沒注意到的地方：WIP 裡 `run_flow()` 的 `idx==-1` 分支不是單純加註解，是拿掉了原本的 `return False` 早退——這是真正的行為改變。Nikke 這邊沒有依賴 `return False` 的路徑所以沒異議，但已提醒對方這不是隨 `check` 修法附帶的副作用

**2026-09-11 後續**：PokeCard 回報推導後發現原本「idx==-1 不動」的決定是錯的——兩個改動其實是配對的，不能拆開。追加查證：完整重讀 `common.py` 現行三個相關函式、確認 FLOW 三步全是導航點擊無不可重複副作用、確認外層 `StepsRun`（`tmp>5`）本來就有重試兜底、回覆 PokeCard 同意採用兩個改動。

**2026-09-12 結案**：PokeCard 回報完成，但告知的 commit hash `43b1ad1` 有誤——實查後那個 commit 只改了 `PokeCard.py`，真正的 `common.py` 改動是前一個 commit `fb6ff71f9c3c6c107f09644a99621d132b8d0c06`，已核對內容逐字符合先前確認的版本。已回覆更正給 PokeCard。

**方法備註**：對方給的 commit hash 沒有照單全收，直接 `git show` 核對內容才發現對方引用錯了 commit——這次如果沒查證，會把一個「只改 PokeCard.py 的迴歸修復」誤記成「我們確認過的 common.py 改動」，之後回溯會找錯 commit。
