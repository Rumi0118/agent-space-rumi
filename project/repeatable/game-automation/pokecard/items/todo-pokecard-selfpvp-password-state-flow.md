# pokecard-selfpvp-password-state-flow（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/pokecard-selfpvp-password-state-flow`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/pokecard-selfpvp-password-state-flow/`（21 個文字檔）。
- 個資已換成佔位符。

---

# pokecard-selfpvp-password-state-flow

## Background（僅供閱讀脈絡，非 Contract 區塊，不受 doctrine #7 凍結）

使用者 2026-10-22：`/project-run 找一個有把握的問題修正；如果是點擊流程最好是可以修改成 STATE FLOW`。

**選題依據**：逐一檢視 PokeCard／Nikke 待辦 item，多數成因未知、已是 STATE FLOW、或需 live 探測才能動手。`Self_pvp_password`（`PokeCard.py:750–766`）是同時符合「純點擊流程」「有直接歷史失敗證據」「改動可離線驗證」的目標：它是 outer FLOW 一個 step（`Enter_self_pvp_password`，`:798–801`）裡的 4 次連續點擊＋盲打字＋無條件 `wait`，沒有自己的 `check`。

**起草前盤點（唯讀、抽樣，不算 Evidence；QA 第 1 輪後以 NAS Detail log 09-30～10-20 共 21 天重算）**：
`Self_pvp_password setup` 之後 120 秒內，host／guest／ok_btn 結果與是否出現 `setup check`（共 142 次嘗試）：

| host | guest | ok_btn | 有 `setup check` | 次數 | 含義 |
|---|---|---|---|---|---|
| Found | Found | Found | 有 | 115 | 正常成功 |
| Failed | Failed | Failed | 無 | 14 | 對話框 20 秒窗內從未出現（兩個偵測圖都沒看到） |
| **Failed** | **Found（約 +14～15 秒）** | Found | **有** | **4** | **對話框晚到（約 +11～12 秒）仍成功**——host 單獨 10 秒就放棄會把這 4 筆成功變失敗 |
| Found | Failed | Failed | 無 | 4 | 對話框出現但 guest 找不到 |
| Found | Found | Found | 無 | 5 | 三個都找到但 marker 沒出現（與「對話框沒開」無關） |

另有 1 筆 host Found 在 +9 秒（10-18）。**因此「host Failed」≠「對話框沒出現」**：QA 抽查的 10-07 18:56:13、10-03 16:16:42 同屬第 3 列。本 Contract 的設計據此重寫：對話框偵測沿用現行**同樣的 20 秒窗**（host 10 秒＋guest 10 秒，`sec` 數值一個都不改），只在**兩個都沒看到**時才提早結束。

**判斷歸屬（步驟 0.5）**：PokeCard 是 `project/repeatable/game-automation/pokecard/`（既有）；本次是該專案內有終點的工作，走 `plans/<name>/`，專案文件更新寫回 pokecard 目錄，不另建專案目錄。

**誠實界線（Evidence 與專案文件必須沿用）**：
1. 對話框為何有時不出現（點擊被吃掉／載入延遲／別的畫面）**成因未知**；本修法**不宣稱**降低出現率，只做兩件可離線驗證的事：(a) 把「設定密碼→填入→確認」拆成有 `check` 的 state，使對話框已開時不再重點設定按鈕；(b) 對話框 20 秒窗內兩個偵測圖都沒看到時**提早結束**，不再盲打 `zxcvbnml`、不再空等 `ok_btn` 10 秒與 `wait(7)`。失敗路徑最壞耗時算式由 47 秒降為 23 秒（皆不含失敗截圖耗時；實測 `setup`→outer `fail` 約 49 秒，10-07 `run`→`fail` 約 54 秒），**屬算式，非實測**。
2. 上表第 4、5 列（guest 找不到、三圖都 Found 但 marker 缺）**不是本修法能改善的**，只在 O1 記成 finding 並 defer；不編成因（`wait(7)` 是否太短只能當待觀察）。
3. 快速 `set_btn` Not Found 迴圈（10-03 367、10-05 21、10-13 53 筆）是另一個未解釋的症狀，不處理。
4. **不 live**（偏離 AGENT 規則 10，見下「規則 10 偏離聲明」）。**不得**出現「已修復／已驗證有效」字樣，只准寫「離線 harness 行為符合預期／未實跑」。

**規則 10 偏離聲明**：AGENT 規則 10 預設用 toggle 單跑蒐集實跑證據。本次不做，理由有二：(1) 修改只影響「對話框不出現」這條失敗路徑，live 單跑最多驗證成功路徑沒有回歸，**無法人為造出失敗路徑**，故單跑不能證明修法有效；(2) 使用者本 session 的既有指示是未經其許可不 live、不 commit 遊戲 repo（Evidence 須引用該指示的對話原話或 `pokecard/USER-PROMPT.md` 行號，不得只轉述；找不到原話則此項不得作為偏離理由，改寫成待裁示）。O2(k) 仍要求把當下的鎖檔與 java 行程狀態（AGENT P1／P2）記進 Evidence，證明「能不能單跑」是有查過；偏離寫進 O3 的待裁示，由使用者決定是否追加一次單跑（會是新 Contract 或 `contract-amend:`）。

