# pokecard-completion-screenshot-reliability（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/pokecard-completion-screenshot-reliability`，2026-12-19 轉入；狀態判定：plan 內有 RED outcome，未完成。
- 個資已換成佔位符。

---

## Contract

objective: 修復 PokeCard `daily_get()`/`mail_receive()` 的完成截圖（`DGDone`/`MRDone`）只在「FLOW action 真的被觸發」這條路徑上才會拍、在「FLOW check 這次tick一進來就已經為真、action 完全沒被呼叫」這條路徑上會被靜默跳過的問題——2026-09-14 08:33-09:11 真實情境（`pokecard-dailyget-completion-timing`/`pokecard-secondarytimeout-cross-account-margin` 兩份 Contract 的 O3 真實驗證當次）直接證實這個缺口：account1 的 `mail_receive()` 最後一次真正呼叫 `_claim_all_mail()` 那次（09:10:46）回傳 False（`ClaimAllMail fail`），下一次 tick（09:10:48-49）`run_flow()` 的 `detect_stage()` 發現 `ClaimAllMail` 步驟的 check（`region.exists("1782816052356.png",0)`，畫面上「沒有可領取的道具」這個遊戲原生標記）已經為真，`action` 完全沒被呼叫，函式仍正確回傳 `True`、狀態機仍正確推進到 `STATUS_EXIT`——但因為截圖是寫在 `action`（`_claim_all_mail()`）內部，這次真正的完成事件完全沒有留下 `MRDone` 截圖；同一份真實情境裡，兩帳號的 `daily_get()` 也都沒有留下今天的 `DGDone`（機制相同：`ClaimFreeDailyGift` 步驟的 check 一進來就為真，`_claim_free_gift()` 這個 action 沒被呼叫）。這個缺口直接影響使用者原始「兩個帳號都確認收取成功才算完成」這個判定的可驗證性——`agent/AGENT.md` 規則8要求「腳本自報成功不算數，需要遊戲畫面等效證據」，若證據本身可能因為完成路徑不同而消失，即使系統實際上真的成功了，也無法可靠地被驗證，這正是使用者最新裁示「放不放寬標準都只是過程，實際上兩個帳號都確認收取成功才算完成」所指出的、不該迴避的根本問題——不是去放寬 `plans/pokecard-daily-collection-verified/` 的驗收文字，而是讓證據本身變得可靠。**本 Contract 明確排除範圍**：`daily_reward()` 不在本次修復範圍內——`daily_reward()` 的 `ClaimAllRewardTracks` 步驟的 check 是 `acc.get("daily_reward_claimed")` 這個**軟體旗標**，不是像 `daily_get()`/`mail_receive()` 那樣的**真實畫面標記**（`region.exists(...)`），這個旗標只會在 `_claim_all_reward_tracks()`（action）內部真的點到領取鍵那一刻被設成 `True`、跟拍照是同一個原子事件，同一天內若這個旗標已經是 `True`，代表更早的某次呼叫已經拍過 `DRClaim` 了，不存在「完成但沒拍到」這個缺口；反過來說，若把截圖硬搬到「check 為真」這個時間點，會在旗標為 True 但畫面實際上早已離開成功提示（甚至可能已經被 `BackTitle()` 導回標題）的情況下，拍下一張**不代表任何實際完成瞬間**的誤導性截圖——這比現狀（有時沒拍到）更糟，`daily_reward()` 維持不動。`friend_click()`/`handle_daily_get()`/`handle_mail_receive()` 的狀態機邏輯、確認閘、`SECONDARY_TIMEOUT`/`FRIEND_CLICK_TIMEOUT` 常數均不在本次修改範圍內，只調整 `DGDone`/`MRDone` 截圖的觸發時間點。本 Contract GREEN 不代表「兩個帳號都確認收取成功」總目標達成，那個判定持續由 `plans/pokecard-daily-collection-verified/` 自己的 O3 負責——但本 Contract 的目的正是讓那個判定未來能夠被可靠驗證。

