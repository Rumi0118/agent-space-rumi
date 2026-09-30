# `wiki-save` 資產的部署層（commands/wiki-save.md）與治理層（skills/wiki-save/SKILL.md）版本不同步

## 現象

2026-09-30 執行 `/close-check-rumi` 過程中，兩次呼叫 `wiki-save` skill 得到不同內容：

- 第一次（Layer 1 wiki-save）：載入到的內容明確說明 repo root 是 `agent-workspace`
  （三庫分割後拓樸），不寫死 backend 路徑。
- 第二次（Layer 2 wiki-save，透過 Skill 工具呼叫 `/wiki-save` 這個 command）：載入到的
  command body 仍寫死 `Repo root: /home/jenkins/claude-skills`（分割前的舊拓樸）與
  backend 路徑 `C:\Users\User\.claude\tools\synology-git-backend\synology-git-backend.ps1`
  （注意帳號名 `User` 而非 `Synology`、資料夾 `tools` 而非 `skills`，這兩點看起來本身就是錯的，
  不只是拓樸過期）。

進一步核對本機 `C:\Users\Synology\.claude\agent-framework` clone，發現裡面確實有一份 **staged
但尚未 commit** 的重寫（`commands/wiki-save.md`、`skills/wiki-save/{README,SKILL,USER-PROMPT}.md`、
manifest 新增項目），commit 意圖是「wiki-save: rewrite as asset-set-compliant skill on
agent-workspace topology (C2)」——這份重寫正是要修正上述落差，但還沒真的 commit/push，所以
目前實際生效（部署層）的 `commands/wiki-save.md` 仍是舊版錯誤路徑。

## 為什麼 Claude 不能直接處理

1. 這份 staged 內容不是本 session 寫的，不清楚是否完整、是否經過驗證測試——不應該未經確認就
   直接幫忙 commit 別人／別的 session 未完成的工作。
2. `wiki-save` 是共用治理資產，其正式修改理論上也要走治理流程（`asset-set` 等），不是單純本機
   `git commit` 就能定案。

## 建議下一步

使用者確認這份 staged 重寫內容是否已完整可用；若可用，走正式治理流程 commit/push 並更新四台機器
的部署；若不完整，決定由誰接手完成。完成後，個人 wiki 的 `[[wiki-save]]` 條目也應該補記這次
「部署層與治理層版本可能不同步」的踩雷。
