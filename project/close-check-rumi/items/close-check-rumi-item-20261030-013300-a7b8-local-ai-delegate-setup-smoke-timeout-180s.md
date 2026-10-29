# local-ai-delegate-setup smoke 測試逾時 180s（UNREACHABLE）

## 現象

2026-10-30 /close-check-rumi 步驟 4：`/framework-install` 對 `local-ai-delegate-setup` 執行 `-Op create`，smoke 在 180 秒逾時，回 `UNREACHABLE`；`/framework-verify` 持續顯示 `SETUP_STALE`。與 [[close-check-rumi-item-20261025-190500-c3e9-local-ai-delegate-setup-stale-smoke-fails]] 同一現象。

```reverify
manual: 重跑 deploy-item.ps1 -Op check -ItemId local-ai-delegate-setup，看是否仍為 SETUP_STALE
```

## 為什麼 agent 不能直接處理

本地模型端點是否可連線取決於執行端機器與模型服務狀態，不是 agent 可修的。

## 建議下一步

確認執行端模型服務啟動後重跑 `/framework-install`；若長期不可用，評估調整 smoke 逾時或退役該 setup 項。
