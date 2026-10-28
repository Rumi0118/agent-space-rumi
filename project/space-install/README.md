---
kind: project
---

# space-install

## 目標

- 維護 `agent-space-rumi` 自身的 install 部署層（`install/script/bootstrap-install.ps1`、
  `install/script/sync-status.ps1`、`install/manifest/install-items.json`）正確性:manifest
  是否完整涵蓋 `skill/`、`commands/` 底下實際存在的所有項目、bootstrap/sync 腳本本身有沒有 bug
- 追蹤 `/space-install`、`/space-verify` 兩個 command（`install/space-install.md`、
  `install/space-verify.md`）的行為與文件是否與腳本實際邏輯一致
- 記錄 clone/remote drift（`sync=DIRTY`/`UNREACHABLE`）等安裝疑難雜症的現況與裁示，不代替裁示
  動手繞過

## 範圍

- `install/script/*.ps1`、`install/manifest/install-items.json`、`install/space-install.md`、
  `install/space-verify.md` 的正確性與一致性
- 部署到本機 `~/.claude/skills/`、`~/.claude/commands/` 後的實際落地結果（junction 是否對應
  manifest 項目）
- 不含 `agent-framework` 的 `framework-install`/`framework-verify`（那組由
  `agent-workspace-maintain` 專案負責，見該專案 `README.md`）
- `commands/auto-project-run.md`（`/auto-project-run` 指令檔）及其機械步驟腳本 `skill/auto-project-run/`（2026-10-28 使用者裁示納入）
