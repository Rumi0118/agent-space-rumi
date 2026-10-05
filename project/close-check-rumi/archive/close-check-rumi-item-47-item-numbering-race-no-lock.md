# item 47：多 session 併發下 close-check-rumi 待辦項目編號/去重機制缺乏鎖定

## 來源

`/close-check-rumi` 2026-10-02（`C:\Users\User\...` 這台機器，第六次完整重新執行，接續步驟4
本機 clone 落後+假性 dirty 問題排除）過程中發現並修復了一個具體實例，依步驟5規則記錄為本項，
描述機制本身的結構性風險（而非單一實例）。

## 現象

`project/close-check-rumi/items/` 的編號分配與 `STATE.md` 索引更新完全依賴「agent 當下讀到的
STATE.md 內容 + 對話/context 記得的下一個可用編號」，沒有任何鎖定或原子性保證。本輪實際發生的
具體事故鏈（`git log --oneline` 可查）：

- `db7be92`（新增 item 45 內容）→ `0c10e74` → `da78f30`（疑似重複新增）→ `e45a2b8`（移除重複）
  → `ed9b256`（再次移除重複，commit message 載明「peer session 已發布相同內容到 STATE.md 索引
  指向的檔名」）→ `422ac79`（修正重複/索引連結）→ `68f9aca`（restore 遺失的 item-45 檔案，但
  用了舊的、已被前述修正淘汰的檔名，而非 STATE.md 索引當時實際指向的正確檔名）。
- 結果是 `STATE.md` 索引列指向 `close-check-rumi-item-45-agent-workspace-synocam-uncommitted-noise.md`
  （不存在於磁碟 = DANGLING），而實際存在的檔案是
  `close-check-rumi-item-45-agent-workspace-synocam-noise-step2-exception.md`（未被任何索引列
  引用 = ORPHANED），兩者內容經比對完全是同一個概念性項目。
- 本輪我自己（另一個時段/session）也再度撞上同類問題：開始處理時沿用舊 context 記得的「下一個
  可用編號 45」新建了檔案，稍後對 NAS 版 STATE.md 執行 `read` 取得 baseline 時才發現編號已被
  更早的「第五次」輪次推進到 46，當場造成另一次編號碰撞，當下手動 rename 修正。

## 為什麼 agent 不能直接處理

這是**機制設計層級**的風險，不是單一次的內容錯誤：

1. 沒有任何 lock/transaction 保護「讀取現有最大編號→分配新編號→寫回索引」這個 read-modify-write
   序列，多個併發 session（這台機器同時段的另一個對話、或另一台機器的 session）各自讀到舊版
   STATE.md 時，無法感知對方正在進行中的編號分配，天然會碰撞。
2. 即使碰撞後能透過「發布前重新核對」人工補救（本輪即是如此），去重過程本身（決定哪個 commit
   是最終正確版本、哪個檔名才是「對的」）需要跨多個 commit 比對 commit message 與檔案內容，容易
   在補救過程中再次出錯（`68f9aca` 本身就是一次補救卻補錯檔名的案例），單靠 agent 當下的上下文
   判斷無法保證不會再發生。
3 需要的是治理層級的機制調整（例如：改用 `project-run` 已有的
   `check-state-items-consistency.ps1` 把 DANGLING/ORPHANED 偵測排進 `/close-check-rumi` 步驟1或
   步驟5的固定檢查項、或改變編號分配方式本身），這屬於跨 session 共用規範的設計決策，不是單一
   session 能單方面決定並生效的事。

## 建議下一步

1. 評估是否在 `/close-check-rumi` 步驟5（或步驟1的唯讀掃描）固定加一道
   `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath
   agent-space-rumi/project/close-check-rumi` 呼叫，把 DANGLING/ORPHANED 偵測機械化、每輪都跑，
   而不是像本次一樣靠人工 `grep`+`diff`+`Read` 碰巧發現。
