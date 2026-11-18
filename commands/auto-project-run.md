---
description: 兩種模式。review（預設，給 Opus）：盤點專案 items（含 simply-check 簡化檢查）、移出不在範圍的 item、封存、機制化、本地佇列回收與一次分列（split-all）、回收 run 留下的待裁決，收尾時把落差用 AskUserQuestion 口語化逐條問，把執行指示與裁決寫回 item。run（--run，給 Sonnet）：依 item 內的執行指示逐項跑 /project-run，遇問題記回 item 的待裁決段後接著做下一項，沒有可跑的項目才收尾，收尾時把待裁決用 AskUserQuestion 口語化逐條問、答案寫回 item。
argument-hint: <專案路徑或其 items 路徑> [--run] [額外焦點或結果來源，例如「接下來要讓 X 可以能用」、log 路徑]
---

# /auto-project-run

對 `$ARGUMENTS` 指定的專案，依模式做以下其一（2026-10-29 使用者指示）。整體目標是讓問題持續收斂，不是把清單逐條清掉。

| 模式 | 怎麼叫 | 給誰 | 做的步驟 | 不做 |
|---|---|---|---|---|
| **review**（整理裁決） | `/auto-project-run <專案>` | Opus | review-0 定位核心文件 → review-1 盤點 → review-2 封存 → review-3 機制化 → review-4 本地佇列 → review-5 排序並寫執行指示 → review-6 發布 → review-7 輸出 → review-8 收尾提問 → 收尾同步 | 不做 Contract／Plan／Execute／QA（item 的工作由 review-4 的本地佇列 task 做），不產出要貼的 prompt |
| **run**（逐項執行） | `/auto-project-run <專案> --run` | Sonnet | run-1 列可跑的 item → run-2 選一項 → run-3 回收本地佇列 → run-4 跑 `/project-run` → run-5 處理結果 → run-6 發布 → run-7 回 run-1 → run-8 輸出 → run-9 收尾提問 → 收尾同步 | 收尾提問以外不用 AskUserQuestion；不做 review 的任何步驟（不封存、不機制化、不切本地 task、不寫執行指示） |

兩個模式只透過 item 交接（見「item 內的交接段」）：run 跑的途中不停下來問；遇到要使用者決定的事，記回 item 的 `## 待裁決`。兩個模式都在最後收尾時，把需要使用者裁決的事照共用「收尾提問」用 AskUserQuestion 口語化逐條問，答案寫回 item（2026-11-18 使用者：「run 跟 review 都統一在收尾時用口語 ASK 問我待裁決」）。

本文件分三塊：**共用**（參數、交接段、排序考量、發布、卡在限制時、收尾提問、收尾同步）→ **review 模式** → **run 模式**。各模式只照自己那一塊的步驟做，共用塊兩邊都適用。

# 共用

## 參數

- 第一個絕對路徑：目標專案。給的是 `.../items` 時，以其上一層為專案根目錄。
- `--run`（可省略）：run 模式；省略就是 review 模式。
- 其餘文字（可省略）：
  - **選題焦點**（例如「接下來要讓 project-run 可以能用」）→ review-5 排序與 run-2 選題都只在與焦點相關的項目中選。
  - **結果來源**（例如 `/home/jenkins/SynoCam/CIENVS/logs/latest`，或「把問題記錄到 <專案> 裡面 items」）→ 只在 review 模式處理：review-1 之前先讀該來源，把發現的問題逐條記成 `items/todo-<slug>.md`（已有對應 item 的就補進該 item，不重複開），`STATE.md` 加列。
  - 其他附帶規則（例如「處理測項以 test 編號前面的開始」）→ 作為排序條件，並在 review-5 原文寫進 item 的執行指示。

路徑都是 NAS 端（`/home/jenkins/...`）的路徑；本機沒有對應 clone 時，用 `synology-git-backend` 讀寫。

## item 內的交接段

兩個模式只透過 item 交接，不靠貼 prompt。都寫在 item 文末，不改原文：

