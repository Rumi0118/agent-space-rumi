# agent-workspace 兩條 backup/pre-sync 分支存有他 session 未提交的 snq-auto-verification 內容，待合併進 master

來源：/close-check-rumi 收尾（2026-12-15，主機 10206-DT-016）

## 現象

步驟 2（git-fix Part A）時，agent-workspace 的 NAS 工作樹有兩個不是本 session 的未提交檔案。依 git-fix「先備份再對齊」處理，內容已存進分支並推到上游，NAS 工作樹已清乾淨，HEAD = 上游 = `fd0a588eb084d54e365969c7b7ac160baa978391`。

備份分支（兩條內容相同，都是 `FILE M` 這兩個檔）：

- `backup/pre-sync-20261215-101332`（`f354514d1a84a8e581f716e1a9b6c7859198eff0`，只備份）
- `backup/pre-sync-20261215-101446`（`774faedf5a2273d66658e14e243a77c96debc3e7`，備份後對齊；NAS 上另有 tar 副本 `/tmp/git-fix-20261215/agent-workspace-20261215-101446.tar`）

兩個檔案與推測的原 session（依內容推斷，未用 git log 證實）：

- `synology-office/snq-auto-verification/runtime/ENV.md`：新增 MR2200ac `10.17.52.96`、DS224+ `10.17.52.134` 的環境資訊，內容像是處理 6270 的 session 寫的。
- `synology-office/snq-auto-verification/lessons-learned.md`：新增 H 節（5501 Pass/Fail 門檻案例）與 I 節（6026 重做：沒照 playbook 0.1 就開跑），內容像是處理 6026 的 session 寫的。

```reverify
check: nas git -C /home/jenkins/agent-workspace branch --list backup/pre-sync-20261215-101446
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

- 內容不是本 session 寫的，無法確認原 session 是否已結束、內容是否完整，git-fix 規定這種內容只備份不代為提交。
- 合併要判斷這兩節 lessons-learned 與 master 現有內容（本 session 已發布 G.9）是否重複、編號是否衝突，需要原 session 或使用者的確認。

## 建議下一步

1. 找出原 session（snq-auto-verification 的 6270、6026 相關工作），確認內容是否完整。
2. 在 agent-workspace 取 `git diff fd0a588 backup/pre-sync-20261215-101446 -- synology-office/snq-auto-verification/runtime/ENV.md synology-office/snq-auto-verification/lessons-learned.md` 的差異，套到 master（基底就是 `fd0a588`，預期無衝突），用 backend 的 `write-commit` 發布。
3. 發布後，兩條備份分支用 `git-delete-branches -Bundle` 關閉（兩條內容相同，只需保留一份 bundle）。
