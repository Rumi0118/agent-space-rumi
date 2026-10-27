# 封存工具 runtime/items 支援項目：總檢查第 1 輪 FAIL，第 1 輪重做尚未動手（收尾時 session 結束）

## 現象
- `synocam-web-ui-autotest` 的 item `runtime/items/todo-archive-tooling-runtime-items-layout/item.md`（agent-workspace，最新 commit `b379da3c`）已完成 branch 1–7 並發布，最終檢查 `/gate-qa` 第 1 輪判 `GATE qa FAIL`，8 題 no：qa-15.4、15.5、15.6、15.9、15.15、15.16、qa-19、qa-21；答案行已逐字記在 item 的「總檢查 gate-qa 第 1 輪」。
- item 的 State Tracker 已寫明下一步是 project-run 第 16 節第 1 輪重做，只重做擁有 no 的 branch：(1) 補 `archive_item.py` 封存後跑 Python 一致性檢查的自測（15.5）；(2) 補原欄位順序 `項目|完成日期|說明` 的 cell 順序斷言（15.6）；(3) 補回 `check-state-items-consistency` 對 README／底線檔的處理，或在 Contract 內明列其變更並補回等價自測（15.4、19、21）；(4) 把 check-references 逐檔 keep／fixed 判定寫進 item（15.9）；(5) 補遠端 `project-running-maintain` 缺口 item（15.16），並處理 15.15 的 Contract 措辭（item.md 已另案登記）。
- 本輪收尾（`/close-check-rumi`）時 session 即將結束，上述重做、其後的 `check-gate-ready.ps1`、第 2 輪 `/gate-qa` 與 closeout 都還沒做。

```reverify
manual: 需讀遠端 item 的 State Tracker 與 STATE.md 判斷是否已完成重做與 gate-qa 通過，無法以單一唯讀指令重驗
```

## 為什麼 agent 不能直接處理
- 不是能力限制，而是本 session 的收尾流程要求立即結束、使用者不會回覆；重做需要跑多個 branch（各自 RED→GREEN）、再開新一輪全新的唯讀 subagent 做 gate-qa，不能在收尾步驟內做完。
- 重做所需的修改落在共享治理資產（`agent-framework` 的 project-run 腳本與自測、`agent-space-rumi` 的 `archive_item.py`），這些修改本來就屬於該 item 的 Contract 範圍，由 `/project-run` 續做即可，不需要使用者價值裁示。

## 建議下一步
- 在新 session 對該 item 重跑 `/project-run`（從 State Tracker 的「第 1 輪重做」接續）：依上列 5 項只重做擁有 no 的 branch，重做後依序跑 `check-references.ps1`、`check-gate-ready.ps1`（帶第 1 輪答案行檔）到 exit 0、再 `/gate-qa` 第 2 輪，安全上限 5 輪。
- 重做時留意：已落地的待辦 `close-check-rumi-item-20261027-133936-3cf6-guard-hook-matches-text-content-and-blocks-pyc-removal`（README 排除行為與文件不符）與 `/close-check-rumi` 步驟 5 文字過時，與 qa-15.4／19／21 同一議題，需在同一處決定「README／底線檔算不算 item」，避免兩邊各改各的。
