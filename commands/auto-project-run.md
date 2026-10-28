---
description: 盤點專案 items（含 simply-check 簡化檢查）、把不在本專案負責範圍的 item 移到負責的專案、把已完成的封存到 archive、對待辦項目做 /local-item 的回收與拆分、依收斂效益從未完成項目建議一項，有待確認的落差先用 AskUserQuestion 問清楚，最後產出可複製到其他 session／電腦執行的 /project-run prompt。
argument-hint: <專案路徑或其 items 路徑> [額外焦點或結果來源，例如「接下來要讓 X 可以能用」、log 路徑]
---

# /auto-project-run

對 `$ARGUMENTS` 指定的專案做「盤點 → 封存 → 機制化 → 本地佇列 → 選一項 → 產出 prompt」。**本 command 不執行 item 本身**：Contract／Plan／Execute／QA 全部交給最後產出的 `/project-run` prompt，在另一個 session 或另一台電腦執行。整體目標是讓問題持續收斂，不是把清單逐條清掉。

需要使用者決定的事，都在本 command 問清楚，讓產出的 `/project-run` 執行中不必停下來問使用者。步驟 1 遇到不在本專案負責範圍、又不知道該移到哪個專案的 item，當場就問；步驟 4 遇到下一步要等使用者裁示的 item，當場就問，讓更多 item 能先交給本地佇列跑。其他判斷不了的事先記成「待你確認的落差」，產出 prompt 之前，用 AskUserQuestion 把這些落差一次問清楚（步驟 7），確認後才給 prompt。

## 參數

- 第一個絕對路徑：目標專案。給的是 `.../items` 時，以其上一層為專案根目錄。
- 其餘文字（可省略）：
  - **選題焦點**（例如「接下來要讓 project-run 可以能用」）→ 步驟 5 只在與焦點相關的項目中選。
  - **結果來源**（例如 `/home/jenkins/SynoCam/CIENVS/logs/latest`，或「把問題記錄到 <專案> 裡面 items」）→ 步驟 1 之前先讀該來源，把發現的問題逐條記成 `items/todo-<slug>.md`（已有對應 item 的就補進該 item，不重複開），`STATE.md` 加列。
  - 其他附帶規則（例如「處理測項以 test 編號前面的開始」）→ 作為步驟 5 的排序條件，並原文帶進產出的 prompt。

路徑都是 NAS 端（`/home/jenkins/...`）的路徑；本機沒有對應 clone 時，用 `synology-git-backend` 讀寫。

## 0. 定位核心運作文件

依序找，找到即採用（可多份）：

1. `STATE.md`／`README.md` 明示的核心參照文件（例如 `AGENT-ENVIRONMENT-ARCHITECTURE.md`）。
2. 專案根目錄的 `TARGET.md`。
3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。

後續所有判斷以這些文件的**現行內容**為準，item 裡的舊描述只當線索。另依 CLAUDE.md 規則查 wiki，看有沒有相關的踩雷或既有決策。

## 1. 盤點

讀 `STATE.md` 與 `items/` 底下每一項（含資料夾形式的 `items/<prefix>-<slug>/item.md`）。逐項對照核心文件與 repo／環境的實際狀態，判定為以下其一，每一種對應一個封存前綴（`[[asset-set]]` §1「Archive-only prefixes」）：

- **已完成**（封存為 `done-`）：要求的結果已存在於 repo 或環境中，並有獨立的驗收證據：通過 `/gate-qa`，或沒走 `/gate-qa` 時，在結案依據寫明以什麼驗收代替（例如 `/token-saving-check` 的結果）。沒有驗收證據的，不算已完成，留在待辦。
- **前提已不成立**（封存為 `dropped-`）：描述的現象已消失、所依賴的機制已退役或被取代，或目標只部分達成而不再繼續。檔內要寫明原因與日期。
- **併入別的 item**（封存為 `merged-`）：內容已被另一個 item 吸收。檔內要用相對連結指明併入的目標 item。
- **仍待辦**。

