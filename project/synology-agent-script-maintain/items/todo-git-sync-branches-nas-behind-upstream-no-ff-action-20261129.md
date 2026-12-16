## 現象

`git-sync-branches` 遇到簽出中的分支（例如 master）NAS 落後 upstream 時，只回報 NOT_SYNCED，並說留給 `git-sync-ff` / `git-sync-upload-ahead`；但這兩個動作都不會把 NAS 從 upstream 快轉。2026-11-29 agent-workspace 實例：clone = NAS = `052a00d9`，upstream `71b68d15`，`git-sync-upload-ahead` 回 "nothing to upload"，只能改用 backend `merge-ff -BranchName origin/master` 才收斂。

## 建議下一步

在 wrapper 補一個動作（或讓 `git-sync-branches` 在 NAS 純落後、無 dirty 時呼叫 backend `merge-ff`），再由 clone 快轉，讓 git-fix 不必直接打 backend。不可用原生 ssh。

## 執行指示

### 取代：補 wrapper 的 NAS 從 upstream 快轉動作

1. 在 synology-agent-script 補動作，內部呼叫 backend `merge-ff`，NAS dirty 時拒絕。
2. 補對應 tests/self 與 SKILL／README，升版。
3. 用 agent-workspace 同樣的狀態（NAS 落後 upstream）驗證收斂。

## 執行指示

### 2026-12-16

- 目標：wrapper 補一個動作呼叫 backend 既有的 merge-ff，NAS 工作樹 dirty 時拒絕並印原因；補自測。範圍只動 synology-agent-script wrapper 與其 tests，不改 agent-framework。
- 核心運作文件：`../STATE.md` 範疇段、`../Synology-git-backend-SPEC.md`；item 舊描述與它衝突時以它為準。
- 排序：機制 G2（wrapper 缺固定動作）的症狀，改善效果中、工作量小。