- `## 執行指示`：review 寫入（review-5）。每次寫一個以日期標記的小段，內容：
  - 目標：一句話（依核心文件修正後的理解）。
  - 核心運作文件：路徑，並註明「item 舊描述與它衝突時以它為準」。
  - 附帶規則：參數裡的附帶規則原文，沒有就省略。
  - 已裁決：本輪使用者對此 item 的回答原文，沒有就省略。
  新的一段取代舊的；舊段保留不刪，標題後加「（已被 <日期> 取代）」。
- `## 待裁決`：run 寫入（run-4、run-5）。每個問題一條，格式 `- [ ] <日期> <問題：發生了什麼、卡在哪、可能的處理方式> 已試：<用過的現成工具與結果> 出處：<卡住它的 SPEC 章節或使用者原話>`，不得與該 item「已裁決」的答案矛盾（2026-11-02 使用者裁示，原文見 `skill/auto-project-run/USER-PROMPT.md`）。寫入前，理由先照 `[[project-run]]` SKILL 第 6 節過 `[[simply-check]]`，答案行附在條目下一行；答 no 的照該節不寫（2026-11-11 使用者：「agent 需要裁決的理由也要經過 /simply-check」）。收尾提問問完後改成 `- [x]`，並在下一行縮排寫 `裁決（<日期>）：<使用者回答原文>`。

**可跑的 item**：仍待辦、有未被取代的 `## 執行指示`、沒有 `- [ ]` 的待裁決條目。

## 排序考量

review-5 排建議順序、run-2 選下一項，都依下列順序考量：

0. **基準線紅**：標題以「基準線紅」開頭的 item（修原本就紅的檢查）排在最前面（SPEC 第 3 節）。
1. **改善後有效果**：能消除或防止多個症狀、能解鎖其他待辦、或修好後讓同類問題不再發生。機制 item 通常優先於它涵蓋的症狀 item。
2. **能快速完工**：範圍小、依賴已就緒、驗證方式明確。
3. 有選題焦點或附帶排序規則時，先套用它們再比較上面兩點。

## 發布

有寫入時 commit 與 push，讓其他電腦讀得到（review-6、run-6 呼叫）：

- `agent-workspace`、`agent-space-rumi`：自動 commit，push 走 `synology-git-backend`。
- 其他 repo：照該 repo 既有的規則；需要使用者同意才能 push 的，在輸出註明「尚未 push」，並提醒在 push 之前不要開 run 模式（其他電腦讀不到執行指示）。

只 commit 這次自己動過的檔案，不碰別人的未提交內容。

## 卡在工具或規則限制時

照 `[[project-run]]` SKILL 第 6 節「Use the existing tools before stopping; never hand the work to the user」：先用現成工具做完，不轉給使用者、不提議繞過；現成工具也做不到時把缺口記成 item（已有就追加）並連到對應的機制 item。收尾方式依模式：

- review：以 BLOCKED 結束，輸出寫明等哪一項。
- run：記成該 item 的 `## 待裁決` 條目，換下一項。

## 收尾提問

review-8、run-9 呼叫。輸出之後、結束回合之前，把需要使用者裁決的事用 AskUserQuestion 問完（2026-11-18 使用者：「把需要裁決的內容在最後收尾的時候用 ASK 口語化問我」）。要問的內容由各模式的收尾步驟列出；沒有要問的就跳過本步驟。

- **一次一題**：每個問題一題，答完才問下一題。
- **口語化**：題目用講話的方式寫，像當面跟使用者說明，不用步驟編號、腳本名、檔案路徑或內部代號開頭（需要時放句尾括號）。依序交代：是哪件事（item 用一句白話描述它要做什麼）、跑的時候發生了什麼、卡在哪裡、為什麼要你決定。選項 label 用白話寫出具體的處理方式，description 寫選了之後會怎樣；有建議的選項放第一個並標「（建議）」。選項不得包含違反既有規定的做法，也不問「能不能允許繞過規定」（例如改用原生 ssh）。
- **授權題一次問完**：`[[project-run]]` SKILL 第 6 節「改共用治理檔」這類要使用者授權的事，先收齊所有 item，併成一題問：題目列出每個 item 和它要改、要發布的 repo 與檔案，選項給「全部授權本輪改並發布（建議）／全部不授權／逐項指定」，不逐項來回。授權只對本輪有效，寫成「本輪授權」，不寫成常駐授權；下一輪重新問（2026-11-12 使用者：「要改的是 auto-project-run 需要把這一輪該做的授權一次問完／不是重複來回」「改成每次 run 都單次授權，而不是永久授權」）。
- **每拿到一個回答就寫回 item**：
  - 待裁決條目：照「item 內的交接段」改成 `- [x]` 並寫裁決原文。
  - 其他問題：回答原文以日期標記追加到相關 item 文末（只追加、不改原文）。
  - 使用者選擇暫不決定的：條目維持 `- [ ]`，不寫回。
