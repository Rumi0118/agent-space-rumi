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
| ts-cls-sasm-governed-asset-publish-closing-sequence | `delegate/ts-cls-sasm-governed-asset-publish-closing-sequence/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-governed-asset-publish-closing-sequence executor=mac-mini reason=same failure: [C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp-sasm-governed-asset-publish-closing-sequence | `delegate/sp-sasm-governed-asset-publish-closing-sequence/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp-sasm-governed-asset-publish-closing-sequence executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp2-sasm-governed-asset-publish-closing-sequence | `delegate/sp2-sasm-governed-asset-publish-closing-sequence/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp2-sasm-governed-asset-publish-closing-sequence executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |

2026-10-27 第 14 輪：ts-cls-sasm-governed-asset-publish-closing-sequence BLOCKED，依 Stuck 把失敗原因寫進 task.md，改用 Split 格式以新 id 重上佇列。

## 2026-10-27 使用者裁示

2026-10-27 `/auto-project-run` 第 13 輪步驟 4：同輪對同類裁示題，使用者回答「依照 SPEC 處理」，並指示「不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩」「遇到缺口先自己走現成的工具，不把工作轉給使用者」。本項原寫「需使用者裁示」的下一步，改由 `/project-run` 依 `Synology-git-backend-SPEC.md` 與本專案核心文件自行決定，不再回頭問使用者。

## State Tracker

- 本地佇列：已回收 0、待回收 0、BLOCKED 3、取消 0；下一步：處理 BLOCKED

## Session Log

- 2026-10-27 collect ts-cls-sasm-governed-asset-publish-closing-sequence BLOCKED secs=164 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 collect sp-sasm-governed-asset-publish-closing-sequence BLOCKED secs=148 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 /auto-project-run 第 15 輪：sp-sasm-governed-asset-publish-closing-sequence BLOCKED（[C4] 連兩輪 piece 非逐字或超出 6–120 字），加失敗原因與 input/lines.txt 後以 sp2-sasm-governed-asset-publish-closing-sequence 重上佇列
- 2026-10-28 collect sp2-sasm-governed-asset-publish-closing-sequence BLOCKED secs=1037 model=ollama/qwen3.5-9b-16k J=0

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-governed-asset-publish-closing-sequence-20261016.md | simply-1 | no | evidence: items/todo-governed-asset-publish-closing-sequence-20261016.md:18; SPEC §2.1, §4 | deviation: The proposed publish-governed-asset wrapper goes against SPEC §2.1 (no wrapper), and its step 2 upload has no `-BaseCommit`, which SPEC §4 requires.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## 2026-10-28 /auto-project-run：併入

本項內容已併入 [todo-git-sync-upload-ahead-tempworktree-aligns-local-onto-lagging-nas-origin-20261028](../archive/done-git-sync-upload-ahead-tempworktree-aligns-local-onto-lagging-nas-origin-20261028/item.md)：發布收尾步驟 1–3（commit、upload、對齊本機 clone）；步驟 4 bootstrap-install 屬 space-install、步驟 5 屬 execute-division。
