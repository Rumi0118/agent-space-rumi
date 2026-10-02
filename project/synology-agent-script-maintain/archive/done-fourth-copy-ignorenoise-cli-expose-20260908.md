---
source: STATE.md
source_heading: "2026-09-08 — 本機第四份 synology-git-backend.ps1 補上 publish 的 `-IgnoreNoise`/`-AuditLogPath` CLI 開關（`sgb-local-copy-publish-ignorenoise-expose` Contract 執行完成）"
original_date: 2026-09-08
status: done
---

## 2026-09-08 — 本機第四份 synology-git-backend.ps1 補上 publish 的 `-IgnoreNoise`/`-AuditLogPath` CLI 開關（`sgb-local-copy-publish-ignorenoise-expose` Contract 執行完成）

**背景**：延續上方 2026-09-07「本機第四份 seed copy 仍缺 `-IgnoreNoise`」與 2026-09-08「noise-guard 卡關統一做法」兩則待辦記錄的問題 1——`C:\Users\User\.claude\tools\synology-git-backend\synology-git-backend.ps1`（本機第四份拷貝，非 git-tracked，config.json `synologyGitBackendPath` 指向）的 `Invoke-PublishCore` 函式雖已於 2026-09-07（remove-commit 移植，v2.8.2）內部具備 `-IgnoreNoise`/`-AuditLogPath` 參數，但頂層 `param()` 區塊與 `publish` action 呼叫點未暴露這兩個 CLI 可見開關，導致每次撞到 noise-guard 只能手動 SSH 繞過。

**執行**：走 `/project-run` 流程，Contract（`07-plans/sgb-local-copy-publish-ignorenoise-expose/`）起草送 QA subagent 審核，第 1、2 輪未核准（分別因 O1 呼叫點列舉不全／finding 缺 disposition／回歸測試風險界定不足，以及 T0 殘留處理／T4 對 untracked 檔案清理行為確認／help 機制檢查缺漏），第 3 輪核准（agentId `ad82250a3355ae302`）。執行內容：
- O1（audit）：窮舉 3 個 `Invoke-PublishCore` 呼叫點（`remove-commit`/`publish`/`push-files`）、12 處 `IgnoreNoise`/`AuditLogPath` identifier 命中位置、版本/capabilities metadata 現況、help 機制有無、`remove-commit` 刪除範圍判定，每筆 finding 標註 disposition。
- O2（fix）：頂層 `param()` 新增 `-IgnoreNoise`/`-AuditLogPath`；`publish` action 呼叫點補上這兩個參數傳遞；`push-files`／`remove-commit` 兩個既有呼叫點逐字未動（byte-identical 確認）；README.md 新增用法說明；檔案頭部版本註解新增 v2.8.4；`describe` metadata 的 `version`（`'2.8.2'`）與 capabilities 陣列既存落差本次不修正（disposition: defer，非本次改動引入）。
- T0-T4 回歸測試：於共用遠端 repo 自己的 `07-plans/sgb-local-copy-publish-ignorenoise-expose/_test/` scratch 資料夾實測，驗證 `-IgnoreNoise` 生效（commit `0006447`）與不加時整批拒絕（對照組），測試後用 `remove-commit` 一次清空整個 `_test/`（commit `ce3f07c`），確認 remote 無殘留。

**執行後審核（Step 4）**：因工具環境無法對既有 subagent 做真正的 resume，改為另建一個充分簡報的 agent，獨立重新核對腳本檔案與遠端 commit（`diff-paths` 比對 `0006447`/`ce3f07c`），回覆 **PASS**，未發現越界修改或未落實的 disposition；唯一揭露的範圍限制：未端對端驗證 `synology-agent-workspace.ps1` 對本腳本的下游依賴（該限制屬合理排除，非本 Contract targets 範圍）。

**結果**：本機第四份拷貝的 `publish` action 現已可直接使用 `-IgnoreNoise`/`-AuditLogPath`，與兩個 git-tracked 部署點（`03-skills/tools/synology-git-backend/`、`06-utils/claude-tools/`）行為一致。呼應上方 2026-09-08「noise-guard 卡關統一做法」待辦第 2 項——本機拷貝補 `-IgnoreNoise` 已完成，該待辦所述「本機拷貝呼叫時撞 noise-guard 只能手動 SSH 繞過」的情境已消失（`-Paths` 目錄式寫法的三個維度陷阱本身不受影響，仍需比照既有記錄逐檔展開）。

**Evidence 全文**：`07-plans/sgb-local-copy-publish-ignorenoise-expose/sgb-local-copy-publish-ignorenoise-expose.md`（commit `4d893c7`，含完整 O1/O2 Evidence 與修訂記錄）。

**待辦**：`describe` metadata 版本號（`'2.8.2'`）與檔案頭部版本註解（v2.8.4）的既存落差維持 defer，若後續有人專門處理本機第四份拷貝的版本號同步時一併評估。

**2026-10-03 收斂**：`items/done-fourth-copy-junction-migration-20260908.md` 子項 2 完成後，本條記錄所稱「本機第四份拷貝」已搬移歸檔，`synology-agent-workspace.ps1` 改經 Junction 呼叫 canonical（agent-space-rumi）版本。上方「待辦」提到的版本號同步問題，以及本條記錄本身的 `-IgnoreNoise` CLI 開關差異，都隨獨立拷貝消失而失去意義，不需要再處理。

---

