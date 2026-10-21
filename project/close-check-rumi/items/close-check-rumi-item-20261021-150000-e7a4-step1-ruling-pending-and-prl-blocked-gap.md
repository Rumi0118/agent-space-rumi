# /project-run-local 步驟 1 通過與否待使用者裁示，與 SKILL 對 BLOCKED 任務的算法缺口

## 現象

token-saving 專案 `items/todo-project-run-local-command.md` 的步驟 1 驗收已齊：SPEC §3.4／§5.4 十二點獨立審查全部 yes，第 7 步獨立最終檢查 `PRL FINAL PASS`（prl-4 第一輪 no，補正後第二輪 yes）。agent-workspace 已發布 `a1643b72` 之後的紀錄。但「步驟 1 是否通過」是使用者的裁示，尚未取得，因此 `items/todo-local-autonomous-run.md` 還沒動。
另有一個設計缺口：agent-framework `skills/project-run-local/SKILL.md`「Independent final check」沒定義刻意 BLOCKED 的任務（試跑 `20261021-003-ascii-scan-blocked`）在 prl-1..prl-5 怎麼算。

```reverify
check: grep -c "步驟 1 驗收證據" /home/jenkins/agent-workspace/asset-maintain/token-saving/items/todo-project-run-local-command.md
still-true-if: exit0
check: grep -n "BLOCKED task" /home/jenkins/agent-framework/skills/project-run-local/SKILL.md
still-true-if: exit-nonzero
```

## 為什麼 agent 不能直接處理

步驟 1 是否通過屬使用者價值裁示（使用者原話：全部「是」之後請我裁示）。SKILL.md 是治理資產，只能走 `/asset-set` + `/execute-division` 並升版、補測試，不能直接 Edit；且該算法（BLOCKED 演練算不算 prl-1..5 的產品）是設計取捨。

## 建議下一步

1. 使用者裁示步驟 1 通過與否。通過：改寫 `todo-local-autonomous-run.md`（依 SPEC §5.1 佇列設計改目標、要做的事、失效連結），再定 Contract，先跑有限時間、有限任務的循環；不通過：依 §3.4 先修流程。
2. 另案以 asset-set + execute-division 決定 SKILL 對刻意 BLOCKED 任務的算法並升版。
3. 步驟 2 前仍待處理：`/token-saving-check` 的 ts-3、ts-4、ts-6 為否（隨 item 改寫與 SPEC 5.1／9.1 對 synology-git-backend 的矛盾處理）、ts-1 失效連結、SPEC v3.1.0 與部署 v3.5.0 的版本漂移。
