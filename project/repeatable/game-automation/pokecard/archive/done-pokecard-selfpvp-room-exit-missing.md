# pokecard-selfpvp-room-exit-missing（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/pokecard-selfpvp-room-exit-missing`，2026-12-19 轉入；狀態判定：完成（plan 內 outcome 皆 GREEN 或原資料夾帶 (done)）。
- 個資已換成佔位符。

---

## Contract

objective: 診斷並修復「PokeCard self-pvp 對戰打完最後一場（`win_target` 達成）後，畫面停留在『私人對戰賽』私人房間 lobby，`BackTitle()` 完全不認得這個畫面，導致 `friend_click()` 逾時、兩帳號都收不到每日獎勵」這個新卡點——這是 `plans/pokecard-daily-collection-verified/` Contract O3 真實情境驗證（2026-09-11 08:34、16:01 兩次自然觸發）撞到的、超出該 Contract O1 五項稽核範圍的新發現，另開本 Contract 處理，避免違反 CONTRACT.md 規則 7（已有 Evidence 的 outcome 不得回頭放寬/擴大 scope）。**本 Contract 的完成範圍明確窄於使用者對整個「每日任務收取失敗」問題的原始要求**：本 Contract 全部 GREEN 只代表「私人房間卡點」這一個具體機制被解決，**不代表**「兩個帳號都確認收取成功」這個更大的完成判定已經達成——那個更大的判定，其驗證責任持續歸屬 `plans/pokecard-daily-collection-verified/` 自己的 O3，不因本 Contract 關閉而自動視為達成，兩者是包含關係，不是取代關係。

inherits: `project/repeatable/game-automation/pokecard/agent/AGENT.md`（規則 8）、`commands/game-shared-change-guard.md`（0 節「動手前必讀 game-sikulix-index」、C 節驗證標準）、`skills/game-sikulix-template-recapture`（本次很可能需要裁切新樣板圖，適用該 SOP）

