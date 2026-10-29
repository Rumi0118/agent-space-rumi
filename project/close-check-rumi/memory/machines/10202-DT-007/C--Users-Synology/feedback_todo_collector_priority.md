---
name: feedback-todo-collector-priority
description: 使用者的 TODO 若已存在「XX 收集 / 案件 & 方案 & 方向 收集」這類 collector 條目，新觀察要 append 進其 body，不要為同一主題另開新 category
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 2a606d55-4cfe-405e-89e2-5ef350afd248
  modified: 2026-08-14T14:16:05.140Z
---

當 `/close` 或其他情境要把 session 觀察寫進 TODO 時，先掃 `todo-list-open` 看有沒有以「XX 收集」「案件 & 方案 & 方向」「收集清單」等關鍵字結尾的 collector 條目——那是使用者刻意設計的綜合收集點。發現時：

- 用 `script-steward.ps1 -Action todo-append-body -Match "<collector 關鍵字>" -BodyFile <body-file>` 把新內容 append 進去
- 不要另開新 category（例如 `[TOKEN 節省項目]`）——那會割裂原本的綜合視角

**Why**：使用者本 session（2026-08-14）明確糾正——已存在的 `[長期任務] TOKEN 節省，案件 & 方案 & 方向 收集`（TODO 27）就是給這類觀察用的 collector；我卻自行建了 `[TOKEN 節省項目]` 新 category、把三筆 token-saving observation 拆放進去，導致同主題內容分散兩地。使用者原話：「我是要你把他加到 [長期任務] TOKEN 節省，案件 & 方案 & 方向 收集 / 你幹嘛沒是自己又多加一個」。

**How to apply**：`/close` 的 Intent 2 memoization / 一般 TODO 寫入前的 checklist——
1. `script-steward.ps1 -Action todo-list-open` 掃現況
2. 找關鍵字（本主題就是「TOKEN」「收集」）
3. 命中 collector 就 append 進去
4. 沒命中才考慮新 category（且新 category 只在主題明顯獨立於既有 category 時建）

也適用其他主題的 collector（例如未來若出現「XX 觀察收集」「XX 案件收集」等命名的條目）。
