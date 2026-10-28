# synology-git-backend：sync-upload-ahead 遇 baseline guard 拒絕時，應提示「先 read 記錄 baseline」而不是只丟拒絕訊息

## 現象
2026-10-21 交付 project-run-local v0.4.0 時，`sync-upload-ahead` 對 8 個既有檔案被 baseline guard 拒絕（本機沒有該檔的 baseline）。唯一看得到的出路是強制旗標，而該旗標會被 permission-lifecycle hook 擋下、要使用者親打授權；正解（對每個既有檔先 `read` 記錄 baseline、還原自己的版本、再上傳）要自己推理出來，花了多輪。這是固定、不需 LLM 判斷的動作序列。

```reverify
manual: needs a live sync-upload-ahead call against a file with no baseline; no mechanical check
```

## 為什麼 agent 不能直接處理
backend 腳本屬治理資產（synology-git-backend），修改要走 asset-set + execute-division 並升版補測試；只記錄這個動作存在，不在本 session 動手。

## 建議下一步
- 拒絕訊息附一行建議：先對這些路徑跑 `-Action read` 再重試；或提供 `-Action record-baseline -Paths ...`（只記錄 baseline、不寫檔）。
- 補自測：模擬無 baseline 的既有檔，確認訊息含此提示，且不需強制旗標即可完成上傳。

## 追加（2026-10-21，/auto-project-run）

- 機制 item：同一缺口（無 baseline → 拒絕 → 只看得到強制旗標）已記於 [[todo-basehash-guard-no-baseline-helper-20260911]]（含 2026-10-16 三次復發）與 [[todo-write-baseline-third-recurrence-20260908]]；本項是該機制的又一個症狀。2026-10-21 同日另有兩次復發：sgb-spec-gate item 發布（見該 item Branch results）與本輪 /auto-project-run 發布 spec-gate item（`fc8d0fe`），皆以「確認遠端 = git HEAD → read 記錄 baseline → 還原自己的版本 → 重送」解決。
- 本項在 STATE.md 無索引列（`check-state-items-consistency.ps1` ORPHANED，封存前即存在）；依 /auto-project-run 規則本輪不補，記於 [[todo-item-created-without-state-row-20261021]]。

## 追加（2026-10-24，/close-check-rumi）

- 又一次復發：gate-maintain 第 11 輪要發布 agent-framework 5 個檔案。每次發布都要手動做三件事：逐檔 `read -Ref origin/master -LocalFile <base 檔>` 登記 baseline、把改好的版本覆蓋到 base 檔、手寫 map.json。迴圈裡還要加 `</dev/null`，避免 powershell 吃掉 stdin。這些都是不需要 LLM 介入的固定動作，仍建議讓 sync-upload-ahead 自己讀 baseline，或接受「已修改目錄＋路徑清單」。

## 2026-10-27 合併進來的 item

2026-10-27 `/auto-project-run` 第 13 輪把同一機制的下列 item 併入本項，已以 merged- 封存：

- [merged-basehash-guard-no-baseline-helper-20260911](../archive/merged-basehash-guard-no-baseline-helper-20260911.md)

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-sync-upload-ahead-auto-read-baseline-20261021.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-sgb-sync-upload-ahead-auto-read-baseline | `delegate/ts-cls-sasm-sgb-sync-upload-ahead-auto-read-baseline/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-sgb-sync-upload-ahead-auto-read-baseline executor=mac-mini reason=same failure: [C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp3-sasm-sgb-sync-upload-ahead-auto-read-baseline | `delegate/sp3-sasm-sgb-sync-upload-ahead-auto-read-baseline/out/split.tsv` | 取消（/project-run 2026-10-28 `/local-item --handoff` 撤下，由 /project-run 自己做） |

## State Tracker

- 本地佇列：已回收 0、待回收 0、BLOCKED 1、取消 1；下一步：無（/project-run 2026-10-28 已 handoff）

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-sgb-sync-upload-ahead-auto-read-baseline-20261021.md | simply-1 | no | evidence: items/todo-sgb-sync-upload-ahead-auto-read-baseline-20261021.md:11 | deviation: The rule that work must go through asset-set + execute-division and "不在本 session 動手" has no SPEC or user-ruling source.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## Session Log

- 2026-10-28 collect ts-cls-sasm-sgb-sync-upload-ahead-auto-read-baseline BLOCKED secs=217 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 /auto-project-run 步驟 4：上佇列 sp3-sasm-sgb-sync-upload-ahead-auto-read-baseline

Label: check-contract-ready (wrapper C:/tmp/sgb/cr.ps1)
Recorded command: powershell C:/tmp/sgb/cr.ps1
```text
GREEN: Contract is ready (11 acceptance criteria, 13 correspondence rows)
```
exit=0


## 2026-10-28 /auto-project-run 合併

下列 item 與本項可一起處理，已併入本項（原 item 封存為 `merged-`）：
- [todo-backend-read-before-write-guard-and-rename-state-one-commit-20261016](../archive/merged-backend-read-before-write-guard-and-rename-state-one-commit-20261016.md)：第 1 點：無 baseline 時被拒（synology-git-backend.ps1:853）；第 2 點 sync-upload-ahead 已能一個 commit 完成
- [todo-publish-helper-filemap-message-baseline-20261019](../archive/merged-publish-helper-filemap-message-baseline-20261019.md)：2026-10-28 仍需手做 69 個 .basehash
- [close-check-rumi-item-20261027-095100-1312-sgb-upload-derived-file-needs-handmade-basehash](../archive/merged-close-check-rumi-item-20261027-095100-1312-sgb-upload-derived-file-needs-handmade-basehash.md)：衍生檔上傳要手動複製 .basehash（給了 -BaseCommit 仍因缺 sidecar 被拒，偏離 SPEC §4）
- [todo-write-commit-stale-basehash-sidecar-blocks-new-remote-path-20261025](../archive/merged-write-commit-stale-basehash-sidecar-blocks-new-remote-path-20261025.md)：殘留舊 .basehash sidecar 時寫入遠端新路徑被拒（synology-git-backend.ps1:840）

## 2026-10-28 /auto-project-run 簡化檢查（simply-check）

simply-1 | no | evidence: items/todo-sgb-sync-upload-ahead-auto-read-baseline-20261021.md:11, :14; Synology-git-backend-SPEC.md:75 | deviation: The line 11 limit "asset-set + execute-division, 不在本 session 動手" has no source. The proposed `record-baseline` action is built on `.basehash`, which SPEC §4 replaced with `-BaseCommit`.

## 使用者原話（/project-run 2026-10-28，逐字）

先跑 /local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-sync-upload-ahead-auto-read-baseline-20261021.md --handoff
處理這一項：讓 synology-git-backend 的上傳守門照 SPEC §4 以 -BaseCommit 判斷、不再依賴 .basehash sidecar——write／write-commit／push-files／sync-upload-ahead 帶 -BaseCommit 時，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒；上游在該 commit 之後改過的檔仍被拒並印出差異；文末「2026-10-28 合併」段併入的 4 項（read-before-write、publish-helper、1312 衍生檔、write-commit 殘留 sidecar）一起驗收
核心運作文件：/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/Synology-git-backend-SPEC.md（§4 上傳守門）與同目錄 TARGET.md，item 舊描述與它衝突時以它為準（例如舊提案的 record-baseline、baseFrom、自動 read 補 .basehash 都建立在 .basehash 上，已不適用）
選這項的原因：它是 baseline-guard 機制 item，併入 4 項，另有 3 個症狀 item 連到它（long-deletepaths 的 .basehash 部分、todo-long-term-003-i1-i3-i4 的 I3、write-baseline-third-recurrence）；10-28 仍需手做 69 個 .basehash，實作與 SPEC §4 不一致；SPEC 已定案，範圍是守門判斷加測試，驗證方式明確
item 文末已附本輪 simply-check 答案行（no：line 11 的「asset-set + execute-division、不在本 session 動手」無出處；record-baseline 建立在 .basehash 上），照 simply-check「Fixing a no」處理

記得我們的處理原則
而且我們要處理機制而不是直接處理問題
------------------
project-run 預期就是 agent 可以互相協助補足各自盲點
不需要使用者介入可以產出符合要求的成果
不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩
遇到缺口先自己走現成的工具，不把工作轉給使用者
------------------

## Contract

**目標**：synology-git-backend 的整檔上傳（`write`、`write-commit`、`push-files`、`sync-upload-ahead`，含 `-TempWorktree`）帶 `-BaseCommit` 時，守門只以 SPEC §4 的上游比對判斷，不再看 `.basehash` sidecar：缺 sidecar、sidecar 過時、殘留舊 sidecar 都不被拒；上游自該 commit 之後改過的檔仍被拒並印出差異；不帶 `-BaseCommit` 的行為不變；併入本 item 的 4 項（read-before-write、publish-helper 的 69 個 .basehash、1312 衍生檔、write-commit 殘留 sidecar）由同一組測試涵蓋。

**產出**：(a) `skills/synology-git-backend/synology-git-backend.ps1`（agent-space-rumi 的 `skill/synology-git-backend/`）的守門判斷與版本；(b) 新測試 `tests/sidecar-free-upload.tests.ps1`；(c) 該資產的 `SKILL.md`、`README.md`、`USER-PROMPT.md` 同步；(d) 本 item 的清理（simply-check 的 no）與本 Contract。

**驗收條件**：

1. 新測試 `tests/sidecar-free-upload.tests.ps1`（Live：NAS 上用完即棄的 `/tmp` bare／work／peer repo，仿 `tests/upload-guard.tests.ps1`）結束碼 0 且最後一行 `PASS`。測試對 `write`、`write-commit`、`push-files`、`sync-upload-ahead`、`sync-upload-ahead -TempWorktree` 五種上傳各做三個情境，全部不帶 `-Force`、帶以上游目前 tip 為基底的 `-BaseCommit`：S1 本機沒有 sidecar；S2 本機有 sidecar 但其 hash 不等於遠端內容（過時）；S3 遠端路徑是新的（上游沒有該檔）而本機留有舊 sidecar。每個情境上傳都成功、bare 的內容等於上傳內容。
2. 同一個測試：對同樣五種上傳，上游在 `-BaseCommit` 之後改過該檔時（同時本機放一份與遠端目前內容相符的 sidecar，證明 sidecar 不能放行），上傳被拒、輸出以 `upload-guard` 開頭並含上游改過的那一行、結束碼非 0、bare 內容不變。
3. 同一個測試：一次 `push-files` 與一次 `sync-upload-ahead` 各帶多個既有檔（每次至少 10 個條目，全部無 sidecar、全部帶同一個 `-BaseCommit`）都一次完成，bare 內每個條目都等於上傳內容（涵蓋 publish-helper 要手做大量 .basehash 的症狀）。
4. 準則 1 到 3 的測試先 RED：測試寫好、`synology-git-backend.ps1` 未改前，`powershell -File tests/sidecar-free-upload.tests.ps1` 的輸出含 `FAIL` 開頭的行且結束碼非 0，以 `script/record-command.ps1` 記在本 item 的 `## Session Log`；看該段，輸出含 `FAIL` 且 `exit=` 非 0 為是。
5. 既有測試不退步：`tests/upload-guard.tests.ps1`（Live）結束碼 0，`tests/run-offline.ps1` 結束碼 0，兩者都以 `record-command.ps1` 記在 `## Session Log`；不帶 `-BaseCommit` 時 sidecar 守門的既有行為由既有測試維持；判斷：對本 run 的變更範圍做 `git diff <baseline commit> -- skill/synology-git-backend/tests/`（baseline commit 為 `cc8c182`），既有測試檔的 diff 為空（只多出新測試檔 `sidecar-free-upload.tests.ps1`）為是。
6. 版本與文件：`synology-git-backend.ps1` 第 1 行註解與 `version = '2.26.0'`、`SKILL.md` frontmatter `version: v2.26.0`；`SKILL.md` 寫明帶 `-BaseCommit` 時不看 `.basehash` 並列出新測試 `sidecar-free-upload.tests.ps1`；`README.md` 寫有 `v2.26.0` 且沒有任何一行把 `v2.25.0` 寫成目前版本（提到 v2.25.0 作為歷史版本的句子不算）；`tests/self` 全部通過：execute-item 的 `skills/execute-item/script/run-self-tests.ps1 -AssetPath <synology-git-backend 根目錄>` 輸出以 `SELF-TESTS-EXIT: 0` 結尾（以 `record-command.ps1` 記在 `## Session Log`）。
7. 本 item 清理（simply-check 的 no，Fixing a no）：`## 為什麼 agent 不能直接處理` 一節不存在；`## 建議下一步` 與兩段 `## 追加` 不再把 `record-baseline`、`baseFrom` 或「自動 read 補 .basehash」當作現行做法（改寫成已由 SPEC §4 的 `-BaseCommit` 取代）；判斷：開這幾段，看不到 `不在本 session 動手` 字樣、`record-baseline` 只出現在標明「已取代」的句子裡（simply-check 段、使用者原話與本 Contract 對應表內的逐字引文不算）為是。
8. 使用者本次指令原文（`## 使用者原話（/project-run 2026-10-28，逐字）`）逐字附在 synology-git-backend 資產的 `USER-PROMPT.md` 尾端，且該檔只有附加、沒有改既有行（`git diff` 該檔無刪除行）。判斷：開檔尾含該段原文、diff 無 `-` 開頭的內容行為是。
9. `PLAN branches=N` 紀錄：看本 item `## Session Log`，有一行 `PLAN branches=N` 記錄 execute-division 切出的 branch 數 N，以 `COMPLETE` 起頭的 execute-item 機器紀錄行數等於 N；改動 `skill/synology-git-backend/SKILL.md` 的 branch，其 COMPLETE 行引用該 SKILL.md 的路徑，且 `PLAN` 記錄註明該 branch 由 /asset-set 與 /execute-division 處理。三者皆成立為是。
10. 專案 `/project-run` 流程紀錄：`script/check-references.ps1` 的輸出含 `CHECK-REFERENCES: exit=0`，且列出的每個關聯檔在 `## Session Log` 逐行記了語意是否仍成立；`script/check-gate-ready.ps1` 結束碼 0。
11. `/local-item <item> --handoff` 已先執行：`queue.py list --item` 的輸出（`record-command.ps1` 記在 `## Session Log`）顯示 `sp3-sasm-sgb-sync-upload-ahead-auto-read-baseline` 的 status 為「取消」，沒有 `待處理` 或 `處理中` 的 task，且本 item `## 本地佇列` 段該列狀態為「取消」。

