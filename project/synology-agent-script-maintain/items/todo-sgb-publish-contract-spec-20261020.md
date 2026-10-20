---
狀態: 待辦（最優先，2026-10-20 使用者指定）
日期: 2026-10-20
來源: 使用者撰寫（原檔名 items/new-spec.md，2026-10-20 依命名慣例改名，以下原文逐字保留）
規格: ../Synology-git-backend-SPEC.md
---

# synology-git-backend 依 Synology Git Publish Contract 改成固定發布流程

請在既有專案中落實 `Synology Git Publish Contract`。

### 工作目標

解決 Agent 每次 Git commit/push 都需要反覆嘗試 action、切換指令、處理 permission prompt、猜測發布狀態及重複驗證的問題。

目標是讓既有 `synology-git-backend` 提供固定、可驗證、可恢復的發布流程，降低不必要的操作及 token 消耗。

### 執行要求

1. 先閱讀目標專案的 `README.md`，確認完成條件。
2. 稽核 `synology-git-backend.ps1`、`SKILL.md`、相關測試、permission hooks、呼叫端及 repo 實際發布拓撲。
3. 特別調查：
   - `sync-upload-ahead -DryRun` 是否真的有預演效果。
   - `publish -Paths`、`-IgnoreNoise`、`-Force` 的實際範圍與安全差異。
   - 已 checkout 的非 bare repo、雙跳發布及各 repo transport 的差異。
   - 權限 hook 與 SKILL 規定的合法呼叫形式是否一致。
   - 發布成功、部分成功、回應遺失及重試時，是否會產生重複 commit 或錯誤成功訊息。
   - 是否存在可由固定契約取代的重複診斷與人工決策。
4. 先提出已證實的缺陷、對應證據、最小修正方案及驗收測試，再開始修改。
5. 優先修正既有 action、結果格式、錯誤處理、呼叫契約及測試。只有證明既有能力不足時，才新增最小必要能力。
6. 不得只增加自然語言規則而不測試程式行為；不得另建平行發布引擎或重複狀態管理系統。
7. 不得把 `-Force` 當通用解法、不得假設 `-DryRun` 有效，也不得為了通過發布而清理、覆寫、stash、reset 或提交其他 Agent 的變更。
8. 不得擴大 permission allow rules 來消除提示。權限拒絕時應先確認合法呼叫形式及拒絕原因。
9. 修改後同步更新必要文件與測試，執行相關回歸測試，並以實際證據驗收。
10. 不要為了驗證而擅自發布到真實遠端、操作其他 Agent 的檔案或執行破壞性動作。需要授權時先停止並提出明確請求。

### 完成條件

- 有一套明確的發布生命週期、action 選擇規則、停止條件及完成條件。
- Dry-run 的真實行為已被證實，且若宣稱為預演，就有零副作用保證。
- 範圍外變更不會被意外提交或修改。
- 權限拒絕及發布失敗不再引發無限嘗試。
- 發布結果能區分完整成功、已同步、阻擋、失敗及部分成功。
- 重試前會先查明實際狀態，避免重複提交。
- 關鍵行為有自動化測試，文件、實作及 hooks 一致。

請依照專案既有 Contract → Plan → Execute → QA 流程執行；Contract 與 QA 不可省略，Plan 與 Execute 的工作量依任務複雜度決定。

先完成只讀稽核及計畫，再依計畫實作。若發現原規格與實際架構衝突，先列出證據與最小修正建議，不得自行擴大範圍。

最終回報只需包含：已證實的根因、實際修改、測試結果、尚未解決的阻擋，以及是否已完成真實發布驗證。不得把未執行的驗證描述成已通過。

## 追記（2026-10-20）：文件整理與後續範圍

