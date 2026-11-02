---
name: feedback-simply-check-no-intermediate-churn
description: 寫規則/裁示紀錄時套 simply-check 精神：只寫有 SPEC 或使用者原話出處的內容，不自加推論/限定/例外；不在中間產物反覆打轉
metadata:
  node_type: memory
  type: feedback
  originSessionId: d7c04d40-1e35-4bd8-928f-f6900d8ac32c
  modified: 2026-11-01T15:49:33.542Z
---

寫 DECISION／item／規則類紀錄時，每條限制或描述都要指得出出處（SPEC 章節或使用者原話），不自加推論、限定（如「比照套用」「不作先例」）或例外；第一次就寫對，不要靠驗收 subagent 一輪輪抓再改。

**Why:** 2026-11-01 synocam-web-ui-autotest D021 紀錄因自加推論被 subagent 連判 Major 三輪；使用者給 `agent-framework/commands/simply-check.md` 並說「你在處理的時候記得這些要求」「不要一直在中間產物打轉」。

**How to apply:** 裁示紀錄本文只寫使用者原話與事實證據；真有不同讀法就留一行「待使用者裁示」而不是自己詮釋。驗收依 [[simply-check]]：fresh 唯讀 subagent 只給位置，原文回報；FAIL 依「刪掉無出處的部分」一次修完，不加新機制補洞。
