---
source: STATE.md
source_heading: "2026-09-07 — `07-plans/TODO/todo-long-term-003.md`（919 行大檔）分類遷入：I1/I3/I4"
original_date: 2026-09-07
status: todo
---

## 2026-09-07 — `07-plans/TODO/todo-long-term-003.md`（919 行大檔）分類遷入：I1/I3/I4

使用者對本檔案逐條檢視分類後，指定 I1（script-steward 專屬 verb 提案）、I3（synology-git-backend.ps1 本體仍現行的具體 bug/缺口）、I4（git-write 併發覆蓋 data-loss 未遂事故）歸類到本檔案。

### I1：script-steward 專屬 verb 提案，整批判 moot（工具已於 2026-09-06 退役）

以下 20+ 條 verb 提案全數以 `script-steward.ps1` 存在為前提，該工具已確認刪除，判定全部 moot，不遷移、不追蹤：
`git-rename`（跨檔改名三步驟合一）、`git-push` inline-adds（免 JSON 樣板）、`hook-liveness-check`、`mirror-hooks-to-local`、`todo-add -Body` inline（todo-management 已退役，見下）、`remote-python-patch`／`remote-apply-patch`、`git-mv-dir`（先 mkdir -p 再 git mv）、`ps-exec` wrapper、`lint-fix-round`、`settings-register-hook`、`publish-to-claudeconfig`／`publish-sweep-check`、`sync-subtree`、`asset-rename-refs`、`script-ensure-bom`、`pull-remote-dir`、`todo-edit-summary`、`todo-delete`、`todo-count`、`git-rm-files`。
若日後這些底層工具需求仍然成立（例如批次 rename、remote python patch），應改評估是否加進現行 `synology-git-backend.ps1` 本體（見下方 I3），而非重提 script-steward 版本。

### I3：synology-git-backend.ps1 本體仍現行的具體 bug/缺口（新增 3 項，其餘已核對為既有涵蓋）

核對後，「remove regex 寫錯」「publish -Paths 只 scope add 不 scope commit」「move/rename action 缺失」三項已由上方「8 項遷入」第 3 項 (c)(d) 與第 1 項涵蓋，不重複記錄。「git add -A 掃入不相關暫存檔」風險已由既有 MEMORY `feedback-synology-git-backend-publish-staged-pickup` 涵蓋，同樣不重複。以下為尚未追蹤的新增 3 項：

- [ ] **baseline read 只為算 hash 卻把整份內容印進 context**：多個 session（例如 2026-08-28 asset-set 契約自我強化 session）對 `CONTRACT.md`/`CONTRACT.rules.json`/`TODO.md` 等大檔執行 `-Action read`，目的只是為了在後續 `write` 前建立本機 baseline，但 Read 工具會把全文顯示進 context，單次浪費約 5-15K tokens。建議加 `-Action baseline`（或 `read` 加 `-HashOnly` 開關）：只下載並計算 sha256、不把內容印到會進 context 的路徑。
- [ ] **write baseline 綁「本機檔案路徑」而非「內容 sha256」**：本機暫存檔路徑與原始 read 時的路徑不一致時（例如 Bash 重導向到 A 路徑、PowerShell 卻要對 B 路徑 write），即使內容雜湊其實相符，仍會被拒絕「no baseline recorded」，被迫重新 read（覆蓋掉正在編輯中的草稿）再整檔重寫。建議 baseline 記錄鍵值改成「遠端路徑 + 內容 sha256」，不綁本機路徑。
- [ ] **write baseline 對全新（非 read 後編輯）檔案不友善**：freshly authored 的新檔案第一次 write 必定觸發「no baseline recorded」，被迫加 `-Force`；曾一次 session 內 5 個新檔案各踩一次。建議加 `-AllowNew` flag 或獨立 `create`（vs `update`）action，語意上是「新建」的 write 略過 baseline 檢查，只對「修改既有」的 write 強制 baseline。

