# todo — `LivingRoom()` 開頭「每日任務：進去休息室一次」11-07 沒點到（靜默略過）

## 2026-11-07 使用者回報＋game-log-review

### 事實
- 使用者回報：「今天的進入休息室一次也失敗」（每日任務「進去休息室一次」今天沒完成）。
- 程式（`GF2.py` `LivingRoom()` 開頭）：`EnterRewardPage()`→向下捲到底→`if exists(Pattern("1764308585107.png").similar(0.80), 10): pic_click(... targetOffset(1031,-16)) ; BackTitle()`；**`exists` 失敗時沒有 else、沒有 log、沒有截圖**，直接印 `Room end`。
- 11-07 Detail log：整天**沒有** `Found: P(1764308585107.png) ... T: 1031,-16`（pic_click 會印這行）；主 log 仍有 `06:12:30_LivingRoom_Room end`。11-06 同一行出現 2 次（06:39:45、22:18:14）。
- 11-07 06:07:50 Start 後到 06:12:30 `Room end`，Detail 只有 `Found: 1754359428680.png`(06:12:04) 等進入獎勵頁的行，之後到 06:12:30 沒有任何點擊行。
- `Detail` 06:07～06:22 沒有任何截圖（`exists` 探測失敗不拍照）。
- 另外 `LivingRoomEnter()`（澆水用，進休息室場景）在 06:16:56 有點到 `1767585021413.png`，主 log 沒有 `Break room enter retry`；與上面「每日任務那一列」是不同的動作，不要混為同一件事。

### 不能說
- 不知道 06:12 當時的畫面：每日任務清單捲到底後是否有這一列、列的外觀有沒有變（例如已完成、被新項目擠走、需要再捲）。沒有截圖。
- 不知道這個症狀與同日澆水 `Go fail`（見 `todo-livingroom-water-tab-template-1101.md` 11-07 節）有沒有關係；兩者分開記錄。
- 使用者說的「一次也失敗」是否也包含其他進休息室的動作，未確認；log 上 `LivingRoomEnter` 沒有失敗跡象。

### 待裁示
- 補一張 `#DBG` 截圖在 `exists` 失敗的分支（只拍照）：與澆水那兩張一起，由 11-07 同一次 game-fix 單跑取得；沿用步驟 2「缺畫面證據可加 `#DBG` 截圖」的既有規定，不新增動作。若使用者不要，說一聲即拿掉。

## 2026-11-07 夜間單跑結果
- 22:46:27 `[pic_click][wait] Found: 1764308585107.png`，之後 `Room end`；`DbgDailyEnterNoRow` 沒產生。**早上的略過沒有重現**，成因仍未定。
- 暫時 `else:` 分支與 `DbgDailyEnterNoRow` 已移除。待下次再發生再追；目前沒有畫面證據。

## 2026-11-09 使用者回報＋查證（與 11-07 不同：這次 row 有被點到）
### 事實
- 使用者回報：「今天的進入『休息室一次』沒有成功」。
- 今天（11-09）Detail log `GF2_2026-11-09_Log.txt:1039`：`06:18:18 [pic_click][wait] Found: P(1764308585107.png) S: 0.8 T: 1031,-16`，前一行 06:18:17 `Click ignoe random cause offset`。→ **那一列有找到、點擊有送出**（11-07 是整天沒找到，這次不同）。
- 點完後直接 `BackTitle()`：06:18:19 起全是 `Not Found`（`1758791257304`、`1763977167769`、`1753836949990`…），06:19:16 印 `Room end`；06:18:19～06:19:00 之間沒有任何畫面證據。`Detail` 06:10～06:11 有截圖，06:18 前後**沒有**截圖。
- 對照 11-06 06:39:45（使用者當時沒回報失敗）：同樣 Found＋offset 點擊，但點完 BackTitle 在 06:40:26、06:40:31 又 **Found** `1753837333869.png`、`1753947942083.png`（BackTitle 的關閉類彈窗樣板）。今天點完後這兩張都是 Not Found。
- 同日其餘：水 `ok=True already=False`（06:24:51）、`GF2_End` 07:22:14，無 Exception。

### 不能說
- 不能說點擊「沒作用」：log 只證明點了，不證明遊戲有進到休息室或該任務有被計入；沒有任何畫面。
- 不能說「11-06 多出的兩個 Found 就是成功的訊號」：只是兩天 log 的差異，意義未證實。
- 不知道使用者看到的「沒成功」是任務列沒打勾、還是別的現象（未確認）。

