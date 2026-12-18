# pokecard-friendclick-queue-drain-timeout（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/pokecard-friendclick-queue-drain-timeout`，2026-12-19 轉入；狀態判定：plan 內有 RED outcome，未完成。
- 個資已換成佔位符。

---

## Contract

objective: 診斷並修復「PokeCard `friend_click()` 40 次拖拉迴圈（`PokeCard.py:761-776`）把『好友請求佇列已處理完、畫面上已無可拖卡片』這個正常結束條件，跟『畫面暫時沒渲染出來/真的卡住』誤判成同一種失敗，導致已完成的多張卡片處理進度被整包丟棄、且因為這個迴圈本身耗時已逼近甚至超過 `SECONDARY_TIMEOUT`（10 分鐘）預算，下一輪 tick 幾乎沒有重試機會就直接被判定逾時」——這是 `plans/pokecard-daily-collection-verified/` Contract O3 真實情境驗證（2026-09-11 20:36/20:46 兩帳號自然觸發）在 `pokecard-selfpvp-room-exit-missing`（私人房間卡點）修復部署後撞到的第四種、超出該 Contract O1 五項稽核範圍的新發現，另開本 Contract 處理，避免違反 CONTRACT.md 規則 7（已有 Evidence 的 outcome 不得回頭放寬/擴大 scope）。**本 Contract 的完成範圍明確窄於使用者對整個「每日任務收取失敗」問題的原始要求**：本 Contract 全部 GREEN 只代表「40-loop 佇列耗盡誤判」這一個具體機制被解決，**不代表**「兩個帳號都確認收取成功」這個更大的完成判定已經達成——那個更大的判定，其驗證責任持續歸屬 `plans/pokecard-daily-collection-verified/` 自己的 O3，不因本 Contract 關閉而自動視為達成，兩者是包含關係，不是取代關係。

inherits: `project/repeatable/game-automation/pokecard/agent/AGENT.md`（規則 8）、`commands/game-shared-change-guard.md`（0 節「動手前必讀 game-sikulix-index」、C 節驗證標準）

