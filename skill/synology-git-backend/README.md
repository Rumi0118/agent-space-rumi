# synology-git-backend

- 這是 script 資產（class: script），主體是 `synology-git-backend.ps1`，透過 SSH 對 Jenkins host 上的 git working tree 做遠端 git 操作，服務 `asset-storage-path` SKILL 的 synology-git backend 契約
- 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
- `synology-git-backend.ps1` 提供 26 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref），寫入類動作全部帶 baseline-guard（`remove`/`remove-commit`/`nas-commit-native` 除外——刪除操作、以及直接 commit 既有 dirty 內容的操作，沒有單一「新內容」blob 可比對雜湊，語意由 SKILL.md 定義）
- 新增 `write-commit` 動作（v2.10.0+）：單檔「taxonomy 檢查→baseline 新鮮度檢查→scp→scoped commit→push」原子動作，全程持有同一把 remote-mutex，消除既有 write 與 publish 分兩次獨立呼叫時、兩個 session 交錯編輯同一檔案互相覆蓋的競爭窗口；baseline 不符時額外把當下 remote 內容下載到 `<LocalFile>.remote-latest` 供直接讀取，不自動 merge、不自動重試；push 步驟（非 `pull --rebase` 步驟）失敗只印警告，本地 commit 已成立不受影響
- 新增 `remove-commit` 動作（v2.11.0+）：單路徑「確認存在（已不存在則 idempotent 成功）→ git rm →（可選 `-Paths` 併入同批已寫入路徑）→ scoped commit → push」原子動作，全程持有同一把 remote-mutex，消除既有 `remove` 與 `publish` 分兩次獨立呼叫時、中途中斷導致「已刪除但未 commit」中間態的風險；沒有待 commit 變更時直接回報 idempotent no-op，不產生空 commit；push 步驟失敗同樣只印警告不回滾。設計 Contract 見 `07-plans/skills-delete-atomic-remove-commit/skills-delete-atomic-remove-commit.md`
- write action 帶 TAXONOMY rule engine（v2.0.0+）：對 claude-skills repo 每次 write 先從 remote `cat TAXONOMY.rules.json`，違反 allow/deny 直接 REFUSE、fail-closed；`-Force` 不跳過 taxonomy 檢查
- publish -Paths 精準 scope（v2.1.0+）：`git commit -F msg -- <paths>` 只 commit 指定路徑，不會誤帶走 remote index 上其他 staged 檔
- publish 新增 `-IgnoreNoise` partial-force（v2.9.0+）：caller 明確表態時，noise-guard 從硬性拒絕降級為只 commit `-Paths` 指定範圍、noise 保持不動；每次使用寫入一筆稽核紀錄（呼叫者/路徑/時間），不帶旗標時行為不變
- 新增 `verify-published` 動作（v2.9.0+）：這條 repo 是兩跳鏡像（本機 → jenkins host → 真上游 `git.synology.inc`），本動作在 jenkins host 上比對本地 HEAD 與 `git ls-remote` 對真上游的結果，不一致即回報失敗，補上先前只驗證得到第一跳的缺口
- 新增 `delete-branch` 動作（v2.9.0+）：一次處理分支刪除的兩跳（`push --delete` 清第二跳、`branch -d` 清第一跳），並提醒呼叫端自己的開發機仍需 `git fetch --prune`
- auto-skill-sync（v1.5.0+）：對 claude-skills repo 每次實質動作前，靜默拉取本機無衝突、單純落後的 governed 檔案並更新 sidecar；沒變化零輸出、失敗絕不影響原呼叫
- Edit / Write / MultiEdit / NotebookEdit 到本機 governed 檔案（同資料夾內存在 `.basehash` sidecar）觸發前，PreToolUse hook 先做 version-check：本機 sidecar 與遠端 HEAD 不一致且本機無修改 → strict block，錯誤訊息附上 read 指令；有本機修改則放行不干擾使用中變更
- Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.23.0（v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（唯讀 live，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
- v2.22.0 新增 Upload guard：整檔上傳會取代上游那一份，所以 `write`、`write-commit`、`push-files`、`sync-upload-ahead`（含 `-TempWorktree`）、`archive-plan` 都要以 `-BaseCommit <sha>` 宣告檔案的編輯起點 commit（`read -Ref` 印出的 sha，或自己 clone 裡 `git merge-base <上游> HEAD`）。上傳前 backend 先 fetch 上游；檔案已在上游、上傳內容又不是上游本身的內容時，沒有 `-BaseCommit` 或上游自該 commit 起改過該檔就拒絕，訊息以 `upload-guard` 開頭並印出上游改過的行，請 `read -Ref` 後把自己的改動疊上去再上傳；新檔（上游沒有）不需基底。此檢查不受強制旗標影響，也不依賴 `.basehash`（`.basehash` 只證明最後一次讀取，不證明編輯起點）。每次呼叫寫一行 audit（`[upload-guard]`、action、force、base、上游 sha、root、path、result）到腳本旁的 `upload-guard-audit.log` 或 `-AuditLogPath`。舊版 backend 不認得 `-BaseCommit` 會因未知參數而拒絕（fail closed）；已部署的舊副本（例如 `~/.claude/scripts/synology-git-backend/` 的 v1.6.0）無法由本 repo 改正，要靠部署更新（已記於 `todo-backend-v2130-other-deployment-copies-sync-20261007`）。wrapper `git-sync-upload-ahead`（v1.3.8）自己帶 `-BaseCommit`。測試 `tests/self/upload-guard-behavior.ps1`、`tests/self/upload-guard-static.ps1` 與 live `tests/upload-guard.tests.ps1`
- v2.21.0 新增 Upstream baseline rule：判斷「已發布」「變更了哪些路徑」「改動前基準」一律以上游 commit（fetch 後的 `<upstream remote>/<branch>`，或指定 sha）為基準，不用 NAS 主樹或本機 clone 的工作檔——`sync-upload-ahead -TempWorktree` 之後兩者都會落後上游，peer 未提交的檔案也使它們不可信。(1) `verify-published -Commit <sha>`（`-Commit` 可省略）先 fetch 上游，再檢查該 commit（預設為主樹 HEAD）是否在上游裡，主樹落後不再把已發布的 commit 判成失敗；失敗訊息只有兩種固定字串之一：`NOT PUSHED TO UPSTREAM`（上游沒有該 commit、第二跳未到）或 `MAIN TREE LAGS UPSTREAM`（主樹落後且不認得該 commit，請查 sha）；連不到上游同樣失敗（fail closed）。(2) `rev-parse`／`log`／`diff-paths` 預設以剛 fetch 的上游 tip 為基準，`-Ref <ref|sha>` 可覆寫（`-Ref HEAD` 明確要主樹）。(3) 新動作 `fetch-upstream-ref [-LocalRepo <clone>] [-BranchName <b>] [-Commit <sha>] [-DryRun]` 只作用於本機 clone（不需遠端身分、不取遠端鎖）：把上游 tip 抓進私有 ref `refs/sgb/upstream/<remote>/<branch>`，工作檔、index、HEAD、分支都不動；`-DryRun` 只印計畫。clone 的 `origin` 若只是 NAS 主樹則只到第一跳，需把 `-UpstreamRemote` 指向真正上游或改用 `read -Ref`。(4) `-TempWorktree` 發布成功後印出 `PUBLISHED sha: <sha>` 與後續動作提示。實作在 `upstream-baseline.ps1`；測試 `tests/self/upstream-baseline-behavior.ps1`（臨時 git repo、本機 bare 上游）與 `tests/self/upstream-baseline-static.ps1`
- v2.20.0 新增 `read -Ref`：NAS 主工作樹落後上游、又因 peer 未提交的追蹤檔讓 `merge-ff` 被拒時，`-Action read -Ref <ref> -RemotePath <p> -LocalFile <f>`（例如 `-Ref origin/master`；ref 以上游名開頭時先 fetch）取回該 ref 已 commit 的內容並登記該內容的 sha256 baseline，與 `sync-upload-ahead -TempWorktree` 比對的基準相同，之後寫入即可成功；只讀主樹、不動 peer 的檔案；`-LocalFile` 必填、ref／路徑字元檢查、任何失敗都不留下載檔與 `.basehash`（fail closed）；一般 `read` 行為不變；`-TempWorktree` 寫入因 baseline 被拒時，訊息會點名 `read -Ref`；測試 `tests/read-ref.tests.ps1`（live NAS 拋棄式 repo）與 `tests/self/synology-git-backend-read-ref-v2200.ps1`（靜態）
- v2.13.1 新增 `remote-root-normalizer.ps1`（純函式 `Resolve-RemoteRoot`，由主腳本 dot-source，同 `nas-rev-sync-parser.ps1` 模式）；單元測試 `tests/remote-root-normalizer.tests.ps1`
- v2.14.0：`remove`/`remove-commit` 刪除後以 `rmdir` 往上清掉變空的父目錄（git 不追蹤空目錄；不會越過 RemoteRoot、非空目錄不動）；`write`/`write-commit` scp 後以 `stat` 驗證遠端檔案存在且位元組數相符，不符就失敗而非回報假的 `OK write`。測試：`tests/remove-prune-and-write-verify.tests.ps1`（live，拋棄式 /tmp repo）。
- v2.13.2 新增 `local-path-normalizer.ps1`（純函式 `Resolve-LocalPath`，主腳本進入點對 `-LocalFile`/`-MessageFile`/`-SshKey`/`-FileMapFile`/`-AuditLogPath` 及 FileMap 各筆 `local` 套用；`/c/x`、`/cygdrive/c/x` → `C:\x`，單字母開頭一律視為磁碟機（行為變更：`/c/x` 不再代表當前磁碟機的 `\c\x`），轉換時 stderr 印 `[local-path] converted ...`；其餘路徑原樣）；單元測試 `tests/local-path-normalizer.tests.ps1`
- `publish`/`write-commit` 共用的 `Invoke-PublishCore`，`-Paths` 指定的路徑若已全部 staged（例如
  `git mv` 後的舊路徑半邊），過去會在 `git add -- <Paths>` 這步直接 `fatal: pathspec ... did not
  match any files` 中止整個 publish（2026-10-02 close-check-rumi STATE.md 發布時實際踩到，當下
  改用原生 ssh 手動 commit+push 繞過）。v2.11.4 修正：`git add` 前先用同樣 scope 的
  `git status --porcelain` 探測，探測結果為空（代表這批路徑已完全 staged、沒有待加入的工作區異動）
  就略過 `git add` 直接進 commit 步驟，不再誤判為失敗；`git commit -- <Paths>` 本來就會從 index
  撈已 staged 的內容，這段邏輯本輪未變動
