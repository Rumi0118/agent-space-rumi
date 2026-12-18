# repo-freshness-attribution（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/repo-freshness-attribution`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/repo-freshness-attribution/`（2 個文字檔）。
- 個資已換成佔位符。

---

# repo-freshness-attribution

> 起因：`repo-freshness` drift hook 上線當日 3 次真實觸發**全部誤報**——把本 session 自己
> 透過 `workflow-backup-git.ps1` 做的 commit 報成「其他 session 推進」。偵測正確，歸屬錯誤。
>
> 修法經 subagent 審核 2 回合，共識達成後執行。前一份 plan `plans/repo-freshness-hooks/`
> 已結案（O1–O4 全 GREEN），依 CONTRACT.md 規則 7 不得回頭修改，故另開本 plan。

## Contract

objective: 讓 drift hook 能正確分辨「本 session 自己的 commit」與「peer commit」，且不因此喪失「hook 本身停止運作可被發現」的觀測性。

targets:
  - plans/repo-freshness-attribution/**
  - work-script/hooks/**
  - work-script/scripts/workflow-backup-git/**
  - llm-wiki/inbox/session-20260830-1228-repo-freshness-hooks.md

outcomes:
  - id: O1
    kind: audit
    statement: 窮盡列出「原修法構想（外部 state 檔記 SHA）」與「現有 drift hook 實作」的失效模式，且每一個載重論斷都經過獨立實測複驗，不採信未驗證的斷言。
    scope: subagent 審核 2 回合產出的全部 finding（回合一 8 條、回合二 5 條，合計 13 條），加上本方自行提出的 1 條（空 session id 導致漏報）。總量 14 條。
    verification: evidence 的 `checked` 等於 14；每條列出「嚴重度 / 失效情境 / disposition」；其中被列為「載重」（決定程式碼長相）的論斷必須各有一筆獨立實測記錄，指令與輸出可覆核。任一條缺 disposition，或任一載重論斷無實測，即 RED。

  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 歸屬資訊寫入 commit message trailer（`X-Claude-Session:`），而非任何外部 state 檔；`workflow-backup-git.ps1` 不得因此取得任何 hook 路徑知識。
    verification: (a) 對 `workflow-backup-git.ps1` 的**可執行行**（排除 `#` 註解行）grep `repo-freshness|hooks\\state|\.claude\\hooks|head-\$`，命中數須為 0——script 不得在程式邏輯中取得任何 hook 路徑或 state 格式知識；(b) 冪等 guard 使用逐行錨定，以「訊息內文含 `X-Claude-Session:` 字面但非獨立行」的字串實測，須判定為「仍需加 trailer」，且以「已有獨立行 trailer」實測須判定為「不重複加」。兩項皆過才 GREEN。

    <!-- contract-amend 2026-08-30：原 verification (a) 未排除註解行。outcome statement 要求的是
    「不得取得 hook 路徑知識」，但原檢查 grep 的是「名稱」，會被一行說明 trailer 用途的註解命中。
    statement 未變、涵蓋範圍未縮小——真正的路徑依賴仍會被抓到；僅把 mis-specified 的 proxy 修正為
    對應 statement 的檢查，並補上 (b) 的反向案例。 -->


  - id: O3
    kind: fix
    audit_ref: O1
    statement: drift hook 依 trailer 扣除本 session 自己的 commit，且在無法歸屬時 fail-open（全部回報）而非 fail-closed。
    verification: 以 `$env:REPO_FRESHNESS_REPO` ＋ 可控 `CLAUDE_CODE_SESSION_ID` 跑 6 情境驗收矩陣，逐項記錄 stdout 與 exit code：
      1. 只有 peer commit → 回報
      2. **只有自己的 commit → 靜默**（本次改動的唯一目的；缺此項等於未驗收）
      3. 混合 → 只報 peer，且檔案清單不含自己 commit 動到的檔案
      4. `CLAUDE_CODE_SESSION_ID` 為空 → **全部回報**（不得靜默吞掉帶 trailer 的 peer commit）
      5. `$prev` 已被 rebase 改寫 → 走「歷史已改寫」分支
      6. CJK 檔名 ＋ CJK commit subject → 輸出可讀，非八進位跳脫
      6 項全過才 GREEN；情境 2 與 4 缺任一即 RED。

  - id: O4
    kind: fix
    audit_ref: O1
    statement: 補上 heartbeat 檢查——本次改動把 hook 的正常狀態由「每次 commit 後出聲」變為「靜默」，而靜默與「hook 已死」在觀測上無法區分，此為本次引入的觀測性回歸，必須同批補回。
    verification: 以人為調整 state 檔 mtime 製造「逾期」與「未逾期」兩種情境跑 SessionStart hook，逾期須輸出 WARNING、未逾期須無此輸出，兩者 exit code 皆為 0。

  - id: O5
    kind: fix
    audit_ref: O1
    statement: 更正 `llm-wiki/inbox/session-20260830-1228-repo-freshness-hooks.md` §D-1 所記載的修法方向——該處目前記的是已被否決的「script 更新 state 檔」方案，若不更正，未來 session 讀 wiki 會照著實作出一個會**漏報**的版本。
    verification: 該檔案 §D-1 不再出現「更新 `state/head-<session-id>.txt`」作為建議修法；且明載該方案為何被否決（peer 的 rebase 會改寫我方 SHA、且會吞掉 rebase 拉進來的 peer commit）。

completion: all outcomes GREEN

## Evidence

- outcome: O1
  checked: 14
  enumeration: |
    審核回合一 8 條、回合二 5 條、本方自行提出 1 條，逐條列於下方 findings。
    「載重論斷」＝決定程式碼長相者，共 7 條，各有獨立實測（沙盒 `scratchpad\verify2`、`verify3`）：
    L1 `cat-file -e` 於 rebase 後 exit=0（→ 原偵測是死碼）；`merge-base --is-ancestor` exit=1（→ 正確）
    L2 trailer 穿越 rebase，`%B` 仍含該行
    L3 `--invert-grep` 正確分離（peer 只出 peer 那筆、自己只出自己那筆）
    L4 無錨定 guard 被「內文引用 trailer 字面」的訊息騙過（實測 FAIL），加 `(?m)^` 後正確
    L5 PS 5.1 `"^X-Claude-Session: $rawSid$"` 尾端 `$` 保留為字面（`EndsWith('$')` 為 true）
    L6 預設吐 `"\346\270\254..."`，加 `-c core.quotePath=false` 得 `測試檔案.md`；真實 repo 1760 檔中 7 個非 ASCII
    L7 空 sid 導致漏報（審核者實測：帶 trailer 的 peer commit 消失），本次以驗收情境 4 作迴歸測
  findings:
    - id: R1-1
      severity: Blocker
      issue: "peer 的 rebase 會改寫我方未推的 commit SHA → 外部 mine 清單永久對不上；push 失敗時成為持久誤報"
      disposition: fix
    - id: R1-2
      severity: Blocker
      issue: "script 有 4 條會動 HEAD 的路徑，原構想只涵蓋 1 條；NAS lock 內的 rebase 在記錄點之後執行，同一次執行內即作廢"
      disposition: fix
    - id: R1-3
      severity: Major
      issue: "rebase 衝突 → commit 已存在但記錄從未寫入 → 必然誤報，且無補償機制"
      disposition: fix
    - id: R1-4
      severity: Major
      issue: "`diff --name-only $prev $cur` 的檔案清單會混入自己 commit 動到的檔案 → 歸屬修對了檔案清單仍在說謊"
      disposition: fix
    - id: R1-5
      severity: Major
      issue: "`cat-file -e` 判斷歷史改寫是死碼（rebase 後舊物件仍被 reflog 錨定，回 0），該情境反而走進正常分支吐出膨脹的 commit 數"
      disposition: fix
    - id: R1-6
      severity: Minor
      issue: "`Set-Content` 位於 try 內，早期例外會使 state 不前進，下一個 prompt 重複回報同一區間"
      disposition: fix
    - id: R1-7
      severity: Minor
      issue: "state 目錄只增不減，無清理機制"
      disposition: defer
      note: "新增能力，非本次誤報缺陷。記入 TODO.md。"
    - id: R1-8
      severity: Minor
      issue: "session UUID 會寫進 commit message 並推到遠端"
      disposition: accept
      note: "repo 為私有、UUID 非機密。採全長而非截斷：錨定 `$` 後前綴歧義已消失，截斷失去技術動機；全長可直接對到 `~/.claude/projects/C--ClaudeCode/<id>.jsonl` 追查。"
    - id: R2-N1
      severity: Major
      issue: "`--name-only` 預設對非 ASCII 路徑吐八進位跳脫；真實 repo 1760 個 tracked 檔中有 7 個中招。列檔名的唯一目的是讓讀者判斷相關性，一串八進位讓訊息在最需要時變噪音"
      disposition: fix
    - id: R2-N2
      severity: Major
      issue: "本次把 hook 的正常狀態由「每次 commit 後出聲」改為「靜默」，等於移除了原本存在的意外 heartbeat；靜默與「hook 已死」在觀測上無法區分——屬本次引入的觀測性回歸，非既有缺口"
      disposition: fix
    - id: R2-N3
      severity: Minor
      issue: "script 端冪等 guard 未錨定，會被「訊息內文引用 trailer 字面」騙過——諷刺地會發生在部署本功能的第一筆 commit 上"
      disposition: fix
    - id: R2-N4
      severity: Minor
      issue: "建議改錨定 regex 並把空值／含元字元／格式異常合併為單一 guard，取得縱深防禦（即使顯式分支日後被重構掉，錨定版本仍 fail-open）"
      disposition: fix
    - id: R2-N5
      severity: Minor
      issue: "`-SessionId` 可被呼叫端覆寫，人工帶自訂 id 會讓該 commit 讀成 peer"
      disposition: accept
      note: "安全方向且屬罕見人工路徑。已於 script 加註解，免得日後當 bug 追。"
    - id: SELF-1
      severity: Blocker
      issue: "審核者提案中「空 sid → grep 比不中 → 全部報成 peer → 安全方向」判斷有誤。`--fixed-strings` 是子字串比對，空 sid 的 needle `\"X-Claude-Session: \"` 會命中所有帶 trailer 的 commit，`--invert-grep` 再把它們全部排除 → peer 透過 script 做的 commit 被靜默吞掉，實為**漏報**（危險方向）"
      disposition: fix
      note: "本方提出，審核者實測複驗後承認判斷錯誤。以顯式分支處理，不依賴 grep 的行為。"

- outcome: O2
  evidence: |
    `evidence/acceptance-matrix.md` §O2。(a) 可執行行 grep 命中 0 筆（註解行 1 筆，見 contract-amend 說明）；
    (b) 內文含字面但非獨立行 → 判定「仍需加」PASS；已有獨立行 trailer → 判定「不重複加」PASS。
    實作於 `work-script/scripts/workflow-backup-git/workflow-backup-git.ps1`，緊接 Co-Authored-By trailer 邏輯之後，
    guard 為 `$SessionId -and $msg -notmatch '(?m)^X-Claude-Session:'`。script 不含任何 hook 路徑或 state 格式知識。

- outcome: O3
  evidence: |
    `evidence/acceptance-matrix.md` §O3，6 情境全 PASS、exit code 皆 0。載重的情境 2（只有自己的 commit → 靜默）
    與情境 4（空 sid → 全部回報）皆有實測輸出。情境 1 初版寫錯（HEAD 已含自己的 commit，退化成情境 3 的重複，
    「只有 peer」從未被測到），已修正為先 `checkout $afterPeer` 再測，修正後兩情境 HEAD 不同，並在 harness 內留註解說明。
    實作於 `hooks/repo-freshness/hook-userpromptsubmit-drift.ps1`：`merge-base --is-ancestor` 取代 `cat-file -e`、
    單一 guard 涵蓋空值／元字元／格式異常且一律 fail-open、`-c core.quotePath=false`、`Set-Content` 移至 `finally`
    並加 `$cur` 非空守衛、措辭中性化為「非本 session」並列出 commit subject 供讀者覆核歸屬。

- outcome: O4
  evidence: |
    `evidence/acceptance-matrix.md` §O4。未逾期 → 不含 heartbeat 字樣（PASS）；所有 state mtime 推至 10 天前 →
    含 heartbeat WARNING（PASS）；兩者 exit code 皆 0。逾期情境的輸出同時含 heartbeat 與 pull 失敗兩則訊息且
    **合併於單一 JSON payload**——此為實作時額外發現並處理的問題：原設計逐次呼叫 `Send-Context` 會吐出兩個
    串接的 JSON 而無法解析，改為收集訊息、最後單次輸出，並加冪等旗標避免 catch 區塊重複送出。
    測試結束已還原 live state 檔 mtime，未污染真實 session。

- outcome: O5
  evidence: |
    `llm-wiki/inbox/session-20260830-1228-repo-freshness-hooks.md` §D-1 已加更正區塊：明載原記載方案被否決、
    列出兩個致命缺陷（蓋 state 會吞掉 rebase 拉進的 peer commit；改記自己的 SHA 也不行，因為 peer 的 rebase
    會改寫我方 SHA），並指向實際採用的 trailer 方案與本 plan。原文中「更新 `state/head-<session-id>.txt`」
    已不再以建議修法的形式出現。

completion: O1 / O2 / O3 / O4 / O5 全部 GREEN
