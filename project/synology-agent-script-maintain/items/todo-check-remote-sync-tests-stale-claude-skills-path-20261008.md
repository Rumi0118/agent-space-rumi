# 2026-10-08 新增待辦：`check-remote-sync.tests.ps1` 指向已不存在的 NAS 路徑 `/home/jenkins/claude-skills`

**狀態**：待辦（僅記錄，未動手修）
**發現場景**：`/project-run` 的 publish autostash 修復（synology-git-backend v2.17.0）跑全套回歸時（`tests/self/run-regression-pull-autostash.ps1`，31 項中 30 項通過）

## 現象

`check-remote-sync.tests.ps1` 在回歸中失敗，與本次 v2.17.0 變更無關（修改前即失敗）。原因是測試內仍引用
`/home/jenkins/claude-skills`，該路徑已從 NAS 消失（上游已回滾到 `rumilu/claude-skills.git`，舊 NAS checkout 已移除）。

## 為什麼是「不需要 LLM 介入的固定動作」

把測試中寫死的舊 NAS 路徑換成現行 repo 路徑（或改成拋棄式 `/tmp` 測試 repo，比照 `publish-pull-autostash.tests.ps1`）是機械式替換，
不需要設計判斷；但「改成指向哪個現行 repo／要不要改用拋棄式 repo」需另行裁示後再動手。

## 建議下一步

1. 確認測試意圖（檢查哪個 repo 的遠端同步狀態）。
2. 優先改成 `/tmp/sgb-*` 拋棄式 bare+work repo，避免再綁真實路徑。
3. 修好後把 `run-regression-pull-autostash.ps1` 的 31 項全綠作為驗收證據。
