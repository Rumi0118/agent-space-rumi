# 把「在 maintain 專案記錄 item」流程寫成腳本

## 現象

2026-11-24 的 session 兩次手動走了同一套流程：在 `agent-workspace-maintain`（NAS 上）寫 `items/todo-<slug>-<yyyymmdd>.md`、在 `STATE.md` 待辦索引加一列、再用 backend `write`／`publish -Paths` 發布。每次都要重新讀 STATE.md 找插入位置、手寫 item 骨架、處理 baseline guard（先 `read` 到同一個本機路徑再 `write`），耗掉不少來回。

## 為什麼 agent 不能直接處理

這是 Intent 2 的固定動作（不需要 LLM 判斷內容，只有骨架與索引列是機械的），應該寫成腳本或 `synology-agent-script` 的 action。新增 action 屬 synology-agent-script 的維護工作，收尾中不動手改腳本。

## 建議下一步

在 `synology-agent-script` 加 `record-item` action：參數 `-Project <維護專案路徑>`、`-Slug`、`-Title`、`-BodyFile`；動作為依命名規則建立 item 檔、在 STATE.md 待辦索引表第一列插入索引列（冪等）、經 backend 的 baseline-guard 流程發布，結果列出 commit。內容三段（現象／為什麼 agent 不能直接處理／建議下一步）由 `-BodyFile` 提供，腳本不產生內容。

```reverify
check: ls C:/Users/rumilu/.claude/skills/synology-agent-script/script/synology-agent-script.ps1
still-true-if: exit0
check: grep -c record-item C:/Users/rumilu/.claude/skills/synology-agent-script/script/synology-agent-script.ps1
still-true-if: exit-nonzero
```
