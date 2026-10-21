# synology-git-backend：sync-upload-ahead 遇 baseline guard 拒絕時，應提示「先 read 記錄 baseline」而不是只丟拒絕訊息

## 現象
2026-10-21 交付 project-run-local v0.4.0 時，`sync-upload-ahead` 對 8 個既有檔案被 baseline guard 拒絕（本機沒有該檔的 baseline）。唯一看得到的出路是強制旗標，而該旗標會被 permission-lifecycle hook 擋下、要使用者親打授權；正解（對每個既有檔先 `read` 記錄 baseline、還原自己的版本、再上傳）要自己推理出來，花了多輪。這是固定、不需 LLM 判斷的動作序列。

```reverify
manual: needs a live sync-upload-ahead call against a file with no baseline; no mechanical check
```

## 為什麼 agent 不能直接處理
backend 腳本屬治理資產（synology-git-backend），修改要走 asset-set + execute-division 並升版補測試；只記錄這個動作存在，不在本 session 動手。

## 建議下一步
- 拒絕訊息附一行建議：先對這些路徑跑 `-Action read` 再重試；或提供 `-Action record-baseline -Paths ...`（只記錄 baseline、不寫檔）。
- 補自測：模擬無 baseline 的既有檔，確認訊息含此提示，且不需強制旗標即可完成上傳。
