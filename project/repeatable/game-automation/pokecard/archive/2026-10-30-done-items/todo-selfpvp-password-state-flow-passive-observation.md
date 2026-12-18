# todo：`Self_pvp_password()` 改 inner STATE FLOW 之後的被動觀察（2026-10-22）

> **2026-10-29 註記**：本檔描述的 `Self_pvp_password()` 已被移除（App 改版後流程整個改寫），見 [todo-selfpvp-private-room-newui-20261029.md](../../items/todo-selfpvp-private-room-newui-20261029.md)。本檔改為歷史記錄；是否封存待裁示。

優先級：**高**（2026-10-26 使用者指定：已建好、尚未收尾）

Contract：`plans/pokecard-selfpvp-password-state-flow/`（凍結 commit `7c90121`；證據在其 `evidence/`）。
狀態：**離線 harness 行為符合預期；未實跑；遊戲 repo 未 commit。** 本檔不宣稱任何有效性。

## 事實

### 改了什麼（`PokeCard.py` `Self_pvp_password`，工作副本）
- 原本：`if 沒看到 marker:` 內 4 次連續 `pic_click`＋盲打 `zxcvbnml`＋`wait(3)`／`wait(7)`，沒有自己的 `check`。
- 現在：`common.run_flow(PW_FLOW, ...)` 兩個 state，都帶被動 `check`（不點）：
  - `pwd_dialog_open`：`check`＝host 或 guest 偵測圖可見；`action`＝保留 header 前置→點 `pvp_password_set_btn`（`delay=3`）→寫 `Self_pvp_password setup`→`find` host 10 秒、不行再 `find` guest 10 秒，兩個都沒看到回 False。
  - `pwd_fill_and_ok`：`check`＝marker 可見；`action`＝原本那段的逐字複本（host／guest／ok 仍用 `method="wait"`，會點），一律回 True。
- 結果只由尾端 `region.exists("pvp_password_ready_marker.png",0)` 決定；回傳契約與 `Self_pvp_password setup`／`Self_pvp_password setup check` 兩個 log 標記字串不變。`sec`／`delay`／`wait`／threshold／樣板／outer FLOW／`common.py` 不動。

### O1 歷史嘗試窮盡 audit（NAS Detail 09-30～10-20＋本機 10-21、10-22，共 23 天，缺 log 0 天；`evidence/o1-findings.md`）
`Self_pvp_password setup` 共 147 次嘗試，成功＝同次嘗試出現 `setup check`：

| 類別 | 次數 | 成功 | 含義 |
|---|---|---|---|
| ALLOK（host／guest／ok 皆 Found） | 120 | 120 | 正常成功 |
| R4a host 與 guest 皆 Failed | 14 | 0 | 對話框 20 秒窗內兩個偵測圖都沒看到；`setup`→outer `fail` 47–51 秒 |
| R4b host Failed、guest 晚到 Found | 4 | 4 | 對話框晚到（`setup` 後 +14／+15／+15／+15 秒）仍成功 |
| R4c host Found、guest Failed | 4 | 0 | `setup`→`fail` 41–42 秒 |
| R4e 三圖皆 Found 但無 `setup check` | 5 | 0 | marker 缺；與對話框無關 |
合計 147；成功 124。Q1a（host、guest 皆 Failed 卻仍成功）＝0；對話框首次可見時間上界 12 秒（Q1b）→ 採「20 秒窗不變、兩圖皆缺才提早結束」設計。

### 耗時（算式／離線 harness／歷史實測分開，`evidence/o2-h-timing.md`）
- R4a 失敗路徑：舊碼算式 47 秒→新碼算式 23 秒；harness S4 舊 47／新 23；歷史實測 47–51 秒（舊碼）。**23 秒是算式與離線虛擬時鐘，不是遊戲實測。**
- 成功路徑算式兩版皆 26 秒（harness S2 相同；歷史實測平均 26.7 秒）。
- R4b 晚到路徑新碼 harness 38 秒（舊 35，約 +3）；若 host 圖永不匹配則 45 秒（舊 35，約 +10）。

### 離線驗證（`evidence/o2-b-compile.txt`、`o2-c-harness-output.txt`、`o2-d-g-checks.txt`）
- 兩個 SikuliX jar 的 Jython 皆 `compile()` 整份 `PokeCard.py` 無例外（遊戲實際跑的是 `SKL\sikulix.jar`）。
- harness 以真實 `common.py` 的 `detect_stage`／`run_flow`／`pic_click`／`slow_type` 載入、stub 底層，情境 S1–S10 對新舊版共 17 項斷言通過；`detect_stage` 掃描期間 click 0 次；outer FLOW 5 個 `name` 與修改前相同。stub 結果不是遊戲實測。
- diff 全部落在 `Self_pvp_password` 範圍內；`#TMP|#DBG` 0 筆；新增註解 1 行。

