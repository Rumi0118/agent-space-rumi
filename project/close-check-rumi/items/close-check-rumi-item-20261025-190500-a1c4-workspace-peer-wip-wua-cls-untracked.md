# agent-workspace 的 NAS 工作區有他人 session 未提交的 wua-cls 內容，本輪未同步

## 現象
- 2026-10-25 close-check-rumi 步驟 2，`/home/jenkins/agent-workspace` 的 `git status` 有 `asset-maintain/project-running-maintain/STATE.md`（已修改）與 `synocam/synocam-web-ui-autotest/delegate/wua-cls-ccr-*/`（多個未追蹤的 task 目錄，含 `check.sh`、`input/`、`task.md`，`out/` 最後修改約 18:28）共約 49 個路徑。
- 判斷依據：近期 mtime、目錄名是本地佇列 task、`git log` 查不到對應 commit，作者 session 是否結束無法確認，依規則視為「可能還在寫」，不 commit、不 stash、不 `pull --rebase`。本 session 只用 `write-commit -IgnoreNoise` 發布 3 篇自己的 wiki inbox 筆記（13648886、6f2d882a、79fdd378）。
- agent-workspace 本輪以「有他人 WIP，未完全同步」計。

```reverify
check: nas ls /home/jenkins/agent-workspace/synocam/synocam-web-ui-autotest/delegate/wua-cls-ccr-004000
still-true-if: exit0
```

## 為什麼 agent 不能直接處理
- 這批檔案不是本 session 寫的，也無法證明作者 session 已結束、內容完整；commit 可能把半寫入內容發布，stash／checkout 可能毀掉他人工作。

## 建議下一步
- 確認 wua-cls 佇列 task 的來源 session 已結束後，由該專案（synocam-web-ui-autotest）自己回收或清掉；回收後這些路徑消失，本 item 的檢查會轉為 RESOLVED。
- `project-running-maintain/STATE.md` 的修改同理，由持有者提交。
