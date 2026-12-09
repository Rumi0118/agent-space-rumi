# agent-workspace 的 snq-auto-verification 他人未提交內容已備份並對齊，備份分支待原 session 合併

來源：/close-check-rumi 收尾（機器 10206-DT-016，2026-12-09）。歸屬：本專案（他人未發布 WIP、backup/pre-sync-* 分支）。

## 現象

收尾最後複查時，agent-workspace NAS 工作樹 HEAD `dd0f4485` 帶 2 個未提交修改：`synology-office/snq-auto-verification/STATE.md`、`items/todo-nano-6280.md`（NANO-6280 驗證寫入，另一個 session 的內容）。依 `/git-fix` 步驟 2 已用 `snapshot-backup -Align` 備份並對齊，NAS 工作樹現在乾淨、HEAD 與上游同為 `dd0f4485`。兩個備份分支（都已推上游）：

- `backup/pre-sync-20261209-045014`（sha `a36291b5`，先前不帶 `-Align` 的第一次備份）
- `backup/pre-sync-20261209-045323`（sha `44da60de`，對齊那次，NAS 端另留 tar 副本 `/tmp/git-fix-20261209/agent-workspace-20261209-045323.tar`）

若原 session 仍在寫，它之後的寫入會落在乾淨工作樹上，兩個檔案的先前內容只在備份分支裡。

```reverify
manual: needs a check of whether the owning session has merged the two backup branches into master; branch content versus master needs a per-commit judgement
```

## 為什麼 agent 不能直接處理

備份內容是另一個 session 的未完成工作，收尾當下無法判斷它是否已結束、內容是否完整，由我代為併入 master 可能發布半成品。

## 建議下一步

由 snq-auto-verification 的原 session（或使用者）檢查兩個備份分支：內容完整就 cherry-pick 到 master 發布。之後用 `git-sync-branches` 確認三層一致，再依 `branch-absorb.py` 結果刪除或以 bundle 關閉這兩個備份分支。
