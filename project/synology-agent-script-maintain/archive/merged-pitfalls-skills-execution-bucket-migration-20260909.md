---
source: STATE.md
source_heading: "踩雷 / 工具限制（2026-09-09，skills-execution-bucket-migration 執行過程發現）"
original_date: 2026-09-09
status: todo
---

## 踩雷 / 工具限制（2026-09-09，skills-execution-bucket-migration 執行過程發現）

- **`synology-git-backend.ps1 -Action read` 在 local 目錄為 `C:\ClaudeCode` 時多次穩定重現「hash computation returned empty」失敗，換成 `C:\Windows\Temp` 就一次成功，原因未查明但可重現**：同一個遠端檔案，相同呼叫式，已在 `C:\ClaudeCode` 下連續失敗數次（換過兩個不同檔名仍失敗），換成 `C:\Windows\Temp` 目標路徑後立即成功。未深究是否與 OneDrive/實時防疫對 `C:\ClaudeCode` 目錄的監控有關，但 workaround 本身穩定有效。
  **修法（目前只有 workaround，非根治）**：將來在這台機器上呼叫 `-Action read` 若遇到同樣錯誤，直接把 `-LocalFile` 目標改到 `C:\Windows\Temp\` 下重試，不需要先診斷根因。

- **PowerShell `-replace` 搭配 `$1`/`$2` backreference、經 bash 雙引號 `-Command` 呼叫，處理含中文的 UTF-8 檔案時會把內容整段改成亂碼（mojibake）**：實測一次實際事故，原因推測是 bash 對 `-Command` 字串里的 `$1`/`$2` 做了不預期的變量展開或 codepage 轉換，導致 PowerShell 實際執行的內容與預期不符，整檔內容被改成亂碼（不只是顯示層失真，寫回檔案本身就壞了）。
  **修法**：處理含中文的 UTF-8 文字替換，一律改用 `python`（`io.open(path, encoding='utf-8')` 讀寫，用 `str.replace`/`str.find` 做字面字串替換，不要用 PowerShell `-replace` 的 regex backreference 路徑處理中文內容）。與既有的 `ps1-cjk-anchor-mojibake`（.ps1 檔案本身的解析期問題）、SKILL.md 上方第 65 行記載的「Get-Content 顯示層 mojibake」（檔案完好只是顯示失真）都是**不同**問題，這次是第三種：`-replace` 本身寫出錯誤內容。

- **`publish` 回報 `FAIL: publish failed`（因與其他並行 session 搶 `refs/heads/master` 而 push 失敗），事後用 `rev-parse`/`read` 核對，發現 commit 其實已經成功落地在遠端 HEAD 上**：與上方既有「發布驗證封裝成動作（verify-published）」、「exit code 兩個方向都不可信」兩條記錄同源，但這次是 **push 自己報錯也不可完全信**的新实例（與 race condition 有關，非單純的兩跳不一致問題）。
  **實際情況**：`publish` 內部 `git commit` 成功後、`pull --rebase` 回報「up to date」（實際上已經過時）、`push` 回報 `! [remote rejected] master -> master (failed to update ref)`；但事後用 `-Action rev-parse` 檢查遠端 HEAD，發現寫入的 commit 其實已經在 HEAD 上（推測是 script 內部有重試或對方 session 的推進已包含本次 commit，根因未深究）。
  **修法（中候）**：**`publish` 回報 FAIL 時不要直接假定失敗要重推**——先用 `-Action rev-parse` 或 `-Action read` 核對遠端實際 HEAD/內容是否已包含本次要寫入的改動，確認真失敗後再重試，避免誤判導致重複 commit。與上方 verify-published 的差別：verify-published 是主動確認發布成功，這條是指 publish 回報失敗時的事後核實步驟，兩者不衝突。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-pitfalls-skills-execution-bucket-migration-20260909.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-pitfalls-skills-execution-bucket-migrati | `delegate/ts-cls-sasm-pitfalls-skills-execution-bucket-migrati/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-pitfalls-skills-execution-bucket-migrati executor=mac-mini reason=same failure: [C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp-sasm-pitfalls-skills-execution-bucket-migrati | `delegate/sp-sasm-pitfalls-skills-execution-bucket-migrati/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp-sasm-pitfalls-skills-execution-bucket-migrati executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp2-sasm-pitfalls-skills-execution-bucket-migrati | `delegate/sp2-sasm-pitfalls-skills-execution-bucket-migrati/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp2-sasm-pitfalls-skills-execution-bucket-migrati executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |

2026-10-27 第 14 輪：ts-cls-sasm-pitfalls-skills-execution-bucket-migrati BLOCKED，依 Stuck 把失敗原因寫進 task.md，改用 Split 格式以新 id 重上佇列。

## State Tracker

- 本地佇列：已回收 0、待回收 0、BLOCKED 3、取消 0；下一步：處理 BLOCKED

## Session Log

- 2026-10-27 collect ts-cls-sasm-pitfalls-skills-execution-bucket-migrati BLOCKED secs=229 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 collect sp-sasm-pitfalls-skills-execution-bucket-migrati BLOCKED secs=163 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 /auto-project-run 第 15 輪：sp-sasm-pitfalls-skills-execution-bucket-migrati BLOCKED（[C4] 連兩輪 piece 非逐字或超出 6–120 字），加失敗原因與 input/lines.txt 後以 sp2-sasm-pitfalls-skills-execution-bucket-migrati 重上佇列
- 2026-10-28 collect sp2-sasm-pitfalls-skills-execution-bucket-migrati BLOCKED secs=191 model=ollama/qwen3.5-9b-16k J=0

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-pitfalls-skills-execution-bucket-migration-20260909.md | simply-1 | no | evidence: items/todo-pitfalls-skills-execution-bucket-migration-20260909.md:11; SPEC §2.2, §3 | deviation: "改到 C:\Windows\Temp 重試，不需要先診斷根因" goes against SPEC §2.2/§3, which require diagnosing a failure before retrying.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## 2026-10-28 /auto-project-run：併入

本項內容已併入 [todo-write-baseline-third-recurrence-20260908](../items/todo-write-baseline-third-recurrence-20260908.md)：(1) 空 hash 即本項方向 D；(2) 已由 guarded-replace 涵蓋；(3) 已由 SPEC §3 狀態優先重試與 PARTIAL 涵蓋。
