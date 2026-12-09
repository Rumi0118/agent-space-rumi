# C:\tmp 的 dp* 工作暫存殘留與 todo-archive-source-exports 過期的 State Tracker 列

來源：/close-check-rumi 收尾（機器 10202-DT-007，2026-12-09，session：/project-run 依序處理剩下的四個 item，專案 svs/surveillance-device-pack-camera-verify）。歸屬：本機暫存／`.trash` 待清理屬本專案（command 步驟 6 歸屬規則）。

## 現象

1. 本 session 已把 `C:\tmp\dp3`～`dp7`、`dp6pub`、`dp8pub2`～`dp8pub12`（`dp8pub8` 除外）、`dp8chk_*`、`dp_all.txt` 搬進 `C:\ClaudeCode\tmp\.trash\20261209\c-tmp\`。`C:\tmp` 仍留有：`dp8`（四個 item 的工作複本，專案驗收腳本以 `C:/tmp/dp8` 為參數）、`dp8gate`、`dp8hist`、`dp8pub`、`dp8pub8`（發布 log，`verified:true` 的證據）、`dp8ref`、`dpchat`、`dpdoc2`、`dpfresh`、`dpfresh_map.json`、`dpfresh_msg.txt`、`dpintro`、`dpproj2`、`dpproj2$f.md`、`dpproj2$f.md.basehash`、`dpstate_new.txt`、`dpup`、`dp_cap.txt`、`dp_ic.txt`、`dp_rd.txt`。內容都已發布到 agent-workspace（最新發布 commit `a8df3ad4`），但其中 `dp8` 仍被專案驗收腳本引用，不能在確認該專案不再重跑驗收前搬走，其餘未逐一確認是否仍被其他 session 使用。
2. `C:\tmp\dp8\items\todo-archive-source-exports\item.md` 的 State Tracker 2026-12-09 列仍寫「標準 4 未成立」，實際上 `C:\tmp\dpdoc\`、`C:\tmp\dpproj\` 已搬進 `.trash\20261209`，`check-src-cleanup.sh` 已 exit 0。該 item 已過 Contract 審核（hash `4e5bdb9a2d04d179`），改它屬治理檔異動。

```reverify
check: ls -d C:/tmp/dp8
still-true-if: exit0
```

## 為什麼 agent 不能直接處理

收尾 agent 無法確認 `dp8` 以外的目錄是否仍被其他 session 或排程引用（規則 3：無法確認零價值不得直接刪）；`dp8` 本身仍是驗收腳本的輸入。State Tracker 列的更新要走 asset-set + execute-division 治理流程，收尾中不直接改。

## 建議下一步

下個 session：先確認 svs/surveillance-device-pack-camera-verify 不再需要重跑驗收，再把 `C:\tmp\dp*` 剩餘項目 `mv` 到 `C:\ClaudeCode\tmp\.trash\<當日>\c-tmp\`（被占用就用 `synology-agent-script` 的 `archive-move`）；同時透過 /project-run 對該專案把 `todo-archive-source-exports` 的 State Tracker 補成「標準 1 到 4 皆 GREEN（`check-src-cleanup.sh` exit 0，2026-12-09）」。完成後 `reverify.py` 會自動標為 RESOLVED。
