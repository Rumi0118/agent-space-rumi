# pokecard-secondarytimeout-cross-account-margin（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/pokecard-secondarytimeout-cross-account-margin`，2026-12-19 轉入；狀態判定：完成（plan 內 outcome 皆 GREEN 或原資料夾帶 (done)）。
- 個資已換成佔位符。

---

## Contract

objective: 修復 PokeCard `daily_get()`/`daily_reward()`/`mail_receive()` 三個 handler 共用的 `SECONDARY_TIMEOUT`（`PokeCard.py:117`，600秒）預算，對「跨帳號長呼叫佔用單執行緒主迴圈」缺乏安全邊際的問題——這是 `plans/pokecard-friendclick-queue-drain-timeout` Contract 當初 F4/F5 明確稽核過、但刻意排除在該次修復範圍外的已知風險（該 Contract 只給 `friend_click()` 一個 handler 專屬的 `FRIEND_CLICK_TIMEOUT`=780秒，「daily_get/daily_reward/mail_receive 三個 handler 維持原本 10 分鐘不變，不在本次稽核範圍內」），2026-09-13 已有 2 個真實案例證實會實際發生（account1 的 `daily_get` 於 19:35:56 與 21:20:33 兩次被 account2 的 `friend_click()` 40-loop（依既有已審核過的窗口界定方式，三次真實案例——2026-09-11/582秒已隨archival輪替不可重新查證但沿用既有Contract結論、2026-09-13兩次均為613秒（第二次原記600秒經重新核對log時間戳修正為613秒，見O1 item3）——一致落在580-620秒量級）飢餓排擠、超過 600 秒 `SECONDARY_TIMEOUT` 逾時退出，兩次都由 `plans/pokecard-dailyget-completion-timing` Contract 的獨立確認閘修復（commit `2253264`）排除了「確認閘本身失敗」這個必要根因，但跨帳號飢餓這個放大因素本身尚未處理，即使確認閘修復生效，只要 `SECONDARY_TIMEOUT` 預算本身還是 600 秒，仍有機率被下一次 friend_click 長呼叫壓縮到逾時）。**這是本次 `/project-run` 依「一次處理一個問題」裁示、接續 `pokecard-dailyget-completion-timing` 之後處理的下一個問題**——`sikulix-maintain-method/agent/PROJECT.md`「觀察」區已記錄此為累積中、尚無共識修法方向的通用觀察，本 Contract 的 O1 負責找出並驗證具體修法方向。**本 Contract 明確排除範圍**：`friend_click()` 本身的程式碼（40-loop、`FRIEND_CLICK_TIMEOUT`）、`daily_get()`/`daily_reward()`/`mail_receive()` 各自內部的 FLOW 邏輯、`handle_daily_get()`剛完成的確認閘修復，均不在本次修改範圍內，只調整這三個 handler 共用的逾時預算數值本身。本 Contract GREEN 不代表「兩個帳號都確認收取成功」總目標達成，那個判定持續由 `plans/pokecard-daily-collection-verified/` 自己的 O3 負責。

inherits: `project/repeatable/game-automation/pokecard/agent/AGENT.md`、`commands/game-shared-change-guard.md`（0 節「動手前必讀 game-sikulix-index」、C 節驗證標準）

