# 2026-10-08 新增待辦：`check-remote-sync.tests.ps1` 指向已不存在的 NAS 路徑 `/home/jenkins/claude-skills`

**狀態**：待辦（僅記錄，未動手修）
**發現場景**：`/project-run` 的 publish autostash 修復（synology-git-backend v2.17.0）跑全套回歸時（`tests/self/run-regression-pull-autostash.ps1`，31 項中 30 項通過）

## 現象

`check-remote-sync.tests.ps1` 在回歸中失敗，與本次 v2.17.0 變更無關（修改前即失敗）。原因是測試內仍引用
`/home/jenkins/claude-skills`，該路徑已從 NAS 消失（上游已回滾到 `rumilu/claude-skills.git`，舊 NAS checkout 已移除）。

## 為什麼是「不需要 LLM 介入的固定動作」

把測試中寫死的舊 NAS 路徑換成現行 repo 路徑（或改成拋棄式 `/tmp` 測試 repo，比照 `publish-pull-autostash.tests.ps1`）是機械式替換，
不需要設計判斷；但「改成指向哪個現行 repo／要不要改用拋棄式 repo」需另行裁示後再動手。

## 建議下一步

1. 確認測試意圖（檢查哪個 repo 的遠端同步狀態）。
2. 優先改成 `/tmp/sgb-*` 拋棄式 bare+work repo，避免再綁真實路徑。
3. 修好後把 `run-regression-pull-autostash.ps1` 的 31 項全綠作為驗收證據。

---

## Tier 判定（2026-10-08，/project-run）

**Tier 1**。理由：目標檔 `skill/synology-git-backend/tests/check-remote-sync.tests.ps1` 屬 governed asset（synology-git-backend），依使用者慣例走 `/asset-set` + `/execute-division`；使用者 2026-10-08 明示「照 Tier 1 流程」。

## Contract

### Scope
改兩個檔案，皆在 `skill/synology-git-backend/tests/` 下：被修的 `tests/check-remote-sync.tests.ps1`，與新增的驗證用 `tests/self/check-remote-sync-paths-and-eol.ps1`（2026-10-08 Plan QA Gate F2 後修訂：原寫「只改一個檔案」與 AC-3/AC-6 互相矛盾，改為明示兩檔）。不動 backend 腳本行為、SKILL.md、README、版本號（純測試修正）。項目目錄（STATE.md／item／archive）的變動屬 AC-7 收尾，不在 AC-6 的 `skill/synology-git-backend/` 範圍內。

### 決策紀錄
- 本測試目的是「本機 governed 檔與 NAS 遠端 sha256 一致」，是真實同步檢查。item 原建議的「拋棄式 /tmp repo」會使比對失去對象，故**不採用**，改指向現行 repo：`RemoteRoot=/home/jenkins/agent-space-rumi`、`remoteBase=skill/synology-git-backend`。
- 事前探測（暫存副本，已刪除）：換路徑後 5 個比對檔只剩 `hooks/hook-pretooluse-version-check.ps1` 不一致，原因是本機工作樹為 CRLF（`git ls-files --eol`：`i/lf w/crlf`），遠端為 LF，屬換行字元差異而非內容差異。故納入範圍：比對前將兩側換行正規化為 LF。

- 使用者裁示（2026-10-08，AskUserQuestion）：選「指向現行 agent-space-rumi」，不採 item 原建議的拋棄式 /tmp repo（Plan QA Gate 第 2 輪 F1 指出此決定原先未經裁示，已補）。
- 影響範圍揭露（Plan QA Gate 第 2 輪 F7/F8/F11）：(a) `close-check-rumi` 專案的 `close-check-rumi-item-20261008-172000-b7e3-leftover-followups.md` 也記了這個已知失敗，本 Contract 不改該專案，收尾時回報使用者；(b) 換 RemoteRoot 後 backend 第 1014 行以 `claude-skills` 為條件的自動同步副作用不再觸發，測試變成純唯讀；(c) 測試仍寫死本機 SshKey 路徑，屬既有限制，不在本次範圍。

