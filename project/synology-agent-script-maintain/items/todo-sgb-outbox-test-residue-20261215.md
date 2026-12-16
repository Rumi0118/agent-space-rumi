# synology-git-backend outbox 收尾發現：測試殘留與孤兒 bundle

來源：`todo-sgb-async-publish-outbox-single-drainer-20261215` 最終檢查第 2 輪的 note，內容需要實際處理。

1. 失敗訊息仍寫 `2.39.0`：`tests/delete-bundle.tests.ps1:86`、`tests/identity-config-init.tests.ps1:38`；`tests/self/delete-bundle-docs.ps1` 第 2 行註解。
2. `tests/outbox-drain.tests.ps1`：R8 有運算子優先順序問題；R4 沒有確認每列的 done sha 對應各自的 commit。
3. `outbox-submit` 寫表格失敗時，已 scp 到 NAS `/tmp` 的 bundle 會殘留（表格寫入逾時另見 `todo-sgb-queue-sheet-write-hangs-no-timeout-20261215`）。
4. STATE.md 該列摘要寫「outbox ref＋排隊表」，實作是 bundle 放 NAS /tmp 加表格列。

5. 來自 `todo-sgb-outbox-lock-holder-drains-20261215` 最終檢查的 note（均不影響該次結果）：
   - 安靜 drain（`SGB_OB_TRY=1`）自己失敗時不再交接、也不在放鎖後重查，`SKILL.md:26` 未說明。
   - ob-1「立即完成、只試一次」沒有測試斷言（`tests/outbox-submit.tests.ps1:62-71`）。
   - `$script:SgbObDid` 設值後無人讀取（死變數），`synology-git-backend.ps1:569` 縮排不一致。
   - queue-hold 區間內 `outbox-submit` 試鎖被自己的 Hold 列擋下時，多寫一列 `outbox-drain|完成|OK <sha7>`，實際沒有消化，易誤讀為已發布。
   - J-4 只用會失敗的 `merge-ff` 當區間內持鎖者，沒有覆蓋成功的區間內持鎖呼叫。
   - 版本號釘住的測試會讓自測變紅，`coverage-pass` 建 context 時要求測試全綠。
6. 基線紅（2026-12-16，`todo-sgb-lock-holder-heartbeat-20261216` 基線）：自測 `realign-main-tree-behavior.ps1` 在 38 支中紅 1 支，訊息「modified the asset directory (a self-test only reads): ~upload-guard-audit.log」。單獨重跑同一支為綠。原因：自測期間別的 backend 呼叫（其他 session）同時寫入資產目錄下的執行期紀錄檔 `upload-guard-audit.log`，被「自測只讀」檢查當成改動。
7. 持鎖 heartbeat 邊角（2026-12-16，`todo-sgb-lock-holder-heartbeat-20261216` 最終檢查第 2 輪備註，皆為改動前就有的行為）：(a) `write`／`write-commit` 的 mkdir ssh 步驟之後沒有 heartbeat，要到 scp 之後才更新（synology-git-backend.ps1 約 2152、2227 行）；(b) 最後一次呼叫的 heartbeat 可能在工作已完成時回報 LOCK_LOST；(c) publish 的 push try/catch 裡發生 LOCK_LOST 會印「push origin failed」警告；(d) `sync-local-clone` 以訊息包裝錯誤，會丟失 LOCK_LOST 型別。


## State Tracker

- 目前步驟：待辦，尚未開始。