- 單檔原子發布（scp 上傳＋sha256 核對＋commit+push＋落地複查）優先改用本資料夾的
  `native-publish-verify.ps1 -Action write-verify-publish`，不要再手動兜 wrapper 的
  `read`→改內容→`write`→原生 ssh commit+push 這種臨時流程——該 companion script 已經把「wrapper
  自身回報成功不可信」「直接 scp 可能被 auto mode 分類器以 `[Modify Shared Resources]` 擋下」這兩
  個本輪實際遇到的問題一次收斂掉，詳見下方 companion script 段落
- `describe` 輸出的 `capabilities` 陣列須與腳本實際能力一致（本輪新增 `remove-commit`）
- 移除內部 commit 訊息準備邏輯裡寫死的 `Co-Authored-By: Claude Opus 4.7` fallback（v2.11.3+）：原邏輯只要呼叫端訊息沒帶 `Co-Authored-By:` 就自動補上這行，型號寫死且從未隨模型更新（追溯至初次批次匯入 commit `78ae3d3`，2026-09-29 即存在），實際造成近期一筆 commit（`1b59cdb`）署名與當下 session 真實使用的模型不符；修正後腳本不再自動補 trailer，完全交由呼叫端依自己 session 當下的 attribution 慣例把正確 trailer 寫進 `-Message`
- v2.13.0 擴充 v2.11.4 的 `Invoke-PublishCore` `git add` 修復：每個 `-Paths` 項目先分類（工作區／index／HEAD），只有工作區或 index 有的才進 `git add -A`，已 staged 的刪除（`git mv` 舊路徑、`git rm`）只留在 commit pathspec，加了又刪的路徑從 commit 範圍剔除，全部剔除則印 `nothing to commit` 直接結束；publish-noise-guard 認得目錄前綴，rename 列的新路徑在 `-Paths` 內時自動把舊路徑併入並印 NOTE，不再需要 `-IgnoreNoise`；commit 後若仍有與 `-Paths` 相關的 staged 殘留則警告並跳過 `pull --rebase`（防禦性，實務難觸發，僅靜態驗證），不相關的 staged 路徑不處理；`-Paths` 內有工作區／index／HEAD 皆不存在的項目時，在 stage 任何東西之前就報 `did not match any files`（不留半 staged 狀態）；`sync-upload-ahead` 傳 `-AllowUnknownPaths`，已不存在的 `-DeletePaths` 項目只印 NOTE 略過（冪等）；非 ASCII 路徑以 `core.quotepath=false` 比對；`remove-commit` 探測完整 `git status --porcelain`、保留 rename 兩半（`-RemotePath` 範圍外的 rename 新路徑會一併進同一個 commit）；`sync-upload-ahead` 的 `git rm` 改用單引號跳脫。過去的手動繞法（`git reset -q -- <舊路徑>`、`nas-commit-native` 補提交）不再需要。實機測試：`tests/publish-staged-deletion.tests.ps1`
- MEMORY `[[reference-asset-storage-path-synology-git-backend-script]]` 是本機安裝路徑的權威來源；原本記載在此的兩筆舊 MEMORY slug 經 2026-10-02 全文搜尋確認已不存在、已從 SKILL.md 的 Related MEMORY slugs 表移除（細節見 SKILL.md 同表下方附註）；呼叫慣例請見本檔下方「呼叫慣例與已知陷阱」一節
- 本資產完成一輪更新後，須 publish 到 claude-skills repo 遠端 `03-skills/tools/synology-git-backend/`（README / USER-PROMPT / SKILL / .ps1 / hooks / tests），本機 `.basehash` sidecar 同步 refresh
- 除本路徑外另有兩個實體部署點（`06-utils/claude-tools/synology-git-backend.ps1` 與本機非 git 管控的 `C:\Users\User\.claude\tools\synology-git-backend\synology-git-backend.ps1` 執行時實際使用的 runtime 副本，2026-09-20 修正——原記載的 `C:\ClaudeCode\work-script\...` 路徑已不存在，屬過期記錄）；三者是否收斂為一份、各自現況與消費者，見 `07-plans/synology-git-backend-upload-reliability/` 的 Evidence

