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

## Contract

來源：2026-10-20 使用者派工原文（逐字見下方對照表）＋本 item 〈使用者裁示〉追記＋核心運作文件 `../Synology-git-backend-SPEC.md`（與 item 舊描述衝突時以它為準）。範圍判定：既有專案 `synology-agent-script-maintain`；Tier 1（共用治理資產 `skill/synology-git-backend`，多處呼叫端依賴）。執行方式：`/project-run` 單線流程（Contract → `execute-division` → `execute-item` → 總檢查）；2026-10-27 使用者以 `/project-run` 呼叫本項，覆蓋 2026-10-20 的「不呼叫 /project-run」。

**目標與產出**：`synology-git-backend` 依 SPEC 成為固定、可驗證、可恢復的發布流程。產出：修改後的 `synology-git-backend.ps1`（Plan (1)～(12)）、新增離線測試（SPEC §8 #3、#4、#5、#8）與離線 runner、`/sgb-spec-gate`（SKILL 題目節＋機械腳本＋指令檔＋manifest 項＋部署副本）、更新的 SKILL／README、退役的 `native-publish-verify.ps1`。

**驗收標準（Acceptance Criteria）**：

1. 【Plan (1) DryRun】`$mutatingActions` 內每個 action，`-DryRun` 要嘛實作零副作用預演（不取鎖、不 fetch、不 scp、不改 `.basehash`、不建 worktree／index／commit／push），要嘛明確拒絕（status BLOCKED、exit 非 0）。證據：離線測試（標 `SPEC-5`）對每個 action 做操作前後狀態比對（本機暫存 repo 模擬 NAS＋remote），全數 PASS；SKILL 記載每個 action 屬哪一種。
2. 【Plan (2) 結果契約】所有 mutating action 經單一結果輸出函式，最後一行輸出含 SPEC §6 全部欄位（status、code、repo、branch、action、requested_paths、commit、published、verified、side_effects、requires_user_authorization、safe_next_action）的 JSON；五種 status 皆可產生；exit code 與 status 一對一且一致（COMPLETED／ALREADY_SYNCED 為 0，BLOCKED／FAILED／PARTIAL 為彼此可區分的非 0）；`-WarnOnPushFailure` 不再使 PARTIAL 回 exit 0。證據：離線測試（標 `SPEC-8`）逐 status 驗欄位與 exit code；腳本內 grep 無第二條結果輸出路徑。
3. 【Plan (3) 重試前查狀態】commit 前先檢查所要內容是否已在 HEAD／origin：已存在回 ALREADY_SYNCED（不產生重複 commit、不假 FAILED）；有未推 commit 時只補 push（補完 PARTIAL）；`remove-commit` 路徑已不存在但未推出時不得回假 COMPLETED。證據：離線測試（標 `SPEC-4`，模擬「回應遺失後重試」）前後 commit 數與 status。
4. 【SPEC §8 #5 第二跳】第一跳成功、第二跳失敗時回 PARTIAL（非 COMPLETED，且 verified=false）並給唯一 `safe_next_action`。證據：離線測試（標 `SPEC-5b` 或等效標記，用本機 bare＋non-bare 模擬雙跳）。
5. 【Plan (4) IgnoreNoise】`-IgnoreNoise` 路徑不執行 `pull --rebase --autostash`（或有範圍外髒檔時改走不動主工作樹的路徑）；任何訊息不再建議 `git stash`；範圍外髒檔內容與 `git stash list` 在操作前後不變。證據：離線測試前後比對；腳本 grep 無該建議字串。
6. 【Plan (5) -Paths】publish 系 action 缺 `-Paths`（或空）時 fail closed（BLOCKED），移除 `git add -A` 後備；`write`／`move` 成功訊息與 `nas-commit-native` 不再教人／預設不帶 `-Paths` 發布。證據：離線測試＋腳本 grep 無 `add -A`。
7. 【Plan (6) 探測 fail-closed】`Invoke-SSH-Silent` 探測失敗（網路／ssh 錯誤）與「確實不存在」可被區分：baseline guard 的 sha256 探測失敗不得被當成檔案不存在而放行覆寫；`remove-commit` 存在探測失敗不得當「已不存在」；取鎖時 ssh 失敗回報為連線錯誤，而非迴圈到 LOCK_TIMEOUT。證據：離線測試以失敗的 ssh stub 驗證各情境結果為 BLOCKED／FAILED。
8. 【Plan (7) finally 例外】`Invoke-PublishCore` finally 與 :988 一帶的 ssh 呼叫加 `-o LogLevel=ERROR`，且不因 stderr 在 `$ErrorActionPreference='Stop'` 下丟例外；push 成功後 exit code 不被 ssh stderr 改成 1，也不蓋掉原錯誤。證據：離線測試（ssh stub 輸出 stderr）驗 status 與 exit code。
9. 【Plan (8) verify-published】改為檢查指定 commit 是否為上游「目前分支」的祖先（`merge-base --is-ancestor`），上游已推進、NAS 在別的分支、`-TempWorktree` detached 推送都不再假 FAILED，且真正未推出時仍 FAILED。證據：離線測試覆蓋上述四種情境。
10. 【Plan (9) nas-rev-sync】`nas-rev-sync` 執行前後 repo 的 refs 與 FETCH_HEAD 不變（改 `ls-remote` 或取鎖），宣稱唯讀即真唯讀。證據：離線測試前後比對。
11. 【Plan (10)(12) 文件矛盾與死碼】已修正：檔內 `-Force` 範圍矛盾（原 :637／:663）、檔頭 action 數、SKILL 鎖定清單與程式一致、SKILL 對 version-check hook 的註冊描述與事實一致、README／SKILL 的 MSYS 矛盾、SKILL 對 `synology-agent-script` 呼叫方式的描述、README 的 claude-skills 過時段落；`/home/jenkins/claude-skills` 專屬的 taxonomy／auto-skill-sync 死碼分支已移除且既有測試仍 PASS。證據：逐項 diff＋離線測試輸出＋SKILL／README 與程式交叉 grep。
12. 【Plan (10) action 選擇表】SKILL／README 含與 SPEC §4 表一致的 action 選擇規則：範圍外髒檔預設停止、`-IgnoreNoise` 與 `-Force` 分開說明且 `-Force` 只用於 baseline、失敗時只給一個 `safe_next_action`、不把 `-Force`／重試／換 action／擴大 allow rule 寫成通用解法、規定 `verify-published`／`nas-rev-sync` 通過才算 COMPLETED；README 記錄 SPEC 基準版本。證據：SKILL／README 對應段落與 SPEC §4、§3、§7 逐項對照。
13. 【Plan (11) 退役】`native-publish-verify.ps1` 已移入 archive，README／SKILL 不再推薦它（改指 `write-commit`／`verify-published`），skill 目錄內無仍指向它的有效引用，依賴舊內容的 `tests/self` 已同步更新。證據：檔案位置、全目錄 grep、self test 輸出。
14. 【版本一致】腳本 header、`describe` 輸出、SKILL 版本一致且版本號大於固定起點 `v2.23.0`（本次 run 開始時腳本 header 與 SKILL frontmatter 的版本，不隨追記移動；以 gate 腳本版本檢查的 exit 0 為判定）；SKILL 與 SPEC 基準版本說明一致。證據：gate 腳本版本檢查輸出。
15. 【測試與 runner】新增離線測試覆蓋 SPEC §8 #3、#4、#5、#8；`nas-sync-actions.tests.ps1`、`check-remote-sync.tests.ps1` 的寫死 `C:\Users\<name>` 路徑已改為可攜；每個測試檔標 `# Mode: Offline|Live` 與 `# SPEC-8.<n>`，八類各至少一個；有只跑離線測試的 runner；離線測試與既有 `tests/self` 完整輸出記錄於本 item，全部 exit 0。證據：runner 輸出貼入 item。
16. 【/sgb-spec-gate】SKILL 新增 `## SPEC gate (/sgb-spec-gate)` 節（題目 sgb-1..9，英文 ASCII）、機械腳本 `tests/spec-gate/check-sgb-spec.ps1`、`commands/sgb-spec-gate.md`、`install/manifest/install-items.json` 項目、部署副本與來源 byte-equal；結果 JSON 欄位與 DryRun 檢查「立即強制」（缺即 FAIL）；在本次改動上腳本 exit 0，且新鮮 subagent 對 sgb-2..9 答是並附 evidence。證據：腳本輸出＋subagent 逐題答案貼入 item；故意破壞一項（如移除一個 JSON 欄位）時腳本確實 FAIL 的紀錄。
17. 【治本原則】本次每個改動都對應一個已證實的契約缺陷，且同一改動有新增或修改的測試能重現該缺陷（修前 FAIL、修後 PASS）；不新增平行發布引擎、不新增獨立狀態管理系統、不只改自然語言規則。證據：缺陷↔改動↔測試對照表寫入 item，修前 FAIL 輸出留存。
18. 【SPEC 優先】item 舊描述與 SPEC 衝突處以 SPEC 為準，衝突點與採用理由記錄於 item；若發現 SPEC 與實際架構衝突，只列證據與最小修正建議，不自行擴大範圍。證據：item 內衝突紀錄（無衝突則明寫無）。
19. 【live 範圍】item 內記錄的 live 測試輸出，其遠端皆為 NAS `/tmp/sgb-*` 拋棄式 repo 且已清理；真實遠端發布驗證只對 `agent-space-rumi` 做，item 內恰有一筆該驗證紀錄（含其 commit SHA 與 `verify-published`、`nas-rev-sync` 的輸出），它在執行階段（某個 branch 內）完成、不是收尾後才發生的事。證據：item 內 live 輸出與該筆驗證紀錄；是（恰一筆且對象是 `agent-space-rumi`、其餘 live 遠端都是 `/tmp/sgb-*`）／否。
20. 【不碰的範圍】未修改 permission-lifecycle hooks、`agent-framework` 下既有呼叫端指令與 `land-changes.ps1`、`synology-agent-script.ps1` wrapper（已拆至 `todo-sgb-spec-hooks-alignment-20261020`、`todo-sgb-spec-callers-alignment-20261020`，兩檔存在）；未動 `agent-framework`／`agent-knowledge`／`agent-workspace` 三個 repo；`agent-workspace` 的 `stash@{0}` 前後不變；未新增或擴大任何 allow rule。證據：實作前後 NAS 對三 repo 的 `git status`／`stash list` 比對、變更檔清單、settings 檔差異為零。
21. 【既有 skill 規則仍成立】`synology-git-backend` 的 `SKILL.md` 與 `README.md` 既有規則在改動後仍成立（`check-asset-shape`、`call-convention-v2171`、`check-version-and-publish-scope` 等既有測試通過；SKILL 無非 ASCII；不另建 CHECKLIST.md）；`[[asset-set]]` 檔案形狀仍符合。證據：測試輸出。
22. 【QA】新開的 `qa-coverage-verifier` subagent 逐條驗證本 Contract 全部標準並給出證據，另執行 `check-references.ps1` 與 `check-state-items-consistency.ps1`；所有未通過項修正後重驗，不縮小驗證範圍。證據：QA 報告與兩支腳本輸出貼入 item。
23. 【誠信與授權】未執行的驗證不描述成已通過；遇需授權事項（含 hook 阻擋）停下提出明確請求，不繞過 hook、不把 `-Force`、重試或換 action 當故障排除手段；寫檔使用 Edit／Write 工具，不改寫命令繞過 permission-lifecycle hook。證據：item 內執行紀錄；無繞過紀錄。
24. 【流程】Contract 寫入本 item `## Contract` 並 commit 之後才修改任何目標檔。證據：本 item 的 `## Contract` 與其 commit `735bed8`，先於 `skill/synology-git-backend/` 下任何目標檔的變更 commit。
25. 【SPEC §8 第 6 類 baseline 過期：帶強制旗標上傳的 sidecar】帶強制旗標上傳成功後，`.basehash` sidecar 與剛上傳的內容一致，下一次不帶強制旗標的正常上傳不會因 sidecar 過期而被誤拒（同時 §4 的 `-Force` 仍只用於 baseline、`-BaseCommit` 上傳守衛不被免除）。證據：離線測試（標 `SPEC-8.6` 或等效標記）：先帶強制旗標上傳、再正常上傳，後者 PASS；測試輸出記於本 item。

