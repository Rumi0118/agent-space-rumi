# `FrontlineBaseGetHeart()` 每次呼叫必跑滿 13 輪：`finish` 計數永遠不會增加，每日完成鎖無法設定

**優先度**：高（2026-10-26 使用者裁示：新函式已建、尚未收尾）

**狀態**：進行中（open；2026-10-18 15:xx 起新版已接上正式流程，**等 10-19 排程實跑驗證**；下方 2026-10-02～10-15 的「未動手」記載是當時狀態，現況以本段為準）
**發現日期**：2026-10-02（`/game-log-review nikke` 例行檢查時，從 `FrontlineBaseGetHeartStep_WhileForceBreak` 標籤反查原始碼發現）

## 目前狀態總覽（2026-10-18，下午）

**程式（`Nikke.py`，遊戲 repo 未 commit）**
- 新增 state flow 版：`FrontlineBaseGetHeartEnterList`／`ClickCounsel`／`ClickConfirm`／`PeopleAskNew`／`StepNew`（`FLOW` 四步＋`common.run_flow(FLOW, lambda: None)`）／外層 `FrontlineBaseGetHeartNew`。
- 外層：計數檔 `FrontlineBaseGetHeartCount`（`CheckDailyFinish` get／increase，只在 PeopleAsk 確認處理完才 +1）；計數 ≥ 10 → lock `FrontlineBaseGetHeart` 並 `CountReached`；連續 fail ≥ `finish + 3` → `FailStreakBreak`；`runtime > 12` → `WhileForceBreak`。
- `FrontlineBase()` 的兩次呼叫已一對一換成 `FrontlineBaseGetHeartNew()`（呼叫次數未動）；原三個函式 `FrontlineBaseGetHeartPeopleAsk`／`Step`／`FrontlineBaseGetHeart` **保留未刪**。
- `common.py` 未改；`#TMP`／`#DBG` 已清、檔尾 toggle 已還原成註解。

**實跑驗證**
- 已驗：①失敗路徑（state flow 版，第 4 次實跑）：`unknown stage` → 進入 → 每輪 `detect EnterCounselList` → 11 連 fail → `FailStreakBreak`；②成功路徑（舊結構，第 3 次實跑）：第 9 位 `PeopleCheck` → `count increased to 1`、`to 2`。
- **未驗**：經過 flow 的 `ClickConfirm`→`PeopleAsk`→`count increased` 成功路徑（今天名單前 11 位都已諮詢，沒走到）；`CountReached`＋當日鎖；5 分鐘 timeout 不計數對 `finish + 3` 上限的影響。

**根因（有 log＋截圖）**
- 原版 `finish + 1` 沒賦值、`Step()` 永遠回 False → 每次固定 13 輪，且 `FrontlineBase()` 呼叫兩次。
- 每次進名單都從第 1 位開始，已諮詢者（諮詢鈕灰）排前面逐一 `PeopleCheck fail`，所以連續 fail 長度＝當日已諮詢數、會成長；固定上限（曾用 8）會卡在可諮詢者之前，故改 `finish + 3`。

**待驗證與已知缺口**
- 明天（10-19）排程實跑看 log：`FrontlineBaseGetHeart_Start` → `unknown stage`／`detect EnterCounselList` → `PeopleCheck`→`count increased to N` → 滿 10 次 `CountReached`、第二次呼叫因當日鎖直接 `finished`；有無 `FailStreakBreak`／`WhileForceBreak`／`GetHeartAutoFail`／`PeopleAsk_WhileForceBreak`／Exception。
- 今日（10-18）計數檔為 2、實際已諮詢約 10（少算，未手動補寫）；「諮詢次數 2/10」語意（剩餘／已用）未確認。
- 移除 `FrontlineBase()` 第二次呼叫（選項 C）**未做**；原三個函式何時刪，待 10-19 驗證通過後由使用者決定。
- 遊戲 repo 的 `Nikke.py` 與新圖尚未 commit（待使用者同意）；`Nikke.py` 檔尾 Semaphore 取鎖位置前移與 `Start.` 空格移除，是本 session 稍早 toggle 單跑時改的，未還原。
- 使用者既有裁示：2026-10-18「都照你建議走／你先新建函式…」（A+B）、「按照 missionSPE 改圖那個流程…設成預設處理模式」（見 `skills/game-fix/SKILL.md`）、「Getheart幫我也改成 state flow的模式」、「原本的先不要刪掉／新的先取代上去／明天自動跑過就知道會不會正常跑完了」。

## 事實（原始碼，`Nikke.py:443-507`，2026-10-02 讀取）

1. `FrontlineBaseGetHeart()`（`:490-507`）迴圈只有一個出口：`runtime > 12` → `savelog(...,'FrontlineBaseGetHeartStep','WhileForceBreak')` + `break`。所以**每次呼叫一定跑滿 13 輪**，log 裡的 `FrontlineBaseGetHeartStep_WhileForceBreak` 是這個迴圈的**正常出口**，不是異常訊號。
2. `:499` `finish + 1` 是**沒有賦值的表達式**，`finish` 永遠維持 0，`:502` `if (finish >= 10): CheckDailyFinish('FrontlineBaseGetHeart', "lock")` 永遠不成立。`git log -S"finish + 1"` 顯示這行從 2026-07-20 的初始備份 commit（`d835f5c`）就是這樣，專案文件（`workflow-backup/**/*.md`）完全沒有提過。
3. **第二層問題**：就算把 `:499` 改成 `finish += 1`，`finish` 仍然不會增加。`:498` `if FrontlineBaseGetHeartStep():` 要成立，`FrontlineBaseGetHeartStep()`（`:463-488`）必須回傳 True；它的 True 路徑是 `if not FrontlineBaseGetHeartPeopleAsk(): return False` 之後的 `return True`，而 `FrontlineBaseGetHeartPeopleAsk()`（`:443-461`）只有 `return False`（`:448`）和函式結尾的隱含 `None` 兩種回傳——`not False` 與 `not None` 都是 True，所以 Step **永遠回傳 False**。（由程式碼閱讀推得，Python 語意為基本規則，信心高；本機無 python，**未以執行驗證**。）
4. 結果：`CheckDailyFinish('FrontlineBaseGetHeart', "exists")`（`:493`，進函式時的「今天做完了就跳過」檢查）在這個設計下實際上沒有任何地方會把它設成 True，每次呼叫都會完整跑 13 輪。

## 量測（2026-10-01～10-02，3 輪 run、6 次呼叫，`Nikke_2026-10-0{1,2}_Log.txt` 逐行解析）

| 日期 | 呼叫序 | `GetHeartStep` 次數 | `PeopleCheck` 成功 | `PeopleCheck fail` | 耗時（首個 GetHeart 相關 log → `WhileForceBreak`） |
|---|---|---|---|---|---|
| 10-01 run1 | #1 | 13 | 9 | 4 | 12.8 分 |
| 10-01 run1 | #2 | 13 | 1 | 12 | 15.6 分（內含一次 `PeopleAsk` 5 分鐘 timeout，見 [[done-frontlinebase-getheart-hang-fix-f13]]） |
| 10-01 run2 | #1 | 13 | 0 | 13 | 6.0 分 |
| 10-01 run2 | #2 | 13 | 0 | 13 | 5.0 分 |
| 10-02 run | #1 | 13 | 10 | 3 | 11.6 分 |
| 10-02 run | #2 | 13 | 0 | 13 | 4.9 分 |

觀察到的事實：6 次呼叫全部跑滿 13 輪；每輪 run 的第一次呼叫有 9~10 次 `PeopleCheck` 成功，同一輪 run 內後續呼叫成功數 0~1。每輪 run 花在這個迴圈的時間約 11~28 分鐘（run 總長約 1.8~2.3 小時）。**這份量測沒有告訴我們「後續呼叫的 12~13 次 `PeopleCheck fail` 是因為真的沒有好友可要，還是樣板圖對不上畫面」**——需要看當下畫面才能分辨，見 [[todo-2026-09-16-peoplecheck-fail-repeat]]（那邊的疑問是同一個現象的另一面，**兩邊目前沒有證據證明彼此是因果關係，先分開記錄**）。

## 2026-10-04 追加量測（10-02 傍晚～10-04，另 8 次呼叫；解析 NAS 封存檔＋本機 log）

| 日期／run | 呼叫序 | `GetHeartStep` 次數 | `PeopleCheck` 成功 | `PeopleCheck fail` | 耗時 |
|---|---|---|---|---|---|
| 10-02 傍晚 run | #1 | 13 | 0 | 13 | 5.8 分 |
| 10-02 傍晚 run | #2 | 13 | 0 | 13 | 4.9 分 |
| 10-03 run1 | #1 | 13 | 6 | 7 | 17.0 分（內含 `PeopleAsk` timeout 5.2 分） |
| 10-03 run1 | #2 | 13 | 2 | 11 | 14.3 分（內含 timeout 5.2 分） |
| 10-03 run2 | #1 | 13 | 1 | 12 | 14.4 分（內含 timeout 5.2 分） |
| 10-03 run2 | #2 | 13 | 1 | 12 | 5.3 分 |
| 10-04 | #1 | 13 | 9 | 4 | 18.9 分（內含 timeout 5.3 分） |
| 10-04 | #2 | 13 | 1 | 12 | 5.4 分 |

