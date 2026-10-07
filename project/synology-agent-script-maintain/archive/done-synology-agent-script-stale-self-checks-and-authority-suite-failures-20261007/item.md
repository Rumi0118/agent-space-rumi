---
source: items/todo-git-sync-upload-ahead-force-not-forwarded-20261006.md（Execute 期間發現，2026-10-07）
source_heading: "既有失敗的 tests/self 一次性檢查與權威 skill 測試套件"
original_date: 2026-10-07
status: todo
---

## 既有失敗：兩支過期的 tests/self 一次性檢查、權威 skill 測試套件

**來源**：Force 修復項 Execute 階段（皆為該項之前就存在，未擅自處理）。

1. `skill/synology-agent-script/tests/self/land-skill-and-script-match-draft.ps1`、`remote-published.ps1`
   是 close-check-rumi item 51 的一次性落地檢查，綁死歷史 draft／commit，現已 FAIL；`tests/self` 為 11/13 PASS
   （修復項新增 4 支後相對基準線無回歸）。建議：退役或改成不綁歷史 commit 的形式。
2. 權威 skill 的 tests/self 既有失敗：project-run 15/130、execute-division 8/29、asset-set 10/77、
   execute-item 0/32。基準線與 hash 清單存於
   `~/.claude/executions/cov-artifacts/exec-20261007-git-sync-upload-ahead-force/baseline.json`。
   建議：逐 skill 分診是環境因素（stdin 提示、路徑）還是真失敗。
   注意：project-run 自測會在 stdin 提示卡住，一律以 `< /dev/null` 執行。

## Contract

**路徑判定**：light path Tier 2——僅刪除 `synology-agent-script` 的 3 支已失效 tests/self 一次性檢查（不動 script／SKILL.md／README／版本，無任何治理文件引用它們，已 grep 確認），可由 git 還原。第 2 點（其他權威 skill 的既有失敗）屬別的 asset 擁有，不在本項範圍，拆成獨立 todo。

**範圍**：退役 `tests/self/land-skill-and-script-match-draft.ps1`、`remote-published.ps1`、`asset-set-suite-reverified.ps1`——三者皆綁死歷史狀態（已不存在的 `C:\ClaudeCode\tmp\item51-merge-draft`、已搬走的 `/home/jenkins/claude-skills`、asset-set 腳本數 40），非現行不變量。

**驗收標準**：
  1. `AC-1` 三支檔案已自 `tests/self` 移除，且 repo 內治理文件（SKILL.md／README／commands）無對它們的引用。
  2. `AC-2` 其餘 `tests/*.ps1` 與 `tests/self/*.ps1` 全數 exit 0（對照 item 開始前基準：除該三支外相同、皆 PASS）。
  3. `AC-3` 第 2 點（project-run／execute-division／asset-set／execute-item 既有失敗分診）已拆成獨立 todo 並登錄 STATE.md，原項不遺漏該需求。
  4. `AC-4` consistency check exit 0；結案歸檔並發布。

## Execute / QA 紀錄

- Execute：`git rm` 三支失效檢查（失敗原因：綁已不存在的 item51 draft 目錄與 `.basehash`、`/home/jenkins/claude-skills` 已搬走、asset-set 腳本數 40→41）。
- AC-1 PASS：三檔已移除；grep skill/*/SKILL.md、README.md 無引用（僅歷史 archive 紀錄提及）。
- AC-2 PASS：`tests/*.ps1` 與 `tests/self/*.ps1`（self 剩 11 支）逐一執行，失敗數 0。
- AC-3 PASS：第 2 點拆成 `items/todo-authority-skill-selftests-preexisting-failures-triage-20261007.md` 並登錄 STATE.md。
- AC-4 PASS：check-state-items-consistency exit 0；check-references 無關聯治理文件（刪除對象無被引用）。
