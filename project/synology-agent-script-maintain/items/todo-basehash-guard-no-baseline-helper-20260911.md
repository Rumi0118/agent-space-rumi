---
source: STATE.md
source_heading: "2026-09-11 新增待辦：basehash-guard「write 被拒：no baseline」修法建議寫成標準操作說明或 helper script"
original_date: 2026-09-11
status: todo
---

## 2026-09-11 新增待辦：basehash-guard「write 被拒：no baseline」修法建議寫成標準操作說明或 helper script

**來源**：`C--ClaudeCode` session，`/close-session-check` 收尾檢查（Intent 2：token-saving opportunities），使用者指示記錄到本專案。

**現象**：`synology-git-backend` 的 baseline-guard（`.basehash` sidecar）在本機 basehash 與遠端最新內容不一致時會拒絕 `write`（`write 被拒：no baseline` 或 baseline mismatch 類錯誤）。本 session 內至少重演一次，且據壓縮前摘要指出壓縮前也發生多次，每次都靠人工現場重建同一套修法序列：

1. 備份已編輯的內容（另存一份）。
2. 用 `-Action read` 重新讀取遠端最新內容，覆蓋本機檔案並重置本機 basehash 基準。
3. 把步驟 1 備份的已編輯內容還原回本機檔案（basehash sidecar 仍指向步驟 2 剛刷新的基準，不受還原動作影響）。
4. 重試 `-Action write`，這次因 basehash 已對齊而能成功寫入。

**建議方向**：把這段修法寫成 `synology-git-backend` SKILL.md 的一段標準操作說明（README 或 SKILL.md 的「常見錯誤與修法」段落），或進一步固化成一支 helper script（例如 `script/write-with-rebase.ps1`，內部自動執行「read 刷新 baseline → 還原編輯內容 → 重試 write」，遇到 baseline mismatch 時自動觸發一次而非要求呼叫端手動重建整個序列），取代每次臨場重建。

**判斷路徑**：與上方「`.ps1` 一次性 driver 呼叫模式」待辦同屬「重複工具呼叫形狀固化候選」，應走 `delegation-enhance` 做 Six Dimensions 稽核（頻率、變異度、風險、現有覆蓋、ROI），確認值得固化後再走 `delegation-maintenance` 實際新增，兩者可排入同一輪稽核一併評估，不需分兩次個別稽核。

**disposition**：待評估（是否固化需 Six Dimensions 稽核裁決，非本次記錄動作本身能決定）。

**Priority**：Low-Medium（純屬效率優化，非事故性缺陷；但 baseline mismatch 修法重演頻率已達多次，長期發生頻率可觀）。

---

