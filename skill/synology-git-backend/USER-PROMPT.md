# USER-PROMPT — synology-git-backend

本檔為 append-only 使用者原話與歷史觸發文件的稽核錨。**不修改、不刪除、不重寫既有段落**。asset-set v0.7 migration（2026-08-13）將原 PURPOSE.md 與 CHANGELOG.md 的使用者原文段落 verbatim 遷入此檔作歷史錨；後續變更只在檔尾 append 新段落。

---

## v1.0.0 — 2026-07-31（初次建立）

參考 `06-plans/asset-storage-path-unified.md` §6 Step 2 的設計文件，實作 `asset-storage-path` SKILL 的 synology-git backend；取代 `synology-git-sync.ps1`。

---

## v1.0.1 — 2026-08-01（encoding fix）

**使用者原話（觸發修正）**：確認第 33 條，實作機器上把 synology-git-backend.ps1 加上 UTF-8 BOM。

**背景**：v1.0.0 沒有 UTF-8 BOM，PowerShell 5.1 在 UTF-8 系統 codepage 下對 CJK 字元的 string literal 會 parse fail（不管是 comment、error message 或 here-string）。改用 `[System.IO.File]::WriteAllText` + `UTF8Encoding(emitBOM=$true)` 寫檔加上 BOM，version 從 1.0.0 → 1.0.1。

---

## v1.0.2 — 2026-08-02（Claude Code permission rule 文件）

**使用者原話（觸發修正）**：好幾天下來 synology-git-backend 的呼叫過程一個 rule 都不會被穩定命中，會不會是他不好呼叫。

**背景**：v1.0.1 上線後幾天實測發現，每個 `-Action read` 的 `-RemotePath`、`-Action write` 的 `-LocalFile`、`-SshKey` 路徑不同，導致 Claude Code 每個 pattern 都不同，allow list 一天內從 78 條漲到 16 條專門對此 script 的（permission-lifecycle 統計 delta=38，> threshold=30）。README 新增 wildcard rule 教學段落。

---

## v1.0.3 — 2026-08-03（docs-only）

**背景**：v1.0.1 TODO 中先加了 UTF-8 BOM 但 README 沒改 Behavior notes section 說明 `publish` 的 `git add -A` 行為對別 session pending 檔的影響；此版補回。

---

## v1.1.0 — 2026-08-05（新增 -Paths）

**使用者原話**：B 案 — 加一個 path-specific `git add`，維持 `-A` 是 fallback。

**背景**：v1.0.3 只有 README 教學不夠，需要程式面新增 `-Paths <string[]>` 讓 caller 精準指定要 stage 的檔案；`asset-todo.ps1` 的 `add` action 尤其會踩到（本輪就是 TODO 新增時 commit 會帶到 SKILL 目錄下的其他變更）。

---

## v1.2.0 — 2026-08-06（新增 remove action）

**背景**：`asset-storage-script-generator` v2.0.0 遷移 `asset-ops` SKILL 到新位置時需要在 claude-skills repo 遠端 `03-skills/skills-manage/asset-ops/` 建立空目錄／既有目錄下批次移除舊檔。原 backend 只支援 status/read/write/list/publish/describe，remote 端刪除只能靠 `ssh ... git rm ...` 手刻，會被 permission-lifecycle 的 PreToolUse guard 攔（`git rm` + 動 commit message 是危險 pattern）。加一個統一 action 收攏刪除路徑。

---

## v1.3.0 — 2026-08-06（-Paths 型別修正）

**背景**：另一支 script 呼叫 `asset-storage-script-generator` 產生新資產時用 `-Action publish -Paths "a" "b" "c"`，PowerShell 在 `-File` 外部呼叫下把 `-Paths @('a','b','c')` 只綁到 array 的第一個 token 就靜默結束，導致 commit 少了兩個檔。type 從 `[string[]]` 改成 `[string]`（逗號分隔），在腳本內自己 `.Split(',')`。

---

## v1.4.0 — 2026-08-06（新增 rev-parse / diff-paths）

**背景**：TODO「本機 vs git 版本落差偵測」的 PLAN doc（`07-plans/asset-script-drift-status-impl.md`）Stage 1 設計。加入唯讀 primitive：`rev-parse` 拿 remote HEAD sha、`diff-paths` 比對 base-ref 到 HEAD 之間的路徑集合變動；不做通用 git command passthrough，只有這兩個固定語意動作。

