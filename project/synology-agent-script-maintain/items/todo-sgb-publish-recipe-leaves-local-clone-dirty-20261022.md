---
status: todo
original_date: 2026-10-22
source: /auto-project-run 2026-10-22 第 10 輪（盤點時看到 close-check-rumi 9a2d 把本 session 的殘留判為本機 clone DIRTY）
---

# 「read 到本機 clone 實際路徑 → 編輯 → sync-upload-ahead」發布後，本機 clone 留下已發布檔的未提交副本，同儕收尾判 DIRTY、`/space-install` 拒絕

## 觀察到的現象

- 2026-10-22 `/close-check-rumi`（`e5bdff4` 新增的 `close-check-rumi-item-20261022-143800-9a2d-…`）：本機 `~/.claude/agent-space-rumi` clone 落後 29 commit、`sync-status.ps1` 回 `DIRTY`，`/space-install` 依規則拒絕。6 筆中有 4 筆是 `/auto-project-run` 第 7–9 輪留下的：`project/synology-agent-script-maintain/STATE.md`（M）、`items/todo-sgb-verify-published-shquote-closure-20261021.md`（M）、未追蹤 `items/todo-sgb-fetch-upstream-ref-requires-identity-config-20261022.md`、未追蹤 `items/todo-state-pending-rows-outside-pending-table-20261022.md`。
- 4 筆內容都已發布：三個 item 檔的 blob 分別等於 `ee0446b`、`7f5b58f`、`696c20e` 的版本；`STATE.md` 是 `e3ff27c` 版本加上第 8 輪新增的一列（`696c20e` 已發布）。第 10 輪先備份再 `git checkout --`／刪除，本機 clone 只剩他人的 3 筆。
- 同類「本機 clone dirty 擋住同步」已在 close-check-rumi 反覆記錄（9a2d 列出的 e4a7、8c3d）；收尾端看不出歸屬，只能列為「需使用者確認」，殘留一直不會消失。早上的 d3f7 也把同一批發布中的檔案當成他人 WIP。

## 機制缺口

- 發布流程把 `-Action read -LocalFile` 指到本機 clone 的實際路徑（為了在該處記 baseline），編輯後用 `sync-upload-ahead` 從 NAS 端 commit。本機 clone 不會前進到發布的 commit，所以每次發布都在本機 clone 留下未提交的已發布檔。
- 本機 clone 只能 `merge --ff-only` 追平，而工作檔是 dirty，所以追不平。殘留不會自己消失，只會一輪一輪累積。
- 沒有任何一步檢查「發布後，本機 clone 的工作檔是否乾淨」。SKILL.md 的 Upstream baseline rule 說明本機 clone 會落後，但沒有規定編輯檔放在哪裡。

## 讓問題不再出現的方向（待 Plan 決定）

- 發布用的 `-LocalFile` 與 FileMap 的 `local` 一律放在本機 clone 以外的暫存目錄（本輪已這樣做，FileMap 的 local 路徑本來就不必在 clone 內），並把這條寫進 synology-git-backend SKILL.md 的發布步驟。
- 或者：`sync-upload-ahead` 成功後，對 FileMap 中落在本機 clone 內的檔，比對 blob 與發布 commit；相同就還原（tracked 用 checkout，untracked 刪除），不同就印出路徑、不動。
- 驗收：照新步驟發布一次後，本機 clone 的 `git status --short` 沒有新增項目。
- 相關：[[todo-fresh-project-copy-fetch-and-baseline-reread-20261022]]（重讀 baseline 的固定動作）、[[todo-sgb-wrapper-base-from-lagging-origin-20261022]]（本機 clone 落後）。
