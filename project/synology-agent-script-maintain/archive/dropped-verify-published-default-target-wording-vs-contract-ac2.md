# verify-published 未指定 -Commit 時的比對對象：註解（主樹 HEAD）與 Contract 字面（上游 HEAD）有落差

來源：2026-10-21 project-run `todo-tools-compare-against-stale-tree-not-upstream` 最終檢查第 1 輪 qa-15.5 組的 note（不改變裁定）。

現象：Contract 標準 2 寫「未指定時比對上游 HEAD」，而 `synology-git-backend` v2.21.0 的 `verify-published` 未指定 `-Commit` 時，是驗證「該 repo 自己的 HEAD 是否已在上游」（上游仍是判斷基準，主樹落後只報告、不決定結果）。兩者在「主樹 HEAD 落後上游」時結果相同（已發布），在「主樹 HEAD 領先上游」時才有差別。

要做：由規則審查者確認要把哪一邊寫成準則（改程式或改 Contract 字面）；若維持現況，把 backend `SKILL.md` 的 `verify-published` 說明寫明預設對象是 repo 自己的 HEAD。

範圍外：本次 Contract 的標準 2 已以固定字串測試兩種失敗原因，且測試通過。

## 2026-10-27 移出（/auto-project-run 範疇檢查）

- 原專案：`/home/jenkins/agent-workspace/asset-maintain/project-running-maintain`。
- 判定依據：要確認的是 synology-git-backend verify-published 的預設比對對象，屬 agent-space-rumi `project/synology-agent-script-maintain`；本專案 STATE.md「範疇」段：「本專案僅追蹤『/project-run 流程本身』的治理維護」。盤點時發現 sgb SKILL:55 已寫明預設對象，處理時先確認是否可直接 dropped。
- 移往：`/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain`。

## 簡化檢查（2026-10-28，/auto-project-run 第 15 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-verify-published-default-target-wording-vs-contract-ac2.md | simply-1 | no | evidence: items/todo-verify-published-default-target-wording-vs-contract-ac2.md:7,9,14 | deviation: The item says the default target is already written at "sgb SKILL:55" and that the Contract's standard 2 already passed its tests. Its remaining "要做" (spell out the default target in SKILL) is already done, so deleting or dropping the item would replace it. No SPEC section or user ruling asks for the rewording.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## 封存（2026-10-28，/auto-project-run 第 15 輪）

前提已不成立：前提不成立：預設目標已寫在 synology-git-backend SKILL.md:45 並由 ps1:2583 實作，落差已消失
