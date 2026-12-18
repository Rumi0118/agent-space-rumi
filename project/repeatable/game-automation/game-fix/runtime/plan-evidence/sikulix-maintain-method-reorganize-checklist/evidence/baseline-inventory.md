# Baseline Inventory — 重組前 `agent/PROJECT.md`（O1 稽核基準清單）

> 來源：`project/repeatable/game-automation/sikulix-maintain-method/agent/PROJECT.md`（重組前版本，438行）。
> 結構：11 個 top-level 項目 → 每項底下的等效枚舉單位（10項用實際 `### ` 子章節；「觀察」項目用7個等效單位）→ 每個單位下的具體事實點。
> 枚舉方法：`grep -n "^## "` 取得11個top-level項目邊界；`grep -n "^### "` 取得全部子章節（本次執行時實際輸出 48 筆，Contract文字原估「約47個」，以本次執行結果48為準，詳見下方「子章節總數核對」）。

---

## 子章節總數核對（O1 verification 機械核對用）

- `grep -c "^## " agent/PROJECT.md` = 11（與11個top-level項目一致）
- `grep -c "^### " agent/PROJECT.md` = 48（全文，含10個有`### `的項目；「觀察」項目不含在內，因為它是唯一一個0筆`### `的項目）
- 10個有`### `子章節的項目，其子章節數加總 = 48（逐項見下方，加總核對：5+5+6+6+5+4+4+4+4+5 = 48）✅ 與全文`grep -c "^### "`一致
- 「觀察」項目：`awk 'NR==278,NR==293' agent/PROJECT.md | grep -c "^- \*\*"` = 6（獨立核對，已於QA第3輪審核時實際執行確認）＋ 教訓子列表1個（3點）= 7個等效單位

---

## 項目 1／11：方法論 1（Contract修復的程式碼註解紀律，2026-09-14）— 行16-52，5個`### `子章節

### 問題（18-21）
- 2026-09-12～09-14 PokeCard.py 多次 Contract 修復：`pokecard-daily-reward-taskpage-nav-fix`／`pokecard-friendclick-page-flow`／`pokecard-friendclick-completion-timing`／`pokecard-dailyget-completion-timing`／`pokecard-secondarytimeout-cross-account-margin`／`pokecard-completion-screenshot-reliability`（6個Contract名稱）
- 每次修復把完整根因推導/真實案例時間戳/margin計算/排除的替代方案整段寫進程式碼註解——例如`SECONDARY_TIMEOUT`常數旁塞了20+行推導，`handle_daily_get()`有界重試旁也是一大段
- 使用者指出：這樣做讓PokeCard.py非常難讀，且這個檔案以後每次被讀取（除錯/QA審核/下次修復）都要重新耗費token讀完整段敘述，是「土法煉鋼全部塞進去」的低效率做法

### 根因（22-24）
- 「這行為什麼存在」（應留在程式碼）跟「完整診斷/決策過程」（應留在Contract檔案）混在一起
- 沒意識到Contract的`plans/<name>/<name>.md`（Evidence段落）已經完整記錄，程式碼重複一份是浪費——是「該分工的內容沒分工」，不是「寫太多」

### 修法設計原則（26-31，4點）
1. 程式碼裡的Contract修復註解只留一行，格式`# plans/<contract-name>（日期）：<不超過15字摘要>`，不重複完整推導/真實案例時間戳/margin計算/排除選項的決策過程
2. 完整推導/證據永遠只在Contract檔案（`plans/<name>/<name>.md`），程式碼註解是指標，不是副本
3. 建立程式碼索引：每個有Contract修復歷史的腳本，在自己`project/repeatable/game-automation/<script>/agent/PROJECT.md`維護「Contract 修復索引」表格，欄位：程式碼位置（函式名/約略行號）、Contract名稱、一行摘要、commit hash
4. 既有已經塞爆的註解要回頭精簡——不是「以後才套用新規則」，連同這次發現問題的當下就要把PokeCard.py已塞爆的處所清乾淨，套用上面格式，並補進索引表格

### 為什麼不是放寬記錄詳細度，而是分離存放位置（33-35）
- **使用者原話**：「找更好的地方存，做index，做連結，都比土法煉鋼全部塞進去好」
- 不是要求記錄得更簡略、犧牲可追溯性，而是要求把兩種不同用途的內容分開存放：程式碼保持精簡易讀，完整脈絡透過index/連結指向已存在的Contract檔案，兩者並不衝突

### 已知案例（37-49，2個案例）
**案例1**（39-43，已清理，commit `a5c46bf`）：
- `SECONDARY_TIMEOUT`/`FRIEND_CLICK_TIMEOUT`/`HOME_TIMEOUT`常數旁長註解、`friend_click()`/`daily_get()`/`daily_reward()`/`mail_receive()`的FLOW設計說明、`handle_friend_click()`/`handle_daily_get()`有界重試旁長註解、`daily_get()`/`mail_receive()`截圖修法旁長註解、`BackTitle()`重驗證與`RunSelfPVP()` self_pvp房間離開旁長註解，共約16處，原始碼從1508行降到1345行
- 全部收斂成一行`# plans/<contract>（日期/commit）：<摘要>`指標
- 同步在`../pokecard/agent/PROJECT.md`建立「Contract 修復索引」表格（程式碼位置/Contract/摘要/commit四欄，14筆）
- **案例內嵌例外/但書**：未清理、刻意保留的類型——commented-out的候選樣板圖清單（例如`pool_team_check`/`pool_team_select`上方一長串`#pool_team_check = ...`備援選項）與檔案底部的手動模式切換區塊（`RunPool(...)`/`MaintainAccount(...)`等註解掉的呼叫）——這兩類是刻意保留的「歷史候選/手動開關」慣例（比照wiki記載的`gf2-task-toggle`模式），不是Contract修復敘事，不在本次清理範圍內，**未來也不應該被當成雜亂註解清掉**

**案例2**（45-49，2026-09-21，`plans/pokecard-friendclick-flow-simplify-and-comment-cleanup`）：
- 案例1建立規則後，`friend_click()`接下來一週內（09-13/09-19/09-20三次Contract修復疊加）又重新堆到18行純註解才開始寫第一行code，全檔案累積到36個區塊、121行需精簡
- 核對發現：`../pokecard/agent/PROJECT.md`「Contract 修復索引」表格本身有被持續更新（最新一筆對應`94f65ec`），**但「表格有更新」跟「程式碼裡的inline註解真的被壓成一行」是兩個獨立動作，只有前者被持續執行**
- **案例內萃取的教訓/新增規則**：規則寫下來（案例1當時）不等於規則會被檢查——沒有一個會在「這次Contract完成前」被實際核對到的檢查點，光靠事後記得，一週內就會再犯。修法：`../pokecard/agent/AGENT.md`規則9新增9a，要求收工前實際跑`grep -n "plans/\|commit [0-9a-f]\{7\}"`＋區塊邊界核對，把「有沒有精簡」從自述變成可用指令重現的檢查。額外發現案例1沒抓到的兩種anchor：早於`plans/`命名慣例的舊「F#事故」/「獨立review」敘事（不含`plans/`字串，純文字比對抓不到，需要額外的`F[0-9]+`/`獨立review`關鍵字pattern）；這類完全沒有Contract檔案可查的敘事，搬進新建的`../pokecard/CODE-COMMENT-ARCHIVE.md`留底

