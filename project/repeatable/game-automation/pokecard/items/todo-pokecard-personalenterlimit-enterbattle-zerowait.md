# pokecard-personalenterlimit-enterbattle-zerowait（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/pokecard-personalenterlimit-enterbattle-zerowait`，2026-12-19 轉入；狀態判定：plan 內有 RED outcome，未完成。
- 個資已換成佔位符。

---

## Background（僅供閱讀脈絡，非 Contract 義務段落，不受 doctrine #7 凍結）

> 2026-09-15 多輪 QA 計畫審核（round1 CHANGES REQUIRED D1-D11、round2 CHANGES REQUIRED R2-1~R2-5、round3 CHANGES REQUIRED R3-1~R3-5、round4 CHANGES REQUIRED R4-1~R4-3）已核對出以下事實，本段落記錄修正後的正確版本；`## Contract` 區塊只保留已核實的敘述。

- `PokeCard_2026-09-15_Log.txt` 16:49:10–17:42:49（53.5 分鐘）區間：**`PersonalEnterLimit()` 的 `Enter_battle` 判定**（僅計 583 行呼叫點寫出的 log，不含另外 3 個呼叫點，兩者不可混用——見下方呼叫點列表）共 81 次，`Enter_battle FAIL -> BackTitle` **63 次**、`Enter_battle OK` **18 次**（約 22% 成功率）。
- 同一區間 `CRD found -> FLOW start` 18 次（跟 18 次 `Enter_battle OK` 一一對應），但 `WheelToTarget clickCheck fail break` 是 **28 次**、`RED LIGHT - FLOW failed` 是 18 次——**這兩個數字不能混為一談**（round2 R2-1 抓到的筆誤）。逐週期展開這 18 次 RED LIGHT，實際是 3 種型態：
  - **型態 A（10 次）**：`clickCheck fail break` × 2 → 直接 `RED LIGHT`。這是 `WheelToTarget_level` 這一步本身（含 `detect_stage()` 探測+`run_flow()`真正執行各一次）都找不到 `clickCheck` 樣板圖——**這 10 次確實屬於既有 `pokecard-personalenterlimit-wheeltarget-timeout` Contract 的責任範圍**。
  - **型態 B（7 次）**：`clickCheck fail break` × 1 → `detect Enter_battie_limit` → `BattleRepeat wheel target` → **`WheelToTarget finish`**（代表 `WheelToTarget_level` 這一步真的成功完成）→ `RED LIGHT`。**`WheelToTarget finish` 出現代表失敗點在下一步 `BattleEnter`，不在 `WheelToTarget_level`——這 7 次不屬於既有 Contract 的範圍，目前沒有任何 Contract 認領**。
  - **型態 C（1 次，16:55:43 週期）**：`clickCheck fail break` × 1 → `detect Enter_battie_limit` → `BattleRepeat wheel target` 連續 8 次 → **`WheelToTarget hoverPic fail break`**（全檔僅此一次，16:56:43，與這個週期的 RED LIGHT 同一秒）→ 直接 `RED LIGHT`。**（round3 R3-1 更正）** 原先誤判為內部 3 分鐘 `timeout`（498-500 行）——時間對不上（FLOW start 16:55:43 到 RED LIGHT 16:56:43 只過 60 秒，遠小於 180 秒 timeout）且該分支本身不寫 log，跟本次觀察到的明確 log 訊息矛盾。核對原始碼（`WheelToTarget()`，`Sikulix-new\PokeCard.sikuli\PokeCard.py:478-520`）確認真正機制是 507-508 行：`m = region.exists(hoverPic, 2)`（**2 秒短等待**）找不到 hover 錨點圖 `1778140628893.png` 才 break。**這其實跟既有 `pokecard-personalenterlimit-wheeltarget-timeout` Contract 修的 `clickCheck` 零/短等待缺陷是同一個缺陷家族——差別只在於這次是 `hoverPic` 這個參數的短等待（那份 Contract 只加了 `click_check_sec`，沒有動 `hoverPic` 呼叫這一行的 `2`）**。這 1 次的責任歸屬因此比原先判斷更明確：最自然是既有 Contract 的延伸範圍，而非全新問題。
  （10+7+1=18、10×2+7×1+1×1=28，與上方兩個總數一致。）
