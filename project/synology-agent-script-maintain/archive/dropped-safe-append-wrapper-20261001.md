# 2026-10-01 新增待辦：scp+ssh cat 安全 append 手法可包裝成小工具

## 現象

本次 session 處理 `permission-lifecycle` Signal B 稽核發現、`close-check-rumi` item 23 補充、
`synology-agent-script-maintain` 交叉參照等三個待辦記錄時，反覆使用同一套手動流程：

1. 用 `Write` 工具在本機暫存檔寫好要追加的內容
2. `scp` 上傳到 NAS `/tmp/` 暫存路徑
3. `ssh ... cat <tmpfile> >> <target-file>` 追加到遠端目標檔案
4. 用 `wc -l` 取本機暫存檔行數，再用 `diff <(cat local) <(ssh tail -n <行數> remote)` 核對逐字落地
5. 確認 `exit=0` 後刪除本機暫存檔

三次操作完全同構，只有本機暫存檔路徑／遠端目標路徑／內容三個變數不同。

## 為什麼不需要 LLM 判斷（Session 收尾要求規則 1 的固定動作）

這是純機械式的「寫檔案＋上傳＋append＋核對＋清理」管線，每一步的邏輯都不需要任何語意判斷——
給定「本機來源檔路徑」「遠端目標檔路徑」兩個輸入，流程完全確定。目前靠每次手動重敲 5 道指令
組成，容易漏做核對步驟（本 session 內就曾因 `tail -n` 猜錯行數產生假陽性 diff，見下方備註）。

## 建議下一步

包成 `synology-git-backend` 的一個新 action（例如 `-Action append-verified`），或獨立小 wrapper
script，介面：

```
<script> -LocalFile <本機來源檔路徑> -RemotePath <遠端目標檔路徑>
```

內部固定執行上述 5 步，核對失敗時明確報錯並保留本機暫存檔（不自動刪除），核對成功才回報
「已確認落地、本機檔案可視需要刪除」。

備註：本次操作中曾因本機檔案未先 `wc -l` 就猜 `tail -n` 行數，導致核對出現假性不一致——
新工具應該自動抓本機檔案的實際行數，不讓呼叫端猜數字。

## 相關

與待辦分類原則一致：見 `synology-agent-script-maintain` 既有的其他「固定動作可自動化」類待辦
（例如 `items/todo-deploy-item-batch-check-20260930.md`）。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-safe-append-wrapper-20261001.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-safe-append-wrapper | `delegate/ts-cls-sasm-safe-append-wrapper/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-safe-append-wrapper executor=mac-mini reason=same failure: [C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |

## State Tracker

- 本地佇列：已回收 0、待回收 0、BLOCKED 1、取消 0；下一步：處理 BLOCKED

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-safe-append-wrapper-20261001.md | simply-1 | no | evidence: item:24; Synology-git-backend-SPEC.md:13 (§2.1) | deviation: The option of a standalone wrapper script that runs scp+ssh append outside the backend goes against SPEC §2.1, which forbids parallel wrappers, so that option can be deleted.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## Session Log

- 2026-10-28 collect ts-cls-sasm-safe-append-wrapper BLOCKED secs=185 model=ollama/qwen3.5-9b-16k J=0

## 2026-10-28 /auto-project-run：前提已不成立

前提已不成立：`synology-git-backend` v2.25.0 `write-commit` 已在單一 lock 內完成基準檢查、scp、限定範圍 commit 與 push（SKILL.md 動作表；SPEC §4），scp+ssh append 手法不再需要；另起獨立 wrapper 違反 `Synology-git-backend-SPEC.md` §2.1。
