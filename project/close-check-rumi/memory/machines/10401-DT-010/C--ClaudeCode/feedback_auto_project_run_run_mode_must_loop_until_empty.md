---
name: auto-project-run-run-mode-must-loop-until-empty
description: auto-project-run --run 做完一項（含 BLOCKED／待裁決）不可收尾，必須回 run-1 重列，直到沒有可跑 item 才輸出 run-8
metadata:
  node_type: memory
  type: feedback
  originSessionId: 917fc2cc-cd59-4861-86aa-21b56a37b940
  modified: 2026-10-29T06:57:58.423Z
---

2026-10-29 在 `/auto-project-run <專案> --run` 中，第一項以 BLOCKED 結束後我直接 wrap_up 收尾，剩約 20 個可跑 item 沒跑，使用者連續追問「為什麼停下來了」。

**Why:** run 模式的停止條件只有「run-1 列表為空」。單一 item 的 DONE／BLOCKED／待裁決都只是 run-5 的結果，之後要 run-6 發布、run-7 回 run-1。把「這項有交代清楚」誤當成「整個 run 完成」。

**How to apply:** 每項處理完（含 BLOCKED）立刻接 run-6、run-7，下一個 tool call 就是列表或撤下下一項的佇列；不呼叫 wrap_up、不寫 run-8，除非重列後確實為空。BLOCKED 的 item 因有未裁決條目，下一輪自然不會再被列入。相關：[[feedback_dont_end_turn_with_promise_of_next_action]]
