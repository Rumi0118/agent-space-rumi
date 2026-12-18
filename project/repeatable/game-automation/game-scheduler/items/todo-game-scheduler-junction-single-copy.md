# game-scheduler-junction-single-copy（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/game-scheduler-junction-single-copy`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/game-scheduler-junction-single-copy/`（9 個文字檔）。
- 個資已換成佔位符。

---

# game-scheduler repo 路徑改 junction（單一實體，B7b）

背景：B7（`plans/game-scheduler-version-divergence-sync/`）把 repo 副本同步成「鏡像」。使用者 2026-09-30 追加裁示：**改成 JUNCTION，只留一個物理檔案**；
並在 QA 提出「git 穿透寫入部署檔」風險後裁示：**git 繼續追蹤 5 個檔＋加護欄**（選項「繼續追蹤＋護欄」）。
→ 部署目錄 `<DROPBOX-ROOT>\Game\game-scheduler\` 是唯一實體；repo 的 `work-script/game-scheduler/` 改成指向它的 junction。
project/ 歸屬：repeatable／game-automation／game-scheduler，沿用既有目錄。

實測前提（scratch repo，2026-09-30，證據存 `evidence/`）：
- 本 repo `core.symlinks=false`、`core.autocrlf=true`：git 把 junction 當一般目錄走進去，追蹤檔照常可見；`git add <目錄>` 會把部署目錄未追蹤檔（含 2.3GB `game-sync.log`）加入 → 必須先有 `.gitignore` 規則。
- 對 5 個追蹤檔設 `git update-index --skip-worktree` 後：`git restore`／`git checkout -- <檔>`／`git stash`／同 commit 的 `git reset --hard` **不會**覆寫部署檔；**但切 branch、`reset --hard` 到內容不同的 commit 仍會覆寫**（殘餘風險，明寫入 RESUME）；`git clean -fdx` 會刪部署目錄未追蹤／被 ignore 的檔（禁令）。
- PowerShell 5.1 `Remove-Item -LiteralPath <junction>` 會拋 NullReferenceException 且不移除（安全失敗）；移除 junction 只能用 `cmd /c rmdir`。
- autocrlf：git 寫回檔案時依 autocrlf 改換行（blob 是 LF），部署端 gs-start／gs-stop 為 LF、其餘為 BOM＋CRLF——任何一次 git 寫入都會改變部署檔位元組。

## 怎麼做（不是義務，Contract 區塊以外皆屬做法）

順序（關鍵：`.gitignore` 必須先於 junction，避免其間別的 session 的 `git add -A` 吃進 2.3GB log）：
1. 開工前基準：部署端 6 檔 sha256、部署目錄 `Get-ChildItem -Force` 16 項的名稱＋大小快照、兩個行程（PID 9984 game-scheduler.ps1、PID 6220 gs-watcher.ps1，StartTime 皆 2026-09-21 08:40:39）、`git rev-parse --short HEAD`（ba89dd8）、`git status --porcelain -- .gitignore`（必須為空）、`git diff --numstat` 對 `PROCESS_LOG.md`／`agent/PROJECT.md`（14/0、10/0）、`git ls-files --eol work-script/game-scheduler`（前）。
2. ① `contract: [B7b]` commit（只含本 plan 檔；`evidence/skip-worktree-scratch-test.txt` 是先於執行寫成的前置實測，留到 evidence commit 才 add，contract commit 只 add plan 檔本身）。動工前檢查（結果貼進 Evidence）：`plans/game-scheduler-freeze-detection/` 尚未動工——`git log --oneline --grep=freeze-detection` 只有其 contract commit，部署端 hash 仍為預期值。
3. ② `docs: [B7b] gitignore` commit（**只含 `.gitignore`**，追加 `work-script/game-scheduler/*`）——**必須在 junction 建立之前就 commit**，避免規則只是工作樹未 commit 修改、被別的 session 的 stash／restore／reset／`commit -a` 沖掉或夾帶（QA 第 2 輪 N1）。
3a. **先對 5 個追蹤檔 `git update-index --skip-worktree`**（QA 第 3 輪建議，已於 scratch 實測 `evidence/skip-worktree-order-scratch-test.txt`：skip-worktree 檔被移除後 `git status` 為空、`git add -A`／`commit -a` 不記錄刪除；junction 建立後仍為 `S`）。這樣「5 檔已刪、junction 尚未建立」與「junction 已建、skip-worktree 未設」兩個窗口都被關上。
3b. 步驟 4 之前再做一次併行計畫檢查（`git log --oneline --grep=freeze-detection` 只有其 contract commit、部署端 game-scheduler.ps1 hash 仍為預期值），貼進 Evidence。
4. 移除 repo 側 5 個實體檔——每次 `Remove-Item` 前先斷言 `-not ((Get-Item <dir>).Attributes -band [IO.FileAttributes]::ReparsePoint)`（若已是 junction 則中止，避免重跑時穿透刪部署檔）；逐檔 `Remove-Item -LiteralPath`，最後對空目錄 `Remove-Item -LiteralPath`（非遞迴）。**禁止任何遞迴刪除（`-Recurse`、`rd /s`、`rm -rf`）；禁止對 junction 或部署目錄內任何路徑下刪除指令。**
5. `New-Item -ItemType Junction -Path <repo>\work-script\game-scheduler -Target <DROPBOX-ROOT>\Game\game-scheduler`。**步驟 4、5 寫成單一腳本連續執行（秒級）**，縮短「5 檔已刪、junction 尚未建立」的窗口，避免別的 session 此時 `git add -A`／`commit -a` 把「刪除 5 檔」記進 commit；動工前用 `git diff -- .gitignore` 確認規則仍在（已 commit，應無差異）。
6. （skip-worktree 已於步驟 3a 設定；此步驟確認 `git ls-files -v` 5 列皆為 `S`。）
7. 驗證 O2–O6（`fsutil file queryfileid` 輸出為中文字串，用 regex `0x[0-9a-fA-F]+` 取值比對）。另在 scratch 走一遍回滾流程並存 `evidence/rollback-scratch-test.txt`（O6 引用）。
8. ③ `docs: [B7b]`：只含 `RESUME.md`。④ `evidence: [B7b]`：只含 plan 檔與 evidence/。不 push。junction 本身不進 git。staging 只准明列路徑；每次 commit 前 `git diff --cached --name-only` 必須恰等於預期清單。RESUME.md 的 B7b 內容一律放在自己的 `### B7b` 子標題下，避免與併行 session 互蓋。
9. 日後 commit 這 5 檔的流程（記入 RESUME）：`git update-index --no-skip-worktree <檔>` → `git add <檔>` → `git commit` → `git update-index --skip-worktree <檔>`。查備份是否落後同理（skip-worktree 期間 `git status` 看不到差異）。
10. 回滾（記入 RESUME，含前置檢查）：先 `git update-index --no-skip-worktree` 5 檔；確認 `(Get-Item work-script\game-scheduler).LinkType` 為 Junction 才 `cmd /c rmdir work-script\game-scheduler`；確認該路徑已不存在才 `git checkout -- work-script/game-scheduler`（此時會依 autocrlf 寫成 CRLF，與部署端換行可能不同）；任何前置檢查失敗即停，不得繼續 checkout。
10a. per-clone 說明（記入 RESUME）：junction 與 skip-worktree 都只存在**本機**。他機（NAS／GitHub 的其他 clone）拿到的是一般實體目錄、5 個檔為一般檔、沒有護欄。他機改了這 5 檔並 push 後，本機 `git pull`／merge／rebase 會因 skip-worktree 而**報錯中止**（不會安靜覆寫）：處理 = `git update-index --no-skip-worktree` 5 檔 → pull → 確認部署檔內容（pull 會依 autocrlf 寫入部署目錄）→ 重設 skip-worktree。
10b. 殘餘風險（使用者選定「繼續追蹤＋護欄」方案下仍存在）：本 repo 現有 branch `tmp-split`、`backup-pre-split-54db8c5`，兩者的 CHANGELOG.md／README.md／game-scheduler.ps1 與 `main` 內容不同（QA 實測）。任何 `git checkout`／`git switch` 到這兩個 branch，或 `reset --hard` 到內容不同的 commit，skip-worktree 擋不住，**部署檔會被舊版覆寫**（tray app 下次重啟會用到舊版）。列為禁令並寫入 RESUME。
11a. 併行作業協調：另一 session 的計畫 `plans/game-scheduler-freeze-detection/`（Contract 已 commit ba89dd8、尚未執行）預定改 game-scheduler.ps1（repo 版＋部署版）並重新部署，會使本計畫 O3 的 hash／行程不變式失效，且其「兩份 diff」「git diff 只含 ps1」驗證在 junction＋skip-worktree 下語意改變。B7b 動工前確認該計畫尚未動工（`git log` 無其 sync/evidence commit、部署端 hash 仍為預期值）；B7b 完成後以 SendMessage 通知該 session（見 RESUME 的「日後 commit 流程」）；若動工期間部署端被改動，O3 走 contract-amend。
11. Dropbox 註記：部署目錄位於 Dropbox 資料夾內（本機無 Dropbox 客戶端）；若日後裝了客戶端，git 對它的寫入會觸發同步。

## Contract
objective: 讓 game-scheduler 只剩一份物理檔案（部署目錄），repo 的 work-script/game-scheduler/ 成為指向它的 junction；git 仍追蹤原有 5 個檔並有護欄；部署端與執行中行程不受影響；不會誤把部署目錄的未追蹤檔（含 2.3GB log）加入 git；殘餘風險與禁令被明確記錄。
inherits: project/repeatable/game-automation/game-scheduler/agent/PROJECT.md §1（真相優先序）；plans/game-scheduler-version-divergence-sync/（B7）
targets:
  - work-script/game-scheduler/**
  - .gitignore
  - plans/game-scheduler-junction-single-copy/**
  - project/repeatable/game-automation/game-scheduler/runtime/RESUME.md
non_targets: 部署目錄 <DROPBOX-ROOT>\Game\game-scheduler\ 及其內任何路徑——本次工作不得寫入（O3 驗證）
outcomes:
  - id: O1
    kind: audit
    statement: 移除 repo 側實體檔之前，work-script/game-scheduler/ 的每個實體項目都可安全移除——內容與部署端同名檔相同，且與 git HEAD 一致（可由 git 或部署端還原）
    scope: "`Get-ChildItem -Force work-script\\game-scheduler` 的項目數，預期 5（CHANGELOG.md、README.md、game-scheduler.ps1、gs-start.ps1、gs-stop.ps1），且 `git ls-files work-script/game-scheduler` 也是這 5 個；checked 必須等於該目錄實際項目數"
    verification: Evidence enumeration 附 5 列「檔名／repo sha256／部署 sha256／是否相同」，附 `git status --porcelain -- work-script/game-scheduler`（必須為空）與該目錄 `Get-ChildItem -Force` 原始輸出（證明無 5 個以外項目，含隱藏檔）；並附該目錄 `(Get-Item).Attributes` 不含 ReparsePoint 的輸出；任一檔 sha256 不同或多出項目 → 不得動手，先查明
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: work-script/game-scheduler 是 junction，Target 為部署目錄，且 repo 路徑與部署路徑下同名檔是同一個物理檔案（不是兩份副本）
    verification: "貼出 `(Get-Item work-script\\game-scheduler).LinkType`（=Junction）與 `.Target`（=部署目錄）；對 5 個檔，`fsutil file queryfileid` 於 repo 路徑與部署路徑輸出的 `0x…` File ID 逐一相同（checked=5）；貼出 junction 的 `Get-ChildItem -Force` 項目數等於部署目錄項目數（16）"
  - id: O3
    kind: audit
    statement: 部署端與執行中行程未被本次工作影響
    scope: "固定 8 項：部署目錄 6 檔（game-scheduler.ps1、SKILL.md、CHANGELOG.md、README.md、gs-start.ps1、gs-stop.ps1）sha256，加 2 個行程（powershell PID 9984 執行 game-scheduler.ps1、PID 6220 執行 gs-watcher.ps1）；checked 必須為 8；另有部署目錄整體快照（16 項的名稱＋大小，含子目錄名稱）前後比對"
    verification: "預期 sha256：game-scheduler.ps1=09a86b09c81d377a6f42696d0b248d73b4c7a9d164e3e695c44cb958a30728da、SKILL.md=0fba1c5748c70a2a35b5dc6125fe69ea5ce8da9242e3c9293726dbb0d78bca6c、CHANGELOG.md=8de7474ec2e5a56fde52c9a96fa01ec91fe887ace0cc9548a91999900629e296、README.md=5f4fe95fbd779a945282bdb311b7f7a2dabcb4cf062bc57ade13cf3714232b38、gs-start.ps1=4854307973fd7962a9893560f84601b4d860663acc2239bd001ea8c2f2a4504a、gs-stop.ps1=8bfd20e2d6036921fa3994fe86750637c72c64fd02293f9a3a74ccf0864855f5。Evidence enumeration 附 8 列「項目／預期或動工前實測／動工後實測／相同或不同」；兩行程動工後仍存在且 StartTime 與動工前相同；部署目錄 16 項名稱＋大小快照前後逐項相同（貼兩份快照與 diff 結果）。任何不符須查明是否為本次寫入所致（本次只對 repo 側路徑下刪除／建立／設定指令）；他人在期間改動記為 finding 說明，並在動工前走 contract-amend 更新預期值。動工前檢查（貼進 Evidence）：`git log --oneline --grep=freeze-detection` 只有其 contract commit（併行計畫 `plans/game-scheduler-freeze-detection/` 尚未動工），否則停止並詢問使用者協調順序"
  - id: O4
    kind: audit
    statement: 部署目錄內所有非追蹤項目都被 .gitignore 規則涵蓋，`git add` 目錄不會把它們加入
    scope: "部署目錄項目（16）扣除 git 追蹤的 5 個檔＝未追蹤項目，預期 11（archive、archive-log-now.bat、archive-onetime.ps1、deploy.ps1、enable-process-audit.ps1、game-sync.log、gs-watcher.ps1、KNOWLEDGE.md、PURPOSE.md、SKILL.md、USER-PROMPT.md）；checked 必須等於實際未追蹤項目數"
    verification: "Evidence enumeration 附 11 列「項目／`git check-ignore -v work-script/game-scheduler/<項目>` 命中的規則」，每列都命中 `work-script/game-scheduler/*`（`git check-ignore` 對 junction 內路徑成立需在 junction 建立後執行）；另貼出 `git add -n work-script/game-scheduler` 與 `git add -n work-script` 原始輸出，兩者都不含任何 `work-script/game-scheduler/` 路徑；任一項未被涵蓋 → RED"
  - id: O5
    kind: fix
    audit_ref: O4
    covers: all-fix-disposition
    statement: git 仍正常追蹤原有 5 個檔，且 junction 前後 git 看到的內容與換行狀態一致
    verification: "(a) `git ls-files work-script/game-scheduler` 仍為 5 個檔；(b) junction 建好、skip-worktree 設定之前，`git status --porcelain -- work-script/game-scheduler` 對 5 個追蹤檔沒有 ` D`／`D `／` M`／`T` 行（`.gitignore` 已生效所以應為空）；(c) `git ls-files --eol work-script/game-scheduler` 前（動工前）後（junction 建好後）逐檔一致；全部貼出原始輸出"
  - id: O6
    kind: fix
    audit_ref: O4
    covers: all-fix-disposition
    statement: 護欄成立——5 個追蹤檔設 skip-worktree，且護欄的能力與限制有實測證據
    verification: "`git ls-files -v -- work-script/game-scheduler` 輸出 5 列且每列以 `S` 開頭（checked=5）；`evidence/skip-worktree-scratch-test.txt` 存在，內含 scratch 實測輸出並明列：擋得住的操作（restore／checkout --／stash／同 commit reset --hard）與擋不住的操作（切 branch、reset --hard 到內容不同的 commit）與 `git clean -fdx` 風險；該檔內容可 grep 到字串 `擋不住`；另有 `evidence/rollback-scratch-test.txt`，內含在 scratch 走完回滾流程（前置檢查通過→`cmd /c rmdir`→路徑不存在→checkout）的原始輸出，並含一個「前置檢查失敗即中止、不執行 checkout」的負向案例輸出，該負向案例輸出可 grep 到字串 `ABORT`"
  - id: O7
    kind: fix
    audit_ref: O4
    covers: all-fix-disposition
    statement: RESUME.md 記下 junction 結果、回滾、日後 commit 流程、殘餘風險與禁令，並移除 B7 內已被取代的「複製回 repo」流程；O4 中無需處理者不新增 defer，但既有 defer 仍保留
    verification: "以 grep 判定，範圍 = RESUME.md 中自標題 `## 進行中：B7` 起至下一個 `## ` 為止。動工前基準（QA 已實測）：下列字串命中皆為 0，舊流程正規式 `Copy-Item.{1,6}回 repo` 命中 1。完成後必含（各自用 `grep -c -e` 獨立計數，`--no-skip-worktree` 與 `skip-worktree` 分開判定）：`### B7b`（子標題）、`junction`（不分大小寫）、`唯一實體`、`rmdir`、`skip-worktree`、`--no-skip-worktree`、`git clean -x`、`autocrlf`、`reset --hard`、`擋不住`（殘餘風險）、`tmp-split`、`backup-pre-split-54db8c5`（會覆寫部署檔的具體 branch）、`per-clone`、`他機`、`pull`（他機 push 後本機 pull 會被 skip-worktree 中止與處理步驟）、`agent/PROJECT.md §3`（備份列敘述 defer）、`skills/game-scheduler-index/SKILL.md`（第 58 行「備份目錄」defer）；必不含：正規式 `Copy-Item.{1,6}回 repo`（命中 0）"
  - id: O8
    kind: audit
    statement: 本次 contract、gitignore、docs 三個 commit 只觸及 targets 內的檔案，順序正確（gitignore 先於 junction 建立），不夾帶他人未完成內容，也沒有把「刪除 5 檔」記進任何 commit；evidence commit 只含 plan 檔與 evidence/
    scope: "主旨含 `[B7b]` 且前綴為 contract:／docs: 的 commit（含 gitignore 那一個），位於開工前 HEAD（ba89dd8）..HEAD，預期 3 個（contract、`docs: [B7b] gitignore`、`docs: [B7b]`）；checked 必須為 3。evidence commit 無法自我引用，由執行後審核以 `git show --stat` 核對其只含 plan 檔與 evidence/"
    verification: "Evidence enumeration 附三個 commit 的 `git show --stat --format='%h %s'`；檔案全在 targets；gitignore commit 只含 `.gitignore` 一個檔、docs commit 只含 RESUME.md 一個檔；`git log --reverse --format=%h ba89dd8..HEAD --grep='\\[B7b\\]'` 序列為 contract、gitignore、docs；`git merge-base --is-ancestor` 對 contract→gitignore、gitignore→docs 皆成功；gitignore commit 的 committer time 早於 junction 建立時間（Evidence 貼 `(Get-Item work-script\\game-scheduler).CreationTime.ToUniversalTime()` 與該 commit `git show -s --format=%cI` 轉成 UTC 後的值，兩者同時區比較）；每次 commit 前的 `git diff --cached --name-only` 貼進 Evidence 且等於預期清單；`git show <gitignore commit> -- .gitignore` 刪除行 0（只追加）；`git log --diff-filter=D --format=%h ba89dd8..HEAD -- work-script/game-scheduler` 輸出為空（沒有 commit 記錄刪除這 5 檔）；他人 WIP（`agent/PROJECT.md`、`runtime/PROCESS_LOG.md` 的 numstat 基準 14/0、10/0，輔助證據，他人自行 commit 導致變化不算本次錯誤）不在任何本次 commit 內"
completion: all outcomes GREEN

## 修訂記錄
- 第 3 輪送審前（Contract 仍未 commit）依 QA 第 2 輪意見：`.gitignore` 改為 junction 之前獨立 commit（O8 改 3 個 commit、加 `--diff-filter=D` 為空與時間先後判定）；步驟 4/5 連續執行；O7 移除無辨識力的日期字串並新增 per-clone／他機／pull／tmp-split／backup-pre-split-54db8c5／### B7b；O6 audit_ref 改 O4 並加回滾 scratch 證據；O3 加併行計畫動工前檢查。
- 第 2 輪送審前（Contract 尚未 commit）依 QA 第 1 輪意見與使用者裁示整份重寫：新增 O4（未追蹤項目枚舉）、O6（護欄）；O3 加目錄快照；`.gitignore` 先於 junction；Remove-Item 加 ReparsePoint 斷言與禁遞迴；回滾加前置檢查；targets 改 `/**`；O7 改獨立字串判定並實測基準；換行與 checkout 覆寫殘餘風險入文。

## Evidence
> 執行時點：contract 14:48 → pre-flight 14:49 → gitignore commit 14:50:00 → 動工腳本 14:50:30（skip-worktree→併行檢查→斷言→移除→junction，junction CreationTime 14:50:35，晚於 gitignore commit）→ 驗證 14:51 → docs 14:55。
> 與「怎麼做」的差異（皆屬做法，非 Contract）：依 QA 第 3 輪建議，skip-worktree 先於移除設定（3a，已實測 evidence/skip-worktree-order-scratch-test.txt），因此 O5(b)「skip-worktree 未設時 git 也看得到相同內容」改以「junction 建好後暫時解除 skip-worktree 數秒、檢查、立即重設」取得（evidence/verify-1.txt 末段）。Contract commit 之後 O6/O8 verification 各補一句更嚴格的判定文字（`ABORT` 可 grep、committer time 轉 UTC 比較），皆為已核准內容的強化，Contract commit 前完成。
> 前置實測（先於執行寫成，evidence commit 才 add）：skip-worktree-scratch-test.txt、skip-worktree-order-scratch-test.txt。

- outcome: O1
  checked: 5
  enumeration: evidence/pre-flight.txt「== O1 repo dir」——`Get-ChildItem -Force` 5 項、目錄屬性無 ReparsePoint、5 檔 sha256 與部署端逐一 SAME、`git status --porcelain -- work-script/game-scheduler` 為空
  findings: []

- outcome: O2
  evidence: evidence/verify-1.txt——LinkType=Junction、Target=<DROPBOX-ROOT>\Game\game-scheduler；5 檔 `fsutil file queryfileid` 的 0x File ID repo 路徑與部署路徑逐一 SAME（checked=5、same=5）；junction 項目數 16 = 部署目錄項目數 16

- outcome: O3
  checked: 8
  enumeration: evidence/verify-1.txt「== O3 post」（6 檔 hash 皆 UNCHANGED、PID 9984／6220 皆存活且 StartTime 仍為 2026-09-21T08:40:39）＋ evidence/pre-flight.txt（前）；部署目錄 16 項名稱＋大小快照前後 identical=True；動工前與動工中兩次併行計畫檢查（execute-log.txt：freeze-detection 只有其 contract commit ba89dd8）；最終複驗見 evidence/O8-commits.txt 末段（ps1 hash 前綴 09a86b09c81d377a、兩行程存活）
  findings: []

- outcome: O4
  checked: 11
  enumeration: evidence/verify-1.txt「== O4 check-ignore」——11 個未追蹤項目（archive、archive-log-now.bat、archive-onetime.ps1、deploy.ps1、enable-process-audit.ps1、game-sync.log、gs-watcher.ps1、KNOWLEDGE.md、PURPOSE.md、SKILL.md、USER-PROMPT.md）`git check-ignore -v` 全部命中 `.gitignore:53:work-script/game-scheduler/*`（ignored=11）。`git add -n work-script/game-scheduler` 輸出只有 sparse-checkout 提示（skip-worktree 造成），無任何 `add '...'` 行；`git add -n work-script` 的 add 行不含 `work-script/game-scheduler/` 路徑（其中列出的 game-log-query、creditcard-statement-sync 是他人未追蹤檔，本次未動）
  findings:
    - id: F1
      location: git add -n work-script/game-scheduler 的輸出
      issue: 因 skip-worktree 而印出「matched paths outside sparse-checkout」提示文字，其中含路徑字串 `work-script/game-scheduler`（無 add 行、無子路徑）
      disposition: accept

- outcome: O5
  evidence: evidence/verify-1.txt——(a) `git ls-files work-script/game-scheduler` 仍為 5 檔；(b) 暫時解除 skip-worktree 後 `git status --porcelain -- work-script/game-scheduler` 為空，D／M／T 行數 0，隨即重設；(c) `git ls-files --eol` 動工前（evidence/pre-flight.txt）與 junction 後逐檔一致（CHANGELOG／README／ps1 為 i/lf w/crlf，gs-start／gs-stop 為 i/lf w/lf）

- outcome: O6
  evidence: evidence/verify-1.txt 與 O8-commits.txt——`git ls-files -v -- work-script/game-scheduler` 5 列皆 `S`（checked=5）；evidence/skip-worktree-scratch-test.txt 含字串「擋不住」（切 branch、reset --hard 到內容不同的 commit）；evidence/rollback-scratch-test.txt 含成功案例（precheck ok→cmd /c rmdir→路徑消失→checkout，部署端目標檔內容未受影響）與負向案例（輸出含 `ABORT: precheck failed`，checkout 未執行）

- outcome: O7
  evidence: evidence/O7-keyword-check.txt——B7 範圍內 17 個必含字串命中皆 ≥1（`### B7b` 2、junction 10、唯一實體 2、rmdir 2、skip-worktree 9、--no-skip-worktree 5、git clean -x 1、autocrlf 3、reset --hard 2、擋不住 1、tmp-split 1、backup-pre-split-54db8c5 1、per-clone 1、他機 2、pull 2、agent/PROJECT.md §3 1、skills/game-scheduler-index/SKILL.md 1）；舊流程正規式命中 1→0；docs commit 前（HEAD 版）B7 範圍 `### B7b` 命中 0（證明為本次新增）

- outcome: O8
  checked: 3
  enumeration: evidence/O8-commits.txt——順序 0eb7251(contract) → 37bfb3a(docs: gitignore) → cd7d189(docs: RESUME)，兩個 ancestor 判定皆 yes；各 commit 只含預期檔案（plan 檔／.gitignore／RESUME.md）；.gitignore commit 刪除行 0；`git log --diff-filter=D ba89dd8..HEAD -- work-script/game-scheduler` 為空；gitignore commit committer time 06:50:00Z 早於 junction CreationTime 06:50:35Z；他人 WIP numstat 仍為 14/0、10/0，且無任何本次 commit 觸及 PROCESS_LOG／agent/PROJECT.md（計數 0）。commit 前 `git diff --cached --name-only` 的輸出已在各次 commit 的工具輸出中列出（cached: 僅預期檔案），docs 的記錄存 evidence/docs-precommit.txt。evidence commit 自身範圍由執行後審核以 `git show --stat` 核對。
