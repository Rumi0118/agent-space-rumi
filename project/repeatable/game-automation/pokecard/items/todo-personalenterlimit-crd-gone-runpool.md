# TODO — `PersonalEnterLimit()`觸發「CRD gone -> STATUS_EXIT」，`RunPool(limit)`仍自報GREEN LIGHT（2026-09-21發現）

## 現況

今晚`RunSelfPVP`（friend_click隊列逾時，見[todo-friendclick-stuck-on-correct-page.md](todo-friendclick-stuck-on-correct-page.md)）失敗後，`__main__`接著跑`RunPool(target="limit", ...)`（對應目前工作區`RunPool(run_account1=False)`附近的WIP設定）。account2在這輪`PersonalEnterLimit()`裡於22:15:11觸發：

```
22:15:11_PersonalEnterLimit: CRD gone -> STATUS_EXIT
```

對應程式碼（`PokeCard.py` `PersonalEnterLimit()`）：`region.exists("1778140915508.png", 15) and not region.exists("1778135768612.png", 0)`成立時判定CRD視窗消失，直接設`STATUS_EXIT`。account2隨後於22:15:20進入`ExitAPP`，22:15:22`RunPool COMPLETE target=limit`、`MAIN: RunPool(limit) done -> CloseRemote -> GREEN LIGHT complete run`——**整輪跑完，且自己宣稱是GREEN LIGHT完成**，但這個完成是建立在account2其實是因為「CRD視窗消失」這個異常狀況被迫`STATUS_EXIT`退出、不是真的達成`win_target`。

## 待查證（尚未確認，不是結論）

1. 「CRD gone」是真的CRD遠端連線視窗關閉/消失，還是樣板圖辨識誤判（例如`1778140915508.png`短暫被別的東西遮住、`1778135768612.png`短暫沒偵測到）？現有log只記錄了判定結果，沒有留下當下的截圖佐證，無法回溯確認。
2. `RunPool COMPLETE`／`GREEN LIGHT complete run`這兩個自報完成訊息，判斷邏輯是否有區分「account真的達成win_target結束」跟「account因為CRD gone這種異常被迫STATUS_EXIT結束」？如果沒有區分，代表這個「GREEN LIGHT」字樣本身可能會在異常退出時被誤判為正常完成，跟AGENT.md規則8「自己的log說完成不代表真的驗證過」直接相關，值得核對`RunPool()`/`MAIN`收尾那段程式碼實際邏輯。
3. 這是今天第一次觀察到`PersonalEnterLimit()`的「CRD gone」分支被真實觸發，跟同一天`friend_click()`卡點事故裡懷疑的「CRD連線異常」是不是同一次連線劣化事件的不同表現、還是完全獨立的偶發，**沒有證據前不假設有因果關係**（比照方法論5）——時間點上`friend_click()`最後一次逾時是22:00:54，這次CRD gone是22:15:11，中間隔了約14分鐘，且是不同的帳號在跑不同的函式，關聯性比同一輪內的巧合更薄弱，需要更多案例才能判斷。

## 2026-09-21 10:11 第二次重演（跨日，同樣是account2）

跨日到隔天早上10:11:09，同一支`PersonalEnterLimit()`再次觸發「CRD gone -> STATUS_EXIT」，**同樣是
account2**（前一晚22:15:11那次也是account2）。緊接著10:11:25再次`MAIN: RunPool(limit) done ->
CloseRemote -> GREEN LIGHT complete run`，同一款「異常退出仍自報GREEN LIGHT」現象重演。

**這把待查證第3點部分推進**：兩次都是account2、都發生在`RunPool(limit)`階段的`PersonalEnterLimit()`
裡，不是隨機哪個帳號都會發生——但兩次樣本數還太少，不能排除只是account2剛好比較常跑到這段程式碼
（例如`run_account1=False`的WIP設定可能導致account2執行`PersonalEnterLimit()`的頻率高於account1），
需要更多案例才能判斷是不是account2特有的問題。跟同一天`friend_click()`逾時事故的關聯性依然沒有
證據，不假設有因果關係。

## 待裁示

這是今天第4個獨立記錄的卡點/異常型態，跟同一天的friend_click隊列逾時、daily_get空白畫面、長按卡牌畫面凍結都是各自獨立的問題，不合併討論。已重現兩次（皆為account2），升級為「不算單次偶發」但樣本數仍不足以定案，本項純記錄，未修復，未評估優先順序。

## 2026-09-22/09-23 大量重演，推翻「可能是account2特有」的假設

09-22當天再重演4次，09-23當天2次（account1、account2各1次），總計目前累計**8次**（含最早兩次）。09-22這4次裡account1、account2都有觸發過——**待查證第3點的account2特定性假設已經被推翻**，兩個帳號都會遇到，不是account2獨有。

發生頻率明顯集中在`RunPool(target="limit", win_target=50)`這個階段（`PersonalEnterLimit()`專用），每次`RunPool(limit)`執行期間幾乎都會遇到至少一次——這代表關聯性不是「偶發」，比較像是這個特定phase下CRD連線本身有系統性的不穩定，但**目前仍然沒有直接截圖佐證**（每次都是即時判定觸發，事後才回頭查log，还没有在觸發當下截圖存證這個症狀本身長什麼樣子）——跟待查證第1點一樣，still open。

## 2026-09-27 再2次（累計10次）

同一輪`RunPool(limit)`裡兩帳號各觸發一次（17:37:48、17:42:50），間隔僅5分鐘——**每次`RunPool(limit)`執行期間幾乎必然遇到**這個現象進一步得到印證，累計10次沒有一次是截圖佐證過的，純粹是log自動判定。仍然待現場截圖確認。

