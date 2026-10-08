# agent-workspace NAS 有他人 WIP 未同步（本輪跳過，2026-10-08 20:30）

## 現象
- NAS `/home/jenkins/agent-workspace` 工作區（HEAD `a294122e`）有未提交異動：`asset-maintain/agent-workspace-maintain/items/todo-framework-install-dirty-wiki-save-conflict.md` → `archive/done-framework-install-dirty-wiki-save-conflict.md` 的已暫存 rename（RM），加上對該檔未暫存的 4 行「2026-10-08 結案核實（/project-run）」附註；封存檔 mtime 2026-10-08 20:22:00，檢查時間 20:26，僅相隔 4 分鐘。
- 判斷依據：mtime 極近、`git log` / STATE 尚無對應結案記錄，無法證明作者 session 已結束且內容完整，依規則視為「可能還在寫」，本 session 不 commit／stash／reset。該 repo 本輪以「有他人 WIP，未完全同步」計；其餘部分（本地 clone 與上游）未受影響。
- 同時存在的既有項目 `d5f2`（synology-office/workplus 未追蹤檔）在本次檢查時 `git status` 已不再列為未追蹤，其餘歸屬仍待確認。

重驗方式：`ssh -p 23231 root@rumi725p.synology.me 'cd /home/jenkins/agent-workspace && git status --short'` 是否已無上述 RM 項；`git log -1 --format=%h` 是否已超過 `a294122e` 且含該結案 commit。

## 為什麼 agent 不能直接處理
- 該異動屬另一 session 進行中的結案流程，貿然 commit 可能發布半寫入內容，stash/reset 會破壞對方狀態；本 command 規定他人併發未提交內容一律不碰。

## 建議下一步
- 下次任一 session 開始時先跑上述重驗指令；若 RM 仍在且 mtime 已久（數小時以上、無任何 session 活動），在 NAS 端以 `git commit -m <msg> --only -- <該兩路徑>` 發布並 push，再把本檔封存。若已被作者 commit，直接依重驗方式封存本 item。

## 已解決（2026-10-08，close-check-rumi 步驟 5 重驗）
- NAS agent-workspace `git status --porcelain` 為空；結案檔已於 `b7c9f929` 入庫；HEAD `285c0f8e`，較 `a294122e` 多 13 個 commit。現象不成立，自行封存。
