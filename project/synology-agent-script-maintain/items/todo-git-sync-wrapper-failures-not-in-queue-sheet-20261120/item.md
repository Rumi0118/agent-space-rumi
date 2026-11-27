# git-sync-upload-ahead 在 wrapper 層失敗時，git 排隊表沒有任何紀錄

- 建立：2026-11-20
- 類型：缺口（synology-agent-script `git-sync-*` × synology-git-backend 排隊表）

## 使用者原話（2026-11-20）

> 你下面說的這些問題都沒有記錄到表格上
> 你這樣之後想要改進就查不到資料找不到原因
>
> 先跟我說為什麼沒有記錄
> 怎麼改善可以讓下一次會有記錄
> 提案要先通過 simply-check 再給我

（「下面說的這些問題」＝同一 session 回報的：agent-workspace `df7f9c18` 發布不出去，因 merge origin/master 被另一 session 未提交的 `agent-workspace-maintain/items/todo-deployed-commands-drift-install-blocked-by-dirty-clone/item.md` 擋住。）

## 案例（2026-11-20，10401-DT-010，agent-workspace）

| 次 | wrapper 結果 | 排隊表 |
|---|---|---|
| 1 | backend 上傳成功 `5f73987`，之後本機對齊時 `ok:false reason:dirty-worktree` | 只有 backend 那列 `sync-upload-ahead 完成 OK 5f73987`；dirty-worktree 沒記 |
| 2 | 上傳前預檢：本機與 origin 分岔且工作樹 dirty，不能 rebase，`Nothing was uploaded` | 沒有任何列 |
| 3 | 手動 `git merge origin/master` 被別人 dirty 檔擋（`would be overwritten by merge`），再跑 wrapper 同第 2 次 | 沒有任何列 |

同 session 另有 agent-space-rumi：wrapper 預檢 rebase 衝突（`STATE.md`）自動 abort → agent 手動 `git merge origin/master`、手解 STATE.md 衝突後發布 `aa626d3`；表上同樣沒有任何列。

使用者追加原話（2026-11-20）：

> 這些 git 操作問題也都沒有在表格上面

> 預檢失敗或對齊失敗 都是失敗
> 不要用 NOTE 粉飾太平

回補：2026-11-20 02:33Z 用 backend `record-note` 補了 5 列（第 144–148 列，L 欄 `session 8f2085b9 / 2026-11-20`），原本結果欄是 `NOTE`；使用者指出失敗不能記成 NOTE 後，直接改 H 欄為 `FAIL:DIRTY_WORKTREE_AFTER_UPLOAD`、`FAIL:DIVERGED_DIRTY_NO_UPLOAD`、`FAIL:MERGE_BLOCKED_BY_OTHER_SESSION_DIRTY`、`FAIL:REBASE_CONFLICT_ABORTED`；第 148 列（手動 merge 成功）一度改成 `OK aa626d3 (manual merge after FAIL)`，simply-check 第 5 輪指出重複 backend 自己的 OK 列後改回 `NOTE`。

## 為什麼沒有記錄

- 排隊表只由 backend 寫：`git-queue-sheet.ps1` 的 `Enter-SgbQueue`／`Complete-SgbQueue` 只在 backend「會取 NAS 鎖的動作」裡跑（`Synology-git-backend-SPEC.md:46`）。
- `git-sync-upload-ahead` 的預檢（分岔、dirty、rebase 衝突）在 synology-agent-script 裡、呼叫 backend 之前就 throw，backend 沒被呼叫 → 沒有列。
- 上傳後的本機對齊（`Complete-UploadAlignment`）在 backend 那列已關成 `OK` 之後才跑 → 對齊失敗寫不進去。
- synology-agent-script 沒有任何呼叫 `queue-hold`／`queue-release` 的地方。
- agent 手動做的 git 操作（merge、解衝突、被別人 dirty 檔擋住而停手）完全不經過 backend。backend v2.34.0 已有 `record-note`（`Synology-git-backend-SPEC.md:74`，來源 `archive/done-sgb-sync-local-clone-and-record-note-20261119` 使用者原話「這個表一個大功用就是記錄這些方便日後改善」），但 synology-agent-script、git-fix 與 agent-framework 的 skills／commands 都沒有任何規則要 agent 在這些時候呼叫它，所以本 session 也沒呼叫。

## 相關

