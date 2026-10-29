---
name: asset-storage-path-executions-dir
description: execute-item skill 的 Execution Context 目錄實際安裝路徑，供 <execution-context-dir> 佔位符解析用
metadata: 
  node_type: memory
  type: reference
  originSessionId: 174f789e-a91f-42eb-847b-b2d6ad1d5500
  modified: 2026-09-21T06:57:12.503Z
---

`<execution-context-dir>`（execute-item SKILL.md 用的泛用佔位符）在本機解析為：

```
C:\Users\User\.claude\executions\
```

- `<execution_id>.json` 存在此目錄下
- `_audit.log` 也在此目錄（COMPLETE/ABORTED 時 append 一行 hash-only 稽核紀錄）
- 已確認為既存、真正在用的目錄（內含先前執行留下的 `_audit.log`、`cov-artifacts/`、`exec-20260819-*` 等檔案），不是新建猜測路徑
- 權威來源：`03-skills/execution/execute-item/README.md` 第 10-11 行明確寫出這個字面路徑（"~/.claude/executions/<execution_id>.json"、"~/.claude/executions/_audit.log"），SKILL.md 本體只用泛用佔位符未寫死實際路徑

注意：曾誤登記為 `~/.claude/execution-context`（目錄名多了 `-context`），已修正刪除，見 [[feedback_dont_infer_rule_direction_from_slug_name]]（同類錯誤：先猜測命名再事後被權威文件推翻）。
