# 收尾時「單檔上傳＋STATE 補列」固定動作寫成 helper script

**狀態**：待辦
**記錄日期**：2026-10-29
**來源**：`/close-check-rumi` 步驟 1 Intent 2（不需 LLM 介入的固定動作），依「Session 收尾要求」第 1 點立刻記錄；本項只記錄動作存在，動手實作需另行裁示。

## 現象

本 session 收尾時，為了把新 item 與 `STATE.md` 索引列發布到 agent-space-rumi，反覆手動執行同一串固定步驟：

1. `synology-git-backend.ps1 -Action read -Ref origin/master` 取得 `STATE.md`，並記下 `ref-commit=<sha>` 作為 `-BaseCommit`。
2. 把上游版 `STATE.md` 複製到暫存目錄，加入新 item，跑 `check-state-items-consistency.ps1 -FixOrphan`。
3. 寫 FileMap JSON（`[{"local","remote"}]`）。
4. `sync-upload-ahead -TempWorktree -IgnoreNoise -FileMapFile <json> -BaseCommit <sha> -Message ...`。
5. 發布後 `verify-published -Commit <sha>`，再 `git checkout -- STATE.md` + `merge --ff-only` 對齊本地 clone。

過程中踩到的坑：Git Bash 要設 `MSYS2_ARG_CONV_EXCL='*'` 並用 `C:/…` 路徑；peer 在中間 commit 時本地 `STATE.md` 與上游分歧，要以上游為底重建；`-TempWorktree` 遇到髒 NAS 路徑重疊會拒絕。每次都要重新組合，耗費大量 token。

## 為什麼 agent 不能直接處理

這是機械、可重複的固定流程，不需要 LLM 判斷，但目前沒有對應腳本，每次都要由 agent 逐步拼指令。新增腳本屬於 `synology-agent-script`／`synology-git-backend` 的維護範圍（治理資產），需另行裁示後由維護專案處理，收尾期間不臨時自製。

## 建議下一步

新增一支 helper（例如 `closeout-publish-items.ps1`）：輸入專案目錄與新 item 檔案清單，自動完成 read 取 baseline、以上游 `STATE.md` 為底補列、跑 `-FixOrphan` 一致性檢查（exit 非 0 即中止）、組 FileMap、`sync-upload-ahead`、`verify-published`、本地 clone 對齊；Git Bash／PowerShell 5.1 的路徑與編碼處理（`MSYS2_ARG_CONV_EXCL`、BOM）內建於腳本。

## 合併（2026-11-27，/auto-project-run review-3）

- merged：併入 [todo-sgb-publish-sync-sequence-helper-20261029](../items/todo-sgb-publish-sync-sequence-helper-20261029.md)；理由：同一個發布序列 helper 一次涵蓋多檔 write／remove／publish 與收尾上傳。