## 2026-09-30 再1次（累計11次）

17:50:03觸發，緊接在`Enter_battle FAIL`→`BackTitle()`新復原規則成功恢復（`Enter_battle OK`，17:50:00）之後3秒——時間點上緊鄰但不假設因果關聯（方法論5，見[todo-enterbattle-fail-backtitle-loop.md](todo-enterbattle-fail-backtitle-loop.md)的O3驗證記錄）。這次也沒有截圖佐證，待查證第1點依然open。

## 2026-10-01 再2次（累計13次）

17:25:14、17:30:20各一次，同一天`RunPool(limit)`階段，間隔約5分鐘，跟09-27那次間隔模式類似。依然沒有截圖佐證。

## 2026-10-02 再2次（累計15次）

19:00:09（account1）、19:01:35（account2）各一次，間隔約86秒，同一次`RunPool(limit)`階段，兩次都緊接在`Enter_personal OK`之後/`Enter_battle OK`之後數秒。依然沒有截圖佐證。

## 2026-10-04（遊戲日10-03）再2次（累計17次）

11:30:15（account1）、11:31:11（account2），同一輪 `RunPool(limit)`，間隔約56秒。account1 那次緊接在 `Enter_battle FAIL` 恢復（11:30:13 `Enter_battle OK`）之後2秒，時間上緊鄰但不假設因果（方法論5）。依然沒有截圖佐證。

## 2026-10-06 補記（累計21次）

- 10-04 檔（NAS `PokeCard_2026-10-04_Log.txt`，先前漏記）：17:10:00、17:11:02 各一次，間隔62秒（累計19次）。
- 10-05 檔（本機）：0 次。
- 10-06 檔（16:15 起那輪）：18:10:50（account1）、18:11:51（account2）各一次，間隔61秒，同一次 `RunPool(limit)`，兩次都緊接在 `Enter_personal OK` 之後（account1 那次前一分鐘有 `Enter_battle FAIL -> BackTitle`，18:10:47 恢復 OK，時間上緊鄰但不假設因果）。程式依據：[PokeCard.py:632](../../../../../../../D:/Dropbox/ImageShare/Dropbox/Game/Sikulix.dota.v1.4/Sikulix-new/PokeCard.sikuli/PokeCard.py)，`region.exists("1778140915508.png", 15) and not region.exists("1778135768612.png", 0)` 成立才印。截圖未開，沒有畫面證據。累計21次（17＋2＋0＋2，10-04 兩筆是這次才從 NAS 檔補上）。

## 2026-10-07 重現 2 次（account1、account2 各 1；`/game-log-review`）

- 21:45:05 account1、21:49:29 account2 `PersonalEnterLimit: CRD gone -> STATUS_EXIT`；整輪 `RunPool(limit)` 之後仍自報 `GREEN LIGHT complete run`，與本 item 原述一致。
- 這次 account1 也出現（先前記錄多為 account2）。
- 累計：依本 item 前文累計 21 次，加本次 2 次 → 23 次（本 session 以此推算，未重新逐日核對舊數字）。
- 前 4～5 分鐘各有 `Enter_battle FAIL`、截圖是 HOME 畫面（見 [todo-enterbattle-home-screen-target-not-found.md](todo-enterbattle-home-screen-target-not-found.md)）；兩者相鄰，不合併、不推因果。


### 裁示結果(2026-11-10)
- 使用者在第 2 輪回答「以積極處理方向來說該怎麼規劃」→ 沒有選不處理。做法見 todo-phase-b-round2-active-plan-20261110.md 對應家族段：先唯讀查事實（原始碼逾時出口＋10-30 以後 log），有近期證據才排進階段 C，沒有證據只記最後發生日，不新增機制。此項 待裁示 視為已裁示。


## 2026-11-15 追加（`/game-fix --all pokecard` 唯讀盤點；沒改程式、沒跑行程）
### 事實
- 最後一次出現：11-13 主 log `PokeCard_2026-11-13_Log.txt` 的 01:16:16、01:17:00 各一次 `PersonalEnterLimit: CRD gone -> STATUS_EXIT`（10-30～11-14 掃描只有這一天）。11-14 無。
- 原始碼（`PokeCard.py:744-748`，已讀）：`Enter_personal` 成功後，`region.exists("1778140915508.png", 15) and not region.exists("1778135768612.png", 0)` 成立 → 寫該行 log → `acc["status"] = STATUS_EXIT` → `BackTitle(acc)` → `return False`。「`1778140915508.png`」出現 15 秒內有、「`1778135768612.png`」（下一步要點的入口）沒有，就放棄該帳號。
- 規則 10 對照：這是「等不到預期入口就放棄、以 `STATUS_EXIT` 收尾」的出口（`exists(...,15)` 是等待，結果是跳過該帳號的限時戰），形式上屬於「跳過」；但它判定的條件不只是 timeout（是兩個畫面標記的組合），而且本 item 自 09-21 起就列為「CRD gone 是真的視窗消失，還是樣板誤判」未解。11-13 兩次也沒有截圖（`BackTitle` 之後才有圖）。

### 不能說
- 不能說這是違反規則 10 的確定案例：未判定該條件是「客觀上做不到」（例如限時戰當日已打完或活動結束使入口消失）還是「等不到→放棄」。
- 不能說 11-13 那兩次與 11-13 17:11 的 `find_games TIMEOUT`／Reboot 有關；沒有查。
- 不能說已修復或消失：只是 11-14 沒再出現，且 11-14 的運行主要是我的單跑測試。

### 待裁示
- 規則 10 ③／例外：此出口要不要改成「復原後重試」（例如先 `BackTitle` 重走一次再判），或確認屬「條件客觀上做不到」而保留？範圍外只記錄，不在本輪（`--all` 11-15）動程式。需使用者裁示；沒有 11-13 當下截圖前，建議先在下次發生時補一張 `CapturePic` 再判（只加截圖、不新增動作）。


