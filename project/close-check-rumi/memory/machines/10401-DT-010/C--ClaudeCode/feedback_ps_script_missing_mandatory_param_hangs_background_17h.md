---
name: ps-script-missing-mandatory-param-hangs-background
description: PowerShell 腳本漏傳 Mandatory 參數會互動式等 stdin，丟背景後永遠沒通知，曾造成 17 小時沒下文
metadata:
  node_type: memory
  type: feedback
  originSessionId: 59dc5e3b-af97-40f1-91b9-e2a3fa825acc
  modified: 2026-11-11T01:52:42.586Z
---

呼叫 project-run 的 .ps1（如 check-gate-ready.ps1）漏傳 Mandatory 參數（-RepoRoot、-BaseRef）時，PowerShell 會提示輸入並等 stdin；指令超過 120 秒被移到背景後沒有任何輸出也沒有完成通知，回合就卡住（2026-11-10 起 17 小時）。

**Why:** 背景任務的 output 只有前面的 echo，看起來像「還在跑」，實際是等輸入；我又用「完成後會通知」結束回合，沒有 tool call 就沒人喚醒。

**How to apply:** 跑 .ps1 一律帶齊參數、加 `< /dev/null` 與 `timeout 100`，讓缺參數立即報錯而不是等輸入；不要把這類檢查丟背景後結束回合，先前景跑完；與 [[feedback_dont_end_turn_with_promise_of_next_action]] 同源。
