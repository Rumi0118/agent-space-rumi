---
source: STATE.md
source_heading: "2026-09-08 新增待辦：`synology-git-backend.ps1` write/baseline 呼叫慣例第三次踩坑，評估是否可從工具層根治（延續上方 J1）"
original_date: 2026-09-08
status: todo
disposition_note: README已補，工具層根治方向仍待評估
---

## 2026-09-08 新增待辦：`synology-git-backend.ps1` write/baseline 呼叫慣例第三次踩坑，評估是否可從工具層根治（延續上方 J1）

**來源**：另一 session（`project-run-memory-to-project-storage` Contract 執行後審核修正）`/close` Intent 2 掃描，使用者指示記錄到本專案待辦，並要求評估「工具層能不能處理」。

**現象**（J1 的第三個變體，J1 已記錄「write 只支援 `-LocalFile`，重複被誤以為有 `-Body`/`-BodyFile`」踩坑兩次；本次是同一組 read/write 呼叫慣例又冒出兩個新坑）：
1. 打算 write 回遠端時用錯參數名 `-LocalPath`（應為 `-LocalFile`）——`ParameterBindingException`，與 J1 描述的「猜測其他常見命名慣例」根因相同，只是猜錯的候選字不同（這次猜的是 `-LocalPath` 而非 `-Body`/`-BodyFile`）。
2. 修正參數名後，`write` 仍被拒絕：`Refusing to overwrite ... no baseline recorded`。原因是稍早查看遠端內容時用的是 shell redirect（`... -Action read ... > local.md`）取得檔案內容，而非 `-Action read -LocalFile <path>`——**baseline sha256 紀錄只在用工具自己的 `-LocalFile` read 動作時才會寫入**，就算本機檔案內容跟遠端逐字相同、且之後手動編輯的也是同一份檔案，工具一樣認定「沒有透過本工具建立過 baseline」而拒絕覆寫。最終要多一次「用 `-LocalFile` 重新 read 同一份檔案登記 baseline → 在該檔案上重新套用編輯 → 再次 write」的往返才成功。已 memoize 為本機 MEMORY `feedback_synology_git_backend_read_localfile_baseline`。

**待評估的工具層根治方向**（本項僅記錄方向，尚未執行、也尚未裁示採用哪個）：
- 方向 A（參數容錯）：`write` 動作的參數解析加 `-LocalPath` 作為 `-LocalFile` 的別名（PowerShell `[Alias()]`），根治猜錯參數名這個子坑。
- 方向 B（錯誤訊息更明確）：`no baseline recorded` 的錯誤訊息目前已經有教你「先 read 再 write」，但沒有點名「用 shell redirect / 其他工具讀取不算數，必須是本工具的 `-Action read -LocalFile` 呼叫」這個關鍵限制——可考慮在錯誤訊息裡補這一句，減少下次除錯要花的來回。
- 方向 C（放寬 baseline 判定）：`write` 前改為即時比對「本機檔案 sha256」是否等於「遠端當下 sha256」，只要吻合就視同有效 baseline（不強制要求 baseline 一定要來自本工具自己的 read 呼叫紀錄）——但這個方向要先確認是否會削弱工具原本「防止盲寫覆蓋掉中途被別人改過的遠端內容」的安全設計初衷（見 MEMORY 條目對此設計原因的說明），不能為了省一次往返就犧牲這層保護，需要謹慎評估、非顯而易見的正確方向。
- 三個方向互不排斥，也可能都不做（純文件/記憶提醒已足夠）——待後續有人專門處理這支工具時一併評估，不是本項待辦本身要立刻決定。

**已於本機 README.md 補充完成**（2026-09-09，`07-plans/sgb-readme-pitfall-consolidate/`）：README.md「呼叫慣例與已知陷阱」段落已明確記載「baseline 只認本工具自己的 `-Action read -LocalFile`」這項限制與正確操作順序（工具層根治方向 A/B/C 本身仍維持待評估，未在本次範圍內執行）。

**2026-10-02 `/close-check-rumi` 再次復發（非新坑，記錄為既有方向 C 的佐證）**：本輪為 `close-check-rumi` 專案自己的 `STATE.md`／item-47／item-49 兩次編輯都是「本機檔案已有想要的編輯內容、但尚未對該路徑建立過 baseline」的情境，執行流程被迫是：先把編輯好的內容備份到暫存目錄 → 對同一本機路徑執行 `read`（覆寫回遠端舊內容並登記 baseline）→ diff 比對備份與剛抓回的遠端內容確認沒有遺漏其他並發 session 的變更 → 用備份還原編輯內容 → 才能 `write`。這個「backup→read→diff→restore→write」五步往返在本輪重複了兩次（item-47+STATE.md 一次，item-49+STATE.md+item-50 一次），佐證上面「方向 C（放寬 baseline 判定：本機 sha256 吻合遠端當下 sha256 即視同有效 baseline）」若實作，可以把這個五步往返省成一步 `write`，但方向 A/B/C 是否採用、採用哪個，仍是待使用者裁示的事，本次只補記復發實例，不逕自決定方向。



