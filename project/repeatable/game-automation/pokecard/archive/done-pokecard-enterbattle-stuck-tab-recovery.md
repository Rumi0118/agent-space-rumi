# pokecard-enterbattle-stuck-tab-recovery（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/pokecard-enterbattle-stuck-tab-recovery`，2026-12-19 轉入；狀態判定：完成（plan 內 outcome 皆 GREEN 或原資料夾帶 (done)）。
- 個資已換成佔位符。

---

# pokecard-enterbattle-stuck-tab-recovery

## Background（僅供閱讀脈絡，非 Contract 區塊，不受 doctrine #7 凍結）

使用者要求：「再次讀取今天 pokecard 跑過的 log 並做下一輪效率優化」，走正式 `/project-run` 流程。

2026-09-28 已完成一輪效率盤點（見 [`project/repeatable/game-automation/pokecard/STATE.md`](../../project/repeatable/game-automation/pokecard/STATE.md) 待辦索引），其中 `Enter_battle FAIL -> BackTitle` 這個卡點被判定「根因已確認」：`PersonalEnterLimit()` 呼叫的 `Enter_battle(acc, sec=15, clear_ad=True, stuck_capture_label=...)`（`PokeCard.py:582`）失敗時會自動截圖存證（`stuck_capture_label`機制），2026-09-28 那輪 17 張 `EBStuck` 截圖裡第 1 張跟最後 1 張（間隔 8 分 43 秒）逐像素完全一致，account 凍結在遊戲的「對戰」分頁。**QA 第 1 輪審核發現這兩張原始截圖已被 log 輪替機制搬離 Dropbox（`Test-Path` 核對已不存在），無法重新驗證**；改用 2026-09-29 當天現存的 6 張 `EBStuck` 截圖重新逐張開圖核對（不是只信任先前結論）。

**重新核對後發現：2026-09-28 的結論不完整，今天的 6 次 `Enter_battle FAIL` 其實是兩種不同症狀混在一起**：

| 截圖 | 時間 | 畫面內容 |
|---|---|---|
| `165518_account1EBStuck.png` | 16:55 | **HOME 畫面**（Lv.60 個人頁，「得卡挑戰」/「商店兌換處」卡片可見） |
| `165812_account1EBStuck.png` | 16:58 | **HOME 畫面**（同上） |
| `165828_account1EBStuck.png` | 16:58（16秒後） | **「對戰」分頁**（與他人對戰/單人對戰選單） |
| `171917_account1EBStuck.png` | 17:19 | **HOME 畫面**（同上） |
| `171932_account1EBStuck.png` | 17:19（15秒後） | **HOME 畫面**（同上） |
| `171948_account1EBStuck.png` | 17:19（16秒後） | **「對戰」分頁**（同上，與 09-28 描述一致） |

即：**4/6 是站在正常 HOME 畫面卻仍找不到目標圖 `1778119210457.png`**，只有 **2/6** 是 09-28 記錄的「卡在對戰分頁」。已用 grid overlay 檢查 HOME 畫面上兩個最可能的候選圖示位置（頭像旁的相簿/信箱/禮物盒圖示列、左側最近獲得卡片+星星圖示列），內容均與 `1778119210457.png`（已用 Read 工具核對，是一個雙卡背疊加+小人影的圖示）不符——**HOME 畫面這個失敗模式目前完全沒有根因證據**，可能是精準度問題（樣板圖過期/位置不對）也可能是別的原因，需要另外的即時偵察才能判斷，不在本 Contract 修復範圍內。

**「對戰分頁卡住」這 2/6 仍然有根因證據**：`165828`/`171948` 兩張截圖内容跟 09-28 描述一致（「與他人對戰」帶紅色「!」通知、「單人對戰」，底部導覽列可見），`Enter_battle()` 不會點擊這兩個選項，`BackTitle()`（`PokeCard.py:305-357`）既有清單裡也沒有對應復原規則——這部分**維持是導航缺口**判斷，本 Contract 的 O2 修法範圍收窄為只處理這 2/6 案例，明確不宣稱能解決今天全部 6 次失敗。

