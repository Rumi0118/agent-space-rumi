# gf2-blessing-limit-state-flow（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/gf2-blessing-limit-state-flow`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/gf2-blessing-limit-state-flow/`（34 個文字檔）。
- 未帶入：6 個圖片或超過 1 MB 的檔案，原件留在已封存的舊備份資料夾。
- 個資已換成佔位符。

---

# gf2-blessing-limit-state-flow — GF2 好友動態「每日祝福次數 3/3」wait-Failed 改成 STATE FLOW

來源：2026-10-22 `/project-run 找一個有把握的問題修正，如果是點擊流程最好是可以修改成 STATE FLOW`。
關聯：`project/repeatable/game-automation/gf2/`（`runtime/wait-click-fails.md`、10-21 晚間 log review 記錄）。

## 0.5 治理判斷
GF2 是 `project/repeatable/game-automation/gf2/`（既有 repeatable 專案），本次為其下一個修正，沿用既有目錄；執行記錄收尾時寫進該專案 `STATE.md`／`runtime/PROCESS_LOG.md`，不寫 MEMORY。

## 背景（事實）
- `GF2.py:717-721`（`GetReward()` 內「好友動態祝福」區塊）無條件 `pic_click("1755769090766.png", wait)` → `pic_click("1755769139373.png", wait)`。
- 每日祝福次數用完（畫面「每日祝福次數: 3/3」，所有按鈕灰掉）時，`1755769139373.png`（可點的祝福鍵）不存在，必然 `[pic_click][wait] Failed`。10-21 21:59:44 log＋截圖 `Detail\215944_1755769139373.p.png` 為證；AGENT 規則 8 要求補判斷邏輯、不得改成 `exist`。
- 先例：`GF2.py` 內 `MarketEnterFree`、dispatch 已用 `common.run_flow(FLOW, recover)`（`check` 判斷「這步已完成」）。`run_flow` 語意（`libs/common.py` 讀過）：`detect_stage` 由最後一步往前找第一個 `check` 為真者 = idx，然後只執行 `idx+1` 之後的步驟；全部不中 → 寫 `unknown stage` → `recover()` → 再偵測 → 仍不中則從步驟 0 跑。

