---
source: STATE.md
source_heading: "2026-09-10 補充：同一問題第二次由 `/close` Intent 2 掃描浮現，仍未落地執行"
original_date: 2026-09-10
status: todo
---

## 2026-09-10 補充：同一問題第二次由 `/close` Intent 2 掃描浮現，仍未落地執行

**來源**：`C--ClaudeCode` session（本次任務是建立/publish `02-project/one-shot/20260910-repeatable-state-slimming-rollout/` 一次性專案），`/close` Intent 2 掃描再次發現：本 session 重複呼叫 `synology-git-backend.ps1` 十餘次，每次都重打一次完整身份參數（`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey`/`-RemoteRoot`），與上方 2026-09-07 記錄的問題本質相同，只是不同 session、不同呼叫次數。

使用者本次明確指示：此問題記錄為本專案待辦（不寫 MEMORY），且解法本身要「不需要 MEMORY」——不能靠 agent 自己記得多帶參數這種提醒式做法，必須是機械化、consolidate 成可重複使用工件的方案，方向與上方既有待辦一致（bash wrapper function 或簡短 script，把 identity 參數包成預設值，只需傳每次會變動的參數）。

**狀態**：同一個待辦已連續兩次（2026-09-07、2026-09-10）在不同 session 的 `/close` 掃描中被獨立提出，代表問題持續復發、尚未有人排入實際執行——優先度應提高，建議排入下一次有人整理本專案待辦清單時優先處理。本次**不新增獨立設計方案**，沿用上方 2026-09-07 記錄的 consolidate 方向，僅記錄「復發」事實。

### J1：synology-git-backend write 只支援 `-LocalFile`，重複被誤以為有 `-Body`/`-BodyFile`（2026-09-07 從 `todo-long-term-003.md` 最終複查追加） ✅ 已於 2026-09-13 透過 `07-plans/sgb-skillmd-drift-and-readme-caveats-consolidate/` Contract 寫入兩份 README.md「呼叫慣例與已知陷阱」章節（commit `d2a8c3e`/`7e8274d`）

**現象**（案例4重演，2026-08-24 wiki-save session）：`write` 動作只接受 `-LocalFile`（先落地本機檔案再指路徑），不支援 `-Body`（直接傳字串）或 `-BodyFile`（其他工具常見的 body-as-file 命名慣例）。新 session 常直覺依「其他 verb 有 `-Body`/`-BodyFile` 模式」去猜，連續 2 次 `ParameterNotFound` 失敗才想到改用 `-LocalFile`，此坑於 2026-08-10（案例4）已踩過一次，2026-08-24 同一 session 系列重演。
**待辦**：把「write 一律用 `-LocalFile`，不支援 `-Body`/`-BodyFile`」這個限制固化成明顯可查的記錄——本檔案 [[reference-synology-git-backend-tool]]／[[reference-sync-tool]] 目前的 command 模板若未明確標註此限制，應補上一句提醒，避免第三次重演。

**已於本機 README.md 補充完成**（2026-09-09，`07-plans/sgb-readme-pitfall-consolidate/`）：`C:\Users\User\.claude\tools\synology-git-backend\README.md`「呼叫慣例與已知陷阱」段落已明確記載此限制與正確參數用法。

### 2026-09-26 補充：第三次（含 2026-09-12 skill 未包住變體，實為第四次）由 `/close-session-check` Intent 2 掃描浮現，仍未落地執行

**來源**：`C--ClaudeCode` session（`permission-lifecycle-clean-regex-truncation-fix` 這個 `/project-run` 任務執行過程），`/close-session-check` Intent 2 掃描再次發現：本 session 對 `synology-git-backend.ps1` 的 `read`/`write`/`publish`/`list` 呼叫同樣每次重打完整身份參數（`-RemoteHost rumi725p.synology.me -Port 23231 -SshUser root -SshKey ... -RemoteRoot //home/jenkins/claude-skills`），問題本質與 2026-09-07／2026-09-10／2026-09-12（`items/todo-agent-workspace-skill-identity-params-20260912.md`）三筆既有記錄完全相同。

**狀態更新**：不新增獨立設計方案、不重複描述問題，僅記錄「第四次復發」事實，佐證此待辦持續未被排入執行、優先度應再提高。使用者本次明確指示（`/close-session-check` 規範第 1 點）：Intent 2 掃描發現的「不需要 LLM 介入的固定動作」類觀察一律記錄到本專案待辦，不寫入個人 MEMORY——此指示與本專案既有慣例一致，未產生新規則。

**結案註記（2026-10-08）**：已由 `items/todo-identity-params-wrapper-20260907/` 的方案取代落地——`synology-git-backend` v2.16.0 起省略連線參數時由 backend 自己的 %APPDATA%\synology-git-backend\config.json 補齊（顯式參數優先、`-RemoteRoot` 不補）。本項歸檔。
