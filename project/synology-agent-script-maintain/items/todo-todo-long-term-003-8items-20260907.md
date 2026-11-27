---
source: STATE.md
source_heading: "2026-09-07 — `07-plans/TODO/todo-long-term-003.md` 稽核發現的 8 項未落地案件遷入（來源：`07-plans/20260907-todo-long-term-003-archive-verify` 稽核 finding，Contract：`07-plans/20260907-todo-003-finding-migration/20260907-todo-003-finding-migration.md`）"
original_date: 2026-09-07
status: todo
disposition_note: 多數已於README補充，工具層根治仍待辦
---

## 2026-09-07 — `07-plans/TODO/todo-long-term-003.md` 稽核發現的 8 項未落地案件遷入（來源：`07-plans/20260907-todo-long-term-003-archive-verify` 稽核 finding，Contract：`07-plans/20260907-todo-003-finding-migration/20260907-todo-003-finding-migration.md`）

- [ ] **`script-steward.ps1` 不透傳底層 `synology-git-backend.ps1` 的 `-Force` 參數**（2026-08-25 發現）
  現象：`git-write` 對「本地檔案來自別的 remote path、現在要寫到全新 remote path」的情境被 baseline-guard 誤判為「remote 檔案被刪除」而拒絕，錯誤訊息建議加 `-Force`，但 `script-steward.ps1 -Action git-write ... -Force` 直接被 PowerShell 拒絕（`ParameterBindingException: A parameter cannot be found that matches parameter name 'Force'`）——`-Force` 只存在於底層 backend，wrapper 沒透傳。
  方向：`script-steward.ps1` 的 `git-write`（及可能其他 git-* 動作）補上 `-Force` pass-through；同時 `git-remove`/`archive-plan` 這類底層獨有 verb 目前完全沒被 wrapper 收錄，值得一併評估補齊覆蓋度。
  成本：1 個失敗呼叫 + 手動找 `.basehash` sidecar 刪除。

- [ ] **`archive-plan` 封存檔名取自「本地暫存檔名」而非原始 remote 檔名，缺 `-Name` 參數**（2026-08-25 發現）
  現象：`read` 遠端 `07-plans/ecc-deploy-to-new-machine.md` 到本機暫存檔（暫存檔名自訂），直接 `archive-plan` 該暫存檔，封存出來的 tar.gz 檔名依暫存檔名產生（`ecc-deploy-to-archive-archived-20260824.tar.gz`），非預期的 `ecc-deploy-to-new-machine-archived-20260824.tar.gz`——因無 `-Name` 參數可明確指定封存後 basename。
  方向：`archive-plan` 加 `-Name <basename>` 參數，讓呼叫者明確指定封存後檔名，不依賴「本地暫存檔剛好同名」的隱性假設。
  成本：多花 1 次 remove + 1 次改檔名 + 1 次重新 archive-plan ≈ 3 個額外 tool call。

- [ ] **`publish-noise-guard` 的「目錄前綴 `-Paths`」繞法只在「整個目錄全新」時有效，對「既有目錄增量新增少數檔案」無效**（2026-08-25 發現）
  現象：`01-intro/` 目錄本身已存在（有既有追蹤檔案），只新增 2 個檔案時 git status 仍逐檔列出 untracked path（不會摺成一行目錄名），沿用「`-Paths` 給目錄前綴字串」這招被 noise-guard 誤判為雜訊拒絕，改回展開逐檔 comma-separated 清單才過。此邊界目前只存在口頭記錄（`[[reference-synology-git-backend-tool]]`），未寫進 `publish-noise-guard` 本身的錯誤訊息或文件。
  方向：拒絕訊息提示「目錄前綴寫法只在整個目錄新建立、git status 會摺成單一行時才有效；既有目錄增量新增請展開逐檔清單」，或讓 guard 內部先展開目錄前綴成實際受影響檔案清單再比對。
  成本：1 個失敗 publish call。

  **已於本機 README.md 補充完成**（2026-09-09，`07-plans/sgb-readme-pitfall-consolidate/`）：連同下方 line 1281-1291、1305-1335 兩則同類陷阱一併整理進 `C:\Users\User\.claude\tools\synology-git-backend\README.md`「呼叫慣例與已知陷阱」段落的三維度說明。

- [ ] **Remote file-move（synology-git-backend）round-trip 成本量化：202 檔 ≈ 606 次 SSH round-trip**（2026-08-25，skill-registry-migration P6-P7 發現，與既有「`synology-git-backend.ps1` 完全沒有 rename/move action」記錄[本檔 line 662]為同一功能缺口的獨立量化補充，非重複）
  問題：透過 backend 移動一個檔案 = read + write + remove = 3 次 SSH 往返，202 個檔案 ≈ 606 次 SSH calls。
  方向：伺服器端用 `git mv` 或 `tar + mkdir + git add -A`；`git mv src/ dst/ && git commit` 直接在 NAS 上跑，無 round-trip，速度 >>100x；或在 backend 加 `move` action（SSH 端 git mv，本機只送 src+dst path）。
  成本：本 session 估計在 file-move 上花費 ~2-3K tokens 的 API call overhead（backend 多次超時 retry）。

