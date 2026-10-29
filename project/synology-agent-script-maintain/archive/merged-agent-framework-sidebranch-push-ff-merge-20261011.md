# 待辦：agent-framework 本機 commit 經側分支推上 NAS 並 fast-forward 的固定動作包成 action

**狀態**：pending
**記錄日期**：2026-10-11（/close-check-rumi 收尾要求 1：Intent 2 不需 LLM 介入的固定動作）

## 現象

本機 agent-framework clone 直接 `git push origin master` 會被拒（NAS 端 master 正被 checkout）。本 session 改用固定三步：`git push origin master:incoming/<name>` → NAS 端 `git merge --ff-only incoming/<name>`（裸名稱）→ `git branch -D incoming/<name>`。每次都是相同指令，不需 LLM 判斷。

另：本機 `C:\ClaudeCode\aw-precheck.sh`／`aw-publish.sh`／`aw-postcheck.sh`（agent-workspace 帶 pathspec 發布三件組）仍是本機散裝 script，與 [[todo-nas-item-file-publish-wrapper-20261008]] 相關，可一起收編。

重驗方式：`grep -n "sidebranch\|ff-merge" ~/.claude/skills/synology-agent-script/SKILL.md` 有對應 action 即已解決。

## 為什麼 agent 不能直接處理

新增 action 屬 synology-agent-script 資產變更，需走 project-run；本次僅記錄動作存在。

## 建議下一步

在 synology-agent-script 新增 action（例如 `af-push -Branch master`），內含 NAS 端 dirty 檢查、ff-only 失敗即停、刪除側分支；之後一併評估收編 aw-*.sh。

## 追加（2026-10-21，/auto-project-run）

- NAS 端 ff-merge 這一半已有 backend action：`merge-ff`（v2.19.0，`ba39c05`；見 [archive/done-backend-merge-ff-action-20261015.md](../archive/done-backend-merge-ff-action-20261015.md)），刪除 NAS-only 側分支由同版 `delete-branch` 處理。本項剩下的是把「側分支 push → merge-ff → delete-branch」包成單一入口並評估收編 aw-*.sh，仍待辦。

## 2026-10-27 合併進來的 item

2026-10-27 `/auto-project-run` 第 13 輪把同一機制的下列 item 併入本項，已以 merged- 封存：

- [merged-agent-framework-push-sidebranch-bare-name-20261003](../archive/merged-agent-framework-push-sidebranch-bare-name-20261003.md)

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-agent-framework-sidebranch-push-ff-merge-20261011.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-agent-framework-sidebranch-push-ff-merge | `delegate/ts-cls-sasm-agent-framework-sidebranch-push-ff-merge/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-agent-framework-sidebranch-push-ff-merge executor=mac-mini reason=same failure: [C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp-sasm-agent-framework-sidebranch-push-ff-merge | `delegate/sp-sasm-agent-framework-sidebranch-push-ff-merge/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp-sasm-agent-framework-sidebranch-push-ff-merge executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp2-sasm-agent-framework-sidebranch-push-ff-merge | `delegate/sp2-sasm-agent-framework-sidebranch-push-ff-merge/out/split.tsv` | 已回收 |

2026-10-27 第 14 輪：ts-cls-sasm-agent-framework-sidebranch-push-ff-merge BLOCKED，依 Stuck 把失敗原因寫進 task.md，改用 Split 格式以新 id 重上佇列。

## State Tracker

- 本地佇列：已回收 1、待回收 0、BLOCKED 2、取消 0；下一步：處理 BLOCKED

## Session Log

- 2026-10-27 collect ts-cls-sasm-agent-framework-sidebranch-push-ff-merge BLOCKED secs=178 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 collect sp-sasm-agent-framework-sidebranch-push-ff-merge BLOCKED secs=169 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 /auto-project-run 第 15 輪：sp-sasm-agent-framework-sidebranch-push-ff-merge BLOCKED（[C4] 連兩輪 piece 非逐字或超出 6–120 字），加失敗原因與 input/lines.txt 後以 sp2-sasm-agent-framework-sidebranch-push-ff-merge 重上佇列
- 2026-10-28 collect sp2-sasm-agent-framework-sidebranch-push-ff-merge 已回收 secs=99 model=opencode/big-pickle J=634

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-agent-framework-sidebranch-push-ff-merge-20261011.md | simply-1 | no | evidence: item:20, item:24; STATE.md:52; Synology-git-backend-SPEC.md:13 | deviation: The proposed `af-push` action re-implements the NAS dirty-tree check and the ff-only stop that backend `merge-ff` already enforces, and SPEC §2.1 forbids building a parallel wrapper.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## 2026-10-28 /auto-project-run：併入

本項內容已併入 [todo-git-sync-upload-ahead-tempworktree-aligns-local-onto-lagging-nas-origin-20261028](../archive/done-git-sync-upload-ahead-tempworktree-aligns-local-onto-lagging-nas-origin-20261028/item.md)：本機 commit 發布到 NAS 的剩餘部分（NAS 端 merge-ff／delete-branch 已有，v2.19.0）。
