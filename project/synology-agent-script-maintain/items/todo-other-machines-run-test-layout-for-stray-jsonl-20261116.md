# 其他電腦各自跑 permission-lifecycle 的 test-layout，確認 skill 根目錄沒有殘留 jsonl

## 背景

- 來源：`todo-permission-lifecycle-test-layout-stray-jsonl-at-skill-root-20261116` 的待處理第 3 點。2026-09-30 15:05 有測試把 `execution-log.jsonl`、`deny-log.jsonl` 寫進 skill 根目錄；該 item 已在本機處理完。
- 殘留檔被 `.gitignore` 忽略，git status 看不到，只存在於當時跑過測試的那幾台電腦，必須各機自己查。

## 待處理

1. 每台電腦在 `~/.claude/skills/permission-lifecycle/`（即 agent-space-rumi 的 `skill/permission-lifecycle/`）跑 `tests/self/test-layout.ps1`。
2. 結果紅且是 `execution-log.jsonl` 或 `deny-log.jsonl` 殘留時，用 `mv` 搬到 `~/.claude/hooks/permission-lifecycle/archive/stray-<原檔 mtime 日期>-<原檔名>`，不刪除；再跑一次確認轉綠。
3. 每台把結果（綠／搬了哪些檔）記在本 item，全部電腦記完就封存。

## 本地佇列

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-other-machines-run-test-layout-for-stray-jsonl-20261116.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| todo-other-machines-run-test-layout-for-stray-jsonl-20261116-split | `delegate/todo-other-machines-run-test-layout-for-stray-jsonl-20261116-split/out/` | 待回收 |

## 執行指示

（2026-11-27，/auto-project-run review-5）

# 第 1 段：各台機器都跑過 test layout 檢查，確認沒有散落的 jsonl

- 目標：各台機器都跑過 test layout 檢查，確認沒有散落的 jsonl。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 做法：每台跑完在 State Tracker 記機器名與結果，全部機器都跑過才結案；本機跑不到的機器留待該機 session。
- 已裁決：（無）

## State Tracker

- 本地佇列：已回收 0、待回收 1、BLOCKED 0、取消 0；下一步：等佇列回收 todo-other-machines-run-test-layout-for-stray-jsonl-20261116-split
- 回收前不要自行製作