- SPEC gate 的回歸防線：`tests/spec-gate/check-sgb-spec.ps1 -BaselineFile tests/spec-gate/baseline-subjects.txt` 把違規逐項（SUBJECT 內容鍵）與已提交的基準比對，新增違規為 `NEW`（exit 3）、基準已不再出現的為 `STALE`（exit 4）；基準檔只減不增，由 `tests/self/synology-git-backend-spec-gate-no-new.ps1` 經 `run-self-tests.ps1` 強制。

- **呼叫慣例與已知陷阱**

- backend 對 remote 做 `write`/`publish`/`write-commit`/`remove-commit`/`push-files` 等 mutate 後，本機這份 clone 的分支指標不會自動跟著移動；要在本機再做 `git status`/`diff`/`log` 等核對前，須先 `git fetch && git pull --ff-only`
- `write` 動作只支援 `-LocalFile`（從本機檔案讀內容上傳），不支援 `-Body`/`-BodyFile` 這類直接塞字串的參數
- 用 Git-Bash（MSYS）呼叫本工具時，`-RemoteRoot /home/x` 會被 MSYS 改寫成 `C:/Program Files/Git/home/x`；v2.13.1 起腳本進入點以 `Resolve-RemoteRoot`（`remote-root-normalizer.ps1`）自動還原已知 MSYS 前綴（Git／msys64／cygwin），`//home/x` 亦等價。還原不了的值（含 `/tmp/x` 被轉成使用者 Temp 目錄、其他磁碟機路徑、相對路徑、UNC、`~`）一律在連線前 fail-closed 並提示改用 `//tmp/...` 或設 `MSYS2_ARG_CONV_EXCL='*'`。`-SshKey` 等本機 Windows 路徑參數仍不要設 `MSYS_NO_PATHCONV=1`（會讓 Windows 路徑原樣保留，通常沒問題，但同一 shell 其他指令勿沿用）。（v2.13.2 起 `-LocalFile`/`-MessageFile`/`-SshKey`/`-FileMapFile`/`-AuditLogPath` 若收到 Git Bash 形式的 `/c/...` 會由 `Resolve-LocalPath` 自動轉成 `C:\...`，不再需要為這些參數設定上述變數）
- `MSYS_NO_PATHCONV=1` 只該包住呼叫本工具那一行指令；同一個 shell session 內若接著要操作本機路徑的其他 git/檔案指令，不要沿用同一個環境變數設定
- 本機這份 `claude-skills` clone 對 `/home/jenkins/claude-skills` 是唯讀消費端（non-bare + `denyCurrentBranch`），不能從這裡直接 `git push`；所有寫入一律經本 backend 腳本（另見 `01-intro/02-repo-clone/README.md` 第 33 行既有規則）
- `-Paths` 多檔案一律是逗號分隔的單一字串（`"a,b,c"`），不接受 PowerShell 陣列
- `diff-paths` 的 `-Paths` 是必填參數；不給就直接報錯，不會退化成「列出 `-BaseRef` 之後所有變動路徑」的全庫掃描行為——呼叫前要先知道要查哪些具體路徑
- `-LocalFile` 一律用原生 Windows 絕對路徑（例如 `C:\...`），不要用 Bash 風格的 `/tmp/...` 路徑——否則本機雜湊計算對不上，`.basehash` sidecar 不會正確寫入
- `MSYS_NO_PATHCONV=1` 與 `MSYS2_ARG_CONV_EXCL='*'` 須同時設定，缺一都可能踩坑：缺 `MSYS_NO_PATHCONV=1` 會讓 Windows 路徑被 MSYS 靜默轉換成 POSIX 路徑（見上一則）；缺 `MSYS2_ARG_CONV_EXCL='*'` 則即使已設 `MSYS_NO_PATHCONV=1`，仍會導致 `-SshKey` 等看似 Windows 路徑的參數被誤轉，且本工具內部呼叫 scp 時遠端 `user@host:/path` 參數也會被誤轉（2026-09-16 實際重現）（v2.13.1 起 `-RemoteRoot` 已由 `Resolve-RemoteRoot` 自動處理、不再依賴這兩個變數；本則僅適用其他路徑類參數）（v2.13.2 起 `-LocalFile`/`-MessageFile`/`-SshKey`/`-FileMapFile`/`-AuditLogPath` 若收到 Git Bash 形式的 `/c/...` 會由 `Resolve-LocalPath` 自動轉成 `C:\...`，不再需要為這些參數設定上述變數）
- tar 封存陷阱：組 `tar -czf` 等指令時不要用 Windows 絕對路徑（例如 `C:\...`）當輸出或參照路徑，MSYS 版 tar 會把磁碟機字母誤判為遠端 host 前綴而失敗（`tar (child): Cannot connect to C: resolve failed`）；改用先 `cd` 到來源目錄、以 POSIX 風格相對路徑組指令
- **`git-read` 落地的 CJK 檔案用 `Get-Content` 檢視會顯示 mojibake（純顯示層問題，檔案本身完好）**：這是本機 PowerShell console 用系統 codepage（本機 CP950）輸出中文內容造成的顯示失真，不是 `git-read` 寫壞了檔案——檔案落地後仍是正確的 UTF-8。看到亂碼時不要誤判成內容損毀而重新處理，改用 Read 工具或其他明確以 UTF-8 解碼的方式（例如 `Get-Content -Encoding UTF8`）檢視即可看到正確內容。（與 `ps1-cjk-anchor-mojibake` 是不同案例：那條是 `.ps1` 腳本內 CJK 字面值在**解析期**被誤譯，屬真實內容損毀；這條純屬**顯示層**失真，兩者修法不同，不要混記。）

