# 10-22 `CloseRemoteChrome()` 迴圈疑似跑約 20 分鐘（13:53→14:13），主 log 完全無行

優先級：**高**（2026-10-26 使用者指定：已建好、尚未收尾）

**狀態**：待辦（open，僅記錄事實）
**發現日期**：2026-10-22（`/game-log-review nikke`）

## 事實
- 主 log（新→舊）：`13:52:33 InfinitePass_enter check` → 無任何行 → `14:14:23 ExitAPP_Start` → `14:14:32 Balalink_Start`。其間**沒有** `InfinitePass_check sign`、沒有 `Infinite Enter`、沒有 `BackTitle_WhileForceBreak`。
- Detail log：`13:53:xx`～`14:13:00` 每約 7.5 秒一輪規律成對探測：`[find_all] Found: P(1780491282640.png) S:0.8 count:1`、`[exist] Found: P(1782040338310.png) T:54,0`（共約 160 筆 `1782040338310`）；`14:13:00` 最後一筆為 Not Found。
- 原始碼 `Nikke.py:216-223 CloseRemoteChrome()`：`while not exists("1780493586634.png")`，迴圈內 `find_all(1780491282640)` 逐個 click、再 click `1782040338310`，**迴圈本身沒有次數／時間上限**。`InfinitePass()` 在 `:260`、`:269` 兩處呼叫。
- 此區間**沒有任何截圖**（探測為 exist／find_all，不截圖）；最近的畫面為 `135110_1780481669791.p.png`（13:51，遊戲停在大廳）。
- `14:14:23` 為何進入 `ExitAPP()`：主 log 沒有對應 label，**未判定**。

## 不能說
- `1780493586634.png` 為何 20 分鐘沒出現、被反覆 click 的目標是什麼：沒有畫面證據。
- 是否與 [[done-1780481669791-infinitepass-location-lead]]（13:51 該圖 wait-Failed）因果相關：**不能說**。

## 待裁示
1. `CloseRemoteChrome()` 要不要加上限／失敗截圖（需過 sikulix-maintain-checklist 群組 3、4；此函式 PROJECT.md 標記無 item）。

## 2026-10-22 /project-run 追加（迴圈上限，plans/nikke-closeremotechrome-loop-cap）
**事實**
- `Nikke.py` `CloseRemoteChrome()` 新增 7 行（刪 0 行）：`:218 tmp=0`；`:220` 指標註解；`:221 tmp=tmp+1`；`:222 if tmp>10:`；`:223 savelog(1,'CloseRemoteChrome','WhileForceBreak')`；`:224 common.CapturePic(...+"_CloseRemoteChromeWhileForceBreak")`；`:225 break`。沿用 `FriendSendGift`（:660-667 改動前行號）同型慣例。其餘內容與改動前逐字相同（含工作區其他未 commit 修改）。
- 診斷截圖實際檔名：`common.CapturePic` 取 `item[0:22]`（`libs/common.py:208`），故存為 `HHMMSS_CloseRemoteChro.png`，不是完整字串。
- 輪數對照：10-22 13:49 該次呼叫 1 輪；約 13:53（首筆觀察 13:53:31）起連續約 158 輪（Detail 共 159 行 `1780491282640`，含 13:49 那 1 行）。NAS 封存 10-01～10-20 共 76 次呼叫、本機 10-21 4 次、10-22 13:49 1 次，皆 1 輪（max_rounds=1）。
- 檢查：Jython 可編譯（before／after COMPILE_OK，刻意縮排錯誤的負向對照 IndentationError）；diff 恰 7 個新增行、0 個刪除行。
- 行號位移：改動後 `CloseRemoteChrome` 之後各行號 +7，PROJECT.md §3 CODE INDEX（本函式記 213，起草前即已過期，實際 216）與 §9 既有列行號未更新，defer 至下次整表 CODE INDEX 重生。
- 已部署於工作區、Jython 可編譯、尚未被真實排程執行、效果未驗證；game 倉 `Nikke.py` 未 commit，待使用者決定。

**不能說**
- 14:13 之後是迴圈正常結束還是被中止：未判定。
- 迴圈 20 分鐘的成因（`1780493586634.png` 為何一直未出現）：未判定，未調查。
- 脫離後 `InfinitePass()` 後續步驟（`InfiniteEnter()`、`BackTitle()`）能否恢復：未驗證。
- 上限 10 輪（約 75 秒，以每輪約 7.5 秒估算）是否為合適值：未驗證，取值依同檔慣例與「正常 1 輪」，非由資料推導。

**待裁示**
1. 是否 STATE FLOW 化：既有 audit（`plans/nikke-flow-state-candidate-audit`）判為遠端連線層、N/A；本次未做（checklist 群組 2、8）。
2. 上限 10 的取值（約 75 秒）是否合適。
3. 是否調查 20 分鐘成因（需下一次異常的畫面證據；此次起上限觸發會留 `HHMMSS_CloseRemoteChro.png`）。

## 裁示結果（2026-11-09，重新載入新版 /game-fix 後統一詢問）
使用者回答：「不加」（不再加回 CloseRemoteChrome 次數上限）。結論：維持沒有上限，之後再出現再開新的；本項 disposition＝accept（不修）。

## 2026-12-04 /game-fix --all nikke 現況
11-09 裁示 accept（不修）之後，12-02～12-04 主 log 沒有同類紀錄。維持現狀。

## 2026-12-12 結案
依 11-09 裁示 accept（不修）；12-02～12-12 無同類紀錄。
