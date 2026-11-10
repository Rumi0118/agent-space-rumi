# project-running-maintain：audit-gaps item 在 maintain-6 不收斂而 BLOCKED，另有 8 個 item 尚未跑

## 現象

2026-11-10 `/auto-project-run /home/jenkins/agent-workspace/asset-maintain/project-running-maintain --run` 結束為 BLOCKED：`items/todo-asset-set-audit-gaps-2-3-4-5-remaining-20261105/item.md` 的 gate-maintain 在 maintain-6 沒通過，item 已寫入 `## 待裁決`。專案內另有 8 個可跑的 todo item 還沒執行（run 在 BLOCKED 處停止），含新增的 `todo-check-state-items-consistency-unsourced-80-char-and-60-line-limits-20261109.md`。

```reverify
check: grep -c "待裁決" C:/Users/User/.claude/agent-workspace/asset-maintain/project-running-maintain/items/todo-asset-set-audit-gaps-2-3-4-5-remaining-20261105/item.md
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

maintain-6 要求每個限制都有來源（SPEC 章節或使用者原話），`待裁決` 內的項目缺使用者價值裁示；run 規則禁止自行新增或採納使用者沒要求的規則。

## 建議下一步

1. 使用者裁示 item 內 `待裁決` 清單後，再跑一次 `/auto-project-run <project> --run`，它會續跑 audit-gaps 與其餘 8 個 item。
2. 不要為了讓 maintain-6 過關而刪題或放寬題目。
