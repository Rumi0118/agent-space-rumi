# TODO — account2「home timeout -> STATUS_EXIT」+ 先前的`EnterGame retry missing`，新訊號未查證（2026-09-27發現）

## 現況

09-27某輪，15:19:31出現`EnterGame retry missing: ['account2']`（代表account2的遊戲視窗一度找不到、被迫重新尋找/啟動），隨後account2連續5次tick停在`home`狀態（15:22:08-15:25:26，約3.5分鐘），15:25:26觸發`account2 home timeout -> STATUS_EXIT`，緊接著log印出`account2 self_pvp EXIT before win_target -> retry ENTER`（代表`handle_exit()`對`self_pvp`目標、且未達`win_target`就退出的帳號，有專屬的重試邏輯，會轉回`STATUS_ENTER`而不是真的結束）。

## 待查證（尚未確認，不是結論）

1. 「home timeout」對應的常數是`HOME_TIMEOUT`(20分鐘)還是其他——這次只間隔約3.5分鐘就觸發，遠低於20分鐘，代表`status_time`很可能不是在這次進入`home`狀態時才重設，而是承接了更早（可能是`EnterGame retry missing`那次帳號真正消失的時間點）就存在的舊時間戳——沒有逐行核對`handle_home()`程式碼，不確定實際判斷邏輯。
2. `EnterGame retry missing`本身代表什麼問題（帳號視窗被關掉？MUMU模擬器本身有問題？CRD畫面暫時抓不到視窗座標？）——沒有查證，純粹記錄這行log出現過。
3. 跟同一天稍後的`PersonalEnterLimit: CRD gone`（[todo-personalenterlimit-crd-gone-runpool.md](todo-personalenterlimit-crd-gone-runpool.md)）、`mail_receive`卡住（[done-mailreceive-claimallmail-confirm-not-found.md](done-mailreceive-claimallmail-confirm-not-found.md)）是不是同一次連線/視窗不穩定的不同表現——**沒有證據前不假設有因果關係**（方法論5），這三者發生在同一天但相隔數十分鐘、涉及不同函式，關聯性薄弱。

## 更正（同一天稍後發現）：`self_pvp EXIT before win_target -> retry ENTER`這行log不是本項該查的新現象，是既有修復的驗證訊號

另一個Claude session提醒「查東西前先搜`TODO.md`全文」後，回頭搜才發現`workflow-backup/TODO.md`裡「PokeCard: self_pvp handle_exit 卡死缺乏夥伴斷線恢復」這條（2026-09-06事故+2026-09-06/09-07修復，commit`29885df`+`4766f34`）**一直在等的就是這個訊號**——該項Notes明寫「還沒被真實情境觸發過，這條先留著等下次PokeCard觸發HOME_TIMEOUT強制退出時查detail log確認帳號真的回ENTER而非停在idle」。這次(15:25:26起)正是那個等待中的驗證案例：account2觸發`home timeout`→正確印出retry-ENTER訊號→15:26:05起連續多輪`account2 enter`，確認真的回ENTER而非卡idle。**已對照TODO.md該項核對，並將其勾選為完成**（commit`0c833eb`）。

這代表本項待查證第1點裡「`home timeout`為何只等3.5分鐘就觸發、`status_time`是否承接舊時間戳」這個推測，跟這個既有修復無關——`handle_exit()`的retry-ENTER邏輯是**觸發之後**的正確收尾行為，不是需要修的bug；真正還沒查的只剩「`home timeout`本身為何被觸發」這個上游原因（即本項待查證第2點的`EnterGame retry missing`），這部分依然open。

## 待裁示

`self_pvp EXIT before win_target -> retry ENTER`這條線已經定案（既有修復的正常驗證，見上方更正）。剩下未查的是`EnterGame retry missing`/`home timeout`觸發本身的上游原因，優先度不高（帳號最終有自行恢復，沒有卡死），純記錄，未修復，未深入追查。


### 裁示結果(2026-11-10)
- 使用者在第 2 輪回答「以積極處理方向來說該怎麼規劃」→ 沒有選不處理。做法見 todo-phase-b-round2-active-plan-20261110.md 對應家族段：先唯讀查事實（原始碼逾時出口＋10-30 以後 log），有近期證據才排進階段 C，沒有證據只記最後發生日，不新增機制。此項 待裁示 視為已裁示。

## 2026-12-15 /game-fix --all pokecard（依 11-10 裁示：查原始碼與 10-30 以後 log）
- 10-30～12-14 沒有 `home timeout -> STATUS_EXIT`；`EnterGame retry missing` 最後 12-08（走重試）。本項症狀最後發生日 09-27。
- 沒有近期發生證據 → 本輪只記最後發生日，不新增機制。
