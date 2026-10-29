---
name: reference-todo-sync-target
description: todo-management SKILL 的 TODO.md 同步目標定義（遠端 git，Synology NAS via SSH）
metadata: 
  node_type: memory
  type: reference
  originSessionId: 3393deee-3298-4c1b-bda6-c13b0c4a5d04
  modified: 2026-08-03T13:19:36.420Z
---

## Type

remote-git

## 內容

### remote-git
- 連線資訊：無獨立 SKILL（`synology-git-connection` 尚未安裝於此環境），直接記錄於此：
  - Host：rumi725p.synology.me
  - Port：23231
  - SSH 帳號：root
  - SSH 金鑰：~/.ssh/id_ed25519（已設定免密碼金鑰登入）
  - 遠端 repo 根目錄：/home/jenkins/claude-skills
- 遠端絕對路徑：/home/jenkins/claude-skills/TODO.md（相對路徑 `TODO.md`，假設放在 repo 根目錄——尚未向使用者逐一確認，若實際路徑不同請更新此檔）