- 全部問完後照共用「發布」再發布一次，最後用一兩行回報每題的回答與因此做的調整。

## 收尾同步

review-8、run-9 之後，兩個模式的最後一步：照 `/close-check-rumi`（`commands/close-check-rumi.md`）的「## 3. 四個 repo 的三層完全同步」做，方法與完成標準以該段為準，本指令不重述（2026-11-18 使用者：「run 跟 review 都統一在收尾時 做 close-check-rumi 裡面的 ## 3. 四個 repo 的三層完全同步」）。

# review 模式（整理裁決，預設，給 Opus）

向使用者提問一律照共用「收尾提問」的寫法（一次一題、口語化、授權題一次問完）：review-1 遇到不在本專案負責範圍、又不知道該移到哪個專案的 item，當場就問；review-4 遇到下一步要等使用者裁示的 item，當場就問，讓更多 item 能先交給本地佇列跑。其他判斷不了的事先記成「待你確認的落差」，在收尾的 review-8 逐條問清楚，答案寫回 item。

## review-0 定位核心運作文件

依序找，找到即採用（可多份）：

1. `STATE.md`／`README.md` 明示的核心參照文件（例如 `AGENT-ENVIRONMENT-ARCHITECTURE.md`）。
2. 專案根目錄的 `TARGET.md`。
3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。

後續所有判斷以這些文件的**現行內容**為準，item 裡的舊描述只當線索。另依 CLAUDE.md 規則查 wiki，看有沒有相關的踩雷或既有決策。

## review-1 盤點

讀 `STATE.md` 與 `items/` 底下每一項（含資料夾形式的 `items/<prefix>-<slug>/item.md`）。逐項對照核心文件與 repo／環境的實際狀態，判定為以下其一，每一種對應一個封存前綴（`[[asset-set]]` §1「Archive-only prefixes」）：

- **已完成**（封存為 `done-`）：要求的結果已存在於 repo 或環境中，並有獨立的驗收證據：通過 `/gate-qa`，或沒走 `/gate-qa` 時，在結案依據寫明以什麼驗收代替（例如 `/token-saving-check` 的結果）。沒有驗收證據的，不算已完成，留在待辦。
- **前提已不成立**（封存為 `dropped-`）：描述的現象已消失、所依賴的機制已退役或被取代，或目標只部分達成而不再繼續。檔內要寫明原因與日期。
- **併入別的 item**（封存為 `merged-`）：內容已被另一個 item 吸收。檔內要用相對連結指明併入的目標 item。
- **仍待辦**。

`dropped-` 與 `merged-` 都不代表完成，不算已完成的交付物。

判定依據是實際狀態，不是 item 自己寫的「已完成」。若 item 的 prefix 不是 `todo-`／`done-`／`dropped-`／`merged-`（`contract-`、`plan-`、`execute-`、`qa-`），表示 `/project-run` 進行到一半：不封存，列為待辦，並優先考慮接續它。

### 收待裁決

盤點時把每個 item `## 待裁決` 段裡 `- [ ]` 的條目全部列出，記成「待你確認的落差」，在 review-8 逐條問。問之前先對照實際狀態：條目描述的問題已不存在的，不問，直接改成 `- [x]`，下一行寫 `已不需裁決（<日期>）：<依據>`。沒寫出試過的現成工具與結果、沒寫出卡住它的 SPEC 章節或使用者原話、或與該 item「已裁決」矛盾的條目也不問，改成 `- [x]`，下一行寫 `無效待裁決（<日期>）：<缺什麼或與哪條已裁決矛盾>`。

