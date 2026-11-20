# 2026-11-20 10206-DT-016：agent-space-rumi 本機 clone 有 8 條只存在本機的 backup 分支，已打包成 bundle，但 `git branch -D` 被 hook 擋下；另有 4 筆 reverify 誤判 RESOLVED

## 現象

2026-11-20 /close-check-rumi 步驟 3／6 在 10206-DT-016 檢查本機 clone：

- `C:\Users\Synology\.claude\agent-space-rumi` 有 8 條 backup 分支，NAS 與上游都沒有。這台機器的本機 clone 可能就是 [[close-check-rumi-item-20261119-021603-3dbd-gitfix-10206-bundles-and-concurrent-resurrected-branches]] 所說的「分支復活」來源。
- 8 條分支都已有 tip 相同的 bundle，存在 NAS 的 `/home/jenkins/git-bundles/agent-space-rumi/`。新建的 6 個已在 NAS 端用 `git fetch <bundle> refs/heads/*:refs/heads/*` 驗證過可還原。
  - 既有 bundle：`backup__pre-item51-option3-reset-20261004-121135-310bc50e82f7`、`backup__pre-sync-20261029-142546-ef1621ddc730`。
  - 本輪新建：`backup__pre-sync-20261021-close-dba3d7f777df`、`backup__pre-sync-20261029-1150-0e2bfdde0662`、`backup__pre-sync-20261029-143205-836e0562d31f`、`backup__pre-sync-20261029-144423-b53174577f4e`、`backup__pre-sync-20261109-072125-clone-ffc2e374df20`、`backup__pre-sync-20261118-clone-space-591b07c318a9`。
  - 新建 6 條的吸收率都未達 100%：與 origin/master 相同的檔案數分別為 0/3、0/1、4/7、0/2、1/11、1/2。
- 本輪已刪除兩條本機分支，因為它們在三層之外都已關閉，tip 也與 bundle 相同：framework `wip/local-queue-max-minutes-20261102`（600b49e）、space `backup/pre-sync-20261103-002519`（83aadf6）。刪除其餘 8 條時，`git branch -D` 被 permission-lifecycle hook 擋下（`Forced deletion ... Ask the user to run manually`）。
- `backup/pre-sync-20261118-180806-clone`（acadeac）三層都存在且 tip 相同，屬既有待辦，本輪未動。
- reverify 誤判：本機 reverify.py 把下列 4 筆判成 RESOLVED，但每筆的現象都還有部分成立，所以本輪沒有封存。
  - 9a7c：只檢查分支，tarball 雜湊與子 agent 觀察沒有檢查。
  - 3dbd：只檢查 1 條分支，另外 8 條仍在。
  - e1a5：只檢查本機 local branch，但分支在 NAS 與上游都還在。
  - d9f2：只檢查分支，`.gitignore` 仍未忽略 `__pycache__`。
  - 另外，d5e8 與 3045 的判定結果會受本機殘留 remote-tracking ref 影響；在 NAS 上跑結果相反。

```reverify
check: git -C C:/Users/Synology/.claude/agent-space-rumi branch --list backup/pre-sync-20261021-close
still-true-if: contains backup/pre-sync-20261021-close
check: git -C C:/Users/Synology/.claude/agent-space-rumi branch --list backup/pre-sync-20261109-072125-clone
still-true-if: contains backup/pre-sync-20261109-072125-clone
```

## 為什麼 agent 不能直接處理

強制刪除分支被 permission-lifecycle hook 規定由使用者手動執行，agent 不得改用其他指令繞過。4 筆 reverify block 的修正，涉及判斷每筆 item 的現象要用哪些條件才算完整描述，而且要改的是他人寫的 item，因此保留給使用者或原 session 處理。

## 建議下一步

1. 使用者在 10206-DT-016 執行（內容已在 bundle，可安全刪除）：
   `git -C $env:USERPROFILE\.claude\agent-space-rumi branch -D backup/pre-item51-option3-reset-20261004-121135 backup/pre-sync-20261029-142546 backup/pre-sync-20261021-close backup/pre-sync-20261029-1150 backup/pre-sync-20261029-143205 backup/pre-sync-20261029-144423 backup/pre-sync-20261109-072125-clone backup/pre-sync-20261118-clone-space`
2. 刪除後再跑一次 `/git-fix`，確認這些分支不會再被推回 NAS 或上游。
3. 修改 9a7c、3dbd、e1a5、d9f2 的 reverify block，讓 block 涵蓋現象的每一項（例如 e1a5 改用 `nas git -C /home/jenkins/agent-space-rumi branch --list ...`，d9f2 加一條 `.gitignore` 的 grep）。