## 2026-11-15 追加：`CRD gone -> STATUS_EXIT` 第三天出現（兩個帳號）
### 事實
- 11-15 17:50:38 marker 建立後 `RunSelfPVP done -> RunPool(limit,50)`：17:51:11 進入、17:51:37 `PersonalEnterLimit: CRD gone -> STATUS_EXIT`；17:52:00 進入、17:52:22 同樣訊息；`RunPoolNew COMPLETE`、`GREEN LIGHT complete run`，lock 17:52:53 刪除，run 結束。
- 這是第 3 個日期（11-13 ×2、11-15 ×2；11-14 沒出現）。這兩次都沒有當下截圖（`PokeCard.py:744-748` 沒有 CapturePic）。
- 兩帳號的 `RunPool(limit)` 因此都沒有執行；每日任務鏈（friend_click→daily_get→daily_reward→mail_receive）已先完成，marker 在 17:50:38 之前就建立，所以對「每日任務收完」這個目標沒有影響。

### 不能說
- 不能說 CRD 為什麼不見（11-13 那次與 find_games／Reboot 同時間，這次前面沒有 Reboot，沒有證據顯示兩天是同一個原因）。
- 不能說這是客觀上做不到：還沒有畫面證據。
- 不能說已修復。

### 待裁示
- 沿用前一節：規則 10 ③／例外——此出口（`STATUS_EXIT`）要改成「復原後重試」，還是列為「客觀上做不到」保留？建議先補一張只加截圖的 `CapturePic`，下次發生時看是什麼畫面再判。需使用者裁示。

### 裁示結果（2026-11-15）
- 使用者選「先加截圖，等再發生（建議）」→ 決定：defer；只在 `CRD gone` 出口前補一張 `CapturePic`，不改行為（出口仍是 `STATUS_EXIT`，規則 10 ③仍待下次有畫面再判）。`待裁示` 已裁示。實作另走 `/game-fix`。


