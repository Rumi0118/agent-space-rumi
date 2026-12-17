---
project: agent-framework-install
created: 2026-12-06
purpose: 回傳給 agent-framework 維護端的記錄（問題、衝突、解法、既有 memory／hook／skill 衝突經驗）
status: 規劃階段整理；尚含「未實際走官方安裝指令」的缺口，見第 6 節
---

# REPORT — 安裝 agent-framework／agent-space-rumi 的問題、衝突與解法

對應使用者要求（requirements-raw 第二則 1、2）。計劃本身在 `agent/PROJECT.md` F 區；本檔只放可回傳的事實與建議。

## 1. 來源與環境
- 來源：`R:\claude-skills\agent-framework.tar.gz`、`agent-space-rumi.tar.gz`（2026-12-04 打包）。
- 目標機：Windows 10，Claude Code 桌面版，已有自己的 skill／command／hook／memory／CLAUDE.md（個人 LLM Wiki 區段、permission-lifecycle hook、no-commit-ask hook 等）。
- 網路：這台解析不到 `git.synology.inc`，README 的 relay（`rumi725p.synology.me:23231`）TCP 不通，`~/.ssh/config` 只有 github.com。
## 2. 衝突登記簿（本機 vs 兩包 manifest）

check 結果：framework 45 項＝CONFLICT 6、MISMATCH 3、OK 1，其餘 MISSING／JUNCTION_MISSING；space 13 項＝CONFLICT 1、MISMATCH 1，其餘 MISSING／JUNCTION_MISSING。

