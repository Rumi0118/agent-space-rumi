# pokecard-f10-ad-loop-regression（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/pokecard-f10-ad-loop-regression`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 個資已換成佔位符。

---

## Contract

objective: 診斷「PokeCard F10 三輪修復（`c05a187`）後跑的這一輪，account1、account2 每日任務鏈路（friend_click）**同時**卡住逾時，比修復前（僅 account1 單獨受影響）更差」這起回歸事故的根因；依 `commands/game-shared-change-guard.md` B-1 方法論，先排除共用資源/環境因素造成的巧合，才能下「是程式碼修復本身造成回歸」的結論；若確認是程式碼問題，設計、實作、經獨立審核通過修復；若判定非程式碼問題，需有充分證據佐證並記錄根因與後續觀察方式。

inherits: `project/repeatable/game-automation/pokecard/agent/AGENT.md`（規則 8）、`commands/game-shared-change-guard.md`（B-1、C 節）

targets:
  - project/repeatable/game-automation/pokecard/**
  - plans/pokecard-f10-ad-loop-regression/**

outcomes:
  - id: O1
    kind: audit
    statement: 窮盡蒐集並比對本次事故（2026-09-09 17:06:21-17:16:45 這輪 RunSelfPVP）的全部可得證據，依 B-1 方法論判定根因是「c05a187 程式碼邏輯缺陷造成回歸」還是「共用資源/環境因素（例如 MuMu 強制廣告反覆出現）造成的巧合，非程式碼回歸」，並產出明確、有證據支持的結論。
    scope: 6 項證據來源全部核對：(1) `Ankulua/0AutoLog/PokeCard_2026-09-09_Log.txt` 本次事故時間窗口（17:06-17:17）全文；(2) `Ankulua/0AutoLog/Detail/PokeCard_2026-09-09_Log.txt` 同時間窗口全部 pic_click 記錄；(3) 兩張診斷截圖 `171638_account1FCStuck.png`／`171641_account2FCStuck.png`；(4) `c05a187` 部署前（2026-09-06～09-08）**三天全部**的 SECONDARY_TIMEOUT 逾時事故 detail log（不限 friend_click，含 daily_get/daily_reward/mail_receive 同類逾時——B-1 案例本身即橫跨 friend_click 與 daily_get），逐一列出事故時間、blank-window 長度、BackTitle ad found／home icon found 頻率，全部比對，不得只挑一天，`checked` 需回報「X/3 天全部核對」；(5) `c05a187` 對 `friend_click()`/`daily_reward()` 的完整 diff，逐行核對新 guard 邏輯在「反覆出現的廣告/彈窗」情境下的行為，跟舊版（未 gate 版本）行為差異；(6) `project/repeatable/game-automation/pokecard/runtime/RESUME.md`「F10」章節已記載的兩次歷史交錯比對紀錄（09-08 17:01-17:12 friend_click、09-08 01:18-01:28 daily_get），將本次 17:06-17:16 事故與這兩筆既有記錄做第三點比對——blank-window 長度、恢復時機是否同一模式。
    verification: 6 項證據來源逐一有明確查驗結果並引用具體行號/時間戳（項目 4 需回報「X/3 天全部核對」，不得只查一天就停）；最終根因判定需明確回答「c05a187 是否是造成本次比修復前更差的原因」，回答不得含糊（例如「可能是」不算數，需有證據支持的是/否），且需明確排除或確認共用資源解釋——若項目 6 的三點時間軸比對顯示本次事故跟既有已記載的兩次「共用 process 週期性凍結」模式吻合（blank-window 長度、恢復時機同一模式），必須在結論中明確處理這個吻合是否足以排除「c05a187 造成回歸」這個假說，不能略過不提。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 根據 O1 的根因判定，本次事故已有明確處置：若判定為程式碼缺陷，缺陷已在 `PokeCard.py` 修復、已推送、且經獨立 subagent 審核通過；若判定非程式碼缺陷，已在 `project/repeatable/game-automation/pokecard/runtime/RESUME.md` 明確記錄根因、排除程式碼問題的具體依據、以及後續如何觀察確認（例如下次同類事故要看什麼訊號）。
    verification: 兩種處置分支各自可判定：
      - 程式碼修復分支：需有 commit hash + push 記錄；獨立審核判定基準需明確追溯到 O1 item(5) diff review 找出的具體缺陷點（行號/邏輯路徑），審核結論須明確回答「這次修復是否解決了 O1 指認的那個具體機制」，不能只判定「新程式碼看起來合理」。
      - 非程式碼分支：`RESUME.md` 段落須具體引用 O1 六項證據來源中至少 (1)(2)(4)(6) 的行號/時間戳/頻率數字（尤其項目 4 三天全量比對結果、項目 6 三點時間軸比對結果），不得僅以定性描述（如「像過去環境問題」）帶過；獨立 subagent 核對時須自行比對交錯時間戳與逾時窗口是否吻合，不能只檢查論證表面自洽性。
completion: all outcomes GREEN

## Evidence

- outcome: O1
  checked: "6/6 證據來源核對；項目4 = 3/3 天全部核對（09-06×1、09-07×1、09-08×3＝5 筆歷史事故）；項目6 = 3 點時間軸比對完成"
  enumeration: >
    (1) PokeCard_2026-09-09_Log.txt 17:06:21-17:16:59 全窗口逐行讀取（main log）；
    (2) Detail/PokeCard_2026-09-09_Log.txt 同窗口 17:06:21-17:16:59 全部 pic_click 記錄逐行讀取，
    無缺口（見下方時間軸）；
    (3) 171638_account1FCStuck.png + 171641_account2FCStuck.png 直接讀取比對；
    (4) 09-06/09-07 從 NAS `<NAS-SMB>\OldData\00 Old Game Log\Record{,\Detail}`
    調出（Dropbox 本機只留當日+前一天），09-08 從本機 Dropbox 讀取，三天共 5 筆
    SECONDARY_TIMEOUT 歷史事故全部核對；
    (5) `git diff d88628a^..c05a187 -- PokeCard.py`（GIT_DIR=<GIT-DATA-ROOT>/game-automation.git
    GIT_WORK_TREE=<DROPBOX-ROOT>/Game）全文逐行核對，另讀取 c05a187 當下
    完整 friend_click()/BackTitle()/handle_friend_click() 原始碼；
    (6) RESUME.md「F10」章節已載入的兩筆歷史交錯記錄，與本次三點比對。
  findings:
    - id: F1
      location: "PokeCard_2026-09-09_Log.txt:189-247（main log）；Detail/PokeCard_2026-09-09_Log.txt 全窗口"
      issue: >
        事故時間軸（三方對齊，時區皆為 log 本機時間）：
        17:06:21 account2 WIN TARGET REACHED 5/5 → 17:06:28 account2 第一次 friend_click
        （此時 ad 尚未出現，17:06:29 對 1787822134780.png 兩變體都是 Not Found）→
        17:06:37 account1 WIN TARGET REACHED 5/5（距 account2 僅 16 秒，是本次比對的
        6 筆事故裡「兩帳號完賽時間差」最小的一次：09-06/09-07/09-08(17:xx) 三天同款
        事故都是 account2 早 account1 約 49-51 秒；09-08 的 01:xx/10:xx 兩筆則是
        account1 早 account2 11 分半）→ 17:06:39 account2 第二次呼叫起，MuMu 強制廣告
        （1787822134780.png，BackTitle() 內部標記為「MUMU 的強制廣告」）開始每輪
        必現，"BackTitle ad found" 從 17:06:41 連續出現到 17:11:43，兩帳號交替
        friend_click 呼叫間隔穩定在 13-16 秒（Phase 1）→ 17:11:43 是本次事故最後一次
        "BackTitle ad found"，之後（Phase 2, 17:11:55-17:16:41）廣告完全不再出現，
        但呼叫間隔反而拉長到 47-51 秒／輪（**執行後審核 agentId a27baacff07cb634e／
        nested 驗證 agentId ab447db337e53ffdd 都核對出原文這裡引用的
        `region.exists("1780562135525.png", 30)` 是誤植——這個 template 字串在本次
        detail log 裡完全沒出現過，實際反覆出現的是 `1780562096236.png`／
        `1780562075422.png` 這兩個 friend_click() 開頭就會檢查的 template，間隔
        47-51 秒，不是 30 秒等待點；已修正，不影響「持續有活動、無空白窗口」這個
        主結論**）→ 17:16:38
        account1 friend_click timeout -> STATUS_EXIT，17:16:41 account2 同樣逾時，
        相距僅 3 秒。
        **全程（17:06:21-17:16:41，共 10 分 20 秒）main log／detail log 完全沒有出現
        任何空白窗口**——最長的單一間隔是 Phase 2 的 47-48 秒，遠低於「兩帳號完全無
        log activity」的門檻；兩帳號自 WIN TARGET REACHED 起持續交替重試到逾時為止，
        中途沒有停止過。
      disposition: accept
    - id: F2
      location: "Detail/PokeCard_2026-09-09_Log.txt:322-624（BackTitle ad found 全部 16 筆）；BackTitle() 原始碼 PokeCard.py:309-357（c05a187 版）"
      issue: >
        BackTitle() 完整邏輯核對（c05a187 版，逐行讀過）：進入時先
        `if region.exists("1778643797854.png",0): return True`（標題已在畫面上才會
        走這條快速路徑，本次事故全程 16 次呼叫沒有一次走到這裡，代表帳號從未在
        呼叫「起點」被判定為已在標題）；接著才是彈窗檢查鏈（MUMU 廣告 Pattern／
        plain 兩變體 → 首頁圖示 1778643843124.png → 7 個已知彈窗樣板 → PassClick()
        的 2 張 F7 樣板）；**函式從頭到尾沒有在自己執行完這些動作「之後」重新檢查
        一次標題 marker 是否已經出現**——換句話說，就算這次呼叫裡的首頁圖示點擊真的
        把畫面帶回了標題，這次呼叫仍然回傳 False（因為判定只發生在函式最開頭）。
        這個設計缺陷不是 c05a187 新增的，三個 commit（d88628a/bb3216d/c05a187）都
        沒有動過 BackTitle() 本體，只改了呼叫端怎麼處理回傳值。
      disposition: defer
    - id: F3
      location: "171638_account1FCStuck.png；Detail/PokeCard_2026-09-09_Log.txt:205-220"
      issue: >
        account1 最後一次 friend_click 嘗試（17:16:26-17:16:37）：17:16:26/27 廣告
        兩變體皆 Not Found（這次沒有廣告）→ 17:16:28 首頁圖示 Found（點擊）→
        17:16:32-37 其餘彈窗樣板全部 Not Found → 17:16:38 SECONDARY_TIMEOUT 觸發、
        CapturePic 拍下 171638_account1FCStuck.png。截圖內容：account1（左）畫面
        乾淨停在標題／主畫面（Lv.60、可領取每日禮物 banner、底部四個導覽 icon，
        無任何彈窗或廣告遮蓋）；account2（右）當下是載入骨架畫面（spinner+灰色
        佔位卡片）。account1 的畫面狀態證實：17:16:28 的首頁圖示點擊很可能已經
        成功把畫面帶回標題，但因為 F2 記載的「BackTitle 不會事後重新驗證」設計，
        這次呼叫仍回傳 False；而 handle_friend_click() 的 SECONDARY_TIMEOUT 檢查
        寫在呼叫 friend_click() 之前（PokeCard.py:939，`if time.time()-status_time
        > SECONDARY_TIMEOUT`），下一輪 tick 進來時只要已經過了 10 分鐘就直接判定
        逾時、連再呼叫一次 friend_click() 確認畫面是否已恢復的機會都沒有——這是
        「時間預算」與「單次嘗試回報」兩個機制之間的競態，不是 c05a187 這輪改動
        造成，三個 commit 都沒有動過 SECONDARY_TIMEOUT 檢查的位置。
      disposition: defer
    - id: F4
      location: "3 天歷史事故對照表（09-06/09-07/09-08，main+detail log 全部逐行核對）"
      issue: >
        3/3 天、共 5 筆 SECONDARY_TIMEOUT 事故全部核對，逐筆列出「完賽時間差／
        blank-window 長度／事故窗口內 BackTitle ad found 次數」：

        | 日期 | 事故 | account2 vs account1 完賽時間差 | blank window | 事故窗口 ad found 次數 |
        |---|---|---|---|---|
        | 09-06 13:xx | friend_click（僅account1） | account2 早 50 秒 | 13:13:16→13:23:56，共 10分40秒 | 4（13:09:58-13:12:18，集中在 blank 前） |
        | 09-07 16:xx | friend_click（僅account1） | account2 早 51 秒 | 16:50:24→17:01:10，共 10分46秒 | 4（16:47:05-16:49:36，集中在 blank 前） |
        | 09-08 16:xx | friend_click（僅account1，= RESUME 已載入的第一筆） | account2 早 49 秒 | 17:01:39→17:12:12，共 10分33秒（RESUME 原記載數字） | 4（16:58:39-17:00:54，集中在 blank 前） |
        | 09-08 01:xx | daily_get（僅account1，= RESUME 已載入的第二筆） | account1 早 11分46秒 | 01:18:27→01:28:55，共 10分28秒（RESUME 原記載數字） | 1（01:05:42，只在事故剛開始時） |
        | 09-08 10:xx | daily_get（僅account1，= 105256_account1DGStuck.png 那筆） | account1 早 11分37秒 | 10:23:23→10:33:53（10分30秒，中間有1筆孤立的BackTitle ad found）+14秒→10:34:07；10:35:08→10:52:55 共17分47秒（兩段blank，**執行後審核 agentId a27baacff07cb634e 核對出原表格此列有 13-14 秒邊界誤差且漏記中間那 1 筆 ad found，已修正**） | 2（10:22:21/33，只在事故剛開始時） |
        | **09-09 17:xx（本次）** | **friend_click（兩帳號同時）** | **account2 早僅16秒** | **全程 0（無任何空白窗口，見F1）** | **16（17:06:41-17:11:43，持續5分鐘每輪必現）** |

        對照結論：歷史 5 筆事故的共同模式是「廣告最多出現 1-4 次、集中在事故窗口
        剛開始，接著就是長達 10-18 分鐘的完全空白（無論帳號、無論 log 類型都沒有
        任何一行）」；本次事故完全不是這個模式——廣告連續出現 16 次、貫穿前 5
        分鐘且每一輪都出現，然後後 5 分鐘完全不再出現但呼叫從未停止（改撞
        30 秒等待）。兩者是不同的失效訊號，本次不能歸類為歷史那種「盲窗」模式。
      disposition: accept
    - id: F5
      location: "git diff d88628a^..c05a187 PokeCard.py（friend_click 713-749、daily_reward 764-792、handle_friend_click 936-965）"
      issue: >
        逐行核對 c05a187 對 friend_click() 的兩處新增（40-loop 內原本兩個
        return False 出口、以及 `if m:` 區塊外層 m=False 時的 return False，各加一行
        `BackTitle(acc)` 後才 return）。反事實推導「如果沒有這兩處新增，本次事故
        Phase 2 會發生什麼」：bb3216d（c05a187 的上一版）在這兩個出口完全不呼叫
        BackTitle，本次 Phase 2（17:11:55-17:16:41）若跑的是 bb3216d，兩帳號會在
        每輪的 30 秒等待後直接 return False，**連一次逃脫嘗試都沒有**，此消彼長下
        SECONDARY_TIMEOUT 一樣會在同一時間點觸發（時間預算不變），差別只在於
        c05a187 讓帳號在逾時前多了幾次（本次 Phase 2 共 6 輪）擺脫嘗試的機會——
        c05a187 這處改動是**改善**而非劣化。Phase 1（廣告反覆出現）用到的
        guard（`if not region.exists(banner,0): if not BackTitle(acc): return False`）
        是 bb3216d 引入、c05a187 沒有再動，且這個 guard 本身讓 Phase 1 每輪快速
        失敗（13-16秒／輪）而不是無條件闖入好友頁再空等 30 秒——與「假設完全沒有
        F10 三輪修復」的原始碼（d88628a^ 版本，`BackTitle(acc)` 呼叫後直接無條件
        `pic_click("1780562075422.png",...)`，不檢查回傳值）相比，原始碼在廣告
        仍遮擋畫面時仍會呼叫 BackTitle 一次（已存在，非新增），但接著會盲目點擊、
        再空等 30 秒——即使廣告根本沒被關掉——每輪耗時反而更長（約 43-45 秒／輪
        而非 13-16 秒），10 分鐘預算內能重試的次數更少（約 14 次而非本次實際的
        約 24 次）。**结論：c05a187（含 bb3216d）在兩個 Phase 的邏輯改動，相對於
        更早期或完全沒有 F10 修復的版本，都是同方向或更好的改善，沒有任何一處
        改動會讓「兩帳號同時撞上廣告+30秒等待」這個組合訊號的最終結果（10分鐘後
        逾時退出）變得比修復前更容易發生或更嚴重。** 使本次事故「兩帳號同時卡住」
        的關鍵變因是 F1/F4 記載的「本次兩帳號完賽時間差僅 16 秒（歷史最小）+
        廣告本身異常高頻持續 5 分鐘（歷史最多 4 次，本次 16 次）」，兩者都與
        c05a187 的程式碼邏輯無關。
      disposition: accept
    - id: F6
      location: "RESUME.md「F10」章節 09-08 17:xx／01:xx 兩筆歷史交錯記錄 vs 本次 F1"
      issue: >
        三點比對（Contract O1 scope item 6 要求）：
        (a) blank-window 長度——歷史兩筆分別是 10分33秒、10分28秒的完全空白；
        本次是 0（見 F1、F4 表格），長度不吻合。
        (b) 恢復時機——歷史兩筆都是「空白結束的瞬間，兩帳號同時恢復活動」（例如
        09-08 17:xx：17:12:12 account1 run. 與 17:12:14 account2 run. 相距僅 2 秒，
        且是空白 10 分半後的第一筆 log）；本次沒有恢復可言，因為從未進入空白，
        兩帳號是持續重試到各自的 SECONDARY_TIMEOUT 觸發點才停止（account1
        17:16:38、account2 17:16:41，相距 3 秒——這個「兩帳號相距數秒」的表面
        特徵確實與歷史吻合，但成因完全不同：歷史是「空白解除的瞬間」，本次是
        「兩帳號完賽時間本來就只差 16 秒，各自的 10 分鐘預算自然在數秒內先後到期」）。
        (c) 訊號類型——歷史模式的直接證據是「log 完全停止寫入」（無論是 main 還是
        detail，任何一行都沒有），指向腳本所在的單一 process 或其依賴的畫面擷取
        機制整體卡住／凍結；本次是「log 持續寫入，pic_click 檢查持續執行」，指向
        腳本本身活著且在正常執行迴圈，只是動作本身（等廣告消失、等好友清單渲染）
        沒有在預算內成功。
        **結論：本次事故與 RESUME.md 已記載的兩次「共用 process 週期性凍結」模式
        不吻合，三點比對全部不符（僅有「兩帳號相距數秒觸發」這個表面巧合，但
        底層機制不同，且已用時間軸拆解排除）。這代表本次不能被歷史的「這只是
        既有共用凍結模式又發生一次」解釋帶過，需要獨立判定——而獨立判定的結果
        （F1/F2/F3/F4/F5）指向「MuMu 廣告異常高頻 + 兩帳號完賽時間巧合接近」的
        環境/巧合組合，不是 c05a187 的程式碼缺陷。**
      disposition: accept
  root_cause_determination: >
    **c05a187 不是造成本次事故比修復前更差的原因（否，有證據支持，非「可能」）。**
    本次事故是「MuMu 模擬器強制廣告異常高頻復發（本次事故窗口內連續出現 16 次，
    貫穿前 5 分鐘每輪必現；對照 3 天歷史 5 筆同類事故最多只出現 1-4 次）」與
    「本次兩帳號 PVP 完賽時間差僅 16 秒（3 天歷史 5 筆事故裡最接近的一次，其餘
    分別是 49-51 秒或 11 分鐘以上）」兩個環境/巧合因素疊加造成——這兩者都與
    c05a187 的程式碼邏輯無關，c05a187 也沒有能力控制 MuMu 何時觸發廣告或兩帳號
    何時同時完賽。經 F5 逐行反事實推導，c05a187（含其上一版 bb3216d）對
    friend_click()/daily_reward() 的改動在本次事故涉及的兩個路徑上都是「增加
    逃脫嘗試機會」的改善方向，沒有任何新增邏輯會讓廣告復發或兩帳號同時卡住這件
    事本身變得更容易發生或更嚴重。同時，經 F6 三點比對，本次事故與 RESUME.md
    已記載的「共用 process 凍結」歷史模式（blank-window 長度、訊號類型均不符，
    只有「數秒內相繼觸發」這個表面特徵巧合）明確不吻合，不能用「舊有共用凍結
    模式又發生一次」直接結案——本次是第三種、獨立的失效訊號（環境端廣告頻率
    異常 + 腳本端 BackTitle() 單次嘗試不會事後重驗證的既有設計限制，兩者疊加），
    這個設計限制（F2/F3）是 F10 三輪修復之前就存在、且三輪修復都沒有觸及
    BackTitle() 本體的既有缺口，不是 c05a187 這輪新增的問題，故不構成「c05a187
    造成回歸」。
- outcome: O2
  disposition: non-code
  evidence: >
    採非程式碼分支——O1 已明確排除 c05a187 造成回歸，本次事故根因記錄於
    `project/repeatable/game-automation/pokecard/runtime/RESUME.md`「F10 延伸：
    2026-09-09 兩帳號同時卡 friend_click（非 c05a187 回歸）」章節，引用 O1 findings
    F1/F2/F4/F6 的具體行號/時間戳/頻率數字（見該節內容）。額外將 F2/F3/F5 指出的
    「BackTitle() 單次嘗試、動作後不重驗證標題狀態」既有設計限制記為 out-of-scope
    finding，寫入 RESUME.md 的「未解決、留待下次」區塊，不在本 Contract 範圍內
    實作（Contract O1 的 statement 僅要求判定 c05a187 是否為回歸原因，未授權對
    BackTitle() 做架構性改動；擴大範圍需另開 Contract，依 CONTRACT.md 規則 8）。
    未修改 PokeCard.py，未 commit。