合計 14 次呼叫（前述 6 次＋這 8 次）**全部剛好 13 輪**，沒有任何一次提早離開，「每次必跑滿 13 輪」現在有 14/14 的樣本。

新觀察（只是觀察，不是結論）：成功次數高（6~10 次）的都出現在**遊戲日（04:00 重置）的第一次呼叫**（10-01 run1 9、10-02 早上 10、10-03 run1 6、10-04 9）；同一遊戲日之後的呼叫（含傍晚 run、10-03 的重跑）成功只有 0~2 次。這與「心意值好友詢問是每天有上限的資源」的想像相符，但**這是假想，沒有驗證遊戲端規則**。若成立，每日完成鎖設不起來的代價就是：同一遊戲日第二次之後的每次呼叫，都白跑約 5 分鐘（`PeopleCheck` 幾乎全失敗的 13 輪）；10-02 傍晚整輪 run 的兩次呼叫成功數都是 0。

## 2026-10-06 追加量測（10-04 傍晚～10-06，再 10 次呼叫）

| 日期／run | 呼叫序 | 步數 | `PeopleCheck` 成功／失敗 | 耗時 |
|---|---|---|---|---|
| 10-04 傍晚 run | #1／#2 | 13／13 | 0／13、0／13 | 6.4 分、5.1 分 |
| 10-05 run#1 | #1／#2 | 13／13 | 9／4、1／12 | 14.6 分、5.3 分 |
| 10-05 run#2（重跑） | #1／#2 | 13／13 | 0／13、0／13 | 6.2 分、5.0 分 |
| 10-05 run#3（傍晚） | #1／#2 | 13／13 | 0／13、0／13 | 9.4 分、4.8 分 |
| 10-06 | #1／#2 | 13／13 | 10／3、0／13 | 9.2 分、4.9 分 |

累計 24 次呼叫**全部剛好 13 輪**。「成功次數高的都是遊戲日（04:00 重置）第一次呼叫」這個觀察在新增 10 次裡仍成立（10-05 run#1 9 次、10-06 10 次；同一遊戲日之後的呼叫，包含 10-05 的重跑 run#2 與傍晚 run#3，成功 0～1 次），仍是觀察、不是結論。10-05 run#2（早上重跑）因為 run#1 已經在同一遊戲日做過，兩次呼叫成功都是 0，**這輪重跑的兩次呼叫共花約 11 分鐘什麼都沒做成**。

## 可能的改善構想（僅列選項，**不是這輪要做的決定**）

1. **補完計數鏈**：同時修 `:499`（`finish += 1`）與 `FrontlineBaseGetHeartStep()`/`PeopleAsk()` 的回傳值，讓成功次數真的累加。注意門檻 `finish >= 10`：10-02 #1 有 10 次 `PeopleCheck` 成功，10-01 run1 #1 只有 9 次——**單靠補完計數鏈，不保證每天都能達到 10 次而上鎖**，門檻 10 的語意（遊戲每天最多能要幾個？）也沒有查證過。
2. **連續失敗提早離開**：連續 N 次 `PeopleCheck fail` 就 break。需要先看 6 次呼叫裡 fail 是不是連續出現（`#1` 的 9 成功 4 失敗穿插順序沒有逐筆核對），否則 N 取不對會誤傷有效輪次。
3. 以上兩項都**不改變**「為什麼 `PeopleCheck` 會連續失敗」這個待查問題，只是減少失敗時的浪費。

## 為什麼列 defer，不直接動手

- `Nikke.py` 的邏輯修改要先給使用者裁示（沿用 2026-09-28「先給規劃，確定要做的才動手」模式）。
- 「正確的離開條件」取決於遊戲端語意（每天能要幾次心意值、`PeopleCheck fail` 代表「完成了」還是「圖對不上」），這些**目前沒有畫面證據**，不能只憑 log 計數就決定。
- 對照 `commands/sikulix-maintain-checklist.md`：群組 3（精準度優先於延長 timeout）——本項目不是調 timeout，但「`PeopleCheck` 連續失敗」有可能是樣板圖精準度問題，在排除前不能假設「失敗=沒事可做」；群組 5（分開記錄）——本項目只記程式碼事實與量測，不與 PeopleCheck 失敗項目編因果。

## 下一步（待使用者裁示）

1. 使用者決定是否要處理這個效率項目，以及門檻 `10`、離開條件要怎麼定。
2. 若要處理，先取得 `PeopleCheck fail` 當下的畫面（`1734405028432.png` 判斷式不成立時畫面長什麼樣），再決定修法。


## 2026-10-07 追加：又 4 次迴圈，累計 28 次、全部 13 輪

| 迴圈結束時間 | 輪數 | `PeopleCheck` 成功／失敗 |
|---|---|---|
| 10-06 22:11:16 | 13 | 0／13 |
| 10-06 22:17:19 | 13 | 0／13 |
| 10-07 04:28:36 | 13 | 10／3（當天第一次） |
| 10-07 04:34:10 | 13 | 0／13 |

事實：28 次迴圈累計全部剛好 13 輪；高成功次數（6～10）仍只出現在當天（遊戲日）第一次呼叫，之後的呼叫整輪 0 成功。本輪 10-06 22:00 run 是同一遊戲日的第二輪，兩次呼叫都是 0／13。結論與上方一致：量測事實，**未動手**，仍等使用者裁示與 `PeopleCheck fail` 畫面證據。

## 2026-10-09 追加：又 2 次迴圈，累計 30 次

| 迴圈結束時間 | 輪數 | `PeopleCheck` 成功／失敗 |
|---|---|---|
| 10-09 04:38:39 | 13 | 8／5（起點 `GetHeartEnter` 04:19:29；內含一次 `PeopleAsk` 5.2 分 timeout，見 [[todo-f13-popup-hang-rootcause]]） |
| 10-09 04:45:21 | 13 | 2／11 |

事實：30 次迴圈累計仍全部 13 輪；第一次呼叫 8／5、第二次 2／11，與先前「高成功次數只出現在當天第一次呼叫」的觀察方向一致（第二次 2 次成功不是 0）。無新因果推論；本項處置（補完計數鏈）仍待使用者裁示，未動手。

## 2026-10-10 追加（事實）

10-09 傍晚 run（10-10 00:02:18 起跑，log 寫在 10-09 檔）與 10-10 兩輪共 6 次迴圈結束，全部 13 輪：

| 迴圈結束時間 | 輪數 | `PeopleCheck` 成功／失敗 |
|---|---|---|
| 10-10 00:15:10（10-09 檔） | 13 | 0／13 |
| 10-10 00:21:24（10-09 檔） | 13 | 0／13 |
| 10-10 04:38:02 | 13 | 10／3 |
| 10-10 04:44:17 | 13 | 0／13 |
| 10-10 22:19:16 | 13 | 0／13 |
| 10-10 22:25:16 | 13 | 0／13 |

事實：累計 36 次迴圈仍全部 13 輪（10-09 review 時為 30 次；10-09 傍晚的 2 次當時因誤判「傍晚沒有 run」而漏記，這次補上）。每輪 run 第一次 10／3，其餘 0／13，與先前觀察方向一致；10-09 傍晚的兩次是 0／13（該輪第一次也是 0／13，與「高成功次數只出現在第一次呼叫」不同，只記事實）。無新因果推論；本項處置仍待使用者裁示，未動手。

**2026-10-15 補充（只記事實，game-log-review）**：10-15 早上那輪 `FrontlineBaseGetHeartStep_WhileForceBreak` 2 次（04:56:13、05:09:08），回 `Nikke.py:506-508` 確認是 `runtime>12` 的迴圈上限。第一段 13 次 `GetHeartStep`（04:29:34～04:56:01）`PeopleCheck` 成功／fail＝6／7；第二段 13 次（04:59:34～05:08:55）成功／fail＝2／11（兩段之間有 2 次 `PeopleAsk` 5 分鐘 timeout，另見 [todo-f13-popup-hang-rootcause.md](todo-f13-popup-hang-rootcause.md)，分開記錄）。與上方「每輪第一次較高、其餘較低」方向一致；本項處置仍待使用者裁示，未動手。

## 2026-10-18 追加（使用者回報「跑超過 20 次、重複兩次、只需 10 次、沒有檢查機制」）