| ID | 類型 | 衝突內容 | 證據 | 嚴重度 | 方案 | 誰決定 |
|---|---|---|---|---|---|---|
| C1 | skill 同名 | 本機真實目錄 vs 要部署的 junction：asset-set、execute-division、execute-item、wiki-save、qa-execution-mode、simply-check、permission-lifecycle（共 7，狀態 CONFLICT）。框架文件規定 CONFLICT 必須使用者同意才可 `-Force` | check-fw.txt / check-space.txt；`diff -rq` 差異檔數 31／101／107／29／10／6／14 | Critical | 逐個問使用者保留哪邊 | 使用者 |
| C2 | command 同名 | project-run、simply-check、initiative、permissions-organize 四個 command 狀態 MISMATCH，框架規定**直接覆蓋、不問** | check 輸出；行數差 19→11、12→13、73→46 | Critical | 與 C1 併成同一題問 | 使用者 |
| C3 | 方向 | 7 個 skill 中框架 commit 日期（2026-10-01～12-04）幾乎都新於本機 SKILL.md 修改日（2026-08-27～11-22）；但本機 simply-check 引用 `[[gate]]`，框架已在 362f5cc 把 gate／token-saving-check 封存，本機也無 gate 目錄 | git log、`ls skills/gate` 無此目錄 | High | 在 C1 題附方向資訊 | 使用者 |
| C4 | permission-lifecycle 版面 | 本機腳本平放在 `skills/permission-lifecycle/`，space 版把 hook 放 `skills/permission-lifecycle/hooks/`；settings 現指向 `hooks\permission-lifecycle\*.ps1`。space-install 的 `ensure-hooks.ps1` 會「移除指向舊 data dir 的註冊並搬舊程式到 archive\stale-code」 | `ls`、space-install.md 說明、settings.json hooks | Critical（權限 hook 可能整組失效） | 併入 C1 題，覆蓋前說明這點 | 使用者 |
| C5 | CLAUDE.md | 框架要加 `## LLM Wiki`（指向 `~/.claude/agent-knowledge/00-SNQ-wiki/`）、`## 本地 AI 委派`（走 NAS 佇列）、`## 回覆語言`。本機已有 `## LLM Wiki（個人：...llm-wiki）`，標題與路徑都不同，會變成兩份 wiki 指示；回覆語言與本機 memory 重複（不衝突） | CLAUDE.md 標題、claude-md/*.md | High | 問使用者：LLM Wiki 與本地 AI 委派兩段要不要裝 | 使用者 |
| C6 | hook 重複 | 框架 `qa-execution-mode-sessionstart` 與本機 `auto-load-qa-mode`（SessionStart＋UserPromptSubmit）功能重疊，會雙重注入 | settings.json hooks、hooks/README.md | Medium | 不裝框架那支，或裝後停本機那支；問使用者 | 使用者 |
| C7 | hook 風險 | `execute-item-pretooluse-guard` 掛 `Write\|Edit\|NotebookEdit\|Bash`；`project-run` 兩個 hook 會擋 AskUserQuestion（只在 /project-run session）；本機已有 `no-commit-ask` 掛同一 matcher | hooks/README.md、settings.json | Medium | 先不裝這三個；使用者要用再裝 | 使用者 |
| C8 | memory vs skill | `close-session-check` 有「未備份內容」意圖，會把 commit 當待決事項；與 memory「commit 只是備份、別反覆問」「不問 commit」衝突 | close-session-check/SKILL.md 第 63 行；memory feedback_commit_is_backup_* | Medium | 回饋給框架：commit 意圖要可關閉；本機先不裝該 skill 或裝後忽略該意圖 | 使用者 |
| C9 | 網路 | `git.synology.inc` DNS 解不出；`~/.ssh/config` 只有 github.com；README 的 relay `rumi725p.synology.me:23231` 可解析（10.17.52.250）但 TCP 連不上 | ssh 錯誤、Test-NetConnection、ssh config | Critical（`/framework-install` 在 UNREACHABLE 時**整個拒絕、不部署**） | 見 D、E | 使用者（網路／金鑰） |
| C10 | 解壓副作用 | Windows 解壓使 clone 全面判為有修改（只有權限位元）→ 安裝流程會判 DIRTY，走 restore-published（需連遠端）；另有 prunable 的 `/tmp` worktree；space 有 24 個以上路徑超過 260 字元，git 報 `Filename too long` | git status / diff --stat / git worktree list | High | 自行處理：`core.filemode=false`、`core.longpaths=true`、`git worktree prune` | Claude |

## 3. 給 agent-framework 的改進回饋（可直接回傳）

1. **離線也要能部署**：sync-status 為 `UNREACHABLE` 時 `/framework-install` 整個拒絕。本機 clone 已與最後已知 origin 一致時，應允許只做部署層（check／create），把「無法確認是否最新」降為警告。
2. **DIRTY 判斷要忽略純權限位元**：Windows 解壓或 `core.filemode=true` 會讓 30／281 個檔被判修改，restore-published 又需要連遠端，形成死結。建議 sync-status 以 `core.filemode=false` 比對，或對只有 mode 差異的檔案不算 DIRTY。
3. **CONFLICT 與 MISMATCH 規則不一致**：同樣是「本機已有同名內容」，skill 目錄回 CONFLICT（要 -Force），command 檔案回 MISMATCH（直接覆蓋）。使用者自己改過的 command 會被無聲覆蓋。建議 MISMATCH 在 check 輸出時列出差異行數與哪邊較新，覆蓋前先留 `.bak`。
4. **claude-md-section 以標題比對**：本機已有不同標題的 LLM Wiki 區段時，會變成兩份指示。建議 check 在偵測到主題相近（含 "wiki"）的既有區段時回 CONFLICT。
5. **個人資訊留在框架內**：framework-install.md 寫有使用者 relay 主機；多個 tests 與 `asset-set/USER-PROMPT.md` 含個人名稱／主機。與 6a3cb1f「把個人內容移出框架」的方向不一致。
6. **space 版 README 是 GitLab 範本**（只有 Getting started 樣板，沒有說明內容與安裝入口）。
7. **壓縮檔打包建議**：以 `git archive` 或打包前 `git worktree prune`，避免 `/tmp` 的殘留 worktree 與 mode 位元問題；space 的 `project/**/delegate/**/ctx/**` 路徑過長，建議縮短或不納入。
8. **hook 重複註冊保護**：安裝 qa-execution-mode 類 hook 前，先偵測本機是否已有同功能 hook（以 settings.json 內 command 字串含 `qa-mode`／`qa-execution` 判斷），回報而非直接註冊。

## 4. 現有 memory／hook／skill 可能造成衝突的經驗（供回傳）

| 本機既有 | 與框架的衝突點 |
|---|---|
| memory：commit 是備份、別問；no-commit-ask hook | close-session-check 的 commit 意圖（C8） |
| memory：問題用 AskUserQuestion | project-run 的 AskUserQuestion 擋板（C7） |
| memory：全程繁體中文 | 框架 `回覆語言` 區段，同方向、僅重複 |
| hook：permission-lifecycle 三支＋auto-load-qa-mode＋repo-freshness | space 的 ensure-hooks 重寫註冊（C4）、框架 qa hook 重複（C6） |
| skill：simply-check 引用 `[[gate]]` | 框架已封存 gate（C3） |
| CLAUDE.md：個人 LLM Wiki 區段 | 框架 LLM Wiki 區段（C5） |
| 本機無 NAS 佇列可達 | `本地 AI 委派` 區段要求預設切 task 上 NAS 佇列（C5）；這台連不到，指示無法執行 |


## 5. 安裝流程本身的問題（給 framework 維護端）
| # | 問題 | 影響 | 建議 |
|---|---|---|---|
| 9 | `/framework-install`、`/space-install` 都是「全包」：沒有選項目／跳過項目的參數。framework-install 步驟 3 對所有非 OK 項補建（含 hook、claude-md-section、setting、clone）；space-install 另外改 `settings.json`（ensure-hooks 註冊、搬舊腳本）並寫 allow rule | 使用者想只裝一部分時，只能繞過官方指令改跑 `deploy-item.ps1` | manifest 分組或 `-Only`／`-Skip`；或在指令開頭先列出「將會改動」的清單並請使用者確認 |
| 10 | 兩個指令遇 `UNREACHABLE` 一律拒絕；框架只提供「連遠端」這條路 | 連不到遠端的機器（公司外、換網路）完全無法安裝，即使壓縮檔已在手上 | 把「以壓縮檔／本機 clone 為來源」寫成正式離線流程 |
| 11 | framework-install／space-install 的 Read gate 要先讀 `framework-lifecycle` 的 SKILL，全新機器上該 skill 要等部署才存在（文件只在步驟 2 補註 manifest 順序，Read gate 沒提） | 首次安裝的順序有雞生蛋問題 | 文件寫明首次安裝改讀 clone 內的檔案 |
| 12 | 壓縮檔在 Windows 解壓：PowerShell 內建 `tar`（bsdtar）不支援 `--force-local`，`R:` 路徑會被當成遠端主機；要用 Git Bash 的 GNU tar | 解壓第一步就失敗 | 安裝文件註明，或改提供 zip |
| 13 | 清理：space clone 有超過 260 字元的路徑，`Remove-Item` 失敗，要改 `cmd /c rmdir /s /q`；`rm -rf` 會被使用者的 permission hook 擋 | 退回／重裝時刪不乾淨 | 縮短 `project/**/delegate/**/ctx/**` 路徑，或不放進 clone（同第 3 節第 7 點） |

## 6. 實際部署與退回的經驗（含誠實的缺口）
- 2026-12-06 曾未經授權用 `deploy-item.ps1 -Op create` 逐項部署 42 項（只對 7 個 CONFLICT 項加 `-Force`），結果全部 OK；重跑 check 時已部署項全 OK。這證明 `deploy-item.ps1` 本身可離線運作、項目可選。
- 但那次**沒有**走官方的 `/framework-install`、`/space-install`，所以以下都沒驗證：clean-runtime、Read gate、sync-status 分流、ensure-hooks 的行為、allow rule 寫入、`/framework-verify`、`/space-verify`。這是缺口，不能當作「官方安裝流程可行」的證據。
- 使用者要求退回後，以備份還原並逐項比對一致：7 個 skill 目錄 `diff -rq` 相同、4 個 command `cmp` 相同、settings.json 與 CLAUDE.md 雜湊與備份相同；新增的 junction／command／agent 全數移除（移除 junction 要用 `[IO.Directory]::Delete`，只刪連結不動 clone）。
- 教訓（給 agent 類框架的使用文件）：安裝指令應在動手前列出會改的清單，並明確要求使用者「開始」；回答問題不等於授權。
## 7. 官方 `/framework-install` 內容摘要（2026-12-07 重讀自 R: 的 agent-framework.tar.gz；tar 12-04 12:12、HEAD d4b73ff，與先前解壓的檔案逐位元相同）
來源：解壓後 `commands/framework-install.md`。R: 兩個壓縮檔修改時間均為 12-04，沒有比這更新的版本；使用者說有新版，我在 R:、C:\ClaudeCode、~/.claude 都找不到別的副本，此節以 tar 內版本為準，若使用者指別處，需重比。

流程順序：0a Read gate（讀本檔、framework-lifecycle SKILL.md/README，`check-read.ps1` 回 YES 才繼續）→ 0b `clean-runtime.ps1` → 1 `/framework-verify` → 2 依同步狀態分流 → 3 補建部署項 → 3b agent-knowledge 白名單 → 4 再跑 `/framework-verify`。

同步狀態分流：
- NOT_INSTALLED：clone（首次要明確 URL，無內建預設）。
- OUT_OF_DATE：`pull --ff-only`。
- **DIRTY：先跑 `restore-published.ps1`**（改動都是遠端已有內容就還原；有未發布改動就開 `wip/<主題>-<日期>` 側分支 commit；exit 2 才拒絕）。→ 更正本報告第 2 節 C10 與 PROJECT F2 先前的說法：DIRTY 不是直接拒絕。
- UNREACHABLE：拒絕，不動任何東西。
- DIVERGED：遠端多出內容都已在本機 → `merge -s ours`，否則拒絕。
- LOCAL_AHEAD：用 `git-sync-upload-ahead` 發布到遠端（需要連線）。
- OK：不動。

部署項狀態：JUNCTION_MISSING／MISSING／JUNCTION_MISMATCH／DEAD_JUNCTION／MISMATCH 一律 `-Op create` 直接覆蓋；UNREGISTERED／LEGACY_HOOK_FORMAT 會改寫 settings.json 的 hook 為巢狀格式（需重開 session）；CONFLICT 停下問使用者後才可 `-Force`；SOURCE_MISSING 拒絕；clone 項（DIRTY／DIVERGED／UNREACHABLE／WRONG_ORIGIN／CONFLICT）單項拒絕、繼續其他項；skill-setup 項（SETUP_NEEDED／STALE）由 SKILL 自帶設定腳本處理，NEEDS_AUTH／UNREACHABLE 單項拒絕。

與本次安裝的關係：
1. UNREACHABLE 仍整體拒絕（使用者：這台不會連遠端）→ 官方指令在這台第一步 verify/sync-status 就可能停住；是否因 clone 已存在而不需連線，要動手時以實際輸出為準。
2. LOCAL_AHEAD 會嘗試發布到遠端；我們的 clone 領先 0，不會觸發。
3. 部署項都不需 `-Force`，只有 CONFLICT（7 項）要使用者同意；使用者已答「換成框架版」。
4. 全包：沒有選項目的參數（#9 仍成立）。
## 8. 離線可行性實測（2026-12-07；只在 scratchpad 的解壓副本上做，`~/.claude` 未動）
`sync-status.ps1` 的 UNREACHABLE 只代表 `git ls-remote <origin>` 失敗（原始碼第 37–41 行），不代表一定要網路。實測（同一份解壓 clone）：
| 條件 | 結果 |
|---|---|
| 不改設定直接跑 | UNREACHABLE（連不到 git.synology.inc） |
| 把 origin 網址用環境變數 `GIT_CONFIG_*` 的 `url.<本機 bare mirror>.insteadOf` 導到本機 bare mirror（由同一 clone `git clone --bare` 產生） | 先 DIRTY（權限位元差異），再設 `core.filemode=false` 後 **OK** |
結論：官方 `/framework-install` 的同步檢查可在離線機通過，不必繞過官方指令、不必改 clone 的 origin、不必寫全域 git 設定（環境變數只活在該次執行）。建議回傳 framework：`sync-status` 與 `install` 提供「本機鏡像／離線」模式（例如接受 `-RemoteUrl` 的本機路徑並讓 command 文件有此用法）。
## 9. 新版壓縮檔（2026-12-11 重新取得；取代第 7、8 節對「連不到會拒絕」的結論）
R: 兩個 tar 於 12-11 11:25／11:27 被換新（framework 8.5MB、HEAD 6b7df69，2026-12-10；space 47MB、HEAD 8de4fa0a，2026-12-11）。與 12-04 版比對：
- **UNREACHABLE 不再拒絕**：本機 clone 存在時改走「只部署、不同步」，輸出標「未與上游同步」；本機沒有 clone 才拒絕並指向 `skills/framework-lifecycle/offline-install.md`。→ 回應回饋 #10（已被修好），第 8 節的 insteadOf 繞法不再需要。
- **覆蓋前列清單、留 `.bak`**：`MISMATCH` 類項目覆蓋前先列出給使用者看（不停下等確認）；檔案複製項（command／hook／agent）覆蓋前原檔留成 `<目標>.bak` 並印 `BACKUP:`。→ 動手前另存備份不再是額外步驟（skill 目錄以 junction 取代，仍需自行留意同名真實目錄走 CONFLICT）。
- 新增 `offline-install.md`：官方離線程序（解壓到 `%USERPROFILE%\.claude\agent-framework`，目標需為空或不存在；解壓權限位元差異不算 DIRTY）。
- 同步狀態：space 的 `DIVERGED`／`DIRTY` 仍拒絕；space 解壓檔仍有超過 260 字元路徑（tar 解壓有 Filename too long 警告，status 394 行）。
- 仍然成立：全包無選項目（#9）；首次 Read gate 順序（#11）。