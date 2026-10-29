---
name: feedback_synology_git_backend_writecommit_message_non_ascii_corruption
description: synology-git-backend write-commit 的 -Message 帶繁體中文時 commit message 本身會在 NAS 端變亂碼，但檔案內容不受影響
metadata:
  node_type: memory
  type: feedback
  originSessionId: b27f6b46-44d8-4811-a9eb-f2f2ba10e3d5
  modified: 2026-10-01T02:58:43.121Z
---

`synology-git-backend.ps1 -Action write-commit`（或其他經 `-Message` 傳遞字串的 action）若
`-Message` 內含繁體中文，commit message 本身在 NAS 端 `git log` 顯示會變亂碼；但透過 scp 傳輸的
檔案內容本身不受影響，逐位元組核對仍正確。2026-10-01 於 `agent-space-rumi` commit `e222957`
實測重現；同一輪改用純英文 `-Message` 發布 wiki 筆記（commit `a24afeb`）則完全正常，交叉證實問題
出在「PowerShell 組指令列 → SSH 傳給 NAS 端 shell 執行」這段路徑對非 ASCII 字元的編碼轉換，而非
檔案傳輸機制本身。

**Why：** 已發布到共用上游的 commit 不應 amend，所以發現亂碼當下沒有「修正」的選項，只能記住
以後怎麼避免。

**How to apply：** 之後用 `write-commit`／`publish` 等會把 `-Message` 當指令列參數傳遞的
action，若要讓 commit history 保持可讀，`-Message` 改用英文描述；檔案內容本身（繁體中文）走
scp 傳輸不受此限制，可以正常用中文。詳見 wiki 筆記
`00-SNQ-wiki/inbox/session-20261001-105819-close-check-rumi-writecommit-encoding.md`。
