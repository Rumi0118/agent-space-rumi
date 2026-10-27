# queue.py 與 run-all.sh 的行尾在發布中被整檔翻轉，diff 噪音很大

**狀態**：待辦　**記錄日期**：2026-10-25　**Priority**：Low
**來源**：[todo-local-acceptance-mechanism](/home/jenkins/agent-workspace/asset-maintain/token-saving/archive/done-local-acceptance-mechanism/item.md) 最終檢查（qa-19 的 note）

## 要做的

- baseline 4ff0f39 到 2f68f28 之間，`skills/local-queue/script/queue.py` 的 CR 數從 0 變 796（LF 變 CRLF），`skills/local-queue/tests/run-all.sh` 從 196 變 0。原始 diff 對 `queue.py` 有 1268 行，忽略行尾只有約 328 行；行為不變，但審查很吵。
- 找出翻轉發生在哪一步（本機檔案工具、`sync-upload-ahead` 的檔案對映，或 git autocrlf），讓發布保持原行尾，並在 `.gitattributes` 或發布腳本層固定。機制問題，不手動改回單一檔案。

## 完成條件

1. 一次只改一行的變更，其 `git diff` 只有那一行。
2. `.sh` 與 `.py` 檔在 clone 與遠端是 LF。

## 2026-10-26 移出（/auto-project-run 範疇檢查）

- 原專案：`/home/jenkins/agent-workspace/asset-maintain/token-saving`
- 判定不在範圍的依據：token-saving `README.md`「## 範圍」第 2 點「不涵蓋對 `project-run`／`asset-set`／`synology-git-backend` 等既有治理資產的實際修改執行」；本項的改動點是發布工具（`synology-git-backend` 的 `sync-upload-ahead`）或 repo 的 `.gitattributes`。
- 移往：`/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain`
- 使用者回答（2026-10-26）：「synology-git-backend 屬於這一個 /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain」
- 同一機制的既有 item：[todo-sync-upload-ahead-eol-20261019](todo-sync-upload-ahead-eol-20261019.md)（上傳時 LF 變 CRLF）、[todo-sgb-publish-lf-normalizes-crlf-files-20261022](../archive/merged-sgb-publish-lf-normalizes-crlf-files-20261022.md)（反方向）。本項是兩個方向在同一次發布同時出現的實例。
- 來源連結原為 token-saving 內的相對路徑，移動時改成 NAS 絕對路徑。

## 2026-10-27 合併

2026-10-27 `/auto-project-run` 第 13 輪：本項與 [todo-sync-upload-ahead-eol-20261019](../items/todo-sync-upload-ahead-eol-20261019.md) 是同一個機制，合併過去，後續在該 item 追蹤。
