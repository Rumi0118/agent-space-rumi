# pokecard-friendclick-queue-drain-live-evidence-refresh（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/pokecard-friendclick-queue-drain-live-evidence-refresh`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 個資已換成佔位符。

---

# pokecard-friendclick-queue-drain-live-evidence-refresh

## Contract
objective: 用今晚（2026-09-21 21:44-22:00）FLOW結構bug修復後的新log資料，重新量化`friend_click()`佇列780秒
  內不清空這個既有待查問題（`todo-friendclick-stuck-on-correct-page.md`）的候選解釋權重，更新該todo檔案的
  現場查證清單使其反映最新證據；不在缺乏現場即時查證（真人操作或另一次即時偵察）的情況下對PokeCard.py
  做任何臆測性程式碼修改——今天稍早同一支函式已經歷三輪自行引入又修復的regression（見
  `plans/pokecard-friendclick-flow-simplify-and-comment-cleanup`），本次刻意採最保守範圍，不再觸碰
  `_process_friend_queue()`或任何FLOW程式碼。
inherits: project/repeatable/game-automation/pokecard/items/todo-friendclick-stuck-on-correct-page.md
note: 本Contract不修改PokeCard.py（另一個git repo，folder-mode），純粹是log量化分析+todo文件更新。
targets:
  - project/repeatable/game-automation/pokecard/items/todo-friendclick-stuck-on-correct-page.md
  - project/repeatable/game-automation/pokecard/STATE.md
  - project/repeatable/game-automation/pokecard/items/**   # 依AGENT.md§4，若本次判定為已完成需新建done-*.md
  - project/repeatable/game-automation/pokecard/runtime/PROCESS_LOG.md
  - plans/pokecard-friendclick-queue-drain-live-evidence-refresh/**
outcomes:
  - id: O1
    kind: audit
    statement: >
      窮盡量化今晚21:41-22:00窗口裡，account1（21:44:58進入→22:00:51逾時）與account2
      （21:47:48進入→22:00:54逾時）兩次完整friend_click()嘗試的「Clicked N of N」數列與總和，並與
      2026-09-20較早觀察到的「恆定2 of 2、40次循環從未變化」模式做量化比較，重新評估
      `todo-friendclick-stuck-on-correct-page.md`現有F2（冪等捲動與收藏牆機制不匹配）／F5(i)（大但
      有限）／F5(iii)（本質無限持續有新內容）三個候選解釋，在這批新證據下的相對可能性是否需要調整
      權重敘述（不要求排除任一假設，只要求誠實反映新證據對權重的影響，仍然只有現場查證能真正定案）。
    scope: |
      三個檢查點：
      (1) **帳號歸屬判斷方法（前置，其他兩點依賴這個）**：account1窗口（21:44:58-22:00:51）與
          account2窗口（21:47:48-22:00:54）重疊約13分鐘，`[pic_click][click_all]`這行log**不含帳號
          標記**（已於計畫審核階段用`grep -c`核對過：全檔案1176行含"account"字樣，click_all那些行
          0行含"account"）。PokeCard是單執行緒round-robin，同一時刻只有一個帳號的`_process_friend_
          queue()`在跑，click_all行不會跨帳號交錯——正確歸屬方法：以每個chunk邊界的account-tagged
          行（`run ProcessFriendQueue`前後緊鄰的`account{1,2} friend_click`／`Status: friend_click`
          等write_log行，這些**有**帳號標記）當分段錨點，把落在兩個相鄰chunk邊界之間的click_all行
          歸給該邊界所屬的帳號，不能用「account1進入時間戳到account1逾時時間戳」這種粗略時間範圍
          grep（那樣會把中間交錯的account2 chunk一併算進去）。若某段log的歸屬因為時間戳解析度不足
          （例如同一秒內兩帳號都有事件）無法可靠判斷，需要在Evidence明確記錄這個侷限，不能假裝分得
          清楚。
      (2) 用(1)的方法，精確擷取account1、account2各自完整嘗試窗口內每一個`Clicked N of N`的N值數列
          與總和（`fc_dragged_total`理論上應等於chunk迭代次數，非N的總和——click_all的N代表該次迭代
          畫面上可讚項目數，`fc_dragged_total`每次迭代固定+1，兩者不是同一個量，需要在Evidence裡
          明確區分，不得混為一談草率相加當成「總處理量」）。
      (3) 核對這批新log裡`N`值本身的變動範圍（今晚是2~8，2026-09-20那次是恆定2）是否真的排除了
          「同一批固定內容被重複顯示」這個F2假設的一種弱化版本（例如：會不會是同一批「總量固定但每次
          顯示子集隨機不同」的情況，導致N值有變動但底層仍是有限重複池）——若無法排除，需要在Evidence
          誠實記錄「N值變動本身不足以單獨排除F2」，不能誇大這批新證據的結論力度。
    verification: >
      Evidence需附(1)的歸屬判斷方法實際套用結果（每個chunk邊界對應哪個帳號的清單，不是只寫方法論
      不附套用結果）；附完整的N值數列原始輸出（grep指令+結果，不得只寫摘要數字）；O1的最終結論需
      明確區分「這批證據能排除什麼」「這批證據不能排除什麼」兩類陳述，不得只寫前者。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: >
      本outcome預期結果是`disposition=defer`（O1的性質決定它不太可能產生足以支持安全程式碼修改的
      A/B級證據，因為量化的是「已知現象的新一次觀察」而非新的因果機制）；若O1確實找到足以支持某個
      低風險修法的證據，該修法**不得**觸碰`_process_friend_queue()`本體的執行邏輯或`friend_click()`
      的FLOW結構（今天已有三輪教訓，本次不重蹈覆轍），僅能是新增的純觀測性紀錄（例如新增一行
      `write_log()`記錄`fc_dragged_total`的當下值，不改變任何既有分支/判斷）。`todo-friendclick-
      stuck-on-correct-page.md`的「下次現場查證清單」需要依O1結論更新，加入這次新量化出的具體數字
      當背景資訊，讓下次真人查證時能對照「log端看到的量」與「畫面上實際看到的量」是否一致。
    verification: >
      核對O1若判定defer，todo檔案的查證清單是否已納入這次的量化數字（總處理量、N值變動範圍）當
      背景資訊；若O1判定fix，核對修法確實只新增觀測性log、未觸碰任何既有判斷式或分支（用diff核對）。

## Evidence

- outcome: O1
  checked: 3
  enumeration: |
    **(1) 帳號歸屬判斷方法與實際套用結果**：`grep -c "account"` 核對過`[pic_click][click_all]`這類
    行完全不含帳號標記（0/1176）。採用方法：把21:41-22:01窗口（log行260-410）反轉成正序時間
    （`tac`），用awk逐行掃描，每碰到`accountN friend_click`或`accountN run\.`這類write_log行就更新
    「目前歸屬帳號」狀態，每碰到`Clicked N of N`行就歸給當下狀態值。套用結果（依`run ProcessFriendQueue`
    chunk邊界分組，每組理論上最多8次迭代，與`FRIEND_CLICK_CHUNK_SIZE=8`一致）：

    | chunk（run ProcessFriendQueue時間） | 帳號 | N值序列（依序） | 小計 |
    |---|---|---|---|
    | 21:42:01 | account1 | 2,3,4,4,3,4,4,3 | 27 |
    | 21:44:59 | account1 | 2,4,4,4,4,3,4,3 | 28 |
    | 21:48:06 | account2 | 8,8,7,8,8,8,8,7 | 62 |
    | 21:52:22 | account1 | 7,8,8,8,8,8,8,8 | 63 |
    | 21:56:41 | account2 | 8,8,7,8,7,7,8,7 | 60 |

    帳號交替模式（account1→account2→account1→account2）與PokeCard單執行緒round-robin的實際運作模式
    一致。**誠實記錄一處真實存在的重疊**（執行後審核發現原文「沒有出現同一秒重疊案例」這句話不準確，
    已更正）：21:41:52這一秒，`account1 friend_click`（轉入friend_click）與`account2 home`（轉入
    home）確實同一秒發生。核對後這個重疊**沒有**造成本次N值計算的實際判斷困難——log行序保留真實
    寫入順序，且這個時間點附近沒有夾著任何`click_all`行需要歸屬（第一個`click_all`要到21:42:16才
    出現，中間有其他純檢查/導覽log行墊著，歸屬依然清楚）。除此之外的窗口內沒有再出現類似的同秒
    重疊。

    **(2) 精確總和**：account1總計**118**（3個chunk、24次迭代，21:41:52進入至22:00:51逾時）；
    account2總計**122**（2個chunk、16次迭代，21:47:48進入至22:00:54逾時）。**這兩個數字修正了本次
    執行前用粗略時間範圍grep算出的213/185**——那個算法把兩帳號交錯的chunk混在一起算，本次用
    chunk邊界歸屬法重新計算後，正確數字明顯更小、且兩帳號並不對稱（118 vs 122，但迭代次數是
    24 vs 16，account2雖然迭代少很多，總和卻更高，因為account2的N值持續在7-8，account1前兩個chunk
    只有2-4）。`click_all`的N（該次迭代畫面上可讚項目數）與`fc_dragged_total`（每次迭代成功拖曳
    固定+1，不等於N本身）在`_process_friend_queue()`759/764-765行核對過確實是不同的量，兩者不可
    互換使用。

    **(3) N值變動範圍核對，能否排除弱化版F2**：account1自己的3個chunk呈現明顯的**regime shift**——
    前兩個chunk（21:42:01、21:44:59）N值穩定在2-4，第三個chunk（21:52:22）N值突然穩定在7-8，
    與account2兩個chunk的7-8區間吻合。這不是隨機噪音式的小幅波動，是一次清楚的階段轉換。
  findings:
    - id: F-quant
      location: "PokeCard_2026-09-21_Log.txt 21:41-22:01窗口"
      issue: >
        帳號總處理量（118/122）跟chunk數/迭代數不成比例（account2迭代數少但N值持續偏高），且
        account1自己內部出現一次從「低N值」到「高N值」的階段轉換。**這批證據能排除的**：跟
        2026-09-20那次「40次迭代恆定2 of 2、從未變化」的模式相比，今晚同一支已修好結構bug的函式，
        N值明顯會隨時間/chunk改變，可以排除「這個系統從結構上就是每次都只顯示固定2個項目」這個
        最強版本的F2假設。**這批證據不能排除的**：(a) 無法排除「同一批固定大小的項目池、但因為
        冪等捲動重置位置不夠精確，每次chunk落在池子裡不同的相對位置，所以看到的可讚數量不同」
        這個弱化版F2——account1從低N到高N的規律轉換，同樣可以用「冪等捲動把畫面帶到了同一個固定
        池子的不同區段」來解釋，不是只有「牆面內容本身持續變化」才能解釋這個現象；(b) 無法排除
        F5(i)大但有限或F5(iii)本質無限，因為純log無法看到畫面上實際顯示的是哪些具體項目（人名/
        卡片圖案），118/122這種數字本身既可能代表「牆面真的很大」，也可能代表「同一批項目被重複
        算了很多次」；(c) 因此F2/F5(i)/F5(iii)三個候選解釋的**相對權重沒有被這批證據明確調整**——
        唯一能確定調整的是排除了F2的「最強版本」（恆定不變），F2的弱化版本、F5(i)、F5(iii)三者
        彼此之間仍然三足鼎立，需要現場查證（比對chunk前後畫面上的具體項目是否重複）才能真正定案。
      disposition: defer
- outcome: O2
  evidence: |
    O1的唯一finding（F-quant）disposition=defer，符合預期（性質上是「已知現象的新一次量化觀察」，
    不是新因果機制，沒有足以支持安全程式碼修改的A/B級證據）。**本次不修改PokeCard.py**，也沒有
    新增觀測性log（O1已用log後製分析取得所需資訊，不需要額外的程式碼埋點）。
    `todo-friendclick-stuck-on-correct-page.md`已更新，把這批量化數字（118/122、account1的
    regime-shift現象）加進「下次現場查證清單」當背景資訊，具體要求下次真人查證時特別留意「chunk
    邊界的畫面內容是否真的改變」這個新線索（呼應F-quant揭露的弱化版F2可能性）。

completion: all outcomes GREEN
