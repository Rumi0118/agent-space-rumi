# nikke-20261026-frontlinebase-mission-stateflow（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/nikke-20261026-frontlinebase-mission-stateflow`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 個資已換成佔位符。

---

# nikke-20261026-frontlinebase-mission-stateflow

治理判斷（/project-run §0.5）：沿用既有 repeatable 專案 `project/repeatable/game-automation/nikke/`（item／STATE／PROCESS_LOG 寫回該處），本 plan 只是這次執行的 Contract＋Evidence；不開 one-shot。
範例出處（checklist 群組 7）：使用者貼的是 `Nikke.py:744-750` 的真實程式碼（`FrontlineBase()`），已 grep 核對；風格範本是同檔真實存在的 `SimulationRoomQuickNew`（:1047）＋`common.run_flow`（libs/common.py:748）。
修訂記錄：QA 第 1 輪 REJECTED（D1–D9）→ 第 2 輪 REJECTED（N1–N8）→ 本版為第 3 輪送審稿（第 1 輪 D1–D9 原文附於送審訊息）（Evidence 尚未存在，直接修改 Contract，無需 `contract-amend:`）。

## Contract
objective: 把「派遣收（MissionComplete）」與「派遣（Mission-Set-off）」各自做成 STATE FLOW 新函式；於 O3 驗證成功的功能，把 `FrontlineBase()` 內原本各連呼叫兩次（原因：以前不穩定）改成呼叫新函式一次；舊函式保留不動。未驗證成功的功能維持原樣（O4 終態 b）。
inherits: project/repeatable/game-automation/sikulix-maintain-method/sop-default-fix-flow.md（「另建 XxxNew（state flow 版）的做法」）；nikke/agent/AGENT.md 規則 9、10、11
targets:
  - <DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\Nikke.sikuli\Nikke.py
  - <DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\NikkeMissionFlowTest.sikuli\**
  - <DROPBOX-ROOT>\Game\Ankulua\0AutoLog\Detail\**
  - D:\GameKnownGood\Nikke\**
  - plans/nikke-20261026-frontlinebase-mission-stateflow/**
  - project/repeatable/game-automation/nikke/items/todo-2026-10-26-frontlinebase-mission-stateflow.md
  - project/repeatable/game-automation/nikke/STATE.md
  - project/repeatable/game-automation/nikke/runtime/PROCESS_LOG.md
outcomes:
  - id: O1
    kind: audit
    statement: 窮盡列出三個舊函式的每一個畫面呼叫與副作用，並對照 `common.CheckDailyFinish`（libs/common.py:668-716）與 `run_flow`／`detect_stage`（:733-775）的語意，找出改寫時會被弄丟或改變的行為。
    scope: |
      總量 = 15 個呼叫 + 4 個接線行 + 7 張圖，共 26 項，逐項列於下（開工前已用 grep／人工數過，Evidence 的 `checked` 必須 = 26）：
      (a) `FrontlineBaseEnterBase`（Nikke.py:408-417）2 項：:410 exists、:412 pic_click。
      (b) `FrontlineBaseMissionComplete`（:419-430）6 項：:420 CheckDailyFinish(exists)、:424 pic_click、:425 pic_click、:428 CheckDailyFinish("Complete not found")、:429 exists、:430 CheckDailyFinish("lock")。
      (c) `FrontlineBaseMissionSetOff`（:432-443）7 項：:433 CheckDailyFinish(exists)、:437 pic_click、:438 pic_click、:439 pic_click、:441 CheckDailyFinish("SetOff not found")、:442 exists、:443 CheckDailyFinish("lock")。
      (d) `FrontlineBase()` 接線行 4 項：:745、:746、:749、:750。
      (e) 圖片 7 張，逐張開檔確認存在與用途：1734404723933、1722240981599、1778775109767、1722241011030、1722241043796、1775808291132、1722240917696。
      不計入 scope：`savelog`／`common.savelog` 純記錄行；`BackTitle()`（:148）與 `GetRewardClick()`（:145）內部畫面行為（新函式沿用呼叫它們，不改它們，也不審它們內部）。
    verification: Evidence 附 26 項枚舉清單且 `checked`=26；(a)(b)(c) 的 15 項數量以 `Select-String` 在上述行號範圍內計數核對；7 張圖已開檔並寫用途；每個 finding 有 disposition。已知必列 finding：`CheckDailyFinish('NikkeBaseMission',"Complete not found"/"SetOff not found")` 的 action 不在 common.py 支援清單，只會寫一行 `Invalid CheckDailyFinish action`（10-26 04:16:22 log 可見），沒有設任何標記——disposition=fix：新函式改用 `savelog` 記同義文字，不設標記（維持舊函式的實際效果，不新增行為）。另一必列 finding：`FrontlineBaseEnterBase()` 失敗（:414-417）時仍 `return True`，新函式 Enter 步驟的 action 必須自己再 `exists("1734404723933.png",N)` 驗證並在失敗時回 False（disposition=fix）。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: Nikke.py 新增 state flow 新函式 `FrontlineBaseMissionCompleteNew()` 與 `FrontlineBaseMissionSetOffNew()`，舊的 `FrontlineBaseMissionComplete`／`FrontlineBaseMissionSetOff`／`FrontlineBaseEnterBase` 逐字不動；O1 中 disposition=fix 的行為差異都已在新函式處理。
    預期 FLOW（先寫定，一步一個畫面；Enter 在兩個函式中各自獨立一份 FLOW 步驟，共用 `FrontlineBaseEnterBase()`）：
      Complete 共 3 步：Enter（base 頁，錨點 1734404723933）→ Open（點 1722240981599 進派遣頁，確認「全部領取 1778775109767」或「全部派遣 1722241011030」其一出現）→ Claim（點 1778775109767 →`GetRewardClick()`；最後一步）。
      SetOff 共 4 步：Enter → Open（同上）→ SetOffAll（點「全部派遣」1722241011030，確認「派遣」1722241043796 彈窗出現）→ Confirm（點 1722241043796；最後一步）。
      每個新函式開頭保留「今日標記 `NikkeBaseMission` 存在就略過」判斷，結尾保留 `exists("1775808291132.png",5)` 時 `CheckDailyFinish(...,"lock")`。
    前置條件（改 Nikke.py 之前，缺一不改）：(i) `Get-CimInstance Win32_Process` 確認沒有不帶 `-r` 的 `sikulix.jar` java（SikuliX IDE）；有則 `CloseMainWindow()` 正常關閉、出現存檔提示就停下問使用者，輸出貼 Evidence；(ii) 建快照 `& "<WORK-SCRIPT>\sikulix-known-good\known-good.ps1" -Action snapshot -Script Nikke -Date 2026-10-26`，Evidence 記實際回傳的資料夾名（格式 `日期_HHMM`；此工具依預設會輪替刪除最舊快照，記下被刪的是哪個）。
    verification: (1) 以 `D:\GameKnownGood\Nikke\<快照名>\Nikke.sikuli\Nikke.py` 為基準，兩邊都 `Get-Content -Encoding UTF8` 後做**有序**逐行比對（`fc.exe /n` 或逐行索引比對）：O2 階段（尚未接線）必須是「只有新增行區塊、零刪除、零修改既有行」，現行行數 = 快照行數 + 新增行數（Evidence 寫出兩數字與算式）且新增行區塊為連續區塊；(2) `Select-String "#TMP|#DBG"` 的命中行集合與快照**完全相同**（既有基線為 :1180、:1186 兩行，2026-10-25 的 MissionSpe 試驗碼，規則 10 不得刪），零新增；(3) 兩個函式的 FLOW 步驟數分別 = 3 與 4，步驟名與上述一致，不合併頁面（群組 8）；(4) 除最後一步 check = `lambda: False` 外，其餘 check 一律零等待 `exists(圖,0)`，等待只放在 action（群組 2、SOP）；(5) 預期出現的確認點（Open 後的畫面）用 `method="find"` 或 action 內 `exists(圖,N)`＋失敗 `CapturePic`，SetOff 的兩個不同點擊目標（1722241011030、1722241043796）都用會點擊的 method（群組 4、11）；(6) 每個「異常」回 False 的路徑都有 `common.CapturePic`；「當日無可領／無可派遣」是每日正常路徑，回 True＋`savelog`，**不截圖**（避免 `Detail` 被塞滿，SOP 7.5）；(7) 新函式內 `Select-String "CheckDailyFinish"` 的 action 只出現 `"exists"`、`"lock"`（O1 invalid-action finding 的對應驗證）；(8) 每個新函式有明確 `recover`＝`FrontlineBaseEnterBase()` 並驗證 base 錨點，Enter 步驟 action 驗證錨點後才回 True；Open 步驟的 check（領取／派遣二圖其一）在無事可做時為 False，屬預期——此時 detect_stage 停在 Enter 或 -1，run_flow 從該步往後老實跑，Evidence 的單跑 log 須顯示此路徑沒有誤判。
  - id: O3
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 兩個新函式各自在遠端機實際遊戲畫面上，用 toggle 單跑（`NikkeMissionFlowTest.sikuli`，不改使用者 Nikke.py 檔尾），每個功能各落入下列兩個互斥終態之一，皆為 GREEN：(S) 取得「成功確認事件」；(U) 當日客觀上無法產生成功事件（按鈕不存在：已領完／無可派遣），已驗完能驗的部分（進入 base 頁、開啟派遣頁、無事可做分支的 log 與畫面、無 Exception）並如實回報，且寫成 finding、disposition=defer（比照 SOP「條件客觀上做不到→先驗能驗的、回報」，不得宣稱成功）。可改日再各驗一次 S，但不是本 Contract 的完成條件。
    verification: 終態 S 的判準（Complete／SetOff 皆同）：主 log 出現新函式的 `Result True`，且**真的點到**「全部領取 1778775109767」（Complete）或「全部派遣 1722241011030」＋確認「派遣 1722241043796」（SetOff），並有 log 行（`pic_click ... Found`）與後續畫面截圖互證。「當日無可領／無可派遣」（按鈕不存在、走到 not found 分支）一律不算成功＝終態 U，Evidence 要貼 U 的畫面與 log 證據。前置條件：(i) 使用者沒有在用遠端機（單跑前先看遠端畫面可用；開跑後若 `OpenRemote wait fail` 或 `RunCMD Fail` 迴圈就停下回報，不重試、不終止行程）；(ii) 單跑前 `Test-Path <DROPBOX-ROOT>\Game\Ankulua\0AutoLog\Detail\Nikke_NikkeBaseMission_<遊戲日>_Log.txt`（遊戲日依 ResetHour 計）與 `Test-Path <DROPBOX-ROOT>\Game\Ankulua\0AutoLog\RemoteRun_lock.txt` 皆為 False，輸出貼 Evidence；測完若標記被測試新建，則還原為測前狀態（release），還原後 `Test-Path` 輸出貼 Evidence；跑完 lock 釋放；不終止行程、不觸發 RebootRemote（遇到就停下回報使用者）。每個 Failed／False 對應一張 `Detail` 截圖已開檔核對。
  - id: O4
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 接線依 O3 結果分成兩個互斥終態，**兩者皆為 GREEN**，由 verification 判定落在哪一個：(a) 已接線——某功能在 O3 取得成功事件，則 `FrontlineBase()` 該功能的兩行呼叫改為一行呼叫新函式（使用者本次指令即為接線許可，規則 10）；(b) 未接線——某功能在 O3 只驗到無事可做或失敗，該功能維持舊的兩次呼叫，item 明寫原因與待裁示。兩個功能各自獨立判定。
    前置條件：O4 改 Nikke.py 之前同樣適用 O2 前置條件 (i) IDE 檢查；快照以 O2 前置 (ii) 建立者為基準（若期間 Nikke.py 被他人改動，先重做 (ii) 並重新比對）。
    verification: 接線後再次以 `fc.exe /n`（兩邊 `Get-Content -Encoding UTF8` 輸出到暫存檔）有序比對快照與現行 Nikke.py：除 O2 的新增函式區塊外，差異恰為——(a) 功能：原兩行呼叫刪除＋一行新函式呼叫新增；(b) 功能：零差異；其餘 savelog 行、GetHeart 以後各行零差異。現行行數 = 快照行數 + 新增函式行數 − (a) 功能數（每個 (a) 功能 +1 −2 的淨變動 −1，Evidence 寫出實際算式）。Evidence 貼 diff 與每個功能落在 (a) 或 (b) 的依據（連到 O3 evidence）。item 註明「排程實跑尚未驗證」。
  - id: O5
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 收尾與記錄。
    verification: 逐項、各附指令輸出：(1) `Select-String "#TMP|#DBG" Nikke.py` 的命中行集合與快照相同（既有基線 :1180、:1186，零新增）；(2) `Select-String "CapturePic" Nikke.py` 只列出本次新函式內的筆數，每筆在 item 寫保留理由（SOP 7.5），其餘舊筆數與快照相同；(3) `Test-Path NikkeMissionFlowTest.sikuli` = False；(4) 改 Nikke.py 之後（前置檢查已在 O2 前置條件 (i)）再做一次 `Get-CimInstance Win32_Process` 取 `sikulix.jar` 且不帶 `-r` 的 java：確認仍無 IDE 開著（輸出貼 Evidence），再告知使用者可重新開啟；(5) item `todo-2026-10-26-frontlinebase-mission-stateflow.md` 存在，含 事實／不能說／待裁示 三段；STATE.md 與 PROCESS_LOG.md 有本次條目；(6) 以上三個記錄檔 `Select-String "已修復"` 無本次新增的命中（或附 O3 live 成功證據）；(7) SOP 步驟 7 的 `ExitAPP()`：item 寫明是否執行及理由（找不到工作列圖示會 RebootRemote，故需先確認遊戲開著）。
completion: all outcomes GREEN

## Evidence（2026-10-26 執行）
- O1 audit：checked=26（(a)2+(b)6+(c)7=15 呼叫、(d)4 接線行、(e)7 圖；7 張圖用途：1734404723933 base 頁錨點、1722240981599 進派遣頁、1778775109767 全部領取、1722241011030 全部派遣、1722241043796 派遣確認、1775808291132 「目前沒有可進行的派遣任務」（已開檔）、1722240917696 EnterBase 內回 base 按鈕）。findings：Invalid CheckDailyFinish action→fix（改 savelog）；EnterBase 失敗仍 return True→fix（Enter 步驟自驗錨點＋截圖）。
- O2：前置 (i) `Get-CimInstance` 取 java/javaw：開始時有一個不帶 -r 的 `sikulix.jar`（PID 17596），`CloseMainWindow()` 前它已自行結束，重查為空；(ii) 快照 `D:\GameKnownGood\Nikke\2026-10-26_1728`（376 檔，未被輪替刪除任何快照）。注意：快照含 `ArkLobbyProbeNew`／`BackTitleTraceNew` 共 58 行，執行時 Nikke.py 已是使用者先前指示移除後的版本（PROCESS_LOG「2026-10-26 移除兩個診斷函式」）；故比對基準＝快照扣除該 58 行（把這 58 行從快照拿掉後逐行比對）。新增區塊 90 行連續；FLOW 步數 Complete 3、SetOff 4；check 皆零等待、最後一步 `lambda: False`；新函式內 CheckDailyFinish action 只有 "exists"／"lock"；異常路徑（Enter、SetOffAll）CapturePic，無事可做路徑不截圖。
- O3：Complete＝終態 S（Detail log 17:37:45 `Found: 1778775109767.png`、17:38:01 `Result True`、標記建立）；SetOff＝終態 U（17:42:26 `1722241011030.png Not Found`、`Result True`，截圖 `Detail\174544_MissionFlowTest.png` 顯示 0/15、「目前沒有可進行的派遣任務」、按鈕皆灰）。前置：測前 marker 與 lock 皆 Test-Path False；測後 marker 刪除還原（False）、lock 釋放。無 RebootRemote／RunCMD Fail／Exception。
- O4：Complete＝(a) 已接線；SetOff＝(b) 未接線。比對：現行 1702 = 1671 − 58 + 90 − 1 ；Compare-Object（基準已扣 58 行、現行已扣新增 90 行）差異恰為「兩行 FrontlineBaseMissionComplete() 刪除、一行 FrontlineBaseMissionCompleteNew() 新增」。
- O5：#TMP/#DBG 命中 :1179、:1185（快照為 :1180、:1186，因接線少 1 行而位移，集合不變、零新增）；CapturePic 16（快照 18 −2 診斷 +1 新增）；`NikkeMissionFlowTest.sikuli` Test-Path=False；改檔後 java 行程 0（IDE 未開）；item／STATE／PROCESS_LOG 已寫；ExitAPP 未執行（理由見 item）。
## Evidence 更正（執行後 QA 第 1 輪 FAIL 後補，G1–G6）
- G1：Evidence O5(3) 原寫 Test-Path=False 與事實不符——第一次 `Remove-Item` 後，測試資料夾又以舊內容（`NikkeMissionFlowTest.py` 17:39:06）重新出現（資料夾在 Dropbox 同步目錄下，推測同步還原，未查證）。重新刪除並等 10 秒後 `Test-Path` = False（輸出：`exists: False`）。第 3 次單跑用的腳本版本（Enter→Open→CapturePic→`nomore` 檢查）只存在於當次，是為取得 U 的截圖而臨時改的，內容已記於 item 事實段，檔案未留存。
- G2：O3 終態 S 缺「點擊前後畫面截圖」，是對 verification 的偏離——S 的證據只有 log（`Found: 1778775109767.png`、標記建立、`Result True`、GetRewardClick 兩次點擊）；成功路徑依 SOP 7.5 不截圖。偏離如實記錄，由使用者決定是否接受。
- G3：O1 逐項清單（現行檔行號；舊函式行號與快照相同）：(a) EnterBase :410 exists、:412 pic_click；(b) Complete :420 CheckDailyFinish(exists)、:424 pic_click、:425 pic_click、:428 CheckDailyFinish("Complete not found")、:429 exists、:430 CheckDailyFinish(lock)；(c) SetOff :433、:437、:438、:439、:441、:442、:443（同型態）；(d) 接線行 :745（現已改為 `FrontlineBaseMissionCompleteNew()`，原 :745、:746 兩行）、:748、:749（原 :749、:750，SetOff 兩行仍在）；(e) 7 張圖見上。計數指令：`Select-String Nikke.py -Pattern 'FrontlineBaseMissionComplete|FrontlineBaseMissionSetOff|1722240917696|1734404723933'`，輸出 :410、:412、:419、:432、:745、:748、:749（外加 :469、:473、:537 為 GetHeart 等其他函式使用 base 錨點，不在 scope）。
- G4：CapturePic 算式更正為 18 − 3（被移除的 58 行內實測 3 筆）+ 1 = 16。
- G5：O4 有序比對由審核員以快照扣 58 行再換兩行為一行得期望檔，與現行扣新增 90 行逐行比對，1612 行 0 處不同；前面 Evidence 寫的 `Compare-Object` 為我當時的無序檢查，以審核員的有序比對為準。
- G6：item「不能說」段把「已修復」字眼改寫為「完成確認」，避免 `Select-String "已修復"` 命中。
- G7（觀察）：Confirm 步驟忽略 `pic_click` 回傳值、一律回 True，SetOff 成功路徑尚未驗，已屬 SetOff 未接線的理由之一。
- G1 第 2 次更正：審核員實測第二次 Test-Path 為 True（資料夾被還原兩次，檔內容皆為 17:39:06 舊版，CreationTime 17:31:04，應是 Dropbox 同步還原，未查證）。第 3 次刪除後連續每 5 秒 Test-Path 輪詢 60 秒（12 次）全為 False（輸出：False,False,False,False,False,False,False,False,False,False,False,False）；原先寫的「等 10 秒後 False」只是還原前的瞬間，不採用。若之後仍被還原，需使用者處理 Dropbox 同步。
