# 其他電腦各自跑 permission-lifecycle 的 test-layout，確認 skill 根目錄沒有殘留 jsonl

## 背景

- 來源：`todo-permission-lifecycle-test-layout-stray-jsonl-at-skill-root-20261116` 的待處理第 3 點。2026-09-30 15:05 有測試把 `execution-log.jsonl`、`deny-log.jsonl` 寫進 skill 根目錄；該 item 已在本機處理完。
- 殘留檔被 `.gitignore` 忽略，git status 看不到，只存在於當時跑過測試的那幾台電腦，必須各機自己查。

## 待處理

1. 每台電腦在 `~/.claude/skills/permission-lifecycle/`（即 agent-space-rumi 的 `skill/permission-lifecycle/`）跑 `tests/self/test-layout.ps1`。
2. 結果紅且是 `execution-log.jsonl` 或 `deny-log.jsonl` 殘留時，用 `mv` 搬到 `~/.claude/hooks/permission-lifecycle/archive/stray-<原檔 mtime 日期>-<原檔名>`，不刪除；再跑一次確認轉綠。
3. 每台把結果（綠／搬了哪些檔）記在本 item，全部電腦記完就封存。