---

## 項目 2／11：方法論 2（`common.py` `detect_stage()` check-fallback 導致 FLOW 步驟同一週期被呼叫兩次，2026-09-14）— 行53-90，5個`### `子章節

### 問題（55-57）
- `plans/pokecard-personalenterlimit-wheeltarget-timeout` Contract QA第一輪審核抓到：`PersonalEnterLimit()`的`WheelToTarget_level` FLOW步驟原本沒有定義獨立`"check"`鍵，只有`"action"`
- 修法原本只想幫`WheelToTarget()`內部零/短等待的`region.exists()`加長等待時間——若直接加長函式本身等待秒數，會同時拖慢兩個不同用途的呼叫，其中一個不該被拖慢

### 根因（59-69）
- `libs/common.py`的`detect_stage()`：`checker = step.get("check", step["action"])`
- FLOW步驟沒定義`"check"`鍵時，`detect_stage()`直接把`step["action"]`本身當探測函式呼叫一次（探測用途，非真的執行）；若判定「還沒到這一步」，`run_flow()`接著再呼叫一次同一個`action`做真正執行——**同一FLOW週期，該步驟action函式被呼叫兩次**
- 2026-09-14真實案例log時間戳量測證實：`WheelToTarget()`內部同一個零/短等待判定，探測呼叫與執行呼叫各自獨立測到**3-4秒**延遲，量級一致

### 修法設計原則（71-77，3點）
1. 先幫這個步驟補上獨立`"check"`鍵，內容沿用原本（未調整前）行為，確保探測成本不變
2. 只在`"action"`那個lambda裡傳入調整後的新參數（例如更長等待秒數、新增診斷截圖）
3. 若調整需要新增函式參數（例如本案例的`click_check_sec`/`stuck_capture_label`），**每個新參數都要重新檢查「只出現在action，還是不小心也出現在check」**——不能因為第一個參數處理對了就假設後續參數自動遵守同一隔離原則；QA審核時第二個新參數（`stuck_capture_label`）第一版設計沒講清楚該放哪個lambda，需要額外一輪才補上

### 已知案例（79-83，1個案例）
- PokeCard `PersonalEnterLimit()`的`WheelToTarget_level`步驟：`plans/pokecard-personalenterlimit-wheeltarget-timeout`，commit `e13f390`。完整推導見該Contract Evidence F5/F6/F7

### 適用範圍提醒（85-87）
- `common.py`四支腳本共用函式庫的通用機制，不是PokeCard專屬——任何腳本用到`run_flow()`/`detect_stage()`，且某FLOW步驟只定義`"action"`沒定義`"check"`，都可能撞到同一種陷阱
- 未來Nikke/GF2/GF遇到類似情況，先檢查目標步驟有沒有獨立`"check"`，沒有先補上再動手

---

## 項目 3／11：方法論 3（優先修圖片點擊精準度，不預設用延長timeout當修法，2026-09-17，使用者明確裁示）— 行91-138，6個`### `子章節

### 使用者原話（93-95）
> 「POKECARD 我看了一下，加了一大堆 TIMEOUT，那只是讓程式不要卡住，對於實際運作的精準度完全沒有幫助。我希望之後不要繼續往這個方向發展，而是要讓他圖片點擊更精準更確實，才會真的順暢省時間。」

### 問題（97-109）
- 回顧2026-09-11～09-15 PokeCard.py累積一系列Contract修復，有明顯「遇到間歇性失敗→延長某個等待/timeout常數」傾向
- **表格數據**（timeout數值演進表）：

| 常數/參數 | 走向 | Contract |
|---|---|---|
| `SECONDARY_TIMEOUT` | 600秒→780秒→840秒（兩次調高） | `pokecard-secondarytimeout-cross-account-margin`、`pokecard-friendclick-cross-account-starvation-root-fix` |
| `FRIEND_CLICK_TIMEOUT` | 新增專屬780秒（原共用600秒） | `pokecard-friendclick-queue-drain-timeout` |
| `WheelToTarget()`的`click_check_sec` | 新增可選參數，`PersonalEnterLimit()`呼叫點傳30秒 | `pokecard-personalenterlimit-wheeltarget-timeout` |
| `Enter_battle()`的`sec` | 新增可選參數，`PersonalEnterLimit()`呼叫點傳15秒 | `pokecard-personalenterlimit-enterbattle-zerowait` |
| `BackTitle()`有界重試 | 單次呼叫改3次重試 | `pokecard-friendclick-completion-timing`、`pokecard-dailyget-completion-timing` |

- 這個模式本身不是錯的——每項都有真實案例佐證、通過QA審核。但使用者指出更高層次問題：共同效果是「讓程式不會意外死掉」，不是「讓圖片辨識/點擊本身更準」

### 根因（111-118）
- `pic_click()`/`region.exists()`失敗可能根因至少兩種：(1) **時機類（timing）**——畫面需要更多時間渲染/動畫未播完/轉場延遲，延長等待是對症修法；(2) **精準度類（precision）**——樣板圖裁切不夠準/`similar()`閾值不合適/`targetOffset()`偏移不對/樣板圖過期，延長等待完全無效，只是掩蓋問題
- 過去修法多數Contract的O1稽核先驗證「延長等待有沒有幫助」，沒同等力度核對「樣板圖本身是否精準」——`Skill("game-sikulix-template-recapture")`開頭明文警告這兩種失效模式「症狀完全一樣，但處理方式截然不同」

### 修法設計原則（120-126，5點）
1. 遇到`pic_click`/`region.exists`間歇性失敗，**預設先假設是精準度問題，不是時機問題**——跟過去預設順序相反，O1稽核必須把精準度列為優先核對項目
2. 只有直接證據（畫面截圖比對）確認樣板圖本身沒問題、失敗純粹渲染延遲時，才採用延長等待——`pokecard-personalenterlimit-enterbattle-zerowait`的`Enter_battle`案例是正確示範：用「同一張圖同一session裡有18次成功案例」明確排除樣板圖過期假說
3. 「同一張圖有時成功有時失敗」不要只滿足於「延長等待」結論——要追問相似度閾值是否卡邊界值、裁切範圍是否留了雜訊區域、目標元素是否有微幅浮動
4. 「加timeout」跟「確認閘有界重試」是兩種不同性質修法，不要混為一談——重試3次都失敗比例仍偏高才是精準度問題訊號，不能無限增加重試次數
5. 既有已調高的timeout/新增重試機制不需要現在回頭撤銷——繼續生效；但未來新Contract不應把「調高常數」當第一直覺，要先走完精準度排查

### 適用範圍提醒（128-130）
- 不是PokeCard專屬——Nikke/GF2遇到`pic_click`/`region.exists`間歇性失敗都要先走這套判斷順序
- `Skill("game-sikulix-template-recapture")`已有完整重抓圖SOP，這條方法論補的是「什麼時候該啟動那份SOP、什麼時候可以合理跳過它改採時機類修法」這個更上層判斷準則

