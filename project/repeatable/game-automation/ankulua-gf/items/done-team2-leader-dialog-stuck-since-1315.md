# 13:15 起卡在「第2梯隊沒有分配隊長」彈窗，GFTitle 無限循環（已人工解除）

**狀態**：本次事件已解除（2026-10-01 20:12:19）；**根因／防護缺口仍為 open**，見文末關聯項目
**發現日期**：2026-10-01

## 解除經過（log 已驗證）

- 使用者回報：在 Nox 內處理完畢，確認卡住原因就是「第二隊沒有隊長」（與兩張截圖的彈窗文字一致）。
- Detail log：`20:11:20 ExitGame end` → `20:11:21 GFTitle Round 0` → **`20:12:19 x--- BackToTitle, Use Time: 416min 39sec`**（`GFTitle` 終於跳出迴圈）。最後一次 ExitGame 為 20:10:28；10-01 當日累計 138 次。
- 卡住總長：約 416 分 39 秒（13:15:40 → 20:12:19，約 6 小時 57 分）。
- **僅驗證到「GFTitle 出來了」**；後續任務是否正常接續（是否又進換隊、是否再缺隊長）尚未觀察，**不能算修復**——只是人工補了隊長，腳本本身沒有任何改變。

## 現象與證據

- 主 log：13:15:25 `Mission Start: 52` 後，13:34:42 起出現第一次 `ExitGame Start`，之後每 6~11 分鐘一輪，直到 19:40 仍持續（14:00~19:00 每小時 6~9 次）。
- Detail log 最新：`GFTitle Round N`→`GFHelpMode`→`CancelSet` 不斷重複（N 每 ~20 秒 +1，累積到 25 以上就 `Snapshot Alert: GFTitleGFExitGame` 再 `GFExitGame()`，再重登，`Login.png` 在最近 600 行出現 23 次）。
- **畫面證據（已看）**：
  - `0AutoLog\GirlsFrontlineGFMissionTeamInStartfail_1315.png`（13:15）
  - `0AutoLog\GirlsFrontlineGFTitleGFExitGame.png`（19:40:32，每次重置覆蓋同名檔，這張是最新）
  兩張**都是同一個遊戲內彈窗**：「第2梯隊沒有分配隊長，請先配置。」按鈕「前往編成」「自動編成」。19:40 那張背景是主畫面（TeamA 標示、工廠、編成等）被彈窗蓋住。
- 即使 `GFExitGame()` 重新登入，彈窗依然出現（19:40 的截圖就是重登之後的 GFTitle 第 25 輪）→ **這是遊戲存檔狀態（2 隊沒有隊長），不是暫時性卡頓**。

## 為什麼腳本出不來

`GFTitle()`（`GirlsFrontline.lua:124`）的迴圈是 `while not exists("CombatIcon.png", 0)`；`PicList`（:130-151）與 `GFHelpMode`／`CancelList` 都**沒有這個彈窗的處理**。主畫面被彈窗蓋住 → 永遠找不到 `CombatIcon.png`。見 [todo-gftitle-no-escape-for-unknown-dialog.md](todo-gftitle-no-escape-for-unknown-dialog.md)。

## 需要使用者介入

- **要讓腳本恢復，需要有人在 Nox 內處理這個彈窗**（為第 2 梯隊指派隊長，或點「自動編成」）。腳本自己救不了。我**沒有**動 Nox 畫面。
- 在處理之前，腳本持續空轉並每 ~7 分鐘重登一次。

## 關聯（不合併、各自成項）

- 這個狀態怎麼來的：[done-gunchangeteam2leader-not-found-1233.md](done-gunchangeteam2leader-not-found-1233.md)
- 是不是跟負載有關：[todo-claude-desktop-load-sensitivity.md](todo-claude-desktop-load-sensitivity.md)——**本次卡住不是負載造成**（確定性彈窗）
- 同型事件（使用者回報 team 11 缺 leader；log 時序吻合，前兆 `GFMissionLongClickFail` 連發也相同）：[done-round-2051min-stuck-0930-1001.md](done-round-2051min-stuck-0930-1001.md)——**兩天各發生一次，且都在 `GFMissionTeamIn` 之後；「隊伍缺隊長」是會重複的路徑，不是一次性意外**

## 證據位置

