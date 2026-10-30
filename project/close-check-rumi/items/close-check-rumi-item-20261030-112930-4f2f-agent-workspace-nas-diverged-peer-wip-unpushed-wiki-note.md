# NAS agent-workspace 與上游分歧（ahead 3／behind 4），有他人 WIP，本 session 的 wiki 筆記 commit 未推上上游

## 現象

2026-10-30 11:24，/close-check-rumi 步驟 3 檢查 NAS `/home/jenkins/agent-workspace`。HEAD 是 `fe757a47`，origin/master 是 `da2ee27b`，ahead 3、behind 4。

用 `git cherry -v origin/master HEAD` 看 NAS 獨有的 3 個 commit：

- `7a50710d`、`65ad5caf` 標 `-`，表示上游已有等價 patch（上游 `da2ee27b`／`7b9eeda5` 是同內容的重做）。
- `fe757a47`（`wiki-save: local-ai-delegate setup free-quota UNREACHABLE, smoke ollama, 5 free models`）標 `+`，是本 session /wiki-save 寫的 `00-SNQ-wiki/inbox/session-20261030-111816-local-ai-delegate-setup-free-quota.md`，上游沒有。當時 synology-git-backend 回 `PUSH_FAILED_COMMIT_KEPT`。

工作區同時有他人未提交內容：

- 已修改：`asset-maintain/agent-workspace-maintain/items/todo-asset-set-bullet-41-stale-assertions-20261029.md`，mtime 2026-10-30 11:24:32，比檢查時間只早幾十秒，有 session 正在寫。另有 `synocam/.../todo-phase4-fc600-fisheye-probe/item.md`，mtime 11:12。
- 未追蹤：inbox 的 `session-20261029-223900-*`、`session-20261030-011500-close-check-rumi.md`（mtime 01:11），`home/` 目錄，以及 synocam 的 `ci.pid`／rc 檔。

依「他人併發未提交內容一律不碰」，本輪沒有 rebase、沒有 stash、沒有 pull，也沒有 push。該 repo 以「有他人 WIP，未完全同步」計。本機沒有 agent-workspace clone。wiki 筆記原稿另外備份在 `/home/jenkins/agent-space-rumi/archived/local-ai-delegate-v0.10.0-session-20261030.tar.gz`。

```reverify
check: nas git -C /home/jenkins/agent-workspace branch -r --list --contains fe757a47
still-true-if: empty
check: nas git -C /home/jenkins/agent-workspace status --short
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

要收斂分歧，必須對 NAS 工作樹做 rebase 或 reset：

- 丟掉已在上游重做的 `7a50710d`／`65ad5caf`。
- 把 `fe757a47` 重放到上游頂端。

但工作區有其他 session 正在寫的檔案（bullet-41 item 的 mtime 與檢查時間只差幾十秒），rebase 或 autostash 會動到它們，違反步驟 3 的最高原則。哪些未追蹤檔該 commit、哪些該加進 `.gitignore`，也要確認作者後才能決定。

## 建議下一步

1. 等 agent-workspace 上沒有其他 session 在寫時（工作區乾淨或只剩已確認歸屬的檔案），在 NAS 端：
   - 先建備份分支 `backup/pre-sync-<時間>`。
   - `git reset --hard origin/master`。
   - `git cherry-pick fe757a47`，再 push。
   - 或改用 synology-git-backend 重新發布 wiki 筆記。
2. 他人的未追蹤檔依 [[close-check-rumi-item-20261030-013100-c3d4-nas-agent-workspace-untracked-wip-skipped-20261030]] 與 [[close-check-rumi-item-20261029-223600-5c1e-agent-workspace-nas-untracked-wip-skipped]] 的建議分別處理。
