# RunPool random：隨機對戰清單「滾輪找精英」空轉（2026-11-13）

目標對應：維護 PokeCard 點擊腳本，追蹤 log 異常並決定 fix／accept／defer。本 item 對應使用者 11-13 回報「runpool 常常卡在現在這個畫面」（RunPool random，account2 單跑）。

## 事實（2026-11-13 14:28–14:32 觀察）

1. 卡的畫面：「隨機對戰（C1）」清單，已捲到底，高級 4/4、精英 3/5，「精英」標籤整個在畫面上（截圖 `scratchpad\now.png`，14:28）。
2. log（`PokeCard_2026-11-13_Log.txt`）：`PersonalEnterRandom` 的等級步驟（`PokeCard.py:803`，`WheelToTarget(acc, Pattern("1779246395840.png").similar(0.90), "1783008707463.png", "1778140628893.png", delay=5)`）每圈印 `BattleRepeat wheel target`，約 6 秒一次，到 `WheelToTarget` 內建 3 分鐘上限才 `return False`（`PokeCard.py:599-649`），之後 `unknown stage` → `BackTitle ad found` → 重新 Enter（14:16:20→14:19:20→14:22:20、14:23:22→14:26:21→14:29:18 皆如此）。
3. 同一輪（09:50:30 起）統計：`WheelToTarget finish` 50 次、`wheel target` 717 行、`unknown stage` 33 次、`hoverPic fail break` 27 次、`clickCheck fail break` 9 次。勝場 10/20 自 13:46 起未增加（13:46:01 `win count: 10/20`）。
4. 14:30:22 起該步驟 9 秒內 `WheelToTarget finish`，之後正常往下進對戰（14:31:57 截圖為對戰 VS 畫面）。也就是同一個函式同一張圖，有時 9 秒成功、有時 3 分鐘找不到。
5. 離線比對（SikuliX `Finder` 對 `now.png`，唯讀，不碰畫面；腳本在 scratchpad `ft\ft.sikuli`）：
   - `1779246395840.png`（精英標籤，37x19，2026-05-20 製作）：最佳分數 **0.899**，位置 (1382,662)——位置正確，分數只比腳本門檻 0.90 低 0.001。
   - `1778140628893.png`（hoverPic）：0.919。
   - `1783008707463.png`（clickCheck，另一個畫面的樣板）：0.885，此截圖本就不是它的畫面，不當證據。
6. 樣板與畫面外觀（`cmp.png`）：樣板只是「精英」兩字＋淺色底；畫面上是同樣的字在紫色漸層邊框膠囊內，字形、尺寸相近，肉眼看不出差異。

## 不能說

- 不能說「0.899 就是每次卡住的原因」：只有這一張截圖的分數，沒有別次成功／失敗當下的分數對照；14:30 成功當下的分數未量測。
- 不能說「精英」標籤分數會因捲動位置而變：未驗證（本次只在卡住的捲動位置量測）。
- 不能說這跟 11-12 的領信包裹、能量用完 battle_end 卡住有關：各自獨立 item，本次剛好同一天不代表有因果。
- 14:30 為什麼過了：未知（未量測當下分數，也沒有證據顯示是 3 分鐘重試本身造成）。
- 「清單已捲到底、`end_fallback` 沒傳所以滾輪空轉」：這是事實描述（random 模式沒傳 `end_fallback`），但不是主因判定；目標在畫面上卻沒配到才是此次直接觀察。

## 待裁示

候選（皆不動程式碼，等裁示與 known-good 快照）：
- A. 重新截「精英」樣板（含或不含膠囊邊框），重量 5～10 個捲動位置的分數，確認新樣板穩定 ≥0.95（符合方法論 3：精準度優先於放寬門檻或延長 timeout）。
- B. 只把門檻 0.90 降到 0.85：改動最小，但未驗證是否誤配別的標籤（高級／大師 等同形狀的字）。
- C. defer：先加 `#DBG` 只記截圖＋分數（規則：只加截圖，不新增動作），等下次再發生時用實測分數決定。

## 裁示結果（2026-11-13）：fix（候選 B）
使用者選「只降門檻到 0.85」。`待裁示` 已裁示。範圍＝`PokeCard.py:803`（PersonalEnterRandom 等級步驟）的 `similar(0.90)`→`similar(0.85)`；不新增動作／函式／fallback。`:722`（LimitPick 路徑）同一張圖也是 0.90，使用者未提，不動，只在此註明。誤配風險（高級／大師等同形狀標籤）尚未驗證，需實跑與離線分數對照。

## 實作記錄（2026-11-13 15:30）
- known-good 快照：`D:\GameKnownGood\PokeCard\2026-11-13_1530`（230 檔，依 11-12 的 complete run 證據）。
- 已改 `PokeCard.py:803` 一處：`similar(0.90)`→`similar(0.85)`，行尾加一行註解指向本 item。其餘未動。
- 現役 run（09:50 起）已載入舊版程式，本次修改要下一輪才生效；狀態：**未驗證**，不寫已修復。驗證判準：下次 random 模式進入等級步驟時，`WheelToTarget finish` 穩定在數十秒內、且不再出現 3 分鐘 `wheel target` 空轉＋`unknown stage`；並確認沒有誤點「高級」「大師」。
- 未做：離線多位置分數量測（誤配風險）、`:722` 同圖 0.90。

## 2026-11-13 補註（/game-fix --all pokecard 階段 B）
- `WheelToTarget` 3 分鐘逾時放棄（`return False`）已裁示改成「復原後重試」，見 [todo-find-games-timeout-recurring-20261110.md](todo-find-games-timeout-recurring-20261110.md) 的「裁示結果（2026-11-13）」；與 0.85 門檻是兩件事，分開驗證。
- 0.85 這項本身仍是「已改檔、未 live 驗證」：11-13 16:26–17:16 那輪（RunSelfPVP）沒有走到 random 等級步驟。

