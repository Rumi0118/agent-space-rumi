# nikke-20261025-evening-stall（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/nikke-20261025-evening-stall`，2026-12-19 轉入；狀態判定：完成（plan 內 outcome 皆 GREEN 或原資料夾帶 (done)）。
- 證據檔：`runtime/plan-evidence/nikke-20261025-evening-stall/`（10 個文字檔）。
- 未帶入：2 個圖片或超過 1 MB 的檔案，原件留在已封存的舊備份資料夾。
- 個資已換成佔位符。

---

# (done)nikke-20261025-evening-stall

起因：使用者 `/project-run`（2026-10-25 晚）「都記錄到專案，並用 /project-run 解決，記得依照修改流程處理」。範圍裁示：主要問題是 20:21 的第一個停止前進點；19:00–20:21 的窗內空轉為次要；其後 BackTitle 逾時 → ExitAPP → Reboot 救援循環不是修的對象（一開始不出錯就不需要 fallback）。

agent/PROJECT.md 本次不寫（無已查明的新陷阱）；若 O3／O4 查明需補，先 contract-amend 將其列為 target 再寫。

治理判斷（project-run §0.5）：沿用既有 repeatable 專案 `project/repeatable/game-automation/nikke/`，不新建專案目錄；`plans/` 只放本 Contract 與 evidence。

修改流程依 `sikulix-maintain-method/sop-default-fix-flow.md`，並受 `nikke/agent/AGENT.md` 規則 9（無 git）與規則 10（未經許可不改使用者程式碼，試驗另建新函式）約束；偵測截圖用完即拔（SOP 7.5）。

修訂記錄：QA 第 1 輪 REJECTED（10 項缺陷）後重寫——F4 事實更正、O3 scope 寫死總量、O4 空集合判定、O2 目標檔明指與前後雜湊、O4 改用快照＋逐行比對、環境前置入 verification、targets 補齊。