**使用者原文對照表**：

| # | verbatim sentence | pointer |
|---|---|---|
| R1 | 不要呼叫 /project-run——使用者原文：「因為 project-run 可能會 loop，先不用 project-run 執行」 | 範圍外：已被後來使用者以 `/project-run` 呼叫本項（且裁示依 SPEC 處理）覆蓋 |
| R2 | 在一般 session 手動依序走 Contract → Plan → Execute → 測試 → QA；每一步做完就停下來回報，不自動重跑、不迴圈。 | 範圍外：「每步停下回報」已被使用者裁示「中間沒事不要停下來問」與後來的 `/project-run` 呼叫覆蓋；先 Contract 後動目標檔的次序由流程那條驗收標準驗收 |
| R3 | 處理這一項：讓 synology-git-backend 符合 Synology Git Publish Contract，成為固定、可驗證、可恢復的發布流程。 | 1-12 |
| R4 | 核心運作文件：…Synology-git-backend-SPEC.md（item 舊描述與它衝突時以它為準） | 12, 14, 18 |
| R5 | 做 item D 節 Plan (1)～(12)，加上第 5 點的測試（離線測試要補 SPEC §8 的 #3、#4、#5、#8），以及第 6 點的 /sgb-spec-gate。 | 1-16 |
| R6 | gate 立即強制：結果 JSON 欄位和 DryRun 的檢查沒達成就 FAIL，本次改完必須 PASS。 | 16 |
| R7 | native-publish-verify.ps1 退役：README 改為不推薦，檔案移入 archive。 | 13 |
| R8 | 不做 Plan (13) hooks、(14) 呼叫端；它們已拆成 items/todo-sgb-spec-hooks-alignment-20261020.md 和 items/todo-sgb-spec-callers-alignment-20261020.md。 | 20 |
| R9 | 真實遠端發布驗證只允許對 agent-space-rumi 做一次。其他 live 測試只用 NAS /tmp/sgb-* 拋棄式 repo，不碰 agent-framework、agent-knowledge、agent-workspace。 | 19, 20 |
| R10 | agent-workspace 的孤兒 stash@{0} 不動。 | 20 |
| R11 | Contract 寫入 item 的 `## Contract`；QA 交給新開的 qa-coverage-verifier 逐條驗 Contract，並跑 check-references.ps1 和 check-state-items-consistency.ps1。 | 22, 24 |
| R12 | 注意：permission-lifecycle hook 會擋下任何文字中含 -Force 字樣的 Bash 命令（包括 heredoc 內文）；寫檔請用 Edit/Write 工具，不要繞過 hook，也不要擴大 allow rule。 | 20, 23 |
| R13 | 記得我們的處理原則而且我們要處理機制而不是直接處理問題 | 17 |
| R14 | 預期是 agent 可以互相協助補足各自盲點（新開的 QA subagent 負責找出實作者沒看到的問題） | 16, 22 |
| R15 | 不需要使用者介入可以產出符合要求的成果；需要授權時停下來提出明確請求 | 23 |
| R16 | 不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩 | 21, 23 |
| R17 | 選這項的原因：使用者指定最優先；它是 19 個症狀 item 的機制源頭，稽核（item A／A2／B／C 節）已完成，可直接進 Contract。 | 範圍外：這是選項理由的說明，非待驗收的行為要求 |
| R18 | 先閱讀目標專案的 `README.md`，確認完成條件；稽核 `synology-git-backend.ps1`、`SKILL.md`、相關測試、permission hooks、呼叫端及 repo 實際發布拓撲。 | 範圍外：已完成的只讀稽核（本 item 的 A、A2、B、C 節）與 `/project-run` 載入時讀 README 的動作，不是待驗收的成果 |
| R19 | 特別調查：`sync-upload-ahead -DryRun` 有無預演效果；`publish -Paths`、`-IgnoreNoise`、`-Force` 的範圍與安全差異；非 bare 已 checkout repo 與雙跳發布；hook 與 SKILL 合法呼叫形式是否一致；成功、部分成功、回應遺失與重試是否重複 commit 或錯報成功；是否有可由固定契約取代的重複診斷與人工決策。 | 1-12 |
| R20 | 先提出已證實的缺陷、對應證據、最小修正方案及驗收測試，再開始修改。 | 17, 24 |
| R21 | 優先修正既有 action、結果格式、錯誤處理、呼叫契約及測試，只有證明既有能力不足才新增最小必要能力；不得只增加自然語言規則而不測試程式行為；不得另建平行發布引擎或重複狀態管理系統。 | 17 |
| R22 | 不得把 `-Force` 當通用解法、不得假設 `-DryRun` 有效，也不得為了通過發布而清理、覆寫、stash、reset 或提交其他 Agent 的變更；不得擴大 permission allow rules，權限拒絕時先確認合法呼叫形式及拒絕原因。 | 1, 5, 20, 23 |
| R23 | 修改後同步更新必要文件與測試，執行相關回歸測試，並以實際證據驗收。 | 11, 15, 21 |
| R24 | 不要為了驗證而擅自發布到真實遠端、操作其他 Agent 的檔案或執行破壞性動作；需要授權時先停止並提出明確請求。 | 19, 20, 23 |
| R25 | 完成條件：明確的發布生命週期、action 選擇規則、停止條件及完成條件；Dry-run 真實行為已證實且零副作用；範圍外變更不會被意外提交或修改；權限拒絕及發布失敗不再引發無限嘗試；結果能區分完整成功、已同步、阻擋、失敗及部分成功；重試前先查明實際狀態；關鍵行為有自動化測試，文件、實作及 hooks 一致。 | 1-12 |
| R26 | 請依照專案既有 Contract → Plan → Execute → QA 流程執行；Contract 與 QA 不可省略，Plan 與 Execute 的工作量依任務複雜度決定。 | 22, 24 |
| R27 | 先完成只讀稽核及計畫，再依計畫實作。若發現原規格與實際架構衝突，先列出證據與最小修正建議，不得自行擴大範圍。 | 18 |
| R28 | 最終回報只需包含：已證實的根因、實際修改、測試結果、尚未解決的阻擋，以及是否已完成真實發布驗證。不得把未執行的驗證描述成已通過。 | 19, 23；最終回報本身的內容與措辭為範圍外：它寫在總檢查與收尾之後，是收尾後才有的事，不是總檢查當下能判定的成果 |
| R29 | 希望先完成 synology-git-backend 新 SPEC 的CHECK 然後再用 CHECK 來協助 SPEC 的實現 | 16 |
| R30 | 依照 SPEC 處理；遇到缺口先自己走現成的工具，不把工作轉給使用者。 | 18；其餘為範圍外：這是 `/project-run` 的流程規則（SKILL 的「何時問使用者」節），不是本任務的產出 |
| R31 | 本機 clone：「直接用 backend 寫 NAS（建議）」（2026-10-20 使用者回答 AskUserQuestion 的逐字選項） | 範圍外：這是執行時改檔與發布的操作路徑（本次已照做），不是待驗收的成果；不使用 backend 以外的 ssh 由安全與授權那條驗收標準驗收：23 |
| R32 | `C14-sidecar-under-force` 留到本項 Plan 再決定；本項進 Plan 時必須先處理此題，不得讓 C14 維持無 AC 對應。（2026-10-21 使用者裁示的逐字意旨） | 25 |
| R33 | CHECK 排法：「拆成獨立 item 先做（建議）」；CHECK 範圍：「機械腳本＋題目＋指令檔＋manifest（建議）」（2026-10-20 使用者回答的逐字選項） | 16 |

## 進度紀錄（2026-10-20，一般 session 手動流程，不用 /project-run）

### Contract 階段（完成，已停下回報）

- 機械檢查：`check-contract-ready.ps1 -ItemPath <本 item>` 輸出 `GREEN: Contract is ready (24 acceptance criteria, 17 correspondence rows)`。第一次跑為 RED（範圍寫成 `1 to 12` 解析不了、R17 缺「範圍外」標記），改成 `1-12`／`1-16` 與「範圍外：」後 GREEN。
- Contract commit：`735bed8`（`fd9d71b..735bed8  master -> master`），經 `write-commit` 發布到 agent-space-rumi。此為 Contract 本身，不計入 Contract 第 19 條「真實遠端發布驗證僅一次」。
- 發布時的實際事件（機制問題，供 Plan／測試參考）：
  1. 本機無 `%APPDATA%\synology-git-backend\config.json`，`write-commit` 報 `Identity config not found`；改以明示 `-RemoteHost/-Port/-SshUser/-SshKey` 呼叫。未新增 config，是否建立待使用者裁示。
  2. baseline 守衛拒絕覆寫（`no baseline recorded`），這是已登記的「no baseline」反覆問題；實測重現了 Contract 第 7 條所針對的一類情境（守衛行為本身正確，缺的是取得 baseline 的固定手段）。處理方式：下載遠端版本，用 diff 確認遠端內容是本機版本的前綴、僅本機多出新增的 Contract 段落（遠端無任何被覆蓋的行），確認本機版本取代遠端後才加 `-Force` 重送；hook 未阻擋。守衛留下的 `.remote-latest` 暫存檔已刪除。
  3. 發布後本機 clone 落後遠端一個 commit（735bed8），待下次 pull 同步。
