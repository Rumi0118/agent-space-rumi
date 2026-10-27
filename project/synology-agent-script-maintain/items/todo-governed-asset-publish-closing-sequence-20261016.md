# 待辦：governed asset 發布收尾固定序列包成單一 action

**來源**：2026-10-16 /close-check-rumi Intent 2（session 651fb977，permission-lifecycle v1.21.3 / v1.22.0 發布）。

**現象**：每次 governed asset（agent-space-rumi skill）改版發布，都手動重打同一串固定動作：
1. 本機 `git commit --only -- <paths>`
2. `synology-git-backend.ps1 -Action sync-upload-ahead -RemoteRoot /home/jenkins/agent-space-rumi -FileMapFile <filemap.json>`
3. 本機 `git fetch` → `git reset --soft origin/master`（讓本機鏡像對齊 NAS 產生的 commit）
4. `bootstrap-install.ps1` 重新部署
5. 在 `~/.claude/execute-targets/_audit.log` append 一行完成紀錄

本 session 兩次版本發布（v1.21.3、v1.22.0）各重複一次，且每次都要另寫 filemap JSON。全程不需 LLM 判斷。

重驗方式：`ls ~/.claude/skills/synology-git-backend/` 與 synology-agent-script action 清單中是否已有涵蓋上述 1–5 的單一 action；有則此待辦可結案。

**相關**：[[todo-command-template-read-edit-write-publish-flow-20260923]]、[[todo-four-repo-three-layer-sync-script-20261016]]（本輪步驟 2 為另一實例）、[[todo-check-all-items-wrapper-20261008]]（本輪臨時 verify-both 腳本為其實例）。

**建議下一步**：在 synology-agent-script 新增 `publish-governed-asset` action，參數 `-RemoteRoot`、`-Paths`、`-Message`，內部自動產生 filemap、執行 1–5 並回報各步 exit code；實作需使用者另行裁示。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-governed-asset-publish-closing-sequence-20261016.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-governed-asset-publish-closing-sequence | `delegate/ts-cls-sasm-governed-asset-publish-closing-sequence/out/classify.tsv` | 待回收 |

## 2026-10-27 使用者裁示

2026-10-27 `/auto-project-run` 第 13 輪步驟 4：同輪對同類裁示題，使用者回答「依照 SPEC 處理」，並指示「不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩」「遇到缺口先自己走現成的工具，不把工作轉給使用者」。本項原寫「需使用者裁示」的下一步，改由 `/project-run` 依 `Synology-git-backend-SPEC.md` 與本專案核心文件自行決定，不再回頭問使用者。