`dropped-` 與 `merged-` 都不代表完成，不算已完成的交付物。

判定依據是實際狀態，不是 item 自己寫的「已完成」。若 item 的 prefix 不是 `todo-`／`done-`／`dropped-`／`merged-`（`contract-`、`plan-`、`execute-`、`qa-`），表示 `/project-run` 進行到一半：不封存，列為待辦，並優先考慮接續它。

### 負責範圍檢查

對每個仍待辦的項目，檢查它要修改的範圍（會動到的檔案、資產、環境）是不是本專案的負責範圍。負責範圍以步驟 0 的核心文件為準（例如 `STATE.md` 的「範疇」段、`README.md`、`TARGET.md`）。

- **在範圍內**：照常往下處理。
- **不在範圍內，且能確定負責的專案**（依據本專案核心文件、或對方專案 `STATE.md` 的「範疇」段／`README.md`）：移到該專案。
  1. 在 item 文末追加一段，標日期，寫明原專案、判定不在範圍的依據（引用哪份文件的哪段）、移往的專案。
  2. 把 item 檔（資料夾形式整個資料夾）移到目標專案的 `items/`，檔名不變。目標專案 `STATE.md` 的待辦索引表加一列，原專案 `STATE.md` 刪掉對應列；兩邊表頭有「（N 項）」計數的，照實際列數改。
  3. 原專案裡連到舊路徑的連結，改成指向新位置。
  4. 兩個專案都在移動前、後各跑一次 `check-state-items-consistency.ps1`，規則同步驟 2 第 3 點。
- **不在範圍內，但不知道該移到哪個專案**（包括只有一部分修改不在範圍內）：當場用 AskUserQuestion 問，題目寫法同步驟 7：講清楚 item 要改什麼、為什麼判定不在本專案範圍；選項列出候選專案，有建議的放第一個並標「（建議）」。拿到回答就照回答移動，並把回答原文以日期標記追加到 item 文末。使用者選擇暫不決定的，item 留在原專案、不移動，本輪也不選它。

已移出的項目不再參與本專案後續的步驟。

### 簡化檢查（[[simply-check]]）

對負責範圍檢查後仍留在本專案的每個待辦項目，依 `[[simply-check]]`（`/home/jenkins/agent-framework/skills/simply-check`）答 `simply-1`（2026-10-27 使用者指示）：

- targets：該 item 檔（資料夾形式為 `item.md`）。
- sources：步驟 0 的核心運作文件，以及記錄使用者裁示原話的 `USER-PROMPT.md`／item。
- 由沒參與本輪改動、唯讀的 fresh subagent 回答，只給位置（simply-check 的 `SKILL.md`、targets、sources），不給說明；一個 subagent 可一次答多個 item，每個 item 一行答案。主 session 不自己回答，答案行原樣帶到步驟 8。
- `yes`：照常往下。
- `no`：把答案行以日期標記追加到 item 文末（不改原文），照 simply-check「Fixing a no」交由該 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## 2. 封存

對判定為「已完成」「前提已不成立」「併入別的 item」的項目，依 `[[asset-set]]` project-kind 慣例。先跑一次 `python3 <agent-space-rumi>/skill/auto-project-run/script/check_archive_prefixes.py`（`<agent-space-rumi>` 為本 command 所在的 agent-space-rumi 根目錄）：exit 0 才往下封存；exit 1（asset-set 的前綴集合已與封存腳本不同）或 exit 3（無法解析）時，不憑猜測封存，把差異記成機制 item（已有就追加），並以 BLOCKED 結束封存這一步。