### 負責範圍檢查

對每個仍待辦的項目，檢查它要修改的範圍（會動到的檔案、資產、環境）是不是本專案的負責範圍。負責範圍以 review-0 的核心文件為準（例如 `STATE.md` 的「範疇」段、`README.md`、`TARGET.md`）。

- **在範圍內**：照常往下處理。
- **不在範圍內，且能確定負責的專案**（依據本專案核心文件、或對方專案 `STATE.md` 的「範疇」段／`README.md`；分列、切 task、本地佇列的機制 item 屬 token-saving，見 review-3）：移到該專案。
  1. 在 item 文末追加一段，標日期，寫明原專案、判定不在範圍的依據（引用哪份文件的哪段）、移往的專案。
  2. 把 item 檔（資料夾形式整個資料夾）移到目標專案的 `items/`，檔名不變。目標專案 `STATE.md` 的待辦索引表加一列，原專案 `STATE.md` 刪掉對應列；兩邊表頭有「（N 項）」計數的，照實際列數改。
  3. 原專案裡連到舊路徑的連結，改成指向新位置。
  4. 兩個專案都在移動前、後各跑一次 `check-state-items-consistency.ps1`，規則同 review-2 第 3 點。
- **不在範圍內，但不知道該移到哪個專案**（包括只有一部分修改不在範圍內）：當場用 AskUserQuestion 問，講清楚 item 要改什麼、為什麼判定不在本專案範圍；選項列出候選專案，有建議的放第一個並標「（建議）」。拿到回答就照回答移動，並把回答原文以日期標記追加到 item 文末。使用者選擇暫不決定的，item 留在原專案、不移動，本輪也不選它。

已移出的項目不再參與本專案後續的步驟。

### 簡化檢查（[[simply-check]]）

對負責範圍檢查後仍留在本專案的每個待辦項目，依 `[[simply-check]]`（`/home/jenkins/agent-framework/skills/simply-check`）答 `simply-1`（2026-10-27 使用者指示）。檢查是為了審核工作、避免偏離 item 目標（2026-11-10 使用者：「機制是為了審核和避免處理目的偏離」），所以只看會驅動 run 的部分：

- targets：該 item 未被取代的 `## 執行指示` 段與 `## Contract` 段（有的話）。這兩段在 item 最近一次 `simply-1` 答案行之後都沒有新寫或改動的，本輪不再答。
- sources：review-0 的核心運作文件，以及記錄使用者裁示原話的 `USER-PROMPT.md`／item。
- 由沒參與本輪改動、唯讀的 fresh subagent 回答，只給位置（simply-check 的 `SKILL.md`、targets、sources），不給說明；一個 subagent 可一次答多個 item，每個 item 一行答案。主 session 不自己回答，答案行原樣帶到 review-7 輸出。
- `yes`：照常往下。
- `no`：把答案行以日期標記追加到 item 文末（不改原文），照 simply-check「Fixing a no」交由該 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## review-2 封存

對判定為「已完成」「前提已不成立」「併入別的 item」的項目，依 `[[asset-set]]` project-kind 慣例。先跑一次 `python3 skills/project-run/script/check_archive_prefixes.py`（agent-framework 根目錄下的腳本）：exit 0 才往下封存；exit 1（asset-set 的前綴集合已與封存腳本不同）或 exit 3（無法解析）時，不憑猜測封存，把差異記成機制 item（已有就追加），並以 BLOCKED 結束封存這一步。

1. 依判定結果的前綴封存，用 `skills/project-run/script/archive_item.py`（agent-framework；用法、`--prefix`、`--base` 見 `[[project-run]]` SKILL 第 9 節）。`dropped-` 與 `merged-` 要先在 item 檔內補上原因與日期、或併入目標的相對連結，再封存。
2. `STATE.md` 對應列移到已完成表，摘要欄補一句結案依據（日期＋證據，例如 commit、檔案路徑、實測結果；`dropped-` 寫原因，`merged-` 寫併入的 item）。
3. 封存前、後各跑一次 `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <專案根目錄>`（沒有 PowerShell 時用 `python3 skills/project-run/script/check_state_items_consistency.py <專案根目錄>`；`items/`、`archive/` 在子資料夾時加 `-Base`／`--base <資料夾>`）。這次動作造成的 ORPHANED／DANGLING 要修到沒有；封存前就存在的發現不在這次修，記成一個獨立的 todo item。

