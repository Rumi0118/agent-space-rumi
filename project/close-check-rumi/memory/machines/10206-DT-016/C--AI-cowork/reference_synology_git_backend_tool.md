---
name: reference-synology-git-backend-tool
description: synology-git-backend.ps1 本機安裝路徑與版本；Synology git 操作的當前首選工具
metadata: 
  node_type: memory
  type: reference
  originSessionId: 81710acd-42de-42f3-be0a-97acad4739c8
  modified: 2026-10-02T04:36:07.344Z
---

## 本機安裝路徑（2026-10-02 起：agent-space-rumi manifest-driven junction，claude-skills 時代已結束）

**使用者已刪除本機 `claude-skills` clone，改用新四庫架構**（`agent-framework` / `agent-knowledge` /
`agent-workspace` / `agent-space-rumi`，四個 repo 各自在 Jenkins host `/home/jenkins/<repo>` 下，
Windows 端用乾淨的 `origin/master` 直接 clone，不再有舊 claude-skills 那套 Rumi 轉接拓樸——見
[[reference-claude-skills-repo-git-topology]]）。

現在的本機安裝路徑：

```
C:\Users\Synology\.claude\skills\synology-git-backend\   （Junction）
  → C:\Users\Synology\.claude\agent-space-rumi\skill\synology-git-backend\
```

這個 Junction 是 2026-10-02 執行 `agent-space-rumi` 的 `install/space-install.md` 時，由
`bootstrap-install.ps1`（manifest-driven deploy，沿用 `agent-framework` 的 `deploy-item.ps1` 邏輯）
依 `install/manifest/install-items.json` 的 `synology-git-backend` 條目（`type: skill`，
`source_subpath: skill/synology-git-backend`）自動建立，不是手動 `New-Item -ItemType Junction`。

版本：2026-10-02 `-Action describe` 回報 **v2.11.3**，capabilities 同既有清單（含
remote-lock / push-files / publish-partial-force / verify-published / delete-branch /
write-commit / remove-commit），無新增。

**更新方式**：`git -C "C:\Users\Synology\.claude\agent-space-rumi" pull --ff-only`（Junction 化後
不會自動同步，道理同舊版，只是 repo 換了名字）。若 manifest 本身有變動（新增/改條目），改跑
`deploy-item.ps1`（見 `agent-framework/skills/framework-lifecycle/`）重新部署，而不是只 pull。

