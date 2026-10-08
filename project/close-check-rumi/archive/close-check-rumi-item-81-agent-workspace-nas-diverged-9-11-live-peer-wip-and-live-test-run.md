# item 81：`/close-check-rumi` 步驟 2：agent-workspace NAS 本地 HEAD 與上游分歧（ahead 9 / behind 11），NAS 工作樹有進行中的測試輸出與其他 session 的未完成工作，本輪未同步 agent-workspace NAS 與 agent-knowledge NAS 工作樹

來源：`/close-check-rumi` 2026-10-07 17:00 前後，接在「`project-running-maintain` item 12（`project-run` §10 措辭修訂，已發布 agent-framework `4106c13`、agent-workspace canonical `389bf0d`）」收尾之後。同型延續 [[close-check-rumi-item-75-agent-workspace-nas-tree-fourth-concurrent-wip-and-head-diverged]]、[[close-check-rumi-item-77-close-check-commit-concurrent-wip-conflicts-with-item-75]]、[[close-check-rumi-item-78-agent-workspace-cross-repo-inbox-file-unclear-owner]]、[[close-check-rumi-item-79-agent-workspace-ahead-5-live-peer-wiki-read-side-commits-not-pushed]]。

## 現象

- `agent-workspace` NAS 工作樹 master（`c073100`）相對上游 `origin/master`（`389bf0d`）為 ahead 9 / behind 11，merge-base `5f8b633`。
  - NAS 獨有的 9 個 commit 作者皆為 `rumilu`，日期 2026-10-07，主旨為 `asset-maintenance: wiki-read-side ...`（Contract、Plan rev1-3）、`wiki read-side first half: Execute/QA records ... (first half landed unpublished ...)`、`wiki-save: backend v2.13.0 staged-deletion fix ...`、`framework-install clone agent-knowledge: ...`（Contract、Plan QA Gate rulings）。這些都是另一個仍在進行的 session（`wiki-read-side`／`framework-install clone agent-knowledge` 兩條工作）的產出，且訊息自述「first half landed unpublished」。
  - 上游獨有的 11 個 commit 是本機 `project-running-maintain` 一整輪的工作（`project-run` §10 持久化規則三輪修訂與其封存、STATE.md 同步，最後為 `389bf0d`），已經過 NAS 原生流程發布到上游，但 NAS 工作樹依「不更新 NAS 工作樹」的做法本來就沒有 pull 進去。
  - NAS 工作樹有 11 筆未提交：10 個 `synocam/synocam-web-ui-autotest/runtime/items/test_*.md` 修改（檔案 mtime 15:12，各 +7 行左右），加 1 筆未追蹤 `00-SNQ-wiki/inbox/session-20261001-close-check-rumi-6step-sync-verify.md`（同 item 78）。NAS 上目前有一個 docker 容器正在跑 `synocam-web-ui-autotest`（啟動於 16:32），執行資料仍在被寫入。
- `agent-knowledge` NAS 工作樹（HEAD 與上游一致 `1a6f6a7`）有 3 筆未提交：上述 inbox 檔案的刪除（同 item 78 仍未解），加 `automation-synoci/test-failure-attribution/SKILL.md`（+19）與 `USER-PROMPT.md`（+5）兩個已追蹤檔案的修改（mtime 15:42，約一小時前），這一組修改不在本 session 做過的事情之內，也看不出是哪個 session 的。
- 當下另有一個本機 Code session（標題「專案待辦清理與處理」）在執行中，最後活動時間與本輪同時。
- `agent-framework`、`agent-space-rumi`：本機、NAS、上游三層 HEAD 一致且全乾淨（`agent-space-rumi` 本機 clone 原落後 32 個 commit，已 `merge --ff-only` 收斂到 `09b0558`）。`agent-knowledge`：本機 clone 與 NAS HEAD、上游一致（`1a6f6a7`），本機乾淨，僅 NAS 工作樹有上述未提交異動。
- `/framework-verify`、`/space-verify`：同步層 `OK`，所有部署項目 `OK`（framework 27 項、space 7 項），不需 install。上一輪 item 80 的 DIRTY（`watermark.json` 未追蹤）本輪未再出現。

## 為什麼 agent 不能直接處理

- 把 NAS 獨有的 9 個 commit rebase 到上游再 push，會把另一個仍在 Plan／Execute 階段的 session 的半成品提前發布，也會改寫該 session 手上的 commit（對方之後 push 或 amend 會與上游歷史衝突）；工作樹同時有 10 個正被測試寫入的檔案，`pull --rebase` 在髒樹上也無法直接做，要 stash 就得動到別人的工作樹。
- 10 個 test_*.md 修改來自仍在執行的 docker 測試，現在 commit 只會留下半份記錄，且之後測試結束再寫入會與這次 commit 衝突（item 77、78 已是同型教訓）。
- `agent-knowledge` 的 `test-failure-attribution` 修改歸屬不明，inbox 檔案的跨 repo 搬移也停在半途（item 78），任一邊代為 commit 都可能弄錯 repo 或只留下半個搬移。
- command 步驟 2 的文字仍寫「NAS 端有未提交異動就直接 commit＋push」，沒有區分「擁有者 session 仍在進行中」，這個規則缺口已是第四輪遇到（75、77、79、81），也是 item 77、79 一再請求裁示的同一件事。

## 建議下一步

1. 等 `wiki-read-side` 與 `framework-install clone agent-knowledge` 那條 session 結束後，由它自己把 NAS 獨有的 9 個 commit 放在上游 `389bf0d` 之上（NAS 端 `git fetch origin` 後在乾淨樹上 rebase、再 push），之後 NAS 工作樹才會追上我們這邊 11 個 commit；若確定那條 session 已結束但沒收尾，再由使用者決定是否代推。
2. docker 測試結束後，10 個 test_*.md 的修改由跑測試的 session（或測試收尾腳本）一次提交。
3. `agent-knowledge` 的 `test-failure-attribution` 修改請使用者指認歸屬（是否與 15:42 前後的哪個 session 有關）；inbox 檔案依 item 78 處理。
4. 與 item 77、79 一併裁示是否在 `close-check-rumi` 步驟 2 加上「近 N 分鐘內有他人 commit／檔案修改、或有相關程序正在執行時，跳過並記錄」的明確規則（治理資產，走 `/asset-set` + `/execute-division`）。