判定沒有把握的項目不封存，留在待辦，並在輸出寫明卡在哪裡。

## review-3 機制化

處理原則：**牽涉到機制的問題，處理機制，不直接處理問題。**

對每個仍待辦的項目，先問：這是不是某個機制缺口反覆產生的症狀？怎麼做才能讓這類問題不再出現？

- 已有對應的機制 item → 在症狀 item 加一行連到它；兩者都留在待辦。
- 還沒有 → 新增 `items/todo-<slug>.md`，寫明：觀察到的現象（列出涵蓋的症狀 item）、推測的機制缺口、讓問題不再出現的方向。`STATE.md` 加一列。
- 純一次性問題，跟機制無關 → 照原樣保留。

分列、切 task、本地佇列（`[[local-queue]]`、`/local-item`）的機制 item 一律記在 token-saving（`/home/jenkins/agent-workspace/asset-maintain/token-saving`），症狀 item 留在原專案並連過去（2026-11-10 使用者：「這種分切規則作法都幫我做成機制 ITEM 記錄在 /home/jenkins/agent-workspace/asset-maintain/token-saving」）。

不改既有 item 的原文；有需要補的只在文末追加，並標明日期。

### 合併可以一起處理的 item

做 review-2、review-3 的同時，找出可以一起處理的待辦 item，合併成同一個。例如：改同一份檔案、是同一個機制缺口的症狀、修好其中一項另一項就跟著解決（2026-10-24 使用者指示）。

1. 選一個 item 保留（通常是機制 item，或範圍最大的那個），在文末以日期標記追加一段：列出併入的 item 連結，以及各自要處理的內容。
2. 其他併入的 item 照 review-2 封存為 `merged-`，檔內用相對連結指向保留的 item。
3. 前綴是 `contract-`／`plan-`／`execute-`／`qa-` 的 item 正在 `/project-run` 處理中，不合併。判斷沒有把握的不合併，記成「待你確認的落差」。

## review-4 本地佇列（split-all 與回收）

開始前先跑 `[[local-queue]]` 的 `worker-ctl.sh status`；Worker 沒在跑就 `worker-ctl.sh start`（2026-10-23 使用者裁示）。

分、切、執行由本地自己串到底，Claude 不逐項跑 `/local-item`（SPEC §3.2「不互等」；2026-11-10 使用者：「他分好切好是不是就可以直接繼續把後續處理下去?」「不是叫你手動要求跑 /local-item，要從機制規範處理」）。方法與規則都在 `[[local-queue]]` SKILL「/local-item method」，本指令不重寫：

1. 收：對每個本地佇列段有 task 的 item 跑 `queue.py collect --item <item NAS 路徑>`，Claude 只檢查產出、回答「決定」列、做最終驗收；串接沒切成的列（`LQ CHAIN ERROR`、`LQ CHAIN LINT`）才依 Cut 手動切。
2. 分：在專案目錄跑一次 `queue.py split-all --project <專案目錄> --nas <專案 NAS 路徑> <items/ 下每個仍待辦的 item 檔>`，一次把所有 item 的分列上佇列；`contract-`／`plan-`／`execute-`／`qa-` 與佇列上已有 task 的 item 由腳本略過。分列 PASS 後由 Worker 自己切、自己上佇列跑（SKILL 的 Worker 第 5 步）。決定列剛回答完的 item，依 Split 帶 `--review` 再分一次。

本指令只補個人習慣：