## Contract
objective: 好友動態祝福區塊改成 STATE FLOW——畫面已是「3/3」就跳過「點祝福鍵」，不再產生必然的 wait-Failed；未達 3/3 時行為與原本相同（wait 仍嚴格，不降級為 exist）。
inherits: project/repeatable/game-automation/gf2（AGENT 規則 1/3/4/5/6/7/8）
targets:
  - plans/gf2-blessing-limit-state-flow/**
  - <DROPBOX-ROOT>/Game/Sikulix.dota.v1.4/Sikulix-new/GF2.sikuli/gf2-bless-limit.png
  - <DROPBOX-ROOT>/Game/Sikulix.dota.v1.4/Sikulix-new/GF2.sikuli/GF2.py
  - project/repeatable/game-automation/gf2/STATE.md
  - project/repeatable/game-automation/gf2/runtime/PROCESS_LOG.md
  - project/repeatable/game-automation/gf2/runtime/wait-click-fails.md
outcomes:
  - id: O1
    kind: audit
    statement: 候選樣板「3/3」（由 `Detail\215944_1755769139373.p.png` 裁出）必須對本機 `0AutoLog\Detail\` 全部 PNG 做離線比對（SikuliX 1.1.0 `Finder`，`similar(0.50)` 取最高分），確認正向命中 1.0000 於裁切原點、所有其他圖最高分 < 0.95（實際採用門檻）。
    scope: `Detail\` 資料夾執行當下的全部 `*.png`（起草時 379 張；以執行時 `ls | grep -c png` 的實際數為準），含 1280x720（模擬器）與 1920x1080（遠端桌面）兩種尺寸，小於樣板者記 SKIP 並計入 checked。
    verification: `evidence/list.txt` 行數 = `evidence/o1-scores.txt` 行數 = 目錄 PNG 總數（checked 必須等於總數）；`o1-scores.txt` 中去除正向來源檔後的最高分必須 < 0.95，正向來源檔必須為 1.0000＠(290,962)。另列：(a) `GF2.py` 內 `1755769139373.png` 出現次數與位置；(b) `wait-click-fails.md` 中該圖既有 Failed 記錄數——判準：行首為 `|` 且含 `1755769139373` 的表格列，列出行號與筆數（敘事行不計）。(c) 負向對照（同畫面不同次數，Detail 內無「未滿 3」樣本，故用合成圖）：以 Jython `ImageIO` 由來源截圖產生兩張合成圖——固定區塊 R＝來源截圖 x=290..306、y=962..995（17x34；樣板欄位亮度剖面實測：第一個「3」佔 x=295..305，x=306 為空隙，斜線自 x=307 起，故 R 只含第一個「3」，剖面輸出 `evidence/cols.py` 的輸出原文入 evidence）。N1：R 內每個像素改為「同一列 y、x=290 的像素值」（逐列向右填，結果「_/3」）；N2：R 內水平鏡像（新[290+i,y]＝舊[306-i,y]）。兩張合成圖存 `evidence/synth-N1.png`、`evidence/synth-N2.png`；判定：`Finder` 對**整張合成圖**以 `similar(0.50)` 取回的最高分（不限位置，與 `exists` 實際行為一致）必須 < 0.95。證據：產圖腳本全文、兩張圖 SHA256、各自與來源截圖的差異像素數（必須 > 0，證明非 no-op，且差異像素必須全部落在 R 內）、兩個最高分與其位置。合成圖不計入本 outcome 的 379 張 scope 總量。**限制**：合成圖不是真的「2/3」「1/3」「0/3」，只能證明樣板對「首位數字形狀改變」有鑑別力，不能證明對真實 2/3 的分數；此誤判風險 disposition 定為 accept，事後以 log 對帳（見 O3 限制聲明）。每個 finding 附 disposition。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 樣板檔 `GF2.sikuli/gf2-bless-limit.png` 存在，46x34，與來源截圖 (290,962,46,34) 區域逐像素相同。
    verification: Jython `ImageIO` 讀來源截圖子區塊與樣板逐像素比對，差異像素數必須 0；輸出原文入 evidence。樣板檔 SHA256 入 evidence。
  - id: O3
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: |
      `GF2.py` 第 718–721 行（4 行：兩個 wait 點擊、`GetRewardClick()`、`savelog Complete`）被下列區塊取代（第 717 行 `if (EnterPage(...)):` 與其後 `BackTitle()` 不動），其餘位元組不變：
          FLOW = [
              {"name":"BlessAll","check":lambda: exists(Pattern("gf2-bless-limit.png").similar(0.95),1),
               "action":lambda: common.pic_click("1755769139373.png", sec=10, method="wait", delay=3)},
              {"name":"BlessClaim","check":lambda: False,
               "action":lambda: (GetRewardClick() or True) and (common.savelog(1,'GetRewardFriendHelp','Complete') or True)},
          ]
          common.run_flow(FLOW, lambda: common.pic_click("1755769090766.png", sec=10, method="wait", delay=3))
      （縮排：區塊在 `if` 內，FLOW 行 8 空格，`{` 行 12 空格，續行 13 空格，`]` 行 8 空格。）語意：偵測到 3/3 → BlessAll 視為已完成、只跑 BlessClaim（`GetRewardClick`＋Complete，與原本最後兩行相同）；偵測不到 → `unknown stage` → recover 點 `1755769090766.png`（wait，與原第一行相同）→ 再偵測：3/3 則同上，否則從步驟 0 跑：點祝福鍵（wait，不降級）→ BlessClaim。BlessAll 的 wait 點擊失敗時 `run_flow` 回 False，後續 BlessClaim 不執行（行為變更：原本失敗後仍會 `GetRewardClick`＋寫 Complete）。
    verification: |
      【編輯前閘門】(P1) 執行 `Get-CimInstance Win32_Process … java/javaw` 輸出原文入 evidence：不得有含 `-r` 且指向 GF2 的行程（起草時只有 1 個無 `-r` 的空白 IDE，PID 4336，自 10-19，屬已知問題，不處理、不 kill）；記 `GF2.py` 編輯前 SHA256（起草時 D3D344A3…1BAE，834 行）並存 `evidence/GF2.py.before`。O2 必須已 GREEN。
      【編輯後核對】(1) 位元組級：腳本由 `GF2.py.before` 重建預期檔（以上述區塊取代 718–721 行；去掉 Contract 檔內此 `statement` 區塊「取代內容」每行開頭 2 個空格（還原後 `FLOW = [` 行必須恰為 8 空格、`{` 行 12、續行 13、`]` 行 8，腳本先斷言各行縮排再比對）），`cmp` 與實際 `GF2.py` 必須一致；以「完整預期檔寫暫存檔再一次 `cp` 覆蓋」寫入，不分兩次編輯；(2) 行尾：CR 0→0、TAB 0→0、行數 834→834−4+7＝837（區塊實為 7 行：FLOW 開、兩個 step 各 2 行、`]`、run_flow）；(3) Jython 編譯（`D:\Tools\sikulixide-2.0.5.jar` 自帶 Jython，沿用 `plans/gf2-dispatch-click-frame-and-capturepic-path/evidence/jy_compile.py`）：after 必須 COMPILE_OK，另跑縮排錯誤負向對照必須報錯（確認負向對照真的改到內容，不得為 no-op）；(4) stub 單元測試（Jython、離線、不連螢幕、不 import 專案 libs）：以純文字從實際 `GF2.py` 取出上述 FLOW 區塊至 `run_flow` 那行，及從 `libs/common.py` 以純文字取出 `detect_stage`、`run_flow` 原文（命名空間同時提供全域 `write_log` 與 `common.write_log`），用 `exec` 放進有假 `exists`／`Pattern`（含 `.similar`）／假 `common`（`pic_click`、`savelog`、`write_log` 皆記錄呼叫）／假 `GetRewardClick` 的命名空間。四情境，期望呼叫序列逐項比對：S1 首次偵測即 3/3 → 序列＝[`check BlessClaim`(false), `check BlessAll`(3/3 true)]，之後只有 `GetRewardClick`、`savelog Complete`，**沒有任何 `pic_click("1755769139373.png")`、沒有 recover 的 `pic_click("1755769090766.png")`**；S2 首次不中、recover 後 3/3 → 先 `unknown stage`、`pic_click 1755769090766`（wait）一次，再 3/3，之後同 S1，無 139373 點擊；S3 兩次都不中 → `unknown stage`、recover 一次、`unknown after recover`，然後依序 `pic_click 1755769139373`（`method="wait"`）、`GetRewardClick`、`savelog Complete`；S4 同 S3 但 139373 點擊回 False → `run_flow` 回 False、`GetRewardClick` 與 `savelog` 都沒被呼叫。另斷言：每次呼叫 `check` 前後假物件呼叫紀錄不變（check 無副作用）；`similar` 值＝0.95 且 `exists` 的等待秒數＝1；所有 139373 的點擊 `method` 皆為 `"wait"`（AGENT 規則 8）。腳本全文、期望／實際序列、PASS／FAIL 入 evidence，任一 FAIL 即 RED；(5) 編輯後立刻再跑一次 P1，確認編輯期間沒有 GF2 run 啟動（輸出入 evidence）；(6) 不 commit `GF2.py` 與 PNG（AGENT 規則 6：需先問使用者），不 push；`git` 對 `GF2.py` 的狀態輸出入 evidence；(7) 名稱可用性：新程式碼用到的 `exists`、`Pattern`、`common.pic_click`、`common.savelog`、`common.run_flow`、`GetRewardClick` 皆在 `GF2.py`／`common.py` 既有（列出對應行號）；`common.py` 位元組不變（SHA256 前後相同）。
      【已知限制／行為變更（須在 Evidence 與 STATE 原樣揭露）】(L1) 樣板由 1920x1080 遠端桌面截圖裁出，1280x720（模擬器）畫面不會命中，一律走舊流程（recover→點祝福鍵 wait）；GF2 的好友動態頁在遠端桌面執行，此為預期，但未經實跑證實。(L2) 「首次偵測即 3/3」只是假設：目前只有「點 1755769090766 之後」的 3/3 畫面證據，沒有「點之前」的；若點之前看不到 3/3，流程會 `unknown stage`→recover→3/3，結果仍正確但會多一行 `unknown stage`（與 dispatch 先例相同，不算新問題）。(L3) `recover` 的回傳值被 `run_flow` 忽略：原程式 `pic_click` wait 失敗也是續行，此點行為相同。(L4) 祝福鍵 wait 失敗時 `run_flow` 回 False，BlessClaim（`GetRewardClick`＋Complete）不執行——與原本失敗仍寫 Complete 不同，視為修正（不再假報 Complete）。(L5) 誤判風險（O1(c)）accept：若樣板誤中 2/3 等，後果是少祝福並仍記 Complete；對帳方式＝下次真實排程後，比對 log 的 `detect BlessAll` 時間點與遊戲內實際祝福次數／`GetRewardFriendHelp` 記錄。
      【限制聲明】本 outcome 只證明「程式碼改動正確且邏輯符合設計」，**不得宣稱 3/3 時已在遊戲實測跳過成功**——該證據要等下一次真實排程遇到 3/3 畫面後查 log（出現 `detect BlessAll` 且無該圖 Failed）；在那之前 STATE 只能寫「已部署、待實跑確認」（AGENT 規則 7）。
completion: all outcomes GREEN

## 修訂記錄
（尚未執行，Contract 於 QA 審核期間修訂，無需 `contract-amend:`）
- 第 1 輪 QA：修 D1（行數 834→837）、D2（還原縮排規則改 2 格並先斷言）、D3（(b) 計數判準）、D4（O1(c) 合成負向對照＋accept＋對帳）、D5（限制 L1–L5）。
- 執行前自查（Evidence 尚未存在）：O3 行數算式區塊實為 7 行而非 8 行，838 改 837（QA 第 1–4 輪皆漏看）。
- D6 備註：樣板 `gf2-bless-limit.png` 在 Contract 送審前已生成（`GF2.sikuli` 不在 git，不涉 I-1 規則 1 的 commit 順序），Evidence 如實註明。

## Evidence
註：樣板 `gf2-bless-limit.png` 在 Contract 送審前即已生成（`GF2.sikuli` 不在本 repo，不涉 I-1 規則 1 的 commit 順序）。執行用 Jython：O1(c)／stub 測試用 `D:\Tools\sikulixide-2.0.5.jar`；Finder 比對用 `…\Sikulix-new\SKL\sikulix.jar`（1.1.0，2.0.5 的 Finder 在無畫面環境初始化失敗）。

- outcome: O1
  checked: 379（`Detail\` 全部 PNG 379 = `list.txt` 379 = `o1-scores.txt` 379；尺寸 112×1280x720、267×1920x1080；SKIP 0；`evidence/o1-counts.txt`）
  enumeration: `evidence/list.txt`、`evidence/o1-scores.txt`、`evidence/o1-counts.txt`
  findings:
    - id: F1
      location: `evidence/o1-scores.txt`（來源 `215944_1755769139373.p.png`）
      issue: 正向命中 1.0000＠(290,962)；去掉來源後最高分 0.8824（`072431_1753844625145.p.png` 等，位置 1774,54），其餘 1920x1080 皆較低、1280x720 最高 0.7153；全部 < 0.95
      disposition: accept（門檻 0.95 可行）
    - id: F2
      location: `GF2.py:719`（`evidence/o1-a.txt`）
      issue: `1755769139373.png` 在 GF2.py 只出現 1 次，即無條件 wait 點擊；3/3 時必然 wait-Failed
      disposition: fix（O3）
    - id: F3
      location: `project/repeatable/game-automation/gf2/runtime/wait-click-fails.md`（表格列，`evidence/o1-b.txt`）
      issue: 含該圖的表格列共 24 筆（行號 27、49、52、53、56、58、72、76、79、82、84、87、89、90、92、96、98、136、138、139、156、159、161、163），皆為同一根因（次數用完）；10-21 21:59:44 那筆由本日 log review 另列
      disposition: fix（O3）
    - id: F4
      location: `evidence/o1c-scores.txt`、`o1c-diff.txt`、`o1c-sha256.txt`、`synth.py`、`cols.py`／`o1-cols-output.txt`
      issue: 合成負向對照：N1（首位數字填平）整張圖最高分 0.7205＠(290,962)，N2（水平鏡像）0.6926＠(290,962)，皆 < 0.95；差異像素 N1 511／N2 536，全在 R 內（outside_R=0）；SHA256 N1 7798acd0…2bf0、N2 70025f14…62fb。合成圖不計入 379。僅證明樣板對首位數字形狀有鑑別力，不能證明真實 2/3 的分數
      disposition: accept（真實 2/3 誤判風險，事後 log 對帳，見 L5）

- outcome: O2
  evidence: 樣板 `GF2.sikuli/gf2-bless-limit.png`，46x34，與 `src-215944.png` (290,962,46,34) 逐像素差異 0（`evidence/o2-cmp.txt`）；SHA256 `b89e31543aa117060119a66253b3f42ede85489bfe8a3c7b32477075f0a196f0`（`evidence/o2-sha256.txt`，與 `cand-tight.png` 相同）。

- outcome: O3
  evidence:
    - 編輯前 P1：無含 `-r` 的行程，僅 PID 4336 無 `-r` 的空白 IDE（自 10-19，已知問題，未動）（`o3-p1-before.txt`）；GF2.py 編輯前 SHA256 D3D344A3…1BAE、834 行（`o3-sha-before.txt`、`GF2.py.before`）；O2 已 GREEN。
    - 執行前自查：Contract 行數算式區塊實為 7 行而非 8 行（838→837），已於 Evidence 前修正並以 commit `fd72005` 留痕（見修訂記錄）。
    - (1) 位元組級：`GF2.py.expected` 由 `GF2.py.before` 取代 718–721 為 `o3-block.txt`（縮排實測 8/12/13/12/13/8/8）重建，`cmp` 與實際 GF2.py 一致（`o3-cmp.txt` CMP_OK）。第一次以 `mv` 暫存檔覆蓋失敗（Device or resource busy，GF2.py 未被改動，SHA 仍為 D3D344A3），暫存檔已刪除；改為單一 `cp` 一次覆蓋。
    - (2) 行尾：CR 0→0、TAB 0→0、行數 834→837＝834−4+7（`o3-sha-after.txt`：f7b32f17…bce0）。`diff` 見 `o3-diff.txt`（13 行，僅該區塊）。
    - (3) Jython 編譯：before／after 皆 COMPILE_OK；負向對照——第一次（把第 722 行縮排縮短）仍 COMPILE_OK，是 no-op（續行在括號內，縮排不影響），已作廢；改為縮短第 718 行 `FLOW = [` 的縮排，得 `SyntaxError: mismatched input 'FLOW' expecting INDENT`，符合預期（`o3-compile.txt`）。
    - (4) stub 單元測試 `stub_test.py`（純文字取自實際 GF2.py 與 common.py 的 `detect_stage`／`run_flow`）：S1／S2／S3／S4 皆 PASS，序列逐項一致；`exists` 皆 `gf2-bless-limit.png`、similar 0.95、等待 1；所有點擊 method 皆 wait；check 無副作用 PASS；`ALL PASS`（`o3-stub-test.txt`）。
    - (5) 編輯後 P1：無含 `-r` 的行程（`o3-p1-after.txt`）。
    - (6) 未 commit GF2.py 與 PNG：`git status` 顯示 GF2.py ` M`、PNG `??`（`o3-git-status.txt`）；GF2.py 工作區另含先前 dispatch 計畫的未 commit 變更，與本次無關，`git diff -U0` hunk 數 13→14（本次新增 1 個 hunk，與預期相符）。
    - (7) 名稱：`exists`／`Pattern` 為 SikuliX 內建（GF2.py:113 同寫法）；`GetRewardClick` GF2.py:105；`common.savelog` common.py:113；`common.pic_click` common.py:219；`common.run_flow` common.py:748；common.py SHA256 前後相同 fd26317e…0fec（`o3-common-sha-*.txt`）。
    - 限制：不宣稱遊戲內實測；STATE 寫「已部署、待實跑確認」，待下次真實排程遇到 3/3 後查 log（`detect BlessAll`＋無該圖 Failed）。
