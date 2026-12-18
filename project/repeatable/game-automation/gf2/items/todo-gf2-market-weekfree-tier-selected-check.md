# gf2-market-weekfree-tier-selected-check（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/gf2-market-weekfree-tier-selected-check`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/gf2-market-weekfree-tier-selected-check/`（23 個文字檔）。
- 未帶入：2 個圖片或超過 1 MB 的檔案，原件留在已封存的舊備份資料夾。
- 個資已換成佔位符。

---

# gf2-market-weekfree-tier-selected-check

## Background（僅供閱讀脈絡，非 Contract 義務段落，不受 doctrine #7 凍結）

2026-10-06 使用者回報「每周免費購買 `MarketEnterFree("1783304109419.png")`」連續兩天在遊戲裡看結果是失敗、沒有收取。`/project-run` 一次處理一件事：本 Contract 只處理 Market 每周免費；「收派遣次數獎勵」（`items/todo-livingroom-dispatch-confirm-optional-wait.md`）另開下一輪，不併入（方法論5）。

**project/ 治理判斷（`project-run` 步驟 0.5）**：本任務屬既有 repeatable 專案 `project/repeatable/game-automation/gf2/`，沿用該目錄，不新建；執行用 Contract 放 `plans/gf2-market-weekfree-tier-selected-check/`。完整診斷、7 張截圖、離線比對腳本與結果在 `project/repeatable/game-automation/gf2/items/todo-market-weekfree-tier-template-matches-left-menu.md` 與 `runtime/evidence/2026-10-06-market-weekfree/`，本 Contract 只引用、不重述。

**已知事實（來自上述 item，O1 要重新獨立核對，不採信自述）**：
- `GF2.py:297-319` `MarketEnterFree(Item)`：`Enter_ItemTab` 的 `check` 固定 `lambda: False`、`action` 是 `pic_click(Item, sec=14, method="wait", delay=3)`（預設相似度 0.7、`region=None`＝全螢幕搜尋）；`Market()`（`GF2.py:372-378`）先 Week free（`"1783304109419.png"`＝「臻品」分頁）再 Daily free（`"1753839431793.png"`＝「週期」分頁）。
- Week free 在 09-30～10-06 共 12 次 Market 區塊 12/12 以 `No free items found.` 結束；Fail 截圖從 10-04 晚上起畫面是精品推薦首頁（沒有分頁列）。
- 離線比對（只讀截圖檔）：臻品禮包**已選中**時「臻品」樣板最佳比對是左側選單「精品推薦」0.754（真正的分頁 <0.719）；分頁**未選中**時是 0.999@(691,144)；精品推薦首頁時是 0.740~0.741 @(140,177)。預設相似度 0.7，`wait` 只要有任何 ≥0.7 的命中就回傳並點下去。
- **兩個並列的成因假說，都沒有直接證據**（QA 第 1 輪指出，原 Background 只寫了第一個）：
  - H1：點擊那一刻臻品禮包分頁**已被選中**，真分頁比不到、`wait` 命中左側選單 0.74~0.75。
  - H2：點擊那一刻**分頁列還沒渲染完**，`wait` 立刻命中左側選單 0.74 搶先點下，之後才出現分頁列（`MarketEnter()` 只等 `delay=3`）。
  - 反證提醒：10-01、10-04 早上的 Fail 截圖是 Week free **結束後**才拍的，畫面是臻品已選中、左側精品推薦沒高亮，代表那兩天點擊命中的是真分頁（0.999），預設分頁當時**不是**臻品；所以「點擊當下已選中」從來沒有直接證據，10-04 晚上起為什麼變了無證據。
- 臻品禮包頁目前有沒有每周免費項目：只有 10-05 22:23 截圖「驚嘆號出現在臻品禮包分頁右上角」這個間接訊號。

**修法設計（採用）**：
1. 在 `Enter_ItemTab` 的 **`action`** 內（不是 `check`）先做一次「臻品禮包已選中」探測：用一張新增的正向樣板（從 10-01 11:30 現成截圖裁切，**排除分頁右上角驚嘆號區域**，含分頁文字與底部橘色底線；不是分頁列常駐元素），限制在臻品分頁格 `Region(...)` 內 `exists(…, 3)`；已選中就直接回傳成功（不點）、沒選中才走原本的 `pic_click(Item, …, method="wait")`。**`check` 維持 `lambda: False` 不動**——這是為了避開 09-19 `plans/gf2-market-freeitem-flow-check-fix` 的教訓：`check` 在 `detect_stage` 內會在 `recover()` 之前、在任意畫面上被呼叫，若新探測在不相關畫面誤判為真，會連 `MarketEnter()` 都被跳過；放在 `action` 內則一定發生在 `recover()=MarketEnter()` 之後（`check` 恆 False → 兩次 `detect_stage` 都回 -1 → `recover()` 必跑 → 從步驟 0 全跑）。`exists(…, 3)` 的 3 秒等待同時吸收 H2 的渲染延遲。
2. 把 Week free 的「臻品」`pic_click` 也限制在同一個臻品分頁格 `region=Region(x,y,w,h)`（**必須是 `Region` 物件**：`pic_click` 只 catch `FindFailed`，傳 tuple 會在 `reg.wait` 丟 `AttributeError` 不被接住），避免誤命中左側選單與隔壁分頁（臻品已選中時新手禮包 0.719、週期禮包 0.72x 也都過 0.7）。在分頁格內既沒選中也找不到時，`method="wait"` **如實 Failed 並 `CapturePic`**（規則 8：不降成 `exist`），補上「點擊那一刻的畫面證據」。這個 region 對 H1 與 H2 兩個假說都有效。
3. 不調高 `similar()` 作為修法（單獨用只會把誤點變成 Failed）；新樣板自己的 `similar()` 值依 O1 的判定規則決定。
4. Daily free（`"1753839431793.png"`）完全不動：`MarketEnterFree` 新增參數預設 `None`，Daily 呼叫端不傳，行為逐字不變。
5. **部署定義**：`GF2.bat` 是 `runsikulix.cmd -r ..\GF2.sikuli` 直接跑資料夾，`SKL\GF2.skl` 已停在 07-21、不重打包；「部署」＝原地改 `GF2.sikuli/GF2.py` 與新增樣板圖，存檔即生效（連同使用者未 commit WIP）。`GF2.html`（IDE 產物）與 `_archived/residual-copies/` 內的副本含 `MarketEnterFree`，**不手動改、與 `.py` 不一致為已知接受**。

