# PROCESS_LOG — 逐 session 紀錄

> 新 session 往下 append。格式：日期 / 目標 / 做了什麼 / 產出 / 未完成。

---

## 2026-09-13 — session 1：專案建立 + 第一個 pattern 沉澱

**目標**：使用者在完成PokeCard `friend_click` completion-timing修復（`../pokecard/
plans/pokecard-friendclick-completion-timing/`）後，要求把修復方法、注意事項、
處理方向整理進獨立專案，供之後其他腳本/函式參考，並預告之後要整理進SKILL。

**做了什麼**

1. 依`TAXONOMY.md`的`project/repeatable/<domain>/<topic>/`六檔骨架建立本專案
   （`domain=game-automation`，`topic=sikulix-maintain-method`）。
2. 把當天`friend_click`修復過程中確認的核心機制——「成功後單次確認閘」——
   萃取成通用pattern格式（症狀/根因/診斷方法/修法設計原則），寫入
   `agent/PROJECT.md`，附上已修復的確認案例（PokeCard `handle_friend_click()`，
   commit `0fb9a1b`）與其完整推導過程連結。
3. 同一輪對話中，正在查PokeCard `handle_daily_get()`今天（2026-09-13晚間）
   是否也撞到同一個pattern時（`daily_get done`內部訊號成功但帳號仍逾時退出），
   被使用者要求先暫停，優先完成本專案建立——這個查證**尚未有結論**，誠實
   記錄成`agent/PROJECT.md`裡的「案例2（懷疑，尚未驗證）」，不列入正式pattern
   案例清單，避免把「症狀類似」跟「已證實同一根因」混為一談。

**產出**

- `project/repeatable/game-automation/sikulix-maintain-method/`六檔骨架完整建立
- `agent/PROJECT.md`：Pattern 1（成功後單次確認閘），含1個確認案例＋1個待驗證觀察
- `requirements-raw.md`：使用者原始需求verbatim

**使用者裁決**

- 「把修復的方法跟注意事項跟處理方向都寫到專案裡面」「建一個
  sikulix-maintain-method把剛剛的內容加到專案待辦」「之後要整理出來儲存進SKILL」
- 本專案目前定位為累積/暫存用途，SKILL化的時機由使用者之後裁示

**未完成 / 交棒**

- `handle_daily_get()`是否撞到同一個pattern，尚未有結論，見`runtime/RESUME.md`
  待辦第1項——回到`../pokecard/`工作時記得先查完這個，不要重複開查
- `daily_reward()`/`mail_receive()`是否有類似風險，僅記錄觀察未深入查證
- 尚未累積第二個確認案例，SKILL化時機未到

---

## 2026-09-13（續2）：`handle_daily_get()`確認為Pattern 1第二個確認案例 + 新增跨帳號飢餓觀察

**目標**：延續上一節待辦，回到`../pokecard/`工作時用更精確的log時序核對
`handle_daily_get()`是否真的撞到Pattern 1。

**做了什麼**

1. 精確核對`PokeCard_2026-09-13_Log.txt`與Detail log的19:23:04-19:35:56
   時間軸（逐行讀原始log，非引用上一節的摘要），確認`daily_get()`FLOW在
   19:25:25內部成功（`daily_get done`），但`handle_daily_get()`緊接著的
   第二次`BackTitle(acc)`確認失敗，`status_time`未重設，account1最終
   19:35:56逾時（距19:23:04已772秒，遠超600秒`SECONDARY_TIMEOUT`）。
2. 排除「純粹排程沒排到」的替代解釋——但排除的方式跟預期不同：不是
   account1其實有被持續tick到，而是確認「排程沒排到」本身也真實發生，
   是一個**獨立、跟Pattern 1疊加**的複合因素：account2的`friend_click()`
   40-loop（19:25:37-19:35:44）佔用單執行緒主迴圈，導致account1完全沒
   被tick，剛好撞上`plans/pokecard-friendclick-queue-drain-timeout`
   Contract F4/F5當初明確稽核過但刻意排除在該次修復範圍外的風險
   （daily_get/daily_reward/mail_receive維持全域600秒SECONDARY_TIMEOUT
   不變）。
3. 把案例2從「懷疑，尚未驗證」升級為正式確認案例，寫入`agent/PROJECT.md`
   Pattern 1，並新增一段獨立的「跨帳號長呼叫佔用主迴圈」觀察（累積中，
   尚未達到正式pattern收錄門檻，只有2個真實案例）。

**產出**

- `agent/PROJECT.md`：Pattern 1新增第二個確認案例（daily_get），新增
  跨帳號飢餓觀察段落
- `../pokecard/runtime/PROCESS_LOG.md`「2026-09-13（三續）」節：完整
  時間軸與根因判定
