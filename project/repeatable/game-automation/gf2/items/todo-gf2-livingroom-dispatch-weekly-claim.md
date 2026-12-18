# gf2-livingroom-dispatch-weekly-claim（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/gf2-livingroom-dispatch-weekly-claim`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/gf2-livingroom-dispatch-weekly-claim/`（22 個文字檔）。
- 未帶入：5 個圖片或超過 1 MB 的檔案，原件留在已封存的舊備份資料夾。
- 個資已換成佔位符。

---

# gf2-livingroom-dispatch-weekly-claim

## Background（僅供閱讀脈絡，非 Contract 義務段落，不受 doctrine #7 凍結）

2026-10-09 使用者第三次回報「本週派遣次數」（`LivingRoom()` 的「收派遣次數獎勵」區塊）在遊戲內仍是失敗的，並給了遊戲內截圖：25/25，里程碑 5／10／15／25 四個圖示全部帶「!」（可領取、一個都沒領）。截圖存於 `project/repeatable/game-automation/gf2/runtime/evidence/2026-10-09-dispatch-guard-false/user-screenshot-weekly-dispatch-25of25.png`。

**project/ 治理判斷（`project-run` 步驟 0.5）**：本任務屬既有 repeatable 專案 `project/repeatable/game-automation/gf2/`，沿用該目錄、不新建；執行用 Contract 放 `plans/gf2-livingroom-dispatch-weekly-claim/`。前身 `plans/gf2-livingroom-dispatch-confirm-guard/`（2026-09-30 部署的 `exists` guard）的 O3 一直是 RED，本 Contract 不修改它，只引用。完整敘事與逐日樣本在 `items/todo-livingroom-dispatch-confirm-optional-wait.md`（含 2026-10-09 兩段追加）、`runtime/evidence/2026-10-09-dispatch-guard-false/`，本 Contract 只引用、不重述。

**一次處理一件事**：本 Contract 只處理「本週派遣次數里程碑領不到」。同日觀察到的其他症狀（Market 每周免費 O3 後審、`FinishBattle` 150 次上限、排程器 10-08 21:10 暫停、`GF2.py` commit／push）各自獨立，**不併入、也不假設與本案有因果關係**（方法論 5）。

**已知事實（O1 必須重新獨立核對，不採信自述）**：
- `GF2.py` 派遣區塊（現行約 229-242 行）：`EnterRewardPage()` 後以 `common.pic_click(Pattern("1764308797771.png").targetOffset(141,266), sec=10, method="wait", random_click=False)` 點「調度室」面板的「前往」鈕（`1764308797771.png`＝調度室標題文字 79×44）；接著 `exists(Pattern("1764309017387.png"), 5)` guard（`1764309017387.png`＝本週派遣次數標題文字 138×23）為真才 `pic_click(…targetOffset(357,52)…)`；為假只留 detail log＋（10-08 加的）`CapturePic("…_DispatchGuardFalse")`；之後**無條件**執行 `pic_click("1764694778770.png", method="exist", delay=3)`（領取）、`GetRewardClick()`、`BackTitle()`。
- 同一組 pattern＋`targetOffset(141,266)` 在 `GF2.py:189`（`EnterOperationsRoomPage`）與 `:206`（收資源任務迴圈）也有。**`:189` 是死碼**（全 repo 只有 `def`，沒有任何呼叫者，QA 第 1 輪 F2 核實）；`:206` 受 `CheckDailyFinish('GF2Send')` 日鎖保護，約每個遊戲日 1 次、且是「第一次拜訪、尚未收生產資源／過剩點數」的面板狀態，與 233 行（第二次拜訪）狀態不同，只能當**弱對照**。本 Contract 不動這兩行。
- guard 從 2026-09-30 部署起，前身 Contract Evidence 記到 10-06 為 12/12 為假、0 次為真，之後每輪 `LivingRoom()` 都沒有 `1764309017387.png` Found（O1(2) 重新普查）。**部署前**（09-28／09-29，前身 Contract Background）有 5 筆樣本：2 筆在 233 行後 `1764309017387.png` Found（進頁成功）、3 筆 Failed（Failed 是否因進頁失敗沒有畫面證據）。「同座標曾能進頁」是目前最強的線索，Ha（1px 邊緣）無法單獨解釋；09-30 前後是否另有遊戲端或面板狀態變化未知。
- **第一次有畫面的樣本**：2026-10-09 06:12:46 `…\061246_DispatchGuardFa.png`（宿主 1920×1080，含 Chrome 遠端桌面視窗框）。畫面是**每日訂單**頁（每日指標 0/13），不是調度室／派遣次數頁。離線比對 `1764308797771.png` 在該圖命中 (112,423)、分數 0.999；「前往」鈕本體約 x 121–423、y 670–712（中心約 (272,691)），鈕右上有橘色「!」(418,670)；offset (141,266) 換算落點約 (292,711)，是鈕**底邊緣**最後一列。**該圖是 guard 5 秒探測失敗之後才拍**，所以「點擊後至少 5 秒畫面仍是每日訂單」。
- 同一輪（06:12:41 點擊、06:12:46 guard 失敗、06:12:47 截圖）接著執行的無條件 `pic_click("1764694778770.png", method="exist")`（領取）在 06:12:51 Found。**推測**：它點到的是每日訂單頁的「領取」鈕，而非派遣里程碑；唯一證據是 06:12:51 的 `領取` Found，該時刻沒有截圖（不能證明當時畫面），也無證據顯示領到了什麼。無論如何，進頁失敗時現行無條件的 239 行會在非預期頁面上點「領取」。
- 使用者截圖檔案原生解析度 **2560×1600**（QA 第 1 輪 F1 以 `Read`／工具核實）。先前引用的「標題 x 78–355、y≈913；圖示 x 215／365／515／665、y≈985」是**縮圖（約 2000×1250）上的目視估值，不是原生座標**，原生座標需乘約 1.28，且全部要由 O1(5) 用工具讀檔案原生像素重新量，**不得以目視值作對照基準**。標題樣板 `1764309017387.png`（138×23，宿主座標）只涵蓋「本週派遣次數」六字、不含「25/25」，樣板與截圖尺度不同（樣板需放大）；既有 `targetOffset(357,52)` 指向「25」圖示的假設來自舊 UI，**未證實**。里程碑偏移「預期值」一律不在本 Contract 預設，以 O1 實測為準。