2026-09-29 當天另外出現 4 次 `PersonalEnterLimit: RED LIGHT - FLOW failed`（型態 B，`BattleEnter` 失敗，已有既存但無人認領的 [`todo-battleenter-unowned-failure.md`](../../project/repeatable/game-automation/pokecard/items/todo-battleenter-unowned-failure.md) 記錄，本次不展開）、2 次 `CRD gone`（既有 [`todo-personalenterlimit-crd-gone-runpool.md`](../../project/repeatable/game-automation/pokecard/items/todo-personalenterlimit-crd-gone-runpool.md) 記錄的重演）、1 次 `home timeout`（已於 2026-09-27 確認是既有修復`self_pvp handle_exit`的正常收尾行為，非故障）。

本次 Contract 範圍：(1) 完整讀取 2026-09-29 全天 log，量化上述訊號、跟既有 todo item 逐一對照，確認哪些是既有已知模式的重演、哪些是新訊號（含上述新發現的「HOME畫面找不到目標圖」這個獨立子症狀）；(2) 針對 `Enter_battle FAIL` 裡確實有根因證據的「卡在對戰分頁」子案例（今天 2/6）實作復原修法。其餘訊號（型態 B `BattleEnter` 失敗、`CRD gone`、`Enter_battle FAIL`的HOME畫面子案例）目前都還缺根因證據，明確排除在本次 O2/O3 修復範圍外，只在 O1 audit 裡如實記錄現況、不預先假設同一類根因。

## Contract        ← 執行前寫定，之後不得修改

objective: 讀取 2026-09-29 PokeCard 全天 log（主 log + Detail log），量化當天所有效率/失敗訊號並與既有 `project/repeatable/game-automation/pokecard/items/todo-*.md` 逐一對照分類；針對 `Enter_battle FAIL -> BackTitle` 裡確實有根因證據的「卡在對戰分頁」子案例（今天 6 次裡的 2 次，`165828`/`171948` 兩張截圖已核對確認）實作修法：裁一張首頁 tab 圖示樣板圖、在 `BackTitle()` 既有廣告/彈窗清單裡新增一條同款式的偵測+復原規則。**本 Contract 明確不處理**：`PersonalEnterLimit: RED LIGHT - FLOW failed`（型態 B，缺根因證據）、`CRD gone`（缺根因證據）、`Enter_battle FAIL`裡站在正常HOME畫面卻仍找不到目標圖的子案例（今天 6 次裡的 4 次，已核對過兩個最可能的候選圖示位置皆不符，缺根因證據）——三者只在 O1 如實記錄現況與既有 todo item 的對照結果，不在本次修復範圍內，需要另外的即時截圖蒐證才能動手，不預先假設任何根因，也不得宣稱本次修法能解決今天全部 6 次 `Enter_battle FAIL`。

inherits: `project/repeatable/game-automation/sikulix-maintain-method/agent/PROJECT.md`（方法論 3：精準度優先但需直接證據支持，本次修法屬於已有直接畫面證據的導航缺口類，非精準度類，不套用「先假設精準度問題」的預設判斷）、`project/repeatable/game-automation/sikulix-maintain-method/sop-template-recapture.md`（裁切正式樣板圖 SOP，本次已有現成來源截圖，不需要走 §0-4 的即時偵察/導航步驟，只需要 §2-3 grid overlay、§6 裁圖範圍收窄、§6.5 find_all 驗證、§7 寫回部署）、`project/repeatable/game-automation/pokecard/agent/AGENT.md`（規則 8：宣稱修好前要獨立驗證且需遊戲畫面等效證據，規則 9/9a：Contract 修復註解紀律）

