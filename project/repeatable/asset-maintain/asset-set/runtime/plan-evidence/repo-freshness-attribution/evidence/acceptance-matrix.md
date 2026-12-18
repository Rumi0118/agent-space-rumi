# O3 / O4 驗收矩陣執行結果 — 2026-08-30

執行：`evidence/test-attribution.ps1`（拋棄式 repo ＋ `$env:REPO_FRESHNESS_REPO` ＋ 可控 `CLAUDE_CODE_SESSION_ID`，跑**實際的 hook script**）

## O3 — 6 情境

| # | 情境 | 期望 | 實得 | 判定 |
|---|---|---|---|---|
| 1 | 只有 peer commit（HEAD 退至 mine1 之前） | 回報 1 筆 | `18fb7b3 -> a832234`，1 筆 `a832234 peer session work`，檔案 `peer1.txt` | PASS |
| 2 | **只有自己的 commit** | **靜默** | `<SILENT>`，exit 0 | **PASS** |
| 3 | 混合 | 只報 peer，檔案不含 `mine1.txt` | `18fb7b3 -> e2fece4`，1 筆 peer，檔案僅 `peer1.txt` | PASS |
| 4 | **`CLAUDE_CODE_SESSION_ID` 為空** | **全部回報** | 2 筆（`my own work` ＋ `peer session work`），檔案 `mine1.txt, peer1.txt` | **PASS** |
| 5 | `prev` 已被 rebase 改寫 | 走「歷史已改寫」分支 | 「工作樹的歷史已被改寫（29726b1 已非目前 HEAD 的祖先）」 | PASS |
| 6 | CJK 檔名 ＋ CJK subject | 可讀，非八進位 | `修正魚缸提醒的落點` / `測試檔案.md` | PASS |

全 6 項 PASS，exit code 皆 0。

**情境 1 的初版寫錯過，已修正並留痕**：初版把所有 commit 在測試前一次建好，導致情境 1 的 HEAD 已包含自己的 commit → 與情境 3 完全相同的輸出，「只有 peer」從未真正被測到。修法是在情境 1 前 `git checkout $afterPeer` 讓 HEAD 退回。修正後兩者 HEAD 不同（`a832234` vs `e2fece4`），確認是兩個不同情境。此即審核者警告的「測試看起來過了但測錯東西」。

## O4 — heartbeat

判讀依據為 heartbeat 字樣的有無，**不是總體靜默**——測試 repo 無 remote，`pull` 必然失敗並印分岔 WARNING，那是預期噪音。

| 情境 | 期望 | 含 heartbeat 字樣 | 判定 |
|---|---|---|---|
| A. state 為今日 | 不含 | False | PASS |
| B. 所有 state mtime = 10 天前 | 含 | True | PASS |

情境 B 的輸出同時包含 heartbeat WARNING 與 pull 失敗 WARNING，**合併於單一 JSON payload**——驗證了訊息收集（而非逐次 `Send-Context`）的設計正確，兩次呼叫會吐出兩個串接 JSON 而無法解析。

測試結束已還原 1 個 live state 檔的 mtime，未污染真實 session。

## O2 — script 端

| 檢查 | 結果 |
|---|---|
| (a) 可執行行（排除 `#`）grep `repo-freshness\|hooks\state\|.claude\hooks\|head-$` | **0 筆 → PASS**（註解行 1 筆，屬說明不屬依賴，見 contract-amend） |
| (b) 訊息內文含 `X-Claude-Session:` 字面但非獨立行 | 判定「仍需加 trailer」→ PASS |
| (b) 訊息已有獨立行 trailer | 判定「不重複加」→ PASS |

## hook repo 備份 md5

| 檔案 | md5 |
|---|---|
| `work-script/hooks/repo-freshness/hook-session-start.ps1` | c628148df4bd1378c2b07d9013e24ea5 |
| `work-script/hooks/repo-freshness/hook-userpromptsubmit-drift.ps1` | 429e018697a30c7bc25ad3abcf6572c7 |

兩者與 `~/.claude/hooks/repo-freshness/` 下的實體一致。