targets:
  - project/repeatable/game-automation/pokecard/**
  - plans/pokecard-selfpvp-room-exit-missing/**

outcomes:
  - id: O1
    kind: audit
    statement: 核對「self-pvp 打完最後一場後沒有離開私人房間」這個根因假說是否成立，並確認具體缺陷位置與修復需要的素材（是否需要新樣板圖）。
    scope: 5 項全部核對：(1) `handle_enter()`（`PokeCard.py:916-926`）`win_target` 達成分支，確認是否真的直接跳 `STATUS_FRIEND_CLICK`、沒有任何離開私人房間的步驟；(2) `BattleReturn()`（`PokeCard.py:419-431`）用來判定「戰鬥已返回」的兩個 marker（`1779454087100.png`／`1780300945077.png`）的實際畫面內容——已初步核對 `1780300945077.png` 就是私人房間畫面上的「對戰！」按鈕文字本身，需要在 O1 執行時完整記錄這個發現並確認 `1779454087100.png` 的內容，判定這兩個 marker 對「打完最後一場」這個情境是否本來就會在房間畫面裡持續成立（造成 `BattleReturn` 誤判「已返回」但其實只是回到房間、不是回到主畫面）；(3) `BackTitle()`（`PokeCard.py:311-359`）的 7 個已知彈窗樣板圖，逐一核對是否真的沒有一個對應這個私人房間畫面或其返回箭頭；(4) 是否已有可用的「離開房間」樣板圖素材（返回箭頭按鈕），還是需要走 `game-sikulix-template-recapture` SOP 新裁切——已知至少有兩張現成的乾淨截圖可以直接裁切，不需要即時連線探測（`Ankulua/0AutoLog/Detail/160131_account2FCDone.png`、`084502_account1FCStuck.png` 等，畫面上返回箭頭清晰可見）；(5) 全檔案窮舉 `STATUS_FRIEND_CLICK` 的所有賦值位置（`grep -n "STATUS_FRIEND_CLICK ="` 全部命中點），確認 `handle_enter()` 916-926 是否真的是唯一入口，還是有其他路徑也會轉進 `STATUS_FRIEND_CLICK` 而同樣繞過離開私人房間的步驟；另外核對 `PersonalEnterSelfPVP()`（656-713）自己的 `run_flow` 內建復原路徑（本身就是 `lambda: BackTitle(acc)`）在對戰迴圈**中途**（尚未達成 `win_target`、下一輪又要進場battle）是否也可能因為同一畫面卡住——若中途也會卡在這個畫面，代表缺陷不只發生在「打完最後一場」這個單一時間點，修復範圍需要一併涵蓋。
    verification: 5 項每項都有明確判定結果，引用具體行號/截圖檔名／grep 結果；item 2 的「BattleReturn 是否誤判」判定，需明確回答「是」或「否」（不能含糊），這是後續修復方案（要不要動 BattleReturn，還是只在 handle_enter 加離開步驟）的關鍵前提；item 5 若發現 `handle_enter` 不是唯一入口，或中途迴圈也有同款風險，O2 的修復範圍必須涵蓋全部找到的入口，不能只修最初發現的那一個。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 根據 O1 確認的根因，在 `PokeCard.py` 實作修復（很可能是：`handle_enter()` 的 `win_target` 達成分支，在 `target == "self_pvp"` 時，轉 `STATUS_FRIEND_CLICK` 前先明確點擊離開私人房間的返回箭頭；若需要新樣板圖，依 `game-sikulix-template-recapture` SOP 從既有截圖裁切，不需要即時連線探測），commit、push 到 `game-automation` repo 的 origin+nas，且經獨立 subagent 審核通過（審核基準明確追溯到 O1 找出的具體缺陷機制，不能只判定「新程式碼看起來合理」）。
    verification: 每個 fix 項目都有 commit hash + push 記錄（含樣板圖檔案本身，若有新增）；獨立審核結論須明確回答「這次修改是否解決了 O1 指認的具體機制（私人房間畫面沒有明確離開步驟）、有沒有引入新問題（例如誤觸其他畫面、跟既有 self-pvp 迴圈邏輯衝突）」。
  - id: O3
    kind: fix
    audit_ref: O1
    covers: real-run-verification
    statement: O2 部署後，PokeCard 有一次真實情境執行，self-pvp 打完最後一場後，至少能觀察到帳號不再卡在私人房間畫面這個特定卡點上。**明確聲明範圍邊界**：本 outcome GREEN 只代表「私人房間卡點」這個具體機制不再重現，不要求也不代表這次一定完整跑完全部四個每日任務步驟、不代表滿足 `pokecard-daily-collection-verified` Contract 自己 O3 定義的完整證據鏈——那個更大的「兩帳號都確認收取成功」判定，持續由該 Contract 自己的 O3 負責驗證，本 outcome 關閉不會、也不應該被拿來當作那個判定已經達成的證據。
    verification: 下次真實情境的 `friend_click timeout` 事故（若還有）診斷截圖，畫面內容不再是私人房間 lobby；或帳號成功走出 `friend_click()` 沒有逾時。依賴下一次真實排程/手動觸發，尚未發生前本 outcome 維持 RED，誠實記錄，不勉強關閉。
completion: all outcomes GREEN

## Evidence

- outcome: O1
  checked: "5/5 項全部核對，均直接讀取本次執行當下的 PokeCard.py 現行原始碼（非引用先前 session 的文件描述），並實際開圖核對截圖/樣板圖像素內容"
  enumeration: >
    (1) `handle_enter()` win_target 達成分支全段讀取（修復前 `PokeCard.py:916-926`）；
    (2) `Read` 工具直接開 `1779454087100.png`／`1780300945077.png` 兩張樣板圖看像素內容，
    並開 `084502_account1FCStuck.png`／`160131_account2FCDone.png` 兩張真實卡點截圖比對；
    (3) `BackTitle()` 全函式讀取（`PokeCard.py:311-359`），逐一開 7 個已知彈窗樣板圖
    （`1780391987468.png`/`1780897946996.png`/`1779956013586.png`/`1779956094016.png`/
    `1788267355729.png`/`1780476935204.png`/`1782186046130.png`）看內容；
    (4) 開兩張候選卡點截圖確認返回箭頭圖示乾淨可裁；
    (5) 全檔 `grep -n "STATUS_FRIEND_CLICK ="` + 讀 `PersonalEnterSelfPVP()`（674-713）
    與 `libs/common.py` 的 `detect_stage()`/`run_flow()`（720-750）原始碼。
  findings:
    - id: F1
      location: "PokeCard.py:916-926（handle_enter() win_target 達成分支，修復前現行碼）"
      issue: >
        逐行核對確認：919 行 `if acc["win_count"] >= acc["win_target"]:` 成立後，
        921-925 行只有兩個分支——`daily_reward` 已存在則 922 行直接
        `STATUS_EXIT`；否則 924-925 行直接 `acc["status_time"] = time.time()` +
        `acc["status"] = STATUS_FRIEND_CLICK`，**零離開私人房間的步驟**，
        跟 926 行 `return` 之間沒有任何 `pic_click`/`BackTitle` 呼叫。
        假說成立。
      disposition: fix
    - id: F2
      location: "PokeCard.py:419-431（BattleReturn()）+ 兩張樣板圖像素內容 + 兩張真實卡點截圖"
      issue: >
        `1780300945077.png` 開圖內容就是「對戰！」四字按鈕文字本身
        （BattleReturn 427/429 行 OR 條件其中一項）；`1779454087100.png`
        （45×55px 小圖示）經裁圖比對，跟 `160131_account2FCDone.png`
        底部導覽列第二個圖示（座標約 x:1250-1290,y:940-985 一帶）像素內容
        幾乎一致，是全畫面通用的底部導覽列圖示，不是「已返回主流程」專屬指標。
        兩張真實卡點截圖（`084502_account1FCStuck.png`/`160131_account2FCDone.png`）
        均清楚顯示「私人對戰賽」房間畫面上同時看得到「對戰！」按鈕跟底部導覽列，
        代表 `BattleReturn()` 的兩個 OR 條件在停留於私人房間時都會持續成立。
        **明確判定：是**——`BattleReturn()` 在「打完最後一場、仍停留房間內」
        這個情境會誤判為「已返回」。
      disposition: fix
    - id: F3
      location: "PokeCard.py:344-357（BackTitle() 7 個已知彈窗樣板圖，逐張開圖核對）"
      issue: >
        7 張圖逐一開圖確認內容：`1780391987468.png`/`1780897946996.png` 是
        「有(被)中斷的對戰...」續戰確認彈窗；`1779956013586.png` 是「即將開始
        下載更新資料」下載提示彈窗；`1779956094016.png` 是「為回到標題畫面，
        遊戲將重新啟動」重啟提示彈窗；`1788267355729.png` 是「獲得道具」
        獲得道具橫幅；`1780476935204.png` 是「發生連線異常」連線錯誤彈窗；
        `1782186046130.png` 是「選擇牌組」選擇牌組提示。全部是疊加在畫面上的
        彈窗/橫幅文字框，跟兩張真實卡點截圖裡「私人對戰賽」這個乾淨無彈窗的
        全螢幕房間畫面完全不同構圖，沒有一個對應得上。假說成立。
      disposition: fix
    - id: F4
      location: "084502_account1FCStuck.png（帳號1）/ 160131_account2FCDone.png（帳號2）"
      issue: >
        兩張截圖各自的左/右視窗都清楚顯示「對戰！」按鈕正下方一個獨立、
        乾淨、無鄰近元素重疊的圓形返回箭頭（↩）圖示按鈕，用 grid-overlay
        （`game-sikulix-template-recapture` SOP §3，10px 格線+4倍放大）
        讀出精確邊界約 x:528-604,y:826-904（原圖像素座標，取自
        `084502_account1FCStuck.png` 左視窗）。素材可直接裁切使用，
        不需要即時連線探測。
      disposition: fix
    - id: F5
      location: "全檔 grep STATUS_FRIEND_CLICK= + PersonalEnterSelfPVP()(674-713) + common.py detect_stage/run_flow(720-750)"
      issue: >
        `grep -n "STATUS_FRIEND_CLICK ="` 全檔只有一個賦值命中點（925 行，
        修復前行號），另兩處命中分別是 110 行的字串常數定義跟 1228 行的
        dispatch table 映射，均非賦值。`handle_enter()` 925 行是唯一入口，
        F1 涵蓋完整。另外獨立推導 `PersonalEnterSelfPVP()` 的 `run_flow`
        復原路徑（`lambda: BackTitle(acc)`）在對戰**中途**（尚未達成
        win_target）是否會卡在同一畫面：`detect_stage()`（common.py:720-728）
        從 FLOW 最後一步往前掃描，`PersonalEnterSelfPVP` 的最後一步
        `"Enter_self_pvp_password"`（PokeCard.py:703-707）的 check 是
        `region.exists("pvp_password_ready_marker.png", 0)`——這個 marker
        在私人房間裡（密語已設定完成狀態）每輪對戰結束後仍會持續存在，
        所以 `detect_stage` 會在 idx=4（最後一步）就命中，`run_flow()` 的
        `for i in range(idx+1, len(FLOW))` = `range(5,5)` 是空迴圈，直接
        `return True`，**完全不會呼叫到 `recover`（`BackTitle(acc)`）**。
        結論：中途迴圈**不會**卡在這個房間畫面上，這是設計上「已在房間內
        密語已就緒」跟「需要重新走完整個 FLOW」的正確區分，不是巧合。
        修復範圍維持只涵蓋 `handle_enter()` 的 win_target 達成分支即可，
        不需要涵蓋 `PersonalEnterSelfPVP()` 自己的復原路徑。
      disposition: accept（現況正確，不需修復）
- outcome: O2
  covers: "O1 disposition=fix 的四項（F1/F2/F3/F4 共同指向同一個修復點：handle_enter() win_target 達成分支補上離開私人房間步驟）"
  fixes:
    - item: "F1/F2/F3/F4 綜合修復"
      commit: "4deb2a2fd23d6b3ddcf779297511efd4a0532318"
      pushed: "origin（github.com:<GITHUB-ACCOUNT>/game-automation.git）+ nas（<NAS-WORK-SHARE>/claude-game-automation.git），
      均以 `git ls-remote origin main`/`git ls-remote nas main` 核對 remote HEAD 等於本地 `git rev-parse HEAD`
      （4deb2a2...），推送成功確認。"
      what: >
        新裁樣板圖 `1789122209416.png`（裁自 `084502_account1FCStuck.png`，
        圓形返回箭頭按鈕本體，座標約 x:528-604,y:826-904，不含任何鄰近元素，
        依 `game-sikulix-template-recapture` SOP §3 grid-overlay + §6.3/6.4
        裁圖規範）存入 `PokeCard.sikuli/` 資料夾。`handle_enter()` 916-926
        （修復後 916-948）win_target 達成分支的 `daily_reward` 未領取分支內，
        轉 `STATUS_FRIEND_CLICK` 前新增
        `if acc["target"] == "self_pvp": common.pic_click("1789122209416.png", sec=10, region=acc["region"])`，
        用 `common.pic_click()`（非硬寫死座標）點擊離開私人房間。只在
        `target == "self_pvp"` 時執行，不影響 `pool`/`limit`/`random` 三種
        目標既有行為，也不影響 `STATUS_EXIT` 分支。
      note: >
        commit 前 `git status`/`git diff` 確認工作樹存在長期未 commit 的
        `self_pvp_win`/`pool_target`/`pool_team_check`/`pool_team_select`/
        `RunPool()` WIP（跟本 Contract 無關）。採用 `git show HEAD:<path>`
        取出乾淨 base → 在 scratchpad 對 base 做跟工作區一致的文字編輯 →
        `git hash-object -w` + `git update-index --cacheinfo` 直接產生只含
        本次修復的 commit，完全不寫工作區檔案。`git diff --cached` 核對過
        staged 內容只有 handle_enter 新增的 22 行 + 新 PNG，跟上述 WIP
        變數名稱零重疊。
  independent_review: >
    已收到（general-purpose subagent，獨立讀取現行 PokeCard.py 全文
    `handle_enter`/`BattleReturn`/`BackTitle`/`PersonalEnterSelfPVP`
    + `libs/common.py` 的 `detect_stage`/`run_flow`/`pic_click` 原始碼，
    另外用 `git show 4deb2a2` 自己重新核對 diff，未採信本 session 摘要）。
    六項查核點結論：(1) 機制對應：Yes——獨立重新追出
    `handle_battle_end`→`BattleReturn` True→`STATUS_ENTER`→`handle_enter`
    win_target 分支這條路徑，確認舊碼在仍停留私人房間畫面時就會直接推進到
    `STATUS_FRIEND_CLICK`，跟 O1 F1/F2/F3 判定一致；(2) 新樣板圖裁切：Yes，
    緊密不含鄰接元素，且獨立從 `160131_account2FCDone.png` 另裁一次同一
    圖示位置比對像素吻合；(3) 點擊位置與範圍：Yes，逐行確認只在
    `target=="self_pvp"` 且 `daily_reward` 未領取分支內執行，不影響
    `STATUS_EXIT`/`pool`/`limit`/`random`；(4) 中途迴圈是否也需要同樣修復：
    獨立重新推導 `detect_stage`/`run_flow` 邏輯，結論跟 O1 F5 一致——不需要，
    且指出中途對房間畫面加離開點擊反而是錯誤行為（會打斷正常連續對戰）；
    (5) WIP 汙染：No，`git show 4deb2a2` diff 對 `self_pvp_win`/`pool_target`/
    `pool_team_check`/`pool_team_select`/`RunPool(` grep 零命中；(6) 點擊
    timing/robustness：確認 `sec=10` 是真實有界等待（非 `sec=0` 陷阱），
    `pic_click` 在 Not Found 時不拋例外、原樣 fallthrough 到既有的
    `STATUS_FRIEND_CLICK` 賦值，此修改只會變好、不會比修復前差。
    **新增一項待記錄的低風險觀察**（非本次修復的阻擋項）：獨立審核額外
    從 `160131_account2FCDone.png` 的「他人的收藏」畫面裁出同款返回箭頭
    圖示比對，發現這個圓形返回箭頭並非私人房間專屬、是遊戲內通用的返回
    UI 元件；目前因為這行新增的點擊只會在 `handle_battle_end`→
    `STATUS_ENTER`→`handle_enter` win_target 剛達成這個特定狀態機時間點
    執行，結構上不可能在「他人的收藏」畫面被誤觸發，暫不構成風險，但屬於
    「順序保證、非圖像本身唯一性保證」的脆弱點，已記錄進
    `project/repeatable/game-automation/pokecard/runtime/RESUME.md`，供未來
    改動 `handle_enter()` 狀態轉移邏輯時重新核對。
    總結論：commit `4deb2a2` 確實解決 O1 指認的具體機制，範圍正確、無 WIP
    汙染、無新增阻擋風險。
- outcome: O3
  status: GREEN
  evidence: >
    2026-09-11 18:26 commit `4deb2a2` 部署後，第一次自然觸發於 20:18-20:46
    （`RunSelfPVP START win_target=5` 20:18:47）：account1 WIN TARGET
    20:25:15→friend_click timeout 20:36:08；account2 WIN TARGET
    20:36:10→friend_click timeout 20:46:48。直接 `Read` 開兩張新診斷截圖
    `203608_account1FCStuck.png`／`204648_account2FCStuck.png`（非採信
    log 文字描述）核對畫面內容：account1 為乾淨標題畫面，account2 為
    載入骨架畫面，**均非**「私人對戰賽」房間 lobby（跟修復前
    `084502_account1FCStuck.png`／`160155_account1FCStuck.png` 等清楚可見
    「私人對戰賽」文字與房間 UI 的畫面明顯不同構圖）。同時 detail log
    `20:36:21_[pic_click][exist] Not Found: 1789122209416.png`（本次修復
    新增的返回箭頭樣板圖呼叫）證實新程式碼確實有執行到。兩帳號這次仍雙雙
    卡在 `friend_click timeout`，但根因是另一個新機制（40-loop 佇列耗盡
    誤判為失敗、跟 SECONDARY_TIMEOUT 幾乎同量級撞期），記錄於
    `pokecard-daily-collection-verified` 自己 O3 的 attempt_log_2，不影響
    本 outcome 的判定範圍——本 outcome 只判定「私人房間卡點」這個具體
    機制是否重現，兩次真實案例（修復前 08:34/16:01 vs 修復後 20:36/20:46）
    對照下確認不再重現，verification 條件（畫面內容不再是私人房間 lobby）
    滿足，判定 GREEN。