---

## v1.5.0 — 2026-08-06（auto-skill-sync）

**使用者原文（逐字保留）**：

```
（原始任務啟動）用 TODO 模式，裡面寫的都是參考和已經被做一半的事情，我要做的是在進入工作模式/work-mode 的時候會自動更新本地 SKILL 到 synology git 上面的最新版本，用 script 完成這件事情，而且是在載入其他 skill 之前先做，避免載入到舊版本，用 PLAN 模式。

（否決 asset.ps1 方案）：不要把修改加到 asset.ps1 了，他沒有要分享到其他機器，沒有分享性，把力氣花在那裏殺雞用牛刀。

（對 work-mode 專屬腳本方案提出質疑）：work mode 這樣檢查新版更新是不是違反了不寫死路徑的作法，這樣變成只會更新 synology git。

（轉向決定）：work mode 就不用改了，反正都是 synology git 的專用行為就統一在一個地方就好了，加在 synology-git-backend.ps1 讓他每次 script 自己運作也不耗 agent token。

（行為規則補充）：沒更新就算了，有更新要回傳告知 AGENT。

（觸發時機確認）：每次呼叫 synology-git-backend.ps1 任何動作，內部自動先做一次同步檢查。

（最終確認）：好 就這樣做。
```

**背景**：TODO 清單裡「本機 vs git 版本落差偵測機制」原本只做到偵測（`asset.ps1` 的 `git-drift-status`/`git-drift-seed`，report-only、從不自動 push/pull）。最終定調：是 synology git backend 的專屬行為，收斂到這一支 script，讓它自己每次執行時自動處理，不需要 agent 額外判斷或呼叫。

**目標**：在既有動作分派前加一個自動同步前置行為，只在操作 claude-skills 這個 repo 時觸發，複用既有 `rev-parse`/`diff-paths` 判斷 HEAD 有沒有動，只自動拉取本機無衝突的落後檔案並更新 sidecar。

---

## v1.6.0 — 2026-08-06（新增 find / grep）

**使用者原文（逐字保留）**：

```
用 permission-lifecycle 規則檢查記錄下來的 rule，看那些重複的又是安全的操作，幫我併進 asset.ps1。

（追問「find/grep 要怎麼補」的回答）：兩個資產都加（推薦）。

（追加）：synology-git-backend.ps1 修改要經由 asset-governance，我沒提醒你都會忘記，從來沒有記得過。
```

**背景**：稽核 permission-lifecycle 的 `execution-log.jsonl`（2026-08-01~08-06，2229 筆）發現對 `rumi725p.synology.me` 有 97 筆 raw ssh 直接查 claude-skills repo，繞過 `asset.ps1` / 本 script。逐筆核對後 `ls`(39)/`cat`(33) 已對應既有 `list`/`read`，但 `find`(14) 與 `grep`(7) 完全沒有對應動作。

---

## v1.6.1 — 2026-08-07（INDEX-first 使用模式）

**使用者原文（逐字保留）**：

> todo 有一個 synology-git-backend 的修改是要處理 INDEX 避免犯錯的，幫我做那一項

（TODO item 14 原文）：把 INDEX-first 使用習慣規劃進 synology-git-backend（新增/讀取/修改前先看 INDEX，動到內容也要同步改 INDEX；讓其他 consumer 也依此模式運作，避免每次都要 list 掃全 repo）

**背景**：execution-log 分析顯示 agent 對 claude-skills repo 常做 `list` 掃全目錄，而 README.md 本身就是完整 INDEX。只要先 `read README.md` 就能定位路徑。README.md 加「INDEX-first 使用模式」章節。

---

## v1.6.2 — 2026-08-07（Related MEMORY Slugs 宣告）

**使用者原文（逐字保留）**：

> 在 SKILL.md 加入 Related MEMORY Slugs 宣告，並在安裝步驟裡加上如果下載安裝的話要註冊 MEMORY。

**背景**：此前更新時直接用 memory-manager.ps1 修改了 MEMORY 檔，沒有走 asset-governance 流程；安裝文件也沒有說明首次安裝後需建立哪些 MEMORY 項目。

---

## v2.0.0 — 2026-08-08（TAXONOMY rule engine，BREAKING）

