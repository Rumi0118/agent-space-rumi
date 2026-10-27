# verify-published 未指定 -Commit 時的比對對象：註解（主樹 HEAD）與 Contract 字面（上游 HEAD）有落差

來源：2026-10-21 project-run `todo-tools-compare-against-stale-tree-not-upstream` 最終檢查第 1 輪 qa-15.5 組的 note（不改變裁定）。

現象：Contract 標準 2 寫「未指定時比對上游 HEAD」，而 `synology-git-backend` v2.21.0 的 `verify-published` 未指定 `-Commit` 時，是驗證「該 repo 自己的 HEAD 是否已在上游」（上游仍是判斷基準，主樹落後只報告、不決定結果）。兩者在「主樹 HEAD 落後上游」時結果相同（已發布），在「主樹 HEAD 領先上游」時才有差別。

要做：由規則審查者確認要把哪一邊寫成準則（改程式或改 Contract 字面）；若維持現況，把 backend `SKILL.md` 的 `verify-published` 說明寫明預設對象是 repo 自己的 HEAD。

範圍外：本次 Contract 的標準 2 已以固定字串測試兩種失敗原因，且測試通過。

## 2026-10-27 移出（/auto-project-run 範疇檢查）

- 原專案：`/home/jenkins/agent-workspace/asset-maintain/project-running-maintain`。
- 判定依據：要確認的是 synology-git-backend verify-published 的預設比對對象，屬 agent-space-rumi `project/synology-agent-script-maintain`；本專案 STATE.md「範疇」段：「本專案僅追蹤『/project-run 流程本身』的治理維護」。盤點時發現 sgb SKILL:55 已寫明預設對象，處理時先確認是否可直接 dropped。
- 移往：`/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain`。
