# 09-16 `FrontlineBase_PeopleCheck fail` 連續重試兩輪

**狀態**：待辦（open，快速掃描留紀錄，非逐行根因調查）
**發現日期**：2026-09-17

## 內容

09-16 23:19:17~23:22:00（15 次）、23:25:20~23:28:00（12 次），`GetHeartStep`→`PeopleCheck fail` 反覆直到 `WhileForceBreak` 強制跳出，沒有卡死，但頻率偏高，值得懷疑判斷用的樣板圖或流程跟目前畫面對不上。

**跟 [[todo-2026-09-16-run-silent-termination]] 的關係**：兩者發生在同一輪 run（23:07:57 起）裡，這裡記錄的症狀（23:19-23:28）比那邊記錄的 RecycleRoom 卡死中止（00:05-01:33）早發生幾小時。**這次剛好同一輪 run 裡先後發生，沒有 log 證據顯示其中一個直接造成另一個，先分開記錄，不假設因果關係。**

## 2026-10-02 追加：持續重現，且量化了頻率（`/game-log-review nikke` 例行檢查）

10-01～10-02 三輪 run、六次 `FrontlineBaseGetHeart()` 呼叫的逐行解析：同一輪 run 的**第一次呼叫** `PeopleCheck` 成功 9~10 次（失敗 3~4 次），**之後的呼叫** 12~13 次裡成功 0~1 次、其餘全是 `PeopleCheck fail`（10-01 run2 兩次呼叫、10-02 第二次呼叫都是 13 次全失敗）。完整數字表見 [[todo-frontlinebasegetheart-finish-never-increments-loop-exhausts-cap]]。

補充的事實：
- 這個迴圈**不是靠 `PeopleCheck fail` 本身才離開**——它每次呼叫都會跑滿 13 輪（`runtime > 12`）才用 `WhileForceBreak` 離開，所以「`WhileForceBreak` 兜底跳出」在這個迴圈是正常出口（原始碼 `Nikke.py:497-507`，詳見上述 item），不能單靠這個標籤出現與否判斷頻率是否異常。
- 2026-06-25 的舊 log（NAS 封存根目錄 `\\192.168.14.14\OldData\00 Old Game Log\Record` 底下唯一找到的 `Nikke_2026-*_Log.txt`；09-28～09-30 的封存位置這次沒有再定位）同樣出現 5 次 `FrontlineBaseGetHeartStep_WhileForceBreak`，代表這個行為至少從六月就存在，不是近期才出現。
- **這份量測仍然無法回答「連續 `PeopleCheck fail` 是因為真的沒有好友可要，還是樣板圖 `1734405028432.png` 對不上畫面」**——需要看 fail 當下的畫面。與上述新 item 是兩個各自獨立的現象/問題，沒有證據證明彼此有因果關係。

## 待辦

沒有進一步查證，優先度視使用者是否要排入 `FrontlineBaseGetHeartPeopleAsk()`/`GetHeartStep()` 相關樣板圖核對而定。若要核對，需要取得 `PeopleCheck fail` 當下的畫面（目前這個判斷式是裸 `exists()`，沒有失敗截圖）。

**2026-10-15 追加（只記事實，game-log-review）**：10-15 早上那輪 `PeopleCheck fail` 18 筆、`PeopleCheck` 成功 8 筆（`GetHeartStep` 兩段各 13 次：6／7、2／11，成功／fail）。沒有 `PeopleCheck fail` 當下的截圖（裸 `exists()`），沒有進一步分析；與 10-14 的 42 筆（run1 16、run2 26）一併是同一個未分析症狀的延續。

## 2026-12-04 /game-fix
- 12-03、12-04 兩天都有 `CountReached 10`（12-03 04:39:35、12-04 04:29:21）。
- 劇情對話逾時是另一件事（選項點錯位置），紀錄在 [[todo-frontlinebasegetheart-finish-never-increments-loop-exhausts-cap]]。

## 2026-12-12 /game-fix --all 查證
PeopleCheck fail 是名單中已諮詢者灰鈕的正常 fail（12-05～12-12 共 23 次，同期多日 CountReached）；真正的諮詢失敗另由 todo-2026-12-10-getheart 追。
