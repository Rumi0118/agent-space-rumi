# F7 根因確認 + 撰寫修復（三輪獨立審核，尚未實跑）

**狀態**：已完成（修復草稿階段；實際部署見另一則`done-f7-deployment-verified`）
**記錄日期**：2026-09-03（同日續）

## 內容

使用者要求「永久修復」F7，不接受「先記錄不處理」。用PowerShell直接截圖家用機螢幕（不需semaphore），拿到直接視覺證據：account1卡在卡片詳細畫面、account2卡在「火箭隊的野心」活動畫面，都不是標題畫面。用grid overlay技巧精確定位兩個畫面的X關閉鈕座標，裁出兩張新樣板圖。

第一版修復（加`HOME_TIMEOUT`用`status_time`追蹤）獨立審核第一輪抓到致命設計缺陷：`BackTitle()`內部escalation每次觸發都會重設`status_time`，外層timeout形同虛設。改用獨立的`acc["home_since"]`欄位重新設計。第二輪審核抓到`RebootRemote()`+`EnterGame()`重連可能耗時逼近甚至超過20分鐘額度的問題，修正為`BackTitle()`觸發重開機時同步重設`home_since`，樣板圖相似度拉到0.96。

使用者當場指正把「code review過關」講成「已完成」——這是本專案第一次記錄的措辭紀律教訓。