### 已知案例（132-136）
- **正確示範**：`pokecard-personalenterlimit-enterbattle-zerowait`（2026-09-15，commit`53290f0`）——用「同圖18次成功案例」直接證據排除樣板圖過期假說，且同時核對競爭假說（畫面被彈窗遮蔽）
- **待重新檢視、本方法論建立前的既有修復**：`pokecard-secondarytimeout-cross-account-margin`、`pokecard-friendclick-queue-drain-timeout`、`pokecard-personalenterlimit-wheeltarget-timeout`——O1稽核重心都在量測耗時/調整數值，沒花對等篇幅核對樣板圖精準度

---

## 項目 4／11：方法論 4（預期出現用`common.pic_click(method="find")`、不確定用裸`region.exists()`，2026-09-17，使用者明確裁示）— 行139-210，6個`### `子章節

### 使用者原話（141-171）
- 具體範例：PokeCard `PersonalEnterSelfPVP()`的`Enter_PVP` FLOW步驟，從
  ```python
  {"name": "Enter_PVP",
   "check": lambda: bool(region.exists("pvp_private_pvp_btn.png", 0)),
   "action": lambda: common.pic_click("pvp_others_battle_btn.png", region=region)
       and region.exists("pvp_private_pvp_btn.png", 90)}
  ```
  改成：
  ```python
  {"name": "Enter_PVP",
   "check": lambda: bool(region.exists("pvp_private_pvp_btn.png", 0)),
   "action": lambda: common.pic_click("pvp_others_battle_btn.png", region=region)
       and common.pic_click("pvp_private_pvp_btn.png", region=region, sec=90, method="find")}
  ```
- **（2026-09-17 post-execution更正，重要例外／教訓）**：原始範例（含使用者提供的原文）漏了`region=region`——`pic_click()`的`region`參數預設`None`、內部`reg = SCREEN if region is None else region`，漏寫會讓檢查對象從「這個帳號自己的516×965子畫面」變成「整個螢幕」。PokeCard兩帳號視窗同時在螢幕上時，這會讓account1的檢查誤命中account2視窗裡的同一顆按鈕（反之亦然），回傳truthy讓FLOW誤判已推進，且不會走Not Found分支，`CapturePic`也不會觸發——摧毀「失敗才留證據」效果。換成`method="find"`/`"wait"`時，只要原本`region.exists()`有帶`region=`參數，新寫法必須原樣保留。**PokeCard實際程式碼（`Enter_battle()`/`PersonalEnterSelfPVP()`共5處）已於`plans/pokecard-timeout-inflation-revert`commit`572f0c9`同步修正**
- 已套用到現行`PokeCard.py`的`Enter_PVP`步驟，約711-716行；本次僅改這一處，其餘既有裸`region.exists()`呼叫未動
- 理由原話：「這樣子他沒有等到下一張圖就會自動截圖，方便判斷出了什麼狀況。」
- 判斷準則原話：「**預期要出現的 exists 用 `common.pic_click(Pic, method="find")`，不知道會不會出現的 exists 再用 `region.exists`**」

### 發現：`common.pic_click()`的`method="find"`／`method="wait"`現在都內建失敗自動截圖（173-180）
- `method="find"`（**340-358行**）：`m = reg.exists(target, sec)`，找不到時（**346-353行**）呼叫`CapturePic("{}_{}".format(time.strftime('%H%M%S'), pic))`存全螢幕截圖到`Detail\`資料夾，再`return m`（`None`）
- `method="wait"`（**383-402行**）：`reg.wait(target, sec)`拋`FindFailed`時同樣呼叫`CapturePic(...)`再`return None`
- 兩者回傳值語意跟裸`region.exists(img, sec)`完全相同，可直接放進`and`鏈或包`bool()`，不需改動判斷邏輯
- `CapturePic(item)`（**199-211行**）：`item`會被截斷到前**22個字元**再補`.png`——樣板圖檔名較長時存檔檔名可能對不太上，不影響功能，但不能拿存檔檔名反推正確的原始樣板圖檔名

### 判斷準則（使用者原話，逐字收錄）（182-191）
- 「**預期要出現的`exists`用`common.pic_click(Pic, method="find")`；不知道會不會出現的`exists`再用`region.exists`**」
- 判斷「預期會不會出現」的具體依據（2點）：
  1. 檢查點依設計正常流程走到這裡就應該要找到（找不到=真正異常）→ 用`method="find"`
  2. 檢查點只是「順便看一下現在是不是已經在某個狀態」的探測，找不到是流程正常一部分（例如FLOW步驟`"check"` lambda常見的`region.exists(img, 0)`零等待探測）→ 維持裸`region.exists()`，否則每個正常探測週期都會截圖，稀釋真正異常訊號
- 簡化判準：「找不到」若本身是值得記錄的異常訊號→換`method="find"`；若是預期內常態性探測結果→維持`region.exists()`

### 修法設計原則（193-199，5點）
1. 新寫FLOW check/action lambda，只是確認圖存在、不需要點擊，且屬第1類（預期會出現）→ 優先寫`common.pic_click(img, sec=N, method="find")`
2. 需要「等到出現才點擊」→ 用`method="wait"`（已有自動截圖）
3. 既有程式碼手動加客製化截圖參數的地方（例如`WheelToTarget()`的`stuck_capture_label`、`Enter_battle()`同款設計）不需回頭砍掉重寫——兩種機制並存；但新寫程式碼優先用`method="find"`/`"wait"`
4. 不要求現在回頭把全部既有裸`region.exists()`都改掉——只在「摸到哪段程式碼」或「新Contract剛好涉及」時順手換掉
5. **轉換時原本的`region=`參數必須原樣保留**（2026-09-17新增，來自一次真實回歸）——`region.exists(img, N)`換成`pic_click(...)`只是換呼叫方式不是換檢查範圍；PokeCard兩帳號各自綁定516×965子區域是常態，漏寫`region=`在同時操作多帳號視窗的腳本上會讓檢查誤命中別的帳號視窗，比裸`region.exists()`更危險

### 適用範圍提醒（201-203）
- `pic_click()`/`CapturePic()`都在四支腳本共用的`libs/common.py`裡，不是PokeCard專屬——Nikke/GF2/GF只要有「確認畫面元素存在、不點擊」的檢查點都適用同一套判斷準則

### 已知案例（205-207）
- PokeCard `PersonalEnterSelfPVP()`的`Enter_PVP` FLOW步驟（`PokeCard.py`約711-716行），2026-09-17已套用

---

## 項目 5／11：Pattern 1（「成功後單次確認閘」Post-Success Single-Confirmation Gate）— 行211-277，5個`### `子章節

