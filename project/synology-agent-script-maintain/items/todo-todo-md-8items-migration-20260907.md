---
source: STATE.md
source_heading: "2026-09-07 — `07-plans/TODO.md` [tooling]/[maintenance] 8 項遷入（含 3 項與既有記錄部分重疊，附核對結果）"
original_date: 2026-09-07
status: todo
---

## 2026-09-07 — `07-plans/TODO.md` [tooling]/[maintenance] 8 項遷入（含 3 項與既有記錄部分重疊，附核對結果）

使用者對 `TODO.md` 全面歸類，指定以下 8 項歸類到本專案。逐項核對既有本檔案內容後如下：

1. **`synology-git-backend` 支援 git mv/rename**——**非全新缺口，部分已解決**：`move` action 已加入本機第四份副本（`~/.claude/tools/synology-git-backend/synology-git-backend.ps1`，見上方 2026-09-07 F-O4-1 段落），並已於 O6 實際用於 `(done)20260830-sgb-lock/` 改名（commit `3381b2d`）。但 git-tracked 的兩個部署點（`03-skills/tools/synology-git-backend/`、`06-utils/claude-tools/`）在同一輪（F-O1b-2）明確裁定 `minimal-fix`，**不吸收** `move` action——這兩個 canonical 部署點仍缺 git mv/rename 能力，若要補齊需另開 Contract（非本次 minimal-fix 範圍）。待辦：評估是否要把 `move` 正式吸收進 git-tracked 部署點，或維持「僅本機第四份副本擁有」的現狀。
2. **包 git-publish-atomic verb 到 asset.ps1 + 解 concurrent commit race（原 todo-tooling-004，高優先）**——**核心訴求已由 `write-commit` action 解決**：2026-09-05 新增的 `write-commit` action（見上方「新增『單檔原子讀取-比對-覆寫-commit』動作」段落）實作「fetch latest → compare baseline → apply new content → write → commit(+push)」單次鎖生命週期呼叫，正是本項原始缺口——write 與 publish 分開呼叫之間的未鎖窗口——的解法。原始 TODO 文字指名 `asset.ps1` 這個已退役工具，實質訴求（atomic write+commit verb）已透過 `write-commit` 落地在 `synology-git-backend.ps1`。**殘留範圍**：`write-commit` 目前是否已推廣到所有寫入流程（例如本輪 TODO.md 遷移最終也應該考慮改用 `write-commit` 而非分開 write/publish）尚未逐一稽核，若要完全關閉本項需要一輪「呼叫端遷移到 write-commit」的稽核。
3. **script-steward / backend publish -Paths 與 commit scope 系列缺陷（原 todo-tooling-005）**——**主要子項已解決，殘留 2 項待處理**：原 TODO 內 §1（array/string 契約衝突）已修復；「`-Paths` 之外還有 noise 時直接整個拒絕沒有 partial-force 選項」已於 2026-09-04 用新增的 `-IgnoreNoise` 參數解決（見上方相關段落）。**尚未解決**：(a) `git-remove` verb 缺失、`publish` 的 pull-rebase 併發 dirty file 保護，需要正式走 asset-set + execute-division 補回（2026-09-03 曾因一次 ungoverned 直接編輯被 revert，需走正式流程重做）；(b) `-Paths` 語意過於全有全無、不支援 wildcard/prefix 批次指定（既有「建議修法方向（尚未執行，僅記錄）」段落）；(c) ~~`remove` action 路徑防護 regex 寫錯（`\.` 應為 `\.\.`~~ ✅ **2026-09-16 核實：已修復，非現行問題**——直接從 remote 抓下 canonical `03-skills/tools/synology-git-backend/synology-git-backend.ps1`（v2.11.1，baseline sha256=8713851feafea61dd2c9c3e8e387d0b501f1bbd3eabaef1de438a3fb970ceffe）核對，`write`/`remove`/`remove-commit` 等處全部已是正確的 `$RemotePath -match '\.\.'`，本機同步副本（`~/.claude/skills/synology-git-backend/`）一致，不再是待辦；(d) ~~commit 本身是否已 scoped~~ ✅ **2026-09-16 核實：已修復，非現行問題**——同一份 canonical 腳本第 1067-1068 行 `$commitPathsArg = if ($PathList.Count -gt 0) { " -- $quotedPaths" } else { '' }` 接 `git commit -F $tmpRemote$commitPathsArg`，`-Paths` 目前同時 scope `git add` 與 `git commit`，不再是待辦。(c)(d) 兩項核實時機：`/project-run` 挑選「先修 remove regex bug」執行前的例行覆核，發現兩項描述均已被後續某次改動順帶修掉、只是沒人回頭關閉待辦；核實後改執行 (見下方 2026-09-12 段落) archive-plan tar 磁碟機代號 bug。
4. **製作 09-archive 封存 script**（tar + git rm + git add + commit + push 打包成單一可重複呼叫的封存流程）——本檔案僅有零星提及 `archive-plan` action 的 tar 相關 bug，沒有專門的「09-archive 封存」流程封裝，**genuinely 新項**，待設計。
5. **收斂 `synology-git-backend.ps1` 的變數包裝呼叫慣例（原 todo-tooling-007）**——2026-08-10 delegation-enhance 審核發現同一支 script 在 8 天 execution-log 內出現 `$sgb`/`$tool`/`$be`/`$backend` 四種變數包裝＋186 次直呼絕對路徑，僅 1 條路徑穩定命中 allow rule。修法方向：(a) 收斂呼叫慣例寫進 `[[reference-synology-git-backend-tool]]` 呼叫模板；(b) 若已納入 DELEGATION-INDEX，改走 verb 呼叫取代變數呼叫。**genuinely 新項**，本檔案未見對應追蹤。
6. **rumi725p SSH 呼叫模板化或包成 verb（原 todo-tooling-008）**——2026-08-10 同一輪審核發現對 rumi725p 的 raw SSH 呼叫有至少 6 種寫法、214+ 次，其中變數-assignment 前綴的變體會漏接既有 allow rule。修法方向：短期在 reference 文件定明文模板；中期包成 `rumi725p-ssh <cmd>` 類 verb。**genuinely 新項**，與本檔案「能用 backend action 就不要 raw ssh」（第 99-102 行附近）是相關但不同的角度（後者是「別用 raw ssh」，本項是「raw ssh 若必須用，統一呼叫模板」）。
7. **script-steward / synology-git-backend 擴充 git history 讀取動作（git-log / git-show / git-diff，原 todo-maintenance-005）**——目前 git-* 系列動作只覆蓋日常寫入/推送流，讀 git history 的需求（`git log --oneline <path>`、`git show <sha>:<path>`、`git diff <base>..<head> -- <path>`、`git show <sha> --stat`）沒有動作可用，只能回落到 raw ssh。建議以「唯讀、固定語意、agent-facing」原則新增 `git-log`/`git-show`/`git-diff`/`git-show-commit` 四個 action，下沉到 backend（與既有 `rev-parse`/`diff-paths` 唯讀擴充同性質）。**genuinely 新項**，待設計輸出上限（仿 `find`/`grep` 500/200 行）。
8. **`synology-git-backend` `tests/` 改用 `tests/self/` 慣例**——現況扁平 21 支測試檔案散在 `tests/` 下，未依 execute-division/execute-item 既有的 `tests/self/*.ps1` 慣例整理。**genuinely 新項**，本檔案雖大量討論其他資產（execute-division/execute-item）的 `tests/self/` 慣例，但未涵蓋 `synology-git-backend` 自己的 `tests/` 資料夾重新命名/歸位。

