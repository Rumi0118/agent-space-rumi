# 多個 session 同步等 NAS 鎖，等待本身耗時又耗用量：改成「需求進表、單一處理者消化」的非同步發布

來源：2026-12-15 /git-fix session（機器 User 帳號）。使用者原話：

> 再建一個 item
> 我想解決鎖占用的問題
> /initiative 幫我想解法
> 例如把需求都加到表格之後
> 一律由一個 session 專門處理表格
> 或者其他的處置方法
> 現在多個 session 都等來等去
> 光是等就花費掉很多時間跟來回確認的用量

## 現象

- 2026-12-15 18:3x：agent-space-rumi 的 `git-sync-upload-ahead`（只上傳 3 個 md 檔）拿到 `LOCK_TIMEOUT -- the remote mutex is held by 10206-DT-016:5944:213cbdfc (age 327s)`；改成背景每 60 秒重試，第 1 次重試仍是 lock。同時間 inv-7 的 /project-run session 也在對 agent-workspace 發布。
- 現行機制（synology-git-backend v2.39.0 檔頭 "Remote mutex lock" 與 `git-queue-sheet.ps1`）：每個寫入動作先在 git 排隊表排 FIFO，再拿 NAS 上 `/tmp/.sgb-lock-<repo>` 互斥鎖，然後在 NAS 主工作樹上 scp／add／commit／rebase／push。呼叫端是**同步等待**：`-LockTimeoutSec` 預設 90 秒，逾時回 `LOCK_TIMEOUT`，由呼叫的 session 自己重試。
- 排隊表解決了「誰先」，沒解決「每個 session 都要親自等」：等待時 session 卡住、重試要再呼叫、每次重試與確認都花 token；一個持有者慢（例如長上傳、被殺掉留下的鎖要等 600 秒才算過期），後面所有 session 一起空等。

## 為什麼 agent 不能直接處理

這是 backend 的架構改動（新動作、新的處理者角色、跨機器的發布語意），超出當下 /git-fix 的範圍；而且相關的排隊表缺陷（下列既有 item）還沒修，直接在上面疊新流程會互相干擾。需要在本專案用 /project-run 設計與驗證。

相關既有 item（不重複記錄，實作時一併看）：
- [todo-sgb-queue-sheet-write-hangs-no-timeout-20261215](todo-sgb-queue-sheet-write-hangs-no-timeout-20261215.md)
- [todo-sgb-queue-sheet-orphan-rows-and-lock-timeout-owner-20261215](todo-sgb-queue-sheet-orphan-rows-and-lock-timeout-owner-20261215.md)
- [close-check-rumi-item-20261202-173000-3b7e-backend-stale-lock-pid-reuse-and-batch-basecommit](close-check-rumi-item-20261202-173000-3b7e-backend-stale-lock-pid-reuse-and-batch-basecommit.md)
- [todo-sgb-lock-left-by-killed-call-blocks-publish-10min-20261029](todo-sgb-lock-left-by-killed-call-blocks-publish-10min-20261029.md)

## 建議下一步

推薦方案 A（就是使用者提的「需求進表、一個處理者專門處理」，再把 git 的特性用上）：

1. **送出不等鎖**：session 要發布時，把自己的 commit 推到 NAS repo 的專屬 ref（例如 `refs/heads/outbox/<機器>-<token>`），並在排隊表加一列「待處理」（repo、ref、預期目標分支、session 註記）。推一個沒 checkout 的 ref 是 git 原子更新，不碰 NAS 主工作樹，所以不需要互斥鎖，幾秒就回來；session 拿到 token 就繼續做事，不再等待。
2. **單一處理者消化**：只有一個處理者拿互斥鎖，依排隊表順序把每個 outbox ref 合進目標分支（能 fast-forward 就 ff，否則 rebase；乾淨套用才推上游），寫回結果欄（`done <commit>`／`FAIL:<code> <原因>`），成功後刪掉 outbox ref。處理者優先做成本機排程的腳本（機械工作，不需要 Claude session，省用量），與 local-queue worker 同一類；需要判斷的衝突才記成 item 交給人或 agent。
3. **結果回查不輪詢**：session 需要確認時，用一個唯讀動作（例如 `outbox-status -Token <t>`）查排隊表那一列；收尾流程（/close-check-rumi、/project-run 的發布點）只在結束前查一次，`done` 才算發布完成。
4. **驗收**：兩台以上機器同時送出 N 筆發布，每個呼叫都在 10 秒內回來、沒有 `LOCK_TIMEOUT`；處理者把 N 筆依序合完、上游與 NAS 一致；衝突那筆標 `FAIL` 且其他筆不受影響。