事實（log + 原始碼，無因果推論）：
- 10-18 `Nikke.py:612-613` 連續呼叫 `FrontlineBaseGetHeart()` 兩次；call #1：13 步 = 7 成功 / 6 fail；call #2：13 步 = 1 成功 / 12 fail；合計 26 步、8 成功（使用者數到的也是 8）。
- `Nikke.py:500-501` `finish + 1` 沒賦值；`FrontlineBaseGetHeartStep()` 因 `PeopleAsk()` 只回 False/None 而永遠回 False → `finish>=10` 的 lock 永遠不觸發，每次呼叫固定跑滿 13 步（`runtime > 12`）。
- `libs/common.py:668` `CheckDailyFinish` 另有 `"get"`/`"increase"` 動作（日計數器，以 `get_game_day(ResetHour)` 為日界），目前 GetHeart 沒用到。
- 當天第二次呼叫 12/13 步 `PeopleCheck fail`，與本 item 10-15 前量測（首次 6–10 成功、後續 0–2）一致。
- 未驗證：每日上限是否真為 10、達上限時遊戲畫面長什麼樣（無截圖）；`PeopleCheck fail` 是「沒事可做」還是樣板精準度問題（checklist 群組 3）。
- 狀態：僅記錄，尚未改程式碼，未實跑驗證。

## 2026-10-18 實作進度：新函式並存，失敗路徑已實機驗證，成功路徑待驗（使用者裁示 A+B，先新建函式、實跑通過再取代）

做了什麼：
- 快照 `D:\GameKnownGood\Nikke\2026-10-18_1017`（372 檔）。
- `Nikke.py` 在 `FrontlineBaseRecycleRoomUpdateEnter` 前新增 `FrontlineBaseGetHeartPeopleAskNew`／`FrontlineBaseGetHeartStepNew`／`FrontlineBaseGetHeartNew`；原三個函式與 `FrontlineBase()` 的兩次呼叫（:612-613）未動，正式流程仍走原函式。
- 新版行為：PeopleAsk 正常處理完才回 True（AutoFail／5 分鐘 timeout 回 False）；成功時 `CheckDailyFinish('FrontlineBaseGetHeartCount',"increase")`；計數≥10 → lock `FrontlineBaseGetHeart` 並結束（log `CountReached`）；連續 8 次非成功 → 結束（log `FailStreakBreak`；8 的依據：10-18 log 最長「連續 7 fail 後仍出現成功」）；runtime>12 上限保留。**〔下午已被取代：固定 8 是錯的，改為 `finish + 3`，見下方第 2 次實跑一節與總覽〕**

實跑（toggle 只跑 `BackTitle()`＋`FrontlineBaseGetHeartNew()`，10:19 起）：
- 10:22～11:27 遠端 CMD 視窗不在，`RunCMD Fail:…nikke_launcher_hmt.exe`＋`Reboot.bat` 皆 Fail（既有已知依賴，與新函式無關）；11:28 起 RunCMD 成功，遊戲啟動。
- 11:31:46 新函式開始：計數檔 count=0、當天鎖不存在；連續 8 次 `PeopleCheck fail`，11:35:49 `FailStreakBreak` 結束（8 步，原版固定 13 步）。
- 收尾：`ExitAPP()` 單跑（11:38:13～11:38:23），無 Fail／RebootRemote；`#TMP` 全部移除、檔尾 toggle 全為註解。

未驗證（不得稱已修復）：
- 成功路徑（計數 increase、`CountReached`）與 timeout 不計數路徑。今天 8 連 fail，推測為當日已用完，但無畫面證據。需換日（04:00）後第一次呼叫實測。
- 取代原函式、移除 :612-613 其中一次呼叫（選項 C）均尚未做。

## 2026-10-18 下午 — 第 2 次實跑（12:24–12:28）與截圖發現（純事實）

- 實跑：toggle 單跑 `BackTitle` + `FrontlineBaseGetHeartNew`（含 `#DBG` 截圖），12:26:39–12:28:31 共 8 次 `PeopleCheck fail` → `FailStreakBreak`，count 仍為 0。
- 截圖（`0AutoLog\Detail\122639…122827_GH*.png`）：8 次「Before／CheckFail」是 8 位**不同**妮姬（伊莎貝爾、布麗德：靜默軌道、阿爾卡娜：命運伴侶…），每位的畫面都是「諮詢」鈕灰色＋紅色印章、「諮詢次數 2/10」，`快速諮詢` 也灰。`1734404996833.png`＝「諮詢」字樣按鈕、`1734405028432.png`＝藍色「確認」鈕、`1734405466597.png`＝右箭頭 `>`（點了換下一位）。
- 對照 04:2x 原 log：每次 `GetHeartEnter` 後從名單第 1 位開始；04:23–04:27 連續 6 次成功→第 7 位 5 分鐘 timeout；重入後 04:38 起 6 次 fail 再成功、04:43 起 7 次 fail 再成功。**fail 的長度＝前面已諮詢過的人數，會隨當日完成數增加**，不是固定值。
- 結論（有 log＋截圖對應）：固定「連續 8 次 fail 收手」會在今日已完成 8 位時，剛好卡在第 9 位（可諮詢者）之前收手，永遠到不了；上限需隨完成數成長。先前 N=8 的依據（「最長連續 fail 為 7」）只是當日當下的已完成數，不是常數。
- 修法（僅改參數，不新增動作）：`fail_limit = finish + 3`。待驗證：實跑看到第 9 位 `PeopleCheck` 成功並 count 增加（驗證 run 用 `fail_limit = 11 #TMP` 覆寫，因今日計數檔不存在＝0）。
- 「諮詢次數 2/10」語意（剩餘或已用）尚未確認，未寫成結論。

## 2026-10-18 下午 — 第 3 次實跑（12:35–12:44，`fail_limit = 11 #TMP` 覆寫）成功路徑驗證（純事實）

- 主 log：12:36–12:40 共 8 次 `PeopleCheck fail`；12:40:38 第 9 位 `PeopleCheck` → 12:41:35 `count increased to 1`；12:41:49 一次 fail；12:41:59 `PeopleCheck` → 12:42:45 `count increased to 2`；之後 2 次 fail，12:43:32 `WhileForceBreak`（runtime > 12 上限）。結束 exit code 0，鎖已釋放，無殘留 java。
- 計數器只在 PeopleAsk 確認處理完才 +1，5 分鐘 timeout 不計。計數檔現為 2，但當日實際已諮詢數推估為 10（使用者回報 8 次＋本次 2 次），所以計數檔今日少算；`FrontlineBaseGetHeart` 當日鎖未建立，同日再跑只會多花約 1 分鐘 fail。未手動補寫計數檔（無證據不寫）。
- 過程中 2 次 RobotDesktop `checkMousePosition` 錯誤（滑鼠被鎖），腳本繼續跑，非致命。
- 使用者指示「改成 state flow 的模式」：已把 Step 拆成 FLOW（EnterCounselList／ClickCounsel／ClickConfirm／PeopleAsk）＋`common.run_flow`，待實跑驗證（見下一節）。

## 2026-10-18 下午 — 第 4 次實跑（12:46–12:52）state flow 版（純事實）

- 改動（`Nikke.py`，並存的 New 函式，原三個函式與 `FrontlineBase()` 的兩次呼叫未動）：`FrontlineBaseGetHeartStepNew` 改成 `FLOW` ＋ `common.run_flow(FLOW, lambda: None)`，四步：`EnterCounselList`（check＝諮詢鈕 `1734404996833.png` 存在）→ `ClickCounsel`（check＝確認鈕 `1734405028432.png` 存在）→ `ClickConfirm`（check 固定 False）→ `PeopleAsk`（check 固定 False，action＝`FrontlineBaseGetHeartPeopleAskNew`）。外層維持 `finish + 3` fail 上限、`runtime > 12`。`common.py` 未改。
- 實跑 log（驗證用 `fail_limit = 11 #TMP`）：12:46:33 `unknown stage` → `GetHeartEnter`；其後每輪 `detect EnterCounselList`（略過進入、直接點諮詢）；共 11 次 `PeopleCheck fail` → 12:51:44 `FailStreakBreak`；`RemoteRun_lock.txt` 12:52:53 刪除，exit 0。
- **未驗證**：這次名單前 11 位妮姬全是已諮詢（灰鈕），沒有出現可諮詢者，所以 state flow 版的 `ClickConfirm`→`PeopleAsk` 成功路徑沒走到。這兩步的函式本體與第 3 次實跑（舊結構）已驗證成功的程式碼相同，但經過 flow 的成功路徑尚無 log。
- 計數檔今日為 2（實際已諮詢數更高），以 `finish + 3`＝5 為上限會在第 5 次 fail 就收手；這是今日計數檔少算造成，隔日從 0 開始時上限會隨完成數成長。
- 清理：`#TMP`／`#DBG` 已移除、檔尾 toggle 還原成註解，單跑 `ExitAPP()`（12:54）關閉遊戲。
- 待辦：下一個有可諮詢妮姬的日子，用 toggle 單跑 `FrontlineBaseGetHeartNew()`，確認 log 出現 `PeopleCheck`→`count increased`，再把 New 取代原函式。

## 2026-10-18 下午 — 使用者裁示：新版先接上、原函式保留，明天自動跑驗證

