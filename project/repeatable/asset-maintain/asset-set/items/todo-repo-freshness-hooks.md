# repo-freshness-hooks（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/repo-freshness-hooks`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/repo-freshness-hooks/`（3 個文字檔）。
- 個資已換成佔位符。

---

# repo-freshness-hooks

> 起因：2026-08-30 使用者指出「你一直拿舊資料在討論，別的 session 上傳的東西你都沒在管」。
> 查證後屬實——本 session 從 00:25 跑到 11:38（11 小時），期間其他 session 於 01:47 / 04:22 / 04:24 推送，
> 本 session 未曾主動 pull，只在每次 commit 前由 `workflow-backup-git.ps1` 被動觸發 `pull --rebase`。

## Contract

objective: 讓「其他 session 已推進的變更」在本機 session 中可被察覺，消除靜默過期；session 開頭與中途皆有覆蓋。

targets:
  - plans/repo-freshness-hooks/**
  - work-script/hooks/**

outcomes:
  - id: O1
    kind: audit
    statement: 窮盡檢查本機所有 live hook 的「新鮮度保障能力」與「repo 備份狀態」，列出每一支的觸發時機、失敗模式、是否靜默、是否有備份。
    scope: `<USER-HOME>\.claude\hooks\` 下所有 hook 目錄（枚舉時實測為 3 個：auto-load-qa-mode、llm-wiki-pull、permission-lifecycle），加上 settings.json 內註冊的 SessionStart / UserPromptSubmit hook 條目。
    verification: evidence 的 `checked` 數等於枚舉出的 hook 目錄總數；每一支都列出「觸發時機 / 失敗時的可觀測性 / repo 備份路徑或無」三欄；缺任一欄即 RED。

  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: SessionStart 的 workflow-backup pull 由背景靜默改為同步且可觀測；三種情境（已同步 / 落後 / 分岔）都必須產生可判定輸出，且分岔時明確警告「可能正在讀過期檔案」。
    verification: 依序製造三種情境各跑一次 hook，逐一記錄 stdout 與 exit code；三種情境的輸出必須互相可區分，且 exit code 皆為 0（hook 不得阻斷 session）。任一情境無輸出或無法區分即 RED。

  - id: O3
    kind: fix
    audit_ref: O1
    statement: 新增 UserPromptSubmit 層的工作樹漂移偵測——同機其他 session 推進 HEAD 時，於下一次使用者發話時提示，且不產生網路請求。
    verification: (a) 人為改寫 state file 模擬 HEAD 已變動，跑 hook 須輸出變動 commit 數與變動檔案清單；(b) 未變動時跑 hook 須無輸出；(c) 以 `git log` 確認 hook 實作中不含 fetch/pull 等網路指令。三項全過才 GREEN。

  - id: O4
    kind: fix
    audit_ref: O1
    statement: O1 findings 中「hook 無 repo 備份」者，全數在 repo 內取得備份。
    verification: 對 O1 列出的每一支無備份 hook，比對 `~/.claude/hooks/<name>/` 與 repo 備份路徑的檔案 md5；全部一致才 GREEN。逐支列出 md5 對照。

completion: all outcomes GREEN

## Evidence

- outcome: O1
  checked: 3
  enumeration: `evidence/hook-enumeration.md`（`ls -1 ~/.claude/hooks` 得 3 個目錄，全數列出；settings.json 解析得 6 筆註冊，全數列出。每支皆填「觸發時機 / 失敗時可觀測性 / repo 備份」三欄）
  findings:
    - id: F1
      location: hooks/llm-wiki-pull/hook-session-start.ps1
      issue: "`2>&1 | Out-Null` ＋ `exit 0`：完全靜默，成功與失敗無法區分"
      disposition: fix
    - id: F2
      location: hooks/llm-wiki-pull/hook-session-start.ps1
      issue: "用 `--ff-only`，本地與遠端分岔時直接失敗——分岔正是最需要拉取的情境"
      disposition: fix
    - id: F3
      location: hooks/llm-wiki-pull/hook-session-start.ps1
      issue: "`Start-Job` 背景執行、script 立即 exit，不保證在讀檔前完成"
      disposition: fix
    - id: F4
      location: settings.json（6 筆註冊全體）
      issue: "無任何一筆覆蓋 session 中途的工作樹漂移；長 session 僅第 0 小時受保護"
      disposition: fix
    - id: F5
      location: hooks/llm-wiki-pull/
      issue: "無 repo 備份，從未進過 repo，刪除即永久消失"
      disposition: fix
    - id: F6
      location: hooks/auto-load-qa-mode/
      issue: "無 repo 備份"
      disposition: fix
    - id: F7
      location: hooks/permission-lifecycle/
      issue: "累積 38 個 analysis-reminded-*.flag（2026-07-24 起每日一個），無清理機制"
      disposition: defer
      note: "不屬於本 Contract 的「新鮮度保障」或「備份狀態」兩個檢查面向。依 doctrine 8 不新增 outcome，改記入 TODO.md。"

- outcome: O2
  evidence: |
    `evidence/hook-test-run.md` §O2。以 `evidence/test-repo-freshness.ps1` 建拋棄式 repo，跑實際 hook script：
    A 已同步 → exit 0、stdout 空；B 落後 1 筆 → exit 0、回報「已拉入 1 筆…變動檔案 1 個：b.txt」；
    C 分岔 → exit 0、回報「WARNING…你手上的檔案可能是過期的」並指向 `-Action pull`。
    三者互相可區分、exit code 全 0。實作於 `hooks/repo-freshness/hook-session-start.ps1`（settings.json SessionStart，timeout 20）。
    設計取捨：刻意保留 `--ff-only` 而非改用 `--rebase --autostash`——本工作樹由多個並行 session 共用，
    session 開場自動 rebase 可能在其他 session 執行中留下衝突狀態。hook 只做偵測與回報，修分岔交給 workflow-backup-git.ps1。

- outcome: O3
  evidence: |
    `evidence/hook-test-run.md` §O3。(a) HEAD 前進 1 筆 → 回報 commit 數與檔案清單 e.txt；
    (b) 首次執行與未變動兩情境皆無輸出；(c) 靜態掃描可執行行，`git fetch/pull/push/ls-remote/clone` 命中 0 個。
    三項全過。實作於 `hooks/repo-freshness/hook-userpromptsubmit-drift.ps1`（settings.json UserPromptSubmit，timeout 5）。
    state 以 `$env:CLAUDE_CODE_SESSION_ID` 分檔存於 `hooks/repo-freshness/state/`，故各 session 互不干擾。
    另處理 rebase 改寫歷史的情況：舊 commit 不存在時改報「歷史可能被 rebase 改寫」而非輸出錯誤的 diff。

- outcome: O4
  evidence: |
    O1 findings 中無備份者為 F5（llm-wiki-pull）與 F6（auto-load-qa-mode），兩者皆已備份，md5 逐檔比對全數一致：
    - `work-script/hooks/repo-freshness/hook-session-start.ps1` afc688998167e101ee1d581d4ceaf726
    - `work-script/hooks/repo-freshness/hook-userpromptsubmit-drift.ps1` 41de0b5e636e7a274cfea7fdec044466
    - `work-script/hooks/auto-load-qa-mode/check-qa-mode-hook.ps1` 8751c6bf53ed077f8e7581f7119847f1
    - `work-script/hooks/auto-load-qa-mode/hook-session-start.ps1` 40c90b123a1531b5ae5eac7c009d5d4e
    - `work-script/hooks/auto-load-qa-mode/hook-userpromptsubmit-qa-mode.ps1` 7a51f4bd39c33022af22a291f428a25d
    - `work-script/hooks/_retired/llm-wiki-pull-2026-08-30/hook-session-start.ps1` f9facde03c606d46032d66267e074b93
    F5 的處置說明：llm-wiki-pull 已由 repo-freshness 取代，但因其從未進過 repo，先依既有
    `work-script/_retired/permission-lifecycle-hook-2026-08-02/` 慣例存入 `_retired/` 再退役，避免內容永久消失。
    `~/.claude/hooks/llm-wiki-pull/` 實體目錄**未刪除**（已無 settings.json 引用，無作用），留待使用者決定。

completion: O1 / O2 / O3 / O4 全部 GREEN
