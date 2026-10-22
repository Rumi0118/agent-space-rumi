---
title: intent-4-default-archive-per-taxonomy
source: 03-skills/execution/close-session-check/SKILL.md（KNOWLEDGE INDEX）
source_version: v1.0.7
saved_at: 2026-09-15
saved_by_commit: 11ca8e6
---

## 原文

`intent-4-default-archive-per-taxonomy` — **established local default**（confirmed repeatedly via `claude-fail-count`/`memory-directive-not-executed`, currently 8 recorded incidents including 2026-09-13, 2026-09-14 ×3, 2026-09-15）: when this session's leftover artifacts qualify as plan / evidence / draft content（including files a published/archived Contract's Evidence section cites as its source path — losing those would leave a dead reference in already-shared content）, archive them per `[[TAXONOMY]]`'s convention for the applicable asset type using the appropriate backend capability（e.g. `[[synology-git-backend]]`'s archive-plan flow — see that asset's own SKILL for the exact verb, upload path, and its does/doesn't-auto-remove-source semantics）*before* local deletion; only artifacts confirmed to carry no value beyond what is already published/archived elsewhere may be deleted directly without a prior archive step — "the corresponding remote canonical file already has a commit" is not by itself sufficient to confirm no additional value（see `memory-directive-not-executed.md` incidents #3, #8, where this substitution recurred）. This is the actual default the local environment runs on, not merely "one option among several" — a 2026-09-14 edit weakened this entry to that framing, which is what caused the same failure to recur across multiple later sessions; this wording restores the original judgment rule.（The corresponding README goal-bullet remains removed per the user's 2026-09-14 direction — that removal concerned the README's own goal-statement framing only, not this KNOWLEDGE INDEX judgment rule.）

## 白話重點

- 本次任務留下的殘留檔如果屬於 plan／evidence／draft 類型（包括已發布 Contract 的 Evidence 段落有引用其路徑當證據來源的檔案），要先封存（走 `synology-git-backend` 的 `archive-plan` 流程），才能刪本機檔案。
- 只有確認「內容已完全等同於已發布/已封存的東西、沒有額外價值」的檔案才可以直接刪除。
- 「遠端 canonical 路徑已經有 commit」不能單獨當作「無保存價值」的證據。
- 這是本地端的既定預設做法，不是「多個選項之一」。

## 相關

- 失敗記錄：`02-project/repeatable/asset-maintain/claude-fail-count/categories/memory-directive-not-executed.md`（累計 8 則同構事件）

## 本機 Claude memory 補充（操作細節，2026-09-15 比對後併入）

本機 Rumi Claude Code session 的同名 memory 檔（`feedback_intent4_default_archive_per_taxonomy.md`）記了兩點本條目沒寫的操作細節，比對後確認有保留價值，補記於此：

1. **`archive-plan` verb 的具體兩步流程**：`archive-plan` 只做「本機→tarball 上傳」這一段，**不會**自動移除 remote `07-plans/<name>/` 的原始受版控檔、也不自動 commit——archive 完仍要另外對原始檔跑 `remove`，跟新 tarball 路徑一起 `publish` 成同一個 commit。單獨跑 `archive-plan` 不算封存完成。
2. **後續接續步驟**：`/close-session-check` 四個 Intent 都處理完後，直接接著跑 `/wiki-save`，不需要在這一步另外判斷這次對話有沒有保存價值（`/wiki-save` skill 內部自己會判斷，外層重複判斷是多餘工作）。

## 行為補充（2026-09-16 使用者指示併入）

`close-session-check` 收尾時的 `/wiki-save` 有兩層，不能只做其中一層：

1. **具體項目的 wiki-save**：Intent 1-4 掃描過程中挑出的單一具體發現（例如某個工具的環境陷阱），確認可以直接存的就直接存。
2. **整串對話的通盤 wiki-save**：即使第 1 層已經存了一則具體 item，仍必須另外對整串對話做一次通盤回顧再決定要不要 wiki-save——這是 `close-session-check` SKILL.md KNOWLEDGE INDEX `completion-step5-independent-of-intent-routing` 條目本來就明文的「無條件執行的獨立檢查」，不會因為「已經存了一則具體 item」就視為已完成。

