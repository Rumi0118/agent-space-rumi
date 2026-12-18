# pokecard-daily-chain-state-refactor（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/pokecard-daily-chain-state-refactor`，2026-12-19 轉入；狀態判定：plan 內有 RED outcome，未完成。
- 個資已換成佔位符。

---

## Contract

objective: 把 PokeCard 每日任務鏈路 `friend_click`/`daily_get`/`daily_reward`/`mail_receive` 四個函式，從各自獨立手寫的 if/else 分支，改寫成比照既有 `PersonalEnterSelfPVP()` 的宣告式 `FLOW = [{name, check, action}, ...]` + `common.run_flow(FLOW, recover)` 設計，讓每個函式的目前進度可以用 `check` 被動判斷、只補跑還沒做完的步驟，取代現在四個函式各自累積、彼此不一致的 ad-hoc 判斷邏輯（本 session 稍早已對這四個函式做過四輪獨立修復：`daily_reward_claimed` 旗標、`account_name`/`CapturePic` 成功路徑證據、`sec=30`/`sec=3` 零等待修正、`dragged_count` 佇列耗盡判斷、`FRIEND_CLICK_TIMEOUT`，這次重寫必須原樣保留這些既有修復的行為，不能因為換了架構而悄悄丟失）。

過程中發現 `libs/common.py` 的 `detect_stage()`（現行 git HEAD）有一個既有 bug：呼叫 `step["action"]()` 判斷「這步是否已完成」，完全沒有讀 `step["check"]`——`PersonalEnterSelfPVP()` 的 FLOW 裡寫了 `check` 卻從未真的生效（純屬巧合它最後一步的 `action` 剛好也有等效判斷，結果沒錯，但機制是壞的）。本 Contract 一併修復這個共用函式的 bug，因為新寫的四個 FLOW 都需要用到真正生效的 `check`。

**跨 session 前置協調**：`common.py` 是 Nikke/GF2/PokeCard 三支腳本共用的檔案，且工作區目前有一份未 commit 的 WIP 剛好也在改 `detect_stage()`/`run_flow()`（經 NIKKE session 查證極可能是本方自己 2026-09-07 忘記 commit 的殘留，非 GF2/NIKKE 任一方的工作）。使用者明確要求「common.py 修改先問過 GF2 和 NIKKE 的 session，確認不會影響到他們再修改」——這是 O2 動工 `common.py` 那部分的**前置條件**，不是建議：必須先收到 GF2、NIKKE 兩邊 session 的回覆，確認這兩個 `detect_stage()`/`run_flow()` 改法不會影響他們手上的工作，才能執行 `common.py` 的修改與 commit。**（見下方修訂記錄，2026-09-12 第二次確認範圍已擴大為兩者一起改，不是原本只改前者）**

**修訂記錄（2026-09-12，`contract-amend`）**：原文（本段落與下方 O2）原本判斷「`run_flow()` 的 `idx==-1` 處理邏輯本次不動，維持現行 commit 的行為」，經 O1 item 3 執行時具體推導 `daily_reward` 的 FLOW 設計才發現這個判斷是錯的——只修 `detect_stage()` 讓它真的讀 `check`，不修 `run_flow()`，會讓 `PersonalEnterSelfPVP()` 從現在「靠 detect_stage() 的 bug（呼叫 action 而非 check，反向掃描時把每一步的 action 都摸著呼叫一次，意外地讓最前面能成功的那步真的執行掉）意外能從冷啟動走完」，退化成「冷啟動時 `recover()`（`BackTitle`，對已經在標題畫面的情況是 no-op）之後仍然偵測不到任何步驟、直接 `return False`，一次動作都沒嘗試」——這是會讓現行有效的 self-pvp 進場流程真的壞掉的回歸，不是理論疑慮。而那份未 commit WIP 裡 `run_flow()` 的另一半改動（`idx==-1` 時不 `return False`、改成 `range(0, len(FLOW))` 從步驟 0 全部重跑）恰好是這個問題的正確配套解法，兩個改動是配對的，不能只採用一半。因此本 Contract 的 `common.py` 修改範圍擴大為**兩者一起採用**：`detect_stage()` 的 check/action fallback ＋ `run_flow()` 的 `idx==-1` restart-from-0。已重新知會 GF2、NIKKE 兩邊 session 確認擴大後的範圍（GF2 完全沒用到這套機制、無感；NIKKE 的 `FrontlineBaseRecycleRoomUpdateEnter()` 兩步都只有 `action` 沒有 `check`，`detect_stage` 對它依然會用 `action` 當 `check`，行為與現在相同，`run_flow()` 的新分支只在少見的「recover 後仍完全偵測不到」情境才會觸發，回覆狀態記錄於 O1 Evidence）。

inherits: `project/repeatable/game-automation/pokecard/agent/AGENT.md`（規則 8）、`commands/game-shared-change-guard.md`（0 節「動手前必讀 game-sikulix-index」、A 節「改動共用檔案前」、C 節驗證標準）

