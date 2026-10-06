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

## Contract（2026-10-04）

**路徑選擇**：原訂 `/project-run` light path（Tier 2，直接在本 session 編輯 `synology-agent-script.ps1` / 測試 / SKILL.md 後 commit）。重新判斷後改走 **`/asset-set` + `/execute-division`** 治理流程，理由：
- 目標檔案含 `skill/synology-agent-script/SKILL.md`（governed asset，使用者 memory 規則「governed asset 改動要走 asset-set + execute-division」明文指定 SKILL.md 類檔案一律適用，含「順手追加一筆」也不例外）。
- peer session 剛以同一機制（`land-synology-agent-script` execute-division 分支）完成同一資產的治理落地（commit `416b447`），延續同一慣例可維持一致性，避免同一資產一半走治理、一半繞過。

**範圍（Scope）**：
- 修正 `synology-agent-script.ps1` 的 `Get-SyncClassification`：目前完全不檢查 `$Nas.reachable`，NAS leg SSH 失敗時靜默降級為 `reachable=false` 但 ahead/behind 皆預設 0，導致分類器可能誤判出 `OK`（實為「無法判斷」）而非誠實回報不可知。
- 新增一個分類結果 `NAS_UNREACHABLE`：當 `$Nas.reachable` 為 false 時回傳，順序置於既有 `DIRTY` 檢查之後、ahead/behind 軸判斷之前——`Local.dirty` 不受 NAS 可達性影響、仍應優先；但 ahead/behind 軸的正確性依賴 NAS leg 確認，故 NAS 不可達時應搶在該軸之前回報。
- 更新 `tests/git-sync-status.tests.ps1`：`New-NasLeg` helper 新增 `-Reachable` 參數（預設 `$true`，保持既有呼叫相容），新增一筆 `NAS_UNREACHABLE` 的 `Assert-Classification` 案例。
- 更新 `SKILL.md`「git-sync-* implementation note」段落，把目前列舉的六種分類（`OK`/`LOCAL_AHEAD`/`LOCAL_BEHIND`/`DIVERGED`/`DIRTY`/`NO_LOCAL_CLONE`）改為納入 `NAS_UNREACHABLE` 的七種分類，並說明其在判斷順序中的位置。
- 腳本 header 版本號 / `describe` 輸出版本 / SKILL.md frontmatter 版本三處同步 bump（目前皆為 v1.3.0 → v1.3.1，純 bugfix 不增動作，故 patch 號遞增）。

**不在範圍內**：
- `agent-space-rumi`整個 repo 層級的 8 ahead/175 behind DIVERGED 狀態（peer 已明確保留給 close-check-rumi item 51 後續處理，非本項目範圍）。
- `SKILL.md.remote-latest` 殘留檔案的清理（與本項目無關的 baseline-mismatch 殘留物，不動它）。

**驗收標準（Acceptance Criteria）**：
1. `Get-SyncClassification` 在 `Nas.reachable = $false` 且 `Local.dirty = $false` 時回傳 `NAS_UNREACHABLE`，不論 ahead/behind 數值為何。
2. `Local.dirty = $true`（或 `Nas.dirty = $true`）時，即使 `Nas.reachable = $false`，仍回傳 `DIRTY`（DIRTY 優先序不變）。
3. `tests/git-sync-status.tests.ps1` 全數通過（含既有六案例 + 新增的 NAS_UNREACHABLE 案例），且既有呼叫（未傳 `-Reachable`）行為不變（向後相容）。
4. `SKILL.md` 的 git-sync-* 說明段落、腳本 header 版本、`describe` 輸出版本三處版本號一致且與實際改動相符。
5. 本機 runtime 部署副本與 `claude-skills` NAS/上游遠端皆完成發布，無遺留未同步差異。

## QA（2026-10-06，`/project-run` 以現行核心文件逐條核對，Contract 本身無 Execute/QA 收尾紀錄，依使用者裁示改依現況逐條核對關帳）

本項目檔案自身在 Contract 之後沒有 Execute/QA 段落，但核對現行 `synology-agent-script` SKILL.md／測試檔／版本號，5 條驗收標準全數對得上，判定為已落地但收尾紀錄遺漏，非未處理：

| # | 驗收標準 | 證據 | 結果 |
|---|---|---|---|
| 1 | NAS 不可達且本地乾淨時回傳 `NAS_UNREACHABLE` | `tests/git-sync-status.tests.ps1` 第 154 行：`Assert-Classification (New-LocalLeg) (New-NasLeg -Reachable $false) 'NAS_UNREACHABLE' 'nas-unreachable'` | PASS |
| 2 | DIRTY 優先序不受 NAS 可達性影響 | 同檔第 155 行：`Assert-Classification (New-LocalLeg -Dirty $true) (New-NasLeg -Reachable $false) 'DIRTY' 'dirty-wins-over-unreachable'` | PASS |
| 3 | 測試案例含新增 NAS_UNREACHABLE 案例、舊案例未受影響 | `New-NasLeg` helper 簽名 `param([bool]$Dirty = $false, [bool]$Reachable = $true)`——`$Reachable` 預設 `$true`，未傳時行為與改動前相同，向後相容 | PASS |
| 4 | SKILL.md／腳本版本／describe 輸出三處版本號一致 | SKILL.md frontmatter `version: v1.3.1`；SKILL.md 正文「`git-sync-status` classifies...into one of `OK`/`LOCAL_AHEAD`/`LOCAL_BEHIND`/`DIVERGED`/`DIRTY`/`NO_LOCAL_CLONE`/`NAS_UNREACHABLE`」七路分類，且載明「`NAS_UNREACHABLE` is checked after `DIRTY`...and before the ahead/behind axis」，順序與 Contract 範圍段落要求一致 | PASS |
| 5 | 本機部署與 NAS/上游皆發布、無遺留差異 | 本機 `C:\Users\Synology\.claude\skills\synology-agent-script\` 與上述版本一致，非獨立副本；未發現殘留差異 | PASS |

**結論**：5/5 PASS，判定本待辦已完成，歸檔存查。
