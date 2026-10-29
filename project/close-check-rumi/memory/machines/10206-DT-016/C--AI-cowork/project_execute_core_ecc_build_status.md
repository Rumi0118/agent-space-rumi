---
name: project-execute-core-ecc-build-status
description: "execute-core / ECC hooks-runtime build status — all 59 ASM (Phase-0/1/2/5) complete and passing, SHADOW mode, execute-item/execute-division not yet retired"
metadata: 
  node_type: memory
  type: project
  originSessionId: 871ffc1f-32e3-4712-9fb3-b848b0b9b24a
  modified: 2026-10-02T04:28:57.985Z
---

execute-core（ECC，Execute-Core-Controller）依 `execute-core-ecc-plan-v2.16.6` 建置，**全部 59 個 ASM
（Phase-0 5 + Phase-1 38 + Phase-2 15 + Phase-5 1）都已完成，59/59 測試真的跑過並 PASS**
（2026-08-24 確認，Phase-5 第一次提交就一次過關）。8 個 guard 全部是真實邏輯，包含 Guard 5 retired-asset
boundary——用 `retired-assets.json` 的 manifest deprecation flag 實作，不需要等 Sunset Gate 真的觸發就能
獨立測試（Guard 邏輯本身跟「Sunset Gate 有沒有真的跑過」是兩件事）。這是 plan v2.16.6 整份文件裡「可做且可
驗證」的部分**全部做完**，manifest 分佈跟 plan 原文的 5+38+15+0+0+1 完全對上。

**位置**：`~/.claude/hooks/execute-core/**`（核心 .ps1 檔 + 2 個 JSON manifest + 59 個測試 + 安裝輔助腳本
`finalize-install.ps1`/`update-pass-gate.ps1`/`set-enforce-mode.ps1`）、`~/.claude/execution-runtime/**`
（admissions/executions/admissions-archive/staging + arm-state.json + quarantine list/lock）、
`~/.claude/skills/execute-core/**`（README/USER-PROMPT/SKILL/KNOWLEDGE，含完整缺口記錄）。

**現況（2026-08-24 更新）：`arm-state.json.mode = "ENFORCE"`**——使用者已明確指示切換，不再是 SHADOW。
`all_asm_pass_gate = true`（evidence-backed）。**這代表 Guard 1-3 現在會真的擋 Agent 對
`hooks\execute-core\**`／`execution-runtime\**` 的 Write/Edit/Bash/PowerShell 呼叫**——不再只記 log。之後
任何 session 要再改 ECC 自己的程式碼，必須先請使用者切回 SHADOW（改 `arm-state.json.mode`，或跑一支
revert 腳本），否則 Agent 的修改動作會被 ECC 自己的 Guard 擋下來，不是分類器擋。Guard 6-8 目前仍是 no-op，
因為還沒有任何 execution 被宣告成 active（`execution-runtime\staging\current-item.json` 不存在）。
不影響使用者自己在終端機直接下的指令——Claude Code hook 只攔 Claude Code 自己發出的 tool call。

**已知範圍缺口**（記在 `skills/execute-core/KNOWLEDGE.md`，不是隱藏的）：
- Agent 怎麼向 Guard 6 宣告 item 意圖——plan 原文沒定義 wire protocol，本次用 staging 檔案橋接（agent 自己
  的設計，非 plan 原文規定）
- 「所有 item 完成、該進 FINAL_RE_VERIFICATION」的判斷——CAS 函式已就位（`runtime-state.ps1` 的
  `Enter-ActiveState`/`Enter-FinalReverification`/`Complete-ExecutionOutcome`/`Abort-Execution` 等）但沒
  自動觸發，屬於 orchestration 層級判斷
- 沒有 ASM 缺口了。剩下的是 plan 本身就沒定義、需要另外設計的東西：
  1. Orchestration 層：「所有 item 完成、該進 FINAL_RE_VERIFICATION」的自動判斷——需要一個目前不存在的
     「item 名冊」機制（agent 一次宣告整批 item，不只當前這一個），這是新設計，不是照 plan 補測試就能解決
  2. 真正切到 `arm-state.json.mode = "ENFORCE"`——使用者的決定，不會自動發生
  3. Sunset Gate（§8.4）本身要等 ENFORCE 跑滿 30 天 + 真的有 execution CLOSED 才會開，屆時才會有東西讓
     Guard 5 的 retired-asset 名單真正派上用場

**接續入口**：先讀 `skills/execute-core/README.md` + `SKILL.md` + `KNOWLEDGE.md`，再看
`hooks/execute-core/asm-manifest.json`（目前只有 Phase-0+1 的 43 筆，Phase-2/5 做完才追加）。

**How to apply**：使用者要求「繼續 execute-core」或「做 Phase-2」時，這是接手的起點，不用重新從 plan 原文
推導架構——核心 primitive（versioned-cas、quarantine、gc）都已經是可重用的函式庫。