- 判斷和切都交給本地 AI，Claude 不自行判斷哪些 item 能切，也不得以「只有幾行」「省下的不抵維護成本」為由略過（2026-10-23 使用者裁示：「你乾脆連判斷跟切的動作都交給本地AI / 你做檢查就好」）。
- 分列拆到底（2026-11-02 使用者：「最終目標是讓本地佇列能獨自完成 item」；要走 `/project-run` 的 item「也套用」）。
- 分錯的列、本次回收的 task 結果與 J 加總，記進 item 並列入 review-7 輸出；Claude 判斷不了的列不上佇列，記成「待你確認的落差」。
- 「決定」列只有使用者能裁示的，照下一段用 AskUserQuestion 問。

item 的下一步要等使用者裁示（例如是否補走治理流程）時，先做完所有 item 的「收」，再把這類裁示用 AskUserQuestion 照共用「收尾提問」逐條問，拿到回答就把回答原文以日期標記追加到該 item 文末，並依回答對該 item 再做「分」。使用者選擇暫不決定的，該 item 只做「收」。

以下情況只做「收」，不切新 task：

- item 的下一步仍要等使用者裁示（使用者在上面的提問中選擇暫不決定）。
- item 的 prefix 是 `contract-`／`plan-`／`execute-`／`qa-`，表示 `/project-run` 正在處理它。
- item 已封存。

item 內「不再重上佇列」「已交 /project-run 自做」這類字樣不是跳過的理由；task 留在佇列上，只有 run 模式選到該 item 時才由 `/project-run` 的 `--handoff` 步驟撤下還沒跑的 task（2026-10-30 使用者：「這不對，還是都要上佇列，等真的 project 實作到那一項再去停止」）。

這一步就是在執行 item 的工作：本地 task 做 item 的工作，Claude 回答決定列、檢查產出，最終驗收（Contract 與 gate）由 run 模式的 `/project-run` 做（2026-11-02 使用者：「最終目標是讓本地佇列能獨自完成 item」；要走 `/project-run` 的 item「也套用」）。本地 AI 真的辦不到的，Claude 才動手幫它。Claude 檢查時判斷不了的列，不上佇列，記成「待你確認的落差」。

## review-5 排序並寫執行指示

對仍待辦項目（含 review-3 新增的機制 item）依共用「排序考量」排出建議順序。

對每個判斷得了目標、且沒有未裁決落差的待辦 item，照「item 內的交接段」寫 `## 執行指示`（目標、核心運作文件、附帶規則、本輪的裁決原文），讓 run 模式讀 item 就能自己處理。寫之前，對每個 item 照 `[[project-run]]` SKILL 第 6 節列出的「開跑前要問使用者」的每一種情況逐條判斷（照該節現行內容，不在這裡抄條目），成立的記成「待你確認的落差」，在 review-8 問（2026-11-12 使用者：「auto-project-run 是每一項 project-run 的總集合應該都要會問」）。還有未裁決落差的 item，等 review-8 問完再寫；使用者選擇暫不決定的，不寫，該 item 不會被 run 模式選到。

本地佇列的 task 不撤下；run 模式選到該 item 時，由 `/project-run` 的 `--handoff` 步驟處理（run-3）。

執行指示不寫分列、切 task 或重切的步驟：這些是本地佇列（review-4 的 split-all 與 Worker 串接）的職責；`/project-run` 在 `--handoff` 回收後直接處理 item 目標（2026-11-10 使用者：「project-run 執行的時候做回收之後就直接處理 item 目標」「分切的責任歸類是 /home/jenkins/agent-framework/commands/local-item.md 的職責」）。

item 的舊描述與核心文件衝突時，以核心文件為準，並把修正後的理解寫進執行指示。懷疑是核心文件本身錯了（不是 item 過時）時，不自行改寫核心文件，也不據此寫執行指示，列進「待你確認的落差」。

## review-6 發布

review-1（移出 item、收待裁決）、review-2～review-5（以及參數的結果來源）有寫入時，在 review-7 輸出與 review-8 提問**之前**照共用「發布」完成 commit 與 push。

## review-7 輸出

依序輸出：

