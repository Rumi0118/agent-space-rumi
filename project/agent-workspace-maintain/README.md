---
kind: project
---

# 目標

- 維護 `agent-framework`（骨架/治理工具 repo，remote `/home/jenkins/agent-framework`，非 `agent-workspace`——
  `snq/agent-workspace` 是另一個正在重新設計、目前不是運作基礎的 repo，見
  `project_snq_agent_workspace_single_master_branch` / `project_rumilu_claude_skills_rollback` 兩則記憶）
  本身的部署層正確性：`framework-install`/`framework-verify` 的 manifest（`install-items.json`）是否
  完整涵蓋 `skills/` 底下實際存在的所有 skill、`framework-lifecycle` 的 `sync-status.ps1` 等工具腳本
  本身有沒有 bug
- 追蹤「治理流程本身不可用」這類雞生蛋蛋生雞的卡點（例如某個 governed asset 的修法，依規要走
  `asset-set` + `execute-division`，但 `execute-division` 尚未部署到本機、或其 Loading 步驟依賴的
  機制本身也還沒建立）——本專案負責記錄卡點現況與裁示，不代替裁示動手繞過
- 本機（這台 `C--ClaudeCode` session 執行環境）目前是 `agent-framework` 的建構端，不是部署測試端，
  見 `project_framework_install_test_separate_machine` 記憶；本專案追蹤的是建構端發現的問題，
  真的執行 Install（junction 切換）留給使用者在另一台機器上驗證
