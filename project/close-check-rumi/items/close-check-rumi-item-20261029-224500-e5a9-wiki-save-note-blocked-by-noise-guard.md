# 本輪 `/wiki-save` 筆記已上傳到 agent-workspace NAS 工作樹但無法 commit（有他人 WIP 擋住，只剩 `-IgnoreNoise` 一條路）

## 現象

2026-10-29 22:39 起 `/close-check-rumi` 收尾的 `/wiki-save`（整串對話回顧）要把 `00-SNQ-wiki/inbox/session-20261029-223900-framework-install-and-close-check.md` 發布到 agent-workspace：

1. `write-commit`：先排隊等鎖（鎖被 `10202-DT-005` 持有，有心跳，約數分鐘），拿到鎖後 `scp` 已把檔案放到 NAS 工作樹，接著被 publish-noise-guard 以 `NOISE_REFUSED` 擋下（工作樹有 `home/` 與 11 個 `synocam/synocam-web-ui-autotest/runtime/round-*/ci.pid` 未追蹤項目，見 `[[close-check-rumi-item-20261029-223600-5c1e-agent-workspace-nas-untracked-wip-skipped]]`）。
2. `sync-upload-ahead -TempWorktree`：拒絕，因為這個檔案已在 NAS 主工作樹（步驟 1 的 `scp` 留下），與上傳範圍重疊。
3. `nas-commit-native -BranchName master -Paths <該檔>`：同樣 `NOISE_REFUSED`，回應帶 `requires_user_authorization: true`。

目前狀態：筆記在 NAS `/home/jenkins/agent-workspace/00-SNQ-wiki/inbox/` 內是**未追蹤檔**（sha256 與本機 `C:\AI_cowork\.claude\scratch\session-20261029-223900-framework-install-and-close-check.md` 相同，`214a1f98…a825`），沒有 commit、沒有 push、wiki 還讀不到。

```reverify
check: nas git -C /home/jenkins/agent-workspace status --short 00-SNQ-wiki/inbox
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

- 剩下可行的做法是 `-IgnoreNoise`（只 commit `-Paths` 的檔案，雜訊原樣留下，並寫稽核紀錄）。依 permission-lifecycle 的規則，`-IgnoreNoise` 需要使用者授權，且 backend 回應明寫 `requires_user_authorization: true`；本次收尾流程沒有人可以授權，我不自行加這個旗標，也不用其他動作繞過（例如刪掉雜訊、`-Force`、直接 ssh `git commit`）。
- 擋住的雜訊是他人 WIP，依步驟 3 一律不碰。

## 建議下一步

1. 等 `home/` 與 `ci.pid` 的歸屬問題處理完（見上方連結的 item）後，重跑：`synology-git-backend.ps1 -Action nas-commit-native -BranchName master -Paths 00-SNQ-wiki/inbox/session-20261029-223900-framework-install-and-close-check.md -Message "wiki inbox: …"`，工作樹乾淨後就不會被擋；之後用 `verify-published` 確認上游有此 commit。
2. 若短期內雜訊處理不完，使用者授權一次 `-IgnoreNoise`（只限這個 `-Paths`）即可發布。
3. 兩邊都做不到時，把本機 `C:\AI_cowork\.claude\scratch\session-20261029-223900-framework-install-and-close-check.md` 當作原稿，另用 `/wiki-save` 重存；注意 NAS 上那份未追蹤檔要在發布後或棄用前處理，避免被下一輪收尾當成「歸屬不明的 WIP」。