**範圍外、本 Contract 不處理**：派遣次數獎勵；為什麼 10-04 晚上起畫面狀態變了（遊戲端行為，無證據）；`Market()` 其他購買清單；`GF2.py` 工作區使用者未 commit 的 WIP（`SpecialEndDate1` 等）；`GF2.py` 的 git commit／push（`agent/AGENT.md` 規則 6：改動要 commit／push 前先問使用者，本次使用者只授權用 `/project-run` 處理這件事，commit／push 不在本 Contract 範圍，結案後另行詢問）。

**執行順序與寫入範圍**：(i) 本 Contract 先**單獨 commit**（pathspec 只含本 `.md`，不撈共用 index 內其他 session 的東西），之後才 commit 任何觸碰 `gf2/**` 的內容（I-1-1(b)）；(ii) 本任務只寫入 `project/repeatable/game-automation/gf2/**` 與 `plans/gf2-market-weekfree-tier-selected-check/**`，**不寫其他路徑**（I-1-6；`TODO.md`／`llm-wiki`／`sikulix-maintain-method` 等不動）；(iii) 遊戲 repo 不受 I-1 hook 保護，所以改動前複本、完整 diff、新樣板 sha256 一律存進 `plans/gf2-market-weekfree-tier-selected-check/evidence/`。

**離線工具的安全約束**：排程器 `game-scheduler.ps1`（約 93-97 行 `Test-GameRunning`）用 `java.exe`／`cmd.exe` 命令列 `-like "*GF2.sikuli*"` 判斷 GF2 是否在跑，所以所有離線 `Finder`／compile／stub 測試的**命令列與腳本路徑都不得含 `GF2.sikuli`／`GF2.bat`／`GF2.py` 字樣**（用中性名稱的暫存 `.sikuli`／`.py` 複本，放 scratchpad），且只在沒有任何 `java.exe`／`javaw.exe` 程序時執行。

## Contract        ← 執行前寫定，之後不得修改

objective: 讓 `MarketEnterFree("1783304109419.png")`（Market 每周免費）在「臻品禮包分頁已被選中」、「分頁未選中」與「分頁列延遲渲染」三種情形下都能停在臻品禮包頁並進入 `ClaimFree`，不再因「臻品」樣板誤命中左側選單／隔壁分頁而跳到精品推薦首頁；點不到時如實 Failed 並留下截圖，Daily free 行為不變。

inherits: `project/repeatable/game-automation/sikulix-maintain-method/agent/PROJECT.md`（方法論2：`check` 不動、新參數只進 `action`；方法論3：先修樣板精準度、不延長 timeout；方法論4：常態性探測用裸 `exists()`、`region=` 原樣保留；方法論5：派遣獎勵另案；方法論6：此次不 commit，日後 commit 時用 HEAD 快照隔離）、`project/repeatable/game-automation/gf2/agent/AGENT.md`（P1 GF2 不在跑才能改 `GF2.py`；規則 4 不即時連遠端——驗證只用離線截圖比對、離線 stub 測試與被動等真實排程；規則 5 `common.py` 專案內唯讀；規則 6 不 commit／push；規則 7 驗證要畫面證據；規則 8 不得把 `wait` 降成 `exist`）