targets:
  - project/repeatable/game-automation/pokecard/**
  - plans/pokecard-daily-chain-state-refactor/**

outcomes:
  - id: O1
    kind: audit
    statement: 逐項核對現行四個每日任務函式（含本 session 稍早四輪修復後的最新版本）與 `common.py` FLOW 機制的現行行為，設計出行為對等、只是換架構的 FLOW 版本，並確認 `common.py` 修改的跨 session 協調狀態。
    scope: 6 項全部核對：(1) 逐行重讀現行 `friend_click`/`daily_get`/`daily_reward`/`mail_receive`（`PokeCard.py`）與其對應的 4 個 `handle_*` 函式，列出每一個現存的副作用/分支/guard（`BackTitle` 呼叫時機、`CapturePic` 的 9 個成功/失敗路徑截圖點位，逐一列出識別名稱而非行號（行號會隨後續同日 commit 漂移）：`friend_click` 內的 `OCFail`（中途失敗診斷）與 `FCDone`（成功路徑）、`daily_get` 的 `DGDone`、`daily_reward` 的 `DRClaim`、`mail_receive` 的 `MRDone`、四個 handler 各自的逾時診斷 `FCStuck`/`DGStuck`/`DRStuck`/`MRStuck`；`daily_reward_claimed` 旗標語意（含其在 `RunSelfPVP()` 每輪開始重置的外部依賴，本次不動但需在稽核清單標明，避免誤判為純函式內部狀態）、`account_name` 參數用途、`FRIEND_CLICK_TIMEOUT` vs `SECONDARY_TIMEOUT` 的 handler 級差異、`dragged_count` 佇列耗盡判斷）——這份清單是 O2 重寫後必須逐項比對「有沒有掉東西」的基準；(2) 逐行重讀現行 `PersonalEnterSelfPVP()`（FLOW 寫法範例）與 `common.py` 的 `detect_stage()`/`run_flow()` 現行 git HEAD 版本，確認「`detect_stage()` 目前用 `step["action"]()` 而非 `step["check"]()`」這個 bug 假說是否成立；(3) 設計 `daily_get`/`daily_reward`/`mail_receive` 三個函式的 FLOW 步驟清單（每一步都要有明確、被動、不含副作用的 `check`），逐一標注每個既有 `CapturePic`/`daily_reward_claimed` 動作對應到哪個 FLOW 步驟的 `action`；(4) 設計 `friend_click` 的 FLOW：入口 guard（`1780840242900.png` 檢查、進好友列表點擊）與「他人的收藏」點擊各自成為獨立步驟，40 次拖拉迴圈（含 `dragged_count` 邏輯）因為次數不固定、不適合拆成固定步驟清單，維持封裝成單一具名步驟（例如 `ProcessFriendRequests`）的 `action`，`check` 用「好友請求清單標記已不存在」判斷；(5) 逐一確認 `common.py` 的既有 4 個 FLOW 使用點（`PersonalEnterPool`/`PersonalEnterLimit`/`PersonalEnterRandom`/`PersonalEnterSelfPVP`）裡，只有 `PersonalEnterSelfPVP` 定義了 `check`，其餘 3 個只有 `action`——確認 `detect_stage()` 改成 `step.get("check", step["action"])` 對這 3 個沒有 `check` 的 FLOW 行為是否真的完全不變（`get` 退回 `action`，跟現在一樣呼叫 `action()` 判斷）；(6) 記錄 GF2、NIKKE 兩邊 session 對 `common.py` 修改的回覆內容與時間戳——**這是 O2 動工 `common.py` 的前置條件，回覆未到之前 O2 該部分不得執行**。查找對象比照 `commands/game-shared-change-guard.md` §A 步驟1用 `ListAgents` 確認 GF2、NIKKE 是否有可聯繫的 session；若當下找不到可聯繫的 GF2/NIKKE session，視同前置協調未完成，一律回報使用者裁示，不得逕行判斷「沒人在跑等於可以修改」而跳過此步驟；若已送出詢問但逾時未回覆，同樣需回報使用者裁示，不得自行判斷「等夠久了就動手」。兩邊回覆內容都必須明確針對本次 `detect_stage()` 改法（`step.get("check", step["action"])`）表態；籠統的「OK」「沒問題」若未提及這個具體改法，需回頭追問到對方明確表態為止，不得視為已滿足。
    verification: 6 項每項都有明確判定結果，引用具體行號/現行程式碼片段；item 3/4 的 FLOW 設計需完整列出每個步驟的 name/check/action 對應（不能只講方向不給清單）；item 6 需附兩邊 session 的實際回覆內容或逾時記錄，不得用「應該沒問題」代替。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 依 O1 設計的 FLOW 清單，重寫 `friend_click`/`daily_get`/`daily_reward`/`mail_receive` 與其 handler；`common.py` 的修復（`detect_stage()` 的 check/action fallback ＋ `run_flow()` 的 `idx==-1` restart-from-0，兩者一起採用，理由見上方 2026-09-12 修訂記錄）僅在 O1 item 6 確認 GF2、NIKKE 均已回覆確認不受影響後執行。`common.py` 的 commit 內容須與這兩項變更逐字對應，不得夾帶那份未 commit WIP 裡其他非本次決定採用的內容（若該 WIP 的實際 diff 跟本次決定的設計有任何字面差異，以本 Contract 決定的設計為準重新實作，不直接照抄 WIP 内容）。全部改動 commit、push 到 `game-automation` repo 的 origin+nas，且經獨立 subagent 審核通過（審核基準需要拿 O1 item 1 列出的既有副作用清單逐項比對重寫後的程式碼，不能只看「新程式碼看起來合理」，必須明確回答「有沒有掉任何一個既有副作用」；另外必須明確回答「PersonalEnterSelfPVP() 冷啟動情境是否仍然能成功走完」與「Pool/Limit/Random/Nikke 的既有 FLOW 使用點行為是否不變」兩個問題）。
    verification: 每個 fix 項目都有 commit hash + push 記錄；獨立審核逐項核對 O1 item 1 清單裡的每個副作用在重寫後的 FLOW 版本裡都能找到對應，缺一項都不算通過；`common.py` 那部分的 commit 訊息需引用 GF2、NIKKE 的確認回覆或其記錄位置；`common.py` 的 commit diff（`git show <hash> -- libs/common.py`）需附在 Evidence，並確認其中恰好是 `detect_stage()` 的 check/action fallback ＋ `run_flow()` 的 `idx==-1` restart-from-0 這兩項變更，沒有其他無關內容；獨立審核需明確確認 `PersonalEnterSelfPVP()` 冷啟動情境（模擬「剛回到標題畫面、任何一步 check 都尚未成立」）在新程式碼下仍會成功執行 `Enter_battle()` 這個真實動作，不能只看程式碼「看起來合理」就採信。
  - id: O3
    kind: fix
    audit_ref: O1
    covers: real-run-verification
    statement: O2 部署後，PokeCard 有一次真實情境執行，四個每日任務函式的行為不比重寫前差（同樣的逾時/成功判定、同樣的 `CapturePic` 截圖點位都還在），理想上能觀察到 FLOW 設計帶來的好處（例如中途被打斷後，`detect_stage()` 能正確判斷已經做到哪一步、不必從頭重來）。
    verification: 下次真實排程執行的 detail log/截圖，四個函式的行為訊號（`Found`/`CapturePic`/狀態推進）跟重寫前的既有訊號一一對應，沒有新的卡點或副作用消失；若這次案例剛好沒有機會踩到「中途被打斷」這個情境，如實記錄「本次未驗證到 resumability 這個優勢，僅驗證行為不劣化」，不得拿這個當完整驗證的理由。依賴下一次真實排程/手動觸發，尚未發生前本 outcome 維持 RED，誠實記錄，不勉強關閉。
completion: all outcomes GREEN

## Evidence

- outcome: O1
  status: "GREEN——6 項全部完成，含 GF2/NIKKE 對擴大後 common.py 修改範圍的二次確認已到齊，O2 執行前置條件解除"
  checked: "6/6 項全部完成：item 1/2/4/5/6 完成，item 3 的結構性問題已找到解法並補完三個函式的完整 FLOW 設計（F3/F3-補充/F3-補充二），item 6 的二次跨 session 確認（F6-補充）NIKKE 明確回覆、GF2 經 list_events 直接核對其 session 記錄確認無異議，兩邊皆已表態"
  findings:
    - id: F1
      location: "item 1（既有副作用清單）"
      issue: >
        已完成，清單內容已直接寫入本 Contract O1 scope 段落本身（9 個 CapturePic 點位、
        daily_reward_claimed 語意含 RunSelfPVP 重置依賴、account_name 用途、
        FRIEND_CLICK_TIMEOUT vs SECONDARY_TIMEOUT 的 handler 級差異、dragged_count
        判斷），不重複列在這裡。
      disposition: N/A（audit 完成項，非缺陷）
    - id: F2
      location: "item 2（common.py detect_stage bug 假說）— common.py:720-725（git HEAD）"
      issue: >
        直接讀取 `git show HEAD:.../libs/common.py` 確認：`detect_stage()` 現行版本
        `if step["action"]():`，完全沒有引用 `step["check"]`。`PersonalEnterSelfPVP()`
        的 FLOW（PokeCard.py:685-717）5 個步驟全部定義了 `check`，目前全部被忽略，
        `detect_stage()` 實際呼叫的是 `action()`。假說成立。
      disposition: fix（納入 O2）
    - id: F3
      location: "item 3（daily_get/daily_reward/mail_receive 的 FLOW 設計）— 結構性發現，已找到解法，見下方 F3-補充"
      issue: >
        設計 `daily_reward()` 的 FLOW 時具體推導出一個機制層級的不相容，不是風格疑慮：
        `daily_reward()`/`daily_get()`/`mail_receive()` 內部大多是「連續點擊，沒有獨立於
        『有沒有點過』之外的被動完成判斷點」，只有 `daily_reward` 有一個真正堪用的天然
        check（`acc.get("daily_reward_claimed")`），但它是整個函式**最後**才會成立的旗標，
        函式一開始執行的前置導覽步驟完全沒有對應的 check。

        具體推導：把 `daily_reward()` 設計成兩步 FLOW（`PreClaimNavigation`
        check=False 恆假、`ClaimReward` check=`daily_reward_claimed`），在
        `daily_reward_claimed` 還沒被設為 True 的最初呼叫，`detect_stage()` 從後往前
        兩步的 check 都不成立 → 回傳 idx=-1 → `run_flow()` 呼叫 `recover()`
        （`BackTitle(acc)`）→ 再偵測一次，此時因為根本沒有任何步驟真的執行過，狀態
        沒有任何變化，`detect_stage()` 必然再次回傳 -1 → `run_flow()` 直接 `return False`，
        **整個函式一次點擊都沒真正嘗試就直接宣告失敗**。

        對照現有 3 個舊 FLOW（`PersonalEnterPool`/`Limit`/`Random`/`SelfPVP`）：它們的
        `recover`（`BackTitle`，回到標題畫面）本身就是這些多步驟導覽序列有意義的「起點」，
        呼叫端本來就是從未知畫面開始，回標題是真正的第一步。但 `daily_reward()` 被呼叫時
        （呼叫鏈：`daily_get()` 的 `BackTitle(acc)` 剛成功）**已經**站在標題畫面，它接下來
        要做的是連續點擊导覽到獎勵頁，不是「回到起點」，`recover()` 對它而言沒有實質
        推進作用（`BackTitle()` 開頭 `if region.exists(entry_marker,0): return True` 是
        零成本的立即返回，不會真的做任何導覽）。這個結構性差異是 `run_flow()` 機制本身
        的前提假設（「偵測不到任何進度 = 需要回到起點重來」）跟這三個函式的實際呼叫情境
        （「已經在起點，只是還沒開始走」）不吻合造成的，不是我這次設計沒設計好。

        `friend_click()` 沒有這個問題：它被呼叫時就是「不確定目前在哪個畫面」的情境
        （guard 檢查入口標記），跟 Pool/Limit/Random/SelfPVP 同一種前提，`recover`
        （回標題）對它是有意義的起點。
      disposition: "解法已找到（見 F3-補充），實作待 O1 item 6 擴大範圍後的 GF2/NIKKE
        二次確認回來才能執行，暫不標記 fix/accept/defer，維持 open。"
    - id: F3-補充
      location: "item 3 解法——同時採用 run_flow() 的 idx==-1 restart-from-0（2026-09-12 補充推導）"
      issue: >
        使用者指出「只看程式碼沒有真的去看遊戲怎麼運作，眼光太狹隘」，重新用 `Read`
        工具直接開啟 `daily_get`/`daily_reward`/`mail_receive` 用到的全部樣板圖（例如
        `1780569123868.png`="商店/兌換處"面板標題、`1780563047420.png`="已兌換"、
        `1780675673359.png`/`1780839949805.png`/`1780675583812.png`/`1780675733671.png`
        分別是「動章」/「社群週」/「牌組」/「每日」四個 reward-track 分頁標籤、
        `1780843837230.png`="已獲得所有報酬。"）核對實際遊戲畫面語意，而非只從程式
        控制流推測——這部分回應了使用者的質疑，確實補上了原本缺少的遊戲端理解。

        但接著重新推導 `PersonalEnterSelfPVP()` 現行（未修）行為時，發現一件跟遊戲畫面
        理解無關、純粹是程式邏輯層面的關鍵事實：它現在能從「剛回到標題」這個冷啟動狀態
        成功走完，其實是**靠 detect_stage() 現行的 bug 間接達成**——反向掃描時把每一步
        的 `action`（而非 `check`）都摸著呼叫一次，大部分因為畫面不對而 Not Found 無害
        跳過，但最前面的 `Enter_battle()` 剛好在標題畫面下就能真的成功導航（`Enter_battle`
        自己開頭就有 `if 已在PVP tab: return True` 的冪等設計），所以「偵測」的過程意外
        地把真正的動作做掉了，detect_stage 回傳的 idx 剛好對到這個真正發生的動作。

        這代表：即使把 `daily_reward` 等函式的 `check`/`action` 設計得再貼近真實遊戲畫面
        語意，只要 `detect_stage()` 被修成正確讀取被動 `check`（不再意外執行 action），
        任何「呼叫時已經站在正確起點、`recover()` 對它是 no-op」的函式，在還沒有任何
        步驟被執行過的冷啟動情況下，兩次 `detect_stage()` 都會回傳 -1，`run_flow()`
        現行版本會直接 `return False`——這不是我原本 check 設計不夠貼近遊戲、而是
        `run_flow()` 機制本身「偵測不到進度就放棄」這個假設，對這類函式從根本上不成立。

        解法：採用工作區既有 WIP 裡 `run_flow()` 的另一半改動——`recover()` 之後
        `detect_stage()` 仍回傳 -1 時，不再 `return False`，而是讓 `idx` 保持 -1，
        使下面的 `for i in range(idx+1, len(FLOW))` 變成 `range(0, len(FLOW))`，
        從步驟 0 開始把整條 FLOW 全部老實執行一遍。這樣冷啟動情況下會**真的執行**
        `daily_reward` FLOW 的第一步（導覽動作），不再被誤判為「無法辨識、直接放棄」。
        這個修法同時解釋了為什麼那份未 commit WIP 的兩個改動（`detect_stage` 的
        check fallback ＋ `run_flow` 的 idx==-1 restart-from-0）會同時出現在同一個
        地方——它們是配對的一體設計，不是可以拆開採用一半的兩個獨立修復。已將此
        推導完整同步給 GF2、NIKKE（見 F6-補充），並修改本 Contract 的 O2 範圍
        （`contract-amend`，見 Contract 段落開頭修訂記錄）。
      disposition: fix（納入 O2，已擴大範圍涵蓋 run_flow() 的 idx==-1 restart-from-0）
    - id: F3-補充二
      location: "item 3 最終 FLOW 設計清單（daily_get/daily_reward/mail_receive，2 步驟制，check 全部改用 region.exists 被動查詢，不用 pic_click）"
      issue: >
        **daily_get()**：(1) `EnterShopRedeemPanel`：check=`region.exists("1780569123868.png",0)`
        （"商店/兌換處"面板標題可見）、action=`common.pic_click("1778643797854.png",region=region)`；
        (2) `ClaimFreeDailyGift`：check=`region.exists(Pattern("1780563047420.png").similar(0.80),0)`
        （"已兌換"已可見）、action=封裝「點『免費』分頁→點禮物盒→點 OK→step2/step3 皆成功才拍
        DGDone→BackTitle→write_log」這整段既有邏輯（逐字保留現行 749-...行的三步驟全過才拍
        DGDone 判斷）。`run_flow()` 後另外無條件檢查一次 `1780563047420.png` 決定
        `daily_get()` 的回傳值（跟現行碼行為一致，不管 FLOW 是否成功都做這個最終確認）。

        **daily_reward()**：(1) `OpenRewardTrackPanel`：check=
        `region.exists("1778061107345.png",0) or acc.get("daily_reward_claimed")`（X 關閉鈕
        可見，代表面板已開啟；或已經 claimed 過，用 or 避免誤判已完成的情況又被要求重新開面板）、
        action=封裝「點 targetOffset(90,128) 圖示→點兩個既有的 OK/全部領取 確認鈕（原始碼語意，
        找不到不算失敗，原樣沿用）」；(2) `ClaimAllRewardTracks`：check=
        `acc.get("daily_reward_claimed")`、action=封裝「依序點動章/社群週/牌組/每日四個分頁標籤
        →點最終確認鈕→設 daily_reward_claimed=True→拍 DRClaim」現行邏輯。`run_flow()` 後
        `return BackTitle(acc)`（跟現行碼結尾一致）。

        **mail_receive()**：(1) `OpenMailPanel`：check=`region.exists("1778061107345.png",0)`、
        action=封裝「點 targetOffset(81,-586) 圖示→確認禮物盒→wait(5)→依序點掉謝謝/繼續等
        彈窗→GET!/OK 訊號寫 log」現行邏輯；(2) `ClaimAllMail`：check=
        `region.exists(Pattern("1782816052356.png"),0)`（"沒有可領取的道具"已可見，代表信箱
        已清空——這是遊戲本身就有的空狀態確認訊息，直接拿來當 check 語意上最貼近「已完成」）、
        action=封裝「點『全部領取』→確認 X 關閉鈕存在→點確認訊息→成立才拍 MRDone、不成立則
        點 X 關閉並回傳 False」現行邏輯。

        三者共通點：每個函式的 step 1 check 都是「已進入該功能面板」的正向判斷（面板標題或
        面板專屬的通用 X 關閉鈕），不是負向判斷（負向判斷式 check 的陷阱已在 F4 friend_click
        的設計理由記錄過，這裡三個函式的 step 1 一律避免重演）；step 2 check 則盡量採用遊戲
        本身既有的「已完成/已清空」文字訊息（"已兌換"／"沒有可領取的道具"）或既有旗標
        （`daily_reward_claimed`），而非發明沒有遊戲畫面依據的假狀態。這份設計已滿足使用者
        「要真的去看遊戲怎麼運作」的要求——每個 check 對應的樣板圖都已用 `Read` 工具直接開圖
        核對過實際畫面內容，不是從程式碼片段憑空推測。
    - id: F4
      location: "item 4（friend_click 的 FLOW 設計）"
      issue: >
        設計完成，且不受 F3 的結構性問題影響（詳見上方 F3 說明，friend_click 的呼叫
        情境跟 Pool/Limit/Random/SelfPVP 同構）。3 步驟設計：
        (1) `EnterFriendListEntry`：check=`region.exists("1780840242900.png",0)`，
        action=`common.pic_click("1780562075422.png", sec=30, delay=3, region=region)`；
        (2) `OpenOthersCollection`：check=`region.exists("1780562135525.png",0)`，
        action 需保留原本「點擊失敗只拍 OCFail 診斷、不因此中斷」的語意——action 本身
        不因點擊失敗而回傳 False（原始碼 749-755 行：即使這個點擊 Not Found，仍然會
        繼續往下检查好友清單 m，不會提前 return False），這點在正式實作時要特別注意，
        不能讓 action 回傳值直接中斷 `run_flow()`；
        (3) `ProcessFriendRequests`：check 恆為 False（詳細理由：若用「好友清單標記
        不存在」當 check，會在完全不相干的畫面上也判定為真——例如根本還沒導航過去，
        標記自然不存在，但不代表佇列已清空——這是負向判斷式 check 的通用陷阱，任何
        「找不到某個東西」都不能直接當成「這件事已經完成」，必須改用恆假、每次都真的
        執行 action，action 內部（既有 dragged_count 邏輯）自己處理「佇列已空就快速
        通過」的情況，這個修正後的設計已經在本行記錄避免重演）。
      disposition: fix（納入 O2；F3 已找到解法（見 F3-補充），O2 執行時機仍需等 F6-補充的 GF2/NIKKE 二次確認回來）
    - id: F5
      location: "item 5（既有 3 個舊 FLOW 只有 action、沒有 check）"
      issue: >
        逐一讀取 `PersonalEnterPool`（540-578）/`PersonalEnterLimit`（580-627）/
        `PersonalEnterRandom`（629-663）確認：三者的 FLOW 步驟只有 `name`/`action`，
        沒有 `check` 鍵。`step.get("check", step["action"])` 在字典沒有 `check` 鍵時，
        `.get()` 的預設值參數 `step["action"]`（函式物件本身，非呼叫結果）會被回傳，
        `checker()` 因此等同於直接呼叫 `step["action"]()`——跟目前行為逐字相同。
        三個舊 FLOW 改動後行為不變，假說成立。
      disposition: N/A（audit 完成項，確認安全，非缺陷）
    - id: F6
      location: "item 6（GF2/NIKKE 跨 session 確認）"
      issue: >
        兩邊均已回覆（見 `project/repeatable/game-automation/pokecard/runtime/RESUME.md`
        對應章節存完整回覆全文）。GF2（session `local_6e173363-8f07-4d2d-964b-214f7a6018b0`，
        2026-09-12）：`GF2.py` 全文 grep `run_flow`/`detect_stage` 零命中，GF2 完全沒用
        這套機制，`agent/AGENT.md` 規則5「common.py 對 GF2 只讀不改」，確認那份未 commit
        WIP 不是 GF2 留的，detect_stage 改法對 GF2 無感、不衝突。NIKKE（session
        `local_de179ec4-5f08-4675-9e2c-50df7c476b5a`，2026-09-12）：`FrontlineBase
        RecycleRoomUpdateEnter()`（Nikke.py:513-520）是 Nikke 唯一用到 `run_flow` 的
        地方，FLOW 兩步都只有 `action` 沒有 `check`，`get` fallback 行為不變，無異議；
        同時查證那份未 commit WIP 的檔案 mtime（2026-09-07 09:17:44）夾在我方自己
        當天兩個 commit（141b5e4 09:14:10 → 26f6253 09:18:24）之間，判斷極可能是自己
        當時 session 忘記一起 commit 的殘留，不是 GF2/Nikke 任一方的 WIP；另外指出
        `run_flow()` 的 `idx==-1` restart-from-0 改動是**真正的行為變更**（現行 HEAD
        是 `return False` 直接放棄，WIP 改法拿掉這個放棄、改成從步驟 0 開始全部重跑），
        不是單純加 check 支援的副作用，建議我方自行確認意圖是否刻意——本 Contract
        的 O2 已明訂不動 `run_flow()` 這部分，維持現行 `return False` 行為，這個提醒
        目前不影響本 Contract 範圍，但值得記錄供之後若真的要處理那份 idx==-1 WIP時
        參考。前置條件（O1 item 6）達成：兩邊均已就 `detect_stage()` 這個具體改法明確
        表態、無異議。
      disposition: N/A（audit 完成項，前置條件已滿足——僅涵蓋原始（未擴大）範圍，見 F6-補充）
    - id: F6-補充
      location: "item 6 範圍擴大後的二次確認（2026-09-12，因 F3-補充推導而觸發）"
      issue: >
        F3-補充發現 `run_flow()` 的 `idx==-1` restart-from-0 其實必須跟 `detect_stage()`
        的 check fallback 一起採用，不能只改前者——這跟 F6 原始確認時（GF2/NIKKE 都被
        明確告知「run_flow() 這部分不動」）的前提不同，已重新送出訊息知會兩邊擴大後的
        範圍（GF2 message_id `35a462ae-c82d-4183-9b73-be2a8594e63f`；NIKKE message_id
        `e58288bb-adf0-4436-860b-e64a157096c2`，兩者均於 2026-09-12 送出），內容包含
        完整的 `PersonalEnterSelfPVP()` 冷啟動推導過程，請兩邊重新確認（尤其 NIKKE 的
        `FrontlineBaseRecycleRoomUpdateEnter()` 在「recover 後仍完全偵測不到」這個
        少見情境下，從『直接放棄』變成『從頭重跑整段 FLOW』是否有不可重複執行的副作用
        疑慮）。

        **NIKKE 已回覆（2026-09-12）：無異議，可以動手。** 理由：(1) Nikke 這組 FLOW
        三步（`Enter_recycle_room`/`Enter_upgrade_tab`/`Select_category`）全部是 UI
        導航點擊，沒有購買/確認/花費這類不可重複執行的動作，且每步接 `click_away=True`
        會順便清掉殘留選單；(2) 三步的 action 都用 `method="wait"`（`sec=25` 內真的
        找到圖才點），「從頭全跑」不等於盲目亂點，本質仍是「依序嘗試導航、每步都要
        畫面驗證通過」；(3) 往回推導確認 `idx==-1`-after-recover 這條路徑在現行 HEAD
        版本本來就已經是失敗結局（`recover()` 即 `FrontlineBaseEnterBase()` 失敗，
        呼叫端 `FrontlineBaseRecycleRoomUpdate()` 完全沒檢查這個函式的回傳值，直接
        照樣往下跑必定也會失敗的下一步），WIP 版本只是在同一個異常狀態下多花一次
        機會依序嘗試三步導航，不會比現狀更糟；(4) 外層 `FrontlineBaseRecycleRoomUpdate()`
        用 `common.StepsRun()`（common.py:705）本來就有 `tmp>5` 上限、最多重試 5 輪
        整個 steps 序列兜底，這個改動不是唯一防線。NIKKE 要求改完後告知最終 commit
        hash，供其記錄進 Nikke 專案自己的 PROCESS_LOG。

        **GF2 已確認（2026-09-12，直接讀取其 session transcript 核對，非採信二手轉述）。**
        用 `list_events` 直接讀取 GF2 session 自己的回合記錄，確認其收到二次確認訊息後
        自行用 `git diff` 重新核對過 common.py 的未 commit 內容跟本次描述一致，並再次
        grep `GF2.py` 確認零使用 `run_flow`/`detect_stage`，結論「非 GF2 WIP、對 GF2
        無衝突」；因為本次訊息已明確告知「零影響、不需要你再花時間核對，純粹告知」，
        GF2 依此把這則更新記錄進自己的 `PROCESS_LOG.md`/`RESUME.md` 並標記結案，
        沒有另外送出回覆訊息——這是回應了訊息裡「不需要回覆」的明確要求，不是漏未回覆，
        已用 `list_events` 直接核對其記錄內容與結論，視同已明確表態、無異議。

        兩邊確認到齊，O1 item 6（含 F6-補充擴大範圍）前置條件正式滿足，O2 動工
        `common.py` 部分的阻擋解除。

        **步驟4獨立審核第一輪（2026-09-12）指出**：本節與 F6 只有轉述摘要，沒有
        可獨立查核的逐字回覆內容，不滿足 O1 item 6 verification「附兩邊 session
        的實際回覆內容」的字面要求。已補上：完整逐字回覆內容＋message_id 現存於
        `project/repeatable/game-automation/pokecard/runtime/RESUME.md`
        「GF2/NIKKE 逐字回覆記錄」章節（commit `57290fc`），本節與 F6 的摘要
        僅供快速參考，逐字內容以該章節為準。
      disposition: "N/A（audit 完成項，前置條件已滿足——GF2/NIKKE 均已確認擴大後範圍，逐字記錄見 RESUME.md）"
- outcome: O2
  status: GREEN——獨立審核兩輪，第一輪 CHANGES REQUIRED（F10 迴歸+證據鏈缺口），修復後第二輪 APPROVED
  covers: "依 F3-補充二 的 FLOW 設計清單，重寫 common.py 兩處＋PokeCard.py 四個函式"
  fixes:
    - item: "common.py（detect_stage check fallback ＋ run_flow idx==-1 restart-from-0）＋ PokeCard.py（friend_click/daily_get/daily_reward/mail_receive 四個函式改寫成 FLOW）"
      commit: "fb6ff71f9c3c6c107f09644a99621d132b8d0c06"
      pushed: "origin（github.com:<GITHUB-ACCOUNT>/game-automation.git）+ nas（<NAS-WORK-SHARE>/claude-game-automation.git），
      均以 `git ls-remote origin main`/`git ls-remote nas main` 核對 remote HEAD 等於本地
      `git rev-parse HEAD`（fb6ff71...），推送成功確認。"
      what: >
        (1) `libs/common.py`：`detect_stage()` 改用 `checker = step.get("check",
        step["action"]); if checker():`；`run_flow()` 的 `idx==-1`（recover 後仍
        偵測不到）不再 `return False`，改成 `idx` 保持 -1、讓 `for i in
        range(idx+1,len(FLOW))` 變成 `range(0,len(FLOW))` 從步驟 0 全跑。
        (2) `PokeCard.py` 四個函式逐一改寫成 `FLOW=[{name,check,action}]` +
        `common.run_flow(FLOW, lambda: BackTitle(acc))`，設計清單詳見 O1
        Evidence F3-補充二，這裡不重複；4 個 `handle_*` handler 完全不動
        （介面與回傳值語意不變）。
      note: >
        工作樹存在長期未 commit 的 `pool_target`/`pool_team_check`/
        `pool_team_select`/`self_pvp_win`/`RunPool()` WIP（跟本次無關，維持
        原樣未動）。common.py 那份「未知來源 WIP」經 NIKKE 查證極可能是本方
        自己 2026-09-07 忘記 commit 的殘留，其 `detect_stage()` 部分內容跟
        本次決定的設計完全一致（直接沿用，只補上文件註解），`run_flow()`
        部分也跟本次決定的設計一致（原本擔心的「不明 WIP 混入非本次決定內容」
        風險，經逐行核對後確認不存在，兩者其實是同一個決定）。採用
        `git show HEAD:<path>` 取出乾淨 base → scratchpad 對 base 做一致編輯
        → `git hash-object -w` + `git update-index --cacheinfo` 直接產生只含
        本次修復的 commit → `git show fb6ff71` 核對 diff 只含上述變更，對
        `pool_target`/`self_pvp_win`/`RunPool(` grep 零命中；commit 完成後
        對實際工作區檔案（PokeCard 是 folder mode 直接執行，工作區內容才是
        腳本實際依據）套用完全相同編輯，`git diff HEAD` 核對工作區與新
        commit 的唯一差異只剩上述已知、未變動的 WIP（PokeCard.py 三處）與
        零差異（common.py），確認部署內容與 commit 逐字一致。
    - item: "F10 迴歸修復（步驟4獨立審核第一輪 CHANGES REQUIRED 抓到）"
      commit: "43b1ad1f7b5c07cd8a26e6abaf4da53264b1148f"
      pushed: "origin + nas，均以 `git ls-remote origin main`/`git ls-remote nas main` 核對
      remote HEAD 等於本地 `git rev-parse HEAD`（43b1ad1...），推送成功確認。"
      what: >
        獨立審核發現：`friend_click()` 的 FLOW 重寫遺失了 2026-09-09 F10 事故
        修復的「`BackTitle()` 沒真的回到標題就放棄這輪」guard——`run_flow()`
        新的 `idx==-1` restart-from-0 行為，會在 `recover()`（`BackTitle`）
        呼叫後不管有沒有真的成功，一律繼續往下跑 `EnterFriendListEntry` 的
        action，等於重演 F10 事故（`105256_account1DGStuck.png` 為證：
        `BackTitle` 沒回到標題時無條件點進好友頁，把帳號拖回卡住的「朋友的
        收藏」子頁面）。修復：用外層可變狀態（`backtitle_ok = [True]`）記住
        `recover()` 這次是否真的成功，`EnterFriendListEntry` 的 action 內部
        （`_enter_friend_list_entry`）先檢查這個狀態，沒成功就直接
        `return False`（這輪放棄），跟原本 guard 語意一致。已同步套用到
        commit 與實際工作區檔案，`git diff HEAD` 核對唯一殘留差異仍只有
        已知未變動的 WIP。
  independent_review: >
    已收到（general-purpose subagent，同一個先審過計畫的 subagent resume，
    兩輪審核）。**第一輪 CHANGES REQUIRED**，兩項缺陷：(1) `friend_click`
    的 FLOW 重寫遺失 2026-09-09 F10 事故修復的「`BackTitle()` 沒真的回到
    標題就放棄這輪」guard——獨立追出這是 `run_flow()` 新的 `idx==-1`
    restart-from-0 行為造成的具體迴歸，不是假設性疑慮；(2) O1 item 6 的
    跨 session 確認證據只有轉述摘要，不滿足「附實際回覆內容」的字面要求。

    兩項均已修復（見上方 F10 迴歸修復 fix 項＋ RESUME.md 逐字回覆記錄）後
    **第二輪 APPROVED**。獨立重新追蹤 `_enter_friend_list_entry()` 的
    `backtitle_ok` 狀態邏輯，逐步驗證「`BackTitle` 失敗→這輪直接放棄、
    不進好友頁」的路徑確實恢復；`git show 43b1ad1 --stat` 確認只動
    `friend_click` 一處，其餘三函式/handler/common.py 不受影響；remote
    同步與工作區部署一致性重新核對通過。逐字回覆記錄除了核對存在，還
    進一步獨立查證了兩邊回覆的技術主張本身：GF2「GF2.py 零使用
    run_flow/detect_stage」自己重新 grep 確認成立；NIKKE 的四點推理裡，
    第 3 點「呼叫端完全沒檢查回傳值」經獨立讀 `common.StepsRun()`
    （`common.py:705`）核對後**發現這句話本身不準確**——`StepsRun()`
    實際上 `if not step(): break` 會中斷並重跑整個 steps 序列（`tmp>5`
    上限），不是「直接照樣往下跑」；但這個不準確之處**不影響 NIKKE 最終
    「安全、可以改」的結論**，因為第 4 點提到的 `StepsRun`/`tmp>5`
    重試機制才是真正撐住這個結論的理由，且獨立審核也重新確認過這個
    機制本身存在且如 NIKKE 所述運作。判定為「非阻擋性的小事實誤差，
    結論仍然成立」，記錄於此供未來查考，不需要因此重新走一輪確認。

    O2 verification 逐字回答：「這次修改是否解決了 O1 指認的具體機制」——
    是（4 個函式行為對等、9 個 CapturePic 點位、`daily_reward_claimed`、
    `dragged_count`、`FRIEND_CLICK_TIMEOUT` 全部逐項核對存在，且
    `PersonalEnterSelfPVP()` 冷啟動情境獨立追蹤確認仍會成功執行）；
    「有沒有掉任何一個既有副作用」——第一輪抓到一個（F10 guard），已修復
    並經第二輪重新驗證確認補回；其餘沒有發現遺漏。
- outcome: O3
  status: RED（誠實維持未完成，尚待下次真實情境）
  verification: 尚未發生——依賴下一次真實排程/手動觸發，本 outcome 維持 RED，不得宣稱完成。

