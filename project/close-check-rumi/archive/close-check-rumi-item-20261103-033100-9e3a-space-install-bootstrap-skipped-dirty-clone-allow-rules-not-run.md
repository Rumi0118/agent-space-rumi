# /space-install 的 bootstrap 因本機 clone DIRTY 未執行，授權規則步驟也沒補

## 現象

- 2026-11-03 /close-check-rumi 步驟 5：`/space-verify` 的 sync-status 為 DIRTY（原因是另一個 session 的未提交 WIP，見 [[close-check-rumi-item-20261103-033000-8d2f-local-space-clone-peer-wip-uncommitted-not-touched]]）。
- `/space-install` 的 `bootstrap-install.ps1` 遇 DIRTY 會跑 `restore-published.ps1` 逐檔還原，可能蓋掉該 WIP，所以沒有執行。
- 改以 `deploy-item.ps1 -Op create` 只補三個 MISMATCH／MISSING 部署項（`close-check-rumi` command、`git-fix` junction、`git-fix` command），重新 check 均為 OK。
- 因 bootstrap 沒跑，`ensure-hooks.ps1` 註冊與兩條 `synology-git-backend.ps1` allow rule 的補規則步驟沒有執行。

```reverify
manual: local path not portable
```

## 為什麼 agent 不能直接處理

- 在不確認 WIP 作者是否結束的情況下跑 bootstrap 會有遺失他人未提交內容的風險，違反「他人 WIP 不碰」。

## 建議下一步

1. 待 [[close-check-rumi-item-20261103-033000-8d2f-local-space-clone-peer-wip-uncommitted-not-touched]] 處理、clone 回到乾淨後，執行 `/space-install`。
2. 完成後以 `ensure-hooks.ps1 -Check` 與 `permission-lifecycle-clean.ps1 -Action list` 確認 hook 與兩條 allow rule 都在。