- `../pokecard/`三份既有Contract（daily-reward-taskpage-nav-fix/
  friendclick-page-flow/friendclick-completion-timing）O3全部用今晚
  真實情境證據更新為GREEN

**使用者裁決**

- 沿用同一個`/project-run`，明確要求過程中隨時把進度上傳回`../pokecard/`、
  經驗手法上傳回本專案——本節即為落實這個要求的紀錄

**未完成 / 交棒**

- `handle_daily_get()`的修復（第二次`BackTitle(acc)`改有界重試，比照
  案例1的fix pattern）尚未起草Contract，是接下來`/project-run`的下一步
  （`plans/pokecard-dailyget-completion-timing/`）
- 跨帳號飢餓觀察仍在累積中，只有2個真實案例，尚未有共識修法方向，不
  升級成正式pattern，也不在本次daily_get修復範圍內處理
- `daily_reward()`/`mail_receive()`是否有類似風險，仍僅記錄觀察未深入
  查證

---

## 2026-09-13（續3）：`handle_daily_get()`修復完整跑完Contract流程，O1+O2 GREEN

**做了什麼**

1. 延續上一節，`plans/pokecard-dailyget-completion-timing/`走完整
   Contract→QA計畫審核（2輪）→執行→QA執行後審核（2輪）流程，O1六項
   稽核（含F6：851行`_claim_free_gift()`內部另一次`BackTitle(acc)`呼叫
   判定accept不修改）、O2修復（`handle_daily_get()`改有界重試，commit
   `2253264`）全部完成並經獨立審核APPROVED。
2. 過程中QA計畫審核第一輪抓到本文件案例2原本「772秒是確認閘失敗直接
   後果」這種表述若被Contract沿用會變成掩蓋跨帳號飢餓放大因素的單一
   成因過度宣稱——已在Contract objective/O1item4修正為「兩因素框架」
   （確認閘失敗=必要根因，跨帳號飢餓=放大/deferred因素），本文件案例2
   原本的寫法本身已經是兩因素框架，沒有這個問題，純粹是Contract草稿
   需要跟進校準。
3. 執行後審核第一輪抓到`independent_review`欄位是字面placeholder，
   跟`status:GREEN`矛盾——這是本session第4次被QA抓到文件層面（非程式碼
   本身）缺陷的具體案例，補回實際審核內容後第二輪APPROVED。
4. 已把最終修復細節（commit hash `2253264`、F6 accept判定與理由）同步
   回`agent/PROJECT.md`案例2。

**產出**

- Pattern 1累積至2個確認案例，兩者都用同一個fix pattern（有界重試）
  成功解決，第二次應用完全比照第一次的設計原則，沒有需要調整的地方
- `agent/PROJECT.md`案例2更新為最終實作狀態

**使用者裁決**

- 沿用同一個`/project-run`，隨時上傳進度到`../pokecard/`、經驗手法到
  本專案的要求持續落實

**未完成 / 交棒**

- O3（真實情境驗證）尚未發生，維持RED
- 跨帳號飢餓觀察仍在累積中，只有2個真實案例，尚無共識修法方向
- Pattern 1是否已累積足夠案例可以SKILL化——目前2個確認案例，門檻由
  使用者裁示，本專案暫不主動判斷

---

## 2026-09-14（續2）：新增「方法論」類別，記錄方法論1（Contract修復的程式碼註解紀律），準備盲測

**背景**：使用者直接反饋：「現在PokeCard.py被塞了一堆註解...你把註解在
程式碼裡面塞滿滿，非常難讀而且越來越常會越消耗token，找更好的地方存，
做index，做連結，都比土法煉鋼全部塞進去好」，並要求：(1) 把這個處置
記錄到本專案；(2) 清掉記憶、用空白session去讀處置方法，測試是否會依照
新方法處理，順便整理。

**做了什麼**

1. 在`agent/PROJECT.md`新增「方法論」這個類別（跟既有的「Pattern」bug
   pattern清單並列），寫入「方法論1：Contract修復的程式碼註解紀律」
   ——問題描述（本session多次Contract修復把完整推導塞進程式碼註解）、
   根因（該分工的內容沒分工）、修法設計原則（程式碼只留一行指標、
   完整推導留Contract檔案、建立Contract修復索引表格、既有塞爆的要
   回頭精簡）。
2. 在`../pokecard/agent/AGENT.md`「硬性規則」新增規則9，明確指向這個
   方法論，作為「動手改PokeCard.py前必讀」的硬性入口——這一步是確保
   之後的空白session測試真的有機會發現這個方法論，不是規則寫好了但
   沒人會找到。
3. 刻意**沒有**先自己動手清理PokeCard.py既有的塞爆註解——這是使用者
   要求交給空白session測試的部分，先做了會讓測試失去意義。

**產出**

