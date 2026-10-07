---
source: STATE.md
source_heading: "2026-09-08 新增待辦：`publish -Paths` 目錄尾斜線寫法不會遞迴收進子目錄檔案，與上方「單一新檔案 vs 多檔全新目錄」是不同維度的同類陷阱"
original_date: 2026-09-08
status: todo
---

## 2026-09-08 新增待辦：`publish -Paths` 目錄尾斜線寫法不會遞迴收進子目錄檔案，與上方「單一新檔案 vs 多檔全新目錄」是不同維度的同類陷阱

**來源**：`permission-lifecycle-project-rules-cleanup-command` Contract 執行（`/project-run`）Phase-4 QA 修正批次收尾，`/close` Intent 2 掃描，使用者指示記錄到本專案待辦，並歸類為 feedback memory（`feedback_synology_git_backend_publish_paths_no_recursive_glob`）。

**現象**：對 `07-plans/permission-lifecycle-project-rules-cleanup-command/evidence/` 這個既有目錄（本身已有既有追蹤檔案，本輪只新增了 `evidence-o1.txt`、`run-tests.ps1` 兩個檔案、以及 `evidence/diffs/` 子目錄底下 5 個新 `.diff` 檔）呼叫 `publish -Paths '...,07-plans/permission-lifecycle-project-rules-cleanup-command/evidence/'`（目錄尾斜線寫法），被 noise-guard 拒絕：

```
publish refused: working tree has changes outside -Paths scope.
noise paths:
  .../evidence/diffs/CHANGELOG.md.diff
  .../evidence/diffs/SKILL.md.diff
  .../evidence/diffs/STATE.md.diff
  .../evidence/diffs/clean.ps1.diff
  .../evidence/diffs/lib-analysis.ps1.diff
  .../evidence/evidence-o1.txt
  .../evidence/run-tests.ps1
```

改用逐檔展開（`evidence/evidence-o1.txt`、`evidence/run-tests.ps1`、`evidence/diffs/CHANGELOG.md.diff` 等 5 個 `.diff` 檔各自列出，共 9 個精確路徑），連同 SKILL.md、Contract 文件路徑一起傳入 `-Paths`，才成功（commit `0729a14`）。

**與既有記錄的關係（同類陷阱的第三個維度）**：本檔案已記載兩個相關但不同的「`-Paths` 目錄式寫法失效」情境——
- 上方「既有目錄增量新增少數檔案」（2026-08-25 發現，`01-intro/` 案例，line 1146-1149）：既有目錄裡只新增 2 個檔案（**不含子目錄巢狀結構**）時目錄前綴失效。
- 上方「noise-guard 對單一新檔案 vs 多檔全新目錄相反」（2026-09-08，line 1281-1291）：**全新**目錄底下只有單一檔案時目錄前綴失效。
- 本次（第三個變體）：目錄前綴寫法即使目錄本身是「多檔」情境，只要新增內容裡有**巢狀子目錄**（`evidence/diffs/*.diff`），目錄前綴一樣不會遞迴收進子目錄裡的檔案——這與前兩者的判斷準則（新舊目錄／單檔多檔）是**正交的第三個變數（是否巢狀）**，目前 [[reference-synology-git-backend-tool]] 尚未涵蓋這個維度。

**推測根因**（與既有兩筆記錄相同的推測方向，未逐行核對程式碼）：noise-guard 比對邏輯疑似是「`-Paths` 目錄前綴」與「`git status --porcelain` 逐行輸出」做字串層級的比對，若 `git status` 對巢狀子目錄的新檔案是逐檔列出（而非摺疊成父目錄一行），則單純的目錄前綴字串比對不會匹配到更深層的巢狀路徑，需要遞迴 prefix-match 才能涵蓋。

**待辦**：
1. 在 [[reference-synology-git-backend-tool]]（或本專案）的既有兩條「目錄式 `-Paths` 判斷準則」旁補上這第三個維度：**目錄前綴寫法對巢狀子目錄底下的新檔案不會遞迴收錄，任何情境只要新增內容包含子目錄巢狀結構，一律改用逐檔展開清單，不要假設目錄前綴會遞迴**。
2. 評估是否可與上方 line 1290-1291 的既有待辦（「`publish` 前先用 `-Action status` 看實際輸出格式再決定 `-Paths` 粒度」）合併成同一條更完整的判斷準則說明，避免三筆記錄分散、下次仍要逐一比對才能拼湊出完整圖像。
3. 工具層根治方向與上方「單一新檔案 vs 多檔全新目錄」待辦相同：noise-guard 比對時若 `-Paths` 是目錄前綴，改用遞迴 prefix-match（而非純字串相等）去比對 `git status` 輸出的逐檔路徑，一次性涵蓋這三個維度的陷阱——屬於機械可改的工具行為，consolidate 優先於 memoize，此待辦部分已同時 memoize（見下方 MEMORY 條目）供近期呼叫端快速迴避，工具層根治仍待後續有人專門處理這支工具時一併評估。

**已於本機 README.md 補充完成**（2026-09-09，`07-plans/sgb-readme-pitfall-consolidate/`）：連同上方 line 1146-1149、line 1281-1291 兩則同類陷阱一併整理進 `C:\Users\User\.claude\tools\synology-git-backend\README.md`「呼叫慣例與已知陷阱」段落的三維度說明。

---


## Contract（2026-10-07）
- 範圍：驗證目前 `synology-git-backend`（v2.14.1）是否仍有此陷阱；若已不存在，以測試固化並結案。
- 驗收：(1) `publish -Paths evidence/`（目錄尾斜線）能收進含巢狀子目錄的新檔；(2) 不被 noise-guard 擋下；(3) 有可重跑測試。

## Plan / 路徑
輕量 Tier 3（單檔測試新增，不改 governed 資產本體）。程式碼面：v2.7.0 起 status 用 `--untracked-files=all` 逐檔展開，`Test-PathCovered` 以 `StartsWith(dir + '/')` 遞迴比對。

## QA
1. PASS：新測試 `tests/publish-dir-prefix-nested.tests.ps1`（NAS 上 disposable repo，evidence/ 含 evidence/diffs/ 兩檔）publish 成功。
2. PASS：輸出無 `refused`。
3. PASS：遠端 HEAD 含 evidence/ 下 4 檔（含原有 1 檔）。
結論：陷阱已於 v2.7.0 修掉，舊描述過期；已補測試防回歸。
