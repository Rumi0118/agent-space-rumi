---
name: verify-own-prior-turn-citations-not-just-subagent-claims
description: 自己前幾輪寫的「已完成／已在某處落地」敘述，也可能是誤引或幻覺，需回頭追溯原始文字＋獨立查證，不能只因為是自己講過的話就當作既定事實照抄
metadata:
  node_type: memory
  type: feedback
  originSessionId: bc25a820-7e56-42fd-a880-22bf4f8d7641
  modified: 2026-09-30T12:12:14.898Z
---

在 `project-running-maintain` 的 `done-project-run-scope-triage-step.md` 補記四中，自己先前寫下「本項設計/落地工作已在補記三完成（commit `49c10ac`）」，但補記三的原始文字其實明寫「交由 [[todo-project-run-retirement-implementation]] Task 5 落地執行」，commit `49c10ac` 實際上屬於那個項目，不是本項自己的產物。這個誤引直到使用者直接質疑「結果你只改了名字，裡面的東西到底做完了沒」才被戳破——若使用者沒追問，這個錯誤引用會被視為既定事實留在治理檔案裡。

**Why**：[[verify-subagent-spawn-claims]] 記錄的是「不能信background/跨機 agent 的自述」，但這次破綻來自**同一個 session 裡自己前幾輪的敘述**——沒有背景 agent，沒有幻覺 task id，純粹是引用鏈路（A 項目補記引用到 B 項目的 commit）在轉述時被自己簡化/記錯，而後續輪次又直接沿用了這個錯誤簡化版本，沒有回頭對照原始文字。這比對「別人」的自述保持懷疑更難防，因為自己會傾向信任「我剛剛才寫的東西」。

**How to apply**：
- 使用者要求「驗證某件事到底做完了沒」時，不要用自己上一輪的摘要／結論當答案來源，一律回頭讀被引用檔案的**原始文字**（不是自己對它的轉述），逐字確認引用鏈路的每一環。
- 特別是寫入治理檔案（`done-*.md`／SKILL.md 等會被後續 session 當作事實引用的地方）的「已完成」「已落地」類敘述，落筆前先確認這句話的每個具體指涉（commit hash、項目 slug、檔案路徑）都能獨立追溯到主要來源，而不是延續前幾輪已經簡化過的版本。
- 發現自己的舊敘述有誤引時，不要直接覆蓋，改用「**更正（原文誤引）**」這類透明標註方式說明錯在哪、如何查證出來、正確版本是什麼，讓後續讀者看得懂修正的軌跡（本次做法：`agent-workspace` commit `f2150ab`）。