[runtime/evidence/2026-10-01-team-leader-missing-gftitle-loop/](../runtime/evidence/2026-10-01-team-leader-missing-gftitle-loop/MANIFEST.md)——8 張截圖（5 張已看）、5 份 log 節錄／全檔、機器負載快照。

## 脫困後觀察（2026-10-02 19:33 例行 log review，log 已驗證）

- 20:12 脫困後至 10-02 19:33（約 23 小時）：**沒有再出現 GFTitle 無出口循環**。10-01 當日 ExitGame 總數 139（脫困時 138，之後只多 1 次，22 點）；10-02 全日 12 次（對照 09-30＝138、10-01 前段每小時 6~10 次）。
- 10-02 的 12 次 ExitGame 中，有直接 log 原因的：18:26 `CombatPageFail:FactoryPageCheck.png`、18:34 `CombatPageFail:EquipPowerupIcon.png`、18:45 `Wait_GetShareDFBPostClose` 之後；09:36／11:41／18:16 與 `Round finish` 同秒（正常收尾路徑）。18:26／18:34／18:45 三次之後 `BackToTitle` 各 4~5 分鐘內回主畫面。其餘 6 次（00:14、04:31、04:42、07:23、10:00、12:00）**未逐一查**。
- 兩天 log 內 `Runtime Error`／`Traceback`／`Exception`：**0 筆**。
- 注意：這只代表「這 23 小時沒有再缺隊長卡死」，**腳本沒有任何改動**，無法歸因為修好。

## 第 3 次同型事件（2026-10-03 00:46~00:55）——使用者回報「11 隊隊長剛剛又空了」

- 使用者：「11隊隊長剛剛又空了，我剛剛把它加回去。」（原文見 `USER-PROMPT.md` 2026-10-03）
- log 驗證：`00:46:41 GFMissionTeamInStartfail_0046`（Mission 81n）→ Detail 進入 `GFTitle Round`，**00:55:08 為 Round 23** → **00:55:37 `x--- BackToTitle, Use Time: 8min 42sec`**（GFTitle Round 24 跳出）。`ExitGame` 在 10-03 為 **0 次**（尚未走到 25 輪重置）。
- 失敗當下的截圖是**人形詳細資料頁**（不是隊長彈窗），見 [runtime/evidence/2026-10-03-team11-leader-empty-again/MANIFEST.md](../runtime/evidence/2026-10-03-team11-leader-empty-again/MANIFEST.md)；彈窗文字**沒有直接證據**。
- 三次同型事件（09-30 04:02 team 11｜10-01 13:15 team 2｜10-03 00:46 team 11）都由使用者手動補隊長後脫困。**腳本本身仍沒有任何改動。**
- 這條事件鏈與「換隊失敗」的時序關聯整理在 [todo-change3fail-chain-precedes-leader-empty.md](todo-change3fail-chain-precedes-leader-empty.md)。

## 補充（2026-10-04 晚）：梯隊 2 預期只有隊長一人

- 使用者說明梯隊 2、10 預期都只有隊長一人（`agent/PROJECT.md §7`）。因此 10-01 13:15 的彈窗「第2梯隊沒有分配隊長」＝**梯隊 2 整隊是空的**（連唯一的隊長位也沒人）；與 `GFChangeReset()` 會把梯隊 2 第 1 格設為 G11（`:274-277`）**在位置上吻合**，但 Reset 哪一步留下空位**未驗證**。見 [todo-change3fail-chain-precedes-leader-empty.md](todo-change3fail-chain-precedes-leader-empty.md)。


## 2026-12-06 `/game-fix --all GF` 盤點結案。證據（全 log 09-30~12-06，本機＋NAS 共 68 天）：此症狀的特徵（單場／單輪長時間無進展、log 停寫）在 11-23 之後未再出現——逐日最長無 log 間隔只剩 12-02（630 分，另有 todo-nox-process-gone-script-not-reloaded-1202 追蹤）與 12-05（272 分，PC 睡眠 09:37→10:54）；`RemainCheck, Use Time` 自 11-20 起最大 13 分（本 item 當時 251 分）；Mission 52 每日 6 場正常。事件已結束；若未來同型再發，另開新 item。通用防護缺口由 todo-gftitle-no-escape-for-unknown-dialog 追蹤。
