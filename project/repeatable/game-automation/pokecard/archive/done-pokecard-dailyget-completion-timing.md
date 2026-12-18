# pokecard-dailyget-completion-timing（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/pokecard-dailyget-completion-timing`，2026-12-19 轉入；狀態判定：完成（plan 內 outcome 皆 GREEN 或原資料夾帶 (done)）。
- 個資已換成佔位符。

---

## Contract

objective: 修復 PokeCard `handle_daily_get()`（`PokeCard.py:1186-1205`）撞到跟 `handle_friend_click()`（修復前）同一機制——「成功後單次確認閘」——的第二個案例：`daily_get()` 內部已成功完成（2026-09-13 19:25:25 真實案例 `daily_get done`），但緊接著 `handle_daily_get()` 自己的第二次 `BackTitle(acc)` 確認（`daily_get()` 內部 `_claim_free_gift()` 851 行已經呼叫過一次、捨棄回傳值；`handle_daily_get()` 1203 行這次才是真正決定要不要推進狀態的那次）在極短窗口內失敗，`status_time` 未重設，account1 最終在 19:35:56 被判定逾時退出（距 19:23:04 已 772 秒，遠超 600 秒 `SECONDARY_TIMEOUT`）。**注意兩個案例的關鍵差異，不可當成完全同構的重複案例**：`friend_click()` 是佇列耗盡型 one-shot 設計，錯過單次確認機會是結構上永久性的；`daily_get()` 的 FLOW 是狀態持久化（idempotent）設計，錯過單次確認機會理論上可以靠下一次 tick 便宜地自我修復——772 秒這個量級之所以真的釀成逾時，主要是因為緊接著發生的跨帳號飢餓（account2 的 `friend_click()` 40-loop 佔用主迴圈約10分鐘，見下方排除範圍），讓「靠下一次 tick 自癒」這個安全網沒有機會運作，不是confirmation閘失敗本身直接撐出772秒。這是 `project/repeatable/game-automation/sikulix-maintain-method/agent/PROJECT.md` Pattern 1（成功後單次確認閘）的第二個確認案例，修法比照案例1（`handle_friend_click()`，`plans/pokecard-friendclick-completion-timing/`，commit `0fb9a1b`）已驗證有效的做法。**本 Contract 明確排除範圍**：同一輪真實案例確認的「跨帳號長呼叫佔用單執行緒主迴圈、排擠另一帳號 SECONDARY_TIMEOUT 判定」是獨立、疊加的複合因素（已記錄於 `sikulix-maintain-method/agent/PROJECT.md`「觀察」區，尚未有共識修法方向），不在本 Contract 處理範圍內，維持 deferred——這個排除的具體先例是 `plans/pokecard-friendclick-queue-drain-timeout` Contract 自己的 F4/F5（該 Contract 當初就已經明確稽核並刻意排除「daily_get/daily_reward/mail_receive 三個 handler 維持原本 10 分鐘 `SECONDARY_TIMEOUT` 不變」，只給 `friend_click` 一個 handler 專屬的 `FRIEND_CLICK_TIMEOUT`，`PokeCard.py:122-129` 註解可查）。`daily_reward()`/`mail_receive()` 經直接讀碼確認**沒有**相同的巢狀確認閘結構——`handle_daily_reward()`（`PokeCard.py:1207-1220`）跟 `handle_mail_receive()`（`1223-1235`）都是直接依 `daily_reward()`/`mail_receive()` 的回傳值就設定 `status_time`/`status`，沒有再插一層獨立、可被丟棄的 `BackTitle(acc)` 確認呼叫，因此不是本 Contract 需要處理、也不是需要留待觀察的未解問題，同一機制的風險不存在。本 Contract GREEN 只代表「`handle_daily_get()` 的確認閘 bug」這個具體機制被解決，不代表「兩個帳號都確認收取成功」這個使用者原始更大要求已經達成——那個判定持續由 `plans/pokecard-daily-collection-verified/` 自己的 O3 負責。

inherits: `project/repeatable/game-automation/pokecard/agent/AGENT.md`、`commands/game-shared-change-guard.md`（0 節「動手前必讀 game-sikulix-index」、C 節驗證標準）