1. **核心運作文件**：review-0 採用的檔案。
2. **封存、合併與移出**：先一行「待辦 本輪前 N → 本輪後 M（新開 a、結案 b）」；封存每項一行，附結案依據；合併的每組一行，寫保留哪一項、併入哪些；移出的每項一行，寫移往的專案與判定依據（沒有合併或移出就寫「無」）。
   **簡化檢查**：答 `no` 的 item 每項一行，原樣貼答案行；全部 `yes` 就寫「全部 yes（N 項）」。
3. **新增／連結的機制 item**。
4. **本地佇列**：每個有動到的 item 一行，寫「本地 已回收 N／`本地` 列 M，`決定` K 列（已答 k）」、本次回收（task id、結果、J 加總）、失敗後再上佇列的 task、新上佇列的 task，以及不切的理由。
5. **候選排序**：前三名，每項一句理由（效果／工作量）。
6. **已確認的落差**：review-1、review-4 當場問過的，每項一行，寫問題與使用者的回答，以及因此做的調整（沒有就寫「無」）。
7. **執行指示**：本輪寫入或更新 `## 執行指示` 的 item 每項一行；沒寫的待辦 item 每項一行寫原因（例如等收尾提問、使用者暫不決定）。
8. **待你確認**：還有幾條要在 review-8 問；沒有就寫「無」。

## review-8 收尾提問

review-0～review-6 記下、還沒問過的「待你確認的落差」（含 review-1 收到的待裁決條目；review-1、review-4 已問過的不再重問），照共用「收尾提問」逐條問，另外：

- **要改 SPEC（核心運作文件）的落差，一條一條問，不跟其他落差併成一次問**：每一題只講一處要改的條文，用口語交代前因後果（發生了什麼事、為什麼覺得現行條文有問題、改了會怎樣、不改會怎樣），選項給「照建議改／不改／改成別的寫法」；使用者答完這一題才問下一題。使用者沒點頭的 SPEC 不改，也不據此寫執行指示。**改完之後還要再問一次**：照使用者的回答改完那一條 SPEC 後，把實際改好的結果（改了哪裡、前後差在哪）用口語講給使用者看，再用 AskUserQuestion 問「改的結果是不是符合你的預期」，選項給「符合／不符合，要再改」；使用者說符合才算這一條定案並發布，說不符合就依回覆再改、改完再問，直到符合為止。

每拿到一個回答，除了該段的寫回：

- 影響封存、機制化或排序的（例如使用者裁示某項其實已完成），回到對應的 review 步驟重做。
- 影響 item 處理方式的，照 review-5 寫新的 `## 執行指示`（取代舊段），把裁決放進「已裁決」；review-5 因等裁決而沒寫執行指示的 item，此時補寫。

該段的回報之外，再輸出：

- 本步驟新寫或更新 `## 執行指示` 的 item 每項一行。
- **下一步**：可跑的 item 有幾項；有的話給一行可複製的指令 `/auto-project-run <專案 NAS 絕對路徑> --run`（開 Sonnet 執行），沒有就寫「目前沒有可跑的 item」。

沒有落差時只輸出「下一步」。

# run 模式（逐項執行，--run，給 Sonnet）

只依 item 裡的 `## 執行指示` 自己處理，除了最後的 run-9 收尾提問，**不使用 AskUserQuestion**，也不做 review 的任何步驟（不封存、不機制化、不切本地 task、不寫執行指示）。

處理原則（使用者原話）：

```
記得我們的處理原則
而且我們要處理機制而不是直接處理問題
------------------
project-run 預期就是 agent 可以互相協助補足各自盲點
不需要使用者介入可以產出符合要求的成果
不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩
遇到缺口先自己走現成的工具，不把工作轉給使用者
------------------
```

## run-1 列可跑的 item

跑 `python3 skill/auto-project-run/script/list_runnable.py <專案根目錄> [--base <資料夾>]`，它依共用「item 內的交接段」的定義逐項判定（輸出格式見 `skill/auto-project-run/SKILL.md`）。處理過的 item 會因封存或新增 `- [ ]` 待裁決而不再列入。`RUNNABLE-COUNT 0` 就跳到 run-8，否則從 `RUNNABLE` 裡選（2026-10-30 使用者裁示「先改機制／提案 1 照你說的方式修改」，原文見 `skill/auto-project-run/USER-PROMPT.md`）。