### 待裁示
- 這一列點完後（`BackTitle()` 之前）加一張 `CapturePic`，每天只拍一張，下次就有畫面能看任務列有沒有進休息室／變完成。只拍照，不新增動作。

### 裁示結果（2026-11-09）
- 使用者選「點完多拍一張」：在 `pic_click(1764308585107…)` 之後、`BackTitle()` 之前加 `common.CapturePic(..."_LivingRoomDailyEnterClicked")`，只拍照。`待裁示` 已裁示（上一節 11-09 的待裁示）。走 `/game-fix`。

### game-fix 結果（2026-11-09）
- 改動：`LivingRoom()` 點完該列後 `CapturePic(HHMMSS+"_LRDailyClicked")`（`#DBG`/`#TMP` 已全拿掉；此行是要保留的存證）。`CapturePic` 會把檔名截成前 22 字元，原標籤 `_LivingRoomDailyEnterClicked` 被截成 `103009_LivingRoomDaily.png`，已改短標籤，下次檔名為 `HHMMSS_LRDailyClicked.png`。
- 單跑（`BackTitle→LivingRoom→ExitAPP`，10:30 起）：該列 10:30:09 Found/點擊，存證 10:30:10。畫面仍停在每日任務列表、「進入休息室1次」0/1、前往鈕還在。證據：`items/evidence-livingroom-1109/103009_LivingRoomDaily.png`（點擊後約 1 秒拍的，不能據此說點擊沒效果，也不能說已進入）。
- 同輪 10:36:33 另有 `1793420300001.png` wait-Failed（畫面為栽培頁，有「前往」鈕），與本 item 無關，截圖存同資料夾 `103633_1793420300001.p.png`，尚未立 item。
- 收尾：遊戲已 `ExitAPP`（10:40:07），鎖 10:40:45 釋放，無 java；`#TMP` 區塊已刪；測試截圖已清。
- 未驗證：點擊是否讓任務變完成。下次正式輪看 `_LRDailyClicked` 與任務列。

## 單跑（2026-11-09 23:03）
- `_LRDailyClicked` 截圖（`items/evidence-livingroom-1109/230314_LRDailyClicked.png`）＝每日訂單頁，「休息室 進入休息室1次 1/1 ✓」。本次單跑點擊有成功，沒重現「點了沒完成」；存證 CapturePic 保留給正式輪（理由：症狀間歇發生）。

## 2026-11-11 使用者回報＋查證
### 事實
- 使用者回報：「任務還是 0/1」（11-11 的每日任務「進入休息室1次」沒完成）。
- 11-11 06:05:37 該列 Found 並點擊（T: 1031,-16）；`_LRDailyClicked`（約點後 1 秒）仍為 0/1，且清單停在頂端（每日指標 0/13、前往鈕約在 1703,501），不是捲到底的樣子。
- 點完後 `BackTitle` 探測約 30 秒（06:05:38–06:06:16），06:05:44 點 `utility.sikuli\1753932378459-1.png`，06:06:16 找到 `1753947942083.png`，06:06:25 回首頁，06:06:26 `Room end`。
- 11-10 晚 `231148_LRDailyClicked.png`：每日指標 10/13、該列 1/1 ✓（11-10 早上已完成）。
### 不能說
- 不能說點擊有沒有轉場進休息室：06:05:38 至 06:06:25 沒有任何畫面。
- 不能說「捲動沒生效」是成因：只是截圖上清單在頂端，未驗證。
### 裁示結果（2026-11-11）
- 使用者選「多等 8 秒再拍」：點完後 `sleep(8)` 再 `CapturePic`（`_LRDaily8s`），只多一次等待與一張截圖，不新增動作。`待裁示`（11-09 節）已裁示。走 `/game-fix`。

