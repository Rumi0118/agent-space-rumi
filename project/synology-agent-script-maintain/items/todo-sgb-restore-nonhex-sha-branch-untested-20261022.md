---
status: todo
original_date: 2026-10-22
source: project-run todo-sgb-publish-recipe-leaves-local-clone-dirty-20261022 的 /gate-qa 第 1 輪 note
---

# Restore-PublishedLocalCopies 在 sync-upload-ahead 遇到非 40 位 hex sha 時略過還原的分支沒有測試

## 觀察到的現象

- synology-git-backend.ps1 約第 2083 行：發布 sha 不是 40 位 hex 時略過還原並印 NOTE。行為安全，但 tests/self/publish-restore-local-copy.ps1 沒有涵蓋這個分支。

## 讓問題不再出現的方向（待 Plan 決定）

- 在 T 補一個案例，證明非 hex sha 時不呼叫還原、印出 NOTE。
