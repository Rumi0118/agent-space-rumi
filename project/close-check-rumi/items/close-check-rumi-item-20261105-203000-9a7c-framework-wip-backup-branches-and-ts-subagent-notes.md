# agent-framework 2026-11-05 的 local-queue WIP 備份分支、token-saving 子 agent 觀察與已搬走的 apr-ts 暫存目錄，需人工決定去留

## 現象

2026-11-05 /close-check-rumi 步驟 3 對 agent-framework 對齊三層時：

- 本機 clone 有 13 個 local-queue／local-ai-delegate／local-project-run 的未提交 WIP，已備份到 `backup/pre-sync-20261105-084126-clone`（91bea8d）與 `backup/pre-sync-20261105-164024`，兩者都已推上游。忽略換行差異後，多數檔案比上游舊，只有 4 個檔案真有差異（7 行新增、29 行刪除），是否有值得併入上游的內容未逐行判斷。WIP 副本另放在 `C:\ClaudeCode\tmp\.trash\20261105\agent-framework-20261105-084126` 與 `~/.claude/tmp-gitfix-20261105/`。
- 本輪 token-saving 子 agent 回報的兩個觀察：token-saving 專案 `STATE.md` 有一列 `README | README` 的索引列；`delegate/ts-cut-*/input/shape.md` 的複本沒有 R1–R8 規則。其餘 TS FAIL 屬 `todo-token-saving-check-round2-findings-20261105`。
- `C:\ClaudeCode\apr-ts-20261102` 已不存在於本機（archive-move 已清空來源），但本 session 沒有親眼驗證 NAS 網路分享上的 tarball 雜湊。

```reverify
manual: 備份分支部分已不成立（2026-11-27 重驗：agent-framework 已無 backup/pre-sync-20261105-084126-clone 與 -164024）；其餘兩項（token-saving 子 agent 觀察、apr-ts-20261102 tarball 雜湊）需人工到 token-saving 專案與 NAS 分享查核
```

## 為什麼 agent 不能直接處理

判斷 4 個差異檔是否要併入上游，需要對照 local-queue 目前的設計意圖；備份分支屬「他人未發布內容」，刪除前要有人確認內容已無價值。子 agent 的兩個觀察落在其他專案的 governed 檔案，須走 asset-set／execute-division。tarball 的存在與雜湊要到 NAS 分享上查。

## 建議下一步

1. 在 agent-framework 以 `git diff origin/master backup/pre-sync-20261105-084126-clone -w --ignore-cr-at-eol` 看那 4 個檔案，有用的走 /asset-set + /execute-division 併入，沒用的刪備份分支（本地與 origin）。
2. 用 `synology-agent-script` 查 apr-ts-20261102 在 NAS 分享的 tarball 與雜湊；找不到就從 trash 或 NAS 端重做封存。
3. 把子 agent 的兩個觀察併進 `todo-token-saving-check-round2-findings-20261105`。

## 2026-11-27 重驗

- reverify 判 RESOLVED：`git branch --list` 已查無兩支備份分支（已在先前 /git-fix 以 branch-absorb 判定吸收後刪除）。
- 第 2、3 點（子 agent 觀察、tarball 雜湊）無法機械重驗，依收尾規則 3 保留；reverify block 改為 `manual:`，避免下輪再誤判可封存。
