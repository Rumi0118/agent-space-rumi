---
狀態: 待辦
日期: 2026-11-26
---

# synology-git-backend authority self-test 被其他 session 寫 audit log 誤報

2026-11-27 自 `agent-workspace/asset-maintain/agent-workspace-maintain/items/todo-project-systematize-run-followups-20261126.md` 拆出（/auto-project-run review-1 範疇檢查，使用者裁示「拆三份分別移（建議）」）；以下條目逐字保留。

## 待辦

- synology-git-backend 的 authority self-test 在其他 session 同時寫 audit log 時會誤報「modified the asset directory」（close-context 需重試才過），評估隔離方式。

## 來源

- 原 item 整理自 agent-workspace-maintain `archive/done-project-systematize-skill-extraction-planning-command/item.md` 的 gate-qa note。
- 判定移往本專案：本專案 `Synology-git-backend-SPEC.md`「`synology-git-backend` 的修改以它為準」。