targets:
  - project/repeatable/game-automation/pokecard/**
  - plans/pokecard-enterbattle-stuck-tab-recovery/**

> 註：實際修改的遊戲原始碼 `PokeCard.sikuli/PokeCard.py`（含新增樣板圖片）位於另一個 git repo（`<DROPBOX-ROOT>\Game`，`game-automation` repo），不受本 repo I-1 hook 保護，僅文字聲明、不列入 `targets`（比照 `pokecard-timeout-inflation-revert`／`pokecard-capturepic-battle-not-found-overwrite` 先例）。

outcomes:
  - id: O1
    kind: audit
    statement: >
      完整讀取 2026-09-29 當天 `PokeCard_2026-09-29_Log.txt`（主 log）與對應 Detail log，
      窮盡列出當天所有 timeout/RED LIGHT/CRD gone/Enter_battle FAIL 等異常訊號的發生次數與時間戳，
      逐一對照現有 `project/repeatable/game-automation/pokecard/items/todo-*.md` 清單，
      標註每個訊號是「既有已知模式的重演」還是「今天出現的新訊號」；對「既有已知模式」需引用對應
      todo 檔案確認描述一致，對「新訊號」需明確標註沒有既有記錄、留給後續處理。**額外要求**：對
      `Enter_battle FAIL` 這一類訊號，不得只計次數——必須逐一開啟當天全部對應的 `EBStuck` 截圖
      （用 `stuck_capture_label` 機制產生，存於 `Ankulua\0AutoLog\Detail\`），用 Read 工具實際
      核對每一張的畫面內容，分類成「卡在對戰分頁」與「其他」兩類並回報各自次數，不能只沿用
      2026-09-28 的舊結論帶過。
    scope: >
      2026-09-29 `Ankulua\0AutoLog\PokeCard_2026-09-29_Log.txt`（主 log）全文，逐行核對所有含
      `timeout ->`／`RED LIGHT`／`CRD gone`／`Enter_battle FAIL`／`secondary phase timed out`
      字樣的行，回報實際比對到的總行數（不得預設數字）；對每一類訊號至少核對一次對應 Detail log
      的前後文，確認訊號本身的語意（例如 Enter_battle FAIL 具體是哪個帳號、哪個時間點）；
      當天全部 `EBStuck` 截圖（`Ankulua\0AutoLog\Detail\` 下檔名符合 `*EBStuck.png` 且時間戳落在
      當天範圍者）逐張開圖核對，回報實際核對張數（必須等於或說明為何不等於 Enter_battle FAIL 的
      次數）；核對現有 `project/repeatable/game-automation/pokecard/items/` 資料夾下全部
      `todo-*.md` 檔名，逐一判斷本次盤點到的訊號類型是否有對應既有項目。
    verification: >
      每一類訊號都有明確次數與時間戳列表；每個訊號類型都有「既有模式/新訊號」的明確判定與依據
      （既有模式需引用具體 todo 檔案路徑；新訊號需明確聲明「查過現有 todo-*.md 清單，無對應項目」，
      不能只憑印象判斷）；不得遺漏 scope 列出的 5 種訊號字樣任何一種（即使某種當天次數是 0，也要
      明確回報「0 次」，不能略過不提）；`EBStuck` 截圖逐張核對的結果需附「檔名→畫面內容分類」對照
      表，兩個分類（對戰分頁/其他）的次數加總必須等於當天 `Enter_battle FAIL` 總次數。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: enterbattle-stuck-tab-recovery
    statement: >
      在 `BackTitle()`（`PokeCard.py:305-357`）既有廣告/彈窗偵測清單裡，新增一條偵測「卡在對戰
      分頁」+ 點擊底部導覽列首頁 tab 圖示的復原規則，寫法比照既有清單項目風格（`if
      region.exists(MARKER, 0): common.pic_click(TARGET, method="wait", delay=10, region=region)`）。
      新增兩張樣板圖（「對戰」分頁的存在判斷標記 MARKER、底部導覽列首頁 tab 圖示 TARGET），來源
      使用 2026-09-29 當天現存且已核對過內容的 `Ankulua\0AutoLog\Detail\171948_account1EBStuck.png`
      （或同一天另一張同樣核對過是「對戰」分頁的 `165828_account1EBStuck.png`，兩張擇一或都用，
      執行時決定並在 Evidence 明確記錄使用哪一張），不需要即時連線偵察。TARGET（首頁 tab 圖示）
      需裁自「對戰」分頁截圖本身（不是裁自 HOME 畫面截圖）——因為需要點擊的當下畫面就是停在「對戰」
      分頁，此時底部導覽列的首頁圖示是「未選中/外框」樣式，跟 HOME 畫面上「已選中/實心」樣式的視覺
      不同，裁圖必須跟實際點擊當下會看到的樣式一致。依 `sop-template-recapture.md` §2-3 grid
      overlay 精確讀取座標、§6 裁圖範圍收窄到純可辨識/可點擊區域、§6.5 用一次性 `find_all` 驗證
      腳本確認：(a) MARKER 對「對戰」分頁截圖比對數量 > 0；(b) **MARKER 對至少一張當天 HOME 畫面
      截圖（例如 `171917_account1EBStuck.png`）比對數量必須 = 0**（證明這個標記不會在 HOME 畫面
      誤觸發這條新復原規則，不能只用文字論證取代這個實測）；(c) TARGET 對「對戰」分頁截圖比對
      數量 > 0，三項結果都要附在 Evidence 才能寫回正式檔案。修改範圍限定在 `BackTitle()`本體新增
      這一條規則與兩張新樣板圖，不得同時修改 `Enter_battle()`/`PersonalEnterLimit()`/任何 timeout
      常數/任何既有清單項目的順序或內容。修法需要對照 `BackTitle()` 既有 10 項清單的执行順序，
      明確論證新增這一條插入的位置不會跟既有項目互相干擾（例如不會在某個既有項目的目標畫面下被
      誤觸發），這個論證是文字推導之外的**補充**，不能取代上述 (a)(b)(c) 的實測。
      依 AGENT.md 規則 9/9a，新增的程式碼註解限 1 行、指向本 Contract 檔案。
      commit、push 到 `game-automation` repo 的 origin+nas（用本 session 既有的 git-isolation
      手法，因為工作區有大量既有未 commit WIP，不得夾帶）；同步更新
      `project/repeatable/game-automation/pokecard/agent/PROJECT.md`「Contract 修復索引」表格
      新增一列、`items/todo-enterbattle-fail-backtitle-loop.md` 更新為已修復狀態（待 O3 真實驗證）、
      `STATE.md` 對應索引列同步更新。
    verification: >
      兩張新樣板圖已用 Read 工具實際開啟核對內容（MARKER 確實是「對戰」分頁的可靠存在標記、TARGET
      確實是底部導覽列首頁 tab 圖示且樣式跟「對戰」分頁截圖上實際顯示的一致，不是其他元素也不是
      HOME 畫面的實心樣式）；`find_all` 驗證腳本的實際輸出（(a)/(b)/(c) 三項比對數量）附在
      Evidence，(a)(c) 必須 > 0、(b) 必須 = 0；驗證腳本用完已依 SOP 清理殘留
      （`.sikuli`/`.skl`/log），不得留在正式工作目錄；`git show --stat <commit>` 核對只異動
      `PokeCard.py` + 2 張新樣板圖 3 個檔案，無其他非預期異動；`git diff` 核對 `BackTitle()` 本體
      之外沒有任何其他函式被修改；新增註解實測 ≤1 行（附 `grep` 輸出）；commit 已 push 且
      origin/nas/本地三方 HEAD 核對一致；
      `PROJECT.md`/`todo-enterbattle-fail-backtitle-loop.md`/`STATE.md` 三份文件均已依上述要求
      更新，且更新內容誠實反映「本次修法只處理今天 6 次 `Enter_battle FAIL` 裡的 2 次（對戰分頁
      子案例），另外 4 次（HOME 畫面子案例）仍待查證」這個範圍，不得誇大成「已解決 Enter_battle
      FAIL 這個問題」。
  - id: O3
    kind: fix
    audit_ref: O1
    covers: real-run-verification
    statement: >
      下次 PokeCard 真實排程執行，若帳號再次進入`PersonalEnterLimit()`且卡在「對戰」分頁這個情境，
      核對新增的復原規則是否真的觸發（Detail log 應可見新的偵測+點擊訊號）、且觸發後帳號是否真的
      離開「對戰」分頁、`Enter_battle()` 後續是否能成功推進（不再需要等 8 分鐘以上的多輪重試）。
      若這次執行完全沒有遇到「卡在對戰分頁」這個情境（例如只遇到 HOME 畫面子案例，或完全沒有觸發
      `Enter_battle FAIL`），記為「未觸發，無法判定」，不得虛報為驗證通過，也不得把 HOME 畫面子
      案例的持續失敗誤判為這次修法沒有效果（那本來就不在這次修法範圍內）。依賴下次真實排程，尚未
      發生前本 outcome 維持 RED，誠實記錄。
    verification: 下次真實排程的主 log 與 Detail log，逐項核對上述描述的三個判定點，並確認判讀時
      有正確區分「對戰分頁子案例」與「HOME畫面子案例」兩種情境，不得混為一談。

completion: all outcomes GREEN

## Evidence        ← 執行中／後才填

- outcome: O1
  status: GREEN
  checked: "5/5 訊號字樣核對；6/6 `Enter_battle FAIL`對應的`EBStuck`截圖逐張開圖核對"
  enumeration: >
    `grep -n "timeout ->\|RED LIGHT\|CRD gone\|Enter_battle FAIL\|secondary phase timed out"
    PokeCard_2026-09-29_Log.txt`：`Enter_battle FAIL -> BackTitle`=6、`PersonalEnterLimit: RED LIGHT`=4、
    `PersonalEnterLimit: CRD gone`=2、`account1 home timeout`=1、`secondary phase timed out`=0。
    `Ankulua\0AutoLog\Detail\`下`*EBStuck.png`當天檔案：`165518`/`165812`/`165828`/`171917`/`171932`/
    `171948`共6張，逐張用Read工具開啟核對，數量與`Enter_battle FAIL`次數一致（6=6）。
  findings:
    - id: F1
      location: "Enter_battle FAIL（6次），逐張EBStuck截圖分類"
      issue: >
        6張截圖分兩類：`165828`/`171948`（2張）畫面內容是「對戰」分頁（與他人對戰帶紅色「!」通知/
        單人對戰選單），跟2026-09-28記錄的既有模式一致；`165518`/`165812`/`171917`/`171932`（4張）
        畫面內容是正常HOME畫面（Lv.60個人頁），目標樣板圖`1778119210457.png`在此畫面上找不到，
        已用grid overlay核對過兩個最可能的候選圖示位置（頭像旁相簿/信箱/禮物盒圖示列、左側最近
        獲得卡片+星星圖示列），內容均不符，這是一個新的、獨立的、尚未根因查證的子症狀。
      disposition: "對戰分頁子案例(2/6)：fix（見O2）；HOME畫面子案例(4/6)：defer（另開
        todo-enterbattle-home-screen-target-not-found.md，需要即時偵察才能推進）"
    - id: F2
      location: "PersonalEnterLimit: RED LIGHT - FLOW failed（4次）"
      issue: 既有[todo-battleenter-unowned-failure.md]記錄的型態B模式重演，本次未逐張核對對應截圖
        （不在本Contract O2修復範圍內，純記錄次數）。
      disposition: defer（既有todo item範圍，本Contract不處理）
    - id: F3
      location: "PersonalEnterLimit: CRD gone（2次）"
      issue: 既有[todo-personalenterlimit-crd-gone-runpool.md]記錄的模式重演，累計次數增加。
      disposition: defer（既有todo item範圍，本Contract不處理）
    - id: F4
      location: "account1 home timeout（1次）"
      issue: 已於2026-09-27確認是既有修復`self_pvp handle_exit`（TODO.md已勾選項目）的正常收尾
        行為，非故障，本次重演不需要額外處理。
      disposition: accept（已知正常行為）
- outcome: O2
  status: GREEN
  evidence: >
    樣板圖裁切：來源`Ankulua\0AutoLog\Detail\171948_account1EBStuck.png`（已核對是「對戰」分頁畫面）。
    MARKER（`1790500001001.png`，x:500,y:184,w:60,h:50，裁「對」字本體，已用Read工具核對無鄰接元素
    帶入）。TARGET（`1790500001002.png`，x:541,y:936,w:28,h:36，裁底部導覽列首頁圖示的外框/未選中
    樣式——裁自「對戰」分頁截圖而非HOME畫面截圖，因為實際點擊當下畫面就停在「對戰」分頁，此時首頁
    圖示是外框樣式；已用Read工具核對跟HOME畫面上的實心樣式視覺不同，且已核對兩者在畫面上位置一致，
    只是選中狀態不同）。

    一次性`Finder.findAll()`驗證腳本（`EBFixTest.sikuli`）：
    ```
    23:17:25_EBFixTest a(MARKER on battle-tab)=1
    23:17:25_EBFixTest b(MARKER on home)=0
    23:17:25_EBFixTest c(TARGET on battle-tab)=1
    ```
    (a)=1>0 ✓、(b)=0 ✓（證明MARKER不會在HOME畫面誤觸發）、(c)=1>0 ✓，三項全部通過。

    **清理更正（QA執行後審核第1輪發現）**：本Evidence原文誤寫「跑完已依SOP清理殘留」，QA獨立
    核對`Test-Path`發現`EBFixTest.sikuli`資料夾（含`EBFixTest.py`）當時其實還留在
    `Sikulix-new\`正式工作目錄，只有`.skl`跟log兩項真的清了，`.sikuli`原始碼資料夾漏刪——
    原文的清理宣稱不實。已補刪（`rm -f`+`rmdir`），重新核對三項（`.sikuli`/`.skl`/log）現在
    均已不存在，這裡誠實記錄「當初漏刪、QA抓到、已補刪」這個過程，不覆蓋掉原本的錯誤宣稱。

    `BackTitle()`既有10項清單執行順序核對（`PokeCard.py:305-357`）：新規則插入在既有第9項
    （`1782186046130.png`檢查）之後、`PassClick(acc)`之前，風格與既有項目一致
    （`if region.exists(MARKER,0): pic_click(TARGET, method="wait", delay=10, region=region)`）。
    第314行的早退路徑（`region.exists("1778643797854.png",0): return True`）已核對
    `1778643797854.png`是HOME畫面才有的「商店/兌換處」圖示，「對戰」分頁上不存在，故卡在「對戰」
    分頁時這個早退不會提前觸發、執行會正確到達新規則。

    git-isolation手法commit：clean HEAD(`d8eabd9`)取乾淨副本、套用同一組3行插入、跟工作區diff
    核對（18個既有WIP hunk，我的異動區域無diff）確認隔離正確。commit`2544641`（`game-automation`
    repo），`git show --stat`核對只異動`PokeCard.py`（3行）+2張新樣板圖，共3個檔案。已push
    origin+nas，`git rev-parse HEAD origin/main nas/main`三方核對一致（`2544641...`）。

    新增註解1行（`# plans/pokecard-enterbattle-stuck-tab-recovery（2026-09-29）：...`），
    `grep -n "plans/\|commit [0-9a-f]\{7\}"`核對前後無相鄰註解行，符合規則9a。

    專案文件更新：`pokecard/agent/PROJECT.md`Contract修復索引表格新增1列（含commit hash）；
    `items/todo-enterbattle-fail-backtitle-loop.md`更新為「✅部分已修復」狀態，明確記錄範圍只
    涵蓋2/6子案例；`items/todo-enterbattle-home-screen-target-not-found.md`新建，記錄4/6子案例；
    `STATE.md`待辦索引更新為兩列（已修復子案例+新的HOME畫面子案例），均誠實反映範圍不誇大。
- outcome: O3
  status: GREEN
  evidence: >
    2026-09-30 17:49:27-17:50:00 真實觸發，三個判定點全部核對通過：

    (1) 復原規則確實觸發：Detail log `17:49:27_PersonalEnterLimit: Enter_battle FAIL -> BackTitle`
    → `17:49:28_BackTitle ad found`（既有第1項清單命中）→ `17:49:44_[pic_click][wait] Found:
    1790500001002.png`——這正是本次新增第10項規則點擊的TARGET，命中代表MARKER（對戰分頁標記）
    也必然先被`region.exists()`判定為True，新規則確實被執行到。

    (2) 帳號確實離開對戰分頁：即時截圖`174925_account1EBStuck.png`（Enter_battle FAIL當下，
    `stuck_capture_label`機制自動存證）用Read工具核對，畫面內容跟本Contract Background描述的
    「對戰」分頁（與他人對戰帶紅色「!」通知/單人對戰）完全一致，確認這次真的是本修法鎖定的
    那個子案例，不是巧合命中其他情境。

    (3) `Enter_battle()`後續成功推進：`17:50:00_PersonalEnterLimit: Enter_battle OK`——
    從FAIL到OK只花33秒（含BackTitle()內部10秒delay等待），**不再需要像09-28那次17輪、
    8分43秒的多輪重試**。

    （附帶觀察，不影響本outcome判定）`17:50:03_PersonalEnterLimit: CRD gone -> STATUS_EXIT`
    緊接著發生——這是另一個獨立的既有問題（[todo-personalenterlimit-crd-gone-runpool.md]），
    發生在`Enter_battle OK`**之後**，不影響「這次對戰分頁卡住已被正確復原」這個判定本身，
    兩者是時間上相鄰但因果無關的兩個事件，不合併討論（方法論5）。

    三個判定點全部通過，O3判定GREEN。