兩層都做才不會漏掉沒有被歸類進 Intent 1-4 具體項目、但仍值得記錄的觀察。起因案例：`background-git-pull-contract-v8-state-reconciliation` 收尾時，close-session-check 只挑出一則 archive-plan 的 tar PATH 陷阱，使用者提醒「這種 wiki-save 可以直接存，但整串對話的 wiki-save 還是要額外做才不會漏掉東西」。

## 待辦補充（2026-09-17 使用者指示併入）

**根本問題**：本機刪除指令（如遞迴強制刪除）會被 `permission-lifecycle` hook 攔下（訊息大意：該操作具破壞性，需列出路徑並請使用者手動執行），每次 close-session-check Intent 4 清本機殘留檔都要重新走一次「列路徑→問使用者手動跑」的流程，體驗差且容易漏做。

**提議方向**：不要直接刪除，改成「移到本機垃圾桶」慣例——建立固定路徑（例如 `C:\ClaudeCode\tmp\.trash\<YYYYMMDD>\`），要清的檔案先搬移（必要時先壓縮）進去，而不是直接刪除。搬移本身不是破壞性刪除，不會觸發 hook 攔截，日常清理不再卡關；真正的「永久刪除」（清空垃圾桶）留給日後偶爾一次的批次動作，屆時可以只針對 `.trash/` 這個限定路徑另外加一條 permission-lifecycle allow-rule，而不是放寬破壞性刪除本身的攔截範圍。

**待辦動作**：評估是否值得走 `delegation-enhance` 做 Six Dimensions 稽核（頻率、變異度、風險、現有覆蓋、ROI）後，固化成一支小 work-script（`move-to-trash.ps1`）；若評估後認為單純用檔案系統搬移指令手動操作即可、不需要專用腳本，也需要在本項或 `[[permission-lifecycle]]` 補一句提醒此慣例存在。

**disposition**：待評估／待固化（使用者提出方向，尚未動手實作）。

## 觀察：本項目「執行成功率低」的可能根因（2026-09-17 使用者提出）

本項目已記錄 8 次「archive-per-TAXONOMY 規則存在但執行時被跳過」的同構失敗（見上方「相關」段落連結的 `memory-directive-not-executed.md`），且規則文字本身已經寫得很明確、也已經歷過一次「被誤改弱化又改回」的修正。文字层级的提醒重複踩雷，顯示問題不在「規則沒寫清楚」，而在「這是一條純靠當下判斷力執行的軟性規則，沒有機械化的執行前檢查點」——agent 在清理當下若沒有主動意識到要套用這條規則，就會直接跳過，且沒有任何機制會攔下這個跳過動作（不像破壞性刪除指令有 hook 硬攔）。

**待辦動作**：評估是否該把本項目的執行方式從「純文字規則、靠 agent 自己記得套用」升級為機械化門檻，例如：
1. 比照破壞性刪除指令的 `permission-lifecycle` 攔截模式，讓「刪除路徑符合 plan/evidence/draft 樣式（例如 `07-plans/**`、`08-archive` 引用來源等）」的刪除動作，在沒有先偵測到對應 remote 封存產物存在之前，一律先攔下來，而不是仰賴 agent 每次自己判斷「這算不算有價值」。
2. 或是把「archive 再移除」收斂成單一 work-script/verb（例如既有 `archive-plan` 流程的完整包裝），讓「跳過封存、直接刪除」在操作介面上根本不存在對應指令可用，而不是同時存在「直接刪」與「先封存再刪」兩條路、靠判斷力選對的那條。
3. 若評估後認為機械化門檻成本過高、不值得，則至少把本項目現有的「僅靠文字提醒」現況與 8 次失敗紀錄的因果關係明確記錄，作為日後若再次復發時的既有診斷依據，避免重新從頭分析根因。

**disposition**：待評估／待固化（使用者提出觀察與方向，尚未裁決採用何種機制）。
