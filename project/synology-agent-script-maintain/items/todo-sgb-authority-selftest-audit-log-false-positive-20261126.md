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

## 執行指示

（2026-11-27，/auto-project-run review-7）

# 第 1 段：authority self-test 不再因其他 session 寫 audit log 誤報

- 目標：authority self-test 不再因其他 session 寫 audit log 誤報。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 做法：找出 self-test 比對「asset directory 被改」的範圍，把其他 session 會寫的 audit log 排除在比對外（或改比對本次自己動過的檔）；先寫能重現誤報的測試再修。
- 已裁決：
  （無；本項做法已明確，不需使用者裁示）