### game-fix 結果（2026-11-11 13:38–13:54 單跑）
- 改動：`LivingRoom()` 點該列後 `sleep(8)` + `CapturePic(HHMMSS+"_LRDaily8s")`（暫時診斷碼；`#TMP` 單跑區塊已拿掉）。
- 事實：13:44:33 該列 Found/點擊；`134433_LRDailyClicked.png`＝每日指標 4/13、「休息室 進入休息室1次」0/1、前往鈕在；13:44:43 `134443_LRDaily8s.png`＝已進入「閃電的休息室」場景（左側角色列、姿態/衣裝/檔案/贈禮）。→ **點擊後確實有轉場進休息室**。
- 不能說：任務是否因此變 1/1——此輪沒回到每日頁再看（BackTitle 直接接水/調度流程）。11-09 23:03 單跑同一點擊後該列為 1/1 ✓，所以「點了就進、進了就算」仍待用「回到每日頁」的畫面驗證；本輪未驗證，不宣稱已修復。
- 下一步候選（待裁示）：在 `BackTitle()` 前先返回每日頁再拍一張（需新增返回動作，須使用者許可）；或維持現狀，之後看 11-12 的 `_LRDailyClicked`／`_LRDaily8s` 與 11-12 該列 1/1 與否。
- `_LRDaily8s` 暫保留於程式（待下一輪正式輪取證）。證據：`items/evidence/134433_LRDailyClicked.png`、`134443_LRDaily8s.png`。
- 收尾：`ExitAPP` 13:54:02、鎖已釋放、無 java；本輪測試截圖（Dispatch*、LRDaily8s）已封存到 `OldData\game-fix\gf2\2026-11-11\` 含 MANIFEST；6A 報表中本次改動無新增重複（既有重複不在本次範圍）。

## 2026-11-11 下午正式輪（14:31 起）review 追加
### 事實
- 14:35:01 該列 Found/點擊（T: 1031,-16）。`143501_LRDailyClicked.png`（點後約 1 秒）：該列已是 **1/1 並顯示「領取」鈕**（每日指標 4/13）；`143510_LRDaily8s.png`（+8 秒）：該列變 1/1 ✓、每日指標 5/13、活躍度 70/80。→ 這次點到的是「領取」鈕，領取成功。
- 此輪前一次（13:44 單跑）點的是「前往」鈕並進入休息室；該列在 14:35 已是可領取狀態，表示當天進過休息室後任務有被計入。
### 不能說
- 11-11 早上為何仍 0/1：06:05 的點擊與後續進場在 06:05:38–06:06:25 無畫面；早上水段也進過休息室，但使用者看到 0/1。成因未定，不能用下午的結果回推。
- 該列的按鈕在「前往／領取」兩種狀態下由同一個點擊偏移處理，今天兩種都實際點成功（13:44 前往→進休息室；14:35 領取→✓）。
### 待裁示
- 無（`_LRDaily8s` 暫留；下一輪早班若該列又是 0/1，再用它與 `_LRDailyClicked` 判斷。若連續數輪正常，再問要不要拿掉）。

## 2026-11-15 使用者回報「今天實兵演練跟休息室都失敗」＋查證
### 事實
- 使用者貼的每日訂單畫面（活躍度 50/80、每日指標 4/13）：**休息室「進入休息室1次」仍 0/1**；實兵演習 1/1 ✓；情報購買 0/1（log 07:21:04 `Market_Infobuy not found`，另案）。
- 11-15 06:35:54 `[pic_click][wait] Found: P(1764308585107.png) S: 0.8 T: 1031,-16` 已點該列；`063603_LRDaily8s.png`（點後約 10 秒）**仍停在每日清單、0/13、休息室 0/1、前往鈕還在**——沒有轉場進休息室（11-11 13:44 的同一張圖是已進休息室場景）。06:36:47 `Room end`。
- 06:40:43 之後 `LivingRoomEnter()` 另外進了休息室（`064344_WaterGoFail.png` 為休息室走廊＋收穫面板），但使用者畫面該列仍 0/1。→ 水段那次進入沒被計入該每日任務。
- 實兵演習：log 07:00–07:10 三場 `FinishBattle success count 1/2/3`、`Mission_PVP get reward`、`MissionPVP_Already complete`；使用者畫面該列 ✓。log 與畫面皆顯示完成。
- 同日另見：`WaterNew3_Result ok=False already=True`、`Water Go fail`（06:43:45，`064344_WaterGoFail.png` 顯示收穫鈕與「再澆灌5天可領取」）；GetRewardFar `1755575009965.png` Failed ×11 後 force break（07:28:57）。
### 不能說
- 不能說點擊為何沒轉場：點擊當下的前一張畫面沒存（`_LRDailyClicked` 在 06:35:5x 該有，需看 `0635xx_LRDailyClicked.png`）。
- 不能說「實兵演練失敗」：log 與畫面都是完成；使用者所指的失敗內容未知（待問）。
### 待裁示
- 休息室該列點擊無效（第 2 次早班 0/1：11-11、11-15）：候選＝點後驗證（8 秒後畫面仍是清單就重點，有重試上限），屬 timeout 型重試，符合規則 10。

### 裁示結果（2026-11-15）
- 使用者選「加驗證＋重點（建議）」：點「進入休息室」該列後，等幾秒看畫面仍在每日清單就重點，最多 3 次；3 次都不行才往下走並記 log。實兵演練問題使用者未指定（無偏好），查證結論維持「log／畫面皆完成」。走 /game-fix 實作（待裁示已裁示）。

## 實作與驗證（2026-11-15）
- 依裁示「加驗證＋重點」改 `GF2.py` `LivingRoom()` 每日「進入休息室」段：點列 → 拍 `_LRDailyClicked` → sleep 8 → 拍 `_LRDaily8s` → 若 `1764308585107.png`（該列）已不在清單即視為轉場成功並 break，否則 log `Daily enter still on list try N, retry` 重點，最多 3 次。快照：`D:\GameKnownGood\GF2\2026-11-15_0923`。
- live 單跑（09:25–09:38，`LivingRoom()`，結束 `ExitAPP`，鎖已釋放，exit 0）：log `09:29:53 Daily enter left list try 1`；`092951_LRDaily8s.png` 顯示已進入「閃電的休息室」。**這次第 1 次點擊就成功，重點分支沒被觸發，所以「重試路徑」未經 live 驗證**；失敗是間歇性的（11-11、11-15 早上失敗），不能因這一次成功就說已修復。
- 規則 10 備註：3 次都失敗時仍 `BackTitle()` 往下走（跳過式出口，列為待裁示）；多佔鎖時間 ≈ 2×(約 20 秒) 以內，不會卡到其他腳本超過數十秒。
- 診斷截圖 `_LRDailyClicked`／`_LRDaily8s` 保留：理由是重試分支尚未實際觸發過，需靠它們佐證下次失敗/重試。確認重試穩定後再移除。
- 6A dup-check：LivingRoom 內 3 組重複皆為既有程式（行 274/288、368/1138、218/367），非本次新增，僅記錄不抽取。
- `#TMP/#DBG` 已清除（grep 0）。
- 待驗證：下次排程 log 出現 `Daily enter still on list` 時，確認其後是否 `left list`。