## run-2 選一項

- prefix 是 `contract-`／`plan-`／`execute-`／`qa-`（`/project-run` 進行到一半）的先接續。
- 其餘依共用「排序考量」排序。

## run-3 本地佇列交接

選定的 item 有 `## 本地佇列` 段時，由 `/project-run` 的 `--handoff` 步驟（`[[project-run]]` SKILL 第 2 節步驟 0）回收已 `PASS` 的 task、撤下還沒跑的 task，本模式不自己做；`/project-run` 用回收的成果寫 Contract、跑 gate，不重做本地佇列已做完的工作（2026-11-02 使用者裁示「也套用」，原文見 `skill/auto-project-run/USER-PROMPT.md`）。

## run-4 跑 /project-run

對該 item 照 `/project-run`（`/home/jenkins/agent-framework/commands/project-run.md`）執行，目標、核心運作文件、附帶規則以 `## 執行指示` 最新一段為準；該 item `## 待裁決` 已打勾條目下的「裁決」行（含 run-9 問到的）也要遵守。處理原則照上面。`/project-run` 規定開跑前可以問使用者一次的地方，本模式不當場問：照 `[[project-run]]` SKILL 第 6 節過 `[[simply-check]]` 後，把問題寫進該 item 的 `## 待裁決`，不打 `start` 標記，跳到 run-6。

## run-5 處理結果

結果依 `/project-run`（run-4）的收尾與 `[[project-run]]` SKILL 第 16 節處理，本模式只做路由：

- DONE、不收斂換做法接手、BLOCKED：`/project-run` 與 SKILL 第 16 節怎麼收就怎麼收；只有 BLOCKED 才在該 item 的 `## 待裁決` 加一條（格式見共用「item 內的交接段」）。
- 結果不是 DONE 時，item 回到待辦，下一輪 review-4 照常處理。
- 範圍外需求、卡在工具或規則限制：照 `[[project-run]]` SKILL 第 6 節；run 模式卡住時記成該 item 的 `## 待裁決` 後換下一項。
- 不論結果是哪一種，`/project-run` 的收尾輸出只代表這一項結束，不是本 session 結束：不呼叫 wrap_up、不輸出總結，接著做 run-6（2026-10-29 使用者回報：跑了一項就停下來）。這條由 Stop hook `skills/auto-project-run/hooks/hook-stop-auto-run-guard.ps1` 機械擋住：`--run` 之後還沒印出 `RUNNABLE-COUNT 0` 就結束回合會被退回（2026-11-09 使用者回報：只做完 run-1～run-3 就停下）。

## run-6 發布

照共用「發布」，只 commit 這一項動過的檔案。

## run-7 下一項

回到 run-1 重新列表（前一項的結果可能解鎖或新增其他 item）。run-6 完成後的下一個動作就是 run-1 的列表，中間不結束回合。

## run-8 輸出

輸出：

- 一行「待辦 本 session 前 N → 後 M（新開 a、結案 b）」。
- 本 session 處理的 item 每項一行：結果（DONE／待裁決／BLOCKED）、commit。
- 本 session 新增的待裁決條目每條一行。
- 沒跑的待辦 item：run-1 腳本最近一次輸出的 `SKIP` 行。
- 沒有執行指示的 item 時，提示開 Opus 跑 `/auto-project-run <專案 NAS 絕對路徑>`（review 模式）。

## run-9 收尾提問

run-8 輸出後（`RUNNABLE-COUNT 0` 已印出，Stop hook 不擋），把專案裡所有 `## 待裁決` 段 `- [ ]` 的條目（本 session 新增的與之前留下的）照共用「收尾提問」逐條問，答案照該段寫回 item。

- 只記錄，不回 run-1 重跑：裁決後變成可跑的 item 留給下一次 `--run`（2026-11-18 使用者：「只記錄，留給下次」）；下次 run-4 會照 item 裡的裁決行處理。授權題的回答寫成「下一次 `--run` 處理該 item 時有效的單次授權」，不是常駐授權。
- 該段的回報之外，再寫下一次 `--run` 會多出幾項可跑。