- 規格本文：專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract，基準 v2.17.1），已登記為本專案核心參照文件。
- 本項之後的工作：(1) 只讀稽核＋計畫（含上方「特別調查」各點），先提已證實缺陷、證據、最小修正與驗收測試；(2) 依 SPEC 修改 `synology-git-backend`；(3) 比照 `agent-framework/commands/gate-maintain.md` 建立「每次修改 synology-git-backend 都檢查是否符合 SPEC」的檢查。
- 可能被本項涵蓋的既有待辦（本項落地後逐一重驗，能結案者結案，不在此先行判定）：
  - [[todo-publish-helper-filemap-message-baseline-20261019]]
  - [[todo-sync-upload-ahead-eol-20261019]]
  - [[todo-sync-upload-ahead-long-deletepaths-and-failed-run-basehash-20261018]]
  - [[todo-upload-ahead-nas-toctou-and-uncommitted-wip-20261007]]
  - [[todo-upload-ahead-squash-messages-and-lone-cr-20261016]]
  - [[todo-publish-local-framework-commit-via-sync-upload-ahead-20261018]]
  - [[todo-publish-changed-files-wrapper-and-allow-rule-sync-20261016]]
  - [[todo-governed-asset-publish-closing-sequence-20261016]]
  - [[todo-nas-item-file-publish-wrapper-20261008]]
  - [[todo-backend-read-before-write-guard-and-rename-state-one-commit-20261016]]
  - [[todo-backend-merge-ff-action-20261015]]
  - [[todo-backend-v2130-test-gaps-and-remove-commit-scope-20261007]]
  - [[todo-backend-v2130-other-deployment-copies-sync-20261007]]
  - [[todo-remote-run-workscript-nonbare-push-20260911]]
  - [[todo-agent-framework-push-sidebranch-bare-name-20261003]]
  - [[todo-agent-framework-sidebranch-push-ff-merge-20261011]]
  - [[todo-command-template-read-edit-write-publish-flow-20260923]]
  - [[todo-ssh-heredoc-backtick-silent-corruption-20260930]]
  - [[todo-backlog-backend-roundtrip-breaks-newline]]


## 追記（2026-10-20）：優先權

使用者 2026-10-20 指定本項為本專案**最優先**處理項目（STATE 待辦索引表置頂）。

## 追記（2026-10-20）：只讀稽核結果（第一輪）

稽核對象：`skill/synology-git-backend/synology-git-backend.ps1` v2.17.1（以下行號皆指此檔，另註明者除外）。全程只讀，未發布、未修改。三路稽核（腳本行為；文件／hooks／呼叫端／拓撲；測試與 gate 樣式）皆已完成。附帶副作用：從 NAS 對 git.synology.inc 跑 `ls-remote` 時，NAS root 的 `known_hosts` 被加入該主機金鑰。

### A. 已證實缺陷（附證據）

1. **`-DryRun` 只有 `revert-and-sync` 讀取**（宣告 :463，唯一判斷 :2133）；其他 action 靜默忽略並照常實際執行。`sync-upload-ahead -DryRun` 等同真正發布：取鎖 mkdir、（`-TempWorktree` 時）fetch＋worktree add（:1863）、scp（:1892/:1897）、改寫本機 `.basehash`（:1907）、`git rm`（:1919）、`git add`/`commit`（:1252/:1289）、`pull --rebase --autostash`（:1337）、push（:1387/:1359）。連 `revert-and-sync -DryRun` 也會在 NAS 建鎖（:797-798），對 claude-skills 還會先跑 `Invoke-AutoSkillSync` 改寫本機檔（:1014）。→ 違反 SPEC §5。SKILL/README/tests/hooks 均未提 DryRun。
2. **省略 `-Paths` 退回 `git add -A`**（:1257-1262）；`nas-commit-native` 永遠走這條（`-PathList @()`，:1794）；`write`／`move` 成功訊息教呼叫端不帶 `-Paths` 跑 publish（:1575、:2007）。`-Paths` 帶目錄時，前綴比對（:1054）會把同目錄下他人變更一起 add。
3. **`-IgnoreNoise` 未加 `-SkipRebase` 時仍會 `pull --rebase --autostash`**（:1337/:1341），會 stash／還原他人 tracked 變更；還原失敗時他人變更留在 `git stash`，只印警告（:1344-1345）。與拒絕訊息自稱「不 stash」（:1181-1183）矛盾，且拒絕訊息本身建議 `git stash push -u`（:1177）。→ 違反 SPEC §2.4 Fail Closed。
4. **沒有結構化結果**：全部是自由文字＋exit 0/1，SPEC §6 欄位（status/code/commit/published/verified/side_effects/safe_next_action…）一個都沒有。後果：
   - ALREADY_SYNCED 顯示為 FAILED（pathspec commit 無變更 exit 1，已用本機 git 實測）。
   - PARTIAL（commit 成功、push 失敗）在 `write-commit`／`remove-commit`／`nas-commit-native`／`sync-upload-ahead` 一般模式回 **exit 0**（`-WarnOnPushFailure`，:1381-1385），在 `publish`／`push-files` 回 FAILED。
   - BLOCKED 與 FAILED 都是 exit 1，只能解析文字區分。
