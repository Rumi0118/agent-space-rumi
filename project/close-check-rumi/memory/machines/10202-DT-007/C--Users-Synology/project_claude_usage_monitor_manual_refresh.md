---
name: project-claude-usage-monitor-manual-refresh
description: claude-usage-monitor 專案的 Navigation 觸發模式改為手動 refresh，不做自動背景排程
metadata: 
  node_type: memory
  type: project
  originSessionId: 99c75612-aab0-4bb8-be32-60c8d8a3e86b
  modified: 2026-07-29T07:25:36.098Z
---

TECH_SPEC.md §5 Scheduler 原本設計是背景每 5 分鐘自動跑一次 Timer → Navigation → Capture → OCR → ... → Refresh Widget。2026-07-29 做 Task 010（Navigation Engine）實跑驗證時，navigate_to_usage() 需要真的用 SetCursorPos + mouse_event 接管滑鼠、點擊使用者當下正在用的 Claude Desktop 視窗（點帳號列 → 點 Usage）。

使用者在驗證過程中指出：這種背景自動擷取如果照排程跑，會不斷打斷、擾亂使用者正常使用電腦（滑鼠被搶走、視窗被點擊）。

**Why**：Navigation 目前的實作方式（真實 OS 層級滑鼠點擊，非模擬視窗訊息）天生就是視覺可見、會干擾使用者操作的動作，不像單純截圖那樣無感——這跟「背景自動排程」的假設直接衝突。

**How to apply**：
- Sprint 6（Task 021 Adaptive Auto Refresh 等）重新設計時，Navigation 觸發模式改為**手動**：桌面 Widget 平常顯示上次擷取的快取結果（可加「資料可能過期」的視覺提示/遮罩），使用者主動點擊 refresh 按鈕才觸發一次 navigate_to_usage() → capture → OCR 流程。
- `core::navigation::navigate_to_usage()`（Task 010 產出）本身不用重寫，它就是手動 refresh 按下去要呼叫的函式；改變的只是呼叫時機（使用者觸發 vs. Timer 自動觸發），不是函式本身的邏輯。
- 若之後真的要做背景自動更新，需要先解決「如何在不搶走使用者滑鼠/焦點的情況下取得 Usage 資料」這個更大的問題（目前沒有非侵入式的替代方案，因為 Claude Desktop 沒有官方 API）。