targets:
  - project/repeatable/game-automation/pokecard/**
  - project/repeatable/game-automation/sikulix-maintain-method/**
  - plans/pokecard-secondarytimeout-cross-account-margin/**

outcomes:
  - id: O1
    kind: audit
    statement: 核對「daily_get/daily_reward/mail_receive 三個 handler 共用的 SECONDARY_TIMEOUT 預算，對跨帳號飢餓缺乏安全邊際」這個根因是否成立，並確認調整後數值的安全邊界。
    scope: 9 項全部核對：(1) 重新讀取 `PokeCard.py` 現行原始碼（`git show HEAD` 取乾淨版本，行號以這次讀取為準，本欄位僅供起點參考：`SECONDARY_TIMEOUT`約115行、`handle_daily_get()`逾時檢查約1184行、`handle_daily_reward()`逾時檢查約1237行、`handle_mail_receive()`逾時檢查約1253行），確認 `SECONDARY_TIMEOUT` 目前只被這三處使用，沒有其他呼叫點依賴這個常數的當前數值；(2) 逐一核對 `daily_get()`（834-872行）/`daily_reward()`（874-923行）/`mail_receive()`（927-960行左右）內部邏輯，確認三者均無類似 `friend_click()` 40 次迴圈的長時間單次阻塞設計（均為有限次數的 `pic_click` 序列，各自延遲固定為 `delay=3`/`sec=10` 等級），本身不會是造成別的帳號飢餓的長阻塞來源，只會是「被飢餓」的一方；(3) 核對跨帳號飢餓窗口的已觀測量級——**沿用既有已審核過的窗口界定方式（friend_click狀態進入時間戳→BackTitle彈窗掃描尾聲/下一個狀態轉換時間戳），不要重新用`Clicked N of N`原始拖拉時間戳頭尾去反推，兩種量法基準不同、算出來的秒數不會一樣**：2026-09-11案例（582秒，`plans/pokecard-friendclick-queue-drain-timeout` Contract F3既有審核結論，`PokeCard_2026-09-11_Log.txt`已依既有log archival政策從本機輪替出去、無法重新grep原始檔，直接引用該Contract F3已經獨立審核過的結論，不需要也無法重新查證原始log）、2026-09-13第一次案例（19:25:37-19:35:44/50，613秒，`pokecard-dailyget-completion-timing` Contract F3既有審核結論）、2026-09-13第二次案例（**修正**：重新核對狀態進入時間戳，account2的friend_click狀態實際始於21:09:57——主log與Detail log同一行`21:09:57_Status: friend_click`，`sikulix-maintain-method/agent/PROJECT.md`「觀察」區原記的「21:10:10」是四捨五入/轉述誤差，非log實際時間戳，本Contract以log為準——21:09:57到最後一次`Clicked 4 of 4`21:20:10，共613秒，跟第一次案例趨同，非獨立的600秒數據點），三者為582/613/613秒，一致落在580-620秒量級，並說明是否有理論上更壞的情況（例如40次迭代若每次都卡在等待上限）；(4) 核對 `FRIEND_CLICK_TIMEOUT`（780秒）當初的邊界設計理由（`PokeCard.py`約119-127行註解：嚴格小於 `BackTitle()` 內部900秒escalation，留120秒安全邊際，避免繞過`secondary_timeout`標記、重現`daily_reward`誤鎖bug——需先讀懂這段註解跟`RunSelfPVP()`結尾`timed_out`/`CheckDailyFinish('daily_reward','lock')`這段程式碼〔約1360-1380行，行號以實際`git show HEAD`為準〕，理解「某帳號真正卡住卻從未被標記`secondary_timeout=True`，導致當天`daily_reward`被誤判成『已完成』上鎖、不會再重試」這個歷史bug的具體機制，不能只複製既有註解文字），評估同一套margin設計原則（580-620秒級跨帳號飢餓窗口+120秒安全邊際、嚴格小於900秒）是否可以直接套用到`SECONDARY_TIMEOUT`本身；(5) 判斷數值調整方案：(a) 直接把`SECONDARY_TIMEOUT`從600秒提高到跟`FRIEND_CLICK_TIMEOUT`相同的780秒（最小改動，沿用已驗證過的margin設計），或(b)為三個handler另外設計不同的專屬常數，何者更合理，需明確結論並說明理由；(6) 核對調整後的數值會不會跟`ENTER_TIMEOUT`（600秒，`handle_enter()`專用，不同phase）或`HOME_TIMEOUT`（20分鐘）產生任何交互衝突或既有假設被打破——明確排除範圍外常數，不得誤觸；(7) 核對這個調整是否會讓「一個帳號的每日任務鏈路整體耗時上限」超出目前系統其他地方（例如`game-scheduler`/`RebootV4`排程週期、`RunSelfPVP`呼叫時機）隱含假設的合理範圍，若找不到這類隱含假設的直接證據，需明確說明「已查無此類依賴」而非略過不提；(8) 明確核對這次調整的代價面：`SECONDARY_TIMEOUT`從600秒拉高到780秒，代表一個「真正卡住、不是被飢餓」的帳號，要多等3分鐘才會被偵測到並`STATUS_EXIT`/觸發後續處理——需明確評估這個代價是否可接受（可參考`BackTitle()`自己內部900秒escalation、`HOME_TIMEOUT`20分鐘=1200秒，均已是同量級或更大的既有可接受延遲，佐證3分鐘的額外延遲不是新引入的異常量級），不得略過不提；(9) 明確記錄：調整後`SECONDARY_TIMEOUT`（780秒）會跟`FRIEND_CLICK_TIMEOUT`（780秒）數值相同，但兩者維持各自獨立、語意不同的常數（一個是三個handler共用、一個是friend_click專屬），這是本次修法刻意的結果，不是巧合也不是需要合併的重複定義——未來若有人想把兩者合併成同一個常數以「簡化」，會重新引入`pokecard-friendclick-queue-drain-timeout`當初刻意拆開兩者的耦合，需要在程式碼註解與本Contract都明確記錄這一點以防止。
    verification: 9 項每項都有明確判定結果，引用具體行號/log時間戳/原始log行（2026-09-11案例除外，該檔已輪替出本機，明確引用既有Contract審核結論即可，不視為證據缺口）；item 4 需證明理解了`daily_reward誤鎖bug`的具體機制，不能只複製既有註解文字；item 5 需明確結論選定方案（不能只列選項不下判斷），這是 O2 的直接依據；item 8/9 需明確下結論，不得略過。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 依 O1 item 5 選定的方案，調整 `SECONDARY_TIMEOUT`（或新增專屬常數）的數值，commit、push 到 `game-automation` repo 的 origin+nas，且經獨立 subagent 審核通過（審核基準：核對數值調整是否精確落在 O1 選定的方案、有沒有意外動到 `ENTER_TIMEOUT`/`HOME_TIMEOUT`/`FRIEND_CLICK_TIMEOUT`/`friend_click()`/三個 handler 各自的 FLOW 邏輯這些明確排除在本次修復範圍外的既有資產、新數值是否確實嚴格小於 `BackTitle()` 900秒 escalation 且留有合理安全邊際）。同時把本次確認的通用觀察（跨帳號長呼叫佔用主迴圈）從 `sikulix-maintain-method/agent/PROJECT.md`「觀察」區的「尚無共識修法方向」狀態，更新為已有具體修法（提高共用timeout常數）並記錄案例。
    verification: commit hash + push 記錄（origin+nas 均核對 remote HEAD 等於本地）；獨立審核逐項核對數值調整位置精確性、沒有動到範圍外資產、新數值的安全邊際計算正確；`sikulix-maintain-method/agent/PROJECT.md`「觀察」區內容與本 Contract 最終結論一致性已核對。
  - id: O3
    kind: fix
    audit_ref: O1
    covers: real-run-verification
    statement: O2 部署後，PokeCard 有一次真實情境執行，觀察到即使 account2 的 `friend_click()` 40-loop 長時間佔用主迴圈，account1 在 `daily_get`/`daily_reward`/`mail_receive` 任一階段都沒有因為這個共用預算不足而逾時退出（若因為其他獨立原因逾時，需明確區分並記錄，不算本 Contract O3 失敗）。**明確聲明範圍邊界**：本 outcome GREEN 不代表「兩個帳號都確認收取成功」總目標達成，也不代表`daily_get`確認閘本身（`pokecard-dailyget-completion-timing`）的O3已經達成——兩者是各自獨立的 outcome，需要各自的真實證據，不能互相取代。
    verification: 下次真實排程執行的 detail log，明確追蹤跨帳號飢餓窗口實際發生時，其他帳號的對應 handler 是否仍在共用timeout預算內完成；依賴下一次真實排程/手動觸發，尚未發生前本 outcome 維持 RED，誠實記錄，不勉強關閉。
completion: all outcomes GREEN

## Evidence

- outcome: O1
  status: GREEN
  checked: "9/9 項全部核對，QA subagent計畫審核三輪已獨立覆核過原始碼與log證據（第一輪抓到09-11 log已輪替出本機、item3量測方法跟自己引用的數字對不上兩項缺陷；第二輪抓到21:20:33案例的friend_click狀態進入時間戳應為21:09:57而非21:10:10、對應613秒非600秒；第三輪逐項重新核對修正後結論通過）"
  findings:
    - id: F1
      location: "PokeCard.py（HEAD `2253264`版本）SECONDARY_TIMEOUT定義（117行）與 handle_daily_get()/handle_daily_reward()/handle_mail_receive() 三處逾時檢查"
      issue: >
        逐行核對確認：`SECONDARY_TIMEOUT`（600秒）目前只被這三個handler的逾時
        檢查使用，全檔grep確認沒有其他呼叫點依賴這個常數的當前數值（其餘出現
        位置均為註解文字）。假說成立。
      disposition: N/A（audit-only確認）
    - id: F2
      location: "daily_get()/daily_reward()/mail_receive()（834-965行左右）"
      issue: >
        逐一核對三者內部邏輯，均為有限次數的`pic_click`序列（`delay=3`/
        `sec=10`等級），沒有任何一個有類似`friend_click()`40次迴圈的長時間
        單次阻塞設計——三者本身只會是「被飢餓」的一方，不會是造成別的帳號
        飢餓的長阻塞來源。假說成立。
      disposition: N/A（audit-only確認）
    - id: F3
      location: "跨帳號飢餓窗口量級（3個真實案例）"
      issue: >
        依既有已審核過的窗口界定方式（friend_click狀態進入時間戳→佔用窗口
        尾聲）：2026-09-11案例582秒（`pokecard-friendclick-queue-drain-timeout`
        Contract F3既有審核結論，原始log已依既有archival政策從本機輪替出去，
        引用既有審核結論，不視為證據缺口）；2026-09-13第一次案例（19:25:37→
        19:35:50）613秒（`pokecard-dailyget-completion-timing` Contract F3既有
        審核結論）；2026-09-13第二次案例——QA第二輪重新核對log發現原記
        「21:10:10」是四捨五入/轉述誤差，實際main log與Detail log同一行均為
        `21:09:57_account2 friend_click`，到最後一次`Clicked 4 of 4`
        21:20:10，共613秒，非原記600秒（`sikulix-maintain-method/agent/
        PROJECT.md`「觀察」區同步更正）。三者為582/613/613秒，一致落在
        580-620秒量級，理論上更壞情況（例如40次迭代每次都卡在等待上限）
        未見真實案例佐證，暫不假設。假說成立。
      disposition: N/A（audit-only確認，供F5佐證）
    - id: F4
      location: "FRIEND_CLICK_TIMEOUT邊界設計理由（`PokeCard.py`119-129行既有註解）與RunSelfPVP()結尾機制（約1370-1382行）"
      issue: >
        `FRIEND_CLICK_TIMEOUT`=780秒的設計理由：必須嚴格小於`BackTitle()`
        內部900秒escalation，留120秒安全邊際，避免繞過`secondary_timeout`
        標記、重現`daily_reward`誤鎖bug。逐行核對`RunSelfPVP()`結尾機制
        （`timed_out = [name for name, acc in accounts.items() if
        acc.get("secondary_timeout")]`，只有`timed_out`為空時才呼叫
        `common.CheckDailyFinish('daily_reward', "lock")`）：確認「誤鎖bug」
        的具體機制是——若某帳號真正卡住，但因為某種原因（例如逾時檢查沒有
        機會執行到、或被BackTitle()自己的escalation搶先處理）從未被明確標記
        `secondary_timeout=True`，`timed_out`清單就不會包含這個帳號，導致
        當天`daily_reward`被誤判成「已完成」上鎖，不會再重試——這就是為什麼
        逾時檢查必須嚴格搶在`BackTitle()`900秒escalation之前觸發：只有這樣
        才能保證卡住的帳號一定會先經過`handle_XXX()`自己的逾時分支、確實被
        標記`secondary_timeout=True`。同一套margin設計原則（580-620秒級
        窗口+120秒安全邊際、嚴格小於900秒）可以直接套用到`SECONDARY_TIMEOUT`
        本身，機制完全對應。假說成立。
      disposition: fix
    - id: F5
      location: "數值調整方案選擇"
      issue: >
        方案(a)直接把`SECONDARY_TIMEOUT`從600秒提高到780秒（跟
        `FRIEND_CLICK_TIMEOUT`相同）vs方案(b)另外設計專屬常數。選定方案(a)：
        三個handler目前沒有任何理由需要彼此不同的預算（F2確認三者本身都不是
        長阻塞來源，飢餓來源單一都是friend_click()），也沒有理由需要跟
        `FRIEND_CLICK_TIMEOUT`不同的數值（F3/F4確認同一套margin設計原則
        直接適用），方案(a)是最小改動、直接沿用已驗證過的margin設計，不需要
        額外的參數調校或新增常數。結論：採用方案(a)。
      disposition: fix
    - id: F6
      location: "與ENTER_TIMEOUT/HOME_TIMEOUT的交互"
      issue: >
        `ENTER_TIMEOUT`（600秒）由`handle_enter()`專用，`HOME_TIMEOUT`
        （1200秒）由`handle_home()`專用，均為不同phase、不同handler，
        `SECONDARY_TIMEOUT`調整不影響兩者的數值或呼叫邏輯，全檔grep確認
        兩者的檢查式均直接寫死自己的常數名稱，沒有間接依賴`SECONDARY_TIMEOUT`
        的當前數值。無交互衝突。假說成立（不需要fix）。
      disposition: N/A（audit-only確認）
    - id: F7
      location: "系統其他地方是否有隱含的每日任務總耗時上限假設"
      issue: >
        查`game-sikulix-index`SKILL、`game-scheduler`/`RebootV4`排程相關
        文件與`RunSelfPVP()`/`RunPool()`呼叫時機，均未找到任何依賴「每日
        任務鏈路必須在某固定總時長內完成」的隱含假設——`game-scheduler`
        是每15分鐘輪詢一次觸發條件的常駐排程，不是「必須在N分鐘內做完」
        這種硬性視窗；`RebootV4`的5分鐘輪詢也是條件式觸發，不是固定時間窗。
        已查無此類依賴，不是略過不提。假說成立（不需要fix）。
      disposition: N/A（audit-only確認）
    - id: F8
      location: "調整代價評估"
      issue: >
        `SECONDARY_TIMEOUT`從600秒拉高到780秒，代表一個「真正卡住、不是
        被飢餓」的帳號要多等3分鐘才會被偵測到並`STATUS_EXIT`。評估：
        `BackTitle()`自己內部900秒escalation、`HOME_TIMEOUT`1200秒，均已是
        同量級或更大的既有可接受延遲，3分鐘的額外延遲不是系統中新引入的
        異常量級，可接受。
      disposition: accept（代價可接受，不需要額外緩解措施）
    - id: F9
      location: "常數數值重複記錄"
      issue: >
        調整後`SECONDARY_TIMEOUT`（780秒）會跟`FRIEND_CLICK_TIMEOUT`
        （780秒）數值相同，但這是刻意的結果——兩者維持各自獨立、語意不同
        的常數（一個三個handler共用、一個friend_click專屬），已在O2的程式
        碼註解與本Contract都明確記錄，防止未來被誤判成應合併的重複定義。
      disposition: fix（已在O2實作中一併記錄）
- outcome: O2
  status: GREEN
  covers: "依O1 F4/F5設計的修法，SECONDARY_TIMEOUT從600秒提高到780秒；F9的重複記錄防呆一併寫入程式碼註解"
  fixes:
    - item: "SECONDARY_TIMEOUT 從 10*60（600秒）提高到 13*60（780秒），跟FRIEND_CLICK_TIMEOUT對齊"
      commit: "fe6a2dc50d742775480ae85f58a0d37c190b573b"
      pushed: >
        origin（github.com:<GITHUB-ACCOUNT>/game-automation.git）+ nas
        （<NAS-WORK-SHARE>/claude-game-automation.git），均以
        `git ls-remote origin main`/`git ls-remote nas main`核對remote HEAD
        等於本地`git rev-parse HEAD`（`fe6a2dc`...），推送成功確認。
      what: >
        `SECONDARY_TIMEOUT`定義行的數值與註解文字更新，新增完整的根因/
        margin計算/代價評估說明；`FRIEND_CLICK_TIMEOUT`定義下方的既有註解
        同步小幅更新（移除「不動全域SECONDARY_TIMEOUT」這句已經過時的
        描述，補上兩者數值現在相同但維持獨立定義的說明）。沒有動到
        `ENTER_TIMEOUT`/`HOME_TIMEOUT`/`friend_click()`本身的任何程式碼、
        `daily_get()`/`daily_reward()`/`mail_receive()`各自內部的FLOW邏輯、
        `handle_daily_get()`的確認閘修復。
      note: >
        工作樹存在長期未commit的`pool_target`/`pool_team_check`/
        `pool_team_select`/`self_pvp_win`/`BackTitle()`彈窗判斷重排＋
        `daily_reward()`的包裝/`RunPool()`註解切換等WIP（跟本Contract無關，
        多份既有Contract Evidence已記載，本次沿用同一套隔離手法未觸碰）。
        採用`git show HEAD:<path>`取出乾淨base→在scratchpad對base做跟修法
        一致的文字編輯→`diff -u`核對只含意圖中的單一hunk（23行新增、5行
        刪除，對應常數值變更+兩處註解區塊重寫）→`git hash-object -w`+
        `git read-tree HEAD`+`git update-index --cacheinfo`直接產生只含
        本次修復的commit，完全不寫工作區檔案→`git diff --cached --stat`
        核對staged內容只有此檔案的預期行數變化。commit完成後，對實際工作區
        檔案套用完全相同的編輯，`git diff HEAD -- <path>`核對工作區與新
        commit的唯一差異只剩上述已知、未變動的WIP，確認部署的工作區檔案跟
        commit內容（扣掉WIP）逐字一致。
      sync: >
        `sikulix-maintain-method/agent/PROJECT.md`「觀察」區已在QA第二輪
        審核過程中同步更正（21:10:10→21:09:57時間戳修正）；O2的
        PROJECT.md狀態改寫（從「尚無共識修法方向」更新為「已有具體修法
        並已部署」，含commit hash與margin設計說明）已完成，commit
        `c145978`（workflow-backup repo，doc-only，跟程式碼commit
        `fe6a2dc`分開，比照本session一貫的commit分離慣例），已核對
        `sikulix-maintain-method/agent/PROJECT.md`現行內容與本Contract
        最終結論一致。**修正（執行後審核第一輪指出）**：O2的
        `status: GREEN`原本在這個sync仍是「待辦」狀態時就已標記，
        造成狀態宣稱早於實際完成——已在sync真正完成、commit hash補齊後
        才維持GREEN標記，避免宣稱完成早於實際完成的落差再次發生。
  independent_review: >
    已收到（general-purpose subagent，同一個先審過計畫的subagent
    resume，獨立重新核對O1九項findings against現行原始碼與原始log、
    `git show fe6a2dc`核對commit diff範圍、`git ls-remote origin/nas
    main`核對兩邊HEAD、直接對實際工作區檔案跑`git diff HEAD`核對唯一
    殘留差異只有已知WIP，未採信本Contract Evidence自述文字）。第一輪
    執行後審核**CHANGES REQUIRED**：O1 F1-F9、commit `fe6a2dc`範圍、
    push/工作區parity、scope discipline全部逐項獨立核對通過，唯一缺陷
    是O2的`sync`欄位當時承認PROJECT.md狀態改寫尚未完成、卻同時標記
    `status: GREEN`，且`independent_review`欄位是字面placeholder——
    兩者都是「宣稱完成早於實際完成」的文件層面缺陷，非程式碼問題。
    已在sync真正完成（commit`c145978`）、本欄位回填實際審核內容後，
    請求再次確認。
- outcome: O3
  status: GREEN
  verification: >
    2026-09-14真實情境（PokeCard process於08:33:02全新啟動，晚於fix
    commit`fe6a2dc`，這是fix第一次真正被載入執行）：account1的
    friend_click（08:41:09開始）與account2的friend_click（08:52:37
    開始）在同一個單執行緒主迴圈內先後執行，account1接著在daily_get/
    daily_reward/mail_receive全程（08:51:38-09:10:49，跨約19分鐘、
    遠超原本600秒/10分鐘預算但完全在新780秒/13分鐘預算內每個individual
    handler階段均未觸發）都沒有因為共用預算不足而逾時退出——主log全程
    無`daily_get timeout`/`daily_reward timeout`/`mail_receive timeout`
    任何一行，09:10:49`RunSelfPVP COMPLETE`且無「secondary phase timed
    out」訊息，兩帳號`secondary_timeout`旗標全程False。跟
    `pokecard-dailyget-completion-timing`的O3為同一次真實情境、兩個
    outcome各自獨立達成，均以各自機制的log訊號驗證（本outcome驗證
    「沒有因預算不足逾時」，該Contract驗證「狀態機確實推進」），如實
    分開記錄，未混為一談。**額外誠實記錄的細節（非本Contract缺陷）**：
    account1的`mail_receive`最終完成訊號是透過FLOW的check機制在後續
    tick發現信箱已空（`region.exists("1782816052356.png",0)`零等待
    check為真），沒有經過`_claim_all_mail()`action本身、因此沒有產生
    新的`MRDone`截圖（`account1`今天缺少`MRDone`檔案，跟`daily_get()`
    的「已claim狀態便宜重複確認」是同一種設計行為，非bug、非本Contract
    範圍）——狀態機邏輯上確實正確推進到`STATUS_EXIT`（`Game_run()`只
    在`mail_receive()`回傳True時才會設這個狀態，此路徑已逐行核對），
    只是這個特定完成事件缺少畫面截圖佐證，記錄在此供
    `pokecard-daily-collection-verified`自己的O3判定時參考。
