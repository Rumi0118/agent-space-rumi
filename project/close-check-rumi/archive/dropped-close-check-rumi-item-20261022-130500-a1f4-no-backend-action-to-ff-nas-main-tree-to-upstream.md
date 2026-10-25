# synology-git-backend 沒有把 NAS 主樹快轉到上游的 action，收尾步驟 2 無法完成三層同步

## 現象
- 2026-10-22 收尾時，NAS 主樹落後上游：agent-framework 主樹 `06b15e2` 對上游 `0c86d0d`、agent-workspace 主樹 `3fc46d0` 對上游 `ae460c7`、agent-space-rumi 主樹 `7abfcbb` 對上游 `fd11d28`（三者工作區皆乾淨，agent-space-rumi 僅有未追蹤 `__pycache__`）。`/close-check-rumi` 步驟 2 要求用 NAS 原生 git 拉齊，但本 session 規則是 NAS 讀寫只走 synology-git-backend；backend 的 `merge-ff` 只能合併「非目前分支」的具名分支（對 master 回 `'master' is the current branch; nothing to merge`），沒有「主樹快轉到上游」的 action。

```reverify
manual: needs live NAS comparison of main tree HEAD against upstream tip
```

## 為什麼 agent 不能直接處理
- 原生 ssh 在 NAS 上跑 git 違反「NAS 一律走 backend」；缺的是工具能力，規則不允許繞過，也不能請使用者放行。

## 建議下一步
- 在 synology-git-backend 加一個只在主樹乾淨（忽略 gitignored）時 `git merge --ff-only <upstream>/<branch>` 的 action（或讓 `merge-ff` 在目前分支就是 `-BranchName` 時改為對 upstream 快轉），主樹有同儕未提交檔案時拒絕；補 tests/self 與 SPEC 條款。完成前，主樹落後屬已知狀態，不影響 `-TempWorktree` 發布與 `verify-published`（都以上游為準）。
- 關聯：`todo-sgb-wrapper-base-from-lagging-origin-20261022`、sgb upload guard 結案 item `done-sgb-upload-guard-upstream-baseline-20261022`。

## 2026-10-25 /auto-project-run 判定：dropped（前提已不成立）

依 [[dropped-close-check-rumi-item-20261022-133000-7e3a-a1f4-f3c9-phenomena-superseded-merge-ff-origin-master]]：backend `merge-ff` 以 origin/master 即可把 NAS 主樹 ff 到上游，「沒有 action 可用」的前提不成立。
