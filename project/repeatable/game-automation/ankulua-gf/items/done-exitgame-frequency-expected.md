# log 每 7~8 分鐘一輪 ExitGame，是預期行為嗎？

**狀態**：已回答（2026-10-01 後續查證）——**不是預期行為，是卡住迴圈的症狀**；改由 [todo-gftitle-no-escape-for-unknown-dialog.md](todo-gftitle-no-escape-for-unknown-dialog.md) 與 [done-team2-leader-dialog-stuck-since-1315.md](done-team2-leader-dialog-stuck-since-1315.md) 追蹤
**發現日期**：2026-10-01

## 內容

`GirlsFrontline_Oct_01.txt` 最前面：

```
19:02:07 ExitGame end
19:01:31 ExitGame Start
19:01:31 x--- Snapshot Alert: GFTitleGFExitGame
18:54:02 ExitGame end
18:53:28 ExitGame Start
18:53:28 x--- Snapshot Alert: GFTitleGFExitGame
18:47:18 ExitGame end
18:46:43 ExitGame Start
```

單次 ExitGame 約 35 秒，兩輪間隔約 7~8 分鐘。

可能的正常解釋（**未證實**）：`GirlsFrontline()` 在 `AutoPlay`＋`ExitGameRe`（跳出重登）下，每輪結束有 1/3 機率 `GFExitGame()`，之後依 `RandomWait`／`repeattime±5` 分鐘隨機等待（`GirlsFrontline.lua` 主流程尾段）。這些 flag 由 `DataFile("Set_r",...)` 從狀態檔讀入，**當前值未讀取**。

尚未做：讀當日 log 的 `Round finish`／`Wait: N min` 對照；查狀態檔裡 `AutoPlay`／`ExitGameRe`／`RandomWait`／`repeattime` 的值；判斷「每輪都 ExitGame」與 1/3 機率是否吻合。

**disposition**：open。

## 待使用者決定

- 這個頻率是你設定的預期行為嗎？（若是，結案；若不是，再開根因調查——此時才讀 log 全文，不先下理論）

## 結論（2026-10-01 後續查證）

- 每日 `ExitGame Start` 次數：09-30＝138、10-01（至 19:46）＝134；10-01 在 10~13 點每小時只有 2 次（腳本正常運作期間），其餘時段每小時 6~10 次。
- 原因：`GFTitle()` 的 `tmp>25` 重置（`GirlsFrontline.lua:212-218`）——卡住時每 25 輪 `GFExitGame()` 一次。**不是**主流程尾段 1/3 機率那條路徑。
- 前面「可能是 `ExitGameRe`＋`RandomWait` 設定所致」的推測**不成立**。

## 第 34 輪（12-05 23:05 → 12-06 09:22，唯讀）
- `ExitGame Start` 6 次：23:42、04:36、08:11 是 `GetShareD` 流程裡固定的重開（`GirlsFrontlineInfoRoom.lua:92`）；05:30 是 TimeLimit（定時停止設計）；失敗引起的只有 07:33、07:40（見 combatpagefail item）。

## 結案（2026-12-07，game-fix --all）
狀態行已記「已回答：不是預期行為，是卡住迴圈的症狀」，後續追蹤由 todo-gftitle-no-escape-for-unknown-dialog 承接；本項無待辦，封存。12-06 ExitGame 的成因另見 todo-combatpagefail-factorypagecheck-repeat-1203（大廳凍結）。
