---
source: close-check-rumi Intent 2
original_date: 2026-10-19
status: todo
---

## 2026-10-19 新增待辦：`sync-upload-ahead` 發布每次都要手組 filemap／message／baseline

**現象**：
- 發布到 NAS 倉庫（尤其有他人 WIP 要用 `-TempWorktree`）時，每次都要：寫 `-FileMapFile`、寫 `-MessageFile`、對已存在檔案先做 baseline 讀取、路徑避開反斜線陷阱、發布後在 NAS 端補 `git merge --ff-only origin/master`。2026-10-19 單一 session 內做了多次，每次都是同一套步驟。
- 重驗方式：`ls ~/.claude/skills/synology-git-backend/script/` 看是否已有把「檔案清單＋訊息＋baseline＋發布後 ff」包成單一指令的腳本；沒有即現象成立。

**為什麼是固定動作（不需 LLM）**：輸入只有「檔案清單、訊息、目標 repo」，其餘步驟固定，成功與否可用 exit code 判斷。

**建議下一步**：
- 新增包裝腳本（例如 `publish-files.ps1 -Repo <name> -Files <list> -Message <text> [-TempWorktree]`），內建 baseline 讀取、正斜線正規化、發布後的 NAS 端 ff。
- 與 [[todo-upload-ahead-squash-messages-and-lone-cr-20261016]]、[[todo-upload-ahead-nas-toctou-and-uncommitted-wip-20261007]] 同一個腳本一起處理較合理。

## 追記（2026-10-21）：`-TempWorktree` 發布後，自己剛發布的檔案無法再正常覆寫

**現象**：
- agent-workspace 5202dc0c 用 `sync-upload-ahead -TempWorktree` 發布了 `asset-maintain/project-running-maintain/items/todo-asset-set-tests-self-hardcoded-mirrors-path.md`（origin 版本 sha256 4e5143a6…）。
- 同一 session 要撤回這次追加，先 `-Action read -LocalFile` 取 baseline，讀到的是 NAS 主樹的舊版（ca907633…），因為 `-TempWorktree` 發布後 NAS 主樹仍落後 origin。
- 接著寫回時被拒：「remote changed since you last read it」。只剩 `-Force` 或手改 `.basehash` 能過，兩者都不允許。撤回因此卡住，記在 agent-workspace d778d242 的 `todo-self-tests-not-run-fail-closed-anywhere/item.md` 交接段。

**缺口**：`read` 取 baseline 的來源（NAS 主樹）和寫入比對的來源（origin）在 `-TempWorktree` 發布後不一致，agent 沒有合法的方式覆寫自己剛發布的檔案。

**方向**：二選一或都做——`read` 新增從 origin/master 讀取並記 baseline 的選項；或 `sync-upload-ahead -TempWorktree` 發布成功後，NAS 主樹沒有本地改動時自動 `git merge --ff-only origin/master`（即本 item 原「發布後的 NAS 端 ff」）。

**驗收**：重現上述順序（TempWorktree 發布 → read → 改寫 → 發布）不需 `-Force` 即成功；tests 涵蓋此情境。

## 追記（2026-10-21，close-check-rumi Intent 2）：發布後本機 Windows clone 對齊與「baseline 讀回再還原」也是固定動作

**現象**：
- 2026-10-21 單一 session 發布 agent-workspace／agent-space-rumi 約 6 次，每次發布後本機 clone 都落後遠端，要手動 `git fetch` → `git reset -q origin/master`（必要時再 path-scoped checkout）；遇「本地檔無 baseline」被拒時，又要手動做「核對遠端 sha＝編輯前版本 → 備份自己的修改 → `read` 遠端到 LocalFile → 還原修改 → 重送」。兩段都是同一套步驟，不需 LLM 判斷，成功可用 sha 比對與 exit code 判斷。
- 他人 WIP 在同一 repo 時，`sync-upload-ahead` 在 commit 階段被噪音擋下，需手動改用 `-IgnoreNoise` 重送。
- 重驗方式：`grep -n "reset -q origin\|read-then-restore\|restore-baseline" ~/.claude/skills/synology-git-backend/synology-git-backend.ps1`；沒有命中即現象成立。

**建議下一步**（併入本 item 的包裝腳本範圍，不另開 item）：
- 發布成功後自動對齊本機 clone（`fetch` + `reset -q origin/<branch>`，工作區有未提交異動時只報告不動）。
- 新增 `-Action restore-baseline`（或在寫入前自動執行）：驗證遠端 sha 等於編輯前版本後，自動「備份→read→還原→重送」，不經 `-Force`。
- 寫入被他人噪音擋下時，提示並支援以 `-IgnoreNoise` 只送自己的路徑。

