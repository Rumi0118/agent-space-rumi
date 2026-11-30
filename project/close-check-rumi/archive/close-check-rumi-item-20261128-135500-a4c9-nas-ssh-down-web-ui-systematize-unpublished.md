# NAS SSH 中斷，web-ui systematize 的 23 個 commit 與四 repo 三層同步無法完成

## 現象

2026-11-28 約 13:30～13:50 /close-check-rumi 步驟 3（電腦 10206-DT-016）：

- 約 13:25 步驟 2 對 agent-space-rumi 的發布成功（head 2873eef9，verified）。之後所有對 `rumi725p.synology.me:23231` 的 SSH 連線都被伺服器端立即關閉（`Connection closed by 10.17.52.250 port 23231`，退出碼 255），TCP 可達；連續重試超過 3 分鐘仍相同。`nas-rev-sync`、`status` 與 SessionStart 的 wiki pull／framework-verify 同時回 `UNREACHABLE`。
- 因此 `/git-fix` Part A（四 repo 的 NAS 端狀態查詢、`snapshot-backup -Align`、`git-sync-upload-ahead`、`git-sync-branches -PruneStale`）與 Part B 的 `/framework-verify`、`/space-verify` 的上游比對都沒有執行成功；本輪沒有對任何 repo 宣稱三層一致。
- 本機 clone 狀態（只讀取得）：agent-framework `ecbb3e7`、agent-knowledge `a94088a`、agent-space-rumi `2873eef9`，三者 `git status --porcelain` 皆空、無領先 commit。
- agent-workspace 沒有 `~/.claude/agent-workspace` clone；web-ui systematize 的成果在 `C:\tmp\aw-sys`（HEAD `0bbd0519ebe5c6f40d014cfcd373781cdbe51e76`，領先 origin/master 23 個 commit），item `todo-project-systematize-20261127` 已在本機封存為 `archive/done-project-systematize-20261127`，gate 第 2 輪全 yes、一致性腳本 exit 0。這 23 個 commit **尚未發布**，只存在 `C:\tmp\aw-sys`（本機一份）。
- 更早之前（SSH 還通時）發布 agent-workspace 被拒兩次：NAS 主 working tree 有他人的未發布內容——commit `4339df5f`、已修改的 `synocam/synocam-web-ui-autotest/STATE.md`、未追蹤檔 `runtime/items/todo-pass-requires-full-synoci-run-20261128.md`（舊 `runtime/items/` 路徑，本次整理後該目錄已搬到 `items/`）。這些內容尚未備份，需按 git-fix 步驟 2 先 `snapshot-backup -Align` 再對齊。

```reverify
check: nas git -C /home/jenkins/agent-workspace log --format=%H -400
still-true-if: not-contains 0bbd0519ebe5c6f40d014cfcd373781cdbe51e76
```

## 為什麼 agent 不能直接處理

- SSH 被伺服器端關閉（sshd 或 Jenkins 中介主機端限制／服務問題），不是 agent 端金鑰或路徑問題；agent 不能改 NAS 服務設定，也不能繞過 backend 用其他通道推送（git-fix 規定只走 `synology-git-backend.ps1` 與 `synology-agent-script`）。
- 他人在 NAS 上的未發布內容（`4339df5f` 等）不是本 session 的產出，必須先備份到 `backup/pre-sync-*` 再對齊；NAS 不通時連備份都做不了。

## 建議下一步

1. 確認 NAS 的 SSH（port 23231）恢復：`ssh -p 23231 root@rumi725p.synology.me echo ok` 回 `ok`。
2. 恢復後在 Git Bash 以 `MSYS_NO_PATHCONV=1 powershell -NoProfile -File` 呼叫 backend：先對 agent-workspace 跑 `snapshot-backup -Align`（保存 `4339df5f`、STATE.md 修改與舊路徑的未追蹤 item），記一筆 item 指向該 `backup/pre-sync-*` 分支；把其中 `todo-pass-requires-full-synoci-run-20261128.md` 改放到 `synocam/synocam-web-ui-autotest/items/` 並補 STATE 索引列。
3. 接著對 `C:\tmp\aw-sys` 跑 `synology-agent-script.ps1 -Action git-sync-upload-ahead -RepoName agent-workspace -ClonePath C:\tmp\aw-sys -RemoteRoot /home/jenkins/agent-workspace -Branch master`，確認 `verify-published` 為 true；發布前若 `4339df5f` 與整理後的 `STATE.md` 衝突，合併時以 23 個 commit 的新結構為主、把 `4339df5f` 的內容併入 `items/` 新路徑。
4. 對四個 repo 跑 `git-sync-branches -PruneStale`（`missing_count`／`mismatch_count` 為 0），再跑 `/framework-verify` 與 `/space-verify`。
5. `C:\tmp\aw-sys` 在發布前不要刪除；發布完成後它與 `C:\tmp` 下本輪的暫存檔（`ev/`、`exec-sys/`、`*.py`、`lc-*.txt` 等）才可移到 `C:\ClaudeCode\tmp\.trash\<YYYYMMDD>\`。