### 症狀（213-218）
- log矛盾組合：(1) 「做實際工作」函式（例如`friend_click()`/`daily_get()`）內部已記錄成功訊號（`write_log('xxx done')`或`CapturePic`截圖存在——**`CapturePic()`本身不寫log，只能去`Ankulua\0AutoLog\Detail\`資料夾直接找檔案，不能只grep log文字**，本pattern第一案例踩過的坑）；(2) 若干分鐘後（精確對應某`xxx_TIMEOUT`常數）帳號仍被判定逾時、`STATUS_EXIT`；(3) 關鍵判別特徵：成功之後該帳號log裡完全沒有繼續往下一個狀態的訊號，卡在原地直到逾時

### 根因（220-233）
- `handle_XXX(account_name, acc)`常見寫法：`if XXX(...): if BackTitle(acc): 推進狀態`（只有巢狀if裡才重設`status_time`/推進`status`）
- `BackTitle()`是單次嘗試（非while迴圈），若`XXX()`真成功但緊接著這次`BackTitle()`沒在重驗證視窗內確認回到標題——外層`if`為False，`status_time`不重設、狀態不推進，`XXX()`剛做完的實際工作（可能耗時數分鐘到十分鐘）成果被整個丟棄
- **最壞情況**：若`XXX()`是「佇列驅動」設計（佇列空了結構上不可能再回傳True），「這次成功」是唯一一次能推進的機會——單純延後計時器重設時機沒有用，因為外層`if`之後永遠進不去，只是把注定的逾時延後一個完整timeout週期再發生。必須在唯一一次機會內提高確認成功機率

### 診斷方法（235-242，4步驟）
1. 找到疑似卡住的帳號、疑似`handle_XXX()`函式
2. 檢查`Ankulua\0AutoLog\Detail\`資料夾（不是只grep log文字）有沒有`XXX()`對應成功截圖（`FCDone`/`DGDone`/`DRClaim`/`MRDone`命名）存在，時間點落在逾時判定之前
3. 若截圖存在但仍逾時退出：(a) 檢查是否`if XXX(): if BackTitle(acc): 推進`巢狀結構；(b) 用log時間戳精算：從`XXX()`成功訊號到逾時判定，是否剛好等於某`xxx_TIMEOUT`常數（±一個tick誤差）
4. 檢查`XXX()`是否「佇列驅動、佇列清空後結構上不可能再回傳True」（讀內部迴圈邏輯，失敗分支是否無條件`return False`）——這一步決定修法方向

### 修法設計原則（244-251）
- `XXX()`佇列驅動、一次性設計（例如`friend_click()`）→ `if BackTitle(acc):`改有界重試（例如3次、每次間隔數秒），同一次`handle_XXX()`呼叫內完成。**不要**只提前重設計時器
- `XXX()`有「用旗標快取已完成」設計（例如`daily_reward()`的`acc["daily_reward_claimed"]`，完成判斷是真實遊戲畫面持久狀態）→ 後續呼叫可能便宜再次回傳True，嚴重度較低但不是零風險，仍建議評估是否加有界重試
- 有界重試前務必確認：(1) 重試總耗時不被外層逾時檢查中途打斷（PokeCard.py確認逾時檢查只在下一次呼叫開頭執行一次，重試安全——**這個假設不能無條件套用到其他腳本**，Nikke/GF2主迴圈設計要另外核對）；(2) 不撞到更上層escalation/timeout門檻（例如`BackTitle()`內部重開機escalation timer）；(3) 有界重試只能增加機會次數，不能放寬「必須真的確認成功才推進」的判斷標準本身——3次都失敗仍維持不推進

### 已知案例（253-274，2個案例）
**案例1（已修復，確認案例）：PokeCard `handle_friend_click()`**（255-263）
- 函式：`PokeCard.py`的`handle_friend_click()`（約1146-1184行，2026-09-13修復後行號）
- 佇列驅動性質：`friend_click()`內部40次拖拉迴圈，佇列清空後重新呼叫第一次迭代`dragged_count`必為0，只會`return False`——確認「唯一一次機會」型
- 真實案例：**2026-09-13 15:30:29**，account1的`friend_click()`完整跑完（`Detail/153029_account1FCDone.png`為證），緊接著單次`BackTitle(acc)`疑似沒在10秒視窗內確認回到標題，`status_time`未重設，帳號在下一輪tick（**15:30:52**）被舊計時器立即判定`FRIEND_CLICK_TIMEOUT`（13分鐘）逾時退出
- 修復：`BackTitle(acc)`改有界重試（3次，每次間隔3秒）。commit `0fb9a1be9241eea0d90e8f884a3620ec5eee795b`（game-automation repo，已push origin+nas）
- 驗證：**2026-09-13 19:12:22~19:23:04**真實案例，成功後約**32秒**內狀態正確推進到`daily_get`
- 完整推導：`../pokecard/plans/pokecard-friendclick-completion-timing/pokecard-friendclick-completion-timing.md`、`../pokecard/runtime/PROCESS_LOG.md`「2026-09-13（續）」節

**案例2（已確認，第二個確認案例）：PokeCard `handle_daily_get()`**（264-274）
- 狀態更新：原記錄「懷疑，尚未驗證」，已用更精確log時序排除「單純排程沒排到」替代解釋，確認同一Pattern 1，額外發現複合放大因素
- 精確時序：account1的`daily_get()`在**19:23:04**這次tick內部開始執行，**19:25:04**這次tick內完成FLOW，**19:25:25**記錄`daily_get done`。`handle_daily_get()`（`PokeCard.py:1201-1205`）巢狀結構裡，`daily_get()`內部`_claim_free_gift()`**第851行**已呼叫過一次`BackTitle(acc)`（捨棄回傳值），`handle_daily_get()`自己緊接著**第二次**`BackTitle(acc)`呼叫才是真正決定推進的那次——在**19:25:25-19:25:37之間**失敗，`status_time`（19:23:04設定）未被重設。account1最終在**19:35:56**被判定逾時，距19:23:04已過**772秒**，遠超600秒`SECONDARY_TIMEOUT`（差距**172秒**，排除純計時誤差）
- 排除「單純排程沒排到」替代解釋：確認`account2`從**19:25:37**開始自己的`friend_click()` 40-loop，持續佔用單執行緒主迴圈直到約**19:35:44-50**，這段期間account1完全沒被tick——證實`plans/pokecard-friendclick-queue-drain-timeout` Contract F4/F5當初明確稽核過、但刻意排除在該次修復範圍外的風險（該Contract Evidence F5：「這裡只給friend_click這一個handler多留3分鐘餘裕...daily_get/daily_reward/mail_receive三個handler維持原本10分鐘不變，不在本次稽核範圍內」）
- 根因判定：兩個獨立問題疊加，缺一都不會今天這樣確定逾時：(1) Pattern 1確認閘bug是**必要**根因；(2) 跨帳號飢餓是**放大**因素
- 與案例1差異：friend_click是一次性佇列耗盡（永久性），daily_get有便宜重試安全網（理論上可能自我修復），但這次飢餓窗口（10分鐘+）比daily_get自己的SECONDARY_TIMEOUT預算還長，安全網沒機會生效
- 修復（O1+O2 GREEN，QA計畫審核兩輪核准）：`handle_daily_get()`第二次`BackTitle(acc)`改有界重試（3次，每次間隔3秒）。耗時安全邊界：到這一步已耗用約**154秒**，600秒預算還剩約**446秒**，3次重試最壞情況約**63秒**，遠低於剩餘預算，也不會撞到`BackTitle()` 900秒escalation門檻。commit `2253264`（已push origin+nas）。**851行`_claim_free_gift()`內部另一次獨立`BackTitle(acc)`呼叫維持不動（O1 item6，disposition=accept）**：851到1203之間daily_get()還有一次無條件完成確認檢查（870行），重用851舊回傳值不如1203重新確認準確
- 完整推導：`../pokecard/runtime/PROCESS_LOG.md`「2026-09-13（三續）」節；`plans/pokecard-dailyget-completion-timing/pokecard-dailyget-completion-timing.md` Evidence段落
- **✅ O3真實情境驗證GREEN（2026-09-14 08:33-09:11）**：修復commit `2253264`後第一次真正被載入執行的process，account1/account2均完整跑完friend_click→daily_get→daily_reward→mail_receive→exit全程，無任何timeout，`RunSelfPVP COMPLETE`無「secondary phase timed out」，daily_reward成功上鎖。同一fix pattern（有界重試）現在有2個獨立案例都經過完整週期，SKILL化收錄門檻已達有意義程度
- **補充（2026-09-13 21:58狀態檢查）**：同一天第3次真實案例，pre-fix，修復commit `2253264`（21:01:50）之後，發現仍在執行中的process啟動於**20:54:08**（早於fix）。account1 friend_click **21:03:18**→daily_get最後一次tick **21:09:32**→沉默→**21:20:33**逾時；account2的friend_click() 40-loop（狀態進入時間戳**21:09:57**，非先前記錄的21:10:10——`plans/pokecard-secondarytimeout-cross-account-margin` Contract QA審核時重新核對log發現四捨五入/轉述誤差並更正）到**21:20:10**，共**613秒**，完整覆蓋沉默窗口。同一根因第3次真實確認（不是新案例），因pre-fix不能當O3反例，但鞏固複合機制判斷信心

---

## 項目 6／11：觀察（尚未列為正式pattern，累積中：跨帳號長呼叫佔用單執行緒主迴圈）— 行278-293，**0個`### `子章節，改用7個等效單位**

