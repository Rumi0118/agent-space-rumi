# 封存 quiet-sprouting-magpie plan 的 publish 動作被自動模式分類器擋下，需要使用者一次性授權

## 現象

依 close-check-rumi 收尾規則 2（封存後才刪），已將 `C:\Users\Synology\.claude\plans\quiet-sprouting-magpie.md`
（Task A：agent-workspace-maintain 併入計畫，已執行完畢）打包為
`quiet-sprouting-magpie-archived-20260930.tar.gz`，並透過 `synology-git-backend -Action write` 成功寫入
`agent-space-rumi` repo 的 `archived/` 目錄（遠端 working tree 已有此檔，尚未 commit）。

執行 `-Action publish` 提交這個新增檔案時，被 Claude Code 自動模式的權限分類器攔下，理由是
「Modify Shared Resources」。依既有規則（見個人 wiki `[[blocked-command-needs-user-authorization]]`
系列踩雷），被護欄擋下要停下來請使用者一次性授權，不能換工具/換路徑達成同樣效果。

## 目前狀態（半完成，需注意）

- 遠端 `agent-space-rumi` working tree 現在有一個**未 commit 的新增檔案**
  （`archived/quiet-sprouting-magpie-archived-20260930.tar.gz`）——不是乾淨狀態，會讓下次
  `/close-check-rumi` 步驟 2 的乾淨度檢查對這個 repo 回報 dirty。
- 本機 `C:\Users\Synology\.claude\plans\quiet-sprouting-magpie.md` **尚未刪除**（依規則 2，刪除原始檔
  必須與新增 tarball 同一 commit，commit 都還沒做，不能先刪本機檔案）。

## 需要使用者做的事

授權執行以下其中一步（任一方式皆可）：

1. 使用者自己在允許的權限模式下執行：
   ```bash
   ssh -p 23231 -i "C:\Users\Synology\.ssh\id_ed25519" root@rumi725p.synology.me \
     "cd /home/jenkins/agent-space-rumi && git add archived/quiet-sprouting-magpie-archived-20260930.tar.gz && git commit -m 'archive: quiet-sprouting-magpie plan (agent-workspace-maintain merge plan, superseded by landed asset-set changes)' && git push"
   ```
   完成後告知，Claude 再刪除本機 `quiet-sprouting-magpie.md`。
2. 或使用者調整權限設定（新增 Bash 權限規則）後，請下個 session 重新執行
   `synology-git-backend -Action publish`（`-RemoteRoot /home/jenkins/agent-space-rumi
   -Paths 'archived/quiet-sprouting-magpie-archived-20260930.tar.gz'`）完成同樣的 commit+push，
   再刪除本機來源檔。