**✅ 已知殘留問題（2026-10-02 發現，當天已修復）**：
- 舊 Junction `C:\Users\Synology\.claude\tools\synology-git-backend\` 當時是**空懸連結**
  （target `C:\Users\Synology\.claude\claude-skills\06-utils\claude-tools` 已隨 claude-skills clone
  一起被刪除）。**不會再修——這個舊 Junction 本身沒有重建，單純作廢，之後若還看到它存在就是殘留垃圾，可直接刪。**
- `~/.claude/settings.json` 兩處指向壞路徑的問題**已修復**：
  - `permissions.allow` 裡死掉的 `Edit(C:\\Users\\Synology\\.claude\\tools\\synology-git-backend\\**)` 規則已移除（反正 `Edit(C:\\Users\\Synology\\.claude\\skills\\**)` 這條既有 blanket rule 本來就涵蓋新路徑，不需要新增對應規則）。
  - `hooks.PreToolUse` 的 `hook-pretooluse-version-check.ps1` command 已改指向新路徑
    `C:\Users\Synology\.claude\skills\synology-git-backend\hooks\hook-pretooluse-version-check.ps1`（該檔案存在、已確認），這支 hook 恢復運作。
- **原本以為「新路徑沒有對應 PowerShell auto-allow 規則」的判斷是錯的**：複查 settings.json 發現
  `permissions.allow` 陣列最後一條是 `PowerShell(*)`——一條**全域 blanket allow**，不限路徑。
  所以呼叫新路徑的 `synology-git-backend.ps1` 其實早就不會跳確認提示，不需要另外加規則。下方
  「呼叫慣例」段落記錄的舊路徑/變數名命中規則分析，是在這條 blanket rule 存在**之前**的觀察，
  現在已經沒有意義（反正什麼路徑/變數名都會命中 `PowerShell(*)`），保留僅供歷史對照。

## 用途

synology-git backend 實作。提供 13 個契約動詞：
`status / read / write / list / remove / publish / describe / rev-parse / diff-paths / find / grep / archive-plan / revert-and-sync`

- `read` 自動記 baseline sidecar（`<LocalFile>.basehash`）
- `write` 強制比對 baseline，不符拒絕寫入（`-Force` 例外）
- `write` **v2.0.0+ 新增 taxonomy rule engine**（僅 claude-skills repo）：每次 write 先從 remote `cat TAXONOMY.rules.json`，比對 `-RemotePath` allow/deny pattern，違反 taxonomy 直接 REFUSE；fail-closed（rules.json 抓不到或解析錯全拒絕）。`-Force` **不跳過** taxonomy 檢查；`TAXONOMY.md` / `TAXONOMY.rules.json` 兩個特殊路徑豁免
- `publish` = `git add -A → git commit → git pull --rebase → git push`
- `write` 自動 `mkdir -p` 確保遠端 parent dir 存在
- `find / grep`（v1.6.0+）：唯讀搜尋，取代 raw ssh 直接查 repo
- 自動同步（v1.5.0+）：對 claude-skills repo 每次操作前靜默拉取無衝突的落後檔案
- `archive-plan`（v2.4.0+）：一步 archive—tar.gz 本機檔或目錄 → 上遠端 `08-archive/plans/<basename>-archived-<YYYYMMDD>.tar.gz` → 刪本機來源 + basehash sidecar；不自動 publish；同天同 basename collision refuse（`-Force` 例外）。這是 `/close` intent 4「有價值產出封存」的**預設呼叫路徑**，caller 不需要手工組合 tar + write + delete-local 三步
- `revert-and-sync`（v2.5.0+）：一步 revert—遠端 `git revert HEAD~N..HEAD --no-edit` linear-only（拒絕 merge commit + 拒絕 count<=0 + 拒絕 history 深度不足）→ forward-only push → 輸出觸及檔清單。**不自動 overwrite 本機**（避免丟失本機 uncommitted 修改），caller 依清單自己決定要 re-read 哪些檔
- `publish-noise-guard`（v2.5.0+，publish 行為）：`-Paths` 有指定時，publish 掃 pre-commit `git status`，若存在 `-Paths` 外的 modified/staged/untracked 檔即 refuse 並列出雜訊路徑；不 auto-stash（跟 baseline-guard 同精神：未經確認不改動狀態）；`-Paths` 缺時走原 `git add -A` warning 邏輯

## Remote 路徑（2026-10-02 起：agent-space-rumi repo，非 claude-skills）

`skill/synology-git-backend/synology-git-backend.ps1`（連同 README.md / SKILL.md / USER-PROMPT.md /
hooks/ / tests/ 一起存放，在 `agent-space-rumi` repo 根目錄下的 `skill/synology-git-backend/`）。
本機↔遠端目錄名現在**一致**（都是 `synology-git-backend`），不像舊 claude-skills 時代本機叫
`tools/synology-git-backend`、遠端塞在 `06-utils/claude-tools/` bundle 裡那樣改名。

**歷史遷移軌跡**（僅供對照，不代表現況）：`03-skills/tools/synology-git-backend/` →
v2.3.0（2026-08-15）`06-utils/claude-tools/`（皆屬已退役的 claude-skills repo）→
2026-10-02 隨使用者切換新四庫架構，遷入 `agent-space-rumi/skill/synology-git-backend/`
（個人工具，歸屬 agent-space-rumi 而非共用的 agent-framework/agent-knowledge，因為這是使用者個人
慣用工具，不是整個團隊共用的 framework 機制）。

## 更新自己（本工具的 SKILL/腳本本身）

`git -C "C:\Users\Synology\.claude\agent-space-rumi" pull --ff-only`（Junction 化後 clone 就是
source of truth，不用再對自己跑 `-Action read`）。

`-Action read` / `write` 這幾個 verb本身沒退場，仍是操作**其他**遠端記錄（不是這支工具自己）的
標準介面——例如同步 memory 檔、其他 skill 內容、TODO.md 等場景照舊用。

## 關鍵 params

`-Action` `-RemoteHost` `-Port` `-SshUser` `-SshKey` `-RemoteRoot` `-RemotePath` `-LocalFile` `-Message` `-MessageFile` `-Paths` `-Pattern` `-BaseRef` `-SkipRebase` `-Force`

**`-Paths` 多檔格式**：型別是 String，多檔用 comma 內嵌在同一個字串裡 → `-Paths 'file1,file2,file3'`。**不接受** PowerShell array `"file1","file2"`（會拋 `Cannot convert value to type System.String`）。省略 `-Paths` 時退 `git add -A`（會 sweep 其他 session 的髒改動）。

（v2.0.0：capabilities 陣列多了 `taxonomy-rule-engine`；v2.2.0 再多 `pretooluse-version-check`，其他參數清單不變——taxonomy 檢查與 PreToolUse hook 都是隱性行為，無新參數。PreToolUse hook 需在 settings.json 註冊 `Edit|Write|MultiEdit|NotebookEdit` matcher 才會實際觸發。）

## Claude Code allow rule

**2026-10-02 更正**：settings.json 裡存在一條全域 `PowerShell(*)` blanket allow rule，涵蓋任何路徑/
任何變數名呼叫 `synology-git-backend.ps1`（新路徑或舊路徑皆然），所以本工具的呼叫**不會**跳確認
提示，不需要個別路徑對應的 allow rule。下方「呼叫慣例」段落記錄的是這條 blanket rule 出現**之前**
的觀察（當時用絕對路徑字面/`$backend` 變數命中 rule、其他變數名漏接），現在已經沒有實際影響，
保留僅供歷史對照，不代表現況限制。

## 呼叫慣例（2026-08-13 定型；2026-10-02 起已被全域 `PowerShell(*)` blanket rule 取代，下方純歷史對照）

**2026-10-02 現況**：不再需要「兩種寫法擇一」這套紀律——settings.json 已有 `PowerShell(*)` 全域
blanket allow，任何路徑字面、任何變數名都會命中，不會跳確認提示。新路徑直接用：
```powershell
& "C:\Users\Synology\.claude\skills\synology-git-backend\synology-git-backend.ps1" -Action describe
```
下方內容是這條 blanket rule 出現前、舊路徑時代的紀律，保留僅供對照：

**兩種寫法擇一，不要臨場命變數名**：

1. **絕對路徑直呼**（allow rule 已命中）：
   ```powershell
   & "C:\Users\Synology\.claude\tools\synology-git-backend\synology-git-backend.ps1" -Action describe
   ```

2. **`$backend` 變數包裝**（allow rule 已命中；語意最清楚）：
   ```powershell
   $backend = 'C:\Users\Synology\.claude\tools\synology-git-backend\synology-git-backend.ps1'
   & $backend -Action read `
       -RemoteHost rumi725p.synology.me -Port 23231 -SshUser root `
       -SshKey "C:\Users\Synology\.ssh\id_ed25519" `
       -RemoteRoot /home/jenkins/claude-skills `
       -RemotePath TODO.md -LocalFile "$env:TEMP\TODO.md"
   ```

**不要用**這些變體（過往 execution-log 出現、全部 [NO RULE] 命中率 0）：

| ❌ 變體 | 觀察次數（8 天） | 命中 rule |
|---|---|---|
| `$sgb` | 21 | 無 |
| `$tool` | 20 | 無 |
| `$be` | 13 | 無 |
| `$syncTool` / `$syncScript` | 偶發 | 無 |

**原因**：`.claude/settings.json` 的 PowerShell wildcard rule 是綁在**絕對路徑或 `$backend` 這條字面 pattern**上（`PowerShell(& "C:\\\\Users\\\\Synology\\\\.claude\\\\tools\\\\synology-git-backend\\\\synology-git-backend.ps1" *)`），變數名字面上跟這條 pattern 不同就漏接，每次都會觸發權限提示。

**若 refactor 一支 script 從舊變數名遷到 `$backend`**：一次 `sed` 替換，別留 legacy alias。

KNOWLEDGE 追蹤 slug：`variable-wrap-single-name`（synology-git-backend/KNOWLEDGE.md）。

## publish-noise-guard 已知邊界案例：整批上傳全新目錄

2026-08-24（另一 session `ai-cowork-1e` 回報）：用 `git-push-files` 一次上傳全新目錄（例：
`03-skills/behaviors/execute-core/` 80 個檔案，首次上傳無既有內容），若 `publish` 的 `-Paths` 給的是
80 個個別檔案路徑，會被 `publish-noise-guard` 誤判 REFUSE——因為對「全新目錄」，pre-commit
`git status` 只會回報**一行目錄名**（`03-skills/behaviors/execute-core/`），逐一比對 80 個個別檔案路徑
時對不上，被判定為「`-Paths` 外的雜訊」。
**繞法**：`publish` 呼叫時 `-Paths` 直接給**目錄前綴字串**（例如 `"03-skills/behaviors/execute-core/"`），
不要展開成逐檔清單——對全新目錄的整批上傳，用目錄層級的 `-Paths` 才能跟 `git status` 的單行輸出對上。
逐檔 `-Paths` 只適用於「檔案已存在、只是內容變更」的既有路徑更新場景。

## 已知地雷（歷史、現已不適用）：claude-skills repo 存在無關的 disconnected `origin/master`

**2026-10-02 註記**：claude-skills repo 本身已退役（Jenkins host 上清空至只剩 `.git`/`.gitignore`，
本機 clone 也被使用者刪除），下方這整段 Rumi/master 轉接拓樸爭議已成歷史對照，不適用於新的
`agent-framework`/`agent-knowledge`/`agent-workspace`/`agent-space-rumi` 四庫——這四庫目前確認都是
乾淨的 `origin/master` 直接追蹤（見 [[reference-claude-skills-repo-git-topology]]），沒有這種轉接
問題。保留原文僅供「這類 git topology 地雷曾經發生過」的案例參考。

2026-09-18 確認（synocam-web-ui-autotest 專案，`rumi725p.synology.me` 上的
`/home/jenkins/claude-skills`）：這個 repo 的 `origin/master` 是一個跟真正協作歷史**完全無關**
的 disconnected history（只有一個 "Initial commit"，像是佔位分支）；真正在用、`publish` 實際
送達的是 `origin/Rumi`。本機分支名叫 `master`（HEAD 顯示），但 tracking 的是 `origin/Rumi`。

**正確手動流程**（不透過 `-Action publish` 時）：
```
git fetch origin
git rebase origin/Rumi   # 通常 no-op
git push origin master:Rumi
```

**絕對不要跑** `git pull --rebase origin master`——那會抓到不相關的 `origin/master` ref，
觸發一次巨大（上百個 commit）、完全無關的 rebase 衝突（實測踩到的衝突檔是
`synology-agent-workspace-maintain/STATE.md`）。

`-Action publish` 內部即使呼叫的是不帶 refspec的 `git push origin`，實測仍正確送到 `Rumi`
（該 repo 可能設了 push 的預設 refspec 映射，或本機分支/remote 設定已對好）——但這只保證
**透過 backend 工具**的路徑安全；一旦要手動跑 git 指令，務必先確認 tracking branch
（`git rev-parse --abbrev-ref --symbolic-full-name @{u}`），不要憑分支名字面猜測。

## 已知落差：-IgnoreNoise 與內建 pull --rebase 衝突

見 [[feedback-git-backend-publish-ignorenoise-rebase-gap]]——`-IgnoreNoise` 只跳過 noise-guard 的 refuse，不會連動跳過 commit 後自動執行的 `git pull --rebase`，雜訊檔還在工作樹上就會卡住；繞法是手動 SSH push。

## 取代關係

取代 `synology-git-sync.ps1` 成為 Synology git 操作的首選工具（2026-08-02 起）。

[[reference-sync-tool]]
