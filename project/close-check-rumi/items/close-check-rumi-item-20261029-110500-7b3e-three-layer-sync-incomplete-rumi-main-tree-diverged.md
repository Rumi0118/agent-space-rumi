# 2026-10-29 步驟 2：agent-space-rumi 的 NAS 主樹與上游分岔、agent-framework／agent-workspace 的 NAS 端有他人未提交異動，三層無法完全同步

## 現象
- `agent-space-rumi`：NAS 主樹 HEAD `0e2bfdd`，對上游 `268624000070ae6e21c57d0ead32108ba6c9ec65` 是 ahead 3 / behind 10。主樹那 3 個 commit（`75825fc`、`3c55a02`、`0e2bfdd`）是另一個 agent 在 `project-run` 項目（memory-consolidate）上直接在主樹 commit，被上游 secret 掃描擋下後改寫歷史（上游以 `113718a`、`f986954` 取代）造成。`merge-ff` 只收快轉，backend 沒有對齊分岔主樹的現成動作。
- 本機 `agent-space-rumi` clone：HEAD 領先 origin（NAS 主樹）6 個 commit，內容已用 backend `sync-upload-ahead -TempWorktree` 以另一組 sha 發布到上游（`8ab9d82`、`3da9592`、`2686240`）；本機 clone 沒有直連上游的權限，無法直接 fetch 上游。依步驟 2 的「本地獨有 commit 對齊 NAS」會把本機退回分岔的主樹，等於重現 2026-10-28 的退回問題，所以這次沒有對齊、沒有建 backup 分支。
- `agent-framework`：NAS 端有他人未提交的 tracked 檔異動（`commands/framework-install.md`、`skills/framework-lifecycle/SKILL.md`、`skills/framework-lifecycle/tests/self/…` 等，完整清單以 `nas-rev-sync` 的 `dirty_files` 為準），歸屬不明、無法確認作者 session 已結束，依「他人併發未提交內容一律不碰」跳過；本機 clone 已 `pull --ff-only` 並與 NAS 一致。
- `agent-workspace`：NAS 端有 `synocam/synocam-web-ui-autotest/runtime/round-*/ci.pid` 等未追蹤檔，與既有 item `a8c2`（aw 7 ci.pid）同一現象，沒有本機 clone，NAS↔上游兩層 HEAD 一致（`435efe5`）。
- `agent-knowledge`：NAS、本機、上游三層一致（`39bb2f5`），乾淨。

```reverify
manual: 需要查 NAS 主樹與上游的實際狀態（backend nas-rev-sync -RemoteRoot /home/jenkins/agent-space-rumi 看 ahead/behind），無機械檢查
```

## 為什麼 agent 不能直接處理
- 分岔的 NAS 主樹上有另一個 agent 的 commit，SPEC §2.4 不重設或丟棄他人變更；對齊需要的「先證明內容已被上游取代才能對齊」動作目前不存在。
- framework／workspace 的未提交異動歸屬不明，判不準視為可能還在寫。

## 建議下一步
1. 處理分岔主樹：[[todo-sgb-no-action-to-realign-diverged-main-tree-20261029]]（高優先權，synology-agent-script-maintain 專案；處理前先過 simply-check）。
2. wrapper 不再依賴主樹健康：[[todo-sgb-wrapper-trusts-origin-as-upstream-20261029]]；發布前 secret 檢查：[[todo-sgb-prepublish-secret-scan-in-flow-20261029]]。
3. 上述處理完後，本機 `agent-space-rumi` 在 NAS 主樹對齊上游時再對齊，並刪除多餘的 `backup/pre-rebase-*`、`backup/pre-sync-*` 分支。
4. framework 的 NAS 端未提交異動：由持有該異動的 session／人確認後 commit 或丟棄；下次 `/close-check-rumi` 再判斷。