1. 依判定結果的前綴，改名為 `<prefix>-<slug>`（`done-`／`dropped-`／`merged-`），移入 `archive/`（檔名不變；資料夾形式整個資料夾一起搬）。可用 `skill/auto-project-run/script/archive_item.py <專案根目錄> <slug> <結案依據> --prefix <done|dropped|merged>`（不給 `--prefix` 就是 `done`）；專案的 `items/`、`archive/` 在子資料夾（如 `runtime/`）時加 `--base <資料夾>`（省略則由 STATE.md 連結推斷）；誤封成 `archive/done-todo-<slug>` 的用 `archive_item.py <專案根目錄> <slug> --rename` 改成 `done-<slug>`；`dropped-` 與 `merged-` 要先在 item 檔內補上原因與日期、或併入目標的相對連結，再封存。
2. `STATE.md` 對應列移到已完成表，摘要欄補一句結案依據（日期＋證據，例如 commit、檔案路徑、實測結果；`dropped-` 寫原因，`merged-` 寫併入的 item）。
3. 封存前、後各跑一次 `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <專案根目錄>`（沒有 PowerShell 時用 `python3 skills/project-run/script/check_state_items_consistency.py <專案根目錄>`；`items/`、`archive/` 在子資料夾時加 `-Base`／`--base <資料夾>`）。這次動作造成的 ORPHANED／DANGLING 要修到沒有；封存前就存在的發現不在這次修，記成一個獨立的 todo item。

判定沒有把握的項目不封存，留在待辦，並在輸出寫明卡在哪裡。

## 3. 機制化

處理原則：**牽涉到機制的問題，處理機制，不直接處理問題。**

對每個仍待辦的項目，先問：這是不是某個機制缺口反覆產生的症狀？怎麼做才能讓這類問題不再出現？

- 已有對應的機制 item → 在症狀 item 加一行連到它；兩者都留在待辦。
- 還沒有 → 新增 `items/todo-<slug>.md`，寫明：觀察到的現象（列出涵蓋的症狀 item）、推測的機制缺口、讓問題不再出現的方向。`STATE.md` 加一列。
- 純一次性問題，跟機制無關 → 照原樣保留。

不改既有 item 的原文；有需要補的只在文末追加，並標明日期。

### 合併可以一起處理的 item

做步驟 2、3 的同時，找出可以一起處理的待辦 item，合併成同一個。例如：改同一份檔案、是同一個機制缺口的症狀、修好其中一項另一項就跟著解決（2026-10-24 使用者指示）。

1. 選一個 item 保留（通常是機制 item，或範圍最大的那個），在文末以日期標記追加一段：列出併入的 item 連結，以及各自要處理的內容。
2. 其他併入的 item 照步驟 2 封存為 `merged-`，檔內用相對連結指向保留的 item。
3. 前綴是 `contract-`／`plan-`／`execute-`／`qa-` 的 item 正在 `/project-run` 處理中，不合併。判斷沒有把握的不合併，記成「待你確認的落差」。

## 4. 本地佇列（/local-item）

開始前先跑 `[[local-queue]]` 的 `worker-ctl.sh status`；Worker 沒在跑就 `worker-ctl.sh start`（2026-10-23 使用者裁示）。

對每個仍待辦的項目（含步驟 3 新增的機制 item），依 `[[local-queue]]` SKILL「/local-item method」做一般模式的「收 → 報 → 切」，等同對該 item 跑 `/local-item <item NAS 路徑>`：