**成因假說（互相獨立、都沒有直接證據，O1 逐一記錄、不宣稱已證實）**：
- Ha：進頁點擊落在「前往」鈕底邊緣（y=711 對鈕 y 範圍到 712），1px 邊緣誤差未觸發。弱點：同 offset 的 206 行在第一次拜訪會成功、部署前 09-28／09-29 也有 2/5 進頁成功（O1(2)(3) 量化）。
- Hb：點擊發生在上一步（`1764433355552`／`1764433372881` 兩個獎勵彈窗關閉）之後太快、或當下仍有淡出動畫，被吃掉，沒有任何後續重試。
- Hc：頁面切換慢於 5 秒（guard 的等待）。弱點：06:12:46 畫面在 guard 失敗後（≥5 秒）仍是每日訂單。
- Hd（QA 第 1 輪 F3 新增）：第一次拜訪與第二次拜訪（233 行，已收生產資源／過剩點數、面板顯示 0/100、2/12000）的調度室面板狀態不同，「前往」鈕的位置或可點狀態改變；目前唯一的畫面是收取**之後**、正是失敗的那一刻，收取前面板長相沒有證據。若成立，Y=246 可能無效甚至在別的狀態下偏離（O1(4) 掃描其他幀量測）。
- 同日也不排除其他成因；本 Contract 的修法設計對 Ha／Hb 有效，對 Hc 靠重試前的狀態檢查吸收，對 Hd 只靠 O1 量測與 O3 畫面判斷，不宣稱已修。

**採用的設計方向**（O1 審計通過才進 O2；細節與數值以 O1 實測為準）：
1. 進頁點擊的 y offset 由 266 改為「鈕中心」（預期約 246，O1 量測後定案），**只改 233 行附近的這一處**，189／206 行逐字不動。
2. 進頁點擊加**有界「確認閘」重試**（群組 9：只增加確認機會次數，N 次都失敗仍不推進）。**重試是確認閘，不是成因修正**：Hb／Hc 都沒有直接證據，保留它的理由是成本低（最壞多一次點擊與 5 秒探測）、不放寬「必須確認標題存在才推進」的標準、且與 Ha 的偏移修正獨立；它是本 Contract 中最接近 fallback 的一項，已在此明寫並由 O1(7) 逐假說記錄。流程：點擊→`exists(標題, 5)`，為真跳出，最多 2 次；第 2 次點擊前先以裸 `exists(調度室樣板, 0)` 判斷，樣板已不在（可能第 1 次其實慢進頁，Hc）就不再點，改為再探測標題一次，避免白等 10 秒與新的 `[pic_click][wait] Failed`；2 次都沒進頁則走失敗分支（log＋截圖），**不再執行領取**。`method="wait"` 不降級（規則 8）。
3. 進頁成功後存證 `CapturePic`（本頁第一張宿主座標畫面），逐一點里程碑（偏移以 O1(5) 實測值為準，本 Contract 不預設），每個點完接 `領取`（`exist`）與 `GetRewardClick()`；**任一里程碑點擊的 `wait` 失敗就 `break`**（可能彈窗遮住標題或已離開該頁，不在錯頁面繼續點領取）；全部點完（或 break 後）再存證一張，作為規則 7 的「領取後畫面」。
4. 把現行無條件的 `領取`／`GetRewardClick()` 移進「進頁成功」分支，避免在錯頁面誤點。
5. 不新增樣板圖（「!」徽章與里程碑圖示樣板留待有宿主座標畫面之後另案）；不新增函式、不新增 fallback（`memory`：最小幅度）。