### 已知取捨（逐項揭露，各出現一次）
- **取捨 (1)**：成功路徑 host 多一次不點的 `find`、log 多出新字串；晚到路徑（R4b）新舊點擊序列不同——舊碼 host Failed 就不點 host，新碼 state 1 會對 host 再 `wait`（host 之後出現則多點一次；永不匹配則多空等約 10 秒）。
- **取捨 (2)**：「對話框已開（host 或 guest 可見）」時新碼直接進 state 1、不再點設定按鈕；若欄位已有輸入（例如上一輪部分輸入後中斷），會再打一次 `zxcvbnml`。舊碼在 header 被對話框遮住時略過填入而回 False——**這是低信心假設**，歷史 log 沒有證據，離線無法驗證欄位內容。harness S3a／S3b 顯示新舊行為不同。
- **取捨 (3)**：失敗路徑縮短後，outer recover（`BackTitle`→重進）在同樣時間內可能發生更多次；對 `BACKTITLE_TIMEOUT`／`SECONDARY_TIMEOUT` 的影響只做算式分析，未實測。
- **取捨 (4)**：state 0 的 `check` 以 host／guest 被動可見判定「對話框已開」，**未證明這兩張圖不會在點 `set_btn` 之前的房間頁誤中**（這兩張圖在 `PokeCard.py` 只用於此函式、歷史 log 沒有「點 set_btn 前」的比對資料）；若誤中，新碼會略過 `set_btn`、直接進 state 1 亂點並盲打字。**低信心假設，離線無法證明。**

## 不能說
- 不能說「已修復」「有效」「已縮短失敗耗時」——沒有實跑；23 秒是算式。
- 對話框為何有時沒出現（點擊被吃掉／載入延遲／別的畫面）**成因未知**；本修法不宣稱降低出現率。
- host Failed ≠ 對話框沒出現（R4b 4 筆反證）；沒有畫面證據——歷史上 host Failed 的失敗截圖在 NAS／本機 Detail 皆為 0 張（`evidence/o1-callsites.txt`）。
- F5（R4e 三圖皆 Found 但 marker 缺，5 筆）、F3（R4c host Found guest Failed，4 筆）、F4（R4d 0 筆）**不是本修法能改善的**；`wait(7)` 是否太短只是待觀察，不編成因。
- 快速 `set_btn` Not Found 迴圈（10-03 367、10-05 21、10-13 53 筆）是另一個未解釋的症狀，本次不處理、不與本修法併成一個因果故事。
- 不能把後續 run 的成功率拿去跟 O1 的 147 次基準比，作為「有效／無效」的判定（樣本小、環境條件不同）。

## 被動觀察條件（僅描述，下次 selfPVP 真實 run 看 Detail log；不比成功率）

### 新舊 log 字串對照
| 事件 | 舊碼（修改前） | 新碼 |
|---|---|---|
| 對話框 host 偵測失敗 | `[pic_click][wait][HH:MM:SS] Failed: pvp_password_input_host.png`（並截圖） | `[pic_click][find] Not Found: pvp_password_input_host.png`＋`[pic_click][find] Not Found: pvp_password_input_guest.png`（detail 層級；Not Found 時 `pic_click` 仍會截圖）；之後 `check pwd_dialog_open`、`pwd_dialog_open fail` |
| 對話框已出現 | `[pic_click][wait] Found: ...host.png`（會點） | state 0 先 `[pic_click][find] Found: pvp_password_input_host.png`（一般層級、不點），state 1 再 `[pic_click][wait] ... host.png`（點） |
| 流程階段偵測 | 無 | `detect pwd_*`（`detect_stage` 命中時寫一般層級 log，`common.py:744`）、`current stage = pwd_*`、`unknown stage`（兩圖與 marker 皆不可見時，會先呼叫 recover＝no-op 再重掃）、`unknown after recover, start from step 0`、`run pwd_*`、`check pwd_*` |
| 不變的標記 | `Self_pvp_password setup`、`Self_pvp_password setup check` | 同（字串不變） |
| 外層 | `Enter_self_pvp_password fail` 等 outer 行 | 同（outer FLOW 不動） |

### 下次 selfPVP 真實 run 如何從 log 判讀（僅描述）
1. `Self_pvp_password setup` 之後依序出現：`[pic_click][find] Found: ...host.png`（或 guest）→ `run pwd_fill_and_ok` → `Self_pvp_password setup check` ＝ 成功路徑，對應 harness S2。
2. `Self_pvp_password setup` 之後出現兩筆 `[pic_click][find] Not Found`（host、guest）→ `pwd_dialog_open fail` → outer fail ＝ R4a 提早結束路徑；這種情況之後不應再有 `slow_type`／`pvp_password_ok_btn` 的 wait。對應的 `setup`→`fail` 秒數可記下，**與舊碼 47–51 秒只並列、不作有效結論**。
3. **誤判判讀（對話框圖在點設定按鈕前誤中的風險）**：log 出現 `current stage = pwd_dialog_open`，但緊接前面**沒有任何** `Self_pvp_password setup` 行，需人工看畫面；或 `pwd_dialog_open` 之後直接 `fail`——才表示 state 0 `check` 可能誤判（對話框圖在點 set_btn 前就被比對到，或對話框已開卻被判定未開）。
4. 欄位已有輸入的風險：若 `current stage = pwd_dialog_open` 出現時前一輪有部分輸入的跡象（同一輪 `Self_pvp_password` 連續出現、前一輪缺 `setup check`），需人工看畫面確認欄位內容。
5. 晚到路徑：R4b 晚到路徑若再出現，記 `setup`→`setup check` 秒數，與舊碼 +14～15 秒（含 delay）並列。

