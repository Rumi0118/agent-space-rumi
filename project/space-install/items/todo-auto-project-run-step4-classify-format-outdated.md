# /auto-project-run 指令檔步驟 4 的分類格式已過時（規則與實作不一致）

**狀態**：待辦（todo）
**記錄日期**：2026-10-24
**來源**：/auto-project-run 2026-10-24 步驟 4 實際執行時發現；使用者 2026-10-24 步驟 7 回答：「開待辦去改（建議）」
**Priority**：Medium

## 現象

- `agent-space-rumi/commands/auto-project-run.md` 步驟 4 第 1 點寫「格式照 token-saving `delegate/ts-cls-*`」，輸出 `out/classify.tsv`（no／piece／class／task／reason），另附 Four classes 與 Hard limits。
- 實際使用的是 [[local-queue]] v0.4.2 的 split task：輸出 `out/split.tsv`（no／piece／label，label 為「本地」或「Claude」），check.sh 驗表頭、列數、label 列舉、piece 逐字出自原文。2026-10-24 本專案 43 個 task 即依此格式產生並通過 `prl.sh lint`。

## 要做的事

- 把步驟 4 第 1 點改成現行 split 格式（輸出檔名、欄位、label 值、check.sh 驗的項目），或改成只指向 local-queue 的 split 規格，不在指令檔重抄格式。
- 指令檔改完後重新部署到 `~/.claude/commands/`。

## Done criteria

- 指令檔步驟 4 描述的輸出檔與欄位，與 local-queue 現行 split task 的 check.sh 一致。
- 已發布到 agent-space-rumi，部署副本與 repo 一致。

## State Tracker

- 目前階段：待辦。

## Session Log

- 2026-10-24：/auto-project-run 步驟 7 依使用者裁示開項。

## 2026-10-27 移出（/auto-project-run 範疇檢查）

- 原專案：`/home/jenkins/agent-workspace/asset-maintain/project-running-maintain`。
- 判定依據：auto-project-run 的 command 與 skill（含 archive_item.py）都在 agent-space-rumi；使用者 2026-10-27 回答：「移到 /home/jenkins/agent-space-rumi/project/space-install」。本專案 STATE.md「範疇」段：「本專案僅追蹤『/project-run 流程本身』的治理維護」。
- 移往：`/home/jenkins/agent-space-rumi/project/space-install`。
