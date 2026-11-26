# agent-framework 本機 clone 被另一個進行中的 session 切到 dsm-adopt 分支，framework-install 部署項 MISMATCH

## 現象

- 2026-11-26 15:02 起 `~/.claude/agent-framework` 在分支 `dsm-adopt`（a9cccc1，ahead 1，內容為 framework-lifecycle v0.17.1 DEAD_JUNCTION 變更），另有多個 `C:/ClaudeCode/run/pr/wt-af*` 等 worktree。
- `/framework-verify`：sync=OK、upstream=UPSTREAM_OK，但 `[framework-install] MISMATCH`；orphan-scan 列 DEPLOYED-ONLY 6 項、SOURCE-ONLY 1 項（commands/asset-set.md）。
- 本輪已用 `git-delete-branches -Bundle` 收掉其餘 20 個舊分支（bundle 在 NAS `/home/jenkins/git-bundles/agent-framework/`，輸出存 `C:\ClaudeCode\pr\delbr-fw-20261126.txt`）；`dsm-adopt` 因 checked-out 被拒、保留。

```reverify
manual: 需確認 dsm-adopt 是否仍有 session 在寫；機械重驗不可靠
```

## 為什麼 agent 不能直接處理

dsm-adopt 的 commit 在 15:02 仍被 amend，屬其他 session 進行中的工作；對齊或重跑 `/framework-install` 會覆蓋它或部署未發布內容。

## 建議下一步

該 session 結束後：把 a9cccc1 以 `git-sync-upload-ahead` 發布到 master（或備份後對齊），切回 master，關閉 dsm-adopt，再跑 `/framework-install` 與 `/framework-verify`，確認 framework-install 為 OK。