- [todo-sgb-git-queue-fail-detail-20261119](todo-sgb-git-queue-fail-detail-20261119.md)（DONE，sgb v2.33.0）：backend 列加 I～M 欄（摘要／細節／持有時間／工作識別／版本）。仍只有 backend 寫表，不涵蓋本 item 的 wrapper 層失敗；P1 寫入時沿用 I 摘要、J 細節欄放原因與擋住的檔案／commit。

## 提案（第 4 輪修訂：失敗一律記成 FAIL，不用 NOTE）

| # | 提案 |
|---|---|
| P3 | (a) backend `record-note` 加 `-Result <text>`，只接受 `FAIL:<CODE>`，沒給時照舊寫 `NOTE`；格式跟 backend 自己的 FAIL 列一致（`Get-SgbQPrimary` 的 `FAIL:<code>`）。(b) `git-sync-*` wrapper 在 backend 不會留列的失敗（呼叫 backend 前的預檢失敗、backend 列已關成 OK 之後的本機對齊失敗）結束前呼叫 `record-note -Result FAIL:<CODE>`，Summary＝原因，Detail＝branch、commit、擋住或衝突的檔案。(c) synology-agent-script SKILL 的 `git-sync-*` 段加一條：wrapper 失敗後 agent 自己做的 git 處理也用 `record-note` 記一列，處理失敗（被擋、停手、衝突解不掉）記 `-Result FAIL:<CODE>`，失敗不可只記 `NOTE`；手動處理成功照舊記 `NOTE`（之後的發布由 backend 自己寫 OK 列） |

## simply-check

第 1 輪（P1、P2）2026-11-20，局外唯讀 agent 答（原文）：

simply-1 | yes | evidence: Synology-git-backend-SPEC.md:46；todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120.md:8,12；todo-sgb-git-queue-sheet-20261118.md:35,40；git-queue-sheet.ps1:462-520 | deviation:

判定：SIMPLY PASS。附帶影響（agent 提出）：整段 hold 會讓同 repo 其他機器多等本機預檢與對齊的時間。

第 2 輪（P1、P2、P3）2026-11-20，局外唯讀 agent 答（原文）：