inherits: `project/repeatable/game-automation/pokecard/agent/AGENT.md`（規則8）、`commands/game-shared-change-guard.md`（0 節「動手前必讀 game-sikulix-index」、C 節驗證標準）

targets:
  - project/repeatable/game-automation/pokecard/**
  - project/repeatable/game-automation/sikulix-maintain-method/**
  - plans/pokecard-completion-screenshot-reliability/**

outcomes:
  - id: O1
    kind: audit
    statement: 核對「`daily_get()`/`mail_receive()` 完成截圖只在 action 路徑觸發、check-已為真路徑會被跳過」這個根因是否成立，並確認修法不會引入誤導性截圖或跟 `BackTitle()` 導航時序衝突。
    scope: 8 項全部核對：(1) 重新讀取 `PokeCard.py` 現行原始碼（`git show HEAD` 取乾淨版本），逐行核對 `daily_get()`（約834-885行）與 `mail_receive()`（約945-990行左右，行號以此次讀取為準）現行結構，確認 `DGDone`/`MRDone` 的 `common.CapturePic()` 呼叫目前都在各自的 action 函式（`_claim_free_gift()`/`_claim_all_mail()`）內部、且都是「這個 action 這次真的被呼叫且真的點到/確認到」才會執行到的分支；(2) 逐行核對 `common.run_flow()`（`libs/common.py:735-762`）與 `common.detect_stage()`，確認「FLOW 某步驟的 check 在這次呼叫一開始就為真」時，`for i in range(idx+1, len(FLOW))` 會跳過該步驟（乃至更早步驟）的 action，即使函式整體仍正確回傳 True/False，action 內部的任何副作用（含 CapturePic）都不會執行；(3) 核對 `daily_get()`/`mail_receive()` 各自 FLOW 裡跟截圖缺口相關的那個 check（`ClaimFreeDailyGift`: `region.exists(Pattern("1780563047420.png").similar(0.80),0)`；`ClaimAllMail`: `region.exists("1782816052356.png",0)`）都是**真實畫面標記**（不是軟體旗標），確認在這個 check 為真的當下拍照，畫面上確實會顯示對應的完成狀態（「已兌換」／「沒有可領取的道具」），不是任意畫面——**item 6 的`daily_get()`修法最終就是直接沿用這裡驗證過的同一個`region.exists(Pattern("1780563047420.png").similar(0.80),0)`零等待被動核對當拍照觸發點，不是另外接到會點擊的`pic_click()`身上，兩者需明確對應一致**；(4) 對照核對 `daily_reward()`（約890-935行）的 `ClaimAllRewardTracks` 步驟 check 是 `acc.get("daily_reward_claimed")`（軟體旗標，非畫面標記），論證這個旗標跟同一個 action 內的 `CapturePic` 呼叫是同一個原子事件（旗標從 False 變 True 的那一刻就是拍照的那一刻），因此 `daily_reward()` 不存在同樣的截圖缺口，維持排除在修復範圍外，且若對 `daily_reward()` 比照套用同樣修法（在 check-為真時拍照）反而會有拍到「旗標已 True 但畫面早已跳開成功提示」這種誤導性截圖的新風險，需明確結論這個排除判斷；(5) 逐行核對兩個函式各自完成路徑上「拍照這一刻之前」是否有任何會導致畫面跳轉的動作已經執行過——**`daily_get()`不能只看trailing check本身，必須連同`_claim_free_gift()`內部的`BackTitle(acc)`一起核對**：`_claim_free_gift()`（action-taken路徑）在`step2`/`step3`成功後，第869行左右**無條件**呼叫一次`BackTitle(acc)`（不管回傳值），這個呼叫發生在原本的`CapturePic`之後、但發生在外層trailing check**之前**——需要具體核對`BackTitle()`（`PokeCard.py:338-401`）這次呼叫實際上會不會真的導致畫面跳轉：其早退路徑是`if region.exists("1778643797854.png",0): return True`（`1778643797854.png`經QA第二輪直接開圖核對，實際是首頁中段動作列一張標示「商店/兌換處」的快速入口卡片，不是固定在畫面最底部、由5個無文字圖示組成的持久底部導覽列——用詞已更正，不影響結論），直接開啟既有截圖`Detail/192516_account1DGDone.png`／`Detail/193731_account2DGDone.png`人工核對：畫面顯示「商店/兌換處」全螢幕面板本身（大標題文字），**這張快速入口卡片並未出現在這個已展開的面板裡**——代表這個早退條件在本畫面下應為False，`BackTitle()`會往下執行它自己的已知彈窗/廣告點擊序列，但這些已知樣板圖（MUMU廣告、7個已知彈窗）均跟商店/兌換處面板的UI無關，逐一核對這些`pic_click`目標樣板圖的視覺內容跟商店/兌換處面板不重疊，判斷這些點擊在此畫面下全部會Not Found、不會真的點到任何東西；`BackTitle()`最後的10秒重新驗證（`region.exists("1778643797854.png",10)`）在停留於商店/兌換處面板期間同樣應為False，代表`BackTitle()`這次呼叫最終回傳False——但`_claim_free_gift()`完全不檢查這個回傳值，直接往下`write_log`+`return True`，執行不受影響。**結論需明確：這個BackTitle(acc)呼叫在本畫面下實質上是no-op（所有已知目標均Not Found，最終回傳False但被呼叫端捨棄），不會導致畫面真的跳轉離開商店/兌換處面板**，這解釋了為什麼現行trailing check（沿用同一個`region.exists`/`pic_click`目標）今天在生產環境持續有效——不能只憑「反正它今天有效」倒推，需要這樣逐步核對出「為什麼」；`mail_receive()`確認`run_flow()`的`recover`參數（`lambda: BackTitle(acc)`）只在detect_stage()回傳-1（未知階段）時才會被呼叫、不是每次成功都會觸發，正常完成路徑（check-已為真或action成功）完全不會呼叫到`BackTitle()`，沒有類似`daily_get()`這個需要額外核對的風險；(6) 設計具體修法：**`daily_get()`——修法改用零等待、不點擊的被動核對，不能沿用會點擊+等待3秒才回傳的`pic_click()`當拍照觸發點**（若沿用現行trailing check的`pic_click()`，會在畫面已經被點擊過、可能已經跳開之後才拍照，這正是`daily_reward()`被排除的同一種誤導性截圖風險，只是換了個位置重新引入）。具體做法：在現行`common.pic_click(Pattern("1780563047420.png").similar(0.80), sec=10, delay=3, region=region)`這行**之前**，先插入一次零等待被動核對`if region.exists(Pattern("1780563047420.png").similar(0.80), 0): common.CapturePic(...)`，原本的`pic_click(...)`那行完全不動（保留其點擊+回傳值語意不變）；同時移除`_claim_free_gift()`內的舊`CapturePic`呼叫，避免這個新增的被動核對在action-taken路徑上造成double-capture（因為新的零等待核對在action剛執行完、標記應仍可見時幾乎必定也為True）。`mail_receive()`——移除 `_claim_all_mail()` 內的 `CapturePic` 呼叫，改在 `run_flow()` 回傳 True 時無條件拍照（需要把 `return common.run_flow(...)` 改成先接回傳值、判斷為 True 才拍照再 return，同時保留原始回傳值語意不變，這裡`run_flow()`本身依賴的FLOW check已經是零等待被動核對，不需要額外處理）；(7) 核對修法不會造成同一次成功 double-capture：`daily_get()`已移除舊capture、只保留新的單一被動核對點；`mail_receive()`同理只保留一個拍照點；(8) 核對這個修法純粹是「移動拍照時間點＋改用被動核對」，沒有改變 `daily_get()`/`mail_receive()` 任何回傳值語意、狀態機推進邏輯、既有安全把關（例如 `daily_get()` 的 `BackTitle(acc)` 呼叫、`mail_receive()` 的 FLOW 步驟順序、`daily_get()`原本`pic_click()`那行的點擊動作本身）。
    verification: 8 項每項都有明確判定結果，引用具體行號、並對item 5的截圖人工核對附上具體觀察內容（不能只說「已核對」）；item 4 需明確結論 `daily_reward()` 排除在外的理由（不能只複製objective文字）；item 5 需用原始碼＋既有截圖直接核對`daily_get()`的`BackTitle(acc)`呼叫在本畫面下為什麼是no-op，不能只憑「現行行為有效」倒推、也不能只憑推測；item 6 需給出精確的修法diff設計、且明確排除沿用會點擊的`pic_click()`當拍照觸發點，這是 O2 的直接依據。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 依 O1 item 6 設計的修法，在 `daily_get()`/`mail_receive()` 實作截圖時間點調整，commit、push 到 `game-automation` repo 的 origin+nas，且經獨立 subagent 審核通過（審核基準：核對修法是否精確落在 O1 指定的兩個函式與位置、有沒有意外動到 `daily_reward()`/`friend_click()`/任何狀態機邏輯/任何常數這些明確排除在本次修復範圍外的既有資產、修法後的截圖是否確實只會在畫面真的顯示完成標記時觸發、有沒有引入double-capture風險）。
    verification: commit hash + push 記錄（origin+nas 均核對 remote HEAD 等於本地）；獨立審核逐項核對修法位置精確性、沒有動到範圍外資產、截圖觸發時機正確性；審核需明確回答「這次修改是否真的能讓 check-已為真路徑下的完成事件也留下截圖，且不會拍到誤導性內容」。
  - id: O3
    kind: fix
    audit_ref: O1
    covers: real-run-verification
    statement: O2 部署後，PokeCard 有一次真實情境執行，觀察到至少一個帳號的 `daily_get()`/`mail_receive()` 透過「check-已為真、action 未觸發」這條路徑完成時，也確實留下對應的 `DGDone`/`MRDone` 截圖（不再像 2026-09-14 那次一樣缺席）。**明確聲明範圍邊界**：本 outcome GREEN 不代表「兩個帳號都確認收取成功」總目標達成，也不要求這次剛好觸發到這條特定路徑（若這次剛好兩個函式都是透過 action 路徑完成、截圖照樣存在，屬於既有行為不受影響，記錄為「本次未觀測到該路徑，仍待下次驗證」，不算本 Contract O1/O2 失敗）。
    verification: 下次真實排程執行的 detail log 與 Detail 資料夾截圖，若觀察到 `unknown stage`/`current stage = ClaimFreeDailyGift 或 ClaimAllMail`（代表check-已為真路徑）且該次tick的daily_get()/mail_receive()回傳True，需確認同一分鐘內有對應的DGDone/MRDone檔案；依賴下一次真實排程/手動觸發且剛好觸發到這條路徑，尚未發生前本outcome維持RED，誠實記錄，不勉強關閉。
completion: all outcomes GREEN

## Evidence

- outcome: O1
  status: GREEN
  checked: "8/8項全部核對，QA subagent計畫審核兩輪已獨立覆核過原始碼、常數樣板圖內容、真實截圖（第一輪抓到daily_get()原設計把截圖掛在會點擊的pic_click()身上、重新引入daily_reward()已排除的同一種誤導性截圖風險，修正後第二輪逐項獨立重新核對通過，含直接開啟8張BackTitle()已知樣板圖＋2張真實DGDone截圖人工比對）"
  findings:
    - id: F1
      location: "daily_get()（PokeCard.py:852-890）/mail_receive()（946-1006，HEAD `fe6a2dc`版本）"
      issue: >
        逐行核對確認：`DGDone`（868行）／`MRDone`（989行）的`CapturePic`
        呼叫都在各自action（`_claim_free_gift()`/`_claim_all_mail()`）
        內部，且都是這個action真的被呼叫且真的確認到才會執行到的分支。
        假說成立。
      disposition: N/A（audit-only確認）
    - id: F2
      location: "common.run_flow()/detect_stage()（libs/common.py:735-762）"
      issue: >
        逐行核對確認：FLOW某步驟的check在呼叫一開始就為真時，`for i in
        range(idx+1, len(FLOW))`會跳過該步驟（乃至更早步驟）的action，
        即使函式整體仍正確回傳True/False，action內部的任何副作用（含
        CapturePic）都不會執行。假說成立。
      disposition: N/A（audit-only確認）
    - id: F3
      location: "ClaimFreeDailyGift/ClaimAllMail步驟的check"
      issue: >
        `region.exists(Pattern("1780563047420.png").similar(0.80),0)`／
        `region.exists("1782816052356.png",0)`均為真實畫面標記，非軟體
        旗標。直接開啟`1780563047420.png`樣板圖核對內容為「已兌換」文字
        pill，且在真實截圖`192516_account1DGDone.png`／
        `193731_account2DGDone.png`裡確實可見這段文字——確認在這個check
        為真的當下拍照，畫面上確實會顯示對應完成狀態，不是任意畫面。
        假說成立。item6的daily_get()修法最終沿用這裡驗證過的同一個
        check當拍照觸發點，兩者一致。
      disposition: N/A（audit-only確認）
    - id: F4
      location: "daily_reward()（888-944行）ClaimAllRewardTracks步驟check"
      issue: >
        `acc.get("daily_reward_claimed")`為軟體旗標，非畫面標記，且這個
        旗標只在`_claim_all_reward_tracks()`內部922行設True、緊接著926行
        `CapturePic(DRClaim)`，兩者是同一個action裡的連續行，屬同一原子
        事件——同一天內若旗標已True代表更早某次呼叫已拍過DRClaim，不存在
        「完成但沒拍到」的缺口。反過來若對daily_reward()套用「check為真
        就拍照」的同一套修法，會在旗標True但畫面實際狀態未知（甚至可能
        已被BackTitle()導回標題）的情況下拍下不代表任何實際完成瞬間的
        誤導性截圖。結論：daily_reward()明確排除在修復範圍外。
      disposition: N/A（audit-only確認，daily_reward()排除理由）
    - id: F5
      location: "daily_get()的_claim_free_gift()內部無條件BackTitle(acc)呼叫（869行）"
      issue: >
        逐步核對：`BackTitle()`（338-401行）早退條件`region.exists
        ("1778643797854.png",0)`——直接開啟該樣板圖核對，是首頁中段一張
        標示「商店/兌換處」的快速入口卡片（非固定於畫面最底部、由5個
        無文字圖示組成的持久底部導覽列）。直接開啟真實截圖
        `192516_account1DGDone.png`／`193731_account2DGDone.png`核對：
        帳號視窗顯示已展開的「商店/兌換處」全螢幕面板本身（大標題文字、
        每日禮物/道具區塊），這張快速入口卡片並未出現在這個已展開的面板
        裡——早退條件應為False。逐一開啟`BackTitle()`8個已知彈窗/廣告
        樣板圖（MUMU廣告CRIWARE標誌、房屋圖示、2個對戰中斷對話框、更新
        下載對話框、返回標題/重啟對話框、「獲得道具」橫幅、卡包通知
        提示、連線錯誤對話框、卡組選擇面板）核對視覺內容，均跟商店/
        兌換處面板的UI不重疊，這些`pic_click`呼叫在此畫面下應全部
        Not Found。最後10秒重新驗證（同一個早退樣板圖，10秒等待）在
        停留於商店/兌換處面板期間同樣應為False。結論：這個BackTitle(acc)
        呼叫在本畫面下實質上是no-op（所有已知目標均Not Found，最終
        回傳False但被`_claim_free_gift()`完全捨棄，直接write_log+
        return True），不會導致畫面真的跳轉離開商店/兌換處面板——這是
        逐步核對出的結論，不是「反正現行行為有效」的倒推。
        `mail_receive()`確認`run_flow()`的`recover`參數只在
        `detect_stage()`回傳-1時才會被呼叫，正常完成路徑完全不會呼叫到
        `BackTitle()`，沒有類似風險。
      disposition: fix
    - id: F6
      location: "修法設計"
      issue: >
        `daily_get()`：在現行trailing check的`pic_click(...)`那行**之前**
        插入一次零等待被動核對`region.exists(Pattern("1780563047420.png")
        .similar(0.80),0)`，為True才`CapturePic`，原本的`pic_click(...)`
        那行完全不動（保留其點擊+回傳值語意不變）；同時移除
        `_claim_free_gift()`內的舊`CapturePic`。`mail_receive()`：移除
        `_claim_all_mail()`內的`CapturePic`，改在`run_flow()`回傳True時
        （其本身依賴的FLOW check已經是零等待被動核對，不需要額外插入）
        無條件拍照，`return common.run_flow(...)`改成先接回傳值判斷後
        再return，原始回傳值語意不變。（第一輪審核發現：若沿用會點擊+
        delay=3秒才回傳的`pic_click()`當`daily_get()`的拍照觸發點，會在
        畫面已被點擊過、可能已跳開之後才拍照，是F4排除daily_reward()的
        同一種誤導性截圖風險換位置重新引入——已修正為上述被動核對設計。）
      disposition: fix
    - id: F7
      location: "double-capture風險"
      issue: >
        `daily_get()`已移除action內舊capture、只保留新的單一被動核對點；
        `mail_receive()`同理只保留一個拍照點（函式結尾），不存在同一次
        成功被拍兩次的設計缺陷。
      disposition: N/A（audit-only確認）
    - id: F8
      location: "回傳值/狀態機語意不變"
      issue: >
        逐行核對確認：這次修法純粹是移動拍照時間點＋改用被動核對，沒有
        改變`daily_get()`/`mail_receive()`任何回傳值語意、狀態機推進
        邏輯、既有安全把關（`daily_get()`的`BackTitle(acc)`呼叫、
        `mail_receive()`的FLOW步驟順序、`daily_get()`原本`pic_click()`
        那行的點擊動作本身，均逐字保留）。假說成立。
      disposition: N/A（audit-only確認）
- outcome: O2
  status: GREEN
  covers: "依O1 F5/F6設計的修法，daily_get()/mail_receive()的完成截圖時間點調整"
  fixes:
    - item: "daily_get()改用零等待被動核對觸發DGDone；mail_receive()改在run_flow()回傳True時觸發MRDone"
      commit: "ece2ec11ce0688979288dc4d0e4a6c7280558a6c"
      pushed: >
        origin（github.com:<GITHUB-ACCOUNT>/game-automation.git）+ nas
        （<NAS-WORK-SHARE>/claude-game-automation.git），均以
        `git ls-remote origin main`/`git ls-remote nas main`核對remote
        HEAD等於本地`git rev-parse HEAD`（`ece2ec1`...），推送成功確認。
      what: >
        `daily_get()`：`_claim_free_gift()`內移除舊`CapturePic`；trailing
        check的`pic_click(...)`那行前插入一次零等待`region.exists(...)`
        核對，為True才`CapturePic`，原`pic_click(...)`行完全不動。
        `mail_receive()`：`_claim_all_mail()`內移除舊`CapturePic`；函式
        結尾`return common.run_flow(...)`改成`result = common.run_flow
        (...); if result: CapturePic(...); return result`。`daily_reward()`
        內部不動（F4排除範圍）。
      note: >
        工作樹存在長期未commit的`pool_target`/`pool_team_check`/
        `pool_team_select`/`self_pvp_win`/`BackTitle()`彈窗判斷重排＋
        `daily_reward()`的包裝/`RunPool()`註解切換等WIP（跟本Contract
        無關，多份既有Contract Evidence已記載，本次沿用同一套隔離手法
        未觸碰）。採用`git show HEAD:<path>`取出乾淨base→在scratchpad
        對base做跟修法一致的文字編輯→`diff -u`核對只含意圖中的4個hunk
        （27行新增、6行刪除，對應兩個函式各兩處編輯）→
        `git hash-object -w`+`git read-tree HEAD`+`git update-index
        --cacheinfo`直接產生只含本次修復的commit，完全不寫工作區檔案
        →`git diff --cached --stat`核對staged內容只有此檔案的預期行數
        變化。commit完成後，對實際工作區檔案套用完全相同的編輯，
        `git diff HEAD -- <path>`核對工作區與新commit的唯一差異只剩
        上述已知、未變動的WIP，確認部署的工作區檔案跟commit內容（扣掉
        WIP）逐字一致。
  independent_review: >
    已收到（general-purpose subagent，同一個先審過計畫的subagent
    resume，獨立核對`git show ece2ec1`確認commit範圍、`git ls-remote
    origin/nas main`核對兩邊HEAD、直接讀取部署後的原始碼（852-1017行）
    核對縮排與語法、對實際工作區檔案跑`git diff HEAD`核對唯一殘留差異
    只有已知WIP，未採信本Contract Evidence自述文字）。

    commit內容逐字核對：`daily_get()`——`_claim_free_gift()`內舊
    `CapturePic`已移除、換成註解；trailing check的`pic_click(...)`那行
    前新增`region.exists(Pattern("1780563047420.png").similar(0.80),0)`
    核對觸發`CapturePic`，原`pic_click(...)`那行逐字未動。
    `mail_receive()`——`_claim_all_mail()`內舊`CapturePic`已移除；函式
    結尾改成`result = common.run_flow(...); if result: CapturePic(...);
    return result`。沒有任何hunk動到`daily_reward()`/`friend_click()`/
    任何`handle_*()`狀態機函式/任何timeout常數。

    push/工作區parity：`git rev-parse HEAD`＝`git ls-remote origin
    main`＝`git ls-remote nas main`＝`ece2ec1`；工作區`git diff HEAD`
    核對`daily_get()`/`mail_receive()`區塊零差異，其餘差異均為既有
    Contract已記載的WIP（含跟`pokecard-dailyget-completion-timing`O2
    Evidence逐字對得上的`1789178531343.png`新增檢查）。

    F1-F8逐項核對跟本session round1-2已獨立驗證過的樣板圖內容、真實
    DGDone截圖、8張BackTitle()已知彈窗樣板圖一致，沒有新的、未經支持
    的宣稱。

    **disposition：兩個函式的修法都確實關閉了各自的缺口，部署程式碼
    沒有發現新風險**——`daily_get()`新check位置緊鄰既有已在生產環境
    驗證過持續有效的trailing check、比對同一個樣板圖，可靠度至少不
    低於既有行為；`mail_receive()`的skip-path截圖緊接零等待
    `region.exists()`偵測後立即觸發，中間沒有點擊，直接關閉09:10:48
    那個真實缺口。附帶觀察（非缺陷）：`daily_get()`的新check理論上可能
    在`handle_daily_get()`外層有界重試期間對同一次完成事件重複觸發，
    產生一張時間戳不同但內容準確的多餘`DGDone`，不算誤導性證據。

    **這一輪執行後審核（上述commit範圍/push/工作區parity/F1-F8核對）
    當時的正式結論其實是CHANGES REQUIRED**——原因僅限本欄位當時是字面
    placeholder（跟`pokecard-secondarytimeout-cross-account-margin`
    當初同一種「宣稱完成早於實際完成」的文件缺陷），commit本身、
    push/工作區parity、F1-F8全部逐項核對已在同一輪確認無誤，不需要
    重審程式碼本身。本欄位補齊回填後，再次請求確認，最終**APPROVED**
    ——O1/O2正式關閉GREEN。
- outcome: O3
  status: RED（誠實維持未完成，尚待下次真實情境）
  verification: >
    尚未發生——依賴下一次真實排程/手動觸發且剛好觸發到check-已為真路徑，
    本outcome維持RED，不得宣稱完成。驗收標準：某帳號的daily_get()/
    mail_receive()透過這條路徑完成時，也確實留下對應的DGDone/MRDone
    截圖。若這次剛好都透過action路徑完成（截圖照樣存在，屬既有行為），
    記錄為「本次未觀測到該路徑，仍待下次驗證」，不算O1/O2失敗。
