# 收尾記錄發現時沒有依負責專案分流，他案 item 堆在本專案

- 建立：2026-10-25 /auto-project-run（close-check-rumi）

## 現象

2026-10-25 /auto-project-run 範疇檢查時，本專案 items/ 有 49 項不在本專案範圍，移往其他 6 個專案：synocam-web-ui-autotest 14 項、synology-agent-script-maintain 12 項、project-running-maintain 15 項、token-saving 8 項、agent-workspace-maintain 1 項、asset-maintenance 2 項（逐項見各 item 文末「範疇檢查：移出」段）。

```reverify
manual: 要讀 ~/.claude/commands/close-check-rumi.md 步驟 5，確認寫 item 前是否已先判斷負責專案；屬文件內容判讀，無法以單一指令機械判定
```

## 推測的機制缺口

`~/.claude/commands/close-check-rumi.md` 記錄本輪發現的那一步，一律把 item 寫到本專案 items/，沒有先判斷該發現要修改的是哪個專案負責的資產。結果是他案問題在本專案累積，負責的專案看不到，也不會被該專案的 /project-run 處理。

## 讓問題不再出現的方向

- close-check-rumi.md 寫 item 的那一步改成：先依各專案 STATE「範疇」段／README／TARGET 判斷負責專案，寫到該專案的 items/ 並在其 STATE 加列；判斷不了才寫在本專案，並註明待分流。
- 這是改 SPEC（核心文件），屬本 item 的工作，要照治理流程確認後才改。
- 驗收：模擬一輪收尾，發現分屬兩個專案時，item 各自落在負責專案，兩邊 consistency 都無新增 ORPHANED／DANGLING。

## 更正

- 2026-10-25 更正：「現象」段的 49 項是撰寫時的草稿數字；實際移出 52 項（synocam-web-ui-autotest 14、synology-agent-script-maintain 12、project-running-maintain 15、token-saving 8、agent-workspace-maintain 1、asset-maintenance 2），見 agent-space-rumi commit e29eda9、agent-workspace commit 2f5a4df6。

## 本地佇列

（2026-10-25 /auto-project-run 加入）

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/close-check-rumi/items/close-check-rumi-item-20261025-111545-cff3-findings-not-routed-to-owner-project.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ccr-cls-cff3 | delegate/ccr-cls-cff3/out/classify.tsv | 待回收 |

## State Tracker

- 2026-10-25：分類 task `ccr-cls-cff3` 已上本地佇列，回收前不要自行製作。

## 2026-12-01 解決

- `commands/close-check-rumi.md` 步驟 6 新增「先判定歸屬再寫檔」（`8f96666f`），README 範圍收斂（`d19f3e7c`）。
- 既有 item 經範疇檢查，78 項移到負責專案的 `items/`（各檔文末有「範疇檢查：移出」段）。
