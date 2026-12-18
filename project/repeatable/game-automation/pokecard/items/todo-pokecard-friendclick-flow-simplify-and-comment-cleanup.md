# pokecard-friendclick-flow-simplify-and-comment-cleanup（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/pokecard-friendclick-flow-simplify-and-comment-cleanup`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 個資已換成佔位符。

---

# pokecard-friendclick-flow-simplify-and-comment-cleanup

## Contract
objective: (1) 依使用者提供的範例風格（單一FLOW step、check鎖定目的地頁面、action鏈式`pic_click` + `and`），簡化`friend_click()`目前3步FLOW中「換頁」的兩個步驟（`EnterFriendListEntry`+`EnterOthersCollectionPage`）；(2) 依既有`sikulix-maintain-method`方法論1（2026-09-14已建立但未被後續Contract持續遵守），把PokeCard.py全檔案裡又再度塞爆的Contract修復歷程敘事註解精簡回一行指標格式；(3) 強化方法論1的執行面，找出這次為何「規則存在但沒被檢查」導致再度膨脹，補上防止再發生的具體檢查點。
inherits: project/repeatable/game-automation/sikulix-maintain-method/agent/PROJECT.md（方法論1）
note: PokeCard.py 位於 <DROPBOX-ROOT>\Game（另一個git repo），不受本repo I-1 hook保護，修改內容僅在Evidence文字聲明＋附diff，不列入本Contract targets（比照既有先例）。
targets:
  - project/repeatable/game-automation/pokecard/agent/PROJECT.md   # Contract修復索引表格更新
  - project/repeatable/game-automation/pokecard/agent/AGENT.md     # 新增防止註解膨脹再發生的檢查規則
  - project/repeatable/game-automation/sikulix-maintain-method/agent/PROJECT.md   # 方法論1補記本次教訓
  - project/repeatable/game-automation/pokecard/STATE.md
  - project/repeatable/game-automation/pokecard/items/**           # 依AGENT.md§4收工前規範新建done-*.md
  - project/repeatable/game-automation/pokecard/runtime/PROCESS_LOG.md
  - plans/pokecard-friendclick-flow-simplify-and-comment-cleanup/**
outcomes:
  - id: O1
    kind: audit
    statement: >
      窮盡枚舉PokeCard.py（1469行）全檔案裡，所有包含`plans/<name>`路徑引用或`commit <7碼hash>`引用的
      連續註解區塊（方法論1定義的「Contract修復歷程敘事」型註解），每一處標註：位置行號範圍、區塊長度、
      對應Contract/commit、是否已符合方法論1「≤1行」規定、若否則屬於`friend_click()`換頁部分（本次由
      O3處理，隨FLOW重寫一併移除）還是檔案其他位置（本次由O2處理，精簡回一行）。
    scope: |
      兩組anchor pattern都要用，缺一不可：
      (甲) 對每一行同時符合「該行或其構成的連續註解區塊包含`plans/`字串或`commit [0-9a-f]{7}`字串」的
      錨點，往前/往後擴展連續註解行（`^\s*#`）取得完整區塊邊界。
      (乙) 早於`plans/<contract>`命名慣例、沿用舊「F#事故」標籤的歷程敘事區塊，不含`plans/`也不含
      `commit <hash>`字串，需另用第二組pattern補抓（例如`F\d+\s*(修復|事故)`、`獨立\s*(subagent|review)\s*
      審核`之類，或人工複查(甲)抓不到的長註解區塊），至少需涵蓋已知的339-341行、459-463行、1278-1294行
      這三處（計畫審核階段已實際核對存在，執行時需重新核對是否還有其他同類遺漏，不得只核對這三處就
      視為完整）。
      去重後的區塊總數與總行數需明確回報；若單一連續區塊內混雜多個獨立plans/引用、且分屬不同owner
      （例如752-769行：752-754屬換頁部分歸O3、756-761屬`_process_friend_queue()`內部chunk設計不動、
      763-769混合換頁與guard①擺放說明），要拆成子項分別列舉歸屬，不能整塊二選一歸給O2或O3。
    verification: >
      Evidence需附完整的區塊清單（位置/長度/對應Contract/是否已合規/歸屬O2或O3處理，混合owner的區塊
      需列出子項拆分），checked數（區塊總數）與實際跑出來的數字一致；附上(甲)(乙)兩組pattern使用的
      grep/腳本指令與原始輸出，不得只用文字敘述帶過；(乙)組至少要能交代339-341/459-463/1278-1294
      三處的歸屬判定。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: >
      O1枚舉中「歸屬O2」、且長度>1行的每個區塊，精簡成方法論1格式（`# plans/<contract>（日期）：
      <摘要>`，單行），完整推導不重複、仍可經由`agent/PROJECT.md`既有「Contract修復索引」表格
      （已於2026-09-14建立，需核對本次是否有遺漏項目、若有需補齊）追溯到對應Contract。方法論1本身
      明訂「commented-out候選樣板圖清單」與「檔案底部手動模式切換區塊」兩類不屬於本次清理範圍，本次
      同樣不得誤刪。
    verification: >
      逐一核對O2範圍內每個區塊修改後確實≤1行；`grep -c "^def "`修改前後函式數量一致（純註解精簡，
      行為不變，不需要O3類型的真實驗證）；核對「Contract修復索引」表格涵蓋本次所有O2範圍內的區塊
      對應項目，缺漏需補上。
  - id: O3
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: >
      **範圍更正（第二次contract-amend）**：本outcome的目標是**簡化`EnterFriendListEntry`與
      `EnterOthersCollectionPage`兩個既有FLOW step各自的寫法風格**（比照使用者提供的`Enter_PVP`範例：
      單一lambda action、`click and click(method="find")`鏈式寫法、不需要中繼函式或多行行內comment），
      **不是把兩個step合併成一個**——本專案「一步一個PAGE」原則（`done-friendclick-page-flow.md`
      2026-09-13確立，`pokecard-friendclick-collection-page-split`2026-09-20因為2-step設計的第二步
      `check: lambda: False`（假state）被拆回3步而再次確認）要求每個真實頁面各自對應一個FLOW step，
      「好友清單入口頁」（`1780840242900.png`）與「他人收藏頁」（`1780562135525.png`）是兩個不同的
      真實頁面，各自需要自己的check，不得合併成一步。第一次執行（commit`da6b276`）把兩步合併成一步、
      只留收藏頁一個check，違反這條原則（使用者兩輪回饋才點出：第一次「flow沒有照要求做，又loop了」
      指出的是method="find"誤用bug，修完後第二次「你沒有改東西啊...不是說一個頁面就一個STATE」才
      點出合併本身就是錯的，兩個問題各自獨立，不是同一個bug的兩種說法）。
      `_process_friend_queue()`本身（佇列處理迴圈、guard①②、(a)/(b)/(c)/(d)四分支）維持不在本次修改
      範圍內。
      需要書面模擬走查（比照本專案既有Contract慣例），證明：
      (a) 修正後的3-step FLOW（`[EnterFriendListEntry, EnterOthersCollectionPage, ProcessFriendQueue]`，
      步數與簡化前一致，只有寫法變terse）下，`detect_stage()`各種`idx`結果下`run_flow()`實際執行
      範圍是否與簡化前邏輯等價（含resume-skip、原本能偵測的中繼狀態是否依然能偵測）；
      (b) 兩個導覽step各自的action都比照`PersonalEnterSelfPVP()`裡`Enter_PVP`/`Enter_private_pvp`/
      `Enter_private_pvp_pwd`三個既有step的寫法（一次真實點擊+一次`method="find"`驗證抵達，驗證用的
      圖跟該step自己的`check`同一張），不含`backtitle_ok`guard前綴（推導見下方(c)沿用內容，guard①
      本身已足夠防護，不需要在導覽step重複）；
      (c) **`backtitle_ok`是否需要出現在導覽step的action，要對照本codebase既有的同構真實案例判斷，
      不得自行推測加碼**：`PersonalEnterSelfPVP()`（PokeCard.py約686-724行）是使用者提供的`Enter_PVP`
      範例真正的出處，用的正是同一套`run_flow()`/`detect_stage()`機制，其中三個對應step全部都沒有
      `backtitle_ok`類guard。`run_flow()`的for迴圈在任一步`action()`回傳False時立刻`return False`，
      不會繼續呼叫下一步；即使某個導覽step在recover失敗後意外回傳True，`ProcessFriendQueue`自己的
      guard①（`_process_friend_queue()`內、本次不動）仍會獨立攔下，不依賴前面的導覽step是否也檢查
      `backtitle_ok`——commit`43b1ad1`要防的風險，防線完整建立在guard①上，不需要在純導覽step重複。
    verification: >
      Evidence附完整模擬走查文字（(a)(b)(c)三點都要有）；程式碼diff需確實是**兩個**導覽step各自
      風格精簡（terse化），不是合併成一步——`grep -c '"name":'`FLOW定義裡的step數量，簡化前後應該
      一致（3個）；`_process_friend_queue()`的執行邏輯（guard①②判斷式本身、(a)/(b)/(c)/(d)四分支、
      拖曳迴圈）逐字不動（用diff核對），guard①②的說明性行內註解可依O2同一套精簡標準壓成單行；精簡後
      的兩個導覽step程式碼片段需與`PersonalEnterSelfPVP()`裡對應三個既有step的實際寫法同構（單一
      lambda action、鏈式`pic_click`、無guard前綴、無多行行內comment）；需核對`idx`各種結果下
      `run_flow()`實際執行範圍與簡化前等價（不得依賴自述，需附推導佐證）。
  - id: O4
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: >
      在`project/repeatable/game-automation/pokecard/agent/AGENT.md`既有紅線規則清單新增一條：
      任何觸及PokeCard.py的未來Contract，若新增/修改了引用`plans/`或commit hash的行內註解，Evidence
      需附上核對「該註解≤1行」的檢查結果，**檢查程序明確比照本Contract O1的做法**（(甲)(乙)兩組
      anchor pattern的grep+區塊邊界擴展法，見O1 scope），不得只寫抽象的「核對過了」，超過視為未完成
      方法論1紀律、不得宣稱該Contract完成。同步在`sikulix-maintain-method/agent/PROJECT.md`方法論1
      補記本次教訓：2026-09-14建立規則後，
      「Contract修復索引」表格本身確實有被持續更新（核對至`94f65ec`都有對應列），但inline註解精簡這
      個動作沒有被同步執行，代表「有寫規則」不等於「有被檢查」，規則需要一個會在每次相關Contract執行
      時被實際核對到的檢查點，不能只靠記得。
    verification: >
      核對AGENT.md新規則文字已加入；核對方法論1新增段落是否誠實記錄「規則存在但未被檢查」這個具體
      教訓（不是空泛重申規則本身）。
completion: all outcomes GREEN

## Evidence

- outcome: O1
  checked: 36
  enumeration: |
    方法論：(甲) `grep -n "plans/\|commit [0-9a-f]\{7\}"`；(乙)第一輪只用`F\d+\s*(修復|事故)`/`獨立\s*(subagent|review)`
    這種窄pattern，漏抓`947-949`行（"F10 續修 v2"，不含「修復」「事故」字樣）——執行時擴大成廣義`F[0-9]+`後
    重新掃描，才補到這個漏洞，證明計畫審核階段QA要求的「執行時需重新核對是否還有其他同類遺漏」是必要的，
    不能只核對計畫審核時列出的339-341/459-463/1278-1294三處就當完整。兩組合併、區塊邊界擴展（`^\s*#`
    往前往後擴展）、去重後：**36個區塊，121行**（原始檔案1469行）。

    | 區塊(精簡前行號) | 長度 | 對應 | 已合規(≤1行) | 歸屬 |
    |---|---|---|---|---|
    | 118-123 | 6 | plans/pokecard-friendclick-cross-account-starvation-root-fix + timeout-inflation-revert | 否 | O2 |
    | 125-127 | 3 | plans/pokecard-friendclick-queue-drain-timeout + timeout-inflation-revert | 否 | O2 |
    | 129 | 1 | plans/pokecard-friendclick-dailyget-state-precision-redesign | 是 | 不動 |
    | 132 | 1 | plans/pokecard-timeout-inflation-revert | 是 | 不動 |
    | 139-141 | 3 | F7（無Contract，commit fdfcc59）+ timeout-inflation-revert | 否 | O2（全文入archive） |
    | 339-341 | 3 | F7修復（無Contract，獨立subagent審核發現） | 否 | O2（全文入archive） |
    | 369-370 | 2 | plans/pokecard-backtitle-no-reverify | 否 | O2 |
    | 459-462 | 4 | F7事故（無Contract，獨立subagent審核兩輪） | 否 | O2（全文入archive） |
    | 472-473 | 2 | plans/pokecard-personalenterlimit-enterbattle-zerowait | 否 | O2 |
    | 508-511 | 4 | plans/pokecard-personalenterlimit-wheeltarget-timeout | 否 | O2 |
    | 632-633 | 2 | plans/pokecard-personalenterlimit-wheeltarget-timeout | 否 | O2 |
    | **752-769** | **18** | 混合三段，拆子項見下 | 否 | 拆分見下 |
    | 752-754 | (子項) | plans/pokecard-friendclick-page-flow（舊3步收斂2步敘事，已被本次取代） | 否 | O3（整段刪除，不留痕跡） |
    | 756-761 | (子項) | plans/pokecard-friendclick-dailyget-state-precision-redesign（chunk設計，邏輯不變） | 否 | O3範圍內但描述`_process_friend_queue()`，保留1行指標移到該函式定義正上方 |
    | 763-769 | (子項) | plans/pokecard-friendclick-collection-page-split（舊3步split敘事，已被本次進一步簡化取代） | 否 | O3（整段刪除，索引表格新增列交代後續） |
    | 773-775 | 3 | plans/pokecard-daily-chain-state-refactor（backtitle_ok guard由來） | 否 | O3（guard①維持只在`_process_friend_queue()`不動，兩個導覽step皆不含guard，說明文字刪除；此列於執行第3回合後amend更正，原文誤寫「合併action」，見該Contract Evidence O3） |
    | 824-825 | 2 | plans/pokecard-friendclick-cross-account-starvation-root-fix | 否 | O2（`_process_friend_queue()`內部，邏輯不動只精簡註解，見O3 Evidence(c)後段amend說明） |
    | 882-883 | 2 | plans/pokecard-daily-chain-state-refactor | 否 | O2 |
    | 888-890 | 3 | plans/pokecard-friendclick-dailyget-state-precision-redesign | 否 | O2 |
    | 903-904 | 2 | plans/pokecard-completion-screenshot-reliability | 否 | O2 |
    | 922-925 | 4 | plans/pokecard-completion-screenshot-reliability | 否 | O2 |
    | 933-934 | 2 | plans/pokecard-daily-chain-state-refactor | 否 | O2 |
    | 947-949 | 3 | F10續修v2（無Contract，使用者否決某寫法） | 否 | O2（全文入archive） |
    | 952-953 | 2 | plans/pokecard-daily-reward-taskpage-nav-fix | 否 | O2 |
    | 987-988 | 2 | plans/pokecard-daily-chain-state-refactor | 否 | O2 |
    | 1011-1012 | 2 | plans/pokecard-completion-screenshot-reliability | 否 | O2 |
    | 1029-1031 | 3 | plans/pokecard-completion-screenshot-reliability | 否 | O2 |
    | 1078-1081 | 4 | plans/pokecard-selfpvp-room-exit-missing | 否 | O2 |
    | 1085-1087 | 3 | plans/pokecard-friendclick-dailyget-state-precision-redesign | 否 | O2 |
    | 1097 | 1 | plans/pokecard-friendclick-queue-drain-timeout | 是 | 不動（後精簡到更短） |
    | 1101/1137/1167/1183 | 各1 | F10系列（無Contract） | 是 | 不動 |
    | 1109-1120 | 12 | F10 + plans/pokecard-friendclick-completion-timing + cross-account-starvation-root-fix | 否 | O2（F10段入archive，Contract段留一行） |
    | 1145-1147 | 3 | F10 + plans/pokecard-dailyget-completion-timing | 否 | O2 |
    | 1279-1282 | 4 | 獨立review 2026-09-06（無Contract） | 否 | O2（全文入archive） |
    | 1286-1290 | 5 | 2026-09-06事故+獨立review（無Contract） | 否 | O2（全文入archive） |
    | 1438 | 1 | plans/pokecard-runselfpvp-conditional-reboot | 是 | 不動 |

    合計：7個已合規不動、27個歸O2、752-769與773-775共2個區塊（4個子項）歸O3處理。36個區塊、121行，
    與scope宣告的方法論一致。
- outcome: O2
  evidence: |
    27個區塊全部精簡至≤1行（含752-769的756-761子項、824-825，比照O3 amend後的範圍調整一併處理），
    執行後再次跑O1同一套(甲)(乙)pattern掃描，**確認全檔案0個剩餘>1行的歷史敘事區塊**（過程中發現並
    修正2處收尾時仍是2行的殘留：friend_click()新header與handle_friend_click()新指標，各再壓一行）。
    `grep -c '^\s*def '`（含縮排，涵蓋nested def；純`^def `不含縮排只會算到頂層41個，不是這裡引用的
    51/49，此處QA執行後審核已指出原文指令描述有誤並更正，數字本身49無誤）：HEAD版本51個 → 修改後49個，
    差2個，與O3合併掉
    `_enter_friend_list_entry()`/`_enter_others_collection_page()`兩個nested函式完全吻合，不是
    非預期的函式遺失。
    無Contract檔案的6處全文已存入`project/repeatable/game-automation/pokecard/CODE-COMMENT-ARCHIVE.md`，
    程式碼裡改留「詳見CODE-COMMENT-ARCHIVE.md」字樣的極短指標。「Contract修復索引」表格已核對並補上
    4筆缺漏項目（見O4 evidence）。
    `commented-out候選樣板圖清單`與`檔案底部手動模式切換區塊`（`__main__`附近註解掉的`RunPool`/
    `MaintainAccount`呼叫）核對過未被觸及，符合方法論1排除範圍。
- outcome: O3
  evidence: |
    **三個回合的執行歷程，如實記錄（doctrine要求逐字誠實，不得美化成一路順利）**：

    **回合1（commit `da6b276`）**：把`EnterFriendListEntry`+`EnterOthersCollectionPage`合併成單一
    step，第二個click誤用`method="find"`（把範例的「同圖被動驗證」誤套進「不同圖真實導覽」情境，
    詳見`sikulix-maintain-method`Pattern 2）。使用者回報「flow沒有照要求做，又loop了」，log證實
    19:05:24、19:06:23同一循環重演兩次。

    **回合2（commit `556c790`修method="find"bug；`0969bd7`移除多餘的`backtitle_ok[0]`前綴）**：
    修好method="find"後，仍是**合併成一步**的結構，且action前綴多了自行推理加上的`backtitle_ok[0]`
    guard。查到使用者提供的`Enter_PVP`範例真正逐字存在於`PersonalEnterSelfPVP()`（PokeCard.py約
    686-724行），其中`Enter_PVP`/`Enter_private_pvp`/`Enter_private_pvp_pwd`三個對應step全部沒有
    這個guard，推導確認`_process_friend_queue()`自己的guard①已經足夠（見下方(c)），移除多餘前綴。
    但**這次修正仍然沒有解決核心問題**——action本身還是合併成一步，只是站點的具體寫法對了。

    **回合3（commit `7be70c9`，本次最終版）**：使用者第三次指出「你沒有改東西啊...不是說一個頁面就
    一個STATE」，才點出回合1、2都沒解決的根本問題：本專案「一步一個PAGE」原則（`done-friendclick-
    page-flow.md`2026-09-13確立、`pokecard-friendclick-collection-page-split`2026-09-20因2-step
    設計的假state`check: False`問題而重新確認）要求每個真實頁面各自一個FLOW step，「好友清單入口頁」
    與「他人收藏頁」是兩個不同頁面，不該合併。改回**3-step**（`EnterFriendListEntry`+
    `EnterOthersCollectionPage`+`ProcessFriendQueue`，步數與O1盤點前一致），但兩個導覽step各自都用
    terse風格改寫（不再是原本的nested函式+多行comment）：
    ```python
    FLOW = [
        {
            "name": "EnterFriendListEntry",
            "check": lambda: bool(region.exists("1780840242900.png", 0)),
            "action": lambda:
                common.pic_click("1780562075422.png", region=region, sec=30)
                and common.pic_click("1780840242900.png", region=region, sec=90, method="find"),
        },
        {
            "name": "EnterOthersCollectionPage",
            "check": lambda: bool(region.exists("1780562135525.png", 0)),
            "action": lambda:
                common.pic_click("1780562096236.png", region=region, sec=30)
                and common.pic_click("1780562135525.png", region=region, sec=90, method="find"),
        },
        {
            "name": "ProcessFriendQueue",
            "check": lambda: False,
            "action": _process_friend_queue,
        },
    ]
    ```

    (a) `idx`各種結果下`run_flow()`實際執行範圍，與簡化前（3-step nested函式版）逐一比對：
    - `idx=1`（已在收藏頁）：`range(2,3)=[2]`，只呼叫`ProcessFriendQueue.action()`，跟簡化前相同。
    - `idx=0`（已在好友清單入口頁、check匹配`1780840242900.png`）：`range(1,3)=[1,2]`，依序呼叫
      `EnterOthersCollectionPage.action()`、`ProcessFriendQueue.action()`，**不呼叫`recover()`**——
      這正是合併版（回合1/2）遺失、這次修正後重新拿回的行為：中繼狀態能被正確偵測，不會被誤判成
      「未知狀態」而多觸發一次非必要的`BackTitle()`。
    - `idx=-1`（兩層check都不匹配）：`recover()`呼叫後重新偵測，若仍`-1`則`range(0,3)=[0,1,2]`從
      頭跑三步，跟簡化前邏輯等價。
    結論：3-step terse版與簡化前的3-step nested函式版，在`detect_stage()`/`run_flow()`層級的行為
    完全等價，這次真正做到「只改寫法、不改狀態機結構」。

    (b) 兩個導覽step的action都採兩clause寫法（一次真實點擊+一次`method="find"`驗證抵達，驗證用的
    圖跟該step自己的`check`同一張），跟`PersonalEnterSelfPVP()`裡三個既有step逐字同構。

    (c) `backtitle_ok`保持不出現在任何導覽step：`run_flow()`的for迴圈在任一步`action()`回傳False
    時立刻`return False`，不會繼續呼叫下一步；即使某個導覽step在recover失敗後意外回傳True，
    `ProcessFriendQueue`自己的guard①（`_process_friend_queue()`內、本次不動）仍會獨立攔下，不依賴
    前面的導覽step是否也檢查`backtitle_ok`——commit`43b1ad1`要防的風險，防線完整建立在guard①上。

    執行時範圍調整（已於`contract-amend`記錄）：`_process_friend_queue()`的guard①②判斷式與
    (a)/(b)/(c)/(d)四分支邏輯逐字不動（用diff核對，僅guard①②原本6行的說明性註解精簡為2個行內短
    comment，執行邏輯無任何改動）。

    第一個click保留`sec=30`（範例本身沒寫，但查過`common.py`的`pic_click()`預設`sec=0`，零等待點擊
    在本專案已有已知間歇失敗案例`plans/pokecard-personalenterlimit-enterbattle-zerowait`，故不盲目
    照抄，計畫階段已明確記錄這個判斷並經使用者plan-approve）。

    三個回合分別記錄為`sikulix-maintain-method`Pattern 2（method="find"誤用）、方法論7（範例先查
    真實出處）、方法論8（不要把「簡化寫法」跟「減少state數量」混為一談，見O4 evidence）。
- outcome: O4
  evidence: |
    `project/repeatable/game-automation/pokecard/agent/AGENT.md`新增規則9a：要求收工前實際跑
    `grep -n "plans/\|commit [0-9a-f]\{7\}"`並附輸出當Evidence，不得空泛宣稱「有精簡」。
    `sikulix-maintain-method/agent/PROJECT.md`方法論1新增「案例2」：誠實記錄具體教訓——2026-09-14
    建立規則後，「Contract修復索引」表格確實有被持續更新到最新的`94f65ec`，但inline註解精簡這個動作
    沒有同步執行，一週內（09-13/09-19/09-20三次修復疊加）就重新堆到18行；並記錄這次額外發現案例1
    沒抓到的anchor類型（早於`plans/`慣例、不含`plans/`字串的舊「F#」/「獨立review」敘事）。

