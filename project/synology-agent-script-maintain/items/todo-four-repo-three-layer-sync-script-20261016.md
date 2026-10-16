# 待辦：四個 repo 三層同步檢查＋本機 ff 收斂包成固定腳本

**現象**：每次 /close-check-rumi 步驟 2 都重複手寫「ssh NAS 逐 repo 查 status／fetch／ahead-behind，再對本機 clone fetch＋merge --ff-only」，本輪也是；不需 LLM 判斷。
重驗方式：`ls ~/.claude/scripts/synology-git-backend/` 是否已有四 repo 同步檢查 action。

**為什麼 agent 不能直接處理**：新增腳本屬 governed asset 變更，需 /asset-set 流程與使用者裁示；本項只記錄固定動作存在。

**建議下一步**：在 synology-agent-script 新增 action，輸入 repo 清單，輸出每層 HEAD、ahead/behind、NAS 髒檔清單，本機純落後時自動 ff-only；push 仍由人判斷。