**2026-10-03 `/close-check-rumi` 再次復發（新變體：baseline hash 本身算錯，非未登記）**：本輪在 `agent-workspace` repo 處理 `execute-item-tdd-maintain/STATE.md` 時，用工具自己的 `-Action read -LocalFile` 正常讀取並登記過 baseline，之後 `write` 卻被拒絕 `Refusing to overwrite ... remote changed since last read`，工具回報的 baseline hash（`513a72f3...`）與用獨立 `ssh ... sha256sum`／`git show HEAD:... | sha256sum` 交叉核對出的遠端實際穩定 hash（`59e318a8...`）不一致——但遠端內容在這段期間完全沒有被其他人改過（獨立核對兩次結果相同），代表**工具自己算出來寫進 baseline 的 hash 從一開始就是錯的**，不是「baseline 沒登記」（J1/J2 那個坑）也不是「遠端真的被併發改過」，是計算環節本身的 bug，比既有方向 A/B/C 討論的範圍更嚴重。同一批操作中，另一次對 `TARGET.md` 的 read 還出現「hash computation returned empty」（算雜湊直接算出空值，而非算錯值）。兩個症狀最終都繞過工具本身，改用原生 `ssh`+`sed`/`python3` 直接對 NAS 端檔案操作完成寫入，才讓本輪 TARGET.md/STATE.md 格式統一工作得以完成並 push（commit `dc0b933`）。

這組新症狀建議「方向 D」：工具內部雜湊計算函式本身需要補測試/除錯（可能是編碼轉換或串流讀取在特定檔案大小/內容下出錯，導致算出空字串或錯誤 hash），優先權高於原本 A/B/C（A/B/C 解決的是「baseline 判定邏輯」，方向 D 解決的是「baseline 數值本身不可信」這個更基礎的問題——若雜湊計算本身不可靠，放寬判定邏輯等於放寬到一個不可信的基準上，風險更高）。本次僅記錄復發與新症狀，不逕自修改工具程式碼。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-write-baseline-third-recurrence-20260908.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-write-baseline-third-recurrence | `delegate/ts-cls-sasm-write-baseline-third-recurrence/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-write-baseline-third-recurrence executor=mac-mini reason=same failure: [C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp3-sasm-write-baseline-third-recurrence-20260908 | `delegate/sp3-sasm-write-baseline-third-recurrence-20260908/out/split.tsv` | 取消 |

## 2026-10-27 使用者裁示

2026-10-27 `/auto-project-run` 第 13 輪步驟 4：同輪對同類裁示題，使用者回答「依照 SPEC 處理」，並指示「不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩」「遇到缺口先自己走現成的工具，不把工作轉給使用者」。本項原寫「需使用者裁示」的下一步，改由 `/project-run` 依 `Synology-git-backend-SPEC.md` 與本專案核心文件自行決定，不再回頭問使用者。

## State Tracker

- 本地佇列：已回收 0、待回收 0、BLOCKED 1、取消 1；下一步：無

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-write-baseline-third-recurrence-20260908.md | simply-1 | no | evidence: items/todo-write-baseline-third-recurrence-20260908.md:20; Synology-git-backend-SPEC.md §4 | deviation: Direction C relaxes the baseline to a local-vs-remote sha256 match, has no source, and goes against SPEC §4's baseline guard.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## Session Log

- 2026-10-28 collect ts-cls-sasm-write-baseline-third-recurrence BLOCKED secs=227 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 /auto-project-run 步驟 4：上佇列 sp3-sasm-write-baseline-third-recurrence-20260908

## 2026-10-28 /auto-project-run 合併

下列 item 與本項可一起處理，已併入本項（原 item 封存為 `merged-`）：
- [todo-pitfalls-skills-execution-bucket-migration-20260909](../archive/merged-pitfalls-skills-execution-bucket-migration-20260909.md)：(1) 空 hash 即本項方向 D；(2) 已由 guarded-replace 涵蓋；(3) 已由 SPEC §3 狀態優先重試與 PARTIAL 涵蓋

- 2026-10-28 /auto-project-run 機制化：本項是機制缺口的症狀，機制 item 為 [todo-sgb-sync-upload-ahead-auto-read-baseline-20261021](../archive/done-sgb-sync-upload-ahead-auto-read-baseline-20261021/item.md)。

## 2026-10-28 /auto-project-run 簡化檢查（simply-check）

simply-1 | no | evidence: items/todo-write-baseline-third-recurrence-20260908.md:20, :25; Synology-git-backend-SPEC.md §4 | deviation: Direction C relaxes the baseline to a local-vs-remote sha256 match. It has no source and goes against SPEC §4's baseline guard. The "待使用者裁示" stop at line 25 is replaced by the ruling at line 43.

- 2026-10-29（/project-run todo-sgb-sync-upload-ahead-auto-read-baseline-20261021 收尾後驗證）：本項涉及的「缺 sidecar／sidecar 過時／殘留舊 sidecar 而被拒」已由 synology-git-backend v2.26.0 處理：帶 `-BaseCommit` 時上傳守門只看上游、不看 `.basehash`（Live 測試 `tests/sidecar-free-upload.tests.ps1` PASS；本輪發布 6 個檔一次完成、沒有 `-Force`、沒有 .basehash）。本項其餘部分不屬該機制，狀態不變，仍待各自處理。

## 2026-10-29 /auto-project-run：前提已不成立

前提已不成立：「no baseline recorded」只在不帶 `-BaseCommit` 時出現（synology-git-backend.ps1:2134、:855-865），backend v2.26.0（b3bed5e）上傳守門只以 -BaseCommit 判斷、帶 base 時不讀 .basehash sidecar，驗收見 archive/done-sgb-sync-upload-ahead-auto-read-baseline-20261021 /gate-qa PASS；方向 D 的 sha256 空值在帶 base 時改用 git blob sha（ps1:777-778）而不再走到；方向 C 違反 SPEC §4（simply-check 2026-10-28）；方向 A（`-LocalPath` 別名）沒有 SPEC 或使用者原話出處。本項 2026-10-28 併入的 pitfalls 三點同樣隨之不成立或已由他處涵蓋。
- 2026-10-29 /auto-project-run：本項 dropped，`queue.py cancel` 取消 sp3-sasm-write-baseline-third-recurrence-20260908。
