# close-check-rumi 專案 items/、archive/ 內的 README.md 在一致性檢查移除排除規則後被報 ORPHANED

來源：2026-10-27 project-run `synocam/synocam-web-ui-autotest` 的 `todo-archive-tooling-runtime-items-layout`（封存工具與一致性檢查支援 runtime/items 結構）分支 7 `maintain-gates` 的下游影響，project-run README 2026-10-27 那一段已宣稱此 item 存在。

現象：agent-framework v3.10.4 依 /gate-maintain maintain-6 與 2026-10-24 使用者裁示「能刪的一次刪完」，刪掉 `check-state-items-consistency.ps1` 與 `check_state_items_consistency.py` 裡「`README.md` 與 `_` 開頭的檔案／資料夾不算 item」的排除。那條排除原本是 `close-check-rumi` 步驟 5 一致性核對第 1 點靠著的。移除後，沒有被 `STATE.md` 連結的 `items/README.md`、`archive/README.md` 會被報 ORPHANED，例如 close-check-rumi 專案；`_` 開頭的檔案或資料夾也一樣。

要做：由下游專案決定處理方式，兩條路擇一：
1. 在該專案 `STATE.md` 登記這些 README.md（連結進索引），讓一致性檢查不再報 ORPHANED。
2. 把這些 README.md 搬出 `items/`、`archive/`，或改名成不在檢查範圍內的位置。

做完後對每個受影響專案重跑 `check-state-items-consistency.ps1 -ProjectPath <project-root>`，確認沒有 README.md 的 ORPHANED 行。`close-check-rumi` 步驟 5 的「排除 `README.md` 與 `_` 開頭檔案」文字也要和新做法對齊，那份 command 在 agent-space-rumi。

範圍外：不恢復檢查腳本的排除規則；刪除是使用者裁示的結果，恢復要由規則審查者另案決定。

## 2026-10-27 移出（/auto-project-run 範疇檢查）

- 原專案：`/home/jenkins/agent-workspace/asset-maintain/project-running-maintain`。
- 判定依據：要修的是 close-check-rumi 專案自己 items/、archive/ 內的 README.md 登記，屬 agent-space-rumi `project/close-check-rumi`；本專案 STATE.md「範疇」段：「本專案僅追蹤『/project-run 流程本身』的治理維護」。
- 移往：`/home/jenkins/agent-space-rumi/project/close-check-rumi`。
