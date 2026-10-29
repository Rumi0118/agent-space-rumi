---
name: reference-sync-tool
description: 本機當前選用的同步工具 (synology-git-backend)，及其 read/write/publish 命令模板
metadata: 
  node_type: memory
  type: reference
  originSessionId: 81710acd-42de-42f3-be0a-97acad4739c8
  modified: 2026-10-02T04:24:25.861Z
---

本機當前用來對遠端 git repo 做同步的工具。凡是 SOP 提到「用同步工具」（例如 [[reference-todo-sync-target]] 的 Read/Write/Commit），實際命令從這裡拿。

**2026-10-02 更新**：`-RemoteRoot` 本來就是呼叫端參數、工具本身不綁定特定 repo，所以「GitLab claude-skills repo」這個早期敘述已經過期——claude-skills 已退役，現在常見的 `-RemoteRoot` 是 `/home/jenkins/agent-framework`、`/home/jenkins/agent-knowledge`、`/home/jenkins/agent-workspace`、`/home/jenkins/agent-space-rumi` 四庫之一，或任何其他 Jenkins host 上的 repo。下方命令模板的 `<repo>` 直接代入目標 repo 的絕對路徑即可，工具邏輯不受影響。本工具自己的安裝路徑也已搬動，見 [[reference-synology-git-backend-tool]]。

## 首選工具（2026-08-02 起）

**synology-git-backend** 取代 synology-git-sync，成為 Synology git 操作首選。

- 位置：`C:\Users\Synology\.claude\skills\synology-git-backend\synology-git-backend.ps1`（2026-10-02 起，隨 agent-space-rumi manifest 部署；舊路徑 `C:\Users\Synology\.claude\tools\synology-git-backend\` 已空懸失效）
- 版本：2026-10-02 確認 v2.11.3
- 詳細記錄：[[reference-synology-git-backend-tool]]
- 連線 identity 全由 caller 用 param 傳入（不依賴 config.json）

### Action 命令模板

Read（下載遠端到本機 staging 並建 baseline）：
```powershell
& "C:\Users\Synology\.claude\skills\synology-git-backend\synology-git-backend.ps1" `
    -Action read -RemoteHost <host> -Port <port> -SshKey <key> -RemoteRoot <repo> `
    -RemotePath <遠端相對路徑> -LocalFile <本機 staging 路徑>
```

Write（上傳本機 staging 到遠端，baseline-guard 開啟）：
```powershell
& "C:\Users\Synology\.claude\skills\synology-git-backend\synology-git-backend.ps1" `
    -Action write -RemoteHost <host> -Port <port> -SshKey <key> -RemoteRoot <repo> `
    -RemotePath <遠端相對路徑> -LocalFile <本機 staging 路徑>
```

Publish（git add -A + commit + pull --rebase + push）：
```powershell
& "C:\Users\Synology\.claude\skills\synology-git-backend\synology-git-backend.ps1" `
    -Action publish -RemoteHost <host> -Port <port> -SshKey <key> -RemoteRoot <repo> `
    -Message "<描述>"
```
（長訊息／中文用 `-MessageFile <path>` 避開 PS -File 編碼陷阱）

Status（遠端 git status）：
```powershell
& "C:\Users\Synology\.claude\skills\synology-git-backend\synology-git-backend.ps1" `
    -Action status -RemoteHost <host> -Port <port> -SshKey <key> -RemoteRoot <repo>
```

## 舊工具（仍存在但不再首選）

synology-git-sync.ps1 — `C:\ClaudeCode\work-script\synology-git-sync\synology-git-sync.ps1`（v1.0.0，2026-07-27 首發）

## Guard 特性（兩工具共同）

- `read` 會自動產生 `<LocalFile>.basehash`（sha256 sidecar）
- `write` 上傳前比對 sidecar vs 遠端 sha256，不符/缺 sidecar → **硬 throw**
- `-Force` 可繞過 guard，只在手動確認過本機版本正確覆寫遠端才用

## 換工具怎麼辦

只改本檔（[[reference-sync-tool]]），指向新工具與新命令模板。所有引用它的 SOP 不動。

## 歷史

- 2026-07-27：首發 synology-git-sync v1.0.0，同日退役 `claude-skills-git.ps1` 與 `github-sync.ps1`（兩支無 baseline guard，造成 stale-baseline clobber commit `ca8c3a2`）
- 2026-08-02：安裝 synology-git-backend v1.0.2，改為首選；synology-git-sync 仍存在但降為備用
- 2026-08-07：確認 synology-git-backend 已升至 v1.6.0（script）/ v1.6.1（SKILL.md），版本記錄補正
- 2026-10-02：使用者刪除本機 claude-skills clone，改用新四庫架構（agent-framework/agent-knowledge/agent-workspace/agent-space-rumi）；本工具本機安裝隨之從 `tools/synology-git-backend`（junction 到已退役的 claude-skills）搬到 `skills/synology-git-backend`（junction 到 agent-space-rumi），版本同步確認為 v2.11.3