- **native-publish-verify.ps1（companion script，2026-10-02 新增）**

- 與本體 `synology-git-backend.ps1` 同資料夾下的獨立新檔案，**不修改、不依賴**本體的
  write/publish/write-commit/remove-commit 內部邏輯——本體這些動作仍是透過自身的 scp／
  baseline-guard 機制落地，而本 companion script 存在的前提正是「連本體自己回報的成功都不能
  直接信任」（上面「呼叫慣例與已知陷阱」多則條目都是這類假成功案例），因此全程只用原生
  `ssh`/`scp` 子行程操作，不呼叫本體一行程式碼。
- 兩個介面：
  - `-Action write-verify-publish -LocalFile <本機路徑> -RemoteRoot <repo路徑> -RemotePath
    <相對路徑> -CommitMessage <msg>`：baseline 檢查 → `scp` 上傳 → 本機/遠端 `sha256` 比對 →
    `git add && git commit && git push` → 落地複查，五步驟任一失敗立即 fail-fast、非 0 exit，
    不進入下一步。
  - `-Action verify-publish -RemoteRoot <repo路徑> -ExpectCommit <hash> [-ExpectTrailer <字串>]
    [-ExpectStatPattern <正則>]`：適用任何方式（含本體 `publish`）落地後的複查，比對 HEAD／
    commit trailer／diff 內容是否符合預期。
