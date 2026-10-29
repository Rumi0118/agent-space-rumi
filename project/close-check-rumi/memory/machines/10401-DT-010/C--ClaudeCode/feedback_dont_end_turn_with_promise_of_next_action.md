---
name: feedback-dont-end-turn-with-promise-of-next-action
description: 回合結尾說「我接著做」卻沒有發出工具呼叫，等於停下；要做就同一回合直接呼叫
metadata:
  node_type: memory
  type: feedback
  originSessionId: cfde1836-a03a-469e-bea8-10061c0eeb01
  modified: 2026-10-08T05:27:33.190Z
---

不要用「我接著做 X」結束一個回合而沒有實際的 tool call。使用者曾質問「你現在停下來是基於哪一個規則敘述」（2026-10-08，project-run 處理 audit-log 待辦時）。

**Why:** 回合結束＝停止，沒有任何規則支持中途停下；使用者得多打一輪來催。
**How to apply:** 下一步已明確就直接發工具呼叫；真的要停（需使用者裁示、QA 達上限）才結束，並明說原因與落地檔案。
