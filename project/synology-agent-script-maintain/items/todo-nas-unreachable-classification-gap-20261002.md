---
status: todo
---

# 2026-10-02 新增待辦：`git-sync-status` 六路分類器沒有把「NAS 不可達」當成獨立分類，可能與「NAS 可達且 ahead/behind 皆 0」混淆成同一個 `OK`

- 本次（2026-10-02，`/close-check-rumi` 步驟 1 `close-session-check` 收尾掃描，Intent 2）發現：
  `synology-agent-script.ps1` 的 `Get-SyncClassification` 六路分類器（`NO_LOCAL_CLONE`/`DIRTY`/`OK`/
  `LOCAL_BEHIND`/`LOCAL_AHEAD`/`DIVERGED`）只看 NAS 腿的 `ahead`/`behind` 數字來判斷，沒有把
  `nas.reachable=false` 本身當成一個獨立的失敗分類。
- 成因：`Get-NasLeg` 在 SSH 呼叫失敗（例如本輪踩到的 MSYS `MSYS_NO_PATHCONV` 路徑自動轉換問題，
  見 `00-SNQ-wiki/inbox/session-20261002-172251-msys-pathconv.md`）時會把例外吞掉、降級為
  `nas.reachable=false`，但 `ahead`/`behind` 仍預設為 0。若本地端剛好也 `ahead=0/behind=0`，
  六路分類器會誤判成 `OK`，而非更誠實的「NAS 不可達，無法判斷同步狀態」。
- 建議方向：分類器在組合六路判斷之前，先檢查 `nas.reachable`；若為 `false`，直接回報一個新的終態
  （例如 `NAS_UNREACHABLE`），不進入 ahead/behind 比對邏輯，避免與真正的 `OK` 狀態混淆。
- 影響範圍：`synology-agent-script/script/synology-agent-script.ps1`（`Get-SyncClassification`/
  `Get-NasLeg` 的錯誤處理與回傳值）、`synology-agent-script/SKILL.md`（分類結果列表需新增這個分類）、
  依賴這個分類器判斷分支的呼叫端（`/close-check-rumi` 步驟 2 的四個 repo 三層同步處理原則）。
- 與 [[todo-repo-registry-config-for-sync-actions-20261002]] 是同一輪踩雷發現的不同面向，各自獨立
  記錄、不合併（前者是參數集中設定的體驗問題，本項是分類邏輯本身的正確性問題）。

## 補充（2026-10-04，`/project-run` 選中本項後發現的阻斷依賴）

- `/project-run` 盤點本專案待辦後選中本項優先處理，開始 Plan 階段前核對 remote 端
  `synology-agent-script.ps1` 最新內容，發現 `Get-SyncClassification`/`Get-NasLeg`/
  `git-sync-status` 系列動作**在 NAS/上游現行版本（v1.2.0，含 `guarded-replace`）中完全不存在**——
  這整套邏輯目前只存在於本機 `agent-space-rumi` clone 尚未推送的 7 筆 local-only commit
  （`close-check-rumi` 步驟2機械化工作）裡，且這 7 筆與 NAS/上游有真實內容衝突（衝突檔案含
  `synology-agent-script.ps1`/`SKILL.md`），已被 `close-check-rumi` item 51 記錄為 `STILL_BLOCKED`，
  需使用者裁示合併策略。
- 使用者已裁示採「手動合併、兩邊都不遺失」（item 51 選項 1）。另一個併發 session（處理
  close-check-rumi 項目）目前正在執行這個合併落地工作（透過 `/asset-set` + `/execute-division`），
  已完成 `synology-git-backend` 側 3 個檔案落地、驗證中，尚未處理 `synology-agent-script` 側。
- **本項暫停**，待該 session 完成 item 51 合併落地（`git-sync-status` 系列程式碼重新出現在
  NAS/上游 `synology-agent-script.ps1` 中）後再繼續本項 Contract/Plan/Execute/QA。
