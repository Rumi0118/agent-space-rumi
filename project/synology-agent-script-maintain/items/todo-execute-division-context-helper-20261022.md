---
source: close-check-rumi 收尾（Intent 2，2026-10-22 token-saving converge item 第 2 步）
original_date: 2026-10-22
status: todo
---

## 「建 execution context／收尾 execution」做成 execute-division 的固定腳本

**現象**：

```reverify
manual: 看 agent-framework skills/execute-division/script/ 與 skills/execute-item/script/ 是否仍沒有「由規格 JSON 建 ~/.claude/executions/<id>.json」與「記錄 RED/GREEN 證據、標 COMPLETE、寫 _audit.log、刪 context」的腳本（目前只有 build-execute-target.ps1、finalize-execute-target.ps1、coverage-pass.ps1、run-self-tests.ps1）
```

每次走 `/execute-division`，都要手寫同一組不需要 LLM 判斷的步驟：

1. 由 purpose README 路徑讀內容、數 bullet，把 `covers` 的 `<slug>#*` 展開成逐條編號，組出 execution context JSON（items、verification、allowed_paths、state）寫到 `~/.claude/executions/<id>.json`。
2. 跑完 RED→GREEN 後，把每個 item 的 history 補上 RED／GREEN 證據、狀態改 COMPLETE、在 `_audit.log` 加一行（含 user_prompt 雜湊）、刪除 context。

這是重複出現的模式，不是單次：
- 2026-10-21～22 本 session 為此寫了 `mkctx.py`、`close.py`（原在 `C:\ClaudeCode\_lqi\`，已 archive-move 到 `\\snoopy.synology.com\homes\rumilu\tmp\ClaudeTmp\session-0b3e03a9-20261022-local-item-step2.zip`），前後用了 5 份 spec（spec-lq-queue／lq-skill／lpr／lad／tsm／fix）。
- 更早（2026-10-02）其他 session 也在 `~/.claude/` 根目錄留下同性質的 `create_context.ps1`、`complete_context.ps1`、`advance_item.ps1`、`finish_design.ps1`、`update_item_state.ps1`、`build_exec4_context.ps1` 等手寫腳本。

**為什麼 agent 不能直接處理**：execute-division／execute-item 是 agent-framework 的治理資產，新增 script 要走 `/asset-set` + `/execute-division`；而且 agent-framework 沒有常駐發布授權，發布要使用者裁示。

**建議下一步**：
- 在 execute-division（或 execute-item）加兩支腳本：`new-context`（輸入規格 JSON：id、prompt 檔、purposes、items，輸出 context 並跑一次 coverage-pass）與 `close-context`（輸入 id 與 RED/GREEN 證據，逐 item 記錄、寫 audit、刪 context）。
- 腳本要求 RED 證據與 GREEN 證據各自來自實際測試輸出（不允許兩者同一時間戳的空殼），以免把 RED 階段變成形式。
- 做完後清掉 `~/.claude/` 根目錄那批舊手寫腳本（先確認沒有排程在用）。
