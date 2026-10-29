---
name: feedback-ps1-splat-hashtable-for-named
description: "PowerShell array splat 是 positional-only，不解 -Name Value；要命名綁定一律用 hashtable splat"
metadata:
  type: feedback
---

**規則**：PowerShell array splat (`@arr`) 是 **positional-only** — 陣列元素依順序塞給目標的 positional 參數，**不解析 `-Name Value` pattern**。要「-Name Value 綁定」時一律用 **hashtable splat** (`@ht`)。

**Why**：2026-08-03 撞過。todo-manager.ps1 v4.0 開發時原本用 `[string[]]$BackendArgs = @("-Foo", "aa", "-Bar", "bb")` 傳 backend 呼叫；backend 的 ValidateSet 收到字面上的 `-Foo` 當 Action 值，直接 throw。

**How to apply**：
- 寫「透傳一組命名參數給另一 script」的介面 → 一律 `[hashtable]` 型別
- Caller 端組 `@{ RemoteHost = "..."; Port = "23231" }` 傳入
- Callee 端 splat：`& $target @ht`
- 只有已知要「順序塞給 positional」的情境才用 array splat

**驗證範例**：
```powershell
function T { param([string]$Foo, [string]$Bar) "$Foo/$Bar" }
T @('-Foo', 'aa', '-Bar', 'bb')   # ← fails: -Bar 被當第 3 個 positional
T @{ Foo = 'aa'; Bar = 'bb' }     # ← works
```

**觸發本 memory 的 session**：todo-manager.ps1 v4.0（commit f3dc3c1；2026-08-03 依新 taxonomy 從 `04-scripts/todo-manager/` 搬至 `03-skills/behaviors/todo-management/script/`）；plan `07-plans/todo-manager-v4-backend-agnostic.md`（原 `06-plans/`）。

**追蹤**：對應 TODO `[Skill] 收集 PowerShell 陷阱、累積後升級成 SKILL`——是該 backlog 目前收集到的第 1 條。
