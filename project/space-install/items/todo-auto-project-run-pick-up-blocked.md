# /auto-project-run 盤點沒有接手 BLOCKED 的 item

- 建立：2026-10-20（/auto-project-run 機制化步驟新增）
- 類型：一次性（補既有機制的一步）
- 來源：[[done-project-run-no-defined-outcome-when-cannot-complete]] 方向第 4 點「接手」，2026-10-19 選題確認時明定「/auto-project-run 接手留到下一輪」，該項 2026-10-20 結案時沒有另開 item，本項補記。

## 現象

project-run SKILL v3.3.0 §16 已有 BLOCKED 結局（item 寫明卡在哪、等什麼，STATE 列標註，開對應 item）。但 `agent-space-rumi/commands/auto-project-run.md` 步驟 1（盤點）、步驟 4（選一項）沒有提到 BLOCKED：盤點時不會把 BLOCKED item 和卡住它的 item 連起來，選題時也不會優先考慮卡住它的那一項。結果 BLOCKED 的 item 只能等使用者自己注意到。

## 方向

- 步驟 1：遇到 STATE 列或 item 標 BLOCKED 時，讀它寫的「卡在哪、等什麼」，找出對應 item。
- 步驟 4：把卡住 BLOCKED item 的那一項列為優先候選（效果：解鎖其他待辦），不另加新步驟。

## State Tracker

- 目前階段：已記錄，待選題。

## 2026-10-27 移出（/auto-project-run 範疇檢查）

- 原專案：`/home/jenkins/agent-workspace/asset-maintain/project-running-maintain`。
- 判定依據：auto-project-run 的 command 與 skill（含 archive_item.py）都在 agent-space-rumi；使用者 2026-10-27 回答：「移到 /home/jenkins/agent-space-rumi/project/space-install」。本專案 STATE.md「範疇」段：「本專案僅追蹤『/project-run 流程本身』的治理維護」。
- 移往：`/home/jenkins/agent-space-rumi/project/space-install`。
