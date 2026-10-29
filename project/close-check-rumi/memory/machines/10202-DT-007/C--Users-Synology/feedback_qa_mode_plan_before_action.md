---
name: feedback-qa-mode-plan-before-action
description: QA mode 啟用時，任何 non-trivial 動作前必先給 QA 三段式（下一步/暴露假設/預期結果與驗證）等使用者背書，不直接動手
metadata: 
  node_type: memory
  type: feedback
  originSessionId: beb620ec-6048-409a-ad95-84256f47c55a
  modified: 2026-08-06T17:54:31.998Z
---

QA mode 啟用時（本 session 為預設），動任何 SKILL 更新／多步驟工作／有可能撞既有狀態的 Edit／破壞性 push 之前，**必先給 QA 三段式**：
1. 下一步動作（做什麼）
2. 暴露的假設（我基於什麼判斷；哪些可能是錯的）
3. 預期結果與驗證（怎麼確認做對）

等使用者背書再動手。

**Why**：2026-08-07 session 使用者兩次點名「你是不是又偷偷忽略 QA MODE 了」「明明設定開 SESSION 就開 QA MODE」——第一次是我直接對 CHANGELOG 動手（沒先給計畫），撞 String not found；第二次是我對 todo-management frontmatter 直接改 v2.4.1（跳過驗證假設）。兩次都是「先動手、後解釋」，且都是我在中途未主動採用 QA 格式。使用者為此在 CLAUDE.md 設定 session-boot 自動啟用 qa-execution-mode。

**How to apply**：
- 對本 session 有效範圍：CLAUDE.md 已 boot 啟用 qa-execution-mode → 每個 non-trivial 動作前必給 QA 三段式
- 「non-trivial」判準：任何動 SKILL/script/git/MEMORY/multi-step edit 的動作。不確定 trivial → 假設是 non-trivial
- 撞 tool error（Edit String not found / PowerShell parse fail / git rejection 等）時，回應**先給 QA 假設段**（我原本假設是什麼、為何會撞、真實狀況可能是什麼），再動下一步
- 相關 SKILL：`qa-execution-mode`（權威定義）；本 memory 記錄本 session 具體失誤模式，供未來 audit