**使用者原話**：「請確實處理到 sonnet 都不會搞亂的程度，我受夠一直整理資料夾了，應該十次有了」。

**背景**：Sonnet 反覆在 first-upload 情境創錯目錄（`09-archived/` typo、root 掛 SKILL 完整資料夾、拆錯 sub-bucket），根因是 write 契約在 first-upload 完全繞過所有前置檢查——baseline guard 只防「並行寫入衝突」，不管「路徑選擇本身」。

**Design 追記**：使用者原話：「我覺得這邊是不是寫太死了」直接打回硬編碼版本 → 規則放 data 檔（`TAXONOMY.rules.json`）不放 code。

**Related plan**：`taxonomy-consolidation-and-backend-v2-archived-20260808.tar.gz`（於 `08-archive/plans/`）。

---

## v2.0.1 — 2026-08-08（companion validate-taxonomy.ps1）

**使用者原話**：「上傳且需要依照 asset-governance 補文件」

**背景**：v2.0.0 落地後未來每次改 `TAXONOMY.rules.json` 都應該先跑本 script 確認 (a) 現存 repo 檔沒有被誤 deny、(b) 沒有 unmatched 的 gap、(c) rules.json 本身 parse 正確。原始工具在本次 plan Phase A 開發時只放 scratchpad 用了一次，這一版固化到 SKILL 資產內。

---

## v2.1.0 — 2026-08-10（publish -Paths 精準 scope）

**使用者原文（逐字保留）**：

> /work-mode 利用 asset-set 處理 synology-git-backend

（背景說明由助理補充：本 session 在使用 `publish -Paths` 時發現 commit 會帶走 remote index 上非指定路徑的 staged 變更，屬於 publish 的 commit 作用域 bug。使用者指定以 asset-set 框架處理整個修復流程。）

**背景**：`publish` action 的實作是先 `git add -- <paths>`（scoped stage），再 `git commit -F <msgfile>`（無路徑參數）。`git commit` 無路徑時會把 remote index 所有 staged 內容一起帶進 commit。修法：`git commit -F msg -- <paths>`。

---

## v2.2.0 — 2026-08-13（PreToolUse version-check hook + asset-set v0.7 shape migration）

**使用者原文（逐字保留）**：

```
用 PLAN 模式
幫我整理 TODO 裡面的 synology git backend 相關修正
我想一次處理
然後處理重點是要能套用到 execute-item 運作模式
會強制檢查有沒有新版本這件事
用 asset-set +  execute-item 幫我處理
```

（澄清問答，2026-08-13 對話）：
- Edit/Write 到 governed asset 路徑遇到遠端 HEAD 已推進的檔案 → Strict block + 顯示同步指令
- 把 `publish -Paths` 未 scope 那條 TODO（v2.1.0 已修）標為完成
- concurrent commit race 那條（TODO line 44）不併入本輪

**背景**：TODO.md 累積 10+ 條跟 `synology-git-backend.ps1` 相關的修正，散在 `[tooling] / [Skill] / [synology-git-backend]` 三個桶。核心動機：backend v2.0.0 `describe` 已登記 `baseline-guard` / `auto-skill-sync` capability，但這些只在 agent 主動呼叫 backend `write`/`publish` 時觸發。execute-item 的 TDD 迴圈是靠 Edit/Write tool 直接改本機檔案——沒有 attach point 讓 backend 在 Edit/Write 前先跑 baseline check。

**目標**：
- 新增 PreToolUse `hook-pretooluse-version-check.ps1`：Edit / Write / MultiEdit / NotebookEdit 打到本機 governed 檔案（存在 `.basehash` sidecar）時，若本機無在編輯（sidecar sha == local sha）且遠端 HEAD 已推進，strict block 並附 read 指令
- 資產骨架收斂到 asset-set v0.7 四檔（README / USER-PROMPT / SKILL / KNOWLEDGE），刪除 CHANGELOG.md / CHECKLIST.md / PURPOSE.md（git history 是 audit trail）
- KNOWLEDGE 補三條 slug：`publish-must-pass-paths` / `slash-command-folder-pattern` / `variable-wrap-single-name`
- MEMORY `reference-synology-git-backend-tool` 加呼叫慣例段（統一用絕對路徑或 `$backend`）
- Header / describe / SKILL frontmatter 三處版本一致，bump v2.2.0
- Publish 到遠端 `03-skills/tools/synology-git-backend/`

