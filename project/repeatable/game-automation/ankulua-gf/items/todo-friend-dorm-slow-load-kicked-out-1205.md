# 好友宿舍載入慢時被退回自己宿舍（電池／讚拿不到）
- 症狀：`LivingRoomVisitFriendClick` 後認不到 `LivingRoomVisitFriendNext`，內圈呼叫 `GFLivingRoomEnter(New)`，GFTitle 把好友宿舍退掉，反覆循環。
- 證據：Detail log 2026-12-05 03:06–04:52（舊函式，約 1h48m 才拿到第 1 個電池）、22:29／22:31（新函式）。
- 對照：22:53 同版本成功時，點擊到下一步約 10 秒；現行容忍約 12–13 秒。
- 尚缺：慢的那次畫面長什麼樣（成功那次右下有載入圈）。下次動手先抓這段畫面。
- 位置：`GirlsFrontlineLivingRoom.lua` 好友電池迴圈 `while (not exists("LivingRoomVisitFriendNext.png",10))`。

## 第 34 輪 log review（2026-12-06 查到 09:22，唯讀）
- 正式排程（新函式 `GFLivingRoomEnterNew`）02:09:00→04:03:27 跑完：好友電池 10/10（03:51:32）、點讚 20/20（04:01:15）、完成標記已記。實際耗時約 1h54m。
- 同一輪退回現象仍大量發生：`RunFlow unknown stage` 33 次、`VisitFriendClick` 32 次，只拿到 10 個電池；02:11→02:41 與 02:44→03:42 沒有任何電池。
- 典型一圈：02:13:24 FriendClick → 02:13:42（18 秒）復原 → GFHelpMode → GFTitle 按返回 → 重進，約 2 分鐘。
- `Wait_LivingRoomVisitFriend` 快照 7 次；0227 畫面是自己的第1宿舍、參觀面板沒打開。
- 同時段 PokeCard 在同一台 PC 跑（截圖 02:40–03:17），只是時間重疊；失敗在它之前就開始了。

## 2026-12-06 game-fix --all 處理（新函式已接進主流程，進入觀察期，尚未結案）
- 成因（離線比對證據）：好友宿舍／參觀面板載入約 10 秒，舊迴圈每圈 GFLivingRoomEnterNew，畫面「認不得」就走 GFHelpMode 退標題，才被踢出。
- 做法（裁示「同上輪做法」）：另建 `GFLivingRoomVisitFriendNew`（state flow：inRoom→panel→inFriend；好友列滑動時點了沒進就重點，最多 3 次）、`GFLivingRoomRecoverNew`（認不得先等最多 20 秒再退標題）；舊內嵌程式碼從 `GFLivingRoomGo` 友人電池迴圈換成呼叫新函式。
- live 證據：單跑 A 自己宿舍→好友 19s、C 面板已開 0s、B 面板在訪客頁→好友 14s（截圖在好友 rocket85 宿舍）；接線後最終版單跑：友人迴圈連續 13 次拜訪、點讚 13 次，無 RunFlow fail／無被踢出。
- 觀察期：接入日 2026-12-06 起連續 5 個排程日 log 看到宿舍電池 10／讚 20 且無 `RunFlow unknown stage` 後接 GFHelpMode，才晉升（移除舊版、正名）。
- 無 commit 備份；known-good 快照 `D:\GameKnownGood\GF\2026-12-06_1131`。
## 2026-12-08 觀察期
- 本日 `LivingRoomGo end` 3 次。14:31:57 重載後尚未走到宿舍段；觀察期未滿，維持 open。