### 驗收標準（編號清單）
  1. 測試檔不再含 `/home/jenkins/claude-skills` 與 `03-skills/tools`；RemoteRoot 為 `/home/jenkins/agent-space-rumi`、遠端基底為 `skill/synology-git-backend`。
  2. sha256 比對前將本機與遠端內容的 CRLF 正規化為 LF（`Get-NormalizedSha256`），換行字元差異不再造成 FAIL。
  3. 比對仍有鑑別力：對暫存檔做實際內容改動時判 mismatch；僅換行不同（本機 CRLF／遠端 LF，及反向）判相符；孤立 CR 不被吞掉（`0D 0D 0A` 只轉最後一組、結尾 `0D` 保留）、空檔相符、空檔與非空檔不同（`check-remote-sync-paths-and-eol.ps1`，先 RED 再 GREEN，並對刻意寫錯的實作證明探針會 RED）。
  4. `tests/check-remote-sync.tests.ps1` 單獨實機執行 exit 0；且同一份暫存副本在遠端基底正確時 exit 0（對照）、基底改成不存在路徑時 exit 1 並印出 read failed／remote read produced no file 其一（記錄實際字串）、本機來源檔被改一個位元組時 exit 1 並印出 mismatch（端到端錯誤與不符路徑仍有鑑別力）。
  5. `run-regression-pull-autostash.ps1` 全套通過：改動後失敗清單 = 基準失敗清單 扣掉 `check-remote-sync.tests.ps1`，且新增 self 檔 PASS；若基準含本變更以外的既有失敗，不在本 Contract 修，逐項記錄並回報使用者，驗收以「無新增失敗、本測試轉 PASS」為準（基準無其他失敗時即為 0 failed）；live NAS 測試的不穩定失敗須重跑一次區分並記錄。
  6. 變更範圍只含 `tests/check-remote-sync.tests.ps1` 與新增的 `tests/self/check-remote-sync-paths-and-eol.ps1`（皆在 `skill/synology-git-backend/tests/` 下），無版本號／SKILL／README 變動（以 Execute 起點 commit 為基準的 `git diff --stat <base> HEAD -- skill/synology-git-backend` 加 `git status --porcelain -- skill/synology-git-backend` 為證，後者涵蓋未追蹤檔）。
  7. 收尾：item 搬 archive、STATE.md 索引列改列已完成並寫結案說明、`check-state-items-consistency.ps1` exit 0。

## Plan

### Reuse 決定（execute-division）
- 重用既有測試檔，原地最小修改；不新建 action／script。新增的只有一支 `tests/self/` 驗證檔。
- 重用 `tests/self/run-regression-pull-autostash.ps1` 當全套回歸驗收（AC-5）；該 runner 會以 `*.ps1` 全量納入 `tests/self/`，故新檔須符合其約束（見分支 1）。
- 跳過的候選：改成 `/tmp/sgb-*` 拋棄式 bare+work repo（比照 `publish-pull-autostash.tests.ps1`）——該測試目的是本機對遠端 sha 一致性，拋棄式 repo 無可比對對象，會把測試變成空轉。

### 設計
1. `$identity.RemoteRoot` 改 `/home/jenkins/agent-space-rumi`；`$remoteBase` 改 `skill/synology-git-backend`。
2. 新增函式 `Get-NormalizedSha256 -Path`：讀位元組，只把成對的 `0D 0A` 轉 `0A`（孤立 `0D` 不動），再算 sha256；本機與遠端兩側比對都經由它，不再直接用 `Get-FileHash`。函式定義放在測試檔頂部、獨立成單一 `function` 區塊，方便被 AST 擷取。
3. 不改失敗訊息格式與 exit code 契約（0 pass／1 fail）。

### 驗證方法（回應 Plan QA Gate F1/F3/F5/F8；第 2 輪 F2/F3/F4/F5/F10）
`tests/self/check-remote-sync-paths-and-eol.ps1` 的要求：純 ASCII、無 BOM、LF 換行、PS 5.1 可跑、不含 CJK 字面、不做任何 live NAS 呼叫。受測檔路徑預設為 `..\check-remote-sync.tests.ps1`，可由環境變數 `SGB_PROBE_TARGET` 覆寫（用於變異驗證）。
- 靜態斷言（AC-1）：受測檔不含舊路徑字面（探針自身以字串拼接組出舊路徑，避免被全域搜尋命中）；含新 RemoteRoot 與新 remoteBase。
- 行為驗證（AC-2/3）：用 `[System.Management.Automation.Language.Parser]::ParseFile` 取出受測檔的 `Get-NormalizedSha256` 函式定義（找不到＝RED），在自己 scope 執行該**真實定義**，對暫存檔驗證：(a) CRLF vs LF 相符、(b) LF vs CRLF 相符、(c) 單一位元組內容改動判不同、(d) 孤立 CR 與 LF 不同、(e) 兩個空檔相符、(f) 空檔與非空檔不同、(g) `0D 0D 0A` 與 `0D 0A` 不同（只轉成對）、(h) 結尾 `0D` 與無 `0D` 不同、(i) CRLF 與 LF 混合檔與全 LF 版相符。
- 結構斷言（AC-2，AST）：受測檔的比對迴圈內，對 `Get-NormalizedSha256` 的 CommandAst 呼叫恰有兩次，且其參數分別含 `$t.local` 與 `$tmpFile`；函式定義以外不得有 `Get-FileHash` 的 CommandAst；兩次呼叫的回傳值須分別被指派給 `$localHash`／`$remoteHash`（AssignmentStatementAst），且存在以 `-ne` 比較兩者並寫入 `$failures` 的 IfStatementAst。
- 變異驗證（回應 F4/F5）：探針提供一個內部開關，對「刻意寫錯的實作」（把所有 `0D` 都刪掉）重跑行為驗證，必須 RED；另加兩種變異：完全不正規化（identity）、把孤立 `0D` 也轉成 `0A`，各須 RED；證明 a~i 在有函式但實作錯誤時確實會失敗，不只靠「函式不存在」。
- 端到端錯誤路徑（AC-4，於分支 2 實機，非探針）：複製受測檔到暫存目錄，把 `$root` 改為絕對路徑、`$remoteBase` 改為不存在的路徑，執行須 exit 1 並印出 read failed；同一暫存副本先在基底正確時須 exit 0（對照，證明 exit 1 來自路徑而非副本改壞）；再做 mismatch 實機：把 `$root` 指向一份複製出的本機來源目錄並只改被比對的 5 個 target 檔之一（不改 `synology-git-backend.ps1`）的一個位元組，須 exit 1 並印出 mismatch。記錄實際輸出字串（read 失敗可能走 throw 或無檔兩條路徑，兩者皆 exit 1）。
- 對現行檔 RED 的來源：舊路徑仍在、函式不存在、AST 呼叫數為 0。GREEN 需全部通過。

