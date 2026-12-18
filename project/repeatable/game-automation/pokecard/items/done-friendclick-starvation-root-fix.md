# `pokecard-friendclick-cross-account-starvation-root-fix` Contract：status_time確認閘bug根本修復

**狀態**：已完成（O1+O2 GREEN，O3待process真正重啟）
**記錄日期**：2026-09-14（五續）

## 內容

累積到3個跨帳號飢餓真實案例後，使用者以「處理每日任務收取失敗的問題，實際上兩個帳號都確認收取成功才算完成」重新觸發`/project-run`，接手處理這個一直被deferred的結構性問題本身，而不是再繼續墊高timeout預算。這份Contract風險等級比先前所有Contract都高（涉及重新設計已經過3輪Contract、多輪QA審核才穩定下來的`friend_click()`核心40-loop邏輯）。

QA計畫審核3輪（round1 CHANGES REQUIRED 5項缺陷含過期行號、抽樣方法論混淆；round2 CHANGES REQUIRED narrow，item4b倒因為果推論錯誤；round3 APPROVED）。

**O1最重要發現（F1，真實bug）**：`handle_friend_click()`的`FRIEND_CLICK_TIMEOUT`逾時判定用`acc["status_time"]`，這個欄位只在帳號第一次進入`FRIEND_CLICK`狀態時設定，且只在`BackTitle`3次確認**成功**時才會被重設——若`friend_click()`本體（40-loop）已經成功`return True`，但緊接著3次`BackTitle`確認全部失敗，`status_time`維持舊值不變，下一輪tick會用舊時鐘誤判逾時，把已經完成的40-loop工作整個丟棄。另發現（F2）Contract自己引用的「796秒」樣本是引用錯誤，正確數字是637秒。

**O2修復**（commit`84489fd`）：`handle_friend_click()`——`friend_click()`回傳True後立即重設`status_time`（BackTitle 3次確認之前）；`SECONDARY_TIMEOUT`：780→840秒；`_open_others_collection_and_process()`新增40-loop耗時監控log。明確不採用調降40次迭代上限的方案（F6/F9已論證風險不成比例）。

O3維持RED，需process真正重啟才會載入。

## 已搬至（2026-12-05 領域規則掃描）

- agent/AGENT.md 規則 17（重複出處）