simply-1 | no | evidence: todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120.md:49-51 (提案 table); Synology-git-backend-SPEC.md:46,74; git-queue-sheet.ps1:579-618 (queue-hold/queue-release/Invoke-SgbRecordNote); archive/done-sgb-sync-local-clone-and-record-note-20261119/item.md:9,40 | deviation: P1 (holding the queue for the whole `git-sync-upload-ahead` span with queue-hold, `-QueueToken` and queue-release) and P2 (a new `-QueueResult` parameter on queue-release) add mechanisms that merging with P3 could replace: the wrapper can write its own result (`OK <sha7>` or `FAIL:<reason>` plus the blocking file or commit) with the existing `record-note -Summary -Detail` (SPEC:74, the user's words 「這個表一個大功用就是記錄這些方便日後改善」). That needs no new backend parameter. The longer queue hold, which makes other machines wait through local pre-checks and alignment, has no source; the user ruling cited for queue-hold is about batch uploads not being cut in on, not about recording results.

判定：SIMPLY FAIL。處理：P1、P2 刪除，wrapper 自身結果併入 P3(a)（見上方提案表）。

第 3 輪（P3）2026-11-20，局外唯讀 agent 答（原文）：

simply-1 | no | evidence: todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120.md:49 (P3), :36-37; project/synology-agent-script-maintain/Synology-git-backend-SPEC.md:46,74; archive/done-sgb-sync-local-clone-and-record-note-20261119/item.md:9,40 | deviation: P3(a) makes the wrapper call `record-note` "在任何失敗結束前" (before any failed exit). That includes failures the backend already writes as a FAIL queue row (SPEC:46 「每筆排隊列都記下結果」). For those, P3(a) adds a duplicate NOTE row that nothing calls for. The item's own sources only find gaps in the wrapper's pre-checks before the backend is called and in local alignment after the backend row is closed (item:36-37). So (a) should be limited to those two cases. The rest of P3(a) and all of P3(b) point to SPEC:74 and the user's words.

判定：SIMPLY FAIL。處理：P3(a) 限縮到預檢失敗與對齊失敗兩種（見上方提案表）。

第 4 輪（P3 限縮後）2026-11-20，局外唯讀 agent 答（原文）：

simply-1 | yes | evidence: todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120.md:49 (P3), :8-13, :29, :35-39; project/synology-agent-script-maintain/Synology-git-backend-SPEC.md:46-47,74; archive/done-sgb-sync-local-clone-and-record-note-20261119/item.md:9,36,40; skill/synology-agent-script/SKILL.md:237-259; skill/synology-git-backend/git-queue-sheet.ps1:597-602 | deviation:

判定：SIMPLY PASS。

第 5 輪（P3 改成失敗記 FAIL）2026-11-20，局外唯讀 agent 答（原文）：

simply-1 | no | evidence: todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120.md:52 (P3), :25, :27-32, :89; Synology-git-backend-SPEC.md:46-47,74; git-queue-sheet.ps1:519-535,597-617; archive/done-sgb-sync-local-clone-and-record-note-20261119/item.md:9; skill/synology-agent-script/SKILL.md:224-259 | deviation: P3(a) accepts `OK <sha7>` and P3(c) says to record a successful manual fix as `-Result OK <sha7>`, and neither has a source. The user's rulings (item:31-32, :89) only require failures to be written as FAIL instead of NOTE. A successful manual merge is not a failure, so it can stay a NOTE row (the default), and the `OK <sha7>` value can be deleted. In the item's own case (:25), the publish of `aa626d3` after the manual merge goes through the backend. The backend already writes its own `OK <sha7>` row for that publish (SPEC:46, `Get-SgbQPrimary` at git-queue-sheet.ps1:527-530), so the extra OK row is a duplicate. This is the same kind of duplicate that round 3 removed. The FAIL parts of (a), (b) and (c) are backed by SPEC:74 and the user's words.

判定：SIMPLY FAIL。處理：刪除 `OK <sha7>`，`-Result` 只接受 `FAIL:<CODE>`；第 148 列改回 `NOTE`。

第 6 輪 2026-11-20，局外唯讀 agent 答（原文）：

simply-1 | yes | evidence: todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120.md:52 (P3), :8-13, :29, :31-32, :38-42, :95; Synology-git-backend-SPEC.md:46-47,74; git-queue-sheet.ps1:519-535,597-618; archive/done-sgb-sync-local-clone-and-record-note-20261119/item.md:9,36-40; skill/synology-agent-script/SKILL.md (no record-note rule today) | deviation:

判定：SIMPLY PASS。

## 裁決

2026-11-20 使用者以 AskUserQuestion 回答「要照 /project-run 實作嗎？」：

> 都上傳
> 我在另外一台電腦做

→ 採 P3，實作在另一台電腦進行。

之後使用者指出「預檢失敗或對齊失敗 都是失敗／不要用 NOTE 粉飾太平」→ P3 改為第 4 輪修訂版（失敗記 `FAIL:<CODE>`），已重跑 simply-check（第 5 輪 FAIL 修正後第 6 輪 PASS）；實作仍照「都上傳／我在另外一台電腦做」在另一台電腦進行。

## Contract

### 目標與必須存在的成果

讓 `git-sync-upload-ahead` 在 wrapper 層的失敗，以及 agent 在 wrapper 失敗後自己做的 git 處理，都留在「git 排隊」表上，而且失敗記成 `FAIL:<CODE>`，不記成 `NOTE`（採 P3 第 4 輪修訂版）。

成果：(a) backend `record-note` 新增 `-Result FAIL:<CODE>`，沒給時照舊寫 `NOTE`；(b) wrapper 在 backend 不會留列的失敗（呼叫 backend 前的預檢失敗、backend 列已關成 OK 之後的本機對齊失敗）結束前呼叫 `record-note -Result FAIL:<CODE>`；(c) synology-agent-script SKILL 的 `git-sync-*` 段加一條規則；對應離線測試、版本與 SPEC／SKILL／README 同步、已發布。範圍外：`git-sync-*` 其他 action（ff、test-merge、branches）、queue-hold／queue-release、其他 skill 與共用收尾 SKILL。

### 驗收標準

1. backend `record-note` 新增 `-Result <text>`：值為 `FAIL:<CODE>`（CODE 只含大寫字母、數字、底線）時，寫入的那一列 H 欄（結果）等於該值，I／J 欄照 `-Summary`／`-Detail`；evidence：`skill/synology-git-backend/tests/sync-local-clone-record-note.tests.ps1` 的 `-Result` 寫列斷言 GREEN（結束碼 0）。
2. 沒給 `-Result` 時 `record-note` 行為不變，H 欄仍是 `NOTE`；evidence：同一測試檔既有的 N1 至 N4 斷言仍 GREEN。
3. `-Result` 的值不是 `FAIL:<CODE>` 格式（例如 `OK abc1234`、`NOTE`、小寫 `fail:x`、`FAIL:` 後為空）一律拒絕：結束碼非 0、不寫列、`status` 為 BLOCKED、`code` 為 `ARGUMENT_INVALID`；evidence：同一測試檔的拒絕斷言 GREEN。
4. 表不可用（SHEET_DOWN）時，帶 `-Result` 的 record-note 進 backlog，之後 flush 寫出的那一列 H 欄仍是該 `FAIL:<CODE>`，不變成 `NOTE`；evidence：同一測試檔的 backlog 斷言 GREEN。
5. wrapper `git-sync-upload-ahead` 的每一種呼叫 backend 前的預檢失敗（NAS 主樹 merge-ff 被拒、分岔且工作樹 dirty 不能 rebase、rebase 衝突已 abort、`origin/<branch>` 解不出 commit、分岔、上傳基準不是真正上游 tip）結束前恰好呼叫一次 `record-note -Result FAIL:<CODE>`；Summary 是失敗原因，Detail 含 branch、commit 與擋住或衝突的檔案（有的話）；wrapper 原本的例外與非 0 結束碼不變；evidence：`skill/synology-agent-script/tests/git-sync-upload-ahead.tests.ps1` 新增的預檢失敗情境（stub backend 記錄每次 record-note 呼叫的參數）斷言 GREEN（結束碼 0）。
6. backend 上傳成功後的本機對齊失敗（`Complete-UploadAlignment` 回 `ok:false` 的每個 `reason`，含 `dirty-worktree`）結束前恰好呼叫一次 `record-note -Result FAIL:<CODE>`，Summary 是原因，Detail 含 branch、published commit 與 dirty 檔案或未發布 commit（有的話）；wrapper 原本輸出的 JSON 與結束碼（`dirty-worktree` 為 0，其餘為 1）不變；evidence：同一測試檔新增的對齊失敗情境斷言 GREEN。
7. wrapper 不重複記錄：成功路徑不呼叫 `record-note`；backend 自己會留 FAIL 列的失敗（`sync-upload-ahead` 呼叫本身失敗）wrapper 不呼叫 `record-note`；evidence：同一測試檔的成功與 backend 失敗情境斷言 GREEN（`record-note` 呼叫次數為 0）。
8. 記錄失敗不影響原結果：wrapper 呼叫 `record-note` 本身失敗（backend 回非 0 或丟例外）時，wrapper 仍回報原本的失敗原因與結束碼，並印出一行 WARN 說明沒記到；evidence：同一測試檔的 record-note 失敗情境斷言 GREEN。
9. synology-agent-script 的 `SKILL.md` 的 `git-sync-*` 段含一條規則：wrapper 失敗後 agent 自己做的 git 處理也用 `record-note` 記一列；處理失敗（被擋、停手、衝突解不掉）用 `-Result FAIL:<CODE>`、不可只記 `NOTE`；處理成功仍記 `NOTE`；evidence：`skill/synology-agent-script/tests/self/` 新增的內容斷言腳本（RED 先於修改）經 `run-self-tests.ps1` 為 GREEN。
10. 版本與文件同步：backend 版本升為 v2.36.0——`synology-git-backend.ps1` 標頭、`describe` 的 `version`、`git-queue-sheet.ps1` 的 `$script:SgbQVersion`、`SKILL.md` frontmatter 四處一致；synology-agent-script 版本升為 v1.8.0——`script/synology-agent-script.ps1` 的 `describe` version 與 `SKILL.md` frontmatter 一致；文件描述由 `tests/self` 內容斷言決定：`skill/synology-git-backend/tests/self/record-note-result-docs.ps1` 斷言 `Synology-git-backend-SPEC.md`、backend `SKILL.md`、`README.md` 三檔都含 `record-note` 與 `-Result` 與 `FAIL:`，`skill/synology-agent-script/tests/self/wrapper-failure-record-docs.ps1` 斷言 wrapper `SKILL.md`、`README.md` 都含 `record-note -Result FAIL:`；兩支腳本 RED 先於修改、修改後 GREEN（結束碼 0）；另 `skill/synology-git-backend/tests/spec-gate/check-sgb-spec.ps1` 結束碼 0 且輸出 `SUMMARY mismatches=0`；evidence 記進 item `## Session Log`。
11. 既有測試不退化：基線紅名單固定存在 item 的 `## Baseline` 段（Baseline 步驟在修改前跑完下列指令並把每個紅項的名稱與輸出寫進該段，沒有紅項就寫「無」）；修改後 `skill/synology-git-backend/tests/run-offline.ps1` 結束碼 0，`skill/synology-agent-script/tests/git-sync-upload-ahead.tests.ps1` 離線項結束碼 0，兩個 skill 的 `tests/self` 以 `run-self-tests.ps1` 跑，紅的項目必須全部列在 `## Baseline` 段（「已紅」＝修改前基線就紅且名稱列在該段），不在該段的紅項即為 no；evidence：`script/record-command.ps1` 記進 item `## Session Log` 的輸出。
12. 範圍限制：改動只動 `skill/synology-git-backend/**`、`skill/synology-agent-script/**` 與 `project/synology-agent-script-maintain/**`；evidence：`git diff --name-only cc37b5e6cff609b5b5d01eba6b637a9cf47c4126..<本 run 的 commit>`（commit 記在 item `## State Tracker` 分支表）列出的路徑全在上述三個目錄內，記進 item `## Session Log`。
13. 發布與安裝後成立（總檢查在發布與安裝之後才跑）：變更已經 synology-git-backend 發布，`verify-published` 對本 run 的 commit 通過；`~/.claude/skills/synology-git-backend` 與 `~/.claude/skills/synology-agent-script` 部署位置的 ps1 `describe` 版本為 2.36.0（wrapper 為 v1.8.0）；evidence：`verify-published` 與兩個 `describe` 輸出，記進 item `## Session Log`。
14. 實機通過：以真實 backend 對真實「git 排隊」表執行一次 `record-note -Result FAIL:<CODE> -Summary ... -Detail ...`（內容不含密碼）後，表上多出一列 H 欄為該 `FAIL:<CODE>`（表不可用時進 backlog）；evidence：該指令輸出與該列位置（或 backlog）記進 item `## Session Log`。

### 使用者原話對照表

| # | verbatim sentence | pointer |
|---|---|---|
| 1 | 你下面說的這些問題都沒有記錄到表格上 | 5 to 8, 14 |
| 2 | 你這樣之後想要改進就查不到資料找不到原因 | 5 to 8, 14 |
| 3 | 先跟我說為什麼沒有記錄 | out of scope: 已在本 item「為什麼沒有記錄」段回答，不是成品需求 |
| 4 | 怎麼改善可以讓下一次會有記錄 | 1 to 4, 9 to 11 |
| 5 | 提案要先通過 simply-check 再給我 | out of scope: 對提案流程的要求，已於本 item 的 simply-check 第 6 輪 PASS 滿足，不是成品需求 |
| 6 | 這些 git 操作問題也都沒有在表格上面 | 5 to 9 |
| 7 | 預檢失敗或對齊失敗 都是失敗 | 1, 5, 6 |
| 8 | 不要用 NOTE 粉飾太平 | 1, 3, 5, 6, 9 |
| 9 | 都上傳 | 12, 13 |
| 10 | 我在另外一台電腦做 | out of scope: 使用者隨後在本機對本 item 下了 /project-run，以較新的指令取代「在另一台電腦做」；origin 上也還沒有任何實作 |

### 收尾後驗證（DONE 之後才做，不列入驗收標準）

- 改 `done-` 前綴、STATE.md 移到已完成、`archive_item.py` 封存：由主 session 於收尾後執行並把結果記進 item。

### Contract check output

`check-contract-ready.ps1`：GREEN: Contract is ready (14 acceptance criteria, 10 correspondence rows)

## Baseline

起點 commit cc37b5e6cff609b5b5d01eba6b637a9cf47c4126（改動前）：
- synology-git-backend：`run-self-tests` 35/35 綠；`run-offline` 無紅（verify-nasrev 在 HEAD 為 all PASS）。
- synology-agent-script `run-self-tests` 基線 6 紅：local-readme-matches-remote-noop-confirmed.ps1、nas-leg-msys-warning.ps1、ps1-ascii-and-portability.ps1、skill-md-seven-classifications.ps1、synology-git-backend-invariants-reverified.ps1（以上五支皆 reads outside the repo）、upload-ahead-publish-chain.ps1（FAIL: describe actions differ from the v1.3.9 list，另有 Complete-UploadAlignment checkout 一條，HEAD 也紅）。
- 實作中發現並修掉的回歸：後端參數 `$Result` 與其他 action 的 `$result` 變數同名（PowerShell 不分大小寫），使 nas-rev-sync 輸出變成 OrderedDictionary、verify-nasrev 9 FAIL；改為 `[Alias('Result')]$RecordResult` 後回綠。

## 執行指示

（2026-11-27，/auto-project-run review-5）

# 第 1 段：wrapper 失敗也記進排隊試算表

- 目標：wrapper 失敗也記進排隊試算表。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 做法：先對照現況驗收：已做到的部分附版本／commit 證據；有缺的才補做，補完跑 /gate-qa 後結案。
- 已裁決：（無）

## State Tracker

- 目前步驟：branch backend（b1、b2）execute-item COMPLETE（exec-20261120-gswf-backend，42 項，含 40 項 coverage 由手寫逐 bullet 靜態檢查腳本覆蓋）；已 commit 發布；下一步 wrapper branch（w1）、skill-docs branch（d1）
- 環境註記：本機 CPU 約 94%（使用者自己的 claude-allow-click／synoremote 常駐），backend 權威 tests/self 的 aggregator 與 git-queue-sheet-v2320 在預設 120 秒上限下判紅（-TimeoutSec 400 全綠 35/35），所以 coverage-pass 展開 40 項 bullet 改走逐項 cov artifact；artifact 放 ~/.claude/executions/cov-artifacts/exec-20261120-gswf-backend/。
- 事故註記：執行中曾因 export GIT_DIR 汙染 agent-framework clone，已修復並留 backup/polluted-gswf-20261120；之後改用 ~/.claude/.git gitdir 檔 shim（用完即刪），暫用 ~/.claude/commands/asset-set.md 墊片待收尾移除。
- 分支表：backend（git-queue-sheet.ps1、synology-git-backend.ps1、其 tests／docs／SPEC）；wrapper（synology-agent-script.ps1、tests、stub）；skill-docs（synology-agent-script SKILL.md／README.md，governed asset）
- 下一步：check-contract-ready、commit、轉資料夾、Contract review
- 本地佇列：已回收 0、待回收 2、BLOCKED 0、取消 0；下一步：等佇列回收 todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-1,todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-2
- 回收前不要自行製作

## Session Log

- 2026-11-20 run 3 開始讀 item 與程式碼；本機 clone 已 ff 到 cc37b5e（起點）。
- 2026-11-20 發布前 merge origin/master：另一個 session 已先以 v2.35.0 發布 stash-list/stash-show/stash-drop，本 run 的 backend 版本改為 v2.36.0（標頭、describe、SgbQVersion、SKILL frontmatter、相關測試與 cov-10 一併改；Contract 第 10、13 條的版本字樣同步改為 v2.36.0）。只是版本號順延，驗收內容不變。
- PROJECT-RUN-MARK: start at=2026-11-20T11:07:31+08:00

## Contract review log

Dispatch issued for round 1.

Dispatch issued for round 1.

### Contract review round 1

```text
contract-review-1 | yes | evidence: item.md 使用者原話段與對照表 | deviation:
contract-review-2 | no | evidence: item.md ## Contract 驗收標準第 11、10、13 條 | deviation: 第 11 條沒寫基線紅名單位置；第 10 條文件描述沒有判定腳本；第 13 條 wrapper 版本號未寫出
contract-review-3 | no | evidence: item.md ## Contract 驗收標準第 10、11 條 | deviation: 第 10 條沒說去哪個檔看與什麼算符合；第 11 條沒說在哪看基線與什麼算已紅
```

Verdict: CONTINUE (round 1, no on question 2,3)
Script output (exit 1): CONTINUE: round 1, no on question 2,3; amend the Contract (SKILL section 15 point 6), run check-contract-ready.ps1, commit, then -Dispatch for a new fresh reviewer

Dispatch issued for round 2.

### Contract review round 2

```text
contract-review-1 | yes | evidence: item.md 使用者原話段與原話對照表 | deviation:
contract-review-2 | yes | evidence: item.md ## Contract 驗收標準 1 至 14 | deviation:
contract-review-3 | yes | evidence: item.md ## Contract 驗收標準 10、11、13、14 | deviation:
```

Verdict: PASS (round 2, all three questions yes)
Script output (exit 0): PASS: round 2, all three questions yes; the Contract is fixed for the run
Contract hash at PASS: 7ce9ce937113ba5f

## 本地佇列

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120/item.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-1 | `delegate/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-1/out/` | 待回收 |
| todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-2 | `delegate/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-2/out/` | 待回收 |