- 下一步（待使用者說「繼續」）：Plan——在本 item 寫 `### Plan`：缺陷↔改動↔測試對照表（Contract 第 17 條）與 Execute 順序（先離線測試基礎設施，再逐項先重現後修，最後 gate），寫完停下回報。
- 尚未執行：Plan、Execute、測試、gate、QA、真實遠端發布驗證，皆未開始，無任何驗證被描述為已通過。

## 追記（2026-10-20，另一 session）

- backend 已新增 mutating action `rebase-continue`（v2.18.0，見 [archive/done-backend-rebase-continue-action-20261020.md](../archive/done-backend-rebase-continue-action-20261020.md)），起因是 agent-workspace 主工作樹被 publish 的 `pull --rebase --autostash` 卡在衝突。本 Contract 的 AC1（DryRun）、AC2（單一結果輸出）實作時請一併涵蓋此 action；版本起點因此變為 v2.18.0（此句已被 AC14 的固定起點 v2.23.0 取代）。根因仍由 Plan (4) 處理。

## 追記（2026-10-20，/auto-project-run 第二輪）：先建 CHECK 再實作

使用者原文：「希望先完成 synology-git-backend 新 SPEC 的CHECK 然後再用 CHECK 來協助 SPEC 的實現」

AskUserQuestion 回答（逐字）：
- CHECK 排法：「拆成獨立 item 先做（建議）」——`/sgb-spec-gate` 拆到 [[todo-sgb-spec-gate-20261020]] 先做，對現行 backend 跑出的 MISMATCH 清單即紅燈基準。
- CHECK 範圍：「機械腳本＋題目＋指令檔＋manifest（建議）」。
- 執行方式：「照你的建議但是中間沒事不要停下來問」——維持一般 session 手動流程、不呼叫 /project-run；但各步之間沒有需要授權或裁示的事就直接接續下一步，不停下來問（覆蓋本 Contract AC24／R2「每步完成即停下回報」中「停下」的部分；只在需要授權、hook 阻擋或與 SPEC 衝突時停）。
- 本機 clone：「直接用 backend 寫 NAS（建議）」。

對本項的影響：本項 Plan 以 [[todo-sgb-spec-gate-20261020]] 的 MISMATCH 清單為輸入，逐條修到 gate PASS；AC16 的 gate 建置部分由該 item 產出，本項只需在收尾時確認 gate exit 0、故意破壞測試會 FAIL、新鮮 subagent 對 sgb-2..9 答是。本項在該 item 完成前不進 Plan。

## 追加（2026-10-21，/auto-project-run 第 4 輪裁示）

- gate 的 `C14-sidecar-under-force`（帶強制旗標上傳時不更新 `.basehash`，下一次正常上傳誤判遠端已變而拒絕、又逼出強制旗標；SPEC §4、§8 第 6 類）目前沒有對應 AC（見 [[todo-sgb-spec-gate-20261020]] 紅燈對照表）。使用者裁示：**留到本項 Plan 再決定**（選項：補一條 AC，或認定非 SPEC 要求而從 gate 拿掉 C14）。本項進 Plan 時必須先處理此題，不得讓 C14 維持無 AC 對應。
- gate 對 backend v2.19.0（新增 `merge-ff`）實跑仍為 `mismatches=21`；`merge-ff` 併入 C03／C13 既有行。新增違規不增加計數的問題記於 [[todo-sgb-spec-gate-regression-guard-20261021]]。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-publish-contract-spec-20261020.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-sgb-publish-contract-spec | `delegate/ts-cls-sasm-sgb-publish-contract-spec/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-sgb-publish-contract-spec executor=mac-mini reason=same failure: [C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |

## 2026-10-27 使用者裁示

2026-10-27 `/auto-project-run` 第 13 輪步驟 4：同輪對同類裁示題，使用者回答「依照 SPEC 處理」，並指示「不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩」「遇到缺口先自己走現成的工具，不把工作轉給使用者」。本項原寫「需使用者裁示」的下一步，改由 `/project-run` 依 `Synology-git-backend-SPEC.md` 與本專案核心文件自行決定，不再回頭問使用者。

## State Tracker

- 本地佇列：已回收 0、待回收 0、BLOCKED 1（無法取消）、取消 0；`--handoff` 完成，分類由 `/project-run` 自己做
- 流程：`/project-run`，Contract 修訂（header、AC24、R1／R2）已 check-contract-ready GREEN 並發布（上游 `0bbcf63`）；重現紀錄已發布到 20261025 item（`fbbfb3b`）；已轉資料夾 item（`158d5e6`）；Contract 審查：舊週期第 2 輪 STOP、已寫交接紀錄；新週期第 1 輪 Q2 否（AC14 無固定起點，已改 v2.23.0）、第 2 輪三題全是，PASS，Contract 定案（25 條驗收、33 列對照）；baseline 已跑完（見 Session Log）；Reuse／Plan／Divide 已寫入下方 `## Plan`；execute-target 已建（target-20261027-sgb-publish-contract）；b1-test-harness COMPLETE 並發布（c203e08）；b2-result-dryrun COMPLETE 並發布（9280778）；b3-retry-hop COMPLETE 並發布（4dc762f）；b4-paths-noise-sidecar COMPLETE 並發布（70c6cf5）；b5-ssh-failclosed COMPLETE 並發布（ac9a449）；b6-verify-nasrev COMPLETE 並發布（7a8af96）；b7-docs-retire-version COMPLETE 並發布（6d039e4，版本 v2.24.0）；b8-spec-gate-live COMPLETE 並發布（6dbd463，真實發布驗證恰一筆）；b6r-nasrev-parse（b6 返工，修 nas-rev-sync 的 ls-remote 解析與 0/0 計數）COMPLETE 並發布（edb98c9）；下一步：最終檢查——check-references、run-self-tests／run-offline 以 record-command 記錄、check-gate-ready、sgb-2..9 fresh subagent、/gate-qa、收尾；b7 另須處理 README 的 `## Upstream baseline rule` 標題（check-asset-shape 紅，AC15／AC21）

## Plan（execute-division，2026-10-27）

**Reuse 決定**：全部沿用既有資產、不新建引擎——`synology-git-backend.ps1` 就地改（AC17）；`tests/spec-gate/check-sgb-spec.ps1` 與 `commands/sgb-spec-gate.md`、manifest 項已存在（baseline C15 全 OK），AC16 只補缺的檢查與破壞驗證；測試沿用 `tests/self` 既有寫法與 `tests/` 目錄；runner 新增一支 `tests/run-offline.ps1`（AC15 要求，既有 `run-self-tests.ps1` 對 15 支 baseline 紅檔永遠紅，已另有 `todo-sgb-selftest-baseline-red-20261021`，不在本項修）。不採用：新發布引擎、新狀態系統、改 wrapper／hooks／呼叫端（AC20）。

**C14 對 AC25 的決定**：`-Force` 上傳成功後也寫 `.basehash`（內容為剛上傳內容的 hash），`-Force` 仍只免 baseline、`-BaseCommit` 守衛不免；由 B4 的離線測試（標 `SPEC-8.6`）證明。

**AC 與 branch 對應**（序列執行，同一支 .ps1 不平行）：

| branch | 內容 | AC |
|---|---|---|
| b1-test-harness | 離線測試共用夾具（本機暫存 bare＋non-bare 模擬 NAS／upstream、ssh stub）、`tests/run-offline.ps1`、既有測試加 `# Mode:`／`# SPEC-8.<n>` 標記、寫死 `C:\Users\<name>` 路徑改可攜 | 15 |
| b2-result-dryrun | 單一結果輸出函式（12 欄 JSON、五種 status、exit 一對一、`-WarnOnPushFailure` 不吞 PARTIAL）；每個 mutating action 的 `-DryRun` 零副作用或 BLOCKED | 1, 2 |
| b3-retry-hop | 重試前查狀態（ALREADY_SYNCED、只補 push、`remove-commit` 不假 COMPLETED）；雙跳第二跳失敗回 PARTIAL＋唯一 `safe_next_action` | 3, 4 |
| b4-paths-noise-sidecar | `-IgnoreNoise` 不 autostash 不建議 stash；publish 系缺 `-Paths` fail closed、移除 `git add -A`；`-Force` 上傳後 `.basehash` 一致 | 5, 6, 25 |
| b5-ssh-failclosed | 探測失敗與不存在可區分（baseline guard、`remove-commit`、取鎖）；`Invoke-PublishCore` finally 的 ssh 加 `LogLevel=ERROR` 且不丟例外 | 7, 8 |
| b6-verify-nasrev | `verify-published` 改 `merge-base --is-ancestor`；`nas-rev-sync` 真唯讀 | 9, 10 |
| b7-docs-retire-version | 文件矛盾與死碼、action 選擇表與 SPEC 基準版本、`native-publish-verify.ps1` 退役到 archive、版本 > v2.23.0 且 header／describe／SKILL 一致、SKILL／README 與程式交叉核對 | 11, 12, 13, 14, 21 |
| b8-spec-gate-live | `/sgb-spec-gate` 補齊與破壞驗證、缺陷↔改動↔測試對照表、衝突紀錄、`/tmp/sgb-*` live 測試與恰一筆 agent-space-rumi 真實發布驗證紀錄、不碰範圍前後比對 | 16, 17, 18, 19, 20, 23 |

AC22、AC24 由總檢查與收尾負責（AC24 已成立：Contract 先於目標檔變更）。

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-sgb-publish-contract-spec-20261020.md | simply-1 | no | evidence: item:290, item:338, item:358 | deviation: AC24 still requires "no /project-run, stop after each step" and a `check-contract-ready.ps1` GREEN gate, but later rulings in the same item override the first part and the second has no pointer in the user-quote table or the SPEC.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

處理結果（2026-10-27，/project-run）：AC24 已刪掉「不呼叫 /project-run、每步停下回報」與無出處的 `check-contract-ready.ps1` GREEN 閘，只留 SPEC 要求的「Contract 先 commit 才動目標檔」；R1／R2 改標範圍外並寫理由；header 執行方式改為 `/project-run`。未新增機制補償。

## Session Log