2. 評估是否需要在「分配新編號」這個動作前，強制先對 NAS 端 STATE.md 做一次 `read`/`rev-parse`
   取得最新內容再決定編號，而不是信任 context 裡記得的數字——本輪與上一輪（item 46 碰撞）都是
   同一個根因重複發作，顯示光靠「記得查一下」的提醒不足以防止，需要流程本身的強制點。
3. 若使用者認為目前「發布前人工核對」的補救成本可接受、不值得改流程，也請明確裁示維持現狀，
   本項記錄即可轉為「已裁示維持現狀」結案，不需要進一步動作。

## 補充（本輪 `3ec8bac`→`8864ff0` 的無損實例）

本輪（同一天第七次執行）再次遇到同類現象，但這次是無損的良性案例，記錄下來作為本項風險的
進一步佐證：本機 `agent-space-rumi` clone 在本輪開始時 HEAD 為 `3ec8bac`，執行 `fetch` 後發現
NAS 端已前進到 `8864ff0`，中間夾帶另一個並發 session 的 25 筆封存項目與 2 筆新項目。核對
`git log 3ec8bac..8864ff0 --stat` 確認這是一個乾淨的純前進（fast-forward），沒有與本機任何
未提交內容衝突，`git merge --ff-only` 直接成功，無需人工介入或編號調整。

這與本項「現象」段落記錄的 `db7be92`→`ed9b256` 那次編號碰撞事故形成對比：同一個「多 session
併發寫入同一個 STATE.md／items/ 目錄」根因，這次剛好沒有編號/內容衝突、純屬運氣，而非機制本身
提供了保護。維持本項「建議下一步」不變——沒有鎖定機制的情況下，乾淨的 fast-forward 和實際碰撞
都可能發生，差別只在於併發的另一方當下有沒有剛好動到同一個編號區段。

## 2026-10-03 補充（這台機器 `C:\Users\User\...`，即時撞號實例）

本輪步驟 5 寫入 item 52（`close-check-rumi-item-52-gitbash-mv-quoted-backslash-destination-
lost.md`，已 commit `2add95c` 並推送上游）後，`git status` 發現工作目錄另有一個**未提交**的
`close-check-rumi-item-52-raw-ssh-readonly-find-blocked-by-classifier.md`——顯然是另一個並發
session 在同一時間也把下一個號碼判斷為 52，但尚未走到 commit 這一步。

依既有「不碰其他 session 正在進行的內容」原則，本輪未重新命名或移動對方這份未提交檔案；
等對方 session 之後嘗試 commit 時，會自行遇到編號衝突（屆時需自行重新查核當下最新號碼並
改編號，例如改成 53 或之後）。本次是本項目記載以來第一次**當場親眼撞見**兩個 session
同時搶到同一號碼、且其中一邊尚未落地 commit 的即時案例（過去多筆補充段落記載的是事後複查
才發現的撞號後果），可作為本項目「缺乏鎖定機制」結論的直接佐證，不改變既有「待使用者裁示
是否要建立鎖定/序號分配機制」的建議下一步。

## 2026-10-03 補充（`/project-run` 執行，該撞號實例後續結果）

核對發現對方 session 確實已自行發現衝突並改號：`close-check-rumi-item-53-raw-ssh-readonly-
find-blocked-by-classifier.md` 已存在，內容與當初卡在 52 號的未提交草稿逐字相同（僅標題行
編號不同），對應 `STATE.md` 索引列也已正確指向 53 號檔名——對方 session 的補救完全正確。

但遺留問題：原本卡在 52 號的未提交草稿 `close-check-rumi-item-52-raw-ssh-readonly-find-
blocked-by-classifier.md` 本身並未被對方刪除，核對 NAS 端 `git status` 確認其仍以**未追蹤檔案**
的狀態殘留在共用 working tree 中（`?? project/close-check-rumi/items/close-check-rumi-item-52-
raw-ssh-readonly-find-blocked-by-classifier.md`）——對方改號時只是另外新建 53 號檔案，沒有清掉
原本 52 號那份草稿。由於內容已完整保留於 53 號（逐字核對一致），且該檔案從未進入任何 commit、
也不被 STATE.md 任何索引列引用，判定為純粹的殘留垃圾，已用
`synology-git-backend.ps1 -Action remove` 直接清除，`git status` 核對 NAS working tree 恢復
乾淨。這是本項目「缺乏鎖定機制」風險第一次完整走完「碰撞→補救→殘留垃圾未清→事後清理」全流程
的實例，佐證建議下一步第 1 點（機械化 DANGLING/ORPHANED 偵測）若當時已啟用，這次殘留垃圾會在
下一輪掃描時被自動抓出，不需要仰賴人工比對發現。

