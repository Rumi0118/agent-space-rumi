---
name: feedback-askuserquestion-plain-language
description: AskUserQuestion 選項/問題文字必須簡短貼近使用者語言，不能塞術語堆疊
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 6941fa0a-6b20-4b91-85d1-454545a69f4b
  modified: 2026-09-05T04:21:23.913Z
---

AskUserQuestion 的 question/option 文字要簡短、口語，不要塞大量技術術語堆疊成一段長文（例如把 schema、race condition、transcript_path 內部細節一次全塞進選項描述）。

**Why**：使用者明確回饋「你的字很多而且很多沒有貼近使用者語言，看不懂你想要表達什麼」——連續兩輪問題因為選項描述過長、術語過密，使用者無法快速抓到重點以致答非所問（誤答了不對應的欄位）。

**How to apply**：先用 1-2 句大白話講清楚「現在卡在什麼問題、有哪幾條路」，再進 AskUserQuestion；選項 label/description 控制在一句話內，避免流水帳式列出多個技術條件。與 [[cp-keyword-match-user-friction]] 同類——都是「別逼使用者為了搞懂我的措辭而重讀第二次」。