- **已知陷阱（Execute 階段實測發現）**：`git show --stat` 在非互動 ssh session 下對長檔名路徑
  會截斷並加上 `...` 前綴（終端寬度假設所致），拿截斷後的字串做 pattern 比對會誤判不符；本
  script 的 `verify-publish` 改用 `git show --numstat`（機器可讀、不截斷）取代 `--stat` 做比對
  依據，純顯示用途才考慮 `--stat`。
- 連線參數（`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey`）皆有預設值且可被呼叫端覆寫；`-SshKey`
  預設值是明確 Windows 反斜線路徑，不依賴 shell 展開（理由同上面 `-LocalFile` 那則陷阱）。
- 詳細 Contract/Plan/Execute 記錄見
  `agent-space-rumi/project/synology-agent-script-maintain/items/` 下
  `todo-native-ssh-postpublish-verify-script-20261001.md`（或收尾後的 `archive/` 對應檔案）。

## Upstream baseline rule

判斷下列三件事，一律以上游 commit（fetch 後的 `origin/<branch>`，或指定 sha）為基準，不用 NAS 主樹或本機 clone 的工作檔：

- **已發布**：某 commit 是否已發布（`verify-published [-Commit <sha>]` 先 fetch 上游，再檢查該 commit 是否在上游裡）。
- **變更了哪些路徑**：兩個時點之間哪些路徑變了（`diff-paths`、`log`、`rev-parse` 預設用剛 fetch 的上游 tip；`-Ref <ref|sha>` 可覆寫，`-Ref HEAD` 明確要主樹）。
- **改動前基準**：改動要拿來比對的基準（用 `read -Ref origin/<branch>` 讀，或用 `fetch-upstream-ref` 抓進 clone；它只寫私有 ref `refs/sgb/upstream/<remote>/<branch>`，工作檔、index、HEAD、分支都不動）。

原因：`sync-upload-ahead -TempWorktree` 之後，NAS 主樹與本機 clone 都會落後上游，工作檔裡還可能有別的 session 未提交的檔案，兩者都無法回答「什麼已發布」。細節與兩個固定失敗字串（`NOT PUSHED TO UPSTREAM`、`MAIN TREE LAGS UPSTREAM`）見上方「v2.21.0 新增 Upstream baseline rule」那一條。
