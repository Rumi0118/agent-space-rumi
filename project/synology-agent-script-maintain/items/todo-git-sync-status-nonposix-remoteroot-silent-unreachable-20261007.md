---
source: items/todo-git-sync-upload-ahead-force-not-forwarded-20261006.md（AC-4 前置，2026-10-07）
source_heading: "git-sync-* 在 RemoteRoot 被 Git Bash 路徑轉換後靜默回報 NAS_UNREACHABLE"
original_date: 2026-10-07
status: todo
---

## RemoteRoot 被 MSYS 路徑轉換時，`git-sync-status` 靜默回報 `NAS_UNREACHABLE`

**現象**：從 Git Bash 直接呼叫 `powershell ... -RemoteRoot /home/jenkins/agent-space-rumi`，MSYS 會把引數轉成
`C:/Program Files/Git/home/jenkins/...`。`Get-NasLeg` 因 RemoteRoot 不以 `/` 開頭而「為了讓本機測試不連網」
直接短路成 `reachable=false`，與真的連不上 NAS 的輸出完全相同，繞了一圈才查出（本次約耗 6 次呼叫）。

**因應**：呼叫前設 `MSYS_NO_PATHCONV=1`，並以 Windows 路徑引用 .ps1。

**建議方向**：`Get-NasLeg` 對「非 POSIX RemoteRoot」輸出明確警告（例如 `RemoteRoot is not a POSIX path`），
或在 classification 區分 `NAS_UNREACHABLE` 與「參數無效」；保留本機測試短路但不再靜默。範圍：`synology-agent-script`。
