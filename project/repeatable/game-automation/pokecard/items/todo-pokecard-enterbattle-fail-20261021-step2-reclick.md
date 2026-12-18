# pokecard-enterbattle-fail-20261021-step2-reclick（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/pokecard-enterbattle-fail-20261021-step2-reclick`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/pokecard-enterbattle-fail-20261021-step2-reclick/`（16 個文字檔）。
- 個資已換成佔位符。

---

# pokecard-enterbattle-fail-20261021-step2-reclick

## Background（僅供閱讀脈絡，非 Contract 區塊，不受 doctrine #7 凍結）

使用者 2026-10-22：`/project-run 處理 Enter_battle FAIL 40 次那項`。「那項」＝ 10-21 run 的 `Enter_battle FAIL` 40 次（10-20 為 9、10-18／10-19 各 12、10-17 為 42），整理在 [todo-run-20261021-selfpvp-daily-runpool-third-ebsp-sample.md](../../project/repeatable/game-automation/pokecard/items/todo-run-20261021-selfpvp-daily-runpool-third-ebsp-sample.md) 與 [todo-enterbattle-fail-step-classification-20261017.md](../../project/repeatable/game-automation/pokecard/items/todo-enterbattle-fail-step-classification-20261017.md)「追加（2026-10-21）」。該 run item 的 `待裁示` 候選未經使用者逐項裁示；依 `/project-run` 規則不中斷詢問，由本 Contract 採「audit 先行＋只修有證據的子案例」。

**判斷歸屬（步驟 0.5）**：PokeCard 是 `project/repeatable/game-automation/pokecard/`（既有，不另建專案目錄）；本次是該專案內一件有終點的工作，走 `plans/<name>/`，專案文件更新寫回 pokecard 目錄。

