# 2026-11-19 /git-fix：agent-framework 的 backup/pre-sync-20261119-050926 只含 __pycache__ 的 .pyc，且 NAS 端執行 Python 腳本會再產生

## 現象

2026-11-19 /git-fix Part A step 2 處理 agent-framework NAS 工作樹時，工作樹有未提交檔案，備份後對齊：

- 備份分支：`backup/pre-sync-20261119-050926`（tip 7d4c00e），三層都有，內容只有 `skills/project-run/script/__pycache__/archive_item.cpython-311.pyc`，是執行期產物。
- 另有 tar 複本：NAS `/tmp/git-fix-20261119/agent-framework-20261119-050926.tar`。
- 成因：在 NAS 上執行 `skills/project-run/script/` 的 Python 腳本會在原地產生 `__pycache__`，而 agent-framework 沒有忽略它，之後每次 /git-fix 都會再看到 DIRTY。
- agent-framework 目前分支數：master 加這 1 條備份分支。

```reverify
check: git -C C:/Users/Synology/.claude/agent-framework branch --list backup/pre-sync-20261119-050926
still-true-if: contains backup/pre-sync-20261119-050926
```

## 為什麼 agent 不能直接處理

`.gitignore` 屬 agent-framework 的版控內容，修改要走該 repo 的發布流程；而備份分支內只有 .pyc，沒有價值，但 git-fix 規定不在收尾中憑自己判斷刪他人內容，除非證明已吸收（branch-absorb 對這種分支回報 0/0）。

## 建議下一步

1. 在 agent-framework 加 `.gitignore` 條目 `__pycache__/` 與 `*.pyc`，經 /asset-set + /execute-division 發布。
2. 之後用 `git-delete-branches -Bundle -Branches backup/pre-sync-20261119-050926` 關閉這條分支（內容只有 .pyc，bundle 僅為留證）。
3. 確認 `deploy-item.ps1` 與 `clean-runtime.ps1` 不會因 `.gitignore` 變動而誤判項目。
