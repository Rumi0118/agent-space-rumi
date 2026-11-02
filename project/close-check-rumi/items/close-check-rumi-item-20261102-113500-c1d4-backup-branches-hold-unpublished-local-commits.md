# 本地 clone 的備份分支 backup/pre-sync-20261102-110252 留有 NAS 沒有的 commit（agent-framework 2 筆、agent-workspace 22 筆）

## 現象

2026-11-02 `/close-check-rumi` 步驟 3，本地 clone 有 NAS 沒有的 commit，依規則先建備份分支再 `checkout -B <branch> origin/<branch>` 對齊：

- agent-framework：`backup/pre-sync-20261102-110252` 含 `26e42f2`（local-queue v0.8.4：`queue.py` 的 strip／CR／`shutil.which("bash")`、`tests/lib/lqk.sh`）與 `af4b1be`（`delegate.sh` 的 `fm`／`dflt` 改 bash 內建，WIP，未驗完）。兩筆都沒有發布到上游。master 已對齊到 `2f24102`。
- agent-workspace：同名備份分支含 22 筆本地獨有 commit，其中 20 筆以 patch-id 比對不在上游，分支頂端 `7a2ee34f`。

關聯：[[close-check-rumi-item-20261102-193000-a3f9-local-commits-ahead-of-nas-need-nas-side-publish]]（另一個 session 對同類缺口的記錄）。

```reverify
manual: 本機 agent-framework clone 的 backup/pre-sync-20261102-110252 分支上 26e42f2、af4b1be 是否已出現在上游 origin/master
```

## 為什麼 agent 不能直接處理

本地 clone 是唯讀鏡像，不能直接 push；agent-framework 沒有自動發布授權；備份內容是否該經 NAS 端重做、哪些已被上游等價 commit 取代，需要人判斷。`af4b1be` 是半成品。

## 建議下一步

1. agent-framework：在 NAS 端工作樹重做 `26e42f2`（v0.8.4 queue.py 修正，已有測試且 `tests/run-all.sh` PASS），經使用者確認後發布；`af4b1be` 待 token-saving 的 offline-selftest item 完成後一起處理。
2. agent-workspace：對 20 筆 patch-id 不在上游的 commit 逐筆判斷（多數是 token-saving／asset-maintain 的 item 與 STATE 紀錄），需要的由 NAS 端重做。
3. 處理完成前不要刪除備份分支。