- **這代表 `RunPool(target="limit")` 卡住不前進的主因主要在下游（型態 A 的 `WheelToTarget_level` clickCheck，10/18；型態 C 的 `hoverPic` 短等待，1/18——兩者都是既有 `pokecard-personalenterlimit-wheeltarget-timeout` Contract 同一缺陷家族）、其次是一個目前無主的 `BattleEnter` 失敗（型態 B，7/18）——都不是 `Enter_battle`**。`Enter_battle` 63/81（78%）間歇失敗是一個**獨立的效率缺陷**：即使修好，`RunPool(limit)` 仍會卡在下游三種型態的其中之一，不會因此「解決」；即使不修，偶爾成功時下游一樣會跑，只是要多繞幾圈。本 Contract 只處理 `Enter_battle` 這個獨立缺陷。
- **額外發現、記錄但明確排除在本次範圍外**：(a) 型態 B 的 7 次 `BattleEnter` 失敗目前無任何 Contract 認領；(b) 型態 C（`hoverPic` 2 秒短等待）雖與既有 Contract 同一缺陷家族，但那份 Contract 尚未修過這個參數，需要使用者裁示是否併入該 Contract 的追加範圍；(c) 本次對話發現整支 PokeCard process 在 2026-09-15 17:42:49～17:56 之間**完全停止寫 log**、對應的 MuMu 模擬器行程也已不存在（不是卡在某個迴圈裡，是整支自動化靜默死亡）——沒有任何 log 訊息（reboot/crash/exception 皆無命中）解釋這次停止，根因未查，是本次觀察裡運維意義最大的一條。**這三點都是既有 Contract、全新問題、或運維事故的責任範圍，不在本 Contract 處理，留待使用者裁示下一步（是否擴大 `pokecard-personalenterlimit-wheeltarget-timeout` 的範圍納入 `hoverPic`／調查型態 B／調查 process 靜默死亡的根因）**。（原先列在這裡的第 4 點——既有 `ELStuck` 截圖機制今天 0 張新產出——經 post-execution 審核用 Detail log 的 `check`/`run` 標記精確核對後確認是完全預期內的正常行為，不是異常，已從待裁示清單移除，詳見 F9。）
- **（round2 R2-3 新增查證、round3 R3-5 補量化）`BackTitle()`（`PokeCard.py:304-358`）第 313 行有一個提早短路：`if (region.exists("1778643797854.png",0)): return True`——只要畫面已經被判定為「已在標題/首頁畫面」，會直接 return True，完全跳過後面 332-353 行整段廣告/彈窗清除的 `pic_click` 序列。** 這代表「每次 `Enter_battle FAIL` 之後呼叫的 `BackTitle()` 一定會跑一輪清彈窗」這個假設不成立——如果彈窗/廣告疊加在「已判定為標題畫面」的畫面上（`1778643797854.png` 這個標題判定圖跟被廣告蓋住的 PVP 入口圖示是畫面上不同區域），`BackTitle()` 會在第 313 行提早返回、完全不執行清彈窗邏輯。這個發現讓「畫面被彈窗遮蔽」這個假說**比 round2 審核當時判斷的更有可能成立**，需要在 O1 明確核對，不能只看「BackTitle 有清彈窗邏輯就假設它一定有跑」。**量化錨點**：`BackTitle ad found`（333 行，僅 332-333 行「MUMU 強制廣告」這一個分支會寫 log）今天全檔 **7 次**，落在 16:49-17:42 觀察窗口內 **4 次**（16:56:48／17:03:00／17:06:05／17:41:28）——證明 313 行短路**並非每次都觸發**，`BackTitle()` 確實有實際跑到 332 行以後的案例。但這個訊號有明確侷限：334-352 行其餘 8 個彈窗分支完全不寫 log，**「沒有 `ad found`」不能反推「這次在 313 行短路了」**——這一項的結論本質上是程式碼路徑推理，不是可由 log 直接證明，需在 O1 item10 明寫這個侷限，不得跟 item6 要求的信心等級聲明混淆。
- `Enter_battle()` 自 2026-08-25（commit `f7d9a52`，非先前誤記的 08-22——08-22 是該 commit 訊息裡描述的「所修的 bug 發生日期」，不是 commit 日期）引入後未再被修改，不是近期任何 session 的回歸。
- 工作區目前在 HEAD（`84489fd`）之上疊著一份未 commit 的異動，導致 `Enter_battle()` 在工作區的行號（453-461）比 HEAD 版本（449-457）多 4 行——**函式本體逐字相同**，只是前面插入了 4 行無關內容，位移不影響本次修復的正確性，但引用行號時需註明基準版本。
- 遊戲 repo 實際 git root 是 `<DROPBOX-ROOT>\Game`（不是 `Sikulix-new`），`git show`/`git log -L` 路徑需以此為準，例如 `git log -L :Enter_battle:./Sikulix.dota.v1.4/Sikulix-new/PokeCard.sikuli/PokeCard.py`。
- `Enter_battle(acc)` 的 4 個呼叫點：546 行（`PersonalEnterPool()`，FLOW `"action"`、無獨立 `"check"` 鍵）、583 行（`PersonalEnterLimit()`，直接呼叫，不在任何 FLOW 裡）、640 行（`PersonalEnterRandom()`，FLOW `"action"`、**同樣無**獨立 `"check"` 鍵）、694 行（`PersonalEnterSelfPVP()`，**已有**獨立 `"check": lambda: bool(region.exists("pvp_s1_ready_wanfa.png", 0))`，不會受影響）。546 與 640 都會被 `detect_stage()` 的 check-fallback 機制重複探測，是延長等待時需要迴避的對象。

