---
name: project_framework_install_test_separate_machine
description: agent-framework 的 Install/Verify 實機部署測試不要在本機做，本機正在用於框架本身建構
metadata: 
  node_type: memory
  type: project
  originSessionId: 3caf9b9c-286d-4759-8ab1-4607c4fdaf0d
  modified: 2026-11-06T02:42:07.095Z
---

本機（這台 Claude Code 執行環境）目前正被用來建構 `agent-framework` 這個骨架本身（開發/程式碼落地端），不是拿來當實際部署目標。使用者明確指出：如果我依對話 context 的理解直接在本機蓋上真的部署（例如把 `~/.claude/skills/asset-set/`、`~/.claude/skills/framework-lifecycle/` 等正式路徑真的切換成指向 agent-framework clone 的 junction），一定會把「框架建構端」跟「框架部署端」兩個角色搞混。

**Why**：本機同時扮演兩種角色會造成狀態混淆——正在開發的 clone 內容跟正式部署目標路徑如果疊在同一台機器上，junction 建立/切換動作很容易誤判哪邊是 source、哪邊是 target。

**How to apply**：往後推進到 `/framework-install` 真的執行 Install（本機正式路徑切換成 junction）這類部署測試時，一律不要在本機直接做；使用者會用另一台電腦做這個部署測試。本機只負責框架本身的建構與內容落地（推 commit 進 `agent-framework` repo），部署驗證留給使用者在另一台機器上進行。相關背景見 [[project_snq_agent_workspace_single_master_branch]]。

**2026-11-06 更新**：token-saving `/auto-project-run` review-7 問「核對部署版本要先跑 /framework-install，是否仍要在另一台做」，使用者答「本機可以跑」。之後本機可以跑 `/framework-install`（含同步部署）來核對版本，不必再為此另外詢問。
