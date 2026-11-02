---
kind: functional
---

# git-fix

- 目標：把四個 repo 的「本地 Windows clone（若存在）／NAS 端 working tree／上游 `git.synology.inc`」三層拉到完全同步，不只是檢查回報。四個 repo：`/home/jenkins/agent-framework`、`agent-knowledge`、`agent-workspace`、`agent-space-rumi`。
- 完成標準：四個 repo 三層 HEAD 一致、`git status` 全乾淨；沒有本地 clone 的 repo 只需 NAS↔上游兩層一致。
- 目標優先：下面各條與 SKILL 的作法都是為了達成上述同步；若某條作法會讓同步做不到，以同步為準，改用不遺失內容的方式完成，不可停在「規則不允許」。
- 他人未發布內容不遺失：先原樣存進上游的 `backup/pre-sync-<YYYYMMDD-HHMMSS>` 分支，再把該層對齊，並寫 item 記下分支名與檔案清單，留給原 session 或使用者合併。只有幾分鐘內還在寫、且不擋同步的檔案可以先留著不動。
- 本地 clone 是唯讀鏡像：所有修改在 NAS 端做、由 NAS 端唯一一次 commit+push；本地只 `fetch` 並對齊到 NAS 現況。
- agent-framework、agent-space-rumi 的本地 clone 同步後，另依 `/framework-install`（或 `/space-install`）流程把部署層拉齊，並以重跑 verify 的結果為成功依據。
- 逐項拒絕（`REFUSED: UNREACHABLE` / `NEEDS_AUTH` 等）原樣回報輸出並繼續下一項，不停下來問。
- 修不好或需人工處理的事項寫進待辦 item，不只留在對話。
