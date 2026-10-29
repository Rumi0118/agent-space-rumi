# auto-project-run 的 SKILL.md「Provenance and limits」寫「尚未提供 command 檔改動」，字句已過時

**狀態**：待辦
**記錄日期**：2026-10-22（/gate-qa note，來源 todo-auto-project-run-archive-prefix-per-asset-set）
**Priority**：Low

## 現象

agent-space-rumi `skill/auto-project-run/SKILL.md` 的「Provenance and limits」段寫「Not provided yet: the inventory script and the command-file change that calls these scripts」。`commands/auto-project-run.md` 步驟 2 現在已呼叫 `check_archive_prefixes.py` 與 `archive_item.py --prefix`，這句對 command 這一半已不成立。

## 讓問題不再出現的方向

- 改成只列真正還沒有的部分（盤點腳本），並讓這段由 `archive_contract_test.py` 之類的測試鎖住，避免 SKILL 與 command 再各說各話。
- 改動點在 agent-space-rumi，使用者已授權直接修改並 commit push。不影響該 item 的 DONE。

## 本地佇列

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-workspace/asset-maintain/token-saving/items/todo-auto-project-run-skill-provenance-wording-stale.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cut-prov-4 | `delegate/ts-cut-prov-4/out/` | 已回收 |
| ts-prov-4 | `delegate/ts-prov-4/out/` | 已回收 |
- 2026-10-23（/auto-project-run 步驟 4 回收）：回收 `ts-cut-prov-4` PASS（secs=62，model=opencode/big-pickle，J=1965）；本機重跑各 task 的 check.sh 皆 rc=0（含組出的 task 空產物不過、ref 過、bad 不過）；組出 `ts-prov-4`，Claude 逐一讀過接受，`prl.sh lint` LINT PASS，已上佇列。本輪 J 合計 1965。
- 2026-10-25（/auto-project-run 步驟 4 回收）：回收 `ts-prov-4` PASS（secs=201，J=522），model 皆 ollama/qwen3.5-9b-16k，本機重跑 check.sh rc=0，產物放到 `delegate/<id>/out/`。本輪 J 合計 522。

### 佇列彙總（2026-10-25 Finish）

| task id | 狀態 | 機器 | secs | model | J |
|---|---|---|---|---|---|
| ts-cut-prov-4 | PASS | SNQdeMac-mini.local | 62 | opencode/big-pickle | 1965 |
| ts-prov-4 | PASS | SNQdeMac-mini.local | 201 | ollama/qwen3.5-9b-16k | 522 |

小計：PASS 2 個；secs 合計 263；J 合計 2487。輸入／產出分頁的列已 `purge --item` 清除，佇列列保留；task 檔留在 `delegate/<task-id>/`。

## 2026-10-23 第一階段逐列對照（/auto-project-run 步驟 4）

- 以 [todo-auto-project-run-local-ai-item-digest](todo-auto-project-run-local-ai-item-digest.md) 的「第一階段檢查」為準（2026-10-23 使用者裁示），本段是 /auto-project-run 另一份逐列結果，只作對照；第二階段已上佇列的 `ts-cut-*` 依本段的接受列切出。
- 回收：`ts-cls-auto-project-run-skill-provenance-wording-stale` PASS，86 秒，opencode/big-pickle，J 533。操作端重跑 check.sh rc=0，產物在 `delegate/ts-cls-auto-project-run-skill-provenance-wording-stale/out/classify.tsv`。
- Claude 逐列對照原文檢查：
  - 接受：4。其餘 keep-claude，正確。
- 已上佇列：`ts-cut-prov-4`（見 `## 本地佇列`）。第二階段：每個被接受的列上一個本地 AI task（`ts-cut-<簡稱>-<列號>`），寫出 task 目錄（task.md 的主要段落、check.sh、假資料、參考實作、錯誤實作）；該 task 的 check.sh 驗證組好的 task 對空產物 rc≠0、套參考實作 rc=0、套錯誤實作 rc≠0。回收後 Claude 再跑 `prl.sh lint` 確認 LINT PASS，通過才把產出的 task `add` 上佇列。範本在 `delegate/_tools/cut-task/`。43 個 task 上佇列前都跑過 `prl.sh lint`，全部 LINT PASS。

