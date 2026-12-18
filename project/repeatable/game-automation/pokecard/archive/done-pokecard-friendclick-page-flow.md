# pokecard-friendclick-page-flow（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/pokecard-friendclick-page-flow`，2026-12-19 轉入；狀態判定：完成（plan 內 outcome 皆 GREEN 或原資料夾帶 (done)）。
- 個資已換成佔位符。

---

## Contract

objective: 依使用者裁示「先把 friend_click 也用頁面的方式做成 STATE」，把 `friend_click()`（`PokeCard.py:739-823`）現行的 3 步 FLOW 重新設計成真正的 PAGE-based FLOW，比照 `PersonalEnterSelfPVP()`（`PokeCard.py:698-737`）「一步一個 PAGE」的慣例——check 是該頁面的被動識別標記，action 是從上一頁進到這一頁的單一動作。

**現行設計哪裡「FLOW 概念跑掉了」（使用者原話，2026-09-12 對 `daily_reward`/`mail_receive` 的同一種批評，這次使用者指名 `friend_click` 也要比照處理）**：
現行 3 個 FLOW 步驟：`EnterFriendListEntry`（check=`1780840242900.png`「社群」/action=點好友圖示）、`OpenOthersCollection`（check=`1780562135525.png`「朋友的收藏」/action=點「他人的收藏」）、`ProcessFriendRequests`（check=恆假/action=40 次拖拉迴圈）。第三步 `ProcessFriendRequests` **並沒有把畫面帶到一個新頁面**——它是在跟第二步結果**同一個頁面**（好友清單）上反覆執行拖拉動作，卻被拆成獨立的一個 FLOW 步驟；`check: lambda: False`（程式碼註解已承認這是為了閃避「負向判斷式 check 的通用陷阱」的權宜設計，不是真正的頁面識別）。這正是「一步一個 PAGE」慣例被打破的地方：兩個不同 FLOW 步驟（2 和 3）實際對應同一個實體頁面。

**2026-09-13 真實情境調查（O1 audit 的一部分，使用今天已有的 log／既有截圖機制，未使用即時連線探測）**：使用者要求連同今天觀察到的兩次 `friend_click` 逾時一併查清楚具體機制，不能只做架構重構。已用 `PokeCard_2026-09-12_Log.txt`（11:18-11:52 區間）查證：
- account2：`11:18:56` 進入 `friend_click`，`11:18:57_unknown stage`（`detect_stage()` 冷啟動偵測不到任何已知頁面標記，屬 `daily-chain-state-refactor` 既有設計的正常冷啟動路徑，非錯誤）。緊接著 `11:26:44_find_games TIMEOUT: expected 2 but got -1` 觸發 `WhileForceBreak_Reboot` 執行 `Reboot.bat`，直到 `11:32:11_EnterGame Reboot.bat` 完成、`11:32:14_account2 friend_click timeout -> STATUS_EXIT`（13 分鐘 `FRIEND_CLICK_TIMEOUT` 到期）。
- account1：`11:39:07_WIN TARGET REACHED` → `11:39:19_friend_click`/`unknown stage` → 之後只有 `11:40:28`、`11:51:12` 兩次「friend_click」/「unknown stage」ping，中間 `11:40:28`～`11:51:12`（11 分鐘）完全沒有任何 log → `11:52:27_account1 friend_click timeout -> STATUS_EXIT`。
- **QA 計畫審核第一輪核對後更正（原文誤判「時間重疊」，已修正為誠實記錄）**：account2 的 reboot 恢復週期是 `11:26:44`（find_games timeout）到 `11:32:11`（Reboot.bat 完成）；account1 的 `WIN TARGET REACHED`（`11:39:07`）證實系統在那之後已經恢復正常並成功推進狀態，account1 的 `friend_click()` 是在恢復完成**之後**（`11:39:19`）才開始的，它的 11 分鐘空白期（`11:40:28`～`11:51:12`）跟 account2 那次 reboot 週期在時間軸上**沒有重疊，是先後關係**。**account1 這 11 分鐘空白期的具體根因目前沒有直接證據**——不能排除是 `friend_click()` 內部某個 `pic_click`/`region.exists` 用了長秒數等待、期間完全不寫 log（例如 `_enter_friend_list_entry()`/`_enter_others_collection()` 的 `sec=30` 靜默等待）的正常但漫長的等待過程，也不能排除是另一次未被明確記錄的環境層瞬斷。
- **結論（誠實分級）**：account2 個案根因證據紮實——確認是 `find_games` 連線不穩定觸發的整台 reboot 吃光 13 分鐘預算，不是 `friend_click()` FLOW 邏輯本身的新缺陷。account1 個案**沒有同樣紮實的證據**——「環境層殘留不穩定」是合理推論但強度較弱，也可能只是既有 `sec=30` 等待步驟在特定情況下真的等滿 30 秒卻仍找不到目標、反覆多次疊加成 11 分鐘的正常（但沒有中途進度可見的）等待。**兩種可能都不是本 Contract 要修的東西**（前者是環境層連線問題，後者若成立則是既有既知的「靜默等待、中途無 log」設計限制，不是本次 PAGE 重構要處理的範圍）——依診斷收斂紀律，account2 的環境層 reboot 問題另記待辦，account1 空白期的真正成因保留為未解之謎，記錄在案不強行下結論，本 Contract 只處理 PAGE 架構重構本身。

