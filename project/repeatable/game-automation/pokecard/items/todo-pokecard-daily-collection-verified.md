# pokecard-daily-collection-verified（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/pokecard-daily-collection-verified`，2026-12-19 轉入；狀態判定：plan 內有 RED outcome，未完成。
- 個資已換成佔位符。

---

## Contract

objective: 處理 PokeCard 每日任務收取失敗的問題（`friend_click`→`daily_get`→`daily_reward`→`mail_receive` 整條鏈路），確保兩個帳號都能跑完；完成判定依使用者明確要求「兩個帳號都確認收取成功才算完成」——依 `commands/game-shared-change-guard.md` C 節驗證標準，「確認收取成功」需要遊戲畫面等效證據（狀態標記、數值變化），不能只憑腳本自己的 `pic_click Found`／`write_log` 完成訊息。

inherits: `project/repeatable/game-automation/pokecard/agent/AGENT.md`（規則 8）、`commands/game-shared-change-guard.md`（C 節、0 節「動手前必讀 game-sikulix-index」）

targets:
  - project/repeatable/game-automation/pokecard/**
  - plans/pokecard-daily-collection-verified/**

outcomes:
  - id: O1
    kind: audit
    statement: 窮盡重新核對本 session 累積下來、已知但尚未處理的每日任務鏈路風險點，逐項判定是否會阻擋「兩帳號都完整跑完並留下可確認收取成功的證據」這個目標，決定 disposition。
    scope: 5 個已知風險點全部核對：(1) `BackTitle()`（`PokeCard.py` 現行行號需 O1 執行時重新確認，草稿階段約 311-359）進入時才檢查一次標題、動作後不重新驗證的設計限制；(2) `daily_get()`/`mail_receive()` 正確性依賴下游函式把關、非自己內建驗證的既有模式；(3) `friend_click()` 40-loop 內兩個 `return False` 出口目前只補了 `BackTitle(acc)` 逃脫嘗試、guard 覆蓋範圍是否仍有缺口；(4) 目前腳本是否只在失敗路徑呼叫 `CapturePic`、成功完成整條鏈路時有沒有留下任何遊戲畫面證據；(5) `friend_click()` 內緊接在已修復的 `sec=0` 呼叫（`1780562096236.png`，`c5c9c60` 已改 `sec=30`）**前兩行**的另一個 `pic_click("1780562075422.png", sec=0, delay=3, ...)`——同一函式內唯一另一處還沒改過的 `sec=0` 呼叫，是進入好友列表的轉場點擊，性質上跟已修的那個同源，需要判定是否同樣需要修正。
    verification: 5 項每項都有明確判定（是否阻擋「兩帳號都完整跑完並留下可確認收取成功的證據」這個目標）與 disposition（fix/accept/defer），且需引用具體行號；**任一項若被判定為阻擋 O3 所需的畫面等效證據來源存在或阻擋鏈路完整跑完，該項 disposition 不得為 accept/defer，僅能為 fix**（這是判定結果觸發的必然要求，不是預先指定哪一項一定要怎麼判）。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: O1 中 disposition=fix 的項目全部已在 `PokeCard.py` 實作、commit、push，且經獨立 subagent 審核通過（審核基準明確追溯到 O1 找出的具體缺陷點，不能只判定「新程式碼看起來合理」）。
    verification: 每個 fix 項目都有 commit hash + push 記錄；獨立審核結論須明確回答「這次修改是否解決了 O1 指認的那個具體機制、有沒有引入新問題」。
  - id: O3
    kind: fix
    audit_ref: O1
    covers: real-run-verification
    statement: 在 O2 部署完成後，PokeCard 有一次真實情境執行，兩個帳號都完整跑完 `friend_click`→`daily_get`→`daily_reward`→`mail_receive` 到 `STATUS_EXIT`，且都留下遊戲畫面等效證據（O1 item 4 新增的成功路徑截圖，或等效的畫面狀態標記）確認獎勵真的入帳，不是腳本自報。
    verification: 兩個帳號各自有一組獨立的截圖/畫面證據鏈，證據內容需人工核對顯示「已領取」「已讀」等實際狀態變化（不是只看 log 有沒有寫 `done`）；只要有一個帳號沒跑完、或跑完但沒有等效畫面證據，本 outcome 維持 RED，不得宣稱完成。這個 outcome 的達成時間點依賴一次真實排程/手動觸發，不受本次執行單一 session 時長限制——尚未發生前，本 Contract 維持未完成狀態，誠實記錄在 `RESUME.md`，不勉強關閉。
completion: all outcomes GREEN

## Evidence

- outcome: O1
  checked: "5/5 風險點全部核對，均直接讀取本次執行當下的 PokeCard.py 現行原始碼（非引用先前 session 的文件描述）"
  enumeration: >
    (1) `BackTitle()` 全函式逐行讀取（`PokeCard.py:311-359`）；
    (2) `daily_get()`（790-808）/`mail_receive()`（847-872）全函式逐行讀取，
    連同其 handler（`handle_daily_get:1027-1046`/`handle_mail_receive:1064-1077`）；
    (3) `friend_click()` 40-loop 段（756-788）逐行讀取，核對兩個 `return False`
    出口（774-775、787-788）目前的 `BackTitle(acc)` 呼叫狀態；
    (4) 全檔 grep `CapturePic(` 全部呼叫點，逐一核對是失敗路徑還是成功路徑；
    (5) `friend_click()` 全函式內逐一核對所有 `pic_click(...)` 呼叫的 `sec`/
    `method` 參數，並讀取 `common.py:213-370`（`pic_click`/`CapturePic` 原始碼）
    確認 `method="exist"`（預設）+`sec=0` 的實際語意（零等待單次檢查，`delay`
    只在找到時才生效）。
  findings:
    - id: F1
      location: "PokeCard.py:311-359（BackTitle() 全函式，現行版本）"
      issue: >
        再次逐行核對確認：進入時只在最開頭 320-321 行做一次
        `if region.exists("1778643797854.png",0): return True`；321 行之後的
        全部動作（339-358：關廣告/點首頁圖示/7 個已知彈窗樣板/PassClick）
        都是無條件執行，執行完之後**沒有任何一處重新檢查標題 marker 是否已經
        因為這些動作而出現**，359 行固定 `return False`。跟 2026-09-09
        `pokecard-f10-ad-loop-regression` Contract 的 F2/F6 記載完全一致，
        本次重新核對現行碼（commit 3b6f794 之後）確認這個設計限制原樣存在，
        我這次執行的兩個 commit（1de8069/3b6f794）都沒有觸及 `BackTitle()`
        本體。
        **是否阻擋目標**：不阻擋。這是「單次嘗試浪費一次 tick」而非「永久卡死」
        ——呼叫端（`handle_friend_click`/`handle_daily_get`/`friend_click()`
        內部的 `if not BackTitle(acc): return False`）都會在下一輪 tick 重新
        呼叫 `friend_click()`/`daily_get()`，而 `BackTitle()` 自己的動作是
        冪等的（不會讓畫面從「已回標題」倒退回未知狀態），所以就算這次呼叫
        沒有事後重驗證，下一次呼叫的「進入時檢查」大概率會正確抓到已經回到
        標題的事實。SECONDARY_TIMEOUT 是 10 分鐘、Phase 1/Phase 2 每輪重試
        間隔實測 13-51 秒（見 f10-ad-loop-regression Contract F1/F4），預算
        內可以承受遠超過 1 次的「浪費 tick」。真正會造成問題的情境（畫面卡在
        `BackTitle()` 完全無法處理的未知子頁面）不是這個設計限制本身造成的，
        是 item 2 的討論範圍。
      disposition: defer
    - id: F2
      location: "PokeCard.py:790-808（daily_get()）；847-872（mail_receive()）"
      issue: >
        重新核對兩函式的回傳值來源：`daily_get()` 的 `return True` 只取決於
        806 行 `common.pic_click(Pattern("1780563047420.png")...)`，跟 793-805
        行「是否真的點完整條登入獎勵領取鏈」完全脫鉤——如果 794 行第一次點擊
        成功但 795/796 行後續點擊失敗（回傳值都沒被檢查），793-805 這個 claim
        區塊會不完整執行，但只要 806 行那個檢查標記仍然存在，函式照樣回傳
        `True`，不會有任何 log 或痕跡指出 claim 其實沒做完。`mail_receive()`
        同理：813-828 行一串 `pic_click` 都只是無條件執行+寫 log，完全不影響
        861-870 行才是唯一決定回傳值的地方（`region.exists("1778061107345.png")`
        + `pic_click("1782816052356.png")` 成功）。兩者的「成功」訊號都是「導航/
        關閉動作完成」而不是「逐項確認每個 claim 動作都成功」，跟 Contract
        scope 描述的「正確性依賴下游/最終導航把關，非自己內建驗證」現行仍準確。
        **是否阻擋目標**：不直接阻擋，但有條件——本次 O2 已把 item 4 的成功路徑
        `CapturePic`（`DGDone`/`MRDone`）刻意放在「真的執行到 claim 動作成功」
        的那個 if 分支內（`daily_get():797-803`、`mail_receive():862-869`），
        不是放在函式最終 return True 之前。這代表：如果本項描述的「靠最終導航
        把關、實際 claim 卻沒做完」這個情境真的發生，該次 tick 不會留下
        DGDone/MRDone 截圖，即使 daily_get()/mail_receive() 依然回傳 True、
        狀態依然推進。O3 真實情境驗證時若看到「狀態有推進到下一步，但對應的
        成功路徑截圖缺席」，正是這個 item 2 缺陷的可觀察訊號，屬於「證據缺席
        時正確維持未確認」而不是「假陽性通過」，符合 O3 verification 的字面
        要求（沒有等效畫面證據就不能算確認成功）。因此本項判定不阻擋
        O3 有證據可查這件事本身，但仍是一個真實、值得記錄的正確性缺口。
      disposition: defer
    - id: F3
      location: "PokeCard.py:761-788（friend_click() 40-loop 段，現行版本）"
      issue: >
        重新核對 c05a187 加的兩處 `BackTitle(acc)` 逃脫嘗試在現行碼中仍然存在
        且完整覆蓋：(a) 774 行，for 迴圈內 `else` 分支（找不到可拖的好友卡片）
        return False 前；(b) 787 行，`m = region.exists(...)` 為 False（等不到
        好友清單）時 return False 前。連同 724-725 行（好友頁 marker 不存在時，
        `if not BackTitle(acc): return False`，本身就是把 BackTitle 呼叫當成
        條件）——`friend_click()` 全函式三個 return False 出口，每一個都執行過
        或緊接著一次 `BackTitle(acc)` 嘗試，沒有任何出口是「完全不呼叫
        BackTitle 就直接放棄」。
        **是否阻擋目標**：不阻擋，且判定為 c05a187 已完整解決，非殘留缺口。
        `pokecard-f10-ad-loop-regression` Contract 的 F5 已用反事實推導證實
        c05a187 這處改動相對舊版是純改善（增加逃脫嘗試機會，不影響最終
        SECONDARY_TIMEOUT 時間預算），本次重新核對現行碼確認這兩處新增仍
        原樣存在（我的兩個 commit 沒有動過這段迴圈邏輯本身，只在迴圈成功
        出口後面加了一行 CapturePic，785 行）。
      disposition: accept
    - id: F4
      location: "全檔 grep `CapturePic(` 全部呼叫點（執行 O2 修復前的狀態）"
      issue: >
        O2 執行前，全檔 `CapturePic` 呼叫點為：`BackTitle():323`
        （`BackTitle_timeout`，逾時升級路徑）、`BattleSurrender():372`
        （`battle_not_found`，屬於 self_pvp 戰鬥流程，非本 Contract scope 的
        每日鏈路）、`friend_click():755`（`OCFail`，失敗診斷）、
        `handle_friend_click():~1013`（`FCStuck`）、`handle_daily_get()`
        （`DGStuck`）、`handle_daily_reward()`（`DRStuck`）、
        `handle_mail_receive()`（`MRStuck`）——**全部 7 個呼叫點，扣掉跟每日
        鏈路無關的 `battle_not_found`，剩下 6 個清一色是失敗/逾時路徑觸發**，
        `friend_click()`/`daily_get()`/`daily_reward()`/`mail_receive()`
        四個函式的成功 return 路徑上，逐一確認過都沒有任何 `CapturePic` 呼叫，
        零例外。
        **是否阻擋目標**：阻擋。使用者明確要求的完成判定是「兩個帳號都確認
        收取成功」且依 `commands/game-shared-change-guard.md` §C 需要遊戲畫面
        等效證據，不能只憑腳本自報；O3 outcome 的 verification 逐字要求「兩個
        帳號各自有一組獨立的截圖/畫面證據鏈」。在 O2 修復前，「成功」這個結果
        在整條鏈路上完全沒有任何遊戲畫面等效證據來源可查——O3 執行時，就算
        兩帳號真的順利跑完全部四步驟、狀態機正常推進到 `STATUS_EXIT`，也
        沒有任何截圖可以讓人工核對「reward 真的入帳」「mail 真的已讀」，
        O3 會因為沒有證據來源而**永遠無法從 RED 轉 GREEN**，不是「這次剛好沒有
        證據」而是「這個機制本身不存在，往後每次都不會有」。這正是 Contract
        verification 條款裡「O3 沒有證據來源可查」的情況，依規則本項 disposition
        不得為 accept/defer，只能為 fix。
      disposition: fix
    - id: F5
      location: "PokeCard.py:735（現行版本，O1 執行時尚未修復狀態下原為 726 行）"
      issue: >
        逐一核對 `friend_click()` 全函式（O2 修復前的原始版本）所有
        `pic_click()` 呼叫的 `sec`/`method` 參數：726 行
        `common.pic_click("1780562075422.png", sec=0, delay=3, region=region)`
        是全函式除了已修的 740 行（`1780562096236.png`，c5c9c60 已改
        `sec=30`）之外，唯一一個 `sec=0` 且未顯式指定 `method`（因此吃
        `common.py:215` 的預設值 `method="exist"`）的呼叫——其餘呼叫
        （753 行 `method="click_all"`、756/763/774/787 行用 `region.exists()`
        而非 `pic_click()`）都不是同一種零等待陷阱。讀 `common.py:357-370`
        確認 `method="exist"` 分支固定呼叫 `reg.exists(target, sec)`，
        `sec=0` 就是單次零等待檢查，跟已修那行是完全同源的缺陷模式。
        這行緊接在 `if not BackTitle(acc): return False` 之後執行，即
        `BackTitle(acc)` 剛回傳 `True`（代表 320 行的零等待入口檢查剛好
        看到標題 marker）——但這不保證同一畫面上其他 UI 元素（這裡要點的
        好友列表入口圖示）已完整渲染，CRD+MUMU 環境同畫面不同圖層渲染時機
        不保證同步；且這行的回傳值原本就被丟棄不檢查，一旦零等待檢查漏抓，
        後面整條 friend_click() 會對著錯的畫面繼續走且不留痕跡。
        **是否阻擋目標**：阻擋。跟已修的 740 行同屬「CRD+MUMU 畫面過渡
        30-60 秒、`sec=0` 被誤判成圖片失效」這個已經在 c5c9c60 被實測 22/22
        次失敗證實過的具體機制，且下游沒有任何補償（不像 749 行後面還有
        `OCFail` 失敗診斷截圖，726 行完全沒有失敗訊號、也沒有重試），一旦
        觸發會讓整個 `friend_click()`（進而整條每日鏈路）對著錯誤畫面空轉到
        `SECONDARY_TIMEOUT`，直接阻擋兩帳號完整跑完鏈路這個前提，依規則
        disposition 不得為 accept/defer。
      disposition: fix
- outcome: O2
  covers: "O1 disposition=fix 的兩項：item 4（成功路徑證據缺口）、item 5（friend_click() 殘留 sec=0 陷阱）"
  fixes:
    - item: "O1 item 5"
      commit: "1de8069894adbab00fb61d6011706fd216375531"
      pushed: "origin + nas（均已確認 c5c9c60..3b6f794 range 推送成功）"
      what: >
        `friend_click()` 726 行（O2 執行後為 735 行）`pic_click("1780562075422.png",
        sec=0, delay=3, region=region)` 改為 `sec=30`，比照已修的 740 行
        （c5c9c60）同一模式。
    - item: "O1 item 4"
      commit: "3b6f794d055c51e113729cdcffd6ba9fe78134a5（初版）+
      ebe8e9e（獨立審核抓到 daily_get() DGDone 截圖缺口後的修正，見下方）"
      pushed: "origin + nas（c5c9c60..ebe8e9e range，兩次 push 均確認成功）"
      what: >
        `friend_click()`/`daily_get()`/`daily_reward()`/`mail_receive()`
        四個函式的成功路徑各加一個 `CapturePic`（`FCDone`/`DGDone`/`DRClaim`/
        `MRDone`），全部放在「真的完成該步驟動作」的那一刻、且在任何會把畫面
        導回標題洗掉證據的後續 `BackTitle()` 呼叫之前；`daily_get`/
        `daily_reward`/`mail_receive` 原本只吃 `acc` 一個參數，比照
        `friend_click()` 既有簽章補上 `account_name`，三個呼叫端
        （`handle_daily_get`/`handle_daily_reward`/`handle_mail_receive`）
        同步更新。
      note: >
        三個 commit（1de8069/3b6f794/ebe8e9e）在工作樹上都遇到檔案被鎖
        （`git apply -R` 報 `unable to unlink`/`Permission denied`，非
        PokeCard 自己的 process 造成，疑似 Dropbox 同步瞬間鎖檔），改用
        `git show HEAD:<path>` 取出乾淨 base、在 scratchpad 對 base 做跟
        工作區一致的文字編輯、`git hash-object -w` + `git update-index
        --cacheinfo` 直接產生只含本次修復的 commit，完全不寫工作區檔案。
        每次都逐一 `diff` 過 scratchpad 版本與工作區真實檔案，確認差異只有
        跟本次無關的 `self_pvp_win`/`pool_target` WIP，commit 內容跟工作區
        真實檔案（扣掉 WIP）逐字一致，且三個 commit 的 `git show` 均已核對
        不含 WIP 內容。
  independent_review: >
    已收到（general-purpose subagent，獨立讀取現行 PokeCard.py 全文 + common.py
    pic_click/CapturePic 原始碼，未採信本 session 的摘要）。11 項查核點：
    item 5（1de8069）3 項全部 PASS——確認 726 行（現行 735 行）是全函式唯一
    殘留的零等待陷阱、`sec=30` 有正當理由（BackTitle() True 只保證單一 marker、
    不保證同畫面其他元素已渲染，且同函式相鄰行已有 22/22 次失敗的實測證據）、
    不會引入新問題（10 分鐘 SECONDARY_TIMEOUT 預算相對 30 秒可忽略）。
    item 4（3b6f794）8 項裡 7 項 PASS（4 個截圖點位確認都在 BackTitle() 洗掉
    畫面之前、account_name 參數全檔案 grep 確認無遺漏呼叫點、語法縮排正確、
    daily_reward_claimed 只在真正 claim 那個 tick 觸發且 RunSelfPVP() 每輪
    重置正確、兩個 commit 組合無衝突、工作區 WIP 隔離確認），**1 項 CONCERN**：
    `daily_get()` 的 `DGDone` 截圖原本只靠第一次點擊（`sec=10`）成功進入 if
    區塊就決定要不要拍，後面兩次 `method="wait"` 點擊的回傳值完全沒被檢查——
    審核指出 `common.py` 的 WAIT 分支內部自己 catch `FindFailed`、找不到只
    write_log 不拋例外，所以就算後兩步真的失敗，原本的寫法仍然會拍下 DGDone，
    等於用「進到 if 區塊」冒充「整條領取鏈真的點完」，是這次修復本來要解決的
    「證據跟實際狀態脫鉤」問題在最弱的一個截圖點位上重演。**已依審核意見修正
    （commit ebe8e9e）**：改成三個步驟（原 if 條件 + 新增的 step2/step3 回傳值）
    全部成立才拍 `DGDone`，`BackTitle(acc)`/`write_log('daily_get done')`
    維持原本無條件執行不動（屬於 O1 item 2 既有範圍，本次判定 disposition=defer，
    未在這裡擴大修改控制流程）。
  verification_answer: >
    「這次修改是否解決了 O1 指認的那個具體機制」——是。item 5：726 行（現行
    735 行）的零等待陷阱已改成 sec=30，跟已用 22/22 實測證據驗證過的同源缺陷
    （740 行，c5c9c60）用同一種修法解決，審核獨立確認邏輯成立、無新問題。
    item 4：四個成功路徑原本零證據，現在全部有 CapturePic，且審核逐一核對過
    4 個放置點位（friend_click/daily_reward/mail_receive 三個一次通過，
    daily_get 經審核抓到「只驗證第一步、後兩步未驗證」的缺口後已修正為三步驟
    全過才拍）都確實放在畫面被 BackTitle() 洗掉之前。「有沒有引入新問題」——
    沒有：account_name 參數傳遞全檔案核對無遺漏、無語法錯誤、無工作區 WIP
    污染、無 arg-count 不符的 runtime TypeError 風險。
- outcome: O3
  status: RED（誠實維持未完成，非阻塞）
  attempt_log: >
    2026-09-11 08:34，O2 部署後第一次自然觸發（非人為手動啟動）：兩帳號
    WIN TARGET REACHED 相距 21 秒 → 10 分鐘後雙雙 `friend_click timeout`。
    這次事故根因跟 O1 稽核過的 5 個風險點都無關——detail log 顯示的不是
    item 5 修復的 `sec=0` 陷阱（Phase 1 從未進入 `friend_click()` 內部邏輯，
    guard 本身持續失敗），也不是既有已判定「非回歸」的環境廣告巧合模式
    （雖然廣告出現頻率同量級，但事後截圖畫面不同）——兩張診斷截圖
    （`084431_account2FCStuck.png`／`084502_account1FCStuck.png`）顯示
    兩帳號都卡在「私人對戰賽」設定畫面（`Self_pvp_password()` 相關），
    `BackTitle()` 完全不認得這個畫面。這是本 Contract O1 稽核範圍**之外**
    的新發現，不在 O1 的 5 個項目涵蓋範圍內，因此不回頭修改 O1 的
    disposition，僅記錄於此、完整分析見 `project/repeatable/
    game-automation/pokecard/runtime/RESUME.md`「2026-09-11：O3 撞到
    第三種全新卡點」章節。O2 的四個成功路徑截圖機制本身這次完全沒有機會
    被真實觸發驗證到（一張都沒拍到，因為卡點更早）——O2 步驟4審核判定的
    「機制存在且放置正確」依然成立，只是還沒有真實案例走到那一步去實際
    產生一張截圖。是否要為這個新卡點另開 Contract，待使用者裁示。
  verification: 尚未滿足——沒有任何一個帳號留下等效畫面證據確認收取成功，
    依 Contract 原文規則本 outcome 維持 RED，不得宣稱完成。
  attempt_log_2: >
    2026-09-11 20:18，`pokecard-selfpvp-room-exit-missing` commit `4deb2a2`
    （18:26 部署）之後第一次自然觸發：account1 WIN TARGET 20:25:15→timeout
    20:36:08；account2 WIN TARGET 20:36:10→timeout 20:46:48。直接開
    `203608_account1FCStuck.png`／`204648_account2FCStuck.png` 兩張截圖核對，
    均**不是**私人房間畫面（分別是標題乾淨畫面／載入骨架畫面）——
    `4deb2a2` 對「私人房間卡點」這個機制的修復在這次真實案例確認有效，
    此發現已寫入 `pokecard-selfpvp-room-exit-missing` 自己的 O3。

    但兩帳號仍雙雙卡在 `friend_click timeout`，是第四種、跟前三種
    （sec=0／廣告環境巧合／私人房間）都不同的新機制。查 detail log
    `BackTitle ad found` 在這 20 分鐘視窗只出現 1 次，排除環境廣告巧合。
    account2 log 顯示已通過 735/749 行兩個 guard（`Found: 1780562075422.png`
    20:36:27、`Found: 1780562096236.png` 20:36:35，證實 item5 的 sec=30
    修復持續有效），進入 761-776 行 40 次拖拉迴圈，20:36:52 起持續出現
    `[pic_click][click_all] Clicked 4 of 4: 1780562428575.png`，每次間隔
    約 15 秒，直到 20:46:34 最後一次，緊接著 20:46:39-47 出現一串
    `BackTitle()` 特徵動作（逐一核對 7 個已知彈窗樣板圖 Not Found，即
    `PokeCard.py:339-358`），代表迴圈在這次走到了 765-774 行的 else 分支
    （`region.exists(...targetOffset(344,403),0)` 找不到可拖目標）→呼叫
    `BackTitle(acc)`→`return False`。20:46:48 下一輪 tick 的
    `handle_friend_click()`（`PokeCard.py:1030`）發現 `status_time` 已超過
    `SECONDARY_TIMEOUT`（10 分鐘），直接判定逾時，`friend_click()` 這次
    call 完全沒有機會再被呼叫一次。

    時間換算：20:36:52 到 20:46:34 共 582 秒內出現約 38-39 次
    `Clicked 4 of 4`，平均每次約 15 秒（`method="click_all"` 對 4 個 match
    各 `sleep(delay=1)`=4秒 + `region.exists` 開銷 + `dragDrop()` 實際拖曳
    動作＋CRD 往返延遲 + 776 行 `wait(2)` 顯式停 2 秒），代表迴圈幾乎跑滿
    40 次、**不是卡在單一 iteration 原地打轉**，是真的在逐張處理好友請求
    卡片，只是速度慢到跟 `SECONDARY_TIMEOUT`（10 分鐘，`friend_click`
    這整個 phase 共用同一個預算，包含 735/749 兩個 guard 的等待時間）幾乎
    同量級。account1 這次雖然有拿到 `FCDone`（40-loop 真的成功跑完一輪，
    763 行 if 分支連續命中滿 40 次未曾落入 else），但距離下一輪 tick 會
    判定的 timeout 只早了約 10 秒——不是穩定的安全邊際，是幾乎壓線。

    初步根因假說（尚未走 O1 稽核＋獨立審核確認，僅本次記錄觀察）：
    765-775 行的 else 分支把「佇列已經處理完、螢幕上已無可拖卡片」
    （這其實是迴圈的正常結束/成功條件）跟「畫面暫時沒渲染出來/真的卡住」
    這兩種語意完全不同的情況，用同一個 `BackTitle(acc); return False`
    處理，等於把「提早正常做完」誤判成「失敗」，把已經做完的 38+ 張
    進度整包丟棄，且不會被外層重試（因為 `status_time` 這時已經逼近
    10 分鐘上限，下一輪 tick 大機率直接被 SECONDARY_TIMEOUT 攔下，
    完全沒有第二次機會）。這是本 Contract O1 稽核範圍**之外**的新發現，
    不回頭修改 O1 的 disposition；是否另開 Contract 處理，記錄於
    `project/repeatable/game-automation/pokecard/runtime/RESUME.md`，
    後續視使用者裁示決定範圍。
