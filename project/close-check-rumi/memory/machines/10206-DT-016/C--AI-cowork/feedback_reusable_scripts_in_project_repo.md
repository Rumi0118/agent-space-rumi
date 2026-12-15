---
name: feedback-reusable-scripts-in-project-repo
description: 有重複運用價值的輔助腳本要上傳進專案 repo 隨專案跨機同步，不留在單機本地路徑
metadata:
  node_type: memory
  type: feedback
  originSessionId: f877567c-67de-426c-b952-d62e309eaa19
  modified: 2026-12-14T09:29:16.560Z
---

有重複使用價值的輔助腳本（例如某專案裡寫的 SSH/root 執行輔助工具）要上傳進該專案的 repo（如 `agent-workspace` 下的專案資料夾），隨專案一起跨機同步，不要只留在單一電腦的本地路徑（例如 `C:\...` 本機某處）。

**Why:** 使用者同時在多台電腦上工作，不在本機端留存腳本；只存在單機本地的腳本，其他電腦換手或換機接手時完全無法使用。2026-12-14 於 `nano6278-core` 專案討論 `sudo-exec.ps1`（本 session 寫的 root SSH 執行輔助腳本）是否正式取代故障的共用腳本時，使用者明確回覆：「因為我很多電腦在跑，我不留存腳本在本地端，你放這台電腦我其他台沒辦法用，有重新運用效益的都上傳到專案裡面」。

**How to apply:** 任何 session 寫出一支之後可能再被用到的輔助腳本時，預設把它放進所屬專案的 repo 路徑裡（跟著 `write`+`publish` 一起上傳），而不是只放在本機工作目錄；判斷標準是「這支腳本換一台機器還有沒有用」，有用就該進專案 repo。單純當下一次性、不會再被引用的 scratch 腳本不受此限。
