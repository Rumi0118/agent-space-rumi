# archive_item.py 不支援 close-check-rumi-item-* 命名與本專案 STATE 格式

- 建立：2026-10-25 /auto-project-run（close-check-rumi）
- 相關：[[close-check-rumi-item-20261021-170500-7b2e-auto-project-run-step-scripts-unfinished]]

## 現象

- `agent-space-rumi/skill/auto-project-run/script/archive_item.py` 只認 `items/todo-<slug>.md`／`items/todo-<slug>/item.md`，並把 STATE 列移到「已完成表」。
- 本專案的 item 命名是 `close-check-rumi-item-<時間戳>-<hex>-<slug>.md`，沒有 `todo-` 前綴；STATE「## 待辦」表只有「項目｜狀態」兩欄，封存慣例是把連結改指 `archive/<prefix>-<原檔名>`、狀態欄改「已解決（日期 prefix：依據）」，沒有另外的已完成表。
- 2026-10-25 這輪要封存 34 個 item，archive_item.py 無法使用，只能另寫一次性腳本處理（加前綴、git mv、改 STATE 列、改 `[[stem]]` 與 `items/` 連結）。

```reverify
manual: 要在暫存專案用本專案命名與 STATE 格式實跑 archive_item.py，確認連結、[[stem]]、狀態欄都改對；需建暫存副本，非唯讀單一指令
```

## 推測的機制缺口

封存工具只支援 asset-set 的 `todo-<slug>` 命名，沒有涵蓋既有專案的其他命名與 STATE 格式，每次封存都要手工或臨時腳本處理，容易漏改連結或計數。

## 讓問題不再出現的方向

- 使用者 2026-10-25 裁示：封存命名採「原檔名前加前綴」（例如 `dropped-close-check-rumi-item-...md`）。
- archive_item.py 增加這種命名的支援，以及「就地改狀態欄」的 STATE 格式；依 auto-project-run SKILL「Provenance and limits」，不手改函式，改 task 後經 /local-item 重新產生。
- 驗收：在暫存專案用本專案的命名與 STATE 格式跑 archive_item.py，連結、`[[stem]]`、狀態欄都改對；既有 tests 仍全過。

## 更正

- 2026-10-25 更正：「現象」段的 34 個是撰寫時的草稿數字；實際封存 44 個（dropped 23、merged 21），見 agent-space-rumi commit e29eda9。

## 本地佇列

（2026-10-25 /auto-project-run 加入）

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/close-check-rumi/items/close-check-rumi-item-20261025-111545-f7e9-archive-item-py-unsupported-item-naming.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ccr-cls-f7e9 | delegate/ccr-cls-f7e9/out/classify.tsv | 待回收 |

## State Tracker

- 2026-10-25：分類 task `ccr-cls-f7e9` 已上本地佇列，回收前不要自行製作。
