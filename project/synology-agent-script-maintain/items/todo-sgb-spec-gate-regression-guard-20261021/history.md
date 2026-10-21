# Contract history (append-only)

## Superseded 2026-10-21 (Contract review round 1: contract-review-2 no, contract-review-3 no) -- criteria 7, 8, 9, 10, 12 verbatim

7. 【文件】`skill/synology-git-backend/SKILL.md` 的 `## SPEC gate (/sgb-spec-gate)` 節寫明：基準模式與四個 exit code、NEW／STALE 意義、基準檔路徑、「任何對 `synology-git-backend.ps1` 的修改在發布前須對基準檔跑 gate，不得有 NEW 或 STALE，違規修掉時同步縮減基準檔（只減不增）」、此規則由 tests/self 該測試經 `run-self-tests.ps1` 強制；sgb-1..9 題目編號不變且 sgb-1 仍是 gate exit 0；SKILL 純 ASCII。`README.md` 新增一條目標 bullet 對應此機制；`USER-PROMPT.md` 附加本次使用者原話；`commands/sgb-spec-gate.md` 說明 `-BaselineFile` 用法；部署副本 `~/.claude/commands/sgb-spec-gate.md` 與來源 byte-equal。證據：`grep` 輸出、gate 的 C15／C16 各行為 OK、兩檔 SHA256 相同。
8. 【離線且不污染】gate 與測試離線（來源無 ssh／scp／curl／git 遠端指令；fixture 只用 temp 目錄與本機 git）；執行 gate 與兩套測試前後 `git status --porcelain` 輸出相同。證據：前後比對輸出。
9. 【不碰的範圍】`synology-git-backend.ps1`、`native-publish-verify.ps1`、`hooks/`、呼叫端、`agent-framework`／`agent-knowledge`／`agent-workspace` 三個 repo、allow rule 皆無變更；只 commit 本項自己動過的檔案（工作樹他 session 的 WIP 不入 commit）。證據：`git diff 81d7edb -- <上列路徑>` 為空、commit 檔案清單。
10. 【既有 skill 規則仍成立】`synology-git-backend` 的 `SKILL.md`／`README.md` 既有規則在變更後仍成立：`tests/check-version-and-publish-scope.tests.ps1`、`tests/check-asset-shape.tests.ps1` 結果與基準相同；`[[gate]]`、`[[execute-item]]`、`[[asset-set]]` 的 SKILL／README 規則仍成立（gate 回答格式只引用不複製；asset 檔案形狀符合）。證據：測試輸出與 `check-references.ps1` 輸出（重讀每個關聯檔後的結論）。
12. 【總檢查】新開、未參與的 `qa-coverage-verifier` 經 `[[gate]]` 逐條驗證本 Contract 全部標準並附 evidence；`check-references.ps1`、`check-state-items-consistency.ps1`、`check-gate-ready.ps1` 輸出記錄於 item。證據：QA 答覆與腳本輸出。

## Superseded 2026-10-21 (final-check pre-record: origin v2.20.0 brought a new violation, so criteria 3, 5, 6 could not hold on the synced tree as worded) -- criteria 3, 5, 6 verbatim

3. 【基準檔與現況一致】`tests/spec-gate/baseline-subjects.txt` 存在、純 ASCII，內容等於 gate 對現行 backend 的 SUBJECT 集合；`check-sgb-spec.ps1 -SpecPath <SPEC> -BaselineFile tests/spec-gate/baseline-subjects.txt` 的輸出不含 `NEW` 與 `STALE` 行且 exit 1。證據：本 item `## Gate baseline run` 內的完整輸出與 exit code。
5. 【強制路徑】新增 `tests/self/synology-git-backend-spec-gate-no-new.ps1`：用 asset 內的 gate 腳本與已提交的基準檔對 asset 本身實跑，gate exit code 不是 0 或 1（即 NEW、STALE 或用法錯誤）時以非 0 結束，否則 0；來源不含 `run-self-tests.ps1` 判為網路指令的字串（不使 `run-self-tests.ps1` 把它判 RED 而不執行）；不改動 asset 目錄內任何檔案。實作前（基準檔不存在時）它是 RED，實作後 GREEN。證據：`run-self-tests.ps1 -AssetPath skill/synology-git-backend` 的逐測試輸出；實作前 RED 行；該測試 GREEN 行。
6. 【既有自測不變差】`run-self-tests.ps1 -AssetPath skill/synology-git-backend` 的結果：Baseline 記錄（`## Baseline`）中 GREEN 的測試全部仍 GREEN、新增的 `synology-git-backend-spec-gate-no-new` GREEN、RED 的測試名稱集合與 `## Baseline` 記錄的 RED 集合完全相同（基準既有 RED 已另立 [[todo-sgb-selftest-baseline-red-20261021]]，本項不修）。證據：`## Baseline` 與實跑逐測試輸出。


## Superseded 2026-10-21 (Contract review round 3: contract-review-2 no, contract-review-3 no) -- replaced fragments verbatim

- criterion 7: `USER-PROMPT.md` 附加本次使用者原話  (no yes condition)
- criterion 8: 執行 gate 與兩套測試  (suites not named)
- criterion 10: 結果與本 item `## Baseline` 記錄的結果相同  (the Baseline section holds no such result)
- criterion 11: 證據：item Session Log 無繞過紀錄。  (no definition of a bypass)