- `agent/PROJECT.md`新增「方法論」類別＋方法論1完整內容
- `../pokecard/agent/AGENT.md`新增規則9

**使用者裁決**

- 「這個處置記錄到...sikulix-maintain-method」→ 已落實
- 「清掉記憶，用空白session去讀處置方法，看會不會依照新加好的方法去
  處理，順便整理」→ 接下來會用全新、無上下文的subagent測試

**未完成 / 交棒**

- PokeCard.py既有塞爆的長篇註解尚未清理，交由下一步的空白session測試
  執行（含建立Contract修復索引表格、精簡程式碼註解、可能需要的
  git-isolation commit流程）
- 這次盲測的結果（空白session是否真的找到並正確遵循方法論1）需要
  記錄下來，不管成功或失敗都要誠實記錄，失敗的話要分析是文件本身
  不夠清楚、還是連結沒建好、還是其他原因

---

## 2026-09-13（續4）：跨帳號飢餓觀察從「尚無共識修法方向」升級為「已有具體修法並已部署」

**做了什麼**

1. 延續上一節記錄的「跨帳號長呼叫佔用單執行緒主迴圈」觀察，使用者再次
   `/project-run`後，依「一次處理一個問題」接續處理這個已識別、範圍
   明確的問題——`plans/pokecard-secondarytimeout-cross-account-margin/`
   走完整Contract流程（QA計畫審核3輪、執行後審核2輪），把`daily_get`/
   `daily_reward`/`mail_receive`共用的`SECONDARY_TIMEOUT`從600秒提高到
   780秒，跟`FRIEND_CLICK_TIMEOUT`對齊，commit`fe6a2dc`。
2. QA審核過程中額外發現並修正本專案自己記錄的一處誤差：案例2（daily_get
   確認閘）補充段落原記account2的friend_click狀態進入時間戳是「21:10:10」
   ，實際log核對是「21:09:57」（四捨五入/轉述誤差），對應窗口是613秒
   非600秒——已在`agent/PROJECT.md`案例2補充段落更正。
3. 執行後審核第一輪抓到一個「宣稱完成早於實際完成」的文件缺陷（O2標記
   GREEN時，PROJECT.md狀態改寫欄位卻承認尚未完成），修正後第二輪核准
   ——這是本session第5次被QA抓到文件層面（非程式碼本身）缺陷的具體
   案例，累積這類經驗本身也是本專案的價值所在。

**產出**

- 跨帳號飢餓觀察從「尚無共識修法方向」升級為「已有具體修法並已部署」，
  含commit hash、margin設計理由、代價評估
- `agent/PROJECT.md`案例2的既有記錄誤差已更正

**未完成 / 交棒**

- O3（真實情境驗證）尚未發生，跟`handle_daily_get()`修復的O3卡在同一個
  原因（process尚未重啟）
- 跨帳號飢餓的更根本解法（打斷長迴圈、調整排程架構）仍未處理，本次
  只是提高timeout預算的緩解措施，這個觀察是否已達正式Pattern收錄門檻，
  待O3真實驗證後再評估

---

## 2026-09-14：兩個修復的O3真實情境同時驗證成功——完整閉環

**目標**：使用者要求「檢查一下成果」，並依標準流程要求把處置和解法存回
本專案。

**做了什麼**

1. 查`../pokecard/runtime/PROCESS_LOG.md`「2026-09-14」節記錄的真實
   情境（今晨08:33:02 process全新啟動，是兩個fix commit後第一次真正
   被載入執行），確認：Pattern 1案例2（`handle_daily_get()`）跟跨帳號
   飢餓觀察（`SECONDARY_TIMEOUT`調整）**兩個修復的O3同時真實驗證成功**
   ——兩帳號完整跑完整條每日任務鏈路，全程無任何timeout，系統自己的
   `RunSelfPVP COMPLETE`判定確認`daily_reward`成功上鎖。
2. 追查過程中發現一個一開始看起來像新bug、後來確認是FLOW設計正常行為
   的細節（account1的`mail_receive`完成沒有新截圖，因為透過FLOW的
   check機制在下一次tick被動確認完成、沒有觸發action本身）——這個
   發現本身也有通用價值：任何用這個FLOW設計的函式，都可能在「被動
   check確認完成」而非「主動action觸發完成」的情況下沒有新截圖佐證，
   已記錄進`agent/PROJECT.md`供未來類似情況參考，不要誤判成bug。
3. 把兩項成果的最終驗證狀態（O1+O2+O3全部GREEN）同步進本專案
   `agent/PROJECT.md`的案例2跟跨帳號飢餓觀察區。

**產出**

- Pattern 1（成功後單次確認閘）現在有**2個完整走完「發現→根因→修復→
  QA審核→真實情境驗證成功」全週期的確認案例**（friend_click＋
  daily_get）