### 等效單位1／7：性質（279）
- 跟Pattern 1（單一帳號自己的確認閘失敗）不同——**排程層級**問題：單執行緒round-robin主迴圈裡，一個帳號的某次handler呼叫如果內部有長時間迴圈（例如`friend_click()`的40次拖拉迴圈，實測單次可耗時**580-620秒**），會讓另一個帳號在這段期間完全得不到任何tick，即使那個帳號自己完全沒有卡住

### 等效單位2／7：已知真實案例（280）
- **2026-09-11**（`plans/pokecard-friendclick-queue-drain-timeout` F4，同帳號自己的`FRIEND_CLICK_TIMEOUT`預算偏緊，已修復為**780秒**專用常數）
- **2026-09-13**（本文件Pattern1案例2，跨帳號版本，`daily_get`借用的全域`SECONDARY_TIMEOUT=600秒`被account2的`friend_click` 40-loop排擠掉，已修復為780秒）
- **2026-09-14 16:28:43**（第3個真實案例，證實780秒修復是緩解、不是消除）：account2的`daily_get`從**16:15:02**進入狀態，兩次tick（16:15:02/16:17:14）內部FLOW尚未完成，緊接著account1的`friend_click()` 40-loop（**16:17:39**起，實測耗時約**11分鐘**，比先前3次測到的582-613秒更長）佔用主迴圈，account2完全沒機會再被tick，等到**16:28:43**終於輪到時，距16:15:02已過**821秒**，超過780秒`SECONDARY_TIMEOUT` **41秒**，`daily_get timeout -> STATUS_EXIT`

### 等效單位3／7：已有具體修法並已部署，✅ O3真實情境驗證GREEN（2026-09-14）（282）
- `plans/pokecard-secondarytimeout-cross-account-margin/` O1+O2+O3全部GREEN，QA計畫審核三輪+執行後審核兩輪核准（過程中修正了2次量測方法/引用數字對不上的缺陷、1次「宣稱完成早於實際完成」的文件缺陷）
- 修法：`daily_get`/`daily_reward`/`mail_receive`共用的`SECONDARY_TIMEOUT`從600秒提高到**780秒**，沿用`FRIEND_CLICK_TIMEOUT`已驗證過的780秒/120秒安全邊際設計。commit `fe6a2dc`（已push origin+nas）。刻意讓兩常數數值相同但維持獨立定義，已在程式碼註解防呆記錄
- **2026-09-14 08:33-09:11真實情境確認**：account1的friend_click→daily_get→daily_reward→mail_receive橫跨約**19分鐘**，全程無因共用預算不足逾時，`RunSelfPVP COMPLETE`無逾時訊息

### 等效單位4／7：收錄門檻（283）
- 已有3個真實案例（2個確認margin修復有效、1個證實修復是緩解而非消除），機制已有清楚的兩因素分析（同帳號/跨帳號兩種變體）
- 是否升級為正式Pattern、是否該優先處理更根本解法（例如打斷`friend_click()`的40-loop改成可分段恢復設計、或調整排程架構），留給使用者裁示

### 等效單位5／7：根本解法已採用（2026-09-14裁示、2026-09-19執行）（284）
- 第4個真實案例（**19:05:51-19:17:50**，account1 friend_click被account2的40-loop連續佔用**598秒**的主迴圈飢餓掉，撞780秒`FRIEND_CLICK_TIMEOUT`離場）後，使用者明確裁示「盡可能把timeout拿掉」
- `plans/pokecard-friendclick-dailyget-state-precision-redesign/`已將`friend_click()`的40-loop改成分段（chunk）恢復設計：`FRIEND_CLICK_CHUNK_SIZE=8`，單次呼叫只處理8次拖曳嘗試就交還控制權給`Game_run()` round-robin；用`acc["fc_dragged_total"]`跨呼叫持久化欄位取代原本每次呼叫歸零的區域變數`dragged_count`，避免chunk化後重演Pattern 1「成功被誤判丟棄」同款bug；**782-784行**捲動邏輯改冪等設計避免多輪chunk疊加捲動造成假陽性完成
- commit `ba1fbd1`（已push origin+nas）。`FRIEND_CLICK_TIMEOUT`/`SECONDARY_TIMEOUT`數值本身不變，繼續作為最後一道防線，但分段化後兩者存在意義改變為「真的連線/畫面異常才會觸發」
- **結果：已部署，O3（下次真實排程遇到有多筆待處理項目的佇列）待驗證，目前RED**，尚未有真實案例證實跨帳號飢餓視窗確實因分段化而消失或大幅縮短

