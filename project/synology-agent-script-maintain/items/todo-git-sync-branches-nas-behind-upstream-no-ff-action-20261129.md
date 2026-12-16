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

## 待裁決

- [ ] 2026-12-16 run 模式：此修正要新增 wrapper 行為，而 `skill/synology-agent-script/README.md` 只有目標條列、沒有 SPEC 區，依 project-run SKILL 第 6 節第 2 款與第 15 節，新增的 SPEC 條文要先經使用者確認，run 模式不能問。實況：clone 沒有領先的 commit 時，`git-sync-upload-ahead` 在 `synology-agent-script.ps1:1270` 就以 "nothing to upload" 結束，到不了 :1277 的落後快轉。已試：讀 SKILL.md 與腳本，確認缺口真實存在（NAS 純落後 upstream 時沒有任何動作會快轉）。問題：(a) 改 `git-sync-upload-ahead`，讓純落後的 NAS 先快轉再判斷有無可上傳（建議，改動最小），或 (b) 另加一個呼叫 backend `merge-ff` 的 wrapper 動作？
  simply-1 | yes | evidence: project-run SKILL.md:82,84,167,170；synology-agent-script README.md:1-19 無 SPEC 區 | deviation:
