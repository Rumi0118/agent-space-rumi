# todo：`synology-git-backend.ps1` 三個部署點動作清單（ValidateSet）互相落後，需同步

## 來源

`/close-check-rumi` 2026-10-02 本輪（`C:\Users\User\...` 這台機器）步驟 1 掃描發現，依其「Intent 2
中不需要 LLM 介入的固定動作」規則記錄於此，不等使用者回覆。

## 現象

`synology-git-backend.ps1` 目前有三個實體部署點：

1. `C:\Users\User\.claude\tools\synology-git-backend\synology-git-backend.ps1`（本機非 git 管控
   執行副本）—— `ValidateSet`：`status,read,write,list,remove,move,publish,describe,rev-parse,
   diff-paths,find,grep,log,archive-plan,revert-and-sync,push-files,remove-commit`（17 動作）。
2. `C:\Users\User\.claude\agent-space-rumi\skill\synology-git-backend\synology-git-backend.ps1`
   （governed agent-space-rumi 副本）—— `ValidateSet`：`status,read,write,list,remove,publish,
   describe,rev-parse,diff-paths,find,grep,log,archive-plan,revert-and-sync,push-files,
   verify-published,delete-branch,write-commit,remove-commit`（19 動作）。
3. `06-utils/claude-tools/synology-git-backend.ps1`（第三個部署點，本輪未核對其 ValidateSet）。

副本 1 相對副本 2 缺少 `verify-published`／`write-commit`／`delete-branch` 三個動作；副本 2 相對副本
1 缺少 `move`。兩者皆有 `log`（2026-10-02 稍早已依核准計畫新增，用於查證 item 42）。

## 為什麼是「不需要 LLM 介入的固定動作」

純粹是把 governed 副本已存在的動作實作（`verify-published`/`write-commit`/`delete-branch`/`move`）
複製到落後的副本，使三份部署點的 `ValidateSet` 與 switch-case 實作一致；不涉及設計判斷或新能力，
屬機械化同步動作。

## 建議下一步

1. 以 governed 副本（`agent-space-rumi/skill/synology-git-backend/synology-git-backend.ps1`）為
   基準，核對三個部署點的 `ValidateSet` 清單與對應 switch-case 實作，列出逐一差異。
2. 依 asset-set 既定流程（此資產修改需經 asset-governance，即先前 USER-PROMPT.md v1.6.1 已記載的
   規則）補齊缺少的動作到落後副本；本機非 git 管控執行副本（副本 1）同步更新後，記得同步其實際
   執行時所在路徑，不只改 governed 副本。
3. 完成後三處版本號（header／`describe` 輸出／SKILL.md frontmatter）依既定慣例一併 bump 並確認
   一致。
