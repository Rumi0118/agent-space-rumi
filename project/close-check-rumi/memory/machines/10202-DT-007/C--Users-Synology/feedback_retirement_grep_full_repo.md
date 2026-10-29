---
name: feedback-retirement-grep-full-repo
description: 退役 SKILL / 大批改名前必先 grep 整個 repo，不能只掃「有印象的」cross-ref 位置
metadata: 
  node_type: memory
  type: feedback
---

退役 SKILL、改名、廢除某資源前，**必先** `ssh <host> "cd <repo> && grep -rnE '<pattern>' --include='*.md'"` 掃全 repo，把所有引用列出來後再開 commit。不能只憑對話裡想到的位置估算範圍。

**Why**：2026-08-03 Task 1 退役 `synology-git-connection` + `synology-git-working-method` 時只列了 8 檔 11 處（憑對話上下文估的），實際 repo 有 12+ 額外位置沒清（asset-storage-path/SKILL.md + README.md + root README.md + qa-wiki-ai-notes 等）。使用者質疑「怎麼你會想要我指向 BACKEND」時同時發現 stale ref 到處都是，只好再一個 v2.2.1 patch 補漏（commit 240ae75，19 檔 106+/79-）。若第一次就完整掃就一次到位。

**How to apply**：任何「退役 X」/「改名 X → Y」/「移除舊機制」開頭的任務，第一個動作永遠是完整 grep，而非直接編輯已知位置。grep 結果分類：（a）living docs → 改；（b）historical narrative（PURPOSE 逐字引用、CHANGELOG 舊 entry）→ 不動；（c）教學型「原本 vs 改寫為」範例 → 通常保留當 before-state reference。分類完再開 commit 一次做完。