## Contract
objective: 把 2026-10-25 晚間 run 的 5 項發現完整記進 nikke 專案（items／STATE／PROCESS_LOG／USER-PROMPT），並以「另建新函式 → 單跑 → 自我迭代」處理其中有證據支撐成因的項目；查不明的只記「不能說」，不編因果；不寫「已修復」，除非實跑看到成功事件。
inherits: `sikulix-maintain-method/sop-default-fix-flow.md`；`commands/game-log-review.md` §2 規則 8（事實／不能說／待裁示）、規則 10（先找第一個停止點）；`commands/sikulix-maintain-checklist.md`
targets:
  - plans/(done)nikke-20261025-evening-stall/**（含 evidence/ 與各檔 `*.before.*` 副本）
  - project/repeatable/game-automation/nikke/items/todo-2026-10-25-evening-interceptionboss-backtitle-ark-lobby-stall.md（新建）
  - project/repeatable/game-automation/nikke/items/todo-frontlinebasegetheart-finish-never-increments-loop-exhausts-cap.md（追加）
  - project/repeatable/game-automation/nikke/items/todo-2026-10-20-recycleroom-1753454920453-failed-x10.md（追加）
  - project/repeatable/game-automation/nikke/items/todo-pvpchampion-fail-0831-f11.md（追加）
  - project/repeatable/game-automation/nikke/STATE.md
  - project/repeatable/game-automation/nikke/runtime/PROCESS_LOG.md
  - project/repeatable/game-automation/nikke/USER-PROMPT.md（逐字追加本次使用者原話）
  - <DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\Nikke.sikuli\Nikke.py（僅 O4 可能新增函式；既有行不改；**接進主流程的接線不在本 Contract 範圍，須使用者另行許可才會發生，未許可則不動**）
  - <DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\Nikke*Test.sikuli\**（暫時測試資料夾）
  - known-good 快照目錄（由 `<LEGACY-BACKUP-REPO>\work-script\sikulix-known-good\known-good.ps1 -Action snapshot -Script Nikke` 產生）
  - <DROPBOX-ROOT>\Game\Ankulua\0AutoLog\Detail\（僅診斷截圖輸出）
outcomes:
  - id: O1
    kind: audit
    statement: 逐項以主 log、Detail 截圖、原始碼核對晚間 5 項發現，分出「有證據的事實」與「不能說」，並定 disposition
    scope: 5 項發現，總計 checked = 5。F1 20:20:49 InterceptionBOSS 比對 1778831422925.png 失敗（主 log 第 132 行），20:21:05 `check fail skip` 後進 BackTitle，20:36:37 有 `203637_BackTitleBreak.png`（畫面內容待 Evidence 開檔描述確認）；F2 GetHeart 19:28:41～19:40:49（FailStreakBreak），計數檔 count=9 兩次皆為 9、零成功；F3 RecycleRoom 19:44:47～19:48:12，錨點 1753454920453／1753454523555／1753454475275 共 5 次 Failed，前一步為 Friend_SendGift（好友視窗是否未關待 Evidence 開檔描述確認）；F4 PVPchampion 錨點 1782454331501.png 共 4 次 Failed（20:00:46、20:02:44 為 targetOffset(4,62)；20:05:02、20:06:58 為 (169,77)），截圖 `200314_PVPchampion Fai.png`、`200727_PVPchampion Fai.png`，（同一錨點 05:03～05:09 亦有 4 次相同失敗，列為旁證）；F5 BuyDiamond（20:12:20）→ BuyJunk skip（20:15:14）無 log 2.9 分鐘
    verification: Evidence 採 CONTRACT.md 格式（`checked`／`enumeration`／`findings`）；enumeration 列 F1～F5 共 5 項、checked=5；每項含 (a) 主 log 行號與原文、(b) 引用截圖檔名並開檔描述畫面（F1 第一證據為 `203637_BackTitleBreak.png`）、(c) 回原始碼確認標籤印出條件與回傳值（附 Nikke.py 行號）；無截圖者明寫「沒有畫面證據」；每個 finding 有 disposition（fix／accept／defer）與理由，且 fix 者的「成因證據」須指明由 O1(c) 或 O3 提供
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 不論 disposition，F1～F5 皆寫入對應 item，每節含 `事實`／`不能說`／`待裁示`。F1＋F5 寫入新建 item；F2 追加 GetHeart item（用 todo-frontlinebasegetheart-finish-… 而非 done-frontlinebase-getheart-hang-fix-f13.md，因後者為已結案的 f13 記錄，F2 是同一未結案計數問題的延續）；F3 追加 RecycleRoom item；F4 追加 PVPchampion item。F1 新建而不追加既有 `todo-interceptionboss-*`／`todo-2026-10-22-backtitle-*`，因觸發點（方舟大廳＋BackTitle 不離開）與既有 item 的症狀（0/3 daily lock、08-31 失敗、商店畫面卡住）不同；新 item 內互相連結既有 item。STATE.md 與 PROCESS_LOG.md 各留本次一筆，USER-PROMPT.md 逐字追加
    verification: (1) 4 個 item 檔各可 grep 到「2026-10-25 晚」與三段標題 `事實`／`不能說`／`待裁示`，且 F1～F5 五項各自在檔內有一節（grep 5 項標記）；(2) 追加的 3 個既有 item、STATE、PROCESS_LOG、USER-PROMPT 共 6 檔：執行前副本存 `evidence/<檔名>.before`，記 SHA256；刪除新增區塊後 SHA256 須等於 before；(3) 新增行的行尾與該檔既有 LF／CRLF 行數較多者一致（以計數判定）；(4) 全部寫入文字不含「已修復」「已解決」「已驗證」；(5) 各檔控制字元（`[\x00-\x08\x0B\x0C\x0E-\x1F]`）0 筆
  - id: O3
    kind: audit
    statement: 查明 F1 成因：在方舟大廳時 BackTitle 為何不離開（點不到首頁鈕／畫面凍結／判斷圖不符）
    scope: Nikke.py 第 148～192 行（BackTitle）內所有 `.png` 引用，去重後共 22 張，checked = 22（以圖數計；2026-10-25 已以 regex `[0-9A-Za-z_]+\.png` 列出：1722239436497、1722239898793、1722239961798、1722240072317、1722240113492、1722240300991、1722240531432、1722240545412、1722241572375、1722241671321、1722257704285、1722857162228、1730607207757、1730859087358、1734404568608、1734404597138、1734405368431、1743225034086、1745540840596、1755663207856、1773153628191、Enter_chrome_BX303（第 163 行））。執行前須重跑腳本確認仍為 22，不符則走 contract-amend
    verification: Evidence 含 enumeration（22 張，行號＋檔名）、每張在方舟大廳畫面的 `exists` 結果（以新診斷函式單跑取得，不改 BackTitle）、診斷截圖檔名與開檔描述、單跑主 log 行；findings 每項有 disposition。前置：單跑前 `RemoteRun_lock.txt` 不存在、單跑後釋放（附 Test-Path 輸出）；改檔前後 SikuliX IDE 行程狀態（Get-CimInstance 輸出，不帶 `-r` 的 sikulix.jar java）。若無法在當下進入方舟大廳（排程 run 持鎖未釋放、需人工操作遠端機等 SOP「必須停下來問」情境），即 F1 disposition=defer 並回報，enumeration 仍列 22 張，不以推論補位
  - id: O4
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: fix 項＝O1 中 disposition=fix 且成因已有證據（O1(c) 原始碼核對，F1 另需 O3）者；對每個 fix 項另建新函式（不改既有函式本體）、單跑、自我迭代到實跑看到成功事件。disposition 為 accept／defer 者不處理。fix 項為 0 時，O4 以「0 項、附 O1 enumeration 為證」判 GREEN
    verification: 對每個 fix 項：(a) 新函式名與 Nikke.py 行號；(b) 單跑 log 與截圖證明成功事件，或失敗證據與下一輪迭代記錄；(c) 動手前以 `<LEGACY-BACKUP-REPO>\work-script\sikulix-known-good\known-good.ps1 -Action snapshot -Script Nikke -Date 2026-10-25` 產生快照，改後 Nikke.py 去掉新增函式區塊須與快照逐行 Compare-Object 為空；(d) 改檔前後 IDE 行程狀態（Get-CimInstance 輸出）、單跑前 lock 不存在後釋放（Test-Path 輸出）、`sikulix-maintain-checklist.md` 11 組逐組結果；(e) 結案前 `grep "#DBG\|#TMP" Nikke.py` 無輸出、偵測用 CapturePic 逐筆對得上 item 保留理由、暫時測試資料夾已刪或寫明保留期（SOP 7、7.5）；(f) 沒有實跑成功事件者，item 寫「未驗證」，不寫「已修復」
completion: all outcomes GREEN

## Evidence

### O1（audit）
checked: 5
enumeration: F1、F2、F3、F4、F5（主 log `Nikke_2026-10-25_Log.txt`，新→舊排列，行號為該檔行號）

findings:
- F1 第一停止點。(a) log：L134 `20:20:00 InterceptionBOSS_Start`、L133 `20:20:35 switch to:module`、L132 `20:20:49 Failed: 1778831422925.png`、L131 `20:21:05 check fail skip`、其後 L130 `20:36:38 ExitAPP_Start`；20:21:05～20:36:38 之間無任何 log 行。(b) 截圖：`202049_1778831422925.p.png` 與 `203637_BackTitleBreak.png` 已開檔，兩張皆為方舟大廳（左下有返回／首頁鈕），除時鐘（20:20／20:36）外相同。(c) 原始碼：InterceptionBOSS 1146 → EnterArk 781 → 點 1754626286606 → InterceptionBOSSin 1106–1144；BackTitle 148–192，15 分鐘逾時，離開條件須同時 `exists("1773153628191.png")` 與 `exists(Pattern("1722240300991.png").targetOffset(-328,61))`，否則 EnterGame＋約 20 個 `pic_click(...,"exist")`；逾時 `CapturePic _BackTitleBreak`→`ExitAPP()`。成因：未查明（為何點 1754626286606 後沒進攔截戰、BackTitle 為何不從方舟大廳回首頁，沒有證據）。disposition：defer，待 O3 在方舟大廳實測 22 張圖的 `exists`；O3 若無法進入該畫面則維持 defer。
- F2 窗內空轉。(a) log：L246 `19:31:59` 起至 L172 `19:40:49 FailStreakBreak`，`PeopleCheck fail` 24 次；另 L212 `19:34:49` 亦為 FailStreakBreak，共 2 次；計數檔兩次皆為 9、零成功。(b) 沒有針對此段的截圖證據。(c) 原始碼：FrontlineBase 742–780 於 753–754 連呼叫 `FrontlineBaseGetHeartNew2()` 兩次，計數僅在 True 步驟遞增。成因：未查明。disposition：defer（追加 GetHeart item，列待裁示）。
- F3 窗內空轉。(a) log：L167 `19:43:23 Friend_SendGift`、L166 `19:44:47 RecycleRoom_Start`、L164/L163/L162/L160/L159 共 5 次 Failed（1753454920453／1753454523555／1753454475275，19:45:19～19:48:08）、L158 `19:48:12 detect Enter_recycle_room`；前一步與 SendGift 之間 FrontlineBase 無 BackTitle（Nikke.py 763–778）。10-25 04:47～04:52（L523–L526）有同樣圖片失敗型態。(b) 截圖 `194519_1753454920453.p.png` 已開檔：好友視窗開著（30/30、發送上限 0/30、贈送鍵灰）蓋在基地大廳上。(c) 見上。成因：好友視窗為何沒關，未查明。disposition：defer（追加 RecycleRoom item）。
- F4 窗內空轉。(a) log：L148 `20:00:00 PVP_Champion`；L147/L146 `20:00:46`、`20:02:44` 錨點 1782454331501.png targetOffset(4,62) Failed；L145/L144 `20:05:02`、`20:06:58` targetOffset(169,77) Failed；之後 L143 `20:08:29 MoneyBuy_StartDaily`，無 Complete。(b) 截圖 `200314_PVPchampion Fai.png` 已開檔：競技場大廳，新人 ROOKIE 0/5、SPECIAL 2/2、CHAMPION ARENA「COMING SOON !」。錨點圖 1782454331501.png 開檔為「小組循環賽｜晉級賽｜冠軍爭霸賽」頁籤列（冠軍爭霸賽反白），與截圖大廳畫面不同。(c) 原始碼 PVPchampionCheck 819–840。旁證：同一錨點 04:xx～05:xx 亦 4 次失敗。成因：樣板過期或功能關閉，無證據可分辨。disposition：defer（追加 PVPchampion item）。
- F5 窗內空轉。(a) log：L139 `20:12:20 Buy_BuyDiamond`、L138 `20:15:14 Buy_BuyJunk skip`，間隔 2.9 分鐘無 log。(b) 無截圖（`exist` 探測無截圖，沒有畫面證據）。(c) 原始碼 BuyPVP 306：skip 路徑（`exists("1753858151233.png",14)` 為真）不印 log 即進 BackTitle()（326）；BuyDiamond 328 尾端另有 3 次等待＋GetRewardClick＋BackTitle。間隔的確切分配未查明。disposition：accept（僅記事實；是否補 log 屬待裁示）。
補充（範圍外，僅記一行）：23:43 查驗時排程 Nikke run 最後一行 log 為 23:33:18 `TribeTower_Enter: 0`，無 Nikke_End，GF2 持有 RemoteRun_lock；是否為另一次停住未查。

### O2（fix，audit_ref O1，covers all-fix-disposition）
- 寫入：新 item `items/todo-2026-10-25-evening-interceptionboss-backtitle-ark-lobby-stall.md`（F1、F5，各含 事實／不能說／待裁示）；追加節「2026-10-25 晚追加」：GetHeart item（F2）、RecycleRoom item（F3）、PVPchampion item（F4）；STATE.md 近期 log 摘要新增一列（10-25 晚）；PROCESS_LOG.md 新增一節；USER-PROMPT.md 逐字追加使用者原話三行。
- 驗證結果：(1) 4 個 item 各有「2026-10-25 晚」與 事實／不能說／待裁示 三段；F1～F5 五項各有一節（F1、F5 在新 item，F2～F4 在各追加節）。(2) 6 個被追加檔皆有 `evidence/<檔名>.before`（SHA256 見 `O2_before_hashes.txt`）：5 個追加檔「前綴位元組 SHA256 ＝ before」為 True（新增 835／407／858／742／874 bytes）；STATE.md 刪除新增列後與 before 全文相等（SHA256 39354A62…CAE1，與 before 相同）。(3) 行尾：三個 item 與 PROCESS_LOG 以 LF 追加（各檔 LF 為多數）；STATE、USER-PROMPT 以 CRLF（STATE 現 CRLF=165、單獨 LF=0）。(4) 新增文字不含 Contract 禁用的三個完成用語（以 regex 掃新 item 與各追加區塊，皆 0 筆）。(5) 6 檔控制字元 0 筆（掃描 5 檔＋STATE 為 CRLF 文字）。
- 說明：F2～F4 的 disposition 皆為 defer、F5 為 accept、F1 為 defer（待 O3），所以沒有「fix」disposition 項；O2 依 O1 要求「不論 disposition 皆寫入」完成。

### O3（audit，F1 成因）
- scope：Nikke.py 148–192 行 `.png` 去重 22 張，2026-10-25 23:4x 重跑 regex `[0-9A-Za-z_]+\.png` 確認仍為 22（與 Contract 清單一致）。enumeration（檔名@行號）：1773153628191@158、1722240300991@159、Enter_chrome_BX303@163、1722239898793@165、1722239961798@167、1722240072317@168、1722240113492@170、1743225034086@171、1722257704285@175、1722239436497@176、1722241671321@177、1745540840596@178、1755663207856@179、1734404568608@180、1734404597138@181、1722240531432@182、1722240545412@183、1722241572375@184、1730859087358@185、1730607207757@186、1722857162228@187、1734405368431@188。checked：22（enumeration 22 張全數列出）；每張在方舟大廳的 `exists` 實測 0／22，因前置條件不成立而 defer。
- findings：F1 成因查證 disposition＝defer。理由（前置條件不成立，依 verification 允許 defer）：2026-10-25 23:48:31 `RemoteRun_lock.txt` 存在（內容 `lock`），Get-CimInstance 顯示 java PID 13528 與 19800 皆在跑 `GF2.sikuli`（持鎖者為 GF2）；單跑須先 `Semaphore wait`，等待時間不可預期且會與排程搶鎖；遊戲目前亦不在方舟大廳（Nikke 排程 run 最後 log 23:33:18 `TribeTower_Enter: 0`）。未做任何以推論補位的結論；SikuliX IDE 狀態：上述 java 皆帶 `-r`，沒有不帶 `-r` 的 IDE 行程。
- 未改 Nikke.py。（**此為 2026-10-25 23:50 當時狀態；已被下方「O3 實測補記」「補記二」「修訂補記二」取代：其後 Nikke.py 新增 58 行＝2 個未接線診斷函式。**）

### O4（fix，audit_ref O1，covers all-fix-disposition）
- fix 項 0 個：O1 的 F1～F5 disposition 為 defer／defer／defer／defer／accept，沒有「fix 且成因已有證據」者（F1 成因待 O3，O3 defer）。依 Contract「fix 項為 0 時，O4 以 0 項、附 O1 enumeration 為證判 GREEN」：enumeration 見 O1（F1～F5，checked=5）。
- （2026-10-25 23:50 當時狀態，已被「修訂補記二」取代：其後新增 2 個診斷函式並做了快照比對。）沒有新增函式、Nikke.py 與各 Test 資料夾均未改動；無快照、無 #DBG／#TMP 新增。既有 #DBG（MissionSpeChallengeNew 的 `_MissionSpeChalPage`／`_MissionSpeChalNone`）屬 10-25 上午另一任務，不在本 Contract 範圍，保留原狀，等該 item 結案再拔。
- 沒有任何實跑成功事件；各 item 皆寫「未驗證、未處理」。

### 修訂補記（QA 執行後審核第 1 輪 REJECTED 後補）
- O3 checked 已改為 22（見上）。
- targets 外變更說明：`commands/game-log-review.md`（及其 `~/.claude/commands/` 副本）於 2026-10-25 23:30 被本 session 修改（新增規則 10「先找第一個停止前進的點」），依據使用者同晚更早的指示「記錄到 slash command／skill」，發生在本 Contract 起草之前，內容與本 plan 的 targets 無交集。該檔早於 Contract 起草、屬 `inherits` 來源（§2 規則 10），非本次執行的 target，不需 contract-amend。
- 補 O1(c) F3／F4：Evidence 中的 `Failed: <圖檔>` 標籤出自 `libs/common.py:400`（`[pic_click][wait][時間] Failed: 圖`，`pic_click` 以 wait 方式比對逾時時印出），不是 Nikke.py 內的標籤；回傳值未在本次逐行核對，不據此下結論。

### O3 實測補記（2026-10-26 00:23–00:53，單跑 NikkeArkProbeTest，新函式 `ArkLobbyProbeNew`）
- 先決條件：RemoteRun_lock 空閒、無 java、排程暫停。單跑啟動後遠端桌面一度連不上（00:25 `OpenRemote wait fail`、00:34 截圖 evidence/O3_probe_screen_0034.png 為 Chrome 遠端桌面轉圈）；BackTitle 00:46:48 `WhileForceBreak` 後回復，00:52:17 `in ark lobby: True`，00:52:59 `checked 22 hit 3`，lock deleted、`NikkeArkProbeTest_End`。
- checked：22（22 張逐張 exists，1 秒等待、預設門檻；log 在主 log `Nikke_2026-10-25_Log.txt` 00:52:20–00:52:59）；截圖 `Detail\005217_ArkLobbyProbe.png`＝方舟大廳（左下 返回／首頁鈕）。
- 命中 3 張：1722240531432（首頁鈕圖示 0.936，BackTitle L182 無 similar）、1722240545412（返回鈕 0.964，L183 similar 0.80）、1734404597138（X 圖示 0.833，L181 similar 0.90，實際門檻下不會點）。其餘 19 張 none，含兩張離開條件圖 1773153628191、1722240300991。
- disposition：F1 ＝ defer（現況無法重現，原因未解；再發生時以 BackTitleTraceNew 當下追蹤；見修訂補記二）。事實：現況下方舟大廳 BackTitle 的 L182/L183 會比對到首頁鈕／返回鈕；但 10-25 20:21–20:36 同畫面 15 分鐘沒離開，原因未解——「BackTitle 圖片在方舟大廳比不到」這個假設在現況被否定，10-25 當時為何沒點成功**未查明**（本次未記錄命中座標、也未驗證點擊後行為）。
- 未改動：BackTitle、主流程。Nikke.py 新增 `ArkLobbyProbeNew`（未接線）；`NikkeArkProbeTest.sikuli` 暫存測試資料夾已刪除（見修訂補記二）。

### O3 實測補記二（2026-10-26 01:54 重跑＋02:03 BackTitleTraceNew 追蹤）
- 01:54 重跑 ArkLobbyProbeNew：checked 22／hit 3，與前次一致，命中座標：首頁鈕 1722240531432 0.937 @(322,913)、返回鈕 1722240545412 0.964 @(251,914)、X 1734404597138 0.831 @(1732,65)（BackTitle 門檻 0.90 不會點）。
- 02:03 單跑新函式 `BackTitleTraceNew`（複製 BackTitle 一圈步驟並逐步記錄；不含逾時／ExitAPP）：EnterArk 後 loop1 離開條件 False/False → pre-EnterGame 1722238017424=True → EnterGame 返回 → 17 步中只有 1722240531432（首頁鈕）clicked（0.94，C:334,925）→ loop2（02:06:10）離開條件 1773153628191=True、1722240300991=True → 點擊並 break，回傳 True；全程約 1 分鐘（02:05:09→02:06:11）。`NikkeArkProbeTest_End`，lock deleted。
- 結論（僅限事實）：近似複製 BackTitle 的追蹤函式 BackTitleTraceNew 從方舟大廳可在 2 圈內離開（首頁鈕被點、回到標題畫面）；原 BackTitle 本體未直接實跑。10-25 20:21–20:36 同畫面 15 分鐘未離開**無法重現、原因未查明**；「圖片比不到」「BackTitle 邏輯缺陷」兩個假設在現況皆無證據。仍未排除：當時遊戲或遠端無回應（無證據）。
- disposition：F1 ＝ defer（O3 無 fix 項）；F1 維持「未驗證、無法重現」。
- 新增：Nikke.py `ArkLobbyProbeNew`、`BackTitleTraceNew`（皆未接線，診斷用）。


### 修訂補記二（QA 執行後審核 O3 實測 REJECTED 後補，2026-10-26）
1. **取代關係**：O3 first 段（defer、「未改 Nikke.py」）與 O4 段「沒有新增函式」為 10-25 23:50 當時狀態，已於各處加註被取代。最終 O3 結論＝F1 disposition **defer**（現況無法重現、原因未查明；待再發生時以 `BackTitleTraceNew` 當下追蹤）；與 O1 的 F1（defer）、item 待裁示 1 口徑一致。O3 finding 本身不是 fix／accept。
2. **BackTitleTraceNew 並非完整複製**：它未包含 BackTitle 內登入獎勵分支的 `GetRewardClick()`＋`1722239961798`／`1722240113492` 後續點擊、露西分支內 `1722857162228` 後續點擊，且多了 loop 前的 pre-EnterGame 探測（1722238017424／1722238042816）。因此只能說「近似追蹤函式 2 圈離開」，不能說原 BackTitle 可離開。
3. **不能說**：實測前遊戲曾經歷 ExitAPP／重啟（見 4），狀態與 10-25 20:21 不同；不能據此推論 10-25 當時的行為。
4. **單跑副作用（00:25–00:49，主 log）**：`OpenRemote wait fail`；`RunCMD Fail:C:\NIKKE_HMT\Launcher\nikke_launcher_hmt.exe` 約 13 筆；00:46:48 `BackTitle_WhileForceBreak`；之後 ExitAPP_Start／Fail、`RunCMD Fail:C:\Tools\Reboot.bat`、`CloseRemote fail`、`EnterGame RebootRemote`，00:49:19 `StartNikkeLauncherEnter`／00:49:23 `StartGame` 後恢復，00:52:17 才進方舟大廳。**00:23–00:52 該次單跑非「乾淨單跑」**：測試腳本先呼叫 `BackTitle()`，該段遇到遠端連不上而走完 15 分鐘逾時與 Reboot.bat／RebootRemote 救援（對遊戲電腦產生了重啟動作），我當時在 00:34 誤判為卡死，原擬強制結束被權限擋下，之後單跑自行恢復並正常結束。01:54 與 02:03 兩次單跑無此副作用（遠端連線正常）。
5. **O4(c)／(e) 證據**：快照 `D:\GameKnownGood\Nikke\2026-10-26_0021`（376 檔）；Nikke.py 快照 1613 行→現檔 1671 行，逐行 Compare-Object：刪除 0、新增 58（`ArkLobbyProbeNew` 第 1560 行、`BackTitleTraceNew` 第 1576 行，grep 確認僅 def、無呼叫）。BackTitle 本體與主流程未動；`#DBG` 僅 1186 行既有 MissionSpe 項。兩個診斷函式內的 `CapturePic`（`_ArkLobbyProbe`、`_BTTrace…`）**保留理由**：函式本身未接線、僅單跑診斷時才執行，未接進主流程故不產生常態截圖；若使用者裁示移除診斷函式則一併移除。
6. **暫存資料夾**：`NikkeArkProbeTest.sikuli` 先前一次刪除指令未生效，QA 指出後重新刪除，確認 `Test-Path` ＝ False。
7. **專案紀錄**：STATE.md 10-25 晚列與 PROCESS_LOG.md 已追加 O3 實測（執行前 before 副本：evidence/STATE.md.before2、PROCESS_LOG.md.before2，SHA256 見 evidence/O3_before2_hashes.txt）。