**對應表**：

| # | verbatim sentence | pointer |
|---|---|---|
| 1 | 先跑 /local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-sync-upload-ahead-auto-read-baseline-20261021.md --handoff | 11 |
| 2 | 處理這一項：讓 synology-git-backend 的上傳守門照 SPEC §4 以 -BaseCommit 判斷、不再依賴 .basehash sidecar——write／write-commit／push-files／sync-upload-ahead 帶 -BaseCommit 時，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒 | 1, 4 to 6 |
| 3 | 上游在該 commit 之後改過的檔仍被拒並印出差異 | 2, 5 |
| 4 | 文末「2026-10-28 合併」段併入的 4 項（read-before-write、publish-helper、1312 衍生檔、write-commit 殘留 sidecar）一起驗收 | 1 to 3 |
| 5 | 核心運作文件：SPEC §4 與 TARGET.md，item 舊描述與它衝突時以它為準（例如舊提案的 record-baseline、baseFrom、自動 read 補 .basehash 都建立在 .basehash 上，已不適用） | 1, 7 |
| 6 | 選這項的原因：它是 baseline-guard 機制 item，併入 4 項，另有 3 個症狀 item 連到它；10-28 仍需手做 69 個 .basehash，實作與 SPEC §4 不一致；SPEC 已定案，範圍是守門判斷加測試，驗證方式明確 | out of scope：選題理由與現況說明，不產生產出；三個症狀 item 的狀態屬收尾後驗證 |
| 7 | item 文末已附本輪 simply-check 答案行（no：line 11 的「asset-set + execute-division、不在本 session 動手」無出處；record-baseline 建立在 .basehash 上），照 simply-check「Fixing a no」處理 | 7, 8（Fixing a no 允許把使用者原話補進 USER-PROMPT.md） |
| 8 | 記得我們的處理原則 | 1 to 6 |
| 9 | 而且我們要處理機制而不是直接處理問題 | 1 to 3 |
| 10 | project-run 預期就是 agent 可以互相協助補足各自盲點 | 9, 10 |
| 11 | 不需要使用者介入可以產出符合要求的成果 | 9, 10 |
| 12 | 不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩 | 5, 7 |
| 13 | 遇到缺口先自己走現成的工具，不把工作轉給使用者 | out of scope：作業原則，由 project-run 流程規範，不是產出 |