- [ ] **`generated/` artifact（skill-registry-migration）需手動 rebuild，AutoPublish 提案**（2026-08-25 發現）
  問題：每次改 registry.yaml 或 bucket 結構後，`generated/capability-index.json` 和 `generated/INDEX.md` 必須手動跑 `build.ps1` 並重新上傳（build locally → read remote 建 baseline → write back -Force）。
  方向：Option A：`build.ps1` 加 `-AutoPublish` 參數，build 完直接呼叫 backend publish。Option B：NAS 上設 git post-receive hook，每次 registry.yaml push 觸發 rebuild。短期：至少寫成 `rebuild-and-publish.ps1` 一鍵腳本。

- [ ] **skill-registry-migration build：build outputDir 與 baseline-read dir 衝突 bug**（2026-08-25 發現）
  問題：讀取 remote 檔案到 `$outputDir/capability-index.json`（建立 baseline）→ 把剛剛 build 好的輸出覆蓋掉，然後 `-Force` 把舊的 remote 內容又推回去。
  修正方式：build 輸出到 `$outputDir2/`（不同路徑），baseline 讀取到 `$outputDir/`，分開。
  提醒：凡是「build 輸出」和「baseline read 目標」絕不能是同一個檔案路徑。

- [ ] **`skills-manager` 每次 bump 都要手動組 rebuild exe + zip + Desktop copy 三步驟**（2026-08-19 發現，v0.1.2~v0.1.5 四次 bump 皆手工）
  問題：手打「`Invoke-ps2exe -inputFile ...ps1 -outputFile dist\...exe -noConsole -title 'Skills Manager' -version 'X.X.X.0'` + `Compress-Archive -Path dist\...exe -DestinationPath dist\...zip -Force` + `Stop-Process skills-manager` + `Copy-Item dist\...exe C:\Users\Synology\Desktop\claude-tools\...exe -Force`」四行公式，版本號手動同步 4 處（SKILL.md frontmatter / ps2exe -version / CHANGELOG entry / exe file version metadata）。
  方向：Option A：`skills-manager -Action build-dist` verb 直接讀 SKILL.md frontmatter version → rebuild exe + zip → 選擇性 `-DesktopCopy` 覆蓋桌面版。Option B：獨立 `build.ps1` 同樣封裝。走 asset-set + execute-division 加 verb。
  成本：4 次 bump 平均每次 3-4 行手動指令 + process kill/rezip，合計 wall clock ~15 min + tokens ~5K。

- [ ] **backend publish 的 `-Paths` 只 scope `git add`，不 scope `git commit`（與既有 line 1068 (d) 同案，此處為原文完整技術細節補充）**（2026-08-27 發現，CONTRACT 對照三項治理 TODO 整併 session）
  問題：line 670 是 `git add -- <paths>`（scoped），line 688 是 `git commit -F`（**unscoped**）。backend 自己的 WARNING 文字宣稱 `-Paths` 能 "scope the commit to only what this call wrote"，實際只 scope add——對已 staged 的其他變更完全無防護。另外把已被 `git rm` staged 的路徑列進 `-Paths`，會讓 `git add` 以 `fatal: pathspec did not match any files`（exit 128）中止整個 publish。
  方向：commit 改為 scoped（`git commit -F <msg> -- <paths>`），或修正 WARNING 文字；並讓 `git add` 對已 staged 的刪除路徑容錯。
  成本：1 次 publish 失敗 + 重跑，~600 tokens。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-todo-long-term-003-8items-20260907.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-todo-long-term-003-8items | `delegate/ts-cls-sasm-todo-long-term-003-8items/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-todo-long-term-003-8items executor=mac-mini reason=same failure: [C2] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp3-sasm-todo-long-term-003-8items-20260907 | `delegate/sp3-sasm-todo-long-term-003-8items-20260907/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp3-sasm-todo-long-term-003-8items-20260907 executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| todo-todo-long-term-003-8items-20260907-split-2 | `delegate/todo-todo-long-term-003-8items-20260907-split-2/out/` | 待回收 |

## 執行指示

（2026-11-27，/auto-project-run review-5）

# 第 1 段：清掉這份舊長期待辦清單

- 目標：清掉這份舊長期待辦清單。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 做法：逐項對照現況：已不適用（針對已退役工具）的標 dropped 並寫依據；仍適用的移成獨立 item；全部處理完即封存本項。
- 已裁決：（無）

## State Tracker

- 本地佇列：已回收 0、待回收 1、BLOCKED 2、取消 0；下一步：等佇列回收 todo-todo-long-term-003-8items-20260907-split-2
- 回收前不要自行製作

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-todo-long-term-003-8items-20260907.md | simply-1 | no | evidence: items/todo-todo-long-term-003-8items-20260907.md:13,44 | deviation: "走 asset-set + execute-division 加 verb" has no source, and the new-verb proposals for retired tools (script-steward, skills-manager) could be replaced by deletion.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## Session Log

- 2026-10-28 collect ts-cls-sasm-todo-long-term-003-8items BLOCKED secs=191 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 /auto-project-run 步驟 4：上佇列 sp3-sasm-todo-long-term-003-8items-20260907
- 2026-11-27 collect sp3-sasm-todo-long-term-003-8items-20260907 BLOCKED secs=132 model=ollama/qwen3.5-9b-16k J=

## 2026-10-28 /auto-project-run 簡化檢查（simply-check）

simply-1 | no | evidence: items/todo-todo-long-term-003-8items-20260907.md:13, :44 | deviation: "走 asset-set + execute-division 加 verb" has no source. The new-verb proposals for the retired tools `script-steward` and `skills-manager` could be replaced by deleting them.