### 等效單位6／7：附帶發現的設計行為，已升級為正式修復中（2026-09-14）（285）
- 追查account1的`mail_receive()`完成時沒有新`MRDone`截圖的疑點，確認是FLOW設計裡「check已經為真時，`run_flow()`直接return True、完全不呼叫對應action」機制的正常結果——跟`daily_get()`「已claim狀態便宜重複確認」同一種模式
- 使用者裁示「放不放寬標準都只是過程，實際上兩個帳號都確認收取成功才算完成」——明確要求不放寬`pokecard-daily-collection-verified`的驗收標準，改為修復證據本身的可靠性
- `plans/pokecard-completion-screenshot-reliability/`Contract**O1+O2已GREEN、QA執行後審核APPROVED（計畫審核2輪+執行後審核2輪）**，commit`ece2ec1`已push origin+nas：把`daily_get()`/`mail_receive()`的截圖時間點從「action內部」移到「FLOW/trailing check確認完成的那一刻」；`daily_reward()`用軟體旗標當check，明確排除在這次修法範圍外（旗標跟拍照是同一原子事件）
- O3（真實情境驗證，需真的觸發check-已為真路徑）尚未發生，維持RED

### 等效單位7／7：**「兩個值得記錄的教訓」子列表（287-290）**——**標題誤差：標題聲稱「兩個」，實際列出3點，以實際3點為準**
1. 修法本身要用同一套風險標準檢視自己，不能因為排除了A的風險就假設B同樣的設計是安全的——`daily_get()`第一版修法把新截圖掛在會點擊+等待3秒才回傳的`pic_click()`身上，重新引入了原本要為`daily_reward()`避免的「拍到已被點擊過、可能已跳開的畫面」風險
2. `independent_review`欄位回填時，要誠實記錄那一輪審核的實際結論，不能事後美化成一路核准——第一次回填把「那一輪其實是CHANGES REQUIRED（只因為placeholder本身）」誤寫成直接APPROVED，被QA第三輪抓到並要求更正。本session第2次撞到「宣稱完成早於實際完成」這類文件缺陷（第1次見`pokecard-secondarytimeout-cross-account-margin`）
3. 新增的稽核項目本身也要用「這句話會不會被讀成相反的結論」重新審一次，不能只確認有沒有引用對的Evidence——`pokecard-friendclick-cross-account-starvation-root-fix`的item4b開頭正確引用`pokecard-friendclick-completion-timing` Evidence F3，但中段自己的推論把「佇列真的已經處理完」寫成「會被正確判定失敗」——跟兩句前才引用的F3直接矛盾。教訓：草擬稽核item寫完中段推論後要倒回去重讀一次，確認跟自己剛引用的Evidence結論方向一致

---

## 項目 7／11：Pattern 2（把「單一click後被動驗證」FLOW範例風格誤套進「多個不同click」情境，`method="find"`悄悄吃掉真正該點的那一下，2026-09-21）— 行294-316，4個`### `子章節

### 症狀（296-298）
- 某FLOW step的action剛簡化成`click1 and click2(method="find")`鏈式寫法後，同一帳號無限重演循環：進某中繼畫面→呼叫`BackTitle()`回title→重新導覽→又卡在同一步
- log會看到`[pic_click][find] Found: xxx.png`（不是`[exist]`或`[wait]`），緊接著同一FLOW下一步立刻`fail`，然後`BackTitle()`相關一串`Not Found`檢查

### 根因（300-304）
- `common.py`的`pic_click()`，`method="find"`語意是「尋找不點擊」——只確認畫面上有沒有這張圖，不會真的觸發點擊。原意：同一張圖先被某個check或前一個click當「目的地標記」用，這裡只是在action最後再次被動核對「有沒有真的到達」
- 若套用到「兩個不同click各自代表不同導覽動作」的情境，在第二個click用`method="find"`，程式碼看起來正常，但**B圖對應的真實點擊永遠不會發生**——畫面停在頁面X，永遠到不了頁面Y，任何依賴「已經在頁面Y」的後續判準會永遠失敗，觸發`BackTitle()`，形成「看起來像導覽失敗但其實是根本沒點」的無限迴圈

### 判別關鍵：怎麼分辨這個action該不該用`method="find"`（306-309）
- `action`裡某click目標圖跟該FLOW step自己`check`用同一張圖 → 適合`method="find"`（或省略，因check本身下一輪會再驗證）
- `action`裡兩個（或更多）click目標圖彼此不同、各自代表不同導覽動作 → 全部要用真的會點擊的method（預設`method="exist"`或`method="wait"`），若還想加「確認真的到達」驗證，要另外多加一個clause，目標圖用check同一張

### 已知案例（311-315）
- PokeCard `friend_click()`換頁FLOW簡化（`plans/pokecard-friendclick-flow-simplify-and-comment-cleanup`，2026-09-21）：把原本兩步（各自點擊`1780562075422.png`進好友清單、`1780562096236.png`進收藏頁）簡化成單一FLOW step時，照抄使用者範例風格（`click1 and click2(method="find")`），但範例裡`click2`跟該step自己的`check`本來就是同一張圖，這裡卻把`click2`寫成跟check不同的圖（`1780562096236.png`收藏頁分頁鈕，check用`1780562135525.png`收藏頁到達標記）
- 結果：進好友清單頁後只「確認」收藏頁分頁鈕存在、從未真的點下去，帳號卡在好友清單頁，`_process_friend_queue()`頁面確認guard每次都找不到收藏頁標記、每次都觸發`BackTitle()`，形成新無限迴圈（使用者回報「flow沒有照要求做，又loop了」才發現）
- 修法：把第二個click改回真的會點擊的method，額外加第三個clause（`common.pic_click(check同一張圖, method="find")`）當被動驗證。commit `556c790`
- **這個修法本身修對了method="find"的用法，但當時仍維持「兩步合併成一步」的結構——這個結構後來被方法論8指出的更根本問題（簡化寫法不等於減少state數量）推翻，最終改回3-step（commit `7be70c9`）**。`click1 and click2(method="find")`結尾範例僅供理解method="find"語意，不代表最終shipped的FLOW結構，完整最終版見方法論8

---

## 項目 8／11：方法論 6（跨程式碼庫commit時，工作區有未commit WIP，用「HEAD快照隔離」手法讓自己的commit乾淨、WIP完整保留，2026-09-14起累積，2026-09-21正式收錄）— 行317-342，4個`### `子章節

### 問題（319-321）
- `<DROPBOX-ROOT>\Game`（PokeCard.py等原始碼所在repo）是活的工作目錄——使用者自己會直接手動實驗改動（調樣板圖/調參數/試修法），常常還沒驗證完成前就留在工作區沒commit
- 需要對同一檔案做獨立、乾淨的Contract修復commit時，直接對「HEAD+使用者WIP」混合狀態做`git add`+`git commit`，commit內容會把使用者WIP也一起包進去，變成內容混雜、無法追溯的commit