## Superseded 2026-10-21 (Contract review round 4: contract-review-2 no) -- replaced fragments

- criteria 9 (i), 11, 12: evidence wording rewritten (the verbatim pre-rewrite text was overwritten in place before this history entry was made and is not recoverable from the working tree; this is a recording slip, noted in the item Session Log).
- criteria 1 and 3: the evidence pointer `## Gate baseline run` is unchanged, but that section now points at `gate-baseline-run.txt` in the item folder instead of a local temp file (it previously held only a summary line).

## Superseded 2026-10-21 (Contract review round 5: contract-review-2 no, 4 no, 6 no, 1/3 no) -- replaced fragments verbatim

- criterion 9 tail: `...總檢查時重算相同。` (ended after clause (ii); no clause on SPEC / related items / mechanism-only)
- correspondence row R6 pointer: `1 to 7`

## Superseded 2026-10-21 (Contract review round 6: contract-review-1 no, 6 no) -- replaced fragment verbatim

- criterion 4 tail: `...(g) 把含違規的程式行往下位移（前面插空行），不產生 NEW 或 STALE。` (cases a-g only; no case for criterion 2's exit 0 branch under `-BaselineFile`)

## Superseded 2026-10-21 (Contract review round 7: contract-review-1,2,3,4,6,7,9 no) -- replaced fragments verbatim

- criterion 9 clause (iii): `核心文件與相關 item 未被改寫：git diff 81d7edb -- <SPEC + two related items> 為空 ... STATE.md 只在 closeout 移動本項列並新增 ... 一列，git diff 81d7edb -- STATE.md 只含這兩處` (unstable: other sessions' commits make the whole diff non-empty); and `證據（兩項皆 yes 才算成立）` (three clauses listed).
- criterion 1 evidence: `check-sgb-spec.tests.ps1 的對應案例結果；對現行 backend 實跑輸出存於本 item ## Gate baseline run ...`
- criterion 4 case (h) text: `合規 fixture 搭配只含註解的空基準檔 ... exit 0（準則 2 的 exit 0 分支）`

## Superseded 2026-10-21 (Contract review round 8: contract-review-8 no, 9 no) -- replaced fragments verbatim

- criterion 8 evidence: `證據：前後兩份輸出的 diff 為空。` (no location named)
- criterion 12 tail (round 9): `check-state-items-consistency.ps1（收尾前後各一次；yes 條件：...）；... 該 agent 的派發紀錄（agent 與時間）於它回覆後寫入 Session Log。` (no location for the consistency output, "總檢查前" vs "收尾前後" contradiction, no named Session Log entry)

## Superseded 2026-10-21 (Contract review round 10: contract-review-2 no) -- replaced fragment verbatim

- criterion 9 (iii) STATE.md clause: `STATE.md 在本項各 commit 中只出現於 closeout 的那一個 commit，且該 commit 對 STATE.md 的 git show 變動只含移動本項列與新增 todo-sgb-read-ref-test-spec-markers-20261021 一列。` (contradicted the folder-conversion commit 582736a, which already changed STATE.md)
- criterion 10 tail: `...Session Log 各有一行「重讀、結論」（缺一行＝no）。證據：測試輸出、check-references.ps1 輸出、Session Log 逐檔結論行。` (named Session Log while the records live in `## 總檢查前的記錄`)


## Superseded 2026-10-21 (Contract review round 11: contract-review-2,4,6 no) -- replaced fragment verbatim

- criterion 9 (i) opening: `(i) 本項各 commit 的 hash 記於 Session Log（`### ... 發布` 各行），`git show` ...` (did not say which history; the conversion commit 582736a is on origin only, not an ancestor of the local HEAD)

## Superseded 2026-10-21 (Contract review round 12: contract-review-5, 8, 9 no) -- replaced fragments verbatim

- criterion 8 opening: `gate 與測試離線（來源無 ssh／scp／curl／git 遠端指令；fixture 只用 temp 目錄與本機 git）；` (no evidence location; literal reading unmeetable because sources contain `ssh` as pattern text)
- criterion 6 evidence: `證據：`## Baseline`、b2 w3 的 v2.19.0 樹逐測試輸出、`## 總檢查前的記錄` 的最新樹逐測試輸出。`
- criterion 10 tail: `內各有一行「重讀、結論」（缺一行＝no）。`
- criterion 11 tail: `...用 Edit／Write 以外的方式寫 target 檔，或請使用者允許違規；發布指令列一律出現 `synology-git-backend` 與顯式的 `-RemoteHost -Port -SshUser -SshKey -RemoteRoot`；已記錄並用 `git checkout` 還原的誤刪事故、以及只在暫存目錄產生的合併中間檔，不算繞過）。` (target undefined; no location for publish command lines)

## Superseded 2026-10-21 (Contract review round 13: contract-review-8 no) -- replaced fragment verbatim

- criterion 8 inside the offline parenthesis: `且 `tests/self/synology-git-backend-spec-gate-no-new.ps1` 在 `run-self-tests.ps1` 中 GREEN〔該 runner 對含網路字串的來源判 RED〕，輸出見 `tests-green-run.txt` 與 `## 總檢查前的記錄` 的 run-self-tests 輸出）；` (required GREEN on the latest tree, where the test is RED by the filed C13 NEW)
