# git-fix 收尾時以 bundle 關閉的分支：agent-framework 的 wip 分支（2 行未吸收）與 agent-space-rumi 的 clone 領先 commit，另 agent-workspace 一條舊備份分支無法量測

來源：/close-check-rumi 收尾（2026-12-15，機器 Synology 帳號）。歸屬：三層同步與 backup 分支待比對屬收尾流程本身，本專案。

## 現象

```reverify
check: nas ls /home/jenkins/git-bundles/agent-framework
still-true-if: contains wip__peer-unpublished-20261214
manual: agent-workspace 的 backup/pre-sync-20261211-110140 是否仍存在於 NAS／上游，需用 branch-heads 實查；該 repo 沒有本機 clone，無法本機鏡像檢查
```

git-fix Part A 步驟 9 的結果（以 branch-absorb.py 量測、git-delete-branches 關閉）：

- agent-framework：分支 wip/peer-unpublished-20261214（commit adfe0faf，來自先前 framework-install 保存的他人 3 個未發布檔案：skills/README.md、project-run 一支自測、skills/project-systematize/SKILL.md）吸收 4/6 行，與主線後續編輯同行衝突（merge-tree 在 3 個檔案衝突），依規則不手動合併，以 -Bundle 關閉：/home/jenkins/git-bundles/agent-framework/wip__peer-unpublished-20261214-adfe0faf3c30.bundle，另 2 行未進主線。
- agent-space-rumi：本機 clone 領先 2 個 commit（79019a5e、8a652d18，標題為 rumi commands 句子拆分），上游已有同標題的後續版本（99df0b03、d9fcbecb）；merge-tree 結果與主線樹相同（合進去沒有任何差異），以 -Bundle 關閉：/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261215-094327-clone-ahead2-79019a5ee4e0.bundle。
- agent-workspace：NAS 與上游仍有舊備份分支 backup/pre-sync-20261211-110140（sha 2cc61b47）；該 repo 沒有本機 clone，branch-absorb.py 無法量測，本輪未關閉。
- 另：agent-framework 本機 master 在對齊期間兩度出現與上游 patch 相同、hash 不同的本機領先 commit（git cherry 全為 -），顯示同機另一個 session 在本機 commit 後才發布，已逐次用 checkout -B master origin/master 對齊，無內容遺失。

## 為什麼 agent 不能直接處理

wip 分支那 2 行屬他人未發布的治理資產編輯（SKILL.md／README），與主線後續編輯同行衝突，手動合併可能回退較新的內容，且治理資產需經 asset-set 流程，不是收尾流程能代為決定；agent-workspace 那條舊備份分支需要本機 clone 才能量測吸收率，本機沒有。

## 建議下一步

1. 原 session 或使用者把 bundle 取回（git fetch <bundle> 到暫存 repo）核對那 2 行是否仍需要；需要的話以 asset-set 流程重做在 agent-framework 主線，不需要就把本 item 封存。
2. agent-workspace 先暫時 clone 一份（或待 sgb 的 e4d4 item 補上無 clone 模式），用 branch-absorb.py 量測 backup/pre-sync-20261211-110140：100% 吸收就以 git-delete-branches 關閉，否則 -Bundle 關閉。
3. agent-space-rumi 那個 bundle 沒有內容差異，可直接封存本 item 的該條；兩條都完成後封存本 item。

相關：[[close-check-rumi-item-20261127-101800-e4d4-agent-workspace-no-local-clone-branches-unchecked]]

## 補記 2026-12-15 18:3x（/git-fix，機器 User 帳號）

- agent-framework 的 wip/peer-unpublished-20261214（adfe0faf）在這台機器的本機 clone 仍存在，`git-sync-branches` 又把它同步回三層；branch-absorb.py 量測 1/6 行已吸收、merge-tree 衝突，主線已有 project-item-classify 索引列與 project-systematize v0.3.7（後續版本）。已再以 `git-delete-branches -Bundle` 關閉，bundle：`/home/jenkins/git-bundles/agent-framework/wip__peer-unpublished-20261214-adfe0faf3c30.bundle`。原工作 item（agent-workspace `asset-maintenance/archive/done-project-systematize-spec-state-boundary-20261214`）已 done，這 1 行差異很可能已被取代，建議照上方第 1 點核對後封存。
- 同一輪 agent-framework 的 backup/pre-b3r-align-20261215（d4415ac，100% 吸收）已直接刪除。