## 2026-11-20 `/game-log-review pokecard`：0.85 首次 live 結果（11-19 18:06–00:11 random，`RunPoolNew(random, 20)`）
### 事實
- `PokeCard.py:856` 的 `Pattern("1779246395840.png").similar(0.85)`（精英）在這輪出現 `wait-Failed ... S: 0.85` 共 6 次：18:49:14、18:49:37、21:33:52、21:34:12、21:34:27、21:34:41（`Detail\184914_P(1779246395840.png`、`213352_P(1779246395840.png` 已開）。兩批之後都接 `WheelToTarget finish`，進度往下走（18:49:15、18:49:38 `WheelToTarget finish`）。
- 兩張截圖：隨機對戰清單捲到底，「精英」列被下方「特典卡牌包報酬追加中」橫幅疊住，左下有「牌組」按鈕與返回箭頭疊在該列上；「精英」字樣仍看得到但被橫幅半遮。
- 全日 `WheelToTarget hoverPic fail break` 62 次、`clickCheck fail break` 55 次、`unknown stage` 57 次、`BackTitle generic` 100 次，`WheelToTarget finish` 71 次；18:47:57–18:51:23 單一段：`wheel target`→`hoverPic fail break`（18:48:11）→`unknown stage`→`BackTitle generic ... home verify=0`（18:48:46）→`clickCheck fail break`（18:48:50）→…→`WheelToTarget finish`（18:51:23），約 3.5 分才回到對戰。兩帳號最後仍都 20/20。
### 不能說
- 不能說「橫幅疊住」是 0.85 仍配不到的原因：沒有同一位置無橫幅時的分數對照，也沒量測當下分數（只知 <0.85）。
- 不能說 hoverPic／clickCheck fail 62／55 次都與精英列有關：log 不分目標列，只有精英有 wait-Failed 圖證；其餘各次沒有截圖。
- 不能說 0.85 已修好或未修好：有 wait-Failed 但最後都 `WheelToTarget finish`，無「3 分鐘空轉到逾時」的證據；兩者是否同一種卡法未知。
- 與 [mail-pack item](todo-mail-receive-unswipeable-promo-pack.md) 無因果，兩者分開。
### 待裁示
- 這是 [目標：兩個帳號每日任務收完] 中 random 對戰的效率／穩定度：單輪 6 小時 05 分，其中 `WheelToTarget` 失敗-復原循環反覆。選項：(a) 追精英列（含橫幅是否出現的規律）重截樣板，離線量多位置分數；(b) 先不改，累積第二輪 win_target=20 的數據再判斷；(c) 只加 `#DBG` 記分數。需先過 `sikulix-maintain-checklist.md`（群組 3：精準度優先於放寬門檻／加 timeout）。

### 裁示結果（2026-11-20，`/game-log-review pokecard` 結尾詢問）
- 問題：精英樣板 0.85 仍有 6 次 wait-Failed、每次自行恢復，要不要處理。使用者選「**先不改，累積第二輪（建議）**」→ 決定：defer，不改程式碼；等第二次 `RunPoolNew(random, 20)` 完整長跑的資料（含橫幅是否固定出現、hoverPic／clickCheck 次數）再判斷。`待裁示` 標為已裁示。

## 2026-11-20 補（`/game-log-review pokecard` 第二輪：11-19 遊戲日尾 Run C）
### 事實
- Run C：log 檔 `PokeCard_2026-11-19_Log.txt`，11:27:49 起、至 11-20 14:02:57 被 `CheckDayChanged` 強制結束，約 155 分鐘；`RunPoolNew(random,20)` 沒跑完，結束時 account1 7/20、account2 5/20（共 12 勝），`BattleResult: lose` 12 次。
- 精英列樣板 `1779246395840.png`（`similar(0.85)`）`wait Failed` 7 次（13:13:50–13:18:40，集中約 5 分鐘）。
- 同一輪計數：`WheelToTarget hoverPic fail` 26、`clickCheck fail` 24、`unknown stage` 26、`BackTitle generic` 38、`WheelToTarget finish` 46；Exception 0、RebootRemote 0、EnterGame fail 0。
- 截圖：`131350_P(1779246395840`：精英列被橫幅蓋住一半，另有戰敗結果畫面；`131841_P(1779246395840`：右窗在隨機對戰列表、第三列被「特典卡牌包報酬追加中」橫幅遮一半，左窗空白載入中。橫幅與失敗的關係未證實，這是畫面觀察。
- 對照：Run B（11-19 18:06 起）6 小時 05 分 40 勝 18 敗；Run C 155 分 12 勝 12 敗，敗率明顯較高，且是收斂前的最後一段。
### 不能說
- 不能說精英失敗造成這輪沒贏夠：沒有逐場對戰時間與每次復原耗時的對照。
- 不能說「輸多」是樣板或腳本問題：對戰輸贏是隨機對手結果，沒有證據顯示與辨識失敗相關。
- 不能說橫幅是失敗原因：只看到失敗當下橫幅在畫面上；不知道其他成功時刻橫幅在不在。
- 這輪跟 [mail-pack item](todo-mail-receive-unswipeable-promo-pack.md)、[date-changed item](done-date-changed-popup-ok-not-handled-20261116.md) 的症狀同一時段出現，不代表有因果。
### 待裁示
- 這是 [目標：兩個帳號每日任務收完] 中 random 對戰的效率：同一個症狀第三個樣本（11-19 Run B 6 次、11-20 補 0.85 的 6 次、這次 7 次）。候選：(a) 先不改，繼續累積（上一輪裁示的延續；Run C 沒跑完，不算新一輪乾淨樣本）；(b) 離線取 `131350`／`131841` 等失敗截圖與成功截圖，量精英列在有橫幅與無橫幅時的樣板分數，再決定是否重截（走 `/game-fix`，不靠加 timeout，群組 3）；(c) 只加 `#DBG` 記精英比對分數。