**起草前盤點（續）**：
- `Self_pvp_password` 唯一呼叫點 `:800`（recover＝`BackTitle(acc)`）；`PersonalEnterSelfPVP` 呼叫點 `:1086`。`handle_battle_self_ready`（`:1123–1152`）另用 `pvp_password_ready_marker.png`，**不在範圍**。
- `common.detect_stage` 反向掃描、`step.get("check", step["action"])`；`common.run_flow(FLOW, recover)`：`idx==-1` 時先 `recover()`（寫 `unknown stage`）再重掃，仍 -1 則從步驟 0 全跑；任一 `action()` 為假（含 `None`）即 `return False`；**最後一步成功後不再重驗**。
- `pic_click(method="find")`：Found 寫 `[pic_click][find] Found:`、Not Found 寫 `[pic_click][find] Not Found:`（detail），**不點擊**；`method="wait"` 會點且逾時寫 `Failed:` 並截圖。
- 部署中 `PokeCard.py` sha256 `1b0b3c97cff364dde175ccd13b12b68d4d2bcfda5bda3b18fa683c69845a0369`＝前一份 Contract 的 `evidence/PokeCard.after-o2.py`；工作區相對遊戲 repo HEAD（`7e97299`）未 commit，且含前一份 Contract 的 O2 改動。
- 工作區 `workflow-backup` 有他人 WIP（`git status --short` 已有 gf2／nikke／game-scheduler 等 M／A 項目），所以 O3 的 git 核對用「起草前快照的集合差」，不用「整個 status 為空」。快照存於 `evidence/git-status.before.txt`（O2(a) 時建立）。
- `Skill("game-sikulix-index")` 已於本 session 載入（game-shared-change-guard §0）；AGENT P1／P2／P3 在 O2(k) 記錄。

## Contract        ← 執行前寫定，之後不得修改

objective: 對 `PokeCard.py` 的 `Self_pvp_password()`（設定密碼流程）做兩步走——先窮盡 audit 歷史 log 中該流程每次嘗試的實際結果（驗證「對話框 20 秒窗內兩個偵測圖都沒看到＝失敗」這個提早結束條件不會與歷史成功衝突），再把它改成帶被動 `check` 的巢狀 STATE FLOW（`common.run_flow`）：對話框已開時不重點設定按鈕、設定按鈕點了而 20 秒窗內兩個偵測圖都沒看到時提早結束；填入與確認的點擊序列、`sec`／`delay`／`wait`／threshold、回傳契約（True＝`pvp_password_ready_marker.png` 可見）與 log 標記一律不變；全程離線驗證，不 live、不 commit 遊戲 repo，不宣稱有效。

inherits: `project/repeatable/game-automation/pokecard/agent/AGENT.md`（規則 2 禁止 `git add -A`、規則 6 遊戲 repo commit／push 前先問、規則 8 宣稱修好需獨立驗證、規則 9／9a 註解 ≤1 行＋PROJECT.md 修復索引、規則 10 預設修法流程〔偏離見 Background〕）、`project/repeatable/game-automation/sikulix-maintain-method/agent/PROJECT.md`（方法論 1 註解紀律）、`commands/sikulix-maintain-checklist.md`（11 組）、`commands/game-shared-change-guard.md`（§0、§C）、`CONTRACT.md`（root 級）。

### Checklist 11 組適用性（O2 動手前逐組核對，結果寫進 Evidence）

| 群組 | 適用？ | 本 Contract 的處置 |
|---|---|---|
| 1 註解紀律（≤1 行＋PROJECT.md 修復索引） | 適用 | O2(d) 實測註解 ≤1 行；O3 新增 `pokecard/agent/PROJECT.md`「Contract 修復索引」一列 |
| 2 `detect_stage()` check-fallback 使步驟被呼叫兩次 | 適用 | inner FLOW 兩個 step **都必須有被動 `check`**，否則 `action` 會被當探測呼叫、點到設定按鈕；O2(c) S9 以「探測階段 click 次數＝0」斷言。outer FLOW 的 `Enter_self_pvp_password` 本身已有 `check`，不動 |
| 3 精準度優先於延長 timeout | 適用 | 不改任何 `sec`／`delay`／threshold／`wait`；樣板不重擷取；快速 `set_btn` NF 屬樣板／畫面問題，範圍外 |
| 4 預期畫面用 `method="find"`、保留 `region=` | 適用 | 對話框是否出現用 `method="find"`（不點）；所有 `pic_click` 保留 `region=region` |
| 5 同時症狀分開、不編因果 | 適用 | O1 的 F1～F8 分開記；每筆附「不能說」 |
| 6 動手前快照／WIP 隔離 | 適用 | O2(a) 動手前存 `PokeCard.before.py`＋sha256＋`git status` 快照；diff 限定 `Self_pvp_password` 範圍 |
| 7 使用者範例查真實出處 | 不適用 | — |
| 8 簡化寫法 ≠ 減少 FLOW state | 適用 | 本修法**增加** inner state（0→2）；outer FLOW 5 個 state 不動，O2(c) S10 斷言 |
| 9 成功後單次確認閘有界重試 | 不適用（不新增重試） | — |
| 10 跨帳號長呼叫佔用單執行緒主迴圈 | 適用（觀察項，方向為改善） | 失敗路徑最壞算式 47→23 秒；host 在 state 0 即可見的成功路徑不變；晚到成功路徑（R4b）最壞可能 +10 秒（取捨 (1)、S4b-2）；O2(h) 明寫「縮短也使 outer recover 在同時間內可能發生更多次」 |
| 11 `find` 誤套進多 click 情境 | 適用 | state 0 的 `find` 不點；host／guest／ok 仍用原本 `method="wait"` 會點的呼叫，不得換成 `find` |

