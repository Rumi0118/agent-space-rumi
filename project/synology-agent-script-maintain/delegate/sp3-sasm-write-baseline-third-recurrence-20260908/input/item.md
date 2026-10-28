## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-write-baseline-third-recurrence-20260908.md | simply-1 | no | evidence: items/todo-write-baseline-third-recurrence-20260908.md:20; Synology-git-backend-SPEC.md §4 | deviation: Direction C relaxes the baseline to a local-vs-remote sha256 match, has no source, and goes against SPEC §4's baseline guard.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

