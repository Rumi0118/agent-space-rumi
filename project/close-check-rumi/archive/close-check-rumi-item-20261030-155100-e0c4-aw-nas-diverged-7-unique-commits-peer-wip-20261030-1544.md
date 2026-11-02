# NAS agent-workspace 仍與上游分岔（7 個獨有 commit），有他人 WIP，本輪沒有同步

## 現象

2026-10-30 15:34–15:44，/close-check-rumi 步驟 3 檢查 NAS `/home/jenkins/agent-workspace`。HEAD 是 `537ed0a4`，上游 origin/master 是 `94d0f763`，ahead 11、behind 43。延續 [[close-check-rumi-item-20261030-112930-4f2f-agent-workspace-nas-diverged-peer-wip-unpushed-wiki-note]]，分岔比 11:24 時擴大。

用 `git cherry -v origin/master HEAD` 看，上游沒有等價 patch（標 `+`）的有 7 個：

- `fe757a47` wiki-save: local-ai-delegate setup free-quota UNREACHABLE（就是 4f2f 那筆，仍未推上上游）
- `eb3780ba`、`6ba0e2d7`、`3c20e898`、`257326d5`、`c0554128`、`537ed0a4`：token-saving 系列，時間 14:42–14:58，作者 rumilu。不是本 session 寫的，判定是其他 session 正在進行的工作。

另外 4 個（`65ad5caf`、`7a50710d`、`65127406`、`56951be0`）標 `-`，上游已有等價 patch。

工作區的未提交內容（mtime）：

- 已修改：`synocam/synocam-web-ui-autotest/runtime/items/todo-phase4-fc600-fisheye-probe/item.md`（14:55）
- 未追蹤：
  - inbox `session-20261029-223900-framework-install-and-close-check.md`（10-29 22:42）
  - inbox `session-20261030-011500-close-check-rumi.md`（01:11）
  - `home/`（10-29 21:23）
  - synocam `round-2026102*/ci.pid` 共 11 個（10-27 到 10-29）
  - `round-20261030a/`（09:53）

依「他人併發未提交內容一律不碰」，本輪沒有 reset、rebase、stash、pull，也沒有 push。本機沒有 agent-workspace clone（`C:/ClaudeCode/agent-workspace` 不屬於 close-check-rumi 的三層定義）。

```reverify
check: nas git -C /home/jenkins/agent-workspace status --short
still-true-if: nonempty
check: nas git -C /home/jenkins/agent-workspace branch -r --list --contains 537ed0a4
still-true-if: empty
```

## 為什麼 agent 不能直接處理

要收斂分岔，就得對 NAS 主樹 rebase 或 reset，再重放 7 個獨有 commit。可是其中 6 個屬於可能還在進行中的 token-saving session，工作區也有 14:55 才改過的 item。rebase 或 autostash 會動到別人正在寫的內容，違反步驟 3 的最高原則。ci.pid、`home/` 這些未追蹤檔要 commit 還是加進 ignore，也要先確認作者。

## 建議下一步

1. 確認 token-saving session 已結束（它的 item State Tracker 已收尾、沒有程序在跑）後，在 NAS 端：
   - 建備份分支 `backup/pre-sync-<時間>`。
   - `git reset --hard origin/master`。
   - 依序 cherry-pick 7 個 `+` commit，再 push。
   - 衝突時改用 synology-git-backend 逐檔重新發布。
2. 未追蹤檔依 4f2f 以及 [[close-check-rumi-item-20261029-094500-a8c2-aw-nas-7-ci-pid-untracked-no-process-running]] 的建議處理。
