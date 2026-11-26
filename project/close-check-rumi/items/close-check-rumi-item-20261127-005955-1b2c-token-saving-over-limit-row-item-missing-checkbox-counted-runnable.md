# token-saving 的 todo-over-limit-row-needs-fragment-cut-20261110 在待裁決段漏了 `- [ ]`，仍被 list_runnable 算成 RUNNABLE

## 現象

`/home/jenkins/agent-workspace/asset-maintain/token-saving/items/todo-over-limit-row-needs-fragment-cut-20261110.md` 的待裁決事項沒有寫成 `- [ ]` 核取方塊，所以 `list_runnable.py` 不會把它判為 `open-ruling`，而會列為 `RUNNABLE`。實際上這個 item 還在等使用者裁示，不該由 `--run` 執行。這也是 2026-11-26 的 run 中「剩下 30 個 RUNNABLE」數字偏高的原因之一。

```reverify
manual: needs ssh
```

## 為什麼 agent 不能直接處理

修正方式是在該 item 的 `## 待裁決` 下補 `- [ ]` 行，但該段要寫什麼裁示內容屬於使用者的價值判斷，而且這是 agent-workspace 中 token-saving 專案的 item，不在本收尾流程範圍內。

## 建議下一步

1. 打開該 item，把待使用者裁示的問題逐條改寫成 `## 待裁決` 下的 `- [ ]` 行。
2. 在 token-saving 專案根目錄跑 `python3 skill/auto-project-run/script/list_runnable.py <project-root>`，確認該 item 變成 `SKIP open-ruling`。
3. 順手掃一次同專案其他 item 是否有相同漏寫（待裁決段沒有 `- [ ]`）。