### 裁示結果（2026-11-20 第二輪，`/game-log-review pokecard` 結尾詢問）
- 問題：Run C 精英列 wait-Failed 7 次、12 勝 12 敗，要怎麼處理。使用者選「**只加記錄比對分數**」（選項 c）→ 決定：之後在精英列比對處加 `#DBG` 記錄比對分數，只記錄、不新增動作、不改閾值與等待；這是動使用者既有函式，實作時走 `/game-fix`（快照、過 checklist、單跑到成功、拔掉測試碼的判斷依規則 8），本輪未動手。`待裁示` 標為已裁示。上一輪「先不改，累積第二輪」的裁示不變，random 乾淨執行維持 1/2。

## 2026-11-20 /game-fix --all pokecard 階段 C：精英列比對分數 `#DBG` 單跑結果
### 做了什麼
- 依 11-20 第二輪裁示「只加記錄比對分數」，在 `WheelToTarget`（`PokeCard.py:682–684`）加 3 行 `#DBG`：樣板為 `1779246395840.png` 時，每輪滾動後用新建 `Pattern(...).similar(0.50)` 探一次，`write_log('WheelToTarget DBG elite score x=… best=…')`。不新增動作、不改閾值與等待。與 known-good 快照 `D:\GameKnownGood\PokeCard\2026-11-20_2225` 的差異恰為這 3 行。
- 單跑：主流程暫改 `RunPoolNew(target="random", win_target=1)`（`#TMP`，已還原，`grep "#TMP"` 無輸出），22:28:39 起、22:58:39 `RunPoolNew COMPLETE`、`ExitAPP finish` ×2（22:52:31、22:58:39）、鎖已釋放、無自己留下的 java；0 Exception／RebootRemote／CRDGone。兩帳號各 1/1 勝（account2 22:52:25、account1 22:58:36）。
### 事實（整輪 41 筆 DBG，Detail log `PokeCard_2026-11-20_Log.txt`）
| 時間 | 視窗 x | 分數 | 結果 |
|---|---|---|---|
| 22:37:49 | 441（account1，22:36:59 enter 之後） | 0.980 | `Found P(1779246395840.png) S: 0.85`（22:37:55） |
| 22:39:06–22:41:04 | 1114（account2） | 21 次全在 0.706–0.710 | 22:41:10 `hoverPic fail break`＋`WheelToTarget_level fail` |
| 22:49:37–22:51:17 | 441（account1，第二次） | 18 次全在 0.699–0.701 | 22:51:23 `hoverPic fail break`；22:51:48 重試，22:51:55 分數 0.957，找到 |
- 命中時分數 0.980／0.957（遠高於 0.85）；沒命中時是**平坦的 0.70–0.71**（約 6 秒一次、18～21 次幾乎不變），沒有任何一次落在 0.80–0.90。account1 第二次失敗後 BackTitle 流程重試即成功（符合規則 10：重試不跳過）。
- 滾動期間沒有任何畫面截圖（`hoverPic fail break` 不截圖；本次只加分數記錄，未加截圖）。唯一相關截圖 `223822_pvp_s1_ready_wa.png`（22:38:22）是 account2 還在導覽途中（右窗首頁），其後 22:38:43–22:38:58 才進到清單頁（`Found: 1783008636712.png` 22:38:58），**不能**當作滾動期間的畫面證據。
### 不能說
- 不能說「失敗是 0.85 邊界問題」：本輪沒命中時分數離 0.85 差 0.14 以上，命中時高於 0.95；與本 item 標題「borderline」的假設不符，但這是 1 輪 3 個樣本，不構成證明。
- 不能說「沒命中時精英列不在畫面上」：平坦分數與「畫面沒變」一致，但沒有滾動期間的截圖，不知道當時是橫幅遮擋、清單沒載入、還是滾動沒作用。
- 不能說這輪結果代表 `win_target=20` 長跑的狀況：本輪 win_target=1，**不計入晉升計數**（random 乾淨 20 勝執行維持 1/2）。
- 不能說「已修復」：只加了記錄，行為未改。
### 測試副作用（自己造成的，記錄）
- 單跑持鎖 22:28:39–22:58:40 共 30 分鐘；排程器在 22:28:50 觸發的 `Ankulua.sikuli`（`java -r ..\Ankulua.sikuli`）因此等鎖，22:59:19 取鎖、22:59:35 完成。開跑前確認過「鎖空閒、PokeCard 為手動觸發」，但沒預先確認 Ankulua 的觸發時窗；之後單跑前要連 Ankulua／Nikke／GF2 的排程時窗一併看。
### `#DBG` 保留理由
- 這 3 行依 11-20 使用者裁示「只加記錄比對分數」保留，用來累積下一次完整長跑（win_target=20）的分數分布；每次滾動多一次 `exists`（約 +0.2–0.5 秒，未量測）與一行 detail log。使用者決定移除時間點前不拔；步驟 8 的「拔除診斷碼」不適用本條（見規則 8 例外：使用者指定保留）。
### 待裁示
- 無（上輪已裁示 defer＋只加記錄；本輪只取得資料）。下一個動作：等下一次完整長跑的分數；若沒命中仍是平坦 0.70 plateau，再考慮是否另外裁示「在 `hoverPic fail break` 當下加截圖」（這超出「只加分數」的裁示範圍，因此現在不加）。
### 裁示結果（2026-11-20 收尾，/game-fix --all pokecard 結尾詢問）
- 問題：精英列沒命中時分數平坦 0.70，要不要在滾完仍找不到的當下多拍一張畫面。使用者選「**多拍一張畫面（建議）**」→ 決定：在 WheelToTarget 精英列滾動失敗（hoverPic fail break）當下加一張 CapturePic #DBG，只加截圖、不新增動作／fallback；查完（拿到沒命中當下的畫面）即拔。待裁示 標為已裁示。

