# `GFTitle()` 遇到無法辨識的畫面會無限循環（設計缺口）

**狀態**：已結案（2026-12-08）
**發現日期**：2026-10-01

## 事實（源碼 `GirlsFrontline.lua:124-224`，已讀）

- 迴圈：`while not exists("CombatIcon.png", 0) do ... end`——**沒有任何 break**；唯一出口是找到 `CombatIcon.png`。
- 計數 `tmp>25` 時：若 `ExitGameRe` 為真 → `Snapshot("GFTitleGFExitGame",true,false)`＋`GFExitGame()`；然後 `tmp=0` **繼續迴圈**。若 `ExitGameRe` 為假，連重置都沒有，純空轉。
- 辨識畫面靠 `PicList`（20 張圖）＋`GFHelpMode`（12 張）＋`CancelList`；**不在清單內的彈窗不會被處理**。
- 其他呼叫者（如 `GFTitleScheduleOpen`:226）有 `tmp>4 → break`，`GFTitle` 本身沒有。

## 影響（已觀察）

- 2026-10-01 13:15 起因「第2梯隊沒有分配隊長」彈窗卡住 6.5+ 小時（見 [done-team2-leader-dialog-stuck-since-1315.md](done-team2-leader-dialog-stuck-since-1315.md)）。
- 10-01 一天 134 次 `ExitGame`、09-30 一天 138 次，都是這個「25 輪重置」的產物（見 [todo-exitgame-frequency-expected.md](todo-exitgame-frequency-expected.md) 結論）。
- 同型的 34 小時事件（使用者回報：team 11 缺 leader）：[done-round-2051min-stuck-0930-1001.md](done-round-2051min-stuck-0930-1001.md)。選項 A 若只加「第2梯隊」文字樣板不夠——彈窗文字含隊號，**需確認樣板能否涵蓋各隊（或只比對固定按鈕區塊「前往編成／自動編成」）**。

## 設計選項（未決，不實施）

- A. 加一張「第N梯隊沒有分配隊長」彈窗樣板到 `PicList`，點「自動編成」或「前往編成」。（只解決這一個彈窗）
- B. `GFTitle` 加總時限／總重置次數上限，超過就 `scriptExit` 並寫明確 log／通知，避免靜默空轉數十小時。（通用）
- C. 卡住時存**不覆蓋的**截圖（現在 `GFTitleGFExitGame.png` 每次覆蓋同名，無法回溯 34 小時事件當時畫面）。
- D. A＋B＋C。

## 待使用者決定

- 要做哪些？改動 Lua 前先確認腳本不在跑（目前**正在卡住空轉**，改動後下一輪即生效）。

## 第 4 種卡法與規模（2026-10-04 review）

- 10-03 18:55 起，`GFTitle()` 在 **Nox 畫面全白**時同樣無出口：25 輪重置後 `GFExitGame()` 因找不到 `Desktop.png` 而 `ExitGameFail`（連按 3 次 Home 後 `break`，且 `ExitGame end` 只在找到桌面時才印），之後 `tmp=0` 再開 25 輪——**已空轉至少 15 小時**（95＋48 次重置）。見 [todo-nox-white-screen-exitgamefail-since-1003-1855.md](todo-nox-white-screen-exitgamefail-since-1003-1855.md)。
- 至此已觀察到 `GFTitle` 無出口的 4 次事件：09-30 04:02（~34h）、10-01 13:15（~7h）、10-03 00:46（~9min）、10-03 18:55（≥15h，進行中）。其中**只有最後一次的原因不是「缺隊長」**。
- 設計選項 B（總時限／總重置次數上限，超過就停止並留明確紀錄）對這 4 次都適用；A（辨識某個彈窗）只對前三次有效。

## 補充（2026-10-06）：25 輪重置機制在兩次事件中有效

- 重啟（10-04 11:36）後約 47 小時，**無無限循環**。10-05 00:05:04 與 03:34:21 各有一次 `GFTitle` 空轉 25 輪（`Snapshot Alert: GFTitleGFExitGame`）→ `ExitGame`（有 `ExitGame end`）→ 重啟後成功跳出：`BackToTitle, Use Time: 13min 42sec`（00:10:47）、`11min 7sec`（03:38:35）。→ 對**可被「重啟遊戲」解除的卡法**，25 輪重置是有效的；缺口仍在「重置也無法解除」的狀態（缺隊長彈窗、畫面全白）。


## 結案（2026-12-08，/game-fix --all gf）
- 使用者裁示「結案 (Recommended)」。25 輪重啟（`GFExitGameNew`）可解除的卡法已涵蓋；重啟解除不了的缺隊長／全白畫面另有各自項目。
