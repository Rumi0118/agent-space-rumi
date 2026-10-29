---
name: reference-asset-storage-path-claude-skills-repo
description: claude-skills 共用 git repo 的遠端存放位置（asset-storage-path Remote 型登記；backend=synology-git）
metadata: 
  node_type: memory
  type: reference
  originSessionId: 47806c7c-4b1b-4f96-b6d0-5d584c0f3413
  modified: 2026-09-21T00:00:00.000Z
---

## Slug

claude-skills-repo

## Backend

synology-git

## Backend Script

[[reference-asset-storage-path-synology-git-backend-script]]

## Connection Identity

RemoteHost: rumi725p.synology.me
Port: 23231
SshUser: root
SshKey: C:\Users\Synology\.ssh\id_ed25519
RemoteRoot: /home/jenkins/claude-skills

## Remote Path

.

## 說明

代表整個 claude-skills git repo（remote 工作樹在 Jenkins host 上 `/home/jenkins/claude-skills`）。`Remote Path = .` 表示 repo 根目錄；consumer 呼叫 `synology-git-backend.ps1` 時通常傳自己指定的 `-RemotePath <subpath>`（例 `02-skills/behaviors/<name>/SKILL.md`、`TODO.md`），不使用本 MEMORY 的 `Remote Path` 值。若 consumer 只要 repo-level 操作（`status` / `publish` 帶整批變更），可忽略 `-RemotePath`。

由計畫 06-plans/asset-storage-path-unified.md §6 Step 5 建立；identity 從舊 [[reference-claude-skills-host]] 遷入（舊檔由計畫 §6 Step 9 刪除）。

Status 驗證通過（2026-07-31）：`synology-git-backend.ps1 -Action status` exit 0，git status 乾淨，unpushed 為空。

**2026-09-17 上游遷移註記**：Jenkins 主機上 `/home/jenkins/claude-skills` 這份工作副本自己的 git origin，已從 `git@git.synology.inc:rumilu/claude-skills.git` 改為 `git@git.synology.inc:snq/agent-workspace.git` 的 `Rumi` branch（一次性、單向完整遷移，`rumilu/claude-skills` 之後不再更新）。這只動「hop 2」（Jenkins 主機工作副本自己的 origin），**各機器連線用的 hop 1（`RemoteHost`/`Port`/`SshUser`/`SshKey`/`RemoteRoot`，即上方 Connection Identity）完全不變**，`synology-git-backend.ps1` 呼叫端零改動。權威記錄：`02-project/repeatable/asset-maintain/synology-agent-workspace-maintain/STATE.md`「2026-09-17 上游遷移」段（commit `33b7bee`/`1f443f7`/`b68c368`）。

**2026-09-21 回滾註記（覆蓋上一則的「之後不再更新」）**：因 `snq/agent-workspace` 整體架構要重新設計，使用者要求把 hop-2 運作基礎先退回 `rumilu/claude-skills.git`，之後架構訂案再重新搬過去。已在 Jenkins 主機執行：`git remote set-url origin git@git.synology.inc:rumilu/claude-skills.git`、`branch.master.merge` 改回 `refs/heads/master`、`unset remote.origin.push`（移除 `master:Rumi` 的推送重新命名）。因舊 repo 的 `master`（凍結在 `6fc8907`）是目前內容的直系祖先，`git push origin master` 為乾淨 fast-forward（`6fc8907..38826699`），未使用 force、無歷史重寫。本地 `Rumi`/`baseline`/`master-population-source` 分支原樣保留未動，供之後重新搬遷用。Hop 1 同樣零改動。claude-skills repo 內記錄「上游是 snq/agent-workspace」的治理文件（`01-intro/01-git-setup/README.md` 等 4 份）**尚未同步更新**——這些是 governed asset，需另外走 `/asset-set` + `/execute-division`，待架構重新定案後再處理，目前處於「hop-2 實際指向與 repo 內文件記載不一致」的已知過渡狀態。
