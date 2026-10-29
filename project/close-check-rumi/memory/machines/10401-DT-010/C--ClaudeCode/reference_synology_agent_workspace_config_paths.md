---
name: reference-synology-agent-workspace-config-paths
description: 本機 synology-agent-workspace config.json 的 skillsManagerPath / synologyGitBackendPath 實際正確值
metadata: 
  node_type: memory
  type: reference
  originSessionId: e3cb1219-6a1d-40d4-8883-ccd0ae885403
  modified: 2026-09-04T07:10:42.407Z
---

`%APPDATA%\synology-agent-workspace\config.json` 裡兩個路徑欄位在這台機器（User）上的正確值：

- `skillsManagerPath`：`C:\ClaudeCode\skills-manager\skills-manager.ps1`
- `synologyGitBackendPath`：`C:\Users\User\.claude\tools\synology-git-backend\synology-git-backend.ps1`（注意是 `.claude\tools\`，不是 `.claude\skills\synology-git-backend\`——後者沒有對應的 Junction）

**Why**：`synology-git-tools` → `synology-agent-workspace` 遷移（2026-09-04，見 [[reference_synology_git_tools_script]]）後首次跑 `skills-drift` 等委派 action 時，config.json 裡這兩個欄位是舊的預設值/範本值，跟本機實際安裝位置對不上，導致 `skillsManagerPath not found` 之類的錯誤。這是遷移文件裡記載的已知坑，但沒寫死正確值（本來就會因機器而異）。

**How to apply**：這台機器（User）之後若再遇到 `synology-agent-workspace` 的 `skills-*` action 報 path not found，直接核對/覆寫上面兩個值，不用重新搜尋。若換了新機器要重新用 `Get-ChildItem -Recurse -Filter` 找一次實際位置。
