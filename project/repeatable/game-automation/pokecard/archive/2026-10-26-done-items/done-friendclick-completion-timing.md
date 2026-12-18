# `friend_click()`成功後單次確認閘bug修復（post-success timing fix）

**狀態**：已完成（O1+O2 GREEN，O3 RED——後續於2026-09-13三續真實驗證GREEN）
**記錄日期**：2026-09-13（續）

## 內容

`friendclick-page-flow`部署後第一次真實排程仍逾時。逐行核對log起初誤判「兩帳號都是佇列沒做完」，QA計畫審核第一輪CHANGES REQUIRED：直接查磁碟發現`FCDone`截圖確實存在，推翻前提。還原真正機制：`friend_click()`成功後只有巢狀`if BackTitle(acc):`區塊內才會重設`status_time`，account1這次`BackTitle()`疑似沒趕上10秒視窗，成功進度被整個丟棄。

第二版修法（提前重設status_time）第二輪送審，QA指出邏輯上無法達成目標——佇列清空後任何重呼叫`friend_click()`結構上只會`return False`，提前重設只是延後780秒後再次必然發生的逾時。

重新設計為「`BackTitle(acc)`確認改成有界重試（3次、間隔3秒）」，直接針對「這唯一一次機會」提高成功機率。第三輪核准。O2執行：`handle_friend_click()`的BackTitle確認改有界重試（commit`0fb9a1b`）。執行後審核PASS。Contract拆3個commit：`3765da4`→`34a72c1`→`4280cdb`。

這是「成功後單次確認閘」pattern的第一個確認案例，後續升級進`sikulix-maintain-method`Pattern 1。
