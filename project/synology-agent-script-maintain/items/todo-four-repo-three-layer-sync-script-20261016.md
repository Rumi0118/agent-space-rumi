# 待辦：四個 repo 三層同步檢查＋本機 ff 收斂包成固定腳本

**現象**：每次 /close-check-rumi 步驟 2 都重複手寫「ssh NAS 逐 repo 查 status／fetch／ahead-behind，再對本機 clone fetch＋merge --ff-only」，本輪也是；不需 LLM 判斷。
重驗方式：`ls ~/.claude/scripts/synology-git-backend/` 是否已有四 repo 同步檢查 action。

**為什麼 agent 不能直接處理**：新增腳本屬 governed asset 變更，需 /asset-set 流程與使用者裁示；本項只記錄固定動作存在。

**建議下一步**：在 synology-agent-script 新增 action，輸入 repo 清單，輸出每層 HEAD、ahead/behind、NAS 髒檔清單，本機純落後時自動 ff-only；push 仍由人判斷。

**後續（2026-10-21，project-run-local v0.3.0 收尾）**：本輪步驟 2 又手寫了一次：NAS 兩個 repo 落後上游 2／7 個 commit，要先比對「`git diff --name-only HEAD origin/master`」與「`git status --short`」有無重疊，無重疊才 `merge --ff-only`（有他人 WIP 的工作區不能用 pull --rebase）；寫 STATE.md 時還要避開他人未提交的版本（以上游 HEAD 版本加自己的列產生 commit，再把同樣的列補進工作區）。這兩段判斷都是固定動作，建議併入本項腳本的輸出與動作。

## 2026-10-27 合併進來的 item

2026-10-27 `/auto-project-run` 第 13 輪把同一機制的下列 item 併入本項，已以 merged- 封存：

- [merged-close-check-rumi-item-20261027-095100-46d2-sgb-sync-matrix-four-repo-check-by-hand](../archive/merged-close-check-rumi-item-20261027-095100-46d2-sgb-sync-matrix-four-repo-check-by-hand.md)

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-four-repo-three-layer-sync-script-20261016.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-four-repo-three-layer-sync-script | `delegate/ts-cls-sasm-four-repo-three-layer-sync-script/out/classify.tsv` | 待回收 |