## 2026-11-15 /game-fix --all：實作「先加截圖」（11-15 裁示）
### 事實
- 還原點 `D:\GameKnownGood\PokeCard\2026-11-15_2257\`。
- 改動：`PersonalEnterLimit`（`PokeCard.py` 約 :749）在 `PersonalEnterLimit: CRD gone -> STATUS_EXIT` 的 log 之後、`acc["status"] = STATUS_EXIT` 之前加 `common.CapturePic("{}_CRDGone".format(time.strftime('%H%M%S')))`。**只截圖，行為不變**（出口仍是 `STATUS_EXIT`）。Jython 編譯 `COMPILE_OK`。
- 6A：`PersonalEnterLimit` 沒有重複片段。
- 保留理由：`CRDGone` 截圖保留在正式碼，等 `CRD gone` 再發生時看當下畫面，再判規則 10 ③（客觀上做不到／該改成重試）。

### 不能說
- **未 live 驗證**：`CRD gone` 需要自然發生才會走到這行，單跑無法產生，本次只做了語法編譯。不能說已修復，也不能說這個出口是否違反規則 10（沒有畫面證據）。

### 待裁示
- 11-15 已裁示（先加截圖，等再發生），本次已實作；`待裁示` 結案。下次出現時看 `Detail\*_CRDGone.png`，再決定是否改成「復原後重試」。

## 追加（2026-11-16，`/game-fix --all` 階段 A 盤點）

### 事實

- 11-16 本輪 `RunPoolNew START target=limit win_target=50` 後，`PersonalEnterLimit: CRD gone -> STATUS_EXIT` 出現 2 次（17:42:25、17:43:09），各存一張 `Detail\174225_CRDGone.png`、`174309_CRDGone.png`（11-15 加的截圖，restore point `D:\GameKnownGood\PokeCard\2026-11-15_2257\`）。
- 兩張截圖：CRD 視窗完整可見、沒有斷線；右側 MuMu（account2）停在「對戰／單人對戰」頁（有 隨機對戰、分級對戰、牌組、返回鈕），**沒有「活動」鈕**；左側 MuMu 在主畫面。
- 原始碼 PokeCard.py:747 的條件是 `region.exists("1778140915508.png", 15) and not region.exists("1778135768612.png", 0)`。我看過兩張樣板圖：`1778140915508.png` ＝「分級對戰」鈕，`1778135768612.png` ＝「活動」鈕。也就是這個分支實際的意思是「分級對戰鈕在、活動鈕不在」，**不是 CRD 掉了**。log 標籤 `CRD gone` 與 `CRD found` 名不副實（同一組樣板圖也用在 :570、:688、:759，沒看這些）。
- 逐日 `PersonalEnterLimit: CRD gone` / `CRD found` 次數（本機＋NAS）：10-01 4/3；10-02～10-14 多為 2/0（10-04 2/2、10-13 2/1、10-05 0/0）；10-15～10-24 0/多次；10-25～10-28 2/0；10-29 0/0；10-30～11-12 0/多次；11-13 2/0；11-14 0/0；11-15 2/0；11-16 2/0。呈現「連續幾天全 gone、再連續幾天全 found」的交替。
- 11-10 13:30:42 為 found 日，之後 `GREEN LIGHT - FLOW complete`（13:32:34）；該次沒有截圖可看（截圖只在 gone 分支拍）。
- 影響範圍：`RunPoolNew(limit)` 的 50 勝這一段；每日四項（friend_click→daily_get→daily_reward→mail_receive）的 marker 在它之前已寫，不受影響。

### 不能說

- 不能說「gone 日＝沒有限時活動」：只有「分級對戰在、活動鈕不在」的畫面證據，沒有 found 日的畫面可對照「活動」鈕確實在同一頁出現。
- 不能說這是 CRD 或遊戲畫面異常：截圖顯示畫面正常。
- 不能說交替週期與活動檔期一致：只有 log 的次數交替，沒有活動檔期資料。
- 不能說 limit 沒做成會影響每日任務完成：未查 limit 50 勝是否屬每日必收項目。

### 待裁示

- 若「活動鈕不在＝當天沒有該活動」成立，這是「條件客觀上做不到」，屬 game-fix 規則 10 的例外，可維持略過但把 log 改成真實語意；若不成立（活動鈕只是被別的畫面蓋住），則應改成「復原後重試」。候選：(A) 先再多留幾次 gone/found 的截圖（含 found 日的畫面）取得對照；(B) 直接視為「無活動」，只改 log 字樣（需改 PokeCard.py，規則 6 要許可）；(C) 不處理。

## 裁示結果（2026-11-16）— 統整：這不是故障，是 2026-08-16 使用者指定的「沒活動就跳過」

- 使用者裁示原話：「沒有活動鈕就是沒活動，之前的 item 應該有記錄到，你搜尋確認一下把他統整歸納一下」。
- 搜尋結果（範圍：pokecard 的 items／STATE／PROCESS_LOG／wiki／PokeCard.py 註解，再加歷史對話紀錄）：**專案文件裡沒有任何一處記到這件事**，只有本 item 第 86 行把它當成「未判定的可能」。出處在歷史對話 `53348d35-6ee3-48d4-90a0-658b04d9c050.jsonl` 第 40 行（2026-08-16 17:15 UTC，使用者原話）：「target="limit",是 限時的活動／有活動才會有下面這個按鍵 `common.pic_click("1778135768612.png", region=region, delay=14)`／平常不會有／我想要把這個加入到判斷／讓他用這張圖判斷有沒有活動／有就執行／沒有就跳過／這樣我就不用平常把 `RunPool(target="limit", win_target=50)` 這一行註解掉」。
- 因此：
  1. `1778135768612.png`（「活動」鈕）＝使用者指定的「有沒有限時活動」判斷圖；`PersonalEnterLimit` 的 `STATUS_EXIT` 分支（`PokeCard.py:747`）＝「沒活動 → 跳過」，是使用者明確裁示可放棄的出口，屬 game-fix 規則 10 的例外（使用者明確裁示該處可放棄），**不是 timeout 跳過，也不是 CRD 故障**。
  2. 本 item 自 09-21 起累計的 `CRD gone` 21+ 次，全部重新分類為「當天沒有限時活動」，不再當異常計數；`CRD found` ＝有活動。逐日交替（10-02～10-14 無、10-15～10-24 有、10-25～10-28 無、10-30～11-12 有、11-13／11-15／11-16 無）就是活動檔期，**這個檔期對照是我從 log 推得的，沒有活動公告資料佐證**。
  3. 11-15 加的 `CapturePic("..._CRDGone")` 已完成任務（證明畫面正常、活動鈕不在），之後可以拿掉；拿掉要改 PokeCard.py，需使用者許可。
  4. 唯一殘留問題是 log 字樣 `CRD gone`／`CRD found` 名不副實，造成之後每次 log review 都誤報。是否改成「無限時活動，略過」／「有限時活動」見下方待裁示。
- 影響：對每日四項無影響（marker 在它之前）。
- 11-16 本次追加節「待裁示」候選 A（再多留證據）／B（改 log）／C（重試）作廢，由上面的裁示取代。

### 待裁示（新）
- 是否同意只改 log 字樣（`CRD gone` → 例如 `no limit event -> skip`；`CRD found` → `limit event found`）並拿掉 `_CRDGone` 截圖。這要改 PokeCard.py，規則 6 要許可；不改也不影響執行。

### 裁示結果（2026-11-16，log 字樣）
- 使用者選「**改字樣，並拿掉 11-15 加的截圖**」。待裁示標為已裁示；授權修改 PokeCard.py（規則 6）：①`CRD gone` → 「沒有限時活動，略過」語意；`CRD found` → 「有限時活動」語意；②拿掉 `PersonalEnterLimit` 內 `CapturePic("..._CRDGone")` 一行。不動流程與判斷條件。
- 實作與驗證記錄見下方（若有）。

### 實作記錄（2026-11-16，`/game-fix --all pokecard`）
- 改動（`PokeCard.py`，規則 6 已獲裁示授權）：
  - `PersonalEnterLimit`（:763）：`CRD gone` → `PersonalEnterLimit: no limit event -> skip (STATUS_EXIT)`；`CRD found`（:767）→ `PersonalEnterLimit: limit event found -> FLOW start`。
  - 拿掉 11-15 加的 `CapturePic("..._CRDGone")` 一行。
  - 判斷條件與流程出口（`STATUS_EXIT`／`BackTitle`／`return False`）一行未動；那個出口仍是使用者明確裁示可放棄的規則 10 例外。
- 還原點：`D:\GameKnownGood\PokeCard-preedit\2026-11-16_crdgone-rename-6a\`（改前快照，**不是 known-good**）。known-good 仍是 `D:\GameKnownGood\PokeCard\2026-11-15_2257\`。
- 驗證：Jython 編譯檢查通過。log 字樣只是 `write_log` 文字；改前用窄範圍搜尋，沒有任何工具／腳本依賴舊字串 `CRD gone`／`CRD found`（寬範圍 grep 逾時，所以只確認過 `libs`、`items`、`work-script\game-log-query` 這幾處）。
- **未 live 驗證**：新字樣要等下一輪自然跑到 `PersonalEnterLimit` 才會出現在 log；目前 `RemoteRun_lock.txt` 由 Nikke 持有（11-16 18:20 起，後面還有 Ankulua、GF2 排隊），不自行單跑。本項不寫「已修復」。
- 之後 log review 的讀法：舊 log 的 `CRD gone`／`CRD found` 是舊字樣（`gone` ＝ 沒有限時活動，`found` ＝ 有）；新 log 的 `no limit event -> skip` 是**正常出口**，不計異常。

## 2026-11-17 /game-log-review：新字樣第一次 live 出現；連續 4 個排程日沒有限時活動
### 事實
- 11-17 log：`17:24:48`、`17:25:34`（兩帳號）出現 `PersonalEnterLimit: no limit event -> skip (STATUS_EXIT)`，是 11-16 改字樣後第一次 live 看到；`RunPoolNew START` → `COMPLETE` 共 2 分 38 秒。
- NAS／本機逐日數（`RunPoolNew START/COMPLETE`、舊字樣 `CRD found`＋新字樣 `limit event found` 與舊 `CRD gone`＋新 `no limit event`）：11-06 1/0（found 1）、11-07 1/1（found 9）、11-08 1/1（11）、11-09 1/1（4）、11-10 1/1（8）、11-11 2/2（19）、11-12 1/1（found 2）、**11-13 1/1（gone 2）**、11-14 沒跑到池階段（測試日）、**11-15 1/1（gone 2）、11-16 1/1（gone 2）、11-17 1/1（no limit event 2）**。
- 最後一次真的打限時活動是 11-12（Finish 99/50）；11-13、11-15、11-16、11-17 共 4 個有跑到池階段的排程日，兩個帳號都走「沒有活動鈕」的出口。
- 新字樣 `limit event found -> FLOW start` 至今 live 沒出現過（因為沒有活動）。
### 不能說
- 不能說「沒有活動鈕」這 4 天的原因：依使用者 11-16 裁示「沒有活動鈕就是沒活動」，這條出口屬正常，不當異常；但「活動何時再來」沒有證據。
- 不能說 `RunPoolNew` 的正向路徑（有活動、打到 win_target=50）在改版後仍正常：11-13 起沒有任何一天走到。
### 待裁示
- **晉升計數怎麼算**：STATE.md「晉升追蹤」先前把 11-15、11-16 算成連續成功 2 次，但那兩天（以及 11-13、11-17）都是沒有活動的正常出口，沒有走到有活動的正向路徑。規則 11 寫「單跑拿不到正向路徑的，計數只算排程輪實際走到的那天」。候選：①沒有活動的正常出口不算確認事件，計數保守起算（目前 0，真有活動且無失敗那天才 +1；11-12 單日乾淨但前面 11-07～11-11 有 Failed／Exception，不連續）；②算（出口本身也是 `RunPoolNew` 要走的路徑）。已列入本輪 AskUserQuestion。

### 裁示結果（2026-11-17，上段「晉升計數怎麼算」待裁示）
- 使用者選：「不算，等有活動日（建議）」。沒有限時活動的正常出口不算 `RunPoolNew` 的確認事件，晉升計數保守起算為 0；要等到有活動日、打到 win_target 且池階段無 Exception／RebootRemote／wait-Failed，才開始連續 3 個排程日的計數。
- 據此決定：**defer**（等自然出現有活動日）。晉升收尾（舊版移除、正名、清殘留測試碼）暫不問；STATE.md「晉升追蹤」表已同步。`待裁示` 標為已裁示。

## 2026-11-18 /game-log-review：新字樣 `limit event found -> FLOW start` 第一次 live 命中，FLOW 以 RED LIGHT 結束
### 事實
- 11-18 log（`pokecard_2026-11-18_Log.txt`），account2 在 `RunPoolNew(limit)` 階段，時間序（log 為新到舊，這裡改成時間順序）：
  - 17:16:09 `PersonalEnterLimit: limit event found -> FLOW start`（`PokeCard.py:793` 的條件成立：分級對戰鈕在、活動鈕 `1778135768612.png` 在）。
  - 17:16:13 `WheelToTarget clickCheck fail break`、`unknown stage`。
  - 17:16:19 `BackTitle ad found`（MuMu 強制廣告分支，`PokeCard.py:426`）。
  - 17:16:40 `WheelToTarget clickCheck fail` 再一次。
  - 17:16:42 `RED LIGHT - FLOW failed`（`PokeCard.py:828`）。
  - 之後 17:17:05 account1、17:17:51 account2 各自 `no limit event -> skip (STATUS_EXIT)`；17:18:18 `RunPoolNew COMPLETE target=limit`。
- 這是 11-16 改字樣後 `limit event found` 的第一次 live 出現，也是 11-13 以來第一次有活動鈕的日子（見 11-17 節：11-13／15／16／17 都是沒活動）。
- 原始碼（只讀）：`PersonalEnterLimit` FLOW 的 `Enter_battie_limit` 步驟沒有 `"check"` 鍵（`PokeCard.py:800-820`），其 `action`（`pic_click("1778135768612.png")` 後 `region.exists("1789386974332.png", 90)`）會同時被 `detect_stage` 當探測呼叫；見 `sikulix-maintain-method` §2 check-fallback 陷阱。`unknown stage` 與第一次 `clickCheck fail` 相隔約 4 秒，吻合「探測那次 `pic_click` 立刻回 False」，但**這是對 log 時序的讀法，不是證據**。
- 影響：17:16:42 之後 account2 的 limit 沒有打到 win_target（沒有 `Finish`／勝場紀錄）；之後的 account1／account2 又都走「沒有活動鈕」出口，所以這個 RED LIGHT 之後兩個帳號的 limit 階段都被略過。
- 畫面證據：**沒有**。`WheelToTarget` 的 `ELStuck` 截圖只在 action 路徑且 `stuck_capture_label` 有設時才拍；這次 FLOW 停在探測，沒進到 action，`Detail\` 在 17:16:09–17:16:42 之間沒有任何截圖。
### 不能說
- 不能說活動鈕被 17:16:19 的 MuMu 廣告蓋住：只有 `BackTitle ad found` 的時間接近，沒有畫面；廣告也可能是 RED LIGHT 之後 `BackTitle` 才遇到的。
- 不能說這是 `Enter_battie_limit` 沒有 check 造成的：只有原始碼結構與 log 時序吻合，沒有逐步畫面或 `#DBG`。
- 不能說「有活動日的正向路徑壞了」或「正常」：只有 1 次 live 樣本，且該次失敗原因不明。
- 不能說 account1 的 limit 也會失敗：account1 在 17:17:05 時活動鈕已不在，沒有走到 FLOW。
- 這次 RED LIGHT 不是 timeout 跳過（沒有 `STATUS_EXIT` 在 FLOW 內），但 FLOW 失敗後回傳 False，由 `RunPoolNew` 重試；後續兩帳號走「沒有活動鈕」的規則 10 例外出口。
### 待裁示（候選，未擇定；皆需先過 `sikulix-maintain-checklist.md`，改 PokeCard.py 要規則 6 許可）
- (a) 先補證據：在 `PersonalEnterLimit` FLOW 前（或 check 路徑）加一張 `#DBG` 截圖，等下一個有活動日自然發生再判讀（使用者 10-15 規定的唯一措施＝只加截圖）。
- (b) 給 `Enter_battie_limit` 補獨立 `"check"` 鍵（沿用原行為當探測，只在 action 傳新參數），避免探測與執行共用同一個 `pic_click`；需要先有證據證明失敗是探測造成。
- (c) 維持現狀，等下一個有活動日。
- 晉升計數：這天不算 `RunPoolNew` 的成功確認事件（RED LIGHT），保持 0／5，不歸因為 `RunPoolNew` 本身失敗（失敗在 `PersonalEnterLimit` FLOW 的進場步驟）。
### 11-18 §4 檢查清單核對（`sikulix-maintain-checklist.md`，候選 (a)(b)）
- 群組 2：候選 (b) 就是補 `"check"` 鍵，需沿用調整前行為、新參數只放 `"action"`；群組 4：check 內的探測維持裸 `exists()`，不換 `method="find"`；群組 3：兩個候選都不涉及延長 timeout。候選 (a) 只加截圖，不新增動作。未動手，等裁示。

