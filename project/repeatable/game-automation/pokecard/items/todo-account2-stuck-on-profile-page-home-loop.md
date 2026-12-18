# TODO — account2 停在「個人檔案」頁，`home`/`ENTER timeout` 循環約5小時（2026-10-03發現）

## 現況

10-03 遊戲日（15:34:24 啟動）RunSelfPVP(5) 贏到 3/5 後（17:23:40），16:19 起反覆出現 `ENTER timeout 10min -> STATUS_HOME` 與 `account2 home timeout -> STATUS_EXIT`，一直循環到 20:52:59 排程器 `Stop-GameScripts`（見下方）。期間 account1 停在「私人對戰賽」房間（密碼 `zxcvbnml` 已設、「對戰!」鈕亮起，等人加入），account2 每約20秒一輪 `Status: home`，從沒加入房間。

## 截圖證據（已開檔核對）

- `173918_BackTitle_timeo.png`（17:39）、`180926_BackTitle_timeo.png`（18:09）：account2 視窗是**「個人檔案」頁**（Lv.60 空虛大巨人、朋友ID、「我是新手！」、戰績、朋友、勳章，下方有圓形 × 鈕），不是 HOME。account1 在私人對戰房間，密碼已設好。
- `172413_1782186057673.p.png`（17:24）：兩帳號都在對戰結算畫面（account1「戰敗…… 繼續」、account2「勝利！點擊來繼續」），此時 `1782186057673.png` 找不到（`BattleReturn` 區塊的失敗圖）。
- 17:24 之後 account2 視窗變成個人檔案頁，之後所有截圖（17:39 / 18:09 / 18:47 / 18:51 / 18:59）account2 都還停在這一頁。

## 待查證（尚未確認，不是結論）

1. account2 如何從結算畫面進到個人檔案頁——結算畫面頂端有頭像，`BattleReturn PassClick thanks`（17:27–17:29 反覆出現）的隨機點擊可能點到頭像，但**沒有直接證據**，只是時間上吻合。
2. `BackTitle()` 的清單沒有針對個人檔案頁（底部圓形 ×）的規則，所以 `home` 狀態一直嘗試回 HOME 卻離不開這一頁；`home timeout` 的 `STATUS_EXIT` 也沒有把它救出來。需要讀 `handle_home` 與 `BackTitle` 確認為什麼 20+ 次嘗試都沒用。
3. 是否會在其他日子重演——目前僅 10-03 一次樣本。

## 與既有項目的關係

症狀類型同為「站在非預期畫面，BackTitle 清單認不得」（比照 [[todo-enterbattle-fail-backtitle-loop]]「對戰分頁」子案例，那個已用第10條規則修復），但頁面不同、此處的退出控制（個人檔案頁的 ×）也不同，依方法論5不合併。

## 待裁示

純記錄，未修復。建議下一步：用 `173918_BackTitle_timeo.png` 這張現成截圖走 template-recapture SOP 裁個人檔案頁的 MARKER+TARGET（×），先用 `Finder.findAll()` 驗證 MARKER 不會在 HOME 誤觸發，再決定是否加進 `BackTitle()`（走 `/project-run` 流程）。

## 2026-10-04 補查：為什麼會循環5小時（已讀程式碼+log+截圖核對）

**進入個人檔案頁的路徑（截圖）**：`172451_BackTitle_timeo.png`（17:24:51）account2 在對戰結算上方彈出「要送出『謝謝！』嗎？」（對手個人卡）；`172845`（17:28:45）起 account2 畫面變成對手（空虛大巨人）的個人檔案頁，之後不再變化。這段時間 log 有 `BattleReturn PassClick thanks`×5（17:24:31–17:25:40），哪一下點擊進了個人檔案頁仍沒有直接證據。

**為什麼出不來**：
1. `handle_home()` 只有在 `BackTitle()` 回傳 True 時才離開 home；`BackTitle()` 只認 HOME 專屬標記 `1778643797854.png`（`PokeCard.py:314,358`）。
2. 個人檔案頁底部的圓形 × 與 `PassClick()` 使用的 `1778061107345.png`（灰色 ×）**比對不到**：detail log 17:38:41、17:39:01、17:39:33 都是 `Not Found: 1778061107345.png`，而同時刻（173918 截圖）畫面上那個 × 就在（白色圓形疊在勳章圖上）。所以 BackTitle 清單與 PassClick 都沒有任何動作能離開這一頁。

**循環機制（`handle_home`/`handle_exit`/`handle_enter`，log 6 組完整對應）**：
`home` 滿 `HOME_TIMEOUT`（20分鐘）→ `home timeout -> STATUS_EXIT` → `handle_exit` 的 self_pvp 分支：win_count(3) < win_target(5) → `self_pvp EXIT before win_target -> retry ENTER`（`PokeCard.py:1143`）→ `enter`（`ENTER_TIMEOUT` 10分鐘，這條路徑不呼叫 BackTitle，也離不開該頁）→ `ENTER timeout -> STATUS_HOME` → 再 20 分鐘 …… 週期約30分鐘。log 的 `home timeout` 時刻 17:44:00、18:14:29、18:45:01、19:15:23、19:46:53、20:21:25 與 `retry ENTER` 6次逐一對應，與 `BattleReturn timeout BackTitle`（17:23:45）起算 +20 分鐘 = 17:44 相符。

**沒觸發的保險**：`BackTitle()` 15 分鐘 escalation（`BACKTITLE_TIMEOUT`）只存截圖（`*_BackTitle_timeo.png`），只有 `RunningCheck()`（兩個 MuMu 視窗還在）為 False 才重開機；這 5 小時視窗都在，所以從未重開，`reboot_count>3` 的終止條件也永遠不會到。迴圈沒有其他上限，直到人工 `Stop-GameScripts`。

## 2026-10-04 處置（復原動作）

`home timeout -> STATUS_EXIT` 的循環機制已由 [done-backtitle-home-recover-unify.md](done-backtitle-home-recover-unify.md) 改為「先關窗重開、過久才重開機」（commit 與 O3 待辦）。**根因（如何進入個人檔案頁、`PassClick` 的 × 樣板 `1778061107345.png` 比對不到）仍未處理**，維持待裁示；本次只修「卡住之後的復原動作」。


### 裁示結果(2026-11-10)
- 使用者在第 2 輪回答「以積極處理方向來說該怎麼規劃」→ 沒有選不處理。做法見 todo-phase-b-round2-active-plan-20261110.md 對應家族段：先唯讀查事實（原始碼逾時出口＋10-30 以後 log），有近期證據才排進階段 C，沒有證據只記最後發生日，不新增機制。此項 待裁示 視為已裁示。

## 2026-12-15 /game-fix --all pokecard（依 11-10 裁示：查原始碼與 10-30 以後 log）
- 10-30～12-14 沒有 `home timeout -> STATUS_EXIT`（該出口現在是重開重試）；11-26 之後沒有非刻意的 `home timeout`。最後發生日 10-03。
- 沒有近期發生證據 → 本輪只記最後發生日，不新增機制。