5. **重試不安全**：沒有任何 action 在動作前查實際狀態（origin 是否已含所要內容、是否有未 push commit）。
   - 回應遺失但其實成功 → 重試：`.basehash` 已更新（:1641/:2267/:1907）→ 重傳相同內容 → commit exit 1 → **假 FAILED**。
   - commit 成功 push 失敗 → 重試 `publish`：卡在 commit 步驟，永遠到不了 push，舊 commit 留在本地未推；重試 `remove-commit`：路徑已不在 → `OK … no-op` exit 0 → **假成功**。
6. **`verify-published` 判斷錯誤**（:2300-2313）：比對 NAS `HEAD` 與上游 `ls-remote HEAD`（預設分支，不是目前分支）且要求完全相等、不查特定 commit → 上游被別人推進、NAS 在別的分支、或 `sync-upload-ahead -TempWorktree`（detached 推送不動主工作樹 HEAD）時都會**假 FAILED**。無測試。
7. **PS 5.1 exit code 問題**：`Invoke-PublishCore` finally 區塊 :1403 的 `& ssh … 2>$null` 在 `$ErrorActionPreference='Stop'` 下，ssh 任何 stderr（如未抑制的 host-key 警告）都會丟 RemoteException → **push 成功後回 exit 1** 或蓋掉原錯誤（PS 5.1.19041 本機實測此語意）。:988 同模式但被吞掉。
8. **`Invoke-SSH-Silent` 把 ssh 失敗變成空字串**（:581）：
   - baseline guard 的 sha256 探測失敗被當成「遠端檔案不存在」（:698），無 `.basehash` 時當首次上傳放行 → **fail-open 覆寫遠端既有檔**。
   - `remove-commit` 存在探測失敗被當「已不存在」（:1696）。
   - 取鎖時網路失敗被迴圈到 `LOCK_TIMEOUT`、owner `unknown`（:845-861）。
9. **平行發布引擎**：`skill/synology-git-backend/native-publish-verify.ps1` 自行 `git add -- $RemotePath && git commit … && git push origin HEAD`（:161，路徑未加引號），無鎖、無 noise/taxonomy/baseline guard，SshKey 預設 `C:\Users\User\.ssh\id_ed25519`（:38）。→ 違反 SPEC §2.1。
10. **宣稱唯讀但非唯讀**：`nas-rev-sync` 不取鎖就 `git fetch`（:1492），會更新 FETCH_HEAD 與 remote-tracking ref。
11. **檔內文件自相矛盾**：:637 說 `-Force` 繞過 taxonomy＋baseline，:663 說不繞過 taxonomy。`-Force` 在 `publish` 無作用。

### A2. 文件、hooks、呼叫端、拓撲（已證實）