## 2026-11-21 依收尾裁示「多拍一張畫面」加 `#DBG`（`/game-fix --all pokecard` 階段 C-1 收尾）
### 做了什麼
- known-good 快照 `D:\GameKnownGood\PokeCard\2026-11-21_0003`（證據取 11-20 log，內含 11-20 的 3 行分數 `#DBG`，已在 22:28 單跑實測乾淨結束）。
- `PokeCard.py:678` 在 `WheelToTarget hoverPic fail break` 後、`return False` 前加一行 `common.CapturePic("{}_WheelHoverFail_x{}"…)  #DBG`。只加截圖，不新增動作／fallback／等待；與快照 diff 恰為這一行；Jython 編譯通過；檔案 LF。
### 事實
- 只在 `hoverPic` 2 秒內找不到（`hoverPic fail break`）時才執行，一般命中路徑不經過；`CapturePic` 呼叫格式與同函式 :697 一致。
- 沒有做 live 實跑：這是失敗分支，無法在單跑中指定觸發（上一輪單跑 win_target=1 約 30 分鐘、兩次失敗是自然發生）。
### 不能說
- 不能說截圖會顯示失敗原因：還沒有任何一張產出。
- 不能說「已修復」：只加記錄，行為未改；這一行是否會被觸發、截到什麼，要等下一次排程或長跑出現 `hoverPic fail break`。
- 註：`hoverPic` 不是精英樣板本身，是「可以懸停滾動的清單區塊」樣板；`hoverPic fail break` 發生時清單已不可見，截圖看的是那時畫面，而非「精英列為何沒比中」；因此這一張也未必能回答平坦 0.70 的成因（仍在 22:39–22:41 失敗輪裡，分數平坦 21 次之後才出現 hoverPic fail）。
### 待裁示
- 無。下一步：下一次 log 出現 `hoverPic fail break` 時，開 `Detail\*_WheelHoverFail_x*.png` 看畫面，寫進本 item；看完才決定拔除這行（規則 8 例外：使用者指定保留到查完）。

## 2026-11-21 `/game-log-review pokecard`：11-20 遊戲日 random 長跑的 54 張 `WheelHoverFail` 截圖
### 事實
- 範圍：`PokeCard_2026-11-20_Log.txt` 的 random 長跑 00:28:12→06:47:58（`RunPoolNew(random,20)`，account2 05:46:06、account1 06:47:53 各 20/20，`RunPoolNew COMPLETE`、鎖已刪）。該段 0 Exception／RebootRemote／EnterGame fail／CRDGone／RED LIGHT；3 次 wait-Failed（`1782186057673.png` ×2、`1779246395840.png` ×1）、54 次 `hoverPic fail break`、96 次 `BackTitle generic`、74 次 `unknown stage`。
- `:678` 的 `#DBG` 這輪產出 54 張 `Detail\*_WheelHoverFail_x*.png`（1920×1080 整個 CRD 畫面）。逐張離線用 Finder 在失敗視窗的區域找 `1778140628893.png`（hoverPic，粉色「初級」標籤）：54 張全部沒有命中，分數 0.41–0.42（樣板不在畫面上，不是邊界值）；整張螢幕搜尋只有 6 張找得到（那時它出現在另一個視窗）。
- 54 張裡失敗的那個視窗，畫面都是某一等級的**詳情頁**「隨機對戰（初級／中級／高級／精英）」：有「對戰！」鈕、「連勝中 N」計數、「12 草」，沒有清單頁的「隨機對戰」藍底標題，也沒有初級標籤。詳情頁標題含初級／中級／高級／精英都有，不是固定停在同一級。裁成兩張 montage（`scratchpad\ft\montage1.png`、`montage2.png`）看過，結論一致。
- 01:46–01:49 那段 log 序列（對照 `Detail` 的 `WheelToTarget DBG elite score`）：01:46:27 清單頁探測（clickCheck `1783008707463.png`）命中 → 之後約 17 圈滾動（約 100 秒）精英分數平坦 0.611–0.695 → hoverPic 消失、`hoverPic fail break` → BackTitle 復原（約 3 分鐘）→ 第二次進場成功。其他 53 次是同型。
- 成本：每次失敗約 84–100 秒空轉滾動＋約 3 分鐘 BackTitle 復原，之後第二次嘗試成功；54 次 × 約 100 秒空轉 ≈ 1.5 小時，佔這段 6 小時 19 分的約四分之一（只算空轉滾動，未含復原）。
- 與 11-20 傍晚單跑（win_target=1）看到的「分數平坦約 0.70」一致：那段平坦分數也是在詳情頁上量到的假設，見下「不能說」。
### 不能說
- 不能說「是什麼把視窗從清單頁帶到詳情頁」：log 與截圖都沒有滾動期間的畫面；「滾輪被 MuMu 當成點擊」只是假設，沒有證據。
- 不能說精英樣板有問題：失敗時精英根本不在畫面上（畫面是詳情頁），0.41～0.70 的分數是在量一個沒有清單的畫面。先前 item 的「邊界值／`similar(0.85)` 卡邊界」假設在這 54 張上沒有支持。
- 不能說初級／中級／高級的對戰計入 win_target 的方式與精英相同：沒有勝場計數對照。
- 不能說這輪可算 random 乾淨執行 2/2：有 3 次 wait-Failed（尚未開圖看，`1782186057673.png` 是什麼元素未確認），晉升規則 11 對 wait-Failed 的口徑與 11-19 那輪（精英 wait-Failed ×6 仍計為 1/2）要使用者看過才定；STATE 維持 1/2。
- 不能說「已修復」：行為完全沒變，只是多了證據。
- 本輪沒開 3 張 wait-Failed 截圖，也沒量清單→詳情頁的轉換時間點。
### 待裁示
- a. `:678` 的 `#DBG`（失敗時拍一張）已經達成「看失敗當下畫面」的目的（54 張、結論一致）。依 11-20 收尾裁示「查完即拔」可以拔；但它只回答了「失敗時畫面是什麼」，沒回答「何時變成詳情頁」。選項：①拔掉；②保留到另一個診斷補上；③改成滾動迴圈的前段拍一張（只加截圖，仍不新增動作），看清單→詳情頁轉換在第幾圈。
- b. 要不要處理這 54 次空轉（約 1.5 小時／6 小時）：行為變更（例如滾動前先確認仍在清單頁、或偵測到詳情頁就直接復原），需使用者裁示、過 `sikulix-maintain-checklist.md`、走 `/game-fix`；timeout／復原本來就是重試（規則 10），不是跳過，所以現況不違規，只是慢。
- c. 這輪 random 長跑算不算 2/2（含 3 次 wait-Failed 的口徑）。
### 補：3 張 wait-Failed 截圖（2026-11-21，使用者要求先看再定 c）
- `040458_P(1779246395840.png`（04:04:58，精英樣板 wait-Failed，`S: 0.85`）：左窗（account1）是**清單頁**，可看到中級 2/2、高級 4/4，精英列在畫面底部，「精英」標籤被「特典卡牌包報酬追加中」橫幅與左下「牌組」鈕／返回鈕蓋住一部分；右窗（account2）已在精英詳情頁（有「對戰！」鈕）。這張跟上面 54 張不同：失敗視窗是清單頁，精英列還沒滾到可比對的位置／被橫幅蓋住，不是詳情頁。
- `043536_1782186057673.p.png`（04:35:36）與 `043618_1782186057673.p.png`（04:36:18）：`1782186057673.png` 是 `BackTitle` 對話框表（`PokeCard.py:446`）裡 `("1782186046130.png","1782186057673.png")` 的**點擊圖**，不是 random 流程的樣板；兩張全螢幕都沒有看到對話框：04:35 左窗是載入圈、右窗是「勝利！點擊來繼續」結算頁；04:36 左窗在對戰中（自動 ON）、右窗同一結算頁。當時主 log 是 `BackTitle generic: back key (miss x40)` → `home verify=0`，account2 在結算頁停著。這是 BackTitle 內的症狀，與精英清單無關，本節不併。
- 不能說：`1782186046130.png`／`1782186057673.png` 是哪一個對話框（還沒開樣板圖）；也不能說 BackTitle 這兩次 wait-Failed 跟 54 張詳情頁失敗有因果（同一時段碰巧，沒有證據）。