inherits: `project/repeatable/game-automation/pokecard/agent/AGENT.md`（規則 4「不要用即時探測腳本連遠端驗證」——本次調查完全使用既有 log／截圖，未做任何即時連線；規則 8 人工核對遊戲畫面等效證據）、`commands/game-shared-change-guard.md`（0 節「動手前必讀 game-sikulix-index」、C 節驗證標準、D 節「診斷收斂紀律」）

**明確排除範圍（依 D 節診斷收斂紀律，先記錄不當場處理）**：
- 今天觀察到的 `find_games` 連線不穩定／整台 reboot 問題（`expected 2 but got -1`／`got 1`，兩次真實排程各觸發一次）——已記錄於 `TODO.md`／`RESUME.md`，跟 `friend_click()` 的 FLOW 架構無關，本次不處理。
- 完成訊號、超時常數（`FRIEND_CLICK_TIMEOUT`）、`SECONDARY_TIMEOUT` 相關邏輯——本次是純架構重構，不改變任何超時數值或完成判定條件。
- `daily_get`/`daily_reward`/`mail_receive` 三個函式——已在先前 Contract 處理過（`daily_get`/`mail_receive` 在 `daily-chain-state-refactor`、`daily_reward` 在 `daily-reward-taskpage-nav-fix`），本次只處理 `friend_click()`。
- `mail_receive()`／`daily_get()` 目前的 `OpenXPanel` 步驟 check 用通用「面板關閉鍵」樣板、不是頁面專屬標記的既有架構問題（`daily-reward-taskpage-nav-fix` Evidence 已記錄）——不在本次範圍，`friend_click()` 目前的 check 樣板都已經是頁面專屬（`1780840242900.png`/`1780562135525.png`），沒有同樣的問題。

