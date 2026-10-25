# /project-run-local 的本地 ollama 實跑路徑尚未驗證、多 executor 未實作

## 現象
1. 2026-10-19 首版 `/project-run-local`（agent-framework `dad4149`）試跑只走了免費雲端模型路徑，離線測試 50/50 通過；opencode → ollama 佇列（本地模型）的實際呼叫從未在真機跑過，只有離線測試以 stub 覆蓋。
2. 規格中的多 executor 並行／輪替尚未實作，`prl.sh executors` 目前只列出單一路徑。
3. execute-division 在此命令中是簡化版（未產出完整 execute-target 流程）。
4. 重驗方式：`grep -n "ollama" ~/.claude/agent-framework/skills/project-run-local/tests/*` 看是否有實跑（非 stub）紀錄；`ls ~/.claude/agent-framework/skills/project-run-local/.prl/*/ 2>/dev/null` 與 `.prl` 內是否出現 ollama executor 的 evidence 檔（有 sha256 且 `delegate-usage.log` 對得上即成立為已驗證）。

## 為什麼 agent 不能直接處理
實跑本地 ollama 需要本機模型已拉取且佔用 GPU／長時間佇列，會干擾使用者當下的機器；多 executor 與 execute-division 完整化屬 governed asset 改動，須走 /asset-set + /execute-division，且取捨（要不要做、做到哪）需要使用者價值裁示。

## 建議下一步
- 在使用者機器空閒時，用一個小型 item 跑一次 `prl.sh run` 指定 ollama executor，留下 evidence 檔後即可封存本項第 1 點。
- 第 2、3 點：決定是否要做後，再另開 governed 流程案件；相關項目見 agent-workspace `items/todo-project-run-local-command.md` 的 State Tracker。

— 2026-10-21 補 reverify block，由本地 AI 轉換（原文未動）

```reverify
manual: human judgement
```

## 2026-10-25 /auto-project-run 判定：dropped（前提已不成立）

/project-run-local 已退役（`agent-framework/commands/project-run-local.md` 已不存在，auto-project-run SKILL 記載由 /local-item 取代），「live ollama 路徑未實測」的前提不成立。
