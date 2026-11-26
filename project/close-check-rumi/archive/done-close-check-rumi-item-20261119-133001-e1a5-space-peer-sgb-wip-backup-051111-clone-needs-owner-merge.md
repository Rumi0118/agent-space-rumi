# 2026-11-19 /git-fix：agent-space-rumi 本機 clone 內其他 session 未發布的 sgb 修改，已備份到 backup/pre-sync-20261119-051111-clone，待擁有者合併

## 現象

2026-11-19 10202-DT-007 /close-check-rumi 步驟 3（/git-fix Part A step 4）處理 agent-space-rumi 本機 clone 時，clone 裡有其他 session 尚未發布的修改。為了讓三層對齊，依 git-fix 規則先備份再對齊：

- 備份分支：`backup/pre-sync-20261119-051111-clone`（tip caedd54），已同步到 NAS 與上游（`git-sync-branches` 狀態 SYNCED）。
- 內容（相對於當時 master）：
  - `skill/synology-git-backend/upstream-baseline.ps1`
  - `skill/synology-git-backend/tests/self/upstream-baseline-behavior.ps1`
  - `skill/synology-git-backend/synology-git-backend.ps1`
  - `skill/synology-git-backend/SKILL.md`
  - `skill/synology-git-backend/tests/git-queue-sheet.tests.ps1`
  - 未追蹤檔 `project/synology-agent-script-maintain/items/_audit.log`
- 原檔另有一份複本：`C:\ClaudeCode\tmp\.trash\20261119\agent-space-rumi-20261119-051111`。
- 對齊後 clone master = origin/master = a231551，工作樹乾淨。
- 歸屬專案：synology-agent-script-maintain（sgb），依檔案路徑判斷；找不到明確的作者 session，這是依路徑推論。

```reverify
check: git -C C:/Users/Synology/.claude/agent-space-rumi branch --list backup/pre-sync-20261119-051111-clone
still-true-if: contains backup/pre-sync-20261119-051111-clone
```

## 為什麼 agent 不能直接處理

這些是其他 session 對 governed 資產（SKILL.md、sgb 腳本）的修改，內容是否完成、是否與已發布的 v2.33.0 衝突，只有作者 session 知道。治理資產只能走 /asset-set + /execute-division，收尾中不能直接把備份分支併進 master；其中 `synology-git-backend.ps1` 與 v2.33.0 發布版有高機率同行衝突，亂合會蓋掉較新的內容。

## 建議下一步

1. 在 synology-agent-script-maintain 的作者 session（或使用者指定的 session）執行 `git diff origin/master backup/pre-sync-20261119-051111-clone -w --ignore-cr-at-eol`，逐檔判斷哪些要保留。
2. 要保留的部分，在新分支上 cherry-pick `caedd54` 後解衝突，走 /execute-division 發布；不要保留的，用 `git-delete-branches -Bundle -Branches backup/pre-sync-20261119-051111-clone` 關閉並記 bundle 路徑。
3. `_audit.log` 若是稽核輸出，確認後加進 `.gitignore` 或移走，不要誤入版控。
