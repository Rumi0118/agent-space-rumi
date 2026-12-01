# space 4 支快照分支被誤判已吸收、無 bundle 刪除（已搶救）；reverify 只查分支導致 8 筆誤判 RESOLVED

來源：2026-11-24 /close-check-rumi 步驟 3（git-fix Part A step 9）與步驟 6 重驗。

## 現象

1. 步驟 3 把 agent-space-rumi 的 4 支 clone 快照分支判為「已吸收」，沒有建 bundle 就在三層刪除（刪除紀錄 `C:\ClaudeCode\tmp\gdb-sr-del.txt`）：
   - `backup/pre-sync-20261119-180806-clone`（tip acadeaca7353）
   - `backup/pre-sync-20261120-023042-clone`（tip d1f4faa3ebd5）
   - `backup/pre-sync-20261120-051111-clone`（tip caedd541a13c）
   - `backup/pre-sync-20261124-075348-clone`（tip b1a8decede49）
   誤判原因：`branch-absorb.py` 對 `backup:`/`sync:` 快照分支回報 0/0 新增行，看起來像 100% 吸收（同類問題見 [[close-check-rumi-item-20261117-104511-4422-branch-absorb-backup-only-branch-reported-100-percent]]）。實際內容沒有進 master：
   - master `skill/synology-git-backend/upstream-baseline.ps1` 沒有 `refs/sgb/upstream-tip`（grep 結果 0），FETCH_HEAD 競態修正未合併（[[close-check-rumi-item-20261119-022354-bbc2-space-backup-180806-clone-sgb-fetch-head-race-fix]]）。
   - caedd541 的內容不在 master（[[close-check-rumi-item-20261119-133001-e1a5-space-peer-sgb-wip-backup-051111-clone-needs-owner-merge]]）。
   - acadeaca、d1f4faa3 的內容不在 master（[[close-check-rumi-item-20261119-133002-b7c3-space-older-snapshot-backups-180806-023042-judge-superseded]]）。
   - `git diff master b1a8dece` 仍有 +155 行（主要是 git-sync-upload-ahead.tests.ps1 +111、sgb USER-PROMPT +4）（[[close-check-rumi-item-20261124-160500-3c7a-aw-space-clone-others-wip-backup-pre-sync-075348-clone]]）。
2. 已搶救：
   - 本機 space clone 建立 `refs/rescue/{180806-clone,023042-clone,051111-clone,075348-clone}`，保住物件不被 gc。
   - 4 個 `git bundle` 已用 archive-move 封存到 `\\snoopy.synology.com\homes\rumilu\tmp\ClaudeTmp\rescue-bundles-20261124.zip`（SHA256 `3ACF570CEECB6E5F652696EE34906A720CC3FCEA5975EFFC1D15F363969FBC36`），內含：
     - `backup__pre-sync-180806-clone-acadeaca7353.bundle`（sha256 b56f3fc5ec50…）
     - `backup__pre-sync-023042-clone-d1f4faa3ebd5.bundle`（sha256 76629e0b16f1…）
     - `backup__pre-sync-051111-clone-caedd541a13c.bundle`（sha256 8aec05f02c77…）
     - `backup__pre-sync-075348-clone-b1a8decede49.bundle`（sha256 f71544a35d42…）
   - 還原方式：`git fetch <bundle> refs/rescue/<名稱>:refs/heads/<分支>`。
3. 步驟 6 跑 reverify.py，8 筆判 RESOLVED（9a7c、3dbd、bbc2、e1a5、b7c3、d9f2、6f4f、3c7a）。逐筆開原文後全部保留：這些 item 的 reverify block 只檢查「分支是否存在」，分支被刪掉後就被判成已解決，但內容未合併、現象仍成立（同類問題見 [[close-check-rumi-item-20261120-111821-6f4f-10206-space-clone-8-local-branches-bundled-delete-blocked]]）。

```reverify
check: grep -c refs/sgb/upstream-tip C:/Users/Synology/.claude/agent-space-rumi/skill/synology-git-backend/upstream-baseline.ps1
still-true-if: exit-nonzero
check: git -C C:/Users/Synology/.claude/agent-space-rumi rev-parse --verify refs/rescue/075348-clone
still-true-if: exit0
```

## 為什麼 agent 不能直接處理

- 4 支分支的內容屬於其他 session（sgb 修正、git-sync-upload-ahead 測試、USER-PROMPT 追加），改的是 governed asset（synology-git-backend 的 SKILL／腳本／USER-PROMPT）。依規定要走 /asset-set + /execute-division，收尾流程不能直接合併。
- 舊 item 的 reverify block 與 `branch-absorb.py` 的判斷邏輯都屬 governed asset，修改要走治理流程。

## 建議下一步

1. 由 sgb 維護 session 從 bundle 或 `refs/rescue/*` 還原分支，用 `git merge-tree --write-tree master <分支>` 試合併，再走 asset-set + execute-division 把未吸收的內容合進 master。完成後刪掉 `refs/rescue/*`。
2. bbc2、e1a5、b7c3、3c7a 的 reverify block 改成檢查 master 內容（例如 `grep -c refs/sgb/upstream-tip <master 路徑>`），不要再以分支存在與否判斷。
3. 修 `branch-absorb.py`：快照分支要比對「快照 tree 與 master 的差異」，不能用 commit 新增行數，避免 0/0 被當成 100%（並在 4422 一併處理）。
4. git-fix Part A step 9 刪除前，對 0/0 的分支一律走 `-Bundle`。

## 2026-12-01 範疇檢查：移出

- 原專案：`agent-space-rumi/project/close-check-rumi`
- 判定不在範圍的依據：建議下一步由 sgb 維護 session 還原搶救分支並修 branch-absorb.py 的 0/0 判定、git-fix step 9；次要歸 close-check-rumi（reverify block 改查 master）
- 移往：`agent-space-rumi/project/synology-agent-script-maintain/items/`（檔名不變）
