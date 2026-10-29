---
name: feedback-hide-ps-console-when-launching-gui
description: Launching a PowerShell WPF GUI via Start-Process must hide the PS console (-WindowStyle Hidden) or the user gets a useless empty console window they have to minimize every time.
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 08260e2d-40c1-4bcf-bf3a-f3e4fc85157c
  modified: 2026-08-17T18:41:29.821Z
---

Launching a WPF-hosted-in-PowerShell GUI must not surface the underlying PS console window. Every time it does, the user has to minimize it manually and it clutters the taskbar.

**Why:** The user pointed this out during skills-manager GUI verification (2026-08-17). They said 「有一個沒有內容的 PS 視窗 / 每次都會忘記做最小化」— it is a recurring irritation, not a one-off.

**How to apply:**
- When launching a .ps1 that opens a WPF window via `Start-Process`, ALWAYS pass `-WindowStyle Hidden` in the ArgumentList.
- Better long-term: give the tool a `.pyw`-equivalent launcher — a small `.cmd` or shortcut that invokes `powershell -WindowStyle Hidden -File ...` so users double-clicking it don't see the console either.
- For screenshot verification of a GUI, don't stop at "the window opened" — actually programmatically click the primary action (Refresh / OK / Submit) via UI Automation, wait for its async op to complete, THEN take the screenshot showing populated state. Opening + snapping empty state is not verification.