## 裁示結果（2026-11-18，`/game-log-review` 結尾詢問）
- 題目：第一次實跑走到 `limit event found` 後 FLOW 失敗、17:16:42 RED LIGHT、又回報 `no limit event`，且沒有畫面，要怎麼處理。
- 使用者原話：「參考 /game-fix 之後再一次給我方案」。
- 據此（只記錄，未動手）：**這不是選定修法**，是要我照 `/game-fix` 流程整理具體方案後再給使用者選；使用者尚未選定，`待裁示` 維持未裁示。
### 方案草稿（依 game-fix 流程整理，未動手）
- 步驟 0：過檢查清單（群組 2、4，見上方 §4 核對）並做 known-good 快照。
- 步驟 1：讀 `PersonalEnterLimit` 與 `Enter_battie_limit`（`PokeCard.py:800-820`）呼叫鏈，列 timeout 出口；確認 17:17:05、17:17:51 的 `no limit event` 是同一函式在 RED LIGHT 之後又被呼叫，還是另一條路徑（目前只有 log 時間，沒讀過呼叫關係，不能說）。
- 步驟 2：只加 `#DBG` 截圖（`Enter_battie_limit` 前後各一張，不新增動作）；不先補 check 鍵，因為還沒有畫面證據說明是「按鈕沒點到」還是「點了但畫面不同」。
- 步驟 4～6：用 `PokeCardTest.sikuli` 單跑該函式，條件是**活動仍在**（11-18 17:16:09 看到活動鈕，是否仍在要實際開遊戲看）；單跑拿到畫面後回頭決定要不要補 check 鍵（群組 2 規則：沿用調整前行為，新參數只放 action）。
- 步驟 7～9：跑完 `ExitAPP()`、拔 `#DBG`、清測試截圖並封存。
- 風險：活動已結束就單跑不到；`RunPoolNew` 晉升計數維持 0 直到走到乾淨的活動日。

