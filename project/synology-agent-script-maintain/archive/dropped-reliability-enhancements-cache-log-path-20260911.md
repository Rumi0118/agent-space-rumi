---
source: STATE.md
source_heading: "2026-09-11 新增待辦：`synology-git-backend.ps1` 兩項可靠性補強（write 缺遠端校驗、noise-guard 無差別 fail-closed）+ 快取/log 誤寫入唯讀 clone 根因"
original_date: 2026-09-11
status: todo
disposition_note: 根因查證已完成，可靠性強化功能仍待評估
---

## 2026-09-11 新增待辦：`synology-git-backend.ps1` 兩項可靠性補強（write 缺遠端校驗、noise-guard 無差別 fail-closed）+ 快取/log 誤寫入唯讀 clone 根因

**來源**：`C--ClaudeCode` session，`/close-session-check` 收尾檢查（Intent 1 + Intent 2），使用者指示記錄到本專案。

**根因查證**（已完成，Intent 1 待辦）：`06-utils/claude-tools/synology-git-backend.ps1` 與 `03-skills/tools/synology-git-backend/synology-git-backend.ps1` 兩份副本內容完全相同（`diff` 無差異）。查到兩處把執行期產物寫進 `$PSScriptRoot`（腳本自身所在目錄）的邏輯：

- Line 825：`$cachePath = Join-Path $PSScriptRoot 'auto-sync-cache.json'`
- Line 1039：`$logPath = if ($AuditLogPath) { $AuditLogPath } else { Join-Path $PSScriptRoot 'publish-ignorenoise-audit.log' }`

當這支腳本是從 claude-skills repo 的 clone 目錄內（而非另一個獨立本機安裝路徑）直接執行時，`$PSScriptRoot` 就會落在被 git 追蹤的 clone 樹裡，導致 `auto-sync-cache.json`、`publish-ignorenoise-audit.log` 這兩個執行期產物直接生成在唯讀 clone 目錄內、弄髒工作樹（見 `claude-fail-count/categories/local-clone-write-bypass.md` 2026-09-11 記錄的現象）。

