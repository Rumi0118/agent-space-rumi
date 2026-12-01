# sync-upload-ahead 被 NOISE_REFUSED 拒絕時，檔案已經上傳到 NAS 主工作樹，留下未追蹤殘檔

## 現象

2026-10-28 執行 /wiki-save 發布時，執行了：

```
sync-upload-ahead -RemoteRoot /home/jenkins/agent-workspace
```

這次沒有帶 `-IgnoreNoise`。NAS 主樹上有其他 session 留下的 synocam runtime 未追蹤檔，所以指令以 `{"status":"BLOCKED","code":"NOISE_REFUSED",...}` 結束。但回傳的 `side_effects` 裡已經列出 `uploaded 00-SNQ-wiki/inbox/session-20261028-110000-407-python3-tempworktree.md`，代表在拒絕之前，檔案已經被寫進 NAS 主樹，成為 `??` 未追蹤檔。

接著改用 `-TempWorktree` 重試，結果因為這個殘檔和本次上傳範圍重疊而被拒絕（`PRECONDITION_REFUSED ... overlap`）。最後改帶 `-IgnoreNoise` 重跑，才發布成功（`a293198`），殘檔也隨著這次發布被 commit 掉。

結論是：「被拒絕」不等於「沒有動到 NAS」。拒絕後留下的殘檔，會擋住後面的 `-TempWorktree` 路線。

```reverify
manual: 需要在 live NAS 拋棄式 repo 重現：製造未追蹤 noise 後執行 sync-upload-ahead（不帶 -IgnoreNoise），檢查上傳路徑是否以 ?? 留在主樹；不留，代表現象已不成立
```

## 為什麼 agent 不能直接處理

這需要修改 `synology-git-backend.ps1` 的 `sync-upload-ahead`：把 noise 檢查移到上傳之前，或是在拒絕時清掉剛上傳的檔案。修改時還要補測試、改版號，必須走 synology-agent-script-maintain 的 /project-run 和 gate，不能在收尾流程裡直接修改。

## 建議下一步

在 synology-agent-script-maintain 開一個 item（或併入既有的 [[todo-upload-ahead-nas-toctou-and-uncommitted-wip-20261007]]），要求滿足兩點：

- `sync-upload-ahead` 做 noise 預檢時，要在 scp 之前就拒絕。
- 如果拒絕發生在上傳之後，要刪掉本次新增的檔案，並且不得動到別人的檔案。

測試要確認：被拒絕之後，NAS 主樹的 `git status` 和執行前完全相同。

## 2026-12-01 範疇檢查：移出

- 原專案：`agent-space-rumi/project/close-check-rumi`
- 判定不在範圍的依據：backend `sync-upload-ahead` 回 NOISE_REFUSED 時，檔案已上傳到 NAS 主樹，留下未追蹤殘檔，要改成在 scp 之前就拒絕
- 移往：`agent-space-rumi/project/synology-agent-script-maintain/items/`（檔名不變）
