---
name: reference-synology-git-connection
description: Synology 內部 git 中介主機（Jenkins host）連線資訊與本機同步工具路徑，用於對 claude-skills repo 做 git 操作
metadata: 
  node_type: memory
  type: reference
  originSessionId: 50177dd2-df5e-493b-8046-cb6f1aaae896
  modified: 2026-09-17T06:27:46.955Z
---

公司內部 git 中介主機（Jenkins host）連線資訊：

- **中介主機 host**：`rumi725p.synology.me`
- **SSH port**：`23231`
- **SSH user**：`root`
- **SSH key**：`~/.ssh/id_ed25519`（本機已建立，公鑰已加入對方 `authorized_keys`，免密碼登入已驗證成功）
- **git repo 位置**：`/home/jenkins/claude-skills`（遠端絕對路徑，透過 SSH 對 git working tree 操作，不需本機 clone）
  - **2026-09-17 上游遷移**：這份工作副本自己的 `origin` 真上游已從 `git.synology.inc:rumilu/claude-skills.git` 改為 `git.synology.inc:snq/agent-workspace.git` 的 `Rumi` branch（單向完整遷移，`rumilu/claude-skills` 之後不再更新）。本節上方的 host/port/user/key/RemoteRoot（hop-1，各機器實際連線用的參數）完全不受影響，只有 Jenkins 主機那份工作副本的 git remote 設定本身換了。詳見 `02-project/repeatable/asset-maintain/synology-agent-workspace-maintain/STATE.md` 2026-09-17 段落。
  - repo 對外瀏覽網址（現況）：`https://git.synology.inc/snq/agent-workspace/-/tree/Rumi`
- **本機同步工具路徑**：`C:\Users\User\.claude\tools\synology-git-backend\synology-git-backend.ps1`
  - 這是 `asset-storage-path` SKILL 的 synology-git backend 實作，v1.6.0 共 11 個動詞：`status` / `read` / `write` / `list` / `remove` / `publish` / `describe`（核心契約 7 個）+ `rev-parse` / `diff-paths`（v1.4.0 唯讀擴充）+ `find` / `grep`（v1.6.0 遠端搜尋）
  - 呼叫範例：`& synology-git-backend.ps1 -Action status -RemoteHost rumi725p.synology.me -Port 23231 -SshUser root -SshKey ~/.ssh/id_ed25519 -RemoteRoot /home/jenkins/claude-skills`
  - 已於 2026-07-31 實際跑過 `status` 與 `read`（讀 README.md）驗證成功，確認能做真正的 git 操作而非只有 SSH 連通

**Why**：這是連到公司內部 git repo（存放 Claude 用的 SKILL/命令/subagent/hook）的唯一路徑，設定一次即可持續使用，避免每個新 session 重新詢問。

**How to apply**：任何 session 需要存取 `claude-skills` repo（讀取既有 SKILL、發布新資產等）時，直接引用以上資訊呼叫 `synology-git-backend.ps1`，不用再問使用者。日常 git 操作走 `asset-git.ps1`（slug: `claude-skills-repo`），`synology-git-connection` / `synology-git-working-method` 兩份 SKILL 已廢棄不用。

**Caveat（2026-09-03）**：從 git-bash（本工具環境的 Bash tool）呼叫 `synology-git-backend.ps1` 時，`-RemoteRoot /home/jenkins/claude-skills` 這類 unix 風格路徑會被 MSYS 自動路徑轉換成 Windows 路徑（`C:/Program Files/Git/home/jenkins/claude-skills`），導致組出的 SSH 指令對遠端找不到路徑而整段失敗（`cat: ... No such file or directory` 之類）。實測 `MSYS_NO_PATHCONV=1` 環境變數不足以完全解決（會改壞 `-SshKey` 的路徑判斷，報 `-SshKey path not found`）。可靠繞法是把 `-RemoteRoot` 用雙斜線前綴：`-RemoteRoot //home/jenkins/claude-skills`（MSYS 對雙斜線開頭的路徑不做轉換）。其餘 identity 參數（`-RemoteHost` / `-Port` / `-SshUser` / `-SshKey`）維持原樣（`-SshKey` 用 Windows 路徑 `C:\Users\User\.ssh\id_ed25519`，不要跟著轉成 unix 風格）。此問題已記錄為待辦，見 [[reference_asset_storage_path_synology-git-backend-script]] 關聯的 `02-project/cases/synology-git-tools-maintain` STATE.md 待辦清單。