**建議方向**：兩處都應改成寫到不受版控、與 clone 路徑脫鉤的本機專屬路徑（例如使用者層級的 `%USERPROFILE%\.claude\cache\synology-git-backend\` 或呼叫端可覆寫的環境變數），而不是預設寫死 `$PSScriptRoot`；若要保留「腳本旁自帶快取」的預設行為，至少要能讓呼叫端（尤其是跑在 clone 內的呼叫情境）明確指定替代路徑。

**Feature TODO（Intent 2，consolidation candidate，非 memory）**：同一支腳本另外還缺兩項可靠性能力，本次 session 已第 3+ 次靠人工繞法處理（`924d0b7` 及本 session兩次 push），應該整併成腳本本身的功能改進：

1. **write 後遠端內容校驗**：目前 `write` 動作只要本機端流程沒有拋例外就回報成功（`OK write: ...`），即使呼叫參數因本機殼層路徑轉換（如 `MSYS_NO_PATHCONV` 未設定）被誤轉換、實際沒有寫到正確的遠端路徑，也照樣回報成功（見 `claude-fail-count/categories/tooling-report-false-success.md` 2026-09-11 記錄）。應在 write 完成後，另外對遠端目標路徑做一次獨立讀回/hash 校驗，校驗不吻合時才允許回報成功，否則要讓 `write` 回報失敗而非靜默通過。
2. **noise-guard 判斷路徑交集，而非無差別 fail-closed**：目前 `publish` 只要工作區有任何未提交變更（不論是否與本次 `-Paths` 有實際路徑重疊）就整個拒絕。已知同一情境重複發生 3 次以上（`claude-fail-count/categories/unnecessary-task-halt.md` 2026-09-06、09-07、09-11 三次記錄），每次都得靠人工改用 pathspec-scoped 手動 `git add -- <path> && git commit -- <path> && git push` 繞過。應讓 `publish` 內建這個「noise 路徑與本次 `-Paths` 有無交集」的判斷：無交集時直接視為安全、繼續執行；只有真正重疊時才 fail-closed 請示使用者。

**待辦動作**：評估是否值得走 `delegation-enhance` 做 Six Dimensions 稽核（頻率、變異度、風險、現有覆蓋、ROI）後再排入實際修改；三項（快取/log 路徑、write 校驗、noise-guard 交集判斷）可歸為同一輪腳本可靠性強化一併處理，不需分三次個別稽核。

**disposition**：待評估（是否修改、優先順序由後續稽核裁決，非本次記錄動作能決定）。

**Priority**：Medium（快取/log 誤寫入已造成唯讀 clone 髒污且需人工 reset 才能修復，屬於會累積、會被多個並行 session 反覆踩到的環境地雷；write 假成功與 noise-guard 過度保守則是效率與可信度問題，非資料遺失風險，但已發生頻率達 3+ 次）。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-reliability-enhancements-cache-log-path-20260911.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-reliability-enhancements-cache-log-path | `delegate/ts-cls-sasm-reliability-enhancements-cache-log-path/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-reliability-enhancements-cache-log-path executor=mac-mini reason=same failure: [C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp-sasm-reliability-enhancements-cache-log-path | `delegate/sp-sasm-reliability-enhancements-cache-log-path/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp-sasm-reliability-enhancements-cache-log-path executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp2-sasm-reliability-enhancements-cache-log-path | `delegate/sp2-sasm-reliability-enhancements-cache-log-path/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp2-sasm-reliability-enhancements-cache-log-path executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |

2026-10-27 第 14 輪：ts-cls-sasm-reliability-enhancements-cache-log-path BLOCKED，依 Stuck 把失敗原因寫進 task.md，改用 Split 格式以新 id 重上佇列。

## 2026-10-27 使用者裁示

2026-10-27 `/auto-project-run` 第 13 輪步驟 4：同輪對同類裁示題，使用者回答「依照 SPEC 處理」，並指示「不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩」「遇到缺口先自己走現成的工具，不把工作轉給使用者」。本項原寫「需使用者裁示」的下一步，改由 `/project-run` 依 `Synology-git-backend-SPEC.md` 與本專案核心文件自行決定，不再回頭問使用者。

## State Tracker

- 本地佇列：已回收 0、待回收 0、BLOCKED 3、取消 0；下一步：處理 BLOCKED

## Session Log

- 2026-10-27 collect ts-cls-sasm-reliability-enhancements-cache-log-path BLOCKED secs=273 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 collect sp-sasm-reliability-enhancements-cache-log-path BLOCKED secs=158 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 /auto-project-run 第 15 輪：sp-sasm-reliability-enhancements-cache-log-path BLOCKED（[C4] 連兩輪 piece 非逐字或超出 6–120 字），加失敗原因與 input/lines.txt 後以 sp2-sasm-reliability-enhancements-cache-log-path 重上佇列
- 2026-10-28 collect sp2-sasm-reliability-enhancements-cache-log-path BLOCKED secs=181 model=ollama/qwen3.5-9b-16k J=0

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-reliability-enhancements-cache-log-path-20260911.md | simply-1 | no | evidence: item:25, item:27; STATE.md:169, STATE.md:174 | deviation: The noise-guard path-intersection feature is already covered by `-IgnoreNoise` and the v2.13.0 directory-prefix noise-guard, and the "Six Dimensions" audit step has no source.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## 2026-10-28 /auto-project-run：前提已不成立

前提已不成立：`synology-git-backend.ps1` 已無 auto-sync-cache 程式碼（v2.24.0，6d039e4）；audit log 由 `.gitignore` 忽略並可用 `-AuditLogPath` 改路徑；write 有 `Test-RemoteUploadVerified` 上傳校驗；noise-guard 有 `-IgnoreNoise` 與目錄前綴判斷。
