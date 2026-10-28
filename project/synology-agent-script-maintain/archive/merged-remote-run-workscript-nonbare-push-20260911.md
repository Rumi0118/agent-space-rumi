---
source: STATE.md
source_heading: "2026-09-11 新增待辦（兩則）：scp+ssh 腳本執行模式建議固化為 work-script、rumi725p non-bare-repo push 限制補記"
original_date: 2026-09-11
status: todo
---

## 2026-09-11 新增待辦（兩則）：scp+ssh 腳本執行模式建議固化為 work-script、rumi725p non-bare-repo push 限制補記

**來源**：`C--ClaudeCode` session（Windows 本機 `claude-skills` clone 落後 202 commits 的 reconciliation 任務）`/close-session-check` 收尾檢查（Intent 2：token-saving opportunities），使用者指示記錄到本專案。

### 待辦一：「本機寫 script 檔 → scp 到 /tmp → ssh 執行 bash」建議固化成可重用 work-script

**現象**：本 session 反覆撞上 PowerShell/bash/ssh 巢狀 quoting 失敗（`$env:USERPROFILE` 經 bash 轉呼叫 `powershell.exe -Command` 被路徑破壞、內嵌雙引號的 `sed` pattern 經多層 shell 轉譯後語法錯亂等），每次都是靠同一套手動流程解決：本機用 Write 工具寫一支完整 `.sh`／`.ps1` 腳本檔 → `scp` 上傳到 rumi725p 的 `/tmp/` → `ssh ... "bash /tmp/xxx.sh"` 執行。本 session 至少用了 5 次（`tmp-remote-commit-rest.sh`、`tmp-remote-list-tracked.sh`、`tmp-remote-append-commit.sh`、`tmp-remote-failcount-commit.sh` 等），每次都手動重寫檔名與內容，沒有共用介面。MEMORY 已有 `feedback_ps_variable_cross_toolcall` 等相關教訓記錄，但從未固化成工具本身。

**建議方向**：評估固化成一支小型 work-script，介面比照：

```
remote-run.sh <本機script路徑> [--host rumi725p.synology.me] [--port 23231] [--remote-dir /tmp]
```

內部固定完成「scp 上傳 → ssh 執行 → 印出遠端 stdout/stderr → 清理 /tmp 暫存檔」四步，取代每次手動組 scp+ssh 兩段呼叫。

**判斷路徑**：與本檔案上方既有的「『補待辦』五步序列建議固化成 script-steward.ps1 新 verb」「Evidence 段落塞逐字 diff 建議固化成 work-script」屬同一類「重複工具呼叫形狀固化候選」，應走 `delegation-enhance` 做 Six Dimensions 稽核（頻率、變異度、風險、現有覆蓋、ROI），確認值得固化後再實際新增，不要跳過稽核直接寫死；三者發現時間相近，處理時建議排入同一輪稽核一併評估。

**disposition**：待評估（是否固化需 Six Dimensions 稽核裁決，非本次記錄動作本身能決定）。

**Priority**：Low-Medium（純屬效率優化，非事故性缺陷；但巢狀 quoting 失敗本 session 內即重複發生多次，長期發生頻率可觀）。

### 待辦二：補記 rumi725p 是 non-bare repo 且 checked-out `master` 分支，無法被直接 `git push` 進去

**現象**：本 session 首次嘗試從本機（reclone 後的 `C:\Users\User\.claude\claude-skills`）直接 `git push origin master` 寫入 rumi725p，被拒絕：`remote: error: refusing to update checked out branch ... denyCurrentBranch`。查證後確認 rumi725p 上的 `/home/jenkins/claude-skills` 是一個 non-bare repo，且 checkout 出來的正是 `master` 分支本身——git 預設會拒絕任何外部 push 直接更新「當前已 checkout 分支」的 ref，避免 working tree 與 index 跟 HEAD 不同步。這條限制此前 MEMORY／本專案文件都沒有記載，本 session 是第一次踩到並排除。

**解法（本 session 實際採用）**：放棄「從別的 clone 直接 push 進 rumi725p」的做法，改成直接在 rumi725p 上（透過 ssh）本地編輯＋`git commit`＋`git push origin master`（rumi725p 作為呼叫端，推向它自己的 origin `git.synology.inc`，這一段本身沒有 checked-out-branch 限制，因為 git.synology.inc 端是 bare repo）。也就是說，任何需要「寫入 rumi725p 本身」的操作，都必須改在 rumi725p 上直接執行，而不是從其他機器 push 進去。

**建議方向**：把這條環境限制記錄成 reference 知識（例如補進本專案 `README.md` 或 `CONTRACT-DRAFT.md` 的環境限制/踩雷段落，若該處已有類似章節），並在涉及 rumi725p 寫入操作的相關 SKILL／腳本說明中提醒：不要嘗試從其他 clone 直接 `git push` 進 rumi725p，一律改走「ssh 進 rumi725p 本地操作」路徑。

**disposition**：待補記（本次僅記錄現象與已驗證的解法，是否需要調整既有工具/文件由後續處理者裁決）。

