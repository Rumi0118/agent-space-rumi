# game-scheduler-version-divergence-sync（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/game-scheduler-version-divergence-sync`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/game-scheduler-version-divergence-sync/`（8 個文字檔）。
- 個資已換成佔位符。

---

# game-scheduler 版本分岔同步（B7）

背景：見 `project/repeatable/game-automation/game-scheduler/runtime/RESUME.md`「B7」。
project/ 歸屬判定（project-run §0.5）：repeatable／game-automation／game-scheduler，沿用既有目錄，不新建。

## 怎麼做（不是義務，Contract 區塊以外皆屬做法）

- 方向單向：**部署端 → repo**。複製指令的目的地只能在 `work-script/game-scheduler/`，來源為部署目錄；一律 `Copy-Item -Force`（位元組複製，保留 BOM／CRLF）。禁用 `Get-Content`／`Set-Content`／`Out-File` 重寫。
- 開工前先重算部署端 6 檔 sha256，與 O3 記載的預期值比對，通過才動手；並記錄開工前 `git rev-parse --short HEAD`（實測 9561891）與 `git diff --numstat` 對 `PROCESS_LOG.md`、`agent/PROJECT.md` 的基準（他人未 commit 內容，本次不得動）。
- hash 比對對象一律是**檔案系統上的工作樹檔案**。`core.autocrlf=true` 使 git blob 為 LF、工作樹保留原樣，所以 `git show HEAD:<path>` 的 hash 不等於部署端——已知並接受，用 `git ls-files --eol` 記錄。已用 scratch repo 實測：BOM＋CRLF 檔 commit 後 `git status --porcelain` 為空。
- staging 只准 `git add <明列路徑>`，不用 `-A`／`.`／目錄。共用 index 有並發風險：每次 commit 前 `git diff --cached --name-only` 必須恰等於預期檔案清單。
- **本次不動 `PROCESS_LOG.md`**（工作樹有他人未 commit 的 Nikke 段落，寫入 index 有夾帶／並發風險）。本次紀錄寫在 `RESUME.md` B7 段與本 plan 的 Evidence；PROCESS_LOG 補記列為 defer。
- 執行時點（QA 第 3 輪 M1–M5 建議，非 Contract 條款）：O1／O3 同步前基準／O4 的枚舉一律在 sync **之前**執行並在 Evidence 註明時點；O4 若有 disposition=fix 的檔案，Evidence 貼修正後證據（預期為零）；O6 的 numstat 基準僅為輔助證據，對方 session 自行 commit 導致變化不算本次錯誤，主判定是三個 commit 的 stat 不含 PROCESS_LOG／PROJECT.md；docs commit 前加跑 `git diff --cached -- RESUME.md` 確認只含 B7 段落；autocrlf scratch 實驗指令與輸出存 `evidence/autocrlf-scratch-test.txt` 供 O2 引用。
- commit 主旨一律帶 `[B7]` 標記。順序（Contract 與 Evidence 不可同一 commit，NAS hook I-1）：① `contract: [B7]` 只含本 plan 檔 → ② `sync: [B7]` 只含 work-script/game-scheduler/ 鏡像檔 → ③ `docs: [B7]` 只含 RESUME.md → ④ `evidence: [B7]` 只含 plan 檔與 evidence/。不 push。

