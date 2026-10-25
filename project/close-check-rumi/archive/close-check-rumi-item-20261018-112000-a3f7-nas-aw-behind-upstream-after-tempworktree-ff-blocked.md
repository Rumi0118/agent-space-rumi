# agent-workspace NAS 工作目錄在 TempWorktree 推送後落後上游 2 個 commit，ssh 快轉被分類器擋下

## 現象

- 2026-10-18 `/close-check-rumi` 步驟 2：本 session 用 `synology-git-backend -Action sync-upload-ahead -TempWorktree` 對 agent-workspace 發布兩次（item 封存紀錄、autocrlf item 補記、wiki-save inbox 筆記）。TempWorktree 模式只推 `HEAD:master` 到上游，不動 NAS 主工作目錄的 master。
- 結果：`nas-rev-sync -RemoteRoot /home/jenkins/agent-workspace -BranchName master` 回報 `head_sha 6d6854d`、`ahead 0`、`behind 2`，`dirty: true`（dirty 檔全屬他人 synocam WIP，見 [[merged-close-check-rumi-item-20261018-112100-b7c2-sync-round-20261018-local-af-dirty-aw-diverged-synocam-wip]]）。
- 嘗試以原生 ssh 在 NAS 上執行 `git merge --ff-only origin/master` 收斂，被自動模式權限分類器以 Modify Shared Resources 拒絕；`synology-git-backend` 23 個 action 中沒有「只快轉 NAS 主工作目錄」的 action（`publish` 的 pull 會 `--autostash`，會動到他人 WIP，不適用）。
- 同一時段 agent-space-rumi 原本也落後 1，後來已被其他流程追上（2026-10-18 11:20 重查為 `bd1b6d1`、behind 0），本 item 只針對 agent-workspace。
- 重驗方式：`powershell -NoProfile -File "<home>\.claude\skills\synology-git-backend\synology-git-backend.ps1" -Action nas-rev-sync -RemoteRoot /home/jenkins/agent-workspace -BranchName master`，`behind` 為 0 即現象不成立。

## 為什麼 agent 不能直接處理

- 快轉 NAS 共用工作目錄屬於修改共用資源，分類器已明確拒絕；依記憶規則不可改走其他通道繞過。
- 工作目錄有他人 synocam 未提交 WIP，任何帶 autostash／stash 的方式都會碰到他人檔案，違反「他人併發未提交內容一律不碰」。
- 缺口在 backend：`sync-upload-ahead -TempWorktree` 本身的 SKILL 已註明「NAS local branch lags origin afterwards」，但沒有配套的收斂 action。

## 建議下一步

1. 在 `synology-git-backend` 新增唯一用途的 action（例如 `nas-ff-only`）：只在 NAS 主工作目錄執行 `git fetch origin && git merge --ff-only origin/<branch>`，dirty 檔與上游變更檔無交集才執行，有交集或非快轉就拒絕；這樣同一步驟就能有授權的快轉入口。可順便讓 `sync-upload-ahead -TempWorktree` 結束後自動嘗試此快轉。
2. 該 action 出現前，由使用者手動在 NAS 上 `git -C /home/jenkins/agent-workspace merge --ff-only origin/master`（synocam WIP 檔與那 2 個 commit 的變更路徑無交集，快轉不會動到它們）。
3. 對應 backend 改進可同步登記到 `[[todo-sync-upload-ahead-long-deletepaths-and-failed-run-basehash-20261018]]` 所在的 synology-agent-script-maintain 專案。