## 裁示結果（2026-11-19，`/game-fix --all` 階段 B）
- 題目：第一次限時活動實跑走到 `limit event found` 後 FLOW 失敗、RED LIGHT、沒有畫面，要怎麼處理（選項：只加截圖／補獨立 check／維持現狀）。
- 使用者選擇：「只加截圖，等活動日再看（建議）」。`待裁示` 標為已裁示（候選 (a)）。
- 據此決定：走 `/game-fix`，只在 `Enter_battie_limit` 前後各加一張 `#DBG` 截圖，不新增動作／函式／fallback，也不先補 check 鍵（使用者 10-15 規定）；實作前先確認活動鈕仍在，否則只能加碼不能單跑驗證。

## game-fix 處理（2026-11-19，`/game-fix --all` 階段 C，候選 (a)）
### 事實
- `PokeCard.py:801` 於 `limit event found -> FLOW start` 之後、FLOW 之前加 `common.CapturePic("<HHMMSS>_<帳號>ELPre")  #DBG`（＝點 `Enter_battie_limit` 之前的畫面）；`PokeCard.py:828` 於 `run_flow` 回傳之後、GREEN／RED LIGHT log 之前加 `..._<帳號>ELPost<0|1>  #DBG`（結尾數字＝FLOW 結果，0＝失敗）。兩處都只加截圖：沒有新動作、函式、fallback，也沒有補 `"check"` 鍵（使用者 10-15 規定、11-19 裁示）。
- 語法：Blender Python3 `ast.parse` OK。`account_name` 是 `PersonalEnterLimit` 的參數；檔名格式與同檔其他 `CapturePic` 一致。
- 已做 known-good 快照 `D:\GameKnownGood\PokeCard\2026-11-19_0859`（同日已含在項目①前取得，本次改動後於此快照之上）。
### 不能說
- 還不知道 FLOW 失敗是「按鈕沒點到」、「點了但畫面不同」還是別的；沒有畫面證據前不補 check 鍵、不歸因於 `Enter_battie_limit` 探測／執行共用 `pic_click`。
- 這次**沒有 live 實跑**：限時活動是否仍在、單跑需開遠端機兩個 MuMu 視窗；使用者裁示就是「等活動日再看」，故狀態是「已改、未 live 驗證」。
### 待驗證（我的觀察項，不是使用者待辦）
- 下一次自然／手動跑到 `limit event found` 時，到 `0AutoLog\Detail\` 找 `*ELPre.png`／`*ELPost?.png`，對照主 log；若 `ELPost0`，打開它判讀失敗畫面，再決定要不要補 check 鍵。
- 查出原因並處理後，`#DBG` 兩行要拔（item 規定在此之前保留）。
### 待裁示
- 無（候選 (a) 已裁示；(b) 補 check 鍵等畫面證據）。