targets:
  - project/repeatable/game-automation/gf2/**
  - plans/gf2-market-weekfree-tier-selected-check/**

> 註：實際修改的遊戲原始碼 `GF2.sikuli/GF2.py` 與新增的樣板圖位於另一個 git repo（`<DROPBOX-ROOT>\Game`，`--git-dir=<GIT-DATA-ROOT>/game-automation.git`），不受本 repo I-1 hook 保護，僅文字聲明、不列入 `targets`；其改動前複本、完整 diff、新樣板 sha256 存於 `plans/gf2-market-weekfree-tier-selected-check/evidence/`。

outcomes:
  - id: O1
    kind: audit
    statement: 動手前重新獨立核對修法的前提與設計是否成立：現行程式與 Background 一致、「12/12 `No free items found.`」基準可重現、離線比對可重現且補齊從未比對過的畫面、新增樣板在所有已知畫面與非 Market 畫面下能區分「已選中／未選中／其他」、`Region`／探測的設計走過 `run_flow`／`detect_stage` 完整狀態矩陣後行為正確、Daily free 與其他呼叫端不受影響、`sikulix-maintain-checklist` 11 組與 `agent/AGENT.md` 相關規則逐項判定。
    scope: >
      共 11 個子項，全數逐項核對並列出實際指令／檔案輸出，不得只憑印象或沿用 Background／item 檔陳述；與記載有出入需明確指出差異：
      (1) **程式與出現處**：重新 `Read GF2.py:290-320, 372-385` 逐行核對 Background；用 `git --git-dir=<GIT-DATA-ROOT>/game-automation.git --work-tree=<DROPBOX-ROOT>/Game grep -n` 搜 `MarketEnterFree` 與 `1783304109419`（不要用 `Grep` 掃整個資料夾，會超時），列出每處位置與總數，分類「`.py` 活碼／`GF2.html`／`_archived/`」，確認活碼 `.py` 中 `MarketEnterFree` 只被 `Market()` 呼叫（預期 4 處：定義 297、註解 375、Week 376、Daily 378）、Week free 的 `1783304109419.png` 只出現在 `Market()` 一處；
      (2) **離線比對重現（21 組）**：把 `runtime/evidence/2026-10-06-market-weekfree/` 全部 7 張截圖與 3 個既有樣板（臻品／週期／品質甄選）＝21 組全部重跑（腳本直接讀證據資料夾實檔、涵蓋 7 張，放在 scratchpad 的中性名稱 `.sikuli`）；其中 5 張×3＝**15 組**對 `offline-match-result.txt` 逐行比對，其餘 `1004_221004_landing.png`、`1005_081926_landing-with-rdp-dialog.png` 兩張×3＝**6 組為新基準**（先前從未比對過）；全部列出。**比對粒度**：`similar(0.45)`、取前 4 名、分數取 3 位小數、座標需完全相同；任一格不同即記為「差異」並說明，無差異也要明寫。**標籤對照**：舊結果檔用縮寫標籤，須列出「`s_1001_tier`→`1001_113018_tier-selected.png`、`s_1004_tier`→`1004_072349_tier-selected.png`、`s_1005_landing`→`1005_222239_landing.png`、`s_1005_period`→`1005_222300_period-tier-has-dot.png`、`s_1006_landing`→`1006_070408_landing.png`」並以 hash 或開圖確認；「3 個既有樣板」指 `GF2.sikuli/` 內的活檔（`1783304109419.png`、`1753839431793.png`、`1753839324111.png`），並用 sha256 與證據資料夾內 `template_1783304109419_tier.png` 比對是否同一檔；
      (3) **「12/12」基準重算**：從主 log 重新枚舉 09-30～10-06（含）所有 Market 區塊（今天以前已歸檔的天要從 NAS `<NAS-SMB>\OldData\00 Old Game Log\Record\`，不能只靠本機 `game-log-query.ps1`，它只讀本機約 2 天），逐筆列出日期時間與 Week free 結果，回報總區塊數 N 與 `No free items found.` 數；與 item 記載的 12/12 對照；**N 不等於 12、或 `No free items found.` 數不等於 N 時**，在 evidence 更正 item 記載並說明差異來源，**不影響 O2 的執行**（本項是基準重算，不是修法前提）；
      (4) **新樣板裁切與判別力**：從 `1001_113018_tier-selected.png` 裁切「臻品禮包已選中」樣板（分頁文字＋底部橘色底線，**排除右上角驚嘆號區域**），用 `Read` 開裁出的圖逐一確認內容；對 7 張截圖各跑一次離線比對（整張），逐張列最佳分數與座標。**必須明寫兩個已知限制**：已選中的獨立樣本只有 `1004_072349` 1 張（`1001` 是裁切來源，自比自必然約 1.0）；兩張已選中都是「點擊之後」才拍，樣板是游標剛點過的狀態；**「臻品未選中、其他分頁選中」這類難負樣本的獨立樣本數 =1**（`1005_222300`），其餘非選中畫面都是精品推薦首頁（易負樣本）；
      (5) **樣板相似度判定規則**：新樣板 `similar()` 值 S 必須同時滿足 `S ≥ （7 張中非選中畫面的最高分）＋0.05` 與 `S ≤ （獨立已選中樣本 1004 的分數）－0.03`；若不存在這樣的 S，樣板重裁，**重裁上限 3 次**（每次需附裁切範圍與 7 張分數）；3 次後仍不存在則在 findings 記 `defer`，並依下列預定處置：**O2、O3 不執行、整份 Contract 標 RED、另開新 Contract 處理（例如改走 region-only 方案）**，不得放寬規則、不得以此規則以外的理由硬選 S；回報選定的 S 與兩端實際分數；
      (6) **驚嘆號合成測試**：把 `1005_222300_period-tier-has-dot.png` 臻品分頁右上角的橘色驚嘆號圖（用 `Read` 確認裁切範圍）貼到 `1004_072349` 已選中截圖的臻品分頁右上角對應位置，重跑一次，分數仍須 ≥ S（驗證樣板排除驚嘆號後，分頁帶驚嘆號時不會假陰性）；
      (7) **非 Market 負樣本全掃**：先把 `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\Detail\*.png` 當下檔案清單寫進 `plans/gf2-market-weekfree-tier-selected-check/evidence/`（回報總數；2026-10-07 勘查時為 243 張，以實際枚舉為準），用新樣板對每一張（整張）離線比對，**分數 ≥ S 的張數必須為 0**；有命中者逐張開圖判讀是否其實就是臻品已選中畫面（是→不算誤判，要寫明；不是→誤判，樣板重裁並重跑 (4)-(7)）；回報「掃了 N/N 張、命中 M 張」；
      (8) **`region=` 決定與分數**：量出臻品分頁格在螢幕座標的 x／y／寬／高（以「已選中」與「未選中」兩種截圖的分頁位置交叉確認，兩者都要落在 region 內），寫成 `Region(x,y,w,h)` 物件；把**既有「臻品」樣板（`1783304109419.png`）**限制在該 region 內對 7 張截圖各跑一次，逐張列最佳分數：未選中 1 張必須 ≥0.95；已選中 2 張與其餘 4 張精品推薦首頁（含 RDP 對話框那張），region 內最佳分數要嘛 <0.7，要嘛座標落在真臻品分頁格內（已選中時真分頁若恰好 ≥0.7，點到它無害，需明寫）；**其餘 4 張精品推薦首頁必須 <0.7**（確保不會誤點左側選單）；不符則調整 region 或在 findings 記錄並說明處置；
      (9) **`pic_click` 與 `run_flow` 狀態矩陣手算**：讀 `common.py` 的 `pic_click` 簽名與 `region=` 傳遞（約 219-408 行；確認 `reg = SCREEN if region is None else region`、`wait` 走 `reg.wait(target, sec)`、只 catch `FindFailed`、失敗時的 log 與 `CapturePic`）與 `run_flow`／`detect_stage`（約 733-775 行）。針對**兩個時間點**建立狀態矩陣：`detect_stage`（`recover()` 前）看到的畫面 × `recover()=MarketEnter()` 後的畫面（臻品已選中且分頁列已渲染／分頁未選中且已渲染／分頁列尚未渲染而之後渲染成已選中／尚未渲染而之後渲染成未選中／精品推薦首頁／其他畫面）。每一格手算：`check` 恆 False 下兩次 `detect_stage` 回傳、`recover()` 是否被呼叫、`Enter_ItemTab` 的 `action` 內探測與點擊各發生什麼、最終回傳值與 `savelog` 結果與預期 log 行；明列接受或需修的邊角（例如分頁列渲染慢於 3 秒）。同時確認新探測**不在 `check` 內**，不重蹈 09-19 `plans/gf2-market-freeitem-flow-check-fix` 教訓；
      (10) **成因假說記錄**：把 H1／H2 與「10-01、10-04 早上點擊命中真分頁」的反證寫進 evidence，明寫「點擊當下已選中」無直接證據、本修法對兩個假說都有效、不宣稱成因已證實；
      (11) **規則與清單核對**：逐組過 `commands/sikulix-maintain-checklist.md` 11 組，每組寫「適用／不適用＋一句依據」不得跳過（群組 1 註解紀律、2 `check` 不動／新參數只進 `action`、3 先修精準度、4 裸 `exists` 探測與 `region=` 型別、5 派遣獎勵另案、6 延到 commit 時才適用要說明）；核對 `agent/AGENT.md` **P1／P2／P3 共 3 項檢查＋硬性規則 1-8 共 8 條＝11 項**，逐項寫「適用／不適用＋依據」（規則 2：適用，本次不動 `GF2.py` 檔尾任務切換註解區塊；規則 1：只 add 自己的檔；規則 8：沒有任何 `wait` 被降成 `exist`；規則 5：記錄改動前 `common.py` 的 sha256，O2 驗證改動後不變；規則 6：本次不 commit）；`git status` 一律用 `--git-dir=<GIT-DATA-ROOT>/game-automation.git --work-tree=<DROPBOX-ROOT>/Game`，列出 `GF2.sikuli/GF2.py` 現有未 commit 變更（使用者 WIP）的行位置，確認本次要動的區段（`MarketEnterFree` 297-319、`Market()` Week free 呼叫行 376）與 WIP 不重疊；把**改動前 `GF2.py` 整檔複本**與其 sha256、`common.py` sha256 存進 `plans/.../evidence/`。
    verification: (1)-(11) 均需列出實際指令輸出作為依據。checked 需回報「11/11 子項全數核對」，且 (2) 回報「21/21 組（15 對照＋6 新基準）」、(4)(5)(6)(8) 回報「7/7 張截圖」、(7) 回報「N/N 張」、(11) 回報「11/11 組清單＋11/11 項 AGENT.md 檢查與規則（P1-P3＋規則 1-8）」。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: >
      `GF2.py` 的 `MarketEnterFree` 增加兩個可選參數（預設 `None`；`Daily free` 呼叫端不傳、行為逐字不變）：已選中樣板 `Selected`、點擊搜尋範圍 `Region`（`Region(x,y,w,h)` 物件）；`Enter_ItemTab` 的 `check` **維持 `lambda: False` 不動**；`action` 在 `Selected` 有值時，先以 **`Region(x,y,w,h).exists(Pattern(Selected).similar(S), 3)`**（Region 物件的方法，**不是**全域 `exists()`——全域版是全螢幕、不吃 region；S 為 O1(5) 選定值）探測，已選中則視為成功不點擊，否則走 `common.pic_click(Item, sec=14, method="wait", delay=3, region=<同一個 Region 物件>)`；**`action` 的回傳值契約**：已選中路徑必須回傳真值（建議單一運算式 `<Region>.exists(...) or common.pic_click(...)`，`Match` 物件為真值），因為 `run_flow` 是 `if not step["action"](): return False`，回 `None` 會讓 `ClaimFree` 一次都不跑、log 變成 `No free items found.`；`Selected` 與 `Region` 皆為 `None` 時 `action` 呼叫方式與現行 `common.pic_click(Item, sec=14, method="wait", delay=3)` 逐字相同（無 `region` 鍵）；`method="wait"`、`sec=14`、`delay=3` 全部不動。`Market()` 的 Week free 呼叫行改為傳入新樣板檔名與 region，Daily free 呼叫行不動。新增樣板圖放在 `GF2.sikuli/` 內，檔名採既有 13 位數字時間戳慣例。程式碼註解依群組 1 只留一行指標 `# plans/gf2-market-weekfree-tier-selected-check（2026-10-07）：<≤15 字摘要>`。
    verification: >
      (a) 以改動前整檔複本（O1(11) 存的）對現行 `GF2.py` 做逐行 diff（用 `diff --strip-trailing-cr` 或等效，因該 repo `core.autocrlf=true`），完整 diff 存進 `plans/.../evidence/`：只出現 `MarketEnterFree` 函式區段與 `Market()` 的 Week free 呼叫行；使用者 WIP 行（第 36、40-42 行附近的 `SpecialEndDate1` 等）逐字保留；
      (b) 新樣板圖檔存在於 `GF2.sikuli/`（存在數 =1）、sha256 存進 evidence，被 `GF2.py` 引用的檔名與實際檔名完全一致（`Grep` 引用數 ≥1）；
      (c) Daily free 呼叫行 `MarketEnterFree("1753839431793.png")` 逐字未變；`Enter_ItemTab` 的 `action` 內 `method="wait"` 仍存在、沒有任何 `wait` 被改成 `exist`；`check` 仍是 `lambda: False`；
      (d) 語法檢查：用專案既定做法 `game-scheduler/runtime/RESUME.md:195-197` 的 `java -cp "<…SKL\sikulix.jar>" org.python.util.jython -c "compile(open(r'<script>').read(),'x','exec')"`，`<script>` 是 scratchpad 內**中性檔名**的 `GF2.py` 複本（命令列不得含 `GF2.sikuli`／`GF2.bat`／`GF2.py`，避免排程器 `Test-GameRunning` 誤判 GF2 在跑），貼出指令與輸出（無錯誤）；
      (e) **離線 stub 行為測試**（同樣中性檔名；用 `java -cp <SKL\sikulix.jar> org.python.util.jython <中性檔名>.py` 執行；從改後 `GF2.py` 以「`def MarketEnterFree` 到下一個頂層 `def`」的行範圍切出函式 `exec`；**`run_flow`／`detect_stage` 不得自寫簡化版，必須從 `common.py` 733-775 行抽出原始碼來跑**，只 stub `write_log`；stub 清單：`Pattern`（支援 `.similar()`）、有 `.exists(pattern, sec)` 方法並記錄接收者／參數的 `Region` stub 類別、`common.pic_click`、`common.savelog`、`MarketEnter`、`GetRewardClick`），**至少 6 案例全過**，每案例列出實際呼叫紀錄與預期：(i) `Selected=None, Region=None`：`pic_click` 的呼叫引數序列與現行逐字相同（無 `region` 鍵）；(ii) `Selected` 有值且 `.exists` 回真：分頁 `pic_click` 不被呼叫、**`Enter_ItemTab` 的 `action` 回傳值為真**、`ClaimFree` 被呼叫、最終 `savelog` 為 `Complete market daily buy`；並斷言探測呼叫的**接收者就是傳給 `pic_click` 的同一個 `Region` 物件**（有點擊的案例）、timeout＝3、`similar` 值＝S；(iii) `.exists` 回假且 `pic_click` 回真：`pic_click` 以 `region=<該 Region 物件>`、`method="wait"`、`sec=14`、`delay=3` 呼叫，`ClaimFree` 被呼叫；(iv) `check` 回傳值恆為 False（直接呼叫 FLOW 內的 check lambda 驗證）；(v) `.exists` 回假且 `pic_click` 回 `None`（Failed，O3 的 RED 路徑）：`Enter_ItemTab` fail → `run_flow` 回 False → `savelog` 為 `No free items found.`，`ClaimFree` **不**被呼叫；(vi) Daily 呼叫（`Selected`／`Region` 皆 None）：用 O1(11) 存的**改動前整檔複本**抽出的原函式，在同一套 stub 下跑一次，與改後函式的完整 `pic_click` 引數序列逐字相同；
      (f) `GF2.py` 實際的 S 與 `Region` 值逐字等於 O1(5)(8) 在 evidence 記錄的選定值；
      (g) 部署定義：原地改資料夾、不重打包 `.skl`；改動後 `GF2.py` 與新樣板圖都在 `GF2.sikuli/` 並記錄 sha256；`common.py` sha256 等於改動前（規則 5：未被動到）；
      (h) **寫入順序與 P1 窗口**：因為原地改資料夾即時生效，**先把新樣板圖放進 `GF2.sikuli/`，再改 `GF2.py`**（反過來的話，其間任何排程啟動都會因樣板檔不存在而在 `Enter_ItemTab` 出現 `FindFailed`）；P1 檢查（沒有任何 `java.exe`／`javaw.exe` 程序）與兩次寫入在**同一個命令序列內連續完成**，寫入後再確認一次 P1，並貼出指令輸出。
  - id: O3
    kind: fix
    audit_ref: O1
    covers: real-run-verification
    statement: >
      部署後第一個含 Market 區塊的真實排程輪次裡，Week free 的實際行為跟修復前（12/12 `No free items found.`、Fail 截圖停在精品推薦首頁）不同，且**修法達成 objective**：Week free 區塊 log 出現 `Complete market daily buy`；或出現 `No free items found.` 且該輪 `ClaimFree` 的 `find` 失敗截圖（`*_P(1753839451945.png`）畫面是臻品禮包頁（分頁列可見、臻品禮包分頁為選中狀態）而不是精品推薦首頁。**若出現 `Enter_ItemTab` 的 `[pic_click][wait] Failed`（點擊那一刻在分頁格內既沒選中也找不到），這代表修法沒有達成 objective，如實判 RED，並依其 `CapturePic` 截圖另開 finding 與後續處置，同時依 `agent/AGENT.md` 規則 8 把該 Failed 事件記進 `runtime/wait-click-fails.md`，不得判 GREEN。**
    verification: >
      取部署後第一個有 Market 區塊的真實排程輪次，列出該輪 Detail log 的 Week free 區段（Start→Week free→Daily free 之間）逐行摘錄、對應截圖檔名與時間戳，並用 `Read` 開截圖逐字描述畫面（規則 7：不得只憑 `Found` log）；**記錄實際走的路徑**（`Enter_ItemTab` 是「探測到已選中而跳過點擊」，還是「探測失敗後點到 region 內真分頁」，Detail log 的 `run Enter_ItemTab`／`pic_click` 行為準）。若 Week free 實際領到東西，需要有畫面證據（領取後畫面／免費鈕變化）；若判定 `No free items found.` 且畫面是臻品禮包頁，視為「導航修好、當下沒有免費項目」，不是 RED。單一樣本只會走到一條路徑，另一條路徑未被實際覆蓋要如實註明（由 O2(e) 離線 stub 測試代為驗證，但不等同真實驗證）。**此項需要真實排程跑過才能判定，改碼當下不可能 GREEN，執行時如實標 RED／PENDING，不得預先宣稱完成。**
completion: all outcomes GREEN

## Evidence        ← 執行中／後才填
所有附件在 `plans/gf2-market-weekfree-tier-selected-check/evidence/`；O1 完整逐項報告見 `evidence/o1-report.md`。離線工具一律用中性檔名、只在 java/javaw 程序數 =0 時執行（P1 前後皆 0）。

- outcome: O1
  checked: 11/11 子項全數核對；(2) 21/21 組（15 對照＋6 新基準）；(4)(5)(6)(8) 7/7 張截圖；(7) 242/242 張（命中 ≥S 者 0 張）；(11) 11/11 組清單＋11/11 項 AGENT.md（P1-P3＋規則 1-8）
  enumeration: `evidence/o1-report.md`（逐項結論）、`o1-2-match21-result.txt`（21 組）、`o1-3-weekfree-recount.txt`（13 區塊重算）、`o1-4-…`／`o1-5-…`（新樣板 7 張分數）、`o1-6-badge-synthetic.txt`、`o1-7-detail-png-list.txt`＋`o1-7-scan-v1.txt`（242 張）、`o1-8-…`／`o1-8b-…`（Region 內 7 張）、`o1-11-sha256-pre-edit.txt`／`o1-11-wip-diff-vs-HEAD.txt`／`GF2.py.pre-edit`、`o1-tool-*.py.txt`（工具腳本）。選定 S=0.967（重裁 0/3）、`Region(612,130,250,60)`、新樣板 `1791303854742.png`（sha256 `e9f17373…bf95`）。
  findings:
    - id: F1
      location: `items/todo-market-weekfree-tier-template-matches-left-menu.md` 的「12 次」基準
      issue: 主 log 重算 09-30～10-06 共 13 個 Market 區塊、`No free items found.` 13/13，與記載 12 差 1（最可能 10-02 三輪漏算一輪）；結論（全數失敗）不變
      disposition: fix（寫回 item 時更正為 13，不影響 O2）
    - id: F2
      location: 新樣板判別力（`o1-5`、`o1-8b`）
      issue: 全螢幕計分下 S 窗口僅約 0.0037 寬（S∈[0.966,0.969]）；獨立已選中樣本僅 1 張（1004）、難負樣本僅 1 張（1005_222300）；兩張已選中皆點擊後拍攝。Region 內實際分離度很大（選中 ≥0.999／非選中 floor 0.20 無命中）
      disposition: accept（風險已明記；O3 以真實排程驗證）
    - id: F3
      location: `Enter_ItemTab` 狀態矩陣（`o1-report.md` (9)）
      issue: 分頁列延遲渲染 >3 秒且渲染成已選中時，探測錯過、Region 內 `wait` 比不到（舊樣板在選中分頁僅 0.534）→ 14 秒後如實 `[pic_click][wait] Failed`＋截圖，不誤點
      disposition: accept（可見失敗；O3 判 RED 規則已涵蓋）
    - id: F4
      location: O2 `action` 的參數耦合
      issue: `Selected` 有值時必須同時傳 `TabRegion`（否則 `None.exists` 例外）；目前唯一呼叫端同時傳兩者，Daily 兩者皆 None 不進該分支
      disposition: accept（已知限制：Contract 只規定兩者皆 None 時行為不變，未規定成對；`Selected` 有值而 `TabRegion=None` 會丟 `AttributeError`；目前唯一呼叫端同時傳兩者）
    - id: F5
      location: `evidence/GF2.py.pre-edit` 行尾記載
      issue: O1 報告原寫「CRLF 761/761」有誤；實測檔案為 LF-only、無 BOM（O2 首次套用腳本因此中止一次、未寫入 py，png 已寫入屬冪等）
      disposition: fix（已更正 `o1-report.md`，O2 腳本改用 LF 後套用成功）

- outcome: O2
  evidence: |
    (a) `evidence/o2-a-diff-vs-pre-edit.diff`（`diff --strip-trailing-cr -u`）：僅 2 個 hunk——`@@ -294` 的 `MarketEnterFree` 簽名＋`Enter_ItemTab` 的 `action`（`check` 仍 `lambda: False`），`@@ -373` 的 Week free 呼叫行；使用者 WIP（第 36、40-42 行 `SpecialEndDate1`／`SpecialEnter2`／`SpecialRepeatPage`／`SpecialRepeatEnter`）逐字保留（`sed` 輸出核對）。
    (b) `GF2.sikuli/1791303854742.png` 存在（11623 bytes）、`GF2.py:380` 引用同名；sha256 `e9f17373a9f5606dcec681456593bc5ba2a569f07c0bdf5f0f67b5079ac6bf95` 與 evidence 內樣板相同（`o2-g-deploy-sha256.txt`）。
    (c) Daily 行 `GF2.py:382` `MarketEnterFree("1753839431793.png")` 未變；`method="wait"` 保留；`method="exist"` 全檔 33 處＝改前 33 處（無新增）；`check` 仍 `lambda: False`；行尾 LF、CR=0。
    (d) `evidence/o2-d-compile.txt`（做法為 Contract 所述 `compile()` 的檔案版 `o2-tool-compilechk.py.txt`，非 `-c` 單行）：中性檔名複本（sha256 `c9798604…7549`＝部署版）jython `compile()` 輸出 `COMPILE OK, chars=32322`（JLine cp65001 訊息為無害的主控台警告）。
    (e) `evidence/o2-e-stubtest.txt`：**24/24 檢查全過**，涵蓋案例 (i)-(vi)；`detect_stage`(733-747)／`run_flow`(748-776) 由 `common.py` 原始碼抽出執行；(i) 無 `region` 鍵且引數與現行相同；(ii) 探測接收者即傳入的同一 Region 物件、timeout=3、`similar`=0.967、action 回傳 Match（真值）、不點擊、ClaimFree＋GetRewardClick 跑、最終 `Complete market daily buy`、recover 恰一次；(iii) 探測 miss 後 `pic_click(region=同一物件, method=wait, sec=14, delay=3)`；(iv) 兩個 check 皆 False；(v) Failed→`No free items found.`、ClaimFree 不跑；(vi) 改前／改後函式在同一套 stub 下 7/7 筆呼叫序列逐字相同。（harness 首次執行因 Jython 不接受括號式 `exec` 失敗，改為 `exec x in env` 後重跑；屬測試工具修正，非受測碼問題。）
    (f) `GF2.py:306` `similar(0.967)`、`GF2.py:380` `Region(612,130,250,60)`，與 O1(5)(8) 記錄值逐字相同。
    (g) 原地改資料夾、未重打包 `.skl`；`evidence/o2-g-deploy-sha256.txt`：GF2.py post `c9798604…7549`／pre `35281708…b9b9e4`、png 部署＝evidence、`common.py` `fd26317e…0fec` 與改前相同（規則 5）。
    (h) 寫入順序依據為腳本步驟順序（`o2-tool-apply_o2.ps1.txt`：P1 前 java/javaw=0 → 驗證 py hash 等於改前複本 → 寫 png → 寫 py → P1 後=0），實際輸出（含首次因 LF/CRLF 中止、py 未寫入的那次）逐字貼於 `o2-g-deploy-sha256.txt`；mtime 不作順序證據（Copy-Item 保留來源時間）。後續 compile／stub 執行前後 P1 亦皆 0。
    工具腳本歸檔：`o2-tool-stubtest.py.txt`、`o2-tool-compilechk.py.txt`、`o2-tool-apply_o2.ps1.txt`。
    非阻擋風險（QA 建議明記）：①兩張已選中樣本皆為 bot 點擊後拍攝（游標停在分頁上），真實 H1 路徑游標在別處，hover 差異無證據；若探測因此假陰性，會退回 Region 內舊樣板 `wait`（選中分頁僅 0.534）→ 如實 Failed＝O3 RED 路徑，屆時可用該 Failed 截圖離線算新樣板分數判斷是 hover 或 S 過嚴。②O1(6) 合成測試依字面通過但幾何上驚嘆號（x836-862）與樣板（x620-830）不重疊；壓力測試覆蓋右緣 8 欄會掉到 0.918，驚嘆號光暈若延伸進樣板右緣約 6px 內探測會失效。③Detail 掃描另有 1 張同型難負樣本（`214615_P(1753839451945.png`，週期分頁選中 0.915），不改變 (5) 結論。④探測命中時 Detail log 無 `pic_click` 行（`Region.exists` 不記 log）；O3 判「探測跳過」路徑以 `run Enter_ItemTab` 與 `run ClaimFree` 之間無 pic_click 行為準，並確認 `GF2.py` mtime（00:29）早於該輪啟動時間。
    GREEN 條件：`covers: all-fix-disposition` 要等 F1（item「12→13」更正）與寫回落地後才算滿足。

- outcome: O3
  evidence: |
    **PARTIAL（2026-10-07 `/game-log-review gf2` 補入第一個部署後真實輪次的 log 證據；畫面證據缺，不判 GREEN）**

    樣本：2026-10-07 06:09:53～07:02:00 一輪（`GF2_Start`／`GF2_End` 各 1，0 Exception、0 `[pic_click][wait] Failed`），晚於部署（`GF2.py` mtime 2026-10-07 00:29:05）約 5 小時 40 分；Detail log 的路徑行為（兩個 `run` 之間無 `pic_click`）本身就證明這輪跑的是新程式碼。

    主 log（`0AutoLog\GF2_2026-10-07_Log.txt`，新紀錄在前，此處由舊到新）：
    `06:44:11 Market_Start` → `06:44:11 Market_Week free` → **`06:46:14 Market_Complete market daily buy`**（Week free 的成功分支，`GF2.py:320-321`）→ `06:46:14 Market_Daily free` → `06:46:37 Market_Complete market daily buy` → `06:46:37 Market_Buy List`。對照修復前 09-30～10-06 共 13 個 Market 區塊 Week free 13/13 `No free items found.`，這是第一次出現成功分支。

    Detail log（`Detail\GF2_2026-10-07_Log.txt`）Week free 區段逐行（由舊到新，只列非 Not Found）：
    - `06:45:49 [exist] Found 1753839239791.png`、`06:45:59 [wait] Found 1753839324111.png`（`MarketEnter()` 的品質甄選點擊）
    - `06:45:59 check ClaimFree`／`check Enter_ItemTab`／`unknown after recover, start from step 0`／**`run Enter_ItemTab`**／**`run ClaimFree`**（兩個 `run` 之間**沒有任何 `pic_click` 行**）
    - `06:45:59 [find] Found P(1753839451945.png) S: 0.9`（`ClaimFree` 的免費鈕，修復前每次都是 Not Found）→ `06:46:03 [wait] Found P(1753839451945.png)` → `06:46:07 [wait] Found 1753839474180.png`（確認鍵）→ `06:46:11 [exist] Found 1753837175128.png`
    - 對照 10-06 同一區段：`run Enter_ItemTab` → `[wait] Found 1783304109419.png`（舊路徑的點擊）→ `run ClaimFree` → `[find] Not Found P(1753839451945.png)`。

    **記錄實際走的路徑**：探測命中（`TabRegion.exists(…similar(0.967), 3)` 為真，跳過點擊）。另一條路徑（探測失敗後在 Region 內 `wait` 點真分頁）這一輪沒有被實際覆蓋，仍只有 O2(e) 離線 stub 測試代為驗證。
    **`Enter_ItemTab` 的 `[pic_click][wait] Failed`：無**（整輪 0 筆 wait-Failed）→ RED 條件未觸發。

    **未滿足的部分（為什麼不判 GREEN）**：verification 要求「若 Week free 實際領到東西，需要畫面證據（領取後畫面／免費鈕變化）並用 `Read` 開截圖逐字描述」。成功路徑沒有 `CapturePic`（只有失敗才截圖），Detail 目錄 06:4x 沒有任何截圖，所以目前只有 log 層證據（`find` 找到免費鈕、兩次 `wait` 點擊成功、走到 `Complete`），**沒有畫面證實遊戲內真的收到了東西**。補證方式：(1) 使用者在遊戲內確認 10-07 臻品禮包每周免費是否已領；(2) 下一個含 Market 的輪次（預期 10-07 晚上約 21:10）取第二個樣本（若該輪 Week free 回到 `No free items found.`，其 `ClaimFree` 失敗截圖可用 `Read` 開圖判讀是臻品禮包頁還是精品推薦首頁）。

    另：10-06 晚上（修復前）21:45:55 的 Week free `ClaimFree` 失敗截圖（`Detail\214555_P(1753839451945.png`）已開圖，畫面是精品推薦首頁（左側「品質甄選」有驚嘆號、沒有分頁列），與 item 事實 2 的 10-04 晚上～10-06 模式一致，是修復前的又一個樣本（不屬於 O3 判讀）。

    **使用者遊戲內回報（2026-10-07 12:4x，聊天訊息原文「weekly buy 有成功」）**：使用者在遊戲內確認 10-07 06:44 那輪 Week free 有領到（weekly buy 成功）。這是使用者本人的遊戲內觀察，**不是我用 `Read` 開的截圖**；它補上了「遊戲內真的收到東西」這個缺口，與 log 層證據（`find` 找到免費鈕、兩次 `wait` 點擊成功、走到 `Complete`）互相吻合。仍要注意：(1) 走的是「探測命中、跳過點擊」路徑，「探測失敗後點 region 內真分頁」那條路徑沒有被真實覆蓋（O2(e) 離線 stub 測試代驗）；(2) 這項證據算不算滿足 O3 verification 的「畫面證據」、能否判 GREEN，交 QA 執行後審核裁定，這裡不自行宣告完成；(3) 10-07 晚上輪次（約 21:10）仍可當第二個樣本。同一則訊息還說「本周派遣次數還是沒有領取」——那是另案（`todo-livingroom-dispatch-confirm-optional-wait`），本 Contract 不處理、不併入。

    **第二個部署後真實輪次（2026-10-07 14:2x `/game-log-review gf2`；中午輪 12:51:07～13:53:32，`GF2.py` 當天 12:46 另改了 `:409` 一行 LimitEvent 日期條件，與 Market 無關）**
    - 主 log：`13:32:36 Market_Start`／`Market_Week free` → **`13:35:06 Market_No free items found.`** → 同秒 `Market_Daily free` → `13:35:26 Market_No free items found.` → `13:35:26 Market_Buy List`（之後各 buy `not found` 為既有常態）。
    - Detail log（Week free，新→舊）：`13:34:53 run ClaimFree`、`13:34:53 run Enter_ItemTab`（兩個 `run` 之間**沒有 `pic_click` 行** = 已選中樣板探測命中、跳過點擊，與第一個樣本同一條路徑）→ `13:35:06 ClaimFree fail`。0 筆 `Enter_ItemTab` wait-Failed → RED 條件（分頁格內找不到臻品）未觸發。
    - **畫面證據（`Read` 開圖）**：`Detail\133505_P(1753839451945.png`（13:35:05，Week free 的 `ClaimFree` 失敗截圖）：商城「品質甄選」，上方分頁列「**臻品禮包**」被選中（橘色底線）、其餘 新手禮包／重逢禮遇／週期禮包／常駐包 未選；畫面可見範圍內「階梯禮包」好運禮袋·一 NT$165、二／三 未解鎖，「主題精選」各項皆標價，**第一屏沒有可見的免費項目**（沒有往下捲動，只能就這一屏描述）。→ 符合 verification 的「`No free items found.` 且畫面是臻品禮包頁 = 導航修好、當下沒有免費項目，不是 RED」。這與早上（06:44）已領到、使用者遊戲內確認成功相吻合（同一週的每周免費已被領走，所以中午輪沒有可領項目）。
    - Daily free 對照：`Detail\133525_P(1753839451945.png`（13:35:25）：週期禮包頁，「每日禮包」三項標價 NT$33／65／99，「每日補給箱」**已售罄**——當天每日免費已領，亦屬「當下沒有免費項目」。
    - 仍未覆蓋：「探測失敗、點 region 內真分頁」那條路徑（兩個真實樣本都是探測命中，該路徑只有 O2(e) 離線 stub 代驗）。
    - **現況**：O3 有兩個真實樣本——(1) 06:44 成功分支（log）＋使用者遊戲內確認有領到；(2) 13:35 `No free items found.` ＋ 臻品禮包頁截圖。仍**不自行宣告 GREEN／完成**：依 `/project-run` 步驟 4，需要把 Evidence 交回同一個 QA subagent 做執行後審核，由它裁定；使用者的遊戲內確認是聊天訊息、不是我開的截圖，這點留給 QA 判斷。
