---
name: feedback-changelog-declared-vs-actual-drift
description: "CHANGELOG.md 宣告 Removed / Moved 要當下實際執行；只寫沒動手會造成本機/遠端 drift、下次 promote 再帶回；session 收尾要交叉核對"
metadata:
  type: feedback
---

CHANGELOG.md 宣告 Removed / Moved 的檔案要有流程保證實際執行——只寫在 CHANGELOG 但沒實際 rm，本機會累積 drift（本機有、遠端 git 沒有），下次 promote 又被 tar/robocopy 帶回。

**Why:** asset-governance v2.0.1 CHANGELOG 明列 Removed（script/CHANGELOG.md、hooks-stop.ps1、hooks-userprompt.ps1）+ Moved（root user-raw.md → create-flow/），但本機這些檔案一直沒實際刪除。直到本 session v2.1.0 promote 才發現本機/git 端不一致：git 端該刪的已刪、本機還在。原因是 v2.0.1 promote 那次 agent 沒真的動手執行 CHANGELOG 宣告的刪除。

**How to apply:**
1. 寫 CHANGELOG 的 Removed / Moved 段時，**當下就要手動 rm / mv**，不留給「promote 時再處理」
2. 或設計 workflow 讓 Step 12 write-to-staging 從 staging 排除該刪的檔（staging = new canonical、Step 15 swap 之後本機自然沒有）
3. Session 收尾檢查若看到 CHANGELOG 有 Removed/Moved 段，交叉核對本機/git 狀態是否一致
4. asset-governance 這條可考慮升級為 Step 10 draft 檢查（若 CHANGELOG 提到 Removed 就要求 Step 12 staging 明確排除）

收集脈絡見 07-plans/workflow-observations-collector.md（觀察 C）。