**範圍外、本 Contract 不處理**：Market 每周免費；`FinishBattle` 150 次上限；排程器暫停；`GF2.py` 使用者未 commit 的 WIP（`SpecialEndDate1` 等）與 Market／`<=`／既有 `CapturePic` 的未 commit 改動；`GF2.py` 的 git commit／push（`agent/AGENT.md` 規則 6：先問使用者，本次只授權用 `/project-run` 處理這件事，commit／push 結案後另行詢問）；遊戲內里程碑領取的確切機制（點一下直接領、還是先跳預覽再按領取）——使用者尚未回答，O1 不得假設，`pic_click(領取, exist)`＋`GetRewardClick()` 是對兩種機制都容忍的寫法，實際機制由 O3 的 before／after 畫面證據判定；**點到未達成或已領取的圖示會出現什麼（預覽、tooltip）同樣無證據**，列為 unknown（O1(6)）；`runtime/evidence/2026-10-09-dispatch-guard-false/065738_1781015492220.p.png`（06:57 的另一個彈窗畫面，屬另一症狀）**不在本 Contract 範圍、不引用**；執行本案時請使用者暫勿在遊戲內手動領取派遣里程碑（否則 O3 的 `_DispatchPageIn` 可能沒有「!」可對照）。

**執行順序與寫入範圍**：(i) 本 Contract 先**單獨 commit**（pathspec 只含本 `.md`，先 `git diff --cached` 確認 index 內沒有別的 session 的東西），之後才 commit 任何觸碰 `gf2/**` 或本資料夾 `evidence/` 的內容（I-1-1(b)）；(ii) 只寫入 `project/repeatable/game-automation/gf2/**` 與 `plans/gf2-livingroom-dispatch-weekly-claim/**`，**不寫其他路徑**（`TODO.md`／`llm-wiki`／`sikulix-maintain-method` 不動）；(iii) 遊戲 repo 不受 I-1 hook 保護，改動前整檔複本、完整 diff、`common.py` 與 `GF2.py` 的 sha256 一律存進 `evidence/`。

**離線工具的安全約束**：排程器 `game-scheduler.ps1` 的 `Test-GameRunning` 以 `java.exe`／`cmd.exe` 命令列 `-like "*GF2.sikuli*"` 判斷 GF2 是否在跑，所以離線 `Finder`／compile／stub 的**命令列與腳本路徑都不得含 `GF2.sikuli`／`GF2.bat`／`GF2.py`**（用中性名稱的複本，放 scratchpad）。**與 Market Contract 的差異（明記）**：該 Contract 規定「沒有任何 java／javaw 程序才執行」；本機目前有 PokeCard 的 `java.exe`（PID 19200／1988／20900／14088，命令列需於 O1 實際列出核對），那是另一個遊戲的 JVM，不會被 `GF2.sikuli` 比對命中、也不會因離線讀圖受影響，故本 Contract 的條件改為「**沒有命令列含 `GF2.sikuli` 的 java／cmd 程序（P1），且自身命令列為中性名稱**」；O1 要把這個條件的判斷與命令列輸出貼進 evidence。不用 Java 的量測（System.Drawing／PowerShell 像素分析）不受此約束。

## Contract        ← 執行前寫定，之後不得修改

objective: 讓 `LivingRoom()` 的「收派遣次數獎勵」在進頁點擊落在鈕中心並有界重試、進頁後逐一領取里程碑 5／10／15／25，且進頁失敗時如實存證並不再誤點錯頁面的「領取」；以真實排程輪次的前後畫面證明里程碑「!」消失或另有說明，並維持 `GF2.py:189`、`:206` 兩處同 pattern 呼叫逐字不變。

inherits: `project/repeatable/game-automation/sikulix-maintain-method/agent/PROJECT.md`（方法論1：註解只留一行指標；方法論3：先修精準度（偏移中心）、重試是「確認閘有界重試」不是加 timeout；方法論4：探測用裸 `exists()`；方法論5：本案與同日其他症狀分開；方法論6：此次不 commit，日後 commit 時用 HEAD 快照隔離；群組 9：有界重試不放寬「必須確認成功才推進」）、`project/repeatable/game-automation/gf2/agent/AGENT.md`（P1 GF2 不在跑才能改 `GF2.py`；規則 3 `pic_click` 是唯一點擊入口；規則 4 不即時連遠端——驗證只用離線截圖、離線 stub 與被動等真實排程；規則 5 `common.py` 專案內唯讀；規則 6 不 commit／push；規則 7 驗證要畫面證據；規則 8 不得把 `wait` 降成 `exist`）