targets:
  - project/repeatable/game-automation/pokecard/**
  - project/repeatable/game-automation/sikulix-maintain-method/**
  - plans/pokecard-dailyget-completion-timing/**

outcomes:
  - id: O1
    kind: audit
    statement: 核對「`handle_daily_get()` 撞到跟 `handle_friend_click()` 修復前相同的成功後單次確認閘 bug」這個根因假說是否成立，並確認修復範圍與有界重試的安全邊界。
    scope: 6 項全部核對：(1) 重新讀取 `PokeCard.py` 現行原始碼（`git show HEAD` 取出乾淨版本，非引用先前 session 摘要）的 `handle_daily_get()`（約1186-1205行）與 `daily_get()`（約834-872行）逐行核對，確認 `daily_get()` 內部 `_claim_free_gift()`（約842-853行）851行已呼叫一次 `BackTitle(acc)` 且捨棄回傳值，`handle_daily_get()` 1203行的 `if BackTitle(acc):` 才是決定是否推進 `STATUS_DAILY_REWARD` 的那次，兩次呼叫在程式碼中的先後順序與各自作用需明確區分；(2) 重新 grep `PokeCard_2026-09-13_Log.txt` 與其 Detail 版本 19:23:00-19:36:00 區間原始行（非引用本 session 先前摘要），確認 `daily_get()` 於 19:25:04 這次 tick 內完成、19:25:25 記錄 `daily_get done`——**注意這行 log 本身沒有帳號前綴**（`common.write_log('daily_get done')` 呼叫沒有傳帳號名稱，跟同一份 log 其他行如 `19:25:04_account1 daily_get` 的格式不同），必須用「同一時刻 account2 正在忙自己的 `friend_click()`」這個單執行緒互斥事實，用排除法把這行歸屬到 account1，不能只憑字面 grep 就宣稱「找不到對應行」；且此後直到 19:35:56 account1 完全沒有任何 log 活動（排除中途有被 tick 到但未留下 log 這個可能性，需明確說明如何排除）；(3) 核對 account2 同時段（19:25:37-19:35:44/50）`friend_click()` 40-loop 的 Detail log 原始行，確認其覆蓋了 account1 沉默的整個窗口，佐證跨帳號飢餓是造成「account1 沒有機會提早重試」的獨立因素（但明確排除這個因素本身在本 Contract 修復範圍內——見 objective 的範圍排除說明）；(4) 核對 `status_time` 的時間換算：19:23:04（`handle_friend_click()` 有界重試成功、狀態推進到 `daily_get` 的時間點，需交叉核對 `pokecard-friendclick-completion-timing` Contract Evidence 的既有結論）到 19:35:56 共772秒，遠超 `SECONDARY_TIMEOUT`=600秒——需用**兩因素框架**下結論：(a) 確認閘失敗是「必要」根因（沒有它，account1 本可在19:25:2x左右正常推進，不需要依賴任何後續tick），(b) 772秒這個具體量級主要來自跨帳號飢餓這個獨立、deferred的放大因素（`daily_get()`本身是idempotent FLOW設計，理論上下一次tick能便宜自癒，只是飢餓窗口比自癒需要的時間長），不得下「772秒是確認閘失敗的直接後果」這種掩蓋掉(b)、把單一次confirmation失敗跟長達10分鐘的逾時劃上因果等號的單一成因結論；(5) 核對比照 `handle_friend_click()` 有界重試設計（`PokeCard.py` 約1165-1184行）套用到 `handle_daily_get()` 1203行的可行性：重試次數、間隔、總耗時上限是否會被 `SECONDARY_TIMEOUT`（600秒，`daily_get()` 到這一步時已耗用約141秒[至`daily_get done`log行]+至多約13秒[870行`sec=10`的最後一次無條件確認檢查]≈154秒，剩餘預算是否足夠）或 `BackTitle()` 內部900秒escalation中途打斷，是否需要沿用 `handle_friend_click()` 同款的3次、間隔3秒設計或需要不同參數；(6) 核對 `daily_get()` 內部 851 行「已經呼叫過一次 `BackTitle(acc)` 但捨棄回傳值」這件事本身是否也是一個獨立缺陷（例如是否應該改成利用第一次呼叫的回傳值、避免重複呼叫 `BackTitle()` 兩次），或者維持現狀（兩次呼叫各自獨立、有各自用途）是可接受的設計，需明確結論並說明理由，不能只處理 1203 行就假設 851 行沒問題。
    verification: 6 項每項都有明確判定結果，引用具體行號/log時間戳/原始log行；item 5 需算出有界重試的合理耗時上限並證明不會被既有逾時機制或 BackTitle 900秒 escalation 中途打斷；item 6 需明確結論（不能只列選項不下判斷），這是 O2 的直接依據。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 依 O1 item 5（及 item 6 若判定需要一併處理）設計的修法，在 `handle_daily_get()` 實作「`daily_get()` 成功後，1203行的 `BackTitle(acc)` 確認改成有界重試（比照 O1 item 5 判定的次數與間隔），重試次數用盡才維持原行為不推進狀態」，commit、push 到 `game-automation` repo 的 origin+nas，且經獨立 subagent 審核通過（審核基準：核對修法是否精確落在 O1 指定的位置、有沒有意外改變「必須 `daily_get()` 與 `BackTitle()` 都成功才推進到 `STATUS_DAILY_REWARD`」這個既有安全把關、有沒有動到 `daily_get()` 內部邏輯或 `SECONDARY_TIMEOUT` 常數這些明確排除在本次修復範圍外的既有資產、重試參數是否跟 O1 item 5 的耗時估算一致）。同時把本次確認的第二個 Pattern 1 案例正式寫入 `sikulix-maintain-method/agent/PROJECT.md`（若前一輪對話已經寫入，本步驟改為核對其內容與本次 O1/O2 最終結論是否一致，不一致則更正）。
    verification: commit hash + push 記錄（origin+nas 均核對 remote HEAD 等於本地）；獨立審核逐項核對修法位置精確性、既有安全把關未被破壞、沒有動到範圍外資產（`daily_get()` 內部邏輯／`SECONDARY_TIMEOUT`／跨帳號飢餓問題）；審核需明確回答「這次修改是否真的能讓 O3 的『狀態機推進到 STATUS_DAILY_REWARD』判準在合理情境下可達成，不是只延後逾時發生時間」；`sikulix-maintain-method/agent/PROJECT.md` 內容與本 Contract 最終結論一致性已核對。
  - id: O3
    kind: fix
    audit_ref: O1
    covers: real-run-verification
    statement: O2 部署後，PokeCard 有一次真實情境執行，至少一個帳號能觀察到 `daily_get()` 成功完成後，**狀態機真的推進到 `STATUS_DAILY_REWARD`**（log 出現對應訊號，不只是 `daily_get done`/`DGDone` 存在），不再重現 account1 這種「做完了卻被舊計時器誤殺」的情況。**明確聲明範圍邊界**：本 outcome GREEN 不代表跨帳號飢餓問題已解決——若下次真實案例裡，即使確認閘本身成功（狀態有推進），但仍因為其他帳號長呼叫占用主迴圈導致這個帳號在別的地方逾時，那是另一個已知、deferred 的問題，不算本 Contract O3 失敗，需誠實記錄現象並確認跟本次修復的機制無關。
    verification: 下次真實排程執行的 detail log，明確追蹤某個帳號從 `daily_get` 推進到 `daily_reward` 的完整訊號鏈；依賴下一次真實排程/手動觸發，尚未發生前本 outcome 維持 RED，誠實記錄，不勉強關閉。
completion: all outcomes GREEN

## Evidence

- outcome: O1
  status: GREEN
  checked: "6/6 項全部核對，QA subagent 計畫審核兩輪已獨立覆核過原始碼與log證據（第一輪抓到objective/item4單一成因過度宣稱、item2未標註log行無帳號前綴、daily_reward/mail_receive風險用觀察帶過但其實可直接讀碼回答、缺少queue-drain-timeout Contract交叉引用共4項缺陷，修正後第二輪逐項獨立重新核對通過）"
  findings:
    - id: F1
      location: "handle_daily_get()（PokeCard.py:1186-1205，修復前，HEAD `0fb9a1b`版本）／daily_get()（834-872行）"
      issue: >
        逐行核對確認：`daily_get()`內部`_claim_free_gift()`851行已呼叫一次
        `BackTitle(acc)`並捨棄回傳值；`handle_daily_get()`1203行的
        `if BackTitle(acc):`才是決定是否推進`STATUS_DAILY_REWARD`的那次，
        兩次呼叫在程式碼中確實各自獨立、作用不同（851行只是_claim_free_gift()
        內部流程的一部分，1203行才是外層狀態機的守門）。假說成立。
      disposition: fix
    - id: F2
      location: "PokeCard_2026-09-13_Log.txt + Detail版本，19:23:00-19:36:00"
      issue: >
        重新grep原始log確認：account1於19:23:04/19:23:40/19:25:04三次tick
        內逐步完成daily_get() FLOW，19:25:25記錄`daily_get done`——此行
        字面上**沒有帳號前綴**（`common.write_log('daily_get done')`未傳帳號
        名稱，跟同份log其他行格式不同）。用排除法歸屬：同一時刻account2的
        Status記錄橫跨19:24:05→19:25:37皆為`friend_click`，代表account2
        當時正忙自己單執行緒的friend_click()呼叫、結構上不可能是這行`daily_get
        done`的來源，故此行歸屬account1成立。此後直到19:35:56account1完全
        沒有任何log活動——已核對這段期間沒有任何`account1`開頭的log行（含
        idle/其他狀態），排除「有被tick到但沒留log」的可能（write_log在
        handle_daily_get()一開始就無條件執行，只要被呼叫就會留下`account1
        daily_get`這行，沒看到代表真的沒被呼叫到）。假說成立。
      disposition: N/A（audit-only確認，供F3/F4佐證）
    - id: F3
      location: "PokeCard_2026-09-13_Log.txt Detail版本，19:25:37-19:35:44/50（account2）"
      issue: >
        重新grep原始log確認：account2的friend_click() 40-loop`[pic_click]
        [click_all] Clicked N of N: 1780562428575.png`從19:26:10連續出現到
        19:35:38，共40行（跑滿全部40次迭代），緊接著19:35:44-19:35:50出現
        BackTitle()彈窗掃描特徵（`Found: 1778643843124.png`等）。這段
        19:25:37-19:35:50的窗口完整覆蓋account1沉默的整個區間（F2確認的
        19:25:25之後到19:35:56），佐證跨帳號飢餓（account2的長呼叫佔用單
        執行緒主迴圈）確實是造成account1沒有機會提早重試的獨立因素。此因素
        本身依objective範圍排除說明，不在本Contract修復範圍內。假說成立。
      disposition: N/A（audit-only確認，非本Contract修復對象）
    - id: F4
      location: "status_time時間換算（19:23:04→19:35:56）"
      issue: >
        19:23:04是`pokecard-friendclick-completion-timing`Contract Evidence
        已確認的account1有界重試成功、狀態推進到daily_get的時間點（交叉核對
        該Contract O3 Evidence一致）。到19:35:56共772秒，遠超600秒
        `SECONDARY_TIMEOUT`。**兩因素結論**：(a)確認閘失敗是必要根因——
        1203行的BackTitle(acc)若在19:25:25後極短窗口內就成功，status_time
        會立即重設，account1完全不需要依賴任何後續tick即可推進；(b)772秒
        這個具體量級主要來自F3確認的跨帳號飢餓（daily_get()本身是idempotent
        FLOW設計，check條件基於「已兌換」畫面持久狀態，理論上下一次tick能
        便宜地再次成立、再給BackTitle一次機會，但飢餓窗口長達10分鐘+，這個
        安全網沒有機會運作）。不下「772秒是確認閘失敗的直接後果」這種掩蓋
        (b)的單一成因結論。假說成立。
      disposition: fix
    - id: F5
      location: "有界重試設計可行性（`handle_daily_get()`1203行）"
      issue: >
        套用`handle_friend_click()`已驗證有效的3次、間隔3秒設計：daily_get()
        到1203行這一步已耗用約141秒（至`daily_get done`log行）+至多約13秒
        （870行`sec=10`的最後一次無條件確認檢查）≈154秒，600秒預算還剩約
        446秒。3次重試最壞情況約(18+3)×3=63秒（BackTitle單次耗時抓跟
        friend_click案例同量級估算），遠低於剩餘446秒預算，不會被
        `SECONDARY_TIMEOUT`檢查中途打斷（該檢查只在`handle_daily_get()`
        被重新呼叫的開頭執行一次，單次呼叫執行期間不會被打斷，跟
        `handle_friend_click()`已驗證的既有結論相同機制）；也不會撞到
        `BackTitle()`自己內部900秒escalation門檻（status_time這次沒被
        重設，從19:23:04累積到重試結束最壞情況約19:26前後，距900秒門檻
        仍有安全距離）。結論：沿用`handle_friend_click()`同款3次、間隔3秒
        設計，不需要不同參數。
      disposition: fix
    - id: F6
      location: "daily_get()內部851行BackTitle(acc)捨棄回傳值，是否為獨立缺陷"
      issue: >
        851行到1203行之間，daily_get()在870行還有一次無條件的完成確認檢查
        （`common.pic_click(Pattern("1780563047420.png").similar(0.80),
        sec=10, delay=3, region=region)`），代表851到1203這段期間畫面狀態
        可能已經變化（多了一次動作+檢查）。若改成重用851行的舊回傳值取代
        1203行的重新確認，反而可能用一個更早、可能已經過時的狀態判斷代替
        當下更準確的重新確認，沒有實質好處，也會讓兩次BackTitle()呼叫的
        獨立性/各自用途變得混淆。**結論：disposition=accept，不修改851行**，
        維持兩次呼叫各自獨立、851行捨棄回傳值的現狀。
      disposition: accept
- outcome: O2
  status: GREEN
  covers: "依O1 F1/F4/F5設計的修法，handle_daily_get()的BackTitle確認改成有界重試；F6判定accept不修改851行"
  fixes:
    - item: "handle_daily_get() 1203行 BackTitle(acc) 確認改成有界重試（3次，間隔3秒）"
      commit: "225326438e01dd4408f818dbf61b9aacbfabd596"
      pushed: >
        origin（github.com:<GITHUB-ACCOUNT>/game-automation.git）+ nas
        （<NAS-WORK-SHARE>/claude-game-automation.git），均以
        `git ls-remote origin main`/`git ls-remote nas main`核對remote HEAD
        等於本地`git rev-parse HEAD`（`2253264`...），推送成功確認。
      what: >
        `handle_daily_get()`（PokeCard.py）原本`if daily_get(account_name,
        acc): if BackTitle(acc): 推進`這個巢狀結構，`if BackTitle(acc):`
        改成3次、每次間隔3秒的有界重試迴圈，3次都失敗才維持原行為（不推進，
        `status_time`不重設）。`daily_get()`內部邏輯、851行的`BackTitle(acc)`
        呼叫、`SECONDARY_TIMEOUT`常數本身完全不動（F6/objective明確排除
        範圍）。
      note: >
        工作樹存在長期未commit的`pool_target`/`pool_team_check`/
        `pool_team_select`/`self_pvp_win`/`BackTitle()`彈窗判斷重排＋新增
        `1789178531343.png`/`daily_reward()`的`1780563265646.png`包裝/
        `RunPool()`註解切換等WIP（跟本Contract無關，多份既有Contract
        Evidence已記載，本次沿用同一套隔離手法未觸碰）。採用
        `git show HEAD:<path>`取出乾淨base→在scratchpad對base做跟修法
        一致的文字編輯→`diff -u`核對只含意圖中的單一hunk（33行新增、1行
        刪除，對應把單行`if BackTitle(acc):`展開成有界重試迴圈+新增註解）
        →`git hash-object -w`+`git read-tree HEAD`+`git update-index
        --cacheinfo`直接產生只含本次修復的commit，完全不寫工作區檔案
        →`git diff --cached --stat`核對staged內容只有此檔案的預期行數變化。
        commit完成後，對實際工作區檔案（`D:\Dropbox\...\PokeCard.sikuli\
        PokeCard.py`，folder mode直接執行的那份）套用完全相同的編輯，
        `git diff HEAD -- <path>`核對工作區與新commit的唯一差異只剩上述
        已知、未變動的WIP（pool_target等6處，均可對照既有Contract Evidence
        逐一比對内容一致），確認部署的工作區檔案跟commit內容（扣掉WIP）
        逐字一致。
  independent_review: >
    已收到（general-purpose subagent，同一個先審過計畫的subagent resume，
    獨立重新核對O1六項findings against現行原始碼與原始log、`git show
    2253264`核對commit diff範圍、`git ls-remote origin/nas main`核對兩邊
    HEAD、直接對實際工作區檔案跑`git diff HEAD`核對唯一殘留差異只有已知
    WIP，未採信本Contract Evidence自述文字）。

    F1-F6逐項獨立重新核對：F1（851/1203兩次BackTitle呼叫的獨立性）confirmed；
    F2（`daily_get done`log行無帳號前綴、用account2同時段Status橫跨
    19:24:05→19:25:37皆為friend_click的排除法歸屬account1）confirmed，
    並獨立重新grep兩份log確認19:25:25-19:35:56區間完全沒有account1開頭
    的log行；F3（account2 40-loop 19:25:37-19:35:44/50完整覆蓋account1
    沉默窗口）confirmed；F4（兩因素結論，非單一成因過度宣稱，跟
    sikulix-maintain-method/agent/PROJECT.md:73-74逐字一致）confirmed；
    F5（141+13=154秒已耗用、63秒最壞重試、跟600秒預算的margin重新算過
    一致）confirmed；F6（851到1203之間870行有一次無條件重新確認，重用
    851舊值反而不如1203當下重新確認準確，accept合理）confirmed。

    O2 commit範圍逐字核對：`git show 2253264`確認整個diff只有
    `handle_daily_get()`內單一hunk（`if BackTitle(acc):`展開成3次/3秒
    有界重試迴圈，33行新增、1行刪除），沒有動到`daily_get()`內部邏輯、
    851行、`SECONDARY_TIMEOUT`/`FRIEND_CLICK_TIMEOUT`常數。push/remote
    parity（`git rev-parse HEAD`＝`git ls-remote origin main`＝
    `git ls-remote nas main`＝`2253264`）與工作區`git diff HEAD`核對
    （`handle_daily_get()`區塊零差異，其餘差異均為既有Contract已記載的
    WIP、跟本次修改行號範圍無重疊）均獨立重新確認通過。

    O3可達成性回答：可達成，非只是延後同一次失敗——重試發生在同一次
    `handle_daily_get()`呼叫內、不依賴拿到下一次tick，不會被跨帳號飢餓
    機制影響，安全語意（3次都失敗才維持不推進）跟修復前完全一致，只是
    提高單次呼叫內確認成功的機會次數。

    **disposition：APPROVED**——O1/O2 findings、commit範圍、push/工作區
    parity、scope discipline、sikulix-maintain-method同步內容全部逐項
    獨立核對通過，本欄位原本是字面placeholder，此次審核用實際逐項核對
    結果回填取代，非重做修復本身。
- outcome: O3
  status: GREEN
  verification: >
    2026-09-14真實情境（PokeCard process於08:33:02全新啟動，晚於fix
    commit`2253264`，這是fix第一次真正被載入執行）：account1（friend_click
    08:41:09→daily_get 08:51:38/08:52:14/09:03:06→daily_reward 09:03:40
    起→mail_receive 09:06:45起→exit 09:10:49）與account2（friend_click
    08:52:37→daily_get 09:03:17/09:03:44→daily_reward 09:04:25起→
    mail_receive 09:06:30→exit 09:06:57）**均完整跑完整條鏈路，全程
    無任何timeout**。09:10:49主log記錄`RunSelfPVP COMPLETE`且**沒有**
    「secondary phase timed out」訊息，代表兩帳號的`secondary_timeout`
    旗標全程維持False，`common.CheckDailyFinish('daily_reward','lock')`
    成功執行——狀態機從daily_get真的推進到daily_reward、再到mail_receive
    到exit，逐字達成驗收標準。account1的`085115_account1FCDone.png`／
    `090620_account1DRClaim.png`、account2的`090246_account2FCDone.png`
    ／`090531_account2DRClaim.png`／`090645_account2MRDone.png`均為
    今晨真實截圖佐證。