### 修法：HEAD快照隔離（323-330，6步驟）
1. `git show HEAD:<path>`把目標檔案乾淨版本（不含WIP）另存到scratchpad（例如`scratchpad/head-clean.py`）
2. 在scratchpad複本上重放這次真正要做的修改（用Edit工具逐一比照對實際工作區做的修改）
3. **驗證隔離正確性**：`diff scratchpad/head-clean.py <實際工作區檔案>`，結果應該恰好等於使用者原始WIP的diff（不多不少），對不上要抓出來修正，不能跳過直接commit
4. `git hash-object -w scratchpad/head-clean.py`拿到乾淨內容blob hash，`git update-index --cacheinfo 100644,<hash>,<path>`塞進git index（不動實際工作區檔案）
5. `git commit`（**不加任何trailing pathspec**——加了`-- <path>`會用當下工作區內容重新同步index、蓋掉步驟4手動塞入的隔離blob，本session已踩過至少兩次，方向相反：忘記省略pathspec會蓋掉隔離，但在共用index的repo裡忘記加pathspec又會不小心撈進別人已經`git add`的東西，兩種情境正確做法剛好相反）
6. commit完成後工作區檔案本來就沒被步驟4-5動過，仍是「HEAD+使用者WIP+我的修改」疊加的完整版本，使用者實驗可繼續進行

### 為什麼不是先commit WIP、再commit我的修改（332-334）
- 使用者的WIP可能還在實驗中、還沒驗證，不該被代為commit（不是我的決定權限）；也可能WIP本身還有bug（例如2026-09-21這次，使用者正在實驗的`friend_click()`拖曳段落調整，後來證實即使調了也沒解決「畫面上看不到下滑/左滑」更底層的問題）——原封不動留在工作區、不提交才是尊重使用者決定的做法

### 已知案例（336-339）
- `pokecard/items/done-comment-cleanup-a5c46bf.md`（2026-09-14，最早案例，WIP規模小，19行增刪）
- `plans/pokecard-friendclick-flow-simplify-and-comment-cleanup`（2026-09-21，WIP規模大得多——樣板圖替換、旗標互換、新常數抽取、FLOW座標調整、拖曳段落自行實驗性修改等超過10處分散改動），驗證此手法在大規模WIP下依然可靠：隔離commit`da6b276`與後續bugfix`556c790`，兩次都先用diff核對「差異恰好等於WIP」才commit，過程中確認工作區的WIP（含使用者正在測試的`hover+wheel+wait`實驗性修改）全程未被動過

---

## 項目 9／11：方法論 7（使用者給的程式碼範例，先找它在本codebase裡的真實出處，不要只看片段就憑記憶／類比自行加碼，2026-09-21）— 行343-365，4個`### `子章節

### 問題（345-348）
- `plans/pokecard-friendclick-flow-simplify-and-comment-cleanup`執行時，使用者給了一段FLOW step範例（`Enter_PVP`），要求把`friend_click()`換頁部分改成同樣風格
- 範例沒有`backtitle_ok`類guard，但我認定`friend_click()`原本有這個guard是commit`43b1ad1`修F10事故留下的既有防線，**沒有先查這段範例在codebase裡是不是真的有出處**，就憑自己對F10事故的記憶推理，自行在合併後action前加了範例沒有的`backtitle_ok[0] and`前綴，寫進Contract（O3(c)）並讓QA審核通過——QA審核也沒查出處，只核對推導邏輯有沒有內部矛盾
- 使用者事後兩次指出「沒有照要求做」，第二次才回頭查出`Enter_PVP`這段範例**逐字存在**於`PersonalEnterSelfPVP()`（PokeCard.py約686-724行），是真實運作中、用同一套`run_flow()`/`detect_stage()`機制的既有程式碼，其中完全沒有`backtitle_ok`guard——查完才發現加的guard根本是多餘的，防線本來就完整建立在`_process_friend_queue()`自己的guard①上

### 根因（349-351）
- 把「這個技術判斷聽起來合理、能自圓其說」當成「這個判斷是對的」——F10事故guard推理本身沒有邏輯錯誤，錯在**推理的前提沒有核對過**：範例風格是不是本來就已經在同一codebase、同一套機制下運作過

### 修法設計原則（353-358，4點）
1. 使用者提供程式碼片段當範例時，第一步永遠是`grep`它裡面的具體圖片名稱/函式名稱/變數名稱，確認是不是已存在codebase裡——搜尋範圍要包含目標檔案以外的整個repo（這次`Enter_PVP`不在`friend_click()`附近，在同一檔案另一個函式`PersonalEnterSelfPVP()`裡）
2. 找到真實出處，優先以「這個出處的完整上下文」為準——真實出處往往有更多同構的其他step可互相對照（這次`PersonalEnterSelfPVP()`裡有3個同構step）
3. 找不到真實出處，才輪到自己憑對codebase既有機制的理解去推理安全性——要在Contract裡明確寫「範例找不到既有出處，以下是自行推導」
4. QA審核計畫時，看到「範例風格」措辭要主動問「這是使用者原創的假想範例，還是codebase裡已經存在的真實程式碼」

### 已知案例（360-364）
- `plans/pokecard-friendclick-flow-simplify-and-comment-cleanup`（2026-09-21）：修正commit`0969bd7`（game-automation repo），Contract更正見該Contract Evidence O3(c)的`contract-amend`

---

## 項目 10／11：方法論 8（「簡化程式碼寫法」跟「減少FLOW的state數量」是兩件不同的事，不能因為要簡化寫法就順便合併state，2026-09-21）— 行366-409，4個`### `子章節

### 問題（368-376）
- `plans/pokecard-friendclick-flow-simplify-and-comment-cleanup`裡，使用者要求把`friend_click()`的`EnterFriendListEntry`+`EnterOthersCollectionPage`兩個FLOW step**的寫法**改成`Enter_PVP`範例terse風格（單一lambda action、鏈式`pic_click`、無中繼函式無多行comment）
- 我把這句話直接理解成「把這兩步合併成一步」，一路執行、被使用者糾正method="find"bug（見Pattern 2）、糾正多餘的`backtitle_ok`guard（見方法論7）**兩輪**之後，仍然維持合併成一步的結構——直到使用者**第三次**指出「不是說一個頁面就一個STATE」，才發現前兩輪修正都只是在錯的結構裡修局部細節

### 根因（378-384）
- 「範例風格」一詞有歧義：可指「這個FLOW step內部的程式碼寫法」，也可能被誤解成「整個FLOW應該長怎樣（含state數量）」。使用者給的`Enter_PVP`範例只展示了**一個**step的寫法，沒有明講「你要把兩個既有的state合併成這一個」——因為範例只有一個step，執行時容易下意識假設「所以我也要產出一個」

### 修法設計原則（386-401，4點）
1. 收到「把FLOW的某幾步改成範例那種風格」要求時，先確認範例展示的是「單一step的寫法」還是「合併多個state的新結構」——若範例只有一個step，預設只改寫法、不改state數量，除非使用者明確說「合併」「少一步」「不需要那麼多state」
2. 本專案「一步一個PAGE」是比「程式碼簡潔」更高順位的原則（`done-friendclick-page-flow.md` 2026-09-13確立、`pokecard-friendclick-collection-page-split` 2026-09-20因2-step設計的假state `check: False`問題被拆回3步而再次確認）——任何簡化工作若結果是「兩個原本各自可偵測的真實頁面，合併後只剩一個check」，這本身就是要停下來跟使用者確認的訊號
3. 改寫FLOW前先數清楚「簡化前有幾個真實頁面、幾個FLOW step」，簡化後應維持同樣的頁面數與step數——只有寫法在變，數量不變。若簡化過程中發現step數量真的需要變動，是獨立、需要另外提出確認的判斷，不能夾帶在「改寫法」任務裡順便做掉
4. QA審核計畫時看到「合併成單一FLOW step」措辭，要主動核對「這幾個原本的step，check的頁面標記是不是同一張圖」——如果不是同一張圖，代表在合併不同的頁面，要求執行者先證明為什麼這個合併不違反「一步一個PAGE」