- 使用者裁示（原話）：「原本的先不要刪掉／新的先取代上去／明天自動跑過就知道會不會正常跑完了」。
- 改動（`Nikke.py`）：`FrontlineBase()` 的兩次 `FrontlineBaseGetHeart()` 呼叫一對一換成 `FrontlineBaseGetHeartNew()`（仍是兩次，未動呼叫次數）；原三個函式保留未刪。這是 state flow 版成功路徑**尚未實跑驗證**下的接上，明天排程的實跑就是驗證。
- 明天要看的 log（`Nikke_2026-10-19_Log.txt`）：`FrontlineBaseGetHeart_Start` 之後 → `unknown stage`／`detect EnterCounselList`；`PeopleCheck` 後是否出現 `count increased to N`（N 從 1 起算，隔日計數歸 0）；是否在 10 次時出現 `CountReached` 並建立當日鎖；第二次呼叫是否因當日鎖直接 `finished`；有無 `FailStreakBreak`／`WhileForceBreak`／`GetHeartAutoFail`／`PeopleAsk_WhileForceBreak`、有無 Exception。
- 風險（有依據的）：①fail 上限 `finish + 3` 的假設是「5 分鐘 timeout 以外都會計數」，若隔日出現 PeopleAsk timeout，實際已諮詢數會比 `finish` 多，上限可能略早收手，屆時看是否未達 10 就 `FailStreakBreak`；②未達 10 就收手時，第二次呼叫會重進名單再 fail 一輪（約 1～2 分鐘）。

## 2026-10-19 00:45 /game-log-review — 10-18 晚班（第一次排程實跑，新版已接上）

- 事實（`Nikke_2026-10-18_Log.txt`，run2 19:52:32～21:42:14，排程器 18:37:39 觸發 PID 21280，等 PokeCard 的 `RemoteRun_lock` 到 19:52:32）：
  - 第 1 次呼叫 19:58:05 `FrontlineBaseGetHeart_Start` → `unknown stage` → `GetHeartEnter` → `detect EnterCounselList` ×4 → 每輪 `PeopleCheck fail`（共 5 次）→ 20:02:34 `FrontlineBaseGetHeartStep_FailStreakBreak`（~4.5 分鐘）。
  - 第 2 次呼叫 20:03:38 同樣流程 → 20:06:59 `FailStreakBreak`（~3.4 分鐘）。計數檔兩次進場時都讀到 `count = 2`，全程 0 筆 `PeopleCheck` 成功、0 筆 `count increased`、0 筆 `CountReached`／`WhileForceBreak`／`PeopleAsk_WhileForceBreak`／Exception。20:07 起接 `GetRewardDefense`，整輪乾淨結束。
  - 當天 `PeopleCheck` 成功筆數：04:xx 舊版 8 筆＋12:4x 手動單跑 2 筆＝10（log 數出來的算術，非畫面證據）；與兩次呼叫都在名單頂端連續 fail 5 次不矛盾，但**未開 20:0x 的畫面截圖證實名單狀態**（`method="exist"` 探測沒有截圖）。
- 驗證狀態：失敗路徑（`finish + 3` 上限）在排程實跑確認會收手，單次耗時由舊版 11～28 分鐘降到 3～5 分鐘；**成功路徑（`ClickConfirm`→`PeopleAsk`→`count increased`→`CountReached`→每日鎖→第二次呼叫直接 `finished`）仍未驗證**，待 10-19 04:00 早班。
- 未解：「諮詢次數 2/10」語意；10-18 計數檔 2（實際 ~10）未補寫。

## 2026-10-19 22:40 /game-log-review — 新版 GetHeart 成功路徑排程實跑結果

- 事實（`Nikke_2026-10-19_Log.txt`；排程觸發，非 toggle 單跑）：
  - run1（04:06:01～06:43:46）04:20:23 `FrontlineBaseGetHeart_Start`，計數檔 `count = 0`、當日鎖檔 `not exists` → `unknown stage` → 04:20:29 `GetHeartEnter` → 04:23:36 `GetHeartStep`、04:23:40 `PeopleCheck` → 04:24:27 `count increased to 1` → 逐筆 `GetHeartStep`→`detect EnterCounselList`→`PeopleCheck`→`count increased to N`（間隔約 40～60 秒；中間 04:24:42 一筆 `PeopleCheck fail`）→ 04:32:54 `count increased to 10` → 04:32:58 `FrontlineBaseGetHeartStep_CountReached`、建立當日鎖檔 `Nikke_FrontlineBaseGetHeart_2026-10-19_Log.txt` → 04:34:01 第二次呼叫 `FrontlineBaseGetHeart finished`（偵測到鎖檔）→ 04:37:30 `unknown stage`（接後面的 RecycleRoom）。第一次呼叫 04:20:23～04:32:58 約 12.6 分鐘、第二次呼叫約 0 秒；舊版每次呼叫 11～28 分鐘、一天兩次。
  - run2（20:04:29～21:39:13）20:10:06 與 20:11:14 兩次呼叫皆 `FrontlineBaseGetHeart finished`（當日鎖檔偵測），0 筆 `PeopleCheck`。
  - 全天 0 筆 `FailStreakBreak`、`GetHeartStep_WhileForceBreak`、`PeopleAsk_WhileForceBreak`、`GetHeartAutoFail`、Exception；計數檔內容 `10`。
- 驗證判準（`game-shared-change-guard.md` §C）：計數檔／鎖檔／`count increased` 是腳本自己的狀態，**是「流程走完」的證據，不是遊戲內「諮詢次數」的證據**；沒有 04:2x～04:3x 的遊戲內畫面對照（`PeopleCheck` 成功是 `pic_click` 命中、`count increased` 由 `PeopleAsk` 回傳 True 觸發）。使用者先前回報舊版「10 次只完成 8 次」，這次沒有再回報不足。
- 未決：①原三個函式（`FrontlineBaseGetHeartPeopleAsk`／`Step`／`FrontlineBaseGetHeart`）是否刪除；②`FrontlineBase()` 第二次呼叫是否移除（現在 run1 第二次呼叫約 1 分鐘內 `finished`、run2 兩次都是 0 秒）；③「諮詢次數 2/10」語意；④失敗路徑（`finish + 3`）10-18 晚班已排程實跑過（見上一節）。使用者說「明天自動跑過就知道會不會正常跑完了」，這次排程實跑已出現完整成功路徑 log，是否視為驗證通過、是否刪舊函式，等使用者裁示。

## 2026-10-20 追加（`/game-log-review nikke`；新版 `FrontlineBaseGetHeartNew()` 第 3 天排程實跑，**失敗**）

純事實，不與 10-18（失敗路徑）、10-19（成功路徑）合成單一因果故事。

- 10-20 run1（04:05:58～09:29:38 乾淨結束）兩次呼叫，**計數檔全程 `count = 0`、0 筆 `count increased`、沒有當日鎖檔**：
  - 第 1 次 04:45:20 → `FailStreakBreak` 04:53:03（約 7.7 分鐘）。
  - 第 2 次 05:00:45 → `FailStreakBreak` 05:41:03（約 40 分鐘）：05:00:49～05:06:53 主 log 無行約 6 分鐘；05:17:11 `GetHeartEnter` → 05:40:16 第一筆 `Failed` 主 log 無行約 23 分鐘。
  - GetHeart 合計約 56 分鐘（10-19 成功當天第一次呼叫約 12.6 分鐘）。
