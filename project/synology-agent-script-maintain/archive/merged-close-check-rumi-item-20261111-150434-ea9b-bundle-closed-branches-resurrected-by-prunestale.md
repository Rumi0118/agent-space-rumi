# 已用 bundle 關閉的分支又被推回三層（機制缺口）

## 現象

2026-11-10 item d5e8 已用 `git-delete-branches -Bundle` 關閉的分支，2026-11-11 又在 clone／NAS／上游三層出現：agent-framework 18 條（`_sync-asset-archive-9dd15a5`、`backup/pre-sync-20261102-110252` 等 6 條、`keep/dangling-*` 9 條、`pr-range-evidence`、`wip/local-queue-max-minutes-20261102`），agent-space-rumi 3 條（`backup/pre-item51-option3-reset-20261004-121135`、`backup/pre-sync-20261029-142546`、`backup/pre-sync-20261103-002519`）。`/home/jenkins/git-bundles/<repo>/` 下同 sha 的 bundle 都還在。本輪已再用 `git-delete-branches -Bundle` 關閉（framework 刪除 18、space 刪除 3，失敗 0）。

推測原因：其他機器的 clone 仍留著這些分支的 remote-tracking ref，跑 `git-sync-branches -PruneStale` 時，因分支 tip 不在本地分支、patch 也不在 master，依規則「restored as a local branch and synced」把它推回三層。

```reverify
manual: 分支本輪已刪，要等其他機器下次跑 git-sync-branches -PruneStale 後才看得出是否又復活；需人工到 /home/jenkins/agent-framework 以 backend 列 refs/heads 比對上列分支名
```

## 為什麼 agent 不能直接處理

這是 `synology-agent-script` `git-sync-branches -PruneStale` 的還原規則缺口，改共用 wrapper 屬 synology-agent-script-maintain 專案的機制修改，需走該專案 item 與測試；收尾流程不能就地改 wrapper。

## 建議下一步

在 `/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain` 開 item：`-PruneStale` 還原前先查 `/home/jenkins/git-bundles/<repo>/` 是否已有同 tip 的 bundle（`<branch 以 __ 取代 />-<sha12>.bundle`），有就只刪本地 tracking ref、不還原；加測試覆蓋。修好後各機器跑一次 `/git-fix` 清掉殘留 tracking ref。

## 再次發生紀錄

- 2026-11-19（10401-DT-010 /close-check-rumi 步驟 3）：2026-11-18 以 bundle 關閉的 agent-framework 17 條、agent-space-rumi 3 條分支（清單見 [[close-check-rumi-item-20261118-171500-c4d2-git-fix-framework-space-branches-closed-with-bundle]]）於 11-18 17:00 後又出現在三層；同時另一台機器（10202-DT-007）正在跑 close-check-rumi 處理分支，本輪不再重複刪除。

## 2026-12-01 範疇檢查：移出

- 原專案：`agent-space-rumi/project/close-check-rumi`
- 判定不在範圍的依據：git-sync-branches -PruneStale 會把已存 bundle 的分支還原回三層，要改 wrapper 的還原規則（11-19 又發生一次）
- 移往：`agent-space-rumi/project/synology-agent-script-maintain/items/`（檔名不變）

## 2026-12-16 併入別的 item

前提：內容已被 [todo-prunestale-resurrects-bundled-branches-20261112](../items/todo-prunestale-resurrects-bundled-branches-20261112.md) 吸收（fresh agent 逐條核對：本 item 的要求該 item 都已涵蓋）。本 item 封存為 `merged-`。