### 裁示結果（2026-11-19 收尾，`/game-fix --all` 結尾詢問）
- 問題：`PersonalEnterLimit` 內 11-19 加的兩張診斷截圖（`ELPre`／`ELPost<0|1>`，`PokeCard.py` 約 :800、:827）要不要先拿掉。使用者選「**留著，查完再拿掉（建議）**」→ 決定：保留，`待裁示` 標為已裁示。
- 下一步：等下一個有限時活動日自然走到 `limit event found`，看 `Detail\*_ELPre.png`、`*_ELPost*.png` 判讀 17:16 `clickCheck fail／unknown stage` 的原因；原因確定、修好並 live 驗證後才拔 `#DBG`（規則 8 步驟 8）。這之前不得算進 `RunPoolNew` 晉升計數（STATE.md 現為 0）。

## 2026-11-21 /game-log-review pokecard（11-21 遊戲日一輪；對照 11-18／11-19）
### 事實
- 目標對應：兩個帳號每日任務收完的 `RunPoolNew(limit)`。11-21 run（15:05:30→17:25:54）內 limit 段 17:20:46 開始、17:25:54 `COMPLETE target=limit`，乾淨結束。
- `PersonalEnterLimit` 本輪三次呼叫（主 log `PokeCard_2026-11-21_Log.txt`）：
  1. account2：17:21:53 Enter_battle OK → 17:21:55 Enter_personal OK（約 2 秒）→ 17:21:56 `no limit event -> skip (STATUS_EXIT)`。
  2. account1：17:22:35 Enter_battle OK → 17:24:07 Enter_personal OK（**92 秒**）→ 17:24:22 `limit event found -> FLOW start`（又隔 15 秒）→ 17:24:27、17:24:53 `WheelToTarget clickCheck fail break` ×2 → 17:24:54 `RED LIGHT - FLOW failed`。
  3. account1 重新進入：17:24:56 `enter` → 17:25:27 Enter_battle OK → 17:25:30 Enter_personal OK（約 3 秒）→ 17:25:31 `no limit event -> skip`。
- 截圖：`172422_account1ELPre.png`（`PersonalEnterLimit` 進 FLOW 前）是「對戰」hub 頁，不是有 分級對戰／活動 按鈕的單人對戰頁；`172454_account1ELPost0.png`（FLOW 失敗後）兩個視窗都在 HOME。
- 原始碼對照（`Enter_personal` :615、`PersonalEnterLimit` :784–837）：`Enter_personal` 點 單人對戰 按鈕後等 分級對戰 90 秒，逾時直接 `pass`；之後 `exists(分級對戰,15) and not exists(活動,0)` 成立才印「no limit event -> skip」，其餘情況（包含「分級對戰根本沒出現」）一律印「limit event found -> FLOW start」。第 2 次呼叫的 92 秒＋15 秒，與「等滿 90 秒逾時＋15 秒探測失敗」的時間軸一致。
- 對照 NAS `PokeCard_2026-11-18_Log.txt`：17:14:21 Enter_battle OK → 17:15:53 Enter_personal OK（92 秒）→ 17:16:09 `limit event found` → 17:16:42 `RED LIGHT - FLOW failed` → 17:17:02 重進 → 17:17:05 Enter_personal OK（3 秒）→ `no limit event -> skip`；另一帳號 17:17:48–17:17:51 也是 `no limit event`。**時間序列與 11-21 逐項相同**。
- 11-19（NAS）兩個帳號各一次，Enter_personal 都在 3 秒內、都 `no limit event -> skip`，沒有出現 found。11-20 本次未查。
- 到目前為止「`limit event found`」共出現 2 次（11-18、11-21），兩次後面都接 FLOW 失敗、重進後同一帳號 3 秒就走「no limit event」；沒有任何一次畫面證據顯示 活動 按鈕存在。

### 更正（追加，不覆蓋）
- 本 item／STATE.md 先前把 11-18 的 `limit event found` 當成「限時活動首見／活動按鈕自 11-13 起首見」。11-21 的 `ELPre` 截圖與兩次相同的時間序列顯示，這個解讀沒有證據支持（11-18 當時沒有截圖，不能反過來證明它是誤判）。後續不再以「found」當活動存在的證據。

