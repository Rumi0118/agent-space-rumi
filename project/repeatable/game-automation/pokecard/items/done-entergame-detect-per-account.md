# 已完成（O3 待觀察）— `EnterGame()` 改寫：偵測 account1／account2、支援 `EnterGame(acc)`

**日期**：2026-10-04
**Contract**：[`plans/pokecard-entergame-detect-per-account`](../../../../../plans/pokecard-entergame-detect-per-account/pokecard-entergame-detect-per-account.md)（Contract commit `6a6300d`）
**狀態**：O1、O2 GREEN（game-automation repo commit `eb38844`，已 push origin+nas）；**O3 真實驗證待觀察（RED）**。

## 摘要

使用者裁示：改寫 `EnterGame()`，讓它能偵測 account1／account2，並可用 `EnterGame(acc)` 操作特定帳號，不再混用（要求最小幅度）。實作只改 `EnterGame` 本身並新增 `DetectWindows()`（依 `x<800` 判帳號、只設定找到的帳號的 `region`、不清別人的、寫 detail log）與 `WaitWindows()`（輪詢等待）；`EnterGame(acc=None)` 只啟動缺視窗的目標帳號；四個既有呼叫點與所有 timeout 常數不動。

驗證：`compile()` 語法檢查；離線 stub 測試 25 項 PASS（含 `RunCMD` 次數、`retry missing`、邊界 x=799／800、`DetectWindows` 不重複呼叫等）；QA 計畫審核 4 輪、執行後審核與 D1 複審核准（D1：初版 list comprehension 對每個目標各呼叫一次 `DetectWindows()`，已修）。完整 Evidence 見 Contract 的 `evidence/`。

## 已完成的 commit

HEAD 快照隔離 commit 並 push（origin＋nas，2026-10-04 使用者授權）：`eb38844`（EnterGame）→ `cbdda75`（BackTitle/home，見 [done-backtitle-home-recover-unify.md](done-backtitle-home-recover-unify.md)），兩次皆僅含 `PokeCard.py`，使用者 WIP 逐字未變（`diff -U0` 的 147 行 +/- 內容行逐行相同）。

## 未完成

- **O3 真實驗證待觀察**：下次排程 `Game_run()` 開頭的 `EnterGame()` 在兩視窗都不在時依序啟動並寫 `EnterGame OPEN`，之後狀態推進，才可 GREEN。觀察項：`[DetectWindows] Save Region` 的 X 座標、單帳號 enable 情境、已在運行時不重複啟動。

## 2026-10-04 09:35 第一次實跑失敗（事後更正）

push 後第一次實跑，`WaitWindows` 的 `all(n in running for n in names)` 在 `runsikulix -r` 全域命名空間被覆蓋，丟 `all(): expected 0 args; got 1`，整輪 33 秒終止、`EnterGame` 未發出任何 `RunCMD`。離線 stub 測試與 QA 審核都沒抓到（stub 的 `sikuli` 不含該覆蓋）。**修復（`set(names) <= running`）在工作區，尚未 commit。** 完整記錄見 Contract `evidence/o2-implementation.md`「事後更正」與 `agent/PROJECT.md` 新增的已知 bug pattern。O3 第 1 個真實樣本為失敗。

## 2026-10-04（遊戲日10-03）修復後的真實觀察（O3 證據，待修復 commit 後才轉 GREEN）

工作區的修復版（`set(names) <= running`）於 09:58:41 起實跑，`EnterGame` 兩次走完 Contract O3 要的完整路徑：
- 10:01:14 `EnterGame launching account1` → 10:03:13 `EnterGame launching account2`（依序、各一次 `RunCMD`）→ 10:06:08 `EnterGame OPEN 297s`；
- 整機重開兩次後 10:26:54 `launching account1` → 10:28:52 `launching account2` → 10:31:21 `EnterGame OPEN 270s`，帳號狀態推進：10:33:02 起 `friend_click`，之後 daily_get／daily_reward／mail_receive 皆完成，11:29:02 `daily_reward` 鎖上（`103451_1780562135525.p.png`：account1 在「社群」頁、account2 在 HOME，遊戲畫面確實開啟）。
- 觀察項（已另立 [done-account1-window-x-position-shift.md](done-account1-window-x-position-shift.md)）：`[DetectWindows] Save Region` 記錄 account1 的 X=**292**（45筆）、account2 的 X=1114（4筆）。account1 視窗落點與先前的 503–506 不同（截圖可見 account1 視窗左移、壓到桌面圖示），仍 <800，`x<800` 判定結果正確、`region` 隨之更新；原因（重啟單一／雙實例後的視窗落點）未查明。

**限制**：以上是工作區修復版的行為；repo 的 HEAD（`cbdda75`）仍含 `all()` 的 bug 版本，所以 O3 在修復 commit 前不轉 GREEN。

## 事件各自的 item

- 第一次實跑失敗（`all()` 被覆蓋）→ [done-waitwindows-all-shadowed-builtin-failure.md](done-waitwindows-all-shadowed-builtin-failure.md)
- account1 視窗落點 X=292 → [done-account1-window-x-position-shift.md](done-account1-window-x-position-shift.md)
- 啟動階段整機重開（放大視窗／本機桌面）→ [todo-mumu-store-window-covers-account2-startup-reboot.md](todo-mumu-store-window-covers-account2-startup-reboot.md)、[todo-crd-not-on-screen-local-desktop-reboot.md](todo-crd-not-on-screen-local-desktop-reboot.md)

## 已搬至（2026-12-05 領域規則掃描）

- agent/PROJECT.md §12（重複出處）
