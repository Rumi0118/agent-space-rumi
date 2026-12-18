# pokecard-friendclick-cross-account-starvation-root-fix（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/pokecard-friendclick-cross-account-starvation-root-fix`，2026-12-19 轉入；狀態判定：完成（plan 內 outcome 皆 GREEN 或原資料夾帶 (done)）。
- 證據檔：`runtime/plan-evidence/pokecard-friendclick-cross-account-starvation-root-fix/`（1 個文字檔）。
- 個資已換成佔位符。

---

## Contract

objective: 針對「跨帳號長呼叫佔用單執行緒主迴圈」這個已累積3個真實案例（2026-09-11同帳號版本、2026-09-13/2026-09-14跨帳號版本）、且`sikulix-maintain-method/agent/PROJECT.md`已明確記載「780秒SECONDARY_TIMEOUT修復是緩解、不是消除」的殘留結構性風險，設計並評估一個更根本的解法——直接處理`friend_click()`40-loop（`PokeCard.py`現行HEAD `e13f390`版本約723-791行，`_open_others_collection_and_process()`約743-772行、40-loop本身約759-770行，行號以O1執行時`git show HEAD`重新確認為準）可以合法佔用主迴圈長達700秒以上這件事本身，而不是持續加大其他帳號的timeout預算來被動吸收。2026-09-14 16:28:43真實案例（account2 daily_get逾時，821秒vs780秒預算）證實：即使已經把`SECONDARY_TIMEOUT`從600秒提高到780秒，只要`friend_click()`單次呼叫的實際耗時繼續有無法預期的變異，任何固定預算調整都只是把「多久會撞到」往後推遲，不是把「會不會撞到」的機率降到可接受範圍以下。**已知至少一筆更極端的樣本**：2026-09-14 account2的16:03:58→16:17:14單次呼叫（40/40次拖拉全跑滿）耗時**796秒，已經超過friend_click自己專屬的780秒`FRIEND_CLICK_TIMEOUT`預算本身**（未被攔下是因為逾時檢查只在呼叫之間執行、不會在單次呼叫執行期間中斷，這點本身也需要O1重新核對是否仍是既有已驗證過的安全假設，不是新問題但這筆樣本是目前已知最極端的量級）——確認變異範圍比原本認知的613-713秒更大。**使用者2026-09-14最新裁示「處理每日任務收取失敗的問題，實際上兩個帳號都確認收取成功才算完成」明確要求以真實結果為判準，不是以修復動作本身為判準**——這正是本Contract存在的理由。

**本Contract的定位與範圍**：這是一個比先前所有Contract更具探索性、風險更高的問題（涉及重新設計已經過3輪Contract、多輪QA審核才穩定下來的`friend_click()`核心迴圈邏輯），因此O1稽核範圍刻意加重，要求先用真實資料充分理解問題的實際嚴重程度與可行修法空間，才進入O2實作——**不預設本次一定要重寫`friend_click()`內部邏輯**，O1稽核完成後可能得出「目前風險可接受、維持現狀、只需要記錄更完整的監控」這個結論，這也是合法的O1結論，不是失敗。

**本Contract明確排除範圍**：`daily_get()`/`daily_reward()`/`mail_receive()`的FLOW邏輯、`handle_daily_get()`的確認閘、`SECONDARY_TIMEOUT`/`FRIEND_CLICK_TIMEOUT`常數的既有數值（除非O1稽核明確判斷需要調整並給出具體理由）、`PersonalEnterLimit`/`WheelToTarget`相關邏輯（另一份Contract處理中），均不在本次修改範圍內，除非O1稽核發現這些範圍跟根因判斷直接相關。本Contract GREEN不代表「兩個帳號都確認收取成功」總目標達成，那個判定持續由`plans/pokecard-daily-collection-verified/`自己的O3負責——但本Contract的目的正是直接處理造成那個總目標一再落空的最主要已知結構性原因。

inherits: `project/repeatable/game-automation/pokecard/agent/AGENT.md`（含規則9：Contract修復的程式碼註解紀律）、`project/repeatable/game-automation/sikulix-maintain-method/agent/PROJECT.md`「觀察：跨帳號長呼叫佔用單執行緒主迴圈」、`commands/game-shared-change-guard.md`（0節「動手前必讀game-sikulix-index」、C節驗證標準、D節診斷收斂紀律）

