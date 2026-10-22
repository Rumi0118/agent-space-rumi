---
status: todo
original_date: 2026-10-22
source: project-run todo-sgb-publish-recipe-leaves-local-clone-dirty-20261022 的 /gate-qa 第 1 輪 note
---

# 本次 item 的 verify-readme.ps1／verify-skill-diff.ps1 必須帶 -Root，驗收標準沒寫

## 觀察到的現象

- 兩支 verify 腳本沒有 -Root 會以缺參數錯誤 exit 1，Contract 第 12 至 14 條沒有寫這個參數；行為沒錯，但依標準字面直接執行會失敗。

## 讓問題不再出現的方向（待 Plan 決定）

- 讓 Contract 範本或 verify 腳本預設 -Root 為 repo 根，或要求標準寫明呼叫命令。
