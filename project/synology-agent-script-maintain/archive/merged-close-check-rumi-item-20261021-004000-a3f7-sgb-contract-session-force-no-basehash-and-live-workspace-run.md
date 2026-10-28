# sgb Contract session：-Force 發布不寫 .basehash、本機缺 identity config、agent-workspace 有他輪 synoci 執行中

## 現象
1. 本 session 以 `write-commit` 發布 item 時兩次被 baseline guard 拒絕（"no baseline recorded"）。經 diff 確認遠端版本是本地檔案的前綴（沒有覆蓋遠端內容）後，才用強制旗標重試成功；但強制發布後仍沒有寫入新的 `.basehash`，下次發布同一檔案會再次被拒。已知相關：[[todo-basehash-guard-no-baseline-helper-20260911]]、[[todo-sync-upload-ahead-long-deletepaths-and-failed-run-basehash-20261018]]（synology-agent-script-maintain/items）。
2. 本機沒有 `%APPDATA%\synology-git-backend\config.json`，`write-commit` 報 "Identity config not found"，須每次手帶 -RemoteHost/-Port/-SshUser/-SshKey。相關：[[todo-repo-registry-config-for-sync-actions-20261002]]。
3. agent-workspace 的 NAS 工作樹有他輪 synoci 執行中：docker run pid 25307 與 `rc/watchdog.sh` pid 25509（23:33 起），未追蹤 `synocam/synocam-web-ui-autotest/runtime/round-20261020c/`、`round-20261019c/{ci.pid,synoci_run36.log,watchdog.log}` 等，另有已修改的 watchdog.log，以及孤兒 `stash@{0}: autostash`。本輪依規則一律未碰（歸屬他輪、程序仍在跑）。檔案清單與前段見 [[close-check-rumi-item-20261020-233844-6f2b-synocam-r14-unfinished-and-agent-workspace-wip]]。
4. 重驗方式：(1) `ssh NAS "grep -c . /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-publish-contract-spec-20261020.md.basehash"` 看強制發布後有無新 baseline；(2) `test -f "$APPDATA/synology-git-backend/config.json"`；(3) `ssh NAS "cd /home/jenkins/agent-workspace; git status --short | wc -l; git stash list; pgrep -f synoci"`，status 為 0、無 stash、無程序即不成立。

## 為什麼 agent 不能直接處理
1. 強制發布不寫 baseline 屬 backend 機制缺陷，修正屬 sgb Contract 工作範圍（已有 item），且本 session 受限於「不擴大範圍」。
2. 建立 identity config 會寫使用者機器設定與金鑰路徑，需使用者授權。
3. 他輪 WIP 歸屬無法在其結束前確認；孤兒 stash 使用者已明令不動。

## 建議下一步
- 由 `todo-sgb-publish-contract-spec-20261020` 的實作把「強制發布後寫 baseline」納入 Plan 並加測試；完成後本項第 1 點即不成立。
- 使用者在方便時決定是否建立 identity config（或讓 repo registry item 解決）。
- synoci 執行結束後新 session 逐檔確認 round-20261020c 等內容再入庫；stash@{0} 由使用者裁示保留或丟棄。

```reverify
manual: unclear condition
manual: command not allowed
manual: needs ssh
```

## 2026-10-25 /auto-project-run 範疇檢查：移出

- 原專案：`agent-space-rumi/project/close-check-rumi`
- 判定不在範圍的依據：`~/.claude/commands/close-check-rumi.md`（本專案核心文件）：本專案負責收尾流程、三層同步、本機 clone 與暫存環境；本項要修改的是別的專案所維護的資產；對照 `project/synology-agent-script-maintain/STATE.md`「範疇」：該專案維護 synology-agent-script 與 synology-git-backend 的邊界、本機安裝與設定；本項要改的是 synology-git-backend／其 action 或該專案自己的 STATE
- 移往：`agent-space-rumi/project/synology-agent-script-maintain/items/`（檔名不變）

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/close-check-rumi-item-20261021-004000-a3f7-sgb-contract-session-force-no-basehash-and-live-workspace-run.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-close-check-rumi-item-20261021-004000-a3 | `delegate/ts-cls-sasm-close-check-rumi-item-20261021-004000-a3/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-close-check-rumi-item-20261021-004000-a3 executor=mac-mini reason=same failure: [C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp-sasm-close-check-rumi-item-20261021-004000-a3 | `delegate/sp-sasm-close-check-rumi-item-20261021-004000-a3/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp-sasm-close-check-rumi-item-20261021-004000-a3 executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp2-sasm-close-check-rumi-item-20261021-004000-a3 | `delegate/sp2-sasm-close-check-rumi-item-20261021-004000-a3/out/split.tsv` | 已回收 |

2026-10-27 第 14 輪：ts-cls-sasm-close-check-rumi-item-20261021-004000-a3 BLOCKED，依 Stuck 把失敗原因寫進 task.md，改用 Split 格式以新 id 重上佇列。

## 2026-10-27 使用者裁示

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 問「要不要建立本機 identity config」，使用者回答（逐字）：

> 依照 SPEC 處理

下一步：`/project-run` 依 `Synology-git-backend-SPEC.md` 與本專案核心文件自行決定做法，不再回頭問使用者；在不減少該做的驗證下取最簡單的做法，遇到缺口先用現成工具。

## State Tracker

- 本地佇列：已回收 1、待回收 0、BLOCKED 2、取消 0；下一步：處理 BLOCKED

## Session Log

- 2026-10-27 collect ts-cls-sasm-close-check-rumi-item-20261021-004000-a3 BLOCKED secs=187 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 collect sp-sasm-close-check-rumi-item-20261021-004000-a3 BLOCKED secs=151 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 /auto-project-run 第 15 輪：sp-sasm-close-check-rumi-item-20261021-004000-a3 BLOCKED（[C4] 連兩輪 piece 非逐字或超出 6–120 字），加失敗原因與 input/lines.txt 後以 sp2-sasm-close-check-rumi-item-20261021-004000-a3 重上佇列
- 2026-10-28 collect sp2-sasm-close-check-rumi-item-20261021-004000-a3 已回收 secs=72 model=opencode/big-pickle J=1123

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/close-check-rumi-item-20261021-004000-a3f7-sgb-contract-session-force-no-basehash-and-live-workspace-run.md | simply-1 | no | evidence: item:15; Synology-git-backend-SPEC.md:75 | deviation: The proposed "write .basehash after a forced publish" mechanism can be deleted, because SPEC §4 makes the upload guard depend on -BaseCommit, not on .basehash.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## 2026-10-28 /auto-project-run：併入

併入 [done-sgb-publish-contract-spec-20261020](../archive/done-sgb-publish-contract-spec-20261020/item.md)：第 1 點（強制發布後的 baseline）由該 item AC25 交付（tests/paths-noise-sidecar.tests.ps1，/gate-qa 第 3 輪 PASS）；第 2 點 `%APPDATA%/synology-git-backend/config.json` 已存在；第 3 點是另一 session 在 agent-workspace 的執行，不屬本專案範圍。