**文件與程式不一致**

12. **自動暫存（stash）**：SKILL:44 寫「Fail-closed; no auto-stash」，但程式會 `--autostash`；拒絕訊息還建議 `git stash push -u`。實證：NAS `agent-workspace` 仍留有孤兒 `stash@{0} 2026-10-07 10:45:21 On master: autostash`（10 檔）。
13. **鎖定清單**：SKILL:46 只列 7 個上鎖 action，程式（:1409）另外還鎖 `move`／`write-commit`／`remove-commit`／`nas-commit-native`／`sync-upload-ahead`。
14. **action 數量**：檔頭（約 :126）寫「17 Actions」，實際 23 個。
15. **version-check hook 註冊**：SKILL:40 宣稱已註冊於 settings.json PreToolUse，實際沒有註冊。
16. **README 過時內容**：
    - README:35/:44 仍以 claude-skills `03-skills/...` 為發布目標；
    - README:36 引用 `C:\Users\User\...` 舊副本；
    - README:48 要求設定 `MSYS_NO_PATHCONV`，與 SKILL:81 禁止 `export MSYS_...` 矛盾。
17. **缺少 action 選擇規則**：沒有任何文件有等同 SPEC §4 表的規則（SKILL:106「Route guidance is not defined here」）。文件也沒有限定 `-Force` 只用來繞過 baseline。
18. **相關資產描述不符**：SKILL:101 說 `synology-agent-script` 呼叫 write/remove/publish，實際呼叫的是 `write -Force`＋`remove-commit`。

**permission hooks**

19. **`hooks/hook-pretooluse-version-check.ps1`**：
    - 未在任何 settings 或 manifest 註冊；
    - 只管 Edit/Write 類工具，不管 backend 呼叫；
    - 各路徑皆 fail-open：`identity.local.json` 不存在 → 放行（:92-93）、`auto-sync-cache.json` 不存在 → 放行（:80）、例外 → 放行（:114-116）。
20. **permission-lifecycle `hook-pretooluse-block.ps1` 的 `-Force` 規則**：比對整串命令文字（:126），常設豁免只限 `-Force` 出現一次且 RemoteRoot 為 agent-workspace／agent-space-rumi（:59-68）。後果：
    - 只是「提到」`-Force` 的唯讀 sed/grep 也會被擋（deny log 2026-10-20T11:13:38；稽核時也實際撞到）；
    - `//home/...` 寫法不吃豁免；
    - 2026-10-19 有兩次 `sync-upload-ahead` 被拒，其中一次目標是應豁免的 agent-workspace（疑為第二個 `-Force` token）；
    - wrapper 在程式內傳 `Force=$true`，hook 看不到。
21. **hook 未攔 `-Action remove`**：hook 根本不檢查 `-Action remove`，因此 `space-install.md:37` 所稱「remove 等破壞性操作由 hard-deny 把關」不成立。
22. **規則 (a) 漏網**：規則 (a) 只攔命令文字含 `git.synology.inc` 且含 `rumilu` 的情況；ssh 到 NAS 後在 NAS 上原生 commit/push（close-check-rumi、`native-publish-verify.ps1`）攔不到。
23. **allow rule**：
    - Bash 兩條規則涵蓋 SKILL:74 的呼叫形式；
    - PowerShell 工具唯一的規則在 `settings.local.json`，指向過時的 v1.6.0 副本 `~/.claude/scripts/synology-git-backend/`；SKILL:56-60 指定的 junction 路徑沒有任何 rule 涵蓋；
    - 帶 `cd …;` 前綴的呼叫不吃前綴 rule。

**呼叫端**