### 裁示結果（2026-11-21 收尾，/game-log-review pokecard 結尾詢問）
- a（`:678` 的 `#DBG`）：使用者選「**改成滾動前段也拍一張（建議）**」。決定：另走 `/game-fix`，在 `WheelToTarget` 滾動迴圈前段加一張 `CapturePic #DBG`（只加截圖、不新增動作／fallback），看清單頁在第幾圈變成詳情頁；目前 `:678` 先保留，這輪不動程式碼。待裁示 a 標為已裁示。
- b（54 次空轉要不要修）：使用者選「**先不改，等看清轉換時機**」→ defer，等 a 的證據；待裁示 b 標為已裁示（defer）。
- c（晉升 2/2 口徑）：使用者選「**先不算，等我先看那 3 張圖（建議）**」→ 計數維持 1/2；3 張圖已看（見上補段），口徑仍待使用者在看過後裁示（見下）。
- c 補（看完 3 張圖後再問）：使用者選「**算，變成 2/2（建議）**」→ random 晉升計數 1/2→2/2（STATE 晉升追蹤已更新）；3 次 wait-Failed 不計失敗（精英清單被橫幅遮住 1 次屬 random 自己的樣板、仍記在本 item 的症狀；BackTitle 2 次另案）。待裁示 c 標為已裁示。2/2 後依規則 11 的四件事與 limit 列共用，等 limit 列達標一起問。

### 2026-11-23 `/game-fix --all pokecard`：11-21 裁示 a（滾動前段加一張 `#DBG`）本輪尚未動手
- 事實：11-19 起 `1779246395840.png`（精英列）wait-Failed 13 次、11-20 1 次、11-21／11-22 0 次（random 長跑不是每天跑）。12:00 查到 `RemoteRun_lock.txt` 存在，java `-r ..\PokeCard.sikuli`（PID 6172，11:52:16 起）與 `-r ..\Ankulua.sikuli`（PID 4964，11:53:54 起）在跑；PokeCard 當日 log 檔尚未出現（推測在排隊等鎖，未證實）。這是使用者的正式流程，不能在其上改 `PokeCard.py` 或單跑（最基礎運作想法：測試不得影響每天排程）。
- 處理：等 PID 6172 結束且鎖釋放後，再走 known-good 快照 → 加 `#DBG` → 單跑最終版 → 收尾；若該次 `--all` 收尾前仍未結束，結尾單題問使用者是否改下一輪（附此事實與建議）。