---

## Contract

objective: 修復 `PokeCard.py`（`<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\PokeCard.sikuli\PokeCard.py`）`Enter_battle(acc)`（工作區 453-461 行）裡零等待 `pic_click()` 造成的間歇性失敗（2026-09-15 16:49-17:42，`PersonalEnterLimit()` 的 `Enter_battle` 判定 63/81、約 78% 失敗率）——這是一個獨立的效率缺陷，**不是** `RunPool(target="limit")` 卡住不前進的主因（主因分散在下游三種型態，詳見 Background；型態 A／C 同屬既有 `pokecard-personalenterlimit-wheeltarget-timeout` Contract 的缺陷家族（型態 C 是否併入該 Contract 追加範圍待使用者裁示），型態 B 目前無主，本 Contract 一律不處理、不重複宣稱解決該症狀）。本 Contract 承接使用者「先處理 account1 卡在一個既有已知問題的迴圈裡」這句話裡「`Enter_battle FAIL` 反覆重試」這個具體可觀察現象，但不擴大宣稱解決整個 limit pool 卡住的問題。

inherits: `project/repeatable/game-automation/pokecard/agent/AGENT.md`（規則 9 程式碼註解紀律）、`project/repeatable/game-automation/sikulix-maintain-method/agent/PROJECT.md`（方法論 2 check-fallback 設計）、`Skill("game-sikulix-template-recapture")`（sec=0 陷阱排查方法論）、`plans/pokecard-personalenterlimit-wheeltarget-timeout/`（同一函式群組、同一類問題的既有修復先例，修法設計原則直接沿用；下游 RED LIGHT 症狀的責任歸屬也在這份）

