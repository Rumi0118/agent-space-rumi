# synology-git-backend 補一個 NAS 側分支 ff-merge action（固定動作，不需 LLM 介入）

- **現象**：2026-10-15 scope-creep 落地時，agent-framework 的變更先推到 NAS 側分支 `contract-scope-creep`，再到 NAS 非 bare working tree 上執行 `git merge --ff-only contract-scope-creep`（分支名用裸名稱）。這一步是固定動作，backend 卻沒有 merge action，這次經使用者單次同意後，才改用原生 ssh 完成。
  - 重驗方式：`grep -n "ValidateSet" synology-git-backend.ps1` 檢查 actions 裡有沒有 merge。
- **為什麼要記錄**：這屬於 close-check-rumi 收尾要求 1 所說的「Intent 2 中不需要 LLM 介入的固定動作」。沒有這個 action，每次都要停下來請使用者同意原生 ssh。
- **建議下一步**：新增 `merge-ff -Branch <裸名稱>` action，在 NAS 端依序執行以下檢查與合併，並取得遠端鎖：
  1. 確認目前在 master、工作區乾淨，且 `merge-base --is-ancestor` 成立。
  2. 執行 `git merge --ff-only`。
  3. 回報新的 HEAD。

  相關：project-running-maintain 的 `items/todo-synology-git-backend-no-merge-action.md`。動手實作需使用者另外裁示。