- 2026-10-27 collect ts-cls-sasm-sgb-publish-contract-spec BLOCKED secs=288 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-27 `/local-item --handoff`：無處理中或待處理 task，BLOCKED 的分類 task 不可取消，不再重上佇列；其工作由 `/project-run` 自己做。
- 2026-10-27 Contract 修訂（使用者指出 AC24 簡化檢查 no）：刪掉被 2026-10-21／2026-10-27 裁示覆蓋的「不呼叫 /project-run、每步停下回報」與無出處的 `check-contract-ready.ps1` GREEN 閘（機械檢查仍照跑，但不是驗收標準）；AC24 只留 SPEC 要求的「Contract 先 commit 才動目標檔」；R1／R2 改標範圍外並寫理由，header 的執行方式改為 `/project-run`。
- 2026-10-27 本輪現場重現（機制缺口再發）：`fetch-upstream-ref` 回報上游 `20f141e`，`read -Ref` 讀到的上游實為 `3ba0760`。成因同 [[todo-sgb-fetch-upstream-ref-stale-when-clone-origin-is-nas-main-tree-20261025]]（clone 的 origin 是落後的 NAS 主樹，`read -Ref` 問的是真上游）。本輪發布一律以 `read -Ref` 印出的 `ref-commit` 當 `-BaseCommit`；機制本身留在該 item 修，已追記重現。

Label: contract-ready
Recorded command: powershell -NoProfile -Command & 'C:\Users\rumilu\.claude\agent-framework\skills\project-run\script\check-contract-ready.ps1' -ItemPath 'C:\Users\rumilu\.claude\agent-space-rumi\project\synology-agent-script-maintain\items\todo-sgb-publish-contract-spec-20261020.md'; exit 
```text
GREEN: Contract is ready (24 acceptance criteria, 17 correspondence rows)
```
exit=0
- 2026-10-27 發布前發現本機副本落後上游：上游已有 `## 簡化檢查` 段與「待回收 1」的佇列列，本機副本沒有；以上游為底重套本輪修訂後再發布（backend 的 baseline 守衛攔下直接覆寫）。
- 2026-10-27 轉資料夾 item：`items/todo-sgb-publish-contract-spec-20261020/item.md`（純 rename、內容逐字），STATE 連結已更新並發布（`158d5e6`）。注意：`write-commit` 不讀 `-Paths`（只提交 `-RemotePath`），多檔變更改用 `write`／`remove` 後 `publish -Paths`。
- 2026-10-27 Contract 審查第 1 輪（`check-contract-review.ps1 -Dispatch`／`-AnswerFile`，fresh agent）：Q1 否（對照表漏了原文的調查／完成條件／最終回報等句與 2026-10-20、2026-10-27 的使用者話）、Q2 否（AC19 寫成「要等發布後才成立」）、Q3 是；CONTINUE。已補 R18～R30 並把 AC19 改成總檢查當下可判定的寫法（真實發布驗證在執行階段完成、item 內恰一筆）；`check-contract-ready` GREEN（24 條驗收、30 列對照）；下一步：發布後 `-Dispatch` 第 2 輪。
NAS 主工作樹落後（HEAD `3ba0760`、上游 `750dbd6`）使 baseline 守衛拒絕；用現成的 `merge-ff -BranchName origin/master` 快轉後，以 `-BaseCommit 750dbd68…`、不帶強制旗標發布，上游 `750dbd6..0bbcf63`。同輪把重現紀錄追記到 [[todo-sgb-fetch-upstream-ref-stale-when-clone-origin-is-nas-main-tree-20261025]] 並發布（`0bbcf63..fbbfb3b`）。

Label: contract-ready-after-review-1
Recorded command: powershell -NoProfile -Command & 'C:\Users\rumilu\.claude\agent-framework\skills\project-run\script\check-contract-ready.ps1' -ItemPath 'C:\Users\rumilu\.claude\agent-space-rumi\project\synology-agent-script-maintain\items\todo-sgb-publish-contract-spec-20261020\item.md'; exit $LASTEXITCODE
```text
GREEN: Contract is ready (24 acceptance criteria, 30 correspondence rows)
```
exit=0

Label: contract-ready-after-review-2
Recorded command: powershell -NoProfile -Command & 'C:\Users\rumilu\.claude\agent-framework\skills\project-run\script\check-contract-ready.ps1' -ItemPath 'C:\Users\rumilu\.claude\agent-space-rumi\project\synology-agent-script-maintain\items\todo-sgb-publish-contract-spec-20261020\item.md'; exit $LASTEXITCODE
```text
GREEN: Contract is ready (25 acceptance criteria, 33 correspondence rows)
```
exit=0

Label: contract-ready-after-review-3
Recorded command: powershell -NoProfile -Command & 'C:\Users\rumilu\.claude\agent-framework\skills\project-run\script\check-contract-ready.ps1' -ItemPath 'C:\Users\rumilu\.claude\agent-space-rumi\project\synology-agent-script-maintain\items\todo-sgb-publish-contract-spec-20261020\item.md'; exit $LASTEXITCODE
```text
GREEN: Contract is ready (25 acceptance criteria, 33 correspondence rows)
```
exit=0

Label: baseline-self-tests
Recorded command: powershell -NoProfile -Command & 'C:\Users\rumilu\.claude\agent-framework\skills\execute-item\script\run-self-tests.ps1' -AssetPath 'C:\Users\rumilu\.claude\agent-space-rumi\skill\synology-git-backend'; exit $LASTEXITCODE
```text
RED check-remote-sync-paths-and-eol.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
GREEN fetch-upstream-ref-no-identity-config.ps1
GREEN publish-restore-local-copy.ps1
RED run-regression-pull-autostash.ps1: timeout after 120s
RED synology-git-backend-bullet-2.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
RED synology-git-backend-call-convention-v2171.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
GREEN synology-git-backend-merge-ff-v2190.ps1
RED synology-git-backend-new-coauthoredby-fallback-removed.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
RED synology-git-backend-new-companion-connection-defaults.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
RED synology-git-backend-new-companion-contract-plan-pointer.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
RED synology-git-backend-new-companion-no-modify-main.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
RED synology-git-backend-new-companion-stat-truncation-trap.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
RED synology-git-backend-new-companion-two-interfaces.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
RED synology-git-backend-new-identity-defaults-v2160.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
GREEN synology-git-backend-new-invoke-publishcore-staged-fix.ps1
GREEN synology-git-backend-new-local-path-normalizer-v2132.ps1
RED synology-git-backend-new-native-publish-verify-recommend.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
GREEN synology-git-backend-new-publish-staged-deletion-v2130.ps1
GREEN synology-git-backend-new-remote-root-normalizer-v2131.ps1
RED synology-git-backend-new-section-summary.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
RED synology-git-backend-pull-autostash-v2170.ps1: network/remote command in source ('git pull'); a self-test only reads the local working tree
GREEN synology-git-backend-read-ref-v2200.ps1
RED synology-git-backend-rebase-continue-v2180.ps1: network/remote command in source ('ssh'); a self-test only reads the local working tree
GREEN synology-git-backend-spec-gate-no-new.ps1
GREEN upload-guard-behavior.ps1
GREEN upload-guard-runner-scope.ps1
GREEN upload-guard-static.ps1
GREEN upstream-baseline-behavior.ps1
GREEN upstream-baseline-static.ps1
SELF-TESTS: run=29 green=14 red=15
SELF-TESTS-EXIT: 1
```
exit=1

Label: baseline-spec-gate
Recorded command: powershell -NoProfile -Command & 'C:\Users\rumilu\.claude\agent-space-rumi\skill\synology-git-backend\tests\spec-gate\check-sgb-spec.ps1'; exit $LASTEXITCODE
```text
USAGE: SPEC file not found: ''
check-sgb-spec.ps1 -SpecPath <SPEC.md> [-BaseRef <git ref>] [-DeployRoot <dir>] [-SkillRoot <dir>] [-RepoRoot <dir>] [-BaselineFile <subjects.txt>]
```
exit=2