### 分支
| order | branch_id | 內容 | depends_on | 對應 AC |
|---|---|---|---|---|
| 0 | baseline | 改動前先跑一次 `run-regression-pull-autostash.ps1`，記下基準失敗清單（失敗項再重跑一次以區分 live NAS 暫時性失敗）與遠端／本機 HEAD，並記錄本機 Execute 起點 commit 作為 AC-6 的 base（寫進 item Session Log，不改任何檔） | — | 5 |
| 1 | red-probe | 寫 `tests/self/check-remote-sync-paths-and-eol.ps1`（規格見上），對現行測試檔 RED；並自驗該檔本身符合 ASCII／無 BOM／無 live 呼叫，且工作樹與 index 內容皆為 LF（`git ls-files --eol` 顯示 i/lf w/lf）；以 runner 的 cwd 與 `$PSScriptRoot` 實跑確認預設受測路徑解析正確 | baseline | 1,2,3 |
| 2 | fix-test | 依設計改 `tests/check-remote-sync.tests.ps1`，使 red-probe GREEN；該測試實機單獨執行 exit 0，並做上述錯誤路徑 exit 1 驗證。若實機 FAIL，先分類是路徑／換行問題或遠端與本機真實不同步（讀遠端 HEAD 與本機 diff），後者不在本 Contract 修，回報使用者 | red-probe | 1,2,3,4 |
| 3 | regression-scope | 跑 `run-regression-pull-autostash.ps1` 全套，與 baseline 比對失敗清單（依 AC-5 標準）（新 self 檔須被納入且 PASS）；以 Execute 起點 commit 為基準驗 AC-6 範圍 | fix-test | 5,6 |

驗收 7（`check-state-items-consistency.ps1` 收尾）屬 project-run 收尾，不另立分支；驗證為：archive 內有該 item、STATE.md 列在已完成表、consistency script exit 0。

注意：遠端 HEAD 與本機工作樹的一致性是活的外部狀態（可能因並行 session 改變）；分支 2、3 各在自己執行時當下實測，不沿用事前探測結論。

治理：對目標資產的寫入都經 `/asset-set` + execute-item（hook 擋越界寫入）；每個分支 COMPLETE 後各自 commit。

## State Tracker

- 目前目標：已完成
- 目前階段與進度：QA 通過（AC-1~6 PASS，qa-coverage-verifier 無缺口；check-references 無關聯；consistency exit 0）；AC-7 收尾完成
- 已完成：Contract、Plan、Plan QA Gate、Execute（4 items GREEN，commit 28c09b6）、QA、收尾
- 阻塞：無
- 下一步：待使用者決定是否 backend publish 到 NAS
- 待決：publish 授權

## Session Log

- 2026-10-08 Contract：確認根因（路徑過時＋hook 檔 CRLF），寫 Contract；item 轉資料夾（§12）。
- 2026-10-08 Plan：Plan QA Gate 共 4 輪（機械 GREEN；質性第 4 輪僅 Minor，已併入措辭修正）。下一步 Divide。
- 2026-10-08 Divide: build-execute-target.ps1 產出 target-20261008-item（4 分支；tdd 無 README 被拒，red-probe 改列 asset-set/execute-item）。Execution Context：exec-20261008-fix-check-remote-sync（4 items，purposes 僅 synology-git-backend README，42 bullet 全數 covers 到 item-004 的全套回歸；authority 未另列 asset-set，因寫入檔非 shape 檔，§3.4b 不觸發）。
- 2026-10-08 baseline：本機 HEAD 9ec00b8、遠端 HEAD cfef48e；runner 32 file(s), 1 failed（僅 check-remote-sync.tests.ps1，SCP 讀 /home/jenkins/claude-skills/... 失敗；確定性路徑錯誤，無 live 暫時性失敗）。AC-6 base = 9ec00b8。
- 2026-10-08 Execute：item-001 RED→GREEN（探針檔先缺，後對 9ec00b8 fixture exit 1）；item-002 RED（9 issues）→GREEN（改路徑＋Get-NormalizedSha256，三種變異皆被偵測）；item-003 以同一檢查對 9ec00b8 fixture 取得 RED 後 GREEN（live 0、對照 0、badbase 1 輸出 SCP download failed、mismatch 1）。
- 2026-10-08 AC-5/AC-6 evidence: 33 file(s), 0 failed
- 2026-10-08 QA/收尾：verifier 逐條 PASS；item 搬 archive，STATE.md 改列已完成，consistency exit 0。