- 跨帳號飢餓觀察也走完同樣的完整週期（有具體修法+真實驗證成功），
  兩者都達到了有意義的SKILL化累積門檻
- 新增一則「FLOW設計的完成訊號可能沒有新截圖」的通用觀察

**使用者裁決**：「檢查一下成果」→「上傳進度到pokecard」→「處置和解法
存到sikulix-maintain-method」，本節落實這個要求的第二部分。

**未完成 / 交棒**

- Pattern 1與跨帳號飢餓觀察是否要正式SKILL化——使用者原話「之後要整理
  出來儲存進SKILL」，現在兩者都有完整驗證過的案例，累積門檻已達到有
  意義的程度，是否現在就是「之後」，留給使用者裁示
- `pokecard-daily-collection-verified`自己更嚴格的「兩帳號各自一組
  獨立截圖證據鏈」O3要求，account1今天缺少`mail_receive`的新截圖（設計
  行為導致，非失敗）——是否要放寬這個Contract的verification文字，留給
  使用者裁示，本專案跟`../pokecard/`都未擅自修改該Contract

## 2026-09-14（續）：方法論1案例1（PokeCard.py）從「待清理」執行完成

**背景**：方法論1建立當下就記錄了PokeCard.py是「待清理」的具體案例；同一天使用者接著
在`../pokecard/`專案直接要求清理，順勢把這個案例做完，沒有拖到下一個session。

**做了什麼**：`../pokecard/`session依方法論1的格式（程式碼裡只留一行`# plans/<contract>
（日期/commit）：<摘要>`指標）清理PokeCard.py 16處長註解，1508→1345行，commit `a5c46bf`
已push origin+nas，同步在`../pokecard/agent/PROJECT.md`建立14筆「Contract 修復索引」
表格。本檔`agent/PROJECT.md`案例1已更新狀態為「已清理」，並補記兩類刻意不清理的例外
（commented-out候選樣板圖清單、檔案底部手動模式切換區塊——這兩類是既有的`gf2-task-toggle`
式慣例，不是Contract敘事）。完整執行細節（隔離既有WIP的手法等）見`../pokecard/runtime
/PROCESS_LOG.md`「2026-09-14（續）」節，不重複貼在這裡。

**未完成 / 交棒**：無新增——方法論1目前兩個已知案例（PokeCard.py清理／原始問題發現）都已
收尾，累積下一個案例前不需要額外動作。

---

## 2026-09-14（續3）：跨帳號飢餓觀察累積到第3個真實案例，證實780秒margin修復是緩解不是消除

**目標**：使用者要求「檢查一下成果」，並依標準流程把處置和解法存回本專案。

**做了什麼**

1. 查`../pokecard/runtime/PROCESS_LOG.md`「2026-09-14（四續）」節記錄的
   真實情境（今天下午15:20:43全新process啟動，載入本輪全部修復，含
   最新的`pokecard-personalenterlimit-wheeltarget-timeout`）：
   account1完整成功跑完整條每日任務鏈路（第2次確認），但account2
   再次`daily_get timeout -> STATUS_EXIT`（16:28:43）。
2. 精確核對這次逾時的根因：account2的daily_get兩次tick內部FLOW尚未
   完成（無`daily_get done`，排除confirmation閘bug/Pattern 1復發），
   account1的friend_click() 40-loop這次耗時約11分鐘（比先前3次測到
   的582-613秒更長）佔用主迴圈，account2完全沒有機會再被tick，等到
   終於輪到時已過821秒，超過780秒`SECONDARY_TIMEOUT`預算41秒。
3. 確認這是「跨帳號長呼叫佔用單執行緒主迴圈」觀察區已經明確記載、
   當初判斷「提高預算只是緩解、不是消除」的殘留結構性風險，**第3個
   真實案例**——已更新`agent/PROJECT.md`該觀察區的已知案例清單與
   收錄門檻評估。

**產出**

- `agent/PROJECT.md`「跨帳號長呼叫佔用單執行緒主迴圈」觀察區新增
  第3個真實案例，明確記錄「780秒修復是緩解不是消除」這個結論
- 誠實記錄：使用者原始「兩個帳號都確認收取成功」總目標，2026-09-14
  這一輪依然沒有達成（account2失敗）

**使用者裁決**：「檢查一下成果」→「上傳進度到pokecard」→「處置和解法
存到sikulix-maintain-method」，本節落實第二部分。

**未完成 / 交棒**

- 跨帳號飢餓的「更根本解法」（打斷`friend_click()`的40-loop改成可
  分段恢復設計、或調整排程架構）累積到3個真實案例後，是否該提升
  優先度認真評估，留給使用者裁示，本session未擅自開新Contract
- `pokecard-personalenterlimit-wheeltarget-timeout`的O3仍待驗證，
  今天process雖已重啟但還沒機會exercise到`WheelToTarget_level`步驟

