---
name: feedback-auto-publish-workspace-space-rumi
description: agent-workspace / agent-space-rumi 的 commit+push 走 synology-git-backend 已有常駐授權（含 -Force），不要再問；hook v1.22.0 已白名單放行
metadata:
  node_type: memory
  type: feedback
  originSessionId: 651fb977-4cac-4854-8c77-c036122cc19a
  modified: 2026-10-16T03:27:51.469Z
---

使用者 2026-10-16 說：「只限 agent-workspace 和 agent-space-rumi 有要求 commit push 可以自動允許走 synology-git-backend 完成 不要再問我」，並裁示該 hook 若為安裝的就加白名單。

**Why:** 每次發布都停下來問「允許 -Force」讓使用者厭煩；這兩個 repo 由使用者自己掌控。

**How to apply:**
- 只限這兩個 repo（agent-framework、agent-knowledge 等其他 repo 仍照舊要問）。
- 前提是任務本身要求 commit/push；發布前仍先核對 remote==parent、遠端檔 sha256==parent blob，判準成立就直接帶強制旗標發布。
- permission-lifecycle v1.22.0（2026-10-16，agent-space-rumi `2e61574`）起 hook-pretooluse-block 的 rule (b) 對「單一 synology-git-backend.ps1 呼叫 + -RemoteRoot 為這兩個 repo」直接放行並記 whitelist-log `synology-git-backend-standing-auth`；串接其他帶強制旗標的指令仍會擋。
- 坑：rule (b) 比對原始字串，commit message 裡出現該旗標字樣也會被擋，訊息改寫成 force-flag 之類字樣。
