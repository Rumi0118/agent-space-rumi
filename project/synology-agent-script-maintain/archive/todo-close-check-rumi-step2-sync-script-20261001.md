---
source: session-20261001
source_heading: "使用者要求：把 close-check-rumi 步驟 2 不需要 LLM 判斷的固定部分做成 script"
original_date: 2026-10-01
status: todo
---

- [ ] **把 `commands/close-check-rumi.md` 步驟 2（四個 repo 三層同步）處理原則中不需要 LLM 判斷的固定動作固化成腳本，分別放進 `synology-agent-script`（本地端）與 `synology-git-backend`（NAS 端）**：步驟 2 目前每次執行都由 agent 逐步手動下 git 指令完成，但處理原則本身描述的其實是一套固定的機械流程，只有少數分支點真的需要人工判斷。拆解如下：

  **可機械化、建議腳本化的部分：**
  1. **三層狀態分類判斷**：比較「本地 Windows clone HEAD／NAS working tree HEAD／上游 HEAD」三者是否一致，加上各層 `git status --porcelain` 乾淨度，機械分類成 `OK`／`NO_LOCAL_CLONE`／`LOCAL_BEHIND`（本地純落後、工作區乾淨）／`LOCAL_AHEAD`（本地有 NAS 沒有的內容、工作區乾淨）／`DIVERGED`（互有對方沒有的 commit）／`DIRTY`（任一層有未提交或未追蹤異動，無法安全判斷）。這段純粹是讀取與比對，不涉及任何決策。
  2. **`LOCAL_BEHIND` 的收斂**：`fetch` 後 `git merge --ff-only` 一行帶過；`--ff-only` 本身在無法快轉時會安全失敗，適合直接封裝、不需要額外保護。
  3. **`LOCAL_AHEAD` 的收斂**（工作區乾淨時）：把本地獨有內容（正規化換行後）上傳給 NAS 做唯一一次 commit+push → 本地 `fetch` → 建立時間戳記備份分支 `backup/pre-sync-<YYYYMMDD-HHMMSS>` 保留本地原內容 → `git checkout -B <branch> origin/<branch>` 對齊。整段除了「NAS 端 commit message 的內容摘要」外都是固定動作。
  4. **`DIVERGED` 的可還原測試判斷**：`git merge --no-commit --no-ff` 測試合併 → 檢查有無衝突標記 → 若無衝突，逐檔案核對合併結果是否與 NAS 現況完全相同 → 相同則 `merge --abort` 後比照 3. 建立備份分支＋`checkout -B` 對齊；若測試合併本身有衝突，`merge --abort` 並機械列出衝突檔案清單與雙邊 commit/diff 摘要即可，不需要 LLM 參與「怎麼判斷有沒有衝突」這件事本身，只有「衝突後要怎麼合併」仍需人工裁示。
  5. **NAS 端有未提交異動時的 `pull --rebase` + `push`**：步驟 2 原文特別註明這段「不透過 `synology-git-backend.ps1` wrapper（透過本機 git-bash 呼叫已知有假成功風險）」，要在 NAS 端原生執行。目前每次都是逐步手動下 SSH 指令，commit message 之外（NAS 端 `commit`、`pull --rebase`、`push`）同樣是固定序列，可以封裝成「在 NAS 端原生執行」的動作，而不是現有透過本機呼叫的 `write`/`publish` 系列 action（那些 action 的已知限制正是本待辦要避開的假成功風險，見 `items/todo-remote-run-workscript-nonbare-push-20260911.md`）。

  **刻意不腳本化、仍須停下交由人工判斷的部分**：任一層出現未提交/未追蹤異動導致無法安全快轉或對齊時列清單停下回報；`DIVERGED` 測試合併出現真實衝突時列清單停下回報、不自動決定合併策略；NAS 端 commit message 的內容摘要。這些維持現行「列清單、停下、回報」的設計，不要讓腳本自作主張。

  **待 `/project-run` 的 Plan 階段裁決、本項目不預先定案的事項**：
  - 新動作在 `synology-agent-script`（本地側：狀態分類、ff-only 收斂、備份分支＋checkout -B、測試合併判斷）與 `synology-git-backend`（NAS 側：NAS 端原生 commit+pull --rebase+push 動作）之間確切的命名、參數介面、回傳格式。
  - 「逐檔案核對合併結果是否與 NAS 現況完全相同」的比對範圍（是否含 `.gitignore` 排除的檔案、是否含目錄結構差異等）。
  - 兩邊 `SKILL.md`/`README.md`/`CHANGELOG.md`/測試（`synology-git-backend` 已有 `tests/check-remote-sync.tests.ps1`，新增前先確認是否已涵蓋部分邏輯）要如何同步更新版本與能力說明。
  - 本待辦涉及改動兩個已部署、各自有 `SKILL.md` 的治理資產，規模是否落在 `/project-run` 的 heavy path，由 `/project-run` 自行依現況裁定，本項目不預設。

  **相關既有待辦（互補、不要合併）**：`items/todo-close-check-rumi-redundant-runs-20260930.md` 討論的是「步驟 2/3/4 短時間內重複整套重跑」的短路機制；本待辦討論的是「步驟 2 本身機械部分改用腳本執行、減少每次靠 LLM 逐步下 git 指令」。兩者解決的是不同問題，即使都會降低步驟 2 的執行成本，也不應互相取代或合併成一項。

  **動手前先查現成邏輯**：依 `[[workflow-check-existing-skill-before-synology-task]]`，`framework-verify`/`space-verify`/`deploy-item.ps1` 疑似已有部分三層 HEAD 比對與 sync 狀態分類邏輯（本 session 啟動時的 SessionStart hook 即輸出過 `sync=LOCAL_AHEAD`），動手設計前先確認能否重用或共用同一套分類邏輯，不要重新設計一套平行的狀態分類。
