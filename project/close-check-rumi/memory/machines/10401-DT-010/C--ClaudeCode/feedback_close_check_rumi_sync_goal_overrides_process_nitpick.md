---
name: feedback_close_check_rumi_sync_goal_overrides_process_nitpick
description: close-check-rumi 待裁示項目若核心疑慮是「過程/機制有瑕疵但最終狀態正確」，使用者裁示標準是「四個 repo 三層完全同步」目標有無達成，不深究過程
metadata:
  node_type: memory
  type: feedback
  originSessionId: cbd60ae2-3186-44b6-bef2-068c9281699a
  modified: 2026-10-01T10:16:48.353Z
---

close-check-rumi 專案累積的「待使用者裁示」項目中，若爭點是**過程面**（例如 commit 不小心夾帶別人的異動、governed script 路徑被擋但裸 SSH 路徑意外沒被擋）而非**最終狀態是否正確**，使用者的裁示標準固定是：只要 `/close-check-rumi` 步驟 2「四個 repo 的三層完全同步」這個目標有達成，過程中的瑕疵/矛盾就不需要進一步修復或深究根因，直接標記已解決即可。

**Why**：2026-10-01 同一次對話中，使用者對 [[item 15]]（`fe8c65b` 誤夾帶別的 session 的 2 個 rename）與 [[item 17]]（governed script 路徑被擋、裸 SSH 路徑卻沒被擋，4 個 commit 需不需要追認）給出完全相同的回答：「# /close-check-rumi ## 2. 四個 repo 的三層完全同步 / 有達成這個目標就可以了」——用同一句話連續裁示兩個不同性質的項目，顯示這是一個通用判準，不是針對單一項目的個案回答。

**How to apply**：往後 `/close-check-rumi` 待裁示清單中，凡是「過程有瑕疵／不一致，但不影響四個 repo 最終同步狀態」這類項目，可以先用「四 repo 三層同步是否已達成」當判準草擬解決方案（傾向標記已解決、內容維持現狀），再視情況跟使用者確認，不必每次都從零開始逐條細問。但如果爭點本身就是「最終狀態是否正確」（例如 [[close-check-rumi-item-18-state-md-stash-conflict-corruption]] 的內容是否已損毀、agent-knowledge 側檔案該不該刪），這個判準不適用，仍需個別裁示。
