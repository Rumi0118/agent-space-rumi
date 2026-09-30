# `agent-workspace` 的 script-maintain 待辦 publish 也被分類器擋下（`-IgnoreNoise`），需要使用者一次性授權

## 現象

依疊加規則 1（Intent 2 中不需要 LLM 介入的固定動作，加入待辦存到
`synology-agent-script-maintain`），本次已透過 `-Action push-files` 成功把新待辦項目
（4 個 host repo 狀態檢查可包腳本）與更新後的 `STATE.md` 寫進
`agent-workspace/personal/Rumi/synology-agent-script-maintain/`（遠端 working tree 已有這兩個檔，
尚未 commit）。

執行 `-Action publish` 時，該 repo 當下另外還有其他 session 的併發未提交內容（見
`close-check-rumi-item-4-host-repo-peer-inprogress`），publish-noise-guard 因此要求要嘛擴大
`-Paths`、要嘛 `-IgnoreNoise` 只 commit 自己這兩個檔。改用 `-IgnoreNoise` 時，被 Claude Code
自動模式的權限分類器以「Safety Bypass Flag」理由擋下——跟 `close-check-rumi-item-1` 是同一類
狀況（護欄擋下要停下來請使用者一次性授權，不能換路徑達成同樣效果），只是這次的觸發點是
`-IgnoreNoise` 這個旗標本身，不是 publish 動作整體。

## 目前狀態（半完成，需注意）

- 遠端 `agent-workspace` working tree 現在多了兩個**未 commit 的新增/修改檔**
  （`personal/Rumi/synology-agent-script-maintain/items/todo-4repo-host-status-loop.md` 新增、
  `personal/Rumi/synology-agent-script-maintain/STATE.md` 修改）——會讓下次
  `/close-check-rumi` 步驟 2 對這個 repo 回報 dirty，直到完成 commit。

## 需要使用者做的事

授權執行以下其中一步（任一方式皆可）：

1. 使用者自己在允許的權限模式下執行：
   ```bash
   ssh -p 23231 -i "C:\Users\Synology\.ssh\id_ed25519" root@rumi725p.synology.me \
     "cd /home/jenkins/agent-workspace && git add personal/Rumi/synology-agent-script-maintain/items/todo-4repo-host-status-loop.md personal/Rumi/synology-agent-script-maintain/STATE.md && git commit -m 'synology-agent-script-maintain: 記錄 close-check-rumi 四庫 status 檢查可包腳本' && git push"
   ```
2. 或使用者調整權限設定後，請下個 session 重新執行
   `synology-git-backend -Action publish -RemoteRoot /home/jenkins/agent-workspace -IgnoreNoise`
   （`-Paths` 同上兩個檔）完成同樣的 commit+push。

## 來源

2026-09-30 `/close-check-rumi` 執行時發現。
