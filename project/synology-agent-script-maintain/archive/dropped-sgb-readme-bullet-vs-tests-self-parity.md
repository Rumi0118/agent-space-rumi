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
| ts-cls-sasm-sgb-readme-bullet-vs-tests-self-parity | `delegate/ts-cls-sasm-sgb-readme-bullet-vs-tests-self-parity/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-sgb-readme-bullet-vs-tests-self-parity executor=mac-mini reason=same failure: [C3][C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |

## 2026-10-27 使用者裁示

2026-10-27 `/auto-project-run` 第 13 輪步驟 4：同輪對同類裁示題，使用者回答「依照 SPEC 處理」，並指示「不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩」「遇到缺口先自己走現成的工具，不把工作轉給使用者」。本項原寫「需使用者裁示」的下一步，改由 `/project-run` 依 `Synology-git-backend-SPEC.md` 與本專案核心文件自行決定，不再回頭問使用者。

## State Tracker

- 本地佇列：已回收 0、待回收 0、BLOCKED 1、取消 0；下一步：處理 BLOCKED

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-sgb-readme-bullet-vs-tests-self-parity.md | simply-1 | no | evidence: item:5 | deviation: The proposed generator that keeps README bullets matched to tests/self has no source (SPEC §8 asks for contract tests, not README-bullet parity), and a "not checked" note could replace it.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## Session Log

- 2026-10-28 collect ts-cls-sasm-sgb-readme-bullet-vs-tests-self-parity BLOCKED secs=187 model=ollama/qwen3.5-9b-16k J=0

## 2026-10-28 /auto-project-run 簡化檢查（simply-check）

simply-1 | no | evidence: items/todo-sgb-readme-bullet-vs-tests-self-parity.md:5 | deviation: The proposed generator that keeps README bullets matched to tests/self has no source; SPEC §8 asks for contract tests, not README-bullet parity. A "not checked" note could replace it.

## 2026-10-28 /auto-project-run：前提已不成立

前提已不成立：本輪 simply-check（見上方答案行）判定本項要求的限制或機制沒有 SPEC 章節或使用者原話出處，可由刪除或「未檢查」註記取代。使用者裁示（2026-10-28，AskUserQuestion 原文選項）：「全部封存 dropped（建議）」。