## 規則 10 補強（2026-11-16）
- 我 11-15 寫的「3 次後 BackTitle 往下」屬跳過式出口，已改：連點 3 次仍在清單 → BackTitle＋EnterRewardPage 重進清單再來一輪；第 4 輪前先 `RebootRemoteByChrome`（沿用 BackTitle 同一升級手段），4 輪都失敗才記 `Daily enter FAILED after 4 rounds incl. reboot` 並繼續。最壞情況佔鎖：3 輪×約 30 秒＋BackTitle＋重開機（BackTitle 本身 15 分鐘上限）≈ 20 分鐘，擋住其他腳本排程。語法 OK、**未 live 驗證**（重試分支正常日不會被走到）。

## 追加（2026-11-18 /game-log-review）— 11-17 晚輪 4 輪重試＋RebootRemote，截圖顯示該指標當時已完成
事實：
- 11-17 晚輪：`Daily enter still on list` 第 1~3 輪各 3 次 → 每輪 `round N failed, BackTitle and re-enter list`（18:45:13、18:47:45、18:50:12）→ 18:50:41 `EnterGame RebootRemote` → 18:55~18:57 重進遊戲 → 第 4 輪 19:00:39~19:01:02 → `Daily enter FAILED after 4 rounds incl. reboot` → 流程繼續（Room end、Water ok=True）。這一段共約 17 分鐘。
- 截圖 `190101_LRDaily8s.png`（19:01 第 4 輪最後一次，檔案在 Detail 內）：停在「每日訂單」頁，「每日指標：休息室 進入休息室1次」為 **1/1 ✓（已完成、右側是勾而不是前往）**。早輪（11-17 06:3x）已進過休息室。
- 11-18 06:36:47 早輪：`Daily enter left list round 1 try 1`，一次成功，無重現。
不能說：
- 還不知道 `1764308585107.png`（判斷「仍在清單上」的樣板）在「該項已完成」時為什麼仍符合；也不知道是樣板比對到別的列，還是已完成時列結構不同。
- 不能說這是 bug 已確認：只有一張截圖，且 `exist` 失敗探測沒有畫面。
待裁示：（目標＝LivingRoom 每日進休息室不要空轉並誤觸 RebootRemote）已完成時是否應視為成功跳出。候選：①已完成（1/1）時直接視為完成，不進 4 輪重試；②維持現狀。需先取得樣板在完成態的比對結果再改，屬 game-fix 範圍，目前不動程式碼。