24. **`agent-framework/commands/wiki-save.md:22`、`wiki-ingest.md:26`、`wiki-lint.md:26`**：只寫 publish，沒提 `-Paths`，照做會落入 `git add -A`（疑似）。
25. **`agent-folder-index-systematize/script/land-changes.ps1:103-118`**：`-IgnoreNoise` 時改走 `publish -Paths -IgnoreNoise`，但 publish 不會上傳 `-LocalFile`，結果檔案根本沒送上去；`write-commit` 本身已支援 `-IgnoreNoise`（:214-216）。
26. **`synology-agent-script.ps1` wrapper**：把 `-Force` 寫死當 baseline 解法；自行重做祖先檢查（有 TOCTOU 缺口）。
27. **`native-publish-verify.ps1`**：README:26-30 叫 agent 優先使用這個平行引擎。
28. **`close-check-rumi.md:38`**：明訂繞過 backend，改在 NAS 原生 commit/push。
29. **`commands/smb-update.md:14`**：使用 v1.6.0 舊副本。
30. **`todo-command-template-read-edit-write-publish-flow`**：提議把 `write -Force` 當範本步驟。

**拓撲**

31. **NAS 上的四個 repo**：agent-framework／agent-knowledge／agent-workspace／agent-space-rumi 皆為非 bare、checkout 在 master，`receive.denyCurrentBranch` 未設（預設 refuse），origin 為 git.synology.inc（前三個在 `snq/`，agent-space-rumi 在 `rumilu/`），第二跳目前全部一致。agent-workspace 另有 14 個髒檔＋1 個 autostash。
32. **本機 clone 與雙跳**：本機 clone 的 origin 指向 NAS 非 bare 樹，push master 會被拒（唯讀鏡像）。雙跳路徑：本機 →（scp＋ssh，經 backend）→ NAS →（`git push origin`，NAS root 金鑰）→ git.synology.inc。
33. **`/home/jenkins/claude-skills` 已不存在**：程式內 taxonomy／auto-skill-sync 分支（:1013 等）成為死碼；MEMORY 中的 `claude-skills-repo` 條目與 README 也已過時。
34. **NAS `/tmp` 殘留**：`sgb-commit-msg-*.txt`（09-02、09-12、10-16）未被清理（疑為中斷的執行）。

**可被固定契約取代的重複手動診斷（相關 item）**

- side-branch push＋NAS ff-merge：`todo-agent-framework-push-sidebranch-*`、`todo-backend-merge-ff-action`。
- 「no baseline」三次復發：`todo-basehash-guard-no-baseline-helper`、`todo-write-baseline-third-recurrence`。
- read→`write -Force`→publish 每次手組：`todo-command-template-*`、`todo-publish-changed-files-wrapper-*`、`todo-governed-asset-publish-closing-sequence`。
- `sync-upload-ahead` 準備工作每次重做：`todo-publish-helper-filemap-*`、`todo-publish-local-framework-commit-*`。
- 約 8 輪手動 scp＋commit：`todo-nas-item-file-publish-wrapper`。
- 換行（EOL）問題：`todo-sync-upload-ahead-eol`、`todo-upload-ahead-squash-messages-and-lone-cr`、`todo-backlog-backend-roundtrip-breaks-newline`。
- sidecar 在 commit 前先被改寫：`todo-sync-upload-ahead-long-deletepaths-*`。
- 覆寫 NAS WIP：`todo-upload-ahead-nas-toctou-*`。
- 多副本版本漂移：`todo-backend-v2130-other-deployment-copies-sync`。
- 每次 close-check 都手寫三層同步：`todo-four-repo-three-layer-sync-script`。

### B. 測試缺口

- 沒有專用 runner；`tests/self/run-regression-pull-autostash.ps1` 會跑全部測試含 live（對 NAS 建／刪 `/tmp/sgb-*`），不可離線跑。
- 離線測試 12 個實跑全 PASS；`nas-sync-actions.tests.ps1` 寫死 `C:\Users\Synology\...`（:21）、`check-remote-sync.tests.ps1` 寫死 key 路徑（:16）→ 本機無法跑；`hook-version-check.tests.ps1` 會寫 repo 內 `tests/fixtures`。
- SPEC §8 八類對照：
  - #1 範圍外髒檔、#2 `-IgnoreNoise` 範圍、#7 rename/delete/非 ASCII：有（live）。
  - #6 stale baseline：部分；鎖／併發、permission hook：無。
  - **#3 dry-run 零副作用、#4 回應遺失重試、#5 第一跳成功第二跳失敗、#8 結果格式／錯誤碼一致性：完全沒有。**
