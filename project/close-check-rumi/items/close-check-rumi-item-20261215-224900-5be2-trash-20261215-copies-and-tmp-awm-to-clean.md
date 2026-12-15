# 2026-12-15 收尾留下的 .trash 複本與 tmp-awm 暫存待清理

來源：/close-check-rumi 收尾（2026-12-15，機器 User 帳號）。歸屬：本機暫存、`.trash` 待清理，本專案。

## 現象

```reverify
check: ls C:/ClaudeCode/tmp/.trash/20261215
still-true-if: nonempty
```

`C:\ClaudeCode\tmp\.trash\20261215\` 目前有：

1. `agent-framework-20261215-143530`、`agent-workspace-20261215-143555`、`agent-space-rumi-20261215-144337`：三個 repo 對齊前的檔案原樣複本。內容已在對應的 `backup/pre-sync-*` 分支（見 `[[close-check-rumi-item-20261215-224800-a7c3-pre-sync-backup-branches-others-wip]]`），複本是備份分支的重複。
2. `tmp-awm`：先前 agent-workspace-maintain 修 SPEC 時的暫存（amend 腳本、答覆文字），成果已發布為 `4735e6ec`。收尾時用 `mv` 搬入，路徑很深，搬移在背景跑得很慢。

## 為什麼 agent 不能直接處理

`.trash` 有 hook 擋 `rm -rf`，且複本要等備份分支被原 session 確認吸收後才算零價值；在那之前不刪，也不問使用者，依既定做法留在 `.trash`。

## 建議下一步

備份分支處理完（見上面連結的 item）後，用 `synology-agent-script` 的 `archive-move` 把 `.trash/20261215` 壓縮搬走，再清空本機。
