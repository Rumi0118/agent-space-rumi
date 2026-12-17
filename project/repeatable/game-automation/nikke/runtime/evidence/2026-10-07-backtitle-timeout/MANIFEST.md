# Evidence — BackTitle 15 分鐘上限截圖 2026-10-07 23:08

**封存日期**：2026-10-08（本次 `/project-run` 當下）。
**觸發**：`BackTitle()` 於 10-07 撞到 15 分鐘上限（`WhileForceBreak`），當下由 `Nikke.py:154-157` 補上的診斷截圖留下一張畫面；該 png 在本機 `Detail\` 約保留 2 天後會被 `push-log.ps1` 封存，故先複製一份到此。
**本封存做的事**：只複製（不是搬移）事證與記錄所見畫面；**不判斷成因**。狀態：診斷截圖僅此一張，根因未知。
**對應 item**：`../../../items/todo-2026-10-06-backtitle-15min-timeout-after-infinitepass.md`（檔名：`todo-2026-10-06-backtitle-15min-timeout-after-infinitepass.md`）。
**計畫**：`plans/nikke-finishbattle-cap-capturepic`（O5）。

## 來源

- `230805_BackTitleBreak.png` ← `D:\Dropbox\ImageShare\Dropbox\Game\Ankulua\0AutoLog\Detail\230805_BackTitleBreak.png`（原檔保留不動，複製而非搬移）
  - 檔名時間：`230805`（10-07 23:08:05 起；檔案 mtime 2026-10-07 23:08:06.866）
  - 複製前（來源）：2236991 bytes，sha256 `daf70b819f1a14e1da3582e2ec367ab1d09822d55e3f927a164235c5a9766542`
  - 複製後（本資料夾）：2236991 bytes，sha256 `daf70b819f1a14e1da3582e2ec367ab1d09822d55e3f927a164235c5a9766542`（逐字相同）
  - 複製後來源檔仍存在，sha256 仍為上列值（未變）

## 擷取時間與主 log 對照

`Nikke.py:154-157` 的執行順序是 `CapturePic` → `ExitAPP` → `savelog`，所以截圖時間對應 `ExitAPP_Start`（23:08:06），而 `BackTitle_WhileForceBreak` 實際記在 23:08:14，晚約 8 秒。主 log 為新到舊排列。

`D:\Dropbox\ImageShare\Dropbox\Game\Ankulua\0AutoLog\Nikke_2026-10-07_Log.txt` 第 227、228 行原文（開檔核對後逐字貼入）：

```
23:08:14_BackTitle_WhileForceBreak
23:08:06_ExitAPP_Start
```

## 畫面內容（已用 Read 開啟該 png 後，只寫看得見的）

- 視窗標題列顯示「Chrome 遠端桌面 - ASUS-BX303U」；其內為遊戲視窗「勝利女神：妮姬」；下方遠端桌面工作列時鐘顯示「下午 11:08」「2026/10/7」。
- 遊戲畫面標題為「諮詢」，為諮詢清單頁，上方分頁為 ALL，右側篩選顯示「追蹤妮姬」。
- 清單區按鈕下方可見一個灰色的「諮詢次數」欄位，數字為「0/10」。
- 清單為多列妮姬卡片（每列 3 張，可見前 5 列，最後一列被截斷）；前 3 列各張顯示 `RANK` 數值與「COMPLETE」「CASE CLOSED」字樣、好感進度 20/20；第 4 列起部分為 8/20、0/20，未見 COMPLETE。
- 左下角可見「返回」與首頁圖示按鈕；右下角可見「花絮鑑賞會」按鈕。
- 沒有看到彈窗、載入中轉圈或錯誤訊息。

以上僅為畫面所見；不據此推論為何 `BackTitle()` 會在此畫面撞上限。

## 狀態用語

診斷截圖僅此一張；根因未知；效果未驗證。本資料夾只放工作區，不 commit，待使用者決定。