targets:
  - project/repeatable/game-automation/pokecard/**
  - project/repeatable/game-automation/sikulix-maintain-method/**
  - plans/pokecard-friendclick-cross-account-starvation-root-fix/**

outcomes:
  - id: O1
    kind: audit
    statement: 用真實log資料充分核對「friend_click() 40-loop的實際耗時分布、佇列大小分布、可行修法空間」，並在此基礎上明確判斷是否值得、以及如何調整這個40-loop的設計，來直接降低（而非只是被動吸收）跨帳號飢餓風險。
    scope: 11項全部核對：(1) 重新讀取`PokeCard.py`現行原始碼（`git show HEAD`取乾淨版本），逐行核對`friend_click()`（含`_open_others_collection_and_process()`內部的40次拖拉迴圈）的完整現行邏輯，包含這個迴圈目前3種退出路徑各自的判定條件與後續行為（迴圈自然跑滿40次退出／中途因找不到目標且`dragged_count>0`跳出／中途因找不到目標且`dragged_count==0`直接失敗），並明確標注：**目前「迴圈自然跑滿40次退出」跟「中途因找不到目標而跳出」兩種路徑，均被視為`FCDone`成功，沒有區分「佇列真的處理完」跟「單純撞到40次上限、佇列可能還有剩」這兩種語意上不同的情況**；(2) 重新grep `PokeCard_2026-09-11_Log.txt`（若已隨archival政策輪替出本機，比照`pokecard-secondarytimeout-cross-account-margin`Contract的先例，引用該Contract既有審核過的F3結論，不強行重新查證不存在的檔案）、`PokeCard_2026-09-13_Log.txt`、`PokeCard_2026-09-14_Log.txt`裡所有可辨識的`friend_click()`完整耗時樣本。**量測方法必須先排除一個已知陷阱：同一個帳號可能連續多次進入`STATUS_FRIEND_CLICK`（每次都會記錄一行`account_ friend_click`）才真正成功一次**——例如`_open_others_collection_and_process()`開頭的導覽guard（`region.exists("1780562135525.png", 30)`失敗）可以在**零次拖拉迭代**的情況下就直接`BackTitle(acc); return False`，這種情況下狀態機不會推進，下一輪tick會重新呼叫、重新記錄一行`account_ friend_click`。**量測前必須先核對候選的「狀態進入時間戳→下一個狀態轉換時間戳」這個區間裡，`account_ friend_click`這行log是否只出現一次**——若同一區間內出現多次，代表這其實是多次獨立呼叫（可能含0次迭代的導覽失敗），必須拆開個別回報，不能當成單一樣本連續計算，否則會把「零迭代的導覽重試」跟「真正跑40-loop的單次呼叫」混在一起、算出失真的統計。拆分後，至少列出8個**單次呼叫**（非跨多次進入合併）的耗時樣本，交叉核對Detail log對應時窗內`Clicked N of N`的出現次數＝0（導覽失敗、未進入迴圈）或＞0（真的跑了迴圈），計算min/max/中位數，明確回答「40-loop的實際耗時是否真的有無法預期的變異，變異範圍多大」——**不得預設或抄用objective段落已經提到的613/639/666/713/796秒等數字，需要重新獨立掃描，因為這些數字本身可能還有遺漏或需要修正的樣本**；(3) 針對item2列出的樣本，交叉核對Detail log裡對應的`Clicked N of N`次數，判斷這些樣本裡實際迭代次數的分布——是否經常接近甚至跑滿40次，還是通常在遠低於40次就因為找不到更多目標而提早結束（這個分布直接決定「調降迭代上限是否會犧牲真實處理量」這個問題的答案，不能用推測回答）。**同時明確統計item2/3收集到的真實starvation-causing長窗口裡，有多少比例是「40-loop本身耗時長」造成、有多少比例是「零迭代的導覽guard重試」造成（即item2排除的那些0次迭代樣本，雖然單次耗時通常較短，但若account同一輪重試很多次，累加起來也可能占用可觀的主迴圈時間）**——`pokecard-friendclick-completion-timing`Contract Evidence F5已經記載account2曾經因為導覽guard重試（非40-loop本身）耗費大量時間、當時判定為待辦未處理；若本次item2/3的真實資料顯示這類非loop-driven的窗口也占有意義的比例，item5-7的方案設計與最終結論都必須明確交代這部分是否一併涵蓋、還是刻意排除並說明理由，不能只處理40-loop本身就宣稱解決了整個跨帳號飢餓問題；(4) 核對`_open_others_collection_and_process()`函式開頭（進入「他人的收藏」分頁點擊、`hover`+`wheel(WHEEL_DOWN,5)`+`wait(5)`這段初始導覽/捲動設定）在**同一次`handle_friend_click()`呼叫但40-loop被中途打斷、下一次tick重新呼叫`friend_click()`**這個情境下，是否會導致問題——因為`run_flow()`裡這個步驟的`check`目前是`lambda: False`（每次都重新執行整個action，不會跳過導覽/捲動設定），若要讓40-loop可以「上次沒處理完，這次接著處理剩下的」，需要先核對這段初始導覽/捲動邏輯重複執行會不會造成畫面狀態跟預期不符（例如每次都額外`wheel(WHEEL_DOWN,5)`，多次呼叫會不會捲動到跟上次不同、甚至更遠的位置，導致「接續處理」在畫面語意上其實變成「重新從一個不同的捲動位置開始」，不是真的接續）；(4b) **核對方案(a)（調降迭代上限）在跨越多次呼叫時，能不能正確區分「佇列已經在前幾次呼叫累積處理完、這次確認真的空了」跟「單次呼叫dragged_count==0、代表畫面真的卡住/失敗」——`pokecard-friendclick-completion-timing`Contract Evidence F3已經明確證實：目前的退出邏輯下，任何一次重新呼叫只要第一次迭代找不到拖拉目標，`dragged_count`必為0，結構上只會走`return False`這條失敗路徑，不可能再回傳`True`**（這正是`sikulix-maintain-method`Pattern 1「佇列驅動一次性設計」的定義特徵）。若方案(a)讓迴圈在還有剩餘佇列時就提早跳出、不觸發`FCDone`也不推進狀態，下一次呼叫重新進入這個40-loop時，**沒有任何機制記得「上次已經處理過幾張、這次應該還有剩」跟「上次其實已經處理完、這次找不到東西純粹因為真的空了」的差異**——兩者在下一次呼叫的第一次迭代都會看到`dragged_count`從0開始、都可能第一次就找不到目標。**若佇列真的已經處理完（跨多次呼叫累積清空），現行退出邏輯會把這次呼叫視為失敗（`BackTitle(acc); return False`），但這是「任務已完成」被誤判成「失敗」，正是本item要解決的核心缺口，不能視為可接受的既有行為**；scroll drift造成的「誤判還有剩」（item4，例如捲動位置沒有正確保留導致這次呼叫誤判「還有剩」但實際上已經空了，會重複觸發不必要的失敗重試）是另一個獨立風險，兩者都必須有明確結論，不能認定其中一個已經自動被現有設計處理好。需要明確結論：方案(a)是否需要额外的**跨呼叫持久化狀態**（例如`acc`裡新增一個欄位記錄「上次是主動中斷還是真正處理完」），還是可以證明現有的畫面驅動設計（`region.exists`檢查的是當下畫面，不是內部計數器）本身就足以正確處理這個情況而不需要額外狀態，並具體說明理由；(5) 依item1-4/4b的稽核結果，列出至少3個可行修法方向並逐一評估風險/效益，至少包含：(a) 調降40這個迭代上限（例如降到10-15），同時修正退出邏輯明確區分「佇列確認清空」與「單純撞到迭代上限、可能還有剩」兩種情況，撞到上限時回傳一個不觸發`FCDone`/不推進狀態的訊號，讓下一次tick自然重新呼叫（善用`check: lambda: False`這個既有設計特性），需要先解決item4指出的捲動重複執行風險、以及item4b指出的跨呼叫狀態區分風險，兩者都要有明確結論才能判斷這個方案是否可行；(b) 不動`friend_click()`內部邏輯，改為在40-loop內部每隔一定迭代次數（例如每8-10次）主動檢查其他帳號的剩餘timeout預算，若逼近臨界值則提早跳出並標記「需要下次接續」——**`accounts`本身已經是模組層級的全域dict（`PokeCard.py:59`附近），`handle_battle_self_ready()`等既有函式已經直接讀取`accounts["account1"]`/`accounts["account2"]`存取對方帳號狀態（無需修改函式簽章），所以這個方案不是「需要新增介面」的問題，`friend_click()`技術上可以用同樣方式零簽章改動讀到對方的`status_time`**——真正要評估的風險是「一個原本只處理自己帳號畫面操作的core loop函式，直接跨帳號讀取對方狀態」這種耦合方式，在這個codebase裡目前只有`handle_battle_self_ready()`這個專門設計來做帳號同步的地方這樣做過，`friend_click()`這樣做是否會造成職責混淆、未來維護困難，需要具體評估這個耦合本身的代價，不是介面擴充成本；(c) 維持`friend_click()`不動，改為進一步調高`SECONDARY_TIMEOUT`（例如到840秒），需明確核對這個新數值扣掉item2量測到的最壞情況耗時後，距離`BackTitle()`900秒escalation的安全邊際是否仍然合理（既有慣例是120秒邊際，840秒只剩60秒，需要明確論證這個縮小的邊際是否可接受，不能只是「反正還沒到900就好」）；(d) 維持現狀不修改，只補強監控（例如在跨帳號飢餓真的發生時，除了現有的log訊息外，額外記錄一筆更容易查詢的事件），評估這個「不修但看得更清楚」的選項是否已經足夠因應目前累積的3個真實案例的嚴重程度；(6) 針對item5的每個方案，明確核對是否會意外違反已有的既有不變量（`SECONDARY_TIMEOUT`/`FRIEND_CLICK_TIMEOUT`必須嚴格小於`BackTitle()`900秒escalation；`daily_reward`誤鎖bug的防範機制；`pokecard-friendclick-page-flow`/`pokecard-friendclick-completion-timing`兩份既有Contract已驗證過的行為，特別是"check: lambda: False"這個刻意設計、`BackTitle(acc)`有界重試機制）；(7) 明確選定最終採用的方案（可以是item5列出的其中一個，也可以是組合，也可以是item5(d)「暫不修改」），並詳細說明選擇理由，特別是為什麼排除其他選項；(8) 若選定方案涉及修改`friend_click()`內部邏輯，需要設計具體的程式碼diff、且明確論證不會引入新的正確性風險（含item4的捲動位置語意風險、item4b的跨呼叫佇列判定語意風險，兩者都要有明確的diff層級對應設計，不能只在文字敘述層次帶過）；(9) 若選定方案不修改`friend_click()`，需要明確更新`sikulix-maintain-method`的「觀察」區，把這個決策過程跟理由記錄下來，避免下次又要重新走一次同樣的分析；(10) 核對這整套判斷是否符合使用者「處理每日任務收取失敗的問題，實際上兩個帳號都確認收取成功才算完成」這個以真實結果為準的裁示——若最終選定方案是「暫不修改」，需要誠實評估這個決定會不會讓總目標持續難以達成，不能用「已經分析過了」迴避這個問題本身沒有真正被解決的事實。
    verification: 11項（含item4b）每項都有明確判定結果，引用具體行號/log時間戳/原始log行；item2至少8個「單次呼叫」樣本（已排除/拆分多次進入同一狀態的情況）、需列出具體時間戳與計算方式、不得抄用objective已提及的數字；item3需明確統計loop-dominated vs導覽重試-dominated視窗的比例；item4需要用原始碼直接核對捲動重複執行的行為，不能只憑推測；item4b需要明確結論方案(a)是否需要額外跨呼叫持久化狀態；item5至少3個方案且都要有具體風險/效益評估，其中(b)的成本評估要基於`accounts`已是全域dict這個事實，不是介面擴充成本；item7需要明確選定並說明理由，這是O2的直接依據；item10需要誠實面對「這次是否真的讓總目標更容易達成」這個問題，若item3發現導覽重試占有意義比例、而最終方案未涵蓋，item10需要明確交代這個殘留缺口。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 依O1 item7選定的方案實作修復（若選定方案是「暫不修改」，O2改為完整記錄這個決策到`sikulix-maintain-method`與`pokecard`兩個專案，同樣需要獨立審核通過），commit、push到`game-automation`repo的origin+nas（若涉及程式碼修改），且經獨立subagent審核通過（審核基準：核對修法是否精確落在O1選定的方案、有沒有意外動到明確排除範圍外的既有資產、若修改了`friend_click()`內部邏輯，是否真的解決了O1稽核出的捲動位置/佇列判定語意風險、是否符合既有不變量）。
    verification: 若有程式碼修改：commit hash + push記錄（origin+nas均核對remote HEAD等於本地）；若是「暫不修改」決策：`sikulix-maintain-method`與`pokecard`專案文件更新記錄。獨立審核逐項核對修法或決策的精確性、沒有動到範圍外資產；審核需明確回答「這次處置是否真的針對O1確認的根因、而不是又一次治標不治本的緩解」。
  - id: O3
    kind: fix
    audit_ref: O1
    covers: real-run-verification
    statement: 若O2是程式碼修改，O2部署後，PokeCard有一次真實情境遇到跨帳號長呼叫飢餓的相似條件（例如account2的friend_click()又跑了較長的40-loop），觀察到另一個帳號沒有因此逾時退出，作為修法生效的證據；若O2是「暫不修改」決策，本outcome改為觀察性質——記錄下一次真實情境裡跨帳號飢餓是否又發生、發生時的具體數字，持續累積證據供未來重新評估。**明確聲明範圍邊界**：本outcome GREEN不代表「兩個帳號都確認收取成功」總目標從此每次都能達成（friend_click()耗時的變異來源本身是遊戲畫面/佇列大小，不是純程式邏輯問題，無法保證100%消除），只代表本次選定的處置方向（不管是修復還是暫不修改的決策）有被真實情境驗證或觀察到，且沒有被推翻。
    verification: 下次真實排程執行的detail log；依賴下一次真實排程/手動觸發，尚未發生前本outcome維持RED，誠實記錄，不勉強關閉。
completion: all outcomes GREEN

## Evidence

- outcome: O1
  status: GREEN
  checked: "11/11項（含item4b）全部核對，item1/4/4b/6/9由本session直接核對原始碼完成，item2/3的機械化log資料蒐集委派一個general-purpose subagent執行（產出`evidence/o1-item2-item3-raw-data.md`），事後由本session逐項核對其引用的log行號/FCDone檔案/git show輸出，未採信其自述摘要"
  findings:
    - id: F1
      location: "friend_click()（PokeCard.py:723-791，HEAD `e13f390`）+ handle_friend_click()（1065-1095）"
      issue: >
        逐行核對確認Contract objective引用的行號（723-791/743-772/759-770）
        跟`git show HEAD`取出的乾淨版本完全吻合，工作區既有WIP（`pool_target`
        等）未觸及這個函式（`git diff HEAD`核對零差異）。3種迴圈退出路徑
        確認：(1)自然跑滿40次退出、(2)找不到目標且`dragged_count>0`時
        `break`、(3)找不到目標且`dragged_count==0`時`BackTitle(acc);
        return False`。路徑(1)(2)均會執行771行`CapturePic(FCDone)`+772行
        `return True`，路徑(3)兩者都不會執行——確認目前設計**無法從外部
        （呼叫端/log）區分「佇列真的清空」跟「單純撞到40次上限但可能還有
        剩」，兩者被一視同仁當作成功**，這是item1原本就要核對的既有缺口，
        本次確認屬實。

        **額外發現一個此前未記錄、更嚴重的獨立bug**（讀`handle_friend_
        click()`時發現，不在item1原始scope文字內，但直接影響item7的最終
        判斷，依診斷收斂紀律記錄於此而非另開待辦）：`handle_friend_click()`
        1070行`if time.time() - acc["status_time"] > FRIEND_CLICK_TIMEOUT:`
        這個檢查只在函式**最開頭**執行一次，用的是`acc["status_time"]`——
        這個欄位**只在帳號第一次進入`STATUS_FRIEND_CLICK`時設定一次**
        （`handle_enter()`984-985行），以及**只在1094行`backtitle_ok`為
        True（BackTitle 3次有界重試全部成功）時才會被重設**。若
        `friend_click()`本體（40-loop）已經成功`return True`，但緊接著
        1088-1092行的3次`BackTitle(acc)`確認**全部失敗**，1094-1095行
        不會執行，`status_time`維持原本**第一次進入時**的舊值不變，函式
        直接return（無任何log標記這個「40-loop成功但確認失敗」的中間
        狀態）。下一輪tick重新呼叫`handle_friend_click()`時，1070行用的
        還是同一個舊`status_time`——若此時累積耗時已超過780秒，**會在
        還沒有機會重新呼叫`friend_click()`之前就直接判定逾時、`STATUS_
        EXIT`，把上一次已經成功完成的40-loop工作完全丟棄**。

        **真實案例佐證**（2026-09-13，非假設）：account1於`15:17:53`
        第一次進入`FRIEND_CLICK`（`PokeCard_2026-09-13_Log.txt:2930-2931`）。
        期間一次0迭代導覽失敗（item2樣本D，79秒），接著`15:20:15`重新
        呼叫，本次40-loop**自然跑滿40/40**（item2樣本#3，Detail log
        `7343→7304`行，`15:20:42→15:30:25`，符合F1路徑(1)的必經模式，
        結構上必定執行過771/772行）。但主log顯示`15:30:52_account1
        friend_click timeout -> STATUS_EXIT`（`PokeCard_2026-09-13_
        Log.txt:2913-2914`）——`15:17:53 + 780秒 = 15:30:53`，跟這筆
        逾時時間戳幾乎精確吻合（差1秒屬log取樣誤差），證實這次逾時是
        用**第一次進入**時的舊`status_time`算出來的，不是這次40-loop
        本身重新起算。唯一合理解釋：這次成功的40-loop完成後，1088-1092
        行的BackTitle 3次確認全部失敗，`status_time`從未被重設，帳號
        因此在下一輪tick被舊時鐘判定逾時，直接丟棄了這次真實完成的
        40-loop成果。

        **核對`handle_daily_get()`（1097-1125行）/`handle_daily_reward()`
        /`handle_mail_receive()`是否有同款結構**：三者與`handle_friend_
        click()`逐行比對，結構完全相同（開頭逾時檢查用`status_time`→
        呼叫對應函式→成功則3次有界`BackTitle`重試→僅重試成功才重設
        `status_time`並推進狀態）。**這代表同一款bug理論上也存在於這
        三個函式**，但`daily_get()`/`daily_reward()`/`mail_receive()`
        本身動作耗時遠低於`friend_click()`的40-loop（沒有同等級的長
        迴圈把預算耗掉大半），實際觸發機率遠低於`friend_click()`——
        依Contract明確排除範圍（`daily_get()`/`daily_reward()`/
        `mail_receive()`的FLOW邏輯不在本次修改範圍內），此處僅記錄
        觀察、不在本Contract修復，另記入`sikulix-maintain-method`
        供未來追蹤（見F10）。
      disposition: fix（`status_time`重設時機的bug是本次O2的核心修法依據，見F6/F8）
    - id: F2
      location: "evidence/o1-item2-item3-raw-data.md §1-§2（item2抽樣）"
      issue: >
        **確認Contract objective段落引用的「796秒，16:03:58→16:17:14」
        樣本是引用錯誤**：`16:17:14`其實是account2進入`daily_get`狀態
        後某次tick的時間戳（`PokeCard_2026-09-14_Log.txt:168-169`），
        真正的狀態轉換時間點是`16:15:02`（`:176-177`）；40-loop本身的
        真正完成時間點以`161435_account2FCDone.png`為準＝`16:14:35`。
        修正後數字：entry(16:03:58)→FCDone(16:14:35)＝**637秒**，不是
        796秒。

        依修正後的方法論（拆分同一帳號短時間內多次`account_ friend_
        click`進入，逐一核對Detail log`Clicked N of N`次數區分0迭代
        失敗跟真正40-loop），重新獨立掃描2026-09-13＋2026-09-14兩天
        （2026-09-11 log已不在本機，比照`pokecard-secondarytimeout-
        cross-account-margin`既有慣例不強行重建，沿用該Contract F3
        既有結論），共找到**9個真正單次40-loop樣本**（超過最低8個
        要求，每筆均以Detail log`Clicked N of N`行數＋對應FCDone檔案
        或緊接的下一狀態轉換時間戳交叉核對），完整表格見evidence檔案
        §2。entry→FCDone耗時分布：311秒（唯一一筆提前break，20/40次
        迭代）／605-639秒（其餘8筆，均40/40自然跑滿）。**中位數610秒
        （n=9）或613.5秒（僅採8筆有實體FCDone檔案對照者）**——真實
        單次呼叫耗時遠低於誤引用的796秒，且8/9筆都自然跑滿40次，證明
        「迭代次數經常遠低於40次才提前結束」這個假設不成立，**這個迴圈
        絕大多數時候就是會跑滿全部40次**，直接影響item5(a)方案的
        效益評估（見F6）。

        同時找到**9個0迭代導覽失敗樣本**（entry→失敗訊息19-105秒，
        evidence檔案§4逐筆列出log行號），確認Contract item2原本擔心
        的陷阱是真實存在的——若不拆分，這些樣本會跟真正的40-loop混在
        一起嚴重扭曲統計。
      disposition: fix（637秒才是修正後的真實數字，item7最終方案的效益評估以此為準，不再引用796秒）
    - id: F3
      location: "evidence/o1-item2-item3-raw-data.md §6-§7（item3佔比＋F5交叉核對）"
      issue: >
        loop-dominated（9筆真正40-loop樣本entry→FCDone總和）＝5247秒；
        navigation-retry-dominated（9筆0迭代失敗樣本entry→失敗訊息
        總和）＝561秒；兩天合計歸因於`friend_click()`的主迴圈佔用總
        時間＝5808秒。**loop-dominated佔90.3%，navigation-retry-
        dominated佔9.7%**（約9.35:1）。導覽重試成本真實存在但非主因，
        且呈集中爆發型分布（2026-09-13 15:15-15:20一個4.65分鐘窗口
        就佔了整個2天導覽重試總量的一半）。

        交叉核對`pokecard-friendclick-completion-timing`Evidence F5
        原文（該Contract:115-130行）：F5討論的正是同一個15:14-15:20
        時間窗，結論「account2真正卡住的主因是多次30秒等不到→整輪
        重來累積耗掉的時間，不是單次sec值大小」跟本次獨立重新拆解
        的結果**實質吻合**（本次樣本B/C/E共279秒，佔F5同一窗口的
        主要成本）。但F5原文把`15:18:41`（本次歸屬account1樣本D）
        跟`15:20:25`（本次歸屬account1下一輪成功進入，非account2
        事件）都籠統歸在「account2案例」的時間戳清單下——**F5的
        逐筆帳號歸屬有誤，但其整體定性結論不受影響**，記錄於此供
        未來查閱F5時知悉這個侷限，不回頭修改F5本身（該Contract已
        結案，disposition另記，不在本次修改範圍）。
      disposition: N/A（audit-only確認，佐證item5(d)監控方向的必要性與F5既有結論的可信度）
    - id: F4
      location: "_open_others_collection_and_process()（756-758行）hover+wheel(WHEEL_DOWN,5)+wait(5)"
      issue: >
        逐行核對確認：這段捲動初始化只在函式**最開頭**執行一次（不在
        40次迴圈內部），且`wheel(WHEEL_DOWN,5)`是**相對捲動**（從目前
        畫面位置往下捲5格），不是「先歸零到最上方再捲到固定位置」的
        絕對捲動。**若方案(a)（調降迭代上限＋可續傳設計）要讓同一個
        函式被重新呼叫以「接續處理」，這段初始化區塊會被重新執行一次
        ──從上一次呼叫捲動到的位置再往下捲5格，不是真的回到同一個
        畫面**，可能捲過上次還沒處理完的剩餘項目、使其在後續的
        `click_all`掃描中完全不可見。確認這是真實、可由程式碼直接
        論證的風險，不是臆測，方案(a)若要採用必須先解決（例如捲動
        歸零後再捲到固定位置、或另外追蹤/還原捲動位置）。
      disposition: fix-if-adopted（本次item7最終不採用方案(a)，此風險維持未解決狀態記錄，見F6/F9）
    - id: F5
      location: "跨呼叫佇列狀態判定風險（item4b，引用pokecard-friendclick-completion-timing Evidence F3）"
      issue: >
        核對確認F3（該Contract:85-95行）描述的機制在現行HEAD `e13f390`
        依然成立：任何一次重新呼叫，第一次迭代找不到拖拉目標時
        `dragged_count`必為初始值0，結構上只會走`return False`路徑。
        若方案(a)讓迴圈在還有剩餘佇列時提早跳出（不觸發FCDone也不
        推進狀態），下一次呼叫的第一次迭代同樣可能找不到目標——現行
        畫面驅動設計（`region.exists`檢查當下畫面，不是內部計數器）
        本身**無法**區分「上次主動中斷、這次還有剩」跟「上次其實已經
        處理完、這次找不到東西純粹因為真的空了」，這兩種情況第一次
        迭代都可能看到同樣的「找不到目標」，若沒有額外跨呼叫持久化
        狀態，無法安全實作「撞到上限就跳出、下次接續」這個設計，會
        重新製造F3已經證實過的同一種「佇列驅動一次性設計、成功機會
        只有一次」風險，只是換了個介面重演。確認方案(a)若要採用，
        必須新增跨呼叫持久化狀態（例如`acc`裡記錄「這次是主動中斷
        還是真正處理完」），現有設計不足以安全支援。
      disposition: fix-if-adopted（本次item7最終不採用方案(a)，此風險維持未解決狀態記錄，見F6/F9）
    - id: F6
      location: "item5：修法方向評估（(a)(b)(c)(d)四個既定選項＋F1發現後新增的選項(e)）"
      issue: >
        依F1-F5的稽核結果逐一評估：

        **(a) 調降40次迭代上限＋可續傳設計**：F2證實8/9真正呼叫樣本
        都自然跑滿40/40次，只有1筆提前break（20/40）——代表調降上限
        會讓「接續處理」從稀有邊界情況變成**常態**，F4（捲動位置語意
        風險）與F5（跨呼叫佇列狀態判定風險）都必須被穩固解決，不能
        只是理論上分析過。兩個風險都需要新增程式碼機制（捲動歸零/
        位置追蹤＋跨呼叫持久化狀態）才能安全採用，複雜度與正確性
        風險都偏高，且F3顯示loop-dominated才是90.3%主因，調降上限
        對nav-retry那9.7%完全沒有幫助——**效益（縮短單次佔用時間）
        跟風險（兩個未解決的正確性風險，且會變成常態觸發）不成比例**。
        評估為：**不採用（本次deferred，非否決，見F9）**。

        **(b) friend_click()跨帳號讀取對方狀態、逼近臨界值提早跳出**：
        `accounts`本身已是模組層級全域dict（`PokeCard.py:59`附近），
        `handle_battle_self_ready()`已有零簽章改動直接讀取對方帳號
        狀態的先例，技術上friend_click()可以用同樣方式讀到對方
        `status_time`。但提早跳出後仍然要面對F5指出的同一個佇列狀態
        判定問題（提早跳出的40-loop若被視為成功，會有F1指出的「無法
        區分真清空跟撞上限」問題；若被視為失敗，下次重呼叫仍是佇列
        驅動一次性設計的同一個風險）——**(b)本質上是(a)的一個變體，
        沒有迴避F4/F5的風險，只是觸發條件從固定次數改成動態偵測**。
        評估為：**不採用（跟(a)同樣的理由）**。

        **(c) 提高SECONDARY_TIMEOUT**：F2確認真實單次40-loop耗時中位數
        610秒、最大639秒（n=9，2天樣本），現行780秒預算下，若對方
        帳號在阻塞開始前已經累積157秒左右的自身耗時（真實案例：
        account2於2026-09-14 `16:15:02`進入`daily_get`，account1
        `16:17:39-16:28:19`的完整40-loop阻塞主迴圈約640秒，account2
        累計耗時821秒，超出780秒預算41秒，於`16:28:43`逾時退出——
        此案例`sikulix-maintain-method`已記錄為第3個真實案例），跟
        F2量測到的真實耗時分布完全吻合。**把SECONDARY_TIMEOUT從780秒
        提高到840秒**：距`BackTitle()`900秒escalation門檻的安全邊際
        從既有慣例120秒縮小到60秒——這是一個真實、需要明確揭露的
        取捨，不是「反正還沒到900就好」的隨口帶過。840秒可以涵蓋
        F2量測到的639秒最大真實耗時＋201秒緩衝，也足以涵蓋上述真實
        案例的821秒（840>821，這個具體案例會被涵蓋）。但**不保證
        涵蓋所有理論最壞組合**（例如對方帳號阻塞前已有大量自身累積
        耗時＋這次剛好是接近639秒上限的完整40-loop＋還疊加一段導覽
        重試爆發窗口，理論上仍可能超過840秒）——評估為：**採用，
        但item10需誠實揭露這個縮小的邊際跟殘留風險，不宣稱徹底消除**。

        **(d) 維持不動，只補強監控**：F1發現的`status_time`重設bug
        本身是更清楚、更該優先修的問題，純粹監控不會修正這個真實
        會丟棄已完成工作的bug。評估為：**部分採用**——在(e)之外，
        額外新增一則log訊息，當單次`friend_click()`呼叫本身耗時超過
        某個門檻（例如500秒，落在F2量測到的真實分布中段偏高處）時
        主動標記，讓未來稽核不需要再靠人工重建Detail log時間軸。

        **(e) 修正F1發現的`status_time`重設bug（本次稽核新增選項，
        不在Contract原始item5的(a)-(d)清單內，依F1的real-case證據
        判斷屬於必須處理的獨立發現）**：`friend_click()`本體`return
        True`後，不論後續3次`BackTitle`確認是否成功，都應該讓下一輪
        tick的`FRIEND_CLICK_TIMEOUT`判定使用一個反映「40-loop本身
        剛剛成功過」的新起點，而不是沿用40-loop開始前、甚至更早
        （帳號第一次進入這個狀態時）的舊`status_time`。這是純粹的
        記帳正確性修復，不改變40-loop本身邏輯、不改變捲動行為、不
        引入F4/F5指出的任何風險，屬於低風險、高信心度修復。評估為：
        **採用，且優先度高於(c)**（(e)修的是「已完成工作被錯誤丟棄」
        這個更嚴重的失敗模式，(c)修的是「阻塞導致對方逾時」這個既有
        已知的殘留風險）。
      disposition: fix（採用(e)+(c)+(d)監控補強，(a)/(b)deferred）
    - id: F7
      location: "item6：既有不變量核對"
      issue: >
        核對`BackTitle()`301-353行：15分鐘（900秒）escalation門檻
        （312行`timeout = 15 * 60`）沿用`acc["status_time"]`同一個
        欄位，未變動。`SECONDARY_TIMEOUT`780→840秒後，距900秒門檻
        剩60秒（F6已揭露）。`FRIEND_CLICK_TIMEOUT`維持780秒不動（F1
        的bug是「起算點」問題，不是「數值」問題，(e)修法解決起算點，
        不需要調整這個常數本身）——兩者不再刻意相等，115/121行的
        既有註解「780秒與下方FRIEND_CLICK_TIMEOUT刻意同值但獨立
        定義，勿合併」需要一併更新，避免未來閱讀者誤以為兩者仍應
        保持相等。`pokecard-friendclick-page-flow`的`check: lambda:
        False`設計（787行附近）未被本次任何修法觸碰。`daily_reward`
        誤鎖防範機制（`CheckDailyFinish`的lock/release，跟本次修改
        範圍`friend_click`/`handle_friend_click`完全無交集）未被觸碰。
        確認本次選定的修法（F6：(e)+(c)+(d)）沒有違反任何既有不變量，
        只需要同步更新前述常數註解本身的文字。
      disposition: N/A（audit-only確認，(e)+(c)實作時需同步更新115/121行常數註解，見O2）
    - id: F8
      location: "item7：最終選定方案"
      issue: >
        依F6綜合評估，最終選定**(e)+(c)+(d)組合**：
        1. `handle_friend_click()`：`friend_click()`回傳True後，不論
           後續BackTitle 3次確認成功與否，都重設`acc["status_time"]`
           （在呼叫`friend_click()`成功後、進入BackTitle重試迴圈前
           重設一次），確保下一輪`FRIEND_CLICK_TIMEOUT`判定使用反映
           「40-loop剛成功過」的新起點，不會被40-loop開始前累積的
           舊耗時牽連。
        2. `SECONDARY_TIMEOUT`：780秒→840秒，115行常數註解更新反映
           新數值與跟`FRIEND_CLICK_TIMEOUT`不再刻意相等的事實。
        3. 新增監控：`_open_others_collection_and_process()`裡，若
           進入40次迴圈時的起始時間到`FCDone`截圖當下已經超過500秒，
           在既有`CapturePic(FCDone)`附近追加一則`common.write_log`，
           標記這次呼叫耗時偏長（不影響任何既有邏輯或截圖行為，純
           增量式log訊息）。
        明確排除：不採用方案(a)/(b)（F6已說明理由）；不修改40-loop
        內部邏輯、捲動邏輯、迭代上限；不修改`daily_get()`/`daily_
        reward()`/`mail_receive()`的FLOW邏輯（Contract明確排除範圍，
        F1發現的同款bug風險另記F10）。
      disposition: fix（O2依此設計實作）
    - id: F9
      location: "item8：diff層級設計（含F4/F5風險的處置說明）"
      issue: >
        由於最終選定方案完全不涉及`friend_click()`內部40-loop邏輯或
        `_open_others_collection_and_process()`的捲動初始化區塊，
        F4（捲動位置語意風險）與F5（跨呼叫佇列狀態判定風險）**兩者
        都維持在「已識別、未解決」狀態，不隨本次修法一併處理**——
        這不是遺漏，是item7明確選擇不採用需要面對這兩個風險的方案
        (a)/(b)的直接結果。若未來重新評估要採用(a)/(b)，F4/F5的具體
        內容（含程式碼行號、真實案例佐證）已完整記錄於本Contract，
        屆時需要先解決這兩個風險才能安全採用，不能略過。
      disposition: N/A（audit-only說明，diff本身見O2 Evidence）
    - id: F10
      location: "item9：sikulix-maintain-method更新需求"
      issue: >
        需要更新的內容：(1)「跨帳號長呼叫佔用單執行緒主迴圈」觀察
        區，記錄本次選定(e)+(c)+(d)、deferred(a)/(b)的理由與F2/F3
        的真實數據依據；(2) 新增F1發現的「成功後單次確認閘」bug的
        **第3個確認案例**（friend_click/daily_get之後，這是同一個
        Pattern 1在`FRIEND_CLICK_TIMEOUT`起算點層級的新變體——不是
        BackTitle確認閘本身失效，是確認閘失效後`status_time`沒有
        反映「40-loop本體已經成功過」這件事，導致下一輪被舊時鐘
        誤殺）；(3) 記錄`daily_get()`/`daily_reward()`/`mail_
        receive()`可能有同款`status_time`重設bug的觀察（F1已發現，
        本次不修，待未來有實際案例或排入待辦時再處理，比照診斷
        收斂紀律先記錄不擴大範圍）。
      disposition: fix（O2實作時一併更新`sikulix-maintain-method/agent/PROJECT.md`）
    - id: F11
      location: "item10：誠實評估對總目標的實際幫助"
      issue: >
        本次修法（(e)+(c)+(d)）**不保證**「兩個帳號都確認收取成功」
        從此每次達成——(e)解決的是「已完成工作被誤丟棄」這個真實bug
        （高信心度會減少不必要的STATUS_EXIT次數），(c)把SECONDARY_
        TIMEOUT的安全邊際從157秒左右的真實案例缺口縮小到理論上足夠
        涵蓋F2最大樣本639秒＋201秒緩衝，但F6已明確揭露**不保證涵蓋
        所有理論最壞組合**（大量自身累積耗時＋接近639秒上限的完整
        40-loop＋導覽重試爆發窗口三者疊加，理論上仍可能超過840秒）。
        F3顯示的9.7%導覽重試佔比，本次(d)只做監控沒有實際修復，
        殘留缺口誠實揭露：若未來資料顯示導覽重試爆發窗口（F3提到的
        15:15-15:20那種4.65分鐘集中爆發）本身也構成顯著飢餓來源，
        目前的處置沒有涵蓋這一塊。**這是「緩解，不是消除」的又一個
        實例**，跟`sikulix-maintain-method`既有對這整個觀察的定性
        一致，不誇大本次修法的效果。
      disposition: N/A（audit-only誠實揭露，供item9更新sikulix-maintain-method時引用）
- outcome: O2
  status: GREEN
  covers: "依O1 F8選定的(e)+(c)+(d)組合：handle_friend_click()status_time提前重設、SECONDARY_TIMEOUT 780→840秒、40-loop長耗時監控log"
  fixes:
    - item: "handle_friend_click()：friend_click()回傳True後立即重設status_time（BackTitle 3次確認之前）；SECONDARY_TIMEOUT常數780→840秒＋更新相關註解；_open_others_collection_and_process()新增40-loop耗時監控log（>500秒時write_log，純增量不影響既有邏輯）"
      commit: "84489fdd23866db2cebee0bfcbbd4d8f6e3e1fe3"
      pushed: >
        origin（github.com:<GITHUB-ACCOUNT>/game-automation.git）+ nas
        （<NAS-WORK-SHARE>/claude-game-automation.git），`git ls-remote
        origin main`／`git ls-remote nas main`均核對＝本地`git rev-parse
        HEAD`（`84489fd`...），推送成功確認。
      what: >
        `SECONDARY_TIMEOUT`：`13*60`→`14*60`（780→840秒），115-121行相關
        註解同步更新（不再宣稱與`FRIEND_CLICK_TIMEOUT`刻意相等，改標註
        本次Contract名稱＋840秒的邊際論證出處）。`_open_others_
        collection_and_process()`：40次迴圈前新增`loop_start_time =
        time.time()`，迴圈結束後（`common.CapturePic(FCDone)`之前）新增
        `if time.time() - loop_start_time > 500: common.write_log(...)`
        純增量監控，不改變任何既有分支/回傳值。`handle_friend_click()`：
        `friend_click(account_name, acc)`回傳True後、BackTitle 3次確認
        迴圈開始前，新增`acc["status_time"] = time.time()`一行——F1指出
        的bug修法，原本1105行既有的`if backtitle_ok: acc["status_time"]
        = time.time()`維持不動（成功時會再重設一次，屬冗餘但無害，不
        影響邏輯）。`friend_click()`本體（40-loop邏輯、3種退出路徑、
        捲動初始化）、`FRIEND_CLICK_TIMEOUT`數值、`daily_get()`/`daily_
        reward()`/`mail_receive()`FLOW邏輯**完全未觸碰**，符合O1 F6/F9
        明確排除範圍。
      note: >
        工作樹既有長期未commit WIP（`pool_target`/`pool_team_check`/
        `pool_team_select`重新賦值、`self_pvp_win`旗標互換、`BackTitle()`
        彈窗檢查重排＋新圖`1789178531343.png`、`daily_reward()`
        `1780563265646.png`包裝、檔尾`RunPool(...)`呼叫切換）跟本次
        修復無關，多份既有Contract Evidence已記載。採用本session一貫的
        git隔離手法：`git show HEAD:<path>`取乾淨base→在scratchpad對
        base做跟修法一致的3處編輯→`diff -u`核對只含意圖中的3個hunk
        （16行新增、4行刪除，對應常數＋註解、迴圈監控log、status_time
        重設）→`git hash-object -w`+`git read-tree HEAD`+`git update-
        index --cacheinfo`直接產生只含本次修復的commit，完全不寫工作區
        檔案→`git diff --cached --stat`核對staged內容只有此檔案的預期
        行數變化。commit完成後，對實際工作區檔案套用完全相同的3處編輯
        （逐一以`Grep`核對插入點文字跟committed版本逐字相同後才Edit），
        `git diff HEAD -- <path>`核對工作區與新commit的唯一差異只剩
        上述已知、未變動的WIP（6處，逐一核對跟先前Contract記載的清單
        一致，無新增/消失項目），確認部署的工作區檔案跟commit內容（扣掉
        WIP）逐字一致。
  independent_review: 待QA subagent（aeec5b9809c283bb9）執行後審核回填