### 2026-11-23 `/game-fix --all pokecard` 階段 C：滾動前段 `#DBG`（11-21 裁示 a）已加並單跑取得第一組樣本
#### 做了什麼
- known-good 快照 `D:\GameKnownGood\PokeCard\2026-11-23_1403`（無完成標記，`-Force -Reason`：上一輪被 14:00 換日中止）。
- `PokeCard.py` `WheelToTarget` 滾動迴圈內加 4 行 `#DBG`：`_lap` 計圈，第 1／5／10／15 圈各 `CapturePic("…_WheelLap{n}_x{region.getX()}")` 一張；只加截圖，不新增動作／fallback／等待；與快照 diff 恰為這 4 行。dup-check 通過（重複區塊都在舊函式，沒有標到這 4 行）。
- 用測試副本 `PokeCardWheelDbgTest.sikuli`（1–1872 行與正式檔逐行相同，只換主區塊為 `RunPoolNew(random, win_target=1)`）單跑，java PID 7352，14:08–15:3x。
#### 事實
- `_WheelLap1/5/10/15` 截圖都有產出（account1 的 `x439` 4 張、account2 `x1114` 1 張）。
- account1 在 14:17:41–14:19:07（第 1/5/10/15 圈）四張：隨機對戰**清單頁**沒有變成詳情頁、清單也沒有往下滾（初級 1/1、中級 2/2、高級半露）；同一時段 account2 視窗顯示「日期已變更。將回到標題畫面。OK」對話框（14:00 遊戲日換日）。14:19:58 `WheelToTarget hoverPic fail break` → BackTitle 復原 → 第二次進場成功（`WheelToTarget finish` 14:27:04、`BattleResult: win` 14:27:17、account1 `WIN TARGET REACHED 1/1` 14:28:29；account2 14:46:01）。
- 這與 11-21 的「清單頁→詳情頁」假設**不同**：這一次 hoverPic 消失時畫面不是詳情頁（至少前 15 圈內不是；`hoverPic fail break` 當下的 `WheelHoverFail` 截圖本輪未檢查）。
#### 不能說
- 不能說這個樣本代表 11-20 的 54 次：這次發生在換日時段，另一視窗正好有「日期已變更」對話框，條件可能不同。
- 不能說清單不滾的原因：沒有證據指向焦點／滾輪目標／換日對話框任何一個。
- 不能說「已修復」：行為沒變，只多了截圖。
- 單跑最終版達到的是「`#DBG` 截圖會產出」；`RunPoolNew COMPLETE`／兩帳號 `ExitAPP`／鎖刪除順序**沒有看到**：15:27 單跑在 Game_run 的 `mail_receive` 段觸發 `WhileForceBreak_Reboot`，遠端重開後卡在 Windows 設定畫面，我手動停掉 java（見 `todo-mail-receive-unswipeable-promo-pack.md` 與 PROCESS_LOG）。
#### 待裁示
- 無新增。`#DBG` 保留在正式檔（11-21 裁示：查到真實長跑的失敗畫面再拔）；下一次 random 長跑出現 `WheelLap` 與 `WheelHoverFail` 成對樣本後，再比對前 15 圈與失敗當下，決定拔除。

### 2026-11-24 `/game-log-review pokecard`：11-23 21:31 → 11-24 03:14 random 長跑（`RunPoolNew(random, win_target=20)`）成對樣本
#### 事實
- 這輪乾淨：主 log 該段（行 1–11324）無 Exception／RebootRemote；兩帳號各 20/20，`ExitAPP` 先、刪鎖後（規則 14 順序正確）。21:31:43 START → 03:14:20 COMPLETE，共 20557 秒（約 5 小時 43 分）。
- `WheelToTarget` 失敗（`hoverPic fail break`）**56 次**；每次自 Lap1 截圖到 hoverPic 失敗約 67–127 秒、平均約 91 秒空轉滾動（估計：56 × 91 秒 ≈ 85 分鐘，約佔 20557 秒的四分之一；只算空轉，未含 BackTitle 復原）。失敗後第二次嘗試都成功（沿用 11-20 觀察，本輪未逐筆再核）。
- 成對樣本（`WheelLap1/5/10/15` 與 `WheelHoverFail`）：失敗那幾次，Lap1 當下清單頁**凍結**，第一列有一個**顏色循環的載入圈（spinner）**（失敗 Lap1 截圖約 48／56 張可見；成功 Lap1 截圖 34 張 0 張可見，成功的 Lap1 已經捲過、沒有 spinner）。載入圈在第 1／5／10 圈都還在（約 80 秒），第 15 圈多半已離開清單；`WheelHoverFail` 當下畫面是**精英詳情頁**（與 11-20 的 54 張一致）。
- 修正先前說法：11-21 的「清單→詳情頁」只描述了尾端；本輪看到前端是「清單載入凍結（spinner）」。11-23 14:17 account1 樣本當時沒注意到 spinner（回頭看是否有未核）。
- 離線可行性（沿用 `PokeCard.py:670-688` 現有 `ListSnap`／`ListMoved` 邏輯，取樣區 `region.x+30, region.y+400, w-60, h=340`；兩帳號 `region.y`=26 見 11-23 log `[DetectWindows] Save Region (…,26,516,965)`，故截圖座標 y0=426）：對這些失敗樣本的 Lap1→5 平均差異 0.34%、最大 0.49%；Lap5→10 平均 0.28%、最大 0.45%；皆低於 `ListMoved` 的 1% 門檻，即「沒捲動」；Lap10→15 差異大（已離開清單頁）。
#### 不能說
- 不能說 spinner 的成因（伺服器／資料載入／客戶端），也不能說這個 spinner 就是 56 次全部的原因：約 8 次 Lap1 截圖沒看到 spinner，原因未查。
- 不能說「清單→詳情頁」是怎麼發生的：spinner 離開清單之後到詳情頁之間沒有畫面。
- 不能說靜止判斷不會誤殺成功的流程：成功案例只有 Lap1 截圖（7–13 秒就結束，沒有 Lap5／10），沒有「成功但清單暫時沒動」的樣本可核；目前只能說用同一支 `ListMoved` 在 56 筆失敗樣本上離線全部判為「沒捲動」。
- 不能說「已修復」：程式未動。
#### 候選（/simply-check 後精簡版，2026-11-24；另走 `/game-fix`，review 不動手）
- 做法：random 呼叫點（`PokeCard.py:966`）改傳**既有**參數 `end_fallback`（回 `False`），其餘全部沿用現有 `WheelToTarget` 的 `ListSnap`／`ListMoved`／`still` 邏輯；不新增參數、不新增數字、不新增樣板圖、不加時間門檻。清單沒捲動且目標不在畫面時，既有分支記 `WheelToTarget list end without target` 後回 `False`，由既有 `run_flow`→`BackTitle` 復原再試（規則 10：重試不跳過）。
- 出處檢查（simply-check 子代理答 `no` 後刪除）：原版的「連續 2 圈」（我自己選的數字）、新增呼叫參數 `stuck_return` 都沒有使用者原話出處，已刪；沿用的 `still>=2` 是現有程式碼既有值，不是本次新增。使用者 11-24 對此類額外限制已裁示（requirements-raw.md:546、game-fix 規則 15）。
- 保留的出處：改呼叫點屬改既有程式碼，依規則 6 以新的 random 流程函式（舊的保留）承接；逾時只重試＝規則 10；live 要看到 list end 事件且同帳號之後 `WheelToTarget finish`、最後交付版再單跑＝規則 7。
- 不能說：預估省下多少秒（取決於既有 `still>=2` 與 `WAIT_TIME=2`，未量）；不誤殺成功流程（成功樣本只有 Lap1）。
#### `#DBG` 去留
- 依 11-20／11-21 使用者既有裁示「查完即拔」，成對樣本已齊，`:719` 與 `:725` 兩處在交付版移除（規則 11：測試內容從主流程拿掉）；不再另問。
#### 裁示（2026-11-24）
- 使用者經 `/simply-check` 精簡後選「做，走 /game-fix」：random 呼叫點改傳既有 `end_fallback`（回 `False`），並拔 `#DBG`（:719／:725）。尚未動手；驗證條件＝live 看到 `WheelToTarget list end without target` 且同帳號其後 `WheelToTarget finish`，最後交付版要再單跑。

