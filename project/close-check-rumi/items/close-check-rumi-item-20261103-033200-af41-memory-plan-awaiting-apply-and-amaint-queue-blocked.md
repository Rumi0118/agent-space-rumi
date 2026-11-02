# memory 計畫表待 /memory-consolidate --apply；asset-maintenance 的 run 模式被 14 項待處理佇列 task 擋住

## 現象

- `project/close-check-rumi/memory/PLAN.md` 計畫表仍有未套用列；本機 MEMORY 快照（`machines/10202-DT-005`）與上次相同，未重新上傳，PLAN.md 未改寫。收尾不能執行 `--apply`。
- 2026-11-03 對 `/home/jenkins/agent-workspace/asset-maintain/asset-maintenance` 跑 `/auto-project-run --run`：`list_runnable.py` 列出 14 個可跑 item，但每個都在本地佇列有 `待處理` task（run-2 規定本輪不選），所以沒有跑任何 item、沒寫待裁決。

```reverify
manual: needs ssh
```

## 為什麼 agent 不能直接處理

- `--apply` 會寫入各 SKILL／專案並刪 MEMORY 條目，需使用者確認計畫。
- 佇列 task 由本地 worker 處理，run 模式依 SPEC 不撤下、不等；不是 agent 能加速的事。

## 建議下一步

1. 在有使用者的 session 執行 `/memory-consolidate` 檢視計畫，確認後 `--apply`。
2. 確認本地 worker 在跑（`worker-ctl.sh status`），等 `待處理` task 完成後再跑 `/auto-project-run <專案> --run`。