**注意（不在本次 8 項範圍，但被使用者本輪 disposition 一併提及並裁示刪除）**：「新增統一 commit/push subagent」一項使用者已明確裁示刪除，不遷移進本檔案，僅在此註記避免未來誤判成遺漏。

---

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-todo-md-8items-migration-20260907.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-todo-md-8items-migration | `delegate/ts-cls-sasm-todo-md-8items-migration/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-todo-md-8items-migration executor=mac-mini reason=same failure: [C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp3-sasm-todo-md-8items-migration-20260907 | `delegate/sp3-sasm-todo-md-8items-migration-20260907/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp3-sasm-todo-md-8items-migration-20260907 executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| todo-todo-md-8items-migration-20260907-split-2 | `delegate/todo-todo-md-8items-migration-20260907-split-2/out/` | 待回收 |

## 執行指示

（2026-11-27，/auto-project-run review-5）

# 第 1 段：清掉這份舊 todo.md 遷移清單

- 目標：清掉這份舊 todo.md 遷移清單。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 做法：逐項對照現況：已由後續版本解決的附版本證據；已不適用的標 dropped 並寫依據；仍適用的移成獨立 item；全部處理完即封存本項。動手前先依 `[[simply-check]]`「Fixing a no」刪掉 item 裡沒有出處的限制，再依剩下的內容做。
- 已裁決：（無）

## State Tracker

- 本地佇列：已回收 0、待回收 1、BLOCKED 2、取消 0；下一步：等佇列回收 todo-todo-md-8items-migration-20260907-split-2
- 回收前不要自行製作

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-todo-md-8items-migration-20260907.md | simply-1 | no | evidence: items/todo-todo-md-8items-migration-20260907.md:14,18 | deviation: "需要正式走 asset-set + execute-division" and the 500/200-line output cap for the new git-history actions have no SPEC or user-ruling source.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## Session Log

- 2026-10-28 collect ts-cls-sasm-todo-md-8items-migration BLOCKED secs=200 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 /auto-project-run 步驟 4：上佇列 sp3-sasm-todo-md-8items-migration-20260907
- 2026-11-27 collect sp3-sasm-todo-md-8items-migration-20260907 BLOCKED secs=152 model=ollama/qwen3.5-9b-16k J=

## 2026-10-28 /auto-project-run 簡化檢查（simply-check）

simply-1 | no | evidence: items/todo-todo-md-8items-migration-20260907.md:14, :18 | deviation: Two limits have no SPEC or user-ruling source: "需要正式走 asset-set + execute-division" and the 500/200-line output cap for the new git-history actions.
