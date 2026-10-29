---
name: cleanup-decision-default-delete-or-archive-move
description: 清理本機檔案/資料夾時的預設判斷原則——確定無用才刪除，刪除有疑慮就改搬移後壓縮，不必每次先問使用者
metadata:
  node_type: memory
  type: feedback
  originSessionId: 72152f98-7c14-4fb3-a3a7-1895891088ed
  modified: 2026-10-01T06:46:01.446Z
---

處理「這個本機檔案/資料夾還要不要留」這類清理決策時，預設原則：
- 能確定真的用不到（零價值、無人依賴）→ 直接刪除。
- 刪除這件事本身有疑慮（不確定是否仍被排程工作/其他 session/未來計畫引用，或單純無法百分之百確認零價值）→ 不要直接刪，也不要為了這個疑慮停下來問使用者，改用「搬移後壓縮」（archive-move：壓縮→搬到 NAS 網路分享→雜湊核對→核對通過才清空本機）處理。

**Why:** 使用者在 close-check-rumi item-7（`claude-skills-cleanup-20260911`，833M 舊資料夾）這類「無法單靠檔案系統判斷價值」的案例後明確給出這條通用前提：「用不到的可以刪除，刪除有疑慮的改成搬移後壓縮，依照這個前提運作就可以了，剛剛那個就是刪除有疑慮，那我們就搬移後壓縮」。這把「刪除有疑慮」的狀況從「停下來問使用者」改成「有一個明確的預設動作可以直接執行」，降低不必要的詢問次數。搬移後壓縮的安全網是雜湊核對（核對失敗兩者皆保留），不是使用者逐案核准。

**How to apply:** 遇到 close-check-rumi 或任何清理類待辦時，先依既有規則判斷是否為「確定零價值」；若不是但也沒有更進一步的理由（排程/其他 session/計畫引用）可以直接問出答案，就視為「刪除有疑慮」，直接用 [[synology-agent-script]] 的 `archive-move` action 處理，不必開 AskUserQuestion。相關：[[feedback_dont_frame_move_as_deletion]]（搬移後本機不留副本是語意自帶結果，不要用「刪除」框架描述）、[[feedback_close_intent4_archive_then_delete_local]]（/close Intent4 情境下類似的「有價值就封存」預設）。
