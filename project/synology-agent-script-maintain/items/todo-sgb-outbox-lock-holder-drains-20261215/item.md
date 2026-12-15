# outbox 改成「誰先拿到鎖誰消化」，不留專用 session

來源：2026-12-15，接在 `done-sgb-async-publish-outbox-single-drainer-20261215`（sgb v2.40.0）之後。使用者原話：

> 這個實務上我怎麼呼叫還是他會自己處理
> 還要考慮現在會有很多台電腦會登記
> 也不一定哪一台電腦會有那個處理的 session
> 這些都要考量進去
> 不然就是第一個開始處理持鎖的就是負責消化的 session
> 一直消化到沒有東西消化再處理
> 幫我規畫一下這樣的作法可不可行
> 好 建成 item 並用 /project-run 執行

## 現象

v2.40.0 的 `outbox-submit` 和 `outbox-drain` 都要手動呼叫：沒有排程、hook 或常駐程式觸發消化，一般 `publish` 也沒有預設走 submit；多台電腦登記時，也不一定有哪台有專門的消化 session。

## 規畫（2026-12-15，已通過 simply-check）

1. `outbox-drain` 改成迴圈：處理完目前 pending 的列後重查表格，直到沒有 pending 才放鎖。
2. `outbox-submit` 登記後只試一次取鎖（鎖逾時 0 秒）：拿到就當 drainer 消化到空；拿不到（有人持鎖）就回 pending 並立即結束。
3. 持鎖者放鎖後再查一次表格，還有 pending 就再試取鎖（補上「試鎖失敗發生在放鎖之前」的競態，不用輪詢）。

已查證：bundle 在 NAS `/tmp`、排隊表共用，`outbox-drain` 只用 ssh，不需要本機 clone，任何一台電腦都能消化別台登記的列；NAS 鎖逾時 0 秒只試一次（讀程式碼推斷，需實測）。drainer 中途當掉時，鎖約 600 秒後失效，已 push 的列下次被判定已在上游，直接標 done。

限制：submit 拿不到鎖時不等結果；持鎖者當掉時，pending 的列要等下一次有人 submit 或 drain 才會被處理。

這會改到 SPEC §11：ob-1 現在寫「不取 NAS 鎖」、ob-2 寫「只有一個專門的處理者」，都要改寫，並逐條問使用者確認（`/project-run` 開始前）。使用者這輪的原話也要逐字補進 `skill/synology-git-backend/USER-PROMPT.md`。

## 目標 SPEC 改寫

目標 SPEC：`project/synology-agent-script-maintain/Synology-git-backend-SPEC.md`

改寫第 11 節「非同步發布」：ob-1、ob-2 改寫，新增 ob-3。§3、§4 不改。

條文內容：

- ob-1（改寫）：session 要發布時，把需求登記到表格後立即結束；登記時只試一次取 NAS 鎖、不等待；別人持有鎖時登記照樣立即完成、沒有 LOCK_TIMEOUT
- ob-2（改寫）：沒有專用處理者；哪個呼叫拿到鎖就是消化者，照同 repo 先到先排處理每一筆，結果寫回該列，放鎖前重查表格，一直消化到沒有 pending 才放鎖；任何一台電腦都能消化別台登記的列；發布完成仍照 §3 VERIFY
- ob-3（新增）：消化者放鎖後再查一次表格，還有 pending 就再試取鎖，所以登記時試鎖失敗的那一筆不會被漏掉

| clause | 使用者確認原話 |
|---|---|
| ob-1 | 對，照這樣寫 |
| ob-2 | 對，照這樣寫 |
| ob-3 | 對，照這樣寫 |

| # | 使用者原話 | 對應 |
|---|---|---|
| 1 | 這個實務上我怎麼呼叫還是他會自己處理 | ob-1、ob-2 |
| 2 | 還要考慮現在會有很多台電腦會登記 | ob-2 |
| 3 | 也不一定哪一台電腦會有那個處理的 session | ob-2 |
| 4 | 這些都要考量進去 | ob-2、ob-3 |
| 5 | 不然就是第一個開始處理持鎖的就是負責消化的 session | ob-2 |
| 6 | 一直消化到沒有東西消化再處理 | ob-2、ob-3 |
| 7 | 幫我規畫一下這樣的作法可不可行 | 範圍外：已完成（simply-check SIMPLY PASS），不是成品要求 |
| 8 | /initiative /simply-check | 範圍外：對 agent 工作方式的指示，已執行，不是成品要求 |
| 9 | 好 建成 item 並用 /project-run 執行 | 範圍外：執行指示，不是成品要求 |