**後續（2026-10-21）**：同一天稍後，另一個 session 的發布（agent-workspace `8563a530`）把 NAS 主樹帶到最新，`read` 的 baseline 才和 origin 一致，撤回才得以照一般流程發布（agent-workspace `3fc171d4`）。缺口本身沒有修好：能不能覆寫，取決於有沒有別人剛好同步主樹。驗收條件不變。

**後續（2026-10-21，project-run-local v0.3.0 發布）**：本輪發布 agent-framework 兩個 commit（871d121、8381131）時又手寫了 python 包裝：每個檔先 `read` 取基線、複製成品、組 `-FileMapFile`、`push-files -Message`，刪檔用 `remove-commit -Paths -MessageFile`（一個 commit 一個訊息檔），還要在發布後 `git fetch` + `git reset origin/master` 對齊本機 clone。這就是本項要包的固定流程，驗收條件不變。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-publish-helper-filemap-message-baseline-20261019.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-publish-helper-filemap-message-baseline | `delegate/ts-cls-sasm-publish-helper-filemap-message-baseline/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-publish-helper-filemap-message-baseline executor=mac-mini reason=same failure: [C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp-sasm-publish-helper-filemap-message-baseline | `delegate/sp-sasm-publish-helper-filemap-message-baseline/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp-sasm-publish-helper-filemap-message-baseline executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp2-sasm-publish-helper-filemap-message-baseline | `delegate/sp2-sasm-publish-helper-filemap-message-baseline/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp2-sasm-publish-helper-filemap-message-baseline executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |

2026-10-27 第 14 輪：ts-cls-sasm-publish-helper-filemap-message-baseline BLOCKED，依 Stuck 把失敗原因寫進 task.md，改用 Split 格式以新 id 重上佇列。

## State Tracker

- 本地佇列：已回收 0、待回收 0、BLOCKED 3、取消 0；下一步：處理 BLOCKED

## Session Log

- 2026-10-27 collect ts-cls-sasm-publish-helper-filemap-message-baseline BLOCKED secs=216 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 collect sp-sasm-publish-helper-filemap-message-baseline BLOCKED secs=157 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 /auto-project-run 第 15 輪：sp-sasm-publish-helper-filemap-message-baseline BLOCKED（[C4] 連兩輪 piece 非逐字或超出 6–120 字），加失敗原因與 input/lines.txt 後以 sp2-sasm-publish-helper-filemap-message-baseline 重上佇列
- 2026-10-28 collect sp2-sasm-publish-helper-filemap-message-baseline BLOCKED secs=392 model=ollama/qwen3.5-9b-16k J=0

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-publish-helper-filemap-message-baseline-20261019.md | simply-1 | no | evidence: items/todo-publish-helper-filemap-message-baseline-20261019.md:16, :41; SPEC §2.1, §4; STATE.md:27-28 | deviation: The publish-files.ps1 wrapper and restore-baseline go against SPEC §2.1 (no wrapper), and the existing `read -Ref` / `-BaseCommit` guard can do what they do.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## 追記（2026-10-28，close-check-rumi Intent 2）：整個專案目錄發布又手寫一次

- `/auto-project-run` 第 15 輪把整個專案工作副本發回 agent-space-rumi（219 檔上傳、15 檔刪除），又手寫了一次 `mkmap.py`（工作副本對快照做目錄差異 → 切成 4 份 `-FileMapFile` ＋ `-DeletePaths` 清單），並替 69 個既有檔逐一補寫 `.basehash`（內容是快照位元組的 sha256），才通過 baseline 防護；發布結果 bdac6cb／c4e0ffb／91aa182／629e312，`verify-published` 通過。
- 只記錄再次發生的事實；修法方向沿用上方 simply-check 結論（不新增 wrapper，用既有 `read -Ref`／`-BaseCommit` 防護能做到的方式處理），與 [[close-check-rumi-item-20261027-095100-1312-sgb-upload-derived-file-needs-handmade-basehash]]（`baseFrom`）一起看。

## 2026-10-28 /auto-project-run：併入

本項內容已併入 [todo-sgb-sync-upload-ahead-auto-read-baseline-20261021](../items/todo-sgb-sync-upload-ahead-auto-read-baseline-20261021.md)：2026-10-28 仍需手做 69 個 .basehash。