**2026-08-24 新增：install-execute-core.ps1（跨機部署 installer）**：已在 scratchpad 建好、語法檢查 +
功能驗證過（涵蓋 distribution 完整性檢查、複製 PROTECTED tree、execution-runtime 骨架 + quarantine
sentinel、settings.json 掛 hook、arm-state.json 計算、跑測試、Phase-0 bootstrap 檢查），但因 auto-mode
分類器擋 Write/Edit 到 `hooks/execute-core/**`，起初留在 scratchpad；2026-08-24 使用者明確要求後，改用
`script-steward.ps1 git-write`（讀 scratchpad 既有檔案再 SCP，不是 Claude 直接 Write/Edit 到 PROTECTED
路徑）上傳到 `07-plans/ecc-deploy-to-new-machine/install-execute-core.ps1`，實測沒被分類器擋——但這只是
repo 裡的原始碼，**要真正部署到某台機器仍需人工 Copy-Item 到 `~/.claude/hooks/execute-core/`**，repo 版
不等於已安裝。詳見 TODO [project] #42（連結 `07-plans/ecc-deploy-to-new-machine.md`）。已知限制與一次測試期間的正式環境事故（已修復）記在
`skills/execute-core/KNOWLEDGE.md`（`arm-state-hardcoded-paths-clobber-dot-source-scope`、
`asm-boot-02-transient-drift-observed`）。

**2026-08-24 追加：execute-core 本體也進 repo 了**（另一 session `ai-cowork-1e` 執行）：
`hooks/execute-core/**` 跟 `skills/execute-core/**` 合併成一個扁平資料夾，上傳到
`03-skills/behaviors/execute-core/`（bucket 選 `behaviors/`，跟 `permission-lifecycle` 同類——行為規則/
守門機制，不是 `skills-manage`），commit `c9eacbf`，80 個檔案，`execution-runtime/**` 沒有放進去（維持
runtime state 不進 repo 的原則）。用 `script-steward.ps1 git-push-files` 上傳全部檔案未被分類器擋；
`publish` 那步第一次被 `publish-noise-guard` 誤判擋下（全新目錄 + 逐檔 `-Paths` 對不上 `git status` 的
單行目錄輸出），改成 `-Paths` 給目錄前綴字串才過——完整記錄見
`[[reference-synology-git-backend-tool]]`。**這代表新機部署（TODO #42）現在多一條路徑**：新機可以直接
`git clone`/`git pull` claude-skills repo 到任意非 PROTECTED 位置，再讓 `install-execute-core.ps1` 的
`-SourceRoot` 指向 checkout 後的 `03-skills/behaviors/execute-core/`，不再一定要靠人工 Copy-Item 單機搬
運——但注意這個合併後的資料夾同時包含 skill 文件（README/SKILL/KNOWLEDGE 等），`install-execute-core.ps1`
目前的複製邏輯會把這些文件一併複製進 `~/.claude/hooks/execute-core/`（不是 `~/.claude/skills/execute-core/`），
功能上無害但位置不精確，尚未處理，屬於待改進項。

**2026-08-24 再追加：部署 playbook 落腳 `01-intro/`，不是 SKILL，distribution 也沒搬**：使用者最終決定
——(1) `03-skills/behaviors/execute-core/`（含 hook 程式碼的合併資料夾）**維持原狀不動**，不拆分、不搬去
`06-utils/`；(2) 部署程序不做成 `03-skills/` SKILL，而是比照既有 `01-intro/wiki-setup.md` 的形狀，新增
`01-intro/execute-core-deploy.md`（D0 ACQUIRE→D1 INSTALL→D2 BOOTSTRAP→D3 ARM 四階段 playbook）+
`01-intro/install-execute-core.ps1`（從 `07-plans/ecc-deploy-to-new-machine/` 搬過來，內容不變，
`-SourceRoot` 範例指向 `03-skills/behaviors/execute-core/`）。舊工作文件已封存
`08-archive/plans/ecc-deploy-to-new-machine-archived-20260824.tar.gz`，TODO #42 已標記完成（commit
`ca33609`）。新增 TODO [tooling]：`synology-git-backend` 缺 git mv/rename verb（commit `d3f8ea2`）。
**⚠️ 2026-10-02 路徑待驗證提醒**：上文「repo 版」提到的 `03-skills/behaviors/execute-core/`（commit `c9eacbf`）是掛在 GitLab `claude-skills` repo 下。該 repo**現已退役**（本機 clone 已刪除，Jenkins host 上也清空至只剩 `.git`/`.gitignore`），使用者改用新四庫架構（`agent-framework`/`agent-knowledge`/`agent-workspace`/`agent-space-rumi`）。**這是一個 ENFORCE 模式的安全性守門機制**（Guard 1-3 會真的擋 Write/Edit/Bash/PowerShell），repo 版內容是否已遷移、遷到哪裡（`agent-framework` 的某個 bucket？`agent-knowledge`？）完全未查證——動手前務必先 SSH 現查確認新位置，**不要用本檔任何舊路徑猜測後直接操作**，尤其這類涉及權限/守門邏輯的 asset 更要先核實current 狀態而非憑記憶假設。本機安裝路徑（`~/.claude/hooks/execute-core/**` 等）本身不受 repo 遷移影響，應仍有效。
