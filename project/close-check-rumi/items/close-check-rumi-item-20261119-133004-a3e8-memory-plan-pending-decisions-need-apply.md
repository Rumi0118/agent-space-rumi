# 2026-11-19 MEMORY 計畫表有 8 條待你決定與 6 組衝突，需要使用者另行執行 /memory-consolidate --apply

## 現象

2026-11-19 /close-check-rumi 步驟 2 上傳本機 MEMORY 快照（agent-space-rumi 發布 a231551）。`project/close-check-rumi/memory/PLAN.md`（326 行）顯示：

- 各歸宿條數：過期 45、SKILL（含 command `CCR`）31、wiki 30、留在 MEMORY 28、專案 10、新 SKILL 0、待你決定 8。
- 衝突 C5（自動 commit／push 授權範圍，3 台版本不同）與 C6（刪除要封存或直接刪，2 台版本不同）尚未擇一。
- 本次沒有執行 `--apply`：寫入歸宿與刪除 MEMORY 需要使用者確認計畫。

```reverify
check: grep -c -F "待你決定清單" C:/Users/Synology/.claude/agent-space-rumi/project/close-check-rumi/memory/PLAN.md
still-true-if: contains 1
```

## 為什麼 agent 不能直接處理

衝突條目是使用者在不同機器上給過不同版本的規則，擇一屬於價值裁示；另有條目引用本機無法驗證的他機路徑。/memory-consolidate 規定 `--apply` 必須在使用者確認計畫後才能執行。

## 建議下一步

1. 先讀 PLAN.md 的「待你決定清單」，對 C5、C6 與 8 條待定項各自裁示。
2. 裁示後執行 `/memory-consolidate --apply`；缺快照的機器先到該機執行 `/memory-consolidate --collect-only`。
