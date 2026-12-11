---
original_date: 2026-12-11
---

# 本機 MEMORY 需要留存的部分全部轉成 SKILL，讓多台電腦行為一致（個人項目）

## 目標

把各台電腦本地 MEMORY 中需要留存的規則全部轉成 SKILL，跟著 `/space-install` 部署到每台機器，避免多台電腦因 MEMORY 不同步而行為不一致。這是個人項目。

## 觀察到的現象（2026-12-11）

1. `/close-check-rumi` 原步驟 2「MEMORY 快照上傳」每次收尾都把本機 MEMORY 快照上傳到 `project/close-check-rumi/memory/machines/<COMPUTERNAME>/` 並更新 `memory/PLAN.md`，但不執行 `--apply`，計畫表長期停在待確認（相關舊待辦：`project/close-check-rumi/items/` 中檔名含 `memory-plan` 的 item）。
2. 這一步處理的不是當下 session 的內容，整個機制也還不明朗；使用者 2026-12-11 裁示先把步驟 2 拿掉，本 item 記錄之後要怎麼處理。

## 機制缺口

- MEMORY 只存在單一機器，不會隨 skill 升版或跨機同步；規則只寫在某台機器的 MEMORY 時，其他機器不知道。
- 目前沒有一個「MEMORY → SKILL」的固定落點與流程；`/memory-consolidate` 只做到快照與計畫表。

## 讓問題不再出現的方向

尚未定案，待使用者之後決定（見待裁決）。

## 待裁決

- 之後要用什麼方式把 MEMORY 轉成 SKILL（沿用、改寫或退役 `/memory-consolidate`；轉換時機；已上傳的快照與 `memory/PLAN.md` 怎麼處理）。出處：使用者 2026-12-11「之後再來考慮怎麼處理這件事情」。

## 出處

使用者 2026-12-11 原話（已記入本專案 `USER-PROMPT.md`）：

> 這個可能要改
> 因為整個機制都還不明朗
> 我的目標是把本地端的 MEMORY 有需要留存的全部都轉成 SKILL
> 避免多台電腦行為不一致，不過這個是個人項目
> 幫我先把它紀錄成一個 item 在 /home/jenkins/agent-space-rumi/project/space-install
> 然後把步驟二拿掉
> 之後再來考慮怎麼處理這件事情

## State Tracker

| 日期 | 狀態 | 說明 |
|---|---|---|
| 2026-12-11 | pending | 使用者指示記錄到 space-install；`/close-check-rumi` 步驟 2 已同時拿掉 |

## 驗收

使用者決定處理方式後再定。
