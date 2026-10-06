---
source: STATE.md
source_heading: "2026-09-10 新增待辦：`03-skills/tools/synology-git-backend/SKILL.md` 文件記載的 capabilities/版本落後腳本本體實際版本"
original_date: 2026-09-10
status: todo
---

## 2026-09-10 新增待辦：`03-skills/tools/synology-git-backend/SKILL.md` 文件記載的 capabilities/版本落後腳本本體實際版本

**來源**：`C--ClaudeCode` session 執行「確認 synology git 是否跟上最新」的例行檢查時，使用者對比本機 Junction 連到的 canonical 腳本與其自身 SKILL.md 文件內容後指出此落差，指示記錄為本專案待辦。

**現象**：本機 `C:\Users\Synology\.claude\skills\synology-git-backend\synology-git-backend.ps1`（經 Junction 連往 `C:\Users\Synology\.claude\claude-skills\03-skills\tools\synology-git-backend\`，`git status` 確認與 remote 一致，非本檔案已大量記載的「本機獨立副本版本落後」那類問題）執行 `describe`，回報：

```
"version":"2.11.1"
```

capabilities 陣列包含 `write-commit`／`remove-commit`。但同一 Junction 路徑下的 `SKILL.md`（即 canonical repo 本身的文件，不是本機獨立副本）「Capabilities」段落最後一條標註 `NEW` 的項目是 v2.9.0 的 `verify-published`／`delete-branch`，並未提及 v2.10.0 新增的 `write-commit`（`07-plans/synology-agent-workspace-atomic-write-commit/`，2026-09-05 完成，見本檔案上方對應段落）與 v2.10.0→2.11.x 新增的 `remove-commit`（`07-plans/skills-delete-atomic-remove-commit/`，2026-09-07 完成，見本檔案上方對應段落）兩個 action。換言之，這兩個功能本身都已依既有 Contract 流程正確落地到腳本本體與 git 歷史，唯獨 SKILL.md 文件內的 Capabilities 條列與版本敘事沒有同步更新，屬於**canonical 文件本身的記載落後**，與「本機額外副本版本落後 canonical」（本檔案已大量記載的第四份副本問題）是不同性質的兩件事——這裡沒有第二個實體副本，本機與 remote 內容一致，純粹是 SKILL.md 文字沒跟上腳本同一次 git 歷史裡已經發生的變更。

**待辦動作**：把 SKILL.md 的 Capabilities 段落補上 `write-commit`（v2.10.0）／`remove-commit`（v2.11.x）兩條說明（可比照既有 `verify-published`／`delete-branch` 條目的行文格式，含版本號與一句話功能摘要），並視情況同步檢查該文件是否有其他版本相關敘述（例如版本號、action 總數）也一併過期。依 [[feedback-governed-asset-edit-via-asset-set-execute-division]]（本機 MEMORY 慣例）與本檔案既有慣例，這類 SKILL.md 內容修訂本身須走治理流程（`/asset-set` + `/execute-division`，或視改動幅度走 `/project-run` Contract），不得直接 Edit 該 Junction 路徑下的檔案。

**disposition**：待處理（Low-Medium 風險：純文件補齊，無需程式碼變更或版本號 bump，但需照走治理流程，非本次記錄動作直接處理）。

**Priority**：Low（不影響腳本實際功能，只影響文件可信度；但若持續累積會讓「文件記載的 capabilities 清單」逐漸失去參考價值，建議下次有人處理本專案其他 SKILL.md 相關待辦時順便一併補上）。

---