---

## 2026-09-21：`agent/PROJECT.md` 重組 + 新增 checklist command（`plans/sikulix-maintain-method-reorganize-checklist/`）

**目標**：使用者指出本專案`agent/PROJECT.md`已累積到8條方法論＋2個Pattern＋1個觀察（11個
top-level項目，438行），靠session一次性通讀記住全部規則容易漏掉、每次做不完整，要求：(1)
整理讓內容更有條理性；(2) QA審核時特別注意不要有要求項目被精簡遺失；(3) 做成command用流程
一條一條檢查。

**做了什麼**

1. 走`/project-run`完整Contract流程：`plans/sikulix-maintain-method-reorganize-checklist/`
   的Contract經QA計畫審核3輪核准（第1輪CHANGES REQUIRED：抓到O4缺audit_ref、O1三分類窮舉
   不了實際內容類型、觀察區塊教訓點數標題誤差、O2verification粒度混用、checklist壓縮成一句
   話解決不了子規則問題、AGENT.md未列入targets共6項必改；第2輪CHANGES REQUIRED：抓到H1修法
   本身在「觀察」區塊（無`### `子章節）完全失效這個新缺口；第3輪APPROVED）。
2. O1（audit）：親自逐行讀完438行原文，窮舉11個top-level項目下全部`### `子章節（10項有，
   共48個，與`grep -c "^### "`相符）＋「觀察」項目的7個等效單位（6個一級bullet＋教訓子列表
   3點，非標題聲稱的「兩個」），逐一列出具體事實點（數字/commit hash/原話/例外但書/教訓/
   表格），產出`evidence/baseline-inventory.md`。
3. O1b（audit）：稽核`INDEX.md`/`requirements-raw.md`/`RESUME.md`/`PROCESS_LOG.md`/
   `agent/AGENT.md`現況，全部確認「無」本次重組相關記錄，產出`evidence/skeleton-files-baseline.md`。
4. O3執行前發現Contract本身一處內部不一致：O3 statement明文列出「修法設計原則／診斷方法／
   判斷準則」三類qualifying子章節，但O3(2)的關鍵字清單漏了「診斷」，導致Pattern1的「診斷方法」
   子章節無法被keyword比對命中——依CONTRACT.md規則7走`contract-amend:`commit補上「診斷」
   關鍵字（收緊/補完，非放寬）。
5. O2（fix）：重組`agent/PROJECT.md`——只調整組織結構：加TOC索引、方法論依1-8統一編號順序
   物理重排（原方法論5排在方法論8之後，這次移到方法論4之後、方法論6之前）、依主題分組（方法論
   8條→Pattern2個→觀察1個三段）。內容逐字保留：11個`## `項目標題不變（供O3 pointer核對）、
   10個項目共48個`### `子章節數不變、「觀察」項目6個bullet+教訓3點不變，只新增TOC與分組
   `# `標題、於教訓子列表旁加一則編輯註記說明既有的「兩個」標題誤差（不改動原文字本身）。
6. O3（fix）：新增`commands/sikulix-maintain-checklist.md`，11個群組（對應11個項目，`grep -c
   "^## 群組"`=11）＋57個子checkbox（`grep -c '^\- \[ \]'`=57，逐群組核對與baseline子點數
   相符），每群組含觸發條件/一句話規則/pointer（逐一grep核對存在於新版`agent/PROJECT.md`）。
7. O4（fix）：`INDEX.md`檔案地圖新增指向checklist command的一列並更新讀取順序；
   `requirements-raw.md`補記2026-09-21原始需求verbatim（含「你的context根本就不夠存這完整
   的要求」「或者把它做成command用流程一條一條檢查」）；`runtime/RESUME.md`最上方新增本次
   重組摘要，並記錄一筆觀察建議其他腳本專案（pokecard/nikke/gf2/gf）之後自行加入checklist
   入口指標（不越權代改，符合`agent/AGENT.md`硬性規則2）；本節即為`PROCESS_LOG.md`的append。
8. O5（fix）：`agent/AGENT.md`「§1 讀取順序」新增第5點，指向`commands/sikulix-maintain-
   checklist.md`，要求實際觸碰腳本程式碼前先過一遍。

**產出**

- `agent/PROJECT.md`：重組版（471行，TOC+分組+統一編號，內容未刪減）
- `commands/sikulix-maintain-checklist.md`：新增，11群組57子checkbox
- `plans/sikulix-maintain-method-reorganize-checklist/evidence/baseline-inventory.md`、
  `evidence/skeleton-files-baseline.md`：新增
- `INDEX.md`／`requirements-raw.md`／`runtime/RESUME.md`（本節）／`agent/AGENT.md`：更新

**使用者裁決**

