---
name: synology-git-backend-baseline-sidecar-bound-to-local-path
description: sync-upload-ahead 的 baseline 是綁「read 時的 -LocalFile 路徑」，上傳來源路徑必須就是當初 read 的那個檔；搬到新遠端路徑別重用舊 sidecar 檔
metadata:
  node_type: memory
  type: feedback
  originSessionId: e8c90aed-75e8-403b-82c7-bfb28358d080
  modified: 2026-10-22T07:54:48.533Z
---

backend v2.22.0 的覆寫保護把 baseline（`<local>.basehash` sidecar）綁在 read 時指定的 `-LocalFile` 路徑上，不是綁遠端路徑。

**Why:** 2026-10-22 收尾上傳連續兩次被擋：(1) FileMap 的 `STATE.final.md` 沒有以自己的路徑 read 過；(2) 搬到 `archive/` 新路徑的 `up.history.md` 沿用舊路徑 read 留下的 sidecar，被判「sidecar exists but remote file is gone」。

**How to apply:** 改 STATE.md 這類既有檔：先 `read -LocalFile <scratch>` 取得 baseline 與 `ref-commit`，只編輯那一個路徑再上傳（若要重建內容，把改動 patch 套在該檔上）。遷到新遠端路徑時，把內容 `cp` 成沒有 sidecar 的新本機檔再放進 FileMap，不要用 `-Force`。
