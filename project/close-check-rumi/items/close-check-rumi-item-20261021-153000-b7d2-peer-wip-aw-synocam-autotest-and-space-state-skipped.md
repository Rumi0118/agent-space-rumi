# 2026-10-21 close-check-rumi：agent-workspace 與 agent-space-rumi 他人未提交內容跳過，兩 repo 未完全同步

## 現象
步驟 2 檢查 NAS 端工作樹：
- agent-workspace（HEAD `fac53973`，等於 origin/master）有 24 個未提交檔案，全在 `synocam/synocam-web-ui-autotest/` 下，最後修改 11:24:25（檢查時 11:33）；NAS 上 docker 容器 `cam_debug_master`、`test_master-test_master-1` 運行中，判斷為 synocam 自動測試仍在產出。
- agent-space-rumi（HEAD `f3e53db`）有 `project/close-check-rumi/STATE.md`、`project/synology-agent-script-maintain/STATE.md` 各一行索引新增（10:20:08），未追蹤檔 `close-check-rumi-item-20261021-102000-d5f1-aw-wip-local-diverged-framework-dirty-install-refused.md`、`todo-claude-allow-click-add-button-image-script-20261021.md`（10:11），以及 `skill/close-check-rumi-scan/script/__pycache__/`。這些是較早 session 未完成的收尾，與目前更晚的 close-check-rumi 提交無對應。
兩 repo 本輪以「有他人 WIP，未完全同步」計。因 `close-check-rumi/STATE.md` 含他人未提交修改，本輪新增的兩筆 item 只 commit 了 item 檔本身，STATE.md 索引列未補（`check-state-items-consistency.ps1 -FixOrphan` 會寫入該檔，不能在不帶走他人修改的前提下單獨 commit）。

```reverify
check: git -C /home/jenkins/agent-space-rumi status --short
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理
規則是別的 session 可能還在寫的檔案一律不 commit、不 stash、不 reset。agent-workspace 那批有活躍 docker 執行，必為進行中；agent-space-rumi 那批雖已超過一小時沒動，但歸屬與完整性無法由 git log 或 STATE 對應確認，判定不到視為可能還在寫。

## 建議下一步
1. synocam 測試跑完後，由持有該 run 的 session 或使用者決定哪些成品（log、截圖、報告）要 commit、哪些屬大型暫存應清掉；agent-workspace 在那之前不做同步動作。
2. agent-space-rumi：確認兩份 STATE.md 的新增列與 d5f1、`todo-claude-allow-click-add-button-image-script-20261021.md` 兩個 item 是否仍需要；需要就由原 session 或下一輪 close-check-rumi 補 commit，並順便補本輪兩筆新 item（`...-a8c1-...`、`...-b7d2-...`）的 STATE.md 索引列；不需要就封存。`__pycache__` 加入 ignore 或刪除。