## 待裁示
1. **「欄位已有輸入」與「設定按鈕前誤中」兩項低信心風險是否接受**：離線無法證明這兩項，只能靠真實 run 的被動觀察（判讀見上）。
2. **遊戲 repo commit**（2026-10-23 加註：本機已沒有 git，見 `agent/AGENT.md` 規則 11，本項暫時無法執行）：工作副本 `PokeCard.py` 同時含上一份 Contract（`plans/pokecard-enterbattle-fail-20261021-step2-reclick`）的 O2 改動；兩者要分開 commit 或合併、是否 push，等使用者裁示（AGENT 規則 6：commit／push 前先問）。
3. **是否追加一次受控單跑（規則 10 偏離）**（2026-10-23 加註：使用者新增 `agent/AGENT.md` 規則 12，不得改程式碼、試驗須另建函式；toggle 單跑要改檔尾，已不可照原方式做）：本次未 live。理由：(a) 修改只影響「對話框不出現」這條失敗路徑，單跑最多驗證成功路徑沒有回歸，無法人為造出失敗路徑；(b) 使用者「未經許可不 live」的原話出處在 `USER-PROMPT.md` 與本 session 可查範圍內**沒有找到**，故不把它當偏離理由，改列待裁示。已記錄當下鎖檔與 java 行程狀態（`evidence/o2-k-p123.txt`）。若要做＝新 Contract 或 `contract-amend:`。
4. **F5／F3／F4 是否另開**：三類失敗不被本修法改善，是否各自開 item／Contract 等使用者裁示（本次只在 O1 以 finding 記錄）。

## 追加（2026-10-23、10-24 真實 run 的被動觀察，2026-10-25）
**事實**
- Detail log 兩日共 `Self_pvp_password setup` 9 次嘗試（10-23 5、10-24 4），每次都出現同次的 `Self_pvp_password setup check`；`pwd_dialog_open fail` 0 次。（log 是 `PokeCard.py` 實際跑的版本所寫；本次沒有核對這兩輪執行時工作副本是否已含 inner STATE FLOW，只以 log 字串判定下一點。）
- 實際 log 字串（10-24 16:13:57 樣本）：`Self_pvp_password setup` → `[pic_click][find] Found: pvp_password_input_host.png` → `run pwd_fill_and_ok` → `[pic_click][wait] Found: ...host.png`／`...guest.png`／`...ok_btn.png` → `Self_pvp_password setup check`。這個樣本**沒有**出現 `detect pwd_*`／`current stage = pwd_*` 行，出現的是 `run pwd_*`（以及其他函式的 `check ...`、`unknown stage`）。上方「新舊 log 字串對照」表中把 `detect pwd_*`、`current stage = pwd_*` 列為新碼字串，**與這個真實 log 樣本不符**：判讀請以 `check pwd_*`／`run pwd_*`／`unknown stage` 為準（`unknown stage` 在兩日各有 205／98 行，但來自其他 `run_flow` 呼叫，不能直接歸給本函式）。
- 成功路徑與「判讀 1」描述一致（`setup` → `find Found` → `run pwd_fill_and_ok` → `setup check`）。

**不能說**
- 不能說「有效」「已縮短失敗耗時」：9 次全成功，沒有任何一次走到 R4a（對話框不出現）路徑，沒有比較資料；更不能與 O1 的 147 次基準比成功率。
- 取捨 (2)、(4) 的兩項低信心風險在這 9 次都沒有出現對應跡象（`current stage = pwd_dialog_open` 前無 `setup` 的情況沒出現），但 9 次太少，**不能據此說風險不存在**。

**待裁示**：無新增；沿用上方 1–4（本機沒有 git、不得改程式碼，見規則 11、12）。字串對照表是否直接改寫：這是本項自己的文件，我先以本節追加更正、不改動上方表格，若要直接改表請說。

## 追加（2026-10-25、10-26 兩輪的被動觀察，2026-10-26）
**事實**：Detail log 兩日各 `Self_pvp_password setup` 3 次，每次皆有同次 `setup check`；`pwd_dialog_open fail` 0 次（兩日各 `run pwd_fill_and_ok` 3 次）；兩輪整理見 [todo-run-20261025-26-home-loop-find-games-timeout-mailreceive-timeout.md](../../items/todo-run-20261025-26-home-loop-find-games-timeout-mailreceive-timeout.md)。沒有走到對話框不出現路徑。
**不能說**：與 10-23／10-24 的 9 次同樣不能說「有效」；6 次全成功不構成比較資料；沒有核對兩輪執行時工作副本內容。
**待裁示**：無新增。