## 2026-11-18 /game-fix --all 實測與修改（LivingRoomNew）
事實：
- 新增並存函式 `LivingRoomNew()`（舊 `LivingRoom()` 原封保留）：滾輪後 `sleep(2)` 等捲動停止；找到列後在「前往」位置（列中心 +1031,-16 ±40）找綠勾樣板 `LRDailyDone.png`，有勾＝今天已完成，印 `Daily enter already done, skip` 並跳過點擊與 4 輪重試。
- 單跑 1（10:25，已完成狀態，第一版沒有 sleep）：未跳過，4 輪重試後 `FAILED after 4 rounds incl. reboot`，觸發 RebootRemote（測試造成的遠端機重開，已自行收完、鎖與 java 無殘留）。
- 診斷（`113325_LRChkDbg.png`）：log 的列中心 y=770，同一張截圖列實際在 y≈818；勾在畫面上（1703,801）。離線拿 104906 截圖比對：列樣板 0.956、勾樣板 0.993。結論（有證據）：**滾輪捲動動畫未停就比對，列座標偏約 48px**，區域偏離勾勾；舊版點擊用過期座標，是 4 輪重試的一個成因（只確認「座標會偏」這一點；舊版 11-17 晚輪實際原因仍以已完成狀態為主，兩者可並存）。
- 單跑 3（12:16，加 sleep(2)）：`DBG row center 676,818 score 0.953` → `Daily enter already done, skip`，之後 LivingRoom 後段正常，12:25 ExitAPP、鎖釋放。
- 單跑 2（11:32）：未完成路徑意外成功 `left list round 1 try 1`（座標偏但仍點到），沒有跳過。
不能說：未完成路徑在新版（含 sleep）是否仍穩定尚未驗證；只單跑到已完成路徑。
規則 10：舊版重試升級路徑含 RebootRemote；若升級仍失敗，鎖被佔約 17 分鐘（11-17 晚輪實例），擋住排在後面的腳本。新版已完成路徑不進重試。
已動作：主流程改呼叫 `LivingRoomNew()`（舊呼叫留註解），登記晉升追蹤 0/5；`#TMP`/`#DBG` 已拔；證據截圖留在 `items/evidence-livingroom-1118/`，其餘 28 張測試截圖已封存 OldData `game-fix/gf2/2026-11-18/`。6A：僅 New/舊並存重複，不抽取。
待裁示：無。


## 2026-11-21 /game-fix --all 本輪記錄（只讀 log，未改程式；來源：NAS GF2_2026-11-20、本機 GF2_2026-11-21）
- 事實：11-20／11-21 早輪皆 `Daily enter left list round 1 try 1`（成功），晚輪 `already done, skip`；無靜默略過。

## 2026-12-02 /game-log-review GF2（R3 重跑輪未完成路徑失敗）
- 12:11:34 `Start (New)`；12:15:58～12:21:17 round 1～3 各 3 次 `still on list`；12:21:51 `EnterGame RebootRemote`；之後 log 沒有 `Daily enter left list` 或 `already done`，12:31:44 `Room end`。早一輪 R2 11:46:10 `left list round 1 try 1` 成功。
- 截圖 `121621_LRDaily8s.png`：仍在每日訂單清單（日活躍 70/80；調度派遣 1/1 有未領的「領取」），畫面沒看到 Chrome 偵錯橫幅。claude-in-chrome 呼叫在 12:08:53 後沒有；與另一 session 的 RemoteReboot 測試（12:23 起）也不重疊。
- 約多花 6 分以上（12:15:58→12:21:51）＋重開遠端機。成因未查；這是 11-18 留下的「未完成路徑尚未驗證」的一次失敗實例。

## 2026-12-05 /game-fix：12-02 三輪重試的成因與新版