**Priority**：Medium（屬於會被其他機器/使用者重複踩到的環境限制，一旦漏未記載會導致下次又浪費一輪 push 失敗排查）。

### 2026-09-30 補充：第二次復發（`agent-space-rumi` repo，同一 host 不同 repo 路徑）

**來源**：`C--ClaudeCode` session（`asset-set` 流程新增 `close-check-rumi` command asset 任務）。本機 `C:\Users\Synology\.claude\agent-space-rumi` clone 完成 `commands/close-check-rumi.md` 新增與 `install/manifest/install-items.json` 註冊後，本機 commit `b2a7958` 成功，但 `git push origin master` 被拒絕，錯誤訊息與 2026-09-11 首次記錄的完全相同：

```
remote: error: refusing to update checked out branch: refs/heads/master
remote: error: By default, updating the current branch in a non-bare repository
! [remote rejected] master -> master (branch is currently checked out)
error: failed to push some refs to 'ssh://rumi725p.synology.me:23231/home/jenkins/agent-space-rumi'
```

確認同一根因：`/home/jenkins/agent-space-rumi` 與 `/home/jenkins/claude-skills` 一樣，是 rumi725p 上 checkout 著 `master` 的 non-bare repo，不接受外部 clone 直接 `git push` 進去。上方 2026-09-11 記錄的解法（改成 SSH 進 rumi725p 本地執行 `git add`/`commit`/`push`）原則上同樣適用，但本次僅依使用者指示記錄現象，尚未實際執行該解法——本機 commit `b2a7958` 目前仍只停留在本機，未落地到 origin。

**現況**：commit `b2a7958`（`Add close-check-rumi command: personalized close-session-check + 4-repo clone check + framework/space verify`，2 files changed）已存在於本機 `agent-space-rumi` clone，等待落地方式裁決。

**disposition**：待補記＋待落地（是否要就地把「SSH 進 rumi725p 本地跑 git」固化成前述待辦一的 `remote-run` work-script範本，或每次仍手動 SSH，由後續處理者裁決；`b2a7958` 本身待使用者指示如何落地）。

**Priority**：Medium（環境限制本身已記錄過一次仍未固化，第二次獨立復發印證了「待辦一」work-script 固化的 ROI 在上升）。

---

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-remote-run-workscript-nonbare-push-20260911.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-remote-run-workscript-nonbare-push | `delegate/ts-cls-sasm-remote-run-workscript-nonbare-push/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-remote-run-workscript-nonbare-push executor=mac-mini reason=same failure: [C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp-sasm-remote-run-workscript-nonbare-push-20260 | `delegate/sp-sasm-remote-run-workscript-nonbare-push-20260/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp-sasm-remote-run-workscript-nonbare-push-20260 executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp2-sasm-remote-run-workscript-nonbare-push-20260 | `delegate/sp2-sasm-remote-run-workscript-nonbare-push-20260/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp2-sasm-remote-run-workscript-nonbare-push-20260 executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |

2026-10-27 第 14 輪：ts-cls-sasm-remote-run-workscript-nonbare-push BLOCKED，依 Stuck 把失敗原因寫進 task.md，改用 Split 格式以新 id 重上佇列。

## 2026-10-27 使用者裁示

2026-10-27 `/auto-project-run` 第 13 輪步驟 4：同輪對同類裁示題，使用者回答「依照 SPEC 處理」，並指示「不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩」「遇到缺口先自己走現成的工具，不把工作轉給使用者」。本項原寫「需使用者裁示」的下一步，改由 `/project-run` 依 `Synology-git-backend-SPEC.md` 與本專案核心文件自行決定，不再回頭問使用者。

## State Tracker

- 本地佇列：已回收 0、待回收 0、BLOCKED 3、取消 0；下一步：處理 BLOCKED

## Session Log

- 2026-10-27 collect ts-cls-sasm-remote-run-workscript-nonbare-push BLOCKED secs=226 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 collect sp-sasm-remote-run-workscript-nonbare-push-20260 BLOCKED secs=197 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 /auto-project-run 第 15 輪：sp-sasm-remote-run-workscript-nonbare-push-20260 BLOCKED（[C4] 連兩輪 piece 非逐字或超出 6–120 字），加失敗原因與 input/lines.txt 後以 sp2-sasm-remote-run-workscript-nonbare-push-20260 重上佇列
- 2026-10-28 collect sp2-sasm-remote-run-workscript-nonbare-push-20260 BLOCKED secs=349 model=ollama/qwen3.5-9b-16k J=0

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-remote-run-workscript-nonbare-push-20260911.md | simply-1 | no | evidence: item:24, item:26 | deviation: The rule "must pass a delegation-enhance Six Dimensions audit before scripting it, don't skip the audit" points to no SPEC section or user ruling, so deleting it loses nothing.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## 2026-10-28 /auto-project-run：併入

本項內容已併入 [todo-backend-lacks-nas-command-exec-action](../items/todo-backend-lacks-nas-command-exec-action.md)：待辦 1 remote-run 腳本（待辦 2 non-bare push 限制已記於 sgb README.md:44）。
