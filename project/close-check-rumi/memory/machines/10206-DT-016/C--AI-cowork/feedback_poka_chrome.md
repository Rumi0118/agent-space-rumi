---
name: feedback-poka-chrome
description: "When Poka reports extension_not_connected, first check if Chrome is open; opening Chrome is usually enough to fix it."
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 56f68c75-21c9-4ce8-8e36-19283b0e3f27
---

When `common_open_tab` or any Poka MCP tool returns `extension_not_connected`, first try launching Chrome before calling `common_wake_up` or asking the user to re-pair.

**Why:** The user discovered that simply opening the Chrome browser resolved the `extension_not_connected` error — the extension reconnects automatically once Chrome is running.

**How to apply:** On `extension_not_connected`, run `Start-Process "chrome"` (or the Chrome path) via Bash to open Chrome, wait a few seconds, then retry the Poka tool call. Only escalate to the wake_up / re-pairing flow if Chrome is already open and it still fails.