## State Tracker

- 本地佇列：已回收 2、待回收 0、BLOCKED 0、取消 0；下一步：無

## 追加（2026-10-27，第 5 輪 /auto-project-run 步驟 3）

- 併入 [todo-auto-project-run-skill-description-omits-count-sync-20261023](/home/jenkins/agent-workspace/asset-maintain/token-saving/archive/merged-auto-project-run-skill-description-omits-count-sync-20261023.md)：同一份 SKILL.md 的 frontmatter description 仍只寫「STATE.md rows, move to archive/, link rewrite」，沒寫 helper 也會改寫表頭計數（`sync_heading_counts`）。本項改字句時一併讓 description 與實際效果同步。

## simply-check（2026-10-27，第 6 輪 /auto-project-run 步驟 1）

```text
simply-1 | no | evidence: item:13 "並讓這段由 `archive_contract_test.py` 之類的測試鎖住，避免 SKILL 與 command 再各說各話" | deviation: a new test mechanism to lock the wording, with no SPEC section or user words behind it. Just fixing the stale sentence would replace it.
```

## simply-check（2026-10-28，第 7 輪 /auto-project-run 步驟 1）

simply-1 | no | evidence: todo-auto-project-run-skill-provenance-wording-stale.md:13 | deviation: a new test mechanism (`archive_contract_test.py`) to lock the wording, with no SPEC section or user words behind it. Just fixing the stale sentence replaces it

依 simply-check「Fixing a no」交由本 item 的 /project-run 處理：刪掉沒有出處的限制，或把使用者原話補進 USER-PROMPT.md，不新增機制補償。

## simply-check（2026-10-28，第 8 輪 /auto-project-run 步驟 1）

simply-1 | no | evidence: items/todo-auto-project-run-skill-provenance-wording-stale.md:13 | deviation: Line 13 adds a new test mechanism (`archive_contract_test.py`) to lock the wording, with no SPEC section or user words behind it. Just fixing the stale sentence would replace it.

依 simply-check「Fixing a no」交由本 item 的 /project-run 處理：刪掉沒有出處的限制，或把使用者原話補進 USER-PROMPT.md，不新增機制補償。

## simply-check（2026-10-28，第 9 輪 /auto-project-run 步驟 1）

simply-1 | no | evidence: items/todo-auto-project-run-skill-provenance-wording-stale.md:13 | deviation: Line 13 adds a new test mechanism (`archive_contract_test.py`) to lock the wording, with no SPEC section or user words behind it. Just fixing the stale sentence would replace it.

依 simply-check「Fixing a no」交由本 item 的 /project-run 處理：刪掉沒有出處的限制，或把使用者原話補進 USER-PROMPT.md，不新增機制補償。

## 2026-10-29 自 token-saving 移入（/auto-project-run 負責範圍檢查）

- 原專案：`/home/jenkins/agent-workspace/asset-maintain/token-saving`（原路徑 `items/todo-auto-project-run-skill-provenance-wording-stale.md`）。
- 判定依據：本項要改的是 agent-space-rumi `skill/auto-project-run/SKILL.md`。space-install `README.md`「範圍」最後一條寫明 `skill/auto-project-run/`「2026-10-28 使用者裁示納入」；`USER-PROMPT.md` 2026-10-28 原話：「auto-project-run 到 /home/jenkins/agent-space-rumi/project/space-install」。
- 移往：`/home/jenkins/agent-space-rumi/project/space-install/items/`（檔名不變）。
- 檔內原本的相對連結已改成 token-saving 的 NAS 絕對路徑。本項的本地佇列 task 已全部回收、已完結；task 檔留在 `/home/jenkins/agent-workspace/asset-maintain/token-saving/delegate/<task-id>/`。
- 另：agent-workspace project-running-maintain 的 `items/todo-auto-project-run-no-hand-patch-rule-without-source-20261029.md`（2026-10-29 使用者高優先裁示）要刪的正是同一段 Provenance 與 `archive_contract_test.py`，可一起處理。