## 2026-11-24 從 game-fix 併入（使用者裁示：不屬 game-fix 的 item 歸負責專案）
- game-fix 的 `todo-realtime-suggestion-unsourced-limits-20261124` 原含 wheel 失敗 56 次、約 85 分空轉的修法建議（含「不加新樣板圖、連續 2 圈」等無出處限制）；使用者指出不當，該建議不採用。次數與時間以本專案 STATE 2026-11-24 條為準（log 核對結果）。
- 待處理：之後的修法建議每項限制要附使用者原話或 SPEC 出處（game-fix 規則 15）。

## 2026-11-24 實作與單跑結果（/game-fix pokecard）
### 做了什麼
- `PokeCard.py`：`PersonalEnterRandom(acc, end_fallback=None)`（新增一個選用參數，不是新函式）；其內 `WheelToTarget(...)` 呼叫帶入 `end_fallback=end_fallback`；主流程呼叫點改為 `PersonalEnterRandom(acc, end_fallback=lambda: False)`，舊呼叫行以註解保留。`WheelToTarget` 本身沒改，沿用既有 `still>=2` 與 `ListMoved`。同時移除本 item 範圍內的 `#DBG` 截圖（`_lap` 那批）。快照：`D:\GameKnownGood\PokeCard\2026-11-24_0912`。編譯通過、dup-check 對變動行乾淨。
- 11-20 elite-score 的 `#DBG` 區塊（約 :722–:724）刻意留著，不屬本 item。
### 單跑事實（測試副本與交付版逐行相同，已封存 OldData 後刪本機）
- 09:24:54–10:13:02，`RunPoolNew(target="random", win_target=1)`；兩帳號都 `WIN TARGET REACHED 1/1`，ExitAPP 先、之後才刪鎖，無 Exception。
- 新分支 live 觸發 4 次：account1 09:42:55／09:43:36／09:43:58，account2 10:08:27；每次都是 `WheelToTarget list end without target` → `unknown stage` → `BackTitle` 復原重試。從進入滾動到觸發約 10 秒。
- 兩帳號從進入 random 到開打：account1 約 2 分鐘、account2 約 80 秒。
### 不能說
- **驗證條件沒有字面達成**：條件是「list end 事件，且同帳號其後出現 `WheelToTarget finish`」。這次四次 list end 之後都是走 BackTitle 重試後 `detect BattleEnter`，沒有看到 `WheelToTarget finish`。
- 不能說 list end 只在清單真的凍結時才觸發（觸發當下沒有截圖）；不能說不會在正常清單誤觸發。
- 不能說省下多少時間（歷史 56 次失敗約 85 分，與這次單跑不同條件，未做對照）。
- 不能說「已修復」。
### 觀察
- 留在正式腳本，等日常排程的 random 輪自然出現 list end 後確認結果；沒看到確認事件前此 item 維持開啟。