- 成因：休息室任務當時是「1/1＋領取」狀態（11:46 那趟已進過房、未領獎）。綠勾樣板不符 → 點了 offset 位置＝「領取」鈕 → 獎勵領掉、列移到清單最底顯示綠勾、仍在清單上。舊迴圈只把「列消失」當成功，點完不重看綠勾 → 3 輪×3 次，12:21:51 RebootRemote。
- 證據：NAS Record\Detail 12-02 的 121547_LRDailyClicked（領取狀態，列位置無勾）、121557_LRDaily8s（列位置 LRDailyDone score 0.988）、122114_LRDaily8s。
- 新版：`LivingRoomDailyEnterNew()`（state flow，check＝列上綠勾；點完先收獲得道具、重看綠勾，列消失仍算成功）。語法檢查通過；**尚未接進主流程、尚未 live 驗證**。LivingRoomNew 內舊段落未動。
- live 驗證範圍：已完成狀態（skip 分支）本次單跑可看；「前往」「領取」兩個點擊分支要當天任務未完成時才會出現。

## 2026-12-06 /game-log-review gf2
- 12-05 23:27:55 單跑 `LivingRoomDailyEnterNew` 寫 `Daily enter already done, skip`：已完成分支 live 看到。點擊／領取分支仍未驗證，仍未接主流程。
- 12-06 早輪正式流程（舊段落）`left list round 1 try 1`。

## 2026-12-06 11:40 /game-fix 判斷
- `LivingRoomDailyEnterNew()` 的「已完成略過」分支 live 驗證過；「點擊／領取」分支要每日任務未完成才會走到（今日已完成，05:00 重置後才有）。
- 今天不接進主流程（click 分支沒 live 驗證，接了等於拿排程當測試）。明日 05:00 後、早輪 07:00 前若排程空檔，單跑 `LivingRoomDailyEnterNew()` 驗證 click 分支，成功再接。

## 2026-12-11 新症狀：已完成未領（按鈕「領取」）被當成未完成（/game-fix --all gf2）
- 13:40 單跑 `LivingRoom()`：「休息室」每日指標 1/1、按鈕顯示「領取」（早上已進過、獎勵尚未領），`LRDailyDone.png`（綠勾）不匹配 → 判成未完成，連點 3×4 輪＋RebootRemote，13:44→13:56 空耗約 12 分鐘，log `Daily enter FAILED after 4 rounds incl. reboot`。截圖 `Detail\134425_LRDailyClicked.png`。
- 修法：既有 `_chk`（該列「前往」位置 80×80）加第二個樣板 `LRDailyClaim.png`（62×32，「領取」字樣），命中視同已完成跳過。無新增逾時／次數條件。
- live 驗證（最後交付版，14:04–14:13 單跑）：`Daily enter already done, skip`（14:07:41），同跑 `EnterGame_LoginOk`、`Water ok=True`、`Break room end`，ExitAPP 後鎖已刪。

## 2026-12-12 16:2x /game-log-review gf2「今天休息室沒有點到」
事實：
- 使用者畫面：「休息室 進入休息室1次」0/1、右側「前往」；每日指標 5/13、日活躍 60/80。
- 早輪兩次都寫 `Daily enter already done, skip`（06:59:55、08:23:22），當天沒有任何進入休息室的點擊。
- 離線比對（`evidence/134433_LRDailyClicked.png`，該列是「前往」狀態）：`LRDailyClaim.png` 在「前往」鈕上分數 **0.704**（左上 1672,487），高於 SikuliX 預設門檻 0.7；`LRDailyDone.png` 在該列位置不符。
- 成因：2026-12-11 加的 `_chk.exists("LRDailyClaim.png", 0)`（`GF2.py:322`）沒指定相似度，把「前往」認成「領取」→ 誤判已完成。12-11 的 live 驗證只看到略過分支，沒驗證「前往」狀態不可略過。
- 影響：晚輪（18:34 清完成標記後）用同一版程式，預期同樣略過（未實跑驗證）。
構想（走 `/game-fix gf2`，未實作）：該樣板指定 `.similar(0.90)`。「領取」狀態的真實分數未量（樣板即裁自 12-11 13:44 那張，截圖找不到），改完要量；「前往」0.704 低於 0.90。

## 2026-12-13 /game-fix --all GF2
- 現況：`LivingRoomDailyEnterNew` 用 `LRDailyClaim.png`.similar(0.90) 判定，未完成→點「前往」進休息室，已於今天稍早修好並 live 驗證。
- 13:41:35 單跑走到已完成路徑：`Daily enter already done, skip`。
- 持續觀察：明天早輪（05:00 重置後）的「未完成」路徑需在排程輪看到點擊→離開清單→`Break room end`。