## Contract
objective: 讓 game-scheduler 只剩一個版本的真相——部署版（Dropbox 目錄）；repo 內 work-script/game-scheduler/ 的追蹤檔與部署版一致，部署側不被改動，且 commit 不夾帶他人未完成內容。
inherits: project/repeatable/game-automation/game-scheduler/agent/PROJECT.md §1（真相優先序）、§4（改版流程）
targets:
  - work-script/game-scheduler/**
  - plans/game-scheduler-version-divergence-sync/**
  - project/repeatable/game-automation/game-scheduler/runtime/RESUME.md
outcomes:
  - id: O1
    kind: audit
    statement: repo 內 git 追蹤的 work-script/game-scheduler/ 每個檔案，與部署目錄 <DROPBOX-ROOT>\Game\game-scheduler\ 同名檔的工作樹版本逐一比對 sha256、BOM 有無、換行（CRLF/LF），列出每個差異
    scope: "`git ls-files work-script/game-scheduler` 的輸出列數，執行前實測為 5（CHANGELOG.md、README.md、game-scheduler.ps1、gs-start.ps1、gs-stop.ps1）；checked 必須等於該指令當下輸出列數"
    verification: Evidence 的 checked = 5，enumeration 附 5 列「檔名／repo sha256／部署 sha256／BOM／換行／相同或不同」，並附 `git ls-files --eol work-script/game-scheduler` 原始輸出；每個「不同」都有 finding 與 disposition；「不同」的檔案 disposition 必須全為 fix（不得 accept／defer，否則與 O2 矛盾）
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 同步後，`git ls-files work-script/game-scheduler` 的 5 個檔案，工作樹 sha256 全部與部署端同名檔相同；且 sync commit 之後 `git status --porcelain -- work-script/game-scheduler` 輸出為空
    verification: 同步後重算 5 檔 sha256 逐一等於部署端；貼出重算輸出與 `git status --porcelain -- work-script/game-scheduler` 輸出（空）；貼出 `tail -c +4 work-script/game-scheduler/game-scheduler.ps1 | cmp - <部署端>/SKILL.md` 結果（無差異）
  - id: O3
    kind: audit
    statement: 部署端未被本次工作改動——部署目錄 game-scheduler.ps1、SKILL.md、CHANGELOG.md、README.md、gs-start.ps1、gs-stop.ps1 六檔，開工前 sha256 等於下列預期值（2026-09-30 已核對），且同步後仍相同，game-scheduler.ps1 仍等於 SKILL.md 加 3 byte UTF-8 BOM
    scope: 部署目錄上述固定 6 檔；checked 必須為 6
    verification: "預期值：game-scheduler.ps1=09a86b09c81d377a6f42696d0b248d73b4c7a9d164e3e695c44cb958a30728da、SKILL.md=0fba1c5748c70a2a35b5dc6125fe69ea5ce8da9242e3c9293726dbb0d78bca6c、CHANGELOG.md=8de7474ec2e5a56fde52c9a96fa01ec91fe887ace0cc9548a91999900629e296、README.md=5f4fe95fbd779a945282bdb311b7f7a2dabcb4cf062bc57ade13cf3714232b38、gs-start.ps1=4854307973fd7962a9893560f84601b4d860663acc2239bd001ea8c2f2a4504a、gs-stop.ps1=8bfd20e2d6036921fa3994fe86750637c72c64fd02293f9a3a74ccf0864855f5。Evidence enumeration 附 6 列「檔名／預期／同步前實測／同步後實測／是否相同」；任何不符必須先查明原因（本次工作不寫部署端；若為他人／tray／deploy.ps1 在期間改動，記為 finding 說明，並在動工前走 contract-amend 更新預期值）；附 `tail -c +4 game-scheduler.ps1 | cmp - SKILL.md` 輸出"
  - id: O4
    kind: audit
    statement: repo 內所有引用 work-script/game-scheduler（斜線、單反斜線、雙反斜線皆算）路徑字串的檔案都被枚舉，逐一判定該路徑在該處是否被當作「編輯位置／真相位置」（變鏡像後會誤導）還是純備份／歷史紀錄
    scope: "指令 `grep -rIlE --exclude-dir=.git --exclude-dir=game-scheduler-version-divergence-sync 'work-script[/\\\\]+game-scheduler' .`（於 repo 根；排除本 plan 目錄；執行前實測 10 個檔：llm-wiki 4、project/…/agent/PROJECT.md、project/…/runtime/RESUME.md、skills/game-scheduler-index/SKILL.md、work-script/_retired 2、work-script/game-scheduler/README.md）；checked 必須等於該指令當下輸出列數"
    verification: Evidence enumeration 附該指令原始輸出與每個檔案的判定（誤導／不誤導）；每個「誤導」都有 finding；finding 的 disposition：檔案在 targets 內者可 fix，targets 外者一律 defer（不改 targets 外檔案）
  - id: O5
    kind: fix
    audit_ref: O4
    covers: all-fix-disposition
    statement: RESUME.md 的 B7 段落記下「只保留一份」的結果與所有遺留風險（含 O4 中 disposition=defer 的每個檔案），使下一位接手者不必重查
    verification: "以 grep 判定，範圍 = RESUME.md 中自標題 `## 進行中：B7` 起至下一個 `## ` 為止。該範圍內必含字串：`真相`、`鏡像`、`deploy.ps1`、`gs-watcher.ps1`、`PROJECT.md §2`、`PROCESS_LOG`（補記 defer）、日期 `2026-09-30`、sync commit 的 hash（`git log -1 --format=%h -- work-script/game-scheduler` 的輸出）、O4 每個 defer 檔案的路徑。另：docs commit 之前 B7 範圍不含 sync commit hash（證明是本次新增的部分）"
  - id: O6
    kind: audit
    statement: 本次 contract、sync、docs 三個 commit 只觸及 targets 內的檔案，順序正確，且不夾帶他人未完成內容；evidence commit 只含 plan 檔與 evidence/
    scope: "主旨含 `[B7]` 且前綴為 contract:／sync:／docs: 的 commit，位於開工前 HEAD（9561891）..HEAD 範圍，預期 3 個；checked 必須為 3。evidence commit 自身無法自我引用，由步驟 4 執行後審核以 `git show --stat` 核對其只含 plan 檔與 evidence/"
    verification: "Evidence enumeration 附三個 commit 的 `git show --stat --format='%h %s'`，檔案路徑全部落在 targets；`git log --reverse --format=%h 9561891..HEAD --grep='\\[B7\\]'` 序列順序為 contract、sync、docs；`git merge-base --is-ancestor <contract> <sync>` 與 `<sync> <docs>` 皆成功；docs commit 只含 RESUME.md 一個檔；三次 commit 前的 `git diff --cached --name-only` 輸出貼進 Evidence 且等於預期清單；他人 WIP 未被動到：docs commit 之後 `git diff --numstat -- project/repeatable/game-automation/game-scheduler/runtime/PROCESS_LOG.md project/repeatable/game-automation/game-scheduler/agent/PROJECT.md` 等於開工前基準"
completion: all outcomes GREEN

## 修訂記錄
- 第 2 輪送審前（Contract 尚未 commit、Evidence 尚不存在）依 QA 第 1 輪意見整份重寫：新增 O3、O4、O6；O1 加 BOM／換行／`--eol`；O2 明定工作樹比對；O5 改關鍵字 grep 並移除 commit 自我引用。
- 第 3 輪送審前（同樣尚未 commit）依 QA 第 2 輪意見：O4 改 `-E 'work-script[/\\]+game-scheduler'` 並排除 plan 目錄、寫死預期 10；O6 scope 改 3 個 commit、加 `[B7]` 標記與 ancestor 判定、用 numstat 基準證明未動他人 WIP；O3 寫回 6 個預期 hash；PROCESS_LOG 移出 targets（改 defer）；O5 audit_ref 改 O4，B7 範圍以標題界定並改用較強關鍵字；autocrlf 下 status 為空已用 scratch repo 實測。

## Evidence
> 執行時點：O1／O4 枚舉與 O3 同步前基準均在 sync 之前（10:58）；同步 10:59；commit 見 evidence/O6-commits.txt。
> O3 的「同步前實測」是動工前一步（10:5x）對六檔重算並與預期值逐一比對的結果，全部相符；O2-O3-post-sync.txt 的 pre 欄即該值。

- outcome: O1
  checked: 5
  enumeration: evidence/O1-pre-sync.txt（5 列，含 sha256／BOM／CRLF-LF 計數與 `git ls-files --eol` 原始輸出）
  findings:
    - id: F1
      location: work-script/game-scheduler/game-scheduler.ps1
      issue: repo=09b897a39834（2026-08-23 舊版，scheduler 獨佔鎖）≠ 部署 09a86b09c81d（v1.4.0，與 SKILL.md+BOM 相同）；兩者皆 BOM＋CRLF 505 行
      disposition: fix
    - id: F2
      location: work-script/game-scheduler/CHANGELOG.md
      issue: repo=8356513618fb（無 BOM，v1.3.6 為最新）≠ 部署 8de7474ec2e5（BOM，最新 v1.4.0）
      disposition: fix
    - id: F3
      location: work-script/game-scheduler/README.md
      issue: repo=c21f81d0f78b（BOM、LF、46 行）≠ 部署 5f4fe95fbd77（無 BOM、CRLF、160 行）
      disposition: fix
    - note: gs-start.ps1、gs-stop.ps1 sha256 相同（無 finding）

- outcome: O2
  evidence: evidence/O2-O3-post-sync.txt——checked=5，5 檔工作樹 sha256 逐一 SAME；`tail -c +4 repo ps1 | cmp - 部署 SKILL.md` 無差異；sync commit b23ea54 之後 `git status --porcelain -- work-script/game-scheduler` 輸出為空（見 commit 步驟輸出「status after: []」）。autocrlf 假性 modified 疑慮以 scratch repo 實測排除：evidence/autocrlf-scratch-test.txt

- outcome: O3
  checked: 6
  enumeration: evidence/O2-O3-post-sync.txt（6 列：預期／同步前／同步後皆相同，全 UNCHANGED）；部署端 `tail -c +4 game-scheduler.ps1 | cmp - SKILL.md` 無差異
  findings: []

- outcome: O4
  checked: 10
  enumeration: evidence/O4-grep-output.txt（指令原文見 Contract O4；同步前輸出 10 列。同步後重跑為 9 列，差的一個正是 F4 已修的 README.md，屬預期變化）
  findings:
    - id: F4
      location: work-script/game-scheduler/README.md:36
      issue: 舊 README 把 `<WORK-SCRIPT>\game-scheduler\game-scheduler.ps1` 當啟動位置（把 repo 路徑當執行位置，變鏡像後會誤導）
      disposition: fix
      fixed_by: sync commit b23ea54 換成部署版 README；同步後 `grep -nE 'work-script[/\]+game-scheduler' work-script/game-scheduler/README.md` 無命中（evidence/O2-O3-post-sync.txt 末段）
    - id: F5
      location: llm-wiki/inbox/session-20260827-2058-memory-full-archive.md:1441；llm-wiki/sources/2026-08-20-001-memory-import/feedback_game_scheduler_deploy_missing.md:20；llm-wiki/sources/2026-08-26-082-memory-home-feedback-game-scheduler-deploy-missing/memory-home-feedback_game_scheduler_deploy_missing.md:20
      issue: 歷史快照稱「deploy.ps1 本機備份在 repo work-script\game-scheduler\deploy.ps1」，實際 repo 沒有該檔（與「部署檔未納入 repo」同源）
      disposition: defer
    - id: F6
      location: work-script/_retired/memory-manager-2026-08-13/_staging/body_game_scheduler_deploy_v2.md:13；…/body_game_scheduler_reference_v2.md:28-29
      issue: 已退役檔案內同樣的 repo 備份敘述
      disposition: defer
      note: 原標 accept，違反 O4「targets 外者一律 defer」，經執行後審核（QA）指出後更正為 defer，並補入 RESUME.md B7 defer 清單（docs commit 見 evidence/O4-O5-postreview-fix.txt）
    - note: 其餘 4 檔判定為不誤導——llm-wiki session-20260823…pause-window（稱 repo 是「備份同步副本」，與鏡像一致）、agent/PROJECT.md:155 與 skills/game-scheduler-index/SKILL.md:58（標為「備份」目錄）、runtime/RESUME.md（本次自己寫的 B7）

- outcome: O5
  evidence: evidence/O5-keyword-check.txt——B7 範圍（`## 進行中：B7` 至下一個 `## `）內 11 個必含字串全部 ≥1（真相 2、鏡像 4、deploy.ps1 5、gs-watcher.ps1 1、PROJECT.md §2 1、PROCESS_LOG 1、2026-09-30 4、b23ea54 1、3 個 F5 defer 路徑各 1）；docs commit 前（HEAD 版）B7 範圍 b23ea54 命中 0，證明為本次新增；docs commit 73cfadd 為 +32/-0 單一 hunk（evidence/docs-precommit.txt）

- outcome: O6
  checked: 3
  enumeration: evidence/O6-commits.txt——順序 8d52bac(contract) → b23ea54(sync) → 73cfadd(docs)，兩個 `merge-base --is-ancestor` 皆成立；三個 commit 的檔案全落在 targets；docs commit 只含 RESUME.md，未觸及 PROCESS_LOG／agent/PROJECT.md（計數 0）；他人 WIP numstat 與基準相同（14/0、10/0）。evidence commit 自身的檔案範圍由步驟 4 執行後審核核對。
  findings: []
