# sgb README 條列與 tests/self 對不上的缺口

來源：2026-10-21 project-run（read -Ref，v2.20.0）Coverage pass：README 有 98 條 bullet，僅本次新增的兩條有對應的 tests/self 檢查，其餘靠 execute-item 的 coverage-pass 逐條產 check script（artifact 在 `~/.claude/executions/cov-artifacts/exec-20261021-read-ref/`）。

要做：決定這些逐條 check 要不要沉澱成 asset 內的 tests/self；若要，用機制產生並維持與 README 同步，不手寫 98 支。

範圍外：本次 Contract 只要求新 bullet 有對應檢查。

## 2026-10-24 移出（/auto-project-run 步驟 1 負責範圍檢查）

- 原專案：`agent-workspace/asset-maintain/project-running-maintain`
- 判定不在範圍的依據：原專案 `project-running-maintain` 的 `STATE.md`「範疇」段：「本專案僅追蹤『`/project-run` 流程本身』的治理維護」；要補的是 synology-git-backend README 條列與 tests/self 的對應，不是 /project-run 流程本身。
- 移往：`agent-space-rumi/project/synology-agent-script-maintain`（目標專案 `STATE.md` 待辦索引已追蹤 synology-git-backend 本體、SPEC 與規格閘（`items/todo-sgb-spec-gate-20261020/item.md`、`items/todo-sgb-publish-contract-spec-20261020.md`））。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-readme-bullet-vs-tests-self-parity.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-sgb-readme-bullet-vs-tests-self-parity | `delegate/ts-cls-sasm-sgb-readme-bullet-vs-tests-self-parity/out/classify.tsv` | 待回收 |

## 2026-10-27 使用者裁示

2026-10-27 `/auto-project-run` 第 13 輪步驟 4：同輪對同類裁示題，使用者回答「依照 SPEC 處理」，並指示「不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩」「遇到缺口先自己走現成的工具，不把工作轉給使用者」。本項原寫「需使用者裁示」的下一步，改由 `/project-run` 依 `Synology-git-backend-SPEC.md` 與本專案核心文件自行決定，不再回頭問使用者。