- 每次呼叫 3 輪：`GetHeartEnter`→`GetHeartStep`→`PeopleCheck fail`→`Failed 1734405466597`。`Failed` 樣板：`1734404745632`（藍色「進入」）2 次（04:47:45、05:40:16）、`P(1734404826139) S:0.9`（諮詢 tab）4 次、`1734404996833`（諮詢鈕）6 次（每次 `ClickCounsel` 都 Failed）、`1734405466597` 6 次。
- 截圖（已開 6 張，`Detail\`）——不同輪停在**三種不同畫面**：
  - 基地全景、沒有彈窗：04:47:45、04:48:01、04:48:22、05:40:51、05:41:02。
  - 指揮中心彈窗、「進入」鈕還在：04:52:51（`045251_1734404996833`）。
  - 指揮中心大廳（回憶／遺失物品／番外篇／故事時間線／諮詢（紅點）／點唱機）：05:06:58（`050658_1734404996833`）。
- 原始碼事實：`FrontlineBaseGetHeartEnterList()`（`Nikke.py:534-541`）依序 `FrontlineBaseEnterBase()`、四次 `pic_click`（指揮中心圖示 `1734404723933`、「進入」`1734404745632`、諮詢 tab、`Pattern(1778765419601).targetOffset(-455,183)`），每次 `wait=14` 秒，**不看任何一次 `pic_click` 的結果、固定回傳 True**；`EnterCounselList` 的 `check` 是 `exists("1734404996833.png",0)`。`FrontlineBaseEnterBase()` 內 `while not exists("1734404723933.png",45)` 最多 10 輪，今天 `EnterBase fail` 0 筆。
- 對照：10-19 同一組樣板沒有這樣失敗（10 筆 `count increased`、`CountReached`、鎖檔）。10-20 是否還有可諮詢的妮姬沒有畫面證據（遊戲內「諮詢次數」仍未對照）。
- 不能說：為什麼不同輪停在不同畫面；那 23 分鐘主 log 無行發生在哪個函式（`EnterBase` 迴圈只是原始碼上的一個可能位置，未驗證）；此失敗與 10-19 成功之間差了什麼。成因未判定，**不給修法**。
- 候選待使用者裁示（未動手）：①`EnterList` 的 `pic_click` 結果要不要納入 state flow 的 `check`（需先走 `sikulix-maintain-checklist.md` 11 組）；②是否只加診斷截圖／log（可）、不加新動作；③是否先把這次失敗當一次性觀察、再看 10-21 早班。

### 2026-10-20 補記（使用者說明成因，截圖對照）
- 使用者說明：NIKKE 視窗有時會「右邊、下面多黑邊、點擊沒反應、圖因黑邊比對出錯，需 `ExitAPP()` 重開」。對照 10-20 截圖：GetHeart 失敗的 04:47、05:06、05:41 三張，與 06:24（RecycleRoom）、07:10（BackTitleBreak）共 5 張，版面都比重開後（07:16、09:11）上移約 36px、下方露出黑條、上方資源列被切掉；與使用者描述一致。細節與候選處理見 [[todo-2026-10-20-nikke-window-black-border-layout-shift]]。
- 因此上一節「成因未判定」中，**10-20 這次失敗**的畫面證據與該現象一致；10-18 晚班失敗（無截圖）仍無證據，不併入。`EnterList` 不檢查 `pic_click` 結果的原始碼事實不變。

## 2026-10-20 run2 追加（`/game-log-review nikke`，17:59 補查；11:25:19～11:56:47）

- 事實（主 log，`Nikke_2026-10-20_Log.txt`）：run2（11:12:04～14:07:05）`FrontlineBase()` 兩次呼叫 `FrontlineBaseGetHeartNew()`，計數檔終值 `9`（`cat` 計數檔＝9）；0 筆 `CountReached`、沒有當日鎖；兩次共約 31.5 分鐘。
  - **第 1 次呼叫**（11:25:19 `count = 0`）：`count increased to 1/2/3/4`（11:29:18、11:30:29、11:31:17、11:32:02，各約 45～70 秒）→11:32:18 `PeopleCheck fail`→11:32:29 `PeopleCheck` 成功但 `PeopleAsk` 撞 5 分鐘 timeout（`11:37:44 FrontlineBaseGetHeartPeopleAsk_WhileForceBreak`）→`11:37:49 Failed 1734405466597.png`→`11:37:53 unknown stage`→`GetHeartEnter` 11:37:57→`EnterGame_StartGame` 11:42:02（沒有 `StartNikkeLauncher`；`EnterGame()` 只有 `BackTitle()` 呼叫，`Nikke.py:162`）→11:45:50～11:46:54 `PeopleCheck fail` ×5→`FailStreakBreak` 11:46:57。
  - **第 2 次呼叫**（11:48:00，計數檔 `count = 4` 起）：11:50:18～11:51:19 `PeopleCheck fail` ×5；`count increased to 5/6/7/8/9`（11:52:18、11:53:12、11:54:21、11:55:19、11:56:10）、中間 11:53:28 `PeopleCheck fail` ×1；11:56:26、11:56:43 `PeopleCheck fail` ×2→`GetHeartStep_WhileForceBreak` 11:56:47。該次呼叫的 `GetHeartStep` 行 13 筆（11:50:09～11:56:33）＝`runtime>12`（`Nikke.py:609`）；其中 8 輪 `PeopleCheck fail`、5 輪成功。
- 事實（原始碼對照，`Nikke.py:575-612`）：`FailStreakBreak` 條件是 `fail_streak >= finish + 3`（第 1 次：finish=4→上限 7；log 上 fail 順序 11:32:18 後 `PeopleAsk` timeout 與 11:45:50～11:46:54 的 5 筆，沒有成功重置 `fail_streak`，數量與上限吻合）；`WhileForceBreak` 條件是 `runtime>12`，`runtime` 每次呼叫從 0 起算、成功與失敗輪都 +1。
- 事實（截圖，已開 `Detail\113749_1734405466597.p.png`）：11:37:49 畫面是劇情對話（「但也沒其他的辦法……」，右上 HIDE／AUTO／LOG／SKIP），與 10-18 `PeopleAsk` timeout 的截圖類型相同（`_PeopleAskCap` 診斷不在現行 `Nikke.py`）。本段只有這 1 張 GetHeart 截圖，看不出視窗版面是否偏移。
- 對照：10-19 run1 同一支新版函式計數 0→10 約 12.5 分鐘（04:20:23～04:32:54）；10-20 run1 為版面偏移期間的 0／10（見 [[todo-2026-10-20-nikke-window-black-border-layout-shift]]）；run2 版面無證據可判。
- 不能說：第 1 次呼叫 `PeopleAsk` 為何 5 分鐘 timeout（畫面是劇情對話，樣板圖沒有對應的收尾按鈕是否存在未比對）；第 2 次呼叫開頭 5 輪 `PeopleCheck fail`（計數檔 4 時前面 4 位已諮詢過＋1 位）與 10-18 記錄的「已諮詢的排前面逐一 fail」是否同一機制，沒有畫面證據；為何計數 9 而不是 10（`runtime>12` 先到）——這是迴圈上限與 fail 輪數的算術結果，不是成因。
- 影響面（只記錄）：兩次呼叫後當日仍未鎖、計數 9；`FrontlineBase()` 只呼叫 2 次，今日不會再補跑；明日 04:00 換日後歸零。是否調整 `runtime` 上限、或讓第 2 次呼叫的 fail 輪不計入 `runtime`，屬需使用者裁示的修法，本次不動。

## 2026-10-20 run3 追加（`/game-log-review NIKKE`，22:58 補查；18:44:54～18:58:35）

### 事實
- run3（18:39:02～20:30:06，乾淨結束）`FrontlineBase()` 兩次呼叫 `FrontlineBaseGetHeartNew()`，**兩次開頭都是計數檔 `count = 9`**（18:44:54、18:53:06；`FrontlineBaseGetHeart` 當日鎖檔 `not exists`），0 筆 `count increased`、0 筆 `CountReached`、全程沒有一筆 `PeopleCheck`（成功）。
  - 第 1 次：`GetHeartEnter` 18:45:03→第一筆 `GetHeartStep` 18:48:43（`GetHeartEnter` 與第一筆 `GetHeartStep` 之間約 3 分 40 秒，主 log 無行、無 `Failed` 行）→`PeopleCheck fail` ×12（18:48:53～18:51:49，約每 16 秒一輪）→`FrontlineBaseGetHeartStep_FailStreakBreak` 18:51:53（約 7 分鐘）。
  - 第 2 次：`GetHeartEnter` 18:53:16→`GetHeartStep` 18:55:18（約 2 分）→`PeopleCheck fail` ×12（18:55:29～18:58:31）→`FailStreakBreak` 18:58:35（約 5.5 分鐘）。
  - 合計 24 次連續 `PeopleCheck fail`；`fail_streak >= finish + 3`（`finish=9`→上限 12，`Nikke.py:575-612`）兩次各剛好 12 筆，與原始碼條件吻合；沒有 `GetHeartStep_WhileForceBreak`／`PeopleAsk` timeout。兩次共約 13.7 分鐘。
- 這兩次呼叫的時間窗（18:44～18:59）`Detail\` 沒有任何 GetHeart 相關截圖（`ClickConfirm` 的 `exists` 探測、`PeopleCheck fail` 都不截圖），**沒有畫面證據**。run3 其餘 19:00～19:35 的截圖版面都是正常（返回／首頁鈕 y≈925，無黑邊）。
- 對照：10-19 run1 同一支新版函式 0→10 約 12.5 分鐘；10-20 run1 兩次 `count=0` 全 fail（版面偏移期）；10-20 run2 兩次共 `0→9`（第 1 次 4 筆、第 2 次 5 筆，見上節）；run3 是**計數檔 9 起、兩次都 0 筆成功**。

### 不能說
- 為什麼 run3 兩次呼叫 24 次 `ClickConfirm` 都 fail：畫面無證據，**不能說**遊戲裡已經沒有可諮詢的妮姬、**不能說**是版面問題（run3 其他截圖版面正常）、**不能說**是樣板圖問題。
- 計數檔 9 是否等於遊戲內實際已諮詢 9 次：run2 第 1 次呼叫的 `PeopleAsk` 5 分鐘 timeout 那一次 `PeopleCheck` 成功但沒有 `count increased`，計數檔**有可能少算 1 次**（只是候選，遊戲內「諮詢次數」沒有人去對照，遊戲端實際次數未知）。
- `GetHeartEnter` 到第一筆 `GetHeartStep` 的 3 分 40 秒／2 分鐘發生在哪個函式、畫面是什麼：未知（無截圖）。

### 待裁示（本次未動手、未詢問）
1. 是否在 `PeopleCheck fail` 時只加診斷截圖（`CapturePic`，不新增動作；需先走 `sikulix-maintain-checklist.md` 11 組），讓下次這種「連續 fail」有畫面證據。
2. 是否調整 `fail_streak >= finish + 3` 或 `runtime > 12` 上限，或在計數檔與遊戲內次數可能不一致時如何處理（需先確認遊戲內實際「諮詢次數」）。
3. `FrontlineBaseGetHeartEnterList` 是否要把 `pic_click` 結果納入 state flow 的 `check`（與 10-20 run1 補記同一待裁示）。
4. 是否刪除原本三個 GetHeart 函式與第二次 `FrontlineBase()` 呼叫（使用者先前說「原本的先不要刪掉」，只在使用者決定時才動）。

## 2026-10-21 追加（`/game-log-review NIKKE`，11:10 查核 run1；使用者裁示取代舊函式）

### 動作紀錄（使用者裁示，非 review 本身）
- 使用者 11:1x 說明：「getheart 看起來這幾天跑都可以正確跑完，幫我把它取代掉舊函式」。
- 已改 `Nikke.py`（game 倉，**未 commit**）：刪除原三個函式 `FrontlineBaseGetHeartPeopleAsk`／`FrontlineBaseGetHeartStep`／`FrontlineBaseGetHeart`（原 445–510 行）；`*New` 三個函式去掉 `New` 後綴沿用原名（`FrontlineBaseGetHeartPeopleAsk`／`FrontlineBaseGetHeartStep`／`FrontlineBaseGetHeart`）；`FrontlineBase()` 兩處呼叫改為 `FrontlineBaseGetHeart()`。函式內容與 log 字串（`GetHeartEnter`／`GetHeartStep`／`CountReached`／`FailStreakBreak`…）**一字未改**；檔案行數 1440→1374；與備份 `scratchpad\Nikke.py.before-getheart-replace` 的 diff 只有上述刪除與改名。外部參照只有 `_archived\residual-copies\Nikke.sikuli-RebootV4.py`（封存檔，未動）。
- 未動：`FrontlineBase()` 第二次呼叫（仍呼叫兩次）、檔尾註解 `#FrontlineBaseGetHeart()`（手動切換區塊，現在指向新版）、`PROJECT.md` §3 CODE INDEX（行號已偏移，未重生）。
- **尚未實跑驗證**：改名後沒有執行過（只做了 diff／名稱 grep）；下一輪排程才有實跑 log。