其他可一併評估的方案：
- B. **縮短持鎖時間**：用排隊表的 K 欄（持有時間）與完成時間算出每個動作的持鎖秒數，找出最長的動作（大量 scp、rebase 重試）優先優化；不改架構，效果有限但便宜。
- C. **呼叫端預設背景化**：wrapper 遇 `LOCK_TIMEOUT` 自動轉背景重試並回傳 token，session 不必自己寫重試迴圈（本次就是手動這樣做）；是 A 的過渡做法。
- D. **讀寫分流**：唯讀動作本來就不拿鎖；把 /git-fix 盤點、verify 這類只讀流程確認都走唯讀動作，減少不必要的寫入呼叫。

建議先做 B 的量測（決定 A 的優先度），再實作 A；C 可在 A 完成前先上線止血。

## 目標 SPEC 改寫

目標 SPEC：`project/synology-agent-script-maintain/Synology-git-backend-SPEC.md`

新增第 11 節「非同步發布」，並把 §3 EXECUTE 現有「輪到才取 NAS 鎖」那句改成與 ob-1 一致。經 simply-check（2026-12-15，fresh subagent）刪掉無來源的條文後只剩兩條。

條文內容：

- ob-1：session 要發布時，只把需求登記到表格就結束，不取 NAS 鎖、不等待、不自己處理 git；證據：別人持有 NAS 鎖時登記，立即完成、無 LOCK_TIMEOUT
- ob-2：只有一個專門的處理者消化表格，照「同 repo 先到先排」處理每一筆、把結果寫回該列；發布完成仍照 SPEC §3 VERIFY 驗證；證據：登記 N 筆，N 筆都被處理、結果寫回對的那列

| clause | 使用者確認原話 |
|---|---|
| ob-1 | 對，照這樣寫 |
| ob-2 | 對，照這樣寫 |

| # | 使用者原話 | 對應 |
|---|---|---|
| 1 | 再建一個 item | 範圍外：item 已建立（b6d0ea94），不是成品要求 |
| 2 | 我想解決鎖占用的問題 | ob-1 |
| 3 | /initiative 幫我想解法 | 範圍外：是對上一個 session 的做法指示，不是成品要求 |
| 4 | 例如把需求都加到表格之後 | ob-1 |
| 5 | 一律由一個 session 專門處理表格 | ob-2 |
| 6 | 或者其他的處置方法 | 範圍外：使用者只給 A 方向為例，方案 B／C／D 另開 item，不在這次做 |
| 7 | 現在多個 session 都等來等去 | ob-1 |
| 8 | 光是等就花費掉很多時間跟來回確認的用量 | ob-1 |
| 9 | 所有 session 都不處理 git 相關事務 | ob-1 |
| 10 | 全部都登記到表格 | ob-1 |
| 11 | 只有一個專門處理的 session 負責消化表格 | ob-2 |
| 12 | 一般問題自行排除，有需要裁決的用 ASK 口語化問我 | 範圍外：是對 agent 工作方式的指示，不是成品要求 |
| 13 | 你提給我的建議和做法實際執行前用 /initiative 以及 /simply-check 檢查 | 範圍外：已執行（simply-1 no → 刪除無來源條文），不是成品要求 |

補充使用者原話（2026-12-15 /project-run 提問回覆）：
> 我的原本想法是，所有 session 都不處理 git 相關事務
> 全部都登記到表格
> 只有一個專門處理的 session 負責消化表格

## Reuse 決定

- 重用：`git-queue-sheet.ps1`（排隊表、列格式、heartbeat）、`merge-ff`/`Invoke-FastForwardVerified`、`push-branch`、`sync-upload-ahead` 的 bundle/scp 做法、`tests/fixtures/offline-fixture.ps1`（離線假 NAS）、`SGB_QUEUE_FAKE_FILE`。
- 不新建資產：在既有 synology-git-backend 內新增兩個動作（`outbox-submit`、`outbox-drain`），沒有現成動作能做到「登記後不取鎖、由單一 drainer 逐筆消化」，所以擴充而非另建。

## Plan

- `outbox-submit`：把要發布的 commit 打成 bundle、scp 到 NAS 工作樹外的暫存目錄、在排隊表登記一列「待處理」，立即回傳 token；不取 NAS 鎖、不排隊等待、不碰 NAS 主工作樹。
- `outbox-drain`：走既有排隊＋NAS 鎖路徑（第二個 drainer 會被序列化而找不到待處理列），同 repo 依表內先到先排逐列發布，結果寫回該列；衝突只標該列失敗，其餘照常。

## Branches