- **收**：item 有 `## 本地佇列` 段時，依 Collect 回收佇列狀態為 `PASS` 的 `待回收` task（操作端重跑該 task 的 `check.sh`，通過才寫回 item 並 commit）；`BLOCKED` 的依 Stuck 把失敗原因加進 task.md 再上佇列（沒有次數上限）。段內已沒有待處理或處理中的 task 時，依 Finish 收尾。
- **報**：每個 task 的狀態與本次回收的 J 加總寫進 item 的 Session Log，並帶到步驟 8 輸出。
- **切**：判斷和切都交給本地 AI，Claude 只做檢查（2026-10-23 使用者裁示：「你乾脆連判斷跟切的動作都交給本地AI / 你做檢查就好」）。Claude 不自行判斷哪些 item 能切，也不得以「只有幾行」「省下的不抵維護成本」為由略過。
  1. 分類：每個待辦 item 上一個本地 AI 分類 task，照 SPEC 3.2「分」：輸入 item 原文，超過大小上限時拿掉 Session Log／歷史段後截尾；輸出 `out/classify.tsv`（no／piece／label），label 只有「本地」或「Claude」，check.sh 驗格式，並驗 piece 是否逐字出自原文。item 已有分類 task 在佇列上、還沒回收的，不重上。
  2. 檢查分類：回收後，Claude 逐列對照原文檢查 label。分錯的列記進 item，並列入步驟 8 輸出。
  3. 切：被接受的「本地」列，再上一個本地 AI task 寫 task 目錄（task.md、check.sh、假資料，附參考實作與故意寫錯的實作）。回收後，Claude 驗 `prl.sh lint` 是否 `LINT PASS`，以及 check.sh 對參考實作是否 rc=0、對錯誤實作是否 rc≠0；通過就 `add` 上佇列，寫進 `## 本地佇列` 段。

item 的下一步要等使用者裁示（例如是否補走治理流程）時，先做完所有 item 的「收」，再把這類裁示用 AskUserQuestion 一次問完（題目寫法同步驟 7），拿到回答就把回答原文以日期標記追加到該 item 文末，並依回答對該 item 做「切」。使用者選擇暫不決定的，該 item 只做「收」。

以下情況只做「收」，不切新 task：

- item 的下一步仍要等使用者裁示（使用者在上面的提問中選擇暫不決定）。
- item 的 prefix 是 `contract-`／`plan-`／`execute-`／`qa-`，表示 `/project-run` 正在處理它。

這一步只把量大、可機械驗收的工作交給本地佇列，並把已通過驗收的結果收回 item，**不算執行 item**：不做 Contract／Plan／Execute／QA。本地 AI 真的辦不到的，Claude 才動手幫它。Claude 檢查時判斷不了的列，不上佇列，記成「待你確認的落差」。

## 5. 選一項

從仍待辦項目（含步驟 3 新增的機制 item）中建議**一項**。依下列順序考量：

1. **改善後有效果**：能消除或防止多個症狀、能解鎖其他待辦、或修好後讓同類問題不再發生。機制 item 通常優先於它涵蓋的症狀 item。
2. **能快速完工**：範圍小、依賴已就緒、驗證方式明確。
3. 有選題焦點或附帶排序規則時，先套用它們再比較上面兩點。

選定的那一項不再等本地 AI（2026-10-28 使用者指示：「/project-run prompt 要處理的那一個就不要再等本地AI了，效率差」）：該 item 的本地佇列段還有 task 時，在本步驟就撤下，不等：

- 已 `PASS` 的照步驟 4「收」回收。
- 還在 `待處理` 的用 `queue.py cancel` 取消，段內標「取消」。
- 還在 `處理中` 的不等它跑完，段內標「不等，/project-run 自做」。之後跑完的結果不收回這個 item。

同時刪掉段內「執行 `/project-run` 前先跑 `/local-item … --handoff`」與「回收前不要自行製作」這類句子，改寫一行日期標記說明已撤下。之後由 `/project-run` 自己做這些工作。

item 的舊描述與核心文件衝突時，以核心文件為準，並把修正後的理解寫進 prompt。懷疑是核心文件本身錯了（不是 item 過時）時，不自行改寫核心文件，也不據此選題，列進「待你確認的落差」。

## 6. 發布

步驟 1（移出 item）、2、3、4、5（撤下選定 item 的本地佇列）（以及參數的結果來源）有寫入時，在產出 prompt **之前**完成 commit 與 push，讓其他電腦讀得到：

- `agent-workspace`、`agent-space-rumi`：自動 commit，push 走 `synology-git-backend`。
- 其他 repo：照該 repo 既有的規則；需要使用者同意才能 push 的，在輸出註明「尚未 push」，並把 prompt 裡的路徑改成能取得最新內容的說法。

只 commit 這次自己動過的檔案，不碰別人的未提交內容。