targets:
  - project/repeatable/game-automation/pokecard/**
  - plans/pokecard-friendclick-queue-drain-timeout/**

outcomes:
  - id: O1
    kind: audit
    statement: 核對「40-loop 把佇列耗盡誤判為失敗、且該誤判與 SECONDARY_TIMEOUT 幾乎同量級撞期」這個根因假說是否成立，並確認具體修復範圍。
    scope: 5 項全部核對：(1) `friend_click()` 40-loop 段（`PokeCard.py:756-788`）逐行重讀，確認 763 行 `region.exists(Pattern("1780562135525.png").targetOffset(344,403), 0)` 為 False 時走到的 765-775 行 else 分支，是否對「佇列耗盡（正常結束）」與「畫面暫時未渲染/真卡住」兩種情況完全無法區分；並額外核對 763 行判定式本身使用 `sec=0`（零等待）這件事——`friend_click()` 同一函式內 726-734 行、736-748 行的既有註解已明確記載並修復過兩起「零等待誤判成圖片失效」的同類缺陷（改成 `sec=30` 才修正），但 763 行這個會直接終止整條 40-loop、決定成敗的判定式，從未被同一套稽核覆蓋到，必須先確認「目標消失」的偵測本身是否可靠，排除或量化「畫面其實還沒渲染完成」被誤判成「目標真的消失」這第三種成因（獨立於「佇列耗盡 vs 真卡住」語意混淆之外），再進入 item 5 的修復方向判斷；(2) 重新核對 2026-09-11 20:36-20:46 account2 detail log 原始行（非引用本 session 摘要），確認 `Clicked 4 of 4: 1780562428575.png` 的出現次數與時間間隔，計算是否確實接近跑滿 40 次迴圈、而非卡在單一 iteration 原地重複；同時核對緊接在最後一次 `Clicked 4 of 4` 之後、`friend_click timeout` 之前，是否真的是 `BackTitle()` 的彈窗檢查序列（`PokeCard.py:339-358` 的已知彈窗樣板圖 Not Found 序列）；(3) 核對 `SECONDARY_TIMEOUT`（`PokeCard.py:117`，10 分鐘）的涵蓋範圍——`friend_click()` 整個 phase（含 735/749 行兩個 guard 的等待時間 + 40-loop 本身）是否共用同一個 10 分鐘預算、`handle_friend_click()`（`PokeCard.py:1027-1042`）的逾時檢查是否只在呼叫 `friend_click()` 之前執行一次（即 `friend_click()` 內部沒有任何逾時中斷點，一旦呼叫就會跑到它自己的某個 return 為止）；(4) 核對 account1 這次雖然 40-loop 成功跑完拿到 `FCDone`，但距離下一輪 tick 的 SECONDARY_TIMEOUT 判定只剩約 10 秒安全邊際這件事，是否代表即使「成功路徑」目前也處於隨時可能因為些微變慢（網路延遲、CRD 卡頓）而翻成失敗的脆弱狀態，而非穩定可靠地在預算內完成；(5) 判斷可行修復方向並取捨：(a) 讓 765-775 行的 else 分支能區分「至少已成功處理過 1 張卡片後才耗盡」（視為佇列處理完成，應該走成功路徑）vs「第一次進迴圈就找不到任何可拖目標」（維持原本的失敗語意）；(b) 或者調整/拆分 `SECONDARY_TIMEOUT` 給 `friend_click` 更寬裕的預算；(c) 兩者是否需要同時處理；(d) 若 item 1 確認 763 行的零等待偵測本身不可靠，是否需要獨立修正該判定式的等待策略（比照 735/749 行改為 `sec=N`），以及這個修法與 (a)/(b) 選定方案之間是互斥、互補、或前提關係；最終結論需明確說明選定的方案組合能同時處理 item 1 稽核出的三個機制——「佇列耗盡被誤判為失敗」「即使成功也幾乎壓線 SECONDARY_TIMEOUT」「763 行偵測本身零等待可能不可靠」——不得只處理其中一到兩個就下結論，且不引入新的卡死風險（例如：把耗盡誤判改成成功之後，若耗盡的真正原因其實是畫面卡住而非真的處理完，會不會反而讓腳本在錯誤畫面下誤判成功往下走）。
    verification: 5 項每項都有明確判定結果，引用具體行號/log 原始行/截圖檔名；item 5 的修復方向取捨需明確結論（不能只列選項不下判斷），這是 O2 的直接依據。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 根據 O1 確認的根因與選定方案，在 `PokeCard.py` 實作修復，commit、push 到 `game-automation` repo 的 origin+nas，且經獨立 subagent 審核通過（審核基準明確追溯到 O1 找出的具體缺陷機制，不能只判定「新程式碼看起來合理」，且必須明確核對修復後是否可能引入 O1 item 5 (c) 提到的「錯誤畫面下誤判成功」新風險）。
    verification: 每個 fix 項目都有 commit hash + push 記錄；獨立審核結論須明確回答「這次修改是否解決了 O1 指認的具體機制（佇列耗盡誤判為失敗、且與 SECONDARY_TIMEOUT 撞期）、有沒有引入新問題（例如把真正卡住的畫面誤判成功、跟現有 40-loop 其他邏輯衝突）」。
  - id: O3
    kind: fix
    audit_ref: O1
    covers: real-run-verification
    statement: O2 部署後，PokeCard 有一次真實情境執行，至少能觀察到「40-loop 因佇列耗盡而提早結束」不再被當成失敗處理（即該次 tick 有 `FCDone` 或等效成功訊號，而非再次落入 `friend_click timeout` -> `STATUS_EXIT`）。**明確聲明範圍邊界**：本 outcome GREEN 只代表「佇列耗盡誤判」這個具體機制不再重現，不要求也不代表這次一定完整跑完全部四個每日任務步驟、不代表滿足 `pokecard-daily-collection-verified` Contract 自己 O3 定義的完整證據鏈——那個更大的「兩帳號都確認收取成功」判定，持續由該 Contract 自己的 O3 負責驗證，本 outcome 關閉不會、也不應該被拿來當作那個判定已經達成的證據。
    verification: 下次真實情境執行的 detail log／截圖，能看到 40-loop 提早結束但仍走成功路徑（`FCDone` 截圖存在）；或該次案例的卡片數量剛好跑滿 40 次也視為驗證通過但需額外記錄「本次未觸發到提早結束這個分支，仍待下次驗證」。依賴下一次真實排程/手動觸發，尚未發生前本 outcome 維持 RED，誠實記錄，不勉強關閉。
completion: all outcomes GREEN

## Evidence

- outcome: O1
  checked: "5/5 項全部核對，均直接讀取本次執行當下的 PokeCard.py 現行原始碼（git show HEAD 取出乾淨版本，非引用先前 session 摘要），並重新 grep 原始 detail log"
  enumeration: >
    (1) `friend_click()` 40-loop 段（`PokeCard.py:756-788`）逐行重讀，含 763 行
    `region.exists(...,0)` 零等待偵測（round-2 審核要求補上的第三個成因）；
    (2) `grep` `PokeCard_2026-09-11_Log.txt` 20:36-20:46 區間原始行；
    (3) `SECONDARY_TIMEOUT`（117 行）與 `handle_friend_click()`（1027-1042）
    逐行讀取，確認逾時檢查只在呼叫 `friend_click()` 前執行一次；
    (4) 換算 account1 這輪 `FCDone` 截圖時間戳與下一輪 tick 判定時間差；
    (5) 綜合前四項判斷修復方向。
  findings:
    - id: F1
      location: "PokeCard.py:756-788（friend_click() 40-loop，修復前版本）"
      issue: >
        逐行核對確認：763 行 `region.exists(Pattern("1780562135525.png")
        .targetOffset(344,403), 0)` 為 False 時，765-775 行 else 分支無條件
        `BackTitle(acc); return False`，不論這是第 1 次 iteration 就找不到
        目標，還是第 39 次 iteration（前面已成功拖完 38 張卡片）才找不到，
        兩者處理方式完全相同。「佇列已處理完（正常結束）」跟「畫面真的卡住」
        這兩種語意不同的情況被迫共用同一個失敗出口，已成功處理的進度在
        後者判定下被整包丟棄。假說成立。
      disposition: fix
    - id: F2
      location: "PokeCard.py:763（同上，零等待偵測可靠度，round-2 審核要求新增的稽核項）"
      issue: >
        763 行的 `region.exists()` 呼叫使用 `sec=0`，跟 `friend_click()`
        開頭 726/740 行（現行 735/749 行）已修過兩次的「零等待誤判成圖片
        失效」屬於同一種陷阱模式，且這個判定式從未被前兩輪稽核覆蓋到。
        差異點：726/740 兩處是跨畫面導航後的轉場等待（改 sec=30），763 行
        則是同一畫面內 `click_all` 點擊後卡片列表的區域性重繪，理論上
        不需要跟全螢幕轉場同等級的等待時間，但零等待仍有可能把「畫面還沒
        重繪完成」誤判成「目標真的消失」，是獨立於 F1（佇列耗盡 vs 真卡住
        語意混淆）之外的第三種成因。假說成立。
      disposition: fix
    - id: F3
      location: "PokeCard_2026-09-11_Log.txt，20:36:21-20:46:48（account2 原始行）"
      issue: >
        重新 grep 原始 log（非引用本 session 先前摘要）：20:36:27
        `Found: 1780562075422.png`、20:36:35 `Found: 1780562096236.png`
        （735/749 兩個 guard 通過，確認 O1 item5/item4 的 sec=30 修復持續
        有效）；20:36:52 起連續出現 `[pic_click][click_all] Clicked 4 of 4:
        1780562428575.png`，最後一次在 20:46:34，共跨約 582 秒；緊接著
        20:46:39-20:46:47 出現一串符合 `PokeCard.py:339-358`（`BackTitle()`
        已知彈窗樣板）特徵的 `Not Found` 序列（`1787822134780.png`／
        `1778643843124.png Found`／其餘 7 個已知彈窗樣板圖 Not Found），
        代表確實走到 765-775 行的 else 分支、呼叫了 `BackTitle(acc)`。
        20:46:48 記錄 `friend_click timeout -> STATUS_EXIT`。時間換算：
        582 秒內出現的 `Clicked 4 of 4` 次數與間隔換算約 38-39 次
        iteration，接近跑滿 40 次，不是卡在單一 iteration 原地重複。假說
        （迴圈幾乎跑滿、非原地打轉）成立。
      disposition: N/A（audit-only 確認，非缺陷本身，供 F1/F4 佐證）
    - id: F4
      location: "同一輪 account1 FCDone 截圖時間戳 vs SECONDARY_TIMEOUT 判定時間"
      issue: >
        account1 這輪 40-loop 成功跑完拿到 `FCDone`（763 行 if 分支連續命中
        滿 40 次未曾落入 else），但截圖時間戳距離下一輪 tick 會判定的
        timeout 只早約 10 秒。這代表即使是目前唯一的成功路徑，也處於
        「只要再慢一點點（網路延遲/CRD 卡頓）就會翻成失敗」的脆弱狀態，
        不是穩定可靠地在預算內完成——這是獨立於 F1/F2 之外的第三個機制
        （SECONDARY_TIMEOUT 預算對這個迴圈而言本身就偏緊）。假說成立。
      disposition: fix
    - id: F5
      location: "修復方向取捨（綜合 F1/F2/F3/F4）"
      issue: >
        選定方案需同時處理 F1（佇列耗盡誤判）、F2（763 行零等待可靠度）、
        F4（SECONDARY_TIMEOUT 預算偏緊）三個機制，缺一則其中一個機制仍會
        在未來重現：(a) 765-775 行 else 分支改用 `dragged_count`（迴圈內
        累計成功 dragDrop 次數）判斷——`dragged_count > 0` 時視為佇列正常
        處理完，`break` 出迴圈走既有成功路徑（`FCDone` + `return True`）；
        `dragged_count == 0`（連第一次都找不到目標）維持原本失敗語意
        （`BackTitle(acc)` + `return False`），不擴大這個分支對「真的卡住」
        情況的容錯範圍——只解決 F1，不解決 F2/F4。(b) 763 行 `sec=0` 改為
        `sec=3`（給區域性重繪緩衝，不比照 30 秒全螢幕轉場等級，避免 40 次
        迴圈的極端耗時被進一步放大、反而惡化 F4）——只解決 F2，不解決
        F1/F4。(d) `handle_friend_click()` 的逾時判定改用新增的
        `FRIEND_CLICK_TIMEOUT`（13 分鐘）取代全域 `SECONDARY_TIMEOUT`
        （10 分鐘），僅此一個 handler 適用，`daily_get`/`daily_reward`/
        `mail_receive` 三者不動；13 分鐘的選擇理由：必須嚴格小於
        `BackTitle()` 內部 15 分鐘 escalation（比照 `SECONDARY_TIMEOUT`
        既有註解的同一條理由，避免繞過 `secondary_timeout` 標記、重現
        `daily_reward` 誤鎖 bug），13 分鐘留有 120 秒安全邊際——只解決
        F4，不解決 F1/F2。**結論：三者必須同時採用（(a)+(b)+(d) 組合），
        缺一則對應機制仍會重現**。新風險核對：F1 的修法只在「已經成功拖過
        至少 1 張卡片」後才把耗盡視為成功，若畫面在第 1 次 iteration 就
        卡住（`dragged_count` 仍是 0），原本的失敗語意完全不變，不會把
        真正卡住的畫面誤判成功；F2 的 `sec=3` 遠小於全螢幕轉場等級的
        `sec=30`，40 次迴圈的最壞情況耗時增量有界（至多 40×3=120 秒），
        不會讓迴圈本身變成新的耗時風險來源。
      disposition: fix
- outcome: O2
  covers: "O1 disposition=fix 的三項：F1（佇列耗盡誤判）、F2（763 行零等待）、F4（SECONDARY_TIMEOUT 預算偏緊），依 F5 選定的 (a)+(b)+(d) 組合方案一次實作"
  fixes:
    - item: "F1+F2+F4 綜合修復"
      commit: "328f0db4f47152ad31701689181712aa423cf7dc"
      pushed: "origin（github.com:<GITHUB-ACCOUNT>/game-automation.git）+ nas（<NAS-WORK-SHARE>/claude-game-automation.git），
      均以 `git ls-remote origin main`/`git ls-remote nas main` 核對 remote HEAD 等於本地
      `git rev-parse HEAD`（328f0db...），推送成功確認。"
      what: >
        (1) 新增 `FRIEND_CLICK_TIMEOUT = 13 * 60` 常數（PokeCard.py，
        `SECONDARY_TIMEOUT` 定義之後），附註解說明 13 分鐘選擇理由與
        「必須嚴格小於 BackTitle 內部 15 分鐘」的既有不變量；
        (2) `friend_click()` 40-loop 加 `dragged_count = 0` 初始化，
        成功 dragDrop 後 `dragged_count += 1`，763 行 `sec=0` 改
        `sec=3`，else 分支加 `if dragged_count > 0: break` 判斷（放在
        既有 `BackTitle(acc); return False` 之前，兩者共用同一個
        else 分支，只是多一個提早跳出的路徑）；
        (3) `handle_friend_click()` 的逾時判定改用 `FRIEND_CLICK_TIMEOUT`
        取代 `SECONDARY_TIMEOUT`，其餘三個 handler（`handle_daily_get`/
        `handle_daily_reward`/`handle_mail_receive`）完全不動。
      note: >
        工作樹存在長期未 commit 的 `pool_target`/`pool_team_check`/
        `pool_team_select`/`self_pvp_win`/`RunPool()` WIP（跟本 Contract
        無關，`libs/common.py` 的 `detect_stage`/`run_flow` 也有另一份
        不相關的未 commit WIP，疑似 peer session 進行中的工作，兩者均未
        觸碰）。採用 `git show HEAD:<path>` 取出乾淨 base → 在 scratchpad
        對 base 做跟工作區一致的文字編輯 → `git hash-object -w` +
        `git update-index --cacheinfo` 直接產生只含本次修復的 commit，
        完全不寫工作區檔案；`git diff --cached` 核對過 staged 內容只有
        上述三項修改，跟 WIP 零重疊。commit 完成後，另外對實際工作區檔案
        （`D:\Dropbox\...\PokeCard.sikuli\PokeCard.py`，folder mode 直接
        執行的那份）套用完全相同的三處編輯（PokeCard 是 folder mode 直接
        跑 `.sikuli`，不打包 `.skl`，工作區檔案內容才是腳本實際執行的
        依據），`git diff HEAD` 核對工作區與新 commit 的唯一差異只剩
        上述已知、未變動的 WIP，確認部署的工作區檔案跟 commit 內容
        （扣掉 WIP）逐字一致，語法縮排以 `Read` 逐段核對正確。
  independent_review: >
    已收到（general-purpose subagent，同一個先審過計畫的 subagent resume，
    獨立用 `git show 328f0db` 核對 diff、`git ls-remote origin/nas main`
    核對兩邊 HEAD、直接 `Read` 實際工作區檔案並自己跑
    `git diff HEAD -- .../PokeCard.py` 核對唯一殘留差異只有已知 WIP，未採信
    本 session 摘要）。第一輪回覆 **CHANGES REQUIRED**，逐項核對 commit
    內容/remote 同步/工作區部署/`FRIEND_CLICK_TIMEOUT` 是否嚴格小於
    `BackTitle()` 內部 15 分鐘/第 1 次 iteration 就卡住是否維持原失敗語意
    共 4 項全部 PASS，但指出這欄（`independent_review`）當時仍是字面
    placeholder，且 F5 的「新風險核對」只核對了 `dragged_count==0`
    （第一次就卡住）這個平凡情況，**沒有核對更值得關注的情況**：迴圈跑到
    一半（例如 `dragged_count=19`）才真正卡住（彈窗/斷線等），修復後這種
    情況會被 `break` 判定成功、拍 `FCDone` 並 `return True`——這是原本
    程式碼不存在的新風險（原本 else 分支不論進度都固定判失敗）。

    獨立審核明確指出：這個風險**有被緩解、但不是被消除**——`break` 路徑
    仍會執行既有的 `CapturePic(...FCDone...)`（`PokeCard.py` 785 行附近既有
    註解已寫明這張截圖的目的就是「供人工核對『真的清空了』而不是只信任
    腳本自己沒卡住」），搭配本 Contract `inherits` 的 `agent/AGENT.md`
    規則 8（腳本自報成功不算數，需要遊戲畫面等效證據）——這代表一旦這個
    風險真的觸發，`FCDone` 截圖內容會露出破綻（好友請求清單沒有真的清空，
    還有卡片殘留），O3 或後續任何人工核對截圖內容時應該會發現，不是完全
    沒有把關、也不會被腳本自己的「沒 timeout 就默默推進」蓋過去。

    **disposition：accept（風險已充分揭露並有 O3 截圖把關，非消除但已有
    限縮機制，本次不需要為了消除這個殘留風險再擴大修復範圍）**。

    O2 verification 逐字回答：「這次修改是否解決了 O1 指認的具體機制」——
    是，commit 內容、remote 同步、工作區部署三方一致確認（獨立重新核對，
    非採信自述）；`FRIEND_CLICK_TIMEOUT=13*60=780` 嚴格小於 `BackTitle()`
    內部 `15*60=900`（獨立重讀 312 行確認），留有 120 秒邊際，不會繞過
    `secondary_timeout` 標記。「有沒有引入新問題」——第 1 次 iteration
    就卡住的情況（原本失敗語意的核心案例）逐行追蹤程式碼確認完全不受影響；
    迴圈中途才卡住這個新風險如上段揭露，已有截圖把關機制、判定 accept，
    不算未揭露的阻擋性問題。
- outcome: O3
  status: RED（誠實維持未完成，尚待下次真實情境）
  verification: 尚未發生——依賴下一次真實排程/手動觸發，本 outcome 維持 RED，不得宣稱完成。