### 事實（10-21 run1，04:18:29～04:45:42；本機 log，無 GetHeart 窗口截圖）
- 兩次呼叫共約 27 分鐘，**計數檔終值 9（沒到 10）、沒有 `CountReached`、沒有當日鎖**：
  - 第 1 次（count 0 起）：`count increased` 1（04:22:21）、2（04:23:17）→ 04:23:44 `PeopleCheck` 後 `PeopleAsk_WhileForceBreak` 04:28:57（5 分鐘 timeout）→ 04:29:09 重新 `GetHeartEnter` → `PeopleCheck fail` ×3（04:34:28／43／57）→ `FailStreakBreak` 04:35:01。
  - 第 2 次（count=2 起）：`PeopleCheck fail` ×3 後 `count increased` 3→9（04:39:34～04:45:39，中間夾 `PeopleCheck fail` 04:41:23、04:43:39、04:44:46）→ `GetHeartStep_WhileForceBreak` 04:45:42（`runtime>12`）。
- 對照：10-19 run1 是目前**唯一**出現 `count increased to 10`→`CountReached`→當日鎖的紀錄；10-20 run1（全程 0）、run2（終值 9）、run3（從 9 起、0 筆增加）、10-21 run1（終值 9）都沒到 10（數字取自上方各節與本日 log）。

### 不能說
- 「GetHeart 這幾天都正確跑完」：以計數檔與 log 為準，**只有 10-19 run1 到 10**，與使用者說法不一致；使用者可能指的是「不再卡死／有收手」，或看了遊戲內的諮詢次數（我沒有遊戲內畫面證據）。不能判定哪個為準，也不能說遊戲內是否已諮詢滿 10 位。
- 計數檔是否少算（`PeopleAsk` timeout 那次是否其實已完成諮詢）：未對照畫面。
- 新版本身「是否正確」：改名未實跑。

### 待裁示
1. 取代舊函式已做；`FrontlineBase()` 第二次 `FrontlineBaseGetHeart()` 呼叫是否移除（10-19 run2 兩次都 `finished`；10-20 run1/run3 兩次都用滿）。
2. 計數終值停在 9 的情況（10-20 run2、10-21 run1）是否要加診斷截圖（`GetHeartStep` 結束時、`FailStreakBreak`／`WhileForceBreak` 之前）以確認遊戲內實際諮詢次數。
3. 下一輪排程實跑後再確認改名後 log 是否與取代前同形（`GetHeartEnter`／`PeopleCheck`／`count increased`）。


優先級：**高**（2026-10-26 使用者指定：對應的新函式已建好、尚未收尾）；函式：`FrontlineBaseGetHeartNew／New2`
## 2026-10-21 run2（22:02:20～23:48:03）追加：狀態流程版（取代後）第一次實跑

### 事實
- 主 log 22:07～22:12：`FrontlineBase PeopleCheck fail` 連續 24 筆、`PeopleCheck` 成功 0 筆；計數檔值從 `count = 9` 起；`FailStreakBreak` 出現 2 次；窗口內無失敗截圖（`exists` 探測不留圖）。
- 22:23:19 截圖（RecycleRoom 開始時）：好友對話框開著，標題「好友目錄（30/30）」，右下「每日發送上限 0/30」，「贈送」鈕灰色。
- 22:27:17 截圖：前哨基地大廳正常顯示，無黑邊、無蓋層。
- 程式：`fail_limit = finish + 3`；`FrontlineBaseGetHeartClickConfirm` 以 `exists("1734405028432.png",5)` 判斷確認。

### 不能說
- 不能說狀態流程版有沒有生效：沒有任何一次成功的 `PeopleCheck`，也沒有 `CountReached`。
- 不能說「為什麼計數檔 9 的情況下連續 12 次確認失敗」：沒有證據。
- 不能說「每日發送上限 0/30」「贈送灰色」代表當日已完成：該欄位意義未確認。

### 待裁示
- 是否調查 `1734405028432.png` 在目前畫面下為何不命中（需要使用者提供/確認遊戲內該對話框在好友 30/30 且上限 0/30 時的實際樣貌）；候選：先只加診斷截圖（需過 maintain-checklist，群組 3/5），暫不改判斷門檻。

## 2026-10-22 追加（`/game-log-review nikke`）
事實：10-22 `FrontlineBaseGetHeartCount` 計數 10:15:19→10:26:22 共 11 次寫入，`10:26:25 FrontlineBaseGetHeartStep_CountReached`，`10:27:30 FrontlineBaseGetHeart finished`，當日鎖 `FrontlineBaseGetHeart` 於 10:26:25 建立；無 `GetHeartStep_WhileForceBreak`。
不能說：單次到 10 且有鎖 ≠ 修復已驗證（此為新版 state flow 第一次觀察）。待裁示：無。


## 2026-10-24 追加（/game-log-review nikke，10-23 遊戲日）
**事實**
- 10-23 主 log `FrontlineBaseGetHeartStep_FailStreakBreak` 共 8 次（最後三次 19:49:00／23:03:57／23:09:58）；對照 NAS：10-20 ×5、10-21 ×3、10-22 ×0（10-22 run 當日 `CountReached` 10:26:25）。
- 10-23 `FrontlineBaseGetHeartCount` 計數在 10:44:47 為 8；23:04:57 仍為 8。
**不能說**
- FailStreakBreak 次數與 `CountReached` 是否達成的關聯未判定（本次未逐次對照）。
**待裁示**
- 無。


## 2026-10-25 追加（/game-log-review nikke，使用者回報「今天 getheart 只收取了 9 次少一次」）
**事實**
- 10-25 主 log（Start 04:04:57）：計數檔 0 → 1～6（04:18:39～04:22:36，每步約 44 秒）→ `FrontlineBaseGetHeartPeopleAsk_WhileForceBreak` 04:27:53（5 分鐘 timeout）→ 04:27:59 `Failed: 1734405466597.png` → 04:28:04 重新 `GetHeartEnter`。
- 重入後 04:31:54～04:33:05 連 6 次 `GetHeartStep` 無計數增加 → `FrontlineBaseGetHeartStep_WhileForceBreak` 04:33:18 → 04:34:13 再入（計數仍 6）→ 7（04:38:49）、8（04:39:38）→ 04:39:47 再入 → 04:43:38～04:44:21 4 次 Step 無增加 → `StepWhileForceBreak` 04:44:33 → 04:47:32 轉 RecycleRoom。計數檔終值 8，無 `CountReached`、無當日鎖。
- 截圖 `042759_1734405466597.p.png`（04:27:59）：遊戲畫面是全螢幕劇情對話（「她早就是我最重要的存在了。」，右上 HIDE/AUTO/LOG/SKIP），不是好友對話框。
- 截圖 `044803_1753454920453.p.png`（04:48:03，RecycleRoom 開始時）：好友目錄（30/30）對話框仍開著，右下「每日發送上限 0/30」、「贈送」鈕灰色（與 10-22 22:23 截圖同款）。
- 使用者回報遊戲內實際收取 9 次；log 計數 8（差 1）。
**不能說**
- 不能說 8 與 9 的差異成因：計數只在 `PeopleAskNew` 回傳 True 時加，可能有一次實際收取但回傳 False（或相反），本次未逐步核對；沒有各步的畫面證據。
- 不能說劇情對話為何在 04:27 出現、是否為 timeout 的原因（只有該時間點一張截圖）。
- 不能說「上限 0/30、贈送灰色」＝當日已收滿（欄位意義未確認，同 10-22 結論）。
**待裁示**
- 是否在 `PeopleAskNew` 計數點加診斷（每次成功收取留 log 帶時間點，不增截圖）以對上「遊戲內 9 次 vs 計數 8」；需過 maintain-checklist 群組 3/5。是否處理「劇情對話蓋住畫面」的偵測（需使用者確認這段劇情的來源）。