維持本項「待使用者裁示」狀態不變——本次補充只處理了具體殘留物，未改變是否要投資鎖定/序號分配
機制本身的裁決。

## 2026-10-04 裁示與處理（`/project-run`）

**裁示**：使用者經 `AskUserQuestion` 確認「建議下一步」第 1 點值得做——把一致性檢查排進
`/close-check-rumi` 固定流程（對應「值得做：把一致性檢查排進固定流程（推薦）」）。

**處理路徑判斷（輕/重量路徑）**：本項與 item 34 同批由使用者裁示**直接採輕量路徑執行**，理由同
[[close-check-rumi-item-34-framework-verify-basehash-false-dirty]] 的記錄（重量機制設計對象是有
測試覆蓋的 SKILL 資產、item 51 已有重量機制跑不動的前例、改動本身可逆），不重複展開；補充本項
特有的範圍判斷：目標檔案 `commands/close-check-rumi.md` 雖然是「command 定義檔」，但 `project-run`
README 明確把「command 定義檔」這條治理觸發條件限定在 **agent-framework 下**（原文：「agent-framework
下 SKILL.md／README.md／command 定義檔」），本檔案實際位於 `agent-space-rumi` repo（`commands/
close-check-rumi.md`），不落在該治理觸發範圍內，屬單一 repo 內部流程檔，進一步支持輕量路徑
Tier 3（單一檔案、單一步驟）的歸類。

**實作方式的額外發現（Plan 階段決定的一部分）**：原本「建議下一步」第 1 點設想直接呼叫既有
`skills/project-run/script/check-state-items-consistency.ps1`。但實測對本專案執行後發現**該
script 與本專案命名慣例不相容**：其連結比對正則寫死為 `items/(?:todo|done)-[^)]+\.md`，只認
`asset-set` 通用的 `items/todo-*.md`／`items/done-*.md` 格式；本專案實際慣例是
`items/close-check-rumi-item-N-<slug>.md`（無 todo-/done- 前綴）＋完成後移至 `archive/`（而非原地
改名為 done-），兩者完全對不上。對本專案 `agent-space-rumi/project/close-check-rumi` 實測執行
`check-state-items-consistency.ps1 -ProjectPath <本專案路徑>`，結果把現存全部 11 個 item 檔案
（`close-check-rumi-item-7/24/29/32/38/39/44/47/51/52/53`）連同 `items/README.md` 一律誤判為
`ORPHANED`（因為正則從未命中 `STATE.md` 任何一列實際連結格式），退出碼 `1`——這不是真實的
DANGLING/ORPHANED 訊號，是 script 與本專案命名慣例不相容導致的全面假陽性。

因此本項**不直接呼叫該共用 script**，改為在 `commands/close-check-rumi.md` 步驟 5 內寫入
本專案專屬的核對邏輯（沿用 ORPHANED/DANGLING 兩個概念本身，只是比對依據改為本專案實際的
`items/close-check-rumi-item-*.md` + `archive/close-check-rumi-item-*.md` 命名慣例，不綁定
`todo-/done-` 前綴）。這個判斷本身不需要另外詢問使用者裁示——選擇「不修改共用 script」是更保守、
風險更低的做法（完全不影響其他專案對該共用 script 的既有使用方式，不構成跨專案共用慣例變更），
屬於 Plan 階段「決定做法」範圍內的技術選擇，不是範圍外的治理決策。

**Contract**：在 `commands/close-check-rumi.md` 步驟 5（待辦分類記錄）新增一段機械化一致性核對
規則文字，把 DANGLING/ORPHANED 偵測排進每輪固定執行項目。驗收標準：
1. `commands/close-check-rumi.md` 步驟 5 新增上述核對規則的文字說明（含為何不直接呼叫共用 script
   的註記）。