- 「整理裡面的方法讓他更精確」「QA subagent 審核的時候特別要注意不要有要求項目被精簡遺失」
  「或者把它做成 command 用流程一條一條檢查」→ 本次執行落實全部三項要求

**未完成 / 交棒**

- 本次Evidence尚待填回Contract檔案本身（`outcome/checked/enumeration/findings`），為下一步
- Contract commit後的執行後QA審核（第4步）尚未進行，待coordinator觸發
- 其他腳本專案（pokecard/nikke/gf2/gf）的`agent/AGENT.md`是否要自行加入checklist入口指標，
  留給使用者/各專案自己裁示，本專案僅記錄建議未代改

---

## 2026-09-22 — session 2：3 個 game-sikulix-* SOP SKILL 搬遷（consolidate-sop-skills）

**目標**：使用者要求把 `skills/game-sikulix-run-validate`／`game-sikulix-template-recapture`／
`game-sikulix-nikke-limited-event-recapture` 三個 SKILL 裡描述的抓圖/執行驗證/樣板圖重抓
方法，集中搬進本專案，不要繼續分散存放在各自 SKILL 檔案裡。

**盤點發現的衝突與使用者裁示**：協調者起草 Contract 前盤點發現，這 3 個 SKILL 目前被
pokecard/nikke/gf2/game-scheduler 四個現役專案共 19 個檔案直接引用（含 `agent/AGENT.md`
的硬性規則 `Skill("game-sikulix-template-recapture")` 呼叫）。若完全比照 `game-sikulix-
screen-capture` 退役前例（移出 `skills/`、`Skill()` 不可載入）會讓這 19 個既有硬性規則
呼叫點全部失效，且需要越權改動其他 4 個專案的檔案。用兩輪 `AskUserQuestion` 徵詢後，
使用者裁示：**3 個 SKILL 檔案保留在 `skills/`（`Skill()` 仍可正常載入、frontmatter/觸發
判斷不變），檔案本體內容改成薄指標，指向搬遷後的完整內容**——這樣 19 個既有引用點維持
有效，不需要碰其他專案的任何檔案。

**Contract 計畫審核**：`plans/sikulix-maintain-method-consolidate-sop-skills/` 經 QA
subagent（`aa1fca7f6bcea4fcc`）5 輪審核——第 1-4 輪 CHANGES REQUIRED（逐輪修正：枚舉
錯誤(13→14/41→42)、補上H1與第一個`##`之間的版本沿革區塊枚舉、拆分 template-recapture
「適用範圍/觸發條件」段落裡夾帶的2段完整方法論、O1c不可觸碰基準補上`git hash-object`
唯一判定依據(拿掉`git log -1`選項)、O3(3)拆成(3a)(3b)避免混查對方檔案、O1c(b)兩階段
掃描機制從單純locator語法升級為內容關鍵詞錨點+人工核對、`agent/AGENT.md`納入targets
同步更新），第 5 輪 APPROVED（commit `807546b`）。完整審核逐輪記錄見 Contract 檔案
「修訂記錄」段落。

**執行（O1-O6，全部由 QA subagent 沿用同一 context 執行，非另建執行 agent）**：

1. **O1（audit）**：窮舉 3 份來源 SKILL.md 現有內容——(a) 42 個標題（run-validate 14／
   template-recapture 22／nikke-limited-event 6，執行時重新grep核對）；(b) frontmatter；
   (c) H1 與第一個`##`之間的版本沿革區塊（template-recapture／nikke-limited-event 為
   「待搬遷」，run-validate 純tagline「留在原地」）；(d)「適用範圍/觸發條件」段落
   （run-validate／nikke-limited-event 整段「留在原地」；template-recapture 拆成
   16-24行「留在原地」與26-42行兩段方法論「待搬遷」）。產出
   `evidence/baseline-inventory.md`。
2. **O1b（audit）**：稽核 5 份骨架檔案（INDEX.md/requirements-raw.md/RESUME.md/
   PROCESS_LOG.md/agent/AGENT.md）現況，全部為「無」提及本次搬遷，符合預期。產出
   `evidence/skeleton-files-baseline.md`。
3. **O1c（audit）**：(a) 21 個不可觸碰檔案（19個跨專案引用+TAXONOMY.md+CONTRACT.md）
   的執行前 `git hash-object` baseline；(b) 兩階段掃描 19 個跨專案檔案——第一階段用
   baseline-inventory.md 每個「待搬遷」區塊的獨特關鍵詞（57個）+locator語法grep出候選，
   第二階段逐一人工核對是否帶位置性宣稱。**實際掃描比 Contract 草稿已知的 6 筆更多**：
   窮舉全部 40 筆 skill 名稱提及後，額外發現 3 筆先前沒被抓到的引用（`pokecard/agent/
   PROJECT.md:13`「情境B」、`:14`「§B-3/B-4」、`nikke/archive/.../RESUME.md:82`
   「情境B」），最終 **findings 共 9 筆**，全部 disposition=accept。產出
   `evidence/no-touch-baseline.md`。
