---
name: feedback-todo-add-still-needs-commit-push-authorization
description: agent-workspace 與 agent-space-rumi 的 commit/push 常態授權：流程要求時自動走 synology-git-backend 完成，不要再問；其他 repo 仍需明確授權
metadata:
  node_type: memory
  type: feedback
  originSessionId: e0cba1f3-7e5b-4305-adf6-1f4a3c08fad3
  modified: 2026-10-14T02:25:15.594Z
---

**現行規則（2026-10-14 使用者逐字）**：「只限 agent-workspace 和 agent-space-rumi／有要求 commit push 可以自動允許走 synology-git-backend 完成／不要再問我」。

**How to apply**：
- 對 `agent-workspace`、`agent-space-rumi`：只要流程要求 commit/push（例如 project-run 階段 commit、待辦登記、item 記錄），直接走 synology-git-backend 完成，不先問、不事後補問。
- 其他 repo（尤其 agent-framework）不適用，沒有使用者明確授權仍不得 commit/push，見 [[feedback-no-git-commit-push-without-authorization]]。
- 仍遵守既有的安全做法：限定 `-Paths`／pathspec，不夾帶別人的變更（[[feedback-git-publish-requires-paths-scope]]、[[feedback-dont-force-push-others-dirty-tree]]）。

**歷史**：2026-09-29 曾記為「加待辦不代表隱含 commit/push 授權，要先問」（當時使用者只說「這次可以」）。2026-10-14 我在 agent-workspace 用原生 git push 推上游後主動揭露，使用者藉此把這兩個 repo 改為常態授權，舊規則已被取代。

**Related**：[[reference-asset-maintain-todo-location]]