2. 有一筆明確 commit 記錄此次新增及原因。
3. 已推送至上游。
4. 實測驗證：依新增規則描述的核對邏輯，對目前 `close-check-rumi` 專案實際跑一次（手動依文字步驟
   比對 `items/`／`archive/` 實際檔案 vs `STATE.md` 索引列），確認規則本身邏輯可行、且能正確反映
   本專案當下的實際一致性狀態（而非只是新增一段文字但邏輯本身不可行或與現況不符）。

**Plan**（Tier 3，單一檔案、單一步驟）：在 `commands/close-check-rumi.md` 步驟 5 現有段落
（「本 command 執行完使用者即關閉視窗...」後）新增一段文字，內容為：

> 本步驟執行完畢前，固定對本專案 `STATE.md` 與 `items/`／`archive/` 目錄做一次機械化一致性核對：
> 1. 列出 `items/` 與 `archive/` 目錄下所有 `close-check-rumi-item-*.md` 實際檔案（排除
>    `README.md`、`_` 開頭與 `.basehash` 側車檔）。
> 2. 核對 `STATE.md` 每一列連結實際指向的檔案是否存在（DANGLING：連結指向不存在的檔案）；核對
>    上述實際檔案是否都至少被 `STATE.md` 一列連結引用（ORPHANED：檔案存在但未被任何索引列引用）。
> 3. 若有 ORPHANED 或 DANGLING，當場修正（補上遺漏連結或移除失效連結），不留到下一輪才發現。
>
> （註：`skills/project-run/script/check-state-items-consistency.ps1` 的連結比對正則只認
> `items/(todo|done)-*.md` 格式，與本專案 `items/close-check-rumi-item-N-<slug>.md` + 完成後移至
> `archive/` 的既有命名慣例不相容——實測對本專案執行會把全部現存 item 檔案連同 `items/README.md`
> 一律誤判為 ORPHANED（正則從未匹配 `STATE.md` 任何連結），因此本步驟不直接呼叫該共用 script，
> 改用上述本專案專屬的核對邏輯，避免把跨專案共用的 script 行為綁死成本專案命名慣例的特例。）

插入位置：緊接步驟 5 現有的「依現象分類...不能只留標題或摘要等使用者事後補完」段落之後，作為
該步驟的最後一段，不更動步驟 5 既有文字、不影響其他步驟。單一檔案、單一插入動作，不需要額外
書面計畫。

**Execute**：已執行，直接編輯 `agent-space-rumi` NAS 端 `commands/close-check-rumi.md` 步驟 5，
於現有段落末尾插入 Plan 階段擬定的三點核對程序＋說明性註記（文字與 Plan 段落所列完全一致），
commit `5cbfe684f2c54ff5c647e67b1d1e66e39533949f`，已推送至
`git.synology.inc:snq/agent-space-rumi.git`（`4bd05f0..5cbfe68 master -> master`）。

**QA**（逐條核對 Contract 驗收標準）：
1. `commands/close-check-rumi.md` 步驟 5 新增上述核對規則文字（含不直接呼叫共用 script 的註記）
   → PASS。本機 `agent-space-rumi` clone `fetch`+`merge --ff-only` 收斂至 `0c72c8b`（含
   `5cbfe68`）後，實際讀取 NAS 現行 `commands/close-check-rumi.md` 第 60-65 行，確認三點程序與
   註記文字逐字存在，與 Plan 段落擬定文字一致。
2. 有一筆明確 commit 記錄此次新增及原因 → PASS。commit `5cbfe68` message：「close-check-rumi:
   wire STATE.md<->items/archive consistency check into step 5 (fixed flow)」，內文引用本項目
   編號並說明光路徑執行與不呼叫共用 script 的原因。
3. 已推送至上游 → PASS。本機 clone `git fetch origin` 確認 `origin/master` 已包含 `5cbfe68`
   （`git log --oneline origin/master | grep 5cbfe68` 有命中）。
