# 2026-11-09 步驟 3：git-fix 留下的備份分支與 claude-allow-click 後續事項

## 現象

1. agent-framework 本機 clone 原有 2 個他人 commit（89cdd805、16cec1d：project-run SKILL 去除 `archive_item.py --rename`），作者 session 不明，已備份為 `backup/pre-sync-20261109-111500`（三層 SYNCED）並對齊 master。該分支吸收率 26%。agent-space-rumi 同理，他人 commit 4af33da（auto-project-run 刪 `--rename` 提及，0/3 行吸收）備份為 `backup/pre-sync-20261109-112000`（含本 session 已另行重放發布的快照 commit）。
2. agent-framework 另有既有備份／wip 分支吸收率未達 100%：`backup/pre-sync-20261105-164024`（94%）、`pr-range-evidence`（93%）、`wip/local-queue-max-minutes-20261102`（87%），以及 20261102～20261103 四個 backup 分支，本輪未逐一判斷內容是否完成。
3. agent-workspace 本輪把他人未提交內容（project-running-maintain 的 item.md 修改、_audit.log、prl-failure.txt）以 `backup/pre-sync-20261109-031326-clone` 備份並對齊後，因 branch-absorb 顯示 0/0 行而刪除該分支；原檔另存於 `C:\ClaudeCode\tmp\.trash\20261109\agent-workspace-20261109-031326`。
4. claude-allow-click：`assets/allow_once_v5.png` 為損毀檔（cv2.imread 回傳 None，未修）；Always allow 在 v7 之外的外觀變體未驗證。v1.11.0 已發布（agent-knowledge 7e706a87）；但該 commit 是本 session 用 `git-sync-upload-ahead` 上傳的，二進位檔（PNG、exe）在上游被轉碼損壞，詳見 `items/close-check-rumi-item-20261109-113030-f458-claude-allow-click-binary-*.md`（f458 那筆）。本機當時的 dist exe 與 Desktop 副本（74143199 bytes、MZ 開頭）仍正確；另一個 session 正在 agent-knowledge 工作樹修復，本 session 未再碰。

```reverify
check: git -C C:/Users/User/.claude/agent-framework branch --list backup/pre-sync-20261109-111500
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

他人 commit 是否為完成的內容、是否應併入 master，需要原作者 session 或使用者判斷；吸收率未達 100% 的分支可能含尚未落地的工作，自動合併可能還原較新內容。損毀的 v5 圖與未見過的 Always allow 外觀需要實機畫面才能重製。

## 建議下一步

1. 對 `backup/pre-sync-20261109-111500`、`backup/pre-sync-20261109-112000` 用 `git merge-tree --write-tree master <branch>` 試合；乾淨且內容完成就發布並用 `git-delete-branches` 收掉，衝突則用 `-Bundle` 收掉。
2. 對第 2 點各分支重跑 `branch-absorb.py`，依 git-fix Part A 步驟 9 逐一收尾。
3. 第 3 點若 project-running-maintain 的 session 回報缺檔，從上述 .trash 目錄還原。
4. 下次 Allow 按鈕沒被點時，從實機截圖補新模板（只新增不覆蓋）；修復或移除損毀的 `allow_once_v5.png` 並更新 `build.ps1`／`main.py`。