## 2026-10-25 11:40 試驗：FrontlineBaseGetHeartNew2（依 /game-log-review 待裁示，使用者裁示「兩個都修改流程處理」）
**改動**：另建 `FrontlineBaseGetHeartNew2()`（同 New，只把總圈數上限由固定 12 改成「進場已完成數 + 12」），已接進 `FrontlineBase()` 取代兩處 `FrontlineBaseGetHeartNew()` 呼叫；舊函式保留。
**事實（單跑 `NikkeFixTest.sikuli`，11:40～11:58）**
- 進場計數 8 → 11:48:50；`PeopleCheck fail` 連 9 次（11:51:07～11:53:07）後 11:53:17 `PeopleCheck` 成功、11:54:01 計數增為 9。原固定上限 12 在這個位置（第 10 圈）仍未用完，但第二次呼叫若再有 6 圈 fail 就會耗盡，與 04:33／04:44 的 `StepWhileForceBreak` 型態一致。
- 計數 9 之後再連續 11 次 `PeopleCheck fail`（11:54:16～11:56:52），第 21 圈 `WhileForceBreak`（11:56:56，上限 8+12=20）；`FailStreakBreak` 門檻 12 未到。
- 進場時計數 8 卻有 9 位已諮詢過（灰），與使用者回報「遊戲內 9 次」一致；本次又成功 1 次，遊戲內應為 10 次（畫面上未逐一核對）。
**不能說**
- 不能說「少算 1 次」的成因是 04:27 PeopleAsk timeout：只有位置與數量吻合，沒有該次諮詢是否實際完成的畫面證據。
- 不能說已修好：只有 1 次單跑；計數仍停在 9（lag 1），不會 `CountReached`、不會鎖，每次進場仍會空跑約 11 圈 fail（約 3 分鐘）。要等排程實跑觀察 `WhileForceBreak` 是否消失。
**待裁示**
- 計數落後 1 的處理：候選＝PeopleAsk timeout 也計一次、或偵測「全部灰」就收手並 lock（兩者都是新行為，需使用者決定）。

## 2026-10-25 晚追加（F2，/project-run (done)nikke-20261025-evening-stall）

### 事實
- 主 log 19:31:59 起至 19:40:49：`PeopleCheck fail` 24 次、`FailStreakBreak` 2 次（19:34:49、19:40:49，約 13 分鐘）；計數檔兩次皆為 9、零成功。
- 原始碼 FrontlineBase（Nikke.py 742–780）於 753–754 連續呼叫 `FrontlineBaseGetHeartNew2()` 兩次；計數只在 True 步驟遞增。
- 沒有針對此段的截圖證據。與 10-20 run3、10-21 run2 同型（皆 24 次 fail、2 次 FailStreakBreak）。

### 不能說
- 不能說為何每輪都 fail：沒有截圖、沒有證據；不能說與計數落後 1 的關係。

### 待裁示
- 是否為這段另建診斷函式取得失敗當下畫面（須許可）。
## 2026-10-27 追加（`/game-log-review NIKKE`，10-27 04:04 run）
### 事實
- 原始碼：`FrontlineBase`（Nikke.py:752–753）連呼叫 `FrontlineBaseGetHeartNew2()` 兩次；`WhileForceBreak` 標籤有兩種出處：`FrontlineBaseGetHeartPeopleAskNew`（Nikke.py:530，5 分鐘 timeout）與 `GetHeartNew2` 的 `runtime > finish+12`（Nikke.py:648）。
- 第一次呼叫 04:13:47（count=0）→ 04:19:15 PeopleCheck 後 `FrontlineBaseGetHeartPeopleAsk_WhileForceBreak` 04:24:28（距 PeopleCheck 約 5 分 13 秒＝5 分鐘 timeout 到達，該步 False、count 停在 3）；同次呼叫 04:31:52 `FrontlineBaseGetHeartStep_WhileForceBreak`（count=6，圈數上限到達）。
- 第二次呼叫 04:32:42（count=6）→ count 7、8、9（04:37:02／04:38:04／04:39:06），其後連續 7 次 `PeopleCheck fail`，04:40:46 `FrontlineBaseGetHeartStep_WhileForceBreak`。結束時 count=9，未達 10，`FrontlineBaseGetHeart` 當日未 lock。
- 04:24:34 同時出現 `Failed: 1734405466597.png`（PeopleAsk 逾時後的 pic_click）。沒有 PeopleAsk 逾時當下的截圖證據（沒開截圖，Detail 無對應檔）。
### 不能說
- 不能說 PeopleAsk 為何 5 分鐘都沒結束（沒有畫面證據）；不能說 count=9 與「還差 1 次」的關係；不能說上限調整有效或無效（只有一天）。
### 待裁示
- 是否為 PeopleAsk 逾時、以及 count 停在 9 的收尾，另建診斷函式取得當下畫面（須許可）。
## 2026-10-29／10-30 追加（/game-log-review）
事實：
- 10-29 run：`FrontlineBaseGetHeartPeopleAsk_WhileForceBreak` 11:40:39、`FrontlineBaseGetHeartStep_WhileForceBreak` 11:46:16、11:56:33；GetHeartCount 11:26:47 從 0 起算到至少 6（11:35:17）。
- 10-30 04:15 run：`PeopleAsk_WhileForceBreak` 04:41:18、`Step_WhileForceBreak` 05:00:19。晚班 22:37 run 的 GetHeart 於 22:43:40 開始，22:57 結束，沒有 WhileForceBreak。
- 標籤分類沿用 10-27（Step＝迴圈上限、PeopleAsk＝5 分鐘 timeout）。
不能說：成因未判定；沒有開截圖。
待裁示：無（沿用本 item 既有待裁示）。


## 2026-11-01 /game-log-review：10-31、11-01
- `FrontlineBaseGetHeartStep_WhileForceBreak`：10-31 04:33:14、11-01 05:51:21 各 1 次（皆在早班）。11-01 該段 05:02:42 起 count=0，05:44:57 增為 1、05:46:04 增為 2，之後 05:51 撞上限。10-31 晚班 19:35 起未見該標籤。未逐筆開截圖；成因未查。
## 2026-11-06 /game-log-review：11-03～11-06 延續
### 事實
- 本 item 對應的 WhileForceBreak 在 11-03、11-04（05:31）、11-05（PVProokie 04:42）、11-06 仍出現（GetHeart PeopleAsk/Step 與 PVProokie 兩類）。未逐次開截圖。
### 不能說
- 不能說成因有變；沒有新程式碼改動，也沒有新證據。
### 待裁示
- 無（沿用原待裁示）。

## 2026-11-09 /game-log-review nikke 追加
**事實**
- 11-09 早上（04:07 起的排程 run，乾淨跑完）：GetHeart 於 `04:25:40` 出現 WhileForceBreak（count=9），隨後 `04:31:44` CountReached（count=10）結束。沒有 PeopleCheck 連續失敗。
- 11-08 晚上 run（`23:24:56 → 01:54:04`，乾淨 End）：GetHeart 開始於 `23:28`（count=9）；`23:28–23:40` 之間 PeopleCheck Failed 24 次、FailStreakBreak 2 次（`23:34:09`、`23:40:11`），之後 log 靜默到 `23:55:18 ExitAPP` 與 BackTitle WFB。`23:55:17` 截圖 `235517_BackTitleBreak.png` ＝休息區／回憶（回憶、番外篇、故事時間線、結構、點唱機），只有返回／首頁按鈕。其後該輪繼續往下跑（Dispatch、SimNew…至 01:54 End）。
- 同樣型態（GetHeart／休息區停滯後 BackTitle）曾在 10-25 晚間出現，見 `todo-2026-10-25-evening-interceptionboss-backtitle-ark-lobby-stall.md`。
**不能說**
- 不能說這次停滯的原因（PeopleCheck 24 次 Failed 時遊戲畫面沒有截圖對照；兩次 FailStreakBreak 到 ExitAPP 之間 15 分鐘無 log，原因未查）。
- 不能說早上 count=9→10 的順利與晚上停滯的差異來自何處。
**待裁示**：無（先累積樣本；若再出現，取 `23:30` 前後 PeopleCheck 失敗截圖對照）。