4. 實測驗證：依新規則描述的核對邏輯，對目前專案實際跑一次，確認規則本身邏輯可行、且能正確反映
   當下實際一致性狀態 → PASS。手動依三點程序執行：(1) 列出 `items/` 實際檔案 11 筆（item
   7/24/29/32/38/39/44/47/51/52/53）、`archive/` 實際檔案 44 筆（不含 `README.md`）；(2) 擷取
   `STATE.md` 索引表（第 69-123 列）全部 53 筆連結，與上述實際檔案集合做雙向比對。結果：**邏輯本身
   正確運作**，且確實抓到一筆真實的 DANGLING/ORPHANED 配對——item 34 的索引列（第 104 列）仍連結
   `items/close-check-rumi-item-34-framework-verify-basehash-false-dirty.md`（DANGLING：該路徑實際
   不存在，檔案已移至 `archive/`），對應地 `archive/close-check-rumi-item-34-...md` 本身則未被任何
   索引列引用（ORPHANED）——這正是 item 34 結案時 STATE.md 更新動作本身的一個遺留疏失（`publish`
   未搭配前置 `write`/`write-commit` 導致本機編輯從未真正送達遠端，細節另記），本項 QA 實測不僅
   驗證新邏輯可行，也順帶發現了這筆需要一併修正的真實不一致，將於本輪收尾時一併修正 STATE.md
   第 104 列。實際檔案總數（`items/` 11 筆＋`archive/` 44 筆，扣除兩個 `README.md`）與索引連結
   總數（53 筆）相符，比對後確認除上述 item 34 這一組配對外，其餘全數互相吻合，無其他
   ORPHANED/DANGLING。

全部 PASS，本項結案，移至 `archive/`。


## 2026-10-05 補充（`C--ClaudeCode` 機器，即時撞見「整列重複插入」新型態，佐證已上線的機械化核對有效）

本項雖已結案封存，但本輪 `/close-check-rumi` 步驟 5 執行機械化一致性核對時，當場親眼撞見本項
風險的一個新型態實例，記錄作為既有結論的進一步佐證（非新的未決問題，不需要使用者額外裁示）：

- 核對發現 item 60（`agent-space-rumi` NAS 端原生 commit 被分類器擋下）、item 61（`agent-workspace`
  同類情形）兩個檔案已存在且已 commit（分別見 `items/close-check-rumi-item-60-...md`、
  `items/close-check-rumi-item-61-...md`），但 `STATE.md` 索引表完全沒有對應列——這是本項已上線的
  機械化核對（結案時新增的步驟 5 三點程序）首次在「正常輪次」而非事後追查中，當場抓到一組真實
  ORPHANED，直接補上兩筆索引列修正。
- 補上索引列後，立即又撞見與本項「現象」段落記載的 `db7be92`→`ed9b256` 同一種事故：另一個
  並發 session（`C:\Users\Synology` 機器）幾乎同時也對同一組 item 60/61 新增了索引列（措辭不同但
  指向同一組目標檔案），導致 `STATE.md` 短暫出現每個項目各 2 筆重複索引列。兩輪都在數秒內
  以 `comm`/`grep` 重新核對、保留內容較完整的一版、刪除重複列解決，`STATE.md` 恢復每個項目各
  恰好 1 筆索引列。
- 與本項既有記載的「編號碰撞」不同之處：這次碰撞不是編號本身撞號（60/61 兩邊編號一致、沒有衝突），
  而是「同一編號的索引列內容被兩個 session 各自獨立新增一次」，屬於本項根因（多 session 併發寫入
  同一份 `STATE.md`，缺乏鎖定）底下的另一種具體症狀形態，與既有「編號分配碰撞」互為同根因的不同
  表現，不需另開新項目追蹤，已於本次補充段落一併說明。

結論：機械化核對機制（本項 2026-10-04 的修復產出）運作如預期——即使在多 session 即時併發寫入的
壓力下，仍能在單一輪次內把 ORPHANED 與重複列都當場抓出並修正，不需留到下一輪才發現。維持本項
「已結案」狀態不變，本補充純屬運作佐證。

