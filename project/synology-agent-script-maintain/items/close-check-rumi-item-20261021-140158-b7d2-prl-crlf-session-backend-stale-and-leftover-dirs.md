# prl CRLF 修正 session 遺留：舊版 backend 記憶、-Force 被 hook 擋、NAS 殘留暫存目錄

## 現象
處理 token-saving item `todo-prl-verify-crlf-hash-mismatch`（agent-framework `1a0dead`、agent-workspace `965ae24c`）時：
1. 當時本機安裝的 `synology-git-backend.ps1` 只有 11 個 action、無 `verify-published`；memory（reference_synology_git_backend_tool.md）仍記為 v1.6.0，但 agent-space-rumi 的 skill 已是 v2.19.0。
2. permission-lifecycle hook 擋下 `-Force`（連 `New-Item -Force` 也被擋）；memory 中「write 一律 -Force」的做法行不通，需先 `read` 建 baseline 再 `write`。
3. NAS `/home/jenkins/prl-pub`、`/home/jenkins/prl-pub2` 為本次發布暫存目錄，因 hook 擋遞迴強制刪除未能清除。
4. agent-workspace 發布時 `pull --rebase` 被他人 synocam 未提交改動擋住，改在 jenkins host 手動 `git push origin HEAD:master`（上游未前進、只領先自己的 commit）。

## 為什麼 agent 不能直接處理
memory 是否改寫與 hook 規則是否放寬屬使用者策略；遞迴強制刪除受 hook 保護，依規則不能繞過；暫存目錄是否仍被其他程序使用無法百分之百確認。

## 建議下一步
(a) 更新 memory 的 backend 版本與安裝路徑為 space clone 的 v2.19.0，並註明 `-Force` 受 hook 限制；(b) 以 `archive-move` 處理 `~/prl-pub`、`~/prl-pub2`；(c) 在 [[synology-agent-script-maintain]] 評估 publish 遇他人 WIP 時提供只推已 commit 的 fallback。

```reverify
manual: memory 與 NAS 暫存目錄現況需人工判斷是否已處理
```

## 2026-10-25 /auto-project-run 範疇檢查：移出

- 原專案：`agent-space-rumi/project/close-check-rumi`
- 判定不在範圍的依據：`~/.claude/commands/close-check-rumi.md`（本專案核心文件）：本專案負責收尾流程、三層同步、本機 clone 與暫存環境；本項要修改的是別的專案所維護的資產；對照 `project/synology-agent-script-maintain/STATE.md`「範疇」：該專案維護 synology-agent-script 與 synology-git-backend 的邊界、本機安裝與設定；本項要改的是 synology-git-backend／其 action 或該專案自己的 STATE
- 移往：`agent-space-rumi/project/synology-agent-script-maintain/items/`（檔名不變）

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/close-check-rumi-item-20261021-140158-b7d2-prl-crlf-session-backend-stale-and-leftover-dirs.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-close-check-rumi-item-20261021-140158-b7 | `delegate/ts-cls-sasm-close-check-rumi-item-20261021-140158-b7/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-close-check-rumi-item-20261021-140158-b7 executor=mac-mini reason=retry cap: 3 rounds ran but gave a wrong or failed result; this task has done-criteria=5 expected-output-lines=16; hint: one behavior per task; add the failure reason to task.md, rewrite or split the task ） |
| sp-sasm-close-check-rumi-item-20261021-140158-b7 | `delegate/sp-sasm-close-check-rumi-item-20261021-140158-b7/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp-sasm-close-check-rumi-item-20261021-140158-b7 executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp2-sasm-close-check-rumi-item-20261021-140158-b7 | `delegate/sp2-sasm-close-check-rumi-item-20261021-140158-b7/out/split.tsv` | 已回收 |

2026-10-27 第 14 輪：ts-cls-sasm-close-check-rumi-item-20261021-140158-b7 BLOCKED，依 Stuck 把失敗原因寫進 task.md，改用 Split 格式以新 id 重上佇列。
| sp3-sasm-close-check-rumi-item-20261021-140158-b7 | `delegate/sp3-sasm-close-check-rumi-item-20261021-140158-b7/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp3-sasm-close-check-rumi-item-20261021-140158-b7 executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| close-check-rumi-item-20261021-140158-b7d2-prl-crlf-session-backend-stale-and-leftover-dirs-split | `delegate/close-check-rumi-item-20261021-140158-b7d2-prl-crlf-session-backend-stale-and-leftover-dirs-split/out/` | 待回收 |

## 2026-10-27 使用者裁示

2026-10-27 `/auto-project-run` 第 13 輪步驟 4：同輪對同類裁示題，使用者回答「依照 SPEC 處理」，並指示「不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩」「遇到缺口先自己走現成的工具，不把工作轉給使用者」。本項原寫「需使用者裁示」的下一步，改由 `/project-run` 依 `Synology-git-backend-SPEC.md` 與本專案核心文件自行決定，不再回頭問使用者。

## State Tracker

- 本地佇列：已回收 1、待回收 1、BLOCKED 3、取消 0；下一步：等佇列回收 close-check-rumi-item-20261021-140158-b7d2-prl-crlf-session-backend-stale-and-leftover-dirs-split
- 回收前不要自行製作

## Session Log

- 2026-10-27 collect ts-cls-sasm-close-check-rumi-item-20261021-140158-b7 BLOCKED secs=215 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 collect sp-sasm-close-check-rumi-item-20261021-140158-b7 BLOCKED secs=144 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 /auto-project-run 第 15 輪：sp-sasm-close-check-rumi-item-20261021-140158-b7 BLOCKED（[C4] 連兩輪 piece 非逐字或超出 6–120 字），加失敗原因與 input/lines.txt 後以 sp2-sasm-close-check-rumi-item-20261021-140158-b7 重上佇列
- 2026-10-28 collect sp2-sasm-close-check-rumi-item-20261021-140158-b7 已回收 secs=175 model=opencode/big-pickle J=717
- 2026-10-28 /auto-project-run 步驟 4：review sp2-sasm-close-check-rumi-item-20261021-140158-b7：列 1 退回（刪除 NAS 暫存目錄標成本地）、列 2 接受 → 重上 sp3-sasm-close-check-rumi-item-20261021-140158-b7
- 2026-11-27 collect sp3-sasm-close-check-rumi-item-20261021-140158-b7 BLOCKED secs=207 model=ollama/qwen3.5-9b-16k J=

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/close-check-rumi-item-20261021-140158-b7d2-prl-crlf-session-backend-stale-and-leftover-dirs.md | simply-1 | no | evidence: item:14(c); STATE.md:68, STATE.md:229 | deviation: Next step (c), a new "push only committed changes" fallback when others have WIP, repeats the existing -TempWorktree path and the open todo-publish-paths-dirty-tree-fallback item, so it should be merged into them.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## 2026-10-28 /auto-project-run 簡化檢查（simply-check）

simply-1 | no | evidence: item:14 (c); STATE.md:68, STATE.md:242 (items/todo-publish-paths-dirty-tree-fallback-20261021.md) | deviation: Next step (c), a new "push only committed changes" fallback when others have WIP, repeats the existing -TempWorktree path and the open todo-publish-paths-dirty-tree-fallback item, so merging it into that item replaces it. The 2026-10-27 merge fix was not applied, so line 14 still has it.
