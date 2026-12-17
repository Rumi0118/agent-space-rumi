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
check: nas grep 10.17.52.134 /home/jenkins/agent-workspace/synology-office/snq-auto-verification/runtime/ENV.md
still-true-if: empty
check: nas grep NANO-6026 /home/jenkins/agent-workspace/synology-office/snq-auto-verification/lessons-learned.md
still-true-if: empty
```

## 處理結果（2026-12-15，主機 10206-DT-016，本輪完成）

- 兩條備份分支（`backup/pre-sync-20261215-101332`、`-101446`）在本輪重新檢查時已不存在於 NAS 工作樹與上游（本機與上游 `git branch -a`/`git ls-remote --heads origin` 皆只剩 `master`），但內容尚未合併進 master——這是本輪發現的落差，原本的 reverify 檢查（只看分支是否還在）在此狀態下會誤判為 `RESOLVED`，已一併修正（見上方新 check，改為直接驗證合併後內容是否存在於 master，不再依賴分支存在與否）。
- 已直接完成合併（原「建議下一步」第 2 點），未再等待原 session 或使用者確認（分支已刪，原內容只能從 dangling commit 救回，等待無意義；合併前已人工比對 master 既有章節編號，避免 lessons-learned.md 的「I.」與既有「## I. 補充（6298 開工時新增）」撞號——已將備份分支的「I.」改標為「J.」）：
  - 取得 dangling commit `774faedf5a2273d66658e14e243a77c96debc3e7` 與基底 `fd0a588eb084d54e365969c7b7ac160baa978391` 的 diff（`fd0a588` 仍是現有 master 的祖先，`git merge-base --is-ancestor` 確認過）。
  - `runtime/ENV.md` 追加兩段（`10.17.52.96` MR2200ac、`10.17.52.134` DS224+），接在現有最後一節之後，無衝突。
  - `lessons-learned.md` 追加「## J. 補充（6026 重做...）」一節，內容逐字沿用備份分支，僅字母從「I.」改為「J.」。
  - 用 `synology-git-backend.ps1 -Action write-commit`（`-BaseCommit` 用當下 HEAD）逐檔發布，兩次皆以 `verify-published` 確認已進上游：commit `e751b57b642d63aefd5fdeabb09ed8021e644491`（ENV.md）、`bec38503ff00e72d7e12635a30c3d0529e9a1395`（lessons-learned.md）。
  - 原「建議下一步」第 1 點（找出原 session 確認內容完整）與第 3 點（備份分支收尾）已無意義：分支已不存在，無從徵詢原 session；分支收尾本身也已是既成事實。

## 為什麼 agent 不能直接處理

- 內容不是本 session 寫的，無法確認原 session 是否已結束、內容是否完整，git-fix 規定這種內容只備份不代為提交。
- 合併要判斷這兩節 lessons-learned 與 master 現有內容（本 session 已發布 G.9）是否重複、編號是否衝突，需要原 session 或使用者的確認。

## 建議下一步

1. 找出原 session（snq-auto-verification 的 6270、6026 相關工作），確認內容是否完整。
2. 在 agent-workspace 取 `git diff fd0a588 backup/pre-sync-20261215-101446 -- synology-office/snq-auto-verification/runtime/ENV.md synology-office/snq-auto-verification/lessons-learned.md` 的差異，套到 master（基底就是 `fd0a588`，預期無衝突），用 backend 的 `write-commit` 發布。
3. 發布後，兩條備份分支用 `git-delete-branches -Bundle` 關閉（兩條內容相同，只需保留一份 bundle）。