4. **O2（fix）**：新增 `sop-run-validate.md`／`sop-template-recapture.md`／
   `sop-nikke-limited-event-recapture.md` 三份檔案，完整收錄 O1 標記「待搬遷」的全部
   內容（含版本沿革、2段方法論、42個標題的具體內容），逐字保留具體數字/commit hash/
   案例細節/程式碼區塊，只加檔頭指標說明+內部交叉引用更新（改指向新sop檔案而非舊
   SKILL.md章節號）。
5. **O3（fix）**：3 份來源 SKILL.md 瘦身——frontmatter 與「留在原地」內容（tagline／
   適用範圍觸發條件）逐字不變（`diff`核對完全一致），其餘內容改成指標段落。逐項核對：
   frontmatter比對通過、留在原地區塊比對通過、待搬遷標題不再以標題行形式出現、
   template-recapture/nikke-limited-event的方法論起頭句與版本沿革首句都不再出現、
   指標段落路徑存在。
6. **O4（fix）**：`INDEX.md` 更新——frontmatter description/「目的」段落補充本次擴張；
   「管」列新增跨腳本抓圖/執行驗證/樣板圖重抓SOP一項；「不管」列改為只排除單一腳本的
   實際樣板圖檔名/座標；檔案地圖新增3個sop-*.md列。
7. **O4b（fix）**：`agent/AGENT.md` 更新——§1讀取順序新增第6點指向3個sop-*.md；§2定位
   文字調整，跟O4修改後的INDEX.md語意一致（單一腳本樣板圖/座標排除、跨腳本SOP方法論
   納入）。
8. **O5（fix）**：`requirements-raw.md` 補記本次原始需求verbatim（取自Contract objective/
   O5已凍結文字，含兩輪AskUserQuestion裁示原文）；`runtime/RESUME.md` 最上方新增本次
   摘要（本節）；`runtime/PROCESS_LOG.md` append 本次 session 記錄（本節）。
9. **O6（fix）**：核對 21 個不可觸碰檔案的 `git hash-object` 執行前後完全一致；
   `git show --stat` 核對本次全部commit觸及檔案清單為targets子集；重新grep 19個檔案
   對3個來源SKILL名稱的引用寫法未被改動；O1c(b)的findings清單（9筆）確實記錄、
   disposition明示，本節同步引用。

**產出**

- 新增：`sop-run-validate.md`／`sop-template-recapture.md`／
  `sop-nikke-limited-event-recapture.md`
- 修改：`skills/game-sikulix-run-validate/SKILL.md`（248→32行）／
  `skills/game-sikulix-template-recapture/SKILL.md`（380→28行）／
  `skills/game-sikulix-nikke-limited-event-recapture/SKILL.md`（70→29行）
- 修改：`INDEX.md`／`agent/AGENT.md`／`requirements-raw.md`／`runtime/RESUME.md`（本節）
- 新增：`plans/sikulix-maintain-method-consolidate-sop-skills/evidence/`
  三份 evidence 檔案（baseline-inventory.md／skeleton-files-baseline.md／
  no-touch-baseline.md）

**已知限制（accept，不修正）**：19 個跨專案引用檔案裡有 9 筆既有引用（多數是
`§3`／`§B-3/B-4`／「開頭第一條」這類位置性引用，1 筆是明確行號「第122行」）會因本次
搬遷失準——內容已搬到對應 `sop-*.md`，不是遺失，只是舊的行號/章節/位置指標不再對應
正確位置。依使用者裁示與 O6 紅線，不越權修改 pokecard/nikke 專案任何檔案，完整清單見
`plans/sikulix-maintain-method-consolidate-sop-skills/evidence/no-touch-baseline.md`
的 findings 段落。

**未完成 / 交棒**

- Contract 的 Evidence 段落尚待填回 Contract 檔案本身
- 執行後 QA 審核（`/project-run` 第4步）尚未進行，待 coordinator 觸發
- 上一輪（reorganize-checklist）遺留的「其他腳本專案是否自行加入checklist入口指標」
  待裁示事項，本次未處理，狀態不變

---

## 2026-09-28 — Nikke session 把方法論1-8萃取成 command 檔案

**背景**：使用者在 Nikke session 要求把本專案裡「關於流程和規範」的部分（方法論1-8，不含Pattern類bug知識）寫成一份 command，方便日後直接引用而不用每次都讀完整的方法論章節。

