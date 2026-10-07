---
source: STATE.md
source_heading: "待辦 (sub-item: lines 72-73)"
original_date: n/a
status: todo
---

- [ ] `auto-sync-cache.json` 加進 `.gitignore`：synology-git-tools auto-sync 功能在 `03-skills/tools/synology-git-backend/` 下產生 `auto-sync-cache.json`（lastKnownHead 快取），目前未被 `.gitignore` 覆蓋，出現在 `git status` untracked 列表。  
  修法：在 `~/.claude/claude-skills/.gitignore` 加一行 `auto-sync-cache.json`，透過 synology-git-backend publish 推 remote。（發現於 2026-08-29 /close scan）

## 結案紀錄（2026-10-07，無需修改）

該需求針對舊 `claude-skills` repo；現行 `agent-space-rumi` 的 `.gitignore` 第 2 行已有 `skill/synology-git-backend/auto-sync-cache.json`（`git check-ignore -v` 命中），該檔未被追蹤（`git ls-files` 無此檔，`git status` 乾淨）。目標已達成，未改任何檔案。
