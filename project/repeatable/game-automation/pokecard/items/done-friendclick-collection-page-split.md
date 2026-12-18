# `friend_click()`收藏頁PAGE-based STATE設計補完（拆成兩個真PAGE step）

**狀態**：已完成（O1+O2 GREEN，O3 待下次真實排程驗證）
**記錄日期**：2026-09-20

## 內容

使用者看完`friend_click()`程式碼後指出設計缺口：第二個FLOW step「`OpenOthersCollectionAndProcess`」的`check`寫死`lambda: False`，等於STATE系統完全沒有機制能偵測「畫面飄到非預期的地方」，是2026-09-20兩次即時卡住事故（記錄於[todo-remote-screen-frozen-card-detail-view.md](todo-remote-screen-frozen-card-detail-view.md)）之外、獨立但直接相關的問題。**本Contract明確定位為設計補完，不是根因修復**——不解決今天卡在卡片預覽畫面的事故本身（根因仍待查證）。

QA計畫審核4輪核准，逐輪逼出三個具體要求：①resume-skip路徑稽核（拆分後`detect_stage()`可能判定`idx=1`，讓`ProcessFriendQueue`被單獨呼叫、繞過原本只在`EnterFriendListEntry`的`backtitle_ok`安全閘）；②`EnterOthersCollectionPage.action()`回傳值必須維持non-fatal語意（不論`pic_click`成功與否都回傳`True`，不得寫成`return common.pic_click(...)`，否則會把一次性嘗試變成致命gate）；③`ProcessFriendQueue.action()`開頭guard①（`backtitle_ok[0]`失敗）與guard②（頁面重新確認失敗）兩種情況要分開處理，不得合併敘述。

修法：`FLOW`從2步改成3步：
- `EnterFriendListEntry`（逐字不變）
- `EnterOthersCollectionPage`（新增，真check用`1780562135525.png`，action不論導覽點擊成功與否都回傳`True`）
- `ProcessFriendQueue`（重命名自`OpenOthersCollectionAndProcess`，action開頭依序：①`backtitle_ok[0]`guard——False則單純回傳False，不呼叫`BackTitle`/不動`fc_dragged_total`；②guard通過才做30秒頁面重新確認——找不到才是「偵測到非預期頁面」，觸發`BackTitle`回收；其餘(a)/(b)/(c)/(d)四分支與冪等捲動邏輯逐字沿用）

執行前依`AGENT.md`P1確認PokeCard process未在跑（javaw.exe命令列無`-r`參數，非folder mode執行中）。用git-isolation手法（`git show HEAD:...`取乾淨副本→套用同一組編輯→`hash-object`+`update-index --cacheinfo`→不帶pathspec`commit`）隔離掉工作區裡其他無關WIP。commit `94f65ec`（`game-automation` repo），已push origin+nas，三方HEAD核對一致（`94f65ece18acbea06d473ebc43d68c67ff3c0a18`）。

執行過程中`workflow-backup`repo commit踩到一次共用index地雷：`git status`顯示的兩個`D `前綴檔案是別的session已暫存的刪除，第一次不帶pathspec的`git commit`意外把它們也打包進來；發現後（尚未push，安全）`git reset --soft HEAD~1`撤銷，改用**帶pathspec**的commit重做（跟game-automation repo的地雷方向相反——這裡index是別人合法的暫存內容，pathspec才是正確做法）。

**O3狀態**：尚未發生，待下次真實排程分別驗證「正常情境3步FLOW不卡不變慢」跟「若真的再遇到非預期頁面，`ProcessFriendQueue`確實觸發`BackTitle`回收」兩種情況；若都沒遇到第二種情境，記為「未觸發，無法判定」，不算失敗。

完整推導過程、O1五項scope逐一核對、7種情境書面模擬走查見 `plans/pokecard-friendclick-collection-page-split/pokecard-friendclick-collection-page-split.md` Evidence 段落。