- 多個 live 測試例行帶 `-Force`（nas-sync-actions :213、staged-deletion :150/:165、remove-prune :48、temp-worktree），與 SPEC §3 有張力。

### C. SPEC 合規 gate 設計草案（比照 `agent-framework/commands/gate-maintain.md`）

- 題目定義：在 `skill/synology-git-backend/SKILL.md` 新增 `## SPEC gate (/sgb-spec-gate)` 一節，定義 `sgb-1..9`（英文 ASCII：`call-convention-v2171.ps1:16` 禁 SKILL 非 ASCII；不可另建 CHECKLIST.md，`check-asset-shape:24` 禁止）。回答格式與 PASS/FAIL 規則引用 `[[gate]]`，不複製。
- 機械腳本：`skill/synology-git-backend/tests/spec-gate/check-sgb-spec.ps1 -SpecPath -BaseRef -DeployRoot`，輸出 MISMATCH/INFO/OK、exit 0/1，exit code 即 `sgb-1` 答案。檢查：
  - ValidateSet、`describe` capabilities、README、SKILL 的 action 清單一致；SPEC §4 表內每個 action 都存在。
  - header／describe／SKILL 版本一致；ps1 相對 `-BaseRef` 有變則版本必須變；README 記錄 SPEC 基準版本。
  - `$mutatingActions` 每個 case 都讀 `$DryRun` 或明確拒絕 `-DryRun`；存在標記 `SPEC-5` 的離線 dry-run 測試且通過。
  - 每個 mutating case 走單一結果輸出函式，該函式含 SPEC §6 全部欄位、五種 status。
  - 每個測試檔標 `# Mode: Offline|Live` 與 `# SPEC-8.<n>`，八類各至少一個；離線測試實跑須 exit 0，live 列 INFO；不得寫死 `C:\Users\<name>`。
  - 部署副本 `sgb-spec-gate.md` 與來源 byte-equal；題目引用的 SPEC 章節存在。
  - SKILL/README 中每個 `-Force` 出現處列 INFO 給 `sgb-5` 判斷。
- 新鮮 subagent yes/no 題（只給檔案位置＋腳本輸出）：
  - sgb-2：自 BaseRef 起的每個改動，是否都修一個契約缺陷，且同一改動有新增／修改的測試重現它？
  - sgb-3：SKILL 的 action 選擇規則是否與 SPEC §4 表一致、範圍外髒檔即停止、`-IgnoreNoise` 與 `-Force` 分開？
  - sgb-4：文件稱為 dry-run／預演的 action，是否都有前後狀態比對證明零副作用？
  - sgb-5：是否沒有任何文件把 `-Force`、重試、換 action、擴大 allow rule 當通用解法，且失敗時都只給一個 `safe_next_action`？
  - sgb-6：重試路徑是否先查目前狀態再決定是否 commit？
  - sgb-7：hooks（version-check、permission-lifecycle）是否接受 SKILL 規定的呼叫形式？
  - sgb-8：文件是否規定 `verify-published`／`nas-rev-sync` 通過後才算 COMPLETED？
  - sgb-9：本次改動需要的 live 測試是否真的跑過並留存輸出，且沒有把未執行的驗證寫成已通過？
- 指令檔：`commands/sgb-spec-gate.md`，並在 `install/manifest/install-items.json` 加 `type: command` 項目。
- 新鮮 SPEC 取得：用 backend 唯讀 `read` action 讀 `project/synology-agent-script-maintain/Synology-git-backend-SPEC.md` 到新暫存目錄，之後刪 `.basehash` sidecar。

