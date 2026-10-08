## item 67：`executions/`／`execute-targets/` 與 `/tmp` 累積大量歷史 scratch 檔案，是否清理需要使用者裁示

來源：`/close-check-rumi` 本輪（2026-10-05）Intent 4 掃描發現。

## 現象

1. `C:\Users\User\.claude\executions\` 底下除了現行機制用的 `_audit.log` 外，還累積大量 `_` 開頭的
   一次性診斷腳本／輸出檔（例如 `_diag_array.ps1`、`_check_branch2.ps1`、`_cov2_out.txt` 等）與多個
   橫跨 2026-08-19 到現在的舊 target/execution 專屬子目錄（`cov-artifacts`、`exec-20260819-asset-files`
   等），數量頗多。
2. `C:\Users\User\.claude\execute-targets\` 底下累積約 30+ 組 `target-YYYYMMDD-*.json`（+ 對應
   `-baseline`/`-prompt-snapshot.txt`），橫跨 2026-08-15 到 2026-10-05，其中已確認至少 3 組
   （`target-20261002-contractcheck-lightpath`／`target-20261002-item`／
   `target-20261003-temporal-munching-wind`）底層 execution 早已在 `executions/_audit.log` 顯示
   `COMPLETE`，但自己的 `done` 欄位從未回填（另見 `project-running-maintain` 的
   `todo-execute-targets-audit-log-done-field-gap`）。
3. `/tmp/*.py` 底下也累積約 18 個不同主題的一次性 Python 腳本（`build_evidence_v1.py`／
   `update_state_cycle5.py` 等），橫跨多個不同日期的歷史 session。

## 為什麼 agent 不能直接處理

1. 這些檔案橫跨近兩個月、數十個不同的 execution/target，要判斷哪些真的已經沒有任何價值可以刪除，
   需要逐一比對 `executions/_audit.log`／`execute-targets/_audit.log` 確認對應 execution 是否
   COMPLETE／是否已有其他地方沉澱過內容，單純用檔案年齡判斷不可靠（例如 execute-item 自己的機制只
   規定刪除 Execution Context 本體，從未明確規定連 `cov-artifacts` 之類的驗證產物資料夾也要清）。
2. 依既有「清理決策預設」慣例（本機 MEMORY `feedback_cleanup_decision_default_delete_or_archive_move`）
   ——確定無用才刪除、有疑慮就搬移封存而非直接刪，這批檔案數量大、橫跨時間長，一次執行內逐一核實
   每一組是否「確定無用」的成本過高，不適合在本輪 close-check-rumi 執行內一次處理完。

## 建議下一步

1. 使用者裁示保留/清理政策的粗粒度規則（例如「`execute-targets/_audit.log` 已有 COMPLETE 記錄的
   target json 可視為安全可刪」「`/tmp/*.py` 一律視為一次性、下次 close-check-rumi 直接清空」），
   讓之後的 `/close-session-check` Intent 4 掃描可以照規則機械判斷，不需每次重新評估。
2. 若裁示為批次清理，建議比照既有「封存後才刪」慣例，先用 `synology-agent-script` 的 `archive-move`
   （壓縮→搬到 NAS 網路分享→雜湊核對→核對通過才清空本機）處理，而非直接刪除。

## 2026-10-08 執行結果

規則1：execute-targets 51 檔（_audit.log 有 COMPLETE 紀錄的 id）→ ClaudeTmp/execute-targets-completed.zip；規則3：/tmp/*.py 5 檔 → ClaudeTmp/tmp-py.zip；兩者 SHA256 已驗證。規則2：executions/ 無符合檔案（_audit.log 為現行 log 不動）。
