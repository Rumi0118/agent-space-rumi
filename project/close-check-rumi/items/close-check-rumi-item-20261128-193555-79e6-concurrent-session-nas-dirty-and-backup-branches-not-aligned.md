# 併發 session 進行中：NAS agent-workspace 9 個未提交檔與 aw／space 五＋二條 backup 分支本輪未對齊

## 現象

2026-11-28 /close-check-rumi 步驟 3（`/git-fix` Part A）期間，另一台機器（10401-DT-010）的 session 正同時在跑 close-check／git-fix 與 synocam 專案工作，下列內容本輪刻意未對齊、未關閉：

- NAS `/home/jenkins/agent-workspace` 主樹 9 個 dirty 檔，全在 `synocam/synocam-web-ui-autotest/`，寫入時間 19:28–19:31：
  - 修改：`STATE.md`、`agent/AGENT.md`、`agent/DECISION.md`、`agent/LESSONS.md`、`agent/PROJECT.md`、`agent/RESULT-CHECK.md`
  - 未追蹤：`SPEC.md`、`agent/items-classification.md`、`archive/`
- NAS agent-workspace 分支：`apr-pub-20261128`（00:40 "close item: run-1 NEXT guidance..."）、`backup/pre-sync-20261127-075014`、`backup/pre-sync-20261127-080020`、`backup/pre-sync-20261128-111900-clone`（19:19，一個 item.md +54 行）、`backup/pre-sync-20261128-192049`（"prm: add item for auto-project-run --run batch-BLOCKED skip"）。
- NAS agent-space-rumi 分支：`backup/pre-sync-20261128-111728-clone`（sgb README/SKILL＋`no-stale-deployment-copy-pointer.ps1`，4 檔 +170 行）、`backup/pre-sync-20261128-191751`（10401-DT-010 memory snapshot＋PLAN）。

本輪三層主分支已一致：agent-framework `21594e6`、agent-knowledge `a94088a`、agent-space-rumi `230c2d1`；agent-workspace NAS HEAD 與上游同為 `42e9037ff`（但 NAS 主樹 dirty）。

```reverify
check: nas git -C /home/jenkins/agent-workspace status --porcelain
still-true-if: contains synocam/synocam-web-ui-autotest/
check: nas git -C /home/jenkins/agent-workspace branch --list backup/pre-sync-20261128-192049
still-true-if: nonempty
check: nas git -C /home/jenkins/agent-space-rumi branch --list backup/pre-sync-20261128-111728-clone
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

`/git-fix` 步驟 9 規定進行中的分支（其他 session 正在處理的）不關閉；dirty 檔在本輪執行的幾分鐘內才寫入，作者 session 仍在跑。同一天才發生過對齊進行中工作導致 agent-framework 的 `asset-set-command` manifest 條目遺失（見 [[close-check-rumi-item-20261128-193555-e8ce-align-in-progress-clone-lost-manifest-entry]]），在併發寫入時 `snapshot-backup -Align` 會打斷對方 session 的工作。

## 建議下一步

待 10401-DT-010 的 session 結束後，下一輪 `/git-fix`：
1. NAS aw dirty 檔：作者 session 已結束且內容完整 → `nas-commit-native -Paths synocam/synocam-web-ui-autotest/...` 提交；否則 `snapshot-backup -Align`。
2. 各 backup 分支跑 `python script/branch-absorb.py <clone>`：100% → `git-delete-branches`；未滿且 `git merge-tree --write-tree master <branch>` 乾淨、工作已完成 → 發布到 master 再刪；衝突 → `git-delete-branches -Bundle`。`apr-pub-20261128` 先確認是否已在 master。
3. `backup/pre-sync-20261128-191751`（memory snapshot）比對 `project/close-check-rumi/memory/machines/10401-DT-010/` 是否已有同內容。

## 追加（2026-11-28 19:47）

步驟 4 framework-verify OK 之後，本機 agent-framework clone 又出現未提交改動：`skills/framework-lifecycle/USER-PROMPT.md` +7 行（2026-10-15 裁示原話，來源 item `todo-orphan-scan-repo-hook-not-in-manifest-no-user-source-20261125`），檔案時間 19:41，屬另一個進行中 session 的寫入，本輪不對齊以免打斷它。下一輪 `/git-fix` 照步驟 4：作者 session 已結束且內容完整 → 發布；否則 `git-snapshot-backup -Align`。
