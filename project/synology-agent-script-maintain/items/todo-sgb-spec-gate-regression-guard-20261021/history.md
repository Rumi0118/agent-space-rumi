# Contract history (append-only)

## Superseded 2026-10-21 (Contract review round 1: contract-review-2 no, contract-review-3 no) -- criteria 7, 8, 9, 10, 12 verbatim

7. 【文件】`skill/synology-git-backend/SKILL.md` 的 `## SPEC gate (/sgb-spec-gate)` 節寫明：基準模式與四個 exit code、NEW／STALE 意義、基準檔路徑、「任何對 `synology-git-backend.ps1` 的修改在發布前須對基準檔跑 gate，不得有 NEW 或 STALE，違規修掉時同步縮減基準檔（只減不增）」、此規則由 tests/self 該測試經 `run-self-tests.ps1` 強制；sgb-1..9 題目編號不變且 sgb-1 仍是 gate exit 0；SKILL 純 ASCII。`README.md` 新增一條目標 bullet 對應此機制；`USER-PROMPT.md` 附加本次使用者原話；`commands/sgb-spec-gate.md` 說明 `-BaselineFile` 用法；部署副本 `~/.claude/commands/sgb-spec-gate.md` 與來源 byte-equal。證據：`grep` 輸出、gate 的 C15／C16 各行為 OK、兩檔 SHA256 相同。
8. 【離線且不污染】gate 與測試離線（來源無 ssh／scp／curl／git 遠端指令；fixture 只用 temp 目錄與本機 git）；執行 gate 與兩套測試前後 `git status --porcelain` 輸出相同。證據：前後比對輸出。
9. 【不碰的範圍】`synology-git-backend.ps1`、`native-publish-verify.ps1`、`hooks/`、呼叫端、`agent-framework`／`agent-knowledge`／`agent-workspace` 三個 repo、allow rule 皆無變更；只 commit 本項自己動過的檔案（工作樹他 session 的 WIP 不入 commit）。證據：`git diff 81d7edb -- <上列路徑>` 為空、commit 檔案清單。
10. 【既有 skill 規則仍成立】`synology-git-backend` 的 `SKILL.md`／`README.md` 既有規則在變更後仍成立：`tests/check-version-and-publish-scope.tests.ps1`、`tests/check-asset-shape.tests.ps1` 結果與基準相同；`[[gate]]`、`[[execute-item]]`、`[[asset-set]]` 的 SKILL／README 規則仍成立（gate 回答格式只引用不複製；asset 檔案形狀符合）。證據：測試輸出與 `check-references.ps1` 輸出（重讀每個關聯檔後的結論）。
12. 【總檢查】新開、未參與的 `qa-coverage-verifier` 經 `[[gate]]` 逐條驗證本 Contract 全部標準並附 evidence；`check-references.ps1`、`check-state-items-consistency.ps1`、`check-gate-ready.ps1` 輸出記錄於 item。證據：QA 答覆與腳本輸出。