### 已知案例（403-407）
- `plans/pokecard-friendclick-flow-simplify-and-comment-cleanup`（2026-09-21）：完整過程見該Contract Evidence O3（三個回合的執行歷程），最終修正commit`7be70c9`

---

## 項目 11／11：方法論 5（同時間出現的多個症狀，分開記錄成獨立項目，不要編成單一因果故事，2026-09-20，使用者明確裁示）— 行410-438，5個`### `子章節

### 使用者原話（412-416）
- 一晚之內PokeCard連續出現「`RunSelfPVP(5)`後無條件`RebootRemote()`重開機」跟「account1卡在全螢幕強制廣告」兩個症狀，執行者在對話裡把兩者兜在一起，提出「逾時→重開機→daily_reward沒鎖上→下次process重啟又整套重跑→又逾時→又重開機」的連鎖推論
- **使用者原話**：「你不要把事情全部都兜再一起處理，根本理不清楚。把它分開歸類存成item處理。無條件重開機當一個問題，強制廣告沒點算一個問題，各自把它分開。重新整理專案裡面的待辦把它照這樣分類。」

### 問題（418-420）
- 多個症狀在同一時間窗內出現時容易編成「有頭有尾」的因果故事，但**時間上接近不等於機制上有關聯**——尤其PokeCard這種本來就有多層獨立機制（畫面辨識/排程/跨帳號飢餓/外部workaround）同時運作的系統裡，真正因果關係需要log證據支持

### 修法設計原則（422-428，5點）
1. **一個症狀、一個獨立`items/todo-*.md`**——即使兩症狀發生在同一晚/同一process/同一次對話，只要沒有log證據證明其中一個直接造成另一個，就分開存檔，不合併敘述
2. 記錄「純事實」時不要順手夾帶因果推論——例如「無條件重開機」項目只記錄「這行程式碼每次跑完都會執行、已知觸發時間點有哪些」，不延伸討論「這是否導致其他任務逾時」
3. 如果兩症狀真的同時發生但目前確認無關，要明確寫一句「這次剛好都發生在同一晚，不代表兩者有因果關係」
4. STATE.md的待辦索引表，一列對應一個`items/todo-*.md`檔案，每個檔案只處理一個機制——發現既有項目夾帶了另一個獨立構想，要拆出來另開檔案
5. 這條方法論不要求「凡是同一晚發生的都要懷疑彼此無關」——如果log能直接證明因果鏈（例如方法論2的Pattern 1複合跨帳號飢餓案例，兩個獨立機制疊加時有精確時間戳佐證），仍然可以、也應該把因果關係寫清楚。方法論5要防的是**沒有證據時就先假設有因果關係**

### 已知案例（430-433）
- 2026-09-20：PokeCard當晚「`RunSelfPVP(5)`後無條件`RebootRemote()`」（`todo-runselfpvp-unconditional-reboot-workaround.md`）與「account1卡在全螢幕強制廣告」（`todo-backtitle-forced-ad-not-recognized.md`）拆分成兩個獨立項目，各自檔案內都明確寫「兩者是獨立問題，這次剛好同一晚發生，不代表有因果關係」
- 同一次整理裡，`todo-selfpvp-win-holo-reveal-not-recognized.md`裡一個「要不要建立通用畫面辨識失敗告警機制」的一般性構想，也從那次具體事故的待裁示清單中拆出，另開`todo-unrecognized-screen-alert-mechanism.md`

### 適用範圍提醒（435-437）
- 這條方法論不是PokeCard專屬，也不限於程式碼bug——任何時候要記錄/回報「同一段時間內觀察到的多個現象」，都適用同一套判準：先問「我有沒有log/程式碼證據證明這些是同一條因果鏈」，沒有就分開記錄

---

## O3(2) 子點計數表（checklist 子checkbox數量比對基準，含 contract-amend 後的「診斷」關鍵字）

計數規則（leaf-level）：qualifying子章節（標題含「修法」「判斷」「判別」「準則」「原則」「診斷」）內，計算最終可執行判斷點——若某個項目本身是「容器」（標題下只是引出一個巢狀清單，本身不是獨立規則），改計其巢狀子項，不重複計入容器本身；「觀察」項目不受關鍵字篩選，依 O1 scope (3) 之 7 個等效單位全數計入。

| # | 項目 | Qualifying子章節 | 子點數 |
|---|---|---|---|
| 1 | 方法論1 | 修法設計原則（4點，無巢狀） | 4 |
| 2 | 方法論2 | 修法設計原則（3點，無巢狀） | 3 |
| 3 | 方法論3 | 修法設計原則（5點，無巢狀） | 5 |
| 4 | 方法論4 | 判斷準則之「具體依據」（2點）＋修法設計原則（5點） | 2+5=7 |
| 5 | Pattern1 | 診斷方法（4步驟，其中步驟3為容器展開a/b兩葉＝5葉）＋修法設計原則（2個分支葉＋「有界重試前務必確認」容器展開3葉＝5葉） | 5+5=10 |
| 6 | 觀察 | 依O1 scope(3)之7個等效單位（不受關鍵字篩選） | 7 |
| 7 | Pattern2 | 判別關鍵（2點，無巢狀） | 2 |
| 8 | 方法論6 | 修法：HEAD快照隔離（6步驟，無巢狀） | 6 |
| 9 | 方法論7 | 修法設計原則（4點，無巢狀） | 4 |
| 10 | 方法論8 | 修法設計原則（4點，無巢狀） | 4 |
| 11 | 方法論5 | 修法設計原則（5點，無巢狀） | 5 |

**子checkbox總數 = 4+3+5+7+10+7+2+6+4+4+5 = 57**，與 `commands/sikulix-maintain-checklist.md` 實際產出（`grep -c '^\- \[ \]'` = 57）逐項比對相符（已用 `awk` 逐群組核對，見執行過程）。

---

## 統計總結（O1 verification 用）

- `checked`（top-level項目數）= **11** ✅
- 有`### `子章節的10個項目，子章節數加總：5+5+6+6+5+4+4+4+4+5 = **48**，與全文`grep -c "^### "` = 48 相符 ✅
- 「觀察」項目等效單位數 = **7**（6個一級bullet，`grep -c "^- \*\*"`限定278-293行範圍核對為6＋教訓子列表1個，內部3點，非標題聲稱的「兩個」）✅
- 每個子章節／等效單位均已列出內部具體事實點（數字/commit hash/原話/例外但書/教訓/表格），無僅列標題未列內容的項目