**Related plan**：`lively-chasing-rose.md`（本次），完成後 archive 到 `08-archive/plans/`。

**執行框架**：asset-set + execute-item TDD 迴圈（8 個 Execute Item，每個先 RED 再 GREEN）。
---

2026-08-17

> 現在不存 process log 了
> 把還有這個需求的 memory 什麼的都刪除
> synology-git-backend.ps1 修改的地方 revert
> 用 asset-set + execute-division 處理
>
> （移除 Show-PostCommitReminders 函數中 PROCESS LOG 段落，skills/ 副本，透過 execute-item TDD 流程執行）

---

## v2.9.0 -- 2026-09-04（upload/push reliability pass + KNOWLEDGE.md retirement）

**使用者原文（逐字保留，經 qa-coverage-verifier 第 3 輪核准的 Contract 執行）**：

> 稽核 synology-git-backend 生態系（03-skills/tools/synology-git-backend、06-utils/claude-tools 內的副本、本機 work-script 副本）的部署點現況、asset-set 規範符合度、與「上傳/推送失敗」重複發生的根因，並修復所有 disposition=fix 的發現，包含（但不限於）publish 的 partial-force 缺口、二跳 push 可靠驗證缺口、KNOWLEDGE.md 退役。

**背景**：`STATE.md` 記載 publish 遇到同機其他 session 未 commit 的 dirty file 就整批拒絕、沒有 partial-force 選項的問題累計至少 3 次記錄；另記載兩跳 push（本機 -> jenkins host -> 真上游 git.synology.inc）的 exit code 兩個方向都不可信、分支刪除兩跳只清一跳。

**本輪異動**：

- `publish` 新增 `-IgnoreNoise` 顯式旗標（partial-force，非預設行為，每次使用寫入稽核紀錄）
- 新增 `verify-published` 動作，在 jenkins host 上直接比對本地 HEAD 與 `git ls-remote` 對真上游的結果
- 新增 `delete-branch` 動作，一次處理分支刪除的兩跳
- 依 asset-set v0.9+ 規範退役 `KNOWLEDGE.md`，6 條既有 caveat 遷入個人 LLM wiki（`/wiki-save`）
- 修正 SKILL.md 版本號、動作清單、capabilities 陣列、`How to invoke` 段落的硬編路徑；移除 `## KNOWLEDGE INDEX`
- 修正 header 版本、`describe` 輸出版本、SKILL.md frontmatter 版本三處原本互相漂移的狀態（v2.8.0 / 硬編 2.7.0 / v2.2.0），統一 bump 到 v2.9.0

**執行框架**：`/qa-execution-mode` + asset-set + execute-division（Divide 產出 `target-20260904-contract`）+ execute-item TDD 迴圈（design → coverage-pass → verify RED → GREEN）。

---

## v2.12.0（規劃中，2026-09-20 -- archive-plan tar 磁碟機代號誤判修復）

**使用者原話（逐字保留，經 `/project-run` 觸發）**：

> 處理剛剛那件事情
>
> 過程中順帶發現的一個小 bug（未修，超出本次範圍）：synology-git-backend.ps1 的 archive-plan 動作內部組 tar -C <Windows路徑> 時，會踩到工具自己文件裡記載的「tar 封存陷阱」（drive letter 被誤判為遠端 host 前綴），導致該動作對任何 Windows 本機路徑的 -LocalFile 都會失敗。本次改用「bash 原生 tar 打包 + write/publish」手動達成相同封存結果繞過，未動到腳本本體。如果之後要修，位置在 synology-git-backend.ps1:1340。

（Plan 階段發現既有第一輪 Contract+Plan 預設的修法方向已與 2026-09-14 commit `0b53f69d`（`06-utils/claude-tools/synology-git-backend.ps1` 部署點）的實際落地做法不一致，回報使用者後，使用者原話：「你重新調查整合最終做法」，授權由 assistant 重新調查並自行裁定最終技術路線。）