## 2026-11-24 /game-log-review pokecard（10:20，log `PokeCard_2026-11-23_Log.txt`）
### 事實
- 上次 review（03:14）之後正式排程沒有新跑；log 這段只有 09:24:54–10:13:02 的單跑（測試副本，非排程）。
- 「`WheelToTarget finish` 後下一個 detect 仍是 `WheelToTarget_level`」這個迴圈，單跑裡出現兩段：09:36:41–09:38:16（約 9 輪，每輪約 15 秒，之後 09:38:23 `detect BattleEnter`）、10:00:08–10:01:03（6 輪，每輪約 11 秒，之後 10:01:09 `detect BattleEnter`）。都是 account2 `enter` 與 account1 `battle`／`idle` 交錯，最後都自己走進 BattleEnter；中間有 `[pic_click][wait] Failed: P(1779246395840.png) S: 0.85`（09:37:06、09:37:31）。
- 正式排程那輪（21:31→03:14）同樣有這個迴圈：21:42:51–21:45:29 一段連續約 11 次 `detect WheelToTarget_level`（每次約 12 秒，21:44:35→21:45:29 中間隔 54 秒），另外 21:41:16、22:57:37 各單獨一次。
- 單跑的 list end 觸發與 `WheelToTarget finish` 的順序：09:42:55／09:43:36／09:43:58（account1）三次 list end 後，下一個事件是 `BackTitle` → `detect BattleEnter`（09:44:28），沒有 `finish`；之後的 `finish` 群（10:00 那段）屬 account2，不是同一帳號同一次進入。
### 不能說
- 不能說這個迴圈每一輪都是點到精英列但畫面沒換（只看到 `finish` 與 detect 字樣，沒逐輪截圖）。
- 不能說單跑與正式排程的迴圈同因；不能說它與 list end 有關（不同事件，只是同一個 item 範圍的相鄰畫面）。
- 不能說「已修復」：沒有任何改動。

## 2026-11-29 /game-log-review pokecard（11-28 log 檔 09:03:00–13:59:52 手動 `RunPoolNew random 20`；只記錄，不改程式碼）
### 事實
- 這段是 11-28 log 檔最前面的一輪（`RunPoolNew target=random win_target=20`），在 13:59:52 附近被 14:00:36 的 `DayChanged 2026-11-28 -> 2026-11-29: force ExitAPP and end script` 截斷；截斷前 account1 到 17/20、account2 到 14/20。
- 統計：`list end` 135 次；勝 31、敗 0；進場階段（enter）約佔該輪時間 21%（每帳號約 59–63 分）。這是 11-24 `end_fallback` 分支（`list end without target` → `unknown stage` → `BackTitle` → `detect BattleEnter`）的自然樣本。
- 粗略計數：`list end` 之後 40 行內出現 12 次 `WheelToTarget finish`；沒有逐筆核對是否同帳號。
- 兩筆良性 wait-Failed（截圖證據）：13:09:28 `130928_1783008707463.p.png`、13:23:13 `132313_1782186057673.p.png`——前者畫面已前進，後者停在「對戰規則」彈窗。
- `list end` 沒有任何對應截圖（`Detail\` 內沒有 list end 類截圖）。
### 不能說
- 不能說 list end 的成因：沒有截圖，不知道當下是真的列表到底還是辨識失敗。
- 不能說「`list end` 之後都接著 `WheelToTarget finish`」：只有粗略計數（12 次／135 次），沒有逐筆配對。
- 不能說是誰啟動這一輪：log 看不出來源（手動或排程）。
- 不能說已修復：沒有任何修改。
### 待裁示
- 無（沿用 11-24「留在正式腳本，等自然樣本」）。11-24 以來仍沒有 list end 的截圖；下次 `/game-fix` 時另行決定是否補截圖診斷。

## 2026-12-06 /game-fix --all：滾輪前後抓圖（測試副本 `PokeCardWheelCap`，非排程）＋歷史 log 配對
### 抓圖事實
- 做法：random 清單頁（`隨機對戰（C1）`），點標題列 → 游標移到清單列 → `WHEEL_DOWN 1`（與現行 `WheelToTarget` 同），每次滾動前後各截清單區（`ListSnap` 同一矩形）。
- 03:22–03:24：account2、account1 各 2 次滾動，清單**完全沒動**（6 組前後圖差異 0.00%），兩次都記 `WheelToTarget list end without target`（03:23:16、03:24:06）。當下清單停在最上面（看得到初級 1/1、中級 2/2、高級露出一部分），**不是到底**。畫面上沒看到載入圈（與 11-24 樣本不同）。
- 03:29:35：account2 同樣的游標移動＋滾 1 格，清單立刻捲動（差異 44.96%），露出中級／高級。
- 所以 11-29 的待查點，這兩筆樣本的答案是：不是真的到底，是滾輪那次沒作用。滾輪為什麼有時沒作用：未查明。其他滾法（游標抖動、滾 3 格、拖曳）沒機會跑到。
### 歷史 log 配對（帳號以前後 `accountN run.` 行推定）
| log 檔 | `list end` 次數 | 之後同帳號先出現 `WheelToTarget finish` | 先又出現 `list end` | 未定 | 到 `finish` 中位數 |
|---|---|---|---|---|---|
| 11-25 | 153 | 9 | 142 | 2 | 48 秒 |
| 11-28 | 135 | 11 | 123 | 1 | 44 秒 |
- 抽查 11-28 account1 兩組：10:10:37 `list end` → `unknown stage` → `BackTitle ad found` → 10:11:20 `finish`；10:42:31 → 10:43:13 `finish`。
- 「先又出現 `list end`」不等於沒復原：很多次復原後直接進 `BattleEnter`，不經 `finish`（例 11-28 09:30:55 `list end` → 09:31:24 `detect BattleEnter` → 09:31:29 開打）。
- 11-24 的驗證條件（`list end` 之後同帳號出現 `finish`）在 11-25、11-28 的自然樣本上看得到。
### 判斷
- 「清單沒捲動且目標不在畫面 → 記 `list end` → `BackTitle` 重開再試」本來就是 11-24 設計的出口（重試、不跳過），今晚的滾輪失靈走的也是這條；不需要另加「分辨到底／滾輪失靈」的判斷。
- 本輪**沒有改程式碼**；不寫已修復。log 訊息的「list end」實際意思是「清單沒動」。
- 截圖與 log：`<NAS-SMB>\OldData\game-fix\pokecard\2026-12-06`。
