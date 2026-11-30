# agent-workspace 與 agent-framework 的 backup 分支已 bundle 封存，內容尚未有人比對是否要回收

## 現象

2026-12-01 /close-check-rumi 步驟 3（`/git-fix` Part A step 9，agent-workspace 沒有本機 clone，改用 NAS 為來源的 scratch clone 執行）：

- agent-workspace 8 條 backup 分支內容低於 100% 被 master 吸收、且與後續 master 編輯衝突，依規則以 `git-delete-branches -Bundle` 存成 bundle、驗證可還原後三層刪除。bundle 在 `/home/jenkins/git-bundles/agent-workspace/`：
  - `backup-aw-sys-premerge-1e846fdfdc8c.bundle`
  - `backup__pre-sync-20261127-075014-c9fe6a20774c.bundle`
  - `backup__pre-sync-20261127-080020-3c5d200dbc1c.bundle`
  - `backup__pre-sync-20261128-111900-clone-4d3b21e21a46.bundle`
  - `backup__pre-sync-20261128-113748-0f46406cb1fe.bundle`
  - `backup__pre-sync-20261128-163418-a8e5ded6e3af.bundle`
  - `backup__pre-sync-20261128-163606-8e3c8050b137.bundle`
  - `backup__pre-sync-20261130-095715-6d373aee381f.bundle`
- agent-framework 6 條 `backup/sync-local-clone-20261130232826` 等分支吸收率 100%，直接三層刪除，不留 bundle。
- 另有 web-ui 的 4 條 `backup/pre-sync-20261130-05*` 分支同批封存（見已封存的 7be2 item）。
- 最終 HEAD：framework ad24becd4e95、knowledge a98ed7c251c4、workspace 619a3a6454eb、space-rumi f8d16293d5a7。

```reverify
check: nas ls /home/jenkins/git-bundles/agent-workspace
still-true-if: contains 6d373aee381f
```

## 為什麼 agent 不能直接處理

- bundle 內是他人（token-saving worker、web-ui autotest、VPN_plus 等 session）未發布的修改，歸屬與是否仍有價值只有原作者能判斷；與後續 master 編輯同行衝突，自動合併可能蓋掉較新內容。
- 現有 `git-delete-branches -Bundle` 已證明 bundle 可還原，不需再保留分支；回收與否是價值裁示。

## 建議下一步

1. 原專案負責人要回收某條時：`git fetch <bundle> <branch>:<tmp>` 到 scratch repo，`git diff master...<tmp>` 比對後 cherry-pick 需要的部分。
2. 確認全部不需要後，用 `archive-move` 把 bundle 目錄封存並清掉 NAS 上的 `.bundle`。