**背景**：`archive-plan` 內部 `tar -czf $tempArchive -C $sourceDir $sourceName` 呼叫，`$tempArchive` 為帶 Windows 磁碟機代號的絕對路徑（如 `C:\Users\...`），GNU tar 會將 `C:` 誤判為遠端 host 語法前綴。`06-utils/claude-tools/synology-git-backend.ps1` 部署點已於 2026-09-14（commit `0b53f69d`）修復，改用 `tar --force-local` 參數並補上 4 行說明註解（共 5 行區塊）；`03-skills/tools/synology-git-backend/synology-git-backend.ps1`（本 governed 部署點）尚未修復；本機非 git-tracked 執行副本（`C:\Users\User\.claude\tools\synology-git-backend\synology-git-backend.ps1`）也尚未修復，且是實際在此機器上執行的版本。

**目標**：三份副本（本 governed 部署點、`06-utils/claude-tools`、本機執行副本）逐字套用相同 5 行區塊，達成一致；`06-utils` 部署點因已修復僅需確認一致不重複修改。詳細技術路線裁定、取捨理由、驗收標準見 `07-plans/archive-plan-tar-fix/archive-plan-tar-fix.md`（commit `62d72856`，Plan QA Gate 第五輪已 PASS）。

**執行框架**：`/project-run`（Contract -> Plan -> Plan QA Gate -> Execute -> Product QA Gate -> Archive）+ asset-set + execute-division + execute-item TDD 迴圈。


---

**加註（append-only 更正，2026-09-20，Product QA Gate 第一輪 F32 回應）**：上方「## v2.12.0（規劃中，2026-09-20 -- archive-plan tar 磁碟機代號誤判修復）」標題所載版本號為 Plan 階段草擬時的暫定推測，與實際落地版本不符，特此加註更正（不覆寫原標題文字）：本次修復實際落地的版本異動僅為 `03-skills/tools/synology-git-backend/SKILL.md` 的 `version` frontmatter 由 `v2.11.1` bump 至 `v2.11.2`（commit `80044372`）；兩份 governed copy（`03-skills`、`06-utils`）的 `.ps1` 檔頭版本標記依 `07-plans/archive-plan-tar-fix/archive-plan-tar-fix.md` O3 §4 明文 disposition 維持 `v2.11.1` 不變（governed copy 依 asset-set 既定慣例以 git history 為稽核依據，不在檔內維護版本號/changelog，此為刻意決定而非疏漏）。標題中的「v2.12.0」自始至終未實際發布為任何一份檔案的版本標記，讀者請以本則加註為準，不要依標題字面推測實際版本。

---

**v2.13.0（2026-10-07，`/project-run`，item `todo-publish-moved-path-deletion-half-20261006`，使用者原話）**：

> 讀取專案的 item，已經處理好的 item 記得要移動到 archive 存查
> 接著從未完成項目建議一項來處理
> 以"改善後有效果"或者"能快速完工"為優先考量
> 有些舊待辦會有一些舊描述
> 請以核心運作文件敘述的內容為基準
> 有落差請先和我確認

> 好，開始寫 Contract 用 /project-run 處理

> 繼續把它整個完成 /project-run

Plan QA Gate 使用者裁示（選項原文）：「讓 noise-guard 認得目錄前綴與 rename 舊路徑」、「以 /asset-set 為標準」、「警告放 rebase 前，有殘留就跳過 rebase」、「納入範圍：加 S5 測試並修探測」、「用收尾本身當實機驗證，三項一併封存」。

> 包成腳本:例如 synology-git-backend 的呼叫,改走固定入口,再對腳本路徑開 rule。

> 照這個計畫走，進治理流程

2026-10-20（v2.18.0 rebase-continue）：

> 沒有完成的事情要好好把它完成
> 有問題的流程要把它改正好
> 待辦事項要存成 ITEM
> 而不是慫恿使用者允許違規

2026-10-21（v2.19.0 merge-ff）：處理合併項 todo-project-run-unblock-all-remaining 第 6 項（來源 todo-synology-git-backend-no-merge-action、todo-backend-merge-ff-action-20261015）：補 `merge-ff` action（NAS 側分支或 origin/<目前分支> 快轉進目前分支，不 push）、delete-branch 對上游沒有的 NAS 專屬分支略過第二跳，缺 action 一律補工具、不請使用者允許原生 ssh。