1. sgb-outbox-spec：SPEC 新增 §11、改寫 §3 EXECUTE 的「輪到才取 NAS 鎖」句（內容斷言先 RED）。
2. sgb-outbox-submit：`outbox-submit` + 離線測試（鎖被別人持有時登記立即完成）。
3. sgb-outbox-drain：`outbox-drain` + 離線測試（N 筆含 1 筆衝突，結果寫回對的列）。
4. sgb-outbox-docs：SKILL.md／README／§4 動作表／版本／capabilities／spec-gate baseline 同步。

## State Tracker

- 目前步驟：已 start；基準線完成（self-tests 38/38 綠、STATE 一致性 exit 0，無基準線紅）；Branch 已切分，尚未派發
- Branch 表：1 sgb-outbox-spec（COMPLETE，3 項 RED→GREEN）、2 sgb-outbox-submit（COMPLETE，1 項 RED→GREEN）、3 sgb-outbox-drain（COMPLETE，1 項 RED→GREEN）、4 sgb-outbox-docs（COMPLETE，1 項 RED→GREEN）、3 sgb-outbox-drain（待）、4 sgb-outbox-docs（待）
- 下一步：finalize execute-target，接著最終檢查（check-references、自測、check-spec-map、check-gate-ready、/spec-check）與結案；branch 1-4 皆 COMPLETE
- 備註：branch 完成時 sgb 自測曾因別的 session 同時寫共用 audit log 而誤紅，等空檔重試後 close-context 通過；檢查腳本放在 item 的 checks/ 資料夾

## Session Log

- 2026-12-15：item 取自本機 clone（b6d0ea94，NAS 由別的 session 上傳後同步）；草稿 4 條經使用者回覆後縮成 2 條，simply-check 跑過一次；ob-1、ob-2 使用者確認原話已記錄。
- PROJECT-RUN-MARK: start at=2026-12-15T18:48:48+08:00

Label: baseline-self-tests
Recorded command: powershell -NoProfile -File C:\Users\User\.claude\skills\execute-item\script\run-self-tests.ps1 -AssetPath C:\Users\User\.claude\skills\synology-git-backend
```text
GREEN check-remote-sync-paths-and-eol.ps1
GREEN delete-bundle-docs.ps1
GREEN docs-real-upstream-tip.ps1
GREEN fetch-upstream-ref-no-identity-config.ps1
GREEN fetch-upstream-ref-real-tip.ps1
GREEN git-queue-fail-detail-v2330.ps1
GREEN git-queue-sheet-v2320.ps1
GREEN guided-messages-docs.ps1
GREEN merge-ff-head-verified.ps1
GREEN no-stale-deployment-copy-pointer.ps1
GREEN publish-restore-local-copy.ps1
GREEN realign-main-tree-behavior.ps1
GREEN reclaim-uploads-behavior.ps1
GREEN record-note-result-docs.ps1
GREEN run-regression-pull-autostash.ps1
GREEN synology-git-backend-bullet-2.ps1
GREEN synology-git-backend-call-convention-v2171.ps1
GREEN synology-git-backend-merge-ff-v2190.ps1
GREEN synology-git-backend-new-coauthoredby-fallback-removed.ps1
GREEN synology-git-backend-new-identity-defaults-v2160.ps1
GREEN synology-git-backend-new-invoke-publishcore-staged-fix.ps1
GREEN synology-git-backend-new-local-path-normalizer-v2132.ps1
GREEN synology-git-backend-new-native-publish-verify-recommend.ps1
GREEN synology-git-backend-new-publish-staged-deletion-v2130.ps1
GREEN synology-git-backend-new-remote-root-normalizer-v2131.ps1
GREEN synology-git-backend-new-section-summary.ps1
GREEN synology-git-backend-pull-autostash-v2170.ps1
GREEN synology-git-backend-read-ref-v2200.ps1
GREEN synology-git-backend-realign-main-tree-v2270.ps1
GREEN synology-git-backend-rebase-continue-v2180.ps1
GREEN synology-git-backend-reclaim-uploads-v2280.ps1
GREEN synology-git-backend-spec-gate-no-new.ps1
GREEN upload-guard-behavior.ps1
GREEN upload-guard-runner-scope.ps1
GREEN upload-guard-static.ps1
GREEN upstream-baseline-behavior.ps1
GREEN upstream-baseline-static.ps1
GREEN version-above-baseline.ps1
SELF-TESTS: run=38 green=38 red=0
SELF-TESTS-EXIT: 0
```
exit=0

