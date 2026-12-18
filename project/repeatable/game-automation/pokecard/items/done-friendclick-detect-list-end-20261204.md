# todo — friend_click 偵測「已滑到最右端」，點完就跳出 loop（2026-12-04）

狀態：**2026-12-05 已接入 `PokeCard.py`、單跑通過，觀察中**（記錄當時使用者：「先記錄就好 之後再進行 還有東西在排隊」；12-05 `/game-fix --all pokecard` 實作）。

## 使用者原話（2026-12-04）
「friend click 這邊有一個想法可以增進效率／因為它會 loop 把列表往右滑動／然後依序點擊／現在的狀況是已經滑到最右邊了滑到底了／他還是繼續 LOOP／可以再加一個判斷／想辦法偵測他是不是滑到底了／已經滑到底了點完就可以跳出 loop／這樣應該可以省時間」

## 事實（2026-12-04 唯讀查證）
- `PokeCard.py:1079-1100` `_process_friend_queue()`：唯一的成功出口是 `acc["fc_dragged_total"] > 40`，即每個帳號固定拖 41 次。沒有任何「到底了」判斷（`else` 分支只在「朋友的收藏」標籤不見時回 `False`）。
- 流程：`detect_stage()`（`libs/common.py:739-745`）由後往前查；讚按鈕多於 2 個時認定在第 3 步，接著只跑第 4 步（3 次拖曳）。
- 12-04：有效輪次自 16:10:00 起，一輪約 64 秒＝3 次拖曳（約 21 秒／次），兩帳號交錯；account2 14 輪＝41 次。friend_click 16:02:48 → daily_get 16:39:49／16:40:14（約 37 分，含前段導覽的 90 秒空等，那是另一件事，不併案）。
- `click_all` 整段都是 4 of 4（偶爾 3 of 3），12-03 相同：**讚按鈕數量看不出到底**。
- `ProcessFriendQueue` 期間不截圖，所以**手上沒有「到底」畫面**，也不知道第幾次拖到底。
- 使用者目視已確認清單有右端；這回答了 [stuck-on-correct-page](todo-friendclick-stuck-on-correct-page.md) 2026-09-20 的開放問題「收藏牆有沒有終點」。

## 規劃
1. **蒐證**（不改現役碼）：依 `runtime/OPERATION-DETAILS.md` §2 做測試副本，當天每日流程跑完後單跑 friend_click；每次拖曳前（`wheel` 之後）與拖曳後各截本帳號視窗，檔名帶拖曳序號。結束走 `ExitAPP()` 才放鎖。
   - 要拿到：第幾次拖到底、到底的畫面長相、卡片列的比對範圍、「有移動」與「沒移動」兩種前後圖的相似度差距。
2. **新函式**（舊函式保留）：另建 `_process_friend_queue` 的 New 版。拖曳前截卡片列，拖曳後比對同一範圍；畫面沒變＝到底 → 回 `True`。此時畫面上的項目在本次拖曳前已 `click_all` 過。
   - 比對範圍與相似度取步驟 1 的量測值。
   - 只看本帳號的 `region`。
   - 原有「超過 40 次」出口保留。
3. **單跑到實跑看到成功**，接進主流程，走晉升收尾。
4. **成效**：改動前後的 friend_click 時間記到 [效率主 item](todo-longterm-total-runtime-reduction.md)。可省時間＝（41 − 到底的拖曳序號 − 2）× 約 21 秒 × 2 帳號（「− 2」見裁示）；序號未知，步驟 1 才量得到。

## 風險
- **拖曳沒生效會長得跟「到底」一樣**：2026-09-20／21 使用者兩次目視 `wheel`／`dragDrop` 有執行但畫面沒動（[stuck-on-correct-page](todo-friendclick-stuck-on-correct-page.md)）。誤判會讓 friend_click 沒點完就算完成。要幾次「沒變」才算到底，見裁示。

## 裁示
- 2026-12-04：連續幾次拖曳畫面沒變才算到底 → 使用者選「**連續 3 次沒變**」（建議選項是 2 次）。中間只要有一次畫面有變就重新計。
- 套用：上面步驟 2 的「畫面沒變＝到底」改以連續 3 次為準。每帳號因此在到底後多拖 2 次（約 42 秒），成效公式的省時要扣掉。

## 不能說
- 不能說能省多少分鐘：沒量到第幾次到底。
- 不能說兩個帳號的清單一樣長。

## 2026-12-05 /game-fix --all pokecard：量測副本已建、未跑
- `Sikulix-new\PokeCardFcMeasureTest.sikuli`（編譯通過）：每次往右拖前後存視窗快照、log `FCM <帳號> drag <n> listmoved=<bool>`，跑到 `friend_click` 回 True 或 2700 秒，結束 `ExitAPP`。約 30～40 分鐘，需要遠端畫面。
- 沒跑的原因：遠端筆電 10:39 起離線。
- 用途：確認「到底了」時列表是否真的不動，再依使用者裁示「連續 3 次沒變」做 New `_process_friend_queue`。