## 7. 給 prompt 前先確認

步驟 0～6 記下的「待你確認的落差」不是空的時（步驟 1、4 已問過的不再重問），在輸出 prompt **之前**用 AskUserQuestion 問使用者：

- 每個落差一題，用大白話講清楚問題，選項給具體的處理方式；有建議的選項放第一個並標「（建議）」。一次最多 4 題，超過就分次問。
- **要改 SPEC（核心運作文件）的落差，一條一條問，不跟其他落差併成一次問**：每一題只講一處要改的條文，用口語交代前因後果（發生了什麼事、為什麼覺得現行條文有問題、改了會怎樣、不改會怎樣），選項給「照建議改／不改／改成別的寫法」；使用者答完這一題才問下一題。使用者沒點頭的 SPEC 不改，也不據此選題。**改完之後還要再問一次**：照使用者的回答改完那一條 SPEC 後，把實際改好的結果（改了哪裡、前後差在哪）用口語講給使用者看，再用 AskUserQuestion 問「改的結果是不是符合你的預期」，選項給「符合／不符合，要再改」；使用者說符合才算這一條定案並發布，說不符合就依回覆再改、改完再問，直到符合為止。
- 拿到回答後依回答處理：
  - 影響封存、機制化或選題的（例如使用者裁示某項其實已完成、或要改選另一項），回到對應步驟重做，有寫入的照步驟 6 再發布一次。
  - 影響 prompt 內容的，寫進 prompt。
  - 使用者的回答原文以日期標記追加到相關 item 文末（同步驟 3「只追加、不改原文」），並照步驟 6 發布。
- 沒有落差就跳過本步驟，直接輸出。

AskUserQuestion 只用來問真正需要使用者決定的事（範圍、取捨）。選項不得包含違反既有規定的做法，也不問「能不能允許繞過規定」（例如改用原生 ssh）。本 command 卡在工具或規則限制時：先自己用現成的工具（例如 `/framework-install`、`synology-git-backend` 的其他 action）把事情做完，不把工作轉給使用者，也不請使用者代做；不提議繞過。現成工具也做不到時：把缺口記成 item（已有就追加）並連到對應的機制 item；能在本 session 修好工具就修完再接續；修不了就以 BLOCKED 結束，輸出寫明等哪一項。

## 8. 輸出

依序輸出：

1. **核心運作文件**：步驟 0 採用的檔案。
2. **封存、合併與移出**：封存每項一行，附結案依據；合併的每組一行，寫保留哪一項、併入哪些；移出的每項一行，寫移往的專案與判定依據（沒有合併或移出就寫「無」）。
   **簡化檢查**：答 `no` 的 item 每項一行，原樣貼答案行；全部 `yes` 就寫「全部 yes（N 項）」。
3. **新增／連結的機制 item**。
4. **本地佇列**：每個有動到的 item 一行，寫本次回收（task id、結果、J 加總）、失敗後再上佇列的 task、新上佇列的 task，以及不切的理由。
5. **候選排序**：前三名，每項一句理由（效果／工作量）。
6. **已確認的落差**：每項一行，寫問題與使用者的回答，以及因此做的調整（沒有就寫「無」）。
7. **可複製的 prompt**：一個 code block，內容自足，不依賴本 session 的脈絡，所有路徑用 NAS 絕對路徑：

```
/project-run
<選定 item 的 NAS 絕對路徑>
處理這一項：<一句話目標（依核心文件修正後的理解）>
核心運作文件：<路徑>，item 舊描述與它衝突時以它為準
選這項的原因：<效果／快速完工的依據>
<參數裡的附帶規則，原文照帶；沒有就省略這行>

記得我們的處理原則
而且我們要處理機制而不是直接處理問題
------------------
project-run 預期就是 agent 可以互相協助補足各自盲點
不需要使用者介入可以產出符合要求的成果
不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩
遇到缺口先自己走現成的工具，不把工作轉給使用者
------------------
```
