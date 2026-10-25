# close-check-rumi 2026-10-08 19:30 收尾：agent-framework 既有 9 個 self-test 失敗、agent-workspace 本機歷史被 NAS 重寫、檢查腳本散落

## 現象

1. `agent-framework` 的 `skills/framework-lifecycle/tests/self/` 在乾淨 sandbox 下（隔離 USERPROFILE）全 suite 結果為 PASS=49 FAIL=9，基準 commit `0b6c343` 與目前 `33bae4f` 完全相同，失敗者為 `asset-set-compliance`、`asset-set-compliance-bundle`、`execute-item-process-compliance`、`execute-item-process-compliance-bundle`、`item-settings-path-param`、`skill-md-hook-wording`、`sync-status-not-installed`、`synology-git-backend-compliance-bundle`、`synology-git-backend-non-interference`。其中 `skill-md-hook-wording` 寫死要求 SKILL frontmatter `version: v0.4.0`（現為 v0.9.2），且以輸出文字判定、exit code 恆為 0，只看 exit code 的 runner 會漏掉。`clone-type-deploy-hermetic` 另有偶發失敗（單次，重跑通過）。
2. `agent-workspace` 本機 Windows clone（`C:\ClaudeCode\agent-workspace`）原有 8 個本地獨有 commit（含 `todo-framework-install-freshrun-doc-gap` 的 Contract／Plan／Execute／QA／結案 5 個 commit），但同一內容已被併發 session 的收尾流程在 NAS 端以不同 hash 重新提交（`daf77a0`…`3e7c7df`），push 到 NAS 的 temp-branch 與 NAS 端 `ff-only` 合併之間 NAS 歷史已被改寫。已備份為分支 `backup/pre-sync-20261008-182501`，並 `checkout -B master origin/master` 對齊；專案目錄 diff 為空（內容一致）。
3. 本 session 的檢查腳本與暫存留在 `C:\ClaudeCode\fw-checks\`（`common.ps1`、`run-suite.ps1`、`mark.py`、`b1-*.ps1`、`b2-*.ps1` 等）、`C:\ClaudeCode\agent-framework-work`（agent-framework 的工作 clone，3 個 commit 已發布）、`C:\ClaudeCode\tmp\cc`，皆未納入版控。
4. 前一筆 `…d5f2…` 的現象 3（`todo-publish-synoagentcli-gotchas-agent-knowledge` 仍描述未發布）已由本 session 完成並封存於 agent-workspace-maintain（archive/done-…，commit `3e7c7df` 前後）。

重驗方式：(1) 在隔離 USERPROFILE 下執行 `skills/framework-lifecycle/tests/self/` 全部 `.ps1`，看失敗清單是否仍為上述 9 個；`grep -n 'v0.4.0' skills/framework-lifecycle/tests/self/skill-md-hook-wording.ps1`。(2) `git -C C:\ClaudeCode\agent-workspace branch --list 'backup/*'` 與 `git diff master backup/pre-sync-20261008-182501 -- asset-maintain/agent-workspace-maintain`。(3) `ls C:\ClaudeCode\fw-checks C:\ClaudeCode\agent-framework-work`。

## 為什麼 agent 不能直接處理

1. 9 個失敗是既有測試與現行 SKILL／sandbox 的落差，修測試等於修改治理資產（agent-framework tests/self），且需區分「測試過時」與「真的行為退化」，屬需決策的資產變更，不在收尾範圍。
2. 本機 clone 是唯讀鏡像，依規則備份後對齊，不自動發布；備份分支是否可刪需人工確認其內容確實完全包含於 NAS。
3. 工作 clone 與檢查腳本是否保留（可作為下次改 agent-framework 文件的範本）或刪除，涉及是否仍被其他計畫依賴，無法百分之百確認零價值；刪除前依規則應用 `archive-move`，本輪不處理。

## 建議下一步

1. 在 agent-workspace-maintain 建立待辦：逐一檢視 9 個失敗測試，更新過時的版本斷言（`skill-md-hook-wording` 改為只檢查版本格式並以 exit code 回報失敗），再於 sandbox 重跑全 suite 至 FAIL=0；`clone-type-deploy-hermetic` 另查偶發原因。
2. 確認 `backup/pre-sync-20261008-182501` 與 NAS 內容一致後刪除該分支。
3. 把 `fw-checks\run-suite.ps1`（sandbox 全 suite 執行器）整理成 agent-framework 內正式腳本，再用 `archive-move` 處理 `C:\ClaudeCode\fw-checks` 與 `agent-framework-work`。

— 2026-10-21 補 reverify block，由本地 AI 轉換（原文未動）

```reverify
manual: local path not portable
manual: command not allowed
```

## 本地佇列

（2026-10-25 /auto-project-run 加入）

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/close-check-rumi/items/close-check-rumi-item-20261008-193000-e8a1-framework-selftest-baseline-and-local-leftovers.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ccr-cls-e8a1 | delegate/ccr-cls-e8a1/out/classify.tsv | 待回收 |

## State Tracker

- 2026-10-25：分類 task `ccr-cls-e8a1` 已上本地佇列，回收前不要自行製作。