Label: baseline-spec-gate-2
Recorded command: powershell -NoProfile -Command & 'C:\Users\rumilu\.claude\agent-space-rumi\skill\synology-git-backend\tests\spec-gate\check-sgb-spec.ps1' -SpecPath 'C:\Users\rumilu\.claude\agent-space-rumi\project\synology-agent-script-maintain\Synology-git-backend-SPEC.md' -BaselineFile 'C:\Users\rumilu\.claude\agent-space-rumi\skill\synology-git-backend\tests\spec-gate\baseline-subjects.txt'; exit $LASTEXITCODE
```text
INFO C02-actions 26 actions in ValidateSet
OK C02-mutating-subset 15 mutating actions all in ValidateSet
OK C02-required-action rebase-continue present in ValidateSet and mutatingActions
OK C02-classified all 26 actions classified (15 mutating, 11 read-only)
MISMATCH AC1 C03-dryrun mutating actions that never read $DryRun (silently execute): write,remove,move,publish,archive-plan,push-files,delete-branch,write-commit,remove-commit,nas-commit-native,sync-upload-ahead,rebase-continue,merge-ff
SUBJECT C03-dryrun write
SUBJECT C03-dryrun remove
SUBJECT C03-dryrun move
SUBJECT C03-dryrun publish
SUBJECT C03-dryrun archive-plan
SUBJECT C03-dryrun push-files
SUBJECT C03-dryrun delete-branch
SUBJECT C03-dryrun write-commit
SUBJECT C03-dryrun remove-commit
SUBJECT C03-dryrun nas-commit-native
SUBJECT C03-dryrun sync-upload-ahead
SUBJECT C03-dryrun rebase-continue
SUBJECT C03-dryrun merge-ff
MISMATCH AC2 C04-result-fields no single function defines all 12 SPEC section 6 fields; fields absent from the whole script: repo,branch,action,requested_paths,published,verified,side_effects,requires_user_authorization,safe_next_action
SUBJECT C04-result-fields repo
SUBJECT C04-result-fields branch
SUBJECT C04-result-fields action
SUBJECT C04-result-fields requested_paths
SUBJECT C04-result-fields published
SUBJECT C04-result-fields verified
SUBJECT C04-result-fields side_effects
SUBJECT C04-result-fields requires_user_authorization
SUBJECT C04-result-fields safe_next_action
MISMATCH AC2 C04-statuses status values never produced in code: COMPLETED,ALREADY_SYNCED,BLOCKED
SUBJECT C04-statuses COMPLETED
SUBJECT C04-statuses ALREADY_SYNCED
SUBJECT C04-statuses BLOCKED
MISMATCH AC2 C04-partial-exit -WarnOnPushFailure downgrades a push failure to a warning with exit 0; no structured result function, so PARTIAL (non-zero) is never produced
SUBJECT C04-partial-exit WarnOnPushFailure
MISMATCH AC5 C05-stash-advice git stash push/pop/apply text in code (lines 1272,1440)
SUBJECT C05-stash-advice (a) SSH stash them first: ssh ... 'cd $RemoteRoot && git stash push -u -- <noise-paths>'
SUBJECT C05-stash-advice Write-Output "WARNING: autostash could not re-apply cleanly after the rebase -- another session's uncommitted changes are kept in the newest 'git stash' entry on the NAS (and may carry conflict markers). The rebase and the commit are fine; resolve with 'git stash pop' there. The push below still runs."
MISMATCH AC5 C05-autostash command lines that run pull --rebase --autostash (lines 1432,1436,2522)
SUBJECT C05-autostash Invoke-SSH -RemoteCmd "cd $RemoteRoot && git pull --rebase --autostash origin $pq" -Desc 'pull --rebase'
SUBJECT C05-autostash Invoke-SSH -RemoteCmd "cd $RemoteRoot && git pull --rebase --autostash origin" -Desc 'pull --rebase'
SUBJECT C05-autostash if ((Invoke-RcRaw "cd '$RemoteRoot' && git pull --rebase --autostash $UpstreamRemote $BranchName") -ne 0) {
MISMATCH AC6 C05-add-all unscoped git add -A fallback command (lines 1357)
SUBJECT C05-add-all Invoke-SSH -RemoteCmd "cd $RemoteRoot && git add -A" -Desc 'git add -A' | Out-Null
MISMATCH AC8 C05-ssh-loglevel & ssh without -o LogLevel=ERROR (lines 1501)
SUBJECT C05-ssh-loglevel & ssh -p $Port -i $SshKeyPath "${SshUser}@${RemoteHost}" "rm -f $tmpRemote $tmpRemote.paths" 2>$null | Out-Null
MISMATCH AC7 C06-silent-probe Invoke-SSH-Silent returns an empty string on ssh failure (failure is indistinguishable from "absent")
SUBJECT C06-silent-probe Invoke-SSH-Silent
MISMATCH AC9 C07-verify-published verify-published does not use merge-base --is-ancestor (compares HEADs for equality)
SUBJECT C07-verify-published verify-published
MISMATCH AC10 C08-nas-rev-sync nas-rev-sync runs git fetch (updates FETCH_HEAD / remote-tracking refs) although documented read-only
SUBJECT C08-nas-rev-sync nas-rev-sync
MISMATCH AC11 C09-action-count header says 17 Actions, ValidateSet has 26
SUBJECT C09-action-count header
MISMATCH AC11 C09-dead-claude-skills code branches on the claude-skills repo path, which no longer exists (lines 713,1109)
SUBJECT C09-dead-claude-skills if ($RemoteRoot -ne '/home/jenkins/claude-skills') { return }
SUBJECT C09-dead-claude-skills if ($Action -notin @('rev-parse', 'diff-paths') -and $RemoteRoot -eq '/home/jenkins/claude-skills') {
MISMATCH AC11 C09-force-contradiction script says -Force bypasses taxonomy in one place and never bypasses it in another
SUBJECT C09-force-contradiction Force
OK C09-skill-actions every action is listed in SKILL.md
OK C09-readme-actions every action is listed in README.md
OK C09-describe-capabilities describe capabilities cover every action
OK C10-safe-next-action safe_next_action documented
OK C10-spec-reference SPEC referenced
INFO C10-force-mention SKILL.md:27 (judge under sgb-5)
INFO C10-force-mention SKILL.md:35 (judge under sgb-5)
INFO C10-force-mention SKILL.md:36 (judge under sgb-5)
INFO C10-force-mention SKILL.md:42 (judge under sgb-5)
INFO C10-force-mention SKILL.md:47 (judge under sgb-5)
INFO C10-force-mention SKILL.md:109 (judge under sgb-5)
INFO C10-force-mention SKILL.md:111 (judge under sgb-5)
INFO C10-force-mention README.md:8 (judge under sgb-5)
INFO C10-force-mention README.md:10 (judge under sgb-5)
INFO C10-force-mention README.md:15 (judge under sgb-5)
MISMATCH AC13 C11-parallel-engine native-publish-verify.ps1 still sits in the skill directory (parallel publish engine, SPEC section 2.1)
SUBJECT C11-parallel-engine native-publish-verify.ps1
MISMATCH AC13 C11-parallel-engine-doc README/SKILL still reference native-publish-verify
SUBJECT C11-parallel-engine-doc docs
OK C12-version header, describe and SKILL all 2.23.0
INFO C12-base-version no -BaseRef given; version-bump rule skipped
MISMATCH AC15 C13-test-markers test files without '# Mode:' marker: [check-asset-shape.tests.ps1, check-remote-sync.tests.ps1, check-version-and-publish-scope.tests.ps1, hook-version-check.tests.ps1, identity-defaults-live.tests.ps1, identity-defaults.tests.ps1, local-path-normalizer.tests.ps1, merge-ff.tests.ps1, nas-rev-sync.tests.ps1, nas-sync-actions.tests.ps1, publish-dir-prefix-nested.tests.ps1, publish-many-paths.tests.ps1, publish-pull-autostash.tests.ps1, publish-staged-deletion.tests.ps1, publish-temp-worktree.tests.ps1, rebase-continue.tests.ps1, remote-root-normalizer.tests.ps1, remove-prune-and-write-verify.tests.ps1]; without '# SPEC-8.<n>' marker: [check-asset-shape.tests.ps1, check-remote-sync.tests.ps1, check-version-and-publish-scope.tests.ps1, hook-version-check.tests.ps1, identity-defaults-live.tests.ps1, identity-defaults.tests.ps1, local-path-normalizer.tests.ps1, merge-ff.tests.ps1, nas-rev-sync.tests.ps1, nas-sync-actions.tests.ps1, publish-dir-prefix-nested.tests.ps1, publish-many-paths.tests.ps1, publish-pull-autostash.tests.ps1, publish-staged-deletion.tests.ps1, publish-temp-worktree.tests.ps1, rebase-continue.tests.ps1, remote-root-normalizer.tests.ps1, remove-prune-and-write-verify.tests.ps1]
SUBJECT C13-test-markers check-asset-shape.tests.ps1
SUBJECT C13-test-markers check-remote-sync.tests.ps1
SUBJECT C13-test-markers check-version-and-publish-scope.tests.ps1
SUBJECT C13-test-markers hook-version-check.tests.ps1
SUBJECT C13-test-markers identity-defaults-live.tests.ps1
SUBJECT C13-test-markers identity-defaults.tests.ps1
SUBJECT C13-test-markers local-path-normalizer.tests.ps1
SUBJECT C13-test-markers merge-ff.tests.ps1
SUBJECT C13-test-markers nas-rev-sync.tests.ps1
SUBJECT C13-test-markers nas-sync-actions.tests.ps1
SUBJECT C13-test-markers publish-dir-prefix-nested.tests.ps1
SUBJECT C13-test-markers publish-many-paths.tests.ps1
SUBJECT C13-test-markers publish-pull-autostash.tests.ps1
SUBJECT C13-test-markers publish-staged-deletion.tests.ps1
SUBJECT C13-test-markers publish-temp-worktree.tests.ps1
SUBJECT C13-test-markers rebase-continue.tests.ps1
SUBJECT C13-test-markers remote-root-normalizer.tests.ps1
SUBJECT C13-test-markers remove-prune-and-write-verify.tests.ps1
MISMATCH AC15 C13-categories SPEC section 8 categories with no marked test: 2,3,4,5,7
SUBJECT C13-categories 2
SUBJECT C13-categories 3
SUBJECT C13-categories 4
SUBJECT C13-categories 5
SUBJECT C13-categories 7
MISMATCH AC15 C13-hardcoded-path tests hard-code a C:\Users\<name> path: check-remote-sync.tests.ps1, local-path-normalizer.tests.ps1, nas-sync-actions.tests.ps1
SUBJECT C13-hardcoded-path check-remote-sync.tests.ps1
SUBJECT C13-hardcoded-path local-path-normalizer.tests.ps1
SUBJECT C13-hardcoded-path nas-sync-actions.tests.ps1
MISMATCH AC15 C13-offline-runner no offline-only test runner (tests\**\run-offline*.ps1)
SUBJECT C13-offline-runner run-offline
INFO C13-live-test read-ref.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test upload-guard.tests.ps1 is Live (not executed by the gate)
MISMATCH AC-NONE C14-sidecar-under-force baseline sidecar (.basehash) is written only when -not $Force (lines 1705,1780,2051,2426); SPEC section 4/8 cat.6 baseline rule; no main-item AC covers it -> amend the main Contract
SUBJECT C14-sidecar-under-force if ($newHash) { Set-Content -Path $baseHashFile -Value $newHash -Encoding ASCII -NoNewline }
SUBJECT C14-sidecar-under-force if ($newHash) { Set-Content -Path $baseHashFile -Value $newHash -Encoding ASCII -NoNewline } #2
SUBJECT C14-sidecar-under-force if ($newHash) { Set-Content -Path "$($it.local).basehash" -Value $newHash -Encoding ASCII -NoNewline }
SUBJECT C14-sidecar-under-force if ($newHash) { Set-Content -Path "$($it.local).basehash" -Value $newHash -Encoding ASCII -NoNewline } #2
OK C15-skill-questions sgb-1..9 all present
OK C15-command commands\sgb-spec-gate.md present
OK C15-manifest install-items.json has the type:command entry
OK C15-deployed-copy deployed command copy is byte-equal to source
OK C16-skill-ascii SKILL.md is ASCII
OK C16-no-checklist no CHECKLIST.md
INFO C17-dynamic AC3 (retry checks state first), AC4 (second hop PARTIAL), AC17-AC20, AC22-AC24 are not statically checkable: judged by tests, sgb-2..9 and QA
SUMMARY mismatches=21 new=0 stale=0
```
exit=1

Label: baseline-consistency
Recorded command: powershell -NoProfile -Command & 'C:\Users\rumilu\.claude\agent-framework\skills\project-run\script\check-state-items-consistency.ps1' -ProjectPath 'C:\Users\rumilu\.claude\agent-space-rumi\project\synology-agent-script-maintain'; exit $LASTEXITCODE
```text
ORPHANED: items/README.md
ORPHANED: items/todo-backend-fetch-upstream-ref-and-merge-ff-miss-published-commit-20261027.md
ORPHANED: archive/README.md
DANGLING: archive/merged-backend-fetch-upstream-ref-and-merge-ff-miss-published-commit-20261027.md
DANGLING: items/todo-aw-local-clone-autocrlf-pushes-crlf-into-lf-files.md
DANGLING: items/todo-baseline-red-backend-selftests-network-token-and-autostash-timeout.md
DANGLING: items/todo-sgb-self-tests-15-red-pre-existing.md
DANGLING: items/todo-verify-published-default-target-wording-vs-contract-ac2.md
```
exit=1








## 交接紀錄

（2026-10-27，Contract 審查第 2 輪 STOP）