2026-10-21（v2.20.0 read -Ref）：處理 todo-backend-stale-nas-main-tree-blocks-read-and-write：讓 synology-git-backend 在 NAS 主樹落後上游、又因別人未提交檔案無法 merge-ff 時，read 仍能取得上游內容並登記與 sync-upload-ahead 同一基準的 baseline，之後寫入能成功；不可處理或改動 NAS 主樹上別的 session 未提交的檔案；要處理機制而不是直接處理問題。

2026-10-21（SPEC gate 基準模式，todo-sgb-spec-gate-regression-guard-20261021）使用者 `/project-run` 派工原文：

> /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-spec-gate-regression-guard-20261021.md
> 核心文件：/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/Synology-git-backend-SPEC.md、/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/STATE.md
> gate：/home/jenkins/agent-space-rumi/skill/synology-git-backend/tests/spec-gate/check-sgb-spec.ps1（目前對 v2.19.0 為 mismatches=21）
> 相關：/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-spec-gate-20261020/item.md、/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-publish-contract-spec-20261020.md
> 記得我們的處理原則
> 而且我們要處理機制而不是直接處理問題
> project-run 預期就是 agent 可以互相協助補足各自盲點
> 不需要使用者介入可以產出符合要求的成果
> 不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩

2026-10-28（v2.26.0，todo-sgb-sync-upload-ahead-auto-read-baseline-20261021）使用者 `/project-run` 派工原文：

> 先跑 /local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-sync-upload-ahead-auto-read-baseline-20261021.md --handoff
> 處理這一項：讓 synology-git-backend 的上傳守門照 SPEC §4 以 -BaseCommit 判斷、不再依賴 .basehash sidecar——write／write-commit／push-files／sync-upload-ahead 帶 -BaseCommit 時，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒；上游在該 commit 之後改過的檔仍被拒並印出差異；文末「2026-10-28 合併」段併入的 4 項（read-before-write、publish-helper、1312 衍生檔、write-commit 殘留 sidecar）一起驗收
> 核心運作文件：/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/Synology-git-backend-SPEC.md（§4 上傳守門）與同目錄 TARGET.md，item 舊描述與它衝突時以它為準（例如舊提案的 record-baseline、baseFrom、自動 read 補 .basehash 都建立在 .basehash 上，已不適用）
> 選這項的原因：它是 baseline-guard 機制 item，併入 4 項，另有 3 個症狀 item 連到它（long-deletepaths 的 .basehash 部分、todo-long-term-003-i1-i3-i4 的 I3、write-baseline-third-recurrence）；10-28 仍需手做 69 個 .basehash，實作與 SPEC §4 不一致；SPEC 已定案，範圍是守門判斷加測試，驗證方式明確
> item 文末已附本輪 simply-check 答案行（no：line 11 的「asset-set + execute-division、不在本 session 動手」無出處；record-baseline 建立在 .basehash 上），照 simply-check「Fixing a no」處理
>
> 記得我們的處理原則
> 而且我們要處理機制而不是直接處理問題
> ------------------
> project-run 預期就是 agent 可以互相協助補足各自盲點
> 不需要使用者介入可以產出符合要求的成果
> 不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩
> 遇到缺口先自己走現成的工具，不把工作轉給使用者
> ------------------
------------------
wrapper 的分支同步 action 現在就補

------------------
好，第 2、3 項現在就補

------------------
2026-11-18（v2.32.0 git 排隊試算表）
這個會有多台電腦同時在運作
不會只有本地端
加上這個考量再給我方案
照樣只靠 NAS 鎖發布
沿用 600 秒
試算表當排隊本體
不需要太複雜
主要目的是排好隊不要打架
要有個 result 欄位
記錄結果，例如正常結束
被誰誤推，被誰誤刪，被誰插隊卡住，等等各式各樣問題記錄
方便往後除錯改進
開始實作
另外一個 session 已經在處理卡住
你處理機制
----
為什麼這些都沒記錄?這個表一個大功用就是記錄這些方便日後改善，機制上我們還要改什麼才會記
這個要開（A：sync-local-clone）／這個要開（B：record-note）
A+B 合成一個 item
這個 git 排隊表跟 SGB 都是我個人用的
不要把個人用跟公用的混雜
這一條重新規劃
這個擺放的位置有點奇怪
我原本預期他要修改在 /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain
可是處理方向跟我想要處理的好像不一樣
幫我重新統整一下
幫我看是不是可以併進
todo-sgb-sync-local-clone-and-record-note-20261119.md
/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain
然後都在SGB做
再給 synology-git-backend 新增唯讀 `stash-list`／`stash-show` 與受保護的 `stash-drop` action（走 asset-set + execute-division）

