---
kind: functional
---

# git-fix

- 目標：把四個 repo 的「本地 Windows clone（若存在）／NAS 端 working tree／上游 `git.synology.inc`」三層拉到完全同步，不只是檢查回報。四個 repo：`/home/jenkins/agent-framework`、`agent-knowledge`、`agent-workspace`、`agent-space-rumi`。
- 完成標準：四個 repo 三層 HEAD 一致、`git status` 全乾淨；沒有本地 clone 的 repo 只需 NAS↔上游兩層一致。
- 目標優先：下面各條與 SKILL 的作法都是為了達成上述同步；若某條作法會讓同步做不到，以同步為準，改用不遺失內容的方式完成，不可停在「規則不允許」。
- 分支要收斂：分支結束就刪。內容已在主分支的刪掉；衝突或無法發布的先存 NAS 上的 git bundle（還原驗證過）再刪，bundle 路徑記進 item；不留 `archive/*`；做到「除了主分支與進行中的分支，沒有其他分支」才算完成。
- 他人未發布內容不遺失：先原樣存進上游的 `backup/pre-sync-<YYYYMMDD-HHMMSS>` 分支，再把該層對齊，並寫 item 記下分支名與檔案清單，留給原 session 或使用者合併。沒有例外：不論檔案多新，結束時三層都必須乾淨。
- NAS 與上游只透過 `synology-git-backend` 與 `synology-agent-script` wrapper 存取，不用原生 ssh。本地 clone 已有、確認可發布的 commit，經 wrapper `git-sync-upload-ahead` 推到 NAS 與上游並驗證；其餘本地內容先備份到 `backup/pre-sync-*` 分支再對齊 NAS。
- agent-framework、agent-space-rumi 的本地 clone 同步後，另依 `/framework-install`（或 `/space-install`）流程把部署層拉齊，並以重跑 verify 的結果為成功依據。
- 逐項拒絕（`REFUSED: UNREACHABLE` / `NEEDS_AUTH` 等）原樣回報輸出並繼續下一項，不停下來問。
- 修不好或需人工處理的事項寫進待辦 item，不只留在對話。