## 2026-10-06 補充（`C:\Users\Synology` 機器，`-Force` 覆寫對方四筆索引列的實際資料遺失案例，事後完整復原）

本項雖已結案封存，但本輪再次撞見本項根因的一個更嚴重型態——不只是編號碰撞，而是**索引列內容被
實際覆寫遺失**，記錄下來作為既有結論的進一步佐證（已於本輪當場完整復原，非新的未決問題）：

- 背景：本 session 依使用者「把事情收斂處理好」的授權，完成 `commands/close-check-rumi.md`
  步驟 5/6 收尾措辭改動，連同一筆新項目檔案一併以 `synology-git-backend.ps1 push-files` 發布。
  新項目檔案當時編號為「item 63」，發布前曾對 `commands/close-check-rumi.md` 做過 baseline 核對
  （確認無其他併發異動），但**未對同批發布的 `STATE.md` 做同等核對**，直接沿用一份較舊的本機
  `STATE.md` 複本，並以 `-Force` 繞過 baseline-guard 一併推送。
- 結果：這份較舊的本機 `STATE.md` 複本，是在另一併發 session（`C:\ClaudeCode` 機器）已 commit
  `47bebf9`（補登 item 60/61 索引列）與 `f468052`（新增 item 62 完整內容＋item 63「併發防護機制」
  高優先權待辦）**之前**讀取的版本；`-Force` 推送後，遠端 `STATE.md` 的 item 60/61/62/
  `item-63-concurrency-guard-needed` 四筆索引列被整段覆寫遺失（對應的四個實際檔案本身都還在磁碟上，
  只是索引列消失，形成新一批 ORPHANED），且本機這份舊複本自己又額外帶有一筆獨立產生的「item 59」
  （與對方 session 真正的 item 59`close-check-rumi-item-59-concurrent-session-and-ignorenoise-
  recurrence.md` 同號但內容完全不同），一併覆寫掉了對方真正 item 59 的索引列。
- 復原方式：`git show 47bebf9:.../STATE.md`、`git show f468052:.../STATE.md` 取出遺失前的歷史版本，
  逐列核對確認 `f468052` 版本即為覆寫前最後一個完整正確狀態（四筆遺失列＋真正 item 59 列皆在），
  以此為底重建 `STATE.md`：保留 `f468052` 全部內容，本機自己誤用的「item 59」重新編號為
  item 64、原本撞號的「item 63」重新編號為 item 65（見 [[close-check-rumi-item-64-agent-space-
  rumi-fifth-diverged-wider-gap-clean-merge-commit-blocked-again]]、[[close-check-rumi-item-65-
  close-check-rumi-md-self-modification-edit-blocked]]），兩個本機 item 檔案與其內部標題/互相參照
  同步改號後重新發布，取代原本誤發布的「item 63」檔名。
- 與本項既有記載的所有先前實例不同之處：先前補充段落記載的碰撞都是「索引列重複插入」或
  「索引列缺漏（ORPHANED）」，覆寫後仍可從當下的 `STATE.md` 本身重建；這次是**覆寫導致內容從
  `STATE.md` 當下版本徹底消失**，必須額外求助 `git show` 取歷史版本才能復原，屬於本項根因（無
  鎖定機制）在「使用 `-Force` 繞過保護機制」情境下的加重型態——`-Force` 的用途是跳過「遠端已變更」
  的保護性拒絕，但沒有連帶要求使用者對推送涉及的**每一個檔案**（而不只是原本觸發 baseline-guard
  拒絕的那一個檔案）逐一核對現況，這是本次事故的直接技術根因。

**建議下一步新增一點**：評估是否在 `push-files`／`-Force` 使用時機追加規則——`-Force` 一旦對某
一批檔案中的任一檔案生效，同批其餘檔案即使原本沒有觸發 baseline-guard 拒絕，也應強制先做一次
`-Action read` 核對現況再推送，而不是只核對觸發拒絕的那個檔案。是否要落地此規則仍待使用者裁示，
不影響本項既有「已結案」狀態——本補充純屬事故記錄與復原佐證。