targets:
  - project/repeatable/game-automation/pokecard/**
  - project/repeatable/game-automation/sikulix-maintain-method/**
  - plans/pokecard-personalenterlimit-enterbattle-zerowait/**

> 註（回應 D10）：實際會被修改的遊戲原始碼 `PokeCard.sikuli/PokeCard.py` 位於另一個 git repo（`<DROPBOX-ROOT>\Game`），不受本 repo I-1 hook 保護，僅在此以文字聲明、不列入 `targets`（比照 `pokecard-personalenterlimit-wheeltarget-timeout` 既有先例的做法）。

outcomes:
  - id: O1
    kind: audit
    statement: 核對「`Enter_battle()` 零等待 `pic_click` 是本次觀察到的 78% 間歇失敗率的根因」這個假說，核對至少一個競爭假說（畫面被彈窗/廣告遮蔽），並設計不影響其餘 3 個呼叫點、不拖慢 `run_flow()` FLOW 探測成本的修法。
    scope: >
      10 項全部核對：
      (1) 讀活的工作區檔案（非 `git show HEAD`）核對 `Enter_battle()`（工作區 453-461 行）、`common.pic_click()`（`Sikulix-new\libs\common.py:213-370`）的 `sec` 預設值（`0`）與 `method="exist"` 分支（`region.exists(target, sec)`）行為；同時核對工作區與 HEAD 之間 `Enter_battle()` 函式本體是否逐字相同（只是行號因前方未 commit 異動位移 4 行），確認本次修復不會跟該未 commit 異動衝突；
      (2) 對 `Sikulix-new\libs\common.py` 全檔 grep `AutoWaitTimeout`，確認命中數，核對有沒有全域覆寫改變 SikuliX 預設等待行為；
      (3) 在 `<DROPBOX-ROOT>\Game`（實際 git root）執行 `git log -L :Enter_battle:./Sikulix.dota.v1.4/Sikulix-new/PokeCard.sikuli/PokeCard.py`，確認 `Enter_battle()` 自引入 commit（含正確的 commit 日期，非 commit message 內文提及的日期）後未再被修改；
      (4) 逐一列出 `Enter_battle(acc)` 全部 4 個呼叫點（約 546/583/640/694 行）所在函式與呼叫方式，明確標注 546 與 640 兩者皆為無獨立 `"check"` 鍵的 FLOW `"action"`（會被重複探測），583 為 FLOW 外直接呼叫（不會），694 已有獨立 `"check"`（不會受影響）；
      (5) 重新 grep 今天 `PokeCard_2026-09-15_Log.txt` 裡**所有** `Enter_battle FAIL -> BackTitle` 與 `Enter_battle OK`（`PersonalEnterLimit()` 呼叫點寫出的部分，不含另外 3 個呼叫點），列出完整時間範圍、總次數、成功率；若前一天 log 有更多真實樣本，一併列入；
      (6) **列舉至少 2 個競爭假說**並逐一核對：(a) 零等待競態（`pic_click` 檢查時畫面轉場動畫/渲染尚未完成）；(b) 畫面被彈窗/廣告遮蔽（log 裡 `17:41:28_BackTitle ad found` 與失敗案例時間相近；需結合 item10 的 `BackTitle()` 短路核對結果一併判斷，不能只看「`BackTitle()` 有清彈窗邏輯」就假設它一定有跑到）；(c) 若有其他合理假說一併列出。**判定準則明確化**：由於目前無法取得失敗當下的即時畫面（process 已停止、MuMu 未在跑），若無法取得直接畫面證據，需明確記錄「以下判定基於間接證據（log 時序 + 程式碼路徑推理），非畫面直接證據」這個信心等級聲明，不得寫成確定結論；若能重啟 MuMu 取得目前畫面並手動核對，優先採用畫面證據；
      (7) 依 (5)(6)(10) 判定：若證據指向零等待假說（即使只是間接證據），修法採「新增可選參數＋預設值保留現行行為」設計（比照 `WheelToTarget()` 的 `click_check_sec` 先例），只在 `PersonalEnterLimit()` 呼叫點傳入新值；若證據指向彈窗遮蔽假說，修法方向改為在 `Enter_battle()` 失敗分支前先呼叫既有的廣告/彈窗清除邏輯而非單純延長等待，**同樣必須透過可選參數閘控、預設值不變，不得無條件加進函式本體影響其餘 3 個呼叫點**；若兩者都無法用現有證據判定優先順序，O2 需同時處理兩者（延長等待 + 失敗前嘗試清彈窗，兩者都比照同一套閘控設計），不得只挑一個然後宣稱問題解決；
      (8) 決定新增等待秒數的具體數值時，引用 `Enter_battle()` 函式內部既有的 10 秒/14 秒常數作為依據；
      (9) 判斷是否新增失敗時的畫面截圖機制（比照 `WheelToTarget()` 的 `stuck_capture_label`）——**若採用，需先核對 `pokecard-personalenterlimit-wheeltarget-timeout` 既有截圖機制今天為何 0 張新截圖產出這個已知落差**（Background 段落已記錄），避免在本 Contract 重蹈同一個「機制存在但沒有真的觸發」的坑；若判斷無法在本次確認該落差的根因，仍可新增截圖但需在 O3 誠實記錄這個風險，不得假設新截圖機制一定會產出證據；
      (10) 核對 `BackTitle()`（`PokeCard.py:304-358`）第 313 行 `if (region.exists("1778643797854.png",0)): return True` 這個提早短路：確認 332-353 行整段廣告/彈窗清除邏輯，是否只有在畫面**沒有**被判定為「已在標題畫面」時才會執行；若是，需明確結論「`Enter_battle FAIL` 之後呼叫的 `BackTitle()` 不保證每次都清過彈窗」，這個結論是 item6/item7 判斷假說 (b) 可行性的前提，必須先確認才能引用「BackTitle 已經清過彈窗」這句話反駁假說 (b)；並明確記錄本項結論係程式碼路徑推理、非 log 可單獨證明（`ad found` 僅覆蓋 332-333 行單一分支，334-352 行其餘 8 個分支不寫 log，故「無 `ad found`」不可反推 313 行短路發生）。
    verification: >
      10 項每項都有明確判定結果，引用具體行號/log 時間戳/git log 輸出；item5 需列出完整範圍與成功率數字（且明確標註只計 `PersonalEnterLimit()` 呼叫點）；item6 需至少核對 2 個假說並標註證據信心等級（直接畫面證據 vs 間接證據）；item7 需明確結論選定修法方向（零等待/彈窗清除/兩者皆做）並說明理由，不得含糊帶過；item8 給出具體秒數與依據；item9 需明確處理「既有截圖機制今天 0 產出」這個已知落差，不得略過不提；item10 需明確結論 313 行短路是否會跳過清彈窗邏輯，這個結論必須早於 item6/item7 的假說 (b) 判定，且需附上「本項結論係程式碼路徑推理、非 log 可單獨證明」這個侷限聲明，不得省略。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: >
      依 O1 item7/item8/item9 的結論實作修復。**不論 item7 選定哪個分支（延長等待／彈窗清除／兩者皆做），任何對 `Enter_battle()` 本體的修改都必須透過可選參數閘控，預設值逐字等同現行行為，其餘 3 個既有呼叫點（546/640/694 行）零行為差異——這條隔離保證是無條件的，不只適用於「延長等待」分支**；`PersonalEnterLimit()` 呼叫點（583 行附近）改傳入 O1 決定的新值（含新參數）。用 git-isolation 手法（在 `<DROPBOX-ROOT>\Game` 這個 repo 根目錄執行 `git show 'HEAD:./Sikulix.dota.v1.4/Sikulix-new/PokeCard.sikuli/PokeCard.py'` 取乾淨 base，注意 HEAD 版本行號比工作區少 4 行）疊加本次修改，與工作區既有未 commit 異動之間互不干擾、不夾帶進 commit；commit、push 到 origin+nas，且經獨立 subagent 審核通過（審核基準：修法是否精確落在 O1 指定的位置、有沒有意外影響其餘呼叫點行為、新增參數是否真的預設值保留原行為、commit diff 是否只含本次修改不含既有未 commit 異動）。若 O1 判定排除所有假說（無法修復），O2 改為記錄排除結論，不做程式碼修改，同樣需要獨立審核。
    verification: >
      commit hash + push 記錄（origin+nas 均核對 remote HEAD 等於本地，且核對這次 commit 的 diff 只含本次修改、不含工作區既有未 commit 的異動）；獨立審核逐項核對修法位置精確性、沒有動到範圍外的其餘呼叫點、新增參數預設值不變行為、是否符合 O1 根因判定。
  - id: O3
    kind: fix
    audit_ref: O1
    covers: real-run-verification
    statement: >
      O2 部署後，PokeCard 下一次真實排程執行 `RunPool(target="limit")` 且累積至少 10 次 `PersonalEnterLimit()` 的 `Enter_battle` 判定週期時，其 `Enter_battle FAIL` 失敗率相較本 Contract 記錄的基線（78%，63/81）需符合以下任一級距才算 GREEN：(a) n≥10 且失敗率 ≤40%；(b) n≥25 且失敗率 ≤50%。若同一輪樣本數不足以達到 (a) 或 (b) 任一級距（例如只累積 10-24 次、失敗率卻落在 40-50% 之間這個級距重疊的模糊帶），本 outcome 維持 RED、誠實記錄樣本不足以判定，等下一輪更多樣本，不得勉強判定 GREEN 或 RED。若累積不到 10 次週期就因其他原因（例如下游型態 A/B/C 的 timeout）提前結束該輪，同樣維持 RED、記錄樣本不足。若 O1/O2 判定新增了截圖機制，額外核對本次是否真的產出新截圖（不得重蹈 O1 item9 記錄的既有機制 0 產出問題），但截圖有無不作為本 outcome 判定的充分或必要條件，唯一判定依據是上述失敗率門檻。明確聲明範圍邊界：本 outcome GREEN 不代表 `RunPool(limit)` 能推進到 `STATUS_BATTLE`（那屬於下游型態 A/B/C，型態 A／C 同屬既有 `pokecard-personalenterlimit-wheeltarget-timeout` Contract 的缺陷家族、該份 O3 至今仍 RED，型態 B 目前無主，本 Contract 一律不重複宣稱解決）。
    verification: >
      下次真實排程執行的 log，需列出該輪 `PersonalEnterLimit()` 的 `Enter_battle OK`/`FAIL` 完整計數與失敗率，與基線 78%（63/81）對照，並明確套用上方 (a)/(b) 級距判定 GREEN/RED/樣本不足三者之一；依賴下一次真實排程/手動觸發，尚未發生前本 outcome 維持 RED，誠實記錄。

completion: all outcomes GREEN

## Evidence

- outcome: O1
  status: GREEN
  checked: "10/10 項全部核對"
  enumeration: "工作區檔案 <DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\PokeCard.sikuli\PokeCard.py（現行 453-461/304-358/580-632 行）、Sikulix-new\libs\common.py（213-370/720-762 行）、<DROPBOX-ROOT>\Game 這個 git repo 的 git log/git show 輸出、PokeCard_2026-09-15_Log.txt 全檔（reset_hour=14 涵蓋今天整個 game-day）"
  findings:
    - id: F1
      location: "Enter_battle()，工作區 453-461 行；common.pic_click()，Sikulix-new\\libs\\common.py:213-222（簽章）與 357-370（method=\"exist\" 分支）"
      issue: >
        item1：`Enter_battle()` 內 `common.pic_click(Pattern("1778119210457.png").similar(0.80), region=region)` 沒有傳入 `sec`，`pic_click()` 簽章第 214 行 `sec=0`，`method="exist"` 分支（357-370 行）直接 `m = reg.exists(target, sec)`——這是零等待即時檢查，不是「交給系統判斷合理秒數」。
        額外核對：`diff <(git show 'HEAD:./Sikulix.dota.v1.4/Sikulix-new/PokeCard.sikuli/PokeCard.py' | sed -n '449,457p') <(sed -n '453,461p' 工作區同檔)` 輸出為空、exit code 0——HEAD（`84489fd`）與工作區（疊了未 commit 異動後）的 `Enter_battle()` 函式本體逐字相同，只是行號因前方插入 4 行未 commit 內容而位移（449→453）。本次修復的 base 疊加不會跟這份未 commit 異動衝突（未 commit 異動沒有 touch 到 `Enter_battle()` 本體）。
      disposition: N/A（audit-only 確認）
    - id: F2
      location: "Sikulix-new\\libs\\common.py 全檔"
      issue: "item2：`grep -rn \"AutoWaitTimeout\" Sikulix-new/libs/` 命中 0 次，確認沒有全域覆寫改變 SikuliX 預設等待行為。"
      disposition: N/A（audit-only 確認）
    - id: F3
      location: "<DROPBOX-ROOT>\\Game（git root）"
      issue: >
        item3：`git log -L :Enter_battle:./Sikulix.dota.v1.4/Sikulix-new/PokeCard.sikuli/PokeCard.py` 只回傳單一 commit `f7d9a52`（author date `2026-08-25 00:43:26 +0800`——commit message 內文提到的「2026-08-22」是它修的 bug 發生日期，不是 commit 日期），確認 `Enter_battle()` 自引入後未再被修改，不是近期任何 session 的回歸。
      disposition: N/A（audit-only 確認）
    - id: F4
      location: "PokeCard.py 546/583/640/694 行"
      issue: >
        item4：`Enter_battle(acc)` 4 個呼叫點——546 行 `PersonalEnterPool()` FLOW `"Enter_battle"` 步驟，只有 `"action"` 無獨立 `"check"`，會被 `detect_stage()`（`common.py:720-733`）的 check-fallback 重複探測；583 行 `PersonalEnterLimit()`，`run_flow()` 之前的直接前置呼叫，不在任何 FLOW 裡，不會被重複探測；640 行 `PersonalEnterRandom()` FLOW `"Enter_battle"` 步驟，同樣只有 `"action"` 無獨立 `"check"`，會被重複探測；694 行 `PersonalEnterSelfPVP()` FLOW `"Enter_battle"` 步驟，已有獨立 `"check": lambda: bool(region.exists("pvp_s1_ready_wanfa.png", 0))`，探測走這條、不呼叫 `Enter_battle()` 本體，不受影響。
      disposition: N/A（audit-only 確認）
    - id: F5
      location: "PokeCard_2026-09-15_Log.txt，16:49:10–17:42:49"
      issue: >
        item5：`grep -c \"Enter_battle FAIL -> BackTitle\"` = 63、`grep -c \"Enter_battle OK\"` = 18，兩者僅由 `PersonalEnterLimit()`（583 行呼叫點）寫出，不含另外 3 個呼叫點。總計 81 次判定，失敗率 63/81 ≈ **77.8%**（Contract 統一寫作 78%）。時間範圍：首筆 16:49:10（FAIL），末筆 17:42:49（FAIL），橫跨 53 分 39 秒。前一天（09-14）log 屬於不同 game-day（reset_hour=14 邊界已過），未混入本次統計。
      disposition: N/A（audit-only 確認）
    - id: F6
      location: "假說核對——PokeCard.py 453-461（Enter_battle）、304-358（BackTitle）"
      issue: >
        item6：兩個競爭假說逐一核對：
        (a) 零等待競態——F1 已直接從程式碼證實 `sec=0` 是這行呼叫的真實行為（**直接證據**：程式碼本身，非推論），且 F5 顯示 78% 的高失敗率、18 次成功散布在整個 53 分鐘窗口裡（16:49:33～17:40:12 皆有），與「畫面轉場後短暫渲染延遲、多數時候還沒渲染完」這個時間敏感型競態一致。
        (b) 畫面被彈窗/廣告遮蔽——`17:41:28_BackTitle ad found` 等 4 次落在窗口內（見 item10/F10），但這是**間接證據**：log 只能證明「`BackTitle()` 有時候真的執行到清彈窗那一行」，不能證明「這剛好發生在 `Enter_battle` 失敗的那次重試之前」（兩者是不同函式呼叫、log 沒有一對一的因果關聯標記）。**信心等級聲明：本項對假說(b)的核對全部基於間接證據（log 時序 co-occurrence + 程式碼路徑推理），process 已於 17:56 前停止、MuMu 未在跑，無法取得失敗當下的即時畫面，因此不能對假說(b)給出確定結論，只能說「無法排除」。**
        (c) 未發現其他更合理的假說（例如樣板圖過期——F1 已用 17:40:12 等 18 次同圖成功案例反證）。
      disposition: N/A（audit-only 確認）
    - id: F7
      location: "item7 判定"
      issue: >
        依 F1（直接證據，確定成立）與 F6（假說(b)無法用現有證據排除）：**採用「兩者皆做」分支**——(1) `Enter_battle()` 新增可選參數延長等待（零等待假說已確定成立，值得單獨修復）；(2) 同時在 pic_click 前加入既有的廣告清除動作（假說(b)無法排除，且 F10 顯示這個動作本身低風險、非發明新邏輯），兩者都透過同一組可選參數閘控、預設值不變，只在 `PersonalEnterLimit()` 呼叫點啟用，其餘 3 個呼叫點（546/640/694 行）零行為差異。
      disposition: fix（見 O2）
    - id: F8
      location: "item8——PokeCard.py:458-459（Enter_battle 既有等待常數）"
      issue: >
        `Enter_battle()` 內既有兩個等待常數：`region.exists("pvp_s1_ready_wanfa.png", 10)`（10 秒）與 `region.exists("pvp_others_battle_btn.png", 14)`（14 秒），都是同一函式裡「點擊後確認畫面已轉場」的既有安全邊際。決定新增的 `sec` 值取 **15 秒**（略高於既有最大值 14 秒，同一數量級、非憑空選擇）。
      disposition: fix（見 O2，數值採用 15）
    - id: F9
      location: "item9——既有 `pokecard-personalenterlimit-wheeltarget-timeout` Contract 的 `stuck_capture_label` 機制"
      issue: >
        **（round post-execution E-1 更正：原判定錯誤，見下方正確結論）** 今天既有 `WheelToTarget()` 的 `ELStuck` 截圖機制 0 張新產出，用同一份 Detail log（`Ankulua\0AutoLog\Detail\PokeCard_2026-09-15_Log.txt`）的 `check X`/`run X` 標記精確核對：`run WheelToTarget_level`（`run_flow()` 真正執行 `"action"` lambda，唯一帶 `stuck_capture_label` 的路徑）今天只出現 **8** 次，`check WheelToTarget_level`（`detect_stage()` 探測、不帶 label）出現 **28** 次——對照型態統計：8 次「真正執行」恰好等於型態 B（7 次，`WheelToTarget finish`）+ 型態 C（1 次，`hoverPic fail break`），**型態 A 的 10 個週期裡「action」lambda 從未被執行過**（`detect_stage()` 判定進度停在更早的步驟，`run_flow()` 沒有走到這一步）；型態 C 那次是在 507-508 行 `hoverPic` 分支中斷，而 `CapturePic` 只掛在外層 `clickCheck` 找不到那個 `else:` 分支（512-514 行），`hoverPic` 路徑本來就沒有截圖呼叫。全檔（含 Detail）grep `CapturePic` 命中 **0** 次，與「從未被呼叫」一致（若被呼叫但寫檔失敗，`common.CapturePic()` 的 `except` 會留下 `CapturePic Error` 字樣，同樣零命中）。**正確結論：今天 0 張新截圖是完全預期內、機制運作正常的結果，沒有任何異常，此前「根因未查」的判定是覆蓋率不足——答案其實就在稽核當下已經在用的同一份 Detail log 裡一個 grep 的距離。** 連帶：本次新增的 `EBStuck` 截圖不會重演這個問題——它掛在 `Enter_battle()` 函式本體，`PersonalEnterLimit()`（590 行）是 `run_flow()` 之外的直接呼叫（見 F4），不經 `detect_stage()` check/action 分流，每次失敗必定執行，這對 O3 是正面訊號。
      disposition: fix（見 O2，新增機制）；既有機制 0 產出 = N/A（audit-only 確認，查無異常，非 defer——不需要另開 Contract 追查）
    - id: F10
      location: "item10——BackTitle()，PokeCard.py:304-358"
      issue: >
        第 313 行 `if (region.exists("1778643797854.png",0)): return True`——只要畫面已被判定為「已在標題畫面」，直接 return True，**完全跳過**後面 332-353 行整段廣告/彈窗清除的 `pic_click` 序列（含 332 行 MUMU 強制廣告分支、334-352 行其餘 8 個 `if (region.exists(...))` 彈窗分支）。**結論：`Enter_battle FAIL` 之後呼叫的 `BackTitle()` 不保證每次都清過彈窗**——如果彈窗/廣告疊加在「已判定為標題畫面」的畫面上（313 行的判定圖跟被廣告蓋住的 PVP 入口圖示是畫面上不同區域），313 行會提早返回、完全不執行清彈窗邏輯。
        量化錨點：`BackTitle ad found`（333 行，僅 332-333 行「MUMU 強制廣告」這一個分支寫 log）今天全檔 7 次，落在 16:49-17:42 觀察窗口內 4 次（16:56:48／17:03:00／17:06:05／17:41:28）——證明 313 行短路並非每次都觸發，`BackTitle()` 確實有實際跑到 332 行以後的案例。
        **侷限聲明（依 verification 要求）：本項結論係程式碼路徑推理、非 log 可單獨證明**——`ad found` 只覆蓋 332-333 行單一分支，334-352 行其餘 8 個分支完全不寫 log，因此「沒有 `ad found`」不能反推「這次在 313 行短路了」；同理也無法反推「313 行短路每次都會導致 Enter_battle 之後仍有殘留彈窗」。這個結論是 F6/F7 判斷假說(b)「無法排除」的直接依據。
      disposition: N/A（audit-only 確認，供 F6/F7 引用）
- outcome: O2
  status: GREEN
  evidence: >
    game-automation repo（`<DROPBOX-ROOT>\Game`）commit `53290f0`，已 push origin（`git@github.com:<GITHUB-ACCOUNT>/game-automation.git`）+ nas（`<NAS-WORK-SHARE>/claude-game-automation.git`），兩邊 remote HEAD 均核對等於本地（`53290f0f7516c5836391db28e34cb3e022806cd4`）。

    **git-isolation 手法**：`git show 'HEAD:./Sikulix.dota.v1.4/Sikulix-new/PokeCard.sikuli/PokeCard.py'` 取乾淨 base 到 scratchpad，在乾淨副本上套用同一組編輯，`diff -u` 核對只產生 2 個 hunk（`Enter_battle()` 定義＋`PersonalEnterLimit()` 呼叫點）、無其餘差異；`git hash-object -w` 建 blob、`git update-index --cacheinfo` 直接指向這個 blob 再 commit——`git show --stat HEAD` 核對這次 commit 只有 `PokeCard.py` 一個檔案、13 行變動（10 insertions/3 deletions），`git diff` 核對 commit 後工作區殘留差異只剩既有未 commit 的 WIP（`pool_target`/`self_pvp_win`/`BackTitle()`其他行/`PersonalEnterLimit()`FLOW/`daily_reward()`/`main()`收尾），完全沒有夾帶進這次 commit。

    **修法內容逐項核對修法位置精確性**：`Enter_battle(acc, sec=0, clear_ad=False, stuck_capture_label=None)`——3 個新參數預設值分別為 `0`/`False`/`None`，其中 `sec=0` 逐字等同修復前 `common.pic_click(...)` 沒有 `sec` 時的預設行為；`clear_ad=False` 時完全跳過新增的清彈窗 `if` 區塊；`stuck_capture_label=None` 時完全跳過新增的截圖 `if` 區塊——三者合併，函式在預設參數下與修復前逐字相同。核對其餘 3 個既有呼叫點（`PersonalEnterPool()` 553 行、`PersonalEnterRandom()` 647 行、`PersonalEnterSelfPVP()` 701 行）維持 `Enter_battle(acc)` 原樣呼叫（`grep -n "Enter_battle(acc)"` 確認），全部落在預設參數、零行為差異。`PersonalEnterLimit()` 呼叫點（現行 590 行）改為 `Enter_battle(acc, sec=15, clear_ad=True, stuck_capture_label="{}EBStuck".format(account_name or "unknown"))`——`sec=15` 依 F8 引用既有 10/14 秒常數；`clear_ad=True` 依 F7/F10 對假說(b)「無法排除」的判定，新增動作重用 `BackTitle()` 332 行同一個既有、已知安全的「MUMU 強制廣告」`pic_click` 呼叫，未發明新邏輯；`stuck_capture_label` 沿用既有 `WheelToTarget()` 的 `ELStuck` 同款設計，命名為 `EBStuck` 區分兩者。

    是否符合 O1 根因判定：F1（零等待，直接證據）與 F6/F10（彈窗遮蔽，間接證據、無法排除）兩者皆處理，對應 F7「兩者皆做」的決定，未偏廢任一假說。

    **狀態註記（post-execution E-3）**：本 Contract 檔案（`5a2d756`/`96fae66`）所在的 workflow-backup repo，`nas` 遠端目前落後本地/`origin` 162 個 commit（既有長期積壓，被無關的 `plans/game-wait-click-fail-reduction/` I-1 違規卡住，非本次造成），這兩筆 commit 尚未實際通過 NAS `claude-workflow-backup.git/hooks/update` 的 I-1 A 級 Gate 驗證——上方 I-1 規則 1/3/4/5 的合規結論是人工核對的結果，不是 hook 驗證的結果，日後若該既有違規排除、NAS 補推時才是這兩筆 commit 第一次真正過閘。
  checked: "N/A（fix outcome，非 audit）"
- outcome: O3
  status: RED
  evidence: >
    尚未發生。O2 部署（commit `53290f0`）當下 PokeCard process 未在執行（folder mode 需要真正重啟才會載入這次修復），需等下一次真實排程/手動觸發全新啟動。誠實記錄維持 RED，不勉強判定。下次真實情境需核對：(1) `PersonalEnterLimit()` 的 `Enter_battle OK`/`FAIL` 計數與失敗率，套用 (a) n≥10 且 ≤40%／(b) n≥25 且 ≤50% 兩級門檻判定；(2) `Ankulua\0AutoLog\Detail\` 是否出現新的 `*EBStuck*.png` 截圖（非判定的充分或必要條件，僅附帶記錄——F4 已確認 590 行呼叫點不經 `detect_stage()` check/action 分流、每次失敗必定執行，理論上失敗次數等於截圖張數，若不符會是另一個值得追查的落差）。