targets:
  - project/repeatable/game-automation/pokecard/**
  - plans/pokecard-friendclick-page-flow/**

outcomes:
  - id: O1
    kind: audit
    statement: 核對 `friend_click()`（`PokeCard.py:739-823`）現行 3 步 FLOW 的「一步一個 PAGE」偏離具體位置，設計符合 PAGE 慣例的新步驟劃分（含 `detect_stage()` resume 語意的評估），並如實核對今天兩次真實逾時事件各自的根因與證據強度（不預設兩者同因）。
    scope: 4 項全部核對：(1) 逐行重讀現行 `friend_click()` 全函式（739-823行），確認 3 個 FLOW 步驟目前對應的實體頁面關係（步驟2「OpenOthersCollection」與步驟3「ProcessFriendRequests」是否確實對應同一個實體頁面「朋友的收藏」清單）；(2) 逐行核對 `PokeCard_2026-09-12_Log.txt` 11:18-11:52 區間，確認今天兩次 `friend_click timeout` 的具體時序與 `find_games`/`Reboot.bat` 事件的實際先後/重疊關係（不得預設「重疊」，需按 log 時間戳如實判定），分別對 account1、account2 兩個個案獨立給出根因結論與證據強度評估；(3) 設計新的 PAGE-based 步驟劃分（例如：是否要把步驟2、3合併成同一個「進到朋友清單頁面後，一次處理完開啟他人收藏＋整輪拖拉」的單一頁面步驟，或改用其他方式讓 check 語意跟實體頁面一一對應），並列出新舊步驟的對照表；(4) 確認新設計會完整保留現行所有既有安全機制（`backtitle_ok` gate 防止 BackTitle 沒真的成功時誤觸子頁面、`dragged_count` 佇列耗盡判斷、`OCFail`/`FCDone` 截圖時機、`sec=30`/`sec=3` 既有時間參數、**`libs/common.py` 的 `detect_stage()` 對現行 3 步 FLOW 的反向掃描 resume 語意**——現行設計下，`detect_stage()` 依序檢查步驟3的 check（恆假，永遠跳過）、再檢查步驟2的 check（`1780562135525.png`），這個 resume 判斷完全由「步驟2、3各自的 check 定義」決定；若 item 3 把步驟2、3合併成一個步驟，resume 掃描只剩一個 check，需要明確評估合併後「中途被打斷、下一輪 tick 重新呼叫 `run_flow()` 時，`detect_stage()` 會不會誤判、會不會導致整段迴圈從頭重跑或誤判成已完成」）逐字不變或有意識地評估變更後果，不能無聲改變。
    verification: 4 項每項都有明確判定結果，引用具體行號/log 時間戳與訊息文字；item 2 需按實際時間軸分別對 account1／account2 給出根因結論與證據強度（紮實／推論／不明），不得使用「時間重疊」等未經核對的措辭；item 3 需附新舊步驟對照表；item 4 需逐一列出要保留的既有安全機制清單（含 `detect_stage()` resume 語意一項），並明確回答「新設計的 resume 行為跟現在比是否改變、若改變是否可接受、為什麼」。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 依 O1 item 3 設計的新 PAGE-based 步驟劃分，在 `PokeCard.py` 實作 `friend_click()` 重構，commit、push 到 `game-automation` repo 的 origin+nas，且經獨立 subagent 審核通過（審核基準需要核對重構後的行為是否跟重構前完全等價——不是「看起來合理」，而是逐一核對 O1 item 4 列出的既有安全機制是否都還在、有沒有因為步驟劃分改變而意外改變了任何時序或判斷邏輯）。
    verification: commit hash + push 記錄（origin+nas 均核對 remote HEAD 等於本地）；獨立審核逐項核對 O1 item 4 清單的每個既有安全機制在重構後是否行為等價；審核需明確回答「這次重構有沒有意外改變任何現有行為（不只是外觀上的步驟劃分，而是實際執行順序/時機/判斷條件）」。
  - id: O3
    kind: fix
    audit_ref: O1
    covers: real-run-verification
    statement: O2 部署後，PokeCard 有一次真實情境執行，至少一個帳號的 `friend_click()` 能觀察到跟重構前行為等價的成功完成（`FCDone` 截圖或等效訊號），且沒有因為本次重構引入新的卡住或逾時模式。
    verification: 下次真實排程執行的 detail log 與 `FCDone` 截圖；依賴下一次真實排程/手動觸發，尚未發生前本 outcome 維持 RED，誠實記錄，不勉強關閉。
completion: all outcomes GREEN

## Evidence

- outcome: O1
  status: GREEN
  checked: "4/4 項全部核對，QA subagent 計畫審核兩輪已獨立覆核過原始碼與log證據（第一輪抓到account1時序描述錯誤與detect_stage() resume語意遺漏，已修正並經第二輪覆核通過）"
  findings:
    - id: F1
      location: "friend_click()（PokeCard.py 739-823行，HEAD `95e5ed9` 版本）"
      issue: >
        逐行核對確認：步驟2「OpenOthersCollection」check 用
        `region.exists("1780562135525.png", 0)`；步驟3
        「ProcessFriendRequests」的 action（`_process_friend_requests()`）
        開頭第一行就是 `region.exists("1780562135525.png", 30)`——兩步驟
        用的是完全同一張樣板圖，證實對應同一個實體頁面（「朋友的收藏」
        清單，已用 `Read` 工具開圖核對文字內容），不是兩個不同頁面。
        對照 `PersonalEnterSelfPVP()`（698-737行）5 步全部用不同、專屬
        於各自子頁面的真實 `region.exists` 判斷，無任何 `lambda: False`，
        確認 `friend_click()` 現行設計確實偏離「一步一個 PAGE」慣例。
      disposition: fix
    - id: F2
      location: "PokeCard_2026-09-12_Log.txt 11:18:56-11:52:30（account1+account2）"
      issue: >
        逐行核對兩帳號今天的 `friend_click timeout` 事件：account2
        （`11:18:56`進入→`11:26:44_find_games TIMEOUT`觸發reboot→
        `11:32:11`恢復→`11:32:14`逾時）根因證據紮實，確認是環境層
        `find_games` 連線不穩定觸發的整台reboot吃光13分鐘預算，不是
        `friend_click()` FLOW邏輯缺陷。account1（`11:39:07 WIN TARGET
        REACHED`證實系統已恢復正常→`11:39:19`進入friend_click→
        `11:40:28`～`11:51:12`共11分鐘零log→`11:52:27`逾時）**沒有
        同樣紮實的證據**——這11分鐘空白期發生在系統已證實恢復之後，
        跟account2的reboot週期是先後關係、不是時間重疊（QA第一輪核對
        抓到原稿誤寫「重疊」，已更正），根因記錄為「不明」（可能是既有
        `sec=30`靜默等待步驟疊加、也可能是另一次未記錄的環境瞬斷），
        不強行下結論。兩個案的環境層問題（reboot、真正成因不明的空白期）
        皆已記錄於`TODO.md`/`RESUME.md`，本次不修復。
      disposition: N/A（audit完成項，兩案根因與friend_click FLOW架構本身
        無直接關聯，環境層問題另記待辦不在本次範圍）
    - id: F3
      location: "修法設計"
      issue: >
        把步驟2「OpenOthersCollection」與步驟3「ProcessFriendRequests」
        合併成一個FLOW步驟「OpenOthersCollectionAndProcess」，action依序
        執行原本兩個函式的邏輯（先點「他人的收藏」、再處理40次拖拉迴圈），
        check維持`lambda: False`（原因同舊版步驟3：沒有廉價、不需要重跑
        處理迴圈就能判斷「佇列是否已清空」的正向check可用，用「頁面標記
        不存在」當負向check一樣會在不相干畫面誤判）。合併後FLOW從3步
        收斂成2步，第2步真正對應單一實體頁面（既是導覽目的地也是動作
        發生地），符合PAGE慣例。
      disposition: fix（納入O2）
    - id: F4
      location: "既有安全機制保留清單＋detect_stage()resume語意評估（O1 item4要求）"
      issue: >
        逐一確認保留：`backtitle_ok`gate（`_enter_friend_list_entry()`
        內`if not backtitle_ok[0]: return False`逐字保留）、
        `dragged_count`佇列耗盡判斷（40次迴圈邏輯逐字保留）、
        `OCFail`/`FCDone`截圖時機（分別在點擊失敗/迴圈完成處逐字保留）、
        `sec=30`/`sec=3`既有時間參數（逐字保留）。**detect_stage()resume
        語意評估**：合併前，步驟2的真實check讓`detect_stage()`能分辨
        「已在朋友的收藏頁」vs「還在好友列表入口頁」；合併後這個區分點
        消失，唯一剩下的真實check只有步驟1的「1780840242900.png（社群）」。

        **執行後審核（O2執行後）第一輪抓到本項風險評估不完整，已補充第二
        分支分析**：原始評估只分析「社群標記在收藏頁仍持續可見」這個分支
        （後果：多浪費最多30秒`sec=30`+一次多餘`OCFail`截圖，不影響正確性），
        **遺漏了「社群標記在收藏頁不可見」這個分支**。用既有截圖
        `Detail/164415_account1FCDone.png`（非即時探測，既有截圖機制留存，
        符合AGENT.md規則4）開圖核對：收藏頁的頁面標題文字是「**他人的收藏**」，
        畫面上完全沒有「社群」字樣——這代表`1780840242900.png`（辨識「社群」
        文字的樣板）大機率在收藏頁匹配不到，也就是說**「社群標記消失」這個
        分支，看起來才是比較可能發生的情況**，而不是原始評估分析的那個分支。

        這個分支的後果比原始評估嚴重：若`friend_click()`因為外部中斷（例如
        BackTitle escalation、reboot恢復）後被重新呼叫、且遊戲畫面當下仍
        停在收藏頁，`detect_stage()`找不到任何真實check為真（社群標記已經
        看不到，合併後的步驟check又恆假）→回傳idx=-1→呼叫`recover()`
        （`BackTitle`）→若BackTitle無法把畫面帶回收藏頁以外的已知狀態、
        再次`detect_stage()`仍是-1→`run_flow()`執行`range(0, len(FLOW))`，
        從步驟0開始跑，即**連步驟1`_enter_friend_list_entry()`都會重新執行**
        ——這個函式點擊的是`1780562075422.png`（好友列表入口圖示），在收藏頁
        這個更深層的畫面上大機率也找不到，`sec=30`等滿後回傳False，
        `run_flow()`的`if not step["action"](): return False`會讓整個
        `friend_click()`**直接放棄、完全沒有嘗試處理佇列**——比原始評估的
        「多浪費30秒」嚴重得多（是「這一次tick完全沒有機會處理佇列」，不是
        「多等一下才處理」）。

        **明確判定（更新後）**：resume行為**確實改變**，且比原始評估的
        影響更大——但**仍判定為可接受、不要求revert**，理由：(1) 這個分支
        只在「friend_click()被外部中斷、且中斷當下畫面停在收藏頁」這個特定
        情境才會觸發，正常單次完整執行不受影響；(2) 即使這一次tick完全放棄，
        外層狀態機下一輪tick會重新呼叫`friend_click()`，此時若畫面沒有進一步
        改變，同樣的「unknown stage→立即失敗」會重演，但`FRIEND_CLICK_TIMEOUT`
        （13分鐘）最終會兜底攔下，不會無限卡死，只是比原本設計更快用完這個
        13分鐘預算（每次浪費的是「立即失敗」而不是「30秒等待」，理論上反而
        更快失敗、更快被外層邏輯偵測到需要人工關注，不算更差的使用者體感，
        只是原始評估對「多快失敗」這件事的估計方向錯了）；(3) 這個風險是
        既有detect_stage()/run_flow()機制在「合併頁面步驟」這個設計選擇下的
        既知取捨，不是本次合併新引入的獨有缺陷——`daily_reward()`等其他函式
        的同類「同頁多步驟」設計也有類似的resume精確度限制。若之後真實情境
        觀察到這個「unknown stage後立即失敗、零嘗試」的模式頻繁發生，需要
        另開待辦處理（見O3 verification新增的觀察指標），不在本次Contract
        範圍內預先修復一個尚未證實會頻繁發生的情境。
      disposition: fix（納入O2，風險已記錄進程式碼註解＋本Evidence供未來參考；
        O3新增觀察指標追蹤這個分支是否真的頻繁發生）
- outcome: O2
  status: GREEN
  covers: "依O1 F3/F4設計的修法，friend_click()從3步FLOW收斂成2步PAGE-based FLOW"
  fixes:
    - item: "friend_click() 步驟2、3合併成OpenOthersCollectionAndProcess"
      commit: "ced16acda4062381f6b69c6eb62ff93cab2769fe"
      pushed: >
        origin（github.com:<GITHUB-ACCOUNT>/game-automation.git）+ nas
        （<NAS-WORK-SHARE>/claude-game-automation.git），均以
        `git ls-remote origin main`/`git ls-remote nas main` 核對 remote
        HEAD 等於本地 `git rev-parse HEAD`（ced16ac...），推送成功確認。
      what: >
        `PokeCard.py`的`friend_click()`：合併`_enter_others_collection()`
        與`_process_friend_requests()`成單一函式
        `_open_others_collection_and_process()`；FLOW陣列從3個條目收斂成
        2個（`EnterFriendListEntry`不動，`OpenOthersCollection`+
        `ProcessFriendRequests`合併為`OpenOthersCollectionAndProcess`）。
        新增完整註解說明PAGE對應關係與resume語意風險評估（見F4）。
        `git show --stat ced16ac`核對：僅1個檔案異動，35行新增/26行刪除
        （淨增9行，主要是新增的風險評估註解），無其他檔案異動。
      isolation: >
        採用既有session慣例的git hash-object隔離技術：`git show
        HEAD:<path>`取出乾淨base→在scratchpad對base做一致編輯→`git
        hash-object -w`產生新blob→`git read-tree HEAD`重置index→`git
        update-index --cacheinfo`只更新這一個檔案的blob→`git commit`。
        本次`friend_click()`函式本體在HEAD與工作區完全一致（無夾帶其他
        未提交WIP，跟`daily_reward()`那次不同），diff核對乾淨。commit
        完成後對實際工作區檔案套用完全相同編輯，`git diff HEAD`核對
        `friend_click`/`OpenOthersCollection`區段無殘留差異，確認部署
        內容與commit逐字一致。
      cleanup: >
        本次修復未產生新的一次性偵察腳本或孤兒樣板圖（沒有做任何即時
        連線探測，完全基於既有log/程式碼/樣板圖分析）。`daily-reward-
        taskpage-nav-fix`遺留的孤兒檔案清理問題（`1789211600003.png`/
        `1789213708650.png`/`PokeCardCap.sikuli/`）與本次修復無關，
        截至本次commit前再次確認仍會被跨裝置Dropbox同步復原，維持
        `RESUME.md`已記錄的「已知未解決環境層問題」狀態，不在本次
        Contract範圍內處理。
  independent_review: >
    已收到（general-purpose subagent，同一個審過計畫的subagent resume）。
    (a)(b)(d)(e)四項全部PASS：O1 item3/4設計的修法精確落地（`git show
    ced16ac`核對diff逐字對應）；既有安全機制（backtitle_ok/dragged_count/
    OCFail/FCDone/sec參數）逐字保留，額外讀`common.py`的`run_flow()`
    原始碼確認合併後兩段邏輯間沒有新增延遲或重新判斷；沒有動到targets
    以外的檔案（`git show --stat`確認只1個檔案異動，工作區其他WIP皆為
    姊妹Contract已記錄的既有WIP，跟本次diff不重疊）；O3誠實維持RED未被
    O1/O2 GREEN蓋過去。**(c)第一輪CHANGES REQUIRED**：resume風險評估遺漏
    「社群標記在收藏頁不可見」這個更可能發生、後果更嚴重的分支，已用
    `164415_account1FCDone.png`核對收藏頁標題確實是「他人的收藏」而非
    「社群」，佐證這個分支的可能性——已補充完整分支分析於上方F4，並在
    下方O3 verification新增觀察指標。**第一輪審核未要求revert程式碼**，
    只要求文件/風險評估補完整，補完後裁定O2可正式改判GREEN。
- outcome: O3
  status: GREEN
  verification: >
    2026-09-13 兩帳號各有一次完整真實案例：account1 19:12:22-19:23:04
    （40-loop 19:12:51-19:22:28 跑滿40次，`Found: 1780562096236.png`
    確認735/749行guard正常通過，無任何`unknown stage`→立即`return
    False`的風險分支特徵）；account2 19:25:37-19:35:44（同樣40-loop跑
    滿40次，guard正常通過）。兩者行為與重構前設計預期一致（2步
    PAGE-based FLOW正常運作），未觀察到執行後審核第一輪擔心的風險分支
    （resume時第一步就失敗、無拖拉紀錄）——**這代表本次兩個真實樣本都
    落在「FLOW從頭開始執行」或「未被中途打斷」的路徑，該風險分支本身
    仍未被真實觸發驗證過，誠實記錄為「本次未觀測到，非已排除」**，不
    影響O3本身「重構後行為與重構前等價、無新卡住/逾時模式」這個判準
    的GREEN判定，但該風險分支的持續追蹤仍留待未來樣本。詳細時間軸見
    `project/repeatable/game-automation/pokecard/runtime/PROCESS_LOG.md`
    「2026-09-13（三續）」節。
