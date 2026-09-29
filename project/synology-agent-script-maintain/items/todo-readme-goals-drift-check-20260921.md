---
status: todo
---

# 2026-09-21 新增待辦：資產改名／STATE.md 重整後，README.md「目標」節未同步更新的風險

- 本次（2026-09-21）修正 `synology-agent-script-maintain/README.md` 時發現：其「目標」節仍描述
  一個已失效的舊 CLI 整併計畫（`synology-git-tools` 成為唯一入口、`todo-sync`/`skills-manager`
  等整併項目），與本 session 全程實際使用的工具（`synology-git-backend`）及資產目前真實範疇
  （追蹤 `synology-agent-script` 維護待辦、與 `synology-git-backend` 的邊界協調）完全脫節，且
  這個落差已存在一段時間未被發現。
- 根因：資產改名（`synology-git-tools`→`synology-agent-workspace`→`synology-agent-script`）與
  `STATE.md` 內容演進時，沒有一個固定檢查點會回頭比對 `README.md`「目標」節是否仍準確。
- 建議（機械式檢查，不需要 LLM 介入判斷細節，只需執行）：每次對本專案做「資產改名」或
  「STATE.md 重大重整（如瘦身整理）」這類 done 項目時，順手用 grep 掃一次 `README.md` 是否含有
  已改名前的舊資產名稱（例如 `synology-git-tools`、`synology-agent-workspace`）或已退役工具名稱
  （`script-steward`、`skills-manager` 等），有命中就標記待覆核，不要求自動修正。
- 狀態：待評估是否要固化成腳本／checklist 項目，或維持人工每次改名時順手檢查。