targets:
  - project/repeatable/game-automation/gf2/**
  - plans/gf2-livingroom-dispatch-weekly-claim/**

> 註：實際修改的遊戲原始碼 `GF2.sikuli/GF2.py` 位於另一個 git repo（`<DROPBOX-ROOT>\Game`，`--git-dir=<GIT-DATA-ROOT>/game-automation.git`），不受本 repo I-1 hook 保護，僅文字聲明、不列入 `targets`；其改動前複本、完整 diff 存於 `plans/gf2-livingroom-dispatch-weekly-claim/evidence/`。

outcomes:
  - id: O1
    kind: audit
    statement: 動手前重新獨立核對修法前提：現行程式與 Background 一致、「同 offset 在別處成功率」與「233 行 guard 結果」兩組 log 基準可重現、進頁點擊的幾何（鈕範圍、落點、中心偏移）與使用者截圖的縮放比、里程碑偏移有離線量測依據、`GetRewardClick`／`pic_click`／`CapturePic` 語意讀過原始碼、新程式碼走過完整狀態矩陣（含耗時）行為正確、`sikulix-maintain-checklist` 11 組與 `agent/AGENT.md` 相關規則逐項判定。
    scope: >
      共 11 個子項，全數逐項核對並列出實際指令／檔案輸出，不得只憑印象或沿用 Background／item 檔陳述；與記載有出入需明確指出差異：
      (1) **程式與出現處**：重新 `Read GF2.py` 派遣區塊與 `EnterPage`／`EnterRewardPage`／`EnterOperationsRoomPage`（約 171-242 行）逐行核對 Background；用 `git --git-dir=<GIT-DATA-ROOT>/game-automation.git --work-tree=<DROPBOX-ROOT>/Game grep -n` 搜 `1764308797771`、`1764309017387`、`1764694778770`，列出每處行號與總數並分類「`.py` 活碼／`GF2.html`／`_archived/`」，確認活碼 `.py` 中 `targetOffset(141,266)` 恰為 3 處（189、206、233 附近）；另 `Grep` 全專案確認 `EnterOperationsRoomPage` 的呼叫者數（Background 記為 0＝死碼），回報實際數字；
      (2) **233 行 guard 結果普查**：從主 log 枚舉 **2026-09-28 起**（含部署前）每一個 `Get dispatch revenue reawrd`（**用它當錨點，不用 pattern＋offset 出現次數當 proxy**——該 pattern 被 189／206／233 三處共用），逐筆列出日期時間與進頁結果，**分成部署前（無 guard，以其後 Detail 截圖／`pic_click` 序列判定進頁成功與否，判定法逐筆寫明）與部署後（2026-09-30 起，以 Detail log 的 `dispatch confirm guard: not found` 留痕或 `1764309017387.png` Found 判定）兩組**，兩組各回報 N、進頁成功數、失敗數，並**同時計數兩種 log 字串**：舊尾「`dispatch confirm guard: not found within 5s, skip`」與新尾「`dispatch confirm guard: not found after 2 tries, skip`」（後者在部署前必為 0）；已歸檔日用 NAS `<NAS-SMB>\OldData\00 Old Game Log\Record\`（`game-log-query.ps1` 只讀本機約 2 天）；與前身 Contract Evidence 的「12/12」及 item 的追加對照，N 或比例有出入時在 evidence 更正；
      (3) **同 offset 在別處的成功率（Ha 的對照；189 不是對照）**：`GF2.py:189` 在 `EnterOperationsRoomPage` 內且**無任何呼叫者＝死碼**，不得當成功路徑或對照；`GF2.py:206`（收資源任務迴圈）是**弱對照**——每遊戲日僅一次（`GF2Send` 鎖）、發生在第一次拜訪調度室、其後 `sleep(5)`，與 233 行（第二次拜訪、已領產出、面板 0/100、2/12000）狀態不同（Hd），不等價。同一批 log 日期內枚舉 206 每次點擊後是否進到調度室頁（以其後 `pic_click("1753837787588.png", …)` 之 Found／Not Found 與 `Get operations room reawrd`／`force break` 訊號判定；206 在迴圈內單輪最多 4 次，逐次列出），回報「進頁成功 / 嘗試」；並把結果與 (2) 部署前／後兩組對照，明寫這對 Ha（鈕底邊緣）與 Hd（兩次拜訪狀態不同）是支持還是削弱，**不得只下結論不給數字**；
      (4) **進頁點擊幾何（宿主座標，離線像素量測）與其他幀掃描**：用 `061246_DispatchGuardFa.png` 量「前往」鈕的實際左／右／上／下邊界（回報像素座標與量法），計算 `1764308797771.png` 的實際命中位置與中心、offset (141,266) 的落點，與鈕中心的偏移；回報「候選新 offset」並驗證新落點離四邊至少 15px；同時用 `Read` 開該圖逐字描述畫面（是每日訂單頁、「前往」鈕與「!」徽章位置）；**另掃描其他含調度室面板的幀**（`Detail\` 與 NAS `Record\Detail\` 中、時間上接近任一 `Get dispatch revenue reawrd` 的截圖，以及 `evidence/` 內所有圖；掃描法寫明並列出掃到的檔名與張數），量同一鈕的位置是否隨拜訪次序／面板狀態變動（Hd）；若只有這一張幀有證據，明寫「僅單幀，Hd 未能檢驗」；
      (5) **縮放比與里程碑偏移**：先用 `Read` 讀 `user-screenshot-weekly-dispatch-25of25.png` 並以工具量其**原生像素尺寸**（預期 2560×1600；縮圖目測的座標不採用），再做離線多尺度比對：以 `1764309017387.png`（138×23）**放大 0.5–3.0 倍、步距 ≤0.02**（TM_CCOEFF_NORMED 等效）對使用者截圖比對，回報最佳尺度、原生像素座標、分數與第二名，並核對標題樣板是否只涵蓋「本週派遣次數」六字；把使用者截圖的里程碑圖示位置（工具讀原生像素）換算成**原生像素偏移**與**宿主座標偏移**（換算比＝宿主樣板／截圖樣板的最佳尺度，寫出換算式），回報各里程碑圖示的實測偏移與其容許誤差（圖示半徑換算到宿主座標）；與既有 (357,52) 對照，**本 Contract 不預設任何偏移值**；若最佳分數 <0.6 或尺度不唯一，如實回報「縮放比未能解決」，**此時 O2 的里程碑領取部分不得硬編偏移**，改依 O2 statement「條件」處置；
      (6) **語意讀原始碼**：讀 `common.py` 的 `pic_click`（簽名、`region`／`random_click`／`delay` 參數、`exist`／`wait` 兩分支、`CapturePic` 觸發條件、**`wait` 失敗與 `exist` 找不到各回傳什麼值——O2 的 `break` 條件依賴此**）、`CapturePic`（約 199-215 行：名稱含 `_` 時前綴保留、**取前 22 字元**＝`HHMMSS_`＋最多 15 字；`DispatchPageIn` 與 `DispatchClaimed` 在內不被截斷，`DispatchGuardFalse` 被截成 `…DispatchGuardFa`）、`GetRewardClick`、`BackTitle` 的實作，回報它們在「里程碑點完後出現獎勵預覽／已領取提示框」兩種情形下會做什麼；**遊戲內行為本身無證據**（領取機制、點到已領取／未達成圖示會出現什麼提示或 tooltip），明列為 unknown，由 O3 畫面證據補；
      (7) **假說帳本**：把 Ha／Hb／Hc／Hd 各自的證據與反證逐條寫進 evidence（Hc 用 06:12:46 截圖「guard 5 秒後仍是每日訂單」計算至少過了多久；Hd 引用 (3)(4) 的結果），並逐假說註明「O2 的哪一段對它有效、哪一段無效」；明寫「四個假說皆無直接證據、有界重試是確認閘而非成因修正」，**不宣稱成因已證實**；
      (8) **新程式碼狀態矩陣手算（含耗時）**：對下列 8 格逐格手算（點擊次數、`exists` 呼叫、`pic_click` 呼叫序列、`CapturePic` 呼叫與檔名、log、是否執行領取／`GetRewardClick`、是否進入 `BackTitle`、**總耗時＝依各 `sec`／`delay`／`exists` 逾時加總的最短與最長值**）：A 第 1 次進頁成功；B 第 1 次失敗（調度室樣板仍在）第 2 次成功；C 2 次都失敗；D 第 1 次其實慢進頁（第 2 次迴圈進入前 `exists(調度室樣板,0)` 為假→不再點擊、改探測標題 5 秒→為真→進入里程碑）；E 同 D 但標題探測仍為假→走失敗分支（log＋`_DispatchGuardFalse`）；F 進頁後某次里程碑 `wait` 失敗→`break`，之後仍存 `_DispatchClaimed`（顯示部分結果）且不執行該次的領取；G 點到已領取圖示出現預覽（領取 `exist` 找不到、`GetRewardClick` 之後）；H 四個皆已領取。**每個里程碑在沒有任何彈窗時約空等 `sec=10`＋`sec=14` 等待（四個合計約 108 秒），這個成本要被算出並與外層逾時比較**：外層逾時以 `game-scheduler.ps1` 與 `GF2.py` 現有 timeout 設定的原始碼讀值為準，O1 寫出實值與「最長耗時是否超過」的結論，超過則列為 finding 並在 O2 前處理，不得略過。接受或需修的邊角寫進 findings；
      (9) **寫入窗口與 WIP**：`git status` 一律用 `--git-dir=<GIT-DATA-ROOT>/game-automation.git --work-tree=<DROPBOX-ROOT>/Game`；列出 `GF2.sikuli/GF2.py` 現有未 commit 變更（使用者 WIP、Market、`<=`、既有 capture）的行位置，確認本次要動的區段（派遣區塊約 229-242 行）與其重疊情況（與 238 行既有 capture 重疊，要明寫處理方式）；P1：列出 `Get-CimInstance Win32_Process` 的 java／javaw／cmd 完整命令列，判斷是否含 `GF2.sikuli` 或 `GF2.bat`；把**改動前 `GF2.py` 整檔複本**與其 sha256、`common.py` sha256 存進 evidence；
      (10) **離線工具條件**：依 Background「離線工具的安全約束」判斷並貼出命令列證明。**優先用不含 Java 的像素分析**（PowerShell／System.Drawing）；若需 `Finder` 多尺度比對才用 Jython（沿用 `plans/gf2-market-weekfree-tier-selected-check/evidence/o1-tool-matchn5.py.txt` 的做法）。使用 Java 時：開跑前列出現有 java 程序的 PID 與完整命令列（記下 PokeCard、Ankulua 各 PID）、確認沒有命令列含 `GF2.sikuli`／`GF2.bat` 的 java／cmd 程序；工具程序是**短命單次 JVM**、命令列為中性名稱；跑完後再列一次 PID 與命令列，證明原有 PID 不變（不聲稱「不影響其他 JVM」，只報告前後比對的事實）；回報實際用的工具；
      (11) **規則與清單核對**：逐組過 `commands/sikulix-maintain-checklist.md` 11 組，每組寫「適用／不適用＋一句依據」不得跳過（群組 1 註解紀律適用，其第 3 點「修復索引表」不適用——本案不新增 `GF2.py` 修復索引表；2 `check` 不適用（非 FLOW 步驟）；3 先修精準度（偏移中心）適用；4 探測用裸 `exists` 適用，無 `region=`；5 與同日其他症狀分開適用；6 延到 commit 時才適用要說明；7 不適用（不是使用者範例）；8 不適用（不合併 state）；9 有界重試適用，且重試明寫為確認閘；10 不適用（非跨帳號）；11 不適用（各 click 目標不同且皆真點擊））；核對 `agent/AGENT.md` P1／P2／P3 共 3 項檢查＋硬性規則 1-8 共 8 條＝11 項，逐項寫「適用／不適用＋依據」（規則 2：本次不動 `GF2.py` 檔尾任務切換註解區塊；規則 3：新增的點擊皆走 `pic_click`；規則 5：記錄改動前 `common.py` sha256，O2 驗證改動後不變；規則 6：本次不 commit；規則 8：沒有任何 `wait` 被降成 `exist`）。
    verification: (1)-(11) 均需列出實際指令輸出作為依據。checked 需回報「11/11 子項全數核對」，且 (2) 回報部署前／後兩組「N/N 次 `Get dispatch revenue reawrd`」與兩種 log 字串各自計數、(3) 回報「成功 / 嘗試」及 189 呼叫者數、(8) 回報「8/8 格」與總耗時／外層逾時結論、(11) 回報「11/11 組清單＋11/11 項 AGENT.md 檢查與規則（P1-P3＋規則 1-8）」。
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: >
      只改 `GF2.py` 派遣區塊（約 229-242 行），把現行第 233 行的進頁點擊至第 240 行 `GetRewardClick()` 之間改成下列結構（`<Y>`、`<DX1..4>` 為 O1(4)(5) 定案值；pointer 註解依群組 1 只留一行 `# plans/gf2-livingroom-dispatch-weekly-claim（2026-10-09）：進頁重試＋里程碑領取`，程式碼內不另加說明註解）：
      ```python
      entered = False
      for _try in range(2):
          if _try == 1 and not exists(Pattern("1764308797771.png"), 0):
              entered = exists(Pattern("1764309017387.png"), 5)
              break
          common.pic_click(Pattern("1764308797771.png").targetOffset(141,<Y>), sec=10, method="wait", random_click=False)
          if exists(Pattern("1764309017387.png"), 5):
              entered = True
              break
      if entered:
          common.CapturePic(str(time.strftime('%H%M%S'))+"_DispatchPageIn")
          for dx in (<DX1>, <DX2>, <DX3>, <DX4>):
              if not common.pic_click(Pattern("1764309017387.png").targetOffset(dx,52), sec=10, method="wait", random_click=False):
                  break
              common.pic_click("1764694778770.png", sec=10, method="exist", delay=3)
              GetRewardClick()
          common.CapturePic(str(time.strftime('%H%M%S'))+"_DispatchClaimed")
      else:
          common.write_log("[LivingRoom] dispatch confirm guard: not found after 2 tries, skip", "detail")
          common.CapturePic(str(time.strftime('%H%M%S'))+"_DispatchGuardFalse")
      ```
      其後 `BackTitle()`／`savelog 'Operations room end'` 與 229-232 行（含 230 行 `if not exists(...): BackTitle()`、`EnterRewardPage()`）、243 行以後**逐字不動**；`GF2.py:189`、`:206` 兩處 `targetOffset(141,266)` **逐字不動**；`method="wait"` 全部保留、無任何降級；第 238 行既有 `_DispatchGuardFalse` 截圖保留（該行既有的指標註解逐字保留）；log 字串前綴 `[LivingRoom] dispatch confirm guard: not found` 沿用、尾端改為 `after 2 tries, skip`。第 2 次迴圈進入前的 `exists(調度室樣板, 0)` 是裸探測（群組 4），目的是第 1 次其實慢進頁時不要在新頁面上誤點，**重試整體是確認閘、不是成因修正**。**條件一**：若 O1(6) 證明 `pic_click` 的 `wait` 失敗**不回傳可判斷的假值**，則 `if not common.pic_click(…): break` 改為每次里程碑點擊前以裸 `exists(Pattern("1764309017387.png"), 0)` 判斷、為假就 `break`，並在 evidence 記錄改用的理由。**條件二**：若 O1(5) 回報「縮放比未能解決」，則 `for dx in (…)` 里程碑迴圈**不寫入**，改為只留 `CapturePic(_DispatchPageIn)` 與原有單一 `targetOffset(357,52)` 點擊＋`領取`＋`GetRewardClick()`（即只修進頁與存證），並在 findings 記 `defer` 里程碑偏移，待 `_DispatchPageIn` 的宿主座標畫面出現後另案。**條件三**：若 O1(8) 的最長耗時超過外層逾時，先在 findings 處理（縮小迴圈範圍或另案），不得照原結構寫入。
    verification: >
      (a) 以改動前整檔複本對現行 `GF2.py` 做逐行 diff（`diff --strip-trailing-cr`，該 repo `core.autocrlf=true`），完整 diff 存 evidence：只出現派遣區塊的 hunk，使用者 WIP（`SpecialEndDate1` 等）、Market、`<=` 改動逐字保留；
      (b) `git grep`／`Grep` 確認 `targetOffset(141,266)` 在 `.py` 活碼中恰為 2 處（189、206 行逐字未變）；`method="wait"` 無降級（`method="exist"` 全檔計數與改前相比持平：原本無條件的 1 處領取 `exist` 移入迴圈內，淨增 0）；
      (c) 語法檢查：`java -cp "<…SKL\sikulix.jar>" org.python.util.jython` 對中性檔名複本做 `compile()`（命令列不含 `GF2.sikuli`／`GF2.bat`／`GF2.py`；O1(10) 的 PID 前後比對一併適用）；
      (d) **離線 stub 行為測試**（中性檔名；以 jython 從改後 `GF2.py` 以行範圍切出派遣區塊所在 `LivingRoom` 片段後 `exec`，stub `exists`／`pic_click`／`CapturePic`／`write_log`／`GetRewardClick`／`Pattern`，並記錄呼叫序列），**涵蓋 O1(8) 矩陣全部 8 格 A–H**，每案例列出實際呼叫紀錄與預期：A（`pic_click(…<Y>…)` 1 次、里程碑 4 次、`CapturePic` 2 次、無 `write_log`）、B（進頁點擊 2 次）、C（進頁點擊 2 次、無里程碑／領取、`CapturePic` 僅 `_DispatchGuardFalse`、有 `write_log`、仍走 `BackTitle`）、D（進頁點擊 **1 次**、第 2 次迴圈只多一次標題 `exists`、進入里程碑）、E（進頁點擊 1 次、走失敗分支）、F（`break` 後無後續里程碑點擊、仍有 `_DispatchClaimed`）、G、H 依 O1(8) 結論；
      (e) `GF2.py` 的 `<Y>`、`<DX1..4>` 與 O1(4)(5) evidence 記錄值逐字相同；
      (f) 部署：原地改資料夾、不重打包 `.skl`；改後 `common.py` sha256 等於改前（規則 5），`GF2.py` 的 sha256 與完整 diff 存 evidence；
      (g) **P1 窗口**：P1 檢查（無命令列含 `GF2.sikuli` 或 `GF2.bat` 的 java／cmd 程序）與寫入在同一個命令序列內連續完成，寫入後再確認一次，並貼出指令輸出；
      (h) 同步更新 `STATE.md`、`items/todo-livingroom-dispatch-confirm-optional-wait.md`、`runtime/wait-click-fails.md`、`runtime/PROCESS_LOG.md`，並將使用者本次原文逐字 append 到 `project/repeatable/game-automation/gf2/USER-PROMPT.md`，逐一核對確實已更新（O3 未 GREEN 前不得改寫成「已修復」措辭）。
  - id: O3
    kind: fix
    audit_ref: O1
    covers: real-run-verification
    statement: >
      部署後第一個含派遣區塊的真實排程輪次，Detail／主 log 與截圖顯示：(a) 進頁成功時 Detail 出現 `…_DispatchPageIn` 截圖（本頁第一張宿主座標畫面）、4 次（或條件分支下 1 次）里程碑點擊的 `[pic_click]` 行與 `…_DispatchClaimed` 截圖；(b) `…_DispatchClaimed` 畫面里程碑「!」消失（或有「已領取」標記），且與 `…_DispatchPageIn` 畫面前後對照；(c) 進頁失敗時 Detail 出現 `_DispatchGuardFalse` 截圖（檔名被截為 `…DispatchGuardFa`）並**沒有**後續的領取誤點；(d) `LivingRoom()` 整體正常跑完、無新增 `WhileForceBreak`／`RunCMD Fail`／非預期 `[pic_click][wait] Failed`。依賴下次真實觸發，尚未發生前維持 RED、誠實記錄；各局部證據（例如只有進頁成功、里程碑畫面沒變）分段記錄，不合併成單一敘事。**「未能判定」的定義**：該輪缺少 `_DispatchPageIn` 或 `_DispatchClaimed` 任一張畫面、或 `_DispatchPageIn` 已無「!」（例如使用者先手動領過）時，該輪記為「未能判定」，**既不計入 GREEN 也不計入 RED**。
    verification: >
      取部署後第一個真實輪次，列出該輪 Detail log 派遣區段逐行摘錄、截圖檔名與時間戳，並用 `Read` 開 `_DispatchPageIn`、`_DispatchClaimed`（或 `_DispatchGuardFalse`）逐字描述畫面（規則 7：不得只憑 `Found` log）；記錄實際走的分支（第幾次進頁成功／失敗），以及領取機制（點一下直接領，還是先預覽再按領取）由畫面推得的結論；對照使用者遊戲內回報（若有）；畫面證據不足時只寫「log 顯示流程走完，結果未確認」，不得升級為「已驗證」；GREEN 條件是 **（畫面證明里程碑已領取，且連續至少 2 個含派遣區塊的真實輪次無錯誤）或（使用者遊戲內確認）**；連續輪次中出現「未能判定」的輪次不計入連續計數，也不中斷計數。

completion: all outcomes GREEN

## Evidence        ← 執行中／後才填

> 證據檔皆在 `plans/gf2-livingroom-dispatch-weekly-claim/evidence/`。QA 核准時的 S1–S4 建議：S1（header 樣板不在派遣頁命中）見 `o1-5b-header-on-dispatch-page-scan.txt`；S2 舊 238 行註解保留於新 else 的 CapturePic 行；S3 預期等待見 `o1-report.md` (8)；S4 STATE 已加「等待排程器恢復」。

### O1（audit）— 11/11 子項（報告：`o1-report.md`）
- (1) 活碼 `targetOffset(141,266)` 原為 189／206／233 三處，`EnterOperationsRoomPage` 呼叫者 0；(2) 守衛前 5 錨點（找到 2、失敗 3）、守衛後 18 錨點（17 舊尾、1 unknown、0 新尾），自 09-28 23:02:39 起 20 次失敗、1 次 unknown、0 次成功，檔：`o1-2-*.txt`；(3) 206 逐次 19 次點擊中 11 次接 Found（失敗 8 次＝兩組 4 連點，與「沒東西可領」混淆），檔：`o1-3-*.txt`；(4) 4 幀幾何一致、前往鈕 x122..421 y670..710、現落點 (292,711) 在邊緣、候選 Y=245（上下各 20px），Hd 僅失敗幀、無法檢驗，檔：`o1-4-geometry-4frames.txt`；(5) 標題縮放 1.78 唯一（score 0.94247）、DX=31/139/247/355、dy=49，檔：`o1-5a/b/c-*.txt`、`crop-milestones.png`；(6) pic_click／CapturePic／GetRewardClick／BackTitle 語意與領取機制 unknown；(7) 假說帳本無直接證據；(8) 8 格矩陣 8/8，最壞 ≈+81s，無外層逾時；(9) WIP 與 238 行重疊、sha256＋改前複本；(10) PID 前後（java 19200／1988／20900／14088 與 cmd 20196／4352 不變，無含 GF2.sikuli／GF2.bat 的程序）；(11) 清單 11/11 組＋AGENT 11/11 項。
- 與記載差異：Contract 範例碼 里程碑 dy=52，實測為 49，O2 採 49。
- 離線工具：縮放比對用自寫 PowerShell／System.Drawing NCC（`nccscan.ps1`，非 Java）；7-Zip 只用 `l`／`x`，不執行 SFX。

### O2（fix）
- (a) 完整 diff：`o2-diff-vs-pre-edit.txt`（僅派遣區塊 hunk，使用者 WIP 其餘逐字保留）；(b) `targetOffset(141,266)` 在 189／206 兩處逐字不動；`method="exist"` 全檔 34→34、`method="wait"` 91→91；(c) 語法：Jython 2.7.1 `compile()` OK（重跑版命令列不含 GF2.*；O2 當下第一版 compile／stub 的命令列曾含 `GF2.sikuli\GF2.py`，當時排程器暫停、前後 P1 為 0 筆，更正見 `o2-p1-before-after.txt`）；(d) stub 9 案（7 獨立分支＋2 alias）（`o2-stubtest.py`、`o2-stubtest-output.txt`）：A 進頁 1 次＋里程碑 4 次＋2 張 Capture；B 進頁 2 次；C 進頁 2 次、無領取、僅 GuardFalse、有 log、仍 BackTitle；D 進頁 1 次、標題探 2 次；E 進頁 1 次、走失敗分支；F 第 2 次失敗即 break、無後續里程碑、仍存 Claimed；G／H 程式碼無獨立分支（同 A 序列），遊戲內反應 unknown；(e) `Y=245`、`DX=31/139/247/355`、`dy=49` 與 O1 一致；(f) 原地修改、`common.py` sha256 仍為 `FD26317E…0FEC`，`GF2.py` 改前 `019539A0…A2E9`；(g) 寫入前後 P1 檢查（含完整命令列比對）皆 0 筆（O2 當下輸出未留存，以重跑記錄 `o2-p1-before-after.txt` 補證）；(h) STATE／item／`wait-click-fails.md`／`PROCESS_LOG.md`／`USER-PROMPT.md` 已更新，措辭維持「尚未驗證」。
- 審核補強（QA 第 3 輪）：D7 He 時間相關性與 O3 判讀預案見 o1-report.md (7)；D1／D2 stub 已重寫為逐案計數＋預期 PASS／FAIL（獨立分支 A–F＋F1 共 7，G／H 為 A 的 alias）；D3 見 o2-p1-before-after.txt（含第一版 argv 含 GF2.py 路徑的更正）；D4 見 o1-1-grep.txt、o1-8-scheduler-lines.txt；D5 見 o1-4-geometry-4frames.txt 檔頭；D6「連續 20/20」改為「20 次失敗、1 次 unknown、0 次成功」。
- findings：失敗分支不再順帶點 `領取`——每日訂單由 `GetReward()`（~618–625）領取，判定無害；2 次重試是確認閘，不是成因修正。

### O3（fix）— RED
- 尚無部署後的真實排程輪次（排程器 10-08 21:10:56 暫停）。依賴下一個含派遣區塊的輪次產出 `_DispatchPageIn`／`_DispatchClaimed`（或 `…DispatchGuardFa`）畫面；在此之前不宣稱已修復。若該輪 `_DispatchPageIn` 已無「!」（例如使用者先手動領過），記為「未能判定」。