## 2026-11-17 /game-log-review — 使用者回報「今天 getheart 十次只有完成七次」（New 版第 N 天實跑）

**事實**（`Nikke_2026-11-17_Log.txt` 04:14:08～04:45:52、`Detail\Nikke_FrontlineBaseGetHeartCount_2026-11-17_Log.txt`＝5、截圖 `042621_1734405466597.p.png`／`044102_…`、使用者提供的遊戲畫面「諮詢次數 3/10」）：
- 當天 GetHeart 只有 04:14～04:45 這一輪（兩次 `FrontlineBaseGetHeartNew()` 呼叫）；之後無 GetHeart log。計數檔最終 5。
- 第 1 次呼叫（04:14:08）：`count increased` 1→5（04:20:50 為 5）；04:21:00 第 6 位 `PeopleCheck` 後 04:26:16 `PeopleAsk_WhileForceBreak`（5 分鐘 timeout，回 False 不計數）；重進後 6 次 `PeopleCheck fail`（04:30:18～04:31:26）→ 04:31:29 `Step_WhileForceBreak`（runtime>12）。
- 第 2 次呼叫（04:32:19，讀到 count=5，fail_limit=8）：6 次 fail → 04:35:49 第 7 位 `PeopleCheck` → 04:40:57 又一次 `PeopleAsk_WhileForceBreak`（不計數）→ 重進後 1 次 fail（04:45:49）→ 04:45:52 `FailStreakBreak`。
- 兩次 timeout 的截圖（04:26:21、04:41:02）：畫面都是**妮姬諮詢劇情對話**（右上 HIDE／AUTO／LOG／SKIP，底部一個帶「1」的選項框）；04:26 是藍髮妮姬「只要在這張結婚書約的簽名欄簽名就好了？」，04:41 是白髮妮姬「所以你要是一直對她本人說那種話…」。`PeopleAsk` 的 while 條件 `1741590913591.png`（HIDE）持續存在，所以 5 分鐘內都沒離開迴圈。
- 對帳：5（計數）＋2（timeout 未計數）＝7，與使用者說的「完成七次」相符。重進後的灰鈕（已諮詢）數也對得上：第 1 次呼叫 timeout 後 6 fail＝5＋1；第 2 次呼叫開頭 6 fail＝同 6 位，第 7 位才可諮詢（即 04:35:49 的那一位）。
- 「諮詢次數 3/10」＝**剩餘**次數：與 7 次完成一致；也與 10-18 12:26 截圖「2/10」對得上（當時已完成 8 次、之後再 2 次成功）。這次是第一次有兩邊數字可互相驗證。
- 提早收手的機制（原始碼 `Nikke.py:622-641`）：`PeopleAsk` timeout 回 False，被當成 `fail_streak + 1`；第 2 次呼叫 6 fail＋1 timeout＝7，重進後只再 1 次 fail 就達 `fail_limit=finish+3=8`，結束時名單才走到第 8 位附近、剩餘 3 位沒碰。第 1 次呼叫則是已諮詢（灰）的占用 `runtime>12` 的 13 圈額度。

**不能說**：
- 不能說兩次 timeout 的諮詢「在遊戲內一定已算完成」——只有對帳數字（7＝5＋2、灰鈕數）支持，沒有各自結算畫面。
- 不能說劇情對話為何 5 分鐘走不完：選項框是否被點到、點了有沒有前進，沒有逐步畫面；`PeopleAsk` 迴圈內點擊（愛心 `1734405269388`、箭頭 `1734406939128`、選項「1」偏移 178）在這兩個畫面是否命中未驗證。
- 不能說這兩次 timeout 與其他 11-17 異常有關。

**待裁示**（goal：每天 GetHeart 要確實做滿 10 次，目前少算＋提早收手）：
1. timeout 不計數、且算進連續 fail：要改成「timeout 後以遊戲畫面『諮詢次數 N/10』為準／或視為已諮詢計 1」，還是只讓 timeout 不算 fail_streak？（動 `FrontlineBaseGetHeartNew`，屬使用者既有程式碼，走 `/game-fix`）
2. 劇情對話卡 5 分鐘：先在 timeout 出口加診斷截圖再觀察，還是直接改成逾時後「復原重試」（規則 10：逾時只能重試不能放棄）？
3. 要不要把當日已完成數改讀遊戲內「諮詢次數」當真值？（需要新增判讀動作，屬規則 6 並存新函式）

### 裁示結果（2026-11-17）
- 使用者對上面三題（逾時要不要計數、劇情卡住怎麼處理）的回答原話：「依照 game-fix 處理／我們的目標是把十次點完／其他中間產物都只是過程」。
- 據此決定：不逐題選方案；走 `/game-fix`（快照→改→實跑到成功→關遊戲→拔測試碼→寫回），以「當日實際完成 10 次諮詢」為成功判準；`待裁示` 三點標為已裁示（交由 game-fix 依證據取捨，遵守規則 10：逾時只能復原重試、不得跳過）。

## game-fix 實作與實跑（2026-11-17 12:36–12:55）

- 快照 `D:\GameKnownGood\Nikke\2026-11-17_1236`。
- 改動（`Nikke.py`）：`FrontlineBaseGetHeartPeopleAskNew(timeout_counts=False)`（timeout 回 `timeout_counts`）、`FrontlineBaseGetHeartStepNew(timeout_counts=False)`、新增 `FrontlineBaseGetHeartNew3()`（timeout 算 1 次且不進 fail_streak；總圈數上限固定 40；`fail_limit = finish+3` 不變）。主流程 `FrontlineBase()` 改呼叫 `New3()` 一次，舊 `New2()` ×2 留成註解。規則 10：timeout 出口由「回 False 後讓外層重進」改為計入完成（遊戲內已開始諮詢），再由下一圈重進名單。
- 單跑（12:40–12:55）：計數 5→8，3 次 `PeopleCheck` 成功（12:49、12:50、12:51），其後 11 次 `PeopleCheck fail`（灰鈕）→ `FailStreakBreak`（12:54）；ExitAPP、鎖已釋放；無 Exception／pic_click Failed；沒有任何 `_GHAskDbg` 截圖（三次都 <60 秒完成）。
- 事實與限制：遊戲內合計 7＋3＝10 次（推算，沒有「0/10」畫面）；計數器 8（先前兩次 timeout 未計）。**timeout 計次分支沒有 live 看到**，不能說「timeout 問題已修」。劇情對話為何 5 分鐘不前進仍不明。
- 6A：dup-check 重複只在 `New`／`New2`／`New3` 並存版本間，屬晉升後自然消失；未抽取。
- 保留的測試碼：`PeopleAskNew` 內 `#DBG` 每分鐘截圖（4 行），理由＝查 timeout 時劇情對話停在哪；`#TMP` 已拔。
- 晉升追蹤：已登記於 STATE.md「晉升追蹤」。

## 2026-12-04 /game-fix：劇情對話停 5 分鐘的成因（已查明）
- 證據：12-03 `_GHAskDbg`（042610／042706／042804／042901）畫面 4 分鐘停在同一個單選項「1 那樣的學妹在哪裡？」。
- 成因：`PeopleAskNew` 找 `1776300765257.png`（「1」鍵框，門檻 0.7）時，右上 SKIP 的「]」鍵框分數（0.774–0.777）高於真選項（0.72–0.77）；17 張診斷截圖皆如此。點擊落在 (1889,134)，在遊戲視窗外，選項從沒被點到。
- 修法（未接線）：新函式 `FrontlineBaseGetHeartChoiceNew()`＋新樣板 `GHChoiceBadge1.png`（similar 0.85；17 張真選項 0.917–1.0，「]」框 0.71）。編譯 OK。
- 接法：取代 `PeopleAskNew` 內 `if (exists("1776300765257.png",5)):` 與下一行；同時拔 4 行 `#DBG`。
- 未驗：沒有 live 點擊過（12-04 諮詢次數已做滿）。

## 2026-12-05 /game-fix --all：對照 Nikke.py 現行程式
- 上面「未接線」已過時：`FrontlineBaseGetHeartChoiceNew` 已接線（Nikke.py:729）。劇情選項的 live 觸發尚未看到。

## 2026-12-05 /game-fix --all：timeout 截圖補回
- 10-15 使用者准許的「可以新增截圖，不要新增動作」那行不在現行檔案（原因未查）。已在 `FrontlineBaseGetHeartPeopleAskNew` 5 分鐘逾時分支補 `common.CapturePic(..."_PeopleAskCap")`。編譯通過；**下次自然逾時**才能驗到。

## 2026-12-12 /game-fix --all 查證
12-12 04:36 CountReached；正名併 todo-2026-12-10-getheart 的改動一起做。