### D. 尚未做的待辦（依序）

1. [x] 三路只讀稽核（2026-10-20，見 A／A2／B／C 節）。
2. [ ] **使用者裁示**：
   - (a) 下方修正計畫範圍與順序；
   - (b) gate 的結果欄位／DryRun 檢查要「立即強制」（修完前 gate 一律 FAIL），還是先列 INFO；
   - (c) `native-publish-verify.ps1` 退役或併入 backend；
   - (d) 是否授權真實遠端發布驗證（或只用 NAS `/tmp/sgb-*` 拋棄式 repo 的 live 測試）。
3. [ ] Contract：依 project-run 寫入本 item `## Contract`（預計 Tier 1：共用治理資產、多處呼叫端）。
4. [ ] Plan，最小修正方向（重用既有 action，不新增平行引擎）：
   - (1) `-DryRun`：所有 mutating action 要嘛實作零副作用預演（鎖、fetch、scp、basehash 皆不得動），要嘛明確拒絕 `-DryRun`（exit 非 0、status BLOCKED）。
   - (2) 單一結果輸出函式，最後一行輸出 SPEC §6 JSON；exit code 對應五種 status；移除 `-WarnOnPushFailure` 造成的 PARTIAL→exit 0。
   - (3) 重試前查狀態：commit 前先檢查要求內容是否已在 HEAD／origin（→ ALREADY_SYNCED），有未推 commit 時只做 push（→ 補完 PARTIAL）。
   - (4) `-IgnoreNoise` 一律不 pull --rebase --autostash（或有範圍外髒檔時改走 TempWorktree）；移除建議 `git stash` 的訊息。
   - (5) `-Paths` 必填（publish-family），移除 `git add -A` 後備；修 `write`/`move` 提示文字與 `nas-commit-native`。
   - (6) `Invoke-SSH-Silent` 探測失敗改 fail-closed（baseline guard、remove-commit 存在探測）。
   - (7) :1403／:988 ssh 呼叫加 `-o LogLevel=ERROR` 並在 finally 內不因 stderr 丟例外。
   - (8) `verify-published` 改為比對指定 commit 是否為上游目前分支的祖先（`merge-base --is-ancestor`）。
   - (9) `nas-rev-sync` 改不更新 ref（`ls-remote`）或取鎖。
   - (10) 修 :637/:663 矛盾；SKILL/README 依 SPEC §4 補 action 選擇表。
   - (11) 依裁示處理 `native-publish-verify.ps1`（README 改為不推薦）。
   - (12) 移除 `/home/jenkins/claude-skills` 死碼分支（taxonomy／auto-skill-sync）與 README 過時段落；修 SKILL 鎖清單、檔頭 action 數、hook 註冊描述、MSYS 矛盾、SKILL:101。
   - (13) hooks（屬 permission-lifecycle，範圍需裁示）：`-Force` 規則改為解析參數而非整串文字比對；`-Action remove` 納入檢查或修正 `space-install.md:37` 的描述；version-check hook 決定註冊並修 fail-open，或退役。**不擴大 allow rule**；PowerShell 工具 rule 指向舊副本一事交由 `todo-synology-git-backend-legacy-copy-retire` 處理。
   - (14) 呼叫端：wiki-save／ingest／lint 補 `-Paths`；`land-changes.ps1` 改用 `write-commit -IgnoreNoise`；wrapper 停止寫死 `-Force`；`smb-update.md` 改指 junction 路徑（跨 repo 部分依裁示另開 item）。
