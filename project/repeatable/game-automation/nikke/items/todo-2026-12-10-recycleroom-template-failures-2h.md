# 回收室（RecycleRoom）樣板連續失敗，單段耗時約 2 小時

## 症狀（2026-12-10 /game-log-review，只記事實）
- 05:30:22 `RecycleRoom_Start` → 07:30:28 第三次 `RecycleRoomUpdate_WhileForceBreak`，約 2 小時（12-09 同段正常時整個早班僅 2h13m）。
- 失敗樣板：`1753454920453.png`（05:33–05:35 連 4 次）、`1753454523555.png`、`1754740118338.png`、`1753454862074.png`、`1753454892221.png`、`1753454909757.png`；`WhileForceBreak` 於 07:03:11、07:18:18、07:30:28 各一次。
- 各子區塊起訖：Elysion 05:30、Missilis 05:36、Tetra 05:37、Pilgirm 06:08、Abnormal 06:17、Att 06:18、Def 07:03、Sup 07:19。
- 與 10-20 舊 item `done-2026-10-20-recycleroom-1753454920453-failed-x10.md` 同一張樣板；舊 item 已標 done，現象再現，未確認是否同根因。
- 規則 19：`WhileForceBreak` 是否導致當天內容重跑／沒完成，尚未查。

## 待辦
- `/game-fix` 處理：先看 `Detail\053343_1753454920453.p.png` 等截圖判斷畫面（遊戲改版？載入慢？），再決定重抓樣板或改 state flow（規則 18）。逾時只能復原重試（規則 10）。

## 12-10 12:50–13:01 單跑（/game-fix --all）
- 單跑 `FrontlineBaseEnterBase()` → `FrontlineBaseRecycleRoom()`：8 類 12:55:31 → 13:01 全過，每類約 36 秒（與 12-09 的 ~35 秒相同），只有 Elysion 前一次 `Failed: 1753454523555.png`（進入鈕，已在房內的正常 fallthrough）。12:50 單跑 ExitAPP 後 13:01:44 放鎖。
- 結論：現行程式碼可正常完成，12-10 05:33 起卡在「循環室入口彈窗（活動區 NO SIGNAL，進入鈕按了沒反應）」判斷為暫時性（遊戲／網路），程式碼未改。保持 open 觀察：再出現同症狀才處理（需 log 的 `detect Enter_recycle_room` 反覆＋Detail 截圖停在彈窗）。

## 12-10 14:10 截圖比對補充（/game-fix --all，用 SikuliX Finder 對失敗截圖量分數）
- `Detail\053343_1753454920453.p.png`（05:33 Elysion 失敗當下）：畫面是「循環室」入口彈窗（進入鈕在），進入鈕樣板 `1753454523555.png` 在這張圖上分數 **0.977**（位置 1068,889）→ 樣板沒問題，是**進入鈕點了沒反應**，彈窗一直停著，flow 重複 `detect Enter_recycle_room` → 再點 → 再失敗（05:33–05:36 四輪）。
- 同一類畫面：04:24 GetHeart 失敗截圖 `042406_1734404996833.p.png` 是「指揮中心」入口彈窗，進入鈕同樣 0.977 配得到、活動區同樣是 `NO SIGNAL` → 04:21–05:07 GetHeart 的 46 分鐘與 05:30–07:30 回收室 2 小時是**同一現象（入口彈窗的進入鈕按了不進去）**，發生在同一段早晨時間（04:24～07:19），中午 12:55 單跑一次通過。
- 未判定：為什麼按了沒反應（候選：彈窗活動區 `NO SIGNAL` = 遊戲連線／資源載入未完成，進入需要連線；與 click_away 無關，因為同圖的樣板已被點到）。需在再次發生時於 `detect Enter_recycle_room` 第 2 輪起補截圖＋log 進入鈕點擊次數，才能區分「連線慢」與「點擊沒送進去」。

## 2026-12-14 早班再現（/game-log-review，唯讀）
- RecycleRoom 05:44:31 → PVPNew_Start 06:27:49，約 43 分（12-13 同段約 7 分）。
- `Detail\061027_1753454892221.p.png`：「循環室」入口彈窗、活動區 `NO SIGNAL`、票 5/5、`進入` 鈕在但沒進去 — 與 12-10 同一畫面。
- `WhileForceBreak` 兩次：06:11:14（Att 段）、06:23:00（Def 段）。`common.StepsRun` 跑滿 5 次即放棄往下，Att／Def 今早視為沒做；「用次數放棄」抵觸 game-fix 規則 10／19。
- 同早 GetHeart 04:25→04:46 `PeopleCheck fail` ×3 後 `FailStreakBreak`（12-10 補充認定的同一類入口彈窗現象，本次未開 GetHeart 截圖確認）。
- 構想（未改碼、未驗證）：(a) 放棄出口改成復原後重試（規則 10）；(b) 入口彈窗按了不進去且卡住時走「ExitAPP 重開再繼續」（使用者 12-11：「原本卡住一定時間不是會重開機然後繼續」）。重開能否解掉 `NO SIGNAL` 尚無證據。


## 2026-12-14 `FrontlineBaseRecycleRoomUpdateNew` 接主流程

- 13:27:49～13:33:18 八類都走到升級鈕，無 retry。開窗時持有量 39／6／24／20／41／14／13／11（都不到 50），所以這一輪看不出等級提升。
- 尚未確認：材料夠時按下升級後等級有增加。
- 通過條件除了事件天數，也要看 log 沒有 `StuckReopen`。

觀察檢查：起算=2026-12-15 天數=5 事件=FrontlineBaseRecycleRoom_Sup