## 2026-12-05 量測結果（12:11–12:53 單跑，`PokeCardFcMeasureTest` DONE、兩帳號 `ExitAPP`）
- account1：列表最後一次移動在第 21 次拖曳，22～41 次畫面沒變；第 1 次拖曳也沒變（中段沒有連續沒變）。account2：最後一次移動在第 19 次，20～41 次沒變。
- 停住的畫面兩帳號都是列表最右端（最後一張卡右邊沒有下一張，快照已開檔看過）。比對範圍沿用現有 `ListSnap`／`ListMoved`。
- 套「連續 3 次沒變」：account1 第 24 次停、account2 第 22 次停，少拖 17＋19＝36 次；一次約 22.5 秒，估一輪省約 13 分鐘（估算，一次量測）。
- 證據與量測副本封存 `<NAS-SMB>\OldData\game-fix\pokecard\2026-12-05`（`FcMeasure`、`PokeCardFcMeasureTest.sikuli`），核對雜湊後刪本機測試副本。

## 2026-12-05 New 版（單跑中）
- `_process_friend_queue_new`（舊函式保留）：拖曳前後比對 `ListSnap`，連續 3 次沒變回 `True`，log `friend_click list end at drag <n>`；「超過 40 次」出口保留；`_dropdown_page`（重新進頁、列表回到起點）把連續次數歸零。
- 單跑用 `Sikulix-new\PokeCardFcEndTest.sikuli`（內容＝預定交付版＋測試主區塊）；通過才覆蓋 `PokeCard.py`。

### 單跑結果與接入（12:56–13:24 單跑，13:2x 之後接入）
- log：`account1 friend_click list end at drag 24`（13:22:13）、`account2 friend_click list end at drag 23`（13:23:57）、`FCE done=['account1','account2'] 1115s`、兩帳號 `ExitAPP finish`、`PokeCardFcEndTest DONE`、鎖已刪。
- 截圖 `132213_account1FCEnd.png`、`132357_account2FCEnd.png` 開檔看過：兩帳號都停在列表最右端（最後一張卡完整、右邊沒有下一張）。
- console 有 1 行 `outside any screen (1353, 1353)`，出現在 friend_click 第一次拖曳之前；是既有警告（[clicks-outside-screen](done-clicks-outside-screen-errors-20261108.md)）。
- 接入：正式檔與建版時雜湊一致後以候選檔覆蓋；覆蓋後雜湊＝候選檔、編譯通過。FLOW 最後一步改呼叫 `_process_friend_queue_new`，舊 `_process_friend_queue` 保留。
- 成效：拖曳 82 次 → 47 次（少 35 次），約 21 秒／次，估每輪省約 12 分鐘（估算；排程輪尚未量到）。
- 觀察：排程輪 log 兩帳號各出現一次 `list end at drag <n>`；每天記 `<n>`（單跑值 24／23），明顯變小代表可能中段誤判到底，要開截圖查。

- 單跑測試副本與兩張 `FCEnd` 截圖已封存 `<NAS-SMB>\OldData\game-fix\pokecard\2026-12-05`（`PokeCardFcEndTest.sikuli`、`FcEnd_shots`），核對雜湊後刪本機。

## 2026-12-05 排程輪（15:52 起）第 1 個樣本
- account2 `friend_click list end at drag 24`（18:46:22）、account1 `drag 22`（18:47:13），沒有 `Exception`；晉升追蹤 1/5。
- friend_click 到 `daily_get`：account1 18:27:35→18:48:10 約 20.6 分、account2 18:25:32→18:47:44 約 22.2 分。11-24～12-04 為 30.5～42.2 分（多在 32～34），約省 11～13 分。只有一個樣本。

觀察檢查：起算=2026-12-05 天數=5 事件=friend_click.list.end.at.drag

## 2026-12-15 晉升收尾（舊版移除、新函式正名，已改 PokeCard.py，未實跑）

- simply-1（晉升收尾：EnterRecover、friend_click 列尾偵測）| no | deviation: `_process_friend_queue` 的 500 秒門檻與 loop_start_time 計時 log 沒有出處
- 2026-12-15 已修：刪掉該 3 行（loop_start_time、> 500、chunk long duration log）

## 2026-12-15 結案

- 觀察期 12-05～12-14 連續 10 個遊戲日達標。
- 最後版（舊函式移除、正名 `_process_friend_queue`）單跑：01:34:51 `account1 friend_click list end at drag 22`，`status=daily_get`、617 秒。
- 成效：friend_click 每輪約省 11～13 分（12-05 排程樣本）。