targets:
  - plans/pokecard-selfpvp-password-state-flow/**
  - project/repeatable/game-automation/pokecard/**

> 註 1：遊戲原始碼 `<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\PokeCard.sikuli\PokeCard.py` 位於另一個 git repo（`game-automation`），不受本 repo I-1 hook 保護，僅文字聲明、不列入 `targets`（比照前一份 Contract 先例）。**本 Contract 不 commit 該 repo**；是否 commit 由使用者裁示（AGENT 規則 6），且其工作區同時含前一份 Contract 的 O2 改動。
> 註 2（I-1）：commit 順序承諾：(1) 先以**只含本檔案、不含 `## Evidence`** 的 commit 凍結 Contract；(2) 之後才 commit `evidence/**` 與 pokecard 專案文件；(3) 凍結後若要改範圍或 targets，用 `contract-amend:` 前綴。共享 index 規則：commit 前先 `git diff --cached --stat` 檢查，一律用 pathspec（`git commit -- <paths>`），不 push、不 `git add -A`。
> 註 3（寫入邊界）：本次**不寫** `TODO.md`、`llm-wiki/`、`sikulix-maintain-method/agent/PROJECT.md`；若必須寫，先 `contract-amend:` 補進 `targets`。
> 註 4：不得修改 `libs/common.py`。

outcomes:
  - id: O1
    kind: audit
    statement: >
      對 2026-09-30 至 2026-10-22 全部 PokeCard Detail log（本機有的用本機，其餘用 NAS `<NAS-SMB>\OldData\00 Old Game Log\Record\Detail\`；Evidence 逐日寫明來源，已知 10-21、10-22 僅本機有、NAS 只到 10-20）窮盡枚舉 `Self_pvp_password` 的每一次嘗試。10-22 是進行中的 log，**取檔當下記錄該檔最後一行時間戳作為截止點**，之後的行不算。
      一次嘗試＝一行 `Self_pvp_password setup`（設定按鈕點擊成功後寫入）；另窮盡列出**沒走到 `setup` 行**的進入（`run Enter_self_pvp_password` 之後直接 `fail`、或 `set_btn` Not Found）。
      每筆須含：(i) 日期與 HH:MM:SS；(ii) 帳號（可判定才寫，否則「不可判定」）；(iii) `pvp_password_input_host.png`／`input_guest.png`／`ok_btn.png` 各自結果（Found〔含相對 `setup` 的秒數〕／Failed／無紀錄）；(iv) 同一次嘗試之後是否出現 `Self_pvp_password setup check`；(v) `setup` 行到 `setup check` 行，或到下一個 outer `fail`／BackTitle 行的秒數。
      並窮盡回答下列判定題（規則先寫死，見 verification）：
      Q1a 是否存在「**host 與 guest 皆 Failed**、但同一次嘗試仍出現 `setup check`」的案例（＝O2 的提早結束條件會與歷史成功衝突）；
      Q1b 「對話框首次可見時間上界」＝min(host Found 時間戳, guest Found 時間戳) − 3 秒（`pic_click` 的 `delay=3`）− `setup` 時間戳（注意：現行碼窗口只有 20 秒，故此值構造上不會超過約 20，它量的是「餘裕」而不是「是否超出」）；給出 Q1b 的最大值與分佈（最小／最大／各 5 秒區間筆數），以及 Q1b ≥ 17 秒（餘裕不足 3 秒）的**全部**案例清單（不論成功與否，逐筆標註成功／未成功）；
      Q2 「host Found、guest Failed」或「host／guest Found、ok_btn Failed」的案例數與每筆；
      Q3 `setup` 行 N 次、`setup check` M 次，N−M 的每一筆各歸入類別（見 R4），不得留「未分類」；
      Q4 `Self_pvp_password`／`PersonalEnterSelfPVP` 呼叫點、6 個樣板檔的存在與 mtime。
    scope: >
      日期範圍＝2026-09-30 至 2026-10-22，**共 23 天**，一天都不能少；缺 log 的天要寫出並說明（NAS、本機皆無），不得補數。
      嘗試總量以主流程 log 的 `Self_pvp_password setup` 行實際行數為準（起草盤點 09-30～10-20 為 142 次，Evidence 以重算為準，不等就寫差額與原因）。
      樣板檔：`pvp_password_set_btn.png`、`pvp_password_input_host.png`、`pvp_password_input_guest.png`、`pvp_password_ok_btn.png`、`pvp_password_ready_marker.png`、`pvp_private_room_header.png` 共 6 個。
      host Failed 的失敗截圖（Detail 目錄 `*pvp_password_input_host*.png`）：起草時於 Detail 目錄找不到，O1 要重查本機與 NAS 並如實寫「存在 N 張／不存在」；存在者從 18 筆 host Failed 中取頭／中／尾各 1 張原解析度開圖寫判讀，不存在者**不得以推論代替畫面證據**，並在 F1 的「不能說」寫明沒有畫面證據。
    verification: >
      **判定規則（逐筆套用，不得臨時改）**：
      R1 嘗試邊界與方向：Detail log 為新→舊排列，分析前先反轉成時間序。以 `Self_pvp_password setup` 行為錨；**時間上在該行之後**、≤ 120 秒、且在下一個 `setup` 行之前的 `pvp_password_input_host`／`input_guest`／`ok_btn` 行，才屬於該次嘗試。注意 `Found` 行的時間戳是點擊後再 +3 秒 `delay` 才寫入，`Failed` 行約為前一步結束時間；不得把 Found 時間戳直接當對話框出現時間（Q1b 已扣 3 秒）。另以 `run Enter_self_pvp_password` 行交叉核對，涵蓋沒走到 `setup` 的進入。
      R2 結果判讀：`[pic_click][wait] Found:` ＝ Found；`[pic_click][wait][HH:MM:SS] Failed:` ＝ Failed；視窗內無該樣板任何行 ＝ 無紀錄（現行碼三者一律執行，故「無紀錄」本身是異常，須單列）。
      R3 成功判定：嘗試後 120 秒內、下一個 `setup` 行之前，出現 `Self_pvp_password setup check`。
      R4 Q3 分類（固定順序）：(a) host 與 guest 皆 Failed → 「對話框 20 秒窗內未出現」；(b) host Failed、guest Found → 「晚到」；(c) host Found、guest Failed → 「guest 找不到」；(d) host、guest 皆 Found、ok_btn Failed → 「ok 找不到」；(e) host、guest、ok 皆 Found 但無 `setup check` → 「三圖皆 Found 但 marker 缺」；(f) 其他 → 逐筆附前後 10 行原文。
      R4 套用到**全部 N 筆**（不只 N−M），每筆同時標「成功／未成功」；R4b 註明「含成功與未成功」，F2「晚到但成功」只計 R4b 且成功者。
      Evidence 附完整表（每次嘗試一列，欄位 i～v，另加 vi「前一次嘗試的 R4 類別」，僅作描述性資料，不得據此編因果），`checked` 必須等於 `setup` 行總數；附 `CONTRACT.rules.json` I-1-3 要求的 `enumeration`；附所用腳本與指令輸出。
      **決策條件（先寫死）**：
      D1 若 Q1a ≥ 1 **或** 「Q1b ≥ 17 秒」的嘗試 ≥ 1（不論成功與否）→ O2 的 state 0「雙圖 20 秒窗提早結束」條件被歷史推翻或餘裕不足，**不得進 O2 改碼**：停下，把證據寫進 Evidence，改走 `contract-amend:` 重新設計（可能放棄提早結束，只保留 state 化）並重新送 QA。**D1 成立時 O2、O3 不執行，本 Contract 不得宣稱 GREEN（CONTRACT 規則 2：任一 outcome 缺 evidence 不得宣稱完成）；不得以 N/A 或略過取代，須先 `contract-amend:` 改寫並重送 QA。**
      D2 「Q1a＝0 **且** Q1b 最大值 < 17 秒（全部有 Found 的嘗試，含成功與失敗）」才算成立 → O2 採 Background 的設計。D1 與 D2 互補（D2 成立＝D1 不成立），執行者不得另行判斷；兩者皆不成立的情形不存在，若 Evidence 出現此情形視為判定規則錯誤，停下並走 `contract-amend:`。
      D3 此決策與依據寫在 Evidence 開頭，O2 開工前先確認。
      **findings 與 disposition**：每個 finding 都有 disposition（fix／accept／defer），至少涵蓋：F1 對話框 20 秒窗內未出現（R4a；disposition 預期 fix）；F2 晚到但成功（R4b；accept，作為 D1 的反證檢查）；F3 guest 找不到（R4c；defer）；F4 ok 找不到（R4d；defer）；F5 **三圖皆 Found 但 marker 缺（R4e；defer，與對話框無關，Background 與專案文件的「不能說」都要寫明 O2 不改善這一類）**；F6 `set_btn` 快速 Not Found 迴圈（defer，只記次數與日期）；F7 缺 log 的天（若有）；F8 失敗路徑耗時分佈（`setup`→`fail` 秒數，fix 對應 O2(h)）。disposition＝fix 的只能是 F1／F8；其餘不得被 O2 默默吸收。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: >
      在 O1 決策條件＝D2 時，把 `Self_pvp_password(acc)` 改成「inner FLOW＋函式尾端最終確認」，inner FLOW 用 `common.run_flow(PW_FLOW, lambda: None)`（recover 為零成本 no-op；idx＝-1 時會多寫一行 `unknown stage` 並重掃，無副作用）：
      · state 0 `pwd_dialog_open`：`check`＝`region.exists("pvp_password_input_host.png", 0) or region.exists("pvp_password_input_guest.png", 0)`（被動、不點）；`action`＝（保留現行 `region.exists("pvp_private_room_header.png",0)` 前置）→ `common.pic_click("pvp_password_set_btn.png", region=region, delay=3)`（參數逐字同現行）→ `common.write_log('Self_pvp_password setup')` → `common.pic_click("pvp_password_input_host.png", method="find", sec=10, region=region)`；若為假再 `common.pic_click("pvp_password_input_guest.png", method="find", sec=10, region=region)`；兩個都為假回 `False`，否則回 `True`。**`sec` 合計仍為 10＋10＝20 秒，與現行 host wait＋guest wait 的總窗相同**，不縮短等待。
      · state 1 `pwd_fill_and_ok`：`check`＝`region.exists("pvp_password_ready_marker.png", 0)`；`action`＝**現行 `if` 內該段的逐字複本**（`pic_click` host `method="wait" sec=10 delay=3`、guest、`common.slow_type("zxcvbnml")`、`wait(3)`、ok `method="wait" sec=10 delay=3`、`wait(7)`），**不因 host／guest／ok 失敗而提早 return**（歷史上有 4 筆 host Failed 後仍成功），結尾**一律 `return True`**。
      函式 `run_flow` 的回傳值**不單獨決定結果**：`common.run_flow(...)` 後一律由尾端確認決定——`if region.exists("pvp_password_ready_marker.png",0): common.write_log('Self_pvp_password setup check'); return True`，否則 `return False`。回傳契約與兩個 log 標記字串不變。
      原本外層 `if not ready_marker` 由 inner `detect_stage` 取代（marker 已可見＝idx 1＝不執行任何 action、直接走到尾端確認）。
      不新增常數、不改 outer FLOW（`PersonalEnterSelfPVP` 的 5 個 state、`name`、`check`、`action`、recover）、不改 `common.py`、不改 `handle_battle_self_ready`、不改任何 `sec`／`delay`／`wait`／threshold／樣板。
      新增行內註解 ≤1 行，格式 `# plans/pokecard-selfpvp-password-state-flow（2026-10-22）：<摘要>`。
      **已知取捨（Evidence 與專案文件必須如實揭露）**：
      (1) 成功路徑 log 差異：原本對 host 是 `wait`（找到才點，log 為 `[pic_click][wait] Found`），新碼 state 0 先 `find` host 一次（不點）、state 1 再 `wait` 點 host 一次；成功路徑（host 在 state 0 就被看到）點擊序列與現行逐項相同，但 host 會多一次比對；**晚到路徑（R4b：host 單獨 10 秒內沒看到、guest 才看到，歷史 4 筆）新舊點擊序列不同**——現行碼 host 已 Failed、不會點 host，新碼 state 1 會對 host 做 `wait`（若 host 之後出現則多點一次 host；若 host 圖從不匹配則在 state 1 多空等 10 秒，總耗時約 +10 秒）；Detail log 會多 `[pic_click][find] Found/Not Found: pvp_password_input_host.png` 與 `check pwd_*`、`current stage = pwd_*`、`unknown stage` 行，與 18 次基準的 log 字串不同（見 O3(2) 的新舊字串對照）。
      (2) 「對話框已開（host 或 guest 可見）」時，新碼直接進 state 1；若此時欄位**已有輸入**（例如上一輪部分輸入後中斷），會再對該欄位打一次 `zxcvbnml`。**以下屬低信心假設，非已證實：**現行碼在 header 被對話框遮住時 `exists(header)` 為假、略過填入而回 False（歷史 log 沒有這個證據；10-07 18:55:24 guest 找不到後，下一輪 18:56:13 的 set_btn 仍被找到，反而顯示當時對話框狀態不明）。離線無法驗證欄位內容，寫入待觀察。
      (3) 失敗路徑縮短使 outer recover（BackTitle→重進）在同時間內可能發生更多次，對 `BACKTITLE_TIMEOUT`／`SECONDARY_TIMEOUT` 的影響只做算式分析，不做實測。
      (4) state 0 的 `check` 以 host／guest 被動可見判定「對話框已開」，**未證明這兩張圖不會在點 set_btn 之前的房間頁誤中**（這兩張圖在 `PokeCard.py` 只用於此函式 `:756–757`，歷史 log 沒有「點 set_btn 前」的比對資料可排除，離線 harness 也無法證明）；若誤中，新碼會略過 set_btn、直接進 state 1 亂點並盲打字。列入被動觀察與待裁示。
    verification: >
      (a) **動手改碼之前**：存 `evidence/PokeCard.before.py` 並記 `sha256sum`（必須等於 `1b0b3c97…0369`，不等就停下查是誰改了）、存 `evidence/git-status.before.txt`（`git status --short` 全文）、確認 O1 決策條件＝D2；附指令與輸出；
      (b) 用 `<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\sikulix.jar` 內 Jython（`java -cp <該 jar> org.python.util.jython <腳本>`；若該 jar 無 `org.python.util.jython` 則改用 `SKL\sikulix.jar` 或其他可編譯 Jython 2.7 的方式並附理由；Evidence 須記錄所用 jar 的 Jython 版本，並說明與遊戲實際執行的 jar 是否一致，不一致則寫明此為語法層級檢查）`compile()` 整份 `PokeCard.py` 無例外（附指令與輸出）；
      (c) harness（scratchpad，不放正式資料夾）：用 `exec` 載入 `libs/common.py` 的**真實** `detect_stage`／`run_flow`／`slow_type`；`pic_click` 以 `exec` 載入真實實作，並 stub 其底層（`exists`／`wait`／`click`／`Pattern`／`CapturePic`／`sleep`、`Region`），以「畫面狀態表＋虛擬時鐘」驅動，記錄所有 click／wait／type 序列與累計虛擬秒數；若真實 `pic_click` 在無 SikuliX 環境下確實無法載入，Evidence 必須附錯誤輸出並明寫「S4 的秒數僅為算式核對，非獨立驗證」。分別對 `PokeCard.before.py` 與修改後的 `Self_pvp_password` 執行。情境至少：
          S1 marker 已可見 → True，click／type 0 次（兩版相同）；
          S2 header 可見、set_btn 成功、host／guest／ok 皆成功、marker 出現 → True，點擊序列＝set_btn,host,guest,ok、type 8 字、`wait(3)`、`wait(7)` 各 1 次，**兩版逐項相同**（host 多一次不點的 find 另列）；
          S3a 對話框已開（host 可見、header 不可見）→ 新版不點 set_btn、直接 state 1、True；舊版為 False（已知行為差異，取捨 (2) 揭露原因）；
          S3b header 與 host 同時可見 → 新版 state 0 `check` 為真、不點 set_btn；舊版會再點 set_btn（已知行為差異，同取捨 (2)）；
          S4 set_btn 成功但 host 與 guest 皆不出現 → 新版 False，序列為 set_btn 後即結束，`type` 0 次、host／guest／ok 的**點擊** 0 次，虛擬秒數＝3＋10＋10＝23；舊版 type 8 字、ok wait 10、wait(7)，虛擬秒數＝47（附兩版對照）；
          S4b-1 set_btn 成功；虛擬時鐘寫死（**「+12 秒」＝自 `write_log('setup')` 時點起算，即 set_btn 點擊後第 3 秒；S4 的 23 秒則自 set_btn 點擊起算，兩者起點不同，Evidence 須並列說明**）：host 圖與 guest 圖皆在 setup 後 +12 秒起**持續可見** → 新版 state 0 以 guest find 通過、state 1 host 被點；列出新舊點擊序列與虛擬秒數對照（舊版 host Failed 不點 host），不可只寫「仍成功」；
          S4b-2 set_btn 成功；虛擬時鐘寫死（「+12 秒」起點同 S4b-1，自 `setup` 行時點起算）：只有 guest 圖在 setup 後 +12 秒起持續可見、host 圖**永不匹配** → 新版 state 1 多空等 host 10 秒；列出新舊點擊序列與虛擬秒數對照（新版約多 10 秒），並與取捨 (1) 逐字對照；
          S5 header 不可見且 host／guest 不可見 → False，set_btn 點擊 0 次（兩版相同）；
          S6 set_btn 的 `pic_click` 回 False、回 None 兩種 → 皆 False、`type` 0 次；
          S7 host／guest 成功、ok 失敗 → False，`setup check` 不寫（兩版相同）；
          S7b host 成功、guest 失敗 → 兩版行為逐項相同（新版不提早 return，對應歷史 R4c）；
          S8a state 0 回 False（`run_flow` 回 False），但虛擬畫面稍後出現 marker → 最終 True，證明結果只由尾端確認決定；
          S8b `run_flow` 回 True，但 marker 不出現 → 最終 False 且不寫 `setup check`（與 S7 同為「marker 缺→False」，註明相同點）；
          S9 探測階段斷言：`detect_stage` 掃描期間 click 次數＝0；
          S10 outer FLOW 表斷言：從 `PersonalEnterSelfPVP` 抽出的 5 個 `name` 與修改前逐字相同。
          附兩邊輸出對照表與 harness 原始碼。**stub 結果不得寫成遊戲實測證據**；
      (d) 新增註解實測 ≤1 行：`grep -n "plans/pokecard-selfpvp-password-state-flow"` 輸出，且 `-B1 -A1` 顯示前後行不是同一連續註解區塊（規則 9a）；
      (e) `PersonalEnterSelfPVP`、`Self_pvp_password` 呼叫點與 `handle_battle_self_ready` 行內容（扣除行號位移）與快照相同；
      (f) `grep -n "#TMP\|#DBG" PokeCard.py` 無輸出；
      (g) 範圍核對：`diff PokeCard.before.py PokeCard.py` 所有變更行落在 `Self_pvp_password` 函式範圍內（附 diff 全文）；
      (h) 失敗路徑耗時算式：逐路徑列出修改前／修改後最壞秒數（`delay`、`sec`、`wait`、`slow_type` 8×0.5 秒），與 O1 F8 的實測分佈並列，說明哪個是算式、哪個是實測；
      (i) 取捨 (1)(2)(3)(4) 各自在專案文件出現的檔案與行號（附 `grep -n`）；
      (j) O2(a)–(i) 通過後立刻把 `PokeCard.py` 另存 `evidence/PokeCard.after-o2.py` 並記 sha256；
      (k) AGENT P1／P2／P3 記錄（因偏離規則 10 而需證明有查）：`Test-Path RemoteRun_lock.txt`、java／javaw 行程命令列（有無 `-r ..\PokeCard.sikuli`）、遊戲 repo `git status` 中 `PokeCard.py` 的狀態；附指令與輸出，不作為 live 的依據，只記錄當下事實。
  - id: O3
    kind: docs
    audit_ref: O1
    covers: all-fix-disposition
    statement: >
      把本次工作寫回 pokecard 專案文件，措辭誠實、不宣稱有效：
      (1) `pokecard/agent/PROJECT.md`「Contract 修復索引」新增一列（程式碼位置＝`Self_pvp_password`；Contract＝本名稱；一行摘要；commit 欄寫「未 commit（game-automation repo 待使用者裁示）」）；並寫明「已知 bug pattern」段是否需要更新（不需要則在 Evidence 註一句理由）；
      (2) `pokecard/items/` 新增 `todo-selfpvp-password-state-flow-passive-observation.md`，含「事實」「不能說」「被動觀察條件」「待裁示」四段：事實含 O1 的分類表摘要（Background 表的重算版）；不能說含「F5 三圖皆 Found 但 marker 缺不是本修法能改善的」「host Failed≠對話框沒出現」「沒有畫面證據」；被動觀察條件列出**新舊 log 字串對照**——舊：`[pic_click][wait][..] Failed: pvp_password_input_host.png`；新：`[pic_click][find] Not Found: pvp_password_input_host.png`＋`[pic_click][find] Not Found: pvp_password_input_guest.png`、`check pwd_dialog_open`、`detect pwd_*`、`current stage = pwd_*`、`unknown stage`、`pwd_dialog_open fail`（`detect_stage` 命中時會寫一般層級 log，見 `common.py:744`）——以及下次 selfPVP 真實 run 如何從 log 判斷（僅描述，不與 18 次基準比成功率），**含誤判判讀：log 出現 `current stage = pwd_dialog_open` 但緊接前面沒有任何 `Self_pvp_password setup` 行，需人工看畫面；或 `pwd_dialog_open` 之後直接 `fail`，才表示 state 0 `check` 可能誤判（取捨 (4)）**；待裁示含「取捨 (2)(4) 的誤判風險是否接受」「遊戲 repo commit」「是否追加一次受控單跑（規則 10 偏離）」「F5／F3／F4 是否另開」；
      (3) `pokecard/STATE.md` 待辦索引新增一列連到上述 item；
      (4) `pokecard/runtime/PROCESS_LOG.md` append 本次一節；
      (5) 舊 item `todo-selfpvp-account1-reenter-private-room-stall-21min.md` 追加一節（日期、O1 事實摘要、「成因仍未知」、連到新 item）；
      (6) `pokecard/USER-PROMPT.md` verbatim append 本次使用者需求原文（AGENT §4）。
    verification: >
      逐檔附 `git diff --stat` 與 `grep -n` 取證：(i) 修復索引列存在且 commit 欄措辭如上；(ii) 新 item 含四個標題，新舊 log 字串對照存在；(iii) 全部新增文字 `grep -n "已修復\|已解決\|已驗證\|修好\|解決\|有效\|驗證通過\|GREEN"` 的每筆命中逐筆列出判讀（否定句或引用「不能宣稱」者才可保留）；(iv) 取捨 (1)(2)(3)(4) 在 (2) 的 item 中各出現一次（附行號）；(v) 變更集合核對：結尾 `git status --short` 與 `evidence/git-status.before.txt` 做集合差，**差集合必須 ⊆ targets**，附兩份清單與差集合；差集合中非 targets 者，逐筆確認非本 session 所為（共享 index 下他人 WIP 可能新增路徑），無法確認者寫入待裁示，不得默默忽略；commit 一律 `git diff --cached --stat` 先檢查、用 pathspec、不 push、不 `git add -A`；(vi) `USER-PROMPT.md` 新增段落與使用者原文逐字相同（附 `grep -n` 輸出）；(vii) 附使用者「不 live／不 commit 遊戲 repo」的原話出處（對話原文或 `USER-PROMPT.md` 行號）；找不到則 item 內該理由改寫為待裁示（起草時 grep `USER-PROMPT.md` 未見此類原話，預期走待裁示）。

scope 外（不構成 outcome，只作為界線聲明）：`set_btn` 快速 Not Found 迴圈（10-03／05／13）、對話框出現率成因、F3／F4／F5 三類失敗的修法、`handle_battle_self_ready` 的 `find_all==2` 邏輯、`Enter_battle` 相關（前一份 Contract）、live 單跑、遊戲 repo 的 commit／push、真實排程上的有效性判定。這些在 O1 以 finding＋disposition 記錄，並寫進專案文件的 `待裁示`／被動觀察條件。

completion: all outcomes GREEN

## Evidence        ← 執行中／後才填（2026-10-22；逐檔位於 `evidence/`）

**D3 決策（先於 O2 開工）**：Q1a＝0；Q1b 最大 12 秒（≥17 秒者 0 筆）→ D1 不成立、**D2 成立**，O2 採 Background 設計（20 秒窗不變、host／guest 皆缺才提早結束）。依據：`evidence/o1-findings.md`「D3：決策」。

- outcome: O1
  checked: 147（`Self_pvp_password setup` 行數；腳本列舉 147＝逐日加總 147）；日期 23 天（2026-09-30..10-22），缺 log 0 天；NAS Detail 09-30..10-20 共 21 天、本機 Detail 10-21／10-22 共 2 天；10-22 截止於讀取當下最新一行 16:35:44。
  enumeration: `evidence/o1-attempts.csv`（147 列，每次嘗試一列，欄位 i～vi）、`o1-days.csv`（23 天）、`o1-no-setup.csv`（445 列：441 為 `set_btn` Not Found 後 outer fail，4 為 marker 已可見）、`o1-summary.txt`、`o1-audit.ps1`（腳本）、`o1-callsites.txt`（Q4）、`o1-no-setup-nf0-context.txt`、`o1-e-20261011-1234-context.txt`、`o1-findings.md`。
  counts: N＝147、M＝124（成功＝ALLOK 120＋R4b 4；另 4 行 `setup check` 為進入時 marker 已可見，128＝124＋4）、N−M＝23 全數歸類（R4a 14、R4c 4、R4e 5、R4d 0、R4f 0）。
  findings:
    - id: F1 / location: R4a 14 筆（`PokeCard.py` `Self_pvp_password`）/ issue: 對話框 20 秒窗內 host 與 guest 皆未出現，`setup`→outer `fail` 47–51 秒；host Failed 的失敗截圖 0 張，無畫面證據，成因未知 / disposition: fix（O2）
    - id: F2 / R4b 4 筆（10-02 17:08:12、10-03 16:16:42、10-06 17:00:12、10-07 18:56:13）/ 對話框晚到（Q1b 11／12／12／12）仍全成功，host Failed≠對話框沒出現 / disposition: accept
    - id: F3 / R4c 4 筆 / host Found guest Failed，全未成功，成因未知 / disposition: defer
    - id: F4 / R4d 0 筆 / 無事件 / disposition: defer
    - id: F5 / R4e 5 筆 / 三圖皆 Found 但 marker 缺，與對話框無關，本修法不改善 / disposition: defer
    - id: F6 / `set_btn` 快速 Not Found 迴圈 441 次（10-03 367、10-05 21、10-13 53）/ 成因未知 / disposition: defer
    - id: F7 / 缺 log 的天 0 / 無 / disposition: n/a（0 筆）
    - id: F8 / 失敗路徑 `setup`→`fail` 22 筆 min 26／max 51／avg 43.5 秒；成功路徑 124 筆 avg 26.7 秒 / 實測；23 秒是算式 / disposition: fix（O2(h)）
  腳本審視紀錄（誠實揭露）：首次執行 Q1b 因 PowerShell `0 -ne ''` 為假漏 35 筆，修正後重跑，最大值 12 不變，結論不變（見 `o1-findings.md`）。

- outcome: O2
  evidence: |
    (a) `evidence/PokeCard.before.py` sha256＝`1b0b3c97…0369`＝部署檔動手前 sha256（`o2-a-sha256.txt`）；`git-status.before.txt`；D2 成立（上）。
    (b) 兩個 jar 皆 `compile()` 整份 `PokeCard.py` 無例外；遊戲實際執行的是 `SKL\sikulix.jar`（Jython 2.7.1），另一個 `Sikulix-new\sikulix.jar`（Jython 2.7b3）不是遊戲執行的 jar（`o2-b-compile.txt`，含啟動鏈與 jar sha）。
    (c) harness `o2-c-harness.py`，exec 真實 `common.py` 的 `detect_stage`／`run_flow`／`pic_click`／`slow_type`／`write_log`／`CapturePic`、stub sikuli 底層，輸出 `o2-c-harness-output.txt`：S1–S10 新舊對照，**17 項斷言 PASS、0 FAIL**。**stub 結果不是遊戲實測證據。** 重點：S2 兩版點擊序列相同、26 秒；S4 舊 47／新 23；S4b-1 舊 35／新 38；S4b-2 舊 35／新 45；S3a／S3b 新舊行為不同（取捨 (2)）；S9 探測 click 0；S10 outer name 相同。
    (d)(e)(f)(g) `o2-d-g-checks.txt`：新增註解 1 行（`plans/pokecard-selfpvp-password-state-flow（2026-10-22）`）、呼叫點行內容與快照相同（標記行因函式內差異另註）、`#TMP|#DBG` 0 筆、diff 全部落在 `Self_pvp_password` 範圍；`libs/common.py` sha256 `FD26317E…0FEC`（未修改）。
    (h) `o2-h-timing.md`：算式／harness／歷史實測分開；R4a 舊 47→新 23（算式與 harness），歷史實測 47–51；其餘路徑兩版算式相同；R4b 晚到路徑新碼約 +3～+10 秒（取捨 (1)）；明寫「縮短也使 outer recover 在同時間內可能發生更多次」。
    (i) 取捨 (1)(2)(3)(4) 在專案文件的位置見 O3 `evidence/o3-checks.txt`（新 item 第 38–41 行；PROJECT.md 修復索引、STATE.md、PROCESS_LOG 為摘要引用）。
    (j) `evidence/PokeCard.after-o2.py` sha256＝`7B0236FE…ECBD`＝部署檔 sha256（`o2-j-sha256.txt`；O3 結尾再核對一次相同，`o3-checks.txt`）。
    (k) `o2-k-p123.txt`（2026-10-22 17:58:36）：`RemoteRun_lock.txt` 不存在；java 行程 1 個（SikuliX IDE `-jar SKL\sikulix.jar`，無 `-r ..\PokeCard.sikuli`）；遊戲 repo HEAD `b225041`、`PokeCard.py` 為 ` M`。僅記錄當下事實，不作為 live 的依據。
    **規則 10 偏離（未 live）**：理由 (1) 成立（單跑不能造出失敗路徑）；理由 (2)「使用者既有指示未經許可不 live」的**原話出處在 `USER-PROMPT.md` 找不到**（`o3-checks.txt` (vii)），依 Contract 規定不得作為偏離理由，已改列 item 待裁示。**未實跑；不宣稱有效。**

- outcome: O3
  evidence: |
    檔案：`pokecard/agent/PROJECT.md`（修復索引新增 1 列＋「已知 bug pattern」段不需更新的說明）、新 `pokecard/items/todo-selfpvp-password-state-flow-passive-observation.md`（事實／不能說／被動觀察條件／待裁示四段，含新舊 log 字串對照與誤判判讀）、`pokecard/STATE.md` 待辦索引 1 列、`pokecard/runtime/PROCESS_LOG.md` 新增一節、`pokecard/items/todo-selfpvp-account1-reenter-private-room-stall-21min.md` 追加一節、`pokecard/USER-PROMPT.md` verbatim append。
    查核輸出 `evidence/o3-checks.txt`：(i) 修復索引列與 commit 欄措辭存在；(ii) 四個標題與字串對照存在；(iii) 禁用詞 grep 的每筆命中逐筆判讀（皆否定句或「不能說」引用，其餘新增文字 0 命中）；(iv) 取捨 (1)–(4) 在新 item 各以標籤出現一次（第 38–41 行；首次重跑前有重複標籤，已改為描述性交叉引用後重跑）；(v) git status 集合差＝6 個 pokecard 文件（全 ⊆ targets；`plans/…/evidence/` 已在起草前快照內為未追蹤目錄），before−after 為空；(vi) `USER-PROMPT.md` 第 202–203 行與使用者原文逐字相同；(vii) 「不 live／不 commit 遊戲 repo」原話在 `USER-PROMPT.md` 無命中→改列待裁示。
    **未做／不能說**：未實跑、未 commit 遊戲 repo、不宣稱有效；對話框出現率成因、F3／F4／F5、`set_btn` 快速 Not Found 迴圈不被本修法改善；取捨 (2)(4) 為低信心假設；真實排程上的有效性判定待後續被動觀察。

## 待裁示（彙總，詳見 item）
1. 取捨 (2)(4) 風險是否接受。2. 遊戲 repo commit（工作副本含前一份 Contract 的 O2）。3. 是否追加受控單跑（規則 10 偏離）。4. F5／F3／F4 是否另開。