Label: baseline-state-consistency
Recorded command: powershell -NoProfile -File C:\Users\User\.claude\skills\project-run\script\check-state-items-consistency.ps1 -ProjectPath C:\Users\User\.claude\agent-space-rumi\project\synology-agent-script-maintain
```text
(no output)
```
exit=0

Label: baseline-self-tests
Recorded command: powershell -NoProfile -File C:\Users\User\.claude\skills\execute-item\script\run-self-tests.ps1 -AssetPath C:\Users\User\.claude\skills\synology-git-backend
```text
GREEN check-remote-sync-paths-and-eol.ps1
GREEN delete-bundle-docs.ps1
GREEN docs-real-upstream-tip.ps1
GREEN fetch-upstream-ref-no-identity-config.ps1
GREEN fetch-upstream-ref-real-tip.ps1
GREEN git-queue-fail-detail-v2330.ps1
GREEN git-queue-sheet-v2320.ps1
GREEN guided-messages-docs.ps1
GREEN merge-ff-head-verified.ps1
GREEN no-stale-deployment-copy-pointer.ps1
GREEN publish-restore-local-copy.ps1
GREEN realign-main-tree-behavior.ps1
GREEN reclaim-uploads-behavior.ps1
GREEN record-note-result-docs.ps1
GREEN run-regression-pull-autostash.ps1
GREEN synology-git-backend-bullet-2.ps1
GREEN synology-git-backend-call-convention-v2171.ps1
GREEN synology-git-backend-merge-ff-v2190.ps1
GREEN synology-git-backend-new-coauthoredby-fallback-removed.ps1
GREEN synology-git-backend-new-identity-defaults-v2160.ps1
GREEN synology-git-backend-new-invoke-publishcore-staged-fix.ps1
GREEN synology-git-backend-new-local-path-normalizer-v2132.ps1
GREEN synology-git-backend-new-native-publish-verify-recommend.ps1
GREEN synology-git-backend-new-publish-staged-deletion-v2130.ps1
GREEN synology-git-backend-new-remote-root-normalizer-v2131.ps1
GREEN synology-git-backend-new-section-summary.ps1
GREEN synology-git-backend-pull-autostash-v2170.ps1
GREEN synology-git-backend-read-ref-v2200.ps1
GREEN synology-git-backend-realign-main-tree-v2270.ps1
GREEN synology-git-backend-rebase-continue-v2180.ps1
GREEN synology-git-backend-reclaim-uploads-v2280.ps1
GREEN synology-git-backend-spec-gate-no-new.ps1
GREEN upload-guard-behavior.ps1
GREEN upload-guard-runner-scope.ps1
GREEN upload-guard-static.ps1
GREEN upstream-baseline-behavior.ps1
GREEN upstream-baseline-static.ps1
GREEN version-above-baseline.ps1
SELF-TESTS: run=38 green=38 red=0
SELF-TESTS-EXIT: 0
```
exit=0
- 2026-12-15：基準線 sgb self-tests 38/38 綠、STATE 一致性 exit 0；Reuse／Plan／4 個 branch 寫入 item；branch 1（SPEC §11＋§3 EXECUTE 改寫）RED→GREEN→COMPLETE（audit 行 exec-20261215-sgb-outbox-spec，items=3）
- 2026-12-15：branch 2（outbox-submit：thin bundle 傳 NAS temp＋表格新增「待處理」列，不取鎖）RED（對 HEAD 複本 7 項失敗）→GREEN→COMPLETE（audit 行 exec-20261215-sgb-outbox-submit items=1）；為讓 spec-gate 自測維持綠，同 branch 補了 SKILL/README 動作清單與計數 44、spec-gate 的 read-only 分類、兩個自測的計數字面值；版本升級與 outbox-drain 文件留給 branch 3/4。下一步：branch 3。
- 2026-12-15：branch 3（outbox-drain：單一 drainer 依表格順序 fast-forward／cherry-pick 套用 bundle、push 並驗證已在上游、結果寫回各自那一列，衝突列標 FAIL:CONFLICT 不影響其他列）RED（對 HEAD 複本 9 項失敗）→GREEN→COMPLETE（audit 行 exec-20261215-sgb-outbox-drain items=1）；同 branch 補動作計數 45（SKILL/README/兩個自測）。下一步：branch 4（§4 動作表、版本 v2.40.0）。
- 2026-12-15：branch 4（文件與版本：SKILL.md／README／SPEC §4 動作表寫入 outbox-submit／outbox-drain，版本統一 v2.40.0，含各版本釘選的測試）RED（對 HEAD 複本 7 項失敗）→GREEN→COMPLETE（audit 行 exec-20261215-sgb-outbox-docs items=1）；自測 38/38 綠。下一步：finalize target、最終檢查。
