# git-fix 後留下的三個未吸收 WIP 備份分支（需合併裁示）

## 現象
2026-11-06 `/git-fix` 將四個 repo 三層拉齊後，下列分支含他人／其他 session 的未完成內容，尚未併入 master，故保留（已三層同步、無遺失）：

- agent-framework `wip/local-queue-max-minutes-20261102`（tip 600b49e，吸收率 87%，含 local-queue v0.9.x、project-run v3.14.0 提交與 WIP `--max-minutes` 變更）
- agent-framework `backup/pre-sync-20261105-164024`（tip 5187b87，吸收率 94%，35/37 行已在 master，含 local-ai-delegate／local-project-run／local-queue 的 SKILL／USER-PROMPT／script 小改）
- agent-workspace `backup/pre-sync-20261105-163543`（tip 18732818，57 個 `synocam/synocam-web-ui-autotest/runtime/items/*.md` 修改＋`runtime/delegate/` 271 檔；NAS 備份 tar：`/tmp/git-fix-20261105/agent-workspace-20261105-163543.tar`）

其餘 76 個分支（framework 20、space-rumi 56）已用 `-Bundle` 關閉，bundle 在 `/home/jenkins/git-bundles/<repo>/`，皆驗證可還原。

## 為什麼 agent 不能直接處理
內容屬其他 session 的進行中工作（local-queue 與 synocam-web-ui-autotest），是否完成、是否與 master 後續編輯衝突需原作者判斷；合併可能回退較新工作。agent-workspace 本機無 clone。

## 建議下一步
1. framework 兩分支：由 token-saving／local-queue 負責 session 用 `git merge-tree --write-tree master <branch>` 試併，乾淨且確認完成者併入 master 後以 `git-delete-branches` 關閉；衝突者用 `-Bundle` 關閉。
2. agent-workspace 備份：交 synocam-web-ui-autotest 負責 session 檢視 runtime/items 修改是否仍需要，需要的 cherry-pick 回 master，之後 `git-delete-branches -Bundle` 關閉。

```reverify
check: git -C C:/Users/Synology/.claude/agent-framework branch --list wip/local-queue-max-minutes-20261102
still-true-if: nonempty
check: git -C C:/Users/Synology/.claude/agent-framework branch --list backup/pre-sync-20261105-164024
still-true-if: nonempty
manual: agent-workspace backup/pre-sync-20261105-163543 only on NAS/upstream, no local clone
```