- 各輪結果：第 1 輪 Q1 否（對照表漏原文句）、Q2 否（AC19 寫成發布後才成立）、Q3 是 → CONTINUE；補 R18～R30、改寫 AC19。第 2 輪 Q1 否（沒有 2026-10-20「本機 clone：直接用 backend 寫 NAS」與 2026-10-21 C14 裁示的列）、Q2 否（AC19 結尾「最終回報明寫是否已完成真實發布驗證」在總檢查當下無法判定）、Q3 是 → STOP（no 數 2 未低於前一輪、Q2／Q1 連兩輪同樣原因答否）。
- 無效的做法：第 1 輪只補了第 1 輪點名的那幾句，沒有把 item 內所有使用者裁示（追記、AskUserQuestion 回答）一次對完，導致第 2 輪又找到新的漏列；AC19 只改掉「發布後才成立」的主體，留了最終回報子句。
- 本次已做的修正（交接前）：新增 R31（本機 clone 用 backend 寫 NAS，範圍外並寫理由）、R32（C14 裁示 → AC25）、R33（CHECK 排法與範圍 → AC16）；R28 的最終回報措辭標範圍外（收尾後才有）、保留不得誤報由 AC19／AC23 驗收；AC19 刪掉最終回報子句；新增 AC25（C14：帶強制旗標上傳後 `.basehash` 與內容一致、下一次正常上傳不被誤拒，離線測試證明），依 SPEC §4、§8 第 6 類決定補 AC、不從 gate 拿掉 C14。
- 下一步建議：`check-contract-ready` GREEN 後發布，`-Dispatch` 另起新週期、由新的 fresh reviewer 審；審查前先把 item 內所有「使用者裁示／回答」逐條對過對照表，避免再漏列。Plan 階段 gate 的 C14 要對到 AC25。

## Contract review log

Dispatch issued for round 1.

### Contract review round 1

```text
contract-review-1 | no | evidence: item.md:10-51, item.md:292-312, item.md:333, item.md:358 | deviation: The correspondence table (R1-R17) leaves out sentences of the user's verbatim instruction recorded in the item. It has no row and no out-of-scope mark for the original instruction text at item.md:10-51, one example is item.md:51 final-report sentence. The table also misses the 2026-10-20 instruction at item.md:333 and the 2026-10-27 instructions at item.md:358.
contract-review-2 | no | evidence: item.md:285, project-run SKILL.md section 15 point 2 | deviation: Criterion 19 can only be true after an outside event. It requires the one real remote publish to agent-space-rumi, with its commit SHA and verify output pasted into the item. Section 15 point 2 says a check that holds only after a publish is never a criterion; it must be recorded as post-closeout verification.
contract-review-3 | yes | evidence: item.md:277-290 | deviation:
```

Verdict: CONTINUE (round 1, no on question 1,2)
Script output (exit 1): CONTINUE: round 1, no on question 1,2; amend the Contract (SKILL section 15 point 6), run check-contract-ready.ps1, commit, then -Dispatch for a new fresh reviewer

Dispatch issued for round 2.

### Contract review round 2

```text
contract-review-1 | no | evidence: item.md:292-325, item.md:349-352, item.md:358 | deviation: The correspondence table (R1-R30) has no row and no out-of-scope mark for two user rulings recorded in the item: the 2026-10-20 answer about the local clone (use the backend to write the NAS, item.md:352) and the 2026-10-21 ruling that C14-sidecar-under-force stays undecided until this item's Plan and must not stay without an AC (item.md:358).
contract-review-2 | no | evidence: item.md:285, project-run SKILL.md section 15 point 2 | deviation: Criterion 19 ends with the clause that the final report states whether real publish verification was done. The final report is written only after the final check and closeout, so that clause cannot be judged when the final check runs, and it names no stored location.
contract-review-3 | yes | evidence: item.md:267-290 | deviation:
```

