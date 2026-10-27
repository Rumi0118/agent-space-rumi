# 2026-10-03 新增待辦：`agent-framework` 本機 clone push 到 NAS 的側分支＋SSH merge workaround 應固化成腳本

**狀態**：待辦（僅記錄，未實作）
**發現場景**：`/project-run`（`todo-target-md-optional-variant` 待辦）Execute 階段 push 到 `agent-framework` remote

## 現象

`agent-framework` 在 NAS 端是一個非 bare、checked-out-branch 的 working tree repo，本機可寫 clone 無法
直接 `git push` 到它（會被 Git 拒絕，因為目標分支正被 checkout）。既有 workaround 是：本機建立一個側
分支（例如 `_sync-<sha>`）push 上去，再 ssh 進 NAS 主機對該側分支做 `git merge`。本次實測發現這個
workaround 有一個先前未記錄的細節：**NAS 主機端 merge 時必須使用側分支的裸名稱（如 `_sync-<sha>`），
不可加 `origin/` 前綴**——因為 NAS 主機自己的 `origin` 指向另一個完全不同的上游
（`git@git.synology.inc:snq/agent-framework.git`），側分支 push 上去後在 NAS 本機落地為單純的本地分支，
並不在 `origin/` 這個 remote-tracking 命名空間底下；若誤用 `origin/_sync-<sha>` 會因為該 ref 不存在而
merge 失敗。

## 為什麼是「不需要 LLM 介入的固定動作」

這整套「本機建側分支 push → ssh 進 NAS 用裸分支名 merge → NAS 端 push 到真正上游 → 本機清掉側分支」
流程，一旦 NAS 這邊的拓樸（`origin` 指向外部上游、working tree 本身不可直接接收 push）固定不變，就是
純機械步驟，不需要每次重新判斷要不要加 `origin/` 前綴——這本身就是會反覆踩雷的固定知識，適合包成一個
一鍵腳本（或 `synology-git-backend.ps1` 新增一個 action），而不是每次由 agent 臨場重新推導。

## 建議下一步

- 在 `synology-git-backend.ps1`（或本機 `agent-framework` 專用的小工具）新增一個封裝動作，固定執行：
  本機建立帶時間戳記/sha 的側分支 → push 側分支到 NAS → ssh 到 NAS 用側分支裸名稱 `git merge` 到目標
  分支 → NAS 端 `pull --rebase`＋`push` 到真正上游 → 回報結果 → 本機清掉側分支（push 失敗或 merge 衝突
  則停下回報，不自動決定合併策略）。
- 與既有 [[todo-command-template-read-edit-write-publish-flow-20260923]]（read→edit→write→publish 範本）
  是不同拓樸的兩個 repo 類型（該項是純 wrapper 管理、無本機 clone 的 repo；本項是 `agent-framework` 這種
  本機有可寫 clone、但 NAS 端非 bare 的 repo），兩者可以共用同一份「记录常見 repo 拓樸 workaround」文件，
  但不是同一個腳本能力，不應合併成同一個待辦。
- 這屬於資產維護（`synology-git-backend` 或 `agent-framework` 操作慣例腳本本身），依現行治理規範應走
  `/asset-set` → `execute-division`／`execute-item`，本項僅記錄觀察，不代為執行修改。

## 2026-10-27 合併

2026-10-27 `/auto-project-run` 第 13 輪：本項與 [todo-agent-framework-sidebranch-push-ff-merge-20261011](../items/todo-agent-framework-sidebranch-push-ff-merge-20261011.md) 是同一個機制，合併過去，後續在該 item 追蹤。