**收尾後驗證（不是最終檢查的條件）**：發布 agent-space-rumi（backend `sync-upload-ahead`／`verify-published`）、`/space-install` 與 `/space-verify` 確認本機部署指向新版、用已部署的腳本實際做一次不帶 sidecar 的 `-BaseCommit` 上傳（發布本 item 自己的紀錄）、檢查三個症狀 item（long-deletepaths、todo-long-term-003-i1-i3-i4、write-baseline-third-recurrence）是否仍成立並在各 item 記錄；由主 session 在收尾後執行並把結果記進 item。

## Contract review log

Dispatch issued for round 1.

### Contract review round 1

```text
contract-review-1 | yes | evidence: item.md `## 使用者原話` lines 82-95 against the 對應表 rows 1-13 (rows 6 and 13 are marked out of scope with reasons; the rest point to criteria 1-11) | deviation:
contract-review-2 | yes | evidence: item.md criteria 1-3 (decided by the exit code and `PASS` of `tests/sidecar-free-upload.tests.ps1`), criterion 4 (the `FAIL` lines and non-zero `exit=` in `## Session Log`), criteria 5, 6, 10, 11 (script exit codes recorded by `record-command.ps1` in `## Session Log`), criterion 9 (the `PLAN branches=N` line and the `COMPLETE` line count in `## Session Log`) | deviation:
contract-review-3 | no | evidence: item.md criteria 5 and 6 | deviation: criterion 5 ends with "本 run 沒有刪除或放寬任何既有測試的斷言", which names no place to look (for example a `git diff` of `tests/`) and no rule for what counts as yes. Criterion 6 has the same gap in "`README.md` 的版本敘述同步", which does not say what counts as in sync (for example, it states v2.26.0 and no stale version remains).
```

Verdict: CONTINUE (round 1, no on question 3)
Script output (exit 1): CONTINUE: round 1, no on question 3; amend the Contract (SKILL section 15 point 6), run check-contract-ready.ps1, commit, then -Dispatch for a new fresh reviewer