Verdict: STOP (round 2, no on question 1,2; (a) the no count (2) is not lower than the previous round's (2); (b) question 2,1 is no two rounds in a row for the same reason)
Script output (exit 4): STOP: round 2, no on question 1,2; (a) the no count (2) is not lower than the previous round's (2); (b) question 2,1 is no two rounds in a row for the same reason; write the handoff record (SKILL section 16); do not judge this rule not applicable and do not dispatch another round

Takeover cycle 1 started.

Dispatch issued for round 1.

### Contract review round 1

```text
contract-review-1 | yes | evidence: item.md:10-51 and item.md:53-57 against table rows R1-R33 at item.md:295-329; R18-R28 cover the verbatim instruction sentences, and R29-R33 cover the later user rulings | deviation:
contract-review-2 | no | evidence: item.md:280 (criterion 14), item.md:346, item.md:363 | deviation: Criterion 14 requires the version to be "incremented relative to this run's starting point", but it gives no fixed base to compare against. The item itself shows the base moving, from v2.17.1 to v2.18.0 (item.md:346) and then to v2.19.0 (item.md:363). The base-ref the gate script takes is never named, and the criterion is not written as the gate script's exit code. A reviewer cannot decide it objectively.
contract-review-3 | yes | evidence: item.md:265-290 (every judgment criterion names a location such as the SPEC sections, the item's recorded output, or the NAS git status comparison, and states what counts as yes) | deviation:
```

Verdict: CONTINUE (round 1, no on question 2)
Script output (exit 1): CONTINUE: round 1, no on question 2; amend the Contract (SKILL section 15 point 6), run check-contract-ready.ps1, commit, then -Dispatch for a new fresh reviewer

Dispatch issued for round 2.

### Contract review round 2

```text
contract-review-1 | yes | evidence: item.md:10-51 and item.md:53-57 and item.md:243-253 against table rows R1-R33 at item.md:295-329; R18-R28 cover the original instruction sentences, and R1-R17, R29-R33 cover the later rulings and quotes | deviation:
contract-review-2 | yes | evidence: item.md:265-291 (script- and test-decidable criteria are written as a named test's or script's result or exit code, e.g. AC1-10, 14, 15, 16, 21, 25; the two count-like criteria, AC15 and AC19, point to text stored in the item itself, and AC14 uses the fixed start point v2.23.0 decided by the gate script's exit 0); project-run SKILL.md section 15 points 2 and 7 | deviation:
contract-review-3 | yes | evidence: item.md:267-290 (each judgment criterion, e.g. AC11, 12, 17, 18, 20, 22, 23, 24, names the location to look at, such as the SPEC sections, the item's recorded output, NAS git status/stash list comparison or the settings diff, and states what counts as yes) | deviation:
```

Verdict: PASS (round 2, all three questions yes)
Script output (exit 0): PASS: round 2, all three questions yes; the Contract is fixed for the run

- 2026-10-27 b1-test-harness COMPLETE（execute-item）：`_audit.log` 行 `2026-10-27T08:54:00Z	exec-20261027-sgb-publish-contract-b1-test-harness	COMPLETE	items=50	user_prompt_hash=69fb30eb`；執行檔在 `executions/exec-20261027-sgb-publish-contract-b1-test-harness/`。發布 `c203e08`（23 檔，皆在 tests/ 下），`verify-published` OK。
  - spec-gate：C13-test-markers／C13-hardcoded-path／C13-offline-runner 修前 MISMATCH、修後 OK；C13-categories 仍缺 3、4、5（dry-run／冪等重試／雙跳，待 b2／b3 的行為修好後補離線測試，夾具已備）。baseline-subjects.txt 因此縮 24 行。
  - `tests/run-offline.ps1`：`OFFLINE-TESTS: run=9 green=8 red=1 skipped-live=13`。唯一紅是 `check-asset-shape.tests.ps1`（README 有 `## Upstream baseline rule` 標題，asset-set 不允許）；base 上同樣紅，非 b1 造成。AC15／AC21 要求離線測試全 exit 0，此項歸 b7（AC21 明列 check-asset-shape）處理。
  - tests/self：`SELF-TESTS: run=29 green=14 red=15`，仍是 15 支 baseline 紅（`todo-sgb-self-tests-15-red-pre-existing`），未修。
  - 發布經 `sync-upload-ahead -TempWorktree`（上游中途多一個無關 commit ac9d064）；NAS 主工作樹落後，已用 `merge-ff -BranchName origin/master` 快轉，本機 clone 同步到 c203e08。

- 2026-10-27 b2-result-dryrun COMPLETE（execute-item）：`_audit.log` 行 `2026-10-27T10:05:10Z	exec-20261027-sgb-publish-contract-b2-result-dryrun	COMPLETE	items=94	user_prompt_hash=d226713b`；執行檔在 `executions/exec-20261027-sgb-publish-contract-b2-result-dryrun/`（含 `b2-gate-before.txt`／`b2-gate-after.txt`／`b2-red-saved.txt`／`b2-runner.txt`／`b2-selftests.txt`）。發布 `9280778`（5 檔：backend、SKILL.md、dryrun-contract／result-contract 兩個測試、baseline-subjects.txt），`verify-published` OK。
  - spec-gate：C03-dryrun、C04-result-fields／result-used／statuses／partial-exit 修前 MISMATCH、修後 OK；`C13-categories 3` 由 SPEC-5 測試補上；`SUMMARY mismatches=14 new=0 stale=0`。
  - 修前 RED：dry-run 測試 40 FAIL／23 PASS；result 測試 12 FAIL／3 PASS。
  - `tests/run-offline.ps1`：`OFFLINE-TESTS: run=11 green=10 red=1 skipped-live=13`（唯一紅仍是 check-asset-shape 的 README 標題，歸 b7）。tests/self：`run=29 green=14 red=15`，同 baseline。
  - 決定：exit code COMPLETED／ALREADY_SYNCED 0、FAILED 1、BLOCKED 2、PARTIAL 3；`-DryRun` 對 7 個 action 做零副作用預演（remove、move、publish、revert-and-sync、remove-commit、nas-commit-native、fetch-upstream-ref），其餘 8 個回 BLOCKED `DRYRUN_UNSUPPORTED`；`verified` 目前只做推送後 ls-remote 探測，完整檢查留 b6。版本號不動（b7）。
  - 待辦：`baseline-subjects.txt` 檔頭仍寫 v2.19.0／21 mismatches（過時），b7 順手更新。

- 2026-10-27 b3-retry-hop COMPLETE（execute-item）：`_audit.log` 行 `2026-10-27T10:45:10Z	exec-20261027-sgb-publish-contract-b3-retry-hop	COMPLETE	items=94	user_prompt_hash=b3974f42`；執行檔在 `executions/exec-20261027-sgb-publish-contract-b3-retry-hop/`（`b3-gate-before.txt`／`b3-gate-after.txt`／`b3-red-tests.txt`／`b3-runner.txt`／`b3-selftests.txt`）。發布 `4dc762f`（backend、baseline-subjects.txt、retry-idempotent／two-hop-failure 兩個新測試），`verify-published` OK。
  - spec-gate：`C13-categories` 修前 `no marked test: 4,5`（mismatches=14）、修後 `OK all 8 SPEC section 8 categories have a marked test`（mismatches=13 new=0 stale=0）。
  - 修前 RED：retry-idempotent 11 FAIL；two-hop-failure 的 publish 推送被拒回 FAILED(exit 1) 而非 PARTIAL(exit 3)。
  - `tests/run-offline.ps1`：`OFFLINE-TESTS: run=13 green=12 red=1`（紅仍是 check-asset-shape README 標題，歸 b7）。tests/self：`run=29 green=14 red=15`，同 baseline。
  - 決定：publish／remove-commit commit 前先查狀態（已在 origin 回 ALREADY_SYNCED；已 commit 未推只補 push；remove-commit 只刪未追蹤路徑回 ALREADY_SYNCED，不假 COMPLETED）；publish 推送被拒回 PARTIAL（exit 3、verified=false、唯一 safe_next_action）；只補 push 的條件是有未推 commit 且範圍內路徑與 origin/<branch> 不同。SKILL.md 與版本號不動（b7）。

- 2026-10-27 b4-paths-noise-sidecar COMPLETE（execute-item）：`_audit.log` 行 `2026-10-27T11:43:56Z	exec-20261027-sgb-publish-contract-b4-paths-noise-sidecar	COMPLETE	items=94	user_prompt_hash=dba14eeb`；執行檔在 `executions/exec-20261027-sgb-publish-contract-b4-paths-noise-sidecar/`（`b4-red-tests.txt` 等）。發布 `70c6cf5`（10 檔，277 增／120 刪），`verify-published` OK。
  - 修前 RED：21 FAIL。spec-gate：`mismatches=13` → `mismatches=9 new=0 stale=0`（剩 9 條屬 b5／b6／b7）；baseline-subjects.txt 剛好縮 10 列。
  - `tests/run-offline.ps1` 唯一紅仍是 check-asset-shape README 標題（b7）；tests/self 仍 15 支 baseline 紅。
  - 決定：AC5 `-IgnoreNoise` 髒樹時略過 rebase 並印 NOTE、不 autostash、不建議 stash；上游已前進則回 PARTIAL（exit 3）；乾淨樹用一般 `git pull --rebase`。AC6 空 `-Paths` 回 BLOCKED／ARGUMENT_INVALID（exit 2，含 DryRun 與 nas-commit-native），移除 `git add -A` 後備。AC25 每次成功上傳（含強制旗標）都寫 `.basehash`，`-BaseCommit` 守衛不變。
  - 未對 NAS 實跑（歸 b8 的 live 驗證）：publish-pull-autostash（P1/P2/P4）、rebase-continue（R5）、nas-sync-actions、publish-staged-deletion 的 Live 測試。
  - 範圍外後果（AC20 不動）：不帶 `-Paths` 呼叫 `publish`／`nas-commit-native` 的呼叫端（例如 synology-agent-script 的 `git-sync-*`）現在會 BLOCKED；收尾時另開 item 歸檔，不在本輪修。b7 要更新檔頭仍提 autostash／`git add -A` 的註解。
- 2026-10-27 b5-ssh-failclosed COMPLETE（execute-item）：`_audit.log` 行 `2026-10-27T12:26:38Z	exec-20261027-sgb-publish-contract-b5-ssh-failclosed	COMPLETE	items=94	user_prompt_hash=abf6ee6a`；執行檔在 `executions/exec-20261027-sgb-publish-contract-b5-ssh-failclosed/`（`b5-red-tests.txt` 等）。發布 `ac9a449`（6 檔），`verify-published` OK。
  - 修前 RED：21 FAIL（探針失敗被當成不存在／LOCK_TIMEOUT、ssh stderr 讓 finally 炸掉）。spec-gate：`mismatches=9` → `mismatches=7 new=0 stale=0`（C05、C06 轉 OK）；baseline-subjects.txt 剛好縮 2 列。run-offline run=15 green=14 red=1（仍只有 check-asset-shape README 標題，b7）；tests/self 仍 run=29 green=14 red=15 baseline。
  - 決定：ssh 退出碼 255 預設 throw（SSH_UNREACHABLE，exit 1），`-ZeroExpected` 讓任何非 0 也 throw，`-BestEffort` 不 throw；同機制套到 remove-commit／remove／move 存在探針與 sua、rebase-continue、merge-ff、delete-branch 的同類探針。Invoke-PublishCore finally 降 ErrorActionPreference 為 Continue、加 `-o LogLevel=ERROR`、吞清理錯誤，成功推送後不再被轉成 exit 1。result-contract 的 LOCK_TIMEOUT 測試改用真正被持有的遠端鎖。未對 NAS 實跑（歸 b8）。
- 2026-10-27 b6-verify-nasrev COMPLETE（execute-item）：`_audit.log` 行 `2026-10-27T13:01:29Z	exec-20261027-sgb-publish-contract-b6-verify-nasrev	COMPLETE	items=94	user_prompt_hash=051a2484`；執行檔在 `executions/exec-20261027-sgb-publish-contract-b6-verify-nasrev/`（`b6-gate-before.txt`、`b6-gate-after.txt` 等）。發布 `7a8af96`（4 檔），`verify-published` OK。
  - 修前 RED：N1 FETCH_HEAD mtime 變、N2 FETCH_HEAD 內容變、N3 ls-remote 失敗仍 exit 0「0 ahead 0 behind」、N4 nas-rev-sync 區塊內有 `git fetch`、V5 verify-published 區塊內無 `merge-base --is-ancestor`；C07 gate 列 MISMATCH。spec-gate：baseline-subjects.txt 剛好縮 C07、C08 兩列（預期 mismatches=5 new=0 stale=0）；run-offline 新測試 verify-nasrev（V1–V5、N1–N4）全綠；tests/self 仍 15 支 baseline 紅。
  - 決定：verify-published 於自身區塊重跑 `merge-base --is-ancestor`，任何非 0 fail-closed；nas-rev-sync 不再 fetch，改以 `ls-remote` 讀上游 tip，refs 與 FETCH_HEAD 不變，上游不可達或分支不存在 fail-closed；tip 物件不在 NAS 時 `counts_known=false`（ahead=0 behind=1，不證明為最新），parser 新增 `upstream_sha`／`counts_known` 欄位且舊輸出仍可解析。版本維持 2.23.0（b7 處理）。
- 2026-10-27 b7-docs-retire-version COMPLETE（execute-item）：`_audit.log` 行 `2026-10-27T14:05:33Z	exec-20261027-sgb-publish-contract-b7-docs-retire-version	COMPLETE	items=94	user_prompt_hash=c7c21174`；執行檔在 `executions/exec-20261027-sgb-publish-contract-b7-docs-retire-version/`（`b7-gate-before.txt`、`b7-red-tests.txt` 等）。發布 `6d039e4`，`verify-published` OK；版本 v2.23.0 → v2.24.0（檔頭、describe、SKILL frontmatter 一致）。
  - spec-gate：`mismatches=5` → `mismatches=0 new=0 stale=0`（C09、C11、C12-base-version 全 OK）；baseline-subjects.txt 只剩檔頭。`run-offline`：`OFFLINE-TESTS: run=16 green=16 red=0 skipped-live=13`。tests/self：`run=24 green=15 red=9`（9 支為既有 baseline 紅：網路字串或逾時）；刪除 5 支 baseline 紅（`new-companion-*`，隨 native-publish-verify 退役）、`new-native-publish-verify-recommend` 改寫為檢查退役後轉綠，淨 15−5−1=9。check-version-and-publish-scope、check-asset-shape、call-convention-v2171 通過，SKILL.md 為 ASCII。
  - 決定：退役腳本移入 skill 層 `archive/native-publish-verify.ps1`；移除死碼 `Assert-TaxonomyAllowsWrite`、`Invoke-AutoSkillSync`、`TAXONOMY_REFUSED` 與死 describe 能力；PreToolUse hook 改記為選用、未註冊；SKILL.md 新增 `## Action selection` 表（依 SPEC 第 4 節）；README 的 Upstream baseline rule 改為條列、規則段留在 SKILL.md。nas-sync-actions、publish-temp-worktree 兩支 Live 測試的 taxonomy 斷言已反轉但未對 NAS 實跑（歸 b8）。發布時印出 `LEFT: archive/native-publish-verify.ps1 (git checkout HEAD failed)`，僅指暫存 clone 的未追蹤副本，上游與 live clone 正確。
  - 範圍外：live clone 既有與本項無關的刪除（`project/todo-report/...`、`skill/auto-project-run/...`）不動。
- 2026-10-27 b8-spec-gate-live COMPLETE（execute-item）：`_audit.log` 行 `2026-10-27T15:41:14Z	exec-20261027-sgb-publish-contract-b8-spec-gate-live	COMPLETE	items=82	user_prompt_hash=45f64fa9`；執行檔在 `executions/exec-20261027-sgb-publish-contract-b8-spec-gate-live/`。`verify.ps1` GREEN，cov stubs green=81 red=0。最終計數：gate `mismatches=0 new=0 stale=0` exit 0；run-offline run=16 green=16 red=0；tests/self run=24 green=15 red=9（與 b7 後相同的既有紅）。
  - AC16 故意破壞證明（`sabotage-proof.txt`）：clone 的 backend 移除 `requires_user_authorization` → `MISMATCH AC2 C04-result-fields`、mismatches=2、exit 1；暫時 DeployRoot 附加一行 → `MISMATCH AC16 C15-deployed-copy`、exit 1（真正部署檔未動）；還原後 mismatches=0、exit 0。
  - AC19 live 測試（只對 NAS `/tmp/sgb-*` 拋棄式 repo；輸出在 `live/*.txt`）：publish-pull-autostash、rebase-continue、nas-sync-actions、publish-staged-deletion、publish-temp-worktree 全 exit=0；`/tmp/sgb-*` 清單前後相同（各 79 行）。測試修正（皆為測試缺陷、b8 未動 backend）：publish-pull-autostash 測試 commit 訊息含 autostash 字樣觸發自身斷言；nas-sync-actions 的 Get-CaseBody 取最長 case 本體；publish-temp-worktree 縮限到自己的 worktree、忽略註解行（他人的 /tmp/sgb-wt-31b657aa7a71 未動）。
  - **AC19 真實遠端發布驗證紀錄（恰一筆，對象 agent-space-rumi）**：commit `6dbd463af7fa96241487e2de6446a6afab150374`，3 個 Live 測試檔、無 backend 變更；路徑 `read -Ref origin/master`（ref-commit 64830c9）→ `sync-upload-ahead -TempWorktree -BaseCommit` → `verify-published` → `nas-rev-sync` → `merge-ff origin/master`（先前一次 `sync-upload-ahead` 因缺 `.basehash` 回 BLOCKED BASELINE_REFUSED，未寫入任何東西，不算發布）。
    - verify-published：`OK verify-published: commit 6dbd463af7fa96241487e2de6446a6afab150374 is in origin/master (6dbd463af7fa96241487e2de6446a6afab150374).`
    - nas-rev-sync：`{"branch":"master","upstream_remote":"origin","head_sha":"6dbd463af7fa96241487e2de6446a6afab150374","dirty":false,"dirty_files":[],"ahead":0,"behind":1,"upstream_sha":"6dbd463af7fa96241487e2de6446a6afab150374refs/heads/master","counts_known":false}`——此輸出暴露 b6 的 nas-rev-sync 缺陷（見 b6r），不是通過範例。
    - 說明：b1～b7、b6r 的各 branch 發布與本 item 的 bookkeeping 發布是各自的變更發布（各 `verify-published` OK），不是 AC19 所指的「真實遠端發布驗證紀錄」；該紀錄恰此一筆。
  - AC20 未動範圍：agent-framework、agent-knowledge 前後乾淨；agent-workspace 前後相同（同一個未追蹤 round-20261027a 目錄）；agent-workspace stash tip 仍為 f33bcd25 over 2945fef3；無治理檔 mtime 晚於 b8 開始（`SCOPE-FILES=213 NEWER-THAN-B8-START=0`，只有 hook 自身的 runtime log 被追加）。**誠實限制**：b8 的 verify.ps1 helper 名 `Rd` 被別名 `rd`（Remove-Item）蓋過，RED 驗證時刪掉 before 證據；untouched-before 由 transcript 逐字還原（`before/RECOVERY-NOTE.txt`），213 檔雜湊清單的「前」份永久遺失，因此範圍證明以 mtime 檢查代替，比雜湊差異弱，如實標記。
  - AC23 誠信紀錄（`ac23-integrity.md`）：NOT-RUN 本支沒跑的項目（sgb-2..9 fresh subagent 與 QA／gate-qa 留給總檢查；identity-defaults-live、check-remote-sync 及 publish-dir-prefix-nested、publish-many-paths、merge-ff、read-ref、remove-prune-and-write-verify、upload-guard 的 Live 不在 AC19 清單、未跑）；FAILED-AND-FIXED 如上；NO-BYPASS：permission-lifecycle hook 兩次因強制旗標字面值阻擋，改寫措辭並用 Write 工具檔，未改 hook／settings／allow rule、全程未用強制旗標、無 raw ssh／git push 到 NAS。

- 2026-10-28 b6r-nasrev-parse COMPLETE（b6 返工，execute-item 單項紀錄）：`_audit.log` 行 `2026-10-28T01:00:00Z	exec-20261027-sgb-publish-contract-b6r-nasrev-parse	COMPLETE	items=1	user_prompt_hash=c4ff3e29`；執行檔在 `executions/exec-20261027-sgb-publish-contract-b6r-nasrev-parse/`。發布 `edb98c9`（6 檔），`verify-published` OK；版本維持 v2.24.0（check-version-and-publish-scope 只要求三處一致）。
  - 缺陷（b8 真實發布暴露）：Windows PowerShell 5.1 傳 ssh 參數時不跳脫內嵌雙引號，NAS 收到 `printf %s $o`，tab 被吞、sha 與 ref 黏在一起，tip 讀不到就被當成未知物件而回 behind=1；b6 的 stub 在本機以 bash 執行指令，看不到被剝掉引號的形式。修法：遠端指令不含雙引號與換行（`set -- $o; t=$1` 加 `case`），分支不存在或 tip 非 40 位 hex 則 exit 1；parser 的 `upstream_sha` 只取純 sha（舊的 sha TAB ref 與黏合形仍可解析）；上游等於 head 時回 0／0、`counts_known:true`，只有 tip 物件真的不在 NAS 才維持 behind=1／`counts_known:false`；SKILL.md 描述同步（ASCII）。修前 RED（`b6r-red-tests.txt`）：verify-nasrev 6 FAIL（新案例 N5–N9 用 `SGB_STUB_STRIP_DQUOTES=1` 與真實 `sha<TAB>refs/heads/master` 格式）、nas-rev-sync 的 parser 案例 4b／4c／5 共 5 項；修後兩檔皆 PASS（42 PASS 行）。
  - 修後對 agent-space-rumi 唯讀 `nas-rev-sync`：`{"branch":"master","upstream_remote":"origin","head_sha":"edb98c9a0ff3fe24b8886d84335bfc59491b780f","dirty":false,"dirty_files":[],"ahead":0,"behind":0,"upstream_sha":"edb98c9a0ff3fe24b8886d84335bfc59491b780f","counts_known":true}`（唯讀驗證，不是發布，AC19 的真實發布驗證紀錄仍恰一筆）。計數：gate `mismatches=0 new=0 stale=0`；run-offline run=16 green=16 red=0；tests/self run=24 green=15 red=9。
  - 範圍外：backend 其他使用雙引號的遠端指令可能有同類 PS5.1 剝引號問題，本輪未稽核，收尾時另開 item。

### AC17 缺陷↔改動↔測試對照表（b1..b8，b8 的修前 FAIL 輸出路徑見表；b6r 見上）

# AC17 defect - change - test table (branches b1..b8 of todo-sgb-publish-contract-spec-20261020)
Pointers are execution-dir files holding the pre-fix FAIL (RED) output and the post-fix GREEN output.

| branch | proven contract defect (item Audit) | change | test that fails before and passes after | pre-fix FAIL output |
|---|---|---|---|---|
| b1 | AC15: no offline harness, tests without Mode/SPEC markers, hard-coded C:\Users paths | offline fixture, ssh stub, run-offline.ps1, markers, portable paths | offline-fixture.tests.ps1, local-path-normalizer.tests.ps1 | exec-20261027-sgb-publish-contract-b1-test-harness\b1-red-saved.txt |
| b2 | AC1/AC2: no single 12-field result function; DryRun had side effects; the warn-on-push-failure switch swallowed PARTIAL | Write-SgbResult, global DryRun guard, exit one-to-one | result-contract.tests.ps1, dryrun-contract.tests.ps1 | exec-20261027-sgb-publish-contract-b2-result-dryrun\b2-red-result.txt ; exec-20261027-sgb-publish-contract-b2-result-dryrun\b2-red-dryrun.txt |
| b3 | AC3/AC4: retry died at git commit (false FAILED); second hop failure not PARTIAL | state check before retry (ALREADY_SYNCED, push-only), PARTIAL + safe_next_action | retry-idempotent.tests.ps1, two-hop-failure.tests.ps1 | exec-20261027-sgb-publish-contract-b3-retry-hop\b3-red-tests.txt |
| b4 | AC5/AC6/AC25: IgnoreNoise autostash and stash advice; publish without Paths ran git add -A; .basehash drift after upload | no autostash, Paths fail closed, sidecar consistency | paths-noise-sidecar.tests.ps1 | exec-20261027-sgb-publish-contract-b4-paths-noise-sidecar\b4-red-tests.txt |
| b5 | AC7/AC8: ssh failure indistinguishable from absent file / lock timeout; finally-block ssh threw and was noisy | fail-closed probes, LogLevel=ERROR, no throw in finally | ssh-failclosed.tests.ps1 | exec-20261027-sgb-publish-contract-b5-ssh-failclosed\b5-red-tests.txt |
| b6 | AC9/AC10: verify-published used a non-ancestor check; nas-rev-sync ran git fetch (not read-only) | merge-base --is-ancestor; read-only nas-rev-sync | verify-nasrev.tests.ps1, nas-rev-sync.tests.ps1 | exec-20261027-sgb-publish-contract-b6-verify-nasrev\b6-red-tests.txt |
| b7 | AC11-14/21: contradictory docs, dead code, retired companion script referenced, version not bumped | doc fixes, retire native-publish-verify.ps1, v2.24.0 | check-asset-shape.tests.ps1, check-version-and-publish-scope.tests.ps1 | exec-20261027-sgb-publish-contract-b7-docs-retire-version\b7-red-tests.txt ; exec-20261027-sgb-publish-contract-b7-docs-retire-version\b7-red-assetshape.txt |
| b8 | AC19: Live tests written before b2..b7 changed the contract asserted stale expectations; each FAILED against the real NAS before the test fix. These are TEST defects, not backend defects; no backend file changed in b8. | publish-pull-autostash: test commit message no longer contains the word autostash (it matched the no-autostash assertion); nas-sync-actions: Get-CaseBody takes the longest case body (the case name now occurs in the DryRun switch and the real switch); publish-temp-worktree: scoped worktree counting, comment lines ignored for the T7 taxonomy check, scoped cleanup (another agent's /tmp/sgb-wt-* is not this test's) | publish-pull-autostash, nas-sync-actions, publish-temp-worktree (Live) | exec-20261027-sgb-publish-contract-b8-spec-gate-live\live\publish-pull-autostash-RED-note.txt ; exec-20261027-sgb-publish-contract-b8-spec-gate-live\live\nas-sync-actions-RED-prefix.txt ; exec-20261027-sgb-publish-contract-b8-spec-gate-live\live\publish-temp-worktree-RED-prefix.txt |

Post-fix GREEN: bN-runner.txt of b1..b7 (b7 final: run=16 green=16 red=0) and b8 live\*.txt (all exit=0).

| b6r | AC10 追加：nas-rev-sync 在 PS5.1 下 ssh 剝掉雙引號，upstream_sha 黏上 ref、head==upstream 仍回 behind=1 | 遠端指令改無雙引號；parser 取純 sha、等值回 0／0 | verify-nasrev.tests.ps1 N5–N9、nas-rev-sync.tests.ps1 4b／4c／5 | exec-20261027-sgb-publish-contract-b6r-nasrev-parse6r-red-tests.txt |

### AC18 SPEC 優先與衝突紀錄

CONFLICT 1 old item text / old Live test expectations versus SPEC section 8.2 and gate row C05: the Live test publish-pull-autostash (P1/P2/P4) was written for the earlier behaviour "pull --rebase --autostash with a dirty tree". The SPEC says publish never autostashes and never advises git stash. Adopted: SPEC wins; the test header was already rewritten in b4 (no autostash, rebase skipped with a dirty tracked tree, PARTIAL exit 3, no stash entry) and b8 only fixed the test commit message that tripped its own assertion. Reason: the SPEC is the stated tiebreaker (item R4).
CONFLICT 2 item Audit item 11 / old file comments (the force switch bypasses taxonomy in one place, never in another) versus the SPEC: the SPEC has no taxonomy engine; resolved in b7 (taxonomy retired, v2.24.0). SPEC wins. In b8 the publish-temp-worktree T7 check asserts the retired engine does not return, ignoring comment lines.
NO-CONFLICT SPEC versus actual architecture: no case found in b8 where the SPEC is contradicted by the NAS / two-hop architecture; all five Live tests pass against the real NAS, so there is no SPEC-vs-architecture evidence to list and no correction is proposed.
