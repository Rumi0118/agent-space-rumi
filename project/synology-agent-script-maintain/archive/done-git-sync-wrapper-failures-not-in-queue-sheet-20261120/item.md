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
10. 版本與文件同步：backend 版本不低於 v2.36.0（本 item 發布時為 v2.36.0，其後他項順延，現為 v2.37.0）——`synology-git-backend.ps1` 標頭、`describe` 的 `version`、`git-queue-sheet.ps1` 的 `$script:SgbQVersion`、`SKILL.md` frontmatter 四處一致；synology-agent-script 版本不低於 v1.8.0（現為 v1.12.0）——`script/synology-agent-script.ps1` 的 `describe` version 與 `SKILL.md` frontmatter 一致；文件描述由 `tests/self` 內容斷言決定：`skill/synology-git-backend/tests/self/record-note-result-docs.ps1` 斷言 `Synology-git-backend-SPEC.md`、backend `SKILL.md`、`README.md` 三檔都含 `record-note` 與 `-Result` 與 `FAIL:`，`skill/synology-agent-script/tests/self/wrapper-failure-record-docs.ps1` 斷言 wrapper `SKILL.md`、`README.md` 都含 `record-note -Result FAIL:`；兩支腳本 RED 先於修改、修改後 GREEN（結束碼 0）；另 `skill/synology-git-backend/tests/spec-gate/check-sgb-spec.ps1` 結束碼 0 且輸出 `SUMMARY mismatches=0`；evidence 記進 item `## Session Log`。
11. 既有測試不退化：基線紅名單固定存在 item 的 `## Baseline` 段（Baseline 步驟在修改前跑完下列指令並把每個紅項的名稱與輸出寫進該段，沒有紅項就寫「無」）；修改後 `skill/synology-git-backend/tests/run-offline.ps1` 的紅項必須全部列在 `## Baseline` 段（本機 Git Bash 環境下起點 commit 的 run-offline 本身就結束碼 1，故以「無新增紅項」為準，不以結束碼 0 為準），`skill/synology-agent-script/tests/git-sync-upload-ahead.tests.ps1` 離線項結束碼 0，兩個 skill 的 `tests/self` 以 `run-self-tests.ps1` 跑，紅的項目必須全部列在 `## Baseline` 段（「已紅」＝修改前基線就紅且名稱列在該段），不在該段的紅項即為 no；evidence：`script/record-command.ps1` 記進 item `## Session Log` 的輸出。
12. 範圍限制：改動只動 `skill/synology-git-backend/**`、`skill/synology-agent-script/**` 與 `project/synology-agent-script-maintain/**`；evidence：`git diff --name-only cc37b5e6cff609b5b5d01eba6b637a9cf47c4126..ea5248b0 -- skill project/synology-agent-script-maintain`（ea5248b0 為本 item 最後一個實作發布 commit，記在 item `## State Tracker` 分支表）列出的路徑全在上述三個目錄內（同範圍的其他機器同步 commit 帶入的 project/close-check-rumi 路徑不是本 item 的改動，不在此 pathspec 內），記進 item `## Session Log`。
13. 發布與安裝後成立（總檢查在發布與安裝之後才跑）：變更已經 synology-git-backend 發布，`verify-published` 對本 run 的 commit 通過；`~/.claude/skills/synology-git-backend` 與 `~/.claude/skills/synology-agent-script` 部署位置的 ps1 `describe` 版本不低於 2.36.0（wrapper 不低於 v1.8.0）；evidence：`verify-published` 與兩個 `describe` 輸出，記進 item `## Session Log`。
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
- synology-git-backend：`run-self-tests` 35/35 綠；`run-offline` 在起點 commit cc37b5e6 乾淨 worktree 實跑為 OFFLINE-TESTS: run=23 green=11 red=12（見 Session Log 的 backend-run-offline-at-start-commit-cc37b5e6 紀錄），紅項：audit-isolation、completed-after-verification、git-queue-sheet、offline-fixture、paths-noise-sidecar、push-files-archive-plan、result-contract、retry-idempotent、retry-paths-state-first、ssh-failclosed、two-hop-failure、verify-nasrev（除 ssh-failclosed 外皆為本機 Git Bash 下 fake remote 讀不到 /tmp/sgb-commit-msg-*.txt 的環境問題；ssh-failclosed 輸出行全為 PASS 但結束碼 1，原因未明）。前段「無紅」的記載是錯的，以此為準。
- synology-agent-script `run-self-tests` 基線 6 紅：local-readme-matches-remote-noop-confirmed.ps1、nas-leg-msys-warning.ps1、ps1-ascii-and-portability.ps1、skill-md-seven-classifications.ps1、synology-git-backend-invariants-reverified.ps1（以上五支皆 reads outside the repo）、upload-ahead-publish-chain.ps1（FAIL: describe actions differ from the v1.3.9 list，另有 Complete-UploadAlignment checkout 一條，HEAD 也紅）。
- 更正與補記（本輪重跑）：synology-git-backend 的 run-self-tests 在本機這次實際為 SELF-TESTS: run=36 green=33 red=3，紅的是 git-queue-sheet-v2320.ps1、git-queue-fail-detail-v2330.ps1（A1：fake remote 的 git commit 讀不到 /tmp/sgb-commit-msg-*.txt，fatal: could not read log file）與 run-regression-pull-autostash.ps1（它只是把前兩支的失敗再算一次，35 file(s), 2 failed）。同一支 git-queue-sheet-v2320.ps1 在起點 commit cc37b5e6 的乾淨 worktree 上跑也是 exit=1、同一個 A1 失敗（見 Session Log 的 backend-queue-sheet-at-start-commit-cc37b5e6 紀錄），所以這 3 紅是環境既有（本機 Git Bash 下 /tmp 路徑），不是本 item 改動造成；red=3 列為基線紅。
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

- 目前步驟：gate-qa 第三輪（新 subagent 兩組）全部 yes，PASS；下一步 closeout（check_archive_prefixes、archive_item、一致性檢查、run-mark end DONE、發布）
- 環境註記：本機 CPU 約 94%（使用者自己的 claude-allow-click／synoremote 常駐），backend 權威 tests/self 的 aggregator 與 git-queue-sheet-v2320 在預設 120 秒上限下判紅（-TimeoutSec 400 全綠 35/35），所以 coverage-pass 展開 40 項 bullet 改走逐項 cov artifact；artifact 放 ~/.claude/executions/cov-artifacts/exec-20261120-gswf-backend/。
- 事故註記：執行中曾因 export GIT_DIR 汙染 agent-framework clone，已修復並留 backup/polluted-gswf-20261120；之後改用 ~/.claude/.git gitdir 檔 shim（用完即刪），暫用 ~/.claude/commands/asset-set.md 墊片待收尾移除。
- 分支表：

| branch | 範圍 | 狀態 | commit |
|---|---|---|---|
| backend | git-queue-sheet.ps1、synology-git-backend.ps1、其 tests／docs／SPEC | COMPLETE | 7c905b8c |
| wrapper | synology-agent-script.ps1、tests、stub | COMPLETE | ea5248b0 |
| docs | synology-agent-script SKILL.md／README.md | COMPLETE | ea5248b0 |
- 下一步：check-contract-ready、commit、轉資料夾、Contract review
- 本地佇列：已回收 2、待回收 0、BLOCKED 0、取消 0；下一步：無

## Session Log

- 2026-11-20 run 3 開始讀 item 與程式碼；本機 clone 已 ff 到 cc37b5e（起點）。
- 2026-11-20 發布前 merge origin/master：另一個 session 已先以 v2.35.0 發布 stash-list/stash-show/stash-drop，本 run 的 backend 版本改為 v2.36.0（標頭、describe、SgbQVersion、SKILL frontmatter、相關測試與 cov-10 一併改；Contract 第 10、13 條的版本字樣同步改為 v2.36.0）。只是版本號順延，驗收內容不變。
- PROJECT-RUN-MARK: start at=2026-11-20T11:07:31+08:00
- 2026-12-01 collect todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-1 已回收 secs=221 model=opencode/beam-free J=5163
- 2026-12-01 collect todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-2 已回收 secs=559 model=ollama/gemma4:12b J=792
- PROJECT-RUN-MARK: resume at=2026-12-01T03:30:24+08:00

Label: check-references
Recorded command: powershell -NoProfile,-File,C:/Users/User/.claude/skills/project-run/script/check-references.ps1,-RepoRoot,C:/Users/User/.claude/agent-space-rumi,-Paths,skill/synology-git-backend/synology-git-backend.ps1,skill/synology-git-backend/git-queue-sheet.ps1,skill/synology-agent-script/script/synology-agent-script.ps1,skill/synology-agent-script/SKILL.md
```text
At line:1 char:11
+ -NoProfile,-File,C:/Users/User/.claude/skills/project-run/script/chec ...
+           ~
Missing argument in parameter list.
At line:1 char:17
+ -NoProfile,-File,C:/Users/User/.claude/skills/project-run/script/chec ...
+                 ~
Missing argument in parameter list.
    + CategoryInfo          : ParserError: (:) [], ParentContainsErrorRecordException
    + FullyQualifiedErrorId : MissingArgument
```
exit=1

Label: check-references
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/project-run/script/check-references.ps1 -RepoRoot C:/Users/User/.claude/agent-space-rumi -Paths skill/synology-git-backend/synology-git-backend.ps1,skill/synology-git-backend/git-queue-sheet.ps1,skill/synology-agent-script/script/synology-agent-script.ps1,skill/synology-agent-script/SKILL.md
```text
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/auto-project-run.md: - 由沒參與本輪改動、唯讀的 fresh subagent 回答，只給位置（simply-check 的 `SKILL.md`、targets、sources），不給說明；一個 subagent 可一次答多個 item，每個 item 一行答案。主 session 不自己回答，答案行原樣帶到 review-8。
commands/auto-project-run.md: 跑 `python3 skill/auto-project-run/script/list_runnable.py <專案根目錄> [--base <資料夾>]`，它依共用「item 內的交接段」的定義逐項判定（輸出格式見 `skill/auto-project-run/SKILL.md`）。處理過的 item 會因封存或新增 `- [ ]` 待裁決而不再列入。`RUNNABLE-COUNT 0` 就跳到 run-8。輸出最後一行 `NEXT:` 直接寫出下一步：有可跑的 item 時是排在最前面的 `RUNNABLE` 路徑，沒有時是 `run-8`；照這一行接著做就是下一步（2026-10-30 使用者裁示「先改機制／提案 1 照你說的方式修改」，原文見 `skill/auto-project-run/USER-PROMPT.md`）。
commands/memory-consolidate.md: | SKILL | 描述「做某件事該怎麼做／要避開什麼」，且有對應的現有 SKILL（掃 `~/.claude/skills/*/SKILL.md` 與 agent-space-rumi、agent-framework 的 `skill/`） | 併入該 SKILL 的 SKILL.md；慣例見 `asset-set` SKILL（規則放 SKILL.md、累積的踩雷放 wiki） |
commands/sgb-spec-gate.md:    Baseline mode: add `-BaselineFile "<skill-root>\tests\spec-gate\baseline-subjects.txt"`. The script then prints `NEW <check-id> <subject>` for a violation the baseline does not list and `STALE <check-id> <subject>` for a baseline entry that no longer occurs; exit 3 = NEW, exit 4 = STALE only, exit 1 = only baselined violations remain, exit 0 = none remain, exit 2 = usage error. Run it with the baseline before publishing any change to `synology-git-backend.ps1`; the baseline file may only shrink.
skill/git-fix/SKILL.md: NAS access goes only through `synology-git-backend.ps1` (`~/.claude/skills/synology-git-backend`, `-RemoteRoot /home/jenkins/<repo>`) and the `synology-agent-script` wrapper (Git Bash: `MSYS_NO_PATHCONV=1`); never a native `ssh` command on the NAS. When an action this procedure needs is missing, stop, record an item in synology-agent-script-maintain and add the action; do not work around it by hand. Local clones live under `~/.claude/<repo>`.
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - 完整 hook 邏輯、I/O 契約、CLI 參數判準、目錄結構、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/SKILL.md: **Migration background** (v1.6.0): before v1.5.4 this section had a built-in Script Gateway SOP + an "add a rule vs. wrap a script" decision table. On 2026-08-02 a diagnostic pass over the exec-log's 384 entries and 14 `[NO RULE]` entries found **zero candidates matching "dynamic -> wrap in script"** -- every dynamic pattern had already been pre-processed by asset-governance into a `.ps1`/`.exe` asset (`synology-git-backend.ps1`, `asset-governance-workflow.ps1`, `claude-allow-click.exe`, ...). What was left on the permission-lifecycle side was either "already a script but without blanket-rule coverage" or a "fixed CLI" -- both just need a rule added, so 你's provisions had no remaining use. Moving the section out lets each asset own a single responsibility.
skill/permission-lifecycle/SKILL.md: | (a) Raw ssh git write against `git.synology.inc` (`rumilu/claude-skills`) | `ssh` + `git.synology.inc` (quote-stripped scan) **and** `rumilu` + `commit\|push\|receive-pack` (raw, unstripped command) | Use `synology-git-backend.ps1 -Action write` / `push-files` instead -- raw ssh writes bypass its taxonomy check, stale-baseline guard, and mutex-lock atomicity. (The existing git-guard hook deliberately exempts `rumilu/` per Q2; this is a separate, narrower rule, not a modification of that one.) |
skill/permission-lifecycle/SKILL.md: **Rule (b) standing exemption (v1.22.0, user ruling 2026-10-16)**: a `synology-git-backend.ps1` call whose `-RemoteRoot` is `/home/jenkins/agent-workspace` or `/home/jenkins/agent-space-rumi` may carry `-Force` without the in-chat keyword (`Test-StandingForceAuth`, repo list `$StandingForceRepos` in the hook). It applies only when `-Force` occurs exactly once in the whole command, inside the backend call's own segment (the text after the script token, cut at `;`, `|`, `&&` or a newline), and that segment has exactly one `-RemoteRoot` naming an allowed repo; any other shape falls back to the keyword check. Each pass appends one `whitelist-log.jsonl` entry with `whitelistReason` `synology-git-backend-standing-auth`, so `whitelist-log-groups` shows how often it fires. The agent still checks the baseline criterion (remote head == local parent and remote file hashes == parent blobs) before using `-Force`; the exemption only removes the per-publish keyword turn. Other repos (agent-framework, agent-knowledge, ...) keep the keyword requirement.
skill/permission-lifecycle/archive/v1.1.0/README.md: 2. 依 SKILL.md 的「C. 稽核流程」步驟執行
skill/permission-lifecycle/archive/v1.2.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.2.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.2.1/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.2.1/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.3.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.3.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.6.2/README.md: > v1.6.0 起原「Script Gateway」子系統（把重複操作包成 script）遷出至 [[asset-governance]] create-flow——那才是資產化的自然發生地。SKILL.md §A 保留為 pointer。
skill/permission-lifecycle/archive/v1.6.2/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.6.2/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.6.2/SKILL.md: **遷出背景**（v1.6.0）：v1.5.4 前本節內建 Script Gateway SOP + 「加 rule vs 包 script」判準表。2026-08-02 診斷 exec-log 384 筆、`[NO RULE]` 14 條，**符合「動態→包 script」的候選為零**——所有動態 pattern 都已被 asset-governance 前置處理成 `.ps1`／`.exe` 資產（`synology-git-backend.ps1`、`asset-governance-workflow.ps1`、`claude-allow-click.exe` …），permission-lifecycle 這頭剩下的都是「已是 script 但沒 blanket rule 覆蓋」或「固定 CLI」，加 rule 即可，§A 條文無用武之地。條文遷出讓職責回歸單一。
skill/permission-lifecycle/archive/v1.7.0/README.md: > v1.6.0 起原「Script Gateway」子系統（把重複操作包成 script）遷出至 [[asset-governance]] create-flow——那才是資產化的自然發生地。SKILL.md §A 保留為 pointer。
skill/permission-lifecycle/archive/v1.7.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.7.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.7.0/SKILL.md: **遷出背景**（v1.6.0）：v1.5.4 前本節內建 Script Gateway SOP + 「加 rule vs 包 script」判準表。2026-08-02 診斷 exec-log 384 筆、`[NO RULE]` 14 條，**符合「動態→包 script」的候選為零**——所有動態 pattern 都已被 asset-governance 前置處理成 `.ps1`／`.exe` 資產（`synology-git-backend.ps1`、`asset-governance-workflow.ps1`、`claude-allow-click.exe` …），permission-lifecycle 這頭剩下的都是「已是 script 但沒 blanket rule 覆蓋」或「固定 CLI」，加 rule 即可，§A 條文無用武之地。條文遷出讓職責回歸單一。
skill/synology-agent-script/README.md: - skills-delete performs the asset-set-mandated archive flow (remote tar.gz to 08-archive/skill/, original path removed, committed, pushed) through synology-git-backend.ps1's `write` (archive upload, independent call) + `remove-commit` (original path removal and commit+push, atomic within a single remote-lock hold) actions -- see SKILL.md "skills-delete implementation note" for why write stays a separate call and what the prior three-step (write/remove/publish) design's failure gap was
skill/synology-agent-script/README.md: - All actions share a single config file; synology-git-backend.ps1 handles SSH transport
skill/synology-agent-script/README.md: - skills-delete performs the asset-set-mandated archive flow (remote tar.gz to 08-archive/skill/, original path removed, committed, pushed) through synology-git-backend.ps1's `write` (archive upload, independent call) + `remove-commit` (original path removal and commit+push, atomic within a single remote-lock hold) actions -- see SKILL.md "skills-delete implementation note" for why write stays a separate call and what the prior three-step (write/remove/publish) design's failure gap was
skill/synology-agent-script/SKILL.md: description: Unified agent CLI for general local file operations on this machine (skills-* / memory-* / archive-move / guarded-replace / git-sync-* actions). Split out of synology-git-tools -- git-* and todo-* responsibilities live elsewhere (synology-git-backend.ps1 directly, or script-steward.ps1). Boundary: this script owns local file manipulation and plain (non-git) file transfer to NAS shares, plus the local-clone-vs-NAS sync orchestration (git-sync-*) that calls into the backend for its NAS-side leg; synology-git-backend.ps1 owns the git/ssh-backed mutations themselves. The two collaborate (e.g. skills-delete and git-sync-* both call into the backend) but don't duplicate each other's scope.
skill/synology-agent-script/SKILL.md: a plain UNC network-share path -- no git/ssh, no synology-git-backend.ps1
skill/synology-agent-script/SKILL.md: asset's boundary (synology-git-backend.ps1 owns anything that needs a
skill/synology-agent-script/SKILL.md: the original path, commit, push) through `synology-git-backend.ps1`'s
skill/synology-agent-script/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-agent-script.ps1` and its actions below; this SKILL.md is the entry map, not the runtime.
skill/synology-agent-script/SKILL.md: All actions are invoked via `synology-agent-script.ps1 -Action <name>`.
skill/synology-git-backend/README.md: - 這是 script 資產（class: script），主體是 `synology-git-backend.ps1`，透過 SSH 對 Jenkins host 上的 git working tree 做遠端 git 操作，服務 `asset-storage-path` SKILL 的 synology-git backend 契約
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` 提供 42 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree / reclaim-uploads / branch-heads / push-branch / snapshot-backup / archive-branch / bundle-branch / retire-branch / queue-hold / queue-release / sync-local-clone / record-note / stash-list / stash-show / stash-drop），寫入類動作全部帶 baseline-guard（`remove`/`remove-commit`/`nas-commit-native` 除外——刪除操作、以及直接 commit 既有 dirty 內容的操作，沒有單一「新內容」blob 可比對雜湊，語意由 SKILL.md 定義）
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.37.0（v2.37.0：新增 `init-identity-config`，本機建立 backend 自己的身分設定檔，已存在不覆蓋；）v2.36.0（v2.36.0：`record-note` 新增 `-Result FAIL:<CODE>`，失敗寫成 `FAIL:<CODE>` 列、不給時仍是 NOTE，其他值一律 ARGUMENT_INVALID 不寫列，表不可用時進 backlog 結果不變；）v2.35.0（v2.35.0：新增唯讀 `stash-list`／`stash-show` 與受保護的 `stash-drop`；`stash-show` 逐檔比對 stash（含 `stash^3` 未追蹤檔）與 NAS 工作樹、上游 tip，新內容相同或刪除型已不存在就算已存在，輸出每檔 `present` 與整份 `all_present`；`stash-drop -Ref <完整 sha>` 重新比對，只有 `all_present` 為 true 才丟，其餘 BLOCKED 不動 stash；）v2.34.0（v2.34.0：新增 `sync-local-clone`（realign → 驗證發布 sha 在 origin/master → 建 backup branch → 才 reset 本機 clone，任一步失敗不動 clone 並寫「git 排隊」表）與 `record-note`（`-Summary`／`-Detail` 寫一列 NOTE，密碼類字串先遮掉），測試 `tests/sync-local-clone-record-note.tests.ps1`；v2.33.0：git 排隊分頁加 I..M 欄，見下方 v2.33.0 條；v2.32.0：新增 git 排隊試算表（`git-queue-sheet.ps1`，見下一條）與 `queue-hold`／`queue-release` 兩個動作，測試 `tests/git-queue-sheet.tests.ps1`、`tests/self/git-queue-sheet-v2320.ps1`；v2.31.0：新增 `bundle-branch`（把 NAS 分支存成可還原驗證過的 git bundle 到 `/home/jenkins/git-bundles/<repo>/`）與 `retire-branch`（不 force、tip 必須吻合，在上游與 NAS 一起刪分支）；測試 `tests/bundle-retire.tests.ps1`；v2.30.0：新增 `snapshot-backup`（把 NAS 工作樹未 commit 的內容以暫存 index 備份成 `backup/pre-sync-<ts>` 分支並推上游驗證，`-Align` 另存 tar 後把工作樹清乾淨）與 `archive-branch`（不會 merge 的分支在 NAS 與上游改名為 `archive/<b>`，驗證後才刪舊名，內容不丟）；git-fix 不再需要原生 ssh；測試 `tests/snapshot-archive.tests.ps1`；v2.29.0：新增唯讀 `branch-heads`（列出 NAS 工作樹與上游的 `refs/heads`）與 `push-branch`（不 force，把指定分支在 NAS 與上游補成同一個 SHA，分歧、缺漏、被 secret scanner 擋都失敗且不動兩邊）；測試 `tests/branch-sync.tests.ps1`；v2.28.0：新增 `reclaim-uploads`——`push-files` 留在 NAS 主樹的自己的殘留，僅在工作副本與呼叫端本機檔逐位元相同時才還原／移除，任何一條無法證明是自己的就整批 BLOCKED 不動；測試 `tests/self/reclaim-uploads-behavior.ps1`、`tests/reclaim-uploads.tests.ps1`；v2.27.0：新增 `realign-main-tree`——分歧的 NAS 主工作樹，逐 commit 逐檔證明本地獨有 commit 的內容上游已有同一份 blob 才對齊到上游 tip，否則停下並列出差異，測試 `tests/self/realign-main-tree-behavior.ps1`、`tests/realign-main-tree.tests.ps1`；v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` 提供 42 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree / reclaim-uploads / branch-heads / push-branch / snapshot-backup / archive-branch / bundle-branch / retire-branch / queue-hold / queue-release / sync-local-clone / record-note / stash-list / stash-show / stash-drop），寫入類動作全部帶 baseline-guard（`remove`/`remove-commit`/`nas-commit-native` 除外——刪除操作、以及直接 commit 既有 dirty 內容的操作，沒有單一「新內容」blob 可比對雜湊，語意由 SKILL.md 定義）
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.37.0（v2.37.0：新增 `init-identity-config`，本機建立 backend 自己的身分設定檔，已存在不覆蓋；）v2.36.0（v2.36.0：`record-note` 新增 `-Result FAIL:<CODE>`，失敗寫成 `FAIL:<CODE>` 列、不給時仍是 NOTE，其他值一律 ARGUMENT_INVALID 不寫列，表不可用時進 backlog 結果不變；）v2.35.0（v2.35.0：新增唯讀 `stash-list`／`stash-show` 與受保護的 `stash-drop`；`stash-show` 逐檔比對 stash（含 `stash^3` 未追蹤檔）與 NAS 工作樹、上游 tip，新內容相同或刪除型已不存在就算已存在，輸出每檔 `present` 與整份 `all_present`；`stash-drop -Ref <完整 sha>` 重新比對，只有 `all_present` 為 true 才丟，其餘 BLOCKED 不動 stash；）v2.34.0（v2.34.0：新增 `sync-local-clone`（realign → 驗證發布 sha 在 origin/master → 建 backup branch → 才 reset 本機 clone，任一步失敗不動 clone 並寫「git 排隊」表）與 `record-note`（`-Summary`／`-Detail` 寫一列 NOTE，密碼類字串先遮掉），測試 `tests/sync-local-clone-record-note.tests.ps1`；v2.33.0：git 排隊分頁加 I..M 欄，見下方 v2.33.0 條；v2.32.0：新增 git 排隊試算表（`git-queue-sheet.ps1`，見下一條）與 `queue-hold`／`queue-release` 兩個動作，測試 `tests/git-queue-sheet.tests.ps1`、`tests/self/git-queue-sheet-v2320.ps1`；v2.31.0：新增 `bundle-branch`（把 NAS 分支存成可還原驗證過的 git bundle 到 `/home/jenkins/git-bundles/<repo>/`）與 `retire-branch`（不 force、tip 必須吻合，在上游與 NAS 一起刪分支）；測試 `tests/bundle-retire.tests.ps1`；v2.30.0：新增 `snapshot-backup`（把 NAS 工作樹未 commit 的內容以暫存 index 備份成 `backup/pre-sync-<ts>` 分支並推上游驗證，`-Align` 另存 tar 後把工作樹清乾淨）與 `archive-branch`（不會 merge 的分支在 NAS 與上游改名為 `archive/<b>`，驗證後才刪舊名，內容不丟）；git-fix 不再需要原生 ssh；測試 `tests/snapshot-archive.tests.ps1`；v2.29.0：新增唯讀 `branch-heads`（列出 NAS 工作樹與上游的 `refs/heads`）與 `push-branch`（不 force，把指定分支在 NAS 與上游補成同一個 SHA，分歧、缺漏、被 secret scanner 擋都失敗且不動兩邊）；測試 `tests/branch-sync.tests.ps1`；v2.28.0：新增 `reclaim-uploads`——`push-files` 留在 NAS 主樹的自己的殘留，僅在工作副本與呼叫端本機檔逐位元相同時才還原／移除，任何一條無法證明是自己的就整批 BLOCKED 不動；測試 `tests/self/reclaim-uploads-behavior.ps1`、`tests/reclaim-uploads.tests.ps1`；v2.27.0：新增 `realign-main-tree`——分歧的 NAS 主工作樹，逐 commit 逐檔證明本地獨有 commit 的內容上游已有同一份 blob 才對齊到上游 tip，否則停下並列出差異，測試 `tests/self/realign-main-tree-behavior.ps1`、`tests/realign-main-tree.tests.ps1`；v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/README.md: - MEMORY `[[reference-asset-storage-path-synology-git-backend-script]]` 是本機安裝路徑的權威來源；原本記載在此的兩筆舊 MEMORY slug 經 2026-10-02 全文搜尋確認已不存在、已從 SKILL.md 的 Related MEMORY slugs 表移除（細節見 SKILL.md 同表下方附註）；呼叫慣例請見本檔下方「呼叫慣例與已知陷阱」一節
skill/synology-git-backend/README.md: - Action 選擇與阻擋處理（SPEC 第 4 節；表格與完整規則在 SKILL.md「Action selection」）：單檔更新用 `write`、單檔上傳＋提交＋發布用 `write-commit`、單路徑刪除並發布用 `remove-commit`、多檔批次發布用 `push-files`、多檔上傳 NAS 成單一 commit 用 `sync-upload-ahead`、提交遠端既有的指定路徑用 `publish -Paths`、驗證第二跳用 `verify-published`、檢查 NAS 工作樹用 `nas-rev-sync`；範圍外 dirty files 預設停止，`-IgnoreNoise` 與 `-Force` 是不同的旗標、都不是一般故障排除手段，失敗時只照結果的 `safe_next_action` 做下一步，不改用 `-Force`、盲目重試、換 action 或加寬 allow rule；呼叫端只在結果 `published: true` 且 `verified: true`、並且 `verify-published`（NAS 工作樹用 `nas-rev-sync`）通過後才可回報任務完成；後端結果的 `status: COMPLETED` 是 action status（該 action 自己的步驟做完），不是呼叫端的 completion claim：`COMPLETED` 且 `published: false` 表示什麼都沒發布（dry-run rehearsal、`merge-ff`、`write` 等），push 後探測未確認上游 tip 則回 `PARTIAL` / `PUBLISHED_UNVERIFIED`；`-Force` 只跳過三個拒絕（`.basehash` 基準檢查、`move` 目的地已存在、`archive-plan` 同日碰撞），不豁免 upload-guard
skill/synology-git-backend/README.md: - Git Bash 呼叫本工具不需要 `export MSYS_NO_PATHCONV=1`／`MSYS2_ARG_CONV_EXCL='*'` 前綴（SKILL.md「呼叫慣例」）：`-RemoteRoot` 被 MSYS 改寫時由 `Resolve-RemoteRoot` 自動還原（v2.13.1+），本機路徑參數 `-LocalFile`/`-MessageFile`/`-SshKey`/`-FileMapFile`/`-AuditLogPath` 若收到 `/c/...` 由 `Resolve-LocalPath` 自動轉成 `C:\...`（v2.13.2+）；只有 `/tmp` 開頭的 `-RemoteRoot` 要寫成 `//tmp/...`
skill/synology-git-backend/SKILL.md: description: PowerShell script asset -- synology-git backend for asset-storage-path. Main entry is `synology-git-backend.ps1`; SKILL.md documents capabilities.
skill/synology-git-backend/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-git-backend.ps1` and its 42 contract actions; this SKILL.md is the entry map, not the runtime.
skill/synology-git-backend/SKILL.md: $backend = Join-Path $env:USERPROFILE '.claude\skills\synology-git-backend\synology-git-backend.ps1'
skill/synology-git-backend/SKILL.md: powershell -NoProfile -File "<home>\.claude\skills\synology-git-backend\synology-git-backend.ps1" -Action <action> -RemoteRoot <repo-abs-path> ...
skill/synology-git-backend/SKILL.md: Why: the permission allow rules match the command prefix `powershell -NoProfile -File *synology-git-backend.ps1*` (and the same with `-ExecutionPolicy Bypass`). Only the direct `-File` shape matches; every wrapped shape misses the rule and prompts. Never answer a prompt storm by adding a broad allow rule for the wrapped shapes (`powershell -Command *`, `export *`, `cd * && git *`) -- that would allow arbitrary commands; fix the call shape instead.
skill/synology-git-backend/SKILL.md: Rule: before any change to `synology-git-backend.ps1` is published, run the script with the baseline file; the run must show neither NEW nor STALE. When a change fixes a baselined violation, remove its lines from `baseline-subjects.txt` in the same change (the baseline may only shrink; never add a line to hide a new violation, fix the backend instead). `tests/self/synology-git-backend-spec-gate-no-new.ps1` enforces this through `run-self-tests.ps1`: it fails on exit 2, 3 or 4.
skill/synology-git-backend/SKILL.md: - **Git queue sheet and `queue-hold` / `queue-release` actions (v2.32.0, NEW)** -- `git-queue-sheet.ps1` keeps one row per publish in a Synology Office sheet tab (columns: token, machine, repo, action, status, entered, heartbeat, result; times UTC). Every mutating action that takes the NAS lock (not `-DryRun`, not `fetch-upstream-ref`) enters the queue first: FIFO per repo, rows of other repos never block; a same-repo row ahead whose heartbeat is older than 600 s is marked stale (`STALE_TAKEOVER:<token>`) and skipped; the heartbeat is refreshed at most once per 60 s while waiting or holding; waiting past `-LockTimeoutSec` ends `LOCK_TIMEOUT` naming the row ahead. On exit the row is closed done with a result: `OK <sha7>`, `FAIL:<code>`, `LOCK_TIMEOUT:<holder>` or `OTHER:<status> <code>`, plus any of `CUT_IN:<lock owner>` (NAS lock held outside the queue), `PUSHED_UNDER:<sha7 author>` (upstream moved under a stale base), `ROW_LOST`, `ROW_CHANGED:<old>`, `STOLEN:<who>`. If the sheet cannot be read or written, one `WARN: git queue sheet unavailable ... SHEET_DOWN` line is printed, the action goes on with the NAS lock only, and the result is kept in a local backlog file that the next working call appends as a done row. `queue-hold` prints `QUEUE_TOKEN <token>` and keeps the row held across several calls (pass `-QueueToken <token>` to each; `queue-hold -QueueToken` refreshes the heartbeat); `queue-release -QueueToken <token>` closes it. Environment: `SGB_QUEUE=off` disables the queue (queue actions answer `QUEUE_OFF`), `SGB_QUEUE_SHEET` / `SGB_QUEUE_TAB` / `SGB_QUEUE_CLI` select the sheet, tab and CLI, `SGB_QUEUE_POLL_SEC` / `SGB_QUEUE_BACKLOG` tune polling and the backlog path; `SGB_QUEUE_FAKE_FILE` / `SGB_QUEUE_FAKE_FAIL` are test hooks, and the offline fixture keeps the queue off unless a test sets one of them. Known limit: rows are read from row 1 of the tab (header in row 1). Tests: `tests/git-queue-sheet.tests.ps1` (offline) and `tests/self/git-queue-sheet-v2320.ps1`.
skill/synology-git-backend/SKILL.md: description: PowerShell script asset -- synology-git backend for asset-storage-path. Main entry is `synology-git-backend.ps1`; SKILL.md documents capabilities.
skill/synology-git-backend/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-git-backend.ps1` and its 42 contract actions; this SKILL.md is the entry map, not the runtime.
skill/synology-git-backend/SKILL.md: This script always lives alongside this SKILL.md under `.claude\skills\synology-git-backend\`; resolve it relative to `$env:USERPROFILE` rather than hand-typing an absolute path -- that way it keeps working across machines and accounts, and across future relocations.
REFERENCED-FILES:
commands/auto-project-run.md
commands/memory-consolidate.md
commands/sgb-spec-gate.md
skill/git-fix/SKILL.md
skill/permission-lifecycle/archive/v1.1.0/README.md
skill/permission-lifecycle/archive/v1.2.0/README.md
skill/permission-lifecycle/archive/v1.2.1/README.md
skill/permission-lifecycle/archive/v1.3.0/README.md
skill/permission-lifecycle/archive/v1.6.2/README.md
skill/permission-lifecycle/archive/v1.6.2/SKILL.md
skill/permission-lifecycle/archive/v1.7.0/README.md
skill/permission-lifecycle/archive/v1.7.0/SKILL.md
skill/permission-lifecycle/README.md
skill/permission-lifecycle/SKILL.md
skill/synology-agent-script/README.md
skill/synology-agent-script/SKILL.md
skill/synology-git-backend/README.md
skill/synology-git-backend/SKILL.md
CHECK-REFERENCES: exit=0 paths=4 files=18
```
exit=0

Label: self-tests-synology-agent-script
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/execute-item/script/run-self-tests.ps1 -AssetPath C:/Users/User/.claude/agent-space-rumi/skill/synology-agent-script -TimeoutSec 400
```text
GREEN archive-move-cwd-guard.ps1
GREEN archive-move-dest-config.ps1
GREEN executions-audit.ps1
GREEN get-config-backfills-missing-fields.ps1
RED local-readme-matches-remote-noop-confirmed.ps1: reads outside the repo ('C:\ClaudeCode\tmp\item51-merge-draft\remote-check'); a self-test only reads files committed inside the repo
RED nas-leg-msys-warning.ps1: reads outside the repo ('C:/Program'); a self-test only reads files committed inside the repo
GREEN nas-unreachable-classification.ps1
RED ps1-ascii-and-portability.ps1: reads outside the repo ('C:\\\\Users\\\\[A-Za-z0-9_'); a self-test only reads files committed inside the repo
GREEN readme-describe-manifest-actions.ps1
GREEN readme-shared-config-backend-transport.ps1
GREEN readme-skills-actions-and-delete-archive.ps1
GREEN script-version-v1-3-8.ps1
RED skill-md-seven-classifications.ps1: reads outside the repo ('C:\\\\Users\\\\[A-Za-z0-9_'); a self-test only reads files committed inside the repo
RED synology-git-backend-invariants-reverified.ps1: reads outside the repo ('C:\Users\Synology\.claude\skills\synology-git-backend'); a self-test only reads files committed inside the repo
GREEN upload-ahead-binary-safe.ps1
GREEN upload-ahead-dirty-verified.ps1
GREEN upload-ahead-msys-root-and-commit-body.ps1
RED upload-ahead-publish-chain.ps1: exit code 1: FAIL: describe actions differ from the v1.3.9 list: [describe,skills-drift,skills-sync-folder,skills-add,skills-delete,skills-init,skills-show-config,memory-rea
GREEN upload-base-real-tip.ps1
GREEN upload-guard-wrapper-base-commit.ps1
GREEN wrapper-failure-record-docs.ps1
SELF-TESTS: run=21 green=15 red=6
SELF-TESTS-EXIT: 1
```
exit=1

Label: self-tests-synology-git-backend
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/execute-item/script/run-self-tests.ps1 -AssetPath C:/Users/User/.claude/agent-space-rumi/skill/synology-git-backend -TimeoutSec 400
```text
GREEN check-remote-sync-paths-and-eol.ps1
GREEN docs-real-upstream-tip.ps1
GREEN fetch-upstream-ref-no-identity-config.ps1
GREEN fetch-upstream-ref-real-tip.ps1
RED git-queue-fail-detail-v2330.ps1: exit code 1: FAIL: git-queue-sheet.tests failed:   FAIL A1 publish with the queue on succeeds exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index
RED git-queue-sheet-v2320.ps1: exit code 1: FAIL: git-queue-sheet.tests failed:   FAIL A1 publish with the queue on succeeds exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index
GREEN merge-ff-head-verified.ps1
GREEN no-stale-deployment-copy-pointer.ps1
GREEN publish-restore-local-copy.ps1
GREEN realign-main-tree-behavior.ps1
GREEN reclaim-uploads-behavior.ps1
GREEN record-note-result-docs.ps1
RED run-regression-pull-autostash.ps1: exit code 1: PASS  check-remote-sync-paths-and-eol.ps1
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
SELF-TESTS: run=36 green=33 red=3
SELF-TESTS-EXIT: 1
```
exit=1

Label: backend-queue-sheet-at-start-commit-cc37b5e6
Recorded command: powershell -NoProfile -File C:/tmp/apr/wt/skill/synology-git-backend/tests/self/git-queue-sheet-v2320.ps1
```text
FAIL: git-queue-sheet.tests failed:   FAIL A1 publish with the queue on succeeds exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-14900.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-gq-995f2e7c/nas && git commit -F /tmp/sgb-commit-msg-14900.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-gq-995f2e7c/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-gq-995f2e7c/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} /   FAIL A1 one row for our repo, status done, result OK <sha7> raw={"values":[["\u865f\u78bc\u724c","\u6a5f\u5668","repo","\u52d5\u4f5c","\u72c0\u614b","\u9032\u5834\u6642\u9593","\u5fc3\u8df3","\u7d50\u679c","\u6458\u8981","\u7d30\u7bc0","\u6301\u6709\u6642\u9593","\u5de5\u4f5c\u8b58\u5225","\u7248\u672c"],["other:1:aaaa","PC-X","/other/repo","publish","\u6301\u6709","2026-11-30T19:41:52Z","2026-11-30T19:41:52Z",""],["10401-DT-010:14900:89e75746","10401-DT-010","/tmp/sgb-offline-gq-995f2e7c/nas","publish","\u5b8c\u6210","2026-11-30T19:41:55Z","2026-11-30T19:41:57Z","FAIL:SSH_FAILED","SSH step failed (exit 128): git commit","","2026-11-30T19:41:55Z","job-x","2.34.0"]]} repo=/tmp/sgb-offline-gq-995f2e7c/nas /   FAIL C0 own row has 13 cells A-M and H stays a short code raw=13 result=FAIL:SSH_FAILED /   FAIL C1 OK row: I (summary) is blank I=SSH step failed (exit 128): git commit /   FAIL C2 OK row: J has branch= and commit=<sha7> J= /   FAIL A1 second publish also ends OK === git status (pre-commit) === |  | WARNING: -IgnoreNoise set -- proceeding with ONLY the -Paths files; leaving 1 noise path(s) untouched: |   a.txt | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'README.md' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-9084.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-gq-995f2e7c/nas && git commit -F /tmp/sgb-commit-msg-9084.txt -- 'README.md' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-gq-995f2e7c/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-gq-995f2e7c/nas","branch":null,"action":"publish","requested_paths":["README.md"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} /   ok   A2 failed publish closes its row done with FAIL:<code> /   ok   C1 FAIL row: I holds a one-line message of at most 200 chars /   ok   C1 FAIL row: H stays a short code (no message text) /   FAIL A4 stale-based write is BLOCKED UPLOAD_BASE_STALE OK write: README.md (from C:\Users\User\AppData\Local\Temp\sgb-offline-gq-995f2e7c\clone\README.md) [remote size verified] |  | File written to remote repo. To publish (commit + push), run: |   synology-git-backend.ps1 -Action publish -Message '<description>' -Paths 'README.md' <identity params> | {"status":"COMPLETED","code":"OK","repo":"nas.test.invalid:/tmp/sgb-offline-gq-995f2e7c/nas","branch":null,"action":"write","requested_paths":["README.md"],"commit":null,"published":false,"verified":false,"side_effects":["uploaded README.md to the NAS working tree (not committed)"],"requires_user_authorization":false,"safe_next_action":"none required for this action; nothing was published, so do not report the change done. To publish a pending change run -Action publish -Paths \u003cthe changed paths\u003e, then -Action verify-published"} /   FAIL A4 token row stays hold (one row) with FAIL:UPLOAD_BASE_STALE and PUSHED_UNDER:<sha author> rows=1 result= /   FAIL A5 queue-release closes the token row done, keeps its history result=OK {"status":"COMPLETED","code":"QUEUE_RELEASED","repo":"nas.test.invalid:/tmp/sgb-offline-gq-995f2e7c/nas","branch":null,"action":"queue-release","requested_paths":[],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"none"} /   FAIL A7 sheet down: publish still succeeds WARN: git queue sheet unavailable (fake sheet failure (SGB_QUEUE_FAKE_FAIL=1)); publishing with the NAS lock only. SHEET_DOWN | === git status (pre-commit) === |  | WARNING: -IgnoreNoise set -- proceeding with ONLY the -Paths files; leaving 2 noise path(s) untouched: |   README.md |   a.txt | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'b.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-4980.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-gq-995f2e7c/nas && git commit -F /tmp/sgb-commit-msg-4980.txt -- 'b.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-gq-995f2e7c/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-gq-995f2e7c/nas","branch":null,"action":"publish","requested_paths":["b.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} /   FAIL A7 one backlog line with OK <sha7>; SHEET_DOWN backlog={"t":"10401-DT-010:4980:ef4849e4","m":"10401-DT-010","r":"/tmp/sgb-offline-gq-995f2e7c/nas","a":"publish","e":"2026-11-30T19:42:23Z","x":"2026-11-30T19:42:25Z","s":"FAIL:SSH_FAILED; SHEET_DOWN","i":"SSH step failed (exit 128): git commit","j":"","k":"2026-11-30T19:42:25Z","l":"job-x","v":"2.34.0"} /   FAIL C8 SHEET_DOWN row with no other message: i holds the SHEET_DOWN reason i=SSH step failed (exit 128): git commit /   FAIL A7 next call flushes the backlog into a done row and removes the file flushed=1 === git status (pre-commit) === |  | WARNING: -IgnoreNoise set -- proceeding with ONLY the -Paths files; leaving 3 noise path(s) untouched: |   README.md |   a.txt |   b.txt | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'c.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-10196.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-gq-995f2e7c/nas && git commit -F /tmp/sgb-commit-msg-10196.txt -- 'c.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-gq-995f2e7c/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-gq-995f2e7c/nas","branch":null,"action":"publish","requested_paths":["c.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} /   FAIL C8 flushed row writes I-M back from the backlog I=SSH step failed (exit 128): git commit J= K=2026-11-30T19:42:25Z L=job-x M=2.34.0 / FAIL git-queue-sheet.tests (14 failed)
```
exit=1

Label: backend-record-note-tests
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-space-rumi/skill/synology-git-backend/tests/sync-local-clone-record-note.tests.ps1
```text
  ok   D1 ValidateSet has record-note
  ok   D2 describe capabilities list record-note
  ok   N1 record-note exits 0 with COMPLETED
  ok   N2 exactly one NOTE row
  ok   N3 row has 13 cells and status done
  ok   N4 I is the summary and J the detail
  ok   N5 L is SGB_QUEUE_NOTE and M the version
  ok   N6 K is a UTC timestamp
  ok   M1 secrets are not in the sheet
  ok   M2 masked markers present
  ok   A1 missing -Summary refused non-zero
  ok   A2 missing -Detail refused non-zero
  ok   A3 no row written on refusal
  ok   S1 sheet down does not fail the caller, code SHEET_DOWN
  ok   S2 the note went to the backlog
  ok   Q1 queue off is BLOCKED QUEUE_OFF, not an exception
  ok   R1 -Result FAIL:<CODE> exits 0, one row with H = the value, I/J as given
  ok   R2 bad -Result 'OK abc1234' is BLOCKED ARGUMENT_INVALID, exit non-zero, no row
  ok   R2 bad -Result 'NOTE' is BLOCKED ARGUMENT_INVALID, exit non-zero, no row
  ok   R2 bad -Result 'fail:x' is BLOCKED ARGUMENT_INVALID, exit non-zero, no row
  ok   R2 bad -Result 'FAIL:' is BLOCKED ARGUMENT_INVALID, exit non-zero, no row
  ok   R2 bad -Result 'FAIL:lower' is BLOCKED ARGUMENT_INVALID, exit non-zero, no row
  ok   R2 bad -Result 'FAIL:A B' is BLOCKED ARGUMENT_INVALID, exit non-zero, no row
  ok   R3 sheet down: -Result row goes to the backlog with the FAIL:<CODE> result, not NOTE
  ok   D3 ValidateSet has sync-local-clone
  ok   D4 describe lists sync-local-clone
  ok   C1 success exits 0 COMPLETED
  ok   C2 NAS main tree was aligned to the upstream tip (realign ran)
  ok   C3 local clone reset to origin/master
  ok   C4 exactly one backup branch with a timestamp name
  ok   C5 backup points to the pre-reset local HEAD
  ok   C6 output names the backup branch and before/after sha
  ok   C7 side_effects list reset and backup
  ok   C8 result commit is the new HEAD
  ok   F1 realign failure stops non-zero
  ok   F2 local HEAD unchanged, no backup
  ok   F3 sheet row names the failed step realign
  ok   F4 unpublished sha stops non-zero
  ok   F5 local HEAD unchanged, no backup
  ok   F6 sheet row names the failed step verify
  ok   F7 backup failure stops non-zero
  ok   F8 local HEAD unchanged
  ok   F9 sheet row names the failed step backup
  ok   F10 result has safe_next_action
  ok   G1 dirty clone refused BLOCKED non-zero
  ok   G2 HEAD and the edited file unchanged
  ok   G3 no backup branch and NAS tree untouched
  ok   G4 sheet row written for the refusal
  FAIL V1 header version comment is 2.36.0 header=2.37.0
  ok   V2 SgbQVersion is 2.36.0
  FAIL V3 describe version is 2.36.0 {"backend":"synology-git","identity_fields":["RemoteHost","Port","SshUser","SshKey","RemoteRoot"],"capabilities":["stash-list","stash-show","stash-drop","status","read","write","list","remove","move","publish","describe","baseline-guard","caller-friendly-params","scoped-add","rev-parse","diff-paths","find","grep","log","archive-plan","revert-and-sync","publish-noise-guard","remote-lock","push-files","publish-partial-force","verify-published","delete-branch","write-commit","remove-commit","nas-rev-sync","nas-commit-native","sync-upload-ahead","temp-worktree-fallback","rebase-continue","merge-ff","realign-main-tree","reclaim-uploads","read-ref","fetch-upstream-ref","upstream-baseline","upload-guard","branch-heads","push-branch","snapshot-backup","archive-branch","bundle-branch","retire-branch","git-queue-sheet","queue-hold","queue-release","git-queue-fail-detail","record-note","sync-local-clone","init-identity-config"],"version":"2.37.0"}
sync-local-clone-record-note.tests: 2 FAIL
```
exit=1

Label: backend-run-offline
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-space-rumi/skill/synology-git-backend/tests/run-offline.ps1
```text
RED audit-isolation.tests.ps1: exit 1 FAIL A publish -IgnoreNoise exits 0 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-11308.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-c60d6b58/nas && git commit -F /tmp/sgb-commit-msg-11308.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-c60d6b58/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-c60d6b58/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL A sync-upload-ahead -TempWorktree exits 0 === sync-upload-ahead: temp-worktree mode (/tmp/sgb-wt-22f18a97c94d based on origin/master; NAS main tree not touched; -SkipRebase has no effect) === | === sync-upload-ahead: prechecks passed for 1 file(s); starting scp === | OK upload: docs/b.txt (from C:/Users/User/AppData/Local/Temp/sgb-offline-fx-c60d6b58/b.txt) | === git status (pre-commit) === | fatal: not a git repository (or any of the parent directories): .git |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-wt-22f18a97c94d. | FAIL: SSH step failed (exit 128): pre-commit status | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-c60d6b58/nas","branch":null,"action":"sync-upload-ahead","requested_paths":["docs/b.txt"],"commit":null,"published":false,"verified":false,"side_effects":["uploaded docs/b.txt"],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL B explicit -AuditLogPath: exits 0 (no duplicate-parameter error) === git status (pre-commit) === |  | WARNING: -IgnoreNoise set -- proceeding with ONLY the -Paths files; leaving 2 noise path(s) untouched: |   a.txt |   noise.txt | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'c.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-3732.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-c60d6b58/nas && git commit -F /tmp/sgb-commit-msg-3732.txt -- 'c.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-c60d6b58/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-c60d6b58/nas","branch":null,"action":"publish","requested_paths":["c.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"}
SKIP-LIVE branch-sync.tests.ps1
SKIP-LIVE bundle-retire.tests.ps1
GREEN check-asset-shape.tests.ps1
SKIP-LIVE check-remote-sync.tests.ps1
GREEN check-version-and-publish-scope.tests.ps1
RED completed-after-verification.tests.ps1: exit 1 FAIL V1 published but not verified: the commit is on upstream exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'v.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-1792.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-e68547fb/nas && git commit -F /tmp/sgb-commit-msg-1792.txt -- 'v.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-e68547fb/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-e68547fb/nas","branch":null,"action":"publish","requested_paths":["v.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL V1 published true, verified false is not COMPLETED: PARTIAL, exit 3 exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'v.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-1792.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-e68547fb/nas && git commit -F /tmp/sgb-commit-msg-1792.txt -- 'v.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-e68547fb/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-e68547fb/nas","branch":null,"action":"publish","requested_paths":["v.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL V1 code PUBLISHED_UNVERIFIED and safe_next_action names verify-published exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'v.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-1792.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-e68547fb/nas && git commit -F /tmp/sgb-commit-msg-1792.txt -- 'v.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-e68547fb/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-e68547fb/nas","branch":null,"action":"publish","requested_paths":["v.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"}
GREEN dryrun-contract.tests.ps1
RED git-queue-sheet.tests.ps1: exit 1   FAIL A1 publish with the queue on succeeds exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-12000.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-gq-95b02780/nas && git commit -F /tmp/sgb-commit-msg-12000.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-gq-95b02780/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-gq-95b02780/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} |   FAIL A1 one row for our repo, status done, result OK <sha7> raw={"values":[["\u865f\u78bc\u724c","\u6a5f\u5668","repo","\u52d5\u4f5c","\u72c0\u614b","\u9032\u5834\u6642\u9593","\u5fc3\u8df3","\u7d50\u679c","\u6458\u8981","\u7d30\u7bc0","\u6301\u6709\u6642\u9593","\u5de5\u4f5c\u8b58\u5225","\u7248\u672c"],["other:1:aaaa","PC-X","/other/repo","publish","\u6301\u6709","2026-11-30T19:46:08Z","2026-11-30T19:46:08Z",""],["10401-DT-010:12000:43506f4b","10401-DT-010","/tmp/sgb-offline-gq-95b02780/nas","publish","\u5b8c\u6210","2026-11-30T19:46:11Z","2026-11-30T19:46:13Z","FAIL:SSH_FAILED","SSH step failed (exit 128): git commit","","2026-11-30T19:46:11Z","job-x","2.36.0"]]} repo=/tmp/sgb-offline-gq-95b02780/nas |   FAIL C0 own row has 13 cells A-M and H stays a short code raw=13 result=FAIL:SSH_FAILED
GREEN hook-version-check.tests.ps1
GREEN identity-config-init.tests.ps1
GREEN identity-defaults.tests.ps1
SKIP-LIVE identity-defaults-live.tests.ps1
GREEN local-path-normalizer.tests.ps1
SKIP-LIVE merge-ff.tests.ps1
GREEN nas-rev-sync.tests.ps1
SKIP-LIVE nas-sync-actions.tests.ps1
RED offline-fixture.tests.ps1: exit 1 FAIL F1 publish exits 0 === git status (pre-commit) === |  | WARNING: -IgnoreNoise set -- proceeding with ONLY the -Paths files; leaving 1 noise path(s) untouched: |   peer.txt | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' '皜祈岫.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-11828.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-02888ae6/nas && git commit -F /tmp/sgb-commit-msg-11828.txt -- 'a.txt' '皜祈岫.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-02888ae6/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-02888ae6/nas","branch":null,"action":"publish","requested_paths":["a.txt","皜祈岫.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL F1 upstream holds a.txt  | FAIL F1 peer.txt is still the only uncommitted entry
RED paths-noise-sidecar.tests.ps1: exit 1 FAIL P3 nas-commit-native with -Paths: COMPLETED, only a.txt published, other.txt not swept in exit=1 === git status (pre-commit) === | FAIL step: git commit | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-c9a7d308/nas.
GREEN permission-hook-call-form.tests.ps1
SKIP-LIVE publish-dir-prefix-nested.tests.ps1
SKIP-LIVE publish-many-paths.tests.ps1
SKIP-LIVE publish-pull-autostash.tests.ps1
SKIP-LIVE publish-staged-deletion.tests.ps1
SKIP-LIVE publish-temp-worktree.tests.ps1
RED push-files-archive-plan.tests.ps1: exit 1 FAIL P1 push-files -Message: COMPLETED, exit 0, published and verified exit=1 === push-files: prechecks passed for 2 file(s); starting scp === | OK write: docs/p1.txt (from C:/Users/User/AppData/Local/Temp/sgb-offline-fx-113103b1/local/p1.txt) | OK write: docs/sub/p2.txt (from C:/Users/User/AppData/Local/Temp/sgb-offline-fx-113103b1/local/p2.txt) |  | === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'docs/p1.txt' 'docs/sub/p2.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-15780.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-113103b1/nas && git commit -F /tmp/sgb-commit-msg-15780.txt -- 'docs/p1.txt' 'docs/sub/p2.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-113103b1/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-113103b1/nas","branch":null,"action":"push-files","requested_paths":["docs/p1.txt docs/sub/p2.txt"],"commit":null,"published":false,"verified":false,"side_effects":["uploaded docs/p1.txt","uploaded docs/sub/p2.txt"],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL P1 upstream holds both files in one new commit README.md
SKIP-LIVE read-ref.tests.ps1
SKIP-LIVE realign-main-tree.tests.ps1
SKIP-LIVE rebase-continue.tests.ps1
SKIP-LIVE reclaim-uploads.tests.ps1
GREEN remote-root-normalizer.tests.ps1
SKIP-LIVE remove-prune-and-write-verify.tests.ps1
RED result-contract.tests.ps1: exit 1 FAIL COMPLETED: status COMPLETED, exit 0, published true, commit equals the upstream tip exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-12552.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-5dd53699/nas && git commit -F /tmp/sgb-commit-msg-12552.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-5dd53699/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-5dd53699/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL COMPLETED: action, requested_paths and side_effects are filled  | PASS FAILED last line is JSON with all 12 fields
RED retry-idempotent.tests.ps1: exit 1 FAIL A first publish: COMPLETED, exit 0 exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-2428.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-d5243c80/nas && git commit -F /tmp/sgb-commit-msg-2428.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-d5243c80/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-d5243c80/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL A retry: ALREADY_SYNCED, exit 0 (no false FAILED, does not die at git commit) exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-14956.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-d5243c80/nas && git commit -F /tmp/sgb-commit-msg-14956.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-d5243c80/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-d5243c80/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL A second retry: still ALREADY_SYNCED, counts unchanged
RED retry-paths-state-first.tests.ps1: exit 1 FAIL E setup: publish c.txt COMPLETED exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'c.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-11368.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-9ddd997e/nas && git commit -F /tmp/sgb-commit-msg-11368.txt -- 'c.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-9ddd997e/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-9ddd997e/nas","branch":null,"action":"publish","requested_paths":["c.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL E1 first revert-and-sync: COMPLETED, exit 0, published, verified exit=1 === commits to revert (newest first) === | f4f9a94e3fd42b6b74eb9894fbb6bc5e910b7e13 |  | === git revert (newest first) === | error: your local changes would be overwritten by revert. | hint: commit your changes or stash them to proceed. | fatal: revert failed | FAIL step: revert f4f9a94e3fd42b6b74eb9894fbb6bc5e910b7e13 | Remote command: cd /tmp/sgb-offline-fx-9ddd997e/nas && git revert --no-edit f4f9a94e3fd42b6b74eb9894fbb6bc5e910b7e13 | FAIL: SSH step failed (exit 128): revert f4f9a94e3fd42b6b74eb9894fbb6bc5e910b7e13 | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-9ddd997e/nas","branch":null,"action":"revert-and-sync","requested_paths":[],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL E2 retry: ALREADY_SYNCED, exit 0 (the revert already exists; it is not reverted again) exit=1 === commits to revert (newest first) === | f4f9a94e3fd42b6b74eb9894fbb6bc5e910b7e13 |  | === git revert (newest first) === | error: your local changes would be overwritten by revert. | hint: commit your changes or stash them to proceed. | fatal: revert failed | FAIL step: revert f4f9a94e3fd42b6b74eb9894fbb6bc5e910b7e13 | Remote command: cd /tmp/sgb-offline-fx-9ddd997e/nas && git revert --no-edit f4f9a94e3fd42b6b74eb9894fbb6bc5e910b7e13 | FAIL: SSH step failed (exit 128): revert f4f9a94e3fd42b6b74eb9894fbb6bc5e910b7e13 | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-9ddd997e/nas","branch":null,"action":"revert-and-sync","requested_paths":[],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"}
SKIP-LIVE sidecar-free-upload.tests.ps1
SKIP-LIVE snapshot-archive.tests.ps1
GREEN check-sgb-spec.tests.ps1
RED ssh-failclosed.tests.ps1: exit 1 PASS L1 every ssh fails: FAILED SSH_UNREACHABLE, exit 1 | PASS L2 only the lock script fails: FAILED SSH_UNREACHABLE, exit 1, not LOCK_TIMEOUT | PASS B1 hash probe fails: FAILED SSH_UNREACHABLE, exit 1 (not treated as "remote file absent")
RED stash-actions.tests.ps1: exit 1 FAIL describe version is 2.36.0 version=2.37.0 | FAILED: 1
RED sync-local-clone-record-note.tests.ps1: exit 1   ok   S1 sheet down does not fail the caller, code SHEET_DOWN |   ok   R1 -Result FAIL:<CODE> exits 0, one row with H = the value, I/J as given |   ok   R2 bad -Result 'fail:x' is BLOCKED ARGUMENT_INVALID, exit non-zero, no row
RED two-hop-failure.tests.ps1: exit 1 FAIL publish status PARTIAL (not COMPLETED, not FAILED), exit 3 exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-6900.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-78623106/nas && git commit -F /tmp/sgb-commit-msg-6900.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-78623106/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-78623106/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL publish hop 1 kept (NAS HEAD is the commit field), hop 2 failed (upstream tip unchanged) commit= nas=06d27af8857aa79f26dee687b18c61325afbb009 | FAIL publish the rejected push is stated in the output
SKIP-LIVE upload-guard.tests.ps1
RED verify-nasrev.tests.ps1: exit 1 FAIL V1 setup: publish COMPLETED and upstream has the commit exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-16108.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-0f8fee63/nas && git commit -F /tmp/sgb-commit-msg-16108.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-0f8fee63/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-0f8fee63/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | PASS V2 NAS on branch side, no -BranchName (upstream has no branch side): fails closed, never OK | FAIL V3 setup: temp-worktree push landed on upstream, NAS main tree HEAD did not move exit=1 === sync-upload-ahead: temp-worktree mode (/tmp/sgb-wt-837ef39d352d based on origin/master; NAS main tree not touched; -SkipRebase has no effect) === | === sync-upload-ahead: prechecks passed for 1 file(s); starting scp === | OK upload: tw.txt (from C:\Users\User\AppData\Local\Temp\sgb-offline-fx-0f8fee63\local\tw.txt) | === git status (pre-commit) === | fatal: not a git repository (or any of the parent directories): .git |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-wt-837ef39d352d. | FAIL: SSH step failed (exit 128): pre-commit status | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-0f8fee63/nas","branch":null,"action":"sync-upload-ahead","requested_paths":["tw.txt"],"commit":null,"published":false,"verified":false,"side_effects":["uploaded tw.txt"],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"}
OFFLINE-TESTS: run=25 green=11 red=14 skipped-live=19
OFFLINE-TESTS-EXIT: 1
```
exit=1

Label: backend-run-offline-at-start-commit-cc37b5e6
Recorded command: powershell -NoProfile -File C:/tmp/apr/wt/skill/synology-git-backend/tests/run-offline.ps1
```text
RED audit-isolation.tests.ps1: exit 1 FAIL A publish -IgnoreNoise exits 0 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-5300.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-c5921ff8/nas && git commit -F /tmp/sgb-commit-msg-5300.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-c5921ff8/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-c5921ff8/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL A sync-upload-ahead -TempWorktree exits 0 === sync-upload-ahead: temp-worktree mode (/tmp/sgb-wt-54921a584213 based on origin/master; NAS main tree not touched; -SkipRebase has no effect) === | === sync-upload-ahead: prechecks passed for 1 file(s); starting scp === | OK upload: docs/b.txt (from C:/Users/User/AppData/Local/Temp/sgb-offline-fx-c5921ff8/b.txt) | === git status (pre-commit) === | fatal: not a git repository (or any of the parent directories): .git |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-wt-54921a584213. | FAIL: SSH step failed (exit 128): pre-commit status | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-c5921ff8/nas","branch":null,"action":"sync-upload-ahead","requested_paths":["docs/b.txt"],"commit":null,"published":false,"verified":false,"side_effects":["uploaded docs/b.txt"],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL B explicit -AuditLogPath: exits 0 (no duplicate-parameter error) === git status (pre-commit) === |  | WARNING: -IgnoreNoise set -- proceeding with ONLY the -Paths files; leaving 2 noise path(s) untouched: |   a.txt |   noise.txt | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'c.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-9448.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-c5921ff8/nas && git commit -F /tmp/sgb-commit-msg-9448.txt -- 'c.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-c5921ff8/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-c5921ff8/nas","branch":null,"action":"publish","requested_paths":["c.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"}
SKIP-LIVE branch-sync.tests.ps1
SKIP-LIVE bundle-retire.tests.ps1
GREEN check-asset-shape.tests.ps1
SKIP-LIVE check-remote-sync.tests.ps1
GREEN check-version-and-publish-scope.tests.ps1
RED completed-after-verification.tests.ps1: exit 1 FAIL V1 published but not verified: the commit is on upstream exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'v.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-5624.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-b1214d11/nas && git commit -F /tmp/sgb-commit-msg-5624.txt -- 'v.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-b1214d11/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-b1214d11/nas","branch":null,"action":"publish","requested_paths":["v.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL V1 published true, verified false is not COMPLETED: PARTIAL, exit 3 exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'v.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-5624.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-b1214d11/nas && git commit -F /tmp/sgb-commit-msg-5624.txt -- 'v.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-b1214d11/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-b1214d11/nas","branch":null,"action":"publish","requested_paths":["v.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL V1 code PUBLISHED_UNVERIFIED and safe_next_action names verify-published exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'v.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-5624.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-b1214d11/nas && git commit -F /tmp/sgb-commit-msg-5624.txt -- 'v.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-b1214d11/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-b1214d11/nas","branch":null,"action":"publish","requested_paths":["v.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"}
GREEN dryrun-contract.tests.ps1
RED git-queue-sheet.tests.ps1: exit 1   FAIL A1 publish with the queue on succeeds exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-14760.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-gq-64f3e5fa/nas && git commit -F /tmp/sgb-commit-msg-14760.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-gq-64f3e5fa/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-gq-64f3e5fa/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} |   FAIL A1 one row for our repo, status done, result OK <sha7> raw={"values":[["\u865f\u78bc\u724c","\u6a5f\u5668","repo","\u52d5\u4f5c","\u72c0\u614b","\u9032\u5834\u6642\u9593","\u5fc3\u8df3","\u7d50\u679c","\u6458\u8981","\u7d30\u7bc0","\u6301\u6709\u6642\u9593","\u5de5\u4f5c\u8b58\u5225","\u7248\u672c"],["other:1:aaaa","PC-X","/other/repo","publish","\u6301\u6709","2026-11-30T19:56:39Z","2026-11-30T19:56:39Z",""],["10401-DT-010:14760:f882cd16","10401-DT-010","/tmp/sgb-offline-gq-64f3e5fa/nas","publish","\u5b8c\u6210","2026-11-30T19:56:42Z","2026-11-30T19:56:45Z","FAIL:SSH_FAILED","SSH step failed (exit 128): git commit","","2026-11-30T19:56:43Z","job-x","2.34.0"]]} repo=/tmp/sgb-offline-gq-64f3e5fa/nas |   FAIL C0 own row has 13 cells A-M and H stays a short code raw=13 result=FAIL:SSH_FAILED
GREEN hook-version-check.tests.ps1
GREEN identity-defaults.tests.ps1
SKIP-LIVE identity-defaults-live.tests.ps1
GREEN local-path-normalizer.tests.ps1
SKIP-LIVE merge-ff.tests.ps1
GREEN nas-rev-sync.tests.ps1
SKIP-LIVE nas-sync-actions.tests.ps1
RED offline-fixture.tests.ps1: exit 1 FAIL F1 publish exits 0 === git status (pre-commit) === |  | WARNING: -IgnoreNoise set -- proceeding with ONLY the -Paths files; leaving 1 noise path(s) untouched: |   peer.txt | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' '皜祈岫.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-10216.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-8c068646/nas && git commit -F /tmp/sgb-commit-msg-10216.txt -- 'a.txt' '皜祈岫.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-8c068646/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-8c068646/nas","branch":null,"action":"publish","requested_paths":["a.txt","皜祈岫.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL F1 upstream holds a.txt  | FAIL F1 peer.txt is still the only uncommitted entry
RED paths-noise-sidecar.tests.ps1: exit 1 FAIL P3 nas-commit-native with -Paths: COMPLETED, only a.txt published, other.txt not swept in exit=1 === git status (pre-commit) === | FAIL step: git commit | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-00e5d3ad/nas.
GREEN permission-hook-call-form.tests.ps1
SKIP-LIVE publish-dir-prefix-nested.tests.ps1
SKIP-LIVE publish-many-paths.tests.ps1
SKIP-LIVE publish-pull-autostash.tests.ps1
SKIP-LIVE publish-staged-deletion.tests.ps1
SKIP-LIVE publish-temp-worktree.tests.ps1
RED push-files-archive-plan.tests.ps1: exit 1 FAIL P1 push-files -Message: COMPLETED, exit 0, published and verified exit=1 === push-files: prechecks passed for 2 file(s); starting scp === | OK write: docs/p1.txt (from C:/Users/User/AppData/Local/Temp/sgb-offline-fx-2d804149/local/p1.txt) | OK write: docs/sub/p2.txt (from C:/Users/User/AppData/Local/Temp/sgb-offline-fx-2d804149/local/p2.txt) |  | === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'docs/p1.txt' 'docs/sub/p2.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-10648.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-2d804149/nas && git commit -F /tmp/sgb-commit-msg-10648.txt -- 'docs/p1.txt' 'docs/sub/p2.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-2d804149/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-2d804149/nas","branch":null,"action":"push-files","requested_paths":["docs/p1.txt docs/sub/p2.txt"],"commit":null,"published":false,"verified":false,"side_effects":["uploaded docs/p1.txt","uploaded docs/sub/p2.txt"],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL P1 upstream holds both files in one new commit README.md
SKIP-LIVE read-ref.tests.ps1
SKIP-LIVE realign-main-tree.tests.ps1
SKIP-LIVE rebase-continue.tests.ps1
SKIP-LIVE reclaim-uploads.tests.ps1
GREEN remote-root-normalizer.tests.ps1
SKIP-LIVE remove-prune-and-write-verify.tests.ps1
RED result-contract.tests.ps1: exit 1 FAIL COMPLETED: status COMPLETED, exit 0, published true, commit equals the upstream tip exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-11620.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-cb5be6a2/nas && git commit -F /tmp/sgb-commit-msg-11620.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-cb5be6a2/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-cb5be6a2/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL COMPLETED: action, requested_paths and side_effects are filled  | PASS FAILED last line is JSON with all 12 fields
RED retry-idempotent.tests.ps1: exit 1 FAIL A first publish: COMPLETED, exit 0 exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-15288.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-e52213ed/nas && git commit -F /tmp/sgb-commit-msg-15288.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-e52213ed/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-e52213ed/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL A retry: ALREADY_SYNCED, exit 0 (no false FAILED, does not die at git commit) exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-7432.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-e52213ed/nas && git commit -F /tmp/sgb-commit-msg-7432.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-e52213ed/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-e52213ed/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL A second retry: still ALREADY_SYNCED, counts unchanged
RED retry-paths-state-first.tests.ps1: exit 1 FAIL E setup: publish c.txt COMPLETED exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'c.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-11440.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-3876cee2/nas && git commit -F /tmp/sgb-commit-msg-11440.txt -- 'c.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-3876cee2/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-3876cee2/nas","branch":null,"action":"publish","requested_paths":["c.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL E1 first revert-and-sync: COMPLETED, exit 0, published, verified exit=1 === commits to revert (newest first) === | fead609a8523b48dadb67774f6a3a0ca61a91d65 |  | === git revert (newest first) === | error: your local changes would be overwritten by revert. | hint: commit your changes or stash them to proceed. | fatal: revert failed | FAIL step: revert fead609a8523b48dadb67774f6a3a0ca61a91d65 | Remote command: cd /tmp/sgb-offline-fx-3876cee2/nas && git revert --no-edit fead609a8523b48dadb67774f6a3a0ca61a91d65 | FAIL: SSH step failed (exit 128): revert fead609a8523b48dadb67774f6a3a0ca61a91d65 | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-3876cee2/nas","branch":null,"action":"revert-and-sync","requested_paths":[],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL E2 retry: ALREADY_SYNCED, exit 0 (the revert already exists; it is not reverted again) exit=1 === commits to revert (newest first) === | fead609a8523b48dadb67774f6a3a0ca61a91d65 |  | === git revert (newest first) === | error: your local changes would be overwritten by revert. | hint: commit your changes or stash them to proceed. | fatal: revert failed | FAIL step: revert fead609a8523b48dadb67774f6a3a0ca61a91d65 | Remote command: cd /tmp/sgb-offline-fx-3876cee2/nas && git revert --no-edit fead609a8523b48dadb67774f6a3a0ca61a91d65 | FAIL: SSH step failed (exit 128): revert fead609a8523b48dadb67774f6a3a0ca61a91d65 | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-3876cee2/nas","branch":null,"action":"revert-and-sync","requested_paths":[],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"}
SKIP-LIVE sidecar-free-upload.tests.ps1
SKIP-LIVE snapshot-archive.tests.ps1
GREEN check-sgb-spec.tests.ps1
RED ssh-failclosed.tests.ps1: exit 1 PASS L1 every ssh fails: FAILED SSH_UNREACHABLE, exit 1 | PASS L2 only the lock script fails: FAILED SSH_UNREACHABLE, exit 1, not LOCK_TIMEOUT | PASS B1 hash probe fails: FAILED SSH_UNREACHABLE, exit 1 (not treated as "remote file absent")
GREEN sync-local-clone-record-note.tests.ps1
RED two-hop-failure.tests.ps1: exit 1 FAIL publish status PARTIAL (not COMPLETED, not FAILED), exit 3 exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-1416.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-f8dfb104/nas && git commit -F /tmp/sgb-commit-msg-1416.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-f8dfb104/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-f8dfb104/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL publish hop 1 kept (NAS HEAD is the commit field), hop 2 failed (upstream tip unchanged) commit= nas=d2c2ba1685e611b589872391afdae7ff69c2894a | FAIL publish the rejected push is stated in the output
SKIP-LIVE upload-guard.tests.ps1
RED verify-nasrev.tests.ps1: exit 1 FAIL V1 setup: publish COMPLETED and upstream has the commit exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-15048.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-d50b4712/nas && git commit -F /tmp/sgb-commit-msg-15048.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-d50b4712/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-d50b4712/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | PASS V2 NAS on branch side, no -BranchName (upstream has no branch side): fails closed, never OK | FAIL V3 setup: temp-worktree push landed on upstream, NAS main tree HEAD did not move exit=1 === sync-upload-ahead: temp-worktree mode (/tmp/sgb-wt-4c0aeea26294 based on origin/master; NAS main tree not touched; -SkipRebase has no effect) === | === sync-upload-ahead: prechecks passed for 1 file(s); starting scp === | OK upload: tw.txt (from C:\Users\User\AppData\Local\Temp\sgb-offline-fx-d50b4712\local\tw.txt) | === git status (pre-commit) === | fatal: not a git repository (or any of the parent directories): .git |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-wt-4c0aeea26294. | FAIL: SSH step failed (exit 128): pre-commit status | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-d50b4712/nas","branch":null,"action":"sync-upload-ahead","requested_paths":["tw.txt"],"commit":null,"published":false,"verified":false,"side_effects":["uploaded tw.txt"],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"}
OFFLINE-TESTS: run=23 green=11 red=12 skipped-live=19
OFFLINE-TESTS-EXIT: 1
```
exit=1

Label: backend-run-offline-after-pin-fix
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-space-rumi/skill/synology-git-backend/tests/run-offline.ps1
```text
RED audit-isolation.tests.ps1: exit 1 FAIL A publish -IgnoreNoise exits 0 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-7340.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-240ca9e2/nas && git commit -F /tmp/sgb-commit-msg-7340.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-240ca9e2/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-240ca9e2/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL A sync-upload-ahead -TempWorktree exits 0 === sync-upload-ahead: temp-worktree mode (/tmp/sgb-wt-a5df2558a6e2 based on origin/master; NAS main tree not touched; -SkipRebase has no effect) === | === sync-upload-ahead: prechecks passed for 1 file(s); starting scp === | OK upload: docs/b.txt (from C:/Users/User/AppData/Local/Temp/sgb-offline-fx-240ca9e2/b.txt) | === git status (pre-commit) === | fatal: not a git repository (or any of the parent directories): .git |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-wt-a5df2558a6e2. | FAIL: SSH step failed (exit 128): pre-commit status | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-240ca9e2/nas","branch":null,"action":"sync-upload-ahead","requested_paths":["docs/b.txt"],"commit":null,"published":false,"verified":false,"side_effects":["uploaded docs/b.txt"],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL B explicit -AuditLogPath: exits 0 (no duplicate-parameter error) === git status (pre-commit) === |  | WARNING: -IgnoreNoise set -- proceeding with ONLY the -Paths files; leaving 2 noise path(s) untouched: |   a.txt |   noise.txt | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'c.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-11764.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-240ca9e2/nas && git commit -F /tmp/sgb-commit-msg-11764.txt -- 'c.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-240ca9e2/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-240ca9e2/nas","branch":null,"action":"publish","requested_paths":["c.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"}
SKIP-LIVE branch-sync.tests.ps1
SKIP-LIVE bundle-retire.tests.ps1
GREEN check-asset-shape.tests.ps1
SKIP-LIVE check-remote-sync.tests.ps1
GREEN check-version-and-publish-scope.tests.ps1
RED completed-after-verification.tests.ps1: exit 1 FAIL V1 published but not verified: the commit is on upstream exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'v.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-1992.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-d21908e0/nas && git commit -F /tmp/sgb-commit-msg-1992.txt -- 'v.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-d21908e0/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-d21908e0/nas","branch":null,"action":"publish","requested_paths":["v.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL V1 published true, verified false is not COMPLETED: PARTIAL, exit 3 exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'v.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-1992.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-d21908e0/nas && git commit -F /tmp/sgb-commit-msg-1992.txt -- 'v.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-d21908e0/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-d21908e0/nas","branch":null,"action":"publish","requested_paths":["v.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL V1 code PUBLISHED_UNVERIFIED and safe_next_action names verify-published exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'v.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-1992.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-d21908e0/nas && git commit -F /tmp/sgb-commit-msg-1992.txt -- 'v.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-d21908e0/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-d21908e0/nas","branch":null,"action":"publish","requested_paths":["v.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"}
GREEN dryrun-contract.tests.ps1
RED git-queue-sheet.tests.ps1: exit 1   FAIL A1 publish with the queue on succeeds exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-14456.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-gq-34e95c98/nas && git commit -F /tmp/sgb-commit-msg-14456.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-gq-34e95c98/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-gq-34e95c98/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} |   FAIL A1 one row for our repo, status done, result OK <sha7> raw={"values":[["\u865f\u78bc\u724c","\u6a5f\u5668","repo","\u52d5\u4f5c","\u72c0\u614b","\u9032\u5834\u6642\u9593","\u5fc3\u8df3","\u7d50\u679c","\u6458\u8981","\u7d30\u7bc0","\u6301\u6709\u6642\u9593","\u5de5\u4f5c\u8b58\u5225","\u7248\u672c"],["other:1:aaaa","PC-X","/other/repo","publish","\u6301\u6709","2026-11-30T20:05:53Z","2026-11-30T20:05:53Z",""],["10401-DT-010:14456:b3a47584","10401-DT-010","/tmp/sgb-offline-gq-34e95c98/nas","publish","\u5b8c\u6210","2026-11-30T20:05:56Z","2026-11-30T20:05:58Z","FAIL:SSH_FAILED","SSH step failed (exit 128): git commit","","2026-11-30T20:05:57Z","job-x","2.36.0"]]} repo=/tmp/sgb-offline-gq-34e95c98/nas |   FAIL C0 own row has 13 cells A-M and H stays a short code raw=13 result=FAIL:SSH_FAILED
GREEN hook-version-check.tests.ps1
GREEN identity-config-init.tests.ps1
GREEN identity-defaults.tests.ps1
SKIP-LIVE identity-defaults-live.tests.ps1
GREEN local-path-normalizer.tests.ps1
SKIP-LIVE merge-ff.tests.ps1
GREEN nas-rev-sync.tests.ps1
SKIP-LIVE nas-sync-actions.tests.ps1
RED offline-fixture.tests.ps1: exit 1 FAIL F1 publish exits 0 === git status (pre-commit) === |  | WARNING: -IgnoreNoise set -- proceeding with ONLY the -Paths files; leaving 1 noise path(s) untouched: |   peer.txt | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' '皜祈岫.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-12820.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-1760ecff/nas && git commit -F /tmp/sgb-commit-msg-12820.txt -- 'a.txt' '皜祈岫.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-1760ecff/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-1760ecff/nas","branch":null,"action":"publish","requested_paths":["a.txt","皜祈岫.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL F1 upstream holds a.txt  | FAIL F1 peer.txt is still the only uncommitted entry
RED paths-noise-sidecar.tests.ps1: exit 1 FAIL P3 nas-commit-native with -Paths: COMPLETED, only a.txt published, other.txt not swept in exit=1 === git status (pre-commit) === | FAIL step: git commit | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-69c5fc7b/nas.
GREEN permission-hook-call-form.tests.ps1
SKIP-LIVE publish-dir-prefix-nested.tests.ps1
SKIP-LIVE publish-many-paths.tests.ps1
SKIP-LIVE publish-pull-autostash.tests.ps1
SKIP-LIVE publish-staged-deletion.tests.ps1
SKIP-LIVE publish-temp-worktree.tests.ps1
RED push-files-archive-plan.tests.ps1: exit 1 FAIL P1 push-files -Message: COMPLETED, exit 0, published and verified exit=1 === push-files: prechecks passed for 2 file(s); starting scp === | OK write: docs/p1.txt (from C:/Users/User/AppData/Local/Temp/sgb-offline-fx-07092b15/local/p1.txt) | OK write: docs/sub/p2.txt (from C:/Users/User/AppData/Local/Temp/sgb-offline-fx-07092b15/local/p2.txt) |  | === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'docs/p1.txt' 'docs/sub/p2.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-9828.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-07092b15/nas && git commit -F /tmp/sgb-commit-msg-9828.txt -- 'docs/p1.txt' 'docs/sub/p2.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-07092b15/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-07092b15/nas","branch":null,"action":"push-files","requested_paths":["docs/p1.txt docs/sub/p2.txt"],"commit":null,"published":false,"verified":false,"side_effects":["uploaded docs/p1.txt","uploaded docs/sub/p2.txt"],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL P1 upstream holds both files in one new commit README.md
SKIP-LIVE read-ref.tests.ps1
SKIP-LIVE realign-main-tree.tests.ps1
SKIP-LIVE rebase-continue.tests.ps1
SKIP-LIVE reclaim-uploads.tests.ps1
GREEN remote-root-normalizer.tests.ps1
SKIP-LIVE remove-prune-and-write-verify.tests.ps1
RED result-contract.tests.ps1: exit 1 FAIL COMPLETED: status COMPLETED, exit 0, published true, commit equals the upstream tip exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-14856.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-0520a792/nas && git commit -F /tmp/sgb-commit-msg-14856.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-0520a792/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-0520a792/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL COMPLETED: action, requested_paths and side_effects are filled  | PASS FAILED last line is JSON with all 12 fields
RED retry-idempotent.tests.ps1: exit 1 FAIL A first publish: COMPLETED, exit 0 exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-13100.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-ac1041b5/nas && git commit -F /tmp/sgb-commit-msg-13100.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-ac1041b5/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-ac1041b5/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL A retry: ALREADY_SYNCED, exit 0 (no false FAILED, does not die at git commit) exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-15116.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-ac1041b5/nas && git commit -F /tmp/sgb-commit-msg-15116.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-ac1041b5/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-ac1041b5/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL A second retry: still ALREADY_SYNCED, counts unchanged
RED retry-paths-state-first.tests.ps1: exit 1 FAIL E setup: publish c.txt COMPLETED exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'c.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-13616.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-4e0b58b5/nas && git commit -F /tmp/sgb-commit-msg-13616.txt -- 'c.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-4e0b58b5/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-4e0b58b5/nas","branch":null,"action":"publish","requested_paths":["c.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL E1 first revert-and-sync: COMPLETED, exit 0, published, verified exit=1 === commits to revert (newest first) === | 364aa2a51f15b1497bf17efb8b1c2904f3eef980 |  | === git revert (newest first) === | error: your local changes would be overwritten by revert. | hint: commit your changes or stash them to proceed. | fatal: revert failed | FAIL step: revert 364aa2a51f15b1497bf17efb8b1c2904f3eef980 | Remote command: cd /tmp/sgb-offline-fx-4e0b58b5/nas && git revert --no-edit 364aa2a51f15b1497bf17efb8b1c2904f3eef980 | FAIL: SSH step failed (exit 128): revert 364aa2a51f15b1497bf17efb8b1c2904f3eef980 | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-4e0b58b5/nas","branch":null,"action":"revert-and-sync","requested_paths":[],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL E2 retry: ALREADY_SYNCED, exit 0 (the revert already exists; it is not reverted again) exit=1 === commits to revert (newest first) === | 364aa2a51f15b1497bf17efb8b1c2904f3eef980 |  | === git revert (newest first) === | error: your local changes would be overwritten by revert. | hint: commit your changes or stash them to proceed. | fatal: revert failed | FAIL step: revert 364aa2a51f15b1497bf17efb8b1c2904f3eef980 | Remote command: cd /tmp/sgb-offline-fx-4e0b58b5/nas && git revert --no-edit 364aa2a51f15b1497bf17efb8b1c2904f3eef980 | FAIL: SSH step failed (exit 128): revert 364aa2a51f15b1497bf17efb8b1c2904f3eef980 | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-4e0b58b5/nas","branch":null,"action":"revert-and-sync","requested_paths":[],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"}
SKIP-LIVE sidecar-free-upload.tests.ps1
SKIP-LIVE snapshot-archive.tests.ps1
GREEN check-sgb-spec.tests.ps1
RED ssh-failclosed.tests.ps1: exit 1 PASS L1 every ssh fails: FAILED SSH_UNREACHABLE, exit 1 | PASS L2 only the lock script fails: FAILED SSH_UNREACHABLE, exit 1, not LOCK_TIMEOUT | PASS B1 hash probe fails: FAILED SSH_UNREACHABLE, exit 1 (not treated as "remote file absent")
GREEN stash-actions.tests.ps1
GREEN sync-local-clone-record-note.tests.ps1
RED two-hop-failure.tests.ps1: exit 1 FAIL publish status PARTIAL (not COMPLETED, not FAILED), exit 3 exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-10544.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-74098234/nas && git commit -F /tmp/sgb-commit-msg-10544.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-74098234/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-74098234/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL publish hop 1 kept (NAS HEAD is the commit field), hop 2 failed (upstream tip unchanged) commit= nas=4bf0065a7a922dd67208a3cb9d991b725de31a51 | FAIL publish the rejected push is stated in the output
SKIP-LIVE upload-guard.tests.ps1
RED verify-nasrev.tests.ps1: exit 1 FAIL V1 setup: publish COMPLETED and upstream has the commit exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-2844.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-02962e30/nas && git commit -F /tmp/sgb-commit-msg-2844.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-02962e30/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-02962e30/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | PASS V2 NAS on branch side, no -BranchName (upstream has no branch side): fails closed, never OK | FAIL V3 setup: temp-worktree push landed on upstream, NAS main tree HEAD did not move exit=1 === sync-upload-ahead: temp-worktree mode (/tmp/sgb-wt-23e86496c401 based on origin/master; NAS main tree not touched; -SkipRebase has no effect) === | === sync-upload-ahead: prechecks passed for 1 file(s); starting scp === | OK upload: tw.txt (from C:\Users\User\AppData\Local\Temp\sgb-offline-fx-02962e30\local\tw.txt) | === git status (pre-commit) === | fatal: not a git repository (or any of the parent directories): .git |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-wt-23e86496c401. | FAIL: SSH step failed (exit 128): pre-commit status | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-02962e30/nas","branch":null,"action":"sync-upload-ahead","requested_paths":["tw.txt"],"commit":null,"published":false,"verified":false,"side_effects":["uploaded tw.txt"],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"}
OFFLINE-TESTS: run=25 green=13 red=12 skipped-live=19
OFFLINE-TESTS-EXIT: 1
```
exit=1

Label: backend-record-note-tests-green
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-space-rumi/skill/synology-git-backend/tests/sync-local-clone-record-note.tests.ps1
```text
  ok   D1 ValidateSet has record-note
  ok   D2 describe capabilities list record-note
  ok   N1 record-note exits 0 with COMPLETED
  ok   N2 exactly one NOTE row
  ok   N3 row has 13 cells and status done
  ok   N4 I is the summary and J the detail
  ok   N5 L is SGB_QUEUE_NOTE and M the version
  ok   N6 K is a UTC timestamp
  ok   M1 secrets are not in the sheet
  ok   M2 masked markers present
  ok   A1 missing -Summary refused non-zero
  ok   A2 missing -Detail refused non-zero
  ok   A3 no row written on refusal
  ok   S1 sheet down does not fail the caller, code SHEET_DOWN
  ok   S2 the note went to the backlog
  ok   Q1 queue off is BLOCKED QUEUE_OFF, not an exception
  ok   R1 -Result FAIL:<CODE> exits 0, one row with H = the value, I/J as given
  ok   R2 bad -Result 'OK abc1234' is BLOCKED ARGUMENT_INVALID, exit non-zero, no row
  ok   R2 bad -Result 'NOTE' is BLOCKED ARGUMENT_INVALID, exit non-zero, no row
  ok   R2 bad -Result 'fail:x' is BLOCKED ARGUMENT_INVALID, exit non-zero, no row
  ok   R2 bad -Result 'FAIL:' is BLOCKED ARGUMENT_INVALID, exit non-zero, no row
  ok   R2 bad -Result 'FAIL:lower' is BLOCKED ARGUMENT_INVALID, exit non-zero, no row
  ok   R2 bad -Result 'FAIL:A B' is BLOCKED ARGUMENT_INVALID, exit non-zero, no row
  ok   R3 sheet down: -Result row goes to the backlog with the FAIL:<CODE> result, not NOTE
  ok   D3 ValidateSet has sync-local-clone
  ok   D4 describe lists sync-local-clone
  ok   C1 success exits 0 COMPLETED
  ok   C2 NAS main tree was aligned to the upstream tip (realign ran)
  ok   C3 local clone reset to origin/master
  ok   C4 exactly one backup branch with a timestamp name
  ok   C5 backup points to the pre-reset local HEAD
  ok   C6 output names the backup branch and before/after sha
  ok   C7 side_effects list reset and backup
  ok   C8 result commit is the new HEAD
  ok   F1 realign failure stops non-zero
  ok   F2 local HEAD unchanged, no backup
  ok   F3 sheet row names the failed step realign
  ok   F4 unpublished sha stops non-zero
  ok   F5 local HEAD unchanged, no backup
  ok   F6 sheet row names the failed step verify
  ok   F7 backup failure stops non-zero
  ok   F8 local HEAD unchanged
  ok   F9 sheet row names the failed step backup
  ok   F10 result has safe_next_action
  ok   G1 dirty clone refused BLOCKED non-zero
  ok   G2 HEAD and the edited file unchanged
  ok   G3 no backup branch and NAS tree untouched
  ok   G4 sheet row written for the refusal
  ok   V1 header version comment is at least 2.36.0
  ok   V2 SgbQVersion is at least 2.36.0
  ok   V3 describe version is at least 2.36.0
sync-local-clone-record-note.tests: all ok
```
exit=0

Label: wrapper-git-sync-upload-ahead-tests
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-space-rumi/skill/synology-agent-script/tests/git-sync-upload-ahead.tests.ps1
```text
--- git-show-lf-normalization ---
warning: in the working copy of 'gone.txt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of 'keep.txt', LF will be replaced by CRLF the next time Git touches it
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["caf.txt"],"deleted":[],"head_sha":"9fa50d6e22cafa82e6320dbcd57694cb464c99bd","published_sha":"9fa50d6e22cafa82e6320dbcd57694cb464c99bd","upstream_tip":"9fa50d6e22cafa82e6320dbcd57694cb464c99bd","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published 9fa50d6e22cafa82e6320dbcd57694cb464c99bd verified on upstream; local aligned onto origin/master (9fa50d6e22cafa82e6320dbcd57694cb464c99bd)"}
--- trailing-blank-lines-preserved ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["blank.txt","crlf-blank.txt"],"deleted":[],"head_sha":"edb96b5a32ba13ddf6e6515af07461db92498064","published_sha":"edb96b5a32ba13ddf6e6515af07461db92498064","upstream_tip":"edb96b5a32ba13ddf6e6515af07461db92498064","verified":true,"message":"git-sync-upload-ahead: uploaded 2 file(s), deleted 0 file(s) for fixture-repo (master); published edb96b5a32ba13ddf6e6515af07461db92498064 verified on upstream; local aligned onto origin/master (edb96b5a32ba13ddf6e6515af07461db92498064)"}
--- binary-png-roundtrip-exact ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["sample.png"],"deleted":[],"head_sha":"954bafba00c9271b423da4d4d3bbd5dc37d771c9","published_sha":"954bafba00c9271b423da4d4d3bbd5dc37d771c9","upstream_tip":"954bafba00c9271b423da4d4d3bbd5dc37d771c9","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published 954bafba00c9271b423da4d4d3bbd5dc37d771c9 verified on upstream; local aligned onto origin/master (954bafba00c9271b423da4d4d3bbd5dc37d771c9)"}
--- binary-exe-roundtrip-exact ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["sample.exe"],"deleted":[],"head_sha":"d63bf9df5479f5cdf23df68d762238f1ca462b13","published_sha":"d63bf9df5479f5cdf23df68d762238f1ca462b13","upstream_tip":"d63bf9df5479f5cdf23df68d762238f1ca462b13","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published d63bf9df5479f5cdf23df68d762238f1ca462b13 verified on upstream; local aligned onto origin/master (d63bf9df5479f5cdf23df68d762238f1ca462b13)"}
--- filemap-and-delete-dispatch ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["keep.txt","new.txt"],"deleted":["gone.txt"],"head_sha":"2f8923e38ceb4321b07fef0f0db33349f670aa80","published_sha":"2f8923e38ceb4321b07fef0f0db33349f670aa80","upstream_tip":"2f8923e38ceb4321b07fef0f0db33349f670aa80","verified":true,"message":"git-sync-upload-ahead: uploaded 2 file(s), deleted 1 file(s) for fixture-repo (master); published 2f8923e38ceb4321b07fef0f0db33349f670aa80 verified on upstream; local aligned onto origin/master (2f8923e38ceb4321b07fef0f0db33349f670aa80)"}
--- force-forwarded ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["keep.txt"],"deleted":[],"head_sha":"c8f011b1bfb274233f1933495cd901d01238eec7","published_sha":"c8f011b1bfb274233f1933495cd901d01238eec7","upstream_tip":"c8f011b1bfb274233f1933495cd901d01238eec7","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published c8f011b1bfb274233f1933495cd901d01238eec7 verified on upstream; local aligned onto origin/master (c8f011b1bfb274233f1933495cd901d01238eec7)"}
--- tempworktree-forwarded ---
--- base-commit-forwarded ---
--- commit-body-forwarded ---
--- msys-remoteroot-restored ---
--- diverged-refused ---
git-sync-upload-ahead: fixture-repo (master) has diverged and rebasing the local commits onto origin/master conflicted;
 the rebase was aborted and the local branch is unchanged. Nothing was uploaded. Merge origin/master into the local bra
nch yourself (git merge origin/master), resolve it, then retry.
At C:\Users\User\.claude\agent-space-rumi\skill\synology-agent-script\script\synology-agent-script.ps1:280 char:5
+     throw $Message
+     ~~~~~~~~~~~~~~
    + CategoryInfo          : OperationStopped: (git-sync-upload...it, then retry.:String) [], RuntimeException
    + FullyQualifiedErrorId : git-sync-upload-ahead: fixture-repo (master) has diverged and rebasing the local commits
    onto origin/master conflicted; the rebase was aborted and the local branch is unchanged. Nothing was uploaded. Me
  rge origin/master into the local branch yourself (git merge origin/master), resolve it, then retry.

git-sync-upload-ahead: fixture-repo (master) has diverged -- origin/master is not an ancestor of HEAD, and the local wo
rking tree is dirty ( M gone.txt), so the local commits cannot be rebased onto origin/master. Nothing was uploaded. Cle
an the working tree, or merge origin/master into the local branch first (git merge), then retry.
At C:\Users\User\.claude\agent-space-rumi\skill\synology-agent-script\script\synology-agent-script.ps1:280 char:5
+     throw $Message
+     ~~~~~~~~~~~~~~
    + CategoryInfo          : OperationStopped: (git-sync-upload...e), then retry.:String) [], RuntimeException
    + FullyQualifiedErrorId : git-sync-upload-ahead: fixture-repo (master) has diverged -- origin/master is not an anc
   estor of HEAD, and the local working tree is dirty ( M gone.txt), so the local commits cannot be rebased onto orig
  in/master. Nothing was uploaded. Clean the working tree, or merge origin/master into the local branch first (git m
 erge), then retry.

--- main-tree-lags-upstream-refused ---
git-sync-upload-ahead: MAIN TREE LAGS UPSTREAM -- origin/master (0ff11f374fbfca9983908c503072ccc3036be557) is not the r
eal upstream tip cccccccccccccccccccccccccccccccccccccccc. Run merge-ff -BranchName origin/master, then git fetch origi
n and retry; nothing was uploaded.
At C:\Users\User\.claude\agent-space-rumi\skill\synology-agent-script\script\synology-agent-script.ps1:280 char:5
+     throw $Message
+     ~~~~~~~~~~~~~~
    + CategoryInfo          : OperationStopped: (git-sync-upload...g was uploaded.:String) [], RuntimeException
    + FullyQualifiedErrorId : git-sync-upload-ahead: MAIN TREE LAGS UPSTREAM -- origin/master (0ff11f374fbfca9983908c5
   03072ccc3036be557) is not the real upstream tip cccccccccccccccccccccccccccccccccccccccc. Run merge-ff -BranchName
   origin/master, then git fetch origin and retry; nothing was uploaded.

--- fetch-failed-refused ---
git-sync-upload-ahead: git fetch origin master failed (exit 128) -- cannot trust the local origin/master ref, so nothin
g was uploaded. Fix connectivity and retry.
At C:\Users\User\.claude\agent-space-rumi\skill\synology-agent-script\script\synology-agent-script.ps1:1034 char:13
+             throw "git-sync-upload-ahead: git fetch origin $Branch fa ...
+             ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : OperationStopped: (git-sync-upload...vity and retry.:String) [], RuntimeException
    + FullyQualifiedErrorId : git-sync-upload-ahead: git fetch origin master failed (exit 128) -- cannot trust the loc
   al origin/master ref, so nothing was uploaded. Fix connectivity and retry.

--- local-align-after-success ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["keep.txt"],"deleted":[],"head_sha":"84b4a86cfc23a533788f21ba3a3dd32eab1cc218","published_sha":"84b4a86cfc23a533788f21ba3a3dd32eab1cc218","upstream_tip":"84b4a86cfc23a533788f21ba3a3dd32eab1cc218","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published 84b4a86cfc23a533788f21ba3a3dd32eab1cc218 verified on upstream; local aligned onto origin/master (84b4a86cfc23a533788f21ba3a3dd32eab1cc218)"}
--- dirty-worktree-aborts ---
{"ok":false,"repo_name":"fixture-repo","branch":"master","reason":"dirty-worktree","published_sha":"8aef8fbc5733404974c229ec43f6a66f97c722a2","message":"git-sync-upload-ahead: upload to NAS succeeded and is verified on upstream (8aef8fbc5733404974c229ec43f6a66f97c722a2); local working tree is dirty -- stopping before local alignment, no checkout -B performed. Dirty files:  M keep.txt","verified":true,"local_aligned":false,"upstream_tip":"8aef8fbc5733404974c229ec43f6a66f97c722a2","dirty_files":[" M keep.txt"]}
--- stale-stat-not-dirty ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["keep.txt"],"deleted":[],"head_sha":"e529f6ed1a9dd560c034ac4c9a36baeb691db6b5","published_sha":"e529f6ed1a9dd560c034ac4c9a36baeb691db6b5","upstream_tip":"e529f6ed1a9dd560c034ac4c9a36baeb691db6b5","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published e529f6ed1a9dd560c034ac4c9a36baeb691db6b5 verified on upstream; local aligned onto origin/master (e529f6ed1a9dd560c034ac4c9a36baeb691db6b5)"}
--- lagging-main-tree-merge-ff ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["keep.txt"],"deleted":[],"head_sha":"d274ab0e1400c1e293875fb350a80224a9bb360d","published_sha":"d274ab0e1400c1e293875fb350a80224a9bb360d","upstream_tip":"d274ab0e1400c1e293875fb350a80224a9bb360d","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published d274ab0e1400c1e293875fb350a80224a9bb360d verified on upstream; local aligned onto origin/master (d274ab0e1400c1e293875fb350a80224a9bb360d)"}
--- diverged-rebase-publish ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["keep.txt"],"deleted":[],"head_sha":"a3f805b08dcbfd72fcc86931d8cb092fc2e90f82","published_sha":"a3f805b08dcbfd72fcc86931d8cb092fc2e90f82","upstream_tip":"a3f805b08dcbfd72fcc86931d8cb092fc2e90f82","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published a3f805b08dcbfd72fcc86931d8cb092fc2e90f82 verified on upstream; local aligned onto origin/master (a3f805b08dcbfd72fcc86931d8cb092fc2e90f82)"}
--- align-to-published-tip ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["keep.txt"],"deleted":[],"head_sha":"5ade5089b31cec67bc5132fb541c7925316e4595","published_sha":"5ade5089b31cec67bc5132fb541c7925316e4595","upstream_tip":"5ade5089b31cec67bc5132fb541c7925316e4595","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published 5ade5089b31cec67bc5132fb541c7925316e4595 verified on upstream; local aligned onto origin/master (5ade5089b31cec67bc5132fb541c7925316e4595)"}
--- unpublished-local-commit-kept ---
{"ok":false,"repo_name":"fixture-repo","branch":"master","reason":"unpublished-local-commits","published_sha":"ac9fb570eaad08d0a5cc7fb4ff5b7cd29de5917f","message":"git-sync-upload-ahead: upload to NAS succeeded, but the local clone holds 1 commit(s) that were not part of this upload and are not on origin/master: 1e023c0397430602c8f48896f493619ddd49192f. Aligning would drop them -- local clone left untouched, no checkout -B performed.","unpublished_commits":["1e023c0397430602c8f48896f493619ddd49192f"],"upstream_tip":"ac9fb570eaad08d0a5cc7fb4ff5b7cd29de5917f"}
--- merge-ff-refused-stops ---
git-sync-upload-ahead: main-tree-not-fast-forwarded -- MAIN TREE LAGS UPSTREAM (afe7fee1f4fa8bb0af3ab8419a9714b35206abd
a is behind the real upstream tip b8e3e448de0f45654791dbcbf7ee6cfd888da0c9) and the backend refused merge-ff -BranchNam
e origin/master, so the NAS main tree could not be caught up. Resolve what the refusal names (for example another sessi
on's uncommitted tracked files on the NAS main tree), then retry. Refusal: synology-git-backend failed (exit 1): stub m
erge-ff: refused, the main tree has uncommitted tracked changes (peer files) Nothing was uploaded; the local clone is u
nchanged.
At C:\Users\User\.claude\agent-space-rumi\skill\synology-agent-script\script\synology-agent-script.ps1:280 char:5
+     throw $Message
+     ~~~~~~~~~~~~~~
    + CategoryInfo          : OperationStopped: (git-sync-upload...e is unchanged.:String) [], RuntimeException
    + FullyQualifiedErrorId : git-sync-upload-ahead: main-tree-not-fast-forwarded -- MAIN TREE LAGS UPSTREAM (afe7fee1
   f4fa8bb0af3ab8419a9714b35206abda is behind the real upstream tip b8e3e448de0f45654791dbcbf7ee6cfd888da0c9) and the
   backend refused merge-ff -BranchName origin/master, so the NAS main tree could not be caught up. Resolve what the
  refusal names (for example another session's uncommitted tracked files on the NAS main tree), then retry. Refusal
: synology-git-backend failed (exit 1): stub merge-ff: refused, the main tree has uncommitted tracked changes (pee    r
 files) Nothing was uploaded; the local clone is unchanged.

{"ok":false,"repo_name":"fixture-repo","branch":"master","reason":"main-tree-not-fast-forwarded","published_sha":"c85a81455dd5784a5c9c089436ad377a701c6909","message":"git-sync-upload-ahead: upload to NAS succeeded, but main-tree-not-fast-forwarded -- MAIN TREE LAGS UPSTREAM (541ae3b44576c5be97f065ae180d1a4ec4cf0a4d is behind the real upstream tip c85a81455dd5784a5c9c089436ad377a701c6909) and the backend refused merge-ff -BranchName origin/master, so the NAS main tree could not be caught up. Resolve what the refusal names (for example another session\u0027s uncommitted tracked files on the NAS main tree), then retry. Refusal: synology-git-backend failed (exit 1): stub merge-ff: refused, the main tree has uncommitted tracked changes (peer files) -- local clone left untouched, no checkout -B performed."}
--- failure-records-in-queue-sheet ---
--- end-to-end-disposable-repo-lf-roundtrip (live SSH, disposable NAS repo) ---
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
warning: You appear to have cloned an empty repository.
warning: in the working copy of 'ahead.txt', LF will be replaced by CRLF the next time Git touches it
From /tmp/gsua-e2e-1796069873/origin
 * branch            master     -> FETCH_HEAD
To /tmp/gsua-e2e-1796069873/origin.git
   9a63a1a..75616d4  master -> master
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["ahead.txt"],"deleted":[],"head_sha":"75616d4b37e47042f823c857640eca451faafc7c","published_sha":"75616d4b37e47042f823c857640eca451faafc7c","upstream_tip":"75616d4b37e47042f823c857640eca451faafc7c","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published 75616d4b37e47042f823c857640eca451faafc7c verified on upstream; local aligned onto origin/master (75616d4b37e47042f823c857640eca451faafc7c)"}
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
  hex dump of committed ahead.txt on NAS:  6c 69 6e 65 20 6f 6e 65 0a 6c 69 6e 65 20 74 77  6f 20 43 4a 4b 20 e6 b8 ac e8 a9 a6 0a
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
--- e2e-modify-tracked-file (live SSH, disposable NAS repo) ---
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
warning: You appear to have cloned an empty repository.
From /tmp/gsua-e2e-mod-1796069898/origin
 * branch            master     -> FETCH_HEAD
To /tmp/gsua-e2e-mod-1796069898/origin.git
   debab01..4a239f8  master -> master
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["seed.txt"],"deleted":[],"head_sha":"4a239f887860733d563773a0479db1cd1ed1fc68","published_sha":"4a239f887860733d563773a0479db1cd1ed1fc68","upstream_tip":"4a239f887860733d563773a0479db1cd1ed1fc68","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published 4a239f887860733d563773a0479db1cd1ed1fc68 verified on upstream; local aligned onto origin/master (4a239f887860733d563773a0479db1cd1ed1fc68)"}
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
--- e2e-tempworktree-lag-heal (live SSH, disposable NAS repo) ---
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
warning: You appear to have cloned an empty repository.
To /tmp/gsua-e2e-lag-1796069924/origin.git
   ba595ee..fa100d1  HEAD -> master
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["seed.txt"],"deleted":[],"head_sha":"fa100d150f19472244a04c078dd9272775e98176","published_sha":"fa100d150f19472244a04c078dd9272775e98176","upstream_tip":"fa100d150f19472244a04c078dd9272775e98176","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published fa100d150f19472244a04c078dd9272775e98176 verified on upstream; local aligned onto origin/master (fa100d150f19472244a04c078dd9272775e98176)"}
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
[PASS] git-sync-upload-ahead ($Only=all)
```
exit=0

Label: sgb-spec-gate-check
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-space-rumi/skill/synology-git-backend/tests/spec-gate/check-sgb-spec.ps1 -SpecPath C:/Users/User/.claude/agent-space-rumi/project/synology-agent-script-maintain/Synology-git-backend-SPEC.md -BaseRef cc37b5e6cff609b5b5d01eba6b637a9cf47c4126 -DeployRoot C:/Users/User/.claude
```text
INFO C02-actions 42 actions in ValidateSet
OK C02-mutating-subset 24 mutating actions all in ValidateSet
OK C02-required-action rebase-continue present in ValidateSet and mutatingActions
OK C02-classified all 42 actions classified (24 mutating, 18 read-only)
OK C03-dryrun global DryRun guard before the action switch
OK C04-result-fields function Write-SgbResult defines all 12 fields
OK C04-result-used every mutating action emits through the result function
OK C04-statuses all 5 status values appear in code
OK C04-partial-exit push failure is not downgraded to exit 0 without PARTIAL
OK C05-stash-advice no git stash advice
OK C05-autostash no --autostash command
OK C05-add-all no unscoped git add -A command
OK C05-ssh-loglevel every & ssh carries LogLevel=ERROR
OK C06-silent-probe Invoke-SSH-Silent does not turn failure into an empty string
OK C07-verify-published verify-published uses an ancestor check
OK C08-nas-rev-sync nas-rev-sync does not run git fetch
OK C09-action-count header action count matches ValidateSet
OK C09-dead-claude-skills no claude-skills dead branches
OK C09-force-contradiction no -Force taxonomy contradiction
OK C09-skill-actions every action is listed in SKILL.md
OK C09-readme-actions every action is listed in README.md
OK C09-describe-capabilities describe capabilities cover every action
OK C10-safe-next-action safe_next_action documented
OK C10-spec-reference SPEC referenced
INFO C10-force-mention SKILL.md:28 (judge under sgb-5)
INFO C10-force-mention SKILL.md:36 (judge under sgb-5)
INFO C10-force-mention SKILL.md:40 (judge under sgb-5)
INFO C10-force-mention SKILL.md:45 (judge under sgb-5)
INFO C10-force-mention SKILL.md:91 (judge under sgb-5)
INFO C10-force-mention SKILL.md:92 (judge under sgb-5)
INFO C10-force-mention SKILL.md:186 (judge under sgb-5)
INFO C10-force-mention SKILL.md:188 (judge under sgb-5)
INFO C10-force-mention README.md:9 (judge under sgb-5)
INFO C10-force-mention README.md:13 (judge under sgb-5)
INFO C10-force-mention README.md:41 (judge under sgb-5)
OK C11-parallel-engine native-publish-verify.ps1 not in the skill directory
OK C11-parallel-engine-doc docs do not reference native-publish-verify
OK C12-version header, describe and SKILL all 2.37.0
OK C12-base-version version bumped v2.34.0 -> v2.37.0 since BaseRef
OK C13-test-markers all 43 test files carry Mode and SPEC-8 markers
OK C13-categories all 8 SPEC section 8 categories have a marked test
OK C13-hardcoded-path no hard-coded user paths in tests
OK C13-offline-runner offline runner present (run-offline.ps1)
INFO C13-live-test branch-sync.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test bundle-retire.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test check-remote-sync.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test identity-defaults-live.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test merge-ff.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test nas-sync-actions.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test publish-dir-prefix-nested.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test publish-many-paths.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test publish-pull-autostash.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test publish-staged-deletion.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test publish-temp-worktree.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test read-ref.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test realign-main-tree.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test rebase-continue.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test reclaim-uploads.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test remove-prune-and-write-verify.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test sidecar-free-upload.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test snapshot-archive.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test upload-guard.tests.ps1 is Live (not executed by the gate)
OK C14-sidecar-under-force sidecar is refreshed on every write path
OK C15-skill-questions sgb-1..9 all present
OK C15-command commands\sgb-spec-gate.md present
OK C15-manifest install-items.json has the type:command entry
OK C15-deployed-copy deployed command copy is byte-equal to source
OK C16-skill-ascii SKILL.md is ASCII
OK C16-no-checklist no CHECKLIST.md
INFO C17-dynamic AC3 (retry checks state first), AC4 (second hop PARTIAL), AC17-AC20, AC22-AC24 are not statically checkable: judged by tests, sgb-2..9 and QA
SUMMARY mismatches=0
```
exit=0

Label: scope-diff
Recorded command: git -C C:/Users/User/.claude/agent-space-rumi diff --name-only cc37b5e6cff609b5b5d01eba6b637a9cf47c4126..ea5248b0 -- skill project/synology-agent-script-maintain
```text
project/synology-agent-script-maintain/README.md
project/synology-agent-script-maintain/STATE.md
project/synology-agent-script-maintain/Synology-git-backend-SPEC.md
project/synology-agent-script-maintain/items/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120.md
project/synology-agent-script-maintain/items/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120/_audit.log
project/synology-agent-script-maintain/items/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120/item.md
skill/synology-agent-script/README.md
skill/synology-agent-script/SKILL.md
skill/synology-agent-script/script/synology-agent-script.ps1
skill/synology-agent-script/tests/fixtures/stub-backend-chain.ps1
skill/synology-agent-script/tests/git-sync-upload-ahead.tests.ps1
skill/synology-agent-script/tests/self/upload-ahead-binary-safe.ps1
skill/synology-agent-script/tests/self/upload-base-real-tip.ps1
skill/synology-agent-script/tests/self/wrapper-failure-record-docs.ps1
skill/synology-git-backend/README.md
skill/synology-git-backend/SKILL.md
skill/synology-git-backend/USER-PROMPT.md
skill/synology-git-backend/git-queue-sheet.ps1
skill/synology-git-backend/synology-git-backend.ps1
skill/synology-git-backend/tests/dryrun-contract.tests.ps1
skill/synology-git-backend/tests/git-queue-sheet.tests.ps1
skill/synology-git-backend/tests/self/record-note-result-docs.ps1
skill/synology-git-backend/tests/spec-gate/check-sgb-spec.ps1
skill/synology-git-backend/tests/stash-actions.tests.ps1
skill/synology-git-backend/tests/sync-local-clone-record-note.tests.ps1
skill/synology-git-backend/upstream-baseline.ps1
```
exit=0

Label: describe-backend-deployed
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/synology-git-backend/synology-git-backend.ps1 -Action describe
```text
{"backend":"synology-git","identity_fields":["RemoteHost","Port","SshUser","SshKey","RemoteRoot"],"capabilities":["stash-list","stash-show","stash-drop","status","read","write","list","remove","move","publish","describe","baseline-guard","caller-friendly-params","scoped-add","rev-parse","diff-paths","find","grep","log","archive-plan","revert-and-sync","publish-noise-guard","remote-lock","push-files","publish-partial-force","verify-published","delete-branch","write-commit","remove-commit","nas-rev-sync","nas-commit-native","sync-upload-ahead","temp-worktree-fallback","rebase-continue","merge-ff","realign-main-tree","reclaim-uploads","read-ref","fetch-upstream-ref","upstream-baseline","upload-guard","branch-heads","push-branch","snapshot-backup","archive-branch","bundle-branch","retire-branch","git-queue-sheet","queue-hold","queue-release","git-queue-fail-detail","record-note","sync-local-clone","init-identity-config"],"version":"2.37.0"}
```
exit=0

Label: describe-wrapper-deployed
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/synology-agent-script/script/synology-agent-script.ps1 -Action describe
```text
{"name":"synology-agent-script","version":"v1.12.0","actions":["describe","skills-drift","skills-sync-folder","skills-add","skills-delete","skills-init","skills-show-config","memory-read","memory-write","memory-list","memory-find","memory-update-index","archive-move","executions-audit","guarded-replace","git-sync-status","git-sync-ff","git-sync-test-merge","git-sync-upload-ahead","git-sync-branches","git-archive-branches","git-snapshot-backup","git-delete-branches"]}
```
exit=0

Label: criterion14-real-sheet-record-note
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/synology-git-backend/synology-git-backend.ps1 -Action record-note -Result FAIL:WRAPPER_CRITERION14_CHECK -Summary criterion 14 real sheet check (test row) -Detail item todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120 live check of record-note -Result; no secrets
```text
Missing required identity params for action 'record-note': RemoteRoot. -RemoteRoot must always be passed explicitly; an
 omitted RemoteHost/Port/SshKey/SshUser is read from C:\Users\User\AppData\Roaming\synology-git-backend\config.json, bu
t an explicit empty/zero value is treated as missing.
At C:\Users\User\.claude\skills\synology-git-backend\synology-git-backend.ps1:711 char:5
+     throw "Missing required identity params for action '$Action': $($ ...
+     ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : OperationStopped: (Missing require...ted as missing.:String) [], RuntimeException
    + FullyQualifiedErrorId : Missing required identity params for action 'record-note': RemoteRoot. -RemoteRoot must
   always be passed explicitly; an omitted RemoteHost/Port/SshKey/SshUser is read from C:\Users\User\AppData\Roaming\
  synology-git-backend\config.json, but an explicit empty/zero value is treated as missing.
```
exit=1

Label: criterion14-real-sheet-record-note-2
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/synology-git-backend/synology-git-backend.ps1 -Action record-note -RemoteRoot /home/jenkins/agent-space-rumi -Result FAIL:WRAPPER_CRITERION14_CHECK -Summary criterion 14 real sheet check (test row) -Detail item todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120 live check of record-note -Result; no secrets
```text
{"status":"COMPLETED","code":"NOTE_RECORDED","repo":"rumi725p.synology.me:/home/jenkins/agent-space-rumi","branch":null,"action":"record-note","requested_paths":[],"commit":null,"published":false,"verified":false,"side_effects":["note-row-written"],"requires_user_authorization":false,"safe_next_action":"none"}
```
exit=0

Label: verify-published-run
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/synology-git-backend/synology-git-backend.ps1 -Action verify-published -RemoteRoot /home/jenkins/agent-space-rumi -Commit 2f67995f
```text
main tree (jenkins host) HEAD:  2f67995f0903a0d1297040d66cc2d2410d379c2c
upstream (origin) tip:  2f67995f0903a0d1297040d66cc2d2410d379c2c
OK verify-published: commit 2f67995f0903a0d1297040d66cc2d2410d379c2c is in origin/master (2f67995f0903a0d1297040d66cc2d2410d379c2c).
```
exit=0

Label: sheet-readback-criterion14
Recorded command: powershell -NoProfile -File C:/tmp/apr/readback.ps1
```text
total rows: 1; last sheet row: System.Object[]
FOUND sheet_row=2 H=OK repo=/tmp/sgbq-live-test action=queue-hold version=
  I=
  J=
FOUND sheet_row=3 H=LOCK_TIMEOUT:10202-DT-007:11116:26522e81 repo=/tmp/sgbq-live-test action=queue-hold version=
  I=
  J=
FOUND sheet_row=4 H=OK repo=/tmp/sgbq-live-test action=queue-hold version=
  I=
  J=
FOUND sheet_row=5 H=OK repo=/home/jenkins/agent-space-rumi action=queue-hold version=
  I=
  J=
FOUND sheet_row=6 H=OK e015a58 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=
  I=
  J=
FOUND sheet_row=7 H=OK f6f43c4 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=
  I=
  J=
FOUND sheet_row=8 H=OK 1504206 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=
  I=
  J=
FOUND sheet_row=9 H=OK 1504206 repo=/home/jenkins/agent-workspace action=merge-ff version=
  I=
  J=
FOUND sheet_row=10 H=FAIL:ARGUMENT_INVALID repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=
  I=
  J=
FOUND sheet_row=11 H=OK f6f43c4 repo=/home/jenkins/agent-space-rumi action=merge-ff version=
  I=
  J=
FOUND sheet_row=12 H=OK 41fdc1d repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=
  I=
  J=
FOUND sheet_row=13 H=OK 6066b32 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=
  I=
  J=
FOUND sheet_row=14 H=OK 745fb50 repo=/home/jenkins/agent-workspace action=write-commit version=
  I=
  J=
FOUND sheet_row=15 H=OK repo=/home/jenkins/agent-workspace action=push-branch version=
  I=
  J=
FOUND sheet_row=16 H=OK 6066b32 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=
  I=
  J=
FOUND sheet_row=17 H=OK repo=/home/jenkins/agent-knowledge action=retire-branch version=
  I=
  J=
FOUND sheet_row=18 H=OK repo=/home/jenkins/agent-space-rumi action=retire-branch version=
  I=
  J=
FOUND sheet_row=19 H=OK 6066b32 repo=/home/jenkins/agent-space-rumi action=merge-ff version=
  I=
  J=
FOUND sheet_row=20 H=OK 9cb6e66 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=
  I=
  J=
FOUND sheet_row=21 H=OK repo=/home/jenkins/agent-space-rumi action=push-branch version=
  I=
  J=
FOUND sheet_row=22 H=OK repo=/home/jenkins/agent-space-rumi action=bundle-branch version=
  I=
  J=
FOUND sheet_row=23 H=OK 7219927 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=
  I=
  J=
FOUND sheet_row=24 H=OK repo=/home/jenkins/agent-space-rumi action=retire-branch version=
  I=
  J=
FOUND sheet_row=25 H=OK repo=/home/jenkins/agent-space-rumi action=push-branch version=
  I=
  J=
FOUND sheet_row=26 H=OK 7219927 repo=/home/jenkins/agent-space-rumi action=merge-ff version=
  I=
  J=
FOUND sheet_row=27 H=OK repo=/home/jenkins/agent-framework action=bundle-branch version=
  I=
  J=
FOUND sheet_row=28 H=OK repo=/home/jenkins/agent-framework action=retire-branch version=
  I=
  J=
FOUND sheet_row=29 H=OK 14c4bec repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=
  I=
  J=
FOUND sheet_row=30 H=OK repo=/home/jenkins/agent-space-rumi action=push-branch version=
  I=
  J=
FOUND sheet_row=31 H=OK 14c4bec repo=/home/jenkins/agent-workspace action=merge-ff version=
  I=
  J=
FOUND sheet_row=32 H=OK repo=/home/jenkins/agent-space-rumi action=push-branch version=
  I=
  J=
FOUND sheet_row=33 H=OK repo=/home/jenkins/agent-framework action=push-branch version=
  I=
  J=
FOUND sheet_row=34 H=OK repo=/home/jenkins/agent-knowledge action=push-branch version=
  I=
  J=
FOUND sheet_row=35 H=OK 6f15280 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=
  I=
  J=
FOUND sheet_row=36 H=OK repo=/home/jenkins/agent-knowledge action=retire-branch version=
  I=
  J=
FOUND sheet_row=37 H=OK repo=/home/jenkins/agent-space-rumi action=retire-branch version=
  I=
  J=
FOUND sheet_row=38 H=OK repo=/home/jenkins/agent-space-rumi action=bundle-branch version=
  I=
  J=
FOUND sheet_row=39 H=OK repo=/home/jenkins/agent-space-rumi action=retire-branch version=
  I=
  J=
FOUND sheet_row=40 H=OK repo=/home/jenkins/agent-framework action=bundle-branch version=
  I=
  J=
FOUND sheet_row=41 H=OK repo=/home/jenkins/agent-framework action=retire-branch version=
  I=
  J=
FOUND sheet_row=42 H=OK repo=/home/jenkins/agent-space-rumi action=write version=
  I=
  J=
FOUND sheet_row=43 H=OK repo=/home/jenkins/agent-space-rumi action=write version=
  I=
  J=
FOUND sheet_row=44 H=OK repo=/home/jenkins/agent-space-rumi action=write version=
  I=
  J=
FOUND sheet_row=45 H=OK 61e8687 repo=/home/jenkins/agent-space-rumi action=publish version=
  I=
  J=
FOUND sheet_row=46 H=OK repo=/home/jenkins/agent-workspace action=push-branch version=
  I=
  J=
FOUND sheet_row=47 H=OK cbcc5c2 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=
  I=
  J=
FOUND sheet_row=48 H=FAIL:ARGUMENT_INVALID repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=
  I=
  J=
FOUND sheet_row=49 H=FAIL:BASELINE_REFUSED repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=
  I=
  J=
FOUND sheet_row=50 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:cbcc5c23 rumilu repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=
  I=
  J=
FOUND sheet_row=51 H=OK a75067b repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=
  I=
  J=
FOUND sheet_row=52 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-space-rumi action=publish version=
  I=
  J=
FOUND sheet_row=53 H=FAIL:BASELINE_REFUSED repo=/home/jenkins/agent-space-rumi action=push-files version=
  I=
  J=
FOUND sheet_row=54 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:a75067be rumilu repo=/home/jenkins/agent-space-rumi action=push-files version=
  I=
  J=
FOUND sheet_row=55 H=OK 575c089 repo=/home/jenkins/agent-space-rumi action=push-files version=
  I=
  J=
FOUND sheet_row=56 H=OK 59a4c05 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=
  I=
  J=
FOUND sheet_row=57 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=merge-ff version=
  I=
  J=
FOUND sheet_row=58 H=OK 67d2219 repo=/home/jenkins/agent-workspace action=write-commit version=2.33.0
  I=
  J=branch=master commit=67d2219 after=uploaded 00-SNQ-wiki/inbox/session-20261119-170000-sgb-queue-fail-detail.md to t
FOUND sheet_row=59 H=OK 51df4d6 repo=/home/jenkins/agent-space-rumi action=push-files version=2.33.0
  I=
  J=branch=master base=7219927 commit=51df4d6 after=pushed to origin (master)
FOUND sheet_row=60 H=OK repo=/home/jenkins/agent-space-rumi action=push-branch version=2.33.0
  I=
  J=branch=backup/pre-sync-20261119-023042-clone after=pushed branch backup/pre-sync-20261119-023042-clone to origin (d1f4faa3ebd58793c
FOUND sheet_row=61 H=OK ea9e08e repo=/home/jenkins/agent-framework action=sync-upload-ahead version=
  I=
  J=
FOUND sheet_row=62 H=OK ea9e08e repo=/home/jenkins/agent-framework action=merge-ff version=
  I=
  J=
FOUND sheet_row=63 H=OK 423c6c2 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=
  I=
  J=
FOUND sheet_row=64 H=OK 423c6c2 repo=/home/jenkins/agent-workspace action=merge-ff version=
  I=
  J=
FOUND sheet_row=65 H=OK 59dfad5 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=
  I=
  J=
FOUND sheet_row=66 H=OK 59dfad5 repo=/home/jenkins/agent-workspace action=merge-ff version=
  I=
  J=
FOUND sheet_row=67 H=OK 17953da repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.33.0
  I=
  J=branch=master base=51df4d6 commit=17953da after=pushed to origin (master)
FOUND sheet_row=68 H=OK 17953da repo=/home/jenkins/agent-space-rumi action=realign-main-tree version=2.33.0
  I=
  J=branch=master commit=17953da after=aligned master on the NAS main tree from 51df4d699a8b3dd89f47ea9b75e032a37fb0ffb
FOUND sheet_row=69 H=OK 811683a repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.33.0
  I=
  J=branch=master base=17953da commit=811683a after=pushed to origin (master)
FOUND sheet_row=70 H=OK 811683a repo=/home/jenkins/agent-space-rumi action=realign-main-tree version=2.33.0
  I=
  J=branch=master commit=811683a after=aligned master on the NAS main tree from 17953da8a534e0094b1b8b996d0209ed58042e6
FOUND sheet_row=71 H=NOTE repo=/home/jenkins/agent-space-rumi action=manual-note version=2.33.0
  I=NOTE:local-clone-reset-before-NAS-aligned (manual log, no data lost)
  J=git fetch+reset --hard origin/master on the local clone ran while the NAS main tree still lagged upstream (51df4d6 vs 17953da) -> clone rolled back; restored from backup/local-6a11e55, then realign-main-tree. Rule: realign-main-tree first, then reset the local clone.
FOUND sheet_row=72 H=OK fe120b1 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.33.0
  I=
  J=branch=master base=00b50a0 commit=fe120b1 after=pushed to origin (master)
FOUND sheet_row=73 H=OK 59a792a repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.33.0
  I=
  J=branch=master base=811683a commit=59a792a after=pushed to origin (master)
FOUND sheet_row=74 H=OK 59a792a repo=/home/jenkins/agent-space-rumi action=realign-main-tree version=2.33.0
  I=
  J=branch=master commit=59a792a after=aligned master on the NAS main tree from 811683af08623eb41f0a1dd0f0b751d0dacdb40
FOUND sheet_row=75 H=OK fe120b1 repo=/home/jenkins/agent-workspace action=realign-main-tree version=2.33.0
  I=
  J=branch=master commit=fe120b1 after=aligned master on the NAS main tree from 00b50a08ddad6704c8c2a5a8b3e86187b0dbc64
FOUND sheet_row=76 H=OK c001ddc repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.33.0
  I=
  J=branch=master base=59a792a commit=c001ddc after=pushed to origin (master)
FOUND sheet_row=77 H=OK c001ddc repo=/home/jenkins/agent-space-rumi action=realign-main-tree version=2.33.0
  I=
  J=branch=master commit=c001ddc after=aligned master on the NAS main tree from 59a792ac172d55061eda76784f3a5623c5990cd
FOUND sheet_row=78 H=OK 89feaa4 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.33.0
  I=
  J=branch=master base=c001ddc commit=89feaa4 after=pushed to origin (master)
FOUND sheet_row=79 H=OK 89feaa4 repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.33.0
  I=
  J=branch=master commit=89feaa4 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=80 H=OK c19c077 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.33.0
  I=
  J=branch=master base=19d4a43 commit=c19c077 after=pushed to origin (master)
FOUND sheet_row=81 H=STALE_TAKEOVER:10202-DT-007:9328:bd193801 repo=/home/jenkins/agent-workspace action=realign-main-tree version=2.33.0
  I=
  J=
FOUND sheet_row=82 H=OK c19c077; SHEET_DOWN repo=/home/jenkins/agent-workspace action=realign-main-tree version=2.33.0
  I=synoagentcli exit 1: {"success":false,"error":{"code":"COMMAND_FAILED","message":"[OfficeSpreadsheet] data request failed: GET https://sheetapi.synology.inc/spreadsheets/16hxfbz5j4kWqgimnzrCbcQAGCzTOn
  J=branch=master commit=c19c077 after=aligned master on the NAS main tree from 19d4a438cad76547c646326503770fb8b488db6
FOUND sheet_row=83 H=LOCK_TIMEOUT:10202-DT-007:13996:6374d715 repo=/home/jenkins/agent-workspace action=publish version=2.33.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-007:13996:6374d715; AgeSec=255}
  J=
FOUND sheet_row=84 H=OK a231551 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.33.0
  I=
  J=branch=master base=89feaa4 commit=a231551 after=pushed to origin (master)
FOUND sheet_row=85 H=FAIL:ARGUMENT_INVALID repo=/home/jenkins/agent-workspace action=publish version=2.33.0
  I=-Paths required: name the file(s) this call commits (comma separated, relative to the repo root). Without -Paths nothing is staged or committed.
  J=
FOUND sheet_row=86 H=OK repo=/home/jenkins/agent-framework action=snapshot-backup version=2.33.0
  I=
  J=branch=backup/pre-sync-20261119-050926 after=aligned the NAS tree to HEAD ea9e08e3c49c6ef9128325f56e161b920bfb1f81 (reset --h
FOUND sheet_row=87 H=OK a231551 repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.33.0
  I=
  J=branch=master commit=a231551 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=88 H=OK repo=/home/jenkins/agent-space-rumi action=push-branch version=2.33.0
  I=
  J=branch=backup/pre-sync-20261119-051111-clone after=pushed branch backup/pre-sync-20261119-051111-clone to origin (caedd541a13c0db98
FOUND sheet_row=89 H=OK repo=/home/jenkins/agent-space-rumi action=push-branch version=2.33.0
  I=
  J=branch=backup/local-6a11e55,backup/pre-sync-20261119-peer-5ed5f06 after=pushed branch backup/pre-sync-20261119-peer-5ed5f06 to origin (5ed5f06e10f407e38
FOUND sheet_row=90 H=OK repo=/home/jenkins/agent-workspace action=write version=2.33.0
  I=
  J=after=uploaded 00-SNQ-wiki/inbox/session-20261119-133000-close-check-rumi-merge-item-a
FOUND sheet_row=91 H=OK b738a51 repo=/home/jenkins/agent-workspace action=publish version=2.33.0
  I=
  J=branch=master commit=b738a51 after=pushed to origin (master)
FOUND sheet_row=92 H=OK repo=/home/jenkins/agent-space-rumi action=retire-branch version=2.33.0
  I=
  J=branch=backup/local-6a11e55@6a11e55f3134ffeb1527e4b9c31455b26c24b68e,backup/pre-sync-20261119-peer-5ed5f06@5ed5f06e10f407e38dfeeb861f4367104e73e812 after=deleted branch backup/pre-sync-20261119-peer-5ed5f06 (tip 5ed5f06e10f407e38dfeeb
FOUND sheet_row=93 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-space-rumi action=write version=2.33.0
  I=-LocalFile not found: C:\Users\Synology\.claude\agent-space-rumi${R//\//\}${f//\//\}
  J=
FOUND sheet_row=94 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-space-rumi action=write version=2.33.0
  I=-LocalFile not found: C:\Users\Synology\.claude\agent-space-rumi${R//\//\}${f//\//\}
  J=
FOUND sheet_row=95 H=OK a231551 repo=/home/jenkins/agent-space-rumi action=publish version=2.33.0
  I=
  J=commit=a231551
FOUND sheet_row=96 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:a2315511 rumilu repo=/home/jenkins/agent-space-rumi action=write version=2.33.0
  I=upload-guard: refusing to overwrite 'project/close-check-rumi/memory/PLAN.md'. the file exists upstream and no -BaseCommit was given. Declare the commit you edited from (the sha printed by 'read -Ref'
  J=
FOUND sheet_row=97 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:a2315511 rumilu repo=/home/jenkins/agent-space-rumi action=write version=2.33.0
  I=upload-guard: refusing to overwrite 'project/close-check-rumi/memory/machines/10202-DT-007/_snapshot.txt'. the file exists upstream and no -BaseCommit was given. Declare the commit you edited from (th
  J=
FOUND sheet_row=98 H=OK a231551 repo=/home/jenkins/agent-space-rumi action=publish version=2.33.0
  I=
  J=commit=a231551
FOUND sheet_row=99 H=OK repo=/home/jenkins/agent-space-rumi action=write version=2.33.0
  I=
  J=base=a231551 after=uploaded project/close-check-rumi/memory/PLAN.md to the NAS working tree (not co
FOUND sheet_row=100 H=OK repo=/home/jenkins/agent-space-rumi action=write version=2.33.0
  I=
  J=base=a231551 after=uploaded project/close-check-rumi/memory/machines/10202-DT-007/_snapshot.txt to
FOUND sheet_row=101 H=OK 39d896f repo=/home/jenkins/agent-space-rumi action=publish version=2.33.0
  I=
  J=branch=master commit=39d896f after=pushed to origin (master)
FOUND sheet_row=102 H=OK cd1d7f8 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.33.0
  I=
  J=branch=master base=39d896f commit=cd1d7f8 after=pushed to origin (master)
FOUND sheet_row=103 H=OK repo=/home/jenkins/agent-framework action=retire-branch version=2.33.0
  I=
  J=branch=backup/pre-sync-20261119-050926@7d4c00e68ab8c55a7c03f81dd2f72dca4a1c880b after=deleted branch backup/pre-sync-20261119-050926 (tip 7d4c00e68ab8c55a7c03f81dd2f7
FOUND sheet_row=104 H=OK cd1d7f8 repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.33.0
  I=
  J=branch=master commit=cd1d7f8 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=105 H=OK cd1d7f8 repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.33.0
  I=
  J=branch=master commit=cd1d7f8
FOUND sheet_row=106 H=OK 6dd9c3d repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.33.0
  I=
  J=branch=master base=cd1d7f8 commit=6dd9c3d after=pushed to origin (master)
FOUND sheet_row=107 H=OK baad79e repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.33.0
  I=
  J=branch=master base=6dd9c3d commit=baad79e after=pushed to origin (master)
FOUND sheet_row=108 H=OK baad79e repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.33.0
  I=
  J=branch=master commit=baad79e after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=109 H=OK dd02491 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.33.0
  I=
  J=branch=master base=baad79e commit=dd02491 after=pushed to origin (master)
FOUND sheet_row=110 H=OK dd02491 repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.33.0
  I=
  J=branch=master commit=dd02491 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=111 H=OK 6530ed4 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.33.0
  I=
  J=branch=master base=dd02491 commit=6530ed4 after=pushed to origin (master)
FOUND sheet_row=112 H=OK 6530ed4 repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.33.0
  I=
  J=branch=master commit=6530ed4 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=113 H=OK daee833 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.33.0
  I=
  J=branch=master base=6530ed4 commit=daee833 after=pushed to origin (master)
FOUND sheet_row=114 H=OK daee833 repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.33.0
  I=
  J=branch=master commit=daee833 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=115 H=OK 525e6e5 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.33.0
  I=
  J=branch=master base=daee833 commit=525e6e5 after=pushed to origin (master)
FOUND sheet_row=116 H=OK 525e6e5 repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.33.0
  I=
  J=branch=master commit=525e6e5 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=117 H=OK a772ce6 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.34.0
  I=
  J=branch=master base=525e6e5 commit=a772ce6 after=pushed to origin (master)
FOUND sheet_row=118 H=OK a772ce6 repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.33.0
  I=
  J=branch=master commit=a772ce6 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=119 H=NOTE repo=/home/jenkins/agent-space-rumi action=record-note version=2.34.0
  I=v2.34.0 record-note usage check
  J=project-run acceptance run: real record-note call, no secrets
FOUND sheet_row=120 H=FAIL:ARGUMENT_INVALID repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.34.0
  I=Refusing sync-upload-ahead: entry missing 'local' key: {"project/synology-agent-script-maintain/STATE.md":"C:/Users/Synology/.claude/agent-space-rumi/project/synology-agent-script-maintain/STATE.md","
  J=base=a772ce6
FOUND sheet_row=121 H=OK 73b809e repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.34.0
  I=
  J=branch=master base=a772ce6 commit=73b809e after=pushed to origin (master)
FOUND sheet_row=122 H=OK 73b809e repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.34.0
  I=
  J=branch=master commit=73b809e after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=123 H=OK bd00ef0 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.34.0
  I=
  J=branch=master base=73b809e commit=bd00ef0 after=pushed to origin (master)
FOUND sheet_row=124 H=OK bd00ef0 repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.34.0
  I=
  J=branch=master commit=bd00ef0 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=125 H=FAIL:BASELINE_REFUSED repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.34.0
  I=Refusing to overwrite asset-maintain/token-saving/items/todo-local-chain-split-cut-run-without-claude-stops-20261110/item.md : no baseline recorded for C:/tmp/lcs/item.md.
  J=
FOUND sheet_row=126 H=OK 18be6c8 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.34.0
  I=
  J=branch=master base=b738a51 commit=18be6c8 after=pushed to origin (master)
FOUND sheet_row=127 H=OK 18be6c8; SHEET_DOWN repo=/home/jenkins/agent-workspace action=merge-ff version=
  I=
  J=
FOUND sheet_row=128 H=OK cbee50a repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=
  I=
  J=
FOUND sheet_row=129 H=OK cbee50a repo=/home/jenkins/agent-workspace action=merge-ff version=
  I=
  J=
FOUND sheet_row=130 H=OK 358e93b repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=
  I=
  J=
FOUND sheet_row=131 H=OK 358e93b repo=/home/jenkins/agent-workspace action=merge-ff version=
  I=
  J=
FOUND sheet_row=132 H=OK a60f203 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=
  I=
  J=
FOUND sheet_row=133 H=OK a60f203 repo=/home/jenkins/agent-workspace action=merge-ff version=
  I=
  J=
FOUND sheet_row=134 H=OK ad2423a repo=/home/jenkins/agent-framework action=sync-upload-ahead version=
  I=
  J=
FOUND sheet_row=135 H=OK ad2423a repo=/home/jenkins/agent-framework action=merge-ff version=
  I=
  J=
FOUND sheet_row=136 H=OK ba63b53 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=
  I=
  J=
FOUND sheet_row=137 H=OK ba63b53 repo=/home/jenkins/agent-workspace action=merge-ff version=
  I=
  J=
FOUND sheet_row=138 H=OK 5f73987 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=
  I=
  J=
FOUND sheet_row=139 H=OK 03e8b5a repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=
  I=
  J=
FOUND sheet_row=140 H=OK 03e8b5a repo=/home/jenkins/agent-workspace action=merge-ff version=
  I=
  J=
FOUND sheet_row=141 H=OK aa626d3 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.34.0
  I=
  J=branch=master base=bd00ef0 commit=aa626d3 after=pushed to origin (master)
FOUND sheet_row=142 H=OK 7de3f41 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.34.0
  I=
  J=branch=master base=03e8b5a commit=7de3f41 after=pushed to origin (master)
FOUND sheet_row=143 H=OK 7de3f41 repo=/home/jenkins/agent-workspace action=merge-ff version=2.34.0
  I=
  J=branch=master commit=7de3f41 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=144 H=FAIL:DIRTY_WORKTREE_AFTER_UPLOAD repo=/home/jenkins/agent-workspace action=record-note version=2.34.0
  I=git-sync-upload-ahead ok:false dirty-worktree after upload 5f73987; local alignment skipped
  J=branch=master commit=5f73987 after=Complete-UploadAlignment blocker=MM asset-maintain/agent-workspace-maintain/items/todo-deployed-commands-drift-install-blocked-by-dirty-clone/item.md (other session, uncommitted)
FOUND sheet_row=145 H=FAIL:DIVERGED_DIRTY_NO_UPLOAD repo=/home/jenkins/agent-workspace action=record-note version=2.34.0
  I=git-sync-upload-ahead refused before upload: local diverged from origin and worktree dirty, cannot rebase; nothing uploaded (x2)
  J=branch=master commit=df7f9c18 base=6354290d upstream=5f73987 blocker=same dirty item.md of other session; df7f9c18 still unpublished
FOUND sheet_row=146 H=FAIL:MERGE_BLOCKED_BY_OTHER_SESSION_DIRTY repo=/home/jenkins/agent-workspace action=record-note version=2.34.0
  I=manual git merge origin/master refused: local changes would be overwritten
  J=branch=master commit=df7f9c18 blocker=asset-maintain/agent-workspace-maintain/items/todo-deployed-commands-drift-install-blocked-by-dirty-clone/item.md (other session); not touched
FOUND sheet_row=147 H=FAIL:REBASE_CONFLICT_ABORTED repo=/home/jenkins/agent-space-rumi action=record-note version=2.34.0
  I=git-sync-upload-ahead refused: diverged, rebase onto origin/master conflicted and was aborted; nothing uploaded
  J=branch=master commit=eda95dd conflict=project/synology-agent-script-maintain/STATE.md (pending table header count + new rows)
FOUND sheet_row=148 H=NOTE repo=/home/jenkins/agent-space-rumi action=record-note version=2.34.0
  I=manual git merge origin/master: STATE.md conflict resolved by hand (kept both sides, header 85), then published aa626d3
  J=branch=master commit=aa626d3 conflict=project/synology-agent-script-maintain/STATE.md resolution=keep both row sets
FOUND sheet_row=149 H=OK 8da7821 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.34.0
  I=
  J=branch=master base=aa626d3 commit=8da7821 after=pushed to origin (master)
FOUND sheet_row=150 H=OK 24fd9d3 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.34.0
  I=
  J=branch=master base=8da7821 commit=24fd9d3 after=pushed to origin (master)
FOUND sheet_row=151 H=OK cc37b5e repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.34.0
  I=
  J=branch=master base=24fd9d3 commit=cc37b5e after=pushed to origin (master)
FOUND sheet_row=152 H=OK 95774dc repo=/home/jenkins/agent-workspace action=write-commit version=2.34.0
  I=
  J=branch=master base=7de3f41 commit=95774dc after=uploaded asset-maintain/project-running-maintain/items/todo-project-run-multi-ru
FOUND sheet_row=153 H=OK repo=/home/jenkins/agent-workspace action=move version=2.34.0
  I=
  J=after=moved asset-maintain/project-running-maintain/items/todo-project-run-multi-run-i
FOUND sheet_row=154 H=OK 3e361ec repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.34.0
  I=
  J=branch=master base=ad2423a commit=3e361ec after=pushed to origin (master)
FOUND sheet_row=155 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:95774dcd c repo=/home/jenkins/agent-workspace action=write version=2.34.0
  I=upload-guard: refusing to overwrite 'asset-maintain/project-running-maintain/STATE.md'. the file exists upstream and no -BaseCommit was given. Declare the commit you edited from (the sha printed by 'r
  J=
FOUND sheet_row=156 H=OK 7aa4083 repo=/home/jenkins/agent-workspace action=publish version=2.34.0
  I=
  J=branch=master commit=7aa4083 after=pushed to origin (master)
FOUND sheet_row=157 H=OK 3e361ec repo=/home/jenkins/agent-framework action=merge-ff version=2.34.0
  I=
  J=branch=master commit=3e361ec after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=158 H=OK 016ce78 repo=/home/jenkins/agent-workspace action=write-commit version=2.34.0
  I=
  J=branch=master base=7aa4083 commit=016ce78 after=uploaded asset-maintain/project-running-maintain/STATE.md to the NAS working tre
FOUND sheet_row=159 H=OK 4330193 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.34.0
  I=
  J=branch=master base=cc37b5e commit=4330193 after=pushed to origin (master)
FOUND sheet_row=160 H=OK 054e22e repo=/home/jenkins/agent-workspace action=write-commit version=2.34.0
  I=
  J=branch=master base=016ce78 commit=054e22e after=uploaded asset-maintain/project-running-maintain/items/todo-project-run-multi-ru
FOUND sheet_row=161 H=OK 9149d7a repo=/home/jenkins/agent-workspace action=write-commit version=2.34.0
  I=
  J=branch=master base=054e22e commit=9149d7a after=uploaded asset-maintain/project-running-maintain/items/todo-project-run-multi-ru
FOUND sheet_row=162 H=OK 0002ba2 repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.34.0
  I=
  J=branch=master base=3e361ec commit=0002ba2 after=pushed to origin (master)
FOUND sheet_row=163 H=OK 0002ba2 repo=/home/jenkins/agent-framework action=merge-ff version=2.34.0
  I=
  J=branch=master commit=0002ba2 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=164 H=OK 151180c repo=/home/jenkins/agent-workspace action=write-commit version=2.34.0
  I=
  J=branch=master base=3e34f4e commit=151180c after=uploaded asset-maintain/project-running-maintain/items/todo-project-run-multi-ru
FOUND sheet_row=165 H=OK e6c3b78 repo=/home/jenkins/agent-workspace action=write-commit version=2.34.0
  I=
  J=branch=master base=151180c commit=e6c3b78 after=uploaded asset-maintain/project-running-maintain/items/todo-project-run-multi-ru
FOUND sheet_row=166 H=OK 3e6d2e2 repo=/home/jenkins/agent-workspace action=write-commit version=2.34.0
  I=
  J=branch=master base=e6c3b78 commit=3e6d2e2 after=uploaded asset-maintain/project-running-maintain/items/todo-project-run-multi-ru
FOUND sheet_row=167 H=OK b33998f repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.34.0
  I=
  J=branch=master base=0002ba2 commit=b33998f after=pushed to origin (master)
FOUND sheet_row=168 H=OK 08ff51f repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.34.0
  I=
  J=branch=master base=3e6d2e2 commit=08ff51f after=pushed to origin (master)
FOUND sheet_row=169 H=OK 08ff51f repo=/home/jenkins/agent-workspace action=merge-ff version=2.34.0
  I=
  J=branch=master commit=08ff51f after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=170 H=OK bf3a8a9 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.34.0
  I=
  J=branch=master base=08ff51f commit=bf3a8a9 after=pushed to origin (master)
FOUND sheet_row=171 H=OK bf3a8a9 repo=/home/jenkins/agent-workspace action=merge-ff version=2.34.0
  I=
  J=branch=master commit=bf3a8a9 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=172 H=FAIL:UPSTREAM_TIP_UNVERIFIABLE repo=/tmp/gsua-e2e-1795145767/work action=record-note version=2.35.0
  I=git-sync-upload-ahead fixture-repo (master) precheck failed
  J=git-sync-upload-ahead: 上游無法驗證 -- the real upstream tip of master could not be read from the NAS leg; nothing was uploaded.
FOUND sheet_row=173 H=FAIL:UPSTREAM_TIP_UNVERIFIABLE repo=/tmp/gsua-e2e-mod-1795145778/work action=record-note version=2.35.0
  I=git-sync-upload-ahead fixture-repo (master) precheck failed
  J=git-sync-upload-ahead: 上游無法驗證 -- the real upstream tip of master could not be read from the NAS leg; nothing was uploaded.
FOUND sheet_row=174 H=FAIL:UPSTREAM_TIP_UNVERIFIABLE repo=/tmp/gsua-e2e-lag-1795145786/work action=record-note version=2.35.0
  I=git-sync-upload-ahead fixture-repo (master) precheck failed
  J=git-sync-upload-ahead: 上游無法驗證 -- the real upstream tip of master could not be read from the NAS leg; nothing was uploaded.
FOUND sheet_row=175 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:unknown repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.34.0
  I=upload-guard: refusing to overwrite 'skills/framework-lifecycle/tests/self/execute-item-process-compliance-bundle.ps1': upstream could not be checked (fail-closed). fetched 'origin' 'master' but FETCH
  J=base=b33998f
FOUND sheet_row=176 H=FAIL:UPSTREAM_TIP_UNVERIFIABLE repo=/tmp/gsua-e2e-1795147487/work action=record-note version=2.35.0
  I=git-sync-upload-ahead fixture-repo (master) precheck failed
  J=git-sync-upload-ahead: 上游無法驗證 -- the real upstream tip of master could not be read from the NAS leg; nothing was uploaded.
FOUND sheet_row=177 H=FAIL:UPSTREAM_TIP_UNVERIFIABLE repo=/tmp/gsua-e2e-mod-1795147498/work action=record-note version=2.35.0
  I=git-sync-upload-ahead fixture-repo (master) precheck failed
  J=git-sync-upload-ahead: 上游無法驗證 -- the real upstream tip of master could not be read from the NAS leg; nothing was uploaded.
FOUND sheet_row=178 H=FAIL:UPSTREAM_TIP_UNVERIFIABLE repo=/tmp/gsua-e2e-lag-1795147505/work action=record-note version=2.35.0
  I=git-sync-upload-ahead fixture-repo (master) precheck failed
  J=git-sync-upload-ahead: 上游無法驗證 -- the real upstream tip of master could not be read from the NAS leg; nothing was uploaded.
FOUND sheet_row=179 H=FAIL:ARGUMENT_INVALID repo=/home/jenkins/agent-workspace action=write-commit version=2.34.0
  I=-RemotePath required. Example: -RemotePath TODO.md
  J=
FOUND sheet_row=180 H=OK 61b3cba repo=/home/jenkins/agent-workspace action=push-files version=2.34.0
  I=
  J=branch=master base=bf3a8a9 commit=61b3cba after=pushed to origin (master)
FOUND sheet_row=181 H=OK 0d628e7 repo=/home/jenkins/agent-workspace action=push-files version=2.34.0
  I=
  J=branch=master base=61b3cba commit=0d628e7 after=pushed to origin (master)
FOUND sheet_row=182 H=OK 59c015c repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.34.0
  I=
  J=branch=master base=0d628e7 commit=59c015c after=pushed to origin (master)
FOUND sheet_row=183 H=OK 59c015c repo=/home/jenkins/agent-workspace action=merge-ff version=2.34.0
  I=
  J=branch=master commit=59c015c after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=184 H=OK 0cb2c41 repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.34.0
  I=
  J=branch=master base=b33998f commit=0cb2c41 after=pushed to origin (master)
FOUND sheet_row=185 H=OK 0cb2c41 repo=/home/jenkins/agent-framework action=merge-ff version=2.34.0
  I=
  J=branch=master commit=0cb2c41 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=186 H=OK fbd2afb repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.34.0
  I=
  J=branch=master base=59c015c commit=fbd2afb after=pushed to origin (master)
FOUND sheet_row=187 H=OK fbd2afb repo=/home/jenkins/agent-workspace action=merge-ff version=2.34.0
  I=
  J=branch=master commit=fbd2afb after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=188 H=OK 6d8a97c repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.34.0
  I=
  J=branch=master base=fbd2afb commit=6d8a97c after=pushed to origin (master)
FOUND sheet_row=189 H=OK 6d8a97c repo=/home/jenkins/agent-workspace action=merge-ff version=2.34.0
  I=
  J=branch=master commit=6d8a97c after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=190 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:6d8a97c9 c repo=/home/jenkins/agent-workspace action=write-commit version=2.35.0
  I=upload-guard: refusing to overwrite 'asset-maintain/token-saving/items/todo-local-chain-split-cut-run-without-claude-stops-20261110/item.md'. the file exists upstream and no -BaseCommit was given. Dec
  J=
FOUND sheet_row=191 H=OK 240903d repo=/home/jenkins/agent-workspace action=write-commit version=2.35.0
  I=
  J=branch=master base=6d8a97c commit=240903d after=uploaded asset-maintain/token-saving/items/todo-local-chain-split-cut-run-withou
FOUND sheet_row=192 H=OK b53fc7e repo=/home/jenkins/agent-workspace action=write-commit version=2.35.0
  I=
  J=branch=master base=240903d commit=b53fc7e after=uploaded asset-maintain/token-saving/items/todo-local-chain-split-cut-run-withou
FOUND sheet_row=193 H=OK 61f733f repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=cc37b5e commit=61f733f after=pushed to origin (master)
FOUND sheet_row=194 H=OK 61f733f repo=/home/jenkins/agent-space-rumi action=sync-local-clone version=2.35.0
  I=
  J=branch=master commit=61f733f after=reset the local clone from 16c8988c798766d6b7e8f4503616b523c7d04263 to 61f733fd1
FOUND sheet_row=195 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.34.0
  I=-LocalFile not found: C:\tmp\srt-items$f
  J=
FOUND sheet_row=196 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=-LocalFile not found: C:\tmp\srt-items$f
  J=
FOUND sheet_row=197 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=-LocalFile not found: C:\tmp\srt-items$f
  J=
FOUND sheet_row=198 H=OK repo=/home/jenkins/agent-workspace action=stash-drop version=2.35.0
  I=
  J=after=dropped stash f33bcd25ef858936b4508ad2b2d86c74bb43ec9e (On master: autostash)
FOUND sheet_row=199 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=after=uploaded synocam/synocam-release-test/runtime/items/2026-1120-todo-test0007-upda
FOUND sheet_row=200 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=after=uploaded synocam/synocam-release-test/runtime/items/2026-1120-todo-result-check-
FOUND sheet_row=201 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:b53fc7e0 c repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=upload-guard: refusing to overwrite 'synocam/synocam-release-test/runtime/RESUME.md'. the file exists upstream and no -BaseCommit was given. Declare the commit you edited from (the sha printed by 'rea
  J=
FOUND sheet_row=202 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=b53fc7e after=uploaded synocam/synocam-release-test/runtime/RESUME.md to the NAS working tree
FOUND sheet_row=203 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=b53fc7e after=uploaded synocam/synocam-release-test/runtime/RESUME.md to the NAS working tree
FOUND sheet_row=204 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=b53fc7e after=uploaded synocam/synocam-release-test/runtime/items/2026-1120-todo-test0007-upda
FOUND sheet_row=205 H=OK b3b47e8 repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=b3b47e8 after=pushed to origin (master)
FOUND sheet_row=206 H=OK a6849d4 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=61f733f commit=a6849d4 after=pushed to origin (master)
FOUND sheet_row=207 H=OK a6849d4 repo=/home/jenkins/agent-space-rumi action=sync-local-clone version=2.35.0
  I=
  J=branch=master commit=a6849d4 after=reset the local clone from 245372471c883c87186abc32288952bad5a736d0 to a6849d4bf
FOUND sheet_row=208 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:b3b47e87 c repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=upload-guard: refusing to overwrite 'asset-maintain/agent-workspace-maintain/STATE.md'. -BaseCommit a7ca2b7d02f08ec138fbcfe9267c2606d60b3e03 is not a commit known upstream (publish it or pick the comm
  J=base=a7ca2b7
FOUND sheet_row=209 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=b3b47e8 after=uploaded synocam/synocam-release-test/runtime/RESUME.md to the NAS working tree
FOUND sheet_row=210 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=b3b47e8 after=uploaded synocam/synocam-release-test/runtime/items/2026-1120-todo-test0007-upda
FOUND sheet_row=211 H=OK 01b4638 repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=01b4638 after=pushed to origin (master)
FOUND sheet_row=212 H=FAIL:NOISE_REFUSED repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=publish refused: working tree has changes outside -Paths scope.
  J=base=01b4638 after=uploaded //home/jenkins/agent-workspace/asset-maintain/agent-workspace-maintain/
FOUND sheet_row=213 H=OK 3bbe203 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=01b4638 commit=3bbe203 after=pushed to origin (master)
FOUND sheet_row=214 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=01b4638 after=uploaded synocam/synocam-release-test/runtime/RESUME.md to the NAS working tree
FOUND sheet_row=215 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=01b4638 after=uploaded synocam/synocam-release-test/runtime/items/2026-1120-todo-test0007-upda
FOUND sheet_row=216 H=OK 1134f0d repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=1134f0d after=pushed to origin (master)
FOUND sheet_row=217 H=OK b053a04 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=a6849d4 commit=b053a04 after=pushed to origin (master)
FOUND sheet_row=218 H=OK 30f706f repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=1134f0d commit=30f706f after=pushed to origin (master)
FOUND sheet_row=219 H=OK 5597d9b repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=30f706f commit=5597d9b after=pushed to origin (master)
FOUND sheet_row=220 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=1134f0d after=uploaded synocam/synocam-release-test/runtime/RESUME.md to the NAS working tree
FOUND sheet_row=221 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=1134f0d after=uploaded synocam/synocam-release-test/runtime/items/2026-1120-todo-test0007-upda
FOUND sheet_row=222 H=OK 0c13695 repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=0c13695 after=pushed to origin (master)
FOUND sheet_row=223 H=OK b053a04 repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.35.0
  I=
  J=branch=master commit=b053a04 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=224 H=FAIL:DIVERGED_DIRTY_WORKTREE repo=/home/jenkins/agent-space-rumi action=record-note version=2.35.0
  I=git-sync-upload-ahead agent-space-rumi (master) precheck failed
  J=git-sync-upload-ahead: agent-space-rumi (master) has diverged -- origin/master is not an ancestor of HEAD, and the local working tree is dirty ( M skill/synology-agent-script/README.md, M skill/synology-agent-script/SKILL.md, M skill/synology-agent-script/script/synology-agent-script.ps1, M skill/synology-agent-script/tests/fixtures/stub-backend-chain.ps1, M skill/synology-agent-script/tests/git-sync-upload-ahead.tests.ps1, M skill/synology-agent-script/tests/self/upload-ahead-binary-safe.ps1, M skill/synology-agent-script/tests/self/upload-base-real-tip.ps1, ?? skill/synology-agent-script/tests/self/wrapper-failure-record-docs.ps1), so the local commits cannot be rebased onto origin/master. Nothing was uploaded. Clean the working tree, or merge origin/master into the local branch first (git merge), then retry.
FOUND sheet_row=225 H=OK 1caf5c6 repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=0cb2c41 commit=1caf5c6 after=pushed to origin (master)
FOUND sheet_row=226 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=0c13695 after=uploaded synocam/synocam-release-test/runtime/RESUME.md to the NAS working tree
FOUND sheet_row=227 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=0c13695 after=uploaded synocam/synocam-release-test/runtime/items/2026-1120-todo-test0007-upda
FOUND sheet_row=228 H=OK 147f96b repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=147f96b after=pushed to origin (master)
FOUND sheet_row=229 H=OK 7c905b8 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=b053a04 commit=7c905b8 after=pushed to origin (master)
FOUND sheet_row=230 H=FAIL:DIRTY_WORKTREE repo=/home/jenkins/agent-space-rumi action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-space-rumi (master) local alignment failed
  J=git-sync-upload-ahead: upload to NAS succeeded, but local working tree is dirty -- stopping before local alignment, no checkout -B performed. Dirty files: M skill/synology-agent-script/README.md, M skill/synology-agent-script/SKILL.md, M skill/synology-agent-script/script/synology-agent-script.ps1, M skill/synology-agent-script/tests/fixtures/stub-backend-chain.ps1, M skill/synology-agent-script/tests/git-sync-upload-ahead.tests.ps1, M skill/synology-agent-script/tests/self/upload-ahead-binary-safe.ps1, M skill/synology-agent-script/tests/self/upload-base-real-tip.ps1, ?? skill/synology-agent-script/tests/self/wrapper-failure-record-docs.ps1
FOUND sheet_row=231 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=147f96b after=uploaded synocam/synocam-release-test/runtime/RESUME.md to the NAS working tree
FOUND sheet_row=232 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=147f96b after=uploaded synocam/synocam-release-test/runtime/items/2026-1120-todo-test0007-upda
FOUND sheet_row=233 H=OK 88df9d7 repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=88df9d7 after=pushed to origin (master)
FOUND sheet_row=234 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=88df9d7 after=uploaded synocam/synocam-release-test/runtime/RESUME.md to the NAS working tree
FOUND sheet_row=235 H=OK 14a89d6 repo=/tmp/gsua-e2e-1795273666/work action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=11eb764 commit=14a89d6 after=pushed to origin (master)
FOUND sheet_row=236 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=88df9d7 after=uploaded synocam/synocam-release-test/runtime/items/2026-1120-todo-test0007-upda
FOUND sheet_row=237 H=OK 1c79343 repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=1c79343 after=pushed to origin (master)
FOUND sheet_row=238 H=OK e395dff repo=/tmp/gsua-e2e-mod-1795273692/work action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=c334086 commit=e395dff after=pushed to origin (master)
FOUND sheet_row=239 H=OK 13ebd23 repo=/tmp/gsua-e2e-lag-1795273718/work action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=7792a58 commit=13ebd23 after=pushed to origin (master)
FOUND sheet_row=240 H=OK 13ebd23 repo=/tmp/gsua-e2e-lag-1795273718/work action=merge-ff version=2.36.0
  I=
  J=branch=master commit=13ebd23 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=241 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=1c79343 after=uploaded synocam/synocam-release-test/runtime/RESUME.md to the NAS working tree
FOUND sheet_row=242 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=1c79343 after=uploaded synocam/synocam-release-test/runtime/items/2026-1120-todo-test0007-upda
FOUND sheet_row=243 H=OK 0b9f2fb repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=0b9f2fb after=pushed to origin (master)
FOUND sheet_row=244 H=OK 0b48e31 repo=/tmp/gsua-e2e-1795274229/work action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=404c601 commit=0b48e31 after=pushed to origin (master)
FOUND sheet_row=245 H=OK 7ff2076 repo=/tmp/gsua-e2e-mod-1795274266/work action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=baa4a02 commit=7ff2076 after=pushed to origin (master)
FOUND sheet_row=246 H=OK 681655a repo=/tmp/gsua-e2e-lag-1795274315/work action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=3076521 commit=681655a after=pushed to origin (master)
FOUND sheet_row=247 H=OK 681655a repo=/tmp/gsua-e2e-lag-1795274315/work action=merge-ff version=2.36.0
  I=
  J=branch=master commit=681655a after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=248 H=OK ea5248b repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=7c905b8 commit=ea5248b after=pushed to origin (master)
FOUND sheet_row=249 H=FAIL:GSWF_VERIFY repo=/home/jenkins/agent-space-rumi action=record-note version=2.36.0
  I=gswf criterion 14 real-machine check: wrapper failure records as FAIL row
  J=item todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120; verification row, not a real failure
FOUND sheet_row=250 H=OK fccecdc repo=/tmp/gsua-e2e-1795278508/work action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=cfb4c16 commit=fccecdc after=pushed to origin (master)
FOUND sheet_row=251 H=OK b3c080a repo=/tmp/gsua-e2e-mod-1795278534/work action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=b78083a commit=b3c080a after=pushed to origin (master)
FOUND sheet_row=252 H=OK d7e8698 repo=/tmp/gsua-e2e-lag-1795278556/work action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=f205449 commit=d7e8698 after=pushed to origin (master)
FOUND sheet_row=253 H=OK d7e8698 repo=/tmp/gsua-e2e-lag-1795278556/work action=merge-ff version=2.36.0
  I=
  J=branch=master commit=d7e8698 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=254 H=OK 2f2137c repo=/tmp/gsua-e2e-1795279025/work action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=f76ea21 commit=2f2137c after=pushed to origin (master)
FOUND sheet_row=255 H=OK 67c6ff3 repo=/tmp/gsua-e2e-mod-1795279050/work action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=b362500 commit=67c6ff3 after=pushed to origin (master)
FOUND sheet_row=256 H=OK 37d0172 repo=/tmp/gsua-e2e-lag-1795279072/work action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=899a92e commit=37d0172 after=pushed to origin (master)
FOUND sheet_row=257 H=OK 37d0172 repo=/tmp/gsua-e2e-lag-1795279072/work action=merge-ff version=2.36.0
  I=
  J=branch=master commit=37d0172 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=258 H=OK aba905f repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=
  J=branch=master base=0b9f2fb commit=aba905f after=uploaded asset-maintain/token-saving/items/todo-local-chain-split-cut-run-withou
FOUND sheet_row=259 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:aba905fc c repo=/home/jenkins/agent-workspace action=push-files version=2.36.0
  I=upload-guard: refusing to overwrite 'asset-maintain/token-saving/items/todo-local-chain-split-cut-run-without-claude-stops-20261110/item.md'. the file exists upstream and no -BaseCommit was given. Dec
  J=
FOUND sheet_row=260 H=OK 9595294 repo=/home/jenkins/agent-workspace action=push-files version=2.36.0
  I=
  J=branch=master base=aba905f commit=9595294 after=pushed to origin (master)
FOUND sheet_row=261 H=OK eabb60f repo=/home/jenkins/agent-workspace action=push-files version=2.36.0
  I=
  J=branch=master base=9595294 commit=eabb60f after=pushed to origin (master)
FOUND sheet_row=262 H=OK d199621 repo=/home/jenkins/agent-workspace action=push-files version=2.36.0
  I=
  J=branch=master base=eabb60f commit=d199621 after=pushed to origin (master)
FOUND sheet_row=263 H=FAIL:ARGUMENT_INVALID; SHEET_DOWN repo=/home/jenkins/agent-workspace action=push-files version=2.36.0
  I=Refusing push-files: C:\tmp\ctr\fm.json is not valid JSON (fail-closed).
  J=base=d199621
FOUND sheet_row=264 H=FAIL:NOISE_REFUSED; SHEET_DOWN repo=/home/jenkins/agent-workspace action=push-files version=2.36.0
  I=publish refused: working tree has changes outside -Paths scope.
  J=base=d199621 after=uploaded asset-maintain/token-saving/items/todo-authority-assets-tests-self-envi
FOUND sheet_row=265 H=OK c5d1b0d; SHEET_DOWN repo=/home/jenkins/agent-workspace action=push-files version=2.36.0
  I=synoagentcli exit 1: {"success":false,"error":{"code":"COMMAND_FAILED","message":"[OfficeSpreadsheet] data request failed: GET https://sheetapi.synology.inc/spreadsheets/16hxfbz5j4kWqgimnzrCbcQAGCzTOn
  J=branch=master base=d199621 commit=c5d1b0d after=pushed to origin (master)
FOUND sheet_row=266 H=OK f19d9d5; SHEET_DOWN repo=/home/jenkins/agent-workspace action=push-files version=2.36.0
  I=synoagentcli exit 1: {"success":false,"error":{"code":"COMMAND_FAILED","message":"[OfficeSpreadsheet] data request failed: GET https://sheetapi.synology.inc/spreadsheets/16hxfbz5j4kWqgimnzrCbcQAGCzTOn
  J=branch=master base=c5d1b0d commit=f19d9d5 after=pushed to origin (master)
FOUND sheet_row=267 H=OK 6d80825; SHEET_DOWN repo=/home/jenkins/agent-workspace action=push-files version=2.36.0
  I=synoagentcli exit 1: {"success":false,"error":{"code":"COMMAND_FAILED","message":"[OfficeSpreadsheet] data request failed: GET https://sheetapi.synology.inc/spreadsheets/16hxfbz5j4kWqgimnzrCbcQAGCzTOn
  J=branch=master base=f19d9d5 commit=6d80825 after=pushed to origin (master)
FOUND sheet_row=268 H=OK; SHEET_DOWN repo=/home/jenkins/agent-workspace action=move version=2.36.0
  I=synoagentcli exit 1: {"success":false,"error":{"code":"COMMAND_FAILED","message":"[OfficeSpreadsheet] data request failed: GET https://sheetapi.synology.inc/spreadsheets/16hxfbz5j4kWqgimnzrCbcQAGCzTOn
  J=after=moved asset-maintain/token-saving/items/todo-authority-assets-tests-self-environ
FOUND sheet_row=269 H=FAIL:UPLOAD_BASE_STALE; SHEET_DOWN; PUSHED_UNDER:6d808251 c repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=upload-guard: refusing to overwrite 'asset-maintain/token-saving/STATE.md'. the file exists upstream and no -BaseCommit was given. Declare the commit you edited from (the sha printed by 'read -Ref', o
  J=
FOUND sheet_row=270 H=FAIL:NOISE_REFUSED; SHEET_DOWN repo=/home/jenkins/agent-workspace action=publish version=2.36.0
  I=publish refused: working tree has changes outside -Paths scope.
  J=
FOUND sheet_row=271 H=OK; SHEET_DOWN repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=synoagentcli exit 1: {"success":false,"error":{"code":"COMMAND_FAILED","message":"[OfficeSpreadsheet] data request failed: GET https://sheetapi.synology.inc/spreadsheets/16hxfbz5j4kWqgimnzrCbcQAGCzTOn
  J=base=6d80825 after=uploaded asset-maintain/token-saving/STATE.md to the NAS working tree (not commi
FOUND sheet_row=272 H=OK e9dff7f; SHEET_DOWN repo=/home/jenkins/agent-workspace action=publish version=2.36.0
  I=synoagentcli exit 1: {"success":false,"error":{"code":"COMMAND_FAILED","message":"[OfficeSpreadsheet] data request failed: GET https://sheetapi.synology.inc/spreadsheets/16hxfbz5j4kWqgimnzrCbcQAGCzTOn
  J=branch=master commit=e9dff7f after=pushed to origin (master)
FOUND sheet_row=273 H=OK 1efb709; SHEET_DOWN repo=/home/jenkins/agent-workspace action=push-files version=2.36.0
  I=synoagentcli exit 1: {"success":false,"error":{"code":"COMMAND_FAILED","message":"[OfficeSpreadsheet] data request failed: GET https://sheetapi.synology.inc/spreadsheets/16hxfbz5j4kWqgimnzrCbcQAGCzTOn
  J=branch=master base=e9dff7f commit=1efb709 after=pushed to origin (master)
FOUND sheet_row=274 H=OK 1c0666a; SHEET_DOWN repo=/home/jenkins/agent-workspace action=push-files version=2.36.0
  I=synoagentcli exit 1: {"success":false,"error":{"code":"COMMAND_FAILED","message":"[OfficeSpreadsheet] data request failed: GET https://sheetapi.synology.inc/spreadsheets/16hxfbz5j4kWqgimnzrCbcQAGCzTOn
  J=branch=master base=1efb709 commit=1c0666a after=pushed to origin (master)
FOUND sheet_row=275 H=FAIL:UPSTREAM_TIP_UNVERIFIABLE repo=/home/jenkins/agent-framework action=record-note version=2.36.0
  I=git-sync-upload-ahead: 上游無法驗證 -- the real upstream tip of master could not be read from the NAS leg; nothing was uploaded.
  J=code=UPSTREAM_TIP_UNVERIFIABLE; branch=master; head=bc1dfd0c5a9f953cf218ed8206e3a3247acb8d11; commit=1caf5c6c0bc19621bd4681b32a8f5293b0ff2fd6; files=; git-sync-upload-ahead: 上游無法驗證 -- the real upstream tip of master could not be read from the NAS leg; nothing was uploaded.
FOUND sheet_row=276 H=OK a1e2c71 repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=1caf5c6 commit=a1e2c71 after=pushed to origin (master)
FOUND sheet_row=277 H=OK a1e2c71 repo=/home/jenkins/agent-framework action=merge-ff version=2.36.0
  I=
  J=branch=master commit=a1e2c71 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=278 H=OK 1f6ef21 repo=/home/jenkins/agent-workspace action=push-files version=2.36.0
  I=
  J=branch=master base=1c0666a commit=1f6ef21 after=pushed to origin (master)
FOUND sheet_row=279 H=OK c1fbd7b repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=a1e2c71 commit=c1fbd7b after=pushed to origin (master)
FOUND sheet_row=280 H=OK c1fbd7b repo=/home/jenkins/agent-framework action=merge-ff version=2.36.0
  I=
  J=branch=master commit=c1fbd7b after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=281 H=OK cac73bb repo=/home/jenkins/agent-workspace action=push-files version=2.36.0
  I=
  J=branch=master base=1f6ef21 commit=cac73bb after=pushed to origin (master)
FOUND sheet_row=282 H=OK c84f667 repo=/home/jenkins/agent-workspace action=push-files version=2.36.0
  I=
  J=branch=master base=cac73bb commit=c84f667 after=pushed to origin (master)
FOUND sheet_row=283 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=push-files version=2.36.0
  I=-FileMapFile not found: C:\tmp\ctr\fm4.json
  J=base=c84f667
FOUND sheet_row=284 H=OK add9042 repo=/home/jenkins/agent-workspace action=push-files version=2.36.0
  I=
  J=branch=master base=c84f667 commit=add9042 after=pushed to origin (master)
FOUND sheet_row=285 H=FAIL:NOISE_REFUSED repo=/home/jenkins/agent-workspace action=remove-commit version=2.36.0
  I=publish refused: working tree has changes outside -Paths scope.
  J=after=removed asset-maintain/token-saving/items/todo-authority-assets-tests-self-envir
FOUND sheet_row=286 H=OK 054c4fe repo=/home/jenkins/agent-workspace action=remove-commit version=2.36.0
  I=
  J=branch=master commit=054c4fe after=pushed to origin (master)
FOUND sheet_row=287 H=OK 9c372b2 repo=/home/jenkins/agent-workspace action=push-files version=2.36.0
  I=
  J=branch=master base=054c4fe commit=9c372b2 after=pushed to origin (master)
FOUND sheet_row=288 H=OK 9c372b2 repo=/home/jenkins/agent-workspace action=push-files version=2.36.0
  I=
  J=base=9c372b2 commit=9c372b2 after=uploaded /home/jenkins/agent-workspace/asset-maintain/token-saving/items/todo-ch
FOUND sheet_row=289 H=FAIL:NOISE_REFUSED repo=/home/jenkins/agent-workspace action=push-files version=2.36.0
  I=publish refused: working tree has changes outside -Paths scope.
  J=base=9c372b2 after=uploaded /home/jenkins/agent-workspace/asset-maintain/token-saving/items/todo-ch
FOUND sheet_row=290 H=FAIL:NOISE_REFUSED repo=/home/jenkins/agent-workspace action=push-files version=2.36.0
  I=publish refused: working tree has changes outside -Paths scope.
  J=base=9c372b2 after=uploaded /home/jenkins/agent-workspace/asset-maintain/token-saving/items/todo-ch
FOUND sheet_row=291 H=OK 5d04127 repo=/home/jenkins/agent-workspace action=push-files version=2.36.0
  I=
  J=branch=master base=9c372b2 commit=5d04127 after=pushed to origin (master)
FOUND sheet_row=292 H=OK f654fe9 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=5d04127 commit=f654fe9 after=pushed to origin (master)
FOUND sheet_row=293 H=OK 6be3e9a repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=f654fe9 commit=6be3e9a after=pushed to origin (master)
FOUND sheet_row=294 H=OK f4292a1 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=6be3e9a commit=f4292a1 after=pushed to origin (master)
FOUND sheet_row=295 H=FAIL:SSH_FAILED repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=SSH step failed (exit 2): sync-upload-ahead git rm
  J=base=f4292a1 after=uploaded asset-maintain/token-saving/STATE.md
FOUND sheet_row=296 H=OK d267561 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=f4292a1 commit=d267561 after=pushed to origin (master)
FOUND sheet_row=297 H=OK 025bd7f repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=d267561 commit=025bd7f after=pushed to origin (master)
FOUND sheet_row=298 H=OK 6b459b0 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=025bd7f commit=6b459b0 after=pushed to origin (master)
FOUND sheet_row=299 H=OK c2fb291 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=6b459b0 commit=c2fb291 after=pushed to origin (master)
FOUND sheet_row=300 H=OK aa0f468 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=c2fb291 commit=aa0f468 after=pushed to origin (master)
FOUND sheet_row=301 H=OK 101c759 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=025bd7f commit=101c759 after=pushed to origin (master)
FOUND sheet_row=302 H=OK 6a7b6a6 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=aa0f468 commit=6a7b6a6 after=pushed to origin (master)
FOUND sheet_row=303 H=OK ad04b6f repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=6a7b6a6 commit=ad04b6f after=pushed to origin (master)
FOUND sheet_row=304 H=OK 0f696b7 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=ad04b6f commit=0f696b7 after=pushed to origin (master)
FOUND sheet_row=305 H=OK dfbc599 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=0f696b7 commit=dfbc599 after=pushed to origin (master)
FOUND sheet_row=306 H=OK 52db353 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=dfbc599 commit=52db353 after=pushed to origin (master)
FOUND sheet_row=307 H=OK 909b44a repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=c1fbd7b commit=909b44a after=pushed to origin (master)
FOUND sheet_row=308 H=OK 0d54c34 repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=909b44a commit=0d54c34 after=pushed to origin (master)
FOUND sheet_row=309 H=FAIL:ARGUMENT_INVALID repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=Refusing sync-upload-ahead: entry missing 'local' key: {"asset-maintain/project-running-maintain/STATE.md":"C:/Users/User/gm-tmp/pm/STATE.md","asset-maintain/project-running-maintain/archive/done-proj
  J=
FOUND sheet_row=310 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:52db3534 c repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=upload-guard: refusing to overwrite 'asset-maintain/project-running-maintain/STATE.md'. the file exists upstream and no -BaseCommit was given. Declare the commit you edited from (the sha printed by 'r
  J=
FOUND sheet_row=311 H=OK b898f1d repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=52db353 commit=b898f1d after=pushed to origin (master)
FOUND sheet_row=312 H=OK 6748a4e repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=b898f1d commit=6748a4e after=pushed to origin (master)
FOUND sheet_row=313 H=OK 0d54c34 repo=/home/jenkins/agent-framework action=merge-ff version=2.36.0
  I=
  J=branch=master commit=0d54c34 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=314 H=OK b85660e repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master commit=b85660e after=pushed to origin (master)
FOUND sheet_row=315 H=OK 0502a81 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=ea5248b commit=0502a81 after=pushed to origin (master)
FOUND sheet_row=316 H=OK repo=/home/jenkins/agent-workspace action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261123-064230-clone after=pushed branch backup/pre-sync-20261123-064230-clone to origin (bf88afd3d04abf734
FOUND sheet_row=317 H=OK repo=/home/jenkins/agent-framework action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261123-144330-clone after=pushed branch backup/pre-sync-20261123-144330-clone to origin (df9c76674ac41f4c0
FOUND sheet_row=318 H=OK repo=/home/jenkins/agent-workspace action=snapshot-backup version=2.36.0
  I=
  J=branch=backup/pre-sync-20261123-064350 after=aligned the NAS tree to HEAD 5d04127410c53c0cafd2a13191ff6676e6091b24 (reset --h
FOUND sheet_row=319 H=OK b85660e repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=b85660e after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=320 H=FAIL:BASELINE_REFUSED repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=Refusing to write 00-SNQ-wiki/inbox/session-20261123-090000-project-run-multi-run-deadlock.md : sidecar exists but remote file is gone.
  J=
FOUND sheet_row=321 H=FAIL:BASELINE_REFUSED repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=Refusing to write 00-SNQ-wiki/inbox/session-20261123-090000-project-run-multi-run-deadlock.md : sidecar exists but remote file is gone.
  J=
FOUND sheet_row=322 H=OK 2d2d909 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master commit=2d2d909 after=pushed to origin (master)
FOUND sheet_row=323 H=OK 2d2d909 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=b85660e commit=2d2d909 after=pushed to origin (master)
FOUND sheet_row=324 H=OK repo=/home/jenkins/agent-framework action=push-branch version=2.36.0
  I=
  J=branch=_sync-asset-archive-9dd15a5,backup/pre-sync-20261102-110252,backup/pre-sync-20261102-140700,backup/pre-sync-20261103-015241,backup/pre-sync-20261103-063331,backup/pre-sync-20261105-164024,backup/pre-sync-20261109-111500,keep/dangling-172189d,keep/dangling-2b94075,keep/dangling-53d6d89,keep/dangling-5b7b834,keep/dangling-7d914ae,keep/dangling-82b862f,keep/dangling-a6c865c,keep/dangling-ce8a096,keep/dangling-dfca7d1,pr-range-evidence,wip/local-queue-max-minutes-20261102 after=pushed branch wip/local-queue-max-minutes-20261102 to origin (600b49e280fba80afb
FOUND sheet_row=325 H=OK repo=/home/jenkins/agent-framework action=push-branch version=2.36.0
  I=
  J=branch=_sync-asset-archive-9dd15a5,backup/pre-sync-20261102-110252,backup/pre-sync-20261102-140700,backup/pre-sync-20261103-015241,backup/pre-sync-20261103-063331,backup/pre-sync-20261105-164024,backup/pre-sync-20261109-111500,keep/dangling-172189d,keep/dangling-2b94075,keep/dangling-53d6d89,keep/dangling-5b7b834,keep/dangling-7d914ae,keep/dangling-82b862f,keep/dangling-a6c865c,keep/dangling-ce8a096,keep/dangling-dfca7d1,pr-range-evidence,wip/local-queue-max-minutes-20261102
FOUND sheet_row=326 H=OK 2664572 repo=/home/jenkins/agent-workspace action=write-commit version=
  I=
  J=
FOUND sheet_row=327 H=OK repo=/home/jenkins/agent-knowledge action=push-branch version=2.36.0
  I=
  J=branch=pyr-tmp after=pushed branch pyr-tmp to origin (597aea345017d6092e496163c2a433a0aaffb611)
FOUND sheet_row=328 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-knowledge action=write-commit version=
  I=
  J=
FOUND sheet_row=329 H=OK repo=/home/jenkins/agent-space-rumi action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-item51-option3-reset-20261004-121135,backup/pre-sync-20261021-close,backup/pre-sync-20261029-1150,backup/pre-sync-20261029-142546,backup/pre-sync-20261029-143205,backup/pre-sync-20261029-144423,backup/pre-sync-20261103-002519,backup/pre-sync-20261109-072125-clone,backup/pre-sync-20261118-clone-space,backup/sync-local-clone-20261120143757,backup/sync-local-clone-20261120145203 after=pushed branch backup/sync-local-clone-20261120145203 to origin (245372471c883c87
FOUND sheet_row=330 H=OK repo=/home/jenkins/agent-space-rumi action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-item51-option3-reset-20261004-121135,backup/pre-sync-20261021-close,backup/pre-sync-20261029-1150,backup/pre-sync-20261029-142546,backup/pre-sync-20261029-143205,backup/pre-sync-20261029-144423,backup/pre-sync-20261103-002519,backup/pre-sync-20261109-072125-clone,backup/pre-sync-20261118-clone-space,backup/sync-local-clone-20261120143757,backup/sync-local-clone-20261120145203
FOUND sheet_row=331 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-knowledge action=write-commit version=2.36.0
  I=-LocalFile not found: C:\Users\rumilu\.claude\agent-knowledge\synology-office\synoagentcli$f
  J=
FOUND sheet_row=332 H=OK a80fbb1 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=0502a81 commit=a80fbb1 after=pushed to origin (master)
FOUND sheet_row=333 H=FAIL:BASELINE_REFUSED repo=/home/jenkins/agent-knowledge action=write-commit version=2.36.0
  I=Refusing to overwrite synology-office/synoagentcli/SKILL.md : no baseline recorded for C:\Users\rumilu\.claude\agent-knowledge\synology-office\synoagentcli\SKILL.md.
  J=
FOUND sheet_row=334 H=OK 227ffb3 repo=/home/jenkins/agent-knowledge action=write-commit version=2.36.0
  I=
  J=commit=227ffb3 after=uploaded synology-office/synoagentcli/SKILL.md to the NAS working tree and commi
FOUND sheet_row=335 H=OK a80fbb1 repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=a80fbb1 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=336 H=OK repo=/home/jenkins/agent-workspace action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261118-085910-clone@7bc18640ab8430b50c16433b41e280327915037f,backup/pre-sync-20261118-180031-clone@472aa2fe5667f474e847d61f390f441b30bad284,backup/pre-sync-20261118-182010-clone@13422ab61b6216242247ab3e8ebde8947e68963f,backup/pre-sync-20261123-064350@e8e76f48ecf48b0c7ced2f4d7256b4df77fb4f1f after=deleted branch backup/pre-sync-20261123-064350 (tip e8e76f48ecf48b0c7ced2f4d7256
FOUND sheet_row=337 H=OK repo=/home/jenkins/agent-workspace action=bundle-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261123-064230-clone@bf88afd3d04abf734f2a20e8cb64e683149d91d6 after=bundle /home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261123-06423
FOUND sheet_row=338 H=OK 227ffb3 repo=/home/jenkins/agent-knowledge action=write-commit version=2.36.0
  I=
  J=commit=227ffb3 after=uploaded synology-office/synoagentcli/USER-PROMPT.md to the NAS working tree and
FOUND sheet_row=339 H=OK repo=/home/jenkins/agent-workspace action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261123-064230-clone@bf88afd3d04abf734f2a20e8cb64e683149d91d6 after=deleted branch backup/pre-sync-20261123-064230-clone (tip bf88afd3d04abf734f2a20
FOUND sheet_row=340 H=OK repo=/home/jenkins/agent-knowledge action=retire-branch version=2.36.0
  I=
  J=branch=pyr-tmp@597aea345017d6092e496163c2a433a0aaffb611 after=deleted branch pyr-tmp (tip 597aea345017d6092e496163c2a433a0aaffb611) on origin
FOUND sheet_row=341 H=OK repo=/home/jenkins/agent-knowledge action=retire-branch version=2.36.0
  I=
  J=branch=pyr-tmp@597aea345017d6092e496163c2a433a0aaffb611
FOUND sheet_row=342 H=OK repo=/home/jenkins/agent-space-rumi action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261021-close@dba3d7f777dfed9c034526960f5e335a7ae452d6,backup/pre-sync-20261029-1150@0e2bfdde06627c5956f4b069dba3dc90f0a263f6,backup/pre-sync-20261029-143205@836e0562d31f6575d9f272b452ca9883129c3526,backup/pre-sync-20261029-144423@b53174577f4e606140427a5c65e453e8979491bb,backup/pre-sync-20261109-072125-clone@ffc2e374df20f80f51085d251c99f6a442977c63,backup/pre-sync-20261118-180806-clone@acadeaca73539cdad17d7174c0189b2599fe88ec,backup/pre-sync-20261118-clone-space@591b07c318a9b85986cd0e843c6ab497c8013db7,backup/pre-sync-20261119-023042-clone@d1f4faa3ebd58793cb17eac6d8b98e3333bd0667,backup/pre-sync-20261119-051111-clone@caedd541a13c0db985f4d975f527e816f51c8798,backup/sync-local-clone-20261120143757@16c8988c798766d6b7e8f4503616b523c7d04263,backup/sync-local-clone-20261120145203@245372471c883c87186abc32288952bad5a736d0 after=deleted branch backup/sync-local-clone-20261120145203 (tip 245372471c883c87186ab
FOUND sheet_row=343 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:227ffb3 rumilu repo=/home/jenkins/agent-knowledge action=write-commit version=2.36.0
  I=upload-guard: refusing to overwrite 'synology-office/synoagentcli/SKILL.md'. the file exists upstream and no -BaseCommit was given. Declare the commit you edited from (the sha printed by 'read -Ref',
  J=
FOUND sheet_row=344 H=OK repo=/home/jenkins/agent-workspace action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261123-064350 after=pushed branch backup/pre-sync-20261123-064350 to origin (e8e76f48ecf48b0c7ced2f4
FOUND sheet_row=345 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:227ffb3 rumilu repo=/home/jenkins/agent-knowledge action=write-commit version=2.36.0
  I=upload-guard: refusing to overwrite 'synology-office/synoagentcli/USER-PROMPT.md'. the file exists upstream and no -BaseCommit was given. Declare the commit you edited from (the sha printed by 'read -
  J=
FOUND sheet_row=346 H=OK repo=/home/jenkins/agent-space-rumi action=bundle-branch version=2.36.0
  I=
  J=branch=backup/pre-item51-option3-reset-20261004-121135@310bc50e82f711b04a49f033c74a35b26d585c5d,backup/pre-sync-20261029-142546@ef1621ddc73085f3de8d7e6beca8dac62d20e9b2,backup/pre-sync-20261103-002519@83aadf63b5a5da459346821aeb10ab38cb2f8a56 after=bundle /home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261103-0025
FOUND sheet_row=347 H=OK repo=/home/jenkins/agent-space-rumi action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-item51-option3-reset-20261004-121135@310bc50e82f711b04a49f033c74a35b26d585c5d,backup/pre-sync-20261029-142546@ef1621ddc73085f3de8d7e6beca8dac62d20e9b2,backup/pre-sync-20261103-002519@83aadf63b5a5da459346821aeb10ab38cb2f8a56 after=deleted branch backup/pre-sync-20261103-002519 (tip 83aadf63b5a5da459346821aeb10
FOUND sheet_row=348 H=FAIL:BUNDLE_NOT_CREATED repo=/home/jenkins/agent-space-rumi action=bundle-branch version=2.36.0
  I=not bundled: backup/pre-sync-20261029-142546 MISSING; backup/pre-sync-20261103-002519 MISSING
  J=branch=backup/pre-sync-20261029-142546@ef1621ddc73085f3de8d7e6beca8dac62d20e9b2,backup/pre-sync-20261103-002519@83aadf63b5a5da459346821aeb10ab38cb2f8a56
FOUND sheet_row=349 H=OK repo=/home/jenkins/agent-knowledge action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261123-065320-clone after=pushed branch backup/pre-sync-20261123-065320-clone to origin (cb2214ae35c77f4d5
FOUND sheet_row=350 H=OK repo=/home/jenkins/agent-framework action=bundle-branch version=2.36.0
  I=
  J=branch=_sync-asset-archive-9dd15a5@9dd15a5b2d85e524ec676823d6cfc280dbde2ec6,backup/pre-sync-20261102-110252@af4b1bea2a3226da1b7a349219a6279ca0e4114b,backup/pre-sync-20261102-140700@4f455e16cd95d9495b1aca60ca08245eac02a43d,backup/pre-sync-20261103-015241@f20bcab2400cf642fb735657e99cd787114089b6,backup/pre-sync-20261103-063331@06c0e37c93415543caf50116894f3db9fb627087,backup/pre-sync-20261105-164024@5187b873d3d3b0ecf1c0b9ce5a5f5dec792cb788,backup/pre-sync-20261109-111500@89cdd805bfe45367fc0dc63c1273812d5cc07b43,keep/dangling-172189d@172189df68708eef26cbfd91642b9f234d38e83c,keep/dangling-2b94075@2b9407563e2ca45a2014c5cd5962189a491b663e,keep/dangling-53d6d89@53d6d8926f62e7017bc0da9ca819e20d8eab269a,keep/dangling-5b7b834@5b7b83493ae69e45ec521b31665adf04bf923dfb,keep/dangling-7d914ae@7d914ae39787b6b0f828fe1ea6571eac555e5aad,keep/dangling-82b862f@82b862fb0af4464d3d3420c9968b4aa3c5dc73fe,keep/dangling-a6c865c@a6c865cecfd248d7364fcd67e438aea11a39a46c,keep/dangling-ce8a096@ce8a0965e92e74ec4427b807bc1048bf51b6fc4c,keep/dangling-dfca7d1@dfca7d1b3f2118b09cfde59acda74981250f5365,pr-range-evidence@f501dff8ab92d753a01afee984237941221c73ee after=bundle /home/jenkins/git-bundles/agent-framework/pr-range-evidence-f501dff8ab92.
FOUND sheet_row=351 H=OK repo=/home/jenkins/agent-framework action=retire-branch version=2.36.0
  I=
  J=branch=_sync-asset-archive-9dd15a5@9dd15a5b2d85e524ec676823d6cfc280dbde2ec6,backup/pre-sync-20261102-110252@af4b1bea2a3226da1b7a349219a6279ca0e4114b,backup/pre-sync-20261102-140700@4f455e16cd95d9495b1aca60ca08245eac02a43d,backup/pre-sync-20261103-015241@f20bcab2400cf642fb735657e99cd787114089b6,backup/pre-sync-20261103-063331@06c0e37c93415543caf50116894f3db9fb627087,backup/pre-sync-20261105-164024@5187b873d3d3b0ecf1c0b9ce5a5f5dec792cb788,backup/pre-sync-20261109-111500@89cdd805bfe45367fc0dc63c1273812d5cc07b43,keep/dangling-172189d@172189df68708eef26cbfd91642b9f234d38e83c,keep/dangling-2b94075@2b9407563e2ca45a2014c5cd5962189a491b663e,keep/dangling-53d6d89@53d6d8926f62e7017bc0da9ca819e20d8eab269a,keep/dangling-5b7b834@5b7b83493ae69e45ec521b31665adf04bf923dfb,keep/dangling-7d914ae@7d914ae39787b6b0f828fe1ea6571eac555e5aad,keep/dangling-82b862f@82b862fb0af4464d3d3420c9968b4aa3c5dc73fe,keep/dangling-a6c865c@a6c865cecfd248d7364fcd67e438aea11a39a46c,keep/dangling-ce8a096@ce8a0965e92e74ec4427b807bc1048bf51b6fc4c,keep/dangling-dfca7d1@dfca7d1b3f2118b09cfde59acda74981250f5365,pr-range-evidence@f501dff8ab92d753a01afee984237941221c73ee after=deleted branch pr-range-evidence (tip f501dff8ab92d753a01afee984237941221c73ee)
FOUND sheet_row=352 H=OK repo=/home/jenkins/agent-knowledge action=push-branch version=2.36.0
  I=
  J=branch=pyr-tmp after=pushed branch pyr-tmp to origin (597aea345017d6092e496163c2a433a0aaffb611)
FOUND sheet_row=353 H=OK repo=/home/jenkins/agent-framework action=push-branch version=2.36.0
  I=
  J=branch=_sync-asset-archive-9dd15a5,backup/pre-sync-20261102-110252,backup/pre-sync-20261102-140700,backup/pre-sync-20261103-015241,backup/pre-sync-20261103-063331,backup/pre-sync-20261105-164024,backup/pre-sync-20261109-111500,keep/dangling-172189d,keep/dangling-2b94075,keep/dangling-53d6d89,keep/dangling-5b7b834,keep/dangling-7d914ae,keep/dangling-82b862f,keep/dangling-a6c865c,keep/dangling-ce8a096 after=pushed branch keep/dangling-ce8a096 to origin (ce8a0965e92e74ec4427b807bc1048bf5
FOUND sheet_row=354 H=OK repo=/home/jenkins/agent-framework action=push-branch version=2.36.0
  I=
  J=branch=keep/dangling-2b94075,keep/dangling-53d6d89,keep/dangling-5b7b834,keep/dangling-7d914ae,keep/dangling-82b862f,keep/dangling-a6c865c,keep/dangling-ce8a096,keep/dangling-dfca7d1,pr-range-evidence after=pushed branch pr-range-evidence to origin (f501dff8ab92d753a01afee984237941221c7
FOUND sheet_row=355 H=OK repo=/home/jenkins/agent-framework action=push-branch version=2.36.0
  I=
  J=branch=keep/dangling-dfca7d1,pr-range-evidence
FOUND sheet_row=356 H=OK repo=/home/jenkins/agent-framework action=push-branch version=2.36.0
  I=
  J=branch=keep/dangling-dfca7d1,pr-range-evidence
FOUND sheet_row=357 H=OK 41c5e5a repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=2664572 commit=41c5e5a after=pushed to origin (master)
FOUND sheet_row=358 H=OK repo=/home/jenkins/agent-framework action=bundle-branch version=2.36.0
  I=
  J=branch=_sync-asset-archive-9dd15a5@9dd15a5b2d85e524ec676823d6cfc280dbde2ec6,backup/pre-sync-20261102-110252@af4b1bea2a3226da1b7a349219a6279ca0e4114b,backup/pre-sync-20261102-140700@4f455e16cd95d9495b1aca60ca08245eac02a43d,backup/pre-sync-20261103-015241@f20bcab2400cf642fb735657e99cd787114089b6,backup/pre-sync-20261103-063331@06c0e37c93415543caf50116894f3db9fb627087,backup/pre-sync-20261105-164024@5187b873d3d3b0ecf1c0b9ce5a5f5dec792cb788,backup/pre-sync-20261109-111500@89cdd805bfe45367fc0dc63c1273812d5cc07b43,keep/dangling-172189d@172189df68708eef26cbfd91642b9f234d38e83c,keep/dangling-2b94075@2b9407563e2ca45a2014c5cd5962189a491b663e,keep/dangling-53d6d89@53d6d8926f62e7017bc0da9ca819e20d8eab269a,keep/dangling-5b7b834@5b7b83493ae69e45ec521b31665adf04bf923dfb,keep/dangling-7d914ae@7d914ae39787b6b0f828fe1ea6571eac555e5aad,keep/dangling-82b862f@82b862fb0af4464d3d3420c9968b4aa3c5dc73fe,keep/dangling-a6c865c@a6c865cecfd248d7364fcd67e438aea11a39a46c,keep/dangling-ce8a096@ce8a0965e92e74ec4427b807bc1048bf51b6fc4c,keep/dangling-dfca7d1@dfca7d1b3f2118b09cfde59acda74981250f5365,pr-range-evidence@f501dff8ab92d753a01afee984237941221c73ee,wip/local-queue-max-minutes-20261102@600b49e280fba80afbb19abd0b58a23eaab1ba4d after=bundle /home/jenkins/git-bundles/agent-framework/wip__local-queue-max-minutes-20
FOUND sheet_row=359 H=OK repo=/home/jenkins/agent-framework action=bundle-branch version=2.36.0
  I=
  J=branch=_sync-asset-archive-9dd15a5@9dd15a5b2d85e524ec676823d6cfc280dbde2ec6,backup/pre-sync-20261102-110252@af4b1bea2a3226da1b7a349219a6279ca0e4114b,backup/pre-sync-20261102-140700@4f455e16cd95d9495b1aca60ca08245eac02a43d,backup/pre-sync-20261103-015241@f20bcab2400cf642fb735657e99cd787114089b6,backup/pre-sync-20261103-063331@06c0e37c93415543caf50116894f3db9fb627087,backup/pre-sync-20261105-164024@5187b873d3d3b0ecf1c0b9ce5a5f5dec792cb788,backup/pre-sync-20261109-111500@89cdd805bfe45367fc0dc63c1273812d5cc07b43,keep/dangling-172189d@172189df68708eef26cbfd91642b9f234d38e83c,keep/dangling-2b94075@2b9407563e2ca45a2014c5cd5962189a491b663e,keep/dangling-53d6d89@53d6d8926f62e7017bc0da9ca819e20d8eab269a,keep/dangling-5b7b834@5b7b83493ae69e45ec521b31665adf04bf923dfb,keep/dangling-7d914ae@7d914ae39787b6b0f828fe1ea6571eac555e5aad,keep/dangling-82b862f@82b862fb0af4464d3d3420c9968b4aa3c5dc73fe,keep/dangling-a6c865c@a6c865cecfd248d7364fcd67e438aea11a39a46c,keep/dangling-ce8a096@ce8a0965e92e74ec4427b807bc1048bf51b6fc4c,keep/dangling-dfca7d1@dfca7d1b3f2118b09cfde59acda74981250f5365,pr-range-evidence@f501dff8ab92d753a01afee984237941221c73ee after=bundle /home/jenkins/git-bundles/agent-framework/pr-range-evidence-f501dff8ab92.
FOUND sheet_row=360 H=OK repo=/home/jenkins/agent-framework action=retire-branch version=2.36.0
  I=
  J=branch=_sync-asset-archive-9dd15a5@9dd15a5b2d85e524ec676823d6cfc280dbde2ec6,backup/pre-sync-20261102-110252@af4b1bea2a3226da1b7a349219a6279ca0e4114b,backup/pre-sync-20261102-140700@4f455e16cd95d9495b1aca60ca08245eac02a43d,backup/pre-sync-20261103-015241@f20bcab2400cf642fb735657e99cd787114089b6,backup/pre-sync-20261103-063331@06c0e37c93415543caf50116894f3db9fb627087,backup/pre-sync-20261105-164024@5187b873d3d3b0ecf1c0b9ce5a5f5dec792cb788,backup/pre-sync-20261109-111500@89cdd805bfe45367fc0dc63c1273812d5cc07b43,keep/dangling-172189d@172189df68708eef26cbfd91642b9f234d38e83c,keep/dangling-2b94075@2b9407563e2ca45a2014c5cd5962189a491b663e,keep/dangling-53d6d89@53d6d8926f62e7017bc0da9ca819e20d8eab269a,keep/dangling-5b7b834@5b7b83493ae69e45ec521b31665adf04bf923dfb,keep/dangling-7d914ae@7d914ae39787b6b0f828fe1ea6571eac555e5aad,keep/dangling-82b862f@82b862fb0af4464d3d3420c9968b4aa3c5dc73fe,keep/dangling-a6c865c@a6c865cecfd248d7364fcd67e438aea11a39a46c,keep/dangling-ce8a096@ce8a0965e92e74ec4427b807bc1048bf51b6fc4c,keep/dangling-dfca7d1@dfca7d1b3f2118b09cfde59acda74981250f5365,pr-range-evidence@f501dff8ab92d753a01afee984237941221c73ee,wip/local-queue-max-minutes-20261102@600b49e280fba80afbb19abd0b58a23eaab1ba4d after=deleted branch wip/local-queue-max-minutes-20261102 (tip 600b49e280fba80afbb19ab
FOUND sheet_row=361 H=LOCK_TIMEOUT:10202-DT-005:14068:39be8314 repo=/home/jenkins/agent-framework action=retire-branch version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-005:14068:39be8314; AgeSec=122}
  J=branch=_sync-asset-archive-9dd15a5@9dd15a5b2d85e524ec676823d6cfc280dbde2ec6,backup/pre-sync-20261102-110252@af4b1bea2a3226da1b7a349219a6279ca0e4114b,backup/pre-sync-20261102-140700@4f455e16cd95d9495b1aca60ca08245eac02a43d,backup/pre-sync-20261103-015241@f20bcab2400cf642fb735657e99cd787114089b6,backup/pre-sync-20261103-063331@06c0e37c93415543caf50116894f3db9fb627087,backup/pre-sync-20261105-164024@5187b873d3d3b0ecf1c0b9ce5a5f5dec792cb788,backup/pre-sync-20261109-111500@89cdd805bfe45367fc0dc63c1273812d5cc07b43,keep/dangling-172189d@172189df68708eef26cbfd91642b9f234d38e83c,keep/dangling-2b94075@2b9407563e2ca45a2014c5cd5962189a491b663e,keep/dangling-53d6d89@53d6d8926f62e7017bc0da9ca819e20d8eab269a,keep/dangling-5b7b834@5b7b83493ae69e45ec521b31665adf04bf923dfb,keep/dangling-7d914ae@7d914ae39787b6b0f828fe1ea6571eac555e5aad,keep/dangling-82b862f@82b862fb0af4464d3d3420c9968b4aa3c5dc73fe,keep/dangling-a6c865c@a6c865cecfd248d7364fcd67e438aea11a39a46c,keep/dangling-ce8a096@ce8a0965e92e74ec4427b807bc1048bf51b6fc4c,keep/dangling-dfca7d1@dfca7d1b3f2118b09cfde59acda74981250f5365,pr-range-evidence@f501dff8ab92d753a01afee984237941221c73ee
FOUND sheet_row=362 H=OK e2745af repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=a80fbb1 commit=e2745af after=pushed to origin (master)
FOUND sheet_row=363 H=OK repo=/home/jenkins/agent-knowledge action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261123-065320-clone@cb2214ae35c77f4d5f0e177d2a8252daed9ac350,pyr-tmp@597aea345017d6092e496163c2a433a0aaffb611 after=deleted branch pyr-tmp (tip 597aea345017d6092e496163c2a433a0aaffb611) on origin
FOUND sheet_row=364 H=OK repo=/home/jenkins/agent-knowledge action=retire-branch version=2.36.0
  I=
  J=branch=pyr-tmp@597aea345017d6092e496163c2a433a0aaffb611
FOUND sheet_row=365 H=OK repo=/home/jenkins/agent-workspace action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261123-064350@e8e76f48ecf48b0c7ced2f4d7256b4df77fb4f1f after=deleted branch backup/pre-sync-20261123-064350 (tip e8e76f48ecf48b0c7ced2f4d7256
FOUND sheet_row=366 H=OK 44ade4e repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=e2745af commit=44ade4e after=pushed to origin (master)
FOUND sheet_row=367 H=OK repo=/home/jenkins/agent-framework action=push-branch version=2.36.0
  I=
  J=branch=_sync-asset-archive-9dd15a5,backup/pre-sync-20261102-110252,backup/pre-sync-20261102-140700,backup/pre-sync-20261103-015241,backup/pre-sync-20261103-063331,backup/pre-sync-20261105-164024,backup/pre-sync-20261109-111500,keep/dangling-172189d,keep/dangling-2b94075,keep/dangling-53d6d89,keep/dangling-5b7b834,keep/dangling-7d914ae,keep/dangling-82b862f,keep/dangling-a6c865c,keep/dangling-ce8a096,keep/dangling-dfca7d1,wip/local-queue-max-minutes-20261102 after=pushed branch wip/local-queue-max-minutes-20261102 to origin (600b49e280fba80afb
FOUND sheet_row=368 H=FAIL:BASELINE_REFUSED repo=/home/jenkins/agent-knowledge action=write-commit version=2.36.0
  I=Refusing to overwrite synology-office/synoagentcli/SKILL.md : no baseline recorded for C:/Users/rumilu/.claude/agent-knowledge/synology-office/synoagentcli/SKILL.md.
  J=
FOUND sheet_row=369 H=FAIL:BASELINE_REFUSED repo=/home/jenkins/agent-knowledge action=write-commit version=2.36.0
  I=Refusing to overwrite synology-office/synoagentcli/USER-PROMPT.md : no baseline recorded for C:/Users/rumilu/.claude/agent-knowledge/synology-office/synoagentcli/USER-PROMPT.md.
  J=
FOUND sheet_row=370 H=OK repo=/home/jenkins/agent-knowledge action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261123-065320-clone after=pushed branch backup/pre-sync-20261123-065320-clone to origin (cb2214ae35c77f4d5
FOUND sheet_row=371 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:227ffb3 rumilu repo=/home/jenkins/agent-knowledge action=write-commit version=2.36.0
  I=upload-guard: refusing to overwrite 'synology-office/synoagentcli/SKILL.md'. the file exists upstream and no -BaseCommit was given. Declare the commit you edited from (the sha printed by 'read -Ref',
  J=
FOUND sheet_row=372 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:227ffb3 rumilu repo=/home/jenkins/agent-knowledge action=write-commit version=2.36.0
  I=upload-guard: refusing to overwrite 'synology-office/synoagentcli/USER-PROMPT.md'. the file exists upstream and no -BaseCommit was given. Declare the commit you edited from (the sha printed by 'read -
  J=
FOUND sheet_row=373 H=OK repo=/home/jenkins/agent-framework action=push-branch version=2.36.0
  I=
  J=branch=wip/local-queue-max-minutes-20261102
FOUND sheet_row=374 H=OK repo=/home/jenkins/agent-knowledge action=push-branch version=2.36.0
  I=
  J=branch=pyr-tmp after=pushed branch pyr-tmp to origin (597aea345017d6092e496163c2a433a0aaffb611)
FOUND sheet_row=375 H=OK repo=/home/jenkins/agent-workspace action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261123-064350 after=pushed branch backup/pre-sync-20261123-064350 to origin (e8e76f48ecf48b0c7ced2f4
FOUND sheet_row=376 H=OK 8cdf03d repo=/home/jenkins/agent-knowledge action=write-commit version=2.36.0
  I=
  J=branch=master base=227ffb3 commit=8cdf03d after=uploaded synology-office/synoagentcli/SKILL.md to the NAS working tree and commi
FOUND sheet_row=377 H=OK a1f641b repo=/home/jenkins/agent-knowledge action=write-commit version=2.36.0
  I=
  J=branch=master base=227ffb3 commit=a1f641b after=uploaded synology-office/synoagentcli/USER-PROMPT.md to the NAS working tree and
FOUND sheet_row=378 H=OK repo=/home/jenkins/agent-framework action=bundle-branch version=2.36.0
  I=
  J=branch=_sync-asset-archive-9dd15a5@9dd15a5b2d85e524ec676823d6cfc280dbde2ec6,backup/pre-sync-20261102-110252@af4b1bea2a3226da1b7a349219a6279ca0e4114b,backup/pre-sync-20261102-140700@4f455e16cd95d9495b1aca60ca08245eac02a43d,backup/pre-sync-20261103-015241@f20bcab2400cf642fb735657e99cd787114089b6,backup/pre-sync-20261103-063331@06c0e37c93415543caf50116894f3db9fb627087,backup/pre-sync-20261105-164024@5187b873d3d3b0ecf1c0b9ce5a5f5dec792cb788,backup/pre-sync-20261109-111500@89cdd805bfe45367fc0dc63c1273812d5cc07b43,keep/dangling-172189d@172189df68708eef26cbfd91642b9f234d38e83c,keep/dangling-2b94075@2b9407563e2ca45a2014c5cd5962189a491b663e,keep/dangling-53d6d89@53d6d8926f62e7017bc0da9ca819e20d8eab269a,keep/dangling-5b7b834@5b7b83493ae69e45ec521b31665adf04bf923dfb,keep/dangling-7d914ae@7d914ae39787b6b0f828fe1ea6571eac555e5aad,keep/dangling-82b862f@82b862fb0af4464d3d3420c9968b4aa3c5dc73fe,keep/dangling-a6c865c@a6c865cecfd248d7364fcd67e438aea11a39a46c,keep/dangling-ce8a096@ce8a0965e92e74ec4427b807bc1048bf51b6fc4c,keep/dangling-dfca7d1@dfca7d1b3f2118b09cfde59acda74981250f5365,wip/local-queue-max-minutes-20261102@600b49e280fba80afbb19abd0b58a23eaab1ba4d after=bundle /home/jenkins/git-bundles/agent-framework/wip__local-queue-max-minutes-20
FOUND sheet_row=379 H=OK repo=/home/jenkins/agent-framework action=retire-branch version=2.36.0
  I=
  J=branch=_sync-asset-archive-9dd15a5@9dd15a5b2d85e524ec676823d6cfc280dbde2ec6,backup/pre-sync-20261102-110252@af4b1bea2a3226da1b7a349219a6279ca0e4114b,backup/pre-sync-20261102-140700@4f455e16cd95d9495b1aca60ca08245eac02a43d,backup/pre-sync-20261103-015241@f20bcab2400cf642fb735657e99cd787114089b6,backup/pre-sync-20261103-063331@06c0e37c93415543caf50116894f3db9fb627087,backup/pre-sync-20261105-164024@5187b873d3d3b0ecf1c0b9ce5a5f5dec792cb788,backup/pre-sync-20261109-111500@89cdd805bfe45367fc0dc63c1273812d5cc07b43,keep/dangling-172189d@172189df68708eef26cbfd91642b9f234d38e83c,keep/dangling-2b94075@2b9407563e2ca45a2014c5cd5962189a491b663e,keep/dangling-53d6d89@53d6d8926f62e7017bc0da9ca819e20d8eab269a,keep/dangling-5b7b834@5b7b83493ae69e45ec521b31665adf04bf923dfb,keep/dangling-7d914ae@7d914ae39787b6b0f828fe1ea6571eac555e5aad,keep/dangling-82b862f@82b862fb0af4464d3d3420c9968b4aa3c5dc73fe,keep/dangling-a6c865c@a6c865cecfd248d7364fcd67e438aea11a39a46c,keep/dangling-ce8a096@ce8a0965e92e74ec4427b807bc1048bf51b6fc4c,keep/dangling-dfca7d1@dfca7d1b3f2118b09cfde59acda74981250f5365,wip/local-queue-max-minutes-20261102@600b49e280fba80afbb19abd0b58a23eaab1ba4d after=deleted branch wip/local-queue-max-minutes-20261102 (tip 600b49e280fba80afbb19ab
FOUND sheet_row=380 H=FAIL:BRANCH_NOT_SYNCED repo=/home/jenkins/agent-framework action=push-branch version=2.36.0
  I=not equal on both hops: keep/dangling-172189d MISSING
  J=branch=_sync-asset-archive-9dd15a5,backup/pre-sync-20261102-110252,backup/pre-sync-20261102-140700,backup/pre-sync-20261103-015241,backup/pre-sync-20261103-063331,backup/pre-sync-20261105-164024,backup/pre-sync-20261109-111500,keep/dangling-172189d after=pushed branch backup/pre-sync-20261109-111500 to origin (89cdd805bfe45367fc0dc63
FOUND sheet_row=381 H=OK repo=/home/jenkins/agent-framework action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261103-063331,backup/pre-sync-20261105-164024,backup/pre-sync-20261109-111500
FOUND sheet_row=382 H=OK a408ca8 repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=0d54c34 commit=a408ca8 after=pushed to origin (master)
FOUND sheet_row=383 H=OK repo=/home/jenkins/agent-framework action=bundle-branch version=2.36.0
  I=
  J=branch=_sync-asset-archive-9dd15a5@9dd15a5b2d85e524ec676823d6cfc280dbde2ec6,backup/pre-sync-20261102-110252@af4b1bea2a3226da1b7a349219a6279ca0e4114b,backup/pre-sync-20261102-140700@4f455e16cd95d9495b1aca60ca08245eac02a43d,backup/pre-sync-20261103-015241@f20bcab2400cf642fb735657e99cd787114089b6,backup/pre-sync-20261103-063331@06c0e37c93415543caf50116894f3db9fb627087,backup/pre-sync-20261105-164024@5187b873d3d3b0ecf1c0b9ce5a5f5dec792cb788,backup/pre-sync-20261109-111500@89cdd805bfe45367fc0dc63c1273812d5cc07b43 after=bundle /home/jenkins/git-bundles/agent-framework/backup__pre-sync-20261109-11150
FOUND sheet_row=384 H=OK a408ca8 repo=/home/jenkins/agent-framework action=merge-ff version=2.36.0
  I=
  J=branch=master commit=a408ca8 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=385 H=OK repo=/home/jenkins/agent-framework action=retire-branch version=2.36.0
  I=
  J=branch=_sync-asset-archive-9dd15a5@9dd15a5b2d85e524ec676823d6cfc280dbde2ec6,backup/pre-sync-20261102-110252@af4b1bea2a3226da1b7a349219a6279ca0e4114b,backup/pre-sync-20261102-140700@4f455e16cd95d9495b1aca60ca08245eac02a43d,backup/pre-sync-20261103-015241@f20bcab2400cf642fb735657e99cd787114089b6,backup/pre-sync-20261103-063331@06c0e37c93415543caf50116894f3db9fb627087,backup/pre-sync-20261105-164024@5187b873d3d3b0ecf1c0b9ce5a5f5dec792cb788,backup/pre-sync-20261109-111500@89cdd805bfe45367fc0dc63c1273812d5cc07b43 after=deleted branch backup/pre-sync-20261109-111500 (tip 89cdd805bfe45367fc0dc63c1273
FOUND sheet_row=386 H=FAIL:DIRTY_WORKTREE repo=/home/jenkins/agent-framework action=record-note version=2.36.0
  I=git-sync-upload-ahead: upload to NAS succeeded, but local working tree is dirty -- stopping before local alignment, no checkout -B performed. Dirty files: ?? skills/project-run/script/__pycache__/
  J=code=DIRTY_WORKTREE; branch=master; head=674ba23014ed151eb4254ccb58e0669b856aebb9; commit=a408ca8cd0e976bb3ad5996b84a364b57196e308; files=?? skills/project-run/script/__pycache__/; git-sync-upload-ahead: upload to NAS succeeded, but local working tree is dirty -- stopping before local alignment, no checkout -B performed. Dirty files: ?? skills/project-run/script/__pycache__/
FOUND sheet_row=387 H=LOCK_TIMEOUT:10202-DT-005:6772:29f4cfcc repo=/home/jenkins/agent-framework action=merge-ff version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-005:6772:29f4cfcc; AgeSec=132}
  J=branch=origin/master
FOUND sheet_row=388 H=OK a408ca8 repo=/home/jenkins/agent-framework action=merge-ff version=2.36.0
  I=
  J=branch=master commit=a408ca8
FOUND sheet_row=389 H=OK repo=/home/jenkins/agent-knowledge action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261123-065320-clone@cb2214ae35c77f4d5f0e177d2a8252daed9ac350,pyr-tmp@597aea345017d6092e496163c2a433a0aaffb611 after=deleted branch pyr-tmp (tip 597aea345017d6092e496163c2a433a0aaffb611) on origin
FOUND sheet_row=390 H=OK repo=/home/jenkins/agent-workspace action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261123-064350@e8e76f48ecf48b0c7ced2f4d7256b4df77fb4f1f after=deleted branch backup/pre-sync-20261123-064350 (tip e8e76f48ecf48b0c7ced2f4d7256
FOUND sheet_row=391 H=OK repo=/home/jenkins/agent-workspace action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261123-064350 after=pushed branch backup/pre-sync-20261123-064350 to origin (e8e76f48ecf48b0c7ced2f4
FOUND sheet_row=392 H=OK repo=/home/jenkins/agent-knowledge action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261123-065320-clone@cb2214ae35c77f4d5f0e177d2a8252daed9ac350,pyr-tmp@597aea345017d6092e496163c2a433a0aaffb611
FOUND sheet_row=393 H=OK 46cee89 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=44ade4e commit=46cee89 after=pushed to origin (master)
FOUND sheet_row=394 H=OK 46cee89 repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=46cee89 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=395 H=FAIL:DIRTY_WORKTREE repo=/home/jenkins/agent-space-rumi action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-space-rumi (master) local alignment failed
  J=git-sync-upload-ahead: upload to NAS succeeded, but local working tree is dirty -- stopping before local alignment, no checkout -B performed. Dirty files: M project/close-check-rumi/STATE.md, ?? project/close-check-rumi/items/close-check-rumi-item-20261123-180000-f2b6-camera-verify-dp7622-7628-unrecorded-stale-skill-path-and-plaintext-creds.md
FOUND sheet_row=396 H=OK 550de38 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=46cee89 commit=550de38 after=pushed to origin (master)
FOUND sheet_row=397 H=OK 550de38 repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=550de38 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=398 H=OK 550de38 repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=550de38
FOUND sheet_row=399 H=OK b9014c8 repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=
  J=branch=master commit=b9014c8 after=uploaded 00-SNQ-wiki/inbox/session-20261123-190000-close-check-rumi-gotchas.md t
FOUND sheet_row=400 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=0b9f2fb after=uploaded synocam/synocam-release-test/runtime/RESUME.md to the NAS working tree
FOUND sheet_row=401 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=0b9f2fb after=uploaded synocam/synocam-release-test/runtime/items/2026-1120-todo-test0007-upda
FOUND sheet_row=402 H=OK 141e67f repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=141e67f after=pushed to origin (master)
FOUND sheet_row=403 H=OK repo=/home/jenkins/agent-knowledge action=write version=2.35.0
  I=
  J=base=a1f641b after=uploaded automation-synoci/coding-style/USER-PROMPT.md to the NAS working tree (
FOUND sheet_row=404 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=141e67f after=uploaded synocam/synocam-release-test/runtime/items/2026-1120-todo-test0007-upda
FOUND sheet_row=405 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=141e67f after=uploaded synocam/synocam-release-test/runtime/RESUME.md to the NAS working tree
FOUND sheet_row=406 H=STALE_TAKEOVER:10206-DT-016:12204:15ab33eb repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=
FOUND sheet_row=407 H=OK 9ed5b47; SHEET_DOWN repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=synoagentcli exit 1: {"success":false,"error":{"code":"COMMAND_FAILED","message":"[OfficeSpreadsheet] data request failed: GET https://sheetapi.synology.inc/spreadsheets/16hxfbz5j4kWqgimnzrCbcQAGCzTOn
  J=branch=master commit=9ed5b47 after=pushed to origin (master)
FOUND sheet_row=408 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=9ed5b47 after=uploaded synocam/synocam-release-test/runtime/RESUME.md to the NAS working tree
FOUND sheet_row=409 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=9ed5b47 after=uploaded synocam/synocam-release-test/runtime/items/2026-1120-todo-test0007-upda
FOUND sheet_row=410 H=OK ea25b4a repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=ea25b4a after=pushed to origin (master)
FOUND sheet_row=411 H=OK d814a21; SHEET_DOWN repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=synoagentcli exit 1: {"success":false,"error":{"code":"COMMAND_FAILED","message":"[OfficeSpreadsheet] data request failed: GET https://sheetapi.synology.inc/spreadsheets/16hxfbz5j4kWqgimnzrCbcQAGCzTOn
  J=branch=master base=141e67f commit=d814a21 after=pushed to origin (master)
FOUND sheet_row=412 H=OK repo=/home/jenkins/agent-knowledge action=snapshot-backup version=2.36.0
  I=
  J=branch=backup/pre-sync-20261123-091353 after=aligned the NAS tree to HEAD b8a4d57628130288d0965092f54cf96fecaa0886 (reset --h
FOUND sheet_row=413 H=OK repo=/home/jenkins/agent-workspace action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-align-aicollab-20261123 after=pushed branch backup/pre-align-aicollab-20261123 to origin (794d0fd29157cc43a0a3
FOUND sheet_row=414 H=STALE_TAKEOVER:10206-DT-016:9364:52218533 repo=/home/jenkins/agent-knowledge action=retire-branch version=2.36.0
  I=
  J=
FOUND sheet_row=415 H=OK; SHEET_DOWN repo=/home/jenkins/agent-knowledge action=retire-branch version=2.36.0
  I=synoagentcli exit 1: {"success":false,"error":{"code":"COMMAND_FAILED","message":"[OfficeSpreadsheet] data request failed: GET https://sheetapi.synology.inc/spreadsheets/16hxfbz5j4kWqgimnzrCbcQAGCzTOn
  J=branch=backup/pre-sync-20261123-091353@4f08b73ab157c8c9eac5f4a5f9917341e8b1816a after=deleted branch backup/pre-sync-20261123-091353 (tip 4f08b73ab157c8c9eac5f4a5f991
FOUND sheet_row=416 H=OK repo=/home/jenkins/agent-workspace action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-align-aicollab-20261123@794d0fd29157cc43a0a3212860a6bc47319892de,backup/pre-sync-20261123-064350@e8e76f48ecf48b0c7ced2f4d7256b4df77fb4f1f after=deleted branch backup/pre-sync-20261123-064350 (tip e8e76f48ecf48b0c7ced2f4d7256
FOUND sheet_row=417 H=OK 69cb14f; SHEET_DOWN repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=synoagentcli exit 1: {"success":false,"error":{"code":"COMMAND_FAILED","message":"[OfficeSpreadsheet] data request failed: GET https://sheetapi.synology.inc/spreadsheets/16hxfbz5j4kWqgimnzrCbcQAGCzTOn
  J=branch=master base=ea25b4a commit=69cb14f after=pushed to origin (master)
FOUND sheet_row=418 H=OK repo=/home/jenkins/agent-framework action=bundle-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261123-144330-clone@df9c76674ac41f4c0beca6b78592482a67326a4a after=bundle /home/jenkins/git-bundles/agent-framework/backup__pre-sync-20261123-14433
FOUND sheet_row=419 H=OK repo=/home/jenkins/agent-framework action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261123-144330-clone@df9c76674ac41f4c0beca6b78592482a67326a4a after=deleted branch backup/pre-sync-20261123-144330-clone (tip df9c76674ac41f4c0beca6
FOUND sheet_row=420 H=OK 0e4d5c9 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=69cb14f commit=0e4d5c9 after=pushed to origin (master)
FOUND sheet_row=421 H=OK 76acb04 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=550de38 commit=76acb04 after=pushed to origin (master)
FOUND sheet_row=422 H=OK 0e1058e repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=0e4d5c9 commit=0e1058e after=pushed to origin (master)
FOUND sheet_row=423 H=OK 0e1058e repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=0e1058e after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=424 H=OK 0802481 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=0e1058e commit=0802481 after=pushed to origin (master)
FOUND sheet_row=425 H=OK ff9d880 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=0e1058e commit=ff9d880 after=pushed to origin (master)
FOUND sheet_row=426 H=OK f21c9bb repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=76acb04 commit=f21c9bb after=pushed to origin (master)
FOUND sheet_row=427 H=OK ff9d880 repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=ff9d880 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=428 H=OK 5a2811d repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=f21c9bb commit=5a2811d after=pushed to origin (master)
FOUND sheet_row=429 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=ff9d880 after=uploaded synocam/synocam-release-test/runtime/RESUME.md to the NAS working tree
FOUND sheet_row=430 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=ff9d880 after=uploaded synocam/synocam-release-test/runtime/items/2026-1120-todo-test0007-upda
FOUND sheet_row=431 H=OK d0b79dc repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=d0b79dc after=pushed to origin (master)
FOUND sheet_row=432 H=OK 385a2b5 repo=/home/jenkins/agent-knowledge action=publish version=2.35.0
  I=
  J=branch=master commit=385a2b5 after=pushed to origin (master)
FOUND sheet_row=433 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=-LocalFile not found: C:\tmp\srt-items$f
  J=base=d0b79dc
FOUND sheet_row=434 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=-LocalFile not found: C:\tmp\srt-items$f
  J=base=d0b79dc
FOUND sheet_row=435 H=OK d0b79dc repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=commit=d0b79dc
FOUND sheet_row=436 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=d0b79dc after=uploaded synocam/synocam-release-test/runtime/RESUME.md to the NAS working tree
FOUND sheet_row=437 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=d0b79dc after=uploaded synocam/synocam-release-test/runtime/RESUME.md to the NAS working tree
FOUND sheet_row=438 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=d0b79dc after=uploaded synocam/synocam-release-test/runtime/items/2026-1120-todo-test0007-upda
FOUND sheet_row=439 H=OK 7379ce5 repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=7379ce5 after=pushed to origin (master)
FOUND sheet_row=440 H=OK repo=/home/jenkins/agent-workspace action=snapshot-backup version=2.36.0
  I=
  J=branch=master
FOUND sheet_row=441 H=OK bc86808 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=df47b03 commit=bc86808 after=pushed to origin (master)
FOUND sheet_row=442 H=OK 577a569 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=7379ce5 commit=577a569 after=pushed to origin (master)
FOUND sheet_row=443 H=OK 92365e3 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=577a569 commit=92365e3 after=pushed to origin (master)
FOUND sheet_row=444 H=OK 8285023 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=577a569 commit=8285023 after=pushed to origin (master)
FOUND sheet_row=445 H=OK 14be8be repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=8285023 commit=14be8be after=pushed to origin (master)
FOUND sheet_row=446 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=577a569 after=uploaded synocam/synocam-release-test/runtime/RESUME.md to the NAS working tree
FOUND sheet_row=447 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=577a569 after=uploaded synocam/synocam-release-test/runtime/items/2026-1120-todo-test0007-upda
FOUND sheet_row=448 H=OK 52efc37 repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=52efc37 after=pushed to origin (master)
FOUND sheet_row=449 H=OK 558913e repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=52efc37 commit=558913e after=pushed to origin (master)
FOUND sheet_row=450 H=OK d5e0ce8 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=52efc37 commit=d5e0ce8 after=pushed to origin (master)
FOUND sheet_row=451 H=OK d5e0ce8 repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=d5e0ce8 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=452 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=d5e0ce8 after=uploaded synocam/synocam-release-test/runtime/items/2026-1120-todo-test0007-upda
FOUND sheet_row=453 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=d5e0ce8 after=uploaded synocam/synocam-release-test/runtime/RESUME.md to the NAS working tree
FOUND sheet_row=454 H=OK 7cb91b8 repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=7cb91b8 after=pushed to origin (master)
FOUND sheet_row=455 H=FAIL:ARGUMENT_INVALID repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=Refusing sync-upload-ahead: map.json is not valid JSON (fail-closed). parse error: 無法辨認逸出序列。 (15): [{"local":"C:\Users\Synology\.claude\tmp\credsec-20261124\am\STATE.md","remote":"asset-maintain/asset
  J=base=7cb91b8
FOUND sheet_row=456 H=OK 7266009 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=7cb91b8 commit=7266009 after=pushed to origin (master)
FOUND sheet_row=457 H=OK 7266009 repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=7266009 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=458 H=OK 26763ef repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=
  J=branch=master base=7266009 commit=26763ef after=uploaded asset-maintain/asset-maintenance/items/todo-credential-security-dsm-web
FOUND sheet_row=459 H=OK b9d10cd repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=26763ef commit=b9d10cd after=pushed to origin (master)
FOUND sheet_row=460 H=FAIL:SSH_FAILED repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=SSH step failed (exit 1): pull --rebase
  J=base=b9d10cd commit=ae08387 after=commit created in NAS working tree
FOUND sheet_row=461 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:unknown repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=upload-guard: refusing to overwrite 'asset-maintain/asset-maintenance/items/todo-credential-security-dsm-webapi-login-20261124/item.md': upstream could not be checked (fail-closed). cannot determine t
  J=base=b9d10cd
FOUND sheet_row=462 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=branch=master base=b9d10cd after=uploaded asset-maintain/asset-maintenance/items/todo-credential-security-dsm-web
FOUND sheet_row=463 H=OK 569cc50 repo=/home/jenkins/agent-workspace action=rebase-continue version=2.36.0
  I=
  J=branch=master commit=569cc50 after=pushed to origin (master)
FOUND sheet_row=464 H=OK 23e874f repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=569cc50 commit=23e874f after=pushed to origin (master)
FOUND sheet_row=465 H=OK 47afafd repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=23e874f commit=47afafd after=pushed to origin (master)
FOUND sheet_row=466 H=OK 087664e repo=/home/jenkins/agent-knowledge action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=385a2b5 commit=087664e after=pushed to origin (master)
FOUND sheet_row=467 H=OK 027bf00 repo=/home/jenkins/agent-knowledge action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=087664e commit=027bf00 after=pushed to origin (master)
FOUND sheet_row=468 H=OK 43083a1 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=47afafd commit=43083a1 after=pushed to origin (master)
FOUND sheet_row=469 H=OK 70dfef8 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=43083a1 commit=70dfef8 after=pushed to origin (master)
FOUND sheet_row=470 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=569cc50 after=uploaded synocam/synocam-release-test/runtime/items/2026-1120-todo-test0007-upda
FOUND sheet_row=471 H=OK 60ca4b9 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=70dfef8 commit=60ca4b9 after=pushed to origin (master)
FOUND sheet_row=472 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=569cc50 after=uploaded synocam/synocam-release-test/runtime/RESUME.md to the NAS working tree
FOUND sheet_row=473 H=OK a1a27c3 repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=a1a27c3 after=pushed to origin (master)
FOUND sheet_row=474 H=OK 4045ca7 repo=/home/jenkins/agent-knowledge action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=027bf00 commit=4045ca7 after=pushed to origin (master)
FOUND sheet_row=475 H=OK 4045ca7 repo=/home/jenkins/agent-knowledge action=merge-ff version=2.36.0
  I=
  J=branch=master commit=4045ca7 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=476 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=a1a27c3 after=uploaded synocam/synocam-release-test/runtime/items/2026-1120-todo-test0007-upda
FOUND sheet_row=477 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=a1a27c3 after=uploaded synocam/synocam-release-test/runtime/RESUME.md to the NAS working tree
FOUND sheet_row=478 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=a1a27c3 after=uploaded synocam/synocam-release-test/runtime/items/2026-1124-todo-dynamic-job-t
FOUND sheet_row=479 H=OK 9ee80a3 repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=9ee80a3 after=pushed to origin (master)
FOUND sheet_row=480 H=OK 9ee80a3 repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=9ee80a3
FOUND sheet_row=481 H=OK 1c9d950 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=9ee80a3 commit=1c9d950 after=pushed to origin (master)
FOUND sheet_row=482 H=OK 46fcddc repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=43083a1 commit=46fcddc after=pushed to origin (master)
FOUND sheet_row=483 H=OK 46fcddc repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=46fcddc after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=484 H=OK e03bcab repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=46fcddc commit=e03bcab after=pushed to origin (master)
FOUND sheet_row=485 H=OK e03bcab repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=e03bcab after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=486 H=OK 8b1450f repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=e03bcab commit=8b1450f after=pushed to origin (master)
FOUND sheet_row=487 H=OK 8b1450f repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=8b1450f after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=488 H=OK b3c6e73 repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=a408ca8 commit=b3c6e73 after=pushed to origin (master)
FOUND sheet_row=489 H=OK 5775390 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=bc86808 commit=5775390 after=pushed to origin (master)
FOUND sheet_row=490 H=OK b3c6e73 repo=/home/jenkins/agent-framework action=merge-ff version=2.36.0
  I=
  J=branch=master commit=b3c6e73
FOUND sheet_row=491 H=OK 5775390 repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=5775390 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=492 H=OK repo=/home/jenkins/agent-space-rumi action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261124-075348-clone after=pushed branch backup/pre-sync-20261124-075348-clone to origin (b1a8decede490d54e
FOUND sheet_row=493 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=8b1450f after=uploaded synocam/synocam-release-test/runtime/items/2026-1120-todo-test0007-upda
FOUND sheet_row=494 H=OK repo=/home/jenkins/agent-framework action=push-branch version=2.36.0
  I=
  J=branch=_sync-asset-archive-9dd15a5,backup/polluted-gswf-20261120,backup/pre-sync-20261102-110252,backup/pre-sync-20261102-140700,backup/pre-sync-20261103-015241,backup/pre-sync-20261103-063331,backup/pre-sync-20261105-164024,backup/pre-sync-20261109-111500,backup/pre-sync-20261123-144330-clone,other,side,target,up,wip/pycache-20261120 after=pushed branch wip/pycache-20261120 to origin (f586602fcdc50dbc551bf52787239c92ad
FOUND sheet_row=495 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=8b1450f after=uploaded synocam/synocam-release-test/runtime/RESUME.md to the NAS working tree
FOUND sheet_row=496 H=OK 1774e3a repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=1774e3a after=pushed to origin (master)
FOUND sheet_row=497 H=FAIL:ARGUMENT_INVALID repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=Refusing sync-upload-ahead: C:\tmp\devpack-map.json is not valid JSON (fail-closed). parse error: 無法辨認逸出序列。 (21): [
  J=base=1774e3a
FOUND sheet_row=498 H=OK be48610 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=1774e3a commit=be48610 after=pushed to origin (master)
FOUND sheet_row=499 H=OK repo=/home/jenkins/agent-space-rumi action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261118-180806-clone,backup/pre-sync-20261119-023042-clone,backup/pre-sync-20261119-051111-clone after=pushed branch backup/pre-sync-20261119-051111-clone to origin (caedd541a13c0db98
FOUND sheet_row=500 H=STALE_TAKEOVER:10206-DT-016:13620:d44042bb repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=
FOUND sheet_row=501 H=FAIL:ARGUMENT_INVALID repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=Refusing sync-upload-ahead: entry missing 'local' key: {"project/close-check-rumi/STATE.md":"C:/Users/Synology/.claude/agent-space-rumi/project/close-check-rumi/STATE.md","project/close-check-rumi/ite
  J=branch=master base=5775390
FOUND sheet_row=502 H=OK a05536e repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=5775390 commit=a05536e after=pushed to origin (master)
FOUND sheet_row=503 H=OK a05536e repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=a05536e after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=504 H=LOCK_TIMEOUT:10202-DT-005:11832:4da1f8de repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-005:11832:4da1f8de; AgeSec=449}
  J=base=be48610
FOUND sheet_row=505 H=LOCK_TIMEOUT:10202-DT-005:11832:4da1f8de repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-005:11832:4da1f8de; AgeSec=489}
  J=branch=master base=be48610
FOUND sheet_row=506 H=LOCK_TIMEOUT:10202-DT-005:11832:4da1f8de repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-005:11832:4da1f8de; AgeSec=545}
  J=
FOUND sheet_row=507 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=be48610 after=uploaded synocam/synocam-release-test/runtime/items/2026-1120-todo-test0007-upda
FOUND sheet_row=508 H=OK 5364f43 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=be48610 commit=5364f43 after=pushed to origin (master)
FOUND sheet_row=509 H=OK fb7fd14 repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=fb7fd14 after=pushed to origin (master)
FOUND sheet_row=510 H=OK fb7fd14 repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=fb7fd14
FOUND sheet_row=511 H=OK cfd2bfb repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=5364f43 commit=cfd2bfb after=pushed to origin (master)
FOUND sheet_row=512 H=FAIL:ARGUMENT_INVALID repo=/home/jenkins/agent-workspace action=nas-commit-native version=2.36.0
  I=-BranchName required. Example: -BranchName master
  J=
FOUND sheet_row=513 H=OK ecac82d repo=/home/jenkins/agent-workspace action=nas-commit-native version=2.36.0
  I=
  J=branch=master commit=ecac82d after=pushed to origin (master)
FOUND sheet_row=514 H=OK d2439ec repo=/home/jenkins/agent-workspace action=nas-commit-native version=2.36.0
  I=
  J=branch=master commit=d2439ec after=pushed to origin (master)
FOUND sheet_row=515 H=OK 451b2fd repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=
  J=branch=master commit=451b2fd after=uploaded 00-SNQ-wiki/inbox/session-20261124-171500-queue-status-ts12-close-check
FOUND sheet_row=516 H=OK 63ffe35 repo=/home/jenkins/agent-space-rumi action=write-commit version=2.36.0
  I=
  J=branch=master base=a05536e commit=63ffe35 after=uploaded project/close-check-rumi/memory/machines/10202-DT-007/_snapshot.txt to
FOUND sheet_row=517 H=OK 5b7f05a repo=/home/jenkins/agent-space-rumi action=write-commit version=2.36.0
  I=
  J=branch=master base=a05536e commit=5b7f05a after=uploaded project/close-check-rumi/memory/PLAN.md to the NAS working tree and com
FOUND sheet_row=518 H=OK repo=/home/jenkins/agent-framework action=retire-branch version=2.36.0
  I=
  J=branch=backup/polluted-gswf-20261120@7a07a22bcdc398f894550e2e0d9b36421808c610,other@b7096695e02737eddcede326f16e4a68f7a46589,side@e638919d541eaff5f2e5e055794d956d3ed7a8c2,target@b89a0c89c2e63fc0943f171fe0be91cb0bab4e70,up@500aa96c454d9ef180051d0e4bf0dae0718e97ff,wip/pycache-20261120@f586602fcdc50dbc551bf52787239c92add86429 after=deleted branch wip/pycache-20261120 (tip f586602fcdc50dbc551bf52787239c92add8642
FOUND sheet_row=519 H=OK repo=/home/jenkins/agent-space-rumi action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261118-180806-clone@acadeaca73539cdad17d7174c0189b2599fe88ec,backup/pre-sync-20261119-023042-clone@d1f4faa3ebd58793cb17eac6d8b98e3333bd0667,backup/pre-sync-20261119-051111-clone@caedd541a13c0db985f4d975f527e816f51c8798,backup/pre-sync-20261124-075348-clone@b1a8decede490d54e55faa93c7399103143529a8 after=deleted branch backup/pre-sync-20261124-075348-clone (tip b1a8decede490d54e55faa
FOUND sheet_row=520 H=OK repo=/home/jenkins/agent-framework action=bundle-branch version=2.36.0
  I=
  J=branch=_sync-asset-archive-9dd15a5@9dd15a5b2d85e524ec676823d6cfc280dbde2ec6,backup/pre-sync-20261102-110252@af4b1bea2a3226da1b7a349219a6279ca0e4114b,backup/pre-sync-20261102-140700@4f455e16cd95d9495b1aca60ca08245eac02a43d,backup/pre-sync-20261103-015241@f20bcab2400cf642fb735657e99cd787114089b6,backup/pre-sync-20261103-063331@06c0e37c93415543caf50116894f3db9fb627087,backup/pre-sync-20261105-164024@5187b873d3d3b0ecf1c0b9ce5a5f5dec792cb788,backup/pre-sync-20261109-111500@89cdd805bfe45367fc0dc63c1273812d5cc07b43,backup/pre-sync-20261123-144330-clone@df9c76674ac41f4c0beca6b78592482a67326a4a after=bundle /home/jenkins/git-bundles/agent-framework/backup__pre-sync-20261123-14433
FOUND sheet_row=521 H=OK repo=/home/jenkins/agent-framework action=retire-branch version=2.36.0
  I=
  J=branch=_sync-asset-archive-9dd15a5@9dd15a5b2d85e524ec676823d6cfc280dbde2ec6,backup/pre-sync-20261102-110252@af4b1bea2a3226da1b7a349219a6279ca0e4114b,backup/pre-sync-20261102-140700@4f455e16cd95d9495b1aca60ca08245eac02a43d,backup/pre-sync-20261103-015241@f20bcab2400cf642fb735657e99cd787114089b6,backup/pre-sync-20261103-063331@06c0e37c93415543caf50116894f3db9fb627087,backup/pre-sync-20261105-164024@5187b873d3d3b0ecf1c0b9ce5a5f5dec792cb788,backup/pre-sync-20261109-111500@89cdd805bfe45367fc0dc63c1273812d5cc07b43,backup/pre-sync-20261123-144330-clone@df9c76674ac41f4c0beca6b78592482a67326a4a after=deleted branch backup/pre-sync-20261123-144330-clone (tip df9c76674ac41f4c0beca6
FOUND sheet_row=522 H=OK b136da7 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=5b7f05a commit=b136da7 after=pushed to origin (master)
FOUND sheet_row=523 H=OK 02af867 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=b136da7 commit=02af867 after=pushed to origin (master)
FOUND sheet_row=524 H=OK 79dbc8d repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=02af867 commit=79dbc8d after=pushed to origin (master)
FOUND sheet_row=525 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:79dbc8d1 rumilu repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=upload-guard: refusing to overwrite 'project/todo-report/SPEC.md'. upstream changed this file since your base (02af867f2347e240497a831c631ecb330dad0bc7). Re-read it (read -Ref), reapply your edit on t
  J=base=02af867
FOUND sheet_row=526 H=OK 536817b repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=79dbc8d commit=536817b after=pushed to origin (master)
FOUND sheet_row=527 H=OK 00aff24 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=536817b commit=00aff24 after=pushed to origin (master)
FOUND sheet_row=528 H=OK 9b0777c repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=00aff24 commit=9b0777c after=pushed to origin (master)
FOUND sheet_row=529 H=OK a1c7a01 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=00aff24 commit=a1c7a01 after=pushed to origin (master)
FOUND sheet_row=530 H=OK 158387f repo=/home/jenkins/agent-knowledge action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=4045ca7 commit=158387f after=pushed to origin (master)
FOUND sheet_row=531 H=OK 7ec9e70 repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=7ec9e70 after=pushed to origin (master)
FOUND sheet_row=532 H=OK de2a1ac repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=7ec9e70 commit=de2a1ac after=pushed to origin (master)
FOUND sheet_row=533 H=OK f1fa6f1 repo=/home/jenkins/agent-knowledge action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=4045ca7 commit=f1fa6f1 after=pushed to origin (master)
FOUND sheet_row=534 H=OTHER:PARTIAL PUSH_FAILED_COMMIT_KEPT repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=6718af6 after=commit created in NAS working tree
FOUND sheet_row=535 H=OK 9724d36 repo=/home/jenkins/agent-knowledge action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=4045ca7 commit=9724d36 after=pushed to origin (master)
FOUND sheet_row=536 H=OK b18f5ef repo=/home/jenkins/agent-workspace action=nas-commit-native version=2.36.0
  I=
  J=branch=master commit=b18f5ef after=pushed to origin (master)
FOUND sheet_row=537 H=OK 9724d36 repo=/home/jenkins/agent-knowledge action=sync-local-clone version=2.36.0
  I=
  J=branch=master commit=9724d36 after=reset the local clone from 5204c8c21414b29488199cac928fc17e160118ae to 9724d366f
FOUND sheet_row=538 H=OK 39b1aae repo=/home/jenkins/agent-workspace action=nas-commit-native version=2.36.0
  I=
  J=branch=master commit=39b1aae after=pushed to origin (master)
FOUND sheet_row=539 H=OK 0de8328 repo=/home/jenkins/agent-knowledge action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=f1fa6f1 commit=0de8328 after=pushed to origin (master)
FOUND sheet_row=540 H=OK b6430d7 repo=/home/jenkins/agent-knowledge action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=9724d36 commit=b6430d7 after=pushed to origin (master)
FOUND sheet_row=541 H=OK b6430d7 repo=/home/jenkins/agent-knowledge action=sync-local-clone version=2.36.0
  I=
  J=branch=master commit=b6430d7 after=reset the local clone from 05d4581e3c1aec7c71962224eca5a5bb8054a5c8 to b6430d744
FOUND sheet_row=542 H=OK b18e76f repo=/home/jenkins/agent-knowledge action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=0de8328 commit=b18e76f after=pushed to origin (master)
FOUND sheet_row=543 H=FAIL:ARGUMENT_INVALID repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=-Paths required: name the file(s) this call commits (comma separated, relative to the repo root). Without -Paths nothing is staged or committed.
  J=
FOUND sheet_row=544 H=OK a1fa660 repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=a1fa660 after=pushed to origin (master)
FOUND sheet_row=545 H=OK df389b2 repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=df389b2 after=pushed to origin (master)
FOUND sheet_row=546 H=OK e9c9e0c repo=/home/jenkins/agent-knowledge action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=b6430d7 commit=e9c9e0c after=pushed to origin (master)
FOUND sheet_row=547 H=OK e9c9e0c repo=/home/jenkins/agent-knowledge action=sync-local-clone version=2.36.0
  I=
  J=branch=master commit=e9c9e0c after=reset the local clone from 36cf5fa0747c4da6d72f5a5f25bbb1d4bd2aa2a3 to e9c9e0c1c
FOUND sheet_row=548 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=df389b2 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-acc2-cc-legal-bitrat
FOUND sheet_row=549 H=OK 972f591 repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=972f591 after=pushed to origin (master)
FOUND sheet_row=550 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-acc2-cc-legal-bitrat
FOUND sheet_row=551 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=972f591 after=uploaded synocam/synocam-web-ui-autotest/STATE.md to the NAS working tree (not c
FOUND sheet_row=552 H=OK repo=/home/jenkins/agent-workspace action=remove version=2.35.0
  I=
  J=after=removed synocam/synocam-web-ui-autotest/runtime/items/todo-acc2-cc-legal-bitrate
FOUND sheet_row=553 H=OK 941c087 repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=941c087 after=pushed to origin (master)
FOUND sheet_row=554 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=941c087 after=uploaded synocam/synocam-web-ui-autotest/STATE.md to the NAS working tree (not c
FOUND sheet_row=555 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=941c087 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-test0037-adopt-test0
FOUND sheet_row=556 H=OK 901e6d0 repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=901e6d0 after=pushed to origin (master)
FOUND sheet_row=557 H=FAIL:ACTION_FAILED repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=路徑中有不合法的字元。
  J=
FOUND sheet_row=558 H=FAIL:ARGUMENT_INVALID repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=Illegal characters in path.
  J=
FOUND sheet_row=559 H=FAIL:ARGUMENT_INVALID repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=Illegal characters in path.
  J=
FOUND sheet_row=560 H=FAIL:ARGUMENT_INVALID repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=Illegal characters in path.
  J=
FOUND sheet_row=561 H=FAIL:ARGUMENT_INVALID repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=Illegal characters in path.
  J=
FOUND sheet_row=562 H=FAIL:ARGUMENT_INVALID repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=Illegal characters in path.
  J=
FOUND sheet_row=563 H=FAIL:ARGUMENT_INVALID repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=Illegal characters in path.
  J=
FOUND sheet_row=564 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-cc-legal-bitrate-tab
FOUND sheet_row=565 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=901e6d0 after=uploaded synocam/synocam-release-test/runtime/items/2026-1125-todo-jenkins-next-
FOUND sheet_row=566 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=901e6d0 after=uploaded synocam/synocam-web-ui-autotest/STATE.md to the NAS working tree (not c
FOUND sheet_row=567 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=901e6d0 after=uploaded synocam/synocam-release-test/runtime/items/2026-1125-todo-svs-semaphore
FOUND sheet_row=568 H=OK repo=/home/jenkins/agent-workspace action=remove version=2.35.0
  I=
  J=after=removed synocam/synocam-web-ui-autotest/runtime/items/todo-acc2-cc-legal-bitrate
FOUND sheet_row=569 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=901e6d0 after=uploaded synocam/synocam-release-test/runtime/RESUME.md to the NAS working tree
FOUND sheet_row=570 H=FAIL:BASELINE_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=Refusing to write synocam/synocam-web-ui-autotest/runtime/archive/done-acc2-cc-legal-bitrate-table-missing/item.md : sidecar exists but remote file is gone.
  J=
FOUND sheet_row=571 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=901e6d0 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-jenkins-next-version
FOUND sheet_row=572 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=901e6d0 after=uploaded synocam/synocam-web-ui-autotest/STATE.md to the NAS working tree (not c
FOUND sheet_row=573 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=after=uploaded synocam/synocam-web-ui-autotest/runtime/archive/done-acc2-cc-legal-bitr
FOUND sheet_row=574 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=901e6d0 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-test0037-adopt-test0
FOUND sheet_row=575 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=after=uploaded synocam/synocam-web-ui-autotest/runtime/archive/done-acc2-cc-legal-bitr
FOUND sheet_row=576 H=FAIL:NOISE_REFUSED repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=publish refused: working tree has changes outside -Paths scope.
  J=
FOUND sheet_row=577 H=OK a3ac65d repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=a3ac65d after=pushed to origin (master)
FOUND sheet_row=578 H=OK 9fd391b repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=a3ac65d commit=9fd391b after=pushed to origin (master)
FOUND sheet_row=579 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=-LocalFile not found: C:\AI_cowork\_pr_cc2\stage\evidence$f
  J=
FOUND sheet_row=580 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=-LocalFile not found: C:\AI_cowork\_pr_cc2\stage\evidence$f
  J=
FOUND sheet_row=581 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=-LocalFile not found: C:\AI_cowork\_pr_cc2\stage\evidence$f
  J=
FOUND sheet_row=582 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=-LocalFile not found: C:\AI_cowork\_pr_cc2\stage\evidence$f
  J=
FOUND sheet_row=583 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=-LocalFile not found: C:\AI_cowork\_pr_cc2\stage\evidence$f
  J=
FOUND sheet_row=584 H=OK ffe1c1c repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=b3c6e73 commit=ffe1c1c after=pushed to origin (master)
FOUND sheet_row=585 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=after=uploaded synocam/synocam-web-ui-autotest/runtime/archive/done-acc2-cc-legal-bitr
FOUND sheet_row=586 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=-LocalFile not found: C:\AI_cowork\_pr_cc2\stage\evidence$f
  J=
FOUND sheet_row=587 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=-LocalFile not found: C:\AI_cowork\_pr_cc2\stage\evidence$f
  J=
FOUND sheet_row=588 H=OK ffe1c1c repo=/home/jenkins/agent-framework action=merge-ff version=2.36.0
  I=
  J=branch=master commit=ffe1c1c after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=589 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=-LocalFile not found: C:\AI_cowork\_pr_cc2\stage\evidence$f
  J=
FOUND sheet_row=590 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:9fd391b0 c repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=upload-guard: refusing to overwrite 'asset-maintain/asset-maintenance/items/todo-initiative-add-to-agent-knowledge-behaviors-20261123/item.md'. upstream changed this file since your base (a3ac65d2147f
  J=base=a3ac65d
FOUND sheet_row=591 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=-LocalFile not found: C:\AI_cowork\_pr_cc2\stage\evidence$f
  J=
FOUND sheet_row=592 H=OK 314584c repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=a1c7a01 commit=314584c after=pushed to origin (master)
FOUND sheet_row=593 H=OK 314584c repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=314584c after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=594 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=after=uploaded synocam/synocam-web-ui-autotest/runtime/archive/done-acc2-cc-legal-bitr
FOUND sheet_row=595 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=a3ac65d after=uploaded synocam/synocam-release-test/runtime/items/2026-1125-todo-svs-semaphore
FOUND sheet_row=596 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=after=uploaded synocam/synocam-web-ui-autotest/runtime/archive/done-acc2-cc-legal-bitr
FOUND sheet_row=597 H=OTHER:PARTIAL PUSH_FAILED_COMMIT_KEPT repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=801a9af after=commit created in NAS working tree
FOUND sheet_row=598 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:9fd391b0 c repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=upload-guard: refusing to overwrite 'asset-maintain/asset-maintenance/items/todo-initiative-add-to-agent-knowledge-behaviors-20261123/item.md'. upstream changed this file since your base (a3ac65d2147f
  J=base=a3ac65d
FOUND sheet_row=599 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=after=uploaded synocam/synocam-web-ui-autotest/runtime/archive/done-acc2-cc-legal-bitr
FOUND sheet_row=600 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=after=uploaded synocam/synocam-web-ui-autotest/runtime/archive/done-acc2-cc-legal-bitr
FOUND sheet_row=601 H=FAIL:ARGUMENT_INVALID repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=merge-ff refused: the NAS main tree has uncommitted changes:
  J=branch=origin/master
FOUND sheet_row=602 H=OK 4ee1b6b repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=4ee1b6b after=pushed to origin (master)
FOUND sheet_row=603 H=FAIL:DIVERGED_DIRTY_WORKTREE repo=/home/jenkins/agent-workspace action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-workspace (master) precheck failed
  J=git-sync-upload-ahead: agent-workspace (master) has diverged -- origin/master is not an ancestor of HEAD, and the local working tree is dirty ( M asset-maintain/agent-workspace-maintain/delegate/todo-deployed-copy-orphan-detection-20261019-split-2/input/lines.tsv, M asset-maintain/agent-workspace-maintain/delegate/todo-deployed-copy-orphan-detection-20261019-split-2/task.md, M asset-maintain/agent-workspace-maintain/delegate/todo-deployed-copy-orphan-detection-20261019-split/out/split.tsv, M asset-maintain/agent-workspace-maintain/delegate/todo-deployed-copy-orphan-detection-20261019-split/prl-run.log, M asset-maintain/agent-workspace-maintain/delegate/todo-deployed-copy-orphan-detection-20261019-split/review.tsv, M asset-maintain/agent-workspace-maintain/items/todo-deployed-copy-orphan-detection-20261019/item.md, ?? asset-maintain/agent-workspace-maintain/delegate/todo-deployed-copy-orphan-detection-20261019-split-2/out/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-deploy
FOUND sheet_row=604 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=4ee1b6b after=uploaded synocam/synocam-web-ui-autotest/STATE.md to the NAS working tree (not c
FOUND sheet_row=605 H=OK 8b5c42b repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=4ee1b6b commit=8b5c42b after=pushed to origin (master)
FOUND sheet_row=606 H=OK 577838f repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=577838f after=pushed to origin (master)
FOUND sheet_row=607 H=FAIL:DIVERGED_REBASE_CONFLICT repo=/home/jenkins/agent-workspace action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-workspace (master) precheck failed
  J=git-sync-upload-ahead: agent-workspace (master) has diverged and rebasing the local commits onto origin/master conflicted; the rebase was aborted and the local branch is unchanged. Nothing was uploaded. Merge origin/master into the local branch yourself (git merge origin/master), resolve it, then retry.
FOUND sheet_row=608 H=OK f5163b6 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=577838f commit=f5163b6 after=pushed to origin (master)
FOUND sheet_row=609 H=OK f5163b6 repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=f5163b6 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=610 H=OK 0d627c9 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=f5163b6 commit=0d627c9 after=pushed to origin (master)
FOUND sheet_row=611 H=OK e0e36d3 repo=/home/jenkins/agent-knowledge action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=e9c9e0c commit=e0e36d3 after=pushed to origin (master)
FOUND sheet_row=612 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:0d627c98 c repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=upload-guard: refusing to overwrite 'synocam/synocam-web-ui-autotest/runtime/items/todo-acc2-bc800z-0058-ssh-banner.md'. the file exists upstream and no -BaseCommit was given. Declare the commit you e
  J=
FOUND sheet_row=613 H=OK f5163b6 repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=commit=f5163b6
FOUND sheet_row=614 H=OK e0e36d3 repo=/home/jenkins/agent-knowledge action=sync-upload-ahead version=2.36.0
  I=
  J=base=e9c9e0c commit=e0e36d3 after=uploaded behaviors/initiative/tests/self/skill-shape.ps1
FOUND sheet_row=615 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=f5163b6 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-acc2-bc800z-0058-ssh
FOUND sheet_row=616 H=OK 84c00f2 repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=84c00f2 after=pushed to origin (master)
FOUND sheet_row=617 H=OK f513a04 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=84c00f2 commit=f513a04 after=pushed to origin (master)
FOUND sheet_row=618 H=OK ecf4410 repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=ffe1c1c commit=ecf4410 after=pushed to origin (master)
FOUND sheet_row=619 H=OK ecf4410 repo=/home/jenkins/agent-framework action=merge-ff version=2.36.0
  I=
  J=branch=master commit=ecf4410 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=620 H=OK e0e36d3 repo=/home/jenkins/agent-knowledge action=sync-local-clone version=2.36.0
  I=
  J=branch=master commit=e0e36d3 after=reset the local clone from e0e36d33e50a90cd1d766052e4638aa04f8a4ec4 to e0e36d33e
FOUND sheet_row=621 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:f513a048 c repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=upload-guard: refusing to overwrite 'asset-maintain/asset-maintenance/items/todo-initiative-add-to-agent-knowledge-behaviors-20261123/item.md'. upstream changed this file since your base (84c00f28e389
  J=base=84c00f2
FOUND sheet_row=622 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:f513a048 c repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=upload-guard: refusing to overwrite 'asset-maintain/asset-maintenance/items/todo-initiative-add-to-agent-knowledge-behaviors-20261123/item.md'. upstream changed this file since your base (84c00f28e389
  J=base=84c00f2
FOUND sheet_row=623 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:f513a048 c repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=upload-guard: refusing to overwrite 'asset-maintain/asset-maintenance/items/todo-initiative-add-to-agent-knowledge-behaviors-20261123/item.md'. upstream changed this file since your base (84c00f28e389
  J=base=84c00f2
FOUND sheet_row=624 H=OK f513a04 repo=/home/jenkins/agent-workspace action=sync-local-clone version=2.36.0
  I=
  J=branch=master commit=f513a04 after=reset the local clone from 868a18395de3c5d251fd6142aba6c852fbca92b5 to f513a0487
FOUND sheet_row=625 H=OK 6fc9bb2 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=f513a04 commit=6fc9bb2 after=pushed to origin (master)
FOUND sheet_row=626 H=OK 6fc9bb2 repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=6fc9bb2 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=627 H=OK da1f47a repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=6fc9bb2 commit=da1f47a after=pushed to origin (master)
FOUND sheet_row=628 H=OK da1f47a repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=da1f47a after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=629 H=OK repo=/home/jenkins/agent-workspace action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261125-081942-clone after=pushed branch backup/pre-sync-20261125-081942-clone to origin (0edb00648de593bbc
FOUND sheet_row=630 H=OK repo=/home/jenkins/agent-workspace action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261123-064350 after=pushed branch backup/pre-sync-20261123-064350 to origin (e8e76f48ecf48b0c7ced2f4
FOUND sheet_row=631 H=OK repo=/home/jenkins/agent-workspace action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261123-064350@e8e76f48ecf48b0c7ced2f4d7256b4df77fb4f1f after=deleted branch backup/pre-sync-20261123-064350 (tip e8e76f48ecf48b0c7ced2f4d7256
FOUND sheet_row=632 H=STALE_TAKEOVER:10206-DT-016:8672:c0477037 repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=
FOUND sheet_row=633 H=OK; SHEET_DOWN repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=synoagentcli exit 1: {"success":false,"error":{"code":"COMMAND_FAILED","message":"[OfficeSpreadsheet] data request failed: GET https://sheetapi.synology.inc/spreadsheets/16hxfbz5j4kWqgimnzrCbcQAGCzTOn
  J=base=84c00f2 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-acc2-bc800z-0058-ssh
FOUND sheet_row=634 H=LOCK_TIMEOUT:10206-DT-016:12036:bd197d84 repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:12036:bd197d84; AgeSec=119}
  J=
FOUND sheet_row=635 H=OK 330e572 repo=/home/jenkins/agent-knowledge action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=b18e76f commit=330e572 after=pushed to origin (master)
FOUND sheet_row=636 H=OK e1020cd repo=/home/jenkins/agent-knowledge action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=330e572 commit=e1020cd after=pushed to origin (master)
FOUND sheet_row=637 H=OK dacd1b7 repo=/home/jenkins/agent-knowledge action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=e1020cd commit=dacd1b7 after=pushed to origin (master)
FOUND sheet_row=638 H=OK f2e759c repo=/home/jenkins/agent-knowledge action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=dacd1b7 commit=f2e759c after=pushed to origin (master)
FOUND sheet_row=639 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=84c00f2 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-acc2-bc800z-0058-ssh
FOUND sheet_row=640 H=OK repo=/home/jenkins/agent-workspace action=snapshot-backup version=2.36.0
  I=
  J=branch=backup/pre-sync-20261125-125332 after=aligned the NAS tree to HEAD da1f47ab6464678c2fd5a7a7c92fd7887db08d46 (reset --h
FOUND sheet_row=641 H=OK da1f47a repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=commit=da1f47a
FOUND sheet_row=642 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=da1f47a after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-acc2-bc800z-0058-ssh
FOUND sheet_row=643 H=OK 651564a repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=651564a after=pushed to origin (master)
FOUND sheet_row=644 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=651564a after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-acc2-bc800z-0058-ssh
FOUND sheet_row=645 H=OK fb38048 repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=fb38048 after=pushed to origin (master)
FOUND sheet_row=646 H=FAIL:ACTION_FAILED repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=找不到路徑 'C:\Users\Synology\.claude\tmp\apr-ts-20261125\asset-maintain\token-saving\delegate\todo-delegate-check-sh-crlf-on-windows-clone-blocks-mac-worker-20261110-split-c1-i\input\items\todo-delegate-c
  J=base=fb38048 after=uploaded asset-maintain/token-saving/delegate/todo-delegate-check-sh-crlf-on-win
FOUND sheet_row=647 H=OK 6925c2c repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=ecf4410 commit=6925c2c after=pushed to origin (master)
FOUND sheet_row=648 H=OK 6925c2c repo=/home/jenkins/agent-framework action=merge-ff version=2.36.0
  I=
  J=branch=master commit=6925c2c after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=649 H=OK 1d8a57f repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=fb38048 commit=1d8a57f after=pushed to origin (master)
FOUND sheet_row=650 H=STALE_TAKEOVER:10401-DT-010:15252:57e1b256 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=
FOUND sheet_row=651 H=LOCK_TIMEOUT:10202-DT-007:11140:540a506f repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-007:11140:540a506f; AgeSec=111}
  J=branch=origin/master
FOUND sheet_row=652 H=FAIL:MAIN_TREE_NOT_FAST_FORWARDED repo=/home/jenkins/agent-workspace action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-workspace (master) local alignment failed
  J=git-sync-upload-ahead: upload to NAS succeeded, but main-tree-not-fast-forwarded -- MAIN TREE LAGS UPSTREAM (fb38048d3bc070599f169d9b4336d828f30aec25 is behind the real upstream tip 1d8a57f463a6383e9008eac12a1a8452be9e5235) and the backend refused merge-ff -BranchName origin/master, so the NAS main tree could not be caught up. Resolve what the refusal names (for example another session's uncommitted tracked files on the NAS main tree), then retry. Refusal: synology-git-backend failed (exit 2): FAIL: lock timeout -- the remote mutex is held by 10202-DT-007:11140:540a506f (age 111s). | {"status":"BLOCKED","code":"LOCK_TIMEOUT","repo":"rumi725p.synology.me:/home/jenkins/agent-workspace","branch":"origin/master","action":"merge-ff","requested_paths":[],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"wait for the lock holder to finish (or for the lock to go stale), then re-run; raise -LockTimeoutSec if the holder is
FOUND sheet_row=653 H=LOCK_TIMEOUT:10202-DT-007:11140:540a506f repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-007:11140:540a506f; AgeSec=303}
  J=branch=origin/master
FOUND sheet_row=654 H=FAIL:MAIN_TREE_NOT_FAST_FORWARDED repo=/home/jenkins/agent-workspace action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-workspace (master) precheck failed
  J=git-sync-upload-ahead: main-tree-not-fast-forwarded -- MAIN TREE LAGS UPSTREAM (fb38048d3bc070599f169d9b4336d828f30aec25 is behind the real upstream tip 1d8a57f463a6383e9008eac12a1a8452be9e5235) and the backend refused merge-ff -BranchName origin/master, so the NAS main tree could not be caught up. Resolve what the refusal names (for example another session's uncommitted tracked files on the NAS main tree), then retry. Refusal: synology-git-backend failed (exit 2): FAIL: lock timeout -- the remote mutex is held by 10202-DT-007:11140:540a506f (age 303s). | {"status":"BLOCKED","code":"LOCK_TIMEOUT","repo":"rumi725p.synology.me:/home/jenkins/agent-workspace","branch":"origin/master","action":"merge-ff","requested_paths":[],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"wait for the lock holder to finish (or for the lock to go stale), then re-run; raise -LockTimeoutSec if the holder is slow"} Nothing was uploaded;
FOUND sheet_row=655 H=LOCK_TIMEOUT:10202-DT-007:11140:540a506f repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-007:11140:540a506f; AgeSec=415}
  J=branch=origin/master
FOUND sheet_row=656 H=FAIL:MAIN_TREE_NOT_FAST_FORWARDED repo=/home/jenkins/agent-workspace action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-workspace (master) precheck failed
  J=git-sync-upload-ahead: main-tree-not-fast-forwarded -- MAIN TREE LAGS UPSTREAM (fb38048d3bc070599f169d9b4336d828f30aec25 is behind the real upstream tip 1d8a57f463a6383e9008eac12a1a8452be9e5235) and the backend refused merge-ff -BranchName origin/master, so the NAS main tree could not be caught up. Resolve what the refusal names (for example another session's uncommitted tracked files on the NAS main tree), then retry. Refusal: synology-git-backend failed (exit 2): FAIL: lock timeout -- the remote mutex is held by 10202-DT-007:11140:540a506f (age 415s). | {"status":"BLOCKED","code":"LOCK_TIMEOUT","repo":"rumi725p.synology.me:/home/jenkins/agent-workspace","branch":"origin/master","action":"merge-ff","requested_paths":[],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"wait for the lock holder to finish (or for the lock to go stale), then re-run; raise -LockTimeoutSec if the holder is slow"} Nothing was uploaded;
FOUND sheet_row=657 H=LOCK_TIMEOUT:10202-DT-007:11140:540a506f repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-007:11140:540a506f; AgeSec=567}
  J=branch=origin/master
FOUND sheet_row=658 H=FAIL:MAIN_TREE_NOT_FAST_FORWARDED repo=/home/jenkins/agent-workspace action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-workspace (master) precheck failed
  J=git-sync-upload-ahead: main-tree-not-fast-forwarded -- MAIN TREE LAGS UPSTREAM (fb38048d3bc070599f169d9b4336d828f30aec25 is behind the real upstream tip 1d8a57f463a6383e9008eac12a1a8452be9e5235) and the backend refused merge-ff -BranchName origin/master, so the NAS main tree could not be caught up. Resolve what the refusal names (for example another session's uncommitted tracked files on the NAS main tree), then retry. Refusal: synology-git-backend failed (exit 2): FAIL: lock timeout -- the remote mutex is held by 10202-DT-007:11140:540a506f (age 567s). | {"status":"BLOCKED","code":"LOCK_TIMEOUT","repo":"rumi725p.synology.me:/home/jenkins/agent-workspace","branch":"origin/master","action":"merge-ff","requested_paths":[],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"wait for the lock holder to finish (or for the lock to go stale), then re-run; raise -LockTimeoutSec if the holder is slow"} Nothing was uploaded;
FOUND sheet_row=659 H=OK 1d8a57f repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=1d8a57f after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=660 H=FAIL:DIVERGED_REBASE_CONFLICT repo=/home/jenkins/agent-workspace action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-workspace (master) precheck failed
  J=git-sync-upload-ahead: agent-workspace (master) has diverged and rebasing the local commits onto origin/master conflicted; the rebase was aborted and the local branch is unchanged. Nothing was uploaded. Merge origin/master into the local branch yourself (git merge origin/master), resolve it, then retry.
FOUND sheet_row=661 H=FAIL:ARGUMENT_INVALID repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=Refusing sync-upload-ahead: entry missing 'local' key:
  J=base=1d8a57f
FOUND sheet_row=662 H=OK 0eea717 repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=6925c2c commit=0eea717 after=pushed to origin (master)
FOUND sheet_row=663 H=OK 0eea717 repo=/home/jenkins/agent-framework action=merge-ff version=2.36.0
  I=
  J=branch=master commit=0eea717 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=664 H=OK d72cf27 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=1d8a57f commit=d72cf27 after=pushed to origin (master)
FOUND sheet_row=665 H=OK d72cf27 repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=d72cf27 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=666 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:d72cf271 c; STOLEN:10401-DT-010:15252:57e1b256 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=upload-guard: refusing to overwrite 'asset-maintain/token-saving/delegate/todo-readme-goal-missing-worker-autonomy-split-8-3/ctx/archive/done-collect-leaves-stale-state-tracker-lines-20261029/item.md'
  J=base=fb38048
FOUND sheet_row=667 H=STALE_TAKEOVER:10401-DT-010:14244:b1ce1140 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=
FOUND sheet_row=668 H=LOCK_TIMEOUT:10202-DT-007:2768:5faaf948 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-007:2768:5faaf948; AgeSec=134}
  J=base=d72cf27
FOUND sheet_row=669 H=LOCK_TIMEOUT:10202-DT-007:2768:5faaf948 repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-007:2768:5faaf948; AgeSec=157}
  J=base=fb38048
FOUND sheet_row=670 H=LOCK_TIMEOUT:10202-DT-007:2768:5faaf948 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-007:2768:5faaf948; AgeSec=235}
  J=base=d72cf27
FOUND sheet_row=671 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=fb38048 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-acc2-bc800z-0058-ssh
FOUND sheet_row=672 H=LOCK_TIMEOUT:10202-DT-007:2768:5faaf948 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-007:2768:5faaf948; AgeSec=344}
  J=base=d72cf27
FOUND sheet_row=673 H=LOCK_TIMEOUT:10202-DT-007:2768:5faaf948 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-007:2768:5faaf948; AgeSec=502}
  J=base=d72cf27
FOUND sheet_row=674 H=OK 31c0ad7 repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=0eea717 commit=31c0ad7 after=pushed to origin (master)
FOUND sheet_row=675 H=OK 31c0ad7 repo=/home/jenkins/agent-framework action=merge-ff version=2.36.0
  I=
  J=branch=master commit=31c0ad7 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=676 H=OK a2c014d repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=d72cf27 commit=a2c014d after=pushed to origin (master)
FOUND sheet_row=677 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:d72cf271 c; STOLEN:10401-DT-010:14244:b1ce1140 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=upload-guard: refusing to overwrite 'asset-maintain/token-saving/delegate/todo-idle-improve-2-correction-dataset-bench-20261103-split-2/out/split.tsv': upstream could not be checked (fail-closed). fet
  J=base=fb38048
FOUND sheet_row=678 H=FAIL:NOISE_REFUSED repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=publish refused: working tree has changes outside -Paths scope.
  J=
FOUND sheet_row=679 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=merge-ff refused: the NAS main tree has uncommitted changes:
  J=branch=origin/master
FOUND sheet_row=680 H=FAIL:MAIN_TREE_NOT_FAST_FORWARDED repo=/home/jenkins/agent-workspace action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-workspace (master) local alignment failed
  J=git-sync-upload-ahead: upload to NAS succeeded, but main-tree-not-fast-forwarded -- MAIN TREE LAGS UPSTREAM (d72cf271def38ee9c18c95823177f43bef4bc211 is behind the real upstream tip a2c014d68f6e1b168f8946ab61fd55328d467e70) and the backend refused merge-ff -BranchName origin/master, so the NAS main tree could not be caught up. Resolve what the refusal names (for example another session's uncommitted tracked files on the NAS main tree), then retry. Refusal: synology-git-backend failed (exit 2): FAIL: merge-ff refused: the NAS main tree has uncommitted changes: | merge-ff refused: the NAS main tree has uncommitted changes: M synocam/synocam-web-ui-autotest/runtime/items/todo-acc2-bc800z-0058-ssh-banner.md | {"status":"BLOCKED","code":"PRECONDITION_REFUSED","repo":"rumi725p.synology.me:/home/jenkins/agent-workspace","branch":"origin/master","action":"merge-ff","requested_paths":[],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_
FOUND sheet_row=681 H=OK e238873 repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=e238873 after=pushed to origin (master)
FOUND sheet_row=682 H=FAIL:DIVERGED_DIRTY_WORKTREE repo=/home/jenkins/agent-workspace action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-workspace (master) precheck failed
  J=git-sync-upload-ahead: agent-workspace (master) has diverged -- origin/master is not an ancestor of HEAD, and the local working tree is dirty ( M asset-maintain/agent-workspace-maintain/items/todo-agent-knowledge-skill-hook-command-update-handling-20261123/item.md), so the local commits cannot be rebased onto origin/master. Nothing was uploaded. Clean the working tree, or merge origin/master into the local branch first (git merge), then retry.
FOUND sheet_row=683 H=OK 2832983 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=fb38048 commit=2832983 after=pushed to origin (master)
FOUND sheet_row=684 H=FAIL:DIVERGED_DIRTY_WORKTREE repo=/home/jenkins/agent-workspace action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-workspace (master) precheck failed
  J=git-sync-upload-ahead: agent-workspace (master) has diverged -- origin/master is not an ancestor of HEAD, and the local working tree is dirty ( M asset-maintain/agent-workspace-maintain/items/todo-agent-knowledge-skill-hook-command-update-handling-20261123/item.md), so the local commits cannot be rebased onto origin/master. Nothing was uploaded. Clean the working tree, or merge origin/master into the local branch first (git merge), then retry.
FOUND sheet_row=685 H=OK 2832983 repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=2832983 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=686 H=OK 8079bc7 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=fb38048 commit=8079bc7 after=pushed to origin (master)
FOUND sheet_row=687 H=FAIL:DIVERGED_DIRTY_WORKTREE repo=/home/jenkins/agent-workspace action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-workspace (master) precheck failed
  J=git-sync-upload-ahead: agent-workspace (master) has diverged -- origin/master is not an ancestor of HEAD, and the local working tree is dirty ( M asset-maintain/agent-workspace-maintain/items/todo-agent-knowledge-skill-hook-command-update-handling-20261123/item.md), so the local commits cannot be rebased onto origin/master. Nothing was uploaded. Clean the working tree, or merge origin/master into the local branch first (git merge), then retry.
FOUND sheet_row=688 H=OK c89680a repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=31c0ad7 commit=c89680a after=pushed to origin (master)
FOUND sheet_row=689 H=OK c89680a repo=/home/jenkins/agent-framework action=merge-ff version=2.36.0
  I=
  J=branch=master commit=c89680a after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=690 H=FAIL:DIVERGED_DIRTY_WORKTREE repo=/home/jenkins/agent-workspace action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-workspace (master) precheck failed
  J=git-sync-upload-ahead: agent-workspace (master) has diverged -- origin/master is not an ancestor of HEAD, and the local working tree is dirty ( M asset-maintain/agent-workspace-maintain/items/todo-agent-knowledge-skill-hook-command-update-handling-20261123/item.md), so the local commits cannot be rebased onto origin/master. Nothing was uploaded. Clean the working tree, or merge origin/master into the local branch first (git merge), then retry.
FOUND sheet_row=691 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=2832983 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-acc2-bc800z-0058-ssh
FOUND sheet_row=692 H=FAIL:DIVERGED_DIRTY_WORKTREE repo=/home/jenkins/agent-workspace action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-workspace (master) precheck failed
  J=git-sync-upload-ahead: agent-workspace (master) has diverged -- origin/master is not an ancestor of HEAD, and the local working tree is dirty ( M asset-maintain/agent-workspace-maintain/items/todo-agent-knowledge-skill-hook-command-update-handling-20261123/item.md), so the local commits cannot be rebased onto origin/master. Nothing was uploaded. Clean the working tree, or merge origin/master into the local branch first (git merge), then retry.
FOUND sheet_row=693 H=LOCK_TIMEOUT:10202-DT-007:4124:1fb88d9e repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-007:4124:1fb88d9e; AgeSec=394}
  J=base=2832983
FOUND sheet_row=694 H=LOCK_TIMEOUT:10202-DT-007:4124:1fb88d9e repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-007:4124:1fb88d9e; AgeSec=498}
  J=base=2832983
FOUND sheet_row=695 H=LOCK_TIMEOUT:10202-DT-007:4124:1fb88d9e repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-007:4124:1fb88d9e; AgeSec=605}
  J=base=2832983
FOUND sheet_row=696 H=OK cb3df1e repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=fb38048 commit=cb3df1e after=pushed to origin (master)
FOUND sheet_row=697 H=OK b613392 repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=b613392 after=pushed to origin (master)
FOUND sheet_row=698 H=LOCK_TIMEOUT:10202-DT-007:4124:92b6e551 repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-007:4124:92b6e551; AgeSec=139}
  J=branch=origin/master
FOUND sheet_row=699 H=FAIL:MAIN_TREE_NOT_FAST_FORWARDED repo=/home/jenkins/agent-workspace action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-workspace (master) precheck failed
  J=git-sync-upload-ahead: main-tree-not-fast-forwarded -- MAIN TREE LAGS UPSTREAM (2832983155a44b83022ab7d19e21842d0711af67 is behind the real upstream tip 8079bc79fb18da011bf2a1861b0aa8d981f3beaa) and the backend refused merge-ff -BranchName origin/master, so the NAS main tree could not be caught up. Resolve what the refusal names (for example another session's uncommitted tracked files on the NAS main tree), then retry. Refusal: synology-git-backend failed (exit 2): FAIL: lock timeout -- the remote mutex is held by 10202-DT-007:4124:92b6e551 (age 139s). | {"status":"BLOCKED","code":"LOCK_TIMEOUT","repo":"rumi725p.synology.me:/home/jenkins/agent-workspace","branch":"origin/master","action":"merge-ff","requested_paths":[],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"wait for the lock holder to finish (or for the lock to go stale), then re-run; raise -LockTimeoutSec if the holder is slow"} Nothing was uploaded; t
FOUND sheet_row=700 H=LOCK_TIMEOUT:10202-DT-007:4124:92b6e551 repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-007:4124:92b6e551; AgeSec=298}
  J=branch=origin/master
FOUND sheet_row=701 H=FAIL:MAIN_TREE_NOT_FAST_FORWARDED repo=/home/jenkins/agent-workspace action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-workspace (master) precheck failed
  J=git-sync-upload-ahead: main-tree-not-fast-forwarded -- MAIN TREE LAGS UPSTREAM (2832983155a44b83022ab7d19e21842d0711af67 is behind the real upstream tip 8079bc79fb18da011bf2a1861b0aa8d981f3beaa) and the backend refused merge-ff -BranchName origin/master, so the NAS main tree could not be caught up. Resolve what the refusal names (for example another session's uncommitted tracked files on the NAS main tree), then retry. Refusal: synology-git-backend failed (exit 2): FAIL: lock timeout -- the remote mutex is held by 10202-DT-007:4124:92b6e551 (age 298s). | {"status":"BLOCKED","code":"LOCK_TIMEOUT","repo":"rumi725p.synology.me:/home/jenkins/agent-workspace","branch":"origin/master","action":"merge-ff","requested_paths":[],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"wait for the lock holder to finish (or for the lock to go stale), then re-run; raise -LockTimeoutSec if the holder is slow"} Nothing was uploaded; t
FOUND sheet_row=702 H=LOCK_TIMEOUT:10202-DT-007:4124:92b6e551 repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-007:4124:92b6e551; AgeSec=456}
  J=branch=origin/master
FOUND sheet_row=703 H=FAIL:MAIN_TREE_NOT_FAST_FORWARDED repo=/home/jenkins/agent-workspace action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-workspace (master) precheck failed
  J=git-sync-upload-ahead: main-tree-not-fast-forwarded -- MAIN TREE LAGS UPSTREAM (2832983155a44b83022ab7d19e21842d0711af67 is behind the real upstream tip 8079bc79fb18da011bf2a1861b0aa8d981f3beaa) and the backend refused merge-ff -BranchName origin/master, so the NAS main tree could not be caught up. Resolve what the refusal names (for example another session's uncommitted tracked files on the NAS main tree), then retry. Refusal: synology-git-backend failed (exit 2): FAIL: lock timeout -- the remote mutex is held by 10202-DT-007:4124:92b6e551 (age 456s). | {"status":"BLOCKED","code":"LOCK_TIMEOUT","repo":"rumi725p.synology.me:/home/jenkins/agent-workspace","branch":"origin/master","action":"merge-ff","requested_paths":[],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"wait for the lock holder to finish (or for the lock to go stale), then re-run; raise -LockTimeoutSec if the holder is slow"} Nothing was uploaded; t
FOUND sheet_row=704 H=LOCK_TIMEOUT:10202-DT-007:4124:92b6e551 repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-007:4124:92b6e551; AgeSec=614}
  J=branch=origin/master
FOUND sheet_row=705 H=FAIL:MAIN_TREE_NOT_FAST_FORWARDED repo=/home/jenkins/agent-workspace action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-workspace (master) precheck failed
  J=git-sync-upload-ahead: main-tree-not-fast-forwarded -- MAIN TREE LAGS UPSTREAM (2832983155a44b83022ab7d19e21842d0711af67 is behind the real upstream tip 8079bc79fb18da011bf2a1861b0aa8d981f3beaa) and the backend refused merge-ff -BranchName origin/master, so the NAS main tree could not be caught up. Resolve what the refusal names (for example another session's uncommitted tracked files on the NAS main tree), then retry. Refusal: synology-git-backend failed (exit 2): FAIL: lock timeout -- the remote mutex is held by 10202-DT-007:4124:92b6e551 (age 614s). | {"status":"BLOCKED","code":"LOCK_TIMEOUT","repo":"rumi725p.synology.me:/home/jenkins/agent-workspace","branch":"origin/master","action":"merge-ff","requested_paths":[],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"wait for the lock holder to finish (or for the lock to go stale), then re-run; raise -LockTimeoutSec if the holder is slow"} Nothing was uploaded; t
FOUND sheet_row=706 H=OK c7b8f04 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=fb38048 commit=c7b8f04 after=pushed to origin (master)
FOUND sheet_row=707 H=LOCK_TIMEOUT:10202-DT-007:4124:afe3b2e6 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-007:4124:afe3b2e6; AgeSec=161}
  J=base=b613392
FOUND sheet_row=708 H=LOCK_TIMEOUT:10202-DT-007:4124:afe3b2e6 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-007:4124:afe3b2e6; AgeSec=326}
  J=base=b613392
FOUND sheet_row=709 H=LOCK_TIMEOUT:10202-DT-007:4124:afe3b2e6 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-007:4124:afe3b2e6; AgeSec=489}
  J=base=b613392
FOUND sheet_row=710 H=OK 8a26745 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=b613392 commit=8a26745 after=pushed to origin (master)
FOUND sheet_row=711 H=OK dd82c6b repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=fb38048 commit=dd82c6b after=pushed to origin (master)
FOUND sheet_row=712 H=LOCK_TIMEOUT:10202-DT-007:4124:293b4c20 repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-007:4124:293b4c20; AgeSec=109}
  J=
FOUND sheet_row=713 H=LOCK_TIMEOUT:10202-DT-007:4124:293b4c20 repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-007:4124:293b4c20; AgeSec=122}
  J=branch=origin/master
FOUND sheet_row=714 H=OK 6a2c57f repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=6a2c57f after=pushed to origin (master)
FOUND sheet_row=715 H=FAIL:MAIN_TREE_NOT_FAST_FORWARDED repo=/home/jenkins/agent-workspace action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-workspace (master) local alignment failed
  J=git-sync-upload-ahead: upload to NAS succeeded, but main-tree-not-fast-forwarded -- MAIN TREE LAGS UPSTREAM (b613392aa3deb5772b9fb745f724be716c35d720 is behind the real upstream tip 8a267455ac7517bd4ebd65f9b3515e8347b6aa64) and the backend refused merge-ff -BranchName origin/master, so the NAS main tree could not be caught up. Resolve what the refusal names (for example another session's uncommitted tracked files on the NAS main tree), then retry. Refusal: synology-git-backend failed (exit 2): FAIL: lock timeout -- the remote mutex is held by 10202-DT-007:4124:293b4c20 (age 122s). | {"status":"BLOCKED","code":"LOCK_TIMEOUT","repo":"rumi725p.synology.me:/home/jenkins/agent-workspace","branch":"origin/master","action":"merge-ff","requested_paths":[],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"wait for the lock holder to finish (or for the lock to go stale), then re-run; raise -LockTimeoutSec if the holder is s
FOUND sheet_row=716 H=LOCK_TIMEOUT:10202-DT-007:4124:293b4c20 repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-007:4124:293b4c20; AgeSec=355}
  J=branch=origin/master
FOUND sheet_row=717 H=OK 973c38c repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=fb38048 commit=973c38c after=pushed to origin (master)
FOUND sheet_row=718 H=OK 11f2b9e repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=11f2b9e after=pushed to origin (master)
FOUND sheet_row=719 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=publish: pathspec 'synocam/synocam-web-ui-autotest/runtime/items/todo-solidify-synoci-log-parse-script-20261017.md' did not match any files (not in the working tree, index or HEAD); nothing was staged
  J=
FOUND sheet_row=720 H=OK 06f1a9a repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=fb38048 commit=06f1a9a after=pushed to origin (master)
FOUND sheet_row=721 H=FAIL:SSH_UNREACHABLE repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=SSH connection error (exit -1073741502): the probe could not be completed, so its answer is unknown (not 'absent'). Probe: if mkdir '/tmp/.sgb-lock-_home_jenkins_agent_workspace' 2>/dev/null; then
  J=
FOUND sheet_row=722 H=OK 19b7ba6 repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=19b7ba6 after=pushed to origin (master)
FOUND sheet_row=723 H=OK 18aa302 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=fb38048 commit=18aa302 after=pushed to origin (master)
FOUND sheet_row=724 H=OK 031684f repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=031684f after=pushed to origin (master)
FOUND sheet_row=725 H=OK 997e3a9 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=fb38048 commit=997e3a9 after=pushed to origin (master)
FOUND sheet_row=726 H=OK 98108cd repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=fb38048 commit=98108cd after=pushed to origin (master)
FOUND sheet_row=727 H=OK a7d7865 repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=c89680a commit=a7d7865 after=pushed to origin (master)
FOUND sheet_row=728 H=OK a7d7865 repo=/home/jenkins/agent-framework action=merge-ff version=2.36.0
  I=
  J=branch=master commit=a7d7865 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=729 H=OK aae44fa repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=aae44fa after=pushed to origin (master)
FOUND sheet_row=730 H=OK 32e5782 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=fb38048 commit=32e5782 after=pushed to origin (master)
FOUND sheet_row=731 H=OK 7410cc2 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=fb38048 commit=7410cc2 after=pushed to origin (master)
FOUND sheet_row=732 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:7410cc2a c repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=upload-guard: refusing to overwrite 'asset-maintain/token-saving/delegate/todo-readme-goal-missing-worker-autonomy-split-8-3/ctx/archive/dropped-close-check-rumi-item-20261016-183000-5e2a-delegate-thr
  J=base=fb38048
FOUND sheet_row=733 H=OK 3e8a868 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=fb38048 commit=3e8a868 after=pushed to origin (master)
FOUND sheet_row=734 H=OK d834ca0 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=fb38048 commit=d834ca0 after=pushed to origin (master)
FOUND sheet_row=735 H=OK 532c6c5 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=fb38048 commit=532c6c5 after=pushed to origin (master)
FOUND sheet_row=736 H=OK b8feb48 repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=b8feb48 after=pushed to origin (master)
FOUND sheet_row=737 H=OK 7a7473e repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=7a7473e after=pushed to origin (master)
FOUND sheet_row=738 H=OK 1ccfffa repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=7a7473e commit=1ccfffa after=pushed to origin (master)
FOUND sheet_row=739 H=OK 1ccfffa repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=1ccfffa after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=740 H=FAIL:BASELINE_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=Refusing to overwrite synocam/synocam-web-ui-autotest/runtime/items/todo-solidify-jenkins-build-trigger-poll-20261022.md : no baseline recorded for C:\tmp\jtp\item_w.md.
  J=
FOUND sheet_row=741 H=OK 1ccfffa repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=commit=1ccfffa
FOUND sheet_row=742 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:1ccfffab c repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=upload-guard: refusing to overwrite 'synocam/synocam-web-ui-autotest/runtime/items/todo-solidify-jenkins-build-trigger-poll-20261022.md'. the file exists upstream and no -BaseCommit was given. Declare
  J=
FOUND sheet_row=743 H=OK 1ccfffa repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=commit=1ccfffa
FOUND sheet_row=744 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=1ccfffa after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-solidify-jenkins-bui
FOUND sheet_row=745 H=OK 9901984 repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=9901984 after=pushed to origin (master)
FOUND sheet_row=746 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=9901984 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-solidify-jenkins-bui
FOUND sheet_row=747 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=9901984 after=uploaded synocam/synocam-web-ui-autotest/STATE.md to the NAS working tree (not c
FOUND sheet_row=748 H=OK repo=/home/jenkins/agent-workspace action=remove version=2.35.0
  I=
  J=after=removed synocam/synocam-web-ui-autotest/runtime/items/todo-solidify-jenkins-buil
FOUND sheet_row=749 H=OK 9621445 repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=9621445 after=pushed to origin (master)
FOUND sheet_row=750 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=9621445 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-solidify-jenkins-bui
FOUND sheet_row=751 H=OK 7b531e4 repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=7b531e4 after=pushed to origin (master)
FOUND sheet_row=752 H=OK 7043ff2 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=7b531e4 commit=7043ff2 after=pushed to origin (master)
FOUND sheet_row=753 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=7b531e4 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-solidify-jenkins-bui
FOUND sheet_row=754 H=OK 7043ff2 repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=7043ff2 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=755 H=OK dd43927 repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=dd43927 after=pushed to origin (master)
FOUND sheet_row=756 H=OK 11cdf2f repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=532c6c5 commit=11cdf2f after=pushed to origin (master)
FOUND sheet_row=757 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=-LocalFile not found: C:\tmp\jtp\new$f
  J=base=dd43927
FOUND sheet_row=758 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=-LocalFile not found: C:\tmp\jtp\new$f
  J=base=dd43927
FOUND sheet_row=759 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=-LocalFile not found: C:\tmp\jtp\new$f
  J=base=dd43927
FOUND sheet_row=760 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=dd43927 after=uploaded test-environment-maintain/jenkins-maintain/INDEX.md to the NAS working
FOUND sheet_row=761 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:11cdf2f2 c repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=upload-guard: refusing to overwrite 'test-environment-maintain/jenkins-maintain/../../synocam/synocam-web-ui-autotest/runtime/verify_jenkins_build.sh'. illegal path.
  J=base=dd43927
FOUND sheet_row=762 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=dd43927 after=uploaded test-environment-maintain/jenkins-maintain/script/jenkins_build.py to t
FOUND sheet_row=763 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=dd43927 after=uploaded test-environment-maintain/jenkins-maintain/script/jenkins_envs.json to
FOUND sheet_row=764 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=dd43927 after=uploaded test-environment-maintain/jenkins-maintain/script/test_jenkins_build.py
FOUND sheet_row=765 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=dd43927 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-solidify-jenkins-bui
FOUND sheet_row=766 H=OTHER:PARTIAL PUSH_FAILED_COMMIT_KEPT repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=e6f2e2d after=commit created in NAS working tree
FOUND sheet_row=767 H=OK 3fa3a66 repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=3fa3a66 after=pushed to origin (master)
FOUND sheet_row=768 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=3fa3a66 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-solidify-jenkins-bui
FOUND sheet_row=769 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=3fa3a66 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-solidify-jenkins-bui
FOUND sheet_row=770 H=OK 3cbfa70 repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=3cbfa70 after=pushed to origin (master)
FOUND sheet_row=771 H=OK bf28e02 repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=bf28e02 after=pushed to origin (master)
FOUND sheet_row=772 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=bf28e02 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-solidify-jenkins-bui
FOUND sheet_row=773 H=OK 919837f repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=919837f after=pushed to origin (master)
FOUND sheet_row=774 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=919837f after=uploaded synocam/synocam-web-ui-autotest/runtime/archive/done-solidify-jenkins-b
FOUND sheet_row=775 H=OK 5c8cf4b repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=5c8cf4b after=pushed to origin (master)
FOUND sheet_row=776 H=FAIL:UPSTREAM_TIP_UNVERIFIABLE repo=/home/jenkins/agent-knowledge action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-knowledge (master) precheck failed
  J=git-sync-upload-ahead: 上游無法驗證 -- the real upstream tip of master could not be read from the NAS leg; nothing was uploaded.
FOUND sheet_row=777 H=OK f2e759c repo=/home/jenkins/agent-knowledge action=merge-ff version=2.36.0
  I=
  J=branch=master commit=f2e759c after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=778 H=OK 7611966 repo=/home/jenkins/agent-knowledge action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=f2e759c commit=7611966 after=pushed to origin (master)
FOUND sheet_row=779 H=FAIL:NOISE_REFUSED repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=publish refused: working tree has changes outside -Paths scope.
  J=base=5c8cf4b after=uploaded asset-maintain/agent-workspace-maintain/items/todo-install-direction-it
FOUND sheet_row=780 H=FAIL:NOISE_REFUSED repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=publish refused: working tree has changes outside -Paths scope.
  J=base=5c8cf4b after=uploaded asset-maintain/agent-workspace-maintain/items/todo-install-direction-it
FOUND sheet_row=781 H=FAIL:NOISE_REFUSED repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=publish refused: working tree has changes outside -Paths scope.
  J=base=5c8cf4b after=uploaded asset-maintain/agent-workspace-maintain/items/todo-install-direction-it
FOUND sheet_row=782 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=sync-upload-ahead -TempWorktree refused: the NAS main working tree has uncommitted changes that overlap this upload/delete scope (overlap):
  J=base=5c8cf4b
FOUND sheet_row=783 H=FAIL:RECLAIM_FOREIGN_CHANGES repo=/home/jenkins/agent-workspace action=reclaim-uploads version=2.36.0
  I=
  J=branch=master
FOUND sheet_row=784 H=OK repo=/home/jenkins/agent-workspace action=reclaim-uploads version=2.36.0
  I=
  J=branch=master after=reclaimed 3 of the caller's own uploaded path(s) in the NAS main tree (working c
FOUND sheet_row=785 H=FAIL:RECLAIM_FOREIGN_CHANGES repo=/home/jenkins/agent-workspace action=reclaim-uploads version=2.36.0
  I=
  J=branch=master
FOUND sheet_row=786 H=OK 349d3ee repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=5c8cf4b commit=349d3ee after=pushed to origin (master)
FOUND sheet_row=787 H=FAIL:ARGUMENT_INVALID repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=Refusing sync-upload-ahead: C:\AI_cowork\tmp\semdyn\map1.json is not valid JSON (fail-closed). parse error: 無法辨認逸出序列。 (15): [{"local":"C:\AI_cowork\tmp\semdyn\flat_item.md","remote":"synocam/synocam-w
  J=base=5c8cf4b
FOUND sheet_row=788 H=OK 247f555 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=5c8cf4b commit=247f555 after=pushed to origin (master)
FOUND sheet_row=789 H=OK 16229f8 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=247f555 commit=16229f8 after=pushed to origin (master)
FOUND sheet_row=790 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=Refusing sync-upload-ahead: local file not found: C:/tmp/STATE.up.md
  J=base=16229f8
FOUND sheet_row=791 H=OK 16229f8 repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=16229f8 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=792 H=OK 840d7aa repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=16229f8 commit=840d7aa after=pushed to origin (master)
FOUND sheet_row=793 H=OK 1920a1b repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=16229f8 commit=1920a1b after=pushed to origin (master)
FOUND sheet_row=794 H=OK b4aa4f4 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=16229f8 commit=b4aa4f4 after=pushed to origin (master)
FOUND sheet_row=795 H=OK b4aa4f4 repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=b4aa4f4 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=796 H=OK ddf6741 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=b4aa4f4 commit=ddf6741 after=pushed to origin (master)
FOUND sheet_row=797 H=OK 7e0577f repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=1920a1b commit=7e0577f after=pushed to origin (master)
FOUND sheet_row=798 H=OK 3e98bd0 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=7e0577f commit=3e98bd0 after=pushed to origin (master)
FOUND sheet_row=799 H=FAIL:NOISE_REFUSED repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=publish refused: working tree has changes outside -Paths scope.
  J=base=3e98bd0
FOUND sheet_row=800 H=OK ca6bda8 repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=
  J=branch=master base=3e98bd0 commit=ca6bda8 after=uploaded asset-maintain/project-running-maintain/items/todo-append-only-criterio
FOUND sheet_row=801 H=OK ec39148 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=ca6bda8 commit=ec39148 after=pushed to origin (master)
FOUND sheet_row=802 H=OK 5abb2d1 repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=
  J=branch=master base=ca6bda8 commit=5abb2d1 after=uploaded asset-maintain/project-running-maintain/items/todo-append-only-criterio
FOUND sheet_row=803 H=OK d0d8029 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=5abb2d1 commit=d0d8029 after=pushed to origin (master)
FOUND sheet_row=804 H=OK 4c1406a repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=4c1406a after=pushed to origin (master)
FOUND sheet_row=805 H=OK 4c1406a repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=4c1406a
FOUND sheet_row=806 H=OK 3d23feb repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=4c1406a commit=3d23feb after=pushed to origin (master)
FOUND sheet_row=807 H=OK 01d9f0d repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=3d23feb commit=01d9f0d after=pushed to origin (master)
FOUND sheet_row=808 H=OK 94e2d7f repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=
  J=branch=master base=3d23feb commit=94e2d7f after=uploaded asset-maintain/project-running-maintain/items/todo-append-only-criterio
FOUND sheet_row=809 H=OK 40e7029 repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=
  J=branch=master base=94e2d7f commit=40e7029 after=uploaded asset-maintain/project-running-maintain/items/todo-append-only-criterio
FOUND sheet_row=810 H=OK 67fbf03 repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=
  J=branch=master commit=67fbf03 after=uploaded asset-maintain/project-running-maintain/items/todo-append-only-criterio
FOUND sheet_row=811 H=OK 608eed3 repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=
  J=branch=master base=40e7029 commit=608eed3 after=uploaded asset-maintain/project-running-maintain/items/todo-append-only-criterio
FOUND sheet_row=812 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=-FileMapFile not found: map3.json
  J=base=608eed3
FOUND sheet_row=813 H=OK 3f1c156 repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=
  J=branch=master base=608eed3 commit=3f1c156 after=uploaded asset-maintain/project-running-maintain/items/todo-append-only-criterio
FOUND sheet_row=814 H=OK acb8588 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=3f1c156 commit=acb8588 after=pushed to origin (master)
FOUND sheet_row=815 H=OK e9f6adc repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=
  J=branch=master commit=e9f6adc after=uploaded asset-maintain/project-running-maintain/archive/dropped-append-only-cri
FOUND sheet_row=816 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:e9f6adc4 c repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=upload-guard: refusing to overwrite 'asset-maintain/project-running-maintain/archive/dropped-append-only-criterion-unsatisfiable-after-publish-20261125/_audit.log': upstream could not be checked (fail
  J=
FOUND sheet_row=817 H=OK 551154c repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=e9f6adc commit=551154c after=pushed to origin (master)
FOUND sheet_row=818 H=FAIL:NOISE_REFUSED repo=/home/jenkins/agent-workspace action=remove-commit version=2.36.0
  I=publish refused: working tree has changes outside -Paths scope.
  J=after=removed asset-maintain/project-running-maintain/items/todo-append-only-criterion
FOUND sheet_row=819 H=FAIL:NOISE_REFUSED repo=/home/jenkins/agent-workspace action=remove-commit version=2.36.0
  I=publish refused: working tree has changes outside -Paths scope.
  J=after=removed asset-maintain/project-running-maintain/items/todo-append-only-criterion
FOUND sheet_row=820 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:551154cc c repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=upload-guard: refusing to overwrite 'asset-maintain/project-running-maintain/STATE.md'. the file exists upstream and no -BaseCommit was given. Declare the commit you edited from (the sha printed by 'r
  J=
FOUND sheet_row=821 H=OTHER:PARTIAL PUSH_FAILED_COMMIT_KEPT repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=
  J=branch=master base=551154c commit=c6bdc77 after=uploaded asset-maintain/project-running-maintain/archive/dropped-append-only-cri
FOUND sheet_row=822 H=OTHER:PARTIAL PUSH_FAILED_COMMIT_KEPT repo=/home/jenkins/agent-workspace action=remove-commit version=2.36.0
  I=
  J=branch=master commit=9313380 after=commit created in NAS working tree
FOUND sheet_row=823 H=FAIL:NOISE_REFUSED repo=/home/jenkins/agent-workspace action=publish version=2.36.0
  I=publish refused: working tree has changes outside -Paths scope.
  J=
FOUND sheet_row=824 H=OK e2462f5 repo=/home/jenkins/agent-workspace action=publish version=2.36.0
  I=
  J=branch=master commit=e2462f5 after=pushed to origin (master)
FOUND sheet_row=825 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:e2462f59 c repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=upload-guard: refusing to overwrite 'asset-maintain/project-running-maintain/STATE.md'. the file exists upstream and no -BaseCommit was given. Declare the commit you edited from (the sha printed by 'r
  J=
FOUND sheet_row=826 H=OK repo=/home/jenkins/agent-framework action=snapshot-backup version=2.36.0
  I=
  J=branch=backup/pre-sync-20261126-031333 after=aligned the NAS tree to HEAD a7d7865847e0dbbdc7657dfe46eab4b12ea35af9 (reset --h
FOUND sheet_row=827 H=OK c352bfe repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=
  J=branch=master base=e2462f5 commit=c352bfe after=uploaded asset-maintain/project-running-maintain/STATE.md to the NAS working tre
FOUND sheet_row=828 H=OK repo=/home/jenkins/agent-workspace action=snapshot-backup version=2.36.0
  I=
  J=branch=backup/pre-sync-20261126-031419 after=aligned the NAS tree to HEAD c352bfe455a56e74d0bc23cccb2aa0c80d5feca8 (reset --h
FOUND sheet_row=829 H=OK f663c86 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=314584c commit=f663c86 after=pushed to origin (master)
FOUND sheet_row=830 H=FAIL:UPSTREAM_TIP_UNVERIFIABLE repo=/home/jenkins/agent-framework action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-framework (master) precheck failed
  J=git-sync-upload-ahead: 上游無法驗證 -- the real upstream tip of master could not be read from the NAS leg; nothing was uploaded.
FOUND sheet_row=831 H=OK 44821ff repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=a7d7865 commit=44821ff after=pushed to origin (master)
FOUND sheet_row=832 H=OK 44821ff repo=/home/jenkins/agent-framework action=merge-ff version=2.36.0
  I=
  J=branch=master commit=44821ff after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=833 H=OK 19a8423 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=c352bfe commit=19a8423 after=pushed to origin (master)
FOUND sheet_row=834 H=OK c27b4ef repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=c352bfe commit=c27b4ef after=pushed to origin (master)
FOUND sheet_row=835 H=OK c27b4ef repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=c27b4ef after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=836 H=OK 8b04775 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=c27b4ef commit=8b04775 after=pushed to origin (master)
FOUND sheet_row=837 H=OK faf93df repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=8b04775 commit=faf93df after=pushed to origin (master)
FOUND sheet_row=838 H=OK d41aa77 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=faf93df commit=d41aa77 after=pushed to origin (master)
FOUND sheet_row=839 H=FAIL:ARGUMENT_INVALID repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=Refusing sync-upload-ahead: C:\AI_cowork\tmp\run67\map1.json is not valid JSON (fail-closed). parse error: 無法辨認逸出序列。 (15): [{"local":"C:\AI_cowork\tmp\awrun2\synocam\synocam-web-ui-autotest\runtime\it
  J=base=d41aa77
FOUND sheet_row=840 H=OK aa31166 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=d41aa77 commit=aa31166 after=pushed to origin (master)
FOUND sheet_row=841 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=-FileMapFile not found: C:\AI_cowork\tmp\run67\map2.json
  J=base=aa31166
FOUND sheet_row=842 H=OK c5bf4b3 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=aa31166 commit=c5bf4b3 after=pushed to origin (master)
FOUND sheet_row=843 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:c5bf4b3c c repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=upload-guard: refusing to overwrite 'synocam/synocam-web-ui-autotest/STATE.md'. upstream changed this file since your base (d41aa77dcc8e0c19276d437405b8a8d1676b74b1). Re-read it (read -Ref), reapply y
  J=base=d41aa77
FOUND sheet_row=844 H=FAIL:UPSTREAM_TIP_UNVERIFIABLE repo=/home/jenkins/agent-space-rumi action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-space-rumi (master) precheck failed
  J=git-sync-upload-ahead: 上游無法驗證 -- the real upstream tip of master could not be read from the NAS leg; nothing was uploaded.
FOUND sheet_row=845 H=OK bdfed6c repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=f663c86 commit=bdfed6c after=pushed to origin (master)
FOUND sheet_row=846 H=OK fb2bb4a repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=d41aa77 commit=fb2bb4a after=pushed to origin (master)
FOUND sheet_row=847 H=OK fb2bb4a repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=fb2bb4a after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=848 H=OK a907260 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=fb2bb4a commit=a907260 after=pushed to origin (master)
FOUND sheet_row=849 H=OK a907260 repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=a907260 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=850 H=OK bdfed6c repo=/home/jenkins/agent-space-rumi action=publish version=2.36.0
  I=
  J=commit=bdfed6c
FOUND sheet_row=851 H=OTHER:PARTIAL PUSH_FAILED_COMMIT_KEPT repo=/home/jenkins/agent-space-rumi action=push-files version=2.36.0
  I=
  J=branch=master base=bdfed6c commit=da7df67 after=commit created in NAS working tree
FOUND sheet_row=852 H=OTHER:PARTIAL PUSH_FAILED_COMMIT_KEPT repo=/home/jenkins/agent-space-rumi action=publish version=2.36.0
  I=
  J=branch=master commit=da7df67
FOUND sheet_row=853 H=OTHER:PARTIAL PUSH_FAILED_COMMIT_KEPT repo=/home/jenkins/agent-space-rumi action=publish version=2.36.0
  I=
  J=branch=master commit=da7df67
FOUND sheet_row=854 H=STALE_TAKEOVER:10206-DT-016:10840:32a8fd41 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=
FOUND sheet_row=855 H=STALE_TAKEOVER:10202-DT-005:3428:59f216aa repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=
  J=
FOUND sheet_row=856 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:bdfed6c8 rumilu repo=/home/jenkins/agent-space-rumi action=push-files version=2.36.0
  I=upload-guard: refusing to overwrite 'project/close-check-rumi/memory/machines/10401-DT-010/_snapshot.txt'. the file exists upstream and no -BaseCommit was given. Declare the commit you edited from (th
  J=
FOUND sheet_row=857 H=OK 471700b repo=/home/jenkins/agent-knowledge action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=7611966 commit=471700b after=pushed to origin (master)
FOUND sheet_row=858 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:bdfed6c8 rumilu repo=/home/jenkins/agent-space-rumi action=push-files version=2.36.0
  I=upload-guard: refusing to overwrite 'project/close-check-rumi/memory/machines/10401-DT-010/_snapshot.txt'. upstream changed this file since your base (da7df67cd30370829633805e800995658bcbc899). Re-rea
  J=base=da7df67
FOUND sheet_row=859 H=LOCK_TIMEOUT:10206-DT-016:9872:7dd96e7c repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:9872:7dd96e7c; AgeSec=428}
  J=
FOUND sheet_row=860 H=OTHER:PARTIAL PUSH_FAILED_COMMIT_KEPT repo=/home/jenkins/agent-space-rumi action=push-files version=2.36.0
  I=
  J=branch=master base=bdfed6c commit=a1fc74a after=commit created in NAS working tree
FOUND sheet_row=861 H=LOCK_TIMEOUT:10206-DT-016:9872:7dd96e7c repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:9872:7dd96e7c; AgeSec=335}
  J=base=a907260
FOUND sheet_row=862 H=OK 12174a3; SHEET_DOWN repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=synoagentcli exit 1: {"success":false,"error":{"code":"COMMAND_FAILED","message":"[OfficeSpreadsheet] data request failed: PUT https://sheetapi.synology.inc/spreadsheets/16hxfbz5j4kWqgimnzrCbcQAGCzTOn
  J=branch=master base=c5bf4b3 commit=12174a3 after=pushed to origin (master)
FOUND sheet_row=863 H=LOCK_TIMEOUT:10206-DT-016:9872:7dd96e7c repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:9872:7dd96e7c; AgeSec=369}
  J=base=12174a3
FOUND sheet_row=864 H=OTHER:PARTIAL PUSH_FAILED_COMMIT_KEPT repo=/home/jenkins/agent-space-rumi action=publish version=2.36.0
  I=
  J=branch=master commit=a1fc74a
FOUND sheet_row=865 H=LOCK_TIMEOUT:10206-DT-016:9872:7dd96e7c repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:9872:7dd96e7c; AgeSec=390}
  J=base=12174a3
FOUND sheet_row=866 H=LOCK_TIMEOUT:10206-DT-016:9872:7dd96e7c repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:9872:7dd96e7c; AgeSec=492}
  J=base=12174a3
FOUND sheet_row=867 H=LOCK_TIMEOUT:10206-DT-016:9872:7dd96e7c repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:9872:7dd96e7c; AgeSec=517}
  J=base=a907260
FOUND sheet_row=868 H=FAIL:NAS_NOT_PUSHED_TO_UPSTREAM repo=/home/jenkins/agent-space-rumi action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-space-rumi (master) precheck failed
  J=git-sync-upload-ahead: NOT PUSHED TO UPSTREAM -- the NAS main tree holds commits the real upstream tip bdfed6c8275de192568af517acec8fc2a5e25a5e does not; run verify-published on the main tree before uploading. Nothing was uploaded.
FOUND sheet_row=869 H=LOCK_TIMEOUT:10206-DT-016:9872:7dd96e7c repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:9872:7dd96e7c; AgeSec=614}
  J=base=12174a3
FOUND sheet_row=870 H=FAIL:NAS_NOT_PUSHED_TO_UPSTREAM repo=/home/jenkins/agent-space-rumi action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-space-rumi (master) precheck failed
  J=git-sync-upload-ahead: NOT PUSHED TO UPSTREAM -- the NAS main tree holds commits the real upstream tip bdfed6c8275de192568af517acec8fc2a5e25a5e does not; run verify-published on the main tree before uploading. Nothing was uploaded.
FOUND sheet_row=871 H=FAIL:LOCAL_COMMITS_NOT_SUPERSEDED repo=/home/jenkins/agent-space-rumi action=realign-main-tree version=2.36.0
  I=
  J=branch=master
FOUND sheet_row=872 H=LOCK_TIMEOUT:10206-DT-016:9872:7dd96e7c repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:9872:7dd96e7c; AgeSec=636}
  J=base=a907260
FOUND sheet_row=873 H=OK 18423eb repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=bdfed6c commit=18423eb after=pushed to origin (master)
FOUND sheet_row=874 H=FAIL:NAS_NOT_PUSHED_TO_UPSTREAM repo=/home/jenkins/agent-space-rumi action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-space-rumi (master) precheck failed
  J=git-sync-upload-ahead: NOT PUSHED TO UPSTREAM -- the NAS main tree holds commits the real upstream tip bdfed6c8275de192568af517acec8fc2a5e25a5e does not; run verify-published on the main tree before uploading. Nothing was uploaded.
FOUND sheet_row=875 H=FAIL:LOCAL_COMMITS_NOT_SUPERSEDED repo=/home/jenkins/agent-space-rumi action=realign-main-tree version=2.36.0
  I=
  J=branch=master
FOUND sheet_row=876 H=OK af42e02 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=12174a3 commit=af42e02 after=pushed to origin (master)
FOUND sheet_row=877 H=FAIL:ARGUMENT_INVALID repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=Refusing sync-upload-ahead: entry missing 'local' key:
  J=base=a907260
FOUND sheet_row=878 H=FAIL:ARGUMENT_INVALID repo=/home/jenkins/agent-space-rumi action=bundle-branch version=2.36.0
  I=invalid -BranchName entry 'master' (expected name@sha)
  J=branch=master
FOUND sheet_row=879 H=FAIL:NAS_NOT_PUSHED_TO_UPSTREAM repo=/home/jenkins/agent-space-rumi action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-space-rumi (master) precheck failed
  J=git-sync-upload-ahead: NOT PUSHED TO UPSTREAM -- the NAS main tree holds commits the real upstream tip 18423eb30c0970afd54d34da9996191c211f5ab6 does not; run verify-published on the main tree before uploading. Nothing was uploaded.
FOUND sheet_row=880 H=OK 471700b repo=/home/jenkins/agent-knowledge action=merge-ff version=2.36.0
  I=
  J=branch=master commit=471700b after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=881 H=OK af42e02 repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=af42e02 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=882 H=FAIL:LOCAL_COMMITS_NOT_SUPERSEDED repo=/home/jenkins/agent-space-rumi action=realign-main-tree version=2.36.0
  I=
  J=branch=master
FOUND sheet_row=883 H=FAIL:ARGUMENT_INVALID repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=Refusing sync-upload-ahead: entry missing 'local' key:
  J=base=af42e02
FOUND sheet_row=884 H=OK e548d10 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=af42e02 commit=e548d10 after=pushed to origin (master)
FOUND sheet_row=885 H=OK 2de86e4 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=af42e02 commit=2de86e4 after=pushed to origin (master)
FOUND sheet_row=886 H=OK repo=/home/jenkins/agent-workspace action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261126-145004 after=pushed branch backup/pre-sync-20261126-145004 to origin (c14f0d0aee8da507cc456ae
FOUND sheet_row=887 H=OK repo=/home/jenkins/agent-workspace action=push-branch version=2.36.0
  I=
  J=branch=pre-merge-tmp after=pushed branch pre-merge-tmp to origin (32b3dcf6c97f3bc7952d7cd7735c81d452338cf0)
FOUND sheet_row=888 H=OK repo=/home/jenkins/agent-workspace action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261126-065108-clone after=pushed branch backup/pre-sync-20261126-065108-clone to origin (bce91741f6badd72e
FOUND sheet_row=889 H=OK 01ff570 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=e548d10 commit=01ff570 after=pushed to origin (master)
FOUND sheet_row=890 H=OK 01ff570 repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=01ff570 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=891 H=FAIL:NAS_NOT_PUSHED_TO_UPSTREAM repo=/home/jenkins/agent-space-rumi action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-space-rumi (master) precheck failed
  J=git-sync-upload-ahead: NOT PUSHED TO UPSTREAM -- the NAS main tree holds commits the real upstream tip 18423eb30c0970afd54d34da9996191c211f5ab6 does not; run verify-published on the main tree before uploading. Nothing was uploaded.
FOUND sheet_row=892 H=OK e457efb repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=01ff570 commit=e457efb after=pushed to origin (master)
FOUND sheet_row=893 H=OK repo=/home/jenkins/agent-framework action=push-branch version=2.36.0
  I=
  J=branch=_sync-asset-archive-9dd15a5,backup/pre-sync-20261102-110252,backup/pre-sync-20261102-140700,backup/pre-sync-20261103-015241,backup/pre-sync-20261103-063331,backup/pre-sync-20261105-164024,backup/pre-sync-20261109-111500,backup/pre-sync-20261123-144330-clone,keep/dangling-172189d,keep/dangling-2b94075,keep/dangling-53d6d89,keep/dangling-5b7b834,keep/dangling-7d914ae,keep/dangling-82b862f,keep/dangling-a6c865c,keep/dangling-ce8a096,keep/dangling-dfca7d1,pr-range-evidence,wip/local-queue-max-minutes-20261102 after=pushed branch wip/local-queue-max-minutes-20261102 to origin (600b49e280fba80afb
FOUND sheet_row=894 H=OK e457efb repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=e457efb after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=895 H=OK 551744b repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=01ff570 commit=551744b after=pushed to origin (master)
FOUND sheet_row=896 H=OK repo=/home/jenkins/agent-knowledge action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261123-065320-clone,pyr-tmp after=pushed branch pyr-tmp to origin (597aea345017d6092e496163c2a433a0aaffb611)
FOUND sheet_row=897 H=OK 0168a7c repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=e457efb commit=0168a7c after=pushed to origin (master)
FOUND sheet_row=898 H=OK repo=/home/jenkins/agent-framework action=bundle-branch version=2.36.0
  I=
  J=branch=_sync-asset-archive-9dd15a5@9dd15a5b2d85e524ec676823d6cfc280dbde2ec6,backup/pre-sync-20261102-110252@af4b1bea2a3226da1b7a349219a6279ca0e4114b,backup/pre-sync-20261102-140700@4f455e16cd95d9495b1aca60ca08245eac02a43d,backup/pre-sync-20261103-015241@f20bcab2400cf642fb735657e99cd787114089b6,backup/pre-sync-20261103-063331@06c0e37c93415543caf50116894f3db9fb627087,backup/pre-sync-20261105-164024@5187b873d3d3b0ecf1c0b9ce5a5f5dec792cb788,backup/pre-sync-20261109-111500@89cdd805bfe45367fc0dc63c1273812d5cc07b43,backup/pre-sync-20261123-144330-clone@df9c76674ac41f4c0beca6b78592482a67326a4a,backup/pre-sync-20261126-031333@d19245ebf2e30877d5f8e71f3740400fd5e71dd4,keep/dangling-172189d@172189df68708eef26cbfd91642b9f234d38e83c,keep/dangling-2b94075@2b9407563e2ca45a2014c5cd5962189a491b663e,keep/dangling-53d6d89@53d6d8926f62e7017bc0da9ca819e20d8eab269a,keep/dangling-5b7b834@5b7b83493ae69e45ec521b31665adf04bf923dfb,keep/dangling-7d914ae@7d914ae39787b6b0f828fe1ea6571eac555e5aad,keep/dangling-82b862f@82b862fb0af4464d3d3420c9968b4aa3c5dc73fe,keep/dangling-a6c865c@a6c865cecfd248d7364fcd67e438aea11a39a46c,keep/dangling-ce8a096@ce8a0965e92e74ec4427b807bc1048bf51b6fc4c,keep/dangling-dfca7d1@dfca7d1b3f2118b09cfde59acda74981250f5365,pr-range-evidence@f501dff8ab92d753a01afee984237941221c73ee,wip/local-queue-max-minutes-20261102@600b49e280fba80afbb19abd0b58a23eaab1ba4d after=bundle /home/jenkins/git-bundles/agent-framework/wip__local-queue-max-minutes-20
FOUND sheet_row=899 H=OK repo=/home/jenkins/agent-framework action=retire-branch version=2.36.0
  I=
  J=branch=_sync-asset-archive-9dd15a5@9dd15a5b2d85e524ec676823d6cfc280dbde2ec6,backup/pre-sync-20261102-110252@af4b1bea2a3226da1b7a349219a6279ca0e4114b,backup/pre-sync-20261102-140700@4f455e16cd95d9495b1aca60ca08245eac02a43d,backup/pre-sync-20261103-015241@f20bcab2400cf642fb735657e99cd787114089b6,backup/pre-sync-20261103-063331@06c0e37c93415543caf50116894f3db9fb627087,backup/pre-sync-20261105-164024@5187b873d3d3b0ecf1c0b9ce5a5f5dec792cb788,backup/pre-sync-20261109-111500@89cdd805bfe45367fc0dc63c1273812d5cc07b43,backup/pre-sync-20261123-144330-clone@df9c76674ac41f4c0beca6b78592482a67326a4a,backup/pre-sync-20261126-031333@d19245ebf2e30877d5f8e71f3740400fd5e71dd4,keep/dangling-172189d@172189df68708eef26cbfd91642b9f234d38e83c,keep/dangling-2b94075@2b9407563e2ca45a2014c5cd5962189a491b663e,keep/dangling-53d6d89@53d6d8926f62e7017bc0da9ca819e20d8eab269a,keep/dangling-5b7b834@5b7b83493ae69e45ec521b31665adf04bf923dfb,keep/dangling-7d914ae@7d914ae39787b6b0f828fe1ea6571eac555e5aad,keep/dangling-82b862f@82b862fb0af4464d3d3420c9968b4aa3c5dc73fe,keep/dangling-a6c865c@a6c865cecfd248d7364fcd67e438aea11a39a46c,keep/dangling-ce8a096@ce8a0965e92e74ec4427b807bc1048bf51b6fc4c,keep/dangling-dfca7d1@dfca7d1b3f2118b09cfde59acda74981250f5365,pr-range-evidence@f501dff8ab92d753a01afee984237941221c73ee,wip/local-queue-max-minutes-20261102@600b49e280fba80afbb19abd0b58a23eaab1ba4d after=deleted branch wip/local-queue-max-minutes-20261102 (tip 600b49e280fba80afbb19ab
FOUND sheet_row=900 H=OK 26489b7 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=0168a7c commit=26489b7 after=pushed to origin (master)
FOUND sheet_row=901 H=OK 5263f32 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=26489b7 commit=5263f32 after=pushed to origin (master)
FOUND sheet_row=902 H=FAIL:NAS_NOT_PUSHED_TO_UPSTREAM repo=/home/jenkins/agent-space-rumi action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-space-rumi (master) precheck failed
  J=git-sync-upload-ahead: NOT PUSHED TO UPSTREAM -- the NAS main tree holds commits the real upstream tip 18423eb30c0970afd54d34da9996191c211f5ab6 does not; run verify-published on the main tree before uploading. Nothing was uploaded.
FOUND sheet_row=903 H=OK 7429634 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=18423eb commit=7429634 after=pushed to origin (master)
FOUND sheet_row=904 H=OK 91bb32e repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=44821ff commit=91bb32e after=pushed to origin (master)
FOUND sheet_row=905 H=OK 91bb32e repo=/home/jenkins/agent-framework action=merge-ff version=2.36.0
  I=
  J=branch=master commit=91bb32e after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=906 H=OK 85c3a10 repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=91bb32e commit=85c3a10 after=pushed to origin (master)
FOUND sheet_row=907 H=OK 85c3a10 repo=/home/jenkins/agent-framework action=merge-ff version=2.36.0
  I=
  J=branch=master commit=85c3a10 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=908 H=OK 5ab0aeb repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=5263f32 commit=5ab0aeb after=pushed to origin (master)
FOUND sheet_row=909 H=OK 5ab0aeb repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=5ab0aeb after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=910 H=OK a24992f repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=5ab0aeb commit=a24992f after=pushed to origin (master)
FOUND sheet_row=911 H=OK b690676 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=a24992f commit=b690676 after=pushed to origin (master)
FOUND sheet_row=912 H=OK c1b259e repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=b690676 commit=c1b259e after=pushed to origin (master)
FOUND sheet_row=913 H=OK 30b297e repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=c1b259e commit=30b297e after=pushed to origin (master)
FOUND sheet_row=914 H=OK 30b297e repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=30b297e after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=915 H=OK 683b5f6 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=30b297e commit=683b5f6 after=pushed to origin (master)
FOUND sheet_row=916 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:683b5f66 c repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=upload-guard: refusing to overwrite 'asset-maintain/agent-workspace-maintain/archive/done-deploy-state-model-environment-anomalies/evidence/green/deploy-self-replace.green.txt': upstream could not be
  J=base=30b297e
FOUND sheet_row=917 H=OK 57984e8 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=683b5f6 commit=57984e8 after=pushed to origin (master)
FOUND sheet_row=918 H=OK 67380d1 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=683b5f6 commit=67380d1 after=pushed to origin (master)
FOUND sheet_row=919 H=OK 67380d1 repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=67380d1 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=920 H=OK 4ba27cf repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=67380d1 commit=4ba27cf after=pushed to origin (master)
FOUND sheet_row=921 H=OK 1faea51 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=4ba27cf commit=1faea51 after=pushed to origin (master)
FOUND sheet_row=922 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=Refusing sync-upload-ahead: local file not found: C:/AI_cowork/tmp/t6/ws/synocam/synocam-web-ui-autotest/synocam/synocam-web-ui-autotest/runtime/items/todo-test0006-fc600-stream2-coverage-no-fallback/
  J=base=1faea51
FOUND sheet_row=923 H=OK 7a00128 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=1faea51 commit=7a00128 after=pushed to origin (master)
FOUND sheet_row=924 H=FAIL:NOISE_REFUSED repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=publish refused: working tree has changes outside -Paths scope.
  J=
FOUND sheet_row=925 H=OK dc60512 repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=dc60512 after=pushed to origin (master)
FOUND sheet_row=926 H=OK 7495123 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=dc60512 commit=7495123 after=pushed to origin (master)
FOUND sheet_row=927 H=FAIL:DIVERGED_DIRTY_WORKTREE repo=/home/jenkins/agent-workspace action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-workspace (master) precheck failed
  J=git-sync-upload-ahead: agent-workspace (master) has diverged -- origin/master is not an ancestor of HEAD, and the local working tree is dirty (M asset-maintain/agent-workspace-maintain/items/todo-slides-pyramid-principle-restyle-20261117/item.md, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c1/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c10/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c11/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c12/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c13/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c14/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyl
FOUND sheet_row=928 H=OK 41a1ce4 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=7495123 commit=41a1ce4 after=pushed to origin (master)
FOUND sheet_row=929 H=OK 41a1ce4 repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=41a1ce4 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=930 H=FAIL:DIRTY_WORKTREE repo=/home/jenkins/agent-workspace action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-workspace (master) local alignment failed
  J=git-sync-upload-ahead: upload to NAS succeeded, but local working tree is dirty -- stopping before local alignment, no checkout -B performed. Dirty files: ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c1/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c10/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c11/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c12/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c13/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c14/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c2/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyrami
FOUND sheet_row=931 H=OK eae6412 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=41a1ce4 commit=eae6412 after=pushed to origin (master)
FOUND sheet_row=932 H=OK eae6412 repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=eae6412 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=933 H=FAIL:DIRTY_WORKTREE repo=/home/jenkins/agent-workspace action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-workspace (master) local alignment failed
  J=git-sync-upload-ahead: upload to NAS succeeded, but local working tree is dirty -- stopping before local alignment, no checkout -B performed. Dirty files: ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c1/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c10/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c11/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c12/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c13/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c14/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c2/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyrami
FOUND sheet_row=934 H=OK e3c997a repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=7429634 commit=e3c997a after=pushed to origin (master)
FOUND sheet_row=935 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=-LocalFile not found: C:ClaudeCodewiki-note-ssl-vpn.md
  J=
FOUND sheet_row=936 H=FAIL:NOISE_REFUSED repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=publish refused: working tree has changes outside -Paths scope.
  J=
FOUND sheet_row=937 H=OK b8c0ef2 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=e3c997a commit=b8c0ef2 after=pushed to origin (master)
FOUND sheet_row=938 H=OK dbb3969 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=eae6412 commit=dbb3969 after=pushed to origin (master)
FOUND sheet_row=939 H=OK f9b6f1b repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=eae6412 commit=f9b6f1b after=pushed to origin (master)
FOUND sheet_row=940 H=FAIL:ARGUMENT_INVALID repo=/home/jenkins/agent-workspace action=nas-commit-native version=2.36.0
  I=-BranchName required. Example: -BranchName master
  J=
FOUND sheet_row=941 H=OK d384e52 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=eae6412 commit=d384e52 after=pushed to origin (master)
FOUND sheet_row=942 H=OK d384e52 repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=d384e52 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=943 H=OK 929a8ad repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=f9b6f1b commit=929a8ad after=pushed to origin (master)
FOUND sheet_row=944 H=FAIL:NOISE_REFUSED repo=/home/jenkins/agent-workspace action=nas-commit-native version=2.36.0
  I=publish refused: working tree has changes outside -Paths scope.
  J=branch=master
FOUND sheet_row=945 H=FAIL:DIRTY_WORKTREE repo=/home/jenkins/agent-workspace action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-workspace (master) local alignment failed
  J=git-sync-upload-ahead: upload to NAS succeeded, but local working tree is dirty -- stopping before local alignment, no checkout -B performed. Dirty files: ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c1/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c10/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c11/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c12/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c13/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c14/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c2/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyrami
FOUND sheet_row=946 H=OK repo=/home/jenkins/agent-workspace action=snapshot-backup version=2.36.0
  I=
  J=branch=backup/pre-sync-20261126-162550 after=aligned the NAS tree to HEAD d384e527dd511515f3480959bb6e14e95d15ceb0 (reset --h
FOUND sheet_row=947 H=OK 13877ed repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=b8c0ef2 commit=13877ed after=pushed to origin (master)
FOUND sheet_row=948 H=FAIL:BASELINE_REFUSED repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=Refusing to write 00-SNQ-wiki/inbox/session-20261127-100000-synology-ssl-vpn-install.md : sidecar exists but remote file is gone.
  J=
FOUND sheet_row=949 H=OK repo=/home/jenkins/agent-framework action=snapshot-backup version=2.36.0
  I=
  J=branch=backup/pre-sync-20261126-162701 after=aligned the NAS tree to HEAD 85c3a103130f3c7c1b6c9f3b189d91d44f0d7fb2 (reset --h
FOUND sheet_row=950 H=OK 2575e23 repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=
  J=branch=master base=d384e52 commit=2575e23 after=uploaded 00-SNQ-wiki/inbox/session-20261127-100000-synology-ssl-vpn-install.md t
FOUND sheet_row=951 H=OK repo=/home/jenkins/agent-workspace action=snapshot-backup version=2.36.0
  I=
  J=
FOUND sheet_row=952 H=OK 13877ed repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=13877ed after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=953 H=OK 2575e23 repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=2575e23
FOUND sheet_row=954 H=OK 13877ed repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=13877ed
FOUND sheet_row=955 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:13877ed8 rumilu repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=upload-guard: refusing to overwrite 'project/synology-agent-script-maintain/STATE.md'. upstream changed this file since your base (e3c997a3315e646d1893a6c4e261afffd8585bea). Re-read it (read -Ref), re
  J=base=e3c997a
FOUND sheet_row=956 H=OK repo=/home/jenkins/agent-knowledge action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261126-162954-clone after=pushed branch backup/pre-sync-20261126-162954-clone to origin (c192b3b43bc76b3ef
FOUND sheet_row=957 H=OK 78f5401 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=2575e23 commit=78f5401 after=pushed to origin (master)
FOUND sheet_row=958 H=OK repo=/home/jenkins/agent-knowledge action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261126-163015-clone after=pushed branch backup/pre-sync-20261126-163015-clone to origin (2aeb57e608d3f2c5a
FOUND sheet_row=959 H=FAIL:DIVERGED_DIRTY_WORKTREE repo=/home/jenkins/agent-workspace action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-workspace (master) precheck failed
  J=git-sync-upload-ahead: agent-workspace (master) has diverged -- origin/master is not an ancestor of HEAD, and the local working tree is dirty (?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c1/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c10/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c11/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c12/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c13/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c14/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c2/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-
FOUND sheet_row=960 H=OK 2668c1e repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=2575e23 commit=2668c1e after=pushed to origin (master)
FOUND sheet_row=961 H=OK repo=/home/jenkins/agent-knowledge action=push-branch version=2.36.0
  I=
  J=branch=backup/sync-local-clone-20261125113514,backup/sync-local-clone-20261125114221,backup/sync-local-clone-20261125145335,backup/sync-local-clone-20261125160409 after=pushed branch backup/sync-local-clone-20261125160409 to origin (e0e36d33e50a90cd
FOUND sheet_row=962 H=OK 4220c47 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master commit=4220c47 after=pushed to origin (master)
FOUND sheet_row=963 H=OK repo=/home/jenkins/agent-knowledge action=push-branch version=2.36.0
  I=
  J=branch=backup/sync-local-clone-20261125114221,backup/sync-local-clone-20261125145335,backup/sync-local-clone-20261125160409
FOUND sheet_row=964 H=OK 4220c47 repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=4220c47 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=965 H=OK repo=/home/jenkins/agent-space-rumi action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261118-180806-clone,backup/pre-sync-20261119-023042-clone,backup/pre-sync-20261119-051111-clone,backup/pre-sync-20261124-075348-clone after=pushed branch backup/pre-sync-20261124-075348-clone to origin (b1a8decede490d54e
FOUND sheet_row=966 H=FAIL:DIRTY_WORKTREE repo=/home/jenkins/agent-workspace action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-workspace (master) local alignment failed
  J=git-sync-upload-ahead: upload to NAS succeeded, but local working tree is dirty -- stopping before local alignment, no checkout -B performed. Dirty files: ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c1/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c10/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c11/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c12/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c13/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c14/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c2/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyrami
FOUND sheet_row=967 H=OK repo=/home/jenkins/agent-space-rumi action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261118-180806-clone,backup/pre-sync-20261119-023042-clone,backup/pre-sync-20261119-051111-clone,backup/pre-sync-20261124-075348-clone
FOUND sheet_row=968 H=OK e0599ec repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=13877ed commit=e0599ec after=pushed to origin (master)
FOUND sheet_row=969 H=OK repo=/home/jenkins/agent-knowledge action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261126-162954-clone@c192b3b43bc76b3ef9915202799a709773dabb52,backup/pre-sync-20261126-163015-clone@2aeb57e608d3f2c5a72be199a42ec758b433e36e,backup/sync-local-clone-20261125145335@36cf5fa0747c4da6d72f5a5f25bbb1d4bd2aa2a3,backup/sync-local-clone-20261125160409@e0e36d33e50a90cd1d766052e4638aa04f8a4ec4 after=deleted branch backup/sync-local-clone-20261125160409 (tip e0e36d33e50a90cd1d766
FOUND sheet_row=970 H=OK d858a55 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=4220c47 commit=d858a55 after=pushed to origin (master)
FOUND sheet_row=971 H=OK e0599ec repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=e0599ec after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=972 H=OK repo=/home/jenkins/agent-framework action=bundle-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261126-162701@b218009ab9bf0e9e93b8a9d7d897d793f4fd4ba1 after=bundle /home/jenkins/git-bundles/agent-framework/backup__pre-sync-20261126-16270
FOUND sheet_row=973 H=OK repo=/home/jenkins/agent-framework action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261126-162701@b218009ab9bf0e9e93b8a9d7d897d793f4fd4ba1 after=deleted branch backup/pre-sync-20261126-162701 (tip b218009ab9bf0e9e93b8a9d7d897
FOUND sheet_row=974 H=OK c582379 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=4220c47 commit=c582379 after=pushed to origin (master)
FOUND sheet_row=975 H=OK repo=/home/jenkins/agent-knowledge action=bundle-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261123-065320-clone@cb2214ae35c77f4d5f0e177d2a8252daed9ac350,backup/sync-local-clone-20261125113514@5204c8c21414b29488199cac928fc17e160118ae,backup/sync-local-clone-20261125114221@05d4581e3c1aec7c71962224eca5a5bb8054a5c8,pyr-tmp@597aea345017d6092e496163c2a433a0aaffb611 after=bundle /home/jenkins/git-bundles/agent-knowledge/pyr-tmp-597aea345017.bundle (20
FOUND sheet_row=976 H=OK c582379 repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=c582379 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=977 H=FAIL:DIRTY_WORKTREE repo=/home/jenkins/agent-workspace action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-workspace (master) local alignment failed
  J=git-sync-upload-ahead: upload to NAS succeeded, but local working tree is dirty -- stopping before local alignment, no checkout -B performed. Dirty files: ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c1/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c10/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c11/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c12/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c13/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c14/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyramid-principle-restyle-20261117-split-c2/, ?? asset-maintain/agent-workspace-maintain/delegate/todo-slides-pyrami
FOUND sheet_row=978 H=OK ca370eb repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=c582379 commit=ca370eb after=pushed to origin (master)
FOUND sheet_row=979 H=FAIL:BRANCH_NOT_SYNCED repo=/home/jenkins/agent-space-rumi action=push-branch version=2.36.0
  I=not equal on both hops: backup/pre-sync-20261127-003802 SECRET_SCANNER_REJECTED
  J=branch=backup/pre-sync-20261127-003802
FOUND sheet_row=980 H=OK e4bea1a repo=/home/jenkins/agent-space-rumi action=write-commit version=2.36.0
  I=
  J=branch=master base=13877ed commit=e4bea1a after=uploaded project/close-check-rumi/memory/machines/10202-DT-005/_snapshot.txt to
FOUND sheet_row=981 H=FAIL:BRANCH_NOT_SYNCED repo=/home/jenkins/agent-space-rumi action=push-branch version=2.36.0
  I=not equal on both hops: backup/pre-sync-20261127-003802 SECRET_SCANNER_REJECTED
  J=branch=backup/pre-sync-20261127-003802
FOUND sheet_row=982 H=FAIL:BASELINE_REFUSED repo=/home/jenkins/agent-space-rumi action=write-commit version=2.36.0
  I=Refusing to overwrite project/close-check-rumi/memory/PLAN.md : remote changed since you last read it.
  J=
FOUND sheet_row=983 H=FAIL:BRANCH_NOT_SYNCED repo=/home/jenkins/agent-space-rumi action=push-branch version=2.36.0
  I=not equal on both hops: backup/pre-sync-20261127-003802 SECRET_SCANNER_REJECTED
  J=branch=backup/pre-sync-20261127-003802
FOUND sheet_row=984 H=OK a101290 repo=/home/jenkins/agent-space-rumi action=write-commit version=2.36.0
  I=
  J=branch=master base=e4bea1a commit=a101290 after=uploaded project/close-check-rumi/memory/PLAN.md to the NAS working tree and com
FOUND sheet_row=985 H=FAIL:BRANCH_NOT_SYNCED repo=/home/jenkins/agent-space-rumi action=push-branch version=2.36.0
  I=not equal on both hops: backup/pre-sync-20261127-003802 SECRET_SCANNER_REJECTED
  J=branch=backup/pre-sync-20261127-003802
FOUND sheet_row=986 H=OK repo=/home/jenkins/agent-space-rumi action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261118-180806-clone@acadeaca73539cdad17d7174c0189b2599fe88ec,backup/pre-sync-20261119-023042-clone@d1f4faa3ebd58793cb17eac6d8b98e3333bd0667,backup/pre-sync-20261119-051111-clone@caedd541a13c0db985f4d975f527e816f51c8798,backup/pre-sync-20261124-075348-clone@b1a8decede490d54e55faa93c7399103143529a8 after=deleted branch backup/pre-sync-20261124-075348-clone (tip b1a8decede490d54e55faa
FOUND sheet_row=987 H=OK repo=/home/jenkins/agent-space-rumi action=bundle-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261127-003802@a6366e3387e05634caa2eda3f374193ee2a2aed2 after=bundle /home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261127-0038
FOUND sheet_row=988 H=OK repo=/home/jenkins/agent-space-rumi action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261127-003802@a6366e3387e05634caa2eda3f374193ee2a2aed2 after=deleted branch backup/pre-sync-20261127-003802 (tip a6366e3387e05634caa2eda3f374
FOUND sheet_row=989 H=OK repo=/home/jenkins/agent-framework action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261126-031333,backup/pre-sync-20261126-162701 after=pushed branch backup/pre-sync-20261126-162701 to origin (b218009ab9bf0e9e93b8a9d
FOUND sheet_row=990 H=OK repo=/home/jenkins/agent-knowledge action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261126-162954-clone,backup/pre-sync-20261126-163015-clone after=pushed branch backup/pre-sync-20261126-163015-clone to origin (2aeb57e608d3f2c5a
FOUND sheet_row=991 H=OK a43a5be repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=a43a5be after=pushed to origin (master)
FOUND sheet_row=992 H=OK repo=/home/jenkins/agent-knowledge action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261123-065320-clone@cb2214ae35c77f4d5f0e177d2a8252daed9ac350,backup/sync-local-clone-20261125113514@5204c8c21414b29488199cac928fc17e160118ae,backup/sync-local-clone-20261125114221@05d4581e3c1aec7c71962224eca5a5bb8054a5c8,pyr-tmp@597aea345017d6092e496163c2a433a0aaffb611 after=deleted branch pyr-tmp (tip 597aea345017d6092e496163c2a433a0aaffb611) on origin
FOUND sheet_row=993 H=OK 8c18484 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=a101290 commit=8c18484 after=pushed to origin (master)
FOUND sheet_row=994 H=OK repo=/home/jenkins/agent-framework action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261126-031333@d19245ebf2e30877d5f8e71f3740400fd5e71dd4,backup/pre-sync-20261126-162701@b218009ab9bf0e9e93b8a9d7d897d793f4fd4ba1 after=deleted branch backup/pre-sync-20261126-162701 (tip b218009ab9bf0e9e93b8a9d7d897
FOUND sheet_row=995 H=OK repo=/home/jenkins/agent-knowledge action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261123-065320-clone@cb2214ae35c77f4d5f0e177d2a8252daed9ac350,backup/pre-sync-20261126-162954-clone@c192b3b43bc76b3ef9915202799a709773dabb52,backup/pre-sync-20261126-163015-clone@2aeb57e608d3f2c5a72be199a42ec758b433e36e,backup/sync-local-clone-20261125113514@5204c8c21414b29488199cac928fc17e160118ae,backup/sync-local-clone-20261125114221@05d4581e3c1aec7c71962224eca5a5bb8054a5c8,pyr-tmp@597aea345017d6092e496163c2a433a0aaffb611 after=deleted branch backup/pre-sync-20261126-163015-clone (tip 2aeb57e608d3f2c5a72be1
FOUND sheet_row=996 H=OK 8c18484 repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=8c18484 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=997 H=OK repo=/home/jenkins/agent-workspace action=bundle-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261125-081942-clone@0edb00648de593bbcacd8e9e9db0c1b2113f5057,backup/pre-sync-20261125-125332@ca31a0ae02ad506e35a1878944101a47b63a0bbd,backup/pre-sync-20261126-031419@92663bbc694ed6b821f19dfb63b15a7f3e88ec58,backup/pre-sync-20261126-065108-clone@bce91741f6badd72e3717ae27a0745fa3893dc1c,backup/pre-sync-20261126-145004@c14f0d0aee8da507cc456ae3798fe2f11d694e26,backup/pre-sync-20261126-162550@204316cf71db961b2eb1d7de460481fd5109f2ad after=bundle /home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261126-16255
FOUND sheet_row=998 H=OK e4e909b repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=
  J=branch=master commit=e4e909b after=uploaded 00-SNQ-wiki/inbox/session-20261127-110000-close-check-run-pitfalls.md t
FOUND sheet_row=999 H=OK repo=/home/jenkins/agent-workspace action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261125-081942-clone@0edb00648de593bbcacd8e9e9db0c1b2113f5057,backup/pre-sync-20261125-125332@ca31a0ae02ad506e35a1878944101a47b63a0bbd,backup/pre-sync-20261126-031419@92663bbc694ed6b821f19dfb63b15a7f3e88ec58,backup/pre-sync-20261126-065108-clone@bce91741f6badd72e3717ae27a0745fa3893dc1c,backup/pre-sync-20261126-145004@c14f0d0aee8da507cc456ae3798fe2f11d694e26,backup/pre-sync-20261126-162550@204316cf71db961b2eb1d7de460481fd5109f2ad,pre-merge-tmp@32b3dcf6c97f3bc7952d7cd7735c81d452338cf0 after=deleted branch pre-merge-tmp (tip 32b3dcf6c97f3bc7952d7cd7735c81d452338cf0) on o
FOUND sheet_row=1000 H=OK repo=/home/jenkins/agent-space-rumi action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261118-180806-clone,backup/pre-sync-20261119-023042-clone,backup/pre-sync-20261119-051111-clone,backup/pre-sync-20261124-075348-clone after=pushed branch backup/pre-sync-20261124-075348-clone to origin (b1a8decede490d54e
FOUND sheet_row=1001 H=OK 8cb472d repo=/home/jenkins/agent-workspace action=write-commit version=2.35.0
  I=
  J=branch=master base=6c734b4 commit=8cb472d after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-result-check-2026110
FOUND sheet_row=1002 H=OK repo=/home/jenkins/agent-space-rumi action=bundle-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261118-180806-clone@acadeaca73539cdad17d7174c0189b2599fe88ec,backup/pre-sync-20261119-023042-clone@d1f4faa3ebd58793cb17eac6d8b98e3333bd0667,backup/pre-sync-20261119-051111-clone@caedd541a13c0db985f4d975f527e816f51c8798,backup/pre-sync-20261124-075348-clone@b1a8decede490d54e55faa93c7399103143529a8 after=bundle /home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261124-0753
FOUND sheet_row=1003 H=OK repo=/home/jenkins/agent-space-rumi action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261118-180806-clone@acadeaca73539cdad17d7174c0189b2599fe88ec,backup/pre-sync-20261119-023042-clone@d1f4faa3ebd58793cb17eac6d8b98e3333bd0667,backup/pre-sync-20261119-051111-clone@caedd541a13c0db985f4d975f527e816f51c8798,backup/pre-sync-20261124-075348-clone@b1a8decede490d54e55faa93c7399103143529a8 after=deleted branch backup/pre-sync-20261124-075348-clone (tip b1a8decede490d54e55faa
FOUND sheet_row=1004 H=OK 2264d16 repo=/home/jenkins/agent-workspace action=write-commit version=2.35.0
  I=
  J=branch=master base=8cb472d commit=2264d16 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-result-check-2026110
FOUND sheet_row=1005 H=OK 52979c6 repo=/home/jenkins/agent-workspace action=write-commit version=2.35.0
  I=
  J=branch=master base=2264d16 commit=52979c6 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-result-check-2026110
FOUND sheet_row=1006 H=OK b7706a9 repo=/home/jenkins/agent-workspace action=write-commit version=2.35.0
  I=
  J=branch=master base=52979c6 commit=b7706a9 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-result-check-2026110
FOUND sheet_row=1007 H=FAIL:BRANCH_NOT_SYNCED repo=/home/jenkins/agent-space-rumi action=push-branch version=2.36.0
  I=not equal on both hops: backup/pre-sync-20261127-clone-local-a873979 SECRET_SCANNER_REJECTED
  J=branch=backup/pre-sync-20261127-clone-local-a873979
FOUND sheet_row=1008 H=OK 5e8aae9 repo=/home/jenkins/agent-workspace action=write-commit version=2.35.0
  I=
  J=branch=master base=b7706a9 commit=5e8aae9 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-result-check-2026110
FOUND sheet_row=1009 H=FAIL:BRANCH_NOT_SYNCED repo=/home/jenkins/agent-space-rumi action=push-branch version=2.36.0
  I=not equal on both hops: backup/pre-sync-20261127-clone-local-a873979 SECRET_SCANNER_REJECTED
  J=branch=backup/pre-sync-20261127-clone-local-a873979
FOUND sheet_row=1010 H=FAIL:BRANCH_NOT_SYNCED repo=/home/jenkins/agent-space-rumi action=push-branch version=2.36.0
  I=not equal on both hops: backup/pre-sync-20261127-clone-local-a873979 SECRET_SCANNER_REJECTED
  J=branch=backup/pre-sync-20261127-clone-local-a873979
FOUND sheet_row=1011 H=OK 236af1b repo=/home/jenkins/agent-workspace action=write-commit version=2.35.0
  I=
  J=branch=master base=5e8aae9 commit=236af1b after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-result-check-2026110
FOUND sheet_row=1012 H=OK 3351870 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=8c18484 commit=3351870 after=pushed to origin (master)
FOUND sheet_row=1013 H=OK ac100ff repo=/home/jenkins/agent-workspace action=write-commit version=2.35.0
  I=
  J=branch=master base=236af1b commit=ac100ff after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-result-check-2026110
FOUND sheet_row=1014 H=FAIL:UPSTREAM_TIP_UNVERIFIABLE repo=/home/jenkins/agent-workspace action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-workspace (master) precheck failed
  J=git-sync-upload-ahead: 上游無法驗證 -- the real upstream tip of master could not be read from the NAS leg; nothing was uploaded.
FOUND sheet_row=1015 H=OK e62a40f repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=236af1b commit=e62a40f after=pushed to origin (master)
FOUND sheet_row=1016 H=OK repo=/home/jenkins/agent-space-rumi action=bundle-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261127-clone-local-a873979@a873979608ff306d61246acf7a8bf44d1868540e after=bundle /home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261127-clon
FOUND sheet_row=1017 H=OK repo=/home/jenkins/agent-space-rumi action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261127-clone-local-a873979@a873979608ff306d61246acf7a8bf44d1868540e after=deleted branch backup/pre-sync-20261127-clone-local-a873979 (tip a873979608ff306
FOUND sheet_row=1018 H=OK 2ec3d66 repo=/home/jenkins/agent-workspace action=write-commit version=2.35.0
  I=
  J=branch=master base=ac100ff commit=2ec3d66 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-result-check-2026110
FOUND sheet_row=1019 H=OK repo=/home/jenkins/agent-framework action=push-branch version=2.36.0
  I=
  J=branch=dsm-adopt after=pushed branch dsm-adopt to origin (a9cccc17123b17c2666287584613e562d2adcc24)
FOUND sheet_row=1020 H=OK 002cd83 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=8c18484 commit=002cd83 after=pushed to origin (master)
FOUND sheet_row=1021 H=OK 4c0f5de repo=/home/jenkins/agent-workspace action=write-commit version=2.35.0
  I=
  J=branch=master base=2ec3d66 commit=4c0f5de after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-result-check-2026110
FOUND sheet_row=1022 H=OK 002cd83 repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=002cd83 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1023 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:002cd830 rumilu repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=upload-guard: refusing to overwrite 'project/close-check-rumi/STATE.md'. upstream changed this file since your base (8c184847244d49b8abe2fbd8209e52f3e170e597). Re-read it (read -Ref), reapply your edi
  J=base=8c18484
FOUND sheet_row=1024 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write-commit version=2.35.0
  I=-LocalFile not found: C:\AI_cowork\tmp\rc27$f.md
  J=
FOUND sheet_row=1025 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write-commit version=2.35.0
  I=-LocalFile not found: C:\AI_cowork\tmp\rc27$f.md
  J=
FOUND sheet_row=1026 H=OK 0912e1d repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=002cd83 commit=0912e1d after=pushed to origin (master)
FOUND sheet_row=1027 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write-commit version=2.35.0
  I=-LocalFile not found: C:\AI_cowork\tmp\rc27$f.md
  J=
FOUND sheet_row=1028 H=OK f7b4f2c repo=/home/jenkins/agent-workspace action=write-commit version=2.35.0
  I=
  J=branch=master commit=f7b4f2c after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-result-check-2026110
FOUND sheet_row=1029 H=OK repo=/home/jenkins/agent-framework action=retire-branch version=2.36.0
  I=
  J=branch=dsm-adopt@a9cccc17123b17c2666287584613e562d2adcc24 after=deleted branch dsm-adopt (tip a9cccc17123b17c2666287584613e562d2adcc24) on origi
FOUND sheet_row=1030 H=OK 305eda4 repo=/home/jenkins/agent-workspace action=write-commit version=2.35.0
  I=
  J=branch=master commit=305eda4 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-result-check-baselin
FOUND sheet_row=1031 H=OK repo=/home/jenkins/agent-knowledge action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261123-065320-clone,backup/pre-sync-20261126-162954-clone,backup/pre-sync-20261126-163015-clone,pyr-tmp after=pushed branch pyr-tmp to origin (597aea345017d6092e496163c2a433a0aaffb611)
FOUND sheet_row=1032 H=OK 28f10d3 repo=/home/jenkins/agent-workspace action=write-commit version=2.35.0
  I=
  J=branch=master base=a43a5be commit=28f10d3 after=uploaded synocam/synocam-web-ui-autotest/STATE.md to the NAS working tree and co
FOUND sheet_row=1033 H=OK 28f10d3 repo=/home/jenkins/agent-workspace action=write-commit version=2.35.0
  I=
  J=base=a43a5be commit=28f10d3 after=uploaded synocam/synocam-web-ui-autotest/STATE.md to the NAS working tree and co
FOUND sheet_row=1034 H=OK eedcc58 repo=/home/jenkins/agent-workspace action=write-commit version=2.35.0
  I=
  J=branch=master base=4c0f5de commit=eedcc58 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-result-check-2026110
FOUND sheet_row=1035 H=OK eedcc58 repo=/home/jenkins/agent-workspace action=write-commit version=2.35.0
  I=
  J=base=eedcc58 commit=eedcc58 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-result-check-2026110
FOUND sheet_row=1036 H=OK repo=/home/jenkins/agent-knowledge action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261123-065320-clone@cb2214ae35c77f4d5f0e177d2a8252daed9ac350,backup/pre-sync-20261126-162954-clone@c192b3b43bc76b3ef9915202799a709773dabb52,backup/pre-sync-20261126-163015-clone@2aeb57e608d3f2c5a72be199a42ec758b433e36e,pyr-tmp@597aea345017d6092e496163c2a433a0aaffb611 after=deleted branch pyr-tmp (tip 597aea345017d6092e496163c2a433a0aaffb611) on origin
FOUND sheet_row=1037 H=OK 29250aa repo=/home/jenkins/agent-workspace action=write-commit version=2.35.0
  I=
  J=branch=master base=eedcc58 commit=29250aa after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-result-check-2026110
FOUND sheet_row=1038 H=OK repo=/home/jenkins/agent-workspace action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261125-081942-clone,backup/pre-sync-20261125-125332,backup/pre-sync-20261126-031419,backup/pre-sync-20261126-065108-clone,backup/pre-sync-20261126-145004,backup/pre-sync-20261126-162550,pre-merge-tmp after=pushed branch pre-merge-tmp to origin (32b3dcf6c97f3bc7952d7cd7735c81d452338cf0)
FOUND sheet_row=1039 H=OK 0912e1d repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=0912e1d after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1040 H=OK repo=/home/jenkins/agent-workspace action=retire-branch version=2.36.0
  I=
  J=branch=pre-merge-tmp@32b3dcf6c97f3bc7952d7cd7735c81d452338cf0,backup/pre-sync-20261125-125332@ca31a0ae02ad506e35a1878944101a47b63a0bbd,backup/pre-sync-20261126-031419@92663bbc694ed6b821f19dfb63b15a7f3e88ec58,backup/pre-sync-20261126-162550@204316cf71db961b2eb1d7de460481fd5109f2ad after=deleted branch backup/pre-sync-20261126-162550 (tip 204316cf71db961b2eb1d7de4604
FOUND sheet_row=1041 H=OK repo=/home/jenkins/agent-workspace action=bundle-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261125-081942-clone@0edb00648de593bbcacd8e9e9db0c1b2113f5057,backup/pre-sync-20261126-065108-clone@bce91741f6badd72e3717ae27a0745fa3893dc1c,backup/pre-sync-20261126-145004@c14f0d0aee8da507cc456ae3798fe2f11d694e26 after=bundle /home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261126-14500
FOUND sheet_row=1042 H=OK repo=/home/jenkins/agent-workspace action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261125-081942-clone@0edb00648de593bbcacd8e9e9db0c1b2113f5057,backup/pre-sync-20261126-065108-clone@bce91741f6badd72e3717ae27a0745fa3893dc1c,backup/pre-sync-20261126-145004@c14f0d0aee8da507cc456ae3798fe2f11d694e26 after=deleted branch backup/pre-sync-20261126-145004 (tip c14f0d0aee8da507cc456ae3798f
FOUND sheet_row=1043 H=OK e048bf0 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=29250aa commit=e048bf0 after=pushed to origin (master)
FOUND sheet_row=1044 H=OK d1fd3c9 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=e048bf0 commit=d1fd3c9 after=pushed to origin (master)
FOUND sheet_row=1045 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=-LocalFile not found: C:\AI_cowork\tmp\t7\ws${P//\//\}
  J=
FOUND sheet_row=1046 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:d1fd3c94 c repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=upload-guard: refusing to overwrite 'synocam/synocam-web-ui-autotest/runtime/items/todo-test0006-dc800-legal-resolutions-table.md'. the file exists upstream and no -BaseCommit was given. Declare the c
  J=
FOUND sheet_row=1047 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=d1fd3c9 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-test0006-dc800-legal
FOUND sheet_row=1048 H=OK 48d3931 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=d1fd3c9 commit=48d3931 after=pushed to origin (master)
FOUND sheet_row=1049 H=OK 4fba4d7 repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=4fba4d7 after=pushed to origin (master)
FOUND sheet_row=1050 H=OK b0f123c repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=b0f123c after=pushed to origin (master)
FOUND sheet_row=1051 H=OK f514911 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=0912e1d commit=f514911 after=pushed to origin (master)
FOUND sheet_row=1052 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=b0f123c after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-test0006-dc800-legal
FOUND sheet_row=1053 H=OK 3ee0da8 repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=3ee0da8 after=pushed to origin (master)
FOUND sheet_row=1054 H=FAIL:UPLOAD_BASE_BEHIND repo=/home/jenkins/agent-workspace action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-workspace (master) precheck failed
  J=git-sync-upload-ahead: origin/master (3ee0da8ac02602e31de788ac80d507d8d9236495) is behind the real upstream tip b0f123c9af6bd36f1382b37bb54b5df1f3b959da, which the NAS main tree already has; nothing was uploaded. Run git fetch origin, then retry.
FOUND sheet_row=1055 H=OK 2a130bc repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=3ee0da8 commit=2a130bc after=pushed to origin (master)
FOUND sheet_row=1056 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=2a130bc after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-test0006-dc800-legal
FOUND sheet_row=1057 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=2a130bc after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-test0006-dc800-legal
FOUND sheet_row=1058 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=2a130bc after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-test0006-dc800-legal
FOUND sheet_row=1059 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=2a130bc after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-test0006-dc800-legal
FOUND sheet_row=1060 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=2a130bc after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-test0006-dc800-legal
FOUND sheet_row=1061 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=2a130bc after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-test0006-dc800-legal
FOUND sheet_row=1062 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=2a130bc after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-test0006-dc800-legal
FOUND sheet_row=1063 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=2a130bc after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-test0006-dc800-legal
FOUND sheet_row=1064 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=2a130bc after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-test0006-dc800-legal
FOUND sheet_row=1065 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=2a130bc after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-test0006-dc800-legal
FOUND sheet_row=1066 H=OK 9fa1631 repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=9fa1631 after=pushed to origin (master)
FOUND sheet_row=1067 H=OK f8c3437 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=f514911 commit=f8c3437 after=pushed to origin (master)
FOUND sheet_row=1068 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=9fa1631 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-test0006-dc800-legal
FOUND sheet_row=1069 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=9fa1631 after=uploaded synocam/synocam-web-ui-autotest/STATE.md to the NAS working tree (not c
FOUND sheet_row=1070 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=9fa1631 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-test0006-other-model
FOUND sheet_row=1071 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=9fa1631 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-test0006-dc800-legal
FOUND sheet_row=1072 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=9fa1631 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-test0006-dc800-legal
FOUND sheet_row=1073 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=9fa1631 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-test0006-dc800-legal
FOUND sheet_row=1074 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=9fa1631 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-test0006-dc800-legal
FOUND sheet_row=1075 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=9fa1631 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-test0006-dc800-legal
FOUND sheet_row=1076 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=9fa1631 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-test0006-dc800-legal
FOUND sheet_row=1077 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=9fa1631 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-test0006-dc800-legal
FOUND sheet_row=1078 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=9fa1631 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-test0006-dc800-legal
FOUND sheet_row=1079 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=9fa1631 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-test0006-dc800-legal
FOUND sheet_row=1080 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=9fa1631 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-test0006-dc800-legal
FOUND sheet_row=1081 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=9fa1631 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-test0006-dc800-legal
FOUND sheet_row=1082 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=9fa1631 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-test0006-dc800-legal
FOUND sheet_row=1083 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=9fa1631 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-test0006-dc800-legal
FOUND sheet_row=1084 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=9fa1631 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-test0006-dc800-legal
FOUND sheet_row=1085 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=-MessageFile not found: msg2.txt
  J=
FOUND sheet_row=1086 H=OK c175be4 repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=c175be4 after=pushed to origin (master)
FOUND sheet_row=1087 H=OK repo=/home/jenkins/agent-workspace action=write version=2.35.0
  I=
  J=base=c175be4 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-test0006-dc800-legal
FOUND sheet_row=1088 H=OK 23ba702 repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=23ba702 after=pushed to origin (master)
FOUND sheet_row=1089 H=OK 1463cd0 repo=/home/jenkins/agent-workspace action=write-commit version=2.35.0
  I=
  J=branch=master base=23ba702 commit=1463cd0 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-phase4-fc600-fisheye
FOUND sheet_row=1090 H=OK d336e1d repo=/home/jenkins/agent-workspace action=write-commit version=2.35.0
  I=
  J=branch=master base=1463cd0 commit=d336e1d after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-phase4-fc600-fisheye
FOUND sheet_row=1091 H=OK 99a9f4f repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=d336e1d commit=99a9f4f after=pushed to origin (master)
FOUND sheet_row=1092 H=OK da478fc repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=99a9f4f commit=da478fc after=pushed to origin (master)
FOUND sheet_row=1093 H=OK e165272 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=da478fc commit=e165272 after=pushed to origin (master)
FOUND sheet_row=1094 H=OK e30b81d repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=f8c3437 commit=e30b81d after=pushed to origin (master)
FOUND sheet_row=1095 H=OK c8c11cd repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=e165272 commit=c8c11cd after=pushed to origin (master)
FOUND sheet_row=1096 H=OK repo=/home/jenkins/agent-workspace action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261125-081942-clone,backup/pre-sync-20261126-031419,backup/pre-sync-20261126-065108-clone,backup/sync-local-clone-20261125160826,backup-tmp-868,backup-tmp-aw-145737,backup-tmp-aw-final,backup-tmp-aw-run20261127,backup-tmp-local3,backup-tmp-run67,pre-merge-tmp after=pushed branch pre-merge-tmp to origin (32b3dcf6c97f3bc7952d7cd7735c81d452338cf0)
FOUND sheet_row=1097 H=OK repo=/home/jenkins/agent-workspace action=retire-branch version=2.36.0
  I=
  J=branch=backup-tmp-868@868a18395de3c5d251fd6142aba6c852fbca92b5,backup-tmp-aw-145737@3e0cc6ea864b384f13c661cc4141fb6e46aa58c6,backup-tmp-aw-final@8890276017562b4eec6092df6d88caf90db763a9,backup-tmp-aw-run20261127@ed940383cdb10d0eabc8dd2272ddf7bc78edbfe0,backup-tmp-run67@c5bf4b3c53da588f76d0ea85c0d8475258f5c38a,backup/pre-sync-20261126-031419@92663bbc694ed6b821f19dfb63b15a7f3e88ec58,backup/sync-local-clone-20261125160826@868a18395de3c5d251fd6142aba6c852fbca92b5 after=deleted branch backup/sync-local-clone-20261125160826 (tip 868a18395de3c5d251fd6
FOUND sheet_row=1098 H=OK repo=/home/jenkins/agent-workspace action=bundle-branch version=2.36.0
  I=
  J=branch=backup-tmp-local3@6e024077f13f742c7861ab840f51b2fd2a3f3e59,backup/pre-sync-20261125-081942-clone@0edb00648de593bbcacd8e9e9db0c1b2113f5057,backup/pre-sync-20261126-065108-clone@bce91741f6badd72e3717ae27a0745fa3893dc1c,pre-merge-tmp@32b3dcf6c97f3bc7952d7cd7735c81d452338cf0 after=bundle /home/jenkins/git-bundles/agent-workspace/pre-merge-tmp-32b3dcf6c97f.bund
FOUND sheet_row=1099 H=OK repo=/home/jenkins/agent-workspace action=retire-branch version=2.36.0
  I=
  J=branch=backup-tmp-local3@6e024077f13f742c7861ab840f51b2fd2a3f3e59,backup/pre-sync-20261125-081942-clone@0edb00648de593bbcacd8e9e9db0c1b2113f5057,backup/pre-sync-20261126-065108-clone@bce91741f6badd72e3717ae27a0745fa3893dc1c,pre-merge-tmp@32b3dcf6c97f3bc7952d7cd7735c81d452338cf0 after=deleted branch pre-merge-tmp (tip 32b3dcf6c97f3bc7952d7cd7735c81d452338cf0) on o
FOUND sheet_row=1100 H=OK e89e89a repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=c8c11cd commit=e89e89a after=pushed to origin (master)
FOUND sheet_row=1101 H=OK cb2812b repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=e30b81d commit=cb2812b after=pushed to origin (master)
FOUND sheet_row=1102 H=OK c83650a repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=e89e89a commit=c83650a after=pushed to origin (master)
FOUND sheet_row=1103 H=OK 3cacb42 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=c83650a commit=3cacb42 after=pushed to origin (master)
FOUND sheet_row=1104 H=OK de6c191 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=3cacb42 commit=de6c191 after=pushed to origin (master)
FOUND sheet_row=1105 H=OK 873b269 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=de6c191 commit=873b269 after=pushed to origin (master)
FOUND sheet_row=1106 H=OK d47ec92 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=873b269 commit=d47ec92 after=pushed to origin (master)
FOUND sheet_row=1107 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=-FileMapFile not found: C:/AI_cowork/tmp/t7/o/map3.json
  J=base=d47ec92
FOUND sheet_row=1108 H=OK 96e32fa repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=d47ec92 commit=96e32fa after=pushed to origin (master)
FOUND sheet_row=1109 H=OK 7be6b62 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=96e32fa commit=7be6b62 after=pushed to origin (master)
FOUND sheet_row=1110 H=OK 8701bc9 repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=
  J=branch=master commit=8701bc9 after=pushed to origin (master)
FOUND sheet_row=1111 H=FAIL:ARGUMENT_INVALID repo=/home/jenkins/agent-workspace action=nas-commit-native version=2.35.0
  I=-BranchName required. Example: -BranchName master
  J=
FOUND sheet_row=1112 H=OK 881c53c repo=/home/jenkins/agent-workspace action=nas-commit-native version=2.35.0
  I=
  J=branch=master commit=881c53c after=pushed to origin (master)
FOUND sheet_row=1113 H=OK 70ee972 repo=/home/jenkins/agent-workspace action=write-commit version=2.35.0
  I=
  J=branch=master base=881c53c commit=70ee972 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-test0037-merge-maste
FOUND sheet_row=1114 H=OK 18093f5 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=e165272 commit=18093f5 after=pushed to origin (master)
FOUND sheet_row=1115 H=OK 2e99f6b repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=85c3a10 commit=2e99f6b after=pushed to origin (master)
FOUND sheet_row=1116 H=OK 18093f5 repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=18093f5 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1117 H=OK 4f2dc83 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=18093f5 commit=4f2dc83 after=pushed to origin (master)
FOUND sheet_row=1118 H=OK a2eb638 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=4f2dc83 commit=a2eb638 after=pushed to origin (master)
FOUND sheet_row=1119 H=OK 61a6cba repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=a2eb638 commit=61a6cba after=pushed to origin (master)
FOUND sheet_row=1120 H=OK d402fb0 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=61a6cba commit=d402fb0 after=pushed to origin (master)
FOUND sheet_row=1121 H=OK 0a2ba6d repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=d402fb0 commit=0a2ba6d after=pushed to origin (master)
FOUND sheet_row=1122 H=OK 924967b repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=0a2ba6d commit=924967b after=pushed to origin (master)
FOUND sheet_row=1123 H=LOCK_TIMEOUT:10202-DT-007:13288:d6382ee9 repo=/home/jenkins/agent-workspace action=nas-commit-native version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-007:13288:d6382ee9; AgeSec=145}
  J=branch=master
FOUND sheet_row=1124 H=FAIL:NOISE_REFUSED; SHEET_DOWN repo=/home/jenkins/agent-workspace action=nas-commit-native version=2.36.0
  I=publish refused: working tree has changes outside -Paths scope.
  J=branch=master
FOUND sheet_row=1125 H=OTHER:PARTIAL PUSH_FAILED_COMMIT_KEPT repo=/home/jenkins/agent-workspace action=nas-commit-native version=2.36.0
  I=
  J=branch=master commit=5f6423f after=commit created in NAS working tree
FOUND sheet_row=1126 H=OK 6fbd45a repo=/home/jenkins/agent-space-rumi action=nas-commit-native version=2.36.0
  I=
  J=branch=master commit=6fbd45a after=pushed to origin (master)
FOUND sheet_row=1127 H=FAIL:ARGUMENT_INVALID repo=/home/jenkins/agent-workspace action=publish version=2.36.0
  I=Commit message required. Options: -Message '<short msg>' or -MessageFile <path> (preferred for multi-line / CJK).
  J=branch=master
FOUND sheet_row=1128 H=OTHER:PARTIAL PUSH_FAILED_COMMIT_KEPT repo=/home/jenkins/agent-workspace action=nas-commit-native version=2.36.0
  I=
  J=branch=master commit=3b35200 after=commit created in NAS working tree
FOUND sheet_row=1129 H=FAIL:SSH_FAILED repo=/home/jenkins/agent-workspace action=publish version=2.35.0
  I=SSH step failed (exit 1): pull --rebase
  J=commit=0b418e5 after=commit created in NAS working tree
FOUND sheet_row=1130 H=OK 3678189 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=base=0a2ba6d commit=3678189 after=uploaded asset-maintain/token-saving/items/todo-ts-pass-after-owner-items-202611
FOUND sheet_row=1131 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=realign-main-tree version=2.36.0
  I=realign-main-tree refused: the NAS main tree has uncommitted changes:
  J=branch=master
FOUND sheet_row=1132 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=-FileMapFile not found: C:ClaudeCodetmpwikimap.json
  J=base=3678189
FOUND sheet_row=1133 H=OK 5c26165 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=3678189 commit=5c26165 after=pushed to origin (master)
FOUND sheet_row=1134 H=OK d1daef8 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.35.0
  I=
  J=branch=master base=6fbd45a commit=d1daef8 after=pushed to origin (master)
FOUND sheet_row=1135 H=OK repo=/home/jenkins/agent-workspace action=snapshot-backup version=2.35.0
  I=
  J=branch=backup/pre-sync-20261127-075014 after=aligned the NAS tree to HEAD 0b418e542f8910fe12ebf97b1bcc9f691b5e6595 (reset --h
FOUND sheet_row=1136 H=FAIL:LOCAL_COMMITS_NOT_SUPERSEDED repo=/home/jenkins/agent-workspace action=realign-main-tree version=2.35.0
  I=
  J=branch=master
FOUND sheet_row=1137 H=OK d1daef8 repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.35.0
  I=
  J=branch=master commit=d1daef8 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1138 H=OK repo=/home/jenkins/agent-framework action=snapshot-backup version=2.35.0
  I=
  J=branch=backup/pre-sync-20261127-075300 after=aligned the NAS tree to HEAD 2e99f6b1860134f907b79b3684558210d3c4420e (reset --h
FOUND sheet_row=1139 H=OK dca7565 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=d1daef8 commit=dca7565 after=pushed to origin (master)
FOUND sheet_row=1140 H=OK dca7565 repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=dca7565 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1141 H=OK repo=/home/jenkins/agent-knowledge action=push-branch version=2.35.0
  I=
  J=branch=backup/pre-sync-20261127-075341-clone after=pushed branch backup/pre-sync-20261127-075341-clone to origin (0cdc335e435fac6e6
FOUND sheet_row=1142 H=FAIL:ARGUMENT_INVALID repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=Refusing sync-upload-ahead: map.json is not valid JSON (fail-closed). parse error: 無法辨認逸出序列。 (15): [{"local":"C:\Users\Synology\.claude\tmp\ws-20261127b\session-20261127-close-check-rumi-fetch-upstrea
  J=branch=master
FOUND sheet_row=1143 H=OK repo=/home/jenkins/agent-knowledge action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261123-065320-clone,backup/pre-sync-20261126-162954-clone,backup/pre-sync-20261126-163015-clone,pyr-tmp after=pushed branch pyr-tmp to origin (597aea345017d6092e496163c2a433a0aaffb611)
FOUND sheet_row=1144 H=OK d1cd893 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master commit=d1cd893 after=pushed to origin (master)
FOUND sheet_row=1145 H=OK repo=/home/jenkins/agent-space-rumi action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-item51-option3-reset-20261004-121135,backup/pre-sync-20261021-close,backup/pre-sync-20261029-1150,backup/pre-sync-20261029-142546,backup/pre-sync-20261029-143205,backup/pre-sync-20261029-144423,backup/pre-sync-20261109-072125-clone,backup/pre-sync-20261118-180806-clone,backup/pre-sync-20261118-clone-space,backup/pre-sync-20261119-023042-clone,backup/pre-sync-20261119-051111-clone after=pushed branch backup/pre-sync-20261119-051111-clone to origin (caedd541a13c0db98
FOUND sheet_row=1146 H=OK ceb071c repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=dca7565 commit=ceb071c after=pushed to origin (master)
FOUND sheet_row=1147 H=OK ceb071c repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=ceb071c after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1148 H=OK repo=/home/jenkins/agent-knowledge action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261123-065320-clone@cb2214ae35c77f4d5f0e177d2a8252daed9ac350,backup/pre-sync-20261126-162954-clone@c192b3b43bc76b3ef9915202799a709773dabb52,backup/pre-sync-20261126-163015-clone@2aeb57e608d3f2c5a72be199a42ec758b433e36e,backup/pre-sync-20261127-075341-clone@0cdc335e435fac6e6336f50633477a6eb6cf7ad2,pyr-tmp@597aea345017d6092e496163c2a433a0aaffb611 after=deleted branch pyr-tmp (tip 597aea345017d6092e496163c2a433a0aaffb611) on origin
FOUND sheet_row=1149 H=OK repo=/home/jenkins/agent-framework action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261127-075300@d489e1d5b681bca67b987f328555a0e5d978f6e1 after=deleted branch backup/pre-sync-20261127-075300 (tip d489e1d5b681bca67b987f328555
FOUND sheet_row=1150 H=OK repo=/home/jenkins/agent-space-rumi action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261021-close@dba3d7f777dfed9c034526960f5e335a7ae452d6,backup/pre-sync-20261029-1150@0e2bfdde06627c5956f4b069dba3dc90f0a263f6,backup/pre-sync-20261029-143205@836e0562d31f6575d9f272b452ca9883129c3526,backup/pre-sync-20261029-144423@b53174577f4e606140427a5c65e453e8979491bb,backup/pre-sync-20261109-072125-clone@ffc2e374df20f80f51085d251c99f6a442977c63,backup/pre-sync-20261118-180806-clone@acadeaca73539cdad17d7174c0189b2599fe88ec,backup/pre-sync-20261119-023042-clone@d1f4faa3ebd58793cb17eac6d8b98e3333bd0667,backup/pre-sync-20261119-051111-clone@caedd541a13c0db985f4d975f527e816f51c8798 after=deleted branch backup/pre-sync-20261119-051111-clone (tip caedd541a13c0db985f4d9
FOUND sheet_row=1151 H=OK repo=/home/jenkins/agent-workspace action=snapshot-backup version=2.36.0
  I=
  J=branch=backup/pre-sync-20261127-080020 after=aligned the NAS tree to HEAD 0b418e542f8910fe12ebf97b1bcc9f691b5e6595 (reset --h
FOUND sheet_row=1152 H=OK repo=/home/jenkins/agent-space-rumi action=bundle-branch version=2.36.0
  I=
  J=branch=backup/pre-item51-option3-reset-20261004-121135@310bc50e82f711b04a49f033c74a35b26d585c5d,backup/pre-sync-20261029-142546@ef1621ddc73085f3de8d7e6beca8dac62d20e9b2,backup/pre-sync-20261118-clone-space@591b07c318a9b85986cd0e843c6ab497c8013db7 after=bundle /home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261118-clon
FOUND sheet_row=1153 H=OK repo=/home/jenkins/agent-space-rumi action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-item51-option3-reset-20261004-121135@310bc50e82f711b04a49f033c74a35b26d585c5d,backup/pre-sync-20261029-142546@ef1621ddc73085f3de8d7e6beca8dac62d20e9b2,backup/pre-sync-20261118-clone-space@591b07c318a9b85986cd0e843c6ab497c8013db7 after=deleted branch backup/pre-sync-20261118-clone-space (tip 591b07c318a9b85986cd0e8
FOUND sheet_row=1154 H=FAIL:LOCAL_COMMITS_NOT_SUPERSEDED repo=/home/jenkins/agent-workspace action=realign-main-tree version=2.36.0
  I=
  J=branch=master
FOUND sheet_row=1155 H=OK ceb071c repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=ceb071c
FOUND sheet_row=1156 H=OK repo=/home/jenkins/agent-framework action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261127-075300 after=pushed branch backup/pre-sync-20261127-075300 to origin (d489e1d5b681bca67b987f3
FOUND sheet_row=1157 H=OK repo=/home/jenkins/agent-knowledge action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261123-065320-clone,backup/pre-sync-20261126-162954-clone,backup/pre-sync-20261126-163015-clone,backup/pre-sync-20261127-075341-clone,pyr-tmp after=pushed branch pyr-tmp to origin (597aea345017d6092e496163c2a433a0aaffb611)
FOUND sheet_row=1158 H=OK repo=/home/jenkins/agent-space-rumi action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-item51-option3-reset-20261004-121135,backup/pre-sync-20261029-1150,backup/pre-sync-20261029-142546,backup/pre-sync-20261109-072125-clone,backup/pre-sync-20261118-180806-clone,backup/pre-sync-20261118-clone-space,backup/pre-sync-20261119-023042-clone,backup/pre-sync-20261119-051111-clone,backup/pre-sync-20261124-075348-clone after=pushed branch backup/pre-sync-20261124-075348-clone to origin (b1a8decede490d54e
FOUND sheet_row=1159 H=OK repo=/home/jenkins/agent-framework action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261127-075300@d489e1d5b681bca67b987f328555a0e5d978f6e1 after=deleted branch backup/pre-sync-20261127-075300 (tip d489e1d5b681bca67b987f328555
FOUND sheet_row=1160 H=OK repo=/home/jenkins/agent-knowledge action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261123-065320-clone@cb2214ae35c77f4d5f0e177d2a8252daed9ac350,backup/pre-sync-20261126-162954-clone@c192b3b43bc76b3ef9915202799a709773dabb52,backup/pre-sync-20261126-163015-clone@2aeb57e608d3f2c5a72be199a42ec758b433e36e,backup/pre-sync-20261127-075341-clone@0cdc335e435fac6e6336f50633477a6eb6cf7ad2,pyr-tmp@597aea345017d6092e496163c2a433a0aaffb611 after=deleted branch pyr-tmp (tip 597aea345017d6092e496163c2a433a0aaffb611) on origin
FOUND sheet_row=1161 H=OK 882b9d7 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=ceb071c commit=882b9d7 after=pushed to origin (master)
FOUND sheet_row=1162 H=OK repo=/home/jenkins/agent-space-rumi action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261029-1150@0e2bfdde06627c5956f4b069dba3dc90f0a263f6,backup/pre-sync-20261109-072125-clone@ffc2e374df20f80f51085d251c99f6a442977c63,backup/pre-sync-20261118-180806-clone@acadeaca73539cdad17d7174c0189b2599fe88ec,backup/pre-sync-20261119-023042-clone@d1f4faa3ebd58793cb17eac6d8b98e3333bd0667,backup/pre-sync-20261119-051111-clone@caedd541a13c0db985f4d975f527e816f51c8798,backup/pre-sync-20261124-075348-clone@b1a8decede490d54e55faa93c7399103143529a8 after=deleted branch backup/pre-sync-20261124-075348-clone (tip b1a8decede490d54e55faa
FOUND sheet_row=1163 H=OK repo=/home/jenkins/agent-space-rumi action=bundle-branch version=2.36.0
  I=
  J=branch=backup/pre-item51-option3-reset-20261004-121135@310bc50e82f711b04a49f033c74a35b26d585c5d,backup/pre-sync-20261029-142546@ef1621ddc73085f3de8d7e6beca8dac62d20e9b2,backup/pre-sync-20261118-clone-space@591b07c318a9b85986cd0e843c6ab497c8013db7 after=bundle /home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261118-clon
FOUND sheet_row=1164 H=OK repo=/home/jenkins/agent-space-rumi action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-item51-option3-reset-20261004-121135@310bc50e82f711b04a49f033c74a35b26d585c5d,backup/pre-sync-20261029-142546@ef1621ddc73085f3de8d7e6beca8dac62d20e9b2,backup/pre-sync-20261118-clone-space@591b07c318a9b85986cd0e843c6ab497c8013db7 after=deleted branch backup/pre-sync-20261118-clone-space (tip 591b07c318a9b85986cd0e8
FOUND sheet_row=1165 H=FAIL:BASELINE_REFUSED repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=Refusing to overwrite asset-maintain/agent-workspace-maintain/STATE.md : no baseline recorded for ./awm-STATE.md.
  J=branch=master
FOUND sheet_row=1166 H=OK 3ed7eeb repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=7f3c525 commit=3ed7eeb after=pushed to origin (master)
FOUND sheet_row=1167 H=FAIL:DIVERGED_REBASE_CONFLICT repo=/home/jenkins/agent-space-rumi action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-space-rumi (master) precheck failed
  J=git-sync-upload-ahead: agent-space-rumi (master) has diverged and rebasing the local commits onto origin/master conflicted; the rebase was aborted and the local branch is unchanged. Nothing was uploaded. Merge origin/master into the local branch yourself (git merge origin/master), resolve it, then retry.
FOUND sheet_row=1168 H=FAIL:DIVERGED_DIRTY_WORKTREE repo=/home/jenkins/agent-workspace action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-workspace (master) precheck failed
  J=git-sync-upload-ahead: agent-workspace (master) has diverged -- origin/master is not an ancestor of HEAD, and the local working tree is dirty ( M asset-maintain/project-running-maintain/archive/done-self-test-orphan-child-powershell-crash-dialog-20261118/item.md), so the local commits cannot be rebased onto origin/master. Nothing was uploaded. Clean the working tree, or merge origin/master into the local branch first (git merge), then retry.
FOUND sheet_row=1169 H=FAIL:DIVERGED_REBASE_CONFLICT repo=/home/jenkins/agent-space-rumi action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-space-rumi (master) precheck failed
  J=git-sync-upload-ahead: agent-space-rumi (master) has diverged and rebasing the local commits onto origin/master conflicted; the rebase was aborted and the local branch is unchanged. Nothing was uploaded. Merge origin/master into the local branch yourself (git merge origin/master), resolve it, then retry.
FOUND sheet_row=1170 H=FAIL:DIVERGED_DIRTY_WORKTREE repo=/home/jenkins/agent-workspace action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-workspace (master) precheck failed
  J=git-sync-upload-ahead: agent-workspace (master) has diverged -- origin/master is not an ancestor of HEAD, and the local working tree is dirty ( M asset-maintain/project-running-maintain/archive/done-self-test-orphan-child-powershell-crash-dialog-20261118/item.md), so the local commits cannot be rebased onto origin/master. Nothing was uploaded. Clean the working tree, or merge origin/master into the local branch first (git merge), then retry.
FOUND sheet_row=1171 H=OK b810839 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=882b9d7 commit=b810839 after=pushed to origin (master)
FOUND sheet_row=1172 H=FAIL:NAS_NOT_PUSHED_TO_UPSTREAM repo=/home/jenkins/agent-workspace action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-workspace (master) precheck failed
  J=git-sync-upload-ahead: NOT PUSHED TO UPSTREAM -- the NAS main tree holds commits the real upstream tip 3ed7eeb0ce6355bf6adcfda86e1503d23741683c does not; run verify-published on the main tree before uploading. Nothing was uploaded.
FOUND sheet_row=1173 H=FAIL:DIVERGED_REBASE_CONFLICT repo=/home/jenkins/agent-space-rumi action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-space-rumi (master) precheck failed
  J=git-sync-upload-ahead: agent-space-rumi (master) has diverged and rebasing the local commits onto origin/master conflicted; the rebase was aborted and the local branch is unchanged. Nothing was uploaded. Merge origin/master into the local branch yourself (git merge origin/master), resolve it, then retry.
FOUND sheet_row=1174 H=STALE_TAKEOVER:10202-DT-007:9948:5675e4be repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=
FOUND sheet_row=1175 H=LOCK_TIMEOUT:10401-DT-010:4972:819d3ef6 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10401-DT-010:4972:819d3ef6; AgeSec=389}
  J=base=b810839
FOUND sheet_row=1176 H=LOCK_TIMEOUT:10401-DT-010:4972:819d3ef6 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10401-DT-010:4972:819d3ef6; AgeSec=508}
  J=base=b810839
FOUND sheet_row=1177 H=OK ad29192 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=b810839 commit=ad29192 after=pushed to origin (master)
FOUND sheet_row=1178 H=OK 32d3967 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=b810839 commit=32d3967 after=pushed to origin (master)
FOUND sheet_row=1179 H=FAIL:NOISE_REFUSED repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=publish refused: working tree has changes outside -Paths scope.
  J=base=3ed7eeb after=uploaded asset-maintain/project-running-maintain/STATE.md
FOUND sheet_row=1180 H=OTHER:PARTIAL PUSH_FAILED_COMMIT_KEPT repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=3ed7eeb commit=08f9707 after=commit created in NAS working tree
FOUND sheet_row=1181 H=OK 0202483 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=3ed7eeb commit=0202483 after=pushed to origin (master)
FOUND sheet_row=1182 H=OK d3863f2 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=32d3967 commit=d3863f2 after=pushed to origin (master)
FOUND sheet_row=1183 H=OK e92d2fa repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=74e3541 commit=e92d2fa after=pushed to origin (master)
FOUND sheet_row=1184 H=FAIL:ARGUMENT_INVALID repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=Refusing sync-upload-ahead: C:\ClaudeCode\tmp\am\filemap2.json is not valid JSON (fail-closed). parse error: 無法辨認逸出序列。 (16): [{"local": "C:\ClaudeCode\tmp\am\items\todo-simply-check-add-guide-over-blo
  J=base=e92d2fa
FOUND sheet_row=1185 H=OK ef0fb06 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=e92d2fa commit=ef0fb06 after=pushed to origin (master)
FOUND sheet_row=1186 H=FAIL:NOISE_REFUSED repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=publish refused: working tree has changes outside -Paths scope.
  J=branch=master base=0e85369
FOUND sheet_row=1187 H=FAIL:ARGUMENT_INVALID repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=Refusing sync-upload-ahead: C:\ClaudeCode\ws\map1.json is not valid JSON (fail-closed). parse error: 無法辨認逸出序列。 (15): [{"local":"C:\ClaudeCode\work\item.md","remote":"asset-maintain/asset-maintenance/i
  J=branch=master base=0e85369
FOUND sheet_row=1188 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=sync-upload-ahead -TempWorktree refused: the NAS main working tree has uncommitted changes that overlap this upload/delete scope (overlap):
  J=branch=master base=0e85369
FOUND sheet_row=1189 H=OTHER:PARTIAL PUSH_FAILED_COMMIT_KEPT repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=
  J=branch=master base=0e85369 commit=e6fe2fe after=uploaded asset-maintain/asset-maintenance/items/todo-simply-check-add-guide-over
FOUND sheet_row=1190 H=OTHER:PARTIAL PUSH_FAILED_COMMIT_KEPT repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=
  J=branch=master base=0e85369 commit=e6fe2fe after=uploaded asset-maintain/asset-maintenance/items/todo-simply-check-add-guide-over
FOUND sheet_row=1191 H=OK d97a939 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=0e85369 commit=d97a939 after=pushed to origin (master)
FOUND sheet_row=1192 H=OK e39fb1c repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=d97a939 commit=e39fb1c after=pushed to origin (master)
FOUND sheet_row=1193 H=OK dbb3938 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=e39fb1c commit=dbb3938 after=pushed to origin (master)
FOUND sheet_row=1194 H=FAIL:ARGUMENT_INVALID repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.36.0
  I=Refusing sync-upload-ahead: entry missing 'local' key: {"skills/simply-check/README.md":"C:/Users/Synology/.claude/agent-framework/skills/simply-check/README.md","skills/simply-check/SKILL.md":"C:/Use
  J=branch=master base=79d1c5e
FOUND sheet_row=1195 H=OK 14c76d4 repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=79d1c5e commit=14c76d4 after=pushed to origin (master)
FOUND sheet_row=1196 H=OK ecbb3e7 repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=14c76d4 commit=ecbb3e7 after=pushed to origin (master)
FOUND sheet_row=1197 H=OK 5aa2fe6 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=c92c47e commit=5aa2fe6 after=pushed to origin (master)
FOUND sheet_row=1198 H=OK repo=/home/jenkins/agent-workspace action=snapshot-backup version=2.36.0
  I=
  J=branch=backup/pre-sync-20261127-154109 after=aligned the NAS tree to HEAD e6fe2fee4587e450d3da84608d65bc6309b72015 (reset --h
FOUND sheet_row=1199 H=FAIL:LOCAL_COMMITS_NOT_SUPERSEDED repo=/home/jenkins/agent-workspace action=realign-main-tree version=2.36.0
  I=
  J=branch=master
FOUND sheet_row=1200 H=FAIL:LOCAL_COMMITS_NOT_SUPERSEDED repo=/home/jenkins/agent-workspace action=realign-main-tree version=2.36.0
  I=
  J=branch=master
FOUND sheet_row=1201 H=OK ecbb3e7 repo=/home/jenkins/agent-framework action=merge-ff version=2.36.0
  I=
  J=branch=master commit=ecbb3e7 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1202 H=OK repo=/home/jenkins/agent-space-rumi action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261127-154657-clone after=pushed branch backup/pre-sync-20261127-154657-clone to origin (6b90f8a004466154c
FOUND sheet_row=1203 H=OK repo=/home/jenkins/agent-space-rumi action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261127-154657-clone@6b90f8a004466154ccc5c2e51179eb2090bd10e1 after=deleted branch backup/pre-sync-20261127-154657-clone (tip 6b90f8a004466154ccc5c2
FOUND sheet_row=1204 H=OK repo=/home/jenkins/agent-workspace action=bundle-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261127-075014@c9fe6a20774ca02d9d000f37ecd6e3d7793ec8fe,backup/pre-sync-20261127-080020@3c5d200dbc1ca1b9f929012c96b967c2700a1248 after=bundle /home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261127-08002
FOUND sheet_row=1205 H=OK repo=/home/jenkins/agent-workspace action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261127-075014@c9fe6a20774ca02d9d000f37ecd6e3d7793ec8fe,backup/pre-sync-20261127-080020@3c5d200dbc1ca1b9f929012c96b967c2700a1248 after=deleted branch backup/pre-sync-20261127-080020 (tip 3c5d200dbc1ca1b9f929012c96b9
FOUND sheet_row=1206 H=OK repo=/home/jenkins/agent-workspace action=bundle-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261127-154109@4caa918d5cea8146ca130ec781747e3ccf27d72a after=bundle /home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261127-15410
FOUND sheet_row=1207 H=OK repo=/home/jenkins/agent-workspace action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261127-154109@4caa918d5cea8146ca130ec781747e3ccf27d72a after=deleted branch backup/pre-sync-20261127-154109 (tip 4caa918d5cea8146ca130ec78174
FOUND sheet_row=1208 H=OK 2281b95 repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=2281b95 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1209 H=OK 3ddd085 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=2281b95 commit=3ddd085 after=pushed to origin (master)
FOUND sheet_row=1210 H=FAIL:UPSTREAM_TIP_UNVERIFIABLE repo=/home/jenkins/agent-space-rumi action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-space-rumi (master) precheck failed
  J=git-sync-upload-ahead: 上游無法驗證 -- the real upstream tip of master could not be read from the NAS leg; nothing was uploaded.
FOUND sheet_row=1211 H=OK 79eb44c repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=d3863f2 commit=79eb44c after=pushed to origin (master)
FOUND sheet_row=1212 H=OK 3ddd085 repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=3ddd085 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1213 H=FAIL:DIVERGED_REBASE_CONFLICT repo=/home/jenkins/agent-workspace action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-workspace (master) precheck failed
  J=git-sync-upload-ahead: agent-workspace (master) has diverged and rebasing the local commits onto origin/master conflicted; the rebase was aborted and the local branch is unchanged. Nothing was uploaded. Merge origin/master into the local branch yourself (git merge origin/master), resolve it, then retry.
FOUND sheet_row=1214 H=OK c0afaa9 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=3ddd085 commit=c0afaa9 after=pushed to origin (master)
FOUND sheet_row=1215 H=FAIL:CHECKOUT_B_FAILED repo=/home/jenkins/agent-workspace action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-workspace (master) local alignment failed
  J=failed to checkout -B master origin/master: fatal: 'master' is already used by worktree at 'C:/Users/User/.claude/agent-workspace'
FOUND sheet_row=1216 H=OK 6df25e3 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=c0afaa9 commit=6df25e3 after=pushed to origin (master)
FOUND sheet_row=1217 H=FAIL:CHECKOUT_B_FAILED repo=/home/jenkins/agent-workspace action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-workspace (master) local alignment failed
  J=failed to checkout -B master origin/master: fatal: 'master' is already used by worktree at 'C:/Users/User/.claude/agent-workspace'
FOUND sheet_row=1218 H=OK 121753e repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=6df25e3 commit=121753e after=pushed to origin (master)
FOUND sheet_row=1219 H=FAIL:CHECKOUT_B_FAILED repo=/home/jenkins/agent-workspace action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-workspace (master) local alignment failed
  J=failed to checkout -B master origin/master: fatal: 'master' is already used by worktree at 'C:/Users/User/.claude/agent-workspace'
FOUND sheet_row=1220 H=OK 6fa4939 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=121753e commit=6fa4939 after=pushed to origin (master)
FOUND sheet_row=1221 H=OK 842d501 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=79eb44c commit=842d501 after=pushed to origin (master)
FOUND sheet_row=1222 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=-FileMapFile not found: C:/ClaudeCode/ws/wk/map2.json
  J=branch=master base=79eb44c
FOUND sheet_row=1223 H=OK 6b3cfc5 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master commit=6b3cfc5 after=pushed to origin (master)
FOUND sheet_row=1224 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:842d501d rumilu repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=upload-guard: refusing to overwrite 'project/close-check-rumi/memory/PLAN.md'. upstream changed this file since your base (79eb44cc495bdb75c164c589be381edbddc86247). Re-read it (read -Ref), reapply yo
  J=branch=master base=79eb44c
FOUND sheet_row=1225 H=LOCK_TIMEOUT:10202-DT-007:1080:56ba9e78 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-007:1080:56ba9e78; AgeSec=132}
  J=base=842d501
FOUND sheet_row=1226 H=OK 6b3cfc5 repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=6b3cfc5 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1227 H=OK efe0d8f repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=842d501 commit=efe0d8f after=pushed to origin (master)
FOUND sheet_row=1228 H=LOCK_TIMEOUT:10202-DT-007:11360:2889e3fe repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-007:11360:2889e3fe; AgeSec=98}
  J=base=842d501
FOUND sheet_row=1229 H=LOCK_TIMEOUT:10202-DT-007:11360:2889e3fe repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-007:11360:2889e3fe; AgeSec=225}
  J=base=842d501
FOUND sheet_row=1230 H=OK efe0d8f repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=efe0d8f after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1231 H=OK 971b10e repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=efe0d8f commit=971b10e after=pushed to origin (master)
FOUND sheet_row=1232 H=FAIL:DIVERGED_REBASE_CONFLICT repo=/home/jenkins/agent-space-rumi action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-space-rumi (master) precheck failed
  J=git-sync-upload-ahead: agent-space-rumi (master) has diverged and rebasing the local commits onto origin/master conflicted; the rebase was aborted and the local branch is unchanged. Nothing was uploaded. Merge origin/master into the local branch yourself (git merge origin/master), resolve it, then retry.
FOUND sheet_row=1233 H=OK 5eef292 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=971b10e commit=5eef292 after=pushed to origin (master)
FOUND sheet_row=1234 H=FAIL:UNPUBLISHED_LOCAL_COMMITS repo=/home/jenkins/agent-space-rumi action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-space-rumi (master) local alignment failed
  J=git-sync-upload-ahead: upload to NAS succeeded, but the local clone holds 1 commit(s) that were not part of this upload and are not on origin/master: a335811312330cc1586d0c30a31b47ecb9d6e645. Aligning would drop them -- local clone left untouched, no checkout -B performed.
FOUND sheet_row=1235 H=FAIL:DIVERGED_REBASE_CONFLICT repo=/home/jenkins/agent-space-rumi action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-space-rumi (master) precheck failed
  J=git-sync-upload-ahead: agent-space-rumi (master) has diverged and rebasing the local commits onto origin/master conflicted; the rebase was aborted and the local branch is unchanged. Nothing was uploaded. Merge origin/master into the local branch yourself (git merge origin/master), resolve it, then retry.
FOUND sheet_row=1236 H=OK repo=/home/jenkins/agent-space-rumi action=push-branch version=2.36.0
  I=
  J=branch=tmp-local-5d64 after=pushed branch tmp-local-5d64 to origin (5d64398c0fc78f9748b54e7c234e8da4bbb51526
FOUND sheet_row=1237 H=OK 6dad326 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=5eef292 commit=6dad326 after=pushed to origin (master)
FOUND sheet_row=1238 H=OK 6dad326 repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=6dad326 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1239 H=OK repo=/home/jenkins/agent-space-rumi action=bundle-branch version=2.36.0
  I=
  J=branch=tmp-local-5d64@5d64398c0fc78f9748b54e7c234e8da4bbb51526 after=bundle /home/jenkins/git-bundles/agent-space-rumi/tmp-local-5d64-5d64398c0fc7.bu
FOUND sheet_row=1240 H=OK repo=/home/jenkins/agent-space-rumi action=retire-branch version=2.36.0
  I=
  J=branch=tmp-local-5d64@5d64398c0fc78f9748b54e7c234e8da4bbb51526 after=deleted branch tmp-local-5d64 (tip 5d64398c0fc78f9748b54e7c234e8da4bbb51526) on
FOUND sheet_row=1241 H=OK b7287ea repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=6dad326 commit=b7287ea after=pushed to origin (master)
FOUND sheet_row=1242 H=OK b2e93e7 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=b7287ea commit=b2e93e7 after=pushed to origin (master)
FOUND sheet_row=1243 H=FAIL:NOISE_REFUSED repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=publish refused: working tree has changes outside -Paths scope.
  J=base=6b3cfc5
FOUND sheet_row=1244 H=OTHER:PARTIAL PUSH_FAILED_COMMIT_KEPT repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=
  J=branch=master base=6b3cfc5 commit=4339df5 after=uploaded asset-maintain/token-saving/items/todo-collect-recheck-non-utf8-locale-
FOUND sheet_row=1245 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:496a6ba9 c repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=upload-guard: refusing to overwrite 'asset-maintain/token-saving/items/todo-collect-recheck-non-utf8-locale-false-blocked-20261111.md'. the file exists upstream and no -BaseCommit was given. Declare t
  J=
FOUND sheet_row=1246 H=OTHER:PARTIAL PUSH_FAILED_COMMIT_KEPT repo=/home/jenkins/agent-workspace action=publish version=2.36.0
  I=
  J=branch=master commit=4339df5
FOUND sheet_row=1247 H=OTHER:PARTIAL PUSH_FAILED_COMMIT_KEPT repo=/home/jenkins/agent-workspace action=publish version=2.36.0
  I=
  J=branch=master commit=4339df5
FOUND sheet_row=1248 H=OTHER:PARTIAL PUSH_FAILED_COMMIT_KEPT repo=/home/jenkins/agent-workspace action=publish version=2.36.0
  I=
  J=branch=master commit=4339df5
FOUND sheet_row=1249 H=OK 304339f repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=496a6ba commit=304339f after=pushed to origin (master)
FOUND sheet_row=1250 H=FAIL:NAS_NOT_PUSHED_TO_UPSTREAM repo=/home/jenkins/agent-workspace action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-workspace (master) precheck failed
  J=git-sync-upload-ahead: NOT PUSHED TO UPSTREAM -- the NAS main tree holds commits the real upstream tip 496a6ba9a2d2249d8c4f1ceb8aea334c274a0e91 does not; run verify-published on the main tree before uploading. Nothing was uploaded.
FOUND sheet_row=1251 H=FAIL:NAS_NOT_PUSHED_TO_UPSTREAM repo=/home/jenkins/agent-workspace action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-workspace (master) precheck failed
  J=git-sync-upload-ahead: NOT PUSHED TO UPSTREAM -- the NAS main tree holds commits the real upstream tip 304339f9cfe4d6f393ee61bb50f640af1f7270b1 does not; run verify-published on the main tree before uploading. Nothing was uploaded.
FOUND sheet_row=1252 H=OK 93c8ccb repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=304339f commit=93c8ccb after=pushed to origin (master)
FOUND sheet_row=1253 H=FAIL:NAS_NOT_PUSHED_TO_UPSTREAM repo=/home/jenkins/agent-workspace action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-workspace (master) precheck failed
  J=git-sync-upload-ahead: NOT PUSHED TO UPSTREAM -- the NAS main tree holds commits the real upstream tip 93c8ccb5bd8e7b5b0141b7bf70044f7a5fb283bc does not; run verify-published on the main tree before uploading. Nothing was uploaded.
FOUND sheet_row=1254 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=Refusing sync-upload-ahead: local file not found: C:/ClaudeCode/tmp-apr/w/STATE2.md
  J=base=93c8ccb
FOUND sheet_row=1255 H=OK 0b418ff repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=93c8ccb commit=0b418ff after=pushed to origin (master)
FOUND sheet_row=1256 H=FAIL:DIVERGED_REBASE_CONFLICT repo=/home/jenkins/agent-space-rumi action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-space-rumi (master) precheck failed
  J=git-sync-upload-ahead: agent-space-rumi (master) has diverged and rebasing the local commits onto origin/master conflicted; the rebase was aborted and the local branch is unchanged. Nothing was uploaded. Merge origin/master into the local branch yourself (git merge origin/master), resolve it, then retry.
FOUND sheet_row=1257 H=OK 2873eef repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=b2e93e7 commit=2873eef after=pushed to origin (master)
FOUND sheet_row=1258 H=FAIL:SSH_UNREACHABLE repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=SSH connection error (exit 255): the probe could not be completed, so its answer is unknown (not 'absent'). Probe: if mkdir '/tmp/.sgb-lock-_home_jenkins_agent_workspace' 2>/dev/null; then
  J=base=0b418ff
FOUND sheet_row=1259 H=FAIL:DIVERGED_DIRTY_WORKTREE repo=/home/jenkins/agent-workspace action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-workspace (master) precheck failed
  J=git-sync-upload-ahead: agent-workspace (master) has diverged -- origin/master is not an ancestor of HEAD, and the local working tree is dirty ( M asset-maintain/project-running-maintain/items/todo-auto-project-run-run-mode-stops-after-run1-asks-scope-20261127/item.md), so the local commits cannot be rebased onto origin/master. Nothing was uploaded. Clean the working tree, or merge origin/master into the local branch first (git merge), then retry.
FOUND sheet_row=1260 H=OK 35cc70d repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=0b418ff commit=35cc70d after=pushed to origin (master)
FOUND sheet_row=1261 H=OK 702ac87 repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=ecbb3e7 commit=702ac87 after=pushed to origin (master)
FOUND sheet_row=1262 H=FAIL:NAS_NOT_PUSHED_TO_UPSTREAM repo=/home/jenkins/agent-workspace action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-workspace (master) precheck failed
  J=git-sync-upload-ahead: NOT PUSHED TO UPSTREAM -- the NAS main tree holds commits the real upstream tip 35cc70d09db15b49474f070e98eb97184ea140a3 does not; run verify-published on the main tree before uploading. Nothing was uploaded.
FOUND sheet_row=1263 H=OK repo=/home/jenkins/agent-workspace action=snapshot-backup version=2.36.0
  I=
  J=branch=backup/pre-sync-20261128-105710 after=aligned the NAS tree to HEAD 4339df5f7ab443c2ebd97c60f1c1582f46c791f4 (reset --h
FOUND sheet_row=1264 H=FAIL:NOISE_REFUSED repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=publish refused: working tree has changes outside -Paths scope.
  J=branch=master base=35cc70d after=uploaded /home/jenkins/agent-workspace/asset-maintain/agent-workspace-maintain/i
FOUND sheet_row=1265 H=OK 35cc70d repo=/home/jenkins/agent-workspace action=remove-commit version=2.36.0
  I=
  J=branch=master base=35cc70d commit=35cc70d after=pushed to origin (master)
FOUND sheet_row=1266 H=OK 35cc70d repo=/home/jenkins/agent-workspace action=realign-main-tree version=2.36.0
  I=
  J=branch=master commit=35cc70d
FOUND sheet_row=1267 H=OK d4eec02 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=35cc70d commit=d4eec02 after=pushed to origin (master)
FOUND sheet_row=1268 H=OK bf4da5d repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=35cc70d commit=bf4da5d after=pushed to origin (master)
FOUND sheet_row=1269 H=FAIL:DIVERGED_REBASE_CONFLICT repo=/home/jenkins/agent-workspace action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-workspace (master) precheck failed
  J=git-sync-upload-ahead: agent-workspace (master) has diverged and rebasing the local commits onto origin/master conflicted; the rebase was aborted and the local branch is unchanged. Nothing was uploaded. Merge origin/master into the local branch yourself (git merge origin/master), resolve it, then retry.
FOUND sheet_row=1270 H=OK 3da5f4a repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=3da5f4a after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1271 H=FAIL:DIVERGED_REBASE_CONFLICT repo=/home/jenkins/agent-workspace action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-workspace (master) precheck failed
  J=git-sync-upload-ahead: agent-workspace (master) has diverged and rebasing the local commits onto origin/master conflicted; the rebase was aborted and the local branch is unchanged. Nothing was uploaded. Merge origin/master into the local branch yourself (git merge origin/master), resolve it, then retry.
FOUND sheet_row=1272 H=OK 0d5f74d; SHEET_DOWN repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=synoagentcli exit 1: {"success":false,"error":{"code":"COMMAND_FAILED","message":"[OfficeSpreadsheet] data request failed: PUT https://sheetapi.synology.inc/spreadsheets/16hxfbz5j4kWqgimnzrCbcQAGCzTOn
  J=branch=master base=2873eef commit=0d5f74d after=pushed to origin (master)
FOUND sheet_row=1273 H=OK 110c1de repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=3da5f4a commit=110c1de after=pushed to origin (master)
FOUND sheet_row=1274 H=OK 0d5f74d repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=0d5f74d after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1275 H=OK 34b127f repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=0d5f74d commit=34b127f after=pushed to origin (master)
FOUND sheet_row=1276 H=OK 577ca28 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=34b127f commit=577ca28 after=pushed to origin (master)
FOUND sheet_row=1277 H=OK e3a94cf repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=e3a94cf after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1278 H=OK 9058c16 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=e3a94cf commit=9058c16 after=pushed to origin (master)
FOUND sheet_row=1279 H=OK 702ac87 repo=/home/jenkins/agent-framework action=merge-ff version=2.36.0
  I=
  J=branch=master commit=702ac87 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1280 H=FAIL:DIVERGED_REBASE_CONFLICT repo=/home/jenkins/agent-workspace action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-workspace (master) precheck failed
  J=git-sync-upload-ahead: agent-workspace (master) has diverged and rebasing the local commits onto origin/master conflicted; the rebase was aborted and the local branch is unchanged. Nothing was uploaded. Merge origin/master into the local branch yourself (git merge origin/master), resolve it, then retry.
FOUND sheet_row=1281 H=OK 577ca28 repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=577ca28 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1282 H=OK repo=/home/jenkins/agent-framework action=snapshot-backup version=2.36.0
  I=
  J=branch=master
FOUND sheet_row=1283 H=OK repo=/home/jenkins/agent-framework action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261128-111517-clone after=pushed branch backup/pre-sync-20261128-111517-clone to origin (616f247024e18bd09
FOUND sheet_row=1284 H=STALE_TAKEOVER:10202-DT-005:4400:f6936634 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=
FOUND sheet_row=1285 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:702ac87 rumilu repo=/home/jenkins/agent-framework action=write-commit version=2.36.0
  I=upload-guard: refusing to overwrite 'skills/framework-lifecycle/manifest/install-items.json'. the file exists upstream and no -BaseCommit was given. Declare the commit you edited from (the sha printed
  J=
FOUND sheet_row=1286 H=OK repo=/home/jenkins/agent-space-rumi action=push-branch version=2.36.0
  I=
  J=branch=tmp-local-5d64 after=pushed branch tmp-local-5d64 to origin (5d64398c0fc78f9748b54e7c234e8da4bbb51526
FOUND sheet_row=1287 H=OK e440b8b repo=/home/jenkins/agent-framework action=write-commit version=2.36.0
  I=
  J=branch=master base=702ac87 commit=e440b8b after=uploaded skills/framework-lifecycle/manifest/install-items.json to the NAS worki
FOUND sheet_row=1288 H=OK repo=/home/jenkins/agent-space-rumi action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261128-111728-clone after=pushed branch backup/pre-sync-20261128-111728-clone to origin (18c080e2538be5dd0
FOUND sheet_row=1289 H=OK repo=/home/jenkins/agent-space-rumi action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261128-191751 after=pushed branch backup/pre-sync-20261128-191751 to origin (076da6a83acf1557d2640dd
FOUND sheet_row=1290 H=OK 230c2d1 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=577ca28 commit=230c2d1 after=pushed to origin (master)
FOUND sheet_row=1291 H=OK repo=/home/jenkins/agent-space-rumi action=bundle-branch version=2.36.0
  I=
  J=branch=tmp-local-5d64@5d64398c0fc78f9748b54e7c234e8da4bbb51526 after=bundle /home/jenkins/git-bundles/agent-space-rumi/tmp-local-5d64-5d64398c0fc7.bu
FOUND sheet_row=1292 H=LOCK_TIMEOUT:10206-DT-016:2780:45b6a764 repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:2780:45b6a764; AgeSec=301}
  J=
FOUND sheet_row=1293 H=OK repo=/home/jenkins/agent-space-rumi action=retire-branch version=2.36.0
  I=
  J=branch=tmp-local-5d64@5d64398c0fc78f9748b54e7c234e8da4bbb51526 after=deleted branch tmp-local-5d64 (tip 5d64398c0fc78f9748b54e7c234e8da4bbb51526) on
FOUND sheet_row=1294 H=LOCK_TIMEOUT:10206-DT-016:2780:45b6a764 repo=/home/jenkins/agent-workspace action=push-branch version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:2780:45b6a764; AgeSec=317}
  J=branch=backup/pre-sync-20261128-111900-clone
FOUND sheet_row=1295 H=LOCK_TIMEOUT:10206-DT-016:2780:45b6a764 repo=/home/jenkins/agent-workspace action=push-branch version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:2780:45b6a764; AgeSec=416}
  J=branch=backup/pre-sync-20261128-192049
FOUND sheet_row=1296 H=LOCK_TIMEOUT:10206-DT-016:2780:45b6a764 repo=/home/jenkins/agent-workspace action=remove-commit version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:2780:45b6a764; AgeSec=414}
  J=
FOUND sheet_row=1297 H=LOCK_TIMEOUT:10206-DT-016:2780:45b6a764 repo=/home/jenkins/agent-workspace action=push-branch version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:2780:45b6a764; AgeSec=530}
  J=branch=backup/pre-sync-20261128-192049,backup/pre-sync-20261128-111900-clone
FOUND sheet_row=1298 H=LOCK_TIMEOUT:10206-DT-016:2780:45b6a764 repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:2780:45b6a764; AgeSec=533}
  J=
FOUND sheet_row=1299 H=OK repo=/home/jenkins/agent-space-rumi action=push-branch version=2.36.0
  I=
  J=branch=tmp-local-5d64 after=pushed branch tmp-local-5d64 to origin (5d64398c0fc78f9748b54e7c234e8da4bbb51526
FOUND sheet_row=1300 H=OK 5322c2c repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=
  J=branch=master commit=5322c2c after=uploaded asset-maintain/agent-workspace-maintain/archive/done-asset-set-command-
FOUND sheet_row=1301 H=OK 21594e6 repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=e440b8b commit=21594e6 after=pushed to origin (master)
FOUND sheet_row=1302 H=OK repo=/home/jenkins/agent-framework action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261128-111517-clone@616f247024e18bd09d9e72846df9633fa223e4fb after=deleted branch backup/pre-sync-20261128-111517-clone (tip 616f247024e18bd09d9e72
FOUND sheet_row=1303 H=OK 42e9037 repo=/home/jenkins/agent-workspace action=remove-commit version=2.36.0
  I=
  J=branch=master commit=42e9037 after=pushed to origin (master)
FOUND sheet_row=1304 H=OK repo=/home/jenkins/agent-space-rumi action=bundle-branch version=2.36.0
  I=
  J=branch=tmp-local-5d64@5d64398c0fc78f9748b54e7c234e8da4bbb51526 after=bundle /home/jenkins/git-bundles/agent-space-rumi/tmp-local-5d64-5d64398c0fc7.bu
FOUND sheet_row=1305 H=OK repo=/home/jenkins/agent-space-rumi action=retire-branch version=2.36.0
  I=
  J=branch=tmp-local-5d64@5d64398c0fc78f9748b54e7c234e8da4bbb51526 after=deleted branch tmp-local-5d64 (tip 5d64398c0fc78f9748b54e7c234e8da4bbb51526) on
FOUND sheet_row=1306 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:42e9037ff c repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=upload-guard: refusing to overwrite 'asset-maintain/agent-workspace-maintain/STATE.md'. the file exists upstream and no -BaseCommit was given. Declare the commit you edited from (the sha printed by 'r
  J=
FOUND sheet_row=1307 H=OK repo=/home/jenkins/agent-workspace action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261128-192049,backup/pre-sync-20261128-111900-clone after=pushed branch backup/pre-sync-20261128-111900-clone to origin (4d3b21e21a4631e51
FOUND sheet_row=1308 H=FAIL:ACTION_FAILED; STOLEN:10202-DT-005:4400:f6936634 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I='ssh.exe' 程式無法執行: The filename or extension is too long位於 C:\Users\Synology\.claude\skills\synology-git-backend\synology-git-backend.ps1:722 字元:16
  J=base=9058c16 after=uploaded synocam/synocam-web-ui-autotest/slides/synocam-web-ui-autotest-result/R
FOUND sheet_row=1309 H=LOCK_TIMEOUT:10206-DT-016:2780:45b6a764 repo=/home/jenkins/agent-workspace action=push-branch version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:2780:45b6a764; AgeSec=139}
  J=branch=apr-pub-20261128,backup/pre-sync-20261127-075014,backup/pre-sync-20261127-080020
FOUND sheet_row=1310 H=OK repo=/home/jenkins/agent-framework action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261128-111517-clone after=pushed branch backup/pre-sync-20261128-111517-clone to origin (616f247024e18bd09
FOUND sheet_row=1311 H=OK repo=/home/jenkins/agent-framework action=bundle-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261128-111517-clone@616f247024e18bd09d9e72846df9633fa223e4fb after=bundle /home/jenkins/git-bundles/agent-framework/backup__pre-sync-20261128-11151
FOUND sheet_row=1312 H=OK repo=/home/jenkins/agent-framework action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261128-111517-clone@616f247024e18bd09d9e72846df9633fa223e4fb after=deleted branch backup/pre-sync-20261128-111517-clone (tip 616f247024e18bd09d9e72
FOUND sheet_row=1313 H=LOCK_TIMEOUT:10206-DT-016:2780:45b6a764 repo=/home/jenkins/agent-workspace action=push-branch version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:2780:45b6a764; AgeSec=260}
  J=branch=apr-pub-20261128,backup/pre-sync-20261127-075014,backup/pre-sync-20261127-080020
FOUND sheet_row=1314 H=LOCK_TIMEOUT:10206-DT-016:2780:45b6a764 repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:2780:45b6a764; AgeSec=282}
  J=
FOUND sheet_row=1315 H=OK repo=/home/jenkins/agent-workspace action=push-branch version=2.36.0
  I=
  J=branch=apr-pub-20261128 after=pushed branch apr-pub-20261128 to origin (deb3f3b3bf23c6baa0ef1ff6ac4155a95cc9db
FOUND sheet_row=1316 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:42e9037ff c repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=upload-guard: refusing to overwrite 'asset-maintain/agent-workspace-maintain/STATE.md'. the file exists upstream and no -BaseCommit was given. Declare the commit you edited from (the sha printed by 'r
  J=
FOUND sheet_row=1317 H=OK repo=/home/jenkins/agent-workspace action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261127-075014,backup/pre-sync-20261127-080020 after=pushed branch backup/pre-sync-20261127-080020 to origin (3c5d200dbc1ca1b9f929012
FOUND sheet_row=1318 H=OK repo=/home/jenkins/agent-workspace action=retire-branch version=2.36.0
  I=
  J=branch=apr-pub-20261128@deb3f3b3bf23c6baa0ef1ff6ac4155a95cc9db22 after=deleted branch apr-pub-20261128 (tip deb3f3b3bf23c6baa0ef1ff6ac4155a95cc9db22) o
FOUND sheet_row=1319 H=OK repo=/home/jenkins/agent-workspace action=bundle-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261127-075014@c9fe6a20774ca02d9d000f37ecd6e3d7793ec8fe,backup/pre-sync-20261127-080020@3c5d200dbc1ca1b9f929012c96b967c2700a1248,backup/pre-sync-20261128-111900-clone@4d3b21e21a4631e51c967144129178be224d1d32,backup/pre-sync-20261128-192049@c4bc131cdb1e7854aec73ccefd185172042cb646 after=bundle /home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261128-19204
FOUND sheet_row=1320 H=OK repo=/home/jenkins/agent-workspace action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261127-075014@c9fe6a20774ca02d9d000f37ecd6e3d7793ec8fe,backup/pre-sync-20261127-080020@3c5d200dbc1ca1b9f929012c96b967c2700a1248,backup/pre-sync-20261128-111900-clone@4d3b21e21a4631e51c967144129178be224d1d32,backup/pre-sync-20261128-192049@c4bc131cdb1e7854aec73ccefd185172042cb646 after=deleted branch backup/pre-sync-20261128-192049 (tip c4bc131cdb1e7854aec73ccefd18
FOUND sheet_row=1321 H=FAIL:NOISE_REFUSED repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=publish refused: working tree has changes outside -Paths scope.
  J=base=42e9037
FOUND sheet_row=1322 H=OK repo=/home/jenkins/agent-workspace action=snapshot-backup version=2.36.0
  I=
  J=branch=backup/pre-sync-20261128-113748 after=aligned the NAS tree to HEAD 42e9037ffb19e890df2b1046ea1dd585738c8580 (reset --h
FOUND sheet_row=1323 H=STALE_TAKEOVER:10202-DT-005:8900:5927d34b repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=
FOUND sheet_row=1324 H=OK 6c37e23 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=230c2d1 commit=6c37e23 after=pushed to origin (master)
FOUND sheet_row=1325 H=STALE_TAKEOVER:10206-DT-016:12344:4ab3a120 repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=
  J=
FOUND sheet_row=1326 H=OK 6c37e23 repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=6c37e23 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1327 H=LOCK_TIMEOUT:10202-DT-005:5424:08c3f3dd repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-005:5424:08c3f3dd; AgeSec=644}
  J=base=42e9037
FOUND sheet_row=1328 H=FAIL:DIVERGED_REBASE_CONFLICT repo=/home/jenkins/agent-space-rumi action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-space-rumi (master) precheck failed
  J=git-sync-upload-ahead: agent-space-rumi (master) has diverged and rebasing the local commits onto origin/master conflicted; the rebase was aborted and the local branch is unchanged. Nothing was uploaded. Merge origin/master into the local branch yourself (git merge origin/master), resolve it, then retry.
FOUND sheet_row=1329 H=OK 09edf31 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=6c37e23 commit=09edf31 after=pushed to origin (master)
FOUND sheet_row=1330 H=OK 2a221bc repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=6c37e23 commit=2a221bc after=pushed to origin (master)
FOUND sheet_row=1331 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:42e9037ff c repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=upload-guard: refusing to overwrite 'synocam/synocam-web-ui-autotest/archive/merged-test_0023-2026-1015-dc400-sdcard-format-synocamapierror-fail-untriaged.md': upstream could not be checked (fail-clos
  J=base=42e9037
FOUND sheet_row=1332 H=OK 2a221bc repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=2a221bc after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1333 H=OK 920c60f repo=/home/jenkins/agent-framework action=write-commit version=2.36.0
  I=
  J=branch=master base=21594e6 commit=920c60f after=uploaded skills/framework-lifecycle/USER-PROMPT.md to the NAS working tree and c
FOUND sheet_row=1334 H=LOCK_TIMEOUT:10206-DT-016:12344:4ab3a120 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:12344:4ab3a120; AgeSec=299}
  J=base=42e9037
FOUND sheet_row=1335 H=STALE_TAKEOVER:10202-DT-005:12940:9738708f repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=
  J=
FOUND sheet_row=1336 H=LOCK_TIMEOUT:10206-DT-016:12344:1795866545:dnkaelr0; SHEET_DOWN; CUT_IN:10206-DT-016:12344:1795866545:dnkaelr0 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:12344:1795866545:dnkaelr0; AgeSec=381}
  J=base=42e9037
FOUND sheet_row=1337 H=LOCK_TIMEOUT:10206-DT-016:12344:4ab3a120 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:12344:4ab3a120; AgeSec=582}
  J=base=42e9037
FOUND sheet_row=1338 H=LOCK_TIMEOUT:10202-DT-005:12692:77655115 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-005:12692:77655115; AgeSec=482}
  J=base=42e9037
FOUND sheet_row=1339 H=OK 421530f; SHEET_DOWN; CUT_IN:10206-DT-016:12344:1795866545:dnkaelr0 repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=synoagentcli exit 1: {"success":false,"error":{"code":"COMMAND_FAILED","message":"[OfficeSpreadsheet] data request failed: GET https://sheetapi.synology.inc/spreadsheets/16hxfbz5j4kWqgimnzrCbcQAGCzTOn
  J=branch=master commit=421530f after=uploaded asset-maintain/agent-workspace-maintain/archive/done-orphan-scan-repo-h
FOUND sheet_row=1340 H=OK 100d180 repo=/home/jenkins/agent-framework action=write-commit version=2.36.0
  I=
  J=branch=master base=920c60f commit=100d180 after=uploaded skills/project-systematize/README.md to the NAS working tree and commit
FOUND sheet_row=1341 H=OK 45c14c7 repo=/home/jenkins/agent-workspace action=remove-commit version=2.36.0
  I=
  J=branch=master commit=45c14c7 after=pushed to origin (master)
FOUND sheet_row=1342 H=LOCK_TIMEOUT:10202-DT-005:12692:77655115 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-005:12692:77655115; AgeSec=588}
  J=base=421530f
FOUND sheet_row=1343 H=OK ef75ff4 repo=/home/jenkins/agent-framework action=write-commit version=2.36.0
  I=
  J=branch=master base=100d180 commit=ef75ff4 after=uploaded skills/project-systematize/tests/self/project-systematize-readme-comman
FOUND sheet_row=1344 H=LOCK_TIMEOUT:10202-DT-005:12692:77655115 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-005:12692:77655115; AgeSec=643}
  J=base=421530f
FOUND sheet_row=1345 H=LOCK_TIMEOUT:10202-DT-005:12940:9738708f repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-005:12940:9738708f; AgeSec=274}
  J=base=421530f
FOUND sheet_row=1346 H=OK 7182b50 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=45c14c7 commit=7182b50 after=pushed to origin (master)
FOUND sheet_row=1347 H=OK ad250cf repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=
  J=branch=master base=42e9037 commit=ad250cf after=uploaded asset-maintain/agent-workspace-maintain/STATE.md to the NAS working tre
FOUND sheet_row=1348 H=OK ad250cf repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=ad250cf
FOUND sheet_row=1349 H=STALE_TAKEOVER:10202-DT-005:3288:b0eae19c repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=
FOUND sheet_row=1350 H=LOCK_TIMEOUT:10206-DT-016:5348:3505f136 repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:5348:3505f136; AgeSec=155}
  J=
FOUND sheet_row=1351 H=LOCK_TIMEOUT:10206-DT-016:5348:3505f136 repo=/home/jenkins/agent-workspace action=remove-commit version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:5348:3505f136; AgeSec=282}
  J=
FOUND sheet_row=1352 H=LOCK_TIMEOUT:10206-DT-016:5348:3505f136 repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:5348:3505f136; AgeSec=407}
  J=base=ad250cf
FOUND sheet_row=1353 H=FAIL:UPSTREAM_TIP_UNVERIFIABLE repo=/home/jenkins/agent-space-rumi action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-space-rumi (master) precheck failed
  J=git-sync-upload-ahead: 上游無法驗證 -- the real upstream tip of master could not be read from the NAS leg; nothing was uploaded.
FOUND sheet_row=1354 H=OK 587be5a repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=2a221bc commit=587be5a after=pushed to origin (master)
FOUND sheet_row=1355 H=OK 587be5a repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=587be5a after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1356 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:unknown repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=upload-guard: refusing to overwrite 'asset-maintain/agent-workspace-maintain/archive/done-project-systematize-run-followups-20261126.md': upstream could not be checked (fail-closed). fetched 'origin'
  J=
FOUND sheet_row=1357 H=OK 282ff62 repo=/home/jenkins/agent-workspace action=remove-commit version=2.36.0
  I=
  J=branch=master commit=282ff62 after=pushed to origin (master)
FOUND sheet_row=1358 H=OK 2c4fc1c repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=
  J=branch=master base=282ff62 commit=2c4fc1c after=uploaded asset-maintain/agent-workspace-maintain/STATE.md to the NAS working tre
FOUND sheet_row=1359 H=OK 086441a repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=
  J=branch=master base=2c4fc1c commit=086441a after=uploaded asset-maintain/agent-workspace-maintain/archive/done-project-systematiz
FOUND sheet_row=1360 H=FAIL:ACTION_FAILED; STOLEN:10202-DT-005:3288:b0eae19c repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I='ssh.exe' 程式無法執行: The filename or extension is too long位於 C:\Users\Synology\.claude\skills\synology-git-backend\synology-git-backend.ps1:722 字元:16
  J=base=ad250cf after=uploaded synocam/synocam-web-ui-autotest/slides/synocam-web-ui-autotest-result/R
FOUND sheet_row=1361 H=OK cf9c7d6 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=086441a commit=cf9c7d6 after=pushed to origin (master)
FOUND sheet_row=1362 H=OK 44c1f2e repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=cf9c7d6 commit=44c1f2e after=pushed to origin (master)
FOUND sheet_row=1363 H=OK 0d7ccf9 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=587be5a commit=0d7ccf9 after=pushed to origin (master)
FOUND sheet_row=1364 H=OK 0d7ccf9 repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=0d7ccf9 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1365 H=OK repo=/home/jenkins/agent-workspace action=move version=2.36.0
  I=
  J=after=moved asset-maintain/token-saving/delegate/lis-1022-block to asset-maintain/toke
FOUND sheet_row=1366 H=OK repo=/home/jenkins/agent-workspace action=move version=2.36.0
  I=
  J=after=moved asset-maintain/token-saving/delegate/ts-cp9b-1-r10 to asset-maintain/token
FOUND sheet_row=1367 H=OK repo=/home/jenkins/agent-workspace action=move version=2.36.0
  I=
  J=after=moved asset-maintain/token-saving/delegate/ts-cut-cp9b-2b-r11 to asset-maintain/
FOUND sheet_row=1368 H=OK repo=/home/jenkins/agent-workspace action=move version=2.36.0
  I=
  J=after=moved asset-maintain/token-saving/delegate/ts-sp-cp9b-1102 to asset-maintain/tok
FOUND sheet_row=1369 H=OK repo=/home/jenkins/agent-workspace action=move version=2.36.0
  I=
  J=after=moved asset-maintain/token-saving/delegate/ts-sp-cr-1102 to asset-maintain/token
FOUND sheet_row=1370 H=OK repo=/home/jenkins/agent-workspace action=move version=2.36.0
  I=
  J=after=moved asset-maintain/token-saving/delegate/ts-sp-dedupe-1102-p1 to asset-maintai
FOUND sheet_row=1371 H=OK repo=/home/jenkins/agent-workspace action=move version=2.36.0
  I=
  J=after=moved asset-maintain/token-saving/delegate/ts-sp-dedupe-1102-p2 to asset-maintai
FOUND sheet_row=1372 H=OK repo=/home/jenkins/agent-workspace action=move version=2.36.0
  I=
  J=after=moved asset-maintain/token-saving/delegate/ts-sp-dispatch-1102 to asset-maintain
FOUND sheet_row=1373 H=OK repo=/home/jenkins/agent-workspace action=move version=2.36.0
  I=
  J=after=moved asset-maintain/token-saving/delegate/ts-sp-hcancel-1102 to asset-maintain/
FOUND sheet_row=1374 H=OK repo=/home/jenkins/agent-workspace action=snapshot-backup version=2.36.0
  I=
  J=branch=backup/pre-sync-20261128-163418 after=aligned the NAS tree to HEAD 086441a20be92ecc301bb2d34ee941e2916877f9 (reset --h
FOUND sheet_row=1375 H=OK repo=/home/jenkins/agent-workspace action=move version=2.36.0
  I=
  J=after=moved asset-maintain/token-saving/delegate/ts-sp-selftest-1102 to asset-maintain
FOUND sheet_row=1376 H=OK repo=/home/jenkins/agent-workspace action=move version=2.36.0
  I=
  J=after=moved asset-maintain/token-saving/delegate/ts-sp-slides-1102 to asset-maintain/t
FOUND sheet_row=1377 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=merge-ff refused: the NAS main tree has uncommitted changes:
  J=branch=origin/master
FOUND sheet_row=1378 H=OK repo=/home/jenkins/agent-workspace action=move version=2.36.0
  I=
  J=after=moved asset-maintain/token-saving/delegate/ts-sp-staterow-1102 to asset-maintain
FOUND sheet_row=1379 H=OK repo=/home/jenkins/agent-workspace action=move version=2.36.0
  I=
  J=after=moved asset-maintain/token-saving/delegate/ts-sp-uprof-1102 to asset-maintain/to
FOUND sheet_row=1380 H=OK 32fe00b repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=0d7ccf9 commit=32fe00b after=pushed to origin (master)
FOUND sheet_row=1381 H=OK repo=/home/jenkins/agent-workspace action=snapshot-backup version=2.36.0
  I=
  J=branch=backup/pre-sync-20261128-163606 after=aligned the NAS tree to HEAD 086441a20be92ecc301bb2d34ee941e2916877f9 (reset --h
FOUND sheet_row=1382 H=OK 32fe00b repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=32fe00b after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1383 H=OK 44c1f2e repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=base=44c1f2e commit=44c1f2e after=uploaded asset-maintain/token-saving/delegate/ts-sp-tscheck-1102-p3/check.sh
FOUND sheet_row=1384 H=OK 44c1f2e repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=44c1f2e after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1385 H=OK repo=/home/jenkins/agent-workspace action=snapshot-backup version=2.36.0
  I=
  J=branch=master
FOUND sheet_row=1386 H=OK 44c1f2e repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=44c1f2e
FOUND sheet_row=1387 H=OK repo=/home/jenkins/agent-workspace action=snapshot-backup version=2.36.0
  I=
  J=branch=master
FOUND sheet_row=1388 H=OK 44c1f2e repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=44c1f2e
FOUND sheet_row=1389 H=OK repo=/home/jenkins/agent-space-rumi action=bundle-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261128-111728-clone@18c080e2538be5dd0b929399b31579091c203137,backup/pre-sync-20261128-191751@076da6a83acf1557d2640dd39e8e28b524665e3f after=bundle /home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261128-1917
FOUND sheet_row=1390 H=OK repo=/home/jenkins/agent-space-rumi action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261128-111728-clone@18c080e2538be5dd0b929399b31579091c203137,backup/pre-sync-20261128-191751@076da6a83acf1557d2640dd39e8e28b524665e3f after=deleted branch backup/pre-sync-20261128-191751 (tip 076da6a83acf1557d2640dd39e8e
FOUND sheet_row=1391 H=OK 22fb3ff repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=ef75ff4 commit=22fb3ff after=pushed to origin (master)
FOUND sheet_row=1392 H=OK 22fb3ff repo=/home/jenkins/agent-framework action=merge-ff version=2.36.0
  I=
  J=branch=master commit=22fb3ff after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1393 H=OK 44c1f2e repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=base=44c1f2e commit=44c1f2e after=uploaded asset-maintain/token-saving/delegate/ts-sp-3c8a-1102/check.sh
FOUND sheet_row=1394 H=FAIL:ARGUMENT_INVALID repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=-FileMapFile required. Path to a local JSON file: [ { "local": "C:/tmp/a.md", "remote": "docs/a.md" } ]
  J=base=44c1f2e
FOUND sheet_row=1395 H=OK 44c1f2e repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=base=44c1f2e commit=44c1f2e after=uploaded asset-maintain/token-saving/delegate/ts-sp-3c8a-1102/check.sh
FOUND sheet_row=1396 H=OK f897da1 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=44c1f2e commit=f897da1 after=pushed to origin (master)
FOUND sheet_row=1397 H=OK 139aab6 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=f897da1 commit=139aab6 after=pushed to origin (master)
FOUND sheet_row=1398 H=OK 139aab6 repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=139aab6 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1399 H=OK 63cfc1b repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=22fb3ff commit=63cfc1b after=pushed to origin (master)
FOUND sheet_row=1400 H=OK 6afd9a1 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=32fe00b commit=6afd9a1 after=pushed to origin (master)
FOUND sheet_row=1401 H=FAIL:BASELINE_REFUSED repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=Refusing to write 00-SNQ-wiki/inbox/session-20261129-010800-close-check-rumi.md : sidecar exists but remote file is gone.
  J=
FOUND sheet_row=1402 H=OK ac2b728 repo=/home/jenkins/agent-workspace action=write-commit version=2.36.0
  I=
  J=branch=master base=139aab6 commit=ac2b728 after=uploaded 00-SNQ-wiki/inbox/session-20261129-010800-close-check-rumi.md to the NA
FOUND sheet_row=1403 H=OK 9336e6d repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=ac2b728 commit=9336e6d after=pushed to origin (master)
FOUND sheet_row=1404 H=OK 9336e6d repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=9336e6d after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1405 H=OK 89c3459 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=9336e6d commit=89c3459 after=pushed to origin (master)
FOUND sheet_row=1406 H=OK 89c3459 repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=89c3459 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1407 H=OK 4bd9a7c repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=89c3459 commit=4bd9a7c after=pushed to origin (master)
FOUND sheet_row=1408 H=OK 4bd9a7c repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=4bd9a7c after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1409 H=OK f5d3a98 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=4bd9a7c commit=f5d3a98 after=pushed to origin (master)
FOUND sheet_row=1410 H=OK f5d3a98 repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=f5d3a98 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1411 H=OK 1590d21 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=6afd9a1 commit=1590d21 after=pushed to origin (master)
FOUND sheet_row=1412 H=OK 1590d21 repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=1590d21 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1413 H=OK b1c9a22 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=f5d3a98 commit=b1c9a22 after=pushed to origin (master)
FOUND sheet_row=1414 H=OK b1c9a22 repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=b1c9a22 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1415 H=OK c75f61c repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=1590d21 commit=c75f61c after=pushed to origin (master)
FOUND sheet_row=1416 H=OK c75f61c repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=c75f61c after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1417 H=OK d9d8e7e repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=c75f61c commit=d9d8e7e after=pushed to origin (master)
FOUND sheet_row=1418 H=OK d9d8e7e repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=d9d8e7e after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1419 H=OK e37d2bb repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=d9d8e7e commit=e37d2bb after=pushed to origin (master)
FOUND sheet_row=1420 H=OK e37d2bb repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=e37d2bb after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1421 H=FAIL:DIRTY_WORKTREE repo=/home/jenkins/agent-space-rumi action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-space-rumi (master) local alignment failed
  J=git-sync-upload-ahead: upload to NAS succeeded, but local working tree is dirty -- stopping before local alignment, no checkout -B performed. Dirty files: ?? project/synology-agent-script-maintain/delegate/todo-backlog-delete-action-authorization-split/out/, ?? project/synology-agent-script-maintain/delegate/todo-backlog-delete-action-authorization-split/prl-run.log, ?? project/synology-agent-script-maintain/delegate/todo-backlog-delete-action-authorization-split/review.tsv
FOUND sheet_row=1422 H=FAIL:DIVERGED_REBASE_CONFLICT repo=/home/jenkins/agent-space-rumi action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-space-rumi (master) precheck failed
  J=git-sync-upload-ahead: agent-space-rumi (master) has diverged and rebasing the local commits onto origin/master conflicted; the rebase was aborted and the local branch is unchanged. Nothing was uploaded. Merge origin/master into the local branch yourself (git merge origin/master), resolve it, then retry.
FOUND sheet_row=1423 H=OK 1f972fb repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=e37d2bb commit=1f972fb after=pushed to origin (master)
FOUND sheet_row=1424 H=OK 1f972fb repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=1f972fb after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1425 H=OK b39bac8 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=1f972fb commit=b39bac8 after=pushed to origin (master)
FOUND sheet_row=1426 H=OK b39bac8 repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=b39bac8 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1427 H=OK 75e28a1 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=b39bac8 commit=75e28a1 after=pushed to origin (master)
FOUND sheet_row=1428 H=OK 75e28a1 repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=75e28a1 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1429 H=OK 4ba31cd repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=75e28a1 commit=4ba31cd after=pushed to origin (master)
FOUND sheet_row=1430 H=OK 4ba31cd repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=4ba31cd after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1431 H=OK 850ce02 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=4ba31cd commit=850ce02 after=pushed to origin (master)
FOUND sheet_row=1432 H=OK 850ce02 repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=850ce02 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1433 H=OK de82539; SHEET_DOWN repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.36.0
  I=synoagentcli exit 1: {"success":false,"error":{"code":"COMMAND_FAILED","message":"[OfficeSpreadsheet] data request failed: GET https://sheetapi.synology.inc/spreadsheets/16hxfbz5j4kWqgimnzrCbcQAGCzTOn
  J=branch=master base=63cfc1b commit=de82539 after=pushed to origin (master)
FOUND sheet_row=1434 H=FAIL:ACTION_FAILED repo=/home/jenkins/agent-framework action=sync-local-clone version=2.36.0
  I=sync-local-clone: -LocalRepo is needed (path of the local clone)
  J=
FOUND sheet_row=1435 H=FAIL:ARGUMENT_INVALID repo=/home/jenkins/agent-framework action=sync-local-clone version=2.36.0
  I=sync-local-clone: -Commit is needed (the published sha that must be in origin/master)
  J=
FOUND sheet_row=1436 H=OK de82539 repo=/home/jenkins/agent-framework action=sync-local-clone version=2.36.0
  I=
  J=branch=master commit=de82539 after=reset the local clone from 63cfc1bb09942cc9de9eb0a1cb94a3c1e3bea690 to de8253982
FOUND sheet_row=1437 H=OK dc2e4e4 repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=de82539 commit=dc2e4e4 after=pushed to origin (master)
FOUND sheet_row=1438 H=OK dc2e4e4 repo=/home/jenkins/agent-framework action=sync-local-clone version=2.36.0
  I=
  J=branch=master commit=dc2e4e4 after=reset the local clone from de8253982d0a5dd3a3f32bf314c27f425cb6c006 to dc2e4e489
FOUND sheet_row=1439 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=-FileMapFile not found: C:\ClaudeCode\tmp-apr\map-lar.json
  J=base=b1c9a22
FOUND sheet_row=1440 H=OK 052a00d repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=b1c9a22 commit=052a00d after=pushed to origin (master)
FOUND sheet_row=1441 H=OK 052a00d repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=052a00d after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1442 H=OK d4397dd repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=052a00d commit=d4397dd after=pushed to origin (master)
FOUND sheet_row=1443 H=OK e779303 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=d4397dd commit=e779303 after=pushed to origin (master)
FOUND sheet_row=1444 H=OK 71b68d1 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=e779303 commit=71b68d1 after=pushed to origin (master)
FOUND sheet_row=1445 H=OK b8cceda repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=850ce02 commit=b8cceda after=pushed to origin (master)
FOUND sheet_row=1446 H=OK b8cceda repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=b8cceda after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1447 H=OK f6513d7 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=b8cceda commit=f6513d7 after=pushed to origin (master)
FOUND sheet_row=1448 H=OK f6513d7 repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=f6513d7 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1449 H=OK fbde78f repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=f6513d7 commit=fbde78f after=pushed to origin (master)
FOUND sheet_row=1450 H=OK fbde78f repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=fbde78f after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1451 H=OK b01f8cf repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=fbde78f commit=b01f8cf after=pushed to origin (master)
FOUND sheet_row=1452 H=OK b01f8cf repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=b01f8cf after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1453 H=OK 495076d repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=b01f8cf commit=495076d after=pushed to origin (master)
FOUND sheet_row=1454 H=OK 495076d repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=495076d after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1455 H=OK ae79058 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=495076d commit=ae79058 after=pushed to origin (master)
FOUND sheet_row=1456 H=OK ae79058 repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=ae79058 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1457 H=OK repo=/tmp/sgb-sa-1795904670/A/work action=snapshot-backup version=2.36.0
  I=
  J=
FOUND sheet_row=1458 H=OK repo=/tmp/sgb-sa-1795904670/A/work action=snapshot-backup version=2.36.0
  I=
  J=branch=backup/pre-sync-20261128-222448 after=pushed branch backup/pre-sync-20261128-222448 to origin (2620616aa618407a81d07f3
FOUND sheet_row=1459 H=OK repo=/tmp/sgb-sa-1795904670/A/work action=snapshot-backup version=2.36.0
  I=
  J=branch=backup/pre-sync-20261128-222500 after=aligned the NAS tree to HEAD 7ba88fedb7e9cb8b8993c4ba65651ab30d042286 (reset --h
FOUND sheet_row=1460 H=FAIL:ACTION_FAILED repo=/tmp/sgb-sa-1795904670/A/work action=snapshot-backup version=2.36.0
  I=snapshot-backup: a merge or rebase is in progress on the NAS tree; finish it (rebase-continue) or abort it first.
  J=
FOUND sheet_row=1461 H=OK repo=/tmp/sgb-sa-1795904670/A/work action=archive-branch version=2.36.0
  I=
  J=branch=side after=deleted branch side on origin and the NAS (kept as archive/side)
FOUND sheet_row=1462 H=OK repo=/tmp/sgb-sa-1795904670/A/work action=archive-branch version=2.36.0
  I=
  J=branch=side
FOUND sheet_row=1463 H=FAIL:BRANCH_NOT_ARCHIVED repo=/tmp/sgb-sa-1795904670/A/work action=archive-branch version=2.36.0
  I=not archived: nasonly NOT_SYNCED
  J=branch=nasonly
FOUND sheet_row=1464 H=FAIL:BRANCH_NOT_ARCHIVED repo=/tmp/sgb-sa-1795904670/A/work action=archive-branch version=2.36.0
  I=not archived: master CHECKED_OUT
  J=branch=master
FOUND sheet_row=1465 H=FAIL:ARGUMENT_INVALID repo=/tmp/sgb-sa-1795904670/A/work action=archive-branch version=2.36.0
  I=invalid -BranchName entry: 'archive/side' (archive/* is already archived)
  J=branch=archive/side
FOUND sheet_row=1466 H=OK repo=/tmp/sas-gas-1795904840/work action=archive-branch version=2.36.0
  I=
  J=branch=side after=deleted branch side on origin and the NAS (kept as archive/side)
FOUND sheet_row=1467 H=OK repo=/tmp/sas-gas-1795904840/work action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261128-222738-clone after=pushed branch backup/pre-sync-20261128-222738-clone to origin (3384a6832860bc9d9
FOUND sheet_row=1468 H=OK repo=/tmp/sas-gas-1795904840/work action=push-branch version=2.36.0
  I=
  J=branch=st1 after=pushed branch st1 to origin (c1b31567eb927cacb8556cdeec290fe4876dec69)
FOUND sheet_row=1469 H=OK repo=/tmp/sas-gas-1795904840/work action=retire-branch version=2.36.0
  I=
  J=branch=dl1@ba992a789c4875d7f3e8c7b556827ab04d305d6e after=deleted branch dl1 (tip ba992a789c4875d7f3e8c7b556827ab04d305d6e) on origin and
FOUND sheet_row=1470 H=OK repo=/tmp/sas-gas-1795904840/work action=bundle-branch version=2.36.0
  I=
  J=branch=dl2@1bb7b84eab2996e5229f0f44f72216f12fdb602c after=bundle /home/jenkins/git-bundles/work/dl2-1bb7b84eab29.bundle (498 bytes) holds
FOUND sheet_row=1471 H=OK repo=/tmp/sas-gas-1795904840/work action=retire-branch version=2.36.0
  I=
  J=branch=dl2@1bb7b84eab2996e5229f0f44f72216f12fdb602c after=deleted branch dl2 (tip 1bb7b84eab2996e5229f0f44f72216f12fdb602c) on origin and
FOUND sheet_row=1472 H=OK d1af1d3 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=ae79058 commit=d1af1d3 after=pushed to origin (master)
FOUND sheet_row=1473 H=OK d1af1d3 repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=d1af1d3 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1474 H=OK ec74533 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=d1af1d3 commit=ec74533 after=pushed to origin (master)
FOUND sheet_row=1475 H=OK ec74533 repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=ec74533 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1476 H=OK 2e7ae62 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=ec74533 commit=2e7ae62 after=pushed to origin (master)
FOUND sheet_row=1477 H=OK 2e7ae62 repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=2e7ae62 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1478 H=OK b6c316d repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=2e7ae62 commit=b6c316d after=pushed to origin (master)
FOUND sheet_row=1479 H=OK b6c316d repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=b6c316d after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1480 H=OK 1f1bb16 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=b6c316d commit=1f1bb16 after=pushed to origin (master)
FOUND sheet_row=1481 H=OK 1f1bb16 repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=1f1bb16 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1482 H=OK repo=/tmp/sgb-bs-1795907947/A/work action=push-branch version=2.36.0
  I=
  J=branch=side after=pushed branch side to origin (49e978329049a5418e2c1eae6211720093324eb6)
FOUND sheet_row=1483 H=OK repo=/tmp/sgb-bs-1795907947/A/work action=push-branch version=2.36.0
  I=
  J=branch=side
FOUND sheet_row=1484 H=OK repo=/tmp/sgb-bs-1795907947/A/work action=push-branch version=2.36.0
  I=
  J=branch=side after=fetched branch side from origin into the NAS (b1b1926e251a97b907983a9423a57ffacc
FOUND sheet_row=1485 H=OK repo=/tmp/sgb-bs-1795907947/A/work action=push-branch version=2.36.0
  I=
  J=branch=up1 after=fetched branch up1 from origin into the NAS (dcc08ccfb04e8f72032f5d691d967fbe28d
FOUND sheet_row=1486 H=FAIL:BRANCH_NOT_SYNCED repo=/tmp/sgb-bs-1795907947/A/work action=push-branch version=2.36.0
  I=not equal on both hops: side DIVERGED
  J=branch=side
FOUND sheet_row=1487 H=OK repo=/tmp/sgb-bs-1795907947/A/work action=push-branch version=2.36.0
  I=
  J=branch=master
FOUND sheet_row=1488 H=OK repo=/tmp/sgb-bs-1795907999/A/work action=push-branch version=2.36.0
  I=
  J=branch=side after=pushed branch side to origin (0739f6ca43c402781f5f29dd67c58cace942bb76)
FOUND sheet_row=1489 H=FAIL:BRANCH_NOT_SYNCED repo=/tmp/sgb-bs-1795907947/A/work action=push-branch version=2.36.0
  I=not equal on both hops: nope MISSING
  J=branch=nope
FOUND sheet_row=1490 H=OK repo=/tmp/sgb-bs-1795907999/A/work action=push-branch version=2.36.0
  I=
  J=branch=side
FOUND sheet_row=1491 H=OK repo=/tmp/sgb-bs-1795907999/A/work action=push-branch version=2.36.0
  I=
  J=branch=side after=fetched branch side from origin into the NAS (48e0b2e3c1b31e4bc80872f0bdac4517f4
FOUND sheet_row=1492 H=OK repo=/tmp/sas-gsb-1795908023/work action=push-branch version=2.36.0
  I=
  J=branch=c1,dv,n1,u1 after=fetched branch u1 from origin into the NAS (695eb24eba46459e3a4c01d1f4c42445f015
FOUND sheet_row=1493 H=OK repo=/tmp/sgb-bs-1795907999/A/work action=push-branch version=2.36.0
  I=
  J=branch=up1 after=fetched branch up1 from origin into the NAS (22dbbd959cdac5b38a0f5a9a772e833609c
FOUND sheet_row=1494 H=FAIL:BRANCH_NOT_SYNCED repo=/tmp/sgb-bs-1795907999/A/work action=push-branch version=2.36.0
  I=not equal on both hops: side DIVERGED
  J=branch=side
FOUND sheet_row=1495 H=OK repo=/tmp/sgb-bs-1795907999/A/work action=push-branch version=2.36.0
  I=
  J=branch=master
FOUND sheet_row=1496 H=FAIL:BRANCH_NOT_SYNCED repo=/tmp/sgb-bs-1795907999/A/work action=push-branch version=2.36.0
  I=not equal on both hops: nope MISSING
  J=branch=nope
FOUND sheet_row=1497 H=OK repo=/tmp/sas-gsb-1795908074/work action=push-branch version=2.36.0
  I=
  J=branch=c1,dv,n1,u1 after=fetched branch u1 from origin into the NAS (f3ccd50a187920f46eea3e66a34fe1be6d3c
FOUND sheet_row=1498 H=OK 71b68d1 repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=71b68d1 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1499 H=FAIL:ACTION_FAILED repo=/home/jenkins/agent-framework action=sync-local-clone version=2.36.0
  I=sync-local-clone: -LocalRepo is needed (path of the local clone)
  J=
FOUND sheet_row=1500 H=OK 215604d repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=dc2e4e4 commit=215604d after=pushed to origin (master)
FOUND sheet_row=1501 H=FAIL:ACTION_FAILED repo=/home/jenkins/agent-framework action=sync-local-clone version=2.36.0
  I=sync-local-clone: -LocalRepo is needed (path of the local clone)
  J=
FOUND sheet_row=1502 H=FAIL:ARGUMENT_INVALID repo=/home/jenkins/agent-framework action=sync-local-clone version=2.36.0
  I=sync-local-clone: -Commit is needed (the published sha that must be in origin/master)
  J=
FOUND sheet_row=1503 H=OK 215604d repo=/home/jenkins/agent-framework action=sync-local-clone version=2.36.0
  I=
  J=branch=master commit=215604d after=reset the local clone from dc2e4e489ac4888de13440d06240534a7fe34409 to 215604dbc
FOUND sheet_row=1504 H=OK 32be543 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=71b68d1 commit=32be543 after=pushed to origin (master)
FOUND sheet_row=1505 H=FAIL:ARGUMENT_INVALID repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=-BranchName required for merge-ff. Example: -BranchName pr-range-evidence
  J=
FOUND sheet_row=1506 H=OK 32be543 repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=32be543 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1507 H=OK 8c1924e repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=32be543 commit=8c1924e after=pushed to origin (master)
FOUND sheet_row=1508 H=OK 8302ccd repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=1f1bb16 commit=8302ccd after=pushed to origin (master)
FOUND sheet_row=1509 H=OK 8302ccd repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=8302ccd after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1510 H=FAIL:DIRTY_WORKTREE repo=/home/jenkins/agent-space-rumi action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-space-rumi (master) local alignment failed
  J=git-sync-upload-ahead: upload to NAS succeeded, but local working tree is dirty -- stopping before local alignment, no checkout -B performed. Dirty files: M project/synology-agent-script-maintain/delegate/todo-git-fix-three-layer-branch-compare-script-20261103-split/ctx/items/todo-git-fix-three-layer-branch-compare-script-20261103.md, M project/synology-agent-script-maintain/delegate/todo-git-fix-three-layer-branch-compare-script-20261103-split/ctx/items/todo-prunestale-resurrects-bundled-branches-20261112.md, ?? project/synology-agent-script-maintain/delegate/todo-git-fix-three-layer-branch-compare-script-20261103-split/out/, ?? project/synology-agent-script-maintain/delegate/todo-git-fix-three-layer-branch-compare-script-20261103-split/prl-run.log, ?? project/synology-agent-script-maintain/delegate/todo-git-fix-three-layer-branch-compare-script-20261103-split/review.tsv
FOUND sheet_row=1511 H=OK 13c201d repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=8302ccd commit=13c201d after=pushed to origin (master)
FOUND sheet_row=1512 H=OK 13c201d repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=13c201d after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1513 H=FAIL:DIRTY_WORKTREE repo=/home/jenkins/agent-space-rumi action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-space-rumi (master) local alignment failed
  J=git-sync-upload-ahead: upload to NAS succeeded, but local working tree is dirty -- stopping before local alignment, no checkout -B performed. Dirty files: M project/synology-agent-script-maintain/delegate/todo-git-fix-three-layer-branch-compare-script-20261103-split/ctx/items/todo-git-fix-three-layer-branch-compare-script-20261103.md, M project/synology-agent-script-maintain/delegate/todo-git-fix-three-layer-branch-compare-script-20261103-split/ctx/items/todo-prunestale-resurrects-bundled-branches-20261112.md, ?? project/synology-agent-script-maintain/delegate/todo-git-fix-three-layer-branch-compare-script-20261103-split/out/, ?? project/synology-agent-script-maintain/delegate/todo-git-fix-three-layer-branch-compare-script-20261103-split/prl-run.log, ?? project/synology-agent-script-maintain/delegate/todo-git-fix-three-layer-branch-compare-script-20261103-split/review.tsv
FOUND sheet_row=1514 H=OK a9257b7 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=8c1924e commit=a9257b7 after=pushed to origin (master)
FOUND sheet_row=1515 H=OK 3ab3a77 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=13c201d commit=3ab3a77 after=pushed to origin (master)
FOUND sheet_row=1516 H=OK 3ab3a77 repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=3ab3a77 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1517 H=OK 0519a37 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=a9257b7 commit=0519a37 after=pushed to origin (master)
FOUND sheet_row=1518 H=OK da33034 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=0519a37 commit=da33034 after=pushed to origin (master)
FOUND sheet_row=1519 H=OK 04f9f00 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=3ab3a77 commit=04f9f00 after=pushed to origin (master)
FOUND sheet_row=1520 H=OK 04f9f00 repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=04f9f00 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1521 H=OK f9cf394 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=da33034 commit=f9cf394 after=pushed to origin (master)
FOUND sheet_row=1522 H=OK 363e8b9 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=f9cf394 commit=363e8b9 after=pushed to origin (master)
FOUND sheet_row=1523 H=OK 58afb6f repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=363e8b9 commit=58afb6f after=pushed to origin (master)
FOUND sheet_row=1524 H=OK 8776d4e repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=58afb6f commit=8776d4e after=pushed to origin (master)
FOUND sheet_row=1525 H=OK 7bf0beb repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=04f9f00 commit=7bf0beb after=pushed to origin (master)
FOUND sheet_row=1526 H=OK 7bf0beb repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=7bf0beb after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1527 H=OK 8776d4e repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=8776d4e after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1528 H=FAIL:ACTION_FAILED repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I='ssh.exe' 程式無法執行: The filename or extension is too long位於 C:\Users\Synology\.claude\skills\synology-git-backend\synology-git-backend.ps1:722 字元:16
  J=base=8776d4e after=uploaded synocam/synocam-web-ui-autotest/slides/synocam-web-ui-autotest-result/R
FOUND sheet_row=1529 H=OK 39db5a9 repo=/tmp/gsua-e2e-1795912383/work action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=a99469a commit=39db5a9 after=pushed to origin (master)
FOUND sheet_row=1530 H= repo=/tmp/gsua-e2e-mod-1795912406/work action=sync-upload-ahead version=2.36.0
  I=
  J=
FOUND sheet_row=1531 H=OK e66088e; SHEET_DOWN repo=/tmp/gsua-e2e-mod-1795912406/work action=sync-upload-ahead version=2.36.0
  I=synoagentcli exit 1: {"success":false,"error":{"code":"COMMAND_FAILED","message":"[OfficeSpreadsheet] data request failed: PUT https://sheetapi.synology.inc/spreadsheets/16hxfbz5j4kWqgimnzrCbcQAGCzTOn
  J=branch=master base=fa65d53 commit=e66088e after=pushed to origin (master)
FOUND sheet_row=1532 H=OK 62fcf2b; SHEET_DOWN repo=/tmp/gsua-e2e-lag-1795912438/work action=sync-upload-ahead version=2.36.0
  I=synoagentcli exit 1: {"success":false,"error":{"code":"COMMAND_FAILED","message":"[OfficeSpreadsheet] data request failed: GET https://sheetapi.synology.inc/spreadsheets/16hxfbz5j4kWqgimnzrCbcQAGCzTOn
  J=branch=master base=16be206 commit=62fcf2b after=pushed to origin (master)
FOUND sheet_row=1533 H=OK 62fcf2b repo=/tmp/gsua-e2e-lag-1795912438/work action=merge-ff version=2.36.0
  I=
  J=branch=master commit=62fcf2b after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1534 H=OK df13fb5 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=8776d4e commit=df13fb5 after=pushed to origin (master)
FOUND sheet_row=1535 H=OK 16bbafa repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=df13fb5 commit=16bbafa after=pushed to origin (master)
FOUND sheet_row=1536 H=OK dd32984 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=16bbafa commit=dd32984 after=pushed to origin (master)
FOUND sheet_row=1537 H=OK dd32984 repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=dd32984 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1538 H=STALE_TAKEOVER:10206-DT-016:12496:69702d2f repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=
FOUND sheet_row=1539 H=FAIL:BASELINE_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=Refusing to overwrite synocam/synocam-web-ui-autotest/STATE.md : no baseline recorded for C:/AI_cowork/_apr_mirror/proj/STATE.md.
  J=
FOUND sheet_row=1540 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:dd3298496 c repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=upload-guard: refusing to overwrite 'test-environment-maintain/synoci-environment-build/ENV.md': upstream could not be checked (fail-closed). fetched 'origin' 'master' but FETCH_HEAD is not a commit
  J=base=dd32984
FOUND sheet_row=1541 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:dd3298496 c repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=upload-guard: refusing to overwrite 'synocam/synocam-web-ui-autotest/STATE.md'. the file exists upstream and no -BaseCommit was given. Declare the commit you edited from (the sha printed by 'read -Ref
  J=
FOUND sheet_row=1542 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:dd3298496 c repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=upload-guard: refusing to overwrite 'test-environment-maintain/synoci-environment-build/ENV.md': upstream could not be checked (fail-closed). fetched 'origin' 'master' but FETCH_HEAD is not a commit
  J=base=dd32984
FOUND sheet_row=1543 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=dd32984 after=uploaded synocam/synocam-web-ui-autotest/STATE.md to the NAS working tree (not c
FOUND sheet_row=1544 H=FAIL:SSH_FAILED repo=/home/jenkins/agent-workspace action=publish version=2.36.0
  I=SSH step failed (exit 128): pull --rebase
  J=commit=8e0f3af after=commit created in NAS working tree
FOUND sheet_row=1545 H=OK ca1d834 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=dd32984 commit=ca1d834 after=pushed to origin (master)
FOUND sheet_row=1546 H=OK 85f25d9 repo=/home/jenkins/agent-workspace action=publish version=2.36.0
  I=
  J=branch=master commit=85f25d9 after=pushed to origin (master)
FOUND sheet_row=1547 H=FAIL:ACTION_FAILED; STOLEN:10206-DT-016:12496:69702d2f repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I='ssh.exe' 程式無法執行: The filename or extension is too long位於 C:\Users\Synology\.claude\skills\synology-git-backend\synology-git-backend.ps1:722 字元:16
  J=base=dd32984 after=uploaded synocam/synocam-web-ui-autotest/slides/synocam-web-ui-autotest-result/R
FOUND sheet_row=1548 H=LOCK_TIMEOUT:10206-DT-016:8540:a9138efc repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:8540:a9138efc; AgeSec=256}
  J=base=85f25d9
FOUND sheet_row=1549 H=LOCK_TIMEOUT:10206-DT-016:8540:a9138efc repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:8540:a9138efc; AgeSec=357}
  J=base=85f25d9
FOUND sheet_row=1550 H=OK repo=/home/jenkins/agent-workspace action=remove version=2.36.0
  I=
  J=after=removed synocam/synocam-web-ui-autotest/runtime/items/todo-state-index-orphaned-
FOUND sheet_row=1551 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=85f25d9 after=uploaded synocam/synocam-web-ui-autotest/STATE.md to the NAS working tree (not c
FOUND sheet_row=1552 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=85f25d9 after=uploaded synocam/synocam-web-ui-autotest/runtime/archive/done-state-index-orphan
FOUND sheet_row=1553 H=OK 9494485 repo=/home/jenkins/agent-workspace action=publish version=2.36.0
  I=
  J=branch=master commit=9494485 after=pushed to origin (master)
FOUND sheet_row=1554 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:94944858e c repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=upload-guard: refusing to overwrite 'synocam/synocam-web-ui-autotest/STATE.md'. upstream changed this file since your base (dd32984965c5c6e27162051dfa39a68822cf5536). Re-read it (read -Ref), reapply y
  J=base=dd32984
FOUND sheet_row=1555 H=STALE_TAKEOVER:10206-DT-016:14212:d9214671 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=
FOUND sheet_row=1556 H=LOCK_TIMEOUT:10206-DT-016:6884:8bc363a4 repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:6884:8bc363a4; AgeSec=339}
  J=base=9494485
FOUND sheet_row=1557 H=LOCK_TIMEOUT:10206-DT-016:6884:8bc363a4 repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:6884:8bc363a4; AgeSec=437}
  J=base=9494485
FOUND sheet_row=1558 H=STALE_TAKEOVER:10202-DT-005:14260:715f6bd7 repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=
FOUND sheet_row=1559 H=FAIL:PRECONDITION_REFUSED; SHEET_DOWN; CUT_IN:10206-DT-016:6884:1796006630:wb9csyx0 repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=-LocalFile not found: C:\AI_cowork\_apr_mirror\scr2.py
  J=base=9494485
FOUND sheet_row=1560 H=STALE_TAKEOVER:10202-DT-007:14048:415a9d5d repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=
FOUND sheet_row=1561 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:94944858e c; STOLEN:10206-DT-016:14212:d9214671 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=upload-guard: refusing to overwrite 'synocam/synocam-web-ui-autotest/items/todo-p3-test_0063.md': upstream could not be checked (fail-closed). fetched 'origin' 'master' but FETCH_HEAD is not a commit
  J=base=9494485
FOUND sheet_row=1562 H=LOCK_TIMEOUT:10206-DT-016:4536:d375c82f repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:4536:d375c82f; AgeSec=482}
  J=base=9494485
FOUND sheet_row=1563 H=LOCK_TIMEOUT:10206-DT-016:4536:d375c82f repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:4536:d375c82f; AgeSec=576}
  J=base=9494485
FOUND sheet_row=1564 H=LOCK_TIMEOUT:10206-DT-016:4536:d375c82f repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:4536:d375c82f; AgeSec=604}
  J=base=9494485
FOUND sheet_row=1565 H=LOCK_TIMEOUT:10206-DT-016:14212:d9214671 repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:14212:d9214671; AgeSec=638}
  J=base=9494485
FOUND sheet_row=1566 H=STALE_TAKEOVER:10202-DT-007:5516:b28de071 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=
FOUND sheet_row=1567 H=STALE_TAKEOVER:10206-DT-016:7808:b2348dc1 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=
FOUND sheet_row=1568 H=OK 5fdb7bb repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=7bf0beb commit=5fdb7bb after=pushed to origin (master)
FOUND sheet_row=1569 H=LOCK_TIMEOUT:10206-DT-016:14212:d9214671 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:14212:d9214671; AgeSec=596}
  J=base=9494485
FOUND sheet_row=1570 H=LOCK_TIMEOUT:10206-DT-016:14212:d9214671 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:14212:d9214671; AgeSec=620}
  J=base=9494485
FOUND sheet_row=1571 H=OK 5fdb7bb repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=5fdb7bb after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1572 H=LOCK_TIMEOUT:10206-DT-016:14212:d9214671 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:14212:d9214671; AgeSec=730}
  J=base=9494485
FOUND sheet_row=1573 H=STALE_TAKEOVER:10206-DT-016:7808:b2348dc1 repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=
FOUND sheet_row=1574 H=STALE_TAKEOVER:10202-DT-007:7408:248fcad5 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=
FOUND sheet_row=1575 H=OK 5860a08 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=5fdb7bb commit=5860a08 after=pushed to origin (master)
FOUND sheet_row=1576 H=LOCK_TIMEOUT:10206-DT-016:4012:1796007999:h6f7lbc5; SHEET_DOWN; CUT_IN:10206-DT-016:4012:1796007999:h6f7lbc5 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:4012:1796007999:h6f7lbc5; AgeSec=92}
  J=base=9494485
FOUND sheet_row=1577 H=LOCK_TIMEOUT:10202-DT-007:7508:b02bf2b5 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-007:7508:b02bf2b5; AgeSec=546}
  J=base=9494485
FOUND sheet_row=1578 H=LOCK_TIMEOUT:10202-DT-007:7508:b02bf2b5 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-007:7508:b02bf2b5; AgeSec=555}
  J=base=9494485
FOUND sheet_row=1579 H=OK 5860a08 repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=5860a08 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1580 H=LOCK_TIMEOUT:10202-DT-007:7508:b02bf2b5 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-007:7508:b02bf2b5; AgeSec=652}
  J=base=9494485
FOUND sheet_row=1581 H=LOCK_TIMEOUT:10202-DT-007:7508:b02bf2b5 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-007:7508:b02bf2b5; AgeSec=659}
  J=base=9494485
FOUND sheet_row=1582 H=LOCK_TIMEOUT:10206-DT-016:4012:1796007999:h6f7lbc5; SHEET_DOWN; CUT_IN:10206-DT-016:4012:1796007999:h6f7lbc5 repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:4012:1796007999:h6f7lbc5; AgeSec=305}
  J=base=9494485
FOUND sheet_row=1583 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=-LocalFile not found: C:\AI_cowork\_apr_mirror${1//\//\}
  J=base=9494485
FOUND sheet_row=1584 H=LOCK_TIMEOUT:10202-DT-005:14260:715f6bd7 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-005:14260:715f6bd7; AgeSec=738}
  J=base=9494485
FOUND sheet_row=1585 H=LOCK_TIMEOUT:10202-DT-005:14260:715f6bd7 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-005:14260:715f6bd7; AgeSec=745}
  J=base=9494485
FOUND sheet_row=1586 H=LOCK_TIMEOUT:10202-DT-005:14260:715f6bd7 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-005:14260:715f6bd7; AgeSec=851}
  J=base=9494485
FOUND sheet_row=1587 H=OK 362c684 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=5860a08 commit=362c684 after=pushed to origin (master)
FOUND sheet_row=1588 H=OK 362c684 repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=362c684 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1589 H=OK 3b34611 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=9494485 commit=3b34611 after=pushed to origin (master)
FOUND sheet_row=1590 H=OK 362c684 repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=362c684
FOUND sheet_row=1591 H=FAIL:UPLOAD_BASE_STALE; SHEET_DOWN; PUSHED_UNDER:94944858e c repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=upload-guard: refusing to overwrite 'synocam/synocam-web-ui-autotest/archive/merged-result-check-20261109-nonroot-fails-contract-blocked-20261127.md': upstream could not be checked (fail-closed). fetc
  J=base=9494485
FOUND sheet_row=1592 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=-LocalFile not found: C:\AI_cowork\_apr_mirror${1//\//\}
  J=base=9494485
FOUND sheet_row=1593 H=OK f21d1c7; SHEET_DOWN; CUT_IN:10206-DT-016:4012:1796007999:h6f7lbc5 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=synoagentcli exit 1: {"success":false,"error":{"code":"COMMAND_FAILED","message":"[OfficeSpreadsheet] data request failed: GET https://sheetapi.synology.inc/spreadsheets/16hxfbz5j4kWqgimnzrCbcQAGCzTOn
  J=branch=master base=9494485 commit=f21d1c7 after=pushed to origin (master)
FOUND sheet_row=1594 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=-LocalFile not found: C:\AI_cowork\_apr_mirror${1//\//\}
  J=base=9494485
FOUND sheet_row=1595 H=OK 3b34611 repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=3b34611 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1596 H=OK 59dbedd repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=215604d commit=59dbedd after=pushed to origin (master)
FOUND sheet_row=1597 H=FAIL:UPLOAD_BASE_BEHIND repo=/home/jenkins/agent-workspace action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-workspace (master) precheck failed
  J=git-sync-upload-ahead: origin/master (94944858e03e9d552066ec83c756d4e7149f9bdb) is behind the real upstream tip 3b3461101a1c07f38a05aae0fc2f72aa4354765e, which the NAS main tree already has; nothing was uploaded. Run git fetch origin, then retry.
FOUND sheet_row=1598 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=3b34611 after=uploaded synocam/synocam-web-ui-autotest/script/rc_check_structure.py to the NAS
FOUND sheet_row=1599 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=-LocalFile not found: C:\AI_cowork\_apr_mirror${1//\//\}
  J=base=3b34611
FOUND sheet_row=1600 H=STALE_TAKEOVER:10206-DT-016:8928:e4bd5ed6 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=
FOUND sheet_row=1601 H=LOCK_TIMEOUT:10206-DT-016:7960:eab8eccd repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:7960:eab8eccd; AgeSec=323}
  J=base=3b34611
FOUND sheet_row=1602 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=-LocalFile not found: C:\AI_cowork\_apr_mirror${1//\//\}
  J=base=3b34611
FOUND sheet_row=1603 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=-LocalFile not found: C:\AI_cowork\_apr_mirror${1//\//\}
  J=base=3b34611
FOUND sheet_row=1604 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=-LocalFile not found: C:\AI_cowork\_apr_mirror${1//\//\}
  J=base=3b34611
FOUND sheet_row=1605 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=-LocalFile not found: C:\AI_cowork\_apr_mirror${1//\//\}
  J=base=3b34611
FOUND sheet_row=1606 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=-LocalFile not found: C:\AI_cowork\_apr_mirror${1//\//\}
  J=base=3b34611
FOUND sheet_row=1607 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=-LocalFile not found: C:\AI_cowork\_apr_mirror${1//\//\}
  J=base=3b34611
FOUND sheet_row=1608 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=-LocalFile not found: C:\AI_cowork\_apr_mirror${1//\//\}
  J=base=3b34611
FOUND sheet_row=1609 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=-LocalFile not found: C:\AI_cowork\_apr_mirror${1//\//\}
  J=base=3b34611
FOUND sheet_row=1610 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=-LocalFile not found: C:\AI_cowork\_apr_mirror${1//\//\}
  J=base=3b34611
FOUND sheet_row=1611 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=-LocalFile not found: C:\AI_cowork\_apr_mirror${1//\//\}
  J=base=3b34611
FOUND sheet_row=1612 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=-LocalFile not found: C:\AI_cowork\_apr_mirror${1//\//\}
  J=base=3b34611
FOUND sheet_row=1613 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=-LocalFile not found: C:\AI_cowork\_apr_mirror${1//\//\}
  J=base=3b34611
FOUND sheet_row=1614 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=-LocalFile not found: C:\AI_cowork\_apr_mirror${1//\//\}
  J=base=3b34611
FOUND sheet_row=1615 H=FAIL:ACTION_FAILED; STOLEN:10206-DT-016:8928:e4bd5ed6 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I='ssh.exe' 程式無法執行: The filename or extension is too long位於 C:\Users\Synology\.claude\skills\synology-git-backend\synology-git-backend.ps1:722 字元:16
  J=base=3b34611 after=uploaded synocam/synocam-web-ui-autotest/slides/synocam-web-ui-autotest-result/R
FOUND sheet_row=1616 H=STALE_TAKEOVER:10206-DT-016:5956:4dd41978 repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=
FOUND sheet_row=1617 H=FAIL:PRECONDITION_REFUSED; SHEET_DOWN repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=-LocalFile not found: C:\AI_cowork\_apr_mirror${1//\//\}
  J=base=3b34611
FOUND sheet_row=1618 H=FAIL:PRECONDITION_REFUSED; SHEET_DOWN repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=-LocalFile not found: C:\AI_cowork\_apr_mirror${1//\//\}
  J=base=3b34611
FOUND sheet_row=1619 H=LOCK_TIMEOUT:10206-DT-016:8848:f33c843d repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:8848:f33c843d; AgeSec=478}
  J=base=3b34611
FOUND sheet_row=1620 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=-LocalFile not found: C:\AI_cowork\_apr_mirror${1//\//\}
  J=base=3b34611
FOUND sheet_row=1621 H=LOCK_TIMEOUT:10206-DT-016:8848:f33c843d repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:8848:f33c843d; AgeSec=614}
  J=base=3b34611
FOUND sheet_row=1622 H=STALE_TAKEOVER:10206-DT-016:1448:cf28a076 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=
FOUND sheet_row=1623 H=LOCK_TIMEOUT:10206-DT-016:11192:fc786846 repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:11192:fc786846; AgeSec=319}
  J=base=3b34611
FOUND sheet_row=1624 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=-LocalFile not found: C:\AI_cowork\_apr_mirror${1//\//\}
  J=base=3b34611
FOUND sheet_row=1625 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=-LocalFile not found: C:\AI_cowork\_apr_mirror${1//\//\}
  J=base=3b34611
FOUND sheet_row=1626 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=-LocalFile not found: C:\AI_cowork\_apr_mirror${1//\//\}
  J=base=3b34611
FOUND sheet_row=1627 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=-LocalFile not found: C:\AI_cowork\_apr_mirror${1//\//\}
  J=base=3b34611
FOUND sheet_row=1628 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=-LocalFile not found: C:\AI_cowork\_apr_mirror${1//\//\}
  J=base=3b34611
FOUND sheet_row=1629 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=-LocalFile not found: C:\AI_cowork\_apr_mirror${1//\//\}
  J=base=3b34611
FOUND sheet_row=1630 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=-LocalFile not found: C:\AI_cowork\_apr_mirror${1//\//\}
  J=base=3b34611
FOUND sheet_row=1631 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=-LocalFile not found: C:\AI_cowork\_apr_mirror${1//\//\}
  J=base=3b34611
FOUND sheet_row=1632 H=FAIL:ACTION_FAILED; STOLEN:10206-DT-016:1448:cf28a076 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I='ssh.exe' 程式無法執行: The filename or extension is too long位於 C:\Users\Synology\.claude\skills\synology-git-backend\synology-git-backend.ps1:722 字元:16
  J=base=3b34611 after=uploaded synocam/synocam-web-ui-autotest/slides/synocam-web-ui-autotest-result/R
FOUND sheet_row=1633 H=STALE_TAKEOVER:10206-DT-016:5196:7267fd03 repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=
FOUND sheet_row=1634 H=LOCK_TIMEOUT:10206-DT-016:11192:fc786846 repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:11192:fc786846; AgeSec=188}
  J=base=3b34611
FOUND sheet_row=1635 H=STALE_TAKEOVER:10206-DT-016:5196:7267fd03 repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=
FOUND sheet_row=1636 H=FAIL:PRECONDITION_REFUSED; SHEET_DOWN repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=-LocalFile not found: C:\AI_cowork\_apr_mirror${l//\//\}
  J=base=3b34611
FOUND sheet_row=1637 H=FAIL:PRECONDITION_REFUSED; SHEET_DOWN repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=-LocalFile not found: C:\AI_cowork\_apr_mirror${l//\//\}
  J=base=3b34611
FOUND sheet_row=1638 H=FAIL:PRECONDITION_REFUSED; SHEET_DOWN; CUT_IN:10206-DT-016:8540:1796011322:cwyhvzao repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=-LocalFile not found: C:\AI_cowork\_apr_mirror${1//\//\}
  J=base=3b34611
FOUND sheet_row=1639 H=FAIL:PRECONDITION_REFUSED; SHEET_DOWN repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=-LocalFile not found: C:\AI_cowork\_apr_mirror${1//\//\}
  J=base=3b34611
FOUND sheet_row=1640 H=STALE_TAKEOVER:10206-DT-016:7568:19725105 repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=
FOUND sheet_row=1641 H=LOCK_TIMEOUT:10206-DT-016:13636:a1eaee80 repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:13636:a1eaee80; AgeSec=502}
  J=base=3b34611
FOUND sheet_row=1642 H=LOCK_TIMEOUT:10206-DT-016:13636:a1eaee80 repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:13636:a1eaee80; AgeSec=578}
  J=base=3b34611
FOUND sheet_row=1643 H=LOCK_TIMEOUT:10206-DT-016:13636:a1eaee80 repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:13636:a1eaee80; AgeSec=768}
  J=base=3b34611
FOUND sheet_row=1644 H=LOCK_TIMEOUT:10206-DT-016:13636:a1eaee80 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:13636:a1eaee80; AgeSec=622}
  J=base=3b34611
FOUND sheet_row=1645 H=LOCK_TIMEOUT:10206-DT-016:10740:7c0cb28f repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:10740:7c0cb28f; AgeSec=581}
  J=base=3b34611
FOUND sheet_row=1646 H=LOCK_TIMEOUT:10206-DT-016:13636:a1eaee80 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:13636:a1eaee80; AgeSec=772}
  J=base=3b34611
FOUND sheet_row=1647 H=LOCK_TIMEOUT:10206-DT-016:10740:7c0cb28f repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:10740:7c0cb28f; AgeSec=769}
  J=base=3b34611
FOUND sheet_row=1648 H=LOCK_TIMEOUT:10206-DT-016:10740:7c0cb28f repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:10740:7c0cb28f; AgeSec=845}
  J=base=3b34611
FOUND sheet_row=1649 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=-LocalFile not found: C:\AI_cowork\_apr_mirror${l//\//\}
  J=base=3b34611
FOUND sheet_row=1650 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:3b3461101 c repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=upload-guard: refusing to overwrite 'synocam/synocam-web-ui-autotest/archive/done-test_0053-2026-1002-fc600-recording-full-config-readtimeout-fail-untriaged.md': upstream could not be checked (fail-cl
  J=base=3b34611
FOUND sheet_row=1651 H=LOCK_TIMEOUT:10206-DT-016:11312:4e3ef9ec repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:11312:4e3ef9ec; AgeSec=256}
  J=base=3b34611
FOUND sheet_row=1652 H=LOCK_TIMEOUT:10206-DT-016:11312:4e3ef9ec repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:11312:4e3ef9ec; AgeSec=286}
  J=base=3b34611
FOUND sheet_row=1653 H=LOCK_TIMEOUT:10206-DT-016:11312:4e3ef9ec repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:11312:4e3ef9ec; AgeSec=513}
  J=base=3b34611
FOUND sheet_row=1654 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=3b34611 after=uploaded synocam/synocam-web-ui-autotest/script/sheet_verify.py to the NAS worki
FOUND sheet_row=1655 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=3b34611 after=uploaded synocam/synocam-web-ui-autotest/script/sheet_verify.py to the NAS worki
FOUND sheet_row=1656 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=3b34611 after=uploaded synocam/synocam-web-ui-autotest/agent/RESULT-CHECK.md to the NAS workin
FOUND sheet_row=1657 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=3b34611 after=uploaded synocam/synocam-web-ui-autotest/runtime/archive/done-result-check-basel
FOUND sheet_row=1658 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=3b34611 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-checklist-rows-139-1
FOUND sheet_row=1659 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=3b34611 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-phase3-fix-failing/i
FOUND sheet_row=1660 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=3b34611 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-coverage-gaps-api-fe
FOUND sheet_row=1661 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=3b34611 after=uploaded synocam/synocam-web-ui-autotest/STATE.md to the NAS working tree (not c
FOUND sheet_row=1662 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=sync-upload-ahead -TempWorktree refused: the NAS main working tree has uncommitted changes that overlap this upload/delete scope (overlap):
  J=base=3b34611
FOUND sheet_row=1663 H=OK repo=/home/jenkins/agent-workspace action=remove version=2.36.0
  I=
  J=after=removed synocam/synocam-web-ui-autotest/runtime/items/todo-result-check-baseline
FOUND sheet_row=1664 H=OK fcf2df8 repo=/home/jenkins/agent-workspace action=publish version=2.36.0
  I=
  J=branch=master commit=fcf2df8 after=pushed to origin (master)
FOUND sheet_row=1665 H=STALE_TAKEOVER:10206-DT-016:7596:effa3cf7 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=
FOUND sheet_row=1666 H=LOCK_TIMEOUT:10206-DT-016:2692:f0144cb4 repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:2692:f0144cb4; AgeSec=374}
  J=base=fcf2df8
FOUND sheet_row=1667 H=LOCK_TIMEOUT:10206-DT-016:2692:f0144cb4 repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:2692:f0144cb4; AgeSec=485}
  J=
FOUND sheet_row=1668 H=LOCK_TIMEOUT:10206-DT-016:2692:f0144cb4 repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:2692:f0144cb4; AgeSec=586}
  J=
FOUND sheet_row=1669 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=fcf2df8 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-acc2-dc-0066-after-0
FOUND sheet_row=1670 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:fcf2df8e2 c repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=upload-guard: refusing to overwrite 'synocam/synocam-web-ui-autotest/runtime/round-20261130a/dc-web-probe/probe_dc_web.py': upstream could not be checked (fail-closed). 以 "1" 引數呼叫 "ReadAllBytes" 時發生例外
  J=
FOUND sheet_row=1671 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:fcf2df8e2 c repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=upload-guard: refusing to overwrite 'synocam/synocam-web-ui-autotest/runtime/round-20261130a/dc-web-probe/probe_dc_web.out.txt': upstream could not be checked (fail-closed). fetched 'origin' 'master'
  J=
FOUND sheet_row=1672 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:unknown repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=upload-guard: refusing to overwrite 'synocam/synocam-web-ui-autotest/runtime/round-20261130a/dc-web-probe/build4_dc500z_0058_0068.txt': upstream could not be checked (fail-closed). fetched 'origin' 'm
  J=
FOUND sheet_row=1673 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:fcf2df8e2 c repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=upload-guard: refusing to overwrite 'synocam/synocam-web-ui-autotest/runtime/round-20261130a/dc-web-probe/probe_dc_web.py': upstream could not be checked (fail-closed). 以 "1" 引數呼叫 "ReadAllBytes" 時發生例外
  J=base=fcf2df8
FOUND sheet_row=1674 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:fcf2df8e2 c repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=upload-guard: refusing to overwrite 'synocam/synocam-web-ui-autotest/runtime/round-20261130a/dc-web-probe/probe_dc_web.out.txt': upstream could not be checked (fail-closed). Exception calling "ReadAll
  J=base=fcf2df8
FOUND sheet_row=1675 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:fcf2df8e2 c repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=upload-guard: refusing to overwrite 'synocam/synocam-web-ui-autotest/runtime/round-20261130a/dc-web-probe/build4_dc500z_0058_0068.txt': upstream could not be checked (fail-closed). Exception calling "
  J=base=fcf2df8
FOUND sheet_row=1676 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=fcf2df8 after=uploaded synocam/synocam-web-ui-autotest/runtime/round-20261130a/dc-web-probe/pr
FOUND sheet_row=1677 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:fcf2df8e2 c repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=upload-guard: refusing to overwrite 'synocam/synocam-web-ui-autotest/runtime/round-20261130a/dc-web-probe/probe_dc_web.out.txt': upstream could not be checked (fail-closed). 以 "1" 引數呼叫 "ReadAllBytes"
  J=base=fcf2df8
FOUND sheet_row=1678 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:fcf2df8e2 c repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=upload-guard: refusing to overwrite 'synocam/synocam-web-ui-autotest/runtime/round-20261130a/dc-web-probe/build4_dc500z_0058_0068.txt': upstream could not be checked (fail-closed). Exception calling "
  J=base=fcf2df8
FOUND sheet_row=1679 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:fcf2df8e2 c; STOLEN:10206-DT-016:7596:effa3cf7 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=upload-guard: refusing to overwrite 'synocam/synocam-web-ui-autotest/runtime/ISSUES_20260914.md': upstream could not be checked (fail-closed). fetched 'origin' 'master' but FETCH_HEAD is not a commit
  J=base=fcf2df8
FOUND sheet_row=1680 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=after=uploaded synocam/synocam-web-ui-autotest/runtime/round-20261130a/dc-web-probe/pr
FOUND sheet_row=1681 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=after=uploaded synocam/synocam-web-ui-autotest/runtime/round-20261130a/dc-web-probe/bu
FOUND sheet_row=1682 H=OK 8daaed9 repo=/home/jenkins/agent-workspace action=publish version=2.36.0
  I=
  J=branch=master commit=8daaed9 after=pushed to origin (master)
FOUND sheet_row=1683 H=STALE_TAKEOVER:10206-DT-016:12156:d349b669 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=
FOUND sheet_row=1684 H=LOCK_TIMEOUT:10206-DT-016:8540:98c14a04 repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:8540:98c14a04; AgeSec=182}
  J=base=8daaed9
FOUND sheet_row=1685 H=LOCK_TIMEOUT:10206-DT-016:8540:98c14a04 repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:8540:98c14a04; AgeSec=266}
  J=base=8daaed9
FOUND sheet_row=1686 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=8daaed9 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-jenkins-next-version
FOUND sheet_row=1687 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:unknown repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=upload-guard: refusing to overwrite 'synocam/synocam-web-ui-autotest/runtime/items/todo-dc400-civetweb-worker-core-product-report-20261126.md': upstream could not be checked (fail-closed). cannot dete
  J=base=8daaed9
FOUND sheet_row=1688 H=FAIL:SSH_UNREACHABLE repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=SSH connection error (exit -1073741502): the probe could not be completed, so its answer is unknown (not 'absent'). Probe: if mkdir '/tmp/.sgb-lock-_home_jenkins_agent_workspace' 2>/dev/null; then
  J=base=8daaed9
FOUND sheet_row=1689 H=LOCK_TIMEOUT:10206-DT-016:10476:1353d863 repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:10476:1353d863; AgeSec=362}
  J=base=8daaed9
FOUND sheet_row=1690 H=LOCK_TIMEOUT:10206-DT-016:10476:1796014850:fsqy1nge; CUT_IN:10206-DT-016:10476:1796014850:fsqy1nge repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:10476:1796014850:fsqy1nge; AgeSec=148}
  J=base=8daaed9
FOUND sheet_row=1691 H=OK; CUT_IN:10206-DT-016:10476:1796014850:fsqy1nge repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=8daaed9 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-dc400-civetweb-worke
FOUND sheet_row=1692 H=LOCK_TIMEOUT:10206-DT-016:4068:8de0c961 repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:4068:8de0c961; AgeSec=259}
  J=base=8daaed9
FOUND sheet_row=1693 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:8daaed974 c; STOLEN:10206-DT-016:12156:d349b669 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=upload-guard: refusing to overwrite 'synocam/synocam-web-ui-autotest/items/test_0058-2026-1119-fc600-core-dump-check-ssh-banner-fail-untriaged.md': upstream could not be checked (fail-closed). fetched
  J=base=fcf2df8
FOUND sheet_row=1694 H=STALE_TAKEOVER:10206-DT-016:11428:abac21c5 repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=
FOUND sheet_row=1695 H=STALE_TAKEOVER:10206-DT-016:11428:abac21c5 repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=
FOUND sheet_row=1696 H=LOCK_TIMEOUT:10206-DT-016:4068:8de0c961 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:4068:8de0c961; AgeSec=529}
  J=base=8daaed9
FOUND sheet_row=1697 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=8daaed9 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-bc800z-dc800-svs-001
FOUND sheet_row=1698 H=LOCK_TIMEOUT:10206-DT-016:12088:a5981ac3 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:12088:a5981ac3; AgeSec=616}
  J=base=8daaed9
FOUND sheet_row=1699 H=OK 2069c32 repo=/home/jenkins/agent-workspace action=publish version=2.36.0
  I=
  J=branch=master commit=2069c32 after=pushed to origin (master)
FOUND sheet_row=1700 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:2069c3290 c repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=upload-guard: refusing to overwrite 'synocam/synocam-web-ui-autotest/archive/done-test-item-closure-rule/execution/complete-lines.txt': upstream could not be checked (fail-closed). fetched 'origin' 'm
  J=base=8daaed9
FOUND sheet_row=1701 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=-LocalFile not found: C:\AI_cowork\_apr_mirror\out3$n.md
  J=base=2069c32
FOUND sheet_row=1702 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=-LocalFile not found: C:\AI_cowork\_apr_mirror\out3$n.md
  J=base=2069c32
FOUND sheet_row=1703 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=2069c32 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-dc400-svs-0007-camer
FOUND sheet_row=1704 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=2069c32 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-dc400-svs-0012-camer
FOUND sheet_row=1705 H=OK a9ddc17 repo=/home/jenkins/agent-workspace action=publish version=2.36.0
  I=
  J=branch=master commit=a9ddc17 after=pushed to origin (master)
FOUND sheet_row=1706 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:a9ddc1735 c repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=upload-guard: refusing to overwrite 'synocam/synocam-web-ui-autotest/archive/done-test0006-dc800-legal-resolutions-table/evidence/live_dev_dc800.log': upstream could not be checked (fail-closed). fetc
  J=base=2069c32
FOUND sheet_row=1707 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=a9ddc17 after=uploaded synocam/synocam-web-ui-autotest/STATE.md to the NAS working tree (not c
FOUND sheet_row=1708 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=a9ddc17 after=uploaded synocam/synocam-web-ui-autotest/TARGET.md to the NAS working tree (not
FOUND sheet_row=1709 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=a9ddc17 after=uploaded synocam/synocam-web-ui-autotest/agent/DECISION.md to the NAS working tr
FOUND sheet_row=1710 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=a9ddc17 after=uploaded synocam/synocam-web-ui-autotest/agent/RESULT-CHECK.md to the NAS workin
FOUND sheet_row=1711 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=sync-upload-ahead -TempWorktree refused: the NAS main working tree has uncommitted changes that overlap this upload/delete scope (overlap):
  J=base=2069c32
FOUND sheet_row=1712 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=a9ddc17 after=uploaded synocam/synocam-web-ui-autotest/agent/VERIFY.md to the NAS working tree
FOUND sheet_row=1713 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=a9ddc17 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-cc-legal-bitrate-tab
FOUND sheet_row=1714 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=a9ddc17 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-fc600-substream-rese
FOUND sheet_row=1715 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=a9ddc17 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-p3-0045-fc600-403.md
FOUND sheet_row=1716 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=a9ddc17 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-p3-svs-test_0001.md
FOUND sheet_row=1717 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=a9ddc17 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-p3-svs-test_0003.md
FOUND sheet_row=1718 H=OK repo=/home/jenkins/agent-workspace action=snapshot-backup version=2.36.0
  I=
  J=branch=backup/pre-sync-20261130-053252 after=aligned the NAS tree to HEAD a9ddc17352232d2352c261855604aa413b347c22 (reset --h
FOUND sheet_row=1719 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=a9ddc17 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-p3-svs-test_0004.md
FOUND sheet_row=1720 H=STALE_TAKEOVER:10206-DT-016:5948:32ed961b repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=
FOUND sheet_row=1721 H=OK; SHEET_DOWN repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=synoagentcli exit 1: {"success":false,"error":{"code":"COMMAND_FAILED","message":"[OfficeSpreadsheet] data request failed: GET https://sheetapi.synology.inc/spreadsheets/16hxfbz5j4kWqgimnzrCbcQAGCzTOn
  J=base=a9ddc17 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-p3-svs-test_0005.md
FOUND sheet_row=1722 H=OK; SHEET_DOWN repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=synoagentcli exit 1: {"success":false,"error":{"code":"COMMAND_FAILED","message":"[OfficeSpreadsheet] data request failed: GET https://sheetapi.synology.inc/spreadsheets/16hxfbz5j4kWqgimnzrCbcQAGCzTOn
  J=base=a9ddc17 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-p3-svs-test_0006.md
FOUND sheet_row=1723 H=OK; SHEET_DOWN repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=synoagentcli exit 1: {"success":false,"error":{"code":"COMMAND_FAILED","message":"[OfficeSpreadsheet] data request failed: GET https://sheetapi.synology.inc/spreadsheets/16hxfbz5j4kWqgimnzrCbcQAGCzTOn
  J=base=a9ddc17 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-p3-svs-test_0007.md
FOUND sheet_row=1724 H=LOCK_TIMEOUT:10206-DT-016:13132:30424fc4 repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10206-DT-016:13132:30424fc4; AgeSec=342}
  J=base=a9ddc17
FOUND sheet_row=1725 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=sync-upload-ahead -TempWorktree refused: the NAS main working tree has uncommitted changes that overlap this upload/delete scope (overlap):
  J=base=a9ddc17
FOUND sheet_row=1726 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=a9ddc17 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-p3-svs-test_0010.md
FOUND sheet_row=1727 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=a9ddc17 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-p3-test_0011.md to t
FOUND sheet_row=1728 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=a9ddc17 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-p3-test_0012.md to t
FOUND sheet_row=1729 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=a9ddc17 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-p3-test_0017.md to t
FOUND sheet_row=1730 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=a9ddc17 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-p3-test_0021.md to t
FOUND sheet_row=1731 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=a9ddc17 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-p3-test_0022.md to t
FOUND sheet_row=1732 H=OK repo=/home/jenkins/agent-workspace action=snapshot-backup version=2.36.0
  I=
  J=branch=backup/pre-sync-20261130-054523 after=aligned the NAS tree to HEAD a9ddc17352232d2352c261855604aa413b347c22 (reset --h
FOUND sheet_row=1733 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=a9ddc17 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-p3-test_0023.md to t
FOUND sheet_row=1734 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=sync-upload-ahead -TempWorktree refused: the NAS main working tree has uncommitted changes that overlap this upload/delete scope (overlap):
  J=base=a9ddc17
FOUND sheet_row=1735 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=a9ddc17 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-p3-test_0026.md to t
FOUND sheet_row=1736 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=a9ddc17 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-p3-test_0035.md to t
FOUND sheet_row=1737 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=a9ddc17 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-p3-test_0037.md to t
FOUND sheet_row=1738 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=a9ddc17 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-p3-test_0040.md to t
FOUND sheet_row=1739 H=OK repo=/home/jenkins/agent-workspace action=snapshot-backup version=2.36.0
  I=
  J=branch=backup/pre-sync-20261130-054709 after=aligned the NAS tree to HEAD a9ddc17352232d2352c261855604aa413b347c22 (reset --h
FOUND sheet_row=1740 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=a9ddc17 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-p3-test_0041.md to t
FOUND sheet_row=1741 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=sync-upload-ahead -TempWorktree refused: the NAS main working tree has uncommitted changes that overlap this upload/delete scope (overlap):
  J=base=a9ddc17
FOUND sheet_row=1742 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=a9ddc17 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-p3-test_0044.md to t
FOUND sheet_row=1743 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=a9ddc17 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-p3-test_0049.md to t
FOUND sheet_row=1744 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=a9ddc17 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-p3-test_0059.md to t
FOUND sheet_row=1745 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=a9ddc17 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-p3-test_0060.md to t
FOUND sheet_row=1746 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=a9ddc17 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-p3-test_0061.md to t
FOUND sheet_row=1747 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=a9ddc17 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-p3-test_0062.md to t
FOUND sheet_row=1748 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=a9ddc17 after=uploaded synocam/synocam-web-ui-autotest/runtime/items/todo-p3-test_0063.md to t
FOUND sheet_row=1749 H=FAIL:SSH_UNREACHABLE repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=SSH connection error (exit -1073741502): the probe could not be completed, so its answer is unknown (not 'absent'). Probe: if mkdir '/tmp/.sgb-lock-_home_jenkins_agent_workspace' 2>/dev/null; then
  J=base=a9ddc17
FOUND sheet_row=1750 H=OK repo=/home/jenkins/agent-workspace action=snapshot-backup version=2.36.0
  I=
  J=branch=backup/pre-sync-20261130-054944 after=aligned the NAS tree to HEAD a9ddc17352232d2352c261855604aa413b347c22 (reset --h
FOUND sheet_row=1751 H=FAIL:ACTION_FAILED repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=Program 'ssh.exe' failed to run: The filename or extension is too longAt C:\Users\Synology\.claude\skills\synology-git-backend\synology-git-backend.ps1:722 char:16
  J=base=a9ddc17 after=uploaded synocam/synocam-web-ui-autotest/slides/synocam-web-ui-autotest-result/R
FOUND sheet_row=1752 H=OK repo=/home/jenkins/agent-workspace action=snapshot-backup version=2.36.0
  I=
  J=
FOUND sheet_row=1753 H=OK 9aeedcd repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=a9ddc17 commit=9aeedcd after=pushed to origin (master)
FOUND sheet_row=1754 H=OK 9aeedcd repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=9aeedcd after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1755 H=OK repo=/home/jenkins/agent-workspace action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261127-075014,backup/pre-sync-20261127-080020,backup/pre-sync-20261128-111900-clone,backup-aw-sys-premerge after=pushed branch backup-aw-sys-premerge to origin (1e846fdfdc8c3d14e2e2cf33a149da59
FOUND sheet_row=1756 H=OK 59dbedd repo=/home/jenkins/agent-framework action=sync-local-clone version=2.36.0
  I=
  J=branch=master commit=59dbedd after=reset the local clone from 215604dbca75fd4e241de179fbe643f78274e52b to 59dbeddb8
FOUND sheet_row=1757 H=OK repo=/home/jenkins/agent-space-rumi action=write version=2.36.0
  I=
  J=base=362c684 after=uploaded project/close-check-rumi/memory/machines/10206-DT-016/_snapshot.txt to
FOUND sheet_row=1758 H=OK 4f9304e repo=/home/jenkins/agent-space-rumi action=publish version=2.36.0
  I=
  J=branch=master commit=4f9304e after=pushed to origin (master)
FOUND sheet_row=1759 H=FAIL:DIVERGED_REBASE_CONFLICT repo=/home/jenkins/agent-space-rumi action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-space-rumi (master) precheck failed
  J=git-sync-upload-ahead: agent-space-rumi (master) has diverged and rebasing the local commits onto origin/master conflicted; the rebase was aborted and the local branch is unchanged. Nothing was uploaded. Merge origin/master into the local branch yourself (git merge origin/master), resolve it, then retry.
FOUND sheet_row=1760 H=OK 0c5b202 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=4f9304e commit=0c5b202 after=pushed to origin (master)
FOUND sheet_row=1761 H=FAIL:DIVERGED_REBASE_CONFLICT repo=/home/jenkins/agent-space-rumi action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-space-rumi (master) precheck failed
  J=git-sync-upload-ahead: agent-space-rumi (master) has diverged and rebasing the local commits onto origin/master conflicted; the rebase was aborted and the local branch is unchanged. Nothing was uploaded. Merge origin/master into the local branch yourself (git merge origin/master), resolve it, then retry.
FOUND sheet_row=1762 H=OK repo=/home/jenkins/agent-space-rumi action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-item51-option3-reset-20261004-121135,backup/pre-sync-20261029-142546,backup/pre-sync-20261118-clone-space after=pushed branch backup/pre-sync-20261118-clone-space to origin (591b07c318a9b85986
FOUND sheet_row=1763 H=FAIL:ARGUMENT_INVALID repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=Refusing sync-upload-ahead: entry missing 'local' key:
  J=base=0c5b202
FOUND sheet_row=1764 H=OK repo=/home/jenkins/agent-space-rumi action=push-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261130-clone-space-live after=pushed branch backup/pre-sync-20261130-clone-space-live to origin (0c5b20212b2a8
FOUND sheet_row=1765 H=OK repo=/home/jenkins/agent-space-rumi action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261130-clone-space-live@0c5b20212b2a8036890bdac86dbca6035ce30ae1 after=deleted branch backup/pre-sync-20261130-clone-space-live (tip 0c5b20212b2a803689
FOUND sheet_row=1766 H=OK repo=/home/jenkins/agent-space-rumi action=bundle-branch version=2.36.0
  I=
  J=branch=backup/pre-item51-option3-reset-20261004-121135@310bc50e82f711b04a49f033c74a35b26d585c5d,backup/pre-sync-20261029-142546@ef1621ddc73085f3de8d7e6beca8dac62d20e9b2,backup/pre-sync-20261118-clone-space@591b07c318a9b85986cd0e843c6ab497c8013db7 after=bundle /home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261118-clon
FOUND sheet_row=1767 H=OK repo=/home/jenkins/agent-space-rumi action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-item51-option3-reset-20261004-121135@310bc50e82f711b04a49f033c74a35b26d585c5d,backup/pre-sync-20261029-142546@ef1621ddc73085f3de8d7e6beca8dac62d20e9b2,backup/pre-sync-20261118-clone-space@591b07c318a9b85986cd0e843c6ab497c8013db7 after=deleted branch backup/pre-sync-20261118-clone-space (tip 591b07c318a9b85986cd0e8
FOUND sheet_row=1768 H=OK 6b7ed8d repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=0c5b202 commit=6b7ed8d after=pushed to origin (master)
FOUND sheet_row=1769 H=FAIL:BASELINE_REFUSED repo=/home/jenkins/agent-space-rumi action=push-files version=2.36.0
  I=Refusing to overwrite project/close-check-rumi/STATE.md : no baseline recorded for C:/Users/Synology/.claude/agent-space-rumi/project/close-check-rumi/STATE.md.
  J=
FOUND sheet_row=1770 H=OK aab9dfb repo=/home/jenkins/agent-space-rumi action=push-files version=2.36.0
  I=
  J=branch=master base=6b7ed8d commit=aab9dfb after=pushed to origin (master)
FOUND sheet_row=1771 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=after=uploaded 00-SNQ-wiki/inbox/session-20261130-180000-close-check-rumi-lessons.md t
FOUND sheet_row=1772 H=OK 613613d repo=/home/jenkins/agent-workspace action=publish version=2.36.0
  I=
  J=branch=master commit=613613d after=pushed to origin (master)
FOUND sheet_row=1773 H=OK f3a481b repo=/home/jenkins/agent-workspace action=push-files version=2.36.0
  I=
  J=branch=master base=613613d commit=f3a481b after=pushed to origin (master)
FOUND sheet_row=1774 H=FAIL:ARGUMENT_INVALID repo=/home/jenkins/agent-workspace action=bundle-branch version=2.36.0
  I=invalid -BranchName entry 'backup/pre-sync-20261130-053252' (expected name@sha)
  J=branch=backup/pre-sync-20261130-053252
FOUND sheet_row=1775 H=FAIL:ARGUMENT_INVALID repo=/home/jenkins/agent-workspace action=bundle-branch version=2.36.0
  I=invalid -BranchName entry 'backup/pre-sync-20261130-054523' (expected name@sha)
  J=branch=backup/pre-sync-20261130-054523
FOUND sheet_row=1776 H=FAIL:ARGUMENT_INVALID repo=/home/jenkins/agent-workspace action=bundle-branch version=2.36.0
  I=invalid -BranchName entry 'backup/pre-sync-20261130-054709' (expected name@sha)
  J=branch=backup/pre-sync-20261130-054709
FOUND sheet_row=1777 H=FAIL:ARGUMENT_INVALID repo=/home/jenkins/agent-workspace action=bundle-branch version=2.36.0
  I=invalid -BranchName entry 'backup/pre-sync-20261130-054944' (expected name@sha)
  J=branch=backup/pre-sync-20261130-054944
FOUND sheet_row=1778 H=FAIL:BUNDLE_NOT_CREATED repo=/home/jenkins/agent-workspace action=bundle-branch version=2.36.0
  I=not bundled: backup/pre-sync-20261130-053252 TIP_MISMATCH
  J=branch=backup/pre-sync-20261130-053252@f3a481bd140ef688b9341237ee3733535c759eeb
FOUND sheet_row=1779 H=FAIL:BUNDLE_NOT_CREATED repo=/home/jenkins/agent-workspace action=bundle-branch version=2.36.0
  I=not bundled: backup/pre-sync-20261130-054523 TIP_MISMATCH
  J=branch=backup/pre-sync-20261130-054523@f3a481bd140ef688b9341237ee3733535c759eeb
FOUND sheet_row=1780 H=FAIL:BUNDLE_NOT_CREATED repo=/home/jenkins/agent-workspace action=bundle-branch version=2.36.0
  I=not bundled: backup/pre-sync-20261130-054709 TIP_MISMATCH
  J=branch=backup/pre-sync-20261130-054709@f3a481bd140ef688b9341237ee3733535c759eeb
FOUND sheet_row=1781 H=FAIL:BUNDLE_NOT_CREATED repo=/home/jenkins/agent-workspace action=bundle-branch version=2.36.0
  I=not bundled: backup/pre-sync-20261130-054944 TIP_MISMATCH
  J=branch=backup/pre-sync-20261130-054944@f3a481bd140ef688b9341237ee3733535c759eeb
FOUND sheet_row=1782 H=OK repo=/home/jenkins/agent-workspace action=bundle-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261130-053252@686550b579092c88c62c22b3431e5faa86c96821 after=bundle /home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261130-05325
FOUND sheet_row=1783 H=OK repo=/home/jenkins/agent-workspace action=bundle-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261130-054523@952f602ab3f94c004630c10db63e307a4eabc7d7 after=bundle /home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261130-05452
FOUND sheet_row=1784 H=OK repo=/home/jenkins/agent-workspace action=bundle-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261130-054709@cc3b938fb36228faa6cd281dc63185c21b7553b2 after=bundle /home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261130-05470
FOUND sheet_row=1785 H=OK repo=/home/jenkins/agent-workspace action=bundle-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261130-054944@e7f422d89ccd36b6e5c85dec908cc83411b19aa1 after=bundle /home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261130-05494
FOUND sheet_row=1786 H=OK repo=/home/jenkins/agent-workspace action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261130-053252@686550b579092c88c62c22b3431e5faa86c96821 after=deleted branch backup/pre-sync-20261130-053252 (tip 686550b579092c88c62c22b3431e
FOUND sheet_row=1787 H=OK repo=/home/jenkins/agent-workspace action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261130-054523@952f602ab3f94c004630c10db63e307a4eabc7d7 after=deleted branch backup/pre-sync-20261130-054523 (tip 952f602ab3f94c004630c10db63e
FOUND sheet_row=1788 H=OK repo=/home/jenkins/agent-workspace action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261130-054709@cc3b938fb36228faa6cd281dc63185c21b7553b2 after=deleted branch backup/pre-sync-20261130-054709 (tip cc3b938fb36228faa6cd281dc631
FOUND sheet_row=1789 H=OK repo=/home/jenkins/agent-workspace action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261130-054944@e7f422d89ccd36b6e5c85dec908cc83411b19aa1 after=deleted branch backup/pre-sync-20261130-054944 (tip e7f422d89ccd36b6e5c85dec908c
FOUND sheet_row=1790 H=OK 085f27a repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=59dbedd commit=085f27a after=pushed to origin (master)
FOUND sheet_row=1791 H=OK f0d0d5a repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=085f27a commit=f0d0d5a after=pushed to origin (master)
FOUND sheet_row=1792 H=OK a3347ad repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=f3a481b commit=a3347ad after=pushed to origin (master)
FOUND sheet_row=1793 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=after=uploaded release/README.md to the NAS working tree (not committed)
FOUND sheet_row=1794 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=after=uploaded 00-archived/release/README.md to the NAS working tree (not committed)
FOUND sheet_row=1795 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=after=uploaded release/DSM_7-5/README.md to the NAS working tree (not committed)
FOUND sheet_row=1796 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=after=uploaded release/DSM_7-5/STATE.md to the NAS working tree (not committed)
FOUND sheet_row=1797 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=after=uploaded release/DSM_7-5/USER-PROMPT.md to the NAS working tree (not committed)
FOUND sheet_row=1798 H=OK f7c75d4 repo=/home/jenkins/agent-workspace action=publish version=2.36.0
  I=
  J=branch=master commit=f7c75d4 after=pushed to origin (master)
FOUND sheet_row=1799 H=OK a2fb7ac repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=a3347ad commit=a2fb7ac after=pushed to origin (master)
FOUND sheet_row=1800 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=after=uploaded release/SVS_9-4-0/README.md to the NAS working tree (not committed)
FOUND sheet_row=1801 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=after=uploaded release/SVS_9-4-0/STATE.md to the NAS working tree (not committed)
FOUND sheet_row=1802 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=after=uploaded release/SVS_9-4-0/USER-PROMPT.md to the NAS working tree (not committed
FOUND sheet_row=1803 H=OK a7e79fc repo=/home/jenkins/agent-workspace action=publish version=2.36.0
  I=
  J=branch=master commit=a7e79fc after=pushed to origin (master)
FOUND sheet_row=1804 H=OK 82e7a76 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=a2fb7ac commit=82e7a76 after=pushed to origin (master)
FOUND sheet_row=1805 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:82e7a7670 c repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=upload-guard: refusing to overwrite 'release/DSM_7-5/STATE.md'. the file exists upstream and no -BaseCommit was given. Declare the commit you edited from (the sha printed by 'read -Ref', or 'git merge
  J=
FOUND sheet_row=1806 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:82e7a7670 c repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=upload-guard: refusing to overwrite 'release/SVS_9-4-0/STATE.md'. the file exists upstream and no -BaseCommit was given. Declare the commit you edited from (the sha printed by 'read -Ref', or 'git mer
  J=
FOUND sheet_row=1807 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=after=uploaded release/DSM_7-5/items/todo-checklist-automation-review-1211.md to the N
FOUND sheet_row=1808 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=after=uploaded release/DSM_7-5/items/todo-milestone-tasks.md to the NAS working tree (
FOUND sheet_row=1809 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=after=uploaded release/DSM_7-5/items/todo-multiple-homes-briefing-1202.md to the NAS w
FOUND sheet_row=1810 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=after=uploaded release/DSM_7-5/items/todo-multiple-homes-test-guideline.md to the NAS
FOUND sheet_row=1811 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=after=uploaded release/DSM_7-5/items/todo-release-template-and-archive-flow.md to the
FOUND sheet_row=1812 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=after=uploaded release/SVS_9-4-0/items/todo-cms-host-x86-only.md to the NAS working tr
FOUND sheet_row=1813 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=after=uploaded release/SVS_9-4-0/items/todo-functional-spec-meeting.md to the NAS work
FOUND sheet_row=1814 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=after=uploaded release/SVS_9-4-0/items/todo-milestone-schedule.md to the NAS working t
FOUND sheet_row=1815 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=after=uploaded release/SVS_9-4-0/items/todo-owner.md to the NAS working tree (not comm
FOUND sheet_row=1816 H=OK 263cddb repo=/home/jenkins/agent-workspace action=publish version=2.36.0
  I=
  J=branch=master commit=263cddb after=pushed to origin (master)
FOUND sheet_row=1817 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:263cddbc3 c repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=upload-guard: refusing to overwrite 'release/DSM_7-5/STATE.md'. the file exists upstream and no -BaseCommit was given. Declare the commit you edited from (the sha printed by 'read -Ref', or 'git merge
  J=
FOUND sheet_row=1818 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:263cddbc3 c repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=upload-guard: refusing to overwrite 'release/SVS_9-4-0/STATE.md'. the file exists upstream and no -BaseCommit was given. Declare the commit you edited from (the sha printed by 'read -Ref', or 'git mer
  J=
FOUND sheet_row=1819 H=OK 263cddb repo=/home/jenkins/agent-workspace action=publish version=2.36.0
  I=
  J=commit=263cddb
FOUND sheet_row=1820 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:263cddbc3 c repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=upload-guard: refusing to overwrite 'release/DSM_7-5/STATE.md'. the file exists upstream and no -BaseCommit was given. Declare the commit you edited from (the sha printed by 'read -Ref', or 'git merge
  J=
FOUND sheet_row=1821 H=FAIL:UPLOAD_BASE_STALE; PUSHED_UNDER:263cddbc3 c repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=upload-guard: refusing to overwrite 'release/DSM_7-5/STATE.md'. the file exists upstream and no -BaseCommit was given. Declare the commit you edited from (the sha printed by 'read -Ref', or 'git merge
  J=
FOUND sheet_row=1822 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=a7e79fc after=uploaded release/DSM_7-5/STATE.md to the NAS working tree (not committed)
FOUND sheet_row=1823 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=a7e79fc after=uploaded release/SVS_9-4-0/STATE.md to the NAS working tree (not committed)
FOUND sheet_row=1824 H=OK b1c6dbc repo=/home/jenkins/agent-workspace action=publish version=2.36.0
  I=
  J=branch=master commit=b1c6dbc after=pushed to origin (master)
FOUND sheet_row=1825 H=STALE_TAKEOVER:10401-DT-010:14784:1a98d30e repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=
FOUND sheet_row=1826 H=FAIL:PRECONDITION_REFUSED; SHEET_DOWN repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=-LocalFile not found: C:\Users\User\.claude\agent-workspace${f//\//\}
  J=base=b1c6dbc
FOUND sheet_row=1827 H=FAIL:PRECONDITION_REFUSED; SHEET_DOWN repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=-LocalFile not found: C:\Users\User\.claude\agent-workspace${f//\//\}
  J=base=b1c6dbc
FOUND sheet_row=1828 H=FAIL:PRECONDITION_REFUSED; SHEET_DOWN repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=-LocalFile not found: C:\Users\User\.claude\agent-workspace${f//\//\}
  J=base=b1c6dbc
FOUND sheet_row=1829 H=FAIL:PRECONDITION_REFUSED; SHEET_DOWN repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=-LocalFile not found: C:\Users\User\.claude\agent-workspace${f//\//\}
  J=base=b1c6dbc
FOUND sheet_row=1830 H=FAIL:PRECONDITION_REFUSED; SHEET_DOWN repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=-LocalFile not found: C:\Users\User\.claude\agent-workspace${f//\//\}
  J=base=b1c6dbc
FOUND sheet_row=1831 H=FAIL:PRECONDITION_REFUSED; SHEET_DOWN repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=-LocalFile not found: C:\Users\User\.claude\agent-workspace${f//\//\}
  J=base=b1c6dbc
FOUND sheet_row=1832 H=FAIL:PRECONDITION_REFUSED; SHEET_DOWN repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=-LocalFile not found: C:\Users\User\.claude\agent-workspace${f//\//\}
  J=
FOUND sheet_row=1833 H=LOCK_TIMEOUT:10401-DT-010:13192:8c15193c repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10401-DT-010:13192:8c15193c; AgeSec=142}
  J=base=b1c6dbc
FOUND sheet_row=1834 H=LOCK_TIMEOUT:10401-DT-010:13192:8c15193c repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10401-DT-010:13192:8c15193c; AgeSec=251}
  J=base=b1c6dbc
FOUND sheet_row=1835 H=LOCK_TIMEOUT:10401-DT-010:13192:8c15193c repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10401-DT-010:13192:8c15193c; AgeSec=353}
  J=base=b1c6dbc
FOUND sheet_row=1836 H=LOCK_TIMEOUT:10401-DT-010:13192:8c15193c repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10401-DT-010:13192:8c15193c; AgeSec=452}
  J=base=b1c6dbc
FOUND sheet_row=1837 H=LOCK_TIMEOUT:10401-DT-010:13192:8c15193c repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10401-DT-010:13192:8c15193c; AgeSec=554}
  J=base=b1c6dbc
FOUND sheet_row=1838 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=b1c6dbc after=uploaded asset-maintain/agent-workspace-maintain/USER-PROMPT.md to the NAS worki
FOUND sheet_row=1839 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=after=uploaded asset-maintain/agent-workspace-maintain/items/todo-release-template-and
FOUND sheet_row=1840 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=b1c6dbc after=uploaded release/DSM_7-5/README.md to the NAS working tree (not committed)
FOUND sheet_row=1841 H=FAIL:NOISE_REFUSED repo=/home/jenkins/agent-workspace/test-environment-maintain/jenkins-maintain action=write-commit version=2.36.0
  I=publish refused: working tree has changes outside -Paths scope.
  J=
FOUND sheet_row=1842 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=b1c6dbc after=uploaded release/DSM_7-5/STATE.md to the NAS working tree (not committed)
FOUND sheet_row=1843 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=b1c6dbc after=uploaded release/DSM_7-5/USER-PROMPT.md to the NAS working tree (not committed)
FOUND sheet_row=1844 H=OK d310f80 repo=/home/jenkins/agent-workspace/test-environment-maintain/jenkins-maintain action=write-commit version=2.36.0
  I=
  J=branch=master commit=d310f80 after=uploaded runtime/items/todo-release-test-mail-node-stuck.md to the NAS working t
FOUND sheet_row=1845 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=b1c6dbc after=uploaded release/DSM_7-5/items/todo-milestone-tasks.md to the NAS working tree (
FOUND sheet_row=1846 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=b1c6dbc after=uploaded asset-maintain/agent-workspace-maintain/STATE.md to the NAS working tre
FOUND sheet_row=1847 H=FAIL:NOISE_REFUSED; SHEET_DOWN repo=/home/jenkins/agent-workspace action=remove-commit version=2.36.0
  I=publish refused: working tree has changes outside -Paths scope.
  J=after=removed release/DSM_7-5/items/todo-release-template-and-archive-flow.md from the
FOUND sheet_row=1848 H=OK 3f3b27a repo=/home/jenkins/agent-workspace action=publish version=2.36.0
  I=
  J=branch=master commit=3f3b27a after=pushed to origin (master)
FOUND sheet_row=1849 H=FAIL:NOISE_REFUSED repo=/home/jenkins/agent-workspace action=publish version=2.36.0
  I=publish refused: working tree has changes outside -Paths scope.
  J=
FOUND sheet_row=1850 H=OK 8ef5d15 repo=/home/jenkins/agent-workspace action=publish version=2.36.0
  I=
  J=branch=master commit=8ef5d15 after=pushed to origin (master)
FOUND sheet_row=1851 H=OK d5e9104 repo=/home/jenkins/agent-workspace/test-environment-maintain/jenkins-maintain action=write-commit version=2.36.0
  I=
  J=branch=master base=d310f80 commit=d5e9104 after=uploaded runtime/items/todo-release-test-mail-node-stuck.md to the NAS working t
FOUND sheet_row=1852 H=OK ee95be5 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=d5e9104 commit=ee95be5 after=pushed to origin (master)
FOUND sheet_row=1853 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=after=uploaded release/VPN_plus_1-4-13/README.md to the NAS working tree (not committe
FOUND sheet_row=1854 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=after=uploaded release/VPN_plus_1-4-13/STATE.md to the NAS working tree (not committed
FOUND sheet_row=1855 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=after=uploaded release/VPN_plus_1-4-13/USER-PROMPT.md to the NAS working tree (not com
FOUND sheet_row=1856 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=after=uploaded release/VPN_plus_1-4-13/items/todo-close-remaining-bugs.md to the NAS w
FOUND sheet_row=1857 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=after=uploaded release/VPN_plus_1-4-13/items/todo-release-note-check.md to the NAS wor
FOUND sheet_row=1858 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=after=uploaded release/VPN_plus_1-4-13/items/todo-milestone-release-version.md to the
FOUND sheet_row=1859 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=after=uploaded release/VPN_plus_1-4-13/items/todo-upgrade-test-targets.md to the NAS w
FOUND sheet_row=1860 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=after=uploaded release/VPN_plus_1-4-13/items/todo-risk-table.md to the NAS working tre
FOUND sheet_row=1861 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=3f3b27a after=uploaded asset-maintain/agent-workspace-maintain/items/todo-release-template-and
FOUND sheet_row=1862 H=OTHER:PARTIAL PUSH_FAILED_COMMIT_KEPT repo=/home/jenkins/agent-workspace action=publish version=2.36.0
  I=
  J=branch=master commit=2ec73b1 after=commit created in NAS working tree
FOUND sheet_row=1863 H=OTHER:PARTIAL PUSH_FAILED_COMMIT_KEPT repo=/home/jenkins/agent-workspace action=publish version=2.36.0
  I=
  J=branch=master commit=2ec73b1
FOUND sheet_row=1864 H=OTHER:PARTIAL PUSH_FAILED_COMMIT_KEPT repo=/home/jenkins/agent-workspace/test-environment-maintain/jenkins-maintain action=write-commit version=2.36.0
  I=
  J=branch=master base=d5e9104 commit=315a492 after=uploaded runtime/items/todo-release-test-mail-node-stuck.md to the NAS working t
FOUND sheet_row=1865 H=OK 5fccea6 repo=/home/jenkins/agent-workspace action=publish version=2.36.0
  I=
  J=branch=master commit=5fccea6 after=pushed to origin (master)
FOUND sheet_row=1866 H=FAIL:ARGUMENT_INVALID repo=/home/jenkins/agent-workspace action=rebase-continue version=2.36.0
  I=-BranchName required for rebase-continue. Example: -BranchName master
  J=
FOUND sheet_row=1867 H=OK 5fccea6 repo=/home/jenkins/agent-workspace action=rebase-continue version=2.36.0
  I=
  J=branch=master commit=5fccea6
FOUND sheet_row=1868 H=OK 5fccea6 repo=/home/jenkins/agent-workspace/test-environment-maintain/jenkins-maintain action=write-commit version=2.36.0
  I=
  J=base=d5e9104 commit=5fccea6 after=uploaded runtime/items/todo-release-test-mail-node-stuck.md to the NAS working t
FOUND sheet_row=1869 H=OK repo=/home/jenkins/agent-knowledge action=write version=2.36.0
  I=
  J=after=uploaded synology-office/qchecker-qc-dashboard-mcp/README.md to the NAS working
FOUND sheet_row=1870 H=OK repo=/home/jenkins/agent-knowledge action=write version=2.36.0
  I=
  J=after=uploaded synology-office/qchecker-qc-dashboard-mcp/USER-PROMPT.md to the NAS wor
FOUND sheet_row=1871 H=OK repo=/home/jenkins/agent-knowledge action=write version=2.36.0
  I=
  J=after=uploaded synology-office/qchecker-qc-dashboard-mcp/SKILL.md to the NAS working t
FOUND sheet_row=1872 H=OK repo=/home/jenkins/agent-knowledge action=write version=2.36.0
  I=
  J=base=a94088a after=uploaded synology-office/README.md to the NAS working tree (not committed)
FOUND sheet_row=1873 H=OK 30d64a4 repo=/home/jenkins/agent-knowledge action=publish version=2.36.0
  I=
  J=branch=master commit=30d64a4 after=pushed to origin (master)
FOUND sheet_row=1874 H=OK e902eb8 repo=/home/jenkins/agent-workspace/test-environment-maintain/jenkins-maintain action=write-commit version=2.36.0
  I=
  J=branch=master base=35b228c commit=e902eb8 after=uploaded runtime/items/todo-release-test-mail-node-stuck.md to the NAS working t
FOUND sheet_row=1875 H=OK bc08ce2 repo=/home/jenkins/agent-workspace/test-environment-maintain/jenkins-maintain action=write-commit version=2.36.0
  I=
  J=branch=master base=e902eb8 commit=bc08ce2 after=uploaded runtime/items/todo-release-test-mail-node-stuck.md to the NAS working t
FOUND sheet_row=1876 H=OK 3a1646c repo=/home/jenkins/agent-workspace action=publish version=2.36.0
  I=
  J=branch=master commit=3a1646c after=pushed to origin (master)
FOUND sheet_row=1877 H=OK 253b51e repo=/home/jenkins/agent-workspace/test-environment-maintain/jenkins-maintain action=write-commit version=2.36.0
  I=
  J=branch=master base=3a1646c commit=253b51e after=uploaded runtime/RESUME.md to the NAS working tree and committed it
FOUND sheet_row=1878 H=OK 0d59ce7 repo=/home/jenkins/agent-workspace/test-environment-maintain/jenkins-maintain action=write-commit version=2.36.0
  I=
  J=branch=master base=253b51e commit=0d59ce7 after=uploaded INDEX.md to the NAS working tree and committed it
FOUND sheet_row=1879 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=5fccea6 after=uploaded release/VPN_plus_1-4-13/STATE.md to the NAS working tree (not committed
FOUND sheet_row=1880 H=OK 1085be6 repo=/home/jenkins/agent-workspace action=publish version=2.36.0
  I=
  J=branch=master commit=1085be6 after=pushed to origin (master)
FOUND sheet_row=1881 H=OK 9fa3e8c repo=/home/jenkins/agent-space-rumi action=write-commit version=2.36.0
  I=
  J=branch=master base=aab9dfb commit=9fa3e8c after=uploaded project/close-check-rumi/memory/PLAN.md to the NAS working tree and com
FOUND sheet_row=1882 H=OK 61c35e3 repo=/home/jenkins/agent-workspace action=publish version=2.36.0
  I=
  J=branch=master commit=61c35e3 after=pushed to origin (master)
FOUND sheet_row=1883 H=OK 4f456ad repo=/home/jenkins/agent-space-rumi action=write-commit version=2.36.0
  I=
  J=branch=master base=9fa3e8c commit=4f456ad after=uploaded project/close-check-rumi/memory/machines/10202-DT-007/_snapshot.txt to
FOUND sheet_row=1884 H=OK f0d0d5a repo=/home/jenkins/agent-framework action=merge-ff version=2.36.0
  I=
  J=branch=master commit=f0d0d5a after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1885 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=61c35e3 after=uploaded release/SVS_9-4-0/README.md to the NAS working tree (not committed)
FOUND sheet_row=1886 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=61c35e3 after=uploaded release/SVS_9-4-0/STATE.md to the NAS working tree (not committed)
FOUND sheet_row=1887 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=61c35e3 after=uploaded release/SVS_9-4-0/USER-PROMPT.md to the NAS working tree (not committed
FOUND sheet_row=1888 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=61c35e3 after=uploaded release/SVS_9-4-0/items/todo-functional-spec-meeting.md to the NAS work
FOUND sheet_row=1889 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=61c35e3 after=uploaded release/SVS_9-4-0/items/todo-milestone-schedule.md to the NAS working t
FOUND sheet_row=1890 H=OK fbf4fce repo=/home/jenkins/agent-workspace action=publish version=2.36.0
  I=
  J=branch=master commit=fbf4fce after=pushed to origin (master)
FOUND sheet_row=1891 H=OK repo=/home/jenkins/agent-workspace action=snapshot-backup version=2.36.0
  I=
  J=branch=backup/pre-sync-20261130-095126 after=aligned the NAS tree to HEAD fbf4fce41d4e950e8be31f9bbd211828e4dcb95b (reset --h
FOUND sheet_row=1892 H=OK repo=/home/jenkins/agent-framework action=push-branch version=2.36.0
  I=
  J=branch=backup/sync-local-clone-20261129033743,backup/sync-local-clone-20261129035245,backup/sync-local-clone-20261129073307,backup/sync-local-clone-20261130145137 after=pushed branch backup/sync-local-clone-20261130145137 to origin (215604dbca75fd4e
FOUND sheet_row=1893 H=OK 3bab84a repo=/home/jenkins/agent-workspace action=publish version=2.36.0
  I=
  J=branch=master commit=3bab84a after=pushed to origin (master)
FOUND sheet_row=1894 H=OK repo=/home/jenkins/agent-framework action=retire-branch version=2.36.0
  I=
  J=branch=backup/sync-local-clone-20261129033743@63cfc1bb09942cc9de9eb0a1cb94a3c1e3bea690,backup/sync-local-clone-20261129035245@de8253982d0a5dd3a3f32bf314c27f425cb6c006,backup/sync-local-clone-20261129073307@dc2e4e489ac4888de13440d06240534a7fe34409,backup/sync-local-clone-20261130145137@215604dbca75fd4e241de179fbe643f78274e52b after=deleted branch backup/sync-local-clone-20261130145137 (tip 215604dbca75fd4e241de
FOUND sheet_row=1895 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=3bab84a after=uploaded release/VPN_plus_1-4-13/README.md to the NAS working tree (not committe
FOUND sheet_row=1896 H=OK repo=/home/jenkins/agent-workspace action=retire-branch version=2.36.0
  I=
  J=branch=backup/pre-sync-20261130-095126@1a352644c4c432f94a8aaf023d942e9e3c645b2c after=deleted branch backup/pre-sync-20261130-095126 (tip 1a352644c4c432f94a8aaf023d94
FOUND sheet_row=1897 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=3bab84a after=uploaded release/VPN_plus_1-4-13/STATE.md to the NAS working tree (not committed
FOUND sheet_row=1898 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=3bab84a after=uploaded release/VPN_plus_1-4-13/USER-PROMPT.md to the NAS working tree (not com
FOUND sheet_row=1899 H=OK repo=/home/jenkins/agent-workspace action=snapshot-backup version=2.36.0
  I=
  J=branch=backup/pre-sync-20261130-095715 after=aligned the NAS tree to HEAD 3bab84afdb5bcaac8e449972ee527391b54ce394 (reset --h
FOUND sheet_row=1900 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=3bab84a after=uploaded release/VPN_plus_1-4-13/items/todo-risk-table.md to the NAS working tre
FOUND sheet_row=1901 H=OK a4a8c9b repo=/home/jenkins/agent-workspace action=publish version=2.36.0
  I=
  J=branch=master commit=a4a8c9b after=pushed to origin (master)
FOUND sheet_row=1902 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=a4a8c9b after=uploaded release/VPN_plus_1-4-13/README.md to the NAS working tree (not committe
FOUND sheet_row=1903 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=a4a8c9b after=uploaded release/VPN_plus_1-4-13/STATE.md to the NAS working tree (not committed
FOUND sheet_row=1904 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=a4a8c9b after=uploaded release/VPN_plus_1-4-13/USER-PROMPT.md to the NAS working tree (not com
FOUND sheet_row=1905 H=OK f810232 repo=/home/jenkins/agent-workspace action=publish version=2.36.0
  I=
  J=branch=master commit=f810232 after=pushed to origin (master)
FOUND sheet_row=1906 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=f810232 after=uploaded release/DSM_7-5/README.md to the NAS working tree (not committed)
FOUND sheet_row=1907 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=f810232 after=uploaded release/DSM_7-5/STATE.md to the NAS working tree (not committed)
FOUND sheet_row=1908 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=f810232 after=uploaded release/DSM_7-5/USER-PROMPT.md to the NAS working tree (not committed)
FOUND sheet_row=1909 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=f810232 after=uploaded release/DSM_7-5/items/todo-multiple-homes-briefing-1202.md to the NAS w
FOUND sheet_row=1910 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-knowledge action=publish version=2.36.0
  I=-MessageFile not found: C:\tmp\msg1.txt
  J=
FOUND sheet_row=1911 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=f810232 after=uploaded release/DSM_7-5/items/todo-multiple-homes-test-guideline.md to the NAS
FOUND sheet_row=1912 H=OK 8c6aa86 repo=/home/jenkins/agent-workspace action=publish version=2.36.0
  I=
  J=branch=master commit=8c6aa86 after=pushed to origin (master)
FOUND sheet_row=1913 H=OK a98ed7c repo=/home/jenkins/agent-knowledge action=publish version=2.36.0
  I=
  J=branch=master commit=a98ed7c after=pushed to origin (master)
FOUND sheet_row=1914 H=OK 9cca7f2 repo=/home/jenkins/agent-workspace action=publish version=2.36.0
  I=
  J=branch=master commit=9cca7f2 after=pushed to origin (master)
FOUND sheet_row=1915 H=OK a2efb79 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=9cca7f2 commit=a2efb79 after=pushed to origin (master)
FOUND sheet_row=1916 H=OK a2efb79 repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=a2efb79 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1917 H=OK 0eb80ea repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=a2efb79 commit=0eb80ea after=pushed to origin (master)
FOUND sheet_row=1918 H=OK f7a146e repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=f0d0d5a commit=f7a146e after=pushed to origin (master)
FOUND sheet_row=1919 H=OK f7a146e repo=/home/jenkins/agent-framework action=sync-local-clone version=2.36.0
  I=
  J=branch=master commit=f7a146e after=reset the local clone from f0d0d5a060557f5ac13bc64fdfa30ab7e505c4f9 to f7a146ec7
FOUND sheet_row=1920 H=OK 4bb79fb repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=f7a146e commit=4bb79fb after=pushed to origin (master)
FOUND sheet_row=1921 H=FAIL:ACTION_FAILED repo=/home/jenkins/agent-framework action=sync-local-clone version=2.36.0
  I=sync-local-clone: -LocalRepo is needed (path of the local clone)
  J=
FOUND sheet_row=1922 H=FAIL:ARGUMENT_INVALID repo=/home/jenkins/agent-framework action=sync-local-clone version=2.36.0
  I=sync-local-clone: -Commit is needed (the published sha that must be in origin/master)
  J=
FOUND sheet_row=1923 H=FAIL:ARGUMENT_INVALID repo=/home/jenkins/agent-framework action=sync-local-clone version=2.36.0
  I=sync-local-clone: -Commit is needed (the published sha that must be in origin/master)
  J=
FOUND sheet_row=1924 H=OK 4bb79fb repo=/home/jenkins/agent-framework action=sync-local-clone version=2.36.0
  I=
  J=branch=master commit=4bb79fb after=reset the local clone from f7a146ec7d33f8556c25f8ecfd95df89e81c6e89 to 4bb79fbeb
FOUND sheet_row=1925 H=FAIL:NOISE_REFUSED repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=publish refused: working tree has changes outside -Paths scope.
  J=base=0eb80ea after=uploaded asset-maintain/token-saving/items/todo-idle-improve-2-correction-datase
FOUND sheet_row=1926 H=FAIL:NOISE_REFUSED repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=publish refused: working tree has changes outside -Paths scope.
  J=base=0eb80ea after=uploaded asset-maintain/token-saving/items/todo-idle-improve-2-correction-datase
FOUND sheet_row=1927 H=FAIL:NOISE_REFUSED repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=publish refused: working tree has changes outside -Paths scope.
  J=base=0eb80ea after=uploaded asset-maintain/token-saving/items/todo-idle-improve-2-correction-datase
FOUND sheet_row=1928 H=OK 52116a1 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=0eb80ea commit=52116a1 after=pushed to origin (master)
FOUND sheet_row=1929 H=OK 111e269 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=52116a1 commit=111e269 after=pushed to origin (master)
FOUND sheet_row=1930 H=OK 111e269 repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=111e269 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1931 H=OK 2de97c4 repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=4bb79fb commit=2de97c4 after=pushed to origin (master)
FOUND sheet_row=1932 H=OK 2de97c4 repo=/home/jenkins/agent-framework action=sync-local-clone version=2.36.0
  I=
  J=branch=master commit=2de97c4 after=reset the local clone from 4bb79fbeba7d9578c074fb32448183f4b9d27099 to 2de97c4b0
FOUND sheet_row=1933 H=OK 0170f0c repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=2de97c4 commit=0170f0c after=pushed to origin (master)
FOUND sheet_row=1934 H=OK 0170f0c repo=/home/jenkins/agent-framework action=sync-local-clone version=2.36.0
  I=
  J=branch=master commit=0170f0c after=reset the local clone from 2de97c4b0db8c39fd78890e3a0df2df8d9ec8fe6 to 0170f0c90
FOUND sheet_row=1935 H=OK 8de58d6 repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=0170f0c commit=8de58d6 after=pushed to origin (master)
FOUND sheet_row=1936 H=OK 8de58d6 repo=/home/jenkins/agent-framework action=sync-local-clone version=2.36.0
  I=
  J=branch=master commit=8de58d6 after=reset the local clone from 0170f0c9050e5c24591764496bb97439ca6c2933 to 8de58d6e9
FOUND sheet_row=1937 H=OK ad24bec repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=8de58d6 commit=ad24bec after=pushed to origin (master)
FOUND sheet_row=1938 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-framework action=sync-local-clone version=2.36.0
  I=sync-local-clone refused: the local clone has uncommitted changes, nothing was touched:
  J=
FOUND sheet_row=1939 H=OK ad24bec repo=/home/jenkins/agent-framework action=sync-local-clone version=2.36.0
  I=
  J=branch=master commit=ad24bec after=reset the local clone from 8de58d6e9b501fef3ed307045336e0ce734d0520 to ad24becd4
FOUND sheet_row=1940 H=FAIL:DIVERGED_REBASE_CONFLICT repo=/home/jenkins/agent-space-rumi action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-space-rumi (master) precheck failed
  J=git-sync-upload-ahead: agent-space-rumi (master) has diverged and rebasing the local commits onto origin/master conflicted; the rebase was aborted and the local branch is unchanged. Nothing was uploaded. Merge origin/master into the local branch yourself (git merge origin/master), resolve it, then retry.
FOUND sheet_row=1941 H=OK 4f456ad repo=/home/jenkins/agent-space-rumi action=publish version=2.36.0
  I=
  J=commit=4f456ad
FOUND sheet_row=1942 H=FAIL:SSH_FAILED repo=/home/jenkins/agent-space-rumi action=publish version=2.36.0
  I=SSH step failed (exit 1): git add (scoped)
  J=
FOUND sheet_row=1943 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=111e269 after=uploaded asset-maintain/agent-workspace-maintain/STATE.md to the NAS working tre
FOUND sheet_row=1944 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=111e269 after=uploaded asset-maintain/agent-workspace-maintain/USER-PROMPT.md to the NAS worki
FOUND sheet_row=1945 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=111e269 after=uploaded asset-maintain/agent-workspace-maintain/items/todo-release-template-and
FOUND sheet_row=1946 H=OK 0967cb5 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=4f456ad commit=0967cb5 after=pushed to origin (master)
FOUND sheet_row=1947 H=OK 85a6c7e repo=/home/jenkins/agent-workspace action=publish version=2.36.0
  I=
  J=branch=master commit=85a6c7e after=pushed to origin (master)
FOUND sheet_row=1948 H=OK 27c0ba0 repo=/home/jenkins/agent-space-rumi action=publish version=2.36.0
  I=
  J=branch=master commit=27c0ba0 after=pushed to origin (master)
FOUND sheet_row=1949 H=OK 27c0ba0 repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=27c0ba0
FOUND sheet_row=1950 H=OK repo=/home/jenkins/agent-workspace action=write version=2.36.0
  I=
  J=base=85a6c7e after=uploaded asset-maintain/agent-workspace-maintain/STATE.md to the NAS working tre
FOUND sheet_row=1951 H=OK 619a3a6 repo=/home/jenkins/agent-workspace action=publish version=2.36.0
  I=
  J=branch=master commit=619a3a6 after=pushed to origin (master)
FOUND sheet_row=1952 H=STALE_TAKEOVER:10202-DT-007:11948:264f66fd repo=/home/jenkins/agent-space-rumi action=publish version=2.36.0
  I=
  J=
FOUND sheet_row=1953 H=OK f8d1629; SHEET_DOWN repo=/home/jenkins/agent-space-rumi action=publish version=2.36.0
  I=synoagentcli exit 1: {"success":false,"error":{"code":"COMMAND_FAILED","message":"[OfficeSpreadsheet] data request failed: GET https://sheetapi.synology.inc/spreadsheets/16hxfbz5j4kWqgimnzrCbcQAGCzTOn
  J=branch=master commit=f8d1629 after=pushed to origin (master)
FOUND sheet_row=1954 H=FAIL:BASELINE_REFUSED; SHEET_DOWN; CUT_IN:10202-DT-007:8760:1796061833:s38i6frg repo=/home/jenkins/agent-space-rumi action=push-files version=2.36.0
  I=Refusing to overwrite project/close-check-rumi/STATE.md : remote changed since you last read it.
  J=
FOUND sheet_row=1955 H=LOCK_TIMEOUT:10202-DT-007:8760:ec644545 repo=/home/jenkins/agent-space-rumi action=push-files version=2.36.0
  I=@{Type=LOCK_TIMEOUT; Owner=10202-DT-007:8760:ec644545; AgeSec=159}
  J=
FOUND sheet_row=1956 H=FAIL:BASELINE_REFUSED repo=/home/jenkins/agent-space-rumi action=push-files version=2.36.0
  I=Refusing to overwrite project/close-check-rumi/items/close-check-rumi-item-20261201-101500-b7c4-vpn-plus-peer-wip-backup-branch.md : no baseline recorded for C:/Users/Synology/.claude/agent-space-rumi
  J=
FOUND sheet_row=1957 H=OK repo=/home/jenkins/agent-framework action=push-branch version=2.36.0
  I=
  J=branch=backup/sync-local-clone-20261130232826,backup/sync-local-clone-20261130235854,backup/sync-local-clone-20261201004828,backup/sync-local-clone-20261201012737,backup/sync-local-clone-20261201013001,backup/sync-local-clone-20261201014653 after=pushed branch backup/sync-local-clone-20261201014653 to origin (8de58d6e9b501fef
FOUND sheet_row=1958 H=OK repo=/home/jenkins/agent-framework action=retire-branch version=2.36.0
  I=
  J=branch=backup/sync-local-clone-20261130232826@f0d0d5a060557f5ac13bc64fdfa30ab7e505c4f9,backup/sync-local-clone-20261130235854@f7a146ec7d33f8556c25f8ecfd95df89e81c6e89,backup/sync-local-clone-20261201004828@4bb79fbeba7d9578c074fb32448183f4b9d27099,backup/sync-local-clone-20261201012737@2de97c4b0db8c39fd78890e3a0df2df8d9ec8fe6,backup/sync-local-clone-20261201013001@0170f0c9050e5c24591764496bb97439ca6c2933,backup/sync-local-clone-20261201014653@8de58d6e9b501fef3ed307045336e0ce734d0520 after=deleted branch backup/sync-local-clone-20261201014653 (tip 8de58d6e9b501fef3ed30
FOUND sheet_row=1959 H=FAIL:BASELINE_REFUSED repo=/home/jenkins/agent-space-rumi action=push-files version=2.36.0
  I=Refusing to overwrite project/close-check-rumi/items/close-check-rumi-item-20261201-101500-b7c4-vpn-plus-peer-wip-backup-branch.md : no baseline recorded for C:/Users/Synology/.claude/agent-space-rumi
  J=
FOUND sheet_row=1960 H=FAIL:BASELINE_REFUSED repo=/home/jenkins/agent-space-rumi action=push-files version=2.36.0
  I=Refusing to overwrite project/close-check-rumi/items/close-check-rumi-item-20261201-101500-b7c4-vpn-plus-peer-wip-backup-branch.md : no baseline recorded for C:/Users/Synology/.claude/agent-space-rumi
  J=
FOUND sheet_row=1961 H=OK repo=/home/jenkins/agent-workspace action=bundle-branch version=2.36.0
  I=
  J=branch=backup-aw-sys-premerge@1e846fdfdc8c3d14e2e2cf33a149da594ce68bd9,backup/pre-sync-20261127-075014@c9fe6a20774ca02d9d000f37ecd6e3d7793ec8fe,backup/pre-sync-20261127-080020@3c5d200dbc1ca1b9f929012c96b967c2700a1248,backup/pre-sync-20261128-111900-clone@4d3b21e21a4631e51c967144129178be224d1d32,backup/pre-sync-20261128-113748@0f46406cb1fe9a76fd37cc9db460c55d3ad8b6e0,backup/pre-sync-20261128-163418@a8e5ded6e3af10c24977709614be99c2d05e61e2,backup/pre-sync-20261128-163606@8e3c8050b13759e13e76a845c4fcc7856e20c92b,backup/pre-sync-20261130-095715@6d373aee381fb7e36e0fc5b588c59364301d7013 after=bundle /home/jenkins/git-bundles/agent-workspace/backup__pre-sync-20261130-09571
FOUND sheet_row=1962 H=OK repo=/home/jenkins/agent-workspace action=retire-branch version=2.36.0
  I=
  J=branch=backup-aw-sys-premerge@1e846fdfdc8c3d14e2e2cf33a149da594ce68bd9,backup/pre-sync-20261127-075014@c9fe6a20774ca02d9d000f37ecd6e3d7793ec8fe,backup/pre-sync-20261127-080020@3c5d200dbc1ca1b9f929012c96b967c2700a1248,backup/pre-sync-20261128-111900-clone@4d3b21e21a4631e51c967144129178be224d1d32,backup/pre-sync-20261128-113748@0f46406cb1fe9a76fd37cc9db460c55d3ad8b6e0,backup/pre-sync-20261128-163418@a8e5ded6e3af10c24977709614be99c2d05e61e2,backup/pre-sync-20261128-163606@8e3c8050b13759e13e76a845c4fcc7856e20c92b,backup/pre-sync-20261130-095715@6d373aee381fb7e36e0fc5b588c59364301d7013 after=deleted branch backup/pre-sync-20261130-095715 (tip 6d373aee381fb7e36e0fc5b588c5
FOUND sheet_row=1963 H=OK 73f59e8 repo=/home/jenkins/agent-space-rumi action=publish version=2.36.0
  I=
  J=branch=master commit=73f59e8 after=pushed to origin (master)
FOUND sheet_row=1964 H=OK 35b311b repo=/tmp/gsua-e2e-1796063898/work action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=0b508a3 commit=35b311b after=pushed to origin (master)
FOUND sheet_row=1965 H=OK 32e609c repo=/tmp/gsua-e2e-mod-1796063922/work action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=351ad8e commit=32e609c after=pushed to origin (master)
FOUND sheet_row=1966 H=OK ba13464 repo=/tmp/gsua-e2e-lag-1796063945/work action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=d6de12a commit=ba13464 after=pushed to origin (master)
FOUND sheet_row=1967 H=OK ba13464 repo=/tmp/gsua-e2e-lag-1796063945/work action=merge-ff version=2.36.0
  I=
  J=branch=master commit=ba13464 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1968 H=OK 553853c repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=ad24bec commit=553853c after=pushed to origin (master)
FOUND sheet_row=1969 H=OK 553853c repo=/home/jenkins/agent-framework action=sync-local-clone version=2.36.0
  I=
  J=branch=master commit=553853c after=reset the local clone from ad24becd4e95ec1a4b5a2b321c5f87f0c6ca855a to 553853c73
FOUND sheet_row=1970 H=OK 1f594d8 repo=/home/jenkins/agent-framework action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=553853c commit=1f594d8 after=pushed to origin (master)
FOUND sheet_row=1971 H=OK 1f594d8 repo=/home/jenkins/agent-framework action=sync-local-clone version=2.36.0
  I=
  J=branch=master commit=1f594d8 after=reset the local clone from 553853c73bdcb005b9d28b20207e44ebf1435199 to 1f594d896
FOUND sheet_row=1972 H=FAIL:DIVERGED_DIRTY_WORKTREE repo=/home/jenkins/agent-space-rumi action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-space-rumi (master) precheck failed
  J=git-sync-upload-ahead: agent-space-rumi (master) has diverged -- origin/master is not an ancestor of HEAD, and the local working tree is dirty (?? project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-msys-path-and-commit-body-20261029-split-c1/, ?? project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-msys-path-and-commit-body-20261029-split-c3/, ?? project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-msys-path-and-commit-body-20261029-split-c4/, ?? project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-msys-path-and-commit-body-20261029-split-c5/, ?? project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-msys-path-and-commit-body-20261029-split-c6/, ?? project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-msys-path-and-commit-body-20261029-split-c7/, ?? project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-msys-path-and-commit-body-20261029
FOUND sheet_row=1973 H=OK 96e0a5e repo=/home/jenkins/agent-workspace action=push-files version=2.36.0
  I=
  J=branch=master commit=96e0a5e after=pushed to origin (master)
FOUND sheet_row=1974 H=OK f0b8f82 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=73f59e8 commit=f0b8f82 after=pushed to origin (master)
FOUND sheet_row=1975 H=OK f0b8f82 repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=f0b8f82 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1976 H=FAIL:DIRTY_WORKTREE repo=/home/jenkins/agent-space-rumi action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-space-rumi (master) local alignment failed
  J=git-sync-upload-ahead: upload to NAS succeeded and is verified on upstream (f0b8f828c48fb2fdbf5e07da717868ce035eb063); local working tree is dirty -- stopping before local alignment, no checkout -B performed. Dirty files: ?? project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-msys-path-and-commit-body-20261029-split-c1/, ?? project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-msys-path-and-commit-body-20261029-split-c3/, ?? project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-msys-path-and-commit-body-20261029-split-c4/, ?? project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-msys-path-and-commit-body-20261029-split-c5/, ?? project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-msys-path-and-commit-body-20261029-split-c6/, ?? project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-msys-path-and-commit-body-20261029-split-c7/, ?? project/synology-agent-script-m
FOUND sheet_row=1977 H=FAIL:DIVERGED_DIRTY_WORKTREE repo=/home/jenkins/agent-space-rumi action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-space-rumi (master) precheck failed
  J=git-sync-upload-ahead: agent-space-rumi (master) has diverged -- origin/master is not an ancestor of HEAD, and the local working tree is dirty (?? project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-msys-path-and-commit-body-20261029-split-c1/, ?? project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-msys-path-and-commit-body-20261029-split-c3/, ?? project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-msys-path-and-commit-body-20261029-split-c4/, ?? project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-msys-path-and-commit-body-20261029-split-c5/, ?? project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-msys-path-and-commit-body-20261029-split-c6/, ?? project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-msys-path-and-commit-body-20261029-split-c7/, ?? project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-msys-path-and-commit-body-20261029
FOUND sheet_row=1978 H=FAIL:PRECONDITION_REFUSED repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=Refusing sync-upload-ahead: local file not found: C:/ClaudeCode/tmp-apr/p/items/todo-idle-improve-2-correction-dataset-bench-20261103/item.md
  J=base=96e0a5e
FOUND sheet_row=1979 H=OK f843cc7 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=96e0a5e commit=f843cc7 after=pushed to origin (master)
FOUND sheet_row=1980 H=OK 857a107 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=f0b8f82 commit=857a107 after=pushed to origin (master)
FOUND sheet_row=1981 H=OK 857a107 repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=857a107 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1982 H=FAIL:DIRTY_WORKTREE repo=/home/jenkins/agent-space-rumi action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-space-rumi (master) local alignment failed
  J=git-sync-upload-ahead: upload to NAS succeeded and is verified on upstream (857a107f02cb5f66c323d97e32837ab4c806b6b3); local working tree is dirty -- stopping before local alignment, no checkout -B performed. Dirty files: ?? project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-msys-path-and-commit-body-20261029-split-c1/, ?? project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-msys-path-and-commit-body-20261029-split-c3/, ?? project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-msys-path-and-commit-body-20261029-split-c4/, ?? project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-msys-path-and-commit-body-20261029-split-c5/, ?? project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-msys-path-and-commit-body-20261029-split-c6/, ?? project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-msys-path-and-commit-body-20261029-split-c7/, ?? project/synology-agent-script-m
FOUND sheet_row=1983 H=OK eb4f4d8 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=f843cc7 commit=eb4f4d8 after=pushed to origin (master)
FOUND sheet_row=1984 H=OK eb4f4d8 repo=/home/jenkins/agent-workspace action=merge-ff version=2.36.0
  I=
  J=branch=master commit=eb4f4d8 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1985 H=OK fc89f7e repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=eb4f4d8 commit=fc89f7e after=pushed to origin (master)
FOUND sheet_row=1986 H=OK b6e0b95 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=fc89f7e commit=b6e0b95 after=pushed to origin (master)
FOUND sheet_row=1987 H=OK 4094989 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=b6e0b95 commit=4094989 after=pushed to origin (master)
FOUND sheet_row=1988 H=OK 7580a37 repo=/home/jenkins/agent-workspace action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=4094989 commit=7580a37 after=pushed to origin (master)
FOUND sheet_row=1989 H=OK 75616d4 repo=/tmp/gsua-e2e-1796069873/work action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=9a63a1a commit=75616d4 after=pushed to origin (master)
FOUND sheet_row=1990 H=OK 4a239f8 repo=/tmp/gsua-e2e-mod-1796069898/work action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=debab01 commit=4a239f8 after=pushed to origin (master)
FOUND sheet_row=1991 H=OK fa100d1 repo=/tmp/gsua-e2e-lag-1796069924/work action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=ba595ee commit=fa100d1 after=pushed to origin (master)
FOUND sheet_row=1992 H=OK fa100d1 repo=/tmp/gsua-e2e-lag-1796069924/work action=merge-ff version=2.36.0
  I=
  J=branch=master commit=fa100d1 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1993 H=FAIL:WRAPPER_CRITERION14_CHECK repo=/home/jenkins/agent-space-rumi action=record-note version=2.36.0
  I=criterion 14 real sheet check (test row)
  J=item todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120 live check of record-note -Result; no secrets
FOUND sheet_row=1994 H=FAIL:DIVERGED_DIRTY_WORKTREE repo=/home/jenkins/agent-space-rumi action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-space-rumi (master) precheck failed
  J=git-sync-upload-ahead: agent-space-rumi (master) has diverged -- origin/master is not an ancestor of HEAD, and the local working tree is dirty (?? project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-msys-path-and-commit-body-20261029-split-c1/, ?? project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-msys-path-and-commit-body-20261029-split-c3/, ?? project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-msys-path-and-commit-body-20261029-split-c4/, ?? project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-msys-path-and-commit-body-20261029-split-c5/, ?? project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-msys-path-and-commit-body-20261029-split-c6/, ?? project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-msys-path-and-commit-body-20261029-split-c7/, ?? project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-msys-path-and-commit-body-20261029
FOUND sheet_row=1995 H=OK 2f67995 repo=/home/jenkins/agent-space-rumi action=sync-upload-ahead version=2.36.0
  I=
  J=branch=master base=857a107 commit=2f67995 after=pushed to origin (master)
FOUND sheet_row=1996 H=OK 2f67995 repo=/home/jenkins/agent-space-rumi action=merge-ff version=2.36.0
  I=
  J=branch=master commit=2f67995 after=fast-forwarded master to origin/master on the NAS main tree (not pushed)
FOUND sheet_row=1997 H=FAIL:DIRTY_WORKTREE repo=/home/jenkins/agent-space-rumi action=record-note version=2.36.0
  I=git-sync-upload-ahead agent-space-rumi (master) local alignment failed
  J=git-sync-upload-ahead: upload to NAS succeeded and is verified on upstream (2f67995f0903a0d1297040d66cc2d2410d379c2c); local working tree is dirty -- stopping before local alignment, no checkout -B performed. Dirty files: ?? project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-msys-path-and-commit-body-20261029-split-c1/, ?? project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-msys-path-and-commit-body-20261029-split-c3/, ?? project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-msys-path-and-commit-body-20261029-split-c4/, ?? project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-msys-path-and-commit-body-20261029-split-c5/, ?? project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-msys-path-and-commit-body-20261029-split-c6/, ?? project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-msys-path-and-commit-body-20261029-split-c7/, ?? project/synology-agent-script-m
```
exit=0

Label: sheet-readback-criterion14-row
Recorded command: powershell -NoProfile -File C:/tmp/apr/readback.ps1
```text
READBACK total rows: 1996
READBACK matching rows: 1
READBACK sheet_row=1993 H=FAIL:WRAPPER_CRITERION14_CHECK action=record-note repo=/home/jenkins/agent-space-rumi
READBACK I=criterion 14 real sheet check (test row)
READBACK J=item todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120 live check of record-note -Result; no secrets
```
exit=0

Label: red2-RED-wrapper-failure-record-docs
Recorded command: powershell -NoProfile -File C:/tmp/apr/red2/skill/synology-agent-script/tests/self/wrapper-failure-record-docs.ps1
```text
FAIL: SKILL.md lacks 'record-note'
FAIL: SKILL.md lacks '-Result'
FAIL: SKILL.md lacks 'FAIL:'
FAIL: README.md lacks 'record-note'
FAIL: README.md lacks '-Result'
FAIL: README.md lacks 'FAIL:'
FAIL: SKILL.md lacks the phrase 'record-note -Result FAIL:'
FAIL: README.md lacks the phrase 'record-note -Result FAIL:'
FAIL: SKILL.md lacks the manual-handling rule (failed attempt never only NOTE)
FAIL: SKILL.md frontmatter version is not v1.1x
FAIL: describe version is not v1.1x
```
exit=1

Label: red2-RED-record-note-result-docs
Recorded command: powershell -NoProfile -File C:/tmp/apr/red2/skill/synology-git-backend/tests/self/record-note-result-docs.ps1
```text
FAIL: C:\tmp\apr\red2\skill\synology-git-backend\SKILL.md lacks '-Result'
FAIL: C:\tmp\apr\red2\skill\synology-git-backend\SKILL.md does not describe record-note -Result on one line
FAIL: C:\tmp\apr\red2\skill\synology-git-backend\README.md lacks '-Result'
FAIL: C:\tmp\apr\red2\skill\synology-git-backend\README.md does not describe record-note -Result on one line
FAIL: C:\tmp\apr\red2\project\synology-agent-script-maintain\Synology-git-backend-SPEC.md lacks '-Result'
FAIL: C:\tmp\apr\red2\project\synology-agent-script-maintain\Synology-git-backend-SPEC.md lacks 'FAIL:'
FAIL: C:\tmp\apr\red2\project\synology-agent-script-maintain\Synology-git-backend-SPEC.md does not describe record-note -Result on one line
```
exit=1

Label: final-wrapper-git-sync-upload-ahead-tests
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-space-rumi/skill/synology-agent-script/tests/git-sync-upload-ahead.tests.ps1
```text
--- git-show-lf-normalization ---
warning: in the working copy of 'gone.txt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of 'keep.txt', LF will be replaced by CRLF the next time Git touches it
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["caf.txt"],"deleted":[],"head_sha":"609cb008cda141c6a0da52bbdafbac39dd90164e","published_sha":"609cb008cda141c6a0da52bbdafbac39dd90164e","upstream_tip":"609cb008cda141c6a0da52bbdafbac39dd90164e","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published 609cb008cda141c6a0da52bbdafbac39dd90164e verified on upstream; local aligned onto origin/master (609cb008cda141c6a0da52bbdafbac39dd90164e)"}
--- trailing-blank-lines-preserved ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["blank.txt","crlf-blank.txt"],"deleted":[],"head_sha":"152a2ef3be461548af692bc58dfdd9a7247f14cc","published_sha":"152a2ef3be461548af692bc58dfdd9a7247f14cc","upstream_tip":"152a2ef3be461548af692bc58dfdd9a7247f14cc","verified":true,"message":"git-sync-upload-ahead: uploaded 2 file(s), deleted 0 file(s) for fixture-repo (master); published 152a2ef3be461548af692bc58dfdd9a7247f14cc verified on upstream; local aligned onto origin/master (152a2ef3be461548af692bc58dfdd9a7247f14cc)"}
--- binary-png-roundtrip-exact ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["sample.png"],"deleted":[],"head_sha":"4be49dc6c2c0b03d54f5970be00841fd061170b1","published_sha":"4be49dc6c2c0b03d54f5970be00841fd061170b1","upstream_tip":"4be49dc6c2c0b03d54f5970be00841fd061170b1","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published 4be49dc6c2c0b03d54f5970be00841fd061170b1 verified on upstream; local aligned onto origin/master (4be49dc6c2c0b03d54f5970be00841fd061170b1)"}
--- binary-exe-roundtrip-exact ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["sample.exe"],"deleted":[],"head_sha":"c1292dc92f930078310daef069bf52b87e4dd639","published_sha":"c1292dc92f930078310daef069bf52b87e4dd639","upstream_tip":"c1292dc92f930078310daef069bf52b87e4dd639","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published c1292dc92f930078310daef069bf52b87e4dd639 verified on upstream; local aligned onto origin/master (c1292dc92f930078310daef069bf52b87e4dd639)"}
--- filemap-and-delete-dispatch ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["keep.txt","new.txt"],"deleted":["gone.txt"],"head_sha":"ddce03d0f4552830db10083989b489ba9429ddd4","published_sha":"ddce03d0f4552830db10083989b489ba9429ddd4","upstream_tip":"ddce03d0f4552830db10083989b489ba9429ddd4","verified":true,"message":"git-sync-upload-ahead: uploaded 2 file(s), deleted 1 file(s) for fixture-repo (master); published ddce03d0f4552830db10083989b489ba9429ddd4 verified on upstream; local aligned onto origin/master (ddce03d0f4552830db10083989b489ba9429ddd4)"}
--- force-forwarded ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["keep.txt"],"deleted":[],"head_sha":"e985674c93427cf3d69c20bb5d3fc6b9a2fad4af","published_sha":"e985674c93427cf3d69c20bb5d3fc6b9a2fad4af","upstream_tip":"e985674c93427cf3d69c20bb5d3fc6b9a2fad4af","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published e985674c93427cf3d69c20bb5d3fc6b9a2fad4af verified on upstream; local aligned onto origin/master (e985674c93427cf3d69c20bb5d3fc6b9a2fad4af)"}
--- tempworktree-forwarded ---
--- base-commit-forwarded ---
--- commit-body-forwarded ---
--- msys-remoteroot-restored ---
--- diverged-refused ---
git-sync-upload-ahead: fixture-repo (master) has diverged and rebasing the local commits onto origin/master conflicted;
 the rebase was aborted and the local branch is unchanged. Nothing was uploaded. Merge origin/master into the local bra
nch yourself (git merge origin/master), resolve it, then retry.
At C:\Users\User\.claude\agent-space-rumi\skill\synology-agent-script\script\synology-agent-script.ps1:297 char:5
+     throw $Message
+     ~~~~~~~~~~~~~~
    + CategoryInfo          : OperationStopped: (git-sync-upload...it, then retry.:String) [], RuntimeException
    + FullyQualifiedErrorId : git-sync-upload-ahead: fixture-repo (master) has diverged and rebasing the local commits
    onto origin/master conflicted; the rebase was aborted and the local branch is unchanged. Nothing was uploaded. Me
  rge origin/master into the local branch yourself (git merge origin/master), resolve it, then retry.

git-sync-upload-ahead: fixture-repo (master) has diverged -- origin/master is not an ancestor of HEAD, and the local wo
rking tree is dirty ( M gone.txt), so the local commits cannot be rebased onto origin/master. Nothing was uploaded. Cle
an the working tree, or merge origin/master into the local branch first (git merge), then retry.
At C:\Users\User\.claude\agent-space-rumi\skill\synology-agent-script\script\synology-agent-script.ps1:297 char:5
+     throw $Message
+     ~~~~~~~~~~~~~~
    + CategoryInfo          : OperationStopped: (git-sync-upload...e), then retry.:String) [], RuntimeException
    + FullyQualifiedErrorId : git-sync-upload-ahead: fixture-repo (master) has diverged -- origin/master is not an anc
   estor of HEAD, and the local working tree is dirty ( M gone.txt), so the local commits cannot be rebased onto orig
  in/master. Nothing was uploaded. Clean the working tree, or merge origin/master into the local branch first (git m
 erge), then retry.

--- main-tree-lags-upstream-refused ---
git-sync-upload-ahead: MAIN TREE LAGS UPSTREAM -- origin/master (0fae9935817fe5ee028e23784dbf7d4bd43507aa) is not the r
eal upstream tip cccccccccccccccccccccccccccccccccccccccc. Run merge-ff -BranchName origin/master, then git fetch origi
n and retry; nothing was uploaded.
At C:\Users\User\.claude\agent-space-rumi\skill\synology-agent-script\script\synology-agent-script.ps1:297 char:5
+     throw $Message
+     ~~~~~~~~~~~~~~
    + CategoryInfo          : OperationStopped: (git-sync-upload...g was uploaded.:String) [], RuntimeException
    + FullyQualifiedErrorId : git-sync-upload-ahead: MAIN TREE LAGS UPSTREAM -- origin/master (0fae9935817fe5ee028e237
   84dbf7d4bd43507aa) is not the real upstream tip cccccccccccccccccccccccccccccccccccccccc. Run merge-ff -BranchName
   origin/master, then git fetch origin and retry; nothing was uploaded.

--- fetch-failed-refused ---
git-sync-upload-ahead: git fetch origin master failed (exit 128) -- cannot trust the local origin/master ref, so nothin
g was uploaded. Fix connectivity and retry.
At C:\Users\User\.claude\agent-space-rumi\skill\synology-agent-script\script\synology-agent-script.ps1:1051 char:13
+             throw "git-sync-upload-ahead: git fetch origin $Branch fa ...
+             ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : OperationStopped: (git-sync-upload...vity and retry.:String) [], RuntimeException
    + FullyQualifiedErrorId : git-sync-upload-ahead: git fetch origin master failed (exit 128) -- cannot trust the loc
   al origin/master ref, so nothing was uploaded. Fix connectivity and retry.

--- local-align-after-success ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["keep.txt"],"deleted":[],"head_sha":"49437cac7c444860b87fc006421bb898ced8dadb","published_sha":"49437cac7c444860b87fc006421bb898ced8dadb","upstream_tip":"49437cac7c444860b87fc006421bb898ced8dadb","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published 49437cac7c444860b87fc006421bb898ced8dadb verified on upstream; local aligned onto origin/master (49437cac7c444860b87fc006421bb898ced8dadb)"}
--- dirty-worktree-aborts ---
{"ok":false,"repo_name":"fixture-repo","branch":"master","reason":"dirty-worktree","published_sha":"9d9e48e5c9d36fc5f4da4959032434e549ee0d13","message":"git-sync-upload-ahead: upload to NAS succeeded and is verified on upstream (9d9e48e5c9d36fc5f4da4959032434e549ee0d13); local working tree is dirty -- stopping before local alignment, no checkout -B performed. Dirty files:  M keep.txt","verified":true,"local_aligned":false,"upstream_tip":"9d9e48e5c9d36fc5f4da4959032434e549ee0d13","dirty_files":[" M keep.txt"]}
--- stale-stat-not-dirty ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["keep.txt"],"deleted":[],"head_sha":"9db0bc2cd284d7f74fe2eb6f9bea0bc8e22806d4","published_sha":"9db0bc2cd284d7f74fe2eb6f9bea0bc8e22806d4","upstream_tip":"9db0bc2cd284d7f74fe2eb6f9bea0bc8e22806d4","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published 9db0bc2cd284d7f74fe2eb6f9bea0bc8e22806d4 verified on upstream; local aligned onto origin/master (9db0bc2cd284d7f74fe2eb6f9bea0bc8e22806d4)"}
--- lagging-main-tree-merge-ff ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["keep.txt"],"deleted":[],"head_sha":"03170ee8a806fc3ed74e094848036f39d659fb9e","published_sha":"03170ee8a806fc3ed74e094848036f39d659fb9e","upstream_tip":"03170ee8a806fc3ed74e094848036f39d659fb9e","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published 03170ee8a806fc3ed74e094848036f39d659fb9e verified on upstream; local aligned onto origin/master (03170ee8a806fc3ed74e094848036f39d659fb9e)"}
--- diverged-rebase-publish ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["keep.txt"],"deleted":[],"head_sha":"08f8bba2735be37066e764c7b7256ceb0960b900","published_sha":"08f8bba2735be37066e764c7b7256ceb0960b900","upstream_tip":"08f8bba2735be37066e764c7b7256ceb0960b900","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published 08f8bba2735be37066e764c7b7256ceb0960b900 verified on upstream; local aligned onto origin/master (08f8bba2735be37066e764c7b7256ceb0960b900)"}
--- align-to-published-tip ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["keep.txt"],"deleted":[],"head_sha":"5bde2fbda31e05336eaa9fb43761a9925e529639","published_sha":"5bde2fbda31e05336eaa9fb43761a9925e529639","upstream_tip":"5bde2fbda31e05336eaa9fb43761a9925e529639","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published 5bde2fbda31e05336eaa9fb43761a9925e529639 verified on upstream; local aligned onto origin/master (5bde2fbda31e05336eaa9fb43761a9925e529639)"}
--- unpublished-local-commit-kept ---
{"ok":false,"repo_name":"fixture-repo","branch":"master","reason":"unpublished-local-commits","published_sha":"9db4571dc403eb99adfda8e1ffc574bbf9bbcbcc","message":"git-sync-upload-ahead: upload to NAS succeeded, but the local clone holds 1 commit(s) that were not part of this upload and are not on origin/master: 63b96d8a86946fe4a051e75f93370f88ba82bbba. Aligning would drop them -- local clone left untouched, no checkout -B performed.","unpublished_commits":["63b96d8a86946fe4a051e75f93370f88ba82bbba"],"upstream_tip":"9db4571dc403eb99adfda8e1ffc574bbf9bbcbcc"}
--- merge-ff-refused-stops ---
git-sync-upload-ahead: main-tree-not-fast-forwarded -- MAIN TREE LAGS UPSTREAM (2b261e525b061ddc4e23ad44bcd94987cfacf24
3 is behind the real upstream tip 002c7e4752157dee4ae6933b993c60bbefbca8e2) and the backend refused merge-ff -BranchNam
e origin/master, so the NAS main tree could not be caught up. Resolve what the refusal names (for example another sessi
on's uncommitted tracked files on the NAS main tree), then retry. Refusal: synology-git-backend failed (exit 1): stub m
erge-ff: refused, the main tree has uncommitted tracked changes (peer files) Nothing was uploaded; the local clone is u
nchanged.
At C:\Users\User\.claude\agent-space-rumi\skill\synology-agent-script\script\synology-agent-script.ps1:297 char:5
+     throw $Message
+     ~~~~~~~~~~~~~~
    + CategoryInfo          : OperationStopped: (git-sync-upload...e is unchanged.:String) [], RuntimeException
    + FullyQualifiedErrorId : git-sync-upload-ahead: main-tree-not-fast-forwarded -- MAIN TREE LAGS UPSTREAM (2b261e52
   5b061ddc4e23ad44bcd94987cfacf243 is behind the real upstream tip 002c7e4752157dee4ae6933b993c60bbefbca8e2) and the
   backend refused merge-ff -BranchName origin/master, so the NAS main tree could not be caught up. Resolve what the
  refusal names (for example another session's uncommitted tracked files on the NAS main tree), then retry. Refusal
: synology-git-backend failed (exit 1): stub merge-ff: refused, the main tree has uncommitted tracked changes (pee    r
 files) Nothing was uploaded; the local clone is unchanged.

{"ok":false,"repo_name":"fixture-repo","branch":"master","reason":"main-tree-not-fast-forwarded","published_sha":"31438f20c3ec4d27fe2a548989a8cbb4d1798be8","message":"git-sync-upload-ahead: upload to NAS succeeded, but main-tree-not-fast-forwarded -- MAIN TREE LAGS UPSTREAM (b8c529209a79215859508c7a508277ff73ac436d is behind the real upstream tip 31438f20c3ec4d27fe2a548989a8cbb4d1798be8) and the backend refused merge-ff -BranchName origin/master, so the NAS main tree could not be caught up. Resolve what the refusal names (for example another session\u0027s uncommitted tracked files on the NAS main tree), then retry. Refusal: synology-git-backend failed (exit 1): stub merge-ff: refused, the main tree has uncommitted tracked changes (peer files) -- local clone left untouched, no checkout -B performed."}
--- failure-records-in-queue-sheet ---
--- end-to-end-disposable-repo-lf-roundtrip (live SSH, disposable NAS repo) ---
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
warning: You appear to have cloned an empty repository.
warning: in the working copy of 'ahead.txt', LF will be replaced by CRLF the next time Git touches it
From /tmp/gsua-e2e-1796071803/origin
 * branch            master     -> FETCH_HEAD
To /tmp/gsua-e2e-1796071803/origin.git
   ddb1150..7af932f  master -> master
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["ahead.txt"],"deleted":[],"head_sha":"7af932f2e56795ee37db5d85466c32e60ebdefd9","published_sha":"7af932f2e56795ee37db5d85466c32e60ebdefd9","upstream_tip":"7af932f2e56795ee37db5d85466c32e60ebdefd9","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published 7af932f2e56795ee37db5d85466c32e60ebdefd9 verified on upstream; local aligned onto origin/master (7af932f2e56795ee37db5d85466c32e60ebdefd9)"}
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
  hex dump of committed ahead.txt on NAS:  6c 69 6e 65 20 6f 6e 65 0a 6c 69 6e 65 20 74 77  6f 20 43 4a 4b 20 e6 b8 ac e8 a9 a6 0a
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
--- e2e-modify-tracked-file (live SSH, disposable NAS repo) ---
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
warning: You appear to have cloned an empty repository.
From /tmp/gsua-e2e-mod-1796071830/origin
 * branch            master     -> FETCH_HEAD
To /tmp/gsua-e2e-mod-1796071830/origin.git
   c336b4e..4d499f7  master -> master
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["seed.txt"],"deleted":[],"head_sha":"4d499f76b960217691906ac0174c891ab173a299","published_sha":"4d499f76b960217691906ac0174c891ab173a299","upstream_tip":"4d499f76b960217691906ac0174c891ab173a299","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published 4d499f76b960217691906ac0174c891ab173a299 verified on upstream; local aligned onto origin/master (4d499f76b960217691906ac0174c891ab173a299)"}
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
--- e2e-tempworktree-lag-heal (live SSH, disposable NAS repo) ---
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
warning: You appear to have cloned an empty repository.
To /tmp/gsua-e2e-lag-1796071865/origin.git
   a527b70..1e145fc  HEAD -> master
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["seed.txt"],"deleted":[],"head_sha":"1e145fc93aed706abd0d19f554d1d813a000c495","published_sha":"1e145fc93aed706abd0d19f554d1d813a000c495","upstream_tip":"1e145fc93aed706abd0d19f554d1d813a000c495","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published 1e145fc93aed706abd0d19f554d1d813a000c495 verified on upstream; local aligned onto origin/master (1e145fc93aed706abd0d19f554d1d813a000c495)"}
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
[PASS] git-sync-upload-ahead ($Only=all)
```
exit=0

Label: final-self-tests-wrapper
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/execute-item/script/run-self-tests.ps1 -AssetPath C:/Users/User/.claude/agent-space-rumi/skill/synology-agent-script -TimeoutSec 400
```text
GREEN archive-move-cwd-guard.ps1
GREEN archive-move-dest-config.ps1
GREEN executions-audit.ps1
GREEN get-config-backfills-missing-fields.ps1
RED local-readme-matches-remote-noop-confirmed.ps1: reads outside the repo ('C:\ClaudeCode\tmp\item51-merge-draft\remote-check'); a self-test only reads files committed inside the repo
RED nas-leg-msys-warning.ps1: reads outside the repo ('C:/Program'); a self-test only reads files committed inside the repo
GREEN nas-unreachable-classification.ps1
RED ps1-ascii-and-portability.ps1: reads outside the repo ('C:\\\\Users\\\\[A-Za-z0-9_'); a self-test only reads files committed inside the repo
GREEN readme-describe-manifest-actions.ps1
GREEN readme-shared-config-backend-transport.ps1
GREEN readme-skills-actions-and-delete-archive.ps1
GREEN script-version-v1-3-8.ps1
RED skill-md-seven-classifications.ps1: reads outside the repo ('C:\\\\Users\\\\[A-Za-z0-9_'); a self-test only reads files committed inside the repo
RED synology-git-backend-invariants-reverified.ps1: reads outside the repo ('C:\Users\Synology\.claude\skills\synology-git-backend'); a self-test only reads files committed inside the repo
GREEN upload-ahead-binary-safe.ps1
GREEN upload-ahead-dirty-verified.ps1
GREEN upload-ahead-msys-root-and-commit-body.ps1
RED upload-ahead-publish-chain.ps1: exit code 1: FAIL: describe actions differ from the v1.3.9 list: [describe,skills-drift,skills-sync-folder,skills-add,skills-delete,skills-init,skills-show-config,memory-rea
GREEN upload-base-real-tip.ps1
GREEN upload-guard-wrapper-base-commit.ps1
GREEN wrapper-failure-record-docs.ps1
SELF-TESTS: run=21 green=15 red=6
SELF-TESTS-EXIT: 1
```
exit=1

Label: final-self-tests-backend
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/execute-item/script/run-self-tests.ps1 -AssetPath C:/Users/User/.claude/agent-space-rumi/skill/synology-git-backend -TimeoutSec 400
```text
GREEN check-remote-sync-paths-and-eol.ps1
GREEN docs-real-upstream-tip.ps1
GREEN fetch-upstream-ref-no-identity-config.ps1
GREEN fetch-upstream-ref-real-tip.ps1
RED git-queue-fail-detail-v2330.ps1: exit code 1: FAIL: git-queue-sheet.tests failed:   FAIL A1 publish with the queue on succeeds exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index
RED git-queue-sheet-v2320.ps1: exit code 1: FAIL: git-queue-sheet.tests failed:   FAIL A1 publish with the queue on succeeds exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index
GREEN merge-ff-head-verified.ps1
GREEN no-stale-deployment-copy-pointer.ps1
GREEN publish-restore-local-copy.ps1
GREEN realign-main-tree-behavior.ps1
GREEN reclaim-uploads-behavior.ps1
GREEN record-note-result-docs.ps1
RED run-regression-pull-autostash.ps1: exit code 1: PASS  check-remote-sync-paths-and-eol.ps1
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
SELF-TESTS: run=36 green=33 red=3
SELF-TESTS-EXIT: 1
```
exit=1

Label: final-backend-run-offline
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-space-rumi/skill/synology-git-backend/tests/run-offline.ps1
```text
RED audit-isolation.tests.ps1: exit 1 FAIL A publish -IgnoreNoise exits 0 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-8976.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-da984646/nas && git commit -F /tmp/sgb-commit-msg-8976.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-da984646/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-da984646/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL A sync-upload-ahead -TempWorktree exits 0 === sync-upload-ahead: temp-worktree mode (/tmp/sgb-wt-452077fb6e60 based on origin/master; NAS main tree not touched; -SkipRebase has no effect) === | === sync-upload-ahead: prechecks passed for 1 file(s); starting scp === | OK upload: docs/b.txt (from C:/Users/User/AppData/Local/Temp/sgb-offline-fx-da984646/b.txt) | === git status (pre-commit) === | fatal: not a git repository (or any of the parent directories): .git |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-wt-452077fb6e60. | FAIL: SSH step failed (exit 128): pre-commit status | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-da984646/nas","branch":null,"action":"sync-upload-ahead","requested_paths":["docs/b.txt"],"commit":null,"published":false,"verified":false,"side_effects":["uploaded docs/b.txt"],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL B explicit -AuditLogPath: exits 0 (no duplicate-parameter error) === git status (pre-commit) === |  | WARNING: -IgnoreNoise set -- proceeding with ONLY the -Paths files; leaving 2 noise path(s) untouched: |   a.txt |   noise.txt | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'c.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-10956.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-da984646/nas && git commit -F /tmp/sgb-commit-msg-10956.txt -- 'c.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-da984646/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-da984646/nas","branch":null,"action":"publish","requested_paths":["c.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"}
SKIP-LIVE branch-sync.tests.ps1
SKIP-LIVE bundle-retire.tests.ps1
GREEN check-asset-shape.tests.ps1
SKIP-LIVE check-remote-sync.tests.ps1
GREEN check-version-and-publish-scope.tests.ps1
RED completed-after-verification.tests.ps1: exit 1 FAIL V1 published but not verified: the commit is on upstream exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'v.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-14800.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-b85a4d7b/nas && git commit -F /tmp/sgb-commit-msg-14800.txt -- 'v.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-b85a4d7b/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-b85a4d7b/nas","branch":null,"action":"publish","requested_paths":["v.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL V1 published true, verified false is not COMPLETED: PARTIAL, exit 3 exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'v.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-14800.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-b85a4d7b/nas && git commit -F /tmp/sgb-commit-msg-14800.txt -- 'v.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-b85a4d7b/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-b85a4d7b/nas","branch":null,"action":"publish","requested_paths":["v.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL V1 code PUBLISHED_UNVERIFIED and safe_next_action names verify-published exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'v.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-14800.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-b85a4d7b/nas && git commit -F /tmp/sgb-commit-msg-14800.txt -- 'v.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-b85a4d7b/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-b85a4d7b/nas","branch":null,"action":"publish","requested_paths":["v.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"}
GREEN dryrun-contract.tests.ps1
RED git-queue-sheet.tests.ps1: exit 1   FAIL A1 publish with the queue on succeeds exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-13988.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-gq-4218d94a/nas && git commit -F /tmp/sgb-commit-msg-13988.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-gq-4218d94a/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-gq-4218d94a/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} |   FAIL A1 one row for our repo, status done, result OK <sha7> raw={"values":[["\u865f\u78bc\u724c","\u6a5f\u5668","repo","\u52d5\u4f5c","\u72c0\u614b","\u9032\u5834\u6642\u9593","\u5fc3\u8df3","\u7d50\u679c","\u6458\u8981","\u7d30\u7bc0","\u6301\u6709\u6642\u9593","\u5de5\u4f5c\u8b58\u5225","\u7248\u672c"],["other:1:aaaa","PC-X","/other/repo","publish","\u6301\u6709","2026-11-30T20:57:04Z","2026-11-30T20:57:04Z",""],["10401-DT-010:13988:f9aec08a","10401-DT-010","/tmp/sgb-offline-gq-4218d94a/nas","publish","\u5b8c\u6210","2026-11-30T20:57:07Z","2026-11-30T20:57:09Z","FAIL:SSH_FAILED","SSH step failed (exit 128): git commit","","2026-11-30T20:57:07Z","job-x","2.37.0"]]} repo=/tmp/sgb-offline-gq-4218d94a/nas |   FAIL C0 own row has 13 cells A-M and H stays a short code raw=13 result=FAIL:SSH_FAILED
GREEN hook-version-check.tests.ps1
GREEN identity-config-init.tests.ps1
GREEN identity-defaults.tests.ps1
SKIP-LIVE identity-defaults-live.tests.ps1
GREEN local-path-normalizer.tests.ps1
SKIP-LIVE merge-ff.tests.ps1
GREEN nas-rev-sync.tests.ps1
SKIP-LIVE nas-sync-actions.tests.ps1
RED offline-fixture.tests.ps1: exit 1 FAIL F1 publish exits 0 === git status (pre-commit) === |  | WARNING: -IgnoreNoise set -- proceeding with ONLY the -Paths files; leaving 1 noise path(s) untouched: |   peer.txt | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' '皜祈岫.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-14520.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-30cbc847/nas && git commit -F /tmp/sgb-commit-msg-14520.txt -- 'a.txt' '皜祈岫.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-30cbc847/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-30cbc847/nas","branch":null,"action":"publish","requested_paths":["a.txt","皜祈岫.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL F1 upstream holds a.txt  | FAIL F1 peer.txt is still the only uncommitted entry
RED paths-noise-sidecar.tests.ps1: exit 1 FAIL P3 nas-commit-native with -Paths: COMPLETED, only a.txt published, other.txt not swept in exit=1 === git status (pre-commit) === | FAIL step: git commit | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-311517f7/nas.
GREEN permission-hook-call-form.tests.ps1
SKIP-LIVE publish-dir-prefix-nested.tests.ps1
SKIP-LIVE publish-many-paths.tests.ps1
SKIP-LIVE publish-pull-autostash.tests.ps1
SKIP-LIVE publish-staged-deletion.tests.ps1
SKIP-LIVE publish-temp-worktree.tests.ps1
RED push-files-archive-plan.tests.ps1: exit 1 FAIL P1 push-files -Message: COMPLETED, exit 0, published and verified exit=1 === push-files: prechecks passed for 2 file(s); starting scp === | OK write: docs/p1.txt (from C:/Users/User/AppData/Local/Temp/sgb-offline-fx-fc0af2ad/local/p1.txt) | OK write: docs/sub/p2.txt (from C:/Users/User/AppData/Local/Temp/sgb-offline-fx-fc0af2ad/local/p2.txt) |  | === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'docs/p1.txt' 'docs/sub/p2.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-15960.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-fc0af2ad/nas && git commit -F /tmp/sgb-commit-msg-15960.txt -- 'docs/p1.txt' 'docs/sub/p2.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-fc0af2ad/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-fc0af2ad/nas","branch":null,"action":"push-files","requested_paths":["docs/p1.txt docs/sub/p2.txt"],"commit":null,"published":false,"verified":false,"side_effects":["uploaded docs/p1.txt","uploaded docs/sub/p2.txt"],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL P1 upstream holds both files in one new commit README.md
SKIP-LIVE read-ref.tests.ps1
SKIP-LIVE realign-main-tree.tests.ps1
SKIP-LIVE rebase-continue.tests.ps1
SKIP-LIVE reclaim-uploads.tests.ps1
GREEN remote-root-normalizer.tests.ps1
SKIP-LIVE remove-prune-and-write-verify.tests.ps1
RED result-contract.tests.ps1: exit 1 FAIL COMPLETED: status COMPLETED, exit 0, published true, commit equals the upstream tip exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-16072.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-19cbdfe4/nas && git commit -F /tmp/sgb-commit-msg-16072.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-19cbdfe4/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-19cbdfe4/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL COMPLETED: action, requested_paths and side_effects are filled  | PASS FAILED last line is JSON with all 12 fields
RED retry-idempotent.tests.ps1: exit 1 FAIL A first publish: COMPLETED, exit 0 exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-5388.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-4cebaa6b/nas && git commit -F /tmp/sgb-commit-msg-5388.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-4cebaa6b/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-4cebaa6b/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL A retry: ALREADY_SYNCED, exit 0 (no false FAILED, does not die at git commit) exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-15948.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-4cebaa6b/nas && git commit -F /tmp/sgb-commit-msg-15948.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-4cebaa6b/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-4cebaa6b/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL A second retry: still ALREADY_SYNCED, counts unchanged
RED retry-paths-state-first.tests.ps1: exit 1 FAIL E setup: publish c.txt COMPLETED exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'c.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-11376.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-075db685/nas && git commit -F /tmp/sgb-commit-msg-11376.txt -- 'c.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-075db685/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-075db685/nas","branch":null,"action":"publish","requested_paths":["c.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL E1 first revert-and-sync: COMPLETED, exit 0, published, verified exit=1 === commits to revert (newest first) === | c1cbd90eee9bb3d37719088ae9bc3aff1cd39a79 |  | === git revert (newest first) === | error: your local changes would be overwritten by revert. | hint: commit your changes or stash them to proceed. | fatal: revert failed | FAIL step: revert c1cbd90eee9bb3d37719088ae9bc3aff1cd39a79 | Remote command: cd /tmp/sgb-offline-fx-075db685/nas && git revert --no-edit c1cbd90eee9bb3d37719088ae9bc3aff1cd39a79 | FAIL: SSH step failed (exit 128): revert c1cbd90eee9bb3d37719088ae9bc3aff1cd39a79 | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-075db685/nas","branch":null,"action":"revert-and-sync","requested_paths":[],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL E2 retry: ALREADY_SYNCED, exit 0 (the revert already exists; it is not reverted again) exit=1 === commits to revert (newest first) === | c1cbd90eee9bb3d37719088ae9bc3aff1cd39a79 |  | === git revert (newest first) === | error: your local changes would be overwritten by revert. | hint: commit your changes or stash them to proceed. | fatal: revert failed | FAIL step: revert c1cbd90eee9bb3d37719088ae9bc3aff1cd39a79 | Remote command: cd /tmp/sgb-offline-fx-075db685/nas && git revert --no-edit c1cbd90eee9bb3d37719088ae9bc3aff1cd39a79 | FAIL: SSH step failed (exit 128): revert c1cbd90eee9bb3d37719088ae9bc3aff1cd39a79 | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-075db685/nas","branch":null,"action":"revert-and-sync","requested_paths":[],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"}
SKIP-LIVE sidecar-free-upload.tests.ps1
SKIP-LIVE snapshot-archive.tests.ps1
GREEN check-sgb-spec.tests.ps1
RED ssh-failclosed.tests.ps1: exit 1 PASS L1 every ssh fails: FAILED SSH_UNREACHABLE, exit 1 | PASS L2 only the lock script fails: FAILED SSH_UNREACHABLE, exit 1, not LOCK_TIMEOUT | PASS B1 hash probe fails: FAILED SSH_UNREACHABLE, exit 1 (not treated as "remote file absent")
GREEN stash-actions.tests.ps1
GREEN sync-local-clone-record-note.tests.ps1
RED two-hop-failure.tests.ps1: exit 1 FAIL publish status PARTIAL (not COMPLETED, not FAILED), exit 3 exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-15840.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-d45d3e44/nas && git commit -F /tmp/sgb-commit-msg-15840.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-d45d3e44/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-d45d3e44/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL publish hop 1 kept (NAS HEAD is the commit field), hop 2 failed (upstream tip unchanged) commit= nas=002955f09532a0207c8a6eb4d90935e45eeb7682 | FAIL publish the rejected push is stated in the output
SKIP-LIVE upload-guard.tests.ps1
RED verify-nasrev.tests.ps1: exit 1 FAIL V1 setup: publish COMPLETED and upstream has the commit exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-4736.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-42204937/nas && git commit -F /tmp/sgb-commit-msg-4736.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-42204937/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-42204937/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | PASS V2 NAS on branch side, no -BranchName (upstream has no branch side): fails closed, never OK | FAIL V3 setup: temp-worktree push landed on upstream, NAS main tree HEAD did not move exit=1 === sync-upload-ahead: temp-worktree mode (/tmp/sgb-wt-14a15e0f7919 based on origin/master; NAS main tree not touched; -SkipRebase has no effect) === | === sync-upload-ahead: prechecks passed for 1 file(s); starting scp === | OK upload: tw.txt (from C:\Users\User\AppData\Local\Temp\sgb-offline-fx-42204937\local\tw.txt) | === git status (pre-commit) === | fatal: not a git repository (or any of the parent directories): .git |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-wt-14a15e0f7919. | FAIL: SSH step failed (exit 128): pre-commit status | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-42204937/nas","branch":null,"action":"sync-upload-ahead","requested_paths":["tw.txt"],"commit":null,"published":false,"verified":false,"side_effects":["uploaded tw.txt"],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"}
OFFLINE-TESTS: run=25 green=13 red=12 skipped-live=19
OFFLINE-TESTS-EXIT: 1
```
exit=1

Label: final-check-sgb-spec
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-space-rumi/skill/synology-git-backend/tests/spec-gate/check-sgb-spec.ps1 -SpecPath C:/Users/User/.claude/agent-space-rumi/project/synology-agent-script-maintain/Synology-git-backend-SPEC.md -BaseRef cc37b5e6cff609b5b5d01eba6b637a9cf47c4126 -DeployRoot C:/Users/User/.claude
```text
INFO C02-actions 42 actions in ValidateSet
OK C02-mutating-subset 24 mutating actions all in ValidateSet
OK C02-required-action rebase-continue present in ValidateSet and mutatingActions
OK C02-classified all 42 actions classified (24 mutating, 18 read-only)
OK C03-dryrun global DryRun guard before the action switch
OK C04-result-fields function Write-SgbResult defines all 12 fields
OK C04-result-used every mutating action emits through the result function
OK C04-statuses all 5 status values appear in code
OK C04-partial-exit push failure is not downgraded to exit 0 without PARTIAL
OK C05-stash-advice no git stash advice
OK C05-autostash no --autostash command
OK C05-add-all no unscoped git add -A command
OK C05-ssh-loglevel every & ssh carries LogLevel=ERROR
OK C06-silent-probe Invoke-SSH-Silent does not turn failure into an empty string
OK C07-verify-published verify-published uses an ancestor check
OK C08-nas-rev-sync nas-rev-sync does not run git fetch
OK C09-action-count header action count matches ValidateSet
OK C09-dead-claude-skills no claude-skills dead branches
OK C09-force-contradiction no -Force taxonomy contradiction
OK C09-skill-actions every action is listed in SKILL.md
OK C09-readme-actions every action is listed in README.md
OK C09-describe-capabilities describe capabilities cover every action
OK C10-safe-next-action safe_next_action documented
OK C10-spec-reference SPEC referenced
INFO C10-force-mention SKILL.md:28 (judge under sgb-5)
INFO C10-force-mention SKILL.md:36 (judge under sgb-5)
INFO C10-force-mention SKILL.md:40 (judge under sgb-5)
INFO C10-force-mention SKILL.md:45 (judge under sgb-5)
INFO C10-force-mention SKILL.md:91 (judge under sgb-5)
INFO C10-force-mention SKILL.md:92 (judge under sgb-5)
INFO C10-force-mention SKILL.md:186 (judge under sgb-5)
INFO C10-force-mention SKILL.md:188 (judge under sgb-5)
INFO C10-force-mention README.md:9 (judge under sgb-5)
INFO C10-force-mention README.md:13 (judge under sgb-5)
INFO C10-force-mention README.md:41 (judge under sgb-5)
OK C11-parallel-engine native-publish-verify.ps1 not in the skill directory
OK C11-parallel-engine-doc docs do not reference native-publish-verify
OK C12-version header, describe and SKILL all 2.37.0
OK C12-base-version version bumped v2.34.0 -> v2.37.0 since BaseRef
OK C13-test-markers all 43 test files carry Mode and SPEC-8 markers
OK C13-categories all 8 SPEC section 8 categories have a marked test
OK C13-hardcoded-path no hard-coded user paths in tests
OK C13-offline-runner offline runner present (run-offline.ps1)
INFO C13-live-test branch-sync.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test bundle-retire.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test check-remote-sync.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test identity-defaults-live.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test merge-ff.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test nas-sync-actions.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test publish-dir-prefix-nested.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test publish-many-paths.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test publish-pull-autostash.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test publish-staged-deletion.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test publish-temp-worktree.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test read-ref.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test realign-main-tree.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test rebase-continue.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test reclaim-uploads.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test remove-prune-and-write-verify.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test sidecar-free-upload.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test snapshot-archive.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test upload-guard.tests.ps1 is Live (not executed by the gate)
OK C14-sidecar-under-force sidecar is refreshed on every write path
OK C15-skill-questions sgb-1..9 all present
OK C15-command commands\sgb-spec-gate.md present
OK C15-manifest install-items.json has the type:command entry
OK C15-deployed-copy deployed command copy is byte-equal to source
OK C16-skill-ascii SKILL.md is ASCII
OK C16-no-checklist no CHECKLIST.md
INFO C17-dynamic AC3 (retry checks state first), AC4 (second hop PARTIAL), AC17-AC20, AC22-AC24 are not statically checkable: judged by tests, sgb-2..9 and QA
SUMMARY mismatches=0
```
exit=0




























- 2026-12-01 gate-qa 第一輪 FAIL 後返工：只重做擁有 no 的分支（wrapper、docs），backend 不動。新紀錄標籤：red2-RED-wrapper-failure-record-docs、red2-RED-record-note-result-docs、final-wrapper-git-sync-upload-ahead-tests（exit 0）、final-self-tests-wrapper（6 baseline 紅）、final-self-tests-backend（3 baseline 紅）、final-backend-run-offline（12 baseline 紅）、final-check-sgb-spec（mismatches=0）、sheet-readback-criterion14-row（活頁簽第 1993 列 FAIL:WRAPPER_CRITERION14 讀回）。
- 註記：紀錄 sheet-readback-criterion14 是濾條件寫錯而灌入約 5989 行的垃圾輸出，屬膨脹，不當證據；有效證據為 -row 那筆。

Label: final2-self-tests-wrapper
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/execute-item/script/run-self-tests.ps1 -AssetPath C:/Users/User/.claude/agent-space-rumi/skill/synology-agent-script -TimeoutSec 400
```text
GREEN archive-move-cwd-guard.ps1
GREEN archive-move-dest-config.ps1
GREEN executions-audit.ps1
GREEN get-config-backfills-missing-fields.ps1
RED local-readme-matches-remote-noop-confirmed.ps1: reads outside the repo ('C:\ClaudeCode\tmp\item51-merge-draft\remote-check'); a self-test only reads files committed inside the repo
RED nas-leg-msys-warning.ps1: reads outside the repo ('C:/Program'); a self-test only reads files committed inside the repo
GREEN nas-unreachable-classification.ps1
RED ps1-ascii-and-portability.ps1: reads outside the repo ('C:\\\\Users\\\\[A-Za-z0-9_'); a self-test only reads files committed inside the repo
GREEN readme-describe-manifest-actions.ps1
GREEN readme-shared-config-backend-transport.ps1
GREEN readme-skills-actions-and-delete-archive.ps1
GREEN script-version-v1-3-8.ps1
RED skill-md-seven-classifications.ps1: reads outside the repo ('C:\\\\Users\\\\[A-Za-z0-9_'); a self-test only reads files committed inside the repo
RED synology-git-backend-invariants-reverified.ps1: reads outside the repo ('C:\Users\Synology\.claude\skills\synology-git-backend'); a self-test only reads files committed inside the repo
GREEN upload-ahead-binary-safe.ps1
GREEN upload-ahead-dirty-verified.ps1
GREEN upload-ahead-msys-root-and-commit-body.ps1
RED upload-ahead-publish-chain.ps1: exit code 1: FAIL: describe actions differ from the v1.3.9 list: [describe,skills-drift,skills-sync-folder,skills-add,skills-delete,skills-init,skills-show-config,memory-rea
GREEN upload-base-real-tip.ps1
GREEN upload-guard-wrapper-base-commit.ps1
GREEN wrapper-failure-record-docs.ps1
SELF-TESTS: run=21 green=15 red=6
SELF-TESTS-EXIT: 1
```
exit=1

Label: final2-self-tests-backend
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/execute-item/script/run-self-tests.ps1 -AssetPath C:/Users/User/.claude/agent-space-rumi/skill/synology-git-backend -TimeoutSec 400
```text
GREEN check-remote-sync-paths-and-eol.ps1
GREEN docs-real-upstream-tip.ps1
GREEN fetch-upstream-ref-no-identity-config.ps1
RED fetch-upstream-ref-real-tip.ps1: modified the asset directory (a self-test only reads): ~upload-guard-audit.log, ~publish-tempworktree-audit.log
RED git-queue-fail-detail-v2330.ps1: exit code 1: FAIL: git-queue-sheet.tests failed:   FAIL A1 publish with the queue on succeeds exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index
RED git-queue-sheet-v2320.ps1: exit code 1: FAIL: git-queue-sheet.tests failed:   FAIL A1 publish with the queue on succeeds exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index
GREEN merge-ff-head-verified.ps1
GREEN no-stale-deployment-copy-pointer.ps1
GREEN publish-restore-local-copy.ps1
GREEN realign-main-tree-behavior.ps1
GREEN reclaim-uploads-behavior.ps1
GREEN record-note-result-docs.ps1
RED run-regression-pull-autostash.ps1: exit code 1: PASS  check-remote-sync-paths-and-eol.ps1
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
SELF-TESTS: run=36 green=32 red=4
SELF-TESTS-EXIT: 1
```
exit=1

Label: final2-backend-run-offline
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-space-rumi/skill/synology-git-backend/tests/run-offline.ps1
```text
RED audit-isolation.tests.ps1: exit 1 FAIL A publish -IgnoreNoise exits 0 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-14428.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-50cce672/nas && git commit -F /tmp/sgb-commit-msg-14428.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-50cce672/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-50cce672/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL A sync-upload-ahead -TempWorktree exits 0 === sync-upload-ahead: temp-worktree mode (/tmp/sgb-wt-bf5e8ce8ce02 based on origin/master; NAS main tree not touched; -SkipRebase has no effect) === | === sync-upload-ahead: prechecks passed for 1 file(s); starting scp === | OK upload: docs/b.txt (from C:/Users/User/AppData/Local/Temp/sgb-offline-fx-50cce672/b.txt) | === git status (pre-commit) === | fatal: not a git repository (or any of the parent directories): .git |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-wt-bf5e8ce8ce02. | FAIL: SSH step failed (exit 128): pre-commit status | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-50cce672/nas","branch":null,"action":"sync-upload-ahead","requested_paths":["docs/b.txt"],"commit":null,"published":false,"verified":false,"side_effects":["uploaded docs/b.txt"],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL B explicit -AuditLogPath: exits 0 (no duplicate-parameter error) === git status (pre-commit) === |  | WARNING: -IgnoreNoise set -- proceeding with ONLY the -Paths files; leaving 2 noise path(s) untouched: |   a.txt |   noise.txt | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'c.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-2624.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-50cce672/nas && git commit -F /tmp/sgb-commit-msg-2624.txt -- 'c.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-50cce672/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-50cce672/nas","branch":null,"action":"publish","requested_paths":["c.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"}
SKIP-LIVE branch-sync.tests.ps1
SKIP-LIVE bundle-retire.tests.ps1
GREEN check-asset-shape.tests.ps1
SKIP-LIVE check-remote-sync.tests.ps1
GREEN check-version-and-publish-scope.tests.ps1
RED completed-after-verification.tests.ps1: exit 1 FAIL V1 published but not verified: the commit is on upstream exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'v.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-12860.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-5592b9b2/nas && git commit -F /tmp/sgb-commit-msg-12860.txt -- 'v.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-5592b9b2/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-5592b9b2/nas","branch":null,"action":"publish","requested_paths":["v.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL V1 published true, verified false is not COMPLETED: PARTIAL, exit 3 exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'v.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-12860.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-5592b9b2/nas && git commit -F /tmp/sgb-commit-msg-12860.txt -- 'v.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-5592b9b2/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-5592b9b2/nas","branch":null,"action":"publish","requested_paths":["v.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL V1 code PUBLISHED_UNVERIFIED and safe_next_action names verify-published exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'v.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-12860.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-5592b9b2/nas && git commit -F /tmp/sgb-commit-msg-12860.txt -- 'v.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-5592b9b2/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-5592b9b2/nas","branch":null,"action":"publish","requested_paths":["v.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"}
GREEN dryrun-contract.tests.ps1
RED git-queue-sheet.tests.ps1: exit 1   FAIL A1 publish with the queue on succeeds exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-7460.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-gq-7e8751ba/nas && git commit -F /tmp/sgb-commit-msg-7460.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-gq-7e8751ba/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-gq-7e8751ba/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} |   FAIL A1 one row for our repo, status done, result OK <sha7> raw={"values":[["\u865f\u78bc\u724c","\u6a5f\u5668","repo","\u52d5\u4f5c","\u72c0\u614b","\u9032\u5834\u6642\u9593","\u5fc3\u8df3","\u7d50\u679c","\u6458\u8981","\u7d30\u7bc0","\u6301\u6709\u6642\u9593","\u5de5\u4f5c\u8b58\u5225","\u7248\u672c"],["other:1:aaaa","PC-X","/other/repo","publish","\u6301\u6709","2026-11-30T21:19:51Z","2026-11-30T21:19:51Z",""],["10401-DT-010:7460:51973203","10401-DT-010","/tmp/sgb-offline-gq-7e8751ba/nas","publish","\u5b8c\u6210","2026-11-30T21:19:54Z","2026-11-30T21:19:56Z","FAIL:SSH_FAILED","SSH step failed (exit 128): git commit","","2026-11-30T21:19:55Z","job-x","2.37.0"]]} repo=/tmp/sgb-offline-gq-7e8751ba/nas |   FAIL C0 own row has 13 cells A-M and H stays a short code raw=13 result=FAIL:SSH_FAILED
GREEN hook-version-check.tests.ps1
GREEN identity-config-init.tests.ps1
GREEN identity-defaults.tests.ps1
SKIP-LIVE identity-defaults-live.tests.ps1
GREEN local-path-normalizer.tests.ps1
SKIP-LIVE merge-ff.tests.ps1
GREEN nas-rev-sync.tests.ps1
SKIP-LIVE nas-sync-actions.tests.ps1
RED offline-fixture.tests.ps1: exit 1 FAIL F1 publish exits 0 === git status (pre-commit) === |  | WARNING: -IgnoreNoise set -- proceeding with ONLY the -Paths files; leaving 1 noise path(s) untouched: |   peer.txt | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' '皜祈岫.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-11680.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-0eedc2e2/nas && git commit -F /tmp/sgb-commit-msg-11680.txt -- 'a.txt' '皜祈岫.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-0eedc2e2/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-0eedc2e2/nas","branch":null,"action":"publish","requested_paths":["a.txt","皜祈岫.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL F1 upstream holds a.txt  | FAIL F1 peer.txt is still the only uncommitted entry
RED paths-noise-sidecar.tests.ps1: exit 1 FAIL P3 nas-commit-native with -Paths: COMPLETED, only a.txt published, other.txt not swept in exit=1 === git status (pre-commit) === | FAIL step: git commit | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-d876dfb0/nas.
GREEN permission-hook-call-form.tests.ps1
SKIP-LIVE publish-dir-prefix-nested.tests.ps1
SKIP-LIVE publish-many-paths.tests.ps1
SKIP-LIVE publish-pull-autostash.tests.ps1
SKIP-LIVE publish-staged-deletion.tests.ps1
SKIP-LIVE publish-temp-worktree.tests.ps1
RED push-files-archive-plan.tests.ps1: exit 1 FAIL P1 push-files -Message: COMPLETED, exit 0, published and verified exit=1 === push-files: prechecks passed for 2 file(s); starting scp === | OK write: docs/p1.txt (from C:/Users/User/AppData/Local/Temp/sgb-offline-fx-2598f37b/local/p1.txt) | OK write: docs/sub/p2.txt (from C:/Users/User/AppData/Local/Temp/sgb-offline-fx-2598f37b/local/p2.txt) |  | === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'docs/p1.txt' 'docs/sub/p2.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-14368.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-2598f37b/nas && git commit -F /tmp/sgb-commit-msg-14368.txt -- 'docs/p1.txt' 'docs/sub/p2.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-2598f37b/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-2598f37b/nas","branch":null,"action":"push-files","requested_paths":["docs/p1.txt docs/sub/p2.txt"],"commit":null,"published":false,"verified":false,"side_effects":["uploaded docs/p1.txt","uploaded docs/sub/p2.txt"],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL P1 upstream holds both files in one new commit README.md
SKIP-LIVE read-ref.tests.ps1
SKIP-LIVE realign-main-tree.tests.ps1
SKIP-LIVE rebase-continue.tests.ps1
SKIP-LIVE reclaim-uploads.tests.ps1
GREEN remote-root-normalizer.tests.ps1
SKIP-LIVE remove-prune-and-write-verify.tests.ps1
RED result-contract.tests.ps1: exit 1 FAIL COMPLETED: status COMPLETED, exit 0, published true, commit equals the upstream tip exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-9908.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-ec245ffe/nas && git commit -F /tmp/sgb-commit-msg-9908.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-ec245ffe/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-ec245ffe/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL COMPLETED: action, requested_paths and side_effects are filled  | PASS FAILED last line is JSON with all 12 fields
RED retry-idempotent.tests.ps1: exit 1 FAIL A first publish: COMPLETED, exit 0 exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-16084.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-20dd59ac/nas && git commit -F /tmp/sgb-commit-msg-16084.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-20dd59ac/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-20dd59ac/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL A retry: ALREADY_SYNCED, exit 0 (no false FAILED, does not die at git commit) exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-4364.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-20dd59ac/nas && git commit -F /tmp/sgb-commit-msg-4364.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-20dd59ac/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-20dd59ac/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL A second retry: still ALREADY_SYNCED, counts unchanged
RED retry-paths-state-first.tests.ps1: exit 1 FAIL E setup: publish c.txt COMPLETED exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'c.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-9052.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-abefe651/nas && git commit -F /tmp/sgb-commit-msg-9052.txt -- 'c.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-abefe651/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-abefe651/nas","branch":null,"action":"publish","requested_paths":["c.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL E1 first revert-and-sync: COMPLETED, exit 0, published, verified exit=1 === commits to revert (newest first) === | 4263dff55862a471b3842aecbf6702919b8a4e18 |  | === git revert (newest first) === | error: your local changes would be overwritten by revert. | hint: commit your changes or stash them to proceed. | fatal: revert failed | FAIL step: revert 4263dff55862a471b3842aecbf6702919b8a4e18 | Remote command: cd /tmp/sgb-offline-fx-abefe651/nas && git revert --no-edit 4263dff55862a471b3842aecbf6702919b8a4e18 | FAIL: SSH step failed (exit 128): revert 4263dff55862a471b3842aecbf6702919b8a4e18 | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-abefe651/nas","branch":null,"action":"revert-and-sync","requested_paths":[],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL E2 retry: ALREADY_SYNCED, exit 0 (the revert already exists; it is not reverted again) exit=1 === commits to revert (newest first) === | 4263dff55862a471b3842aecbf6702919b8a4e18 |  | === git revert (newest first) === | error: your local changes would be overwritten by revert. | hint: commit your changes or stash them to proceed. | fatal: revert failed | FAIL step: revert 4263dff55862a471b3842aecbf6702919b8a4e18 | Remote command: cd /tmp/sgb-offline-fx-abefe651/nas && git revert --no-edit 4263dff55862a471b3842aecbf6702919b8a4e18 | FAIL: SSH step failed (exit 128): revert 4263dff55862a471b3842aecbf6702919b8a4e18 | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-abefe651/nas","branch":null,"action":"revert-and-sync","requested_paths":[],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"}
SKIP-LIVE sidecar-free-upload.tests.ps1
SKIP-LIVE snapshot-archive.tests.ps1
GREEN check-sgb-spec.tests.ps1
RED ssh-failclosed.tests.ps1: exit 1 PASS L1 every ssh fails: FAILED SSH_UNREACHABLE, exit 1 | PASS L2 only the lock script fails: FAILED SSH_UNREACHABLE, exit 1, not LOCK_TIMEOUT | PASS B1 hash probe fails: FAILED SSH_UNREACHABLE, exit 1 (not treated as "remote file absent")
GREEN stash-actions.tests.ps1
GREEN sync-local-clone-record-note.tests.ps1
RED two-hop-failure.tests.ps1: exit 1 FAIL publish status PARTIAL (not COMPLETED, not FAILED), exit 3 exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-12544.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-48d3bb4f/nas && git commit -F /tmp/sgb-commit-msg-12544.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-48d3bb4f/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-48d3bb4f/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL publish hop 1 kept (NAS HEAD is the commit field), hop 2 failed (upstream tip unchanged) commit= nas=70ac5a75212e1c36a801d13db5c46fd85c253165 | FAIL publish the rejected push is stated in the output
SKIP-LIVE upload-guard.tests.ps1
RED verify-nasrev.tests.ps1: exit 1 FAIL V1 setup: publish COMPLETED and upstream has the commit exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-14468.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-5c4cc78e/nas && git commit -F /tmp/sgb-commit-msg-14468.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-5c4cc78e/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-5c4cc78e/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | PASS V2 NAS on branch side, no -BranchName (upstream has no branch side): fails closed, never OK | FAIL V3 setup: temp-worktree push landed on upstream, NAS main tree HEAD did not move exit=1 === sync-upload-ahead: temp-worktree mode (/tmp/sgb-wt-5d05036cb123 based on origin/master; NAS main tree not touched; -SkipRebase has no effect) === | === sync-upload-ahead: prechecks passed for 1 file(s); starting scp === | OK upload: tw.txt (from C:\Users\User\AppData\Local\Temp\sgb-offline-fx-5c4cc78e\local\tw.txt) | === git status (pre-commit) === | fatal: not a git repository (or any of the parent directories): .git |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-wt-5d05036cb123. | FAIL: SSH step failed (exit 128): pre-commit status | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-5c4cc78e/nas","branch":null,"action":"sync-upload-ahead","requested_paths":["tw.txt"],"commit":null,"published":false,"verified":false,"side_effects":["uploaded tw.txt"],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"}
OFFLINE-TESTS: run=25 green=13 red=12 skipped-live=19
OFFLINE-TESTS-EXIT: 1
```
exit=1

Label: final2-check-references
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/project-run/script/check-references.ps1 -RepoRoot C:/Users/User/.claude/agent-space-rumi -Paths skill/synology-git-backend/synology-git-backend.ps1,skill/synology-git-backend/git-queue-sheet.ps1,skill/synology-agent-script/script/synology-agent-script.ps1,skill/synology-agent-script/SKILL.md
```text
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/auto-project-run.md: - 由沒參與本輪改動、唯讀的 fresh subagent 回答，只給位置（simply-check 的 `SKILL.md`、targets、sources），不給說明；一個 subagent 可一次答多個 item，每個 item 一行答案。主 session 不自己回答，答案行原樣帶到 review-8。
commands/auto-project-run.md: 跑 `python3 skill/auto-project-run/script/list_runnable.py <專案根目錄> [--base <資料夾>]`，它依共用「item 內的交接段」的定義逐項判定（輸出格式見 `skill/auto-project-run/SKILL.md`）。處理過的 item 會因封存或新增 `- [ ]` 待裁決而不再列入。`RUNNABLE-COUNT 0` 就跳到 run-8。輸出最後一行 `NEXT:` 直接寫出下一步：有可跑的 item 時是排在最前面的 `RUNNABLE` 路徑，沒有時是 `run-8`；照這一行接著做就是下一步（2026-10-30 使用者裁示「先改機制／提案 1 照你說的方式修改」，原文見 `skill/auto-project-run/USER-PROMPT.md`）。
commands/memory-consolidate.md: | SKILL | 描述「做某件事該怎麼做／要避開什麼」，且有對應的現有 SKILL（掃 `~/.claude/skills/*/SKILL.md` 與 agent-space-rumi、agent-framework 的 `skill/`） | 併入該 SKILL 的 SKILL.md；慣例見 `asset-set` SKILL（規則放 SKILL.md、累積的踩雷放 wiki） |
commands/sgb-spec-gate.md:    Baseline mode: add `-BaselineFile "<skill-root>\tests\spec-gate\baseline-subjects.txt"`. The script then prints `NEW <check-id> <subject>` for a violation the baseline does not list and `STALE <check-id> <subject>` for a baseline entry that no longer occurs; exit 3 = NEW, exit 4 = STALE only, exit 1 = only baselined violations remain, exit 0 = none remain, exit 2 = usage error. Run it with the baseline before publishing any change to `synology-git-backend.ps1`; the baseline file may only shrink.
skill/git-fix/SKILL.md: NAS access goes only through `synology-git-backend.ps1` (`~/.claude/skills/synology-git-backend`, `-RemoteRoot /home/jenkins/<repo>`) and the `synology-agent-script` wrapper (Git Bash: `MSYS_NO_PATHCONV=1`); never a native `ssh` command on the NAS. When an action this procedure needs is missing, stop, record an item in synology-agent-script-maintain and add the action; do not work around it by hand. Local clones live under `~/.claude/<repo>`.
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - 完整 hook 邏輯、I/O 契約、CLI 參數判準、目錄結構、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/SKILL.md: **Migration background** (v1.6.0): before v1.5.4 this section had a built-in Script Gateway SOP + an "add a rule vs. wrap a script" decision table. On 2026-08-02 a diagnostic pass over the exec-log's 384 entries and 14 `[NO RULE]` entries found **zero candidates matching "dynamic -> wrap in script"** -- every dynamic pattern had already been pre-processed by asset-governance into a `.ps1`/`.exe` asset (`synology-git-backend.ps1`, `asset-governance-workflow.ps1`, `claude-allow-click.exe`, ...). What was left on the permission-lifecycle side was either "already a script but without blanket-rule coverage" or a "fixed CLI" -- both just need a rule added, so 你's provisions had no remaining use. Moving the section out lets each asset own a single responsibility.
skill/permission-lifecycle/SKILL.md: | (a) Raw ssh git write against `git.synology.inc` (`rumilu/claude-skills`) | `ssh` + `git.synology.inc` (quote-stripped scan) **and** `rumilu` + `commit\|push\|receive-pack` (raw, unstripped command) | Use `synology-git-backend.ps1 -Action write` / `push-files` instead -- raw ssh writes bypass its taxonomy check, stale-baseline guard, and mutex-lock atomicity. (The existing git-guard hook deliberately exempts `rumilu/` per Q2; this is a separate, narrower rule, not a modification of that one.) |
skill/permission-lifecycle/SKILL.md: **Rule (b) standing exemption (v1.22.0, user ruling 2026-10-16)**: a `synology-git-backend.ps1` call whose `-RemoteRoot` is `/home/jenkins/agent-workspace` or `/home/jenkins/agent-space-rumi` may carry `-Force` without the in-chat keyword (`Test-StandingForceAuth`, repo list `$StandingForceRepos` in the hook). It applies only when `-Force` occurs exactly once in the whole command, inside the backend call's own segment (the text after the script token, cut at `;`, `|`, `&&` or a newline), and that segment has exactly one `-RemoteRoot` naming an allowed repo; any other shape falls back to the keyword check. Each pass appends one `whitelist-log.jsonl` entry with `whitelistReason` `synology-git-backend-standing-auth`, so `whitelist-log-groups` shows how often it fires. The agent still checks the baseline criterion (remote head == local parent and remote file hashes == parent blobs) before using `-Force`; the exemption only removes the per-publish keyword turn. Other repos (agent-framework, agent-knowledge, ...) keep the keyword requirement.
skill/permission-lifecycle/archive/v1.1.0/README.md: 2. 依 SKILL.md 的「C. 稽核流程」步驟執行
skill/permission-lifecycle/archive/v1.2.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.2.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.2.1/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.2.1/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.3.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.3.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.6.2/README.md: > v1.6.0 起原「Script Gateway」子系統（把重複操作包成 script）遷出至 [[asset-governance]] create-flow——那才是資產化的自然發生地。SKILL.md §A 保留為 pointer。
skill/permission-lifecycle/archive/v1.6.2/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.6.2/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.6.2/SKILL.md: **遷出背景**（v1.6.0）：v1.5.4 前本節內建 Script Gateway SOP + 「加 rule vs 包 script」判準表。2026-08-02 診斷 exec-log 384 筆、`[NO RULE]` 14 條，**符合「動態→包 script」的候選為零**——所有動態 pattern 都已被 asset-governance 前置處理成 `.ps1`／`.exe` 資產（`synology-git-backend.ps1`、`asset-governance-workflow.ps1`、`claude-allow-click.exe` …），permission-lifecycle 這頭剩下的都是「已是 script 但沒 blanket rule 覆蓋」或「固定 CLI」，加 rule 即可，§A 條文無用武之地。條文遷出讓職責回歸單一。
skill/permission-lifecycle/archive/v1.7.0/README.md: > v1.6.0 起原「Script Gateway」子系統（把重複操作包成 script）遷出至 [[asset-governance]] create-flow——那才是資產化的自然發生地。SKILL.md §A 保留為 pointer。
skill/permission-lifecycle/archive/v1.7.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.7.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.7.0/SKILL.md: **遷出背景**（v1.6.0）：v1.5.4 前本節內建 Script Gateway SOP + 「加 rule vs 包 script」判準表。2026-08-02 診斷 exec-log 384 筆、`[NO RULE]` 14 條，**符合「動態→包 script」的候選為零**——所有動態 pattern 都已被 asset-governance 前置處理成 `.ps1`／`.exe` 資產（`synology-git-backend.ps1`、`asset-governance-workflow.ps1`、`claude-allow-click.exe` …），permission-lifecycle 這頭剩下的都是「已是 script 但沒 blanket rule 覆蓋」或「固定 CLI」，加 rule 即可，§A 條文無用武之地。條文遷出讓職責回歸單一。
skill/synology-agent-script/README.md: - skills-delete performs the asset-set-mandated archive flow (remote tar.gz to 08-archive/skill/, original path removed, committed, pushed) through synology-git-backend.ps1's `write` (archive upload, independent call) + `remove-commit` (original path removal and commit+push, atomic within a single remote-lock hold) actions -- see SKILL.md "skills-delete implementation note" for why write stays a separate call and what the prior three-step (write/remove/publish) design's failure gap was
skill/synology-agent-script/README.md: - All actions share a single config file; synology-git-backend.ps1 handles SSH transport
skill/synology-agent-script/README.md: - skills-delete performs the asset-set-mandated archive flow (remote tar.gz to 08-archive/skill/, original path removed, committed, pushed) through synology-git-backend.ps1's `write` (archive upload, independent call) + `remove-commit` (original path removal and commit+push, atomic within a single remote-lock hold) actions -- see SKILL.md "skills-delete implementation note" for why write stays a separate call and what the prior three-step (write/remove/publish) design's failure gap was
skill/synology-agent-script/SKILL.md: description: Unified agent CLI for general local file operations on this machine (skills-* / memory-* / archive-move / guarded-replace / git-sync-* actions). Split out of synology-git-tools -- git-* and todo-* responsibilities live elsewhere (synology-git-backend.ps1 directly, or script-steward.ps1). Boundary: this script owns local file manipulation and plain (non-git) file transfer to NAS shares, plus the local-clone-vs-NAS sync orchestration (git-sync-*) that calls into the backend for its NAS-side leg; synology-git-backend.ps1 owns the git/ssh-backed mutations themselves. The two collaborate (e.g. skills-delete and git-sync-* both call into the backend) but don't duplicate each other's scope.
skill/synology-agent-script/SKILL.md: a plain UNC network-share path -- no git/ssh, no synology-git-backend.ps1
skill/synology-agent-script/SKILL.md: asset's boundary (synology-git-backend.ps1 owns anything that needs a
skill/synology-agent-script/SKILL.md: the original path, commit, push) through `synology-git-backend.ps1`'s
skill/synology-agent-script/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-agent-script.ps1` and its actions below; this SKILL.md is the entry map, not the runtime.
skill/synology-agent-script/SKILL.md: All actions are invoked via `synology-agent-script.ps1 -Action <name>`.
skill/synology-git-backend/README.md: - 這是 script 資產（class: script），主體是 `synology-git-backend.ps1`，透過 SSH 對 Jenkins host 上的 git working tree 做遠端 git 操作，服務 `asset-storage-path` SKILL 的 synology-git backend 契約
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` 提供 42 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree / reclaim-uploads / branch-heads / push-branch / snapshot-backup / archive-branch / bundle-branch / retire-branch / queue-hold / queue-release / sync-local-clone / record-note / stash-list / stash-show / stash-drop），寫入類動作全部帶 baseline-guard（`remove`/`remove-commit`/`nas-commit-native` 除外——刪除操作、以及直接 commit 既有 dirty 內容的操作，沒有單一「新內容」blob 可比對雜湊，語意由 SKILL.md 定義）
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.37.0（v2.37.0：新增 `init-identity-config`，本機建立 backend 自己的身分設定檔，已存在不覆蓋；）v2.36.0（v2.36.0：`record-note` 新增 `-Result FAIL:<CODE>`，失敗寫成 `FAIL:<CODE>` 列、不給時仍是 NOTE，其他值一律 ARGUMENT_INVALID 不寫列，表不可用時進 backlog 結果不變；）v2.35.0（v2.35.0：新增唯讀 `stash-list`／`stash-show` 與受保護的 `stash-drop`；`stash-show` 逐檔比對 stash（含 `stash^3` 未追蹤檔）與 NAS 工作樹、上游 tip，新內容相同或刪除型已不存在就算已存在，輸出每檔 `present` 與整份 `all_present`；`stash-drop -Ref <完整 sha>` 重新比對，只有 `all_present` 為 true 才丟，其餘 BLOCKED 不動 stash；）v2.34.0（v2.34.0：新增 `sync-local-clone`（realign → 驗證發布 sha 在 origin/master → 建 backup branch → 才 reset 本機 clone，任一步失敗不動 clone 並寫「git 排隊」表）與 `record-note`（`-Summary`／`-Detail` 寫一列 NOTE，密碼類字串先遮掉），測試 `tests/sync-local-clone-record-note.tests.ps1`；v2.33.0：git 排隊分頁加 I..M 欄，見下方 v2.33.0 條；v2.32.0：新增 git 排隊試算表（`git-queue-sheet.ps1`，見下一條）與 `queue-hold`／`queue-release` 兩個動作，測試 `tests/git-queue-sheet.tests.ps1`、`tests/self/git-queue-sheet-v2320.ps1`；v2.31.0：新增 `bundle-branch`（把 NAS 分支存成可還原驗證過的 git bundle 到 `/home/jenkins/git-bundles/<repo>/`）與 `retire-branch`（不 force、tip 必須吻合，在上游與 NAS 一起刪分支）；測試 `tests/bundle-retire.tests.ps1`；v2.30.0：新增 `snapshot-backup`（把 NAS 工作樹未 commit 的內容以暫存 index 備份成 `backup/pre-sync-<ts>` 分支並推上游驗證，`-Align` 另存 tar 後把工作樹清乾淨）與 `archive-branch`（不會 merge 的分支在 NAS 與上游改名為 `archive/<b>`，驗證後才刪舊名，內容不丟）；git-fix 不再需要原生 ssh；測試 `tests/snapshot-archive.tests.ps1`；v2.29.0：新增唯讀 `branch-heads`（列出 NAS 工作樹與上游的 `refs/heads`）與 `push-branch`（不 force，把指定分支在 NAS 與上游補成同一個 SHA，分歧、缺漏、被 secret scanner 擋都失敗且不動兩邊）；測試 `tests/branch-sync.tests.ps1`；v2.28.0：新增 `reclaim-uploads`——`push-files` 留在 NAS 主樹的自己的殘留，僅在工作副本與呼叫端本機檔逐位元相同時才還原／移除，任何一條無法證明是自己的就整批 BLOCKED 不動；測試 `tests/self/reclaim-uploads-behavior.ps1`、`tests/reclaim-uploads.tests.ps1`；v2.27.0：新增 `realign-main-tree`——分歧的 NAS 主工作樹，逐 commit 逐檔證明本地獨有 commit 的內容上游已有同一份 blob 才對齊到上游 tip，否則停下並列出差異，測試 `tests/self/realign-main-tree-behavior.ps1`、`tests/realign-main-tree.tests.ps1`；v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` 提供 42 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree / reclaim-uploads / branch-heads / push-branch / snapshot-backup / archive-branch / bundle-branch / retire-branch / queue-hold / queue-release / sync-local-clone / record-note / stash-list / stash-show / stash-drop），寫入類動作全部帶 baseline-guard（`remove`/`remove-commit`/`nas-commit-native` 除外——刪除操作、以及直接 commit 既有 dirty 內容的操作，沒有單一「新內容」blob 可比對雜湊，語意由 SKILL.md 定義）
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.37.0（v2.37.0：新增 `init-identity-config`，本機建立 backend 自己的身分設定檔，已存在不覆蓋；）v2.36.0（v2.36.0：`record-note` 新增 `-Result FAIL:<CODE>`，失敗寫成 `FAIL:<CODE>` 列、不給時仍是 NOTE，其他值一律 ARGUMENT_INVALID 不寫列，表不可用時進 backlog 結果不變；）v2.35.0（v2.35.0：新增唯讀 `stash-list`／`stash-show` 與受保護的 `stash-drop`；`stash-show` 逐檔比對 stash（含 `stash^3` 未追蹤檔）與 NAS 工作樹、上游 tip，新內容相同或刪除型已不存在就算已存在，輸出每檔 `present` 與整份 `all_present`；`stash-drop -Ref <完整 sha>` 重新比對，只有 `all_present` 為 true 才丟，其餘 BLOCKED 不動 stash；）v2.34.0（v2.34.0：新增 `sync-local-clone`（realign → 驗證發布 sha 在 origin/master → 建 backup branch → 才 reset 本機 clone，任一步失敗不動 clone 並寫「git 排隊」表）與 `record-note`（`-Summary`／`-Detail` 寫一列 NOTE，密碼類字串先遮掉），測試 `tests/sync-local-clone-record-note.tests.ps1`；v2.33.0：git 排隊分頁加 I..M 欄，見下方 v2.33.0 條；v2.32.0：新增 git 排隊試算表（`git-queue-sheet.ps1`，見下一條）與 `queue-hold`／`queue-release` 兩個動作，測試 `tests/git-queue-sheet.tests.ps1`、`tests/self/git-queue-sheet-v2320.ps1`；v2.31.0：新增 `bundle-branch`（把 NAS 分支存成可還原驗證過的 git bundle 到 `/home/jenkins/git-bundles/<repo>/`）與 `retire-branch`（不 force、tip 必須吻合，在上游與 NAS 一起刪分支）；測試 `tests/bundle-retire.tests.ps1`；v2.30.0：新增 `snapshot-backup`（把 NAS 工作樹未 commit 的內容以暫存 index 備份成 `backup/pre-sync-<ts>` 分支並推上游驗證，`-Align` 另存 tar 後把工作樹清乾淨）與 `archive-branch`（不會 merge 的分支在 NAS 與上游改名為 `archive/<b>`，驗證後才刪舊名，內容不丟）；git-fix 不再需要原生 ssh；測試 `tests/snapshot-archive.tests.ps1`；v2.29.0：新增唯讀 `branch-heads`（列出 NAS 工作樹與上游的 `refs/heads`）與 `push-branch`（不 force，把指定分支在 NAS 與上游補成同一個 SHA，分歧、缺漏、被 secret scanner 擋都失敗且不動兩邊）；測試 `tests/branch-sync.tests.ps1`；v2.28.0：新增 `reclaim-uploads`——`push-files` 留在 NAS 主樹的自己的殘留，僅在工作副本與呼叫端本機檔逐位元相同時才還原／移除，任何一條無法證明是自己的就整批 BLOCKED 不動；測試 `tests/self/reclaim-uploads-behavior.ps1`、`tests/reclaim-uploads.tests.ps1`；v2.27.0：新增 `realign-main-tree`——分歧的 NAS 主工作樹，逐 commit 逐檔證明本地獨有 commit 的內容上游已有同一份 blob 才對齊到上游 tip，否則停下並列出差異，測試 `tests/self/realign-main-tree-behavior.ps1`、`tests/realign-main-tree.tests.ps1`；v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/README.md: - MEMORY `[[reference-asset-storage-path-synology-git-backend-script]]` 是本機安裝路徑的權威來源；原本記載在此的兩筆舊 MEMORY slug 經 2026-10-02 全文搜尋確認已不存在、已從 SKILL.md 的 Related MEMORY slugs 表移除（細節見 SKILL.md 同表下方附註）；呼叫慣例請見本檔下方「呼叫慣例與已知陷阱」一節
skill/synology-git-backend/README.md: - Action 選擇與阻擋處理（SPEC 第 4 節；表格與完整規則在 SKILL.md「Action selection」）：單檔更新用 `write`、單檔上傳＋提交＋發布用 `write-commit`、單路徑刪除並發布用 `remove-commit`、多檔批次發布用 `push-files`、多檔上傳 NAS 成單一 commit 用 `sync-upload-ahead`、提交遠端既有的指定路徑用 `publish -Paths`、驗證第二跳用 `verify-published`、檢查 NAS 工作樹用 `nas-rev-sync`；範圍外 dirty files 預設停止，`-IgnoreNoise` 與 `-Force` 是不同的旗標、都不是一般故障排除手段，失敗時只照結果的 `safe_next_action` 做下一步，不改用 `-Force`、盲目重試、換 action 或加寬 allow rule；呼叫端只在結果 `published: true` 且 `verified: true`、並且 `verify-published`（NAS 工作樹用 `nas-rev-sync`）通過後才可回報任務完成；後端結果的 `status: COMPLETED` 是 action status（該 action 自己的步驟做完），不是呼叫端的 completion claim：`COMPLETED` 且 `published: false` 表示什麼都沒發布（dry-run rehearsal、`merge-ff`、`write` 等），push 後探測未確認上游 tip 則回 `PARTIAL` / `PUBLISHED_UNVERIFIED`；`-Force` 只跳過三個拒絕（`.basehash` 基準檢查、`move` 目的地已存在、`archive-plan` 同日碰撞），不豁免 upload-guard
skill/synology-git-backend/README.md: - Git Bash 呼叫本工具不需要 `export MSYS_NO_PATHCONV=1`／`MSYS2_ARG_CONV_EXCL='*'` 前綴（SKILL.md「呼叫慣例」）：`-RemoteRoot` 被 MSYS 改寫時由 `Resolve-RemoteRoot` 自動還原（v2.13.1+），本機路徑參數 `-LocalFile`/`-MessageFile`/`-SshKey`/`-FileMapFile`/`-AuditLogPath` 若收到 `/c/...` 由 `Resolve-LocalPath` 自動轉成 `C:\...`（v2.13.2+）；只有 `/tmp` 開頭的 `-RemoteRoot` 要寫成 `//tmp/...`
skill/synology-git-backend/SKILL.md: description: PowerShell script asset -- synology-git backend for asset-storage-path. Main entry is `synology-git-backend.ps1`; SKILL.md documents capabilities.
skill/synology-git-backend/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-git-backend.ps1` and its 42 contract actions; this SKILL.md is the entry map, not the runtime.
skill/synology-git-backend/SKILL.md: $backend = Join-Path $env:USERPROFILE '.claude\skills\synology-git-backend\synology-git-backend.ps1'
skill/synology-git-backend/SKILL.md: powershell -NoProfile -File "<home>\.claude\skills\synology-git-backend\synology-git-backend.ps1" -Action <action> -RemoteRoot <repo-abs-path> ...
skill/synology-git-backend/SKILL.md: Why: the permission allow rules match the command prefix `powershell -NoProfile -File *synology-git-backend.ps1*` (and the same with `-ExecutionPolicy Bypass`). Only the direct `-File` shape matches; every wrapped shape misses the rule and prompts. Never answer a prompt storm by adding a broad allow rule for the wrapped shapes (`powershell -Command *`, `export *`, `cd * && git *`) -- that would allow arbitrary commands; fix the call shape instead.
skill/synology-git-backend/SKILL.md: Rule: before any change to `synology-git-backend.ps1` is published, run the script with the baseline file; the run must show neither NEW nor STALE. When a change fixes a baselined violation, remove its lines from `baseline-subjects.txt` in the same change (the baseline may only shrink; never add a line to hide a new violation, fix the backend instead). `tests/self/synology-git-backend-spec-gate-no-new.ps1` enforces this through `run-self-tests.ps1`: it fails on exit 2, 3 or 4.
skill/synology-git-backend/SKILL.md: - **Git queue sheet and `queue-hold` / `queue-release` actions (v2.32.0, NEW)** -- `git-queue-sheet.ps1` keeps one row per publish in a Synology Office sheet tab (columns: token, machine, repo, action, status, entered, heartbeat, result; times UTC). Every mutating action that takes the NAS lock (not `-DryRun`, not `fetch-upstream-ref`) enters the queue first: FIFO per repo, rows of other repos never block; a same-repo row ahead whose heartbeat is older than 600 s is marked stale (`STALE_TAKEOVER:<token>`) and skipped; the heartbeat is refreshed at most once per 60 s while waiting or holding; waiting past `-LockTimeoutSec` ends `LOCK_TIMEOUT` naming the row ahead. On exit the row is closed done with a result: `OK <sha7>`, `FAIL:<code>`, `LOCK_TIMEOUT:<holder>` or `OTHER:<status> <code>`, plus any of `CUT_IN:<lock owner>` (NAS lock held outside the queue), `PUSHED_UNDER:<sha7 author>` (upstream moved under a stale base), `ROW_LOST`, `ROW_CHANGED:<old>`, `STOLEN:<who>`. If the sheet cannot be read or written, one `WARN: git queue sheet unavailable ... SHEET_DOWN` line is printed, the action goes on with the NAS lock only, and the result is kept in a local backlog file that the next working call appends as a done row. `queue-hold` prints `QUEUE_TOKEN <token>` and keeps the row held across several calls (pass `-QueueToken <token>` to each; `queue-hold -QueueToken` refreshes the heartbeat); `queue-release -QueueToken <token>` closes it. Environment: `SGB_QUEUE=off` disables the queue (queue actions answer `QUEUE_OFF`), `SGB_QUEUE_SHEET` / `SGB_QUEUE_TAB` / `SGB_QUEUE_CLI` select the sheet, tab and CLI, `SGB_QUEUE_POLL_SEC` / `SGB_QUEUE_BACKLOG` tune polling and the backlog path; `SGB_QUEUE_FAKE_FILE` / `SGB_QUEUE_FAKE_FAIL` are test hooks, and the offline fixture keeps the queue off unless a test sets one of them. Known limit: rows are read from row 1 of the tab (header in row 1). Tests: `tests/git-queue-sheet.tests.ps1` (offline) and `tests/self/git-queue-sheet-v2320.ps1`.
skill/synology-git-backend/SKILL.md: description: PowerShell script asset -- synology-git backend for asset-storage-path. Main entry is `synology-git-backend.ps1`; SKILL.md documents capabilities.
skill/synology-git-backend/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-git-backend.ps1` and its 42 contract actions; this SKILL.md is the entry map, not the runtime.
skill/synology-git-backend/SKILL.md: This script always lives alongside this SKILL.md under `.claude\skills\synology-git-backend\`; resolve it relative to `$env:USERPROFILE` rather than hand-typing an absolute path -- that way it keeps working across machines and accounts, and across future relocations.
REFERENCED-FILES:
commands/auto-project-run.md
commands/memory-consolidate.md
commands/sgb-spec-gate.md
skill/git-fix/SKILL.md
skill/permission-lifecycle/archive/v1.1.0/README.md
skill/permission-lifecycle/archive/v1.2.0/README.md
skill/permission-lifecycle/archive/v1.2.1/README.md
skill/permission-lifecycle/archive/v1.3.0/README.md
skill/permission-lifecycle/archive/v1.6.2/README.md
skill/permission-lifecycle/archive/v1.6.2/SKILL.md
skill/permission-lifecycle/archive/v1.7.0/README.md
skill/permission-lifecycle/archive/v1.7.0/SKILL.md
skill/permission-lifecycle/README.md
skill/permission-lifecycle/SKILL.md
skill/synology-agent-script/README.md
skill/synology-agent-script/SKILL.md
skill/synology-git-backend/README.md
skill/synology-git-backend/SKILL.md
CHECK-REFERENCES: exit=0 paths=4 files=18
```
exit=0

Label: final3-fetch-upstream-ref-real-tip
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-space-rumi/skill/synology-git-backend/tests/self/fetch-upstream-ref-real-tip.ps1
```text
GREEN: fetch-upstream-ref compares the main-tree tip with the real upstream tip (equal OK, lagging, ahead, unobtainable, race, origin detection, wiring)
```
exit=0





- 2026-12-01 gate-qa 第二輪 qa-21 no 後返工：只改版本斷言（五個測試檔還原精確版本）。新紀錄標籤：final2-self-tests-wrapper（6 baseline 紅）、final2-self-tests-backend（4 紅，多出的 fetch-upstream-ref-real-tip 是並行執行寫入 audit log 的暫時紅）、final3-fetch-upstream-ref-real-tip（單獨重跑 exit 0）、final2-backend-run-offline（12 baseline 紅）、final2-check-references（exit 0）。
- 2026-12-01 gate-qa 第三輪 PASS（record-gate-round 已記錄）。note 處理：(1) 其餘五種 pre-check 只有靜態證據：Contract 準則 5 以 Stop-UploadPrecheck 單一入口涵蓋，不另開項；(2) fetch 失敗與 git show 失敗兩處 throw 未寫佇列頁：同類缺口，另開 item；(3) 額外的 fetch-upstream-ref-real-tip 紅是並行執行暫時紅，單獨重跑 exit 0，不是產品缺陷，不開項；(4) item 第154與156行基線數字不一致，以156為準，不開項；(5) 版本正則未跳脫點號僅外觀問題，不開項；(6) STATE.md 摘要字樣過時，closeout 時隨列移動，不開項；(7) COMPLETE 行只在 item 的 _audit.log，屬現行機制，不開項；(8) C:/tmp/qa15check 在 repo 外，留置。
- PROJECT-RUN-MARK: end kind=DONE at=2026-12-01T05:39:49+08:00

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

Dispatch issued for round 1.

### Contract review round 1

```text
contract-review-1 | yes | evidence: item.md 使用者原話對照表 | deviation:
contract-review-2 | no | evidence: item.md 驗收標準 12 | deviation: 範圍終點 ea5248b0 不是取自 State Tracker 分支表，State Tracker 沒有 commit 欄
contract-review-3 | yes | evidence: item.md 驗收標準 10-14 | deviation:
```

Verdict: CONTINUE (round 1, no on question 2)
Script output (exit 1): CONTINUE: round 1, no on question 2; amend the Contract (SKILL section 15 point 6), run check-contract-ready.ps1, commit, then -Dispatch for a new fresh reviewer

Dispatch issued for round 2.

### Contract review round 2

```text
contract-review-1 | yes | evidence: item.md 使用者原話段與對照表第 1-10 列 | deviation:
contract-review-2 | yes | evidence: item.md 驗收標準 1-14，標準 12 終點取自 State Tracker 分支表 | deviation:
contract-review-3 | yes | evidence: item.md 驗收標準 10-14 | deviation:
```

Verdict: PASS (round 2, all three questions yes)
Script output (exit 0): PASS: round 2, all three questions yes; the Contract is fixed for the run
Contract hash at PASS: e6898c515f0e318a

Dispatch issued for round 1.

### Contract review round 1

```text
contract-review-1 | yes | evidence: item.md 6-13, 27-32 (user sentences) against the 10-row table at item.md 130-141; every row points to criteria or is marked out of scope with a reason (rows 3, 5, 10) | deviation:
contract-review-2 | yes | evidence: item.md 113-126 (criteria 1 to 14); each criterion is the result of a named test or script (GREEN or exit code), and the criteria contain no stored count; git diff name-only cc37b5e6..ea5248b0 lists only paths under the three allowed directories, so criterion 12 decides; item.md 149 (check-contract-ready GREEN) | deviation:
contract-review-3 | yes | evidence: item.md 113-126; judgment criteria 10 to 14 each name the file, command output or Session Log record to read and what counts as yes | deviation:
```

Verdict: PASS (round 1, all three questions yes)
Script output (exit 0): PASS: round 1, all three questions yes; the Contract is fixed for the run
Contract hash at PASS: d83f9427702a525c

## 本地佇列

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120/item.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-1 | `delegate/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-1/out/` | 已回收 |
| todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-2 | `delegate/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-2/out/` | 已回收 |

## Final check log

### Final check round 1

```text
qa-15.1 | yes | evidence: item.md Session Log label backend-record-note-tests-green, line 602 "ok R1 -Result FAIL:<CODE> exits 0, one row with H = the value, I/J as given", ending "all ok", exit=0 (runtime, as recorded) | deviation:
qa-15.2 | yes | evidence: item.md lines 588-593, N1 to N6 all "ok" in the same GREEN run, exit=0 (runtime, as recorded) | deviation:
qa-15.3 | yes | evidence: item.md lines 603-608, R2 for 'OK abc1234', 'NOTE', 'fail:x', 'FAIL:', 'FAIL:lower' and 'FAIL:A B', each "BLOCKED ARGUMENT_INVALID, exit non-zero, no row" (runtime, as recorded) | deviation:
qa-15.4 | yes | evidence: item.md line 609, "ok R3 sheet down: -Result row goes to the backlog with the FAIL:<CODE> result, not NOTE" (runtime, as recorded) | deviation:
qa-15.5 | no | evidence: skill/synology-agent-script/tests/git-sync-upload-ahead.tests.ps1:1176-1193 and skill/synology-agent-script/script/synology-agent-script.ps1:277-281,1100,1105,1273,1276 (static) | deviation: The test covers only one pre-check kind, merge-ff refused (MAIN_TREE_NOT_FAST_FORWARDED), with no per-kind scenario for the other five. It never asserts Summary or Detail content. Stop-UploadPrecheck passes only $Message as Detail. For DIVERGED_DIRTY_WORKTREE and DIVERGED_REBASE_CONFLICT that message has no commit sha, and the conflicting file is not listed in the rebase-conflict case.
qa-15.6 | no | evidence: skill/synology-agent-script/script/synology-agent-script.ps1:1354 and item.md lines 711 and 721 (static plus recorded output) | deviation: Detail is $result.message, which carries the published sha, dirty files and unpublished commits but not the branch. The dirty-worktree message at item.md:711 contains no branch name, and the branch appears only in Summary. The tests at tests/git-sync-upload-ahead.tests.ps1:1196-1220 cover only main-tree-not-fast-forwarded and dirty-worktree, and assert the code, JSON and exit code but not Summary or Detail.
qa-15.7 | no | evidence: skill/synology-agent-script/tests/git-sync-upload-ahead.tests.ps1:1222-1230 and skill/synology-agent-script/tests/fixtures/stub-backend-chain.ps1 (the only GSUA_STUB_* switches are MERGEFF_FAIL and RECORD_FAIL) | deviation: The success-path scenario asserts 0 record-note calls. No scenario makes the stub backend's sync-upload-ahead call fail and then asserts 0 record-note calls. The backend failure path appears only as a comment on line 1222.
qa-15.8 | yes | evidence: skill/synology-agent-script/tests/git-sync-upload-ahead.tests.ps1:1232-1241 (assertions on JSON unchanged, exit 1 and the WARNING line); item.md line 779 "[PASS] git-sync-upload-ahead ($Only=all)", exit=0 | deviation:
qa-15.9 | yes | evidence: skill/synology-agent-script/SKILL.md:292-302 (the rule: FAIL:<CODE> for failed handling, never only NOTE, success stays NOTE); item.md line 314 "GREEN wrapper-failure-record-docs.ps1" via run-self-tests | deviation:
qa-15.10 | no | evidence: skill/synology-git-backend/git-queue-sheet.ps1:35 $script:SgbQVersion = '2.36.0', against synology-git-backend.ps1:1 "(v2.37.0)", synology-git-backend.ps1:527 '2.37.0', skill/synology-git-backend/SKILL.md:4 v2.37.0 | deviation: The criterion requires the four backend version places to be consistent, and SgbQVersion is 2.36.0 while the other three are 2.37.0. The check-sgb-spec C12 check reads only the header, describe and SKILL. The Session Log records no RED run before the changes for either docs script, which the criterion also requires.
qa-15.11 | yes | evidence: item.md lines 531-581 (run-offline red=12, all among the 12 reds in Baseline line 154); lines 291-318 (wrapper self-tests, 6 reds all in Baseline line 155); lines 320-362 (backend self-tests, 3 reds all in Baseline line 156); lines 779-781 (wrapper tests exit=0) | deviation:
qa-15.12 | yes | evidence: git diff --name-only cc37b5e6..ea5248b0 -- skill project/synology-agent-script-maintain filtered by the three allowed prefixes left 0 lines (runtime); item.md lines 860-890 | deviation:
qa-15.13 | yes | evidence: item.md lines 929-936 (verify-published of commit 2f67995f, "OK verify-published: commit ... is in origin/master"); item.md lines 892-904 and re-run of both deployed describes (backend 2.37.0 >= 2.36.0, wrapper v1.12.0 >= v1.8.0) (runtime) | deviation:
qa-15.14 | no | evidence: item.md lines 906-927 (the first call failed on missing RemoteRoot; the second returned COMPLETED NOTE_RECORDED exit=0) | deviation: The criterion requires the Session Log to record the row's location, or the backlog if the sheet was unavailable. The Session Log has only the command output. It records no readback of the sheet, no row position and no H-column value, so the claim that a FAIL:WRAPPER_CRITERION14_CHECK row exists on the sheet is unproven.
qa-16 | yes | evidence: item.md:8-12 and :27-32 verbatim sentences and :94-99 against the table at item.md:130-141 and check-contract-ready line at item.md:149 (14 acceptance criteria, 10 correspondence rows) | deviation:
qa-17 | yes | evidence: branch table item.md:178-182 lists backend, wrapper and docs all COMPLETE; _audit.log in the item folder has exec-20261120-gswf-backend COMPLETE items=42, exec-20261120-gswf-wrapper COMPLETE items=12, exec-20261120-gswf-docs COMPLETE items=12 | deviation:
qa-18 | no | evidence: C:\Users\User\.claude\skills\asset-set\SKILL.md:423 (append the user's original text verbatim to USER-PROMPT.md); git diff cc37b5e6..HEAD --stat over both skills USER-PROMPT.md shows no change from commits 7c905b8c or ea5248b0 | deviation: both changed skills (skill/synology-git-backend, skill/synology-agent-script) were prompted by this instruction, but neither USER-PROMPT.md carries it. check-references exit 0 and both tests/self runs have only baseline reds.
qa-19 | yes | evidence: git show --stat of 7c905b8c, ea5248b0 and 953fa8b5 shows paths only under skill/synology-git-backend, skill/synology-agent-script and project/synology-agent-script-maintain, matching Contract criterion 12 (item.md:124) | deviation:
qa-20 | yes | evidence: STATE.md:330 in the pending index table links items/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120/item.md; path exists and is tracked; todo- prefix matches | deviation:
qa-21 | no | evidence: Contract criterion 10 (item.md:122) says wrapper-failure-record-docs.ps1 asserts wrapper SKILL.md and README.md both contain record-note -Result FAIL:. The script skill/synology-agent-script/tests/self/wrapper-failure-record-docs.ps1 checks three needles record-note, -Result and FAIL: separately; grep -c 'record-note -Result FAIL:' returns 0 for both SKILL.md and README.md | deviation: the assertion was narrowed from the Contract's contiguous phrase to three separate needles, so GREEN no longer proves the phrase the Contract names is in the docs.
note | group A: item.md lines 154 and 156 (Baseline) disagree on backend self-test red count (35/35 green vs 3 reds); judged against line 156 | evidence: item.md:154,156
note | group A: git-sync-upload-ahead fetch failure (synology-agent-script.ps1:1034) throws without calling record-note; not one of the six criterion 5 kinds but the same gap class as the user report | evidence: synology-agent-script.ps1:1034
note | group B: wrapper pre-backend failure throw "git show headAtStart:path failed" (synology-agent-script.ps1:1297) has no record-note call | evidence: synology-agent-script.ps1:1297
note | group B: version regexes in old self-tests widened, stash-actions.tests.ps1 version regex dots unescaped | evidence: stash-actions.tests.ps1
```

Verdict: CONTINUE (round 1, no on qa-15.10,qa-15.14,qa-15.5,qa-15.6,qa-15.7,qa-18,qa-21)
Script output (exit 1): CONTINUE: round 1, no on qa-15.10,qa-15.14,qa-15.5,qa-15.6,qa-15.7,qa-18,qa-21; redo only the branches owning the no questions, then a new fresh agent reruns the whole final check and its lines are recorded here

### Final check round 2

```text
qa-15.1 | yes | evidence: reran tests/sync-local-clone-record-note.tests.ps1 on an origin/master copy (16eb8ecc): "ok R1 -Result FAIL:<CODE> exits 0, one row with H = the value, I/J as given", all ok, EXIT=0; item.md:602 | deviation:
qa-15.2 | yes | evidence: same rerun, N1 to N6 all ok, EXIT=0; item.md:588-593 | deviation:
qa-15.3 | yes | evidence: same rerun, R2 for 'OK abc1234', 'NOTE', 'fail:x', 'FAIL:', 'FAIL:lower', 'FAIL:A B' each BLOCKED ARGUMENT_INVALID, no row; item.md:603-608 | deviation:
qa-15.4 | yes | evidence: same rerun, "ok R3 sheet down: -Result row goes to the backlog with the FAIL:<CODE> result, not NOTE"; item.md:609 | deviation:
qa-15.5 | yes | evidence: reran git-sync-upload-ahead.tests.ps1 -Only failure-records-in-queue-sheet [PASS] EXIT=0; test file 1180-1195 covers merge-ff refused with record-note exactly once and Summary/Detail; the other five pre-check kinds by static evidence: synology-agent-script.ps1:294-298 Stop-UploadPrecheck calls Write-FailRecord then throws, call sites 778, 783, 788, 790, 1117, 1123, 1291, 1294 | deviation:
qa-15.6 | yes | evidence: same -Only scenario [PASS]; test file 1196-1223 (b) and (c) assert one record-note call, JSON unchanged, exit codes 1 and 0, Detail names branch, head, origin_tip, published sha and dirty.txt; synology-agent-script.ps1:1369-1372 one Write-FailRecord per ok:false reason (static) | deviation:
qa-15.7 | yes | evidence: test file 1228-1236 (d) success path 0 record-note calls; 1238-1247 (f) upload failure via GSUA_STUB_UPLOAD_FAIL 0 record-note calls; rerun [PASS] | deviation:
qa-15.8 | yes | evidence: test file 1249-1259 (e) record-note failure keeps JSON reason and exit code 1 and prints "WARNING: git queue sheet record failed"; ps1:273-278 try/catch only Write-Warning; rerun [PASS] | deviation:
qa-15.9 | yes | evidence: skill/synology-agent-script/SKILL.md:292-302 holds the rule; tests/self/wrapper-failure-record-docs.ps1 printed "OK wrapper failure recording documented, versions v1.13.0"; RED record item.md:6944-6959 label red2-RED-wrapper-failure-record-docs (exit=1) | deviation:
qa-15.10 | yes | evidence: git-queue-sheet.ps1:35 '2.37.0', synology-git-backend.ps1:1 and :527, SKILL.md:4 all 2.37.0; wrapper describe v1.13.0 (ps1:1696) and SKILL.md frontmatter v1.13.0; record-note-result-docs.ps1 printed "OK record-note -Result documented in SPEC, SKILL.md, README.md"; RED records item.md:6944-6971; final-check-sgb-spec "SUMMARY mismatches=0" exit=0 (item.md 7241-7347); the verifier's own rerun on an incomplete copy gave mismatches=3, all C15 files absent from the copy, unrelated to this item | deviation:
qa-15.11 | yes | evidence: item.md 7348-7564: final2-self-tests-wrapper run=21 red=6 all in Baseline:155; backend self-tests 3 reds all in Baseline:156; final2-backend-run-offline run=25 red=12 all names in Baseline:154; git-sync-upload-ahead.tests.ps1 exit 0; the extra fetch-upstream-ref-real-tip red in final2 came from parallel runs and passes alone (final3, item.md 7553-7563, exit 0) | deviation:
qa-15.12 | yes | evidence: the Contract's git diff --name-only cc37b5e6..ea5248b0 -- skill project/synology-agent-script-maintain, filtered by grep -v for the three allowed directories, gives 0 lines; follow-up commits 55290f82 and 0bcfc083 also touch only those directories | deviation:
qa-15.13 | yes | evidence: verify-published on 16eb8ecc printed "OK verify-published: commit 16eb8eccea... is in origin/master" EXIT=0; deployed describe backend version 2.37.0, wrapper v1.13.0; item.md:929-936 | deviation:
qa-15.14 | yes | evidence: item.md:922-927 real backend record-note -Result FAIL:WRAPPER_CRITERION14_CHECK COMPLETED NOTE_RECORDED exit=0; item.md:6933-6940 READBACK sheet_row=1993 H=FAIL:WRAPPER_CRITERION14_CHECK with I and J content | deviation:
qa-16 | yes | evidence: item.md:8-12, 27-32, 94-99 against the table at item.md:130-141 (10 rows, rows 3, 5 and 10 marked out of scope with reasons, the others point to criteria 1-14 at item.md:113-126); check-contract-ready GREEN at item.md:149; criteria 5 and 6 match the Stop-UploadPrecheck calls at ps1:778,783,788,790,1117,1123,1260,1291,1294 | deviation:
qa-17 | yes | evidence: branch table item.md:178-182 (backend, wrapper, docs all COMPLETE); _audit.log lines 1-3 exec-20261120-gswf-backend COMPLETE items=42, exec-20261120-gswf-wrapper COMPLETE items=12, exec-20261120-gswf-docs COMPLETE items=12; git show 7c905b8c and ea5248b0 add these lines | deviation:
qa-18 | yes | evidence: git diff cc37b5e6..16eb8ecc shows version bumps (v2.37.0, v1.13.0), README bullets and SKILL.md rules for record-note -Result and the wrapper rule, USER-PROMPT.md appended in both skills; changed .ps1 files have 0 non-ASCII lines; final2-check-references exit=0 (item.md:7473-7552); final2-self-tests-wrapper 6 reds in Baseline:155; backend reds in Baseline:156 plus fetch-upstream-ref-real-tip, GREEN on single rerun final3 (item.md:7553-7558) | deviation:
qa-19 | yes | evidence: git show --stat of 7c905b8c, ea5248b0, 2f67995f, 79f8e9d9, 16eb8ecc: every product path is under skill/synology-git-backend or skill/synology-agent-script, the rest under project/synology-agent-script-maintain; no queue-hold/queue-release changes and no changes to other git-sync-* actions | deviation:
qa-20 | yes | evidence: STATE.md:330 in the pending table (STATE.md:283) links items/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120/item.md; the folder exists; todo- prefix matches status; local and origin/master STATE.md line 330 match | deviation:
qa-21 | yes | evidence: git diff cc37b5e6..16eb8ecc over both skills' tests: version assertions are exact again (^2.37.0$, 16eb8ecc, tests/stash-actions.tests.ps1:32-37); wrapper-failure-record-docs.ps1 and record-note-result-docs.ps1 add assertions; new code and scripts are each required by Contract criteria 1-10 with no deletion, merge or not-checked replacement | deviation:
note | qa-15.5: only the merge-ff refused kind has a per-kind runtime scenario; the other five pre-check kinds are judged by static evidence | evidence: tests/git-sync-upload-ahead.tests.ps1:1180-1195
note | qa-15.11: the extra fetch-upstream-ref-real-tip red in the final2 backend run is not in the Baseline list; it passes alone (parallel-run transient) | evidence: item.md:7384-7385, 7553-7563
note | Impact surface: synology-agent-script.ps1:1051 (fetch failure throw) and :1315 (git show headAtStart:path failed throw) call no record-note; same gap class, outside the six kinds of Contract criterion 5 | evidence: synology-agent-script.ps1:1051, :1315
note | item.md:154 says backend self-tests 35/35 green and :156 corrects it to 3 reds; line 156 was used | evidence: item.md:154,156
note | version regexes in stash-actions.tests.ps1:34-37, git-queue-sheet.tests.ps1 and sync-local-clone-record-note.tests.ps1 use unescaped dots (e.g. '2.37.0'); a dot is a wildcard but real versions are unaffected | evidence: skill/synology-git-backend/tests/stash-actions.tests.ps1:34-37
note | STATE.md:330 summary still describes the old P1/P2 proposal; link and status are correct | evidence: STATE.md:330 against item.md:109
note | the exec-20261120-gswf-* COMPLETE lines exist only in the item's committed _audit.log, not in this machine's executions/_audit.log; rework after rounds 1 and 2 added no new COMPLETE record | evidence: _audit.log lines 1-3; item.md:7345, 7564
note | a read-only copy of origin/master was left at C:/tmp/qa15check; cleanup was blocked by the hook | evidence: hook output
```

Verdict: PASS (round 2, all 20 questions yes)
Script output (exit 0): PASS: round 2, all 20 questions yes; go on to the closeout (project-run SKILL section 9)