**起草前的最小盤點（唯讀，不算 Evidence）**：
- 10-21 主 log `PersonalEnterLimit: Enter_battle FAIL` 40 筆、`Enter_battle OK` 14 筆；`PokeCard.py` 自 10-19 無異動。Detail log 用 `Select-String "Enter_battle FAIL"` 會得到與主 log 不同的筆數（子 agent 數得 39，且 19:35:16 那筆 Detail 缺行），**所以計數與時間戳一律以主 log 為權威**，Detail 只用來判定步驟與 Not Found 行。
- 10-21 `Ankulua\0AutoLog\Detail\` 有 40 張 `*EBStuck.png`（1920x1080 全桌面截圖，遊戲視窗只佔左側一小塊；時間戳 19:02:28～21:00:50），另有 12 張 `*EBSP.png`（selfPVP 呼叫點）。縮圖初判：首頁 18、AI 牌組列表／活動詳情頁 18、對戰規則確認頁 4；Detail 步驟統計步驟① Not Found 22、步驟② Not Found 18、步驟③ 0，22＝18＋4、18＝首頁，吻合，**但這只是縮圖層級的初判，正式分類在 O1**。
- `Enter_battle`（`PokeCard.py:521–535`）：提早 return（已在 PVP 分頁）→ 可選 `clear_ad` → 步驟① `pic_click(Pattern("1778119210457.png").similar(0.80), region=region, sec=sec)`（預設 `method="exist"`，命中後在比對範圍內隨機點）→ 步驟② `method="find"`（**不點擊**）確認 `pvp_s1_ready_wanfa.png`（sec=10）→ 步驟③ `find` 確認 `pvp_others_battle_btn.png`（sec=14）→ `wait(10)` → True。任一步失敗走 `stuck_capture_label` 截圖後 False。
- **假設 H1**（首頁載入中點導覽圖示被忽略）只有部分支持：縮圖上有些步驟②首頁畫面還在轉圈，但也有完全載入完的（例：`210050`）。H1 **不是已證實的成因**，O2 的重點只是「有界再點一次」的緩解動作，不依賴 H1 為真。
- 10-17 item 已記錄：每個進場循環至少 1 次步驟② FAIL，下一次點圖示約 4 秒內成功（15/15 循環）；同 item 有連續 2 次 FAIL 後第三次才成功的序列（所以有時要 2 次重點）。
- 步驟①的 22 次（牌組列表 18／規則頁 4）：導覽圖示在那些畫面是選取外觀，樣板圖是未選取外觀；**重點了能不能到 PVP 分頁沒有任何證據**，且規則頁需要先關閉——本 Contract 不處理，只在 O1 如實分類並 defer。
- `Enter_battle(` 呼叫點：`:617`（`PersonalEnterPool` FLOW）、`:710`（`PersonalEnterRandom` FLOW），兩處皆**無 `check` 鍵、不帶 sec／stuck_capture_label**，因此 `detect_stage()` 會把 `Enter_battle` 當探測呼叫（見 checklist 群組 2）；`:654`（`PersonalEnterLimit`，sec=15、clear_ad=True、`*EBStuck`）；`:765`（`PersonalEnterSelfPVP`，有 `check`、`*EBSP`）。修改函式本體會影響全部 4 處。
- 逾時常數（`PokeCard.py:124–133`）：`ENTER_TIMEOUT` 10 分、`SECONDARY_TIMEOUT` 14 分、`BACKTITLE_TIMEOUT` 15 分。
- 起草時（2026-10-22 00:51 起）本機有他人 session 的 java／Jython 行程（`match.py cand-tight.png` 兩個、SikuliX IDE 一個）；`RemoteRun_lock.txt` 不存在；無 PokeCard 行程。O3 開跑前要重查，不能沿用此刻結果。
- 範圍外觀察（不處理）：`Sikulix-new\EBFixTest.sikuli` 目錄現在又存在（09-29 plan 曾因此被 QA 抓過清理不實），與本 Contract 無關，只在 O1 findings 記一筆 accept(out-of-scope)。

## Contract        ← 執行前寫定，之後不得修改

objective: 對 2026-10-21 PokeCard 的 `Enter_battle FAIL` 40 次先做窮盡 audit（每次 FAIL 對應到失敗步驟、EBStuck 截圖畫面類別、下一次進場結果與耗時，並對首頁子案例做離線樣板比對），再只針對有畫面證據的「步驟② FAIL（畫面在首頁、導覽圖示點了沒切過去）」子案例，在 `Enter_battle()` 內加一個有界重點導覽圖示（最多 2 次，不經 `BackTitle`）；其餘子案例（步驟① 22 次：牌組列表／活動頁／規則頁）不修，記 finding 並 defer。**本 Contract 不宣稱「Enter_battle FAIL 已解決」，也不宣稱修法對真實排程有效**——有效性要等後續真實排程 log 才能判定，不屬於本 Contract 的 outcome。

inherits: `project/repeatable/game-automation/pokecard/agent/AGENT.md`（規則 2 禁止 `git add -A`、規則 6 遊戲 repo commit/push 前先問、規則 8 宣稱修好需獨立驗證、規則 9/9a 註解 ≤1 行＋PROJECT.md 修復索引、規則 10 預設修法流程）、`project/repeatable/game-automation/sikulix-maintain-method/sop-default-fix-flow.md`、`commands/sikulix-maintain-checklist.md` 全部 11 組（逐組適用性見下表）。

### Checklist 11 組適用性（O2 動手前逐組核對，結果寫進 Evidence）

| 群組 | 適用？ | 本 Contract 的處置 |
|---|---|---|
| 1 註解紀律（≤1 行＋PROJECT.md 修復索引） | 適用 | O2(d) 實測註解 ≤1 行；O2(g) 新增 `pokecard/agent/PROJECT.md`「Contract 修復索引」一列 |
| 2 `detect_stage()` check-fallback 使步驟被呼叫兩次 | **適用於 `:617`、`:710`**（兩處 FLOW 無 `check`，`Enter_battle` 被當探測呼叫） | 不為這兩處補 `check`（會動呼叫點、超出最小改動）。改為：O1 要記錄兩處是探測路徑；O2 聲明「修改後探測路徑在首頁遇到步驟② FAIL 時最壞多 2 次點擊＋2×10 秒等待」，並在 O2(h) 逐條核對這個最壞延遲不會撞到逾時常數；`:765` 已有 `check`，不受影響 |
| 3 精準度優先於延長 timeout | 適用 | 不改任何 timeout／threshold；重點是「再點一次」而非加長等待。O1 附加離線 Finder 比對（首頁 18 張的樣板最佳分數與位置），結果寫成 finding；若樣板本身有問題（分數低於 0.80 或匹配到別處），disposition 不得被 O2 蓋過，要記為「修樣板/threshold 候選」defer |
| 4 預期畫面用 `method="find"`、保留 `region=` | 適用 | 步驟②③仍用 `method="find"`；重點用的 `pic_click` 保留 `region=region`、`sec=sec` |
| 5 同時症狀分開、不編因果 | 適用 | O1 把步驟②首頁、步驟①牌組列表、步驟①規則頁、增幅 9→40、`home verify` 分開記 finding，每筆附「不能說」 |
| 6 動手前快照／WIP 隔離 | 適用（工作區有使用者 WIP） | 動手前（O2(a) 之前）先做 known-good 快照（`-Date 2026-10-21`，見 O2(a)）並存 `PokeCard.before.py`；diff 限定只有 `Enter_battle` 範圍；不 commit 遊戲 repo |
| 7 使用者範例查真實出處 | 不適用（本次無使用者提供的程式碼範例） | — |
| 8 簡化寫法 ≠ 減少 FLOW state | 不適用（不動 FLOW 結構） | — |
| 9 成功後單次確認閘有界重試 | 適用（本修法是「確認閘 pvp_s1_ready_wanfa 的有界重試」） | 3a：O2(h) 精算最壞增量；3b：不撞 `ENTER/SECONDARY/BACKTITLE_TIMEOUT`（見 O2(h)）；3c：重試只增加確認機會，仍須 `pvp_s1_ready_wanfa` 與 `pvp_others_battle_btn` 都 Found 才 True，3 次都失敗仍 False |
| 10 跨帳號長呼叫佔用單執行緒主迴圈 | 適用（觀察項） | 修法最壞讓單次 `Enter_battle` 多佔：其他呼叫點 20 秒＋最多 2 次點擊、`:654` 約 25 秒（見 O2(h)）；O2(h) 把這個增量與另一帳號的 `SECONDARY_TIMEOUT`（14 分）比，量級差 40 倍以上，並在 Evidence 明寫「未改變單執行緒佔用結構，只增加有界量」 |
| 11 `find` 誤套進多 click 情境 | 適用 | 步驟②③ 的 `find` 與其後動作無「需要點」的目標；重點是**新增**一次真的會點擊的 `pic_click`（`method="exist"`，與步驟①同一個），不是把 `find` 當點擊用 |

targets:
  - plans/pokecard-enterbattle-fail-20261021-step2-reclick/**
  - project/repeatable/game-automation/pokecard/**

> 註 1：實際修改的遊戲原始碼 `<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\PokeCard.sikuli\PokeCard.py` 位於另一個 git repo（`game-automation`），不受本 repo I-1 hook 保護，僅文字聲明、不列入 `targets`（比照 `pokecard-enterbattle-stuck-tab-recovery` 先例）。**本 Contract 只改工作區檔案，不對 `game-automation` repo 做 commit／push**（AGENT 規則 6：需另問使用者；工作區本來就有使用者未 commit 的 WIP，見 O2(a) 的 WIP 隔離核對）。
> 註 2（I-1 六條）：`CONTRACT.rules.json` 現有 I-1-1～I-1-6 共 6 條。本 Contract 的 commit 順序承諾：(1) 先以**只含本檔案、不含 `## Evidence` 段落**的 commit 凍結 Contract（I-1-1）；(2) 之後才 commit `evidence/**` 與 pokecard 專案文件；(3) Contract 凍結後若要改範圍或 targets，一律用 `contract-amend:` 前綴 commit（I-1-5、I-1-6）。
> 註 3（寫入邊界）：本次**不寫** `TODO.md`、`llm-wiki/`、`sikulix-maintain-method/agent/PROJECT.md`；若執行中發現必須寫其中任一，先停下走 `contract-amend:` 把它補進 `targets` 後才寫。AGENT 規則 9 的「修復索引」在本 Contract 以 `pokecard/agent/PROJECT.md` 的「Contract 修復索引」表為準（該表即 pokecard 專案現行的索引位置）。

outcomes:
  - id: O1
    kind: audit
    statement: >
      對 2026-10-21 全天 PokeCard 的 `Enter_battle FAIL` 逐筆窮盡枚舉並分類，**判定規則先寫死**（見 verification 的「判定規則」）。每一筆 FAIL 必須有：
      (i) 主 log `PersonalEnterLimit: Enter_battle FAIL -> BackTitle` 的時間戳（計數與時間戳以主 log 為權威）；
      (ii) 失敗步驟（①導覽圖示 `1778119210457.png` Not Found／②`pvp_s1_ready_wanfa.png` Not Found／③`pvp_others_battle_btn.png` Not Found／無法判定），依判定規則；
      (iii) 配對到的 `*EBStuck.png` 檔名與畫面類別（首頁／AI 牌組列表或活動詳情頁／對戰規則確認頁／其他），依原解析度開圖判定；
      (iv) 下一次 `Enter_battle` 結果（OK／又 FAIL）、從這筆 FAIL 到下一個 `Enter_battle OK` 的秒數，以及「下一筆是否同帳號」的旗標（可判定／不可判定）；
      (v) 該筆 FAIL 的帳號（account1／account2）。
      另外窮盡列出 `Enter_battle(` 的全部呼叫點（行號、傳入參數、所在流程、是否為 `detect_stage` 探測路徑），並回答「步驟②（首頁）」子案例出現在各呼叫點的證據狀態——有截圖證據的才可寫「出現」，`:617`／`:710` 無 `EBStuck`／`EBSP` 截圖者必須寫「無截圖，無法判定」，不得推論。
      對步驟②首頁的畫面，另做離線樣板比對：用 SikuliX Finder 對這些首頁 EBStuck 截圖以 `1778119210457.png` 在 0.80 與較低門檻（例如 0.60）各比對一次，記錄最佳分數、命中位置（換算到遊戲視窗座標）、是否落在底部導覽「對戰」圖示位置。EBStuck 是 1920x1080 全桌面截圖：搜尋範圍與座標原點**以該筆 FAIL 帳號的遊戲視窗 region**（取自 `PokeCard.py` 的 `accounts[...]["region"]` 定義，Evidence 寫明其座標）為準，另附一次整張全桌面比對作對照，避免命中視窗外而誤判分數。
    scope: >
      總量 = 40 次 FAIL（以主 log 該日 `Enter_battle FAIL` 的實際行數為準，若不是 40 要如實寫出並說明）；
      EBStuck 截圖總量 = Detail 目錄中檔名含 `EBStuck`、時間戳屬 10-21 的全部檔案（初盤點 40 張）；
      `EBSP` 截圖 12 張（selfPVP 呼叫點 `:765`）：**納入**——逐張開圖分類畫面類別並列表，但它們不屬於 40 筆 FAIL，不與 EBStuck 的 40 混算，表格另列；
      `Enter_battle(` 呼叫點總量 = 對 `PokeCard.py` grep 的實際輸出（初盤點 4 處＋1 處定義）；
      離線樣板比對總量 = 判為步驟②首頁的全部 EBStuck 截圖（初盤點 18 張），一張都不能少；若 Finder 在本機無法無頭執行，必須把錯誤輸出附進 Evidence、該 finding 記「無法判定」並 disposition＝defer，不得改成目視推論。
      10-21 主 log／Detail log／截圖若本機已不存在，改用 NAS `<NAS-SMB>\OldData\00 Old Game Log\Record\`（Detail 在 `Record\Detail\`），並在 Evidence 寫明來源。
    verification: >
      **判定規則（逐筆套用，不得臨時改）**：
      R1 步驟判定：統計該 FAIL 時間戳 T 之前 20 秒內（[T−20 秒, T]）、Detail log 中出現 `Not Found` 的**不同樣板種類數**（三張樣板：`1778119210457.png`／`pvp_s1_ready_wanfa.png`／`pvp_others_battle_btn.png`）；剛好 1 種才判為該樣板對應的步驟，0 種或多於 1 種一律歸「無法判定」並單獨計數、列出原始行。
      R2 截圖配對：`CapturePic` 先於主 log 的 FAIL 行寫入，故 `*EBStuck.png` 檔名時間戳落在 [T−5 秒, T]，一對一配對；一張截圖不得配給兩筆 FAIL，配不到的 FAIL 與配不到的截圖各自列出。EBStuck 檔名只有 HHMMSS，**以檔案 LastWriteTime 判定屬 10-21**，避免其他日期的同名時段檔混入。
      R3 帳號：取自 EBStuck 檔名後綴（`account1EBStuck`／`account2EBStuck`），並與主 log 同時間窗前一筆 `accountN enter` 類行交叉核對；不一致者標記並列出。
      R4 下一次結果：T 之後主 log 的下一行 `Enter_battle OK`／`Enter_battle FAIL`；「同帳號」旗標依 R3 的帳號與下一筆的帳號（同樣以其 EBStuck 後綴或前導 `accountN enter` 判定），判不出就寫「不可判定」，不得預設同帳號。
      **表格與計數**：Evidence 附一張 40 列的表（每列含上述 i～v）；`checked` 必須等於 40 且 EBStuck 截圖張數與 FAIL 筆數相等，不等就如實寫差額與原因，不得補數；`CONTRACT.rules.json` I-1-3 要求的 `enumeration`（每筆明細）一併附上；步驟①、②、③、無法判定 四種次數加總＝40，三個畫面類別（含「其他」）加總＝40，兩者的交叉表附上；「下一次進場結果」欄位必須有逐筆依據（log 行時間戳），不得整欄套用同一結論；Evidence 要明寫本表的計數規則（以主 log 為準）並說明主 log 40 與 Detail 39 的差額來源（19:35:16）。
      **開圖要求**：每個畫面類別至少在原解析度開啟 1 張核對；縮圖總覽判為「其他」或無法確定的每一張、以及 12 張 `EBSP`，都必須原解析度開啟並寫下判讀。
      **離線比對**：附 18 張（或實際首頁張數）的比對表（檔名、0.80 是否命中、最佳分數、命中座標、是否在導覽圖示位置）、所用腳本與指令輸出。
      呼叫點表逐一附 `grep -n` 輸出。
      **findings 與 disposition**：每個 finding 都有 disposition（fix/accept/defer），且 finding 至少涵蓋：(F1) 步驟②（首頁）子案例；(F2) 步驟①（牌組列表／活動頁）；(F3) 步驟①（規則確認頁）；(F4) 離線 Finder 比對結果（群組 3：樣板／threshold／隨機點落點）；(F5) `home verify=0/1` 與畫面類別的對照（只記事實，不推因果）；(F6) 10-20（9 次）→10-21（40 次）增幅「未查明」；(F7) H1 只有部分支持（有畫面完全載入仍 FAIL 的案例，列出檔名）；(F8) `:617`／`:710` 探測路徑與無截圖限制；(F9) 12 張 EBSP 的畫面類別分布；(F10) `EBFixTest.sikuli` 殘留（out-of-scope，accept）。每個 finding 附「事實／不能說」兩段。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: >
      O1 中 disposition＝fix 的 finding（預期只有 F1「步驟② FAIL、畫面在首頁」）在 `Enter_battle()` 內處理：
      步驟① 成功點到導覽圖示後，若 `pvp_s1_ready_wanfa.png` 的 `method="find"` 確認（維持原 `sec=10`）失敗，
      在函式內再點一次導覽圖示（同一個 `Pattern("1778119210457.png").similar(0.80)`、同一個 `region`、`sec=sec`）並重新確認，
      最多重點 2 次（總共最多 3 次確認）；仍失敗就照原樣走既有的 `stuck_capture_label` 截圖並回傳 False。
      其餘行為不變：已在 PVP 分頁的提早 return、`clear_ad` 清廣告、步驟①失敗不重試、步驟③（`pvp_others_battle_btn.png`，sec=14）失敗不重點導覽圖示、成功後的 `wait(10)`、所有 timeout／threshold 數值、回傳值型別。
      重點時若圖示找不到（`pic_click` 回傳假值，含 `False` 與 `None`）→ 立即走截圖並回傳 False，不再重試。
      每次重點前寫一行 log（例如 `Enter_battle: step2 re-click n`）以便日後從 log 數出重點次數與結果。
      **適用範圍聲明**：此改動套用到 `Enter_battle` 的全部 4 個呼叫點（`:617`、`:654`、`:710`、`:765`），因為修改在函式本體；不另做呼叫點區分（區分需新增參數或改呼叫點，超出最小改動）。對 `:617`／`:710`（探測路徑）的影響已在 checklist 群組 2 列說明並由 O2(h) 核對。
      **已知取捨（Evidence 必須如實揭露，不得美化）**：(1) 這是**盲重點**——不先判斷畫面是首頁還是別的畫面，步驟②失敗就再點同一個未選取外觀樣板；若畫面已不是首頁（例如已切到 PVP 分頁，圖示變選取外觀），樣板比對可能找不到而直接 False（C7 路徑），與修改前同樣結果；（2）本修法是 H1 為真時的緩解，H1 未證實；（3）修改後 Detail log 的步驟①／② `Not Found` 計數與 10-21 基準**不再可直接比較**（重點會多產生步驟①類 Found 行與 re-click log 行，且步驟② Not Found 在一次失敗的進場中最多 3 次），後續比較要改用 `Enter_battle FAIL` 次數與 `step2 re-click` 行數。
      不新增函式、不新增常數、不改 `PersonalEnterLimit`／`BackTitle`／呼叫點、不改 `common.py`。
      新增行內註解 ≤1 行，格式 `# plans/pokecard-enterbattle-fail-20261021-step2-reclick（2026-10-22）：<摘要>`。
    verification: >
      (a) **動手改碼之前**先做 known-good 快照：`known-good.ps1 -Action snapshot -Script PokeCard -Date 2026-10-21`（工具以 `0AutoLog\PokeCard_<Date>_Log.txt` 的 `complete run` 為證據，10-22 尚無 PokeCard log 會被拒絕，10-21 log 有 1 行 `complete run` 且無 Exception），附指令與輸出、快照目錄有檔；接著把 `PokeCard.py` 完整複製一份存到 `plans/.../evidence/PokeCard.before.py`（含使用者既有 WIP），動手後 `diff` 該快照與現檔，輸出必須只有 `Enter_battle`（`def Enter_battle` 到 `def Enter_personal` 之前）範圍內的 hunk，且 hunk 內容只有上述重點與 log／註解；工作區其餘既有 WIP hunk 與快照逐位元組相同（附 diff 輸出與 hunk 行號範圍）。**動手前還要再比一次「現檔 vs 起草時 O1 引用的行號」**，若工作區因使用者 WIP 行號已變，以現檔實測行號更新呼叫點表；
      (b) 用 `sikulix.jar` 內 Jython（`java -cp <sikulix.jar> org.python.util.jython <腳本>`）`compile()` 整份 `PokeCard.py` 無例外（附指令與輸出）；
      (c) 用 Jython 撰寫一次性 harness（放 scratchpad，不放正式資料夾），stub `common`（`pic_click`、`write_log`、`CapturePic`）、`region.exists`、`wait`、`time`、**`Pattern`**（可鏈 `.similar()`／`.targetOffset()`，且可比較／記錄以便斷言），以 `exec` 執行從現檔抽出的 `Enter_battle` 原始碼。stub 的 `pic_click` 要記錄**每次呼叫的完整引數與順序**。每個案例除回傳值外，一律斷言：圖示點擊的引數（同一個 Pattern 物件值、同一個 `region`、`sec` 等於傳入值）、呼叫順序、步驟② `sec=10`／步驟③ `sec=14` 且皆為 `method="find"`、`wait(10)` 次數、`CapturePic` 次數與標籤格式、log 行數。至少涵蓋並全部通過：
          C1 已在 PVP 分頁（`exists` 為真）→ True、導覽圖示點擊 0 次；
          C2 步驟①成功、步驟②第一次成功、步驟③成功 → True、圖示點擊 1 次、`wait(10)` 1 次（與修改前相同）；
          C3 步驟②第 1 次失敗、重點後成功、步驟③成功 → True、圖示點擊 2 次、重點 log 1 行；
          C3b 步驟②連續 2 次失敗（2 次重點）、第 3 次成功 → True、圖示點擊 3 次、重點 log 2 行；
          C4 步驟②失敗 3 次（含 2 次重點）→ False、圖示點擊 3 次、重點 log 2 行、`CapturePic` 1 次（stuck_capture_label 有給時）；
          C5 步驟①失敗（圖示找不到）→ False、圖示點擊 0 次成功、無重試、`CapturePic` 1 次；
          C6 步驟②成功、步驟③失敗 → False、不重點導覽圖示、`CapturePic` 1 次；
          C6b 步驟②第 1 次失敗、重點後步驟②成功但步驟③失敗 → False、圖示點擊 2 次、`CapturePic` 1 次；
          C7 步驟②失敗後重點時圖示找不到：分別餵 `False` 與 `None` 兩種回傳 → 皆立即 False、不再重試、`CapturePic` 1 次；
          C8 `stuck_capture_label=None` 時不呼叫 `CapturePic`（與修改前相同）；
          C9 `sec` 為非零（15）時，重點的 `pic_click` 引數 `sec=15`；`sec=0` 時為 `sec=0`；
          C10 `clear_ad=True` 時廣告點擊只在步驟①之前發生一次、重點過程不再重複；
          並把同一個 harness 餵給 `PokeCard.before.py` 抽出的 `Enter_battle`，C1、C2、C5、C6、C8 以及 C9／C10 中不涉及重點的部分，輸出必須與修改後逐項相同（證明未改變的路徑確實未變），附兩邊輸出對照；
      (d) 新增註解實測 ≤1 行：`grep -n "plans/pokecard-enterbattle-fail-20261021-step2-reclick"` 的輸出，且前後相鄰行不是同一連續註解區塊（附 `-B1 -A1` 輸出）；
      (e) `Enter_battle(` 的 4 個呼叫點行內容（扣除因插入造成的行號位移）與快照相同；
      (f) `grep -n "#TMP\|#DBG" PokeCard.py` 無輸出；
      (g) 專案文件已更新且措辭誠實：`pokecard/agent/PROJECT.md`「Contract 修復索引」新增一列（commit 欄寫「未 commit（game-automation repo 待使用者裁示）」）、`pokecard/items/todo-enterbattle-fail-step-classification-20261017.md` 追加 10-22 一節（事實／不能說／待裁示）、`pokecard/STATE.md` 對應列、`pokecard/runtime/PROCESS_LOG.md` 追加；全部不得出現「已修復」「已解決」等定性字樣，並明寫「步驟① 22 次未處理」「有效性待後續真實排程 log」「盲重點取捨」「Detail Not Found 計數與 10-21 基準不可直接比較」；
      (h) 最壞延遲與逾時常數核對（群組 2、9、10）：Evidence 逐呼叫點算出「修改前最壞／修改後最壞」秒數——步驟②由 1×10 s 變 3×10 s、另外最多 2 次重點的 `pic_click`（找不到時最壞等 `sec` 秒，`:654` 為 15 秒、其餘 0 秒）；`:654` 路徑最壞增量以 50 s 為安全上界（因重點找不到會立即 False，實際最壞約 10 s＋15 s＝25 s），其他呼叫點最壞增量 ≤ 20 s；列出它與 `ENTER_TIMEOUT`（600 s）、`SECONDARY_TIMEOUT`（840 s）、`BACKTITLE_TIMEOUT`（900 s）的比值，並寫明「單次增量遠小於各逾時門檻，且 `Enter_battle` 被呼叫的位置不在 `BackTitle` 內部」，附 `grep -n "Enter_battle("` 與逾時判定處的行號證據；
      (i) 文件宣告核對：Evidence 末尾逐條列「已揭露的取捨 (1)(2)(3)」各自出現在哪個專案文件的哪一行（附 `grep -n`）；
      (j) O2(a)–(i) 全部通過後，立即把當下的 `PokeCard.py` 另存為 `evidence/PokeCard.after-o2.py` 並記錄其 sha256（附指令與輸出），作為 O3 單跑後比對的基準（`PokeCard.before.py` 是動手前版本，不可當此基準）。
  - id: O3
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: >
      依 `sop-default-fix-flow.md` 步驟 0、4～7 做 live 單跑，目標是**觀察到一次**修改後的 `Enter_battle()` 在真實遊戲上成功（回傳 True、畫面在 PVP 分頁）——這只證明單次實跑沒有回歸，**不代表修法有效**，文件與 Evidence 一律寫「單次實跑觀察到成功」，不寫「已驗證」「已修復」。
      **前置（開跑前重查，結果附 Evidence）**：(1) 確認 O2(a) 動手前建立的 known-good 快照與 `evidence/PokeCard.before.py` 存在（**不在此時才快照**，否則快照已含 O2 改動）；(2) `Test-Path RemoteRun_lock.txt`＝False；(3) 本機無 PokeCard 行程，且列出所有 java／Jython 行程並逐一判定與 PokeCard 單跑無衝突（起草時有他人 session 的 `match.py cand-tight.png` 兩個與 SikuliX IDE；若其中有會搶滑鼠／螢幕或持有鎖者，等它結束或依 SOP 停止，不得終止他人行程）；(4) `PokeCard.py` 工作區 `compile()` OK（沿用 O2(b)）；(5) 單跑前畫面須在首頁（toggle 的 `BackTitle()` 之後即是），因 `Enter_battle` 開頭若 `pvp_s1_ready_wanfa.png` 已存在會直接 True，屬平凡成功，Evidence 要附進入 `Enter_battle` 前的畫面狀態（log 或截圖）證明不是平凡成功。
      **執行**：以檔尾 toggle（`#TMP` 標記）呼叫修改後的 `Enter_battle()`，並在 toggle 區塊於其回傳 True 之後加一行 `common.CapturePic(...) #TMP` 截 PVP 分頁成功當下的畫面（成功截圖來源）；單跑結束後移除全部 toggle、`ExitAPP` 收遊戲、鎖釋放。
      若單跑期間剛好出現步驟② FAIL，記錄重點的實際結果（log＋截圖）；若沒出現，明確記「未觸發，無法判定重點路徑的實效」，**不得**把 C3 的 stub 結果當成真實遊戲證據，也不得宣稱重點路徑有效。
      **失敗處理規則**：(A) 單跑失敗且**可歸因於本次修改**（例如重點造成誤點、`step2 re-click` 行後出現非預期畫面、Enter_battle 比修改前更常失敗）→ O3 記 RED，依 O3 失敗處理還原：以 `evidence/PokeCard.before.py` 為準，只把 `Enter_battle` 範圍（`def Enter_battle` 到 `def Enter_personal` 之前）還原成修改前內容，不動使用者 WIP，還原後附 diff 證明其餘位元組不變；known-good 快照僅作整體備援，並註明工具的 `restore` 會還原整個 `PokeCard.sikuli` 與 `libs`、會覆蓋使用者 WIP，非必要不用；並回報使用者；**任何為了讓 O3 變綠而改程式碼的迭代，都要先走 `contract-amend:`**，不得在 Contract 內默默重改。(B) 失敗**不可歸因於本次修改**（遊戲維護、遠端機斷線、每日次數用完、他人行程搶資源）→ 同一 Contract 內可重跑，最多 3 次實跑，每次的失敗原因與歸因依據都寫進 Evidence，3 次仍無法取得成功事件就 O3 記 RED（客觀上做不到），不放寬、不改寫成別的驗證。(C) 若觸發 `RebootRemote` 等未授權副作用，依 SOP 停止並如實回報，O3 記 RED。
    verification: >
      Evidence 附：快照指令與輸出；單跑前 `Test-Path RemoteRun_lock.txt`＝False 的輸出、java／Jython 行程清單與逐一判定；單跑期間主 log／Detail log 中 `Enter_battle` 相關行（含 `[pic_click][find] Found: pvp_s1_ready_wanfa.png`、`pvp_others_battle_btn.png`）的時間戳與原文；至少 1 張在 PVP 分頁成功當下的截圖（toggle 內 `CapturePic` 產生，原解析度開啟核對，內容符合 PVP 分頁畫面）；
      單跑後：`grep -n "#TMP\|#DBG" PokeCard.py` 無輸出、檔尾 toggle 移除後，`PokeCard.py` 與 `evidence/PokeCard.after-o2.py`（O2(j) 保存）逐位元組相同（diff 為空）；若 O2 與 O3 之間 `PokeCard.py` 被他人（使用者 WIP）改動，則只比對 `Enter_battle` 範圍與檔尾 toggle 區塊須與 after-o2 一致，其餘不同的 hunk 全部列出並記為「非本 Contract 的 WIP」，不計入 O3 RED／GREEN 判定。另外 `RemoteRun_lock.txt` 不存在、log 有 `ExitAPP_Start` 且無 Fail 仍須成立；
      「重點路徑是否真實觸發」欄位如實填「觸發／未觸發」，並附判定依據（log 中有無 `step2 re-click` 行）；若有重跑，每一次的歸因（A／B）與依據逐次列出。

scope 外（不構成 outcome，只作為界線聲明）：步驟① 22 次的修法、`home verify=0` 成因、10-20→10-21 增幅成因、`PokeCard.py` 的 commit／push、真實排程上的有效性判定。這些在 O1 以 finding＋disposition 記錄，並寫進專案文件的 `待裁示`／後續觀察條件。

completion: all outcomes GREEN
