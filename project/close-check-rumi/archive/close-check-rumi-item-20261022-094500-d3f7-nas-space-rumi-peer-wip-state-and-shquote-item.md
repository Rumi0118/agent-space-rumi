# NAS agent-space-rumi 有他人 WIP 未同步（synology-agent-script-maintain 的 STATE.md、shquote item、新 todo item）

## 現象
- 2026-10-22 09:42 `/close-check-rumi` 步驟 2：NAS `/home/jenkins/agent-space-rumi` 的 `git status` 顯示 `M project/synology-agent-script-maintain/STATE.md`、`M project/synology-agent-script-maintain/items/todo-sgb-verify-published-shquote-closure-20261021.md`、`?? project/synology-agent-script-maintain/items/todo-state-pending-rows-outside-pending-table-20261022.md`（另有 `skill/close-check-rumi-scan/script/__pycache__/`，見 c4e8 item）。本機 clone 同樣出現前兩個檔案的未提交異動，mtime 為 09:42:03，距檢查時僅約 10 秒。內容為 `/auto-project-run` 第 7 輪新增的 todo 索引列（STATE 標題計數 43 -> 44）與 shquote item 的追加段落。
- 判斷依據：mtime 近期、內容像是半途寫入、歸屬 session 無法在 git log 對應到已結束，依「判不準視為可能還在寫」的規則一律跳過。三層 HEAD 本身一致（f33e284），未同步的只有這批 WIP。

```reverify
check: nas git -C /home/jenkins/agent-space-rumi status --short
still-true-if: contains todo-state-pending-rows-outside-pending-table-20261022
```

## 為什麼 agent 不能直接處理
- 檔案歸屬是別的 session（`/auto-project-run`），它可能還在寫；此時 commit 或 checkout 會截斷它的內容，規則禁止碰。

## 建議下一步
- 該 session 結束後，在 NAS 端以 `git commit --only` 只提交這三個檔案並 push，再把本機 clone 以 `fetch` + `merge --ff-only` 對齊。下一輪 `/close-check-rumi` 重驗時若 status 已乾淨，本 item 自動判 RESOLVED 並封存。