**做了什麼**：Nikke session 新增 `commands/sikulix-maintain-method.md`，把方法論1-8各自濃縮成「規則＋為什麼＋例外」的精簡版本，每條結尾都指回本檔案（`agent/PROJECT.md`方法論N）查完整推導/真實案例——**本檔案的方法論1-8內容本身沒有被刪減或搬移，command檔案是萃取出的可執行摘要，不是取代**。Pattern類內容（bug症狀/根因/診斷）維持只留在本專案，不進command。

**產出**：`commands/sikulix-maintain-method.md`（新檔），本專案 `agent/PROJECT.md` 未變動

**未完成 / 交棒**：command檔案內容如果之後方法論本身有修訂（新增方法論9、既有方法論內容更正），要記得回頭同步更新 command 檔案對應章節，避免兩份文件漂移。

---

## 2026-10-01 — 新增 known-good 快照規則

**目標**：使用者要求 agent 動手改腳本前，一律先保留「能完整跑完」的原版，避免改壞來不及修、耽誤每日任務。
**做了什麼**：新增 `sop-known-good-snapshot.md`（快照資格＝有 log 證明跑完、位置 `D:\GameKnownGood\`、Step 0 指令、還原指令、時限內不部署未驗證改動）；`agent/AGENT.md` 硬性規則新增第 5 條；`requirements-raw.md` 補原話。
**未完成**：Step 0 指令尚未實際執行驗證（只確認路徑與大小：Nikke.sikuli 3.5M、libs 15M）；`INDEX.md` 檔案地圖、`commands/sikulix-maintain-checklist.md` 尚未加入口；其他腳本專案（nikke/gf2/pokecard）AGENT.md 依規則2不代改，建議各自加指標。

## 2026-10-23 sop-default-fix-flow 補「另建 XxxNew（state flow）」做法
- 目標：把 Nikke SimulationRoomQuickNew 的做法沉澱進方法論（原本只有 item 有記錄，method 資料夾沒有）。
- 做了什麼：`sop-default-fix-flow.md` 新增一節（拆步驟／check 與 action 定義／失敗路徑截圖／獨立測試腳本單跑／判讀）與三條已知環境雷。
- 產出：上述檔案；案例細節仍在 `nikke/items/todo-2026-10-23-simulationroom-buff-select-dialog-stuck.md`。
- 未完成：SimulationRoomQuickNew 尚未補失敗路徑截圖、增益效果彈窗處理未驗證（觀察期中）。

## 2026-10-24 補規則：改 .py 前後關編輯器
- 起因與規則見 sop-default-fix-flow.md「改 .py 前後要關編輯器」。事實：10-24 20:52 `Nikke.py` 被使用者編輯器存檔蓋掉 New 函式與接線，已從對話紀錄還原，未驗證。

## 2026-10-24 新增規則：偵測截圖用完就拔
- 使用者裁示：查問題加的檢查截圖（CapturePic）不再需要就要從 .py 拿掉，避免耗空間與效能。已寫入 sop-default-fix-flow.md 流程 7.5 與獨立小節。
- 目前待拔：Nikke.py Balalink 的 `_BalalinkLoginDialog`（取得 Facebook／確認樣板後）、SimulationRoomQuickNew 的 `_SimNew*Fail`（觀察期後依 item 決定）。

## 2026-11-03 新增步驟 6A 重複片段檢查
- 使用者要求 /game-fix 加檢查重複片段可抽 function。新增流程 6A、檔案地圖列、工具 work-script/sikulix-dup-check/dup-check.ps1（唯讀；PS5.1 需 UTF-8 BOM）。Nikke.py 實測回報 12+ 組（如 BuyPVP/BuyJunk 11 行、FrontlineBaseGetHeartNew/New2 16 行）；未改任何遊戲程式。

## 2026-11-12 新增硬性規則 10：逾時只能重試，不能跳過
- 起因：使用者看到 `mail_receive timeout -> STATUS_EXIT` 後明講「我接受逾時重試，不接受逾時跳過」，要求 game-fix 內建；查 `SKILL.md`／`references/` 皆無此規則（只有方法論3「不要靠延長 timeout 當修法」，方向不同）。
- 做了什麼：`SKILL.md` 硬性規則加第 10 條（出口須是復原後重試、不得 STATUS_EXIT／略過；本函式內違規一併改、他處只記 item；重試須有升級終點並在 item 寫明鎖佔用風險；不是禁止縮短等待）；流程步驟 1 加「列出函式與呼叫鏈內所有 timeout 出口」的檢查。
- 套用第一個案例：PokeCard `handle_daily_get`／`handle_daily_reward`／`handle_mail_receive` 三個逾時分支，見 pokecard `items/todo-mail-receive-unswipeable-promo-pack.md` 2026-11-12 實作記錄。
- 未做：沒有回頭掃 Nikke／GF2 的 timeout 出口（下次動到該函式時才依規則 10 檢查）。