5. [ ] 測試：新增離線測試覆蓋 SPEC §8 #3、#4、#5、#8（可用本機暫存 bare＋non-bare repo 模擬雙跳），修寫死路徑的兩個測試，測試檔加 Mode/SPEC 標記。
6. [ ] 建 `/sgb-spec-gate`（C 節），並在本次改動上跑一次取得 PASS。
7. [ ] QA：新鮮 `qa-coverage-verifier` 逐條驗 Contract；跑 `check-references.ps1`、`check-state-items-consistency.ps1`。
8. [ ] 收尾：重驗並結案本 item 開頭「可能被本項涵蓋的既有待辦」；更新 wiki `[[synology-git-backend]]` 頁的過時描述（如 `-Paths` 不 scope commit 一事已不成立）。
9. [ ] 雜項：
   - 稽核時第一路留下本機 git-bash 暫存 repo `/tmp/tmp.aUrooUnFsy`（hook 擋 `rm -rf`），待移到 `.trash` 清理。
   - NAS `/tmp/sgb-commit-msg-*.txt` 殘留檔。
   - agent-workspace 的孤兒 autostash `stash@{0}`（屬他人內容，**不自行處理**，需使用者裁示）。
   - MEMORY `claude-skills-repo` 條目已過時。

## 追記（2026-10-20）：A2 #25／#32 實例

- 2026-10-20 對 `agent-knowledge` 跑 `agent-folder-index-systematize/script/land-changes.ps1 -Mode local-clone`：本機 commit 成功，`git push` 到 origin（NAS 非 bare、checkout 在 master）被拒 `! [remote rejected] master -> master (branch is currently checked out)`，script 丟例外結束。當次以「push 到 NAS 暫存分支 → NAS 上 `merge --ff-only` → 刪暫存分支 → NAS `git push origin master`」手動完成（commit 6886c97）。即 local-clone 模式的落地方法沒有走 backend，與 A2 #32 拓撲及「side-branch push＋NAS ff-merge」重複手動診斷同一類，Plan (14) 修 `land-changes.ps1` 時一併涵蓋 local-clone 模式。

## 追記（2026-10-20）：使用者裁示（D 節第 2 點，經 /auto-project-run 的 AskUserQuestion）

使用者原文：「因為 project-run 可能會 loop，先不用 project-run 執行」「希望先完成 synology-git-backend 新 SPEC 的實踐」

回答（逐字）：
- 執行方式：「一般 session 手動走流程（建議）」——不呼叫 /project-run；一般 session 依序 Contract（寫入本 item `## Contract`）→ Plan → Execute → 測試 → 新鮮 qa-coverage-verifier 驗收，每步做完即停，不自動重跑。
- (a) 修正範圍：「backend 本體＋測試＋gate（建議）」——做 Plan (1)～(12)、D 節第 5 點測試、第 6 點 `/sgb-spec-gate`；(13) hooks 移到 [[todo-sgb-spec-hooks-alignment-20261020]]，(14) 呼叫端移到 [[todo-sgb-spec-callers-alignment-20261020]]。
- (b) gate 強度：「立即強制（建議）」——結果 JSON 欄位／DryRun 檢查未達成即 FAIL，本次改完須 PASS。
- (c) `native-publish-verify.ps1`：「退役（建議）」——README 改為不推薦並移入 archive，用途由 `write-commit`／`verify-published` 涵蓋。
- (d) 真實遠端發布驗證：「允許 agent-space-rumi 做一次」——其餘 live 測試只用 NAS `/tmp/sgb-*` 拋棄式 repo；不碰 agent-framework／agent-knowledge／agent-workspace。
- 孤兒 autostash：「不動（建議）」——agent-workspace `stash@{0}` 不處理，只修會產生它的機制（Plan (4)）。

## 追記（2026-10-20）：hook 誤擋再現（A2 #20）

- 同日 /auto-project-run 用 Bash heredoc 寫本 item 追記與拆出 item 時，因內文「提到」`-Force` 字樣被 permission-lifecycle hook 整串比對擋下（未寫入任何檔），改用 Edit/Write 工具完成。屬 [[todo-sgb-spec-hooks-alignment-20261020]] 範圍。
