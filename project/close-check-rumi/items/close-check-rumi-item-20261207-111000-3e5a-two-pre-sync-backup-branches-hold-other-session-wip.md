# 兩個 backup/pre-sync 備份分支存著另一個 session 尚未完成的 permission-lifecycle 與 stray-jsonl 工作

來源：/close-check-rumi 收尾（機器 10202-DT-005，2026-12-07）。歸屬：`backup/pre-sync-*` 分支屬本專案（command 步驟 6 歸屬規則）；內容的作者 session 為 synology-agent-script-maintain 旁的 permission-lifecycle merged-source 拆分與 stray-jsonl 其他機器待辦，次要歸屬見 [[synology-agent-script-maintain]]。

## 現象

步驟 3 對 agent-space-rumi 做三層對齊時，另一個併發 session 的未發布內容被存成兩個備份分支（三層皆 SYNCED，工作樹已乾淨），其餘四個舊備份分支經 branch-absorb 判 100% 已吸收，已三層刪除（無 bundle）：

- `backup/pre-sync-20261207-024849-clone`（tip 79d79ba2）：他人 dirty WIP 共 10 檔（permission-lifecycle merged-source 拆成 6 個 item、`audit-history-20261204` 封存、資料夾式 `todo-permission-lifecycle-audit-merged-source-20260925/item.md` 與 `_audit.log`〔`exec-20261204-pl-split COMPLETE`〕等），與 master 吸收率 52%。本機另有副本在 `C:\ClaudeCode\tmp\.trash\20261207\agent-space-rumi-<ts>\`。
- `backup/pre-sync-20261207-104943-clone-commits`（tip 490d04c0）：13 個本地獨有 commit（含 stray-jsonl 其他機器待辦的 Contract 與 handoff：c8731f24、84d092e3、05d5abd5、05099e54、78c917f9，及 "permission-lifecycle item: record gate round 1 (qa-16 no)"），吸收率 52%。

`git merge-tree --write-tree master <分支>` 對兩者皆乾淨（tree 38f3f4bb、019fb9bb），即可併入但尚未併。

```reverify
check: git -C C:/Users/User/.claude/agent-space-rumi branch --list backup/pre-sync-20261207-024849-clone
still-true-if: contains backup/pre-sync-20261207-024849-clone
check: git -C C:/Users/User/.claude/agent-space-rumi branch --list backup/pre-sync-20261207-104943-clone-commits
still-true-if: contains backup/pre-sync-20261207-104943-clone-commits
```

## 為什麼 agent 不能直接處理

內容是另一個 session 未完成的 Contract 與 gate 輪次（最新一筆為 gate round 1 的 qa-16 no），尚未 COMPLETE；收尾 agent 併入會替該 session 做它還沒完成的決定，也可能與其後續提交衝突。依 git-fix 步驟 9，進行中的分支只列入回報、不關閉。

## 建議下一步

原作者 session（或使用者指定者）完成該 Contract／gate 後，依序把 `…-024849-clone` 的 10 檔與 `…-104943-clone-commits` 的 13 個 commit 以 `git merge-tree` 驗證後 cherry-pick 或 rebase 到 master，經 `git-sync-upload-ahead` 發布，再用 wrapper `git-delete-branches` 三層刪除兩分支；之後 `reverify.py` 會自動標為 RESOLVED。
