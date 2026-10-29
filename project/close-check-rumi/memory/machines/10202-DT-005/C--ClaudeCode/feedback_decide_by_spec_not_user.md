---
name: feedback-decide-by-spec-not-user
description: item 寫「需使用者裁示」的設計取捨，依 SPEC／核心文件自己決定，不要整批丟給使用者問
metadata:
  node_type: memory
  type: feedback
  originSessionId: f0f86cbb-a569-4f37-ae6d-5b8d308e3e3c
  modified: 2026-10-27T03:53:36.083Z
---

item 裡「需使用者裁示」的設計取捨（補不補測試、要不要包成 action、規則怎麼改），依 SPEC 與專案核心文件自己決定，不整批丟回給使用者問。原則：不減少該做的驗證，在這個前提下取最簡單的做法；遇到缺口先用現成工具。

**Why:** 2026-10-27 `/auto-project-run` 第 13 輪步驟 4 問了 4 題裁示，使用者對 4 題都回「依照 SPEC 處理」，並寫「不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩」「遇到缺口先自己走現成的工具，不把工作轉給使用者」。

**How to apply:** 只有 SPEC／核心文件真的沒寫到、而且會影響範圍或授權的事（例如移到哪個專案、刪不刪 item）才問使用者。其他情況直接決定，並在 item 裡寫明依據哪一節。
