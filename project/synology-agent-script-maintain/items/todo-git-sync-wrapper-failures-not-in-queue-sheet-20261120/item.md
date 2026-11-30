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

- 目前步驟：branch backend（b1、b2）execute-item COMPLETE（exec-20261120-gswf-backend，42 項，含 40 項 coverage 由手寫逐 bullet 靜態檢查腳本覆蓋）；已 commit 發布；下一步 wrapper branch（w1）、skill-docs branch（d1）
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

## 本地佇列

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120/item.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-1 | `delegate/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-1/out/` | 已回收 |
| todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-2 | `delegate/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-2/out/` | 已回收 |
