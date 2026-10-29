---
name: feedback-local-queue-dispatch-scan-all-items
description: /auto-project-run 步驟 4 與 /local-item：逐項掃所有待辦 item、預設交本地 AI；判斷與切也交本地 AI，Claude 只檢查；不得以「只有幾行」不切；先想既有機制
metadata:
  node_type: memory
  type: feedback
  originSessionId: 1e5d71a4-3856-45d2-b089-3ac7b222efcc
  modified: 2026-10-22T17:24:01.919Z
---

本地佇列分派時：
- 步驟 4 要逐項掃描「所有」待辦 item，不是只看已有 `## 本地佇列` 段的；預設交給本地 AI。
- 「這項能不能上佇列、怎麼切」也交本地 AI 做（ts-cls-* 分類 task → 第二階段寫 task 目錄），Claude 只做逐列檢查與驗收。這和全域 CLAUDE.md「不上佇列：判斷該不該上佇列」衝突，使用者 2026-10-23 的裁示優先；CLAUDE.md 改不改由使用者決定。
- 不得以「只有幾行」「省下的不抵維護成本」為由不切。
- 提方案前先想既有機制（例如統計 2000 列問題 → 既有封存機制），不要另起一套。
- 每次都認真做，不是使用者生氣了才做完整。分派／驗收／封存三個機制 item 在 token-saving（[[local-queue]]）。

- 規劃機制時：檢查本身有用就保留，但要做成本地 AI 寫的腳本、自動跑；不能變成 Claude 每次手做的步驟（使用者：「不是不好 / 問題是都你在做」）。item 要短，不寫長篇規劃。
- 驗收看實際產出內容（腳本、分類表本身），不是只看 PASS／FAIL。

**Why:** 2026-10-22 兩輪 20 個待辦只切出三個小項目，使用者說「你的行為快要信用破產了」「不要只是這次我生氣了才認真做」。

**How to apply:** 每次 /auto-project-run 步驟 4 或 /local-item，先跑 worker-ctl status（沒在跑就 start），再對每個待辦 item 確認有分類 task 或本地佇列段；「都沒有」的列數必須為 0，例外只限使用者裁示暫緩。