## 2026-11-20

> 你下面說的這些問題都沒有記錄到表格上
> 你這樣之後想要改進就查不到資料找不到原因
>
> 先跟我說為什麼沒有記錄
> 怎麼改善可以讓下一次會有記錄
> 提案要先通過 simply-check 再給我

> 這些 git 操作問題也都沒有在表格上面

> 預檢失敗或對齊失敗 都是失敗
> 不要用 NOTE 粉飾太平

## 2026-12-02 (todo-nas-git-bundle-delete-action-20261126)

> # 工具沒有刪除 NAS `git-bundles` 下 bundle 檔的動作
>
> ## 觀察到的現象
>
> 2026-11-26 執行 [[todo-slides-pyramid-principle-restyle-20261117]] 時，需要刪除 NAS `/home/jenkins/git-bundles/agent-workspace/` 下兩個已對照完的 bundle：`backup__pre-sync-20261118-145633-clone-ab80968e0bdf.bundle`、`pyr-wt-backup2-8393e6b288e1.bundle`。
>
> `synology-git-backend.ps1`（只有 `bundle-branch` 建 bundle，`retire-branch`、`delete-branch` 刪分支）與 `synology-agent-script.ps1`（`git-delete-branches -Bundle` 只建 bundle）都沒有刪除 bundle 檔的動作；`archive-move` 只處理本機路徑。依規則不可改走原生 ssh，所以這兩個檔仍留在 NAS。
>
> ## 要做的事
>
> - 在 `synology-git-backend.ps1` 新增 `delete-bundle`（參數：bundle 檔名或 `<repo>/<檔名>`），只允許刪 `/home/jenkins/git-bundles/<repo>/` 下副檔名 `.bundle` 的檔，輸出刪除結果。
> - 刪除前要求先執行 `git bundle verify` 通過，或由呼叫端明確帶 `-Confirm` 之類的確認參數（不另加使用者沒要求的規則時，以最簡為準）。
> - 用新動作刪掉上面兩個檔。
>
> ## 驗收
>
> - 新動作對上述兩個 bundle 輸出刪除成功，之後 NAS 該目錄列檔看不到這兩個檔。
> - 對 `.bundle` 以外的檔或目錄外路徑，動作拒絕並結束碼非 0。

## 2026-12-15 (todo-sgb-async-publish-outbox-single-drainer-20261215, v2.40.0)

> 再建一個 item
> 我想解決鎖占用的問題
> /initiative 幫我想解法
> 例如把需求都加到表格之後
> 一律由一個 session 專門處理表格
> 或者其他的處置方法
> 現在多個 session 都等來等去
> 光是等就花費掉很多時間跟來回確認的用量

> 我的原本想法是，所有 session 都不處理 git 相關事務
> 全部都登記到表格
> 只有一個專門處理的 session 負責消化表格

## 2026-12-16 (todo-sgb-outbox-lock-holder-drains-20261215, v2.41.0)

> 由一個 session 排隊消化
> 這個實務上我怎麼呼叫還是他會自己處理
> /initiative

> 還要考慮現在會有很多台電腦會登記
> 也不一定哪一台電腦會有那個處理的 session
> 這些都要考量進去
> 不然就是第一個開始處理持鎖的就是負責消化的 session
> 一直消化到沒有東西消化再處理
> 幫我規畫一下這樣的作法可不可行
> /initiative /simply-check

> 好 建成 item 並用 /project-run 執行

## 2026-12-16 (todo-sgb-lock-holder-heartbeat-20261216, v2.42.0)

> 這邊還希望加上一個東西
> 就是持鎖要有 heartbeat，避免拿著然後死掉了
> 然後下一個要求來的時候檢查
> 加一個 item 記錄這個需求
> 然後用 /project-run 執行

> 補成明文＋測試

> 如果持鎖者只是卡住沒有死掉，有沒有辦法避免重複持鎖

> 用 /simply-check 檢查這個改動

> ob-5 這個要有，再檢查一次內容

> 對，兩條照這樣寫