### I4：git-write 併發覆蓋 data-loss 未遂事故（2026-08-28）——與既有「8 項遷入」第 2 項互相印證，非新增待辦

2026-08-28 session 對 `todo-long-term-003.md` append 時，`git-read` 抓到的本機基準已落後遠端一個 commit（缺少另一 session 剛加的一整段內容），`git-write` + `publish` 因此靜默覆蓋掉那一整段（約 25K tokens 分析內容），事後靠 `git show --stat` 抓到刪除行數異常才發現，用 `git show <sha>:<path>` 重新取出正確版本補回，未造成永久遺失。
核對後確認：此事故描述的「write 與 publish 分開呼叫之間的未鎖窗口」根因，與既有「8 項遷入」第 2 項（`write-commit` action 已解決 atomic write+commit 缺口）**是同一個問題**。既然 `write-commit` 已於 2026-09-05 落地，此事故視為該修復的具體印證案例，不再另開追蹤項；仍待確認的是既有第 2 項殘留範圍——「呼叫端是否已全面遷移到 `write-commit`」的稽核尚未做，此事故可作為稽核時的具體驗證案例之一。

---

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-todo-long-term-003-i1-i3-i4-20260907.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-todo-long-term-003-i1-i3-i4 | `delegate/ts-cls-sasm-todo-long-term-003-i1-i3-i4/out/classify.tsv` | 已回收 |

## State Tracker

- 本地佇列：已回收 1、待回收 0、BLOCKED 0、取消 0；下一步：無

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-todo-long-term-003-i1-i3-i4-20260907.md | simply-1 | no | evidence: items/todo-todo-long-term-003-i1-i3-i4-20260907.md:24; Synology-git-backend-SPEC.md §4 | deviation: The proposed -AllowNew flag or create action that skips the baseline check has no source and goes against SPEC §4's baseline guard.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## Session Log

- 2026-10-28 collect ts-cls-sasm-todo-long-term-003-i1-i3-i4 已回收 secs=143 model=ollama/qwen3.5-9b-16k J=1705

- 2026-10-28 /auto-project-run 機制化：本項是機制缺口的症狀，機制 item 為 [todo-sgb-sync-upload-ahead-auto-read-baseline-20261021](../archive/done-sgb-sync-upload-ahead-auto-read-baseline-20261021/item.md)。

## 2026-10-28 /auto-project-run 簡化檢查（simply-check）

simply-1 | no | evidence: items/todo-todo-long-term-003-i1-i3-i4-20260907.md:24; Synology-git-backend-SPEC.md §4 | deviation: The proposed `-AllowNew` flag or `create` action that skips the baseline check has no source. It goes against SPEC §4's upload baseline guard.

- 2026-10-29（/project-run todo-sgb-sync-upload-ahead-auto-read-baseline-20261021 收尾後驗證）：本項涉及的「缺 sidecar／sidecar 過時／殘留舊 sidecar 而被拒」已由 synology-git-backend v2.26.0 處理：帶 `-BaseCommit` 時上傳守門只看上游、不看 `.basehash`（Live 測試 `tests/sidecar-free-upload.tests.ps1` PASS；本輪發布 6 個檔一次完成、沒有 `-Force`、沒有 .basehash）。本項其餘部分不屬該機制，狀態不變，仍待各自處理。

## 2026-10-29 /auto-project-run：前提已不成立

前提已不成立：I1 隨 script-steward 退役而不成立；I3 三個痛點在呼叫端帶 `-BaseCommit` 時不再發生（synology-git-backend.ps1:2134 帶 base 時跳過 sidecar；新檔不需 base，ps1:852），backend v2.26.0（b3bed5e）上傳守門只以 -BaseCommit 判斷、帶 base 時不讀 .basehash sidecar，驗收見 archive/done-sgb-sync-upload-ahead-auto-read-baseline-20261021 /gate-qa PASS；I4 的覆寫風險由 v2.22.0 上傳守門處理（archive/done-sgb-upload-guard-upstream-baseline-20261022）。
