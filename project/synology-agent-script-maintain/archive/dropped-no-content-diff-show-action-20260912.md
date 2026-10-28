---
source: STATE.md
source_heading: "2026-09-12 新增記錄：`synology-git-backend` 無內容層級 diff/show action，`CONTRACT.md` §G-2 逐字 diff 需求改走裸 SSH `git show`/`git merge-base`"
original_date: 2026-09-12
status: todo
---

## 2026-09-12 新增記錄：`synology-git-backend` 無內容層級 diff/show action，`CONTRACT.md` §G-2 逐字 diff 需求改走裸 SSH `git show`/`git merge-base`

**來源**：`C--ClaudeCode` session，`/close-session-check` 收尾檢查（Intent 2：token-saving opportunities），使用者指示記錄到本專案。

**現象**：`synology-git-backend.ps1` 的 `ValidateSet` 僅有 `status/read/write/list/remove/move/publish/describe/rev-parse/diff-paths/find/grep/archive-plan/revert-and-sync/push-files/remove-commit` 這些 action，`diff-paths` 只列變更「檔名」清單，不輸出內容層級的逐字 diff。`/project-run` 的 `CONTRACT.md` §G-2 要求 target 的完成證據須附「commit hash 可達性 + 逐字 diff」，若因為 backend 沒有對應 action 就退而求其次改用「write 前基準內容 vs write 後內容一致」這種文字聲稱代替，會被 QA subagent 在執行後審核判定違反 §G-2 明文禁止用文字聲稱代替 diff 的規定——`07-plans/wiki-todo-123-closeout/` 這個 Contract 的 round 5 執行後審核即因此被判 REQUEST CHANGES（連帶 reachability 論述誤用「單一分支、無並行寫入」這個站不住腳的假設，也一併被打回）。

**正確修法**：backend 遠端 host 本身就是真正的 git server（`rumi725p.synology.me:23231`，repo root `/home/jenkins/claude-skills`），可以直接對同一台主機開唯讀 SSH 執行：
```
ssh -p 23231 -i ~/.ssh/id_ed25519 root@rumi725p.synology.me "cd /home/jenkins/claude-skills && git show <hash> -- <path>"
ssh -p 23231 -i ~/.ssh/id_ed25519 root@rumi725p.synology.me "cd /home/jenkins/claude-skills && git merge-base --is-ancestor <hash> HEAD"
```
取得真正的逐字 diff 與可達性證明。此舉純屬唯讀查詢，不違反「backend 為唯一寫入途徑」的治理規則（該規則約束的是寫入，不是讀取）。round 5 REQUEST CHANGES 修正時已實際套用此法，重寫 Evidence 後送第二輪審核取得 APPROVE（commit `6064a77`、`f8ec06e`、`ed60527`）。

**待辦動作**：評估是否該把 `git show`/`git merge-base --is-ancestor` 這兩個唯讀能力正式收斂進 `synology-git-backend.ps1` 本身（例如新增 `show`/`merge-base-check` action，內部照樣走既有 SSH 連線骨架），取代「每次現場手打裸 SSH 指令」的模式——尤其 `/project-run` 的 §G-2 evidence 需求是重複出現的固定形狀，值得走 `delegation-enhance` Six Dimensions 稽核評估是否固化。若評估後認為文件記錄已足夠（讀取操作直接裸 SSH 本身也不複雜），則此待辦可降為「純文件補充，不需改工具」並關閉。此觀察同時已寫入 wiki `00-SNQ-wiki-Rumi/wiki/entity/synology-git-backend.md`「相關踩雷」段落（commit `632b340`），本專案這則記錄與 wiki 條目內容一致，非重複勞動——wiki 條目是給任何工具使用者查的通用踩雷索引，本專案這則是給「是否該固化進本工具」這個治理決策留存脈絡。

**disposition**：待評估（是否固化為新 action 需 Six Dimensions 稽核裁決，非本次記錄動作本身能決定）。

**Priority**：Low-Medium（純屬效率/正確性優化，非阻斷性缺陷；但 `/project-run` §G-2 evidence 需求出現頻率高，若不固化，未來每次仍需重新想起「要用裸 SSH」這件事，且新手 session 容易再次踩「文字聲稱代替 diff」被 QA 打回的坑）。


---

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-no-content-diff-show-action-20260912.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-no-content-diff-show-action | `delegate/ts-cls-sasm-no-content-diff-show-action/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-no-content-diff-show-action executor=mac-mini reason=retry cap: 3 rounds ran but gave a wrong or failed result; this task has done-criteria=5 expected-output-lines=16; hint: one behavior per task; add the failure reason to task.md, rewrite or split the task and put it ba） |
| sp-sasm-no-content-diff-show-action-20260912 | `delegate/sp-sasm-no-content-diff-show-action-20260912/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp-sasm-no-content-diff-show-action-20260912 executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp2-sasm-no-content-diff-show-action-20260912 | `delegate/sp2-sasm-no-content-diff-show-action-20260912/out/split.tsv` | 已回收 |

2026-10-27 第 14 輪：ts-cls-sasm-no-content-diff-show-action BLOCKED，依 Stuck 把失敗原因寫進 task.md，改用 Split 格式以新 id 重上佇列。

## 2026-10-27 使用者裁示

2026-10-27 `/auto-project-run` 第 13 輪步驟 4：同輪對同類裁示題，使用者回答「依照 SPEC 處理」，並指示「不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩」「遇到缺口先自己走現成的工具，不把工作轉給使用者」。本項原寫「需使用者裁示」的下一步，改由 `/project-run` 依 `Synology-git-backend-SPEC.md` 與本專案核心文件自行決定，不再回頭問使用者。

## State Tracker

- 本地佇列：已回收 1、待回收 0、BLOCKED 2、取消 0；下一步：處理 BLOCKED

## Session Log

- 2026-10-27 collect ts-cls-sasm-no-content-diff-show-action BLOCKED secs=1357 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 collect sp-sasm-no-content-diff-show-action-20260912 BLOCKED secs=160 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 /auto-project-run 第 15 輪：sp-sasm-no-content-diff-show-action-20260912 BLOCKED（[C4] 連兩輪 piece 非逐字或超出 6–120 字），加失敗原因與 input/lines.txt 後以 sp2-sasm-no-content-diff-show-action-20260912 重上佇列
- 2026-10-28 collect sp2-sasm-no-content-diff-show-action-20260912 已回收 secs=50 model=opencode/big-pickle J=913

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-no-content-diff-show-action-20260912.md | simply-1 | no | evidence: items/todo-no-content-diff-show-action-20260912.md:21, :23, :25, :40 | deviation: The "delegation-enhance Six Dimensions 稽核" requirement and the Priority line have no source, and the line 40 ruling replaces them.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## 2026-10-28 /auto-project-run：前提已不成立

前提已不成立：`verify-published`（v2.21.0）、`read -Ref`（v2.20.0）、`log -Ref` 已涵蓋讀取已提交內容與祖先查證；另做 diff/show 引擎違反 SPEC §2.1。
