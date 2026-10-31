# archive_item.py 封存時連帶刪掉「說明欄連到該 item」的已完成列

- 建立：2026-10-31（/auto-project-run review-2 封存時發現）
- 類型：工具缺口（記錄發現；工具屬 agent-space-rumi 的 `skill/auto-project-run`）

## 現象

2026-10-31 review-2 執行：

```
python3 ~/.claude/skills/auto-project-run/script/archive_item.py . wiki-local-ai-delegate-model-order-stale-20261029 "<basis>" --prefix done
ARCHIVED ... rows_removed=2 files_relinked=1
```

應該只刪待辦表那一列，卻刪了 2 列：另一列是已完成表的 `done-free-models-unusable-fallback-all-to-9b`，因為它的說明欄寫著「wiki client 筆記的舊模型順序另開 [todo](items/todo-wiki-local-ai-delegate-model-order-stale-20261029.md)」。封存後一致性檢查多出 `ORPHANED: archive/done-free-models-unusable-fallback-all-to-9b/item.md`。本輪已手動把該列補回（連結改指 archive 新位置），一致性回到封存前的基準。

## 推測的缺口

`remove_pending_row` 刪的是「任何連到該 item 的表格列」，沒有限定在待辦表、也沒有限定是第一欄的項目連結。auto-project-run README 寫「STATE.md 待辦列移除」，實際行為比描述寬。

## 方向

- 只刪待辦表中第一個連結指向該 item 的列；其他列裡的連結交給 `rewrite_links` 改寫到新位置。
- 自測補一個情境：已完成表某列的說明欄連到待封存 item，封存後該列仍在、連結已改寫。
- 修改屬 agent-space-rumi `skill/auto-project-run`（auto-project-run 的擁有專案），本專案依 README「範圍」只記錄；處理時把本項移往該擁有專案，或在那邊開對應 item 後本項以 merged- 封存。

## State Tracker

- 尚未開始。

## 移出（2026-10-31，/auto-project-run review-1 負責範圍檢查）

- 原專案：agent-workspace `asset-maintain/token-saving`。
- 判定依據：token-saving `README.md`「範圍」不涵蓋對既有治理資產的實際修改；`archive_item.py` 的缺口由 agent-space-rumi `project/space-install` 承接（其 `STATE.md` 待辦已有 `todo-archive-item-rename-does-not-rewrite-link-labels.md`、`todo-auto-project-run-archive-item-assumes-one-state-layout.md` 等同一腳本的 item）。
- 移往：agent-space-rumi `project/space-install/items/`。