## Reuse 決定

- 重用：v2.40.0 既有 `outbox-submit`、`outbox-drain`、`Get-SgbOutboxPending`、`Set-SgbOutboxRowResult`、`Enter-RemoteLock`（`-LockTimeoutSec`）、`tests/fixtures/offline-fixture.ps1`、`SGB_QUEUE_FAKE_FILE`。
- 不新建資產：在既有兩個動作上改行為，沒有新動作。

## Plan

- `outbox-drain`：處理完一輪 pending 後重查表格，直到沒有 pending 才放鎖；放鎖後再查一次，還有 pending 就再試取鎖（只試一次）。
- `outbox-submit`：登記後試一次取鎖（逾時 0 秒）；拿到就以消化者身分呼叫 drain 邏輯消化到空，沒拿到就回 pending 立即結束。
- 文件：SPEC §11 改寫、SKILL.md／README／版本／capabilities／spec-gate baseline 同步，使用者原話逐字補入 `skill/synology-git-backend/USER-PROMPT.md`。

## Branches

1. sgb-lhd-spec：SPEC §11 改寫 ob-1、ob-2，新增 ob-3（內容斷言先 RED）。
2. sgb-lhd-drain：`outbox-drain` 迴圈消化到空＋放鎖後重查再試鎖，離線測試。
3. sgb-lhd-submit：`outbox-submit` 登記後試鎖一次、拿到就消化，離線測試。
4. sgb-lhd-docs：SKILL.md／README／版本／capabilities／spec-gate baseline／USER-PROMPT.md 同步。

## State Tracker

- 目前步驟：branch 4 COMPLETE，進行最終檢查
- Branch 表：

| # | branch | 狀態 |
|---|---|---|
| sgb-lhd-spec | sgb-lhd-spec | COMPLETE |
| sgb-lhd-drain | sgb-lhd-drain | COMPLETE |
| sgb-lhd-submit | sgb-lhd-submit | COMPLETE |
| sgb-lhd-docs | sgb-lhd-docs | COMPLETE |

- 下一步：check-references → check-gate-ready → fresh /spec-check → 收尾封存
- 備註：無

## Session Log

- 2026-12-15：item 建立（27899013）；使用者逐條確認 ob-1、ob-2、ob-3（「對，照這樣寫」）；simply-check 規畫已 SIMPLY PASS。
- 2026-12-16：start 標記後 branch 1 COMPLETE（SPEC §11 改寫 ob-1、ob-2、新增 ob-3；RED 6 FAIL→GREEN 全 ok）。注意：new-context／close-context 的 sgb 自測偶因其他 session 同時寫 asset 目錄的 audit log 而變紅，重跑即綠。

Label: spec-map
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/project-run/script/check-spec-map.ps1 -ItemPath C:/Users/User/.claude/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-outbox-lock-holder-drains-20261215/item.md
```text
GREEN: target SPEC map is complete (3 changed clauses, 9 correspondence rows)
```
exit=0
- PROJECT-RUN-MARK: start at=2026-12-15T23:02:06+08:00

### 基準線（Baseline）

基準線結果：self-tests 38/38 綠（SELF-TESTS: run=38 green=38 red=0）、STATE 一致性 exit 0，無基準線紅。

Label: baseline-self-tests
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/execute-item/script/run-self-tests.ps1 -AssetPath C:/Users/User/.claude/skills/synology-git-backend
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
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath C:/Users/User/.claude/agent-space-rumi/project/synology-agent-script-maintain
```text
(no output)
```
exit=0
- 2026-12-16：branch 2 COMPLETE（outbox-drain 消化到空、放鎖後重查再試鎖；RED 6 FAIL→GREEN：lock-holder-drains／drain／submit／docs 四組全 ok）。backend 改動在 skill/synology-git-backend（junction），隨本 commit 一併進 repo。
- 2026-12-16：branch 3 COMPLETE（outbox-submit 登記後試鎖一次：拿到鎖就消化含自己的列、他人持鎖立即結束不報 LOCK_TIMEOUT；RED 2 FAIL→GREEN 五組測試全 ok；順帶修 outbox-submit.tests 既有的列讀取寫法，多列時會誤判）。
- 2026-12-16：branch 4 COMPLETE（版本 v2.41.0：backend／git-queue-sheet／SKILL／README／USER-PROMPT 同步，七個版本釘住測試改 2.41.0；RED D4、D5 FAIL→GREEN 十組測試＋self-tests 38/38；順帶刪掉 SKILL.md 開頭誤混入的兩行 git 雜訊，stash-actions 測試因此恢復）。
