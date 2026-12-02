# synology-git-backend：遠端鎖持有者 PID 被回收仍要等滿 600s；批次上傳要手動帶 -BaseCommit

來源：/close-check-rumi 收尾（2026-12-02，機器 10206-DT-016）

## 現象

1. 持鎖的備份動作被中斷後，遠端鎖仍記錄舊持有者 `10206-DT-016:7280:...`；該 PID 在本機已被別的程式（SearchFilterHost.exe）回收，但後端仍照 600 秒 heartbeat 規則等待，期間 `git-snapshot-backup -Align` 連續失敗 3 次並各留下一條 `backup/pre-sync-*-clone` 分支（共 4 條，內容皆為已發布的快照，事後以 `branch-absorb.py` 100% 判定後刪除）。
2. 同一輪批次上傳多個檔案到 agent-knowledge 時，每次都要手動先查遠端 HEAD、再逐檔帶 `-BaseCommit`，否則 `UPLOAD_BASE_STALE`；批次動作沒有「確認 HEAD 與觸及目錄未變後自動使用 HEAD 當 base」的選項。

```reverify
check: grep -c "Get-Process" C:/Users/Synology/.claude/skills/synology-git-backend/synology-git-backend.ps1
still-true-if: contains 0
```

## 為什麼 agent 不能直接處理

- 改 `synology-git-backend.ps1` 的鎖與 guard 語意屬治理資產變更，需走該專案的 SPEC／tests 流程與版本提升；收尾流程不得順手改。
- 放寬 `UPLOAD_BASE_STALE` 屬安全 guard 的取捨，需使用者確認。

## 建議下一步

- 鎖：持有者主機名等於本機時，用 `Get-Process -Id <pid>` 加 StartTime 比對確認持有者已死，才提前接管（跨機器持有者維持 600s 規則）；補 tests。
- 批次上傳：新增選項（例如 `-BaseFromHead`）：寫入前核對遠端 HEAD 與觸及目錄自上次讀取後未變，才以該 HEAD 當 `-BaseCommit`；預設不啟用。
- 附帶教訓：Git Bash 內 `"$S\\$2"`、`\$a` 不展開，批次腳本用正斜線路徑。
