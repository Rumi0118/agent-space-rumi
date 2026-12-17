# `1780481669791.png` wait-Failed 兩天重現，位置線索指向 `InfinitePass()` 附近

**狀態**：已結案（2026-11-30 /game-fix --all：封存 log 最後一次 11-24，11-25～11-30 無此圖 Failed；再現就重開）
**發現日期**：2026-09-17

## 內容

09-16 06:06:20 前一次、09-17 05:41:41 前一次，`pic_click(wait)` Failed 之後下一行都是 `Infinite Enter`。這張圖在系統層追蹤（`plans/game-wait-click-fail-reduction/evidence/2026-09-08-waitclick-fail-catalog.md` 第 40 行）09-08 那輪就出現過，但當時標「呼叫位置：待查」——這次多出的線索是「緊接 `Infinite Enter`」，很可能屬於 `InfinitePass()` 相關函式。

**跟 [[done-1778550144057-context-mismatch]] 的關係**：`1778550144057.png` 的 Failed 都出現在這張圖 Failed 之後沒多久，但兩者是不同的樣板圖、不同的既有記錄（`1778550144057.png` 系統層記錄的呼叫點是 `Balalink()`，不是 `InfinitePass()`）。**這次剛好在 log 時間序上緊接著出現，沒有證據證明兩者是同一個呼叫鏈或有因果關係，先分開記錄。**

## 2026-10-06 追加：位置線索已確認

原始碼確認這張圖在 `InfiniteEnter()`（`Nikke.py:233`，`common.pic_click("1780481669791.png", method="wait", sec=5)`），由 `InfinitePass()` 呼叫（`:244`、`:260`），線索指向的位置正確。10-05 run#1 `InfiniteEnter` 連續 11 輪每輪 4 張導覽圖（含這張）全部失敗的情境與原因（遊戲 PC 畫面被 Windows 錯誤對話框蓋住），見 [[todo-2026-10-05-remote-desktop-error-dialog-covering-game-screen]]；那一輪造成 F2 `NameError`，見 [[todo-infinitepassgetcheck-undefined]]。**09-16/09-17 當時兩次 Failed 的畫面沒有看過，不知道是否同一原因，不能把這次的原因套回去。**

## 待辦

- ~~沒有回頭去對照 `Nikke.py` 原始碼確認「疑似 `InfinitePass()` 附近」這條線索~~（2026-10-06 已確認，見上）
- 沒有回填進系統層那份 catalog（那份文件不在本專案範圍，需要使用者或 `plans/game-wait-click-fail-reduction/` 那邊的 session 決定要不要採用這條線索）

## 2026-10-22 追加（`/game-log-review nikke`）
事實：`13:51:10` 該圖 wait-Failed 1 次，截圖 `135110_1780481669791.p.png` 顯示遊戲在大廳（非預期的 Infinite 入口頁）；同輪 `13:50:45 1734403843576`、`13:51:02 1743134065643` 也各 Failed 1 次（皆無對應 item，同一窗口內，成因未判定）。其後出現 [[todo-2026-10-22-closeremotechrome-20min-loop-0153-1413]]，是分開記錄的症狀。
不能說：三張圖 Failed 與大廳畫面的因果。待裁示：無。
