---
name: feedback-ps-variable-cross-toolcall
description: PS tool call 的變數不跨次存活——read-modify-write 必須在單次 PowerShell 呼叫完成，否則寫入空檔
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 08b00cf1-2056-4f58-b10f-8b4f2b53ffae
  modified: 2026-08-05T14:53:54.185Z
---

PS tool call 的每次呼叫是獨立 process。前一次呼叫建立的 `$variable` 在下一次呼叫中為 `$null`。

**Why:** 本 session 在遠端 SKILL.md 的修復流程中：
1. 第一個 PS call 讀 remote 內容 → `$content`，apply fix → `$fixed`
2. 第二個 PS call 嘗試用 `$fixed` 寫 temp file → `$fixed` 是 `$null`，寫入空檔
3. 第三個 PS call 把空檔推到 remote → SKILL.md 被清空（409 行刪光）

**How to apply:** remote read-modify-write 必須在**單次** PowerShell tool call 中完成（read → transform → write → verify 全在一個 `$` 呼叫區塊），或用 temp file 作為 intermediate storage 並在同一 call 內寫入再讀出。永不跨 tool call 傳遞大量 content 變數。
