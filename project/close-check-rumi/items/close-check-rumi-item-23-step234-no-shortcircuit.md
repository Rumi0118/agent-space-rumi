# `/close-check-rumi` 步驟 2/3/4 每次重跑整套四 repo 三層同步／verify，缺少短路機制

## 現象

2026-09-30 一天內，`00-SNQ-wiki/inbox/` 已累積至少 9 篇 `close-check-rumi` 相關的執行回顧
（`session-20260930-close-check-rumi-rule1-and-todos.md`、`...-dirty-clones-findings.md`、
`...-full-retrospective.md`、`...-project-created.md`、`...-rerun-retrospective.md`、
`...-concurrent-session-correction.md`、`...-third-run-retrospective.md`、
`...-space-install-dirty-resolve-and-close-check-rumi.md`、
`...-continuation-permission-lifecycle-classifier.md`、
`...-second-invocation-peer-merge.md`、`...-item10-and-shared-local-clone-concurrency.md`、
`...-step6-and-three-layer-sync.md`、`...-233000-close-check-rumi-8th-run-plus-installs.md`），
`agent-space-rumi` 的 NAS 端 commit 訊息也顯示到「第 9 次執行」（commit `e7d83dc`）。多次獨立
呼叫執行步驟 3/4 的 `/framework-verify`／`/space-verify` 時，四個 repo 三層（本機 Windows
clone／NAS working tree／上游）在呼叫當下經常已被前一次執行（僅隔數分鐘）完全收斂，manifest
部署項目也全數 `OK`——當次執行的步驟 2/3/4 實質上沒有任何新工作可做，純粹重複驗證了上一輪剛
驗證過的狀態，消耗大量 token 與時間卻沒有帶來新資訊。

## 為什麼 agent 不能直接處理

這是 `commands/close-check-rumi.md` 本身的流程設計問題（governed asset，改動需走
`/asset-set` + `/execute-division` 正式治理流程並經使用者確認新設計，不應在單次
`/close-check-rumi` 執行過程中直接動手改文字）——不是單次執行內可以自行決定並修正的事。
是否要加短路機制、加在哪一層、比對基準是什麼，屬於需要使用者裁示的設計決策，也涉及
「這樣會不會漏掉真正的新落差」的正確性權衡，agent 不應片面決定。與
[[close-check-rumi-item-14-step2-reset-hard-risk-needs-user-decision]] 同屬「command 文字
本身尚未修訂，導致同一類問題在不同 session/輪次反覆重演」的同一根因，但兩者是不同的具體
現象（item 14 是 `reset --hard` 誤用風險，本項目是步驟 2/3/4 缺乏短路機制的效能問題），
分開記錄。

## 建議下一步

建議使用者裁示是否要在 `commands/close-check-rumi.md` 步驟 2（或委派給
`framework-lifecycle` 的 Verify flow 共用邏輯）加入一個輕量前置比對：例如先讀四個
repo 目前的 HEAD commit hash，與 `00-SNQ-wiki/inbox/` 最近一篇
`close-check-rumi` 回顧記錄的 HEAD hash 比對，若完全相同且距上次執行時間很短，
可考慮縮短步驟 2/3/4 的執行範圍（例如只做輕量 `git status`／hash 比對，略過完整
manifest 逐項 `deploy-item.ps1 -Op check` 掃描），減少短時間內大量重複呼叫消耗的
token。若使用者認為現狀（每次都完整重跑）本身就是刻意設計（例如為了不依賴可能
過期的回顧記錄自我證明現況），也可以裁定維持現狀、把本項目結案為「已確認無需改動」。

## 來源

2026-09-30 `/close-check-rumi` 步驟 1（`/close-session-check` Intent 4 延伸調查）發現，原始
草稿暫存於本機 `C:\Users\User\AppData\Local\Temp\todo-close-check-rumi-redundant-runs.md`。

## 2026-10-01 補充：待辦記錄地點重複

本項目與 `synology-agent-script-maintain` 專案 STATE.md 待辦索引表中的
`items/todo-close-check-rumi-redundant-runs-20260930.md`（2026-09-30 建立）記錄的是
**同一個現象**：兩邊各自獨立記錄了「`/close-check-rumi` 步驟 2/3/4 缺少短路機制」這件事，
彼此互不知情、互不參照。這本身就是
[[close-check-rumi-item-19-todo-storage-location-split]] 所描述問題的一個具體、現正發生的
實例——待辦記錄地點分裂在 `agent-workspace`（`synology-agent-script-maintain` 專案）與
`agent-space-rumi`（本 `close-check-rumi` 專案）兩邊，沒有統一入口，導致同一個發現被
重複記錄兩份。

建議使用者裁示 item 19 時一併考慮這組重複實例：是否要在其中一邊留存主記錄、另一邊僅留
`[[slug]]` 互相參照的指標行，或維持兩邊各自獨立記錄但要求未來新增時先搜尋對方是否已有
同現象記錄。本項目與 `synology-agent-script-maintain` 側的對應條目都暫不刪除/合併，
留待使用者裁示 item 19 的整體方向後再一併處理，不在本次單方面決定。
