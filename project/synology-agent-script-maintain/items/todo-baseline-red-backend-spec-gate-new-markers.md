# backend 規格閘基準線：2 個 NEW、22 個 MISMATCH

來源：2026-10-21 project-run `todo-tools-compare-against-stale-tree-not-upstream` 基準線（`SUMMARY mismatches=22 new=2 stale=0`，全文 `baseline-spec-gate.txt`）。

現象：`tests/spec-gate/check-sgb-spec.ps1` 回報 `NEW C13-test-markers read-ref.tests.ps1`、`NEW C15-deployed-copy sgb-spec-gate.md`，另有 22 個 MISMATCH。

要做：逐項判斷是規格要補、baseline-subjects 要更新、還是程式要修，並讓閘門回到只剩有意義的差異。

範圍外：本次只要求不新增 MISMATCH／NEW／STALE。

## 2026-10-24 移出（/auto-project-run 步驟 1 負責範圍檢查）

- 原專案：`agent-workspace/asset-maintain/project-running-maintain`
- 判定不在範圍的依據：原專案 `project-running-maintain` 的 `STATE.md`「範疇」段：「本專案僅追蹤『`/project-run` 流程本身』的治理維護」；要修的是 synology-git-backend 規格閘的 NEW／MISMATCH，不是 /project-run 流程本身。
- 移往：`agent-space-rumi/project/synology-agent-script-maintain`（目標專案 `STATE.md` 待辦索引已追蹤 synology-git-backend 本體、SPEC 與規格閘（`items/todo-sgb-spec-gate-20261020/item.md`、`items/todo-sgb-publish-contract-spec-20261020.md`））。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-baseline-red-backend-spec-gate-new-markers.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-baseline-red-backend-spec-gate-new-marke | `delegate/ts-cls-sasm-baseline-red-backend-spec-gate-new-marke/out/classify.tsv` | 待回收 |
