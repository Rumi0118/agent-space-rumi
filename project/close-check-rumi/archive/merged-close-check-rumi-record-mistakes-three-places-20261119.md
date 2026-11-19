# 收尾檢查：session 內出過錯，要確認三處都有記錄

- 建立：2026-11-19
- 類型：新規則（個人版 close-check-rumi）
- Priority：中
- 狀態：待重新規劃

## 使用者原話

> 為什麼這些都沒記錄?這個表一個大功用就是記錄這些方便日後改善，機制上我們還要改什麼才會記

> 這個 git 排隊表跟 SGB 都是我個人用的
> 不要把個人用跟公用的混雜
> 這一條重新規劃

## 背景

2026-11-19 的操作失誤沒有自動記到「git 排隊」表、claude-fail-count、item State Tracker 三處，使用者問了才補。原提案是在共用 close-session-check 加一步，使用者裁示不要混入公用。

## 使用者裁示（2026-11-19）

1. 不放共用 close-session-check；個人用的表與 sgb 規則放個人版。
2. 重新規劃：目前傾向放 close-check-rumi，內容待規劃時定案（偵測哪些事件、要求哪三處）。

## State Tracker

| 日期 | 狀態 | 說明 |
|---|---|---|
| 2026-11-19 | TODO | 待重新規劃，尚未動手 |
| 2026-11-19 | MERGED | 使用者裁示併入 `synology-agent-script-maintain/items/todo-sgb-sync-local-clone-and-record-note-20261119.md`，都在 sgb 做、只管「git 排隊」表；本檔封存 |