### 不能說
- 不能說 11-18／11-21 沒有限時活動：沒有 單人對戰 頁的畫面。
- 不能說為何 account1 第 2 次呼叫的 單人對戰 點擊沒有換頁（沒有點擊當下的畫面；`ELPre` 已是 90 秒逾時＋15 秒探測之後）。
- 不能說 11-18 也是同一種誤判：只有時間序列相同，沒有截圖。
- 不能說 `RunPoolNew(limit)` 已驗證：目前 live 只走過「no limit event」跳過，而且其中兩次是誤進 FLOW 後重進才走到；真正有活動的正向路徑沒有看過。

### 待裁示
- 這是 [目標：兩個帳號每日任務收完] 中 `RunPoolNew(limit)` 的分支判斷。兩次「找到活動」都疑似誤判，浪費約 2.5 分鐘並多一輪重進。候選（動程式碼，一律另走 `/game-fix`，本次不動）：
  - (a) `Enter_personal` 在 分級對戰 沒出現時「重點 單人對戰」重試，而不是逾時就 `pass`（`PokeCard.py` :615，90 秒 `pass` 屬於 skip 式逾時，違反 game-fix 規則 10）。
  - (b) 「found」分支改成要「正向證據」：必須實際看到 活動 按鈕才進 FLOW；分級對戰 沒出現不得視為有活動。
  - (c) 先不改，等一個真正有限時活動的日子（`ELPre`／`ELPost` 兩張 `#DBG` 截圖保留）。
- 檢查清單核對（`sikulix-maintain-checklist.md`）：(a) 是重試而非延長 timeout；(b) 是補「正向判定」。兩者都不是「加長等待」，沒有踩群組 3；改動要保留 `region=`（群組 4）。
- `RunPoolNew(limit)` 晉升計數維持 0。

### 裁示結果（2026-11-21，/game-log-review 結尾詢問）
- 使用者選「改成『看到活動才算有活動』（建議）」＝待裁示 (b)：`PersonalEnterLimit` 的 found 分支要有正向證據（真的看到活動按鈕），看不到就重新點一次單人對戰再判斷。`待裁示` 已裁示。
- 決定的下一步：**fix**，另走 `/game-fix`（本次 review 不動程式碼）。(a)「`Enter_personal` 逾時改重試」使用者未選；`Enter_personal` 的 90 秒後 `pass` 屬規則 10 的跳過式出口，修 `PersonalEnterLimit` 時於 item 記錄、不越權擴大。
- `RunPoolNew(limit)` 晉升計數維持 0；尚未動手、尚未 live 驗證，不是「已修復」。
### 2026-11-22 `/game-log-review pokecard`（第二輪）：C-2 `PersonalEnterLimitNew` 最後一輪單跑（14:20:17→14:33:31，`target=limit`，log 檔 `PokeCard_2026-11-22_Log.txt`）
#### 事實
- 14:11:04 先有一次 `RunPoolNew START target=limit`：14:11:43 `EnterGame launching account1`、14:13:34 `RunCMD need check` 之後沒有任何 log，沒有 `COMPLETE`、沒有 `ExitAPP`。截圖 `141339_account1EnterLa.png`（14:13）：遠端桌面是空桌面、沒有 MuMu 視窗。14:20:16 下一次啟動 `RemoteRun_lock.txt wait` 與 `Semaphore released` 同一秒，代表當時鎖已不在。這一段是誰中止、鎖是誰刪的，log 沒有記載。
- 14:20:17 `RunPoolNew START` → 14:25:37 `EnterGame OPEN 286s`（兩帳號一起開）→ 14:31:51 account1 `enter` → 14:32:12 `Enter_battle OK` → 14:32:19 `PersonalEnterLimitNew: no limit event -> skip (STATUS_EXIT)` → 14:32:38 account1 `ExitAPP`；account2 14:32:41 `enter` → 14:33:10 `Enter_battle OK` → 14:33:16 `no limit event -> skip` → 14:33:31 `ExitAPP start/finish` → `RunPoolNew COMPLETE target=limit` → 14:33:33 鎖 deleted。兩個帳號各自 ExitAPP 完才放鎖。
- 截圖 `143218_account1ELNone.png`、`143315_account2ELNone.png`：兩個帳號都停在「對戰」頁，只有 隨機對戰／分級對戰／牌組，沒有活動按鈕；與 log 的 `no limit event` 一致。
- 沒有 Exception、`RebootRemote`、`CRDGone`、`EnterGame fail`；現在鎖檔不在、沒有 `java.exe` 行程。
- `PokeCard.py` 的 `#TMP C-2 單跑 limit` 區塊仍在（檔案最後修改 00:43，這輪沒有改程式碼）。
#### 不能說
- 不能說正向路徑（真的有活動按鈕時進 FLOW）已驗證：今天沒有活動，3 次 live（11-22 13:00 與本輪兩帳號）都只走過「看不到→skip」。
- 不能說 11-22 14:11 那一段為何中止、誰放的鎖。
- 不能說 `RunPoolNew(limit)` 晉升計數 +1：這是單跑，不是排程輪（規則 11）；計數維持 0。
#### 待裁示
- 無新增。C-2 的 `#TMP` 區塊、`ELNone` `#DBG` 要拔掉、運作邏輯寫進 `agent/PROJECT.md`，是 `/game-fix --all` 階段 C 的收尾動作，不是新裁示。

## 已搬至（2026-12-05 領域規則掃描）

- agent/AGENT.md 規則 15；agent/PROJECT.md §8
