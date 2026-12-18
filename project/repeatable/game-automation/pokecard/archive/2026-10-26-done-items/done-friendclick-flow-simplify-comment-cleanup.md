# friend_click() 換頁簡化 + 全檔案歷程註解清理

**狀態**：已完成
**完成日期**：2026-09-21

## 內容

使用者直接指出兩件事：(1) `friend_click()`的換頁FLOW（`EnterFriendListEntry`+`EnterOthersCollectionPage`）比需要的複雜，給了一個範例風格要求簡化成單一step；(2) PokeCard.py塞爆了一大堆Contract修復歷程敘事註解（最誇張的區塊18行純註解才開始寫第一行code），要求搬到本專案目錄後刪掉，並避免以後再發生。

Contract：`plans/pokecard-friendclick-flow-simplify-and-comment-cleanup`（2輪計畫審核通過）。

- **O1**：窮盡枚舉全檔案（1469行）36個歷史敘事註解區塊（121行）。執行過程中發現第一輪anchor pattern本身有漏洞（漏抓不含「修復/事故」字樣的舊敘事），擴大pattern後補上。
- **O2**：27個區塊精簡回方法論1的一行指標格式；其中6處沒有對應Contract檔案的舊「F#」/「獨立review」敘事，全文搬進新建的`CODE-COMMENT-ARCHIVE.md`才刪除。
- **O3**：`friend_click()`換頁FLOW合併成單一step，風格比照使用者範例。書面模擬走查證明`backtitle_ok[0]`guard（F10/`43b1ad1`防線）在合併後action最前面依然是resume-skip與recover-失敗兩條路徑的第一道防線；誠實記錄一個行為取捨（中繼狀態不再跳過`recover()`）。
- **O4**：`AGENT.md`新增規則9a（收工前要實際跑grep核對，不能空泛宣稱）；`sikulix-maintain-method`方法論1新增案例2記錄「規則存在但沒被檢查」這個具體教訓。

執行過程中發現`PokeCard.py`工作區有大量使用者自己的未commit WIP（`pool_target`等樣板圖替換、`self_pvp_win`旗標互換、`friend_click()`拖曳段落自行加大wheel幅度等），用HEAD快照隔離手法（`git show HEAD:path`→scratchpad重放同一組edit→diff核對差異剛好等於原始WIP→git plumbing隔離commit）確保這份WIP完整保留，未被覆蓋或誤commit。

## 過程中的意外與修正

執行途中`git commit`（未加pathspec）意外把另一個並行session在Nikke專案已`git add`的兩個檔案刪除也一併commit掉，發現後立刻用一個新commit逐字還原這兩個檔案（不是reset改寫已push的歷史），讓那個session之後可以自己決定要不要重新刪除。

## 驗證

`grep -c "^def "`：HEAD 51 → 修改後49（差2，與O3合併掉2個nested函式吻合）。O1同一套pattern執行後重新掃描，確認全檔案0個剩餘>1行的歷史敘事區塊。完整Evidence（含36區塊逐一列表、O3三點模擬走查全文）見Contract檔案。
