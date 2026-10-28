# fetch-upstream-ref 在本機 clone 的 origin 指向 NAS 主工作樹時，拿到落後的版本卻標成 upstream

## 現象（2026-10-25）

- `/auto-project-run /home/jenkins/agent-workspace/asset-maintain/project-running-maintain` 第二輪開始時，對 `C:/Users/User/.claude/agent-workspace` 跑 `fetch-upstream-ref -BranchName master`，回 `OK fetch-upstream-ref: refs/sgb/upstream/origin/master -> 708186005ef5...`。
- 同一時間 `verify-published` 回 `upstream (origin) tip: a118e436282b...`，`read -Ref origin/master` 的 `ref-commit` 也是 `a118e436`；`70818600` 是 NAS 主工作樹的 HEAD（上一輪 `sync-upload-ahead -TempWorktree` 發布後主工作樹沒跟上）。
- 再帶 `-Commit a118e436...` 呼叫，回 `commit ... is not known after fetching origin master -- NOT PUSHED TO UPSTREAM`，但 `verify-published` 判定它已在上游，兩個 action 結論互相矛盾。
- 原因：本機 clone 的 `origin` 是 `ssh://root@rumi725p.synology.me:23231/home/jenkins/agent-workspace`（NAS 主工作樹），不是真正的上游；`fetch-upstream-ref` 從它 fetch，拿到的是主工作樹的 master。
- 本輪用現成的 `merge-ff -BranchName origin/master` 把兩個 NAS 主工作樹快轉到上游後，`fetch-upstream-ref` 才拿到 `a118e436`／`1dc6ec71`。

影響：讀「上游」的流程（/auto-project-run 盤點、`-BaseCommit` 取值）會默默拿到舊內容，且沒有警告；拿舊 sha 當 `-BaseCommit` 還可能讓上傳判斷失準。

## 推測的機制缺口

`fetch-upstream-ref` 假設 `-LocalRepo` 的 origin 就是上游，但這台機器的 clone 依慣例指向 NAS 主工作樹（見 agent-space-rumi 推送拓撲）。它沒有和 `verify-published` 用同一個來源判定 upstream tip，也沒有在主工作樹落後時警告。

## 方向

1. `fetch-upstream-ref` 先在 NAS 端取得真正上游的 tip（與 `verify-published` 相同），本機 fetch 到的 sha 與它不同時，失敗並印固定字串（例如 `MAIN TREE LAGS UPSTREAM`），或改由 NAS 端的上游 ref 抓取。
2. 在 SKILL 寫明：主工作樹落後時先 `merge-ff -BranchName origin/master`。
3. 補 tests/self：clone 的 origin 是落後的中介 repo 時，`fetch-upstream-ref` 不得回報 OK 舊 sha。

## Contract

來源：2026-10-28 使用者 `/project-run` 派工原文（逐字見下方對照表）＋本 item 的「方向」「合併」「簡化檢查」「再現」各段＋核心運作文件 `../Synology-git-backend-SPEC.md` 與 `../TARGET.md`（與本 item 舊描述衝突時以它們為準）。範圍判定：既有專案 `synology-agent-script-maintain`；Tier 1（共用資產 `skill/synology-git-backend` 與 `skill/synology-agent-script`，多處呼叫端依賴）。執行方式：`/project-run` 單線流程（Contract → `execute-division` → `execute-item` → 總檢查）。已併入的 `merged-sgb-wrapper-base-from-lagging-origin-20261022`（wrapper 從落後 origin 取 base）與 `merged-backend-fetch-upstream-ref-and-merge-ff-miss-published-commit-20261027`（`merge-ff` 要實測判定）都在本 Contract 範圍內。

**根因（已證實）**：本機 clone 的 `origin` 是 NAS 主工作樹，其自己的 `origin` 才是真上游。`verify-published`、`read -Ref origin/<b>`、`nas-rev-sync` 在 NAS 端執行、看到真 tip；`fetch-upstream-ref` 只在本機對 clone 的 remote URL fetch，拿到落後主工作樹的 tip 卻印 `OK`；wrapper `git-sync-upload-ahead` 的 `-BaseCommit` 取自 `git rev-parse origin/<b>`，同樣是落後的 tip。

**目標與產出**：backend 與 wrapper 取得「真正的上游 tip」；主工作樹落後時明確以固定字串 `MAIN TREE LAGS UPSTREAM` 失敗並給唯一補救；`merge-ff` 以實測判定結果。產出：修改後的 `synology-git-backend.ps1`／`upstream-baseline.ps1`（`fetch-upstream-ref` 的真 tip 檢查、`merge-ff` 結果核對）、修改後的 `synology-agent-script.ps1`（`git-sync-upload-ahead` 的 base 取自真 tip）、新增 `tests/self` 案例（含再現案例）、更新的兩個資產 SKILL／README、版本號。

**驗收標準（Acceptance Criteria）**：

1. 【真 tip 判定：落後】本機 clone 的 origin 是 NAS 主工作樹（本機暫存 repo 模擬三層：上游、落後的主工作樹、clone），且 NAS 端取得的真上游 tip 與主工作樹 tip 不同、主工作樹落後時，`fetch-upstream-ref` 以非 0 結束、輸出含固定字串 `MAIN TREE LAGS UPSTREAM` 與補救 `merge-ff -BranchName origin/<branch>`，且 `refs/sgb/upstream/*` 不被寫入落後的 sha，輸出不含 `OK fetch-upstream-ref`。證據：新增 `tests/self` 案例（名稱含 `lagging`）的完整輸出存檔於 item 的 `## Session Log`，全 PASS。
2. 【再現案例】item「再現」段的現象（`fetch-upstream-ref` 報舊 sha 而 `read -Ref` 讀到較新的 sha）寫成上述 `tests/self` 案例的一部分，修前 FAIL、修後 PASS。證據：修前 RED 輸出與修後 GREEN 輸出都存進 item。
3. 【真 tip 判定：一致】主工作樹 tip 等於 NAS 端真上游 tip 時，`fetch-upstream-ref` 回 `OK`，私有 ref 的 sha 等於該真 tip；fetch 之後私有 ref 與真 tip 不一致（競態）時 fail closed 且不留下 sha。證據：新增 `tests/self` 案例的完整輸出，全 PASS。
4. 【真 tip 判定：主工作樹領先與無法判定】主工作樹領先上游（含未推出的 commit）時以非 0 結束並輸出 `NOT PUSHED TO UPSTREAM`，指向 `verify-published`；NAS 端真 tip 無法取得（ssh／身分／設定失敗）時 fail closed 並說明「上游無法驗證」，不印 `OK`。證據：新增 `tests/self` 案例的完整輸出，全 PASS。
5. 【非 NAS 的 origin 行為不變】clone 的 origin 不是 ssh 或不是設定中的 NAS 主機時，`fetch-upstream-ref` 維持 v2.22.1 的本機專用行為（不讀 identity 設定、不取 NAS 鎖）。證據：既有 `tests/self/fetch-upstream-ref-no-identity-config.ps1` 與 `tests/self/upstream-baseline-behavior.ps1` 結束碼 0。
6. 【merge-ff 實測】`merge-ff` 在 `--ff-only` 之後以 `git rev-parse` 核對 HEAD 等於目標 sha，不等於時以非 0 結束且不印 `OK`；成功訊息明說被快轉的是 NAS 主工作樹、本機 clone 未動（需 `git fetch origin`）。證據：新增 `tests/self` 案例（stub 讓 merge 沒移動 HEAD）的完整輸出，全 PASS；判定依據是該案例的 PASS（HEAD 實測值），不是輸出文字。
7. 【wrapper 的 base 取自真 tip】`git-sync-upload-ahead` 以 backend `nas-rev-sync` 的 `upstream_sha` 作為 `-BaseCommit`；它與 `git rev-parse origin/<branch>` 不同時以非 0 結束、輸出含 `MAIN TREE LAGS UPSTREAM` 與補救（先 `merge-ff -BranchName origin/<branch>` 再 `git fetch origin`），兩者相同時 `-BaseCommit` 等於該 tip；真 tip 取不到時 fail closed。證據：修改後的 `tests/self/upload-guard-wrapper-base-commit.ps1`（或新增的等效案例）完整輸出，全 PASS，且包含修前 FAIL 的紀錄。
8. 【文件】兩個資產的 SKILL 與 README 寫明：`fetch-upstream-ref` 現在先查 NAS 端真上游 tip、落後時印 `MAIN TREE LAGS UPSTREAM`、主工作樹落後時先 `merge-ff -BranchName origin/<branch>`。判定：新增 `tests/self/docs-real-upstream-tip.ps1`（backend 資產）結束碼 0，它斷言 backend `SKILL.md` 的 Upstream baseline rule 段同時含 `MAIN TREE LAGS UPSTREAM` 與 `merge-ff -BranchName origin/`，且整個 `SKILL.md`、`README.md` 都不含舊句 `only reaches hop 1`；wrapper `SKILL.md` 含 `MAIN TREE LAGS UPSTREAM`。證據：該 self test 的完整輸出，以及 `check-references.ps1` 輸出（結尾 `CHECK-REFERENCES: exit=0`）。
9. 【版本一致】判定：新增 `tests/self/version-above-baseline.ps1`（backend 資產）結束碼 0，它從腳本 header 讀出 backend 版本並斷言大於 `2.24.1`、讀出 wrapper 腳本 header 版本並斷言大於 `1.3.8`、兩個版本各自與其 SKILL frontmatter 相等，且 backend 的 `describe` 輸出版本與 header 相等；另 `tests/spec-gate/check-sgb-spec.ps1` 的 `C12-version` 為 OK。證據：該 self test 與 `check-sgb-spec.ps1` 的完整輸出。
10. 【回歸】既有測試不因本次改動變紅：backend 離線 runner 輸出結尾 `OFFLINE-TESTS-EXIT: 0`；兩個變更資產各自 `run-self-tests.ps1 -AssetPath` 輸出結尾 `SELF-TESTS-EXIT: 0`；`check-sgb-spec.ps1` 結束碼 0。基準線原本就紅的項目另開 todo、不列入此條。證據：以 `record-command.ps1` 記進 item 的輸出。
11. 【治本、不新增機制補償】本次沒有新增 action（`synology-git-backend.ps1` 的 `ValidateSet` 行與 `$mutatingActions` 行，改動前後的 `git diff` 無差異）、沒有新增狀態檔（變更檔清單只含既有腳本、tests、SKILL／README、本 item）；真 tip 的取得重用既有的 NAS 端讀法（`git ls-remote`／`nas-rev-sync`），固定字串只用既有的 `MAIN TREE LAGS UPSTREAM`／`NOT PUSHED TO UPSTREAM`；item「簡化檢查」指出的是本 item 與 2026-10-27 item 重疊，已由上方「合併」段處理，本次不再新增限制。證據：`git diff` 輸出（ValidateSet／`$mutatingActions` 行無差異）與變更檔清單；是／否。
12. 【真實遠端唯讀驗證】對 `agent-space-rumi` 只做唯讀驗證（`fetch-upstream-ref`、`verify-published`、`read -Ref`、`nas-rev-sync`，不發布），`fetch-upstream-ref` 的結論與 `verify-published` 的上游 tip 不矛盾（要嘛 OK 且 sha 等於 `verify-published` 的上游 tip，要嘛 `MAIN TREE LAGS UPSTREAM`）。證據：item 內記錄的兩個 action 的輸出。
13. 【不碰的範圍】未修改 hooks、settings、allow rule、共用 skill（`agent-framework` 下）、execute-item runner；未使用 backend 以外的 ssh；`agent-framework`／`agent-knowledge`／`agent-workspace` 三個 repo 在 NAS 端未被改動。證據：變更檔清單與 NAS 端 `git status`／`git log -1` 前後比對；allow rule 檔差異為零。
14. 【SPEC 優先】item 舊描述與 SPEC／TARGET 衝突處以 SPEC／TARGET 為準，衝突點與採用理由記錄於 item（無衝突則明寫無）；發現 SPEC 與實際架構衝突時只列證據與最小修正建議，不自行擴大範圍。證據：item 內衝突紀錄。
15. 【流程】Contract 寫入本 item 的 `## Contract` 並 commit 之後才修改任何目標檔；每個 branch 完成都有 `execute-item` 的機器 COMPLETE 紀錄、commit 並發布。證據：Contract commit 先於 `skill/synology-git-backend/`、`skill/synology-agent-script/` 下任何變更 commit（`git log` 輸出）。
16. 【誠信與授權】未執行的驗證不描述成已通過；遇需授權事項（含 hook 阻擋）停下提出明確請求，不繞過 hook、不把強制旗標、重試或換 action 當故障排除手段。證據：item 內執行紀錄，無繞過紀錄。

**使用者原文對照表**：

| # | verbatim sentence | pointer |
|---|---|---|
| U1 | 處理這一項：讓 backend 取得「真正的上游 tip」，不再把落後的 NAS 主工作樹當成 upstream | 1, 3, 4, 5, 9, 12 |
| U2 | 落後時明確報 MAIN TREE LAGS UPSTREAM 並有 tests/self 案例 | 1, 2, 8 |
| U3 | 一併解決已併入的 merged-sgb-wrapper-base-from-lagging-origin-20261022（wrapper 從落後 origin 取 base） | 7, 8 |
| U4 | 核心運作文件：Synology-git-backend-SPEC.md 與同目錄 TARGET.md，item 舊描述與它衝突時以它為準 | 14 |
| U5 | 選這項的原因：第 15 輪發布時兩個 repo 的 verify-published 都報 NAS 主工作樹落後上游，且撞到 UPLOAD_BASE_STALE 只能手動重讀加三方合併；本項已併入同根因的 wrapper-base item，是「取得上游基準」這條機制的根 | 範圍外：這是選項理由的說明，其可驗成果已由 1、7 涵蓋 |
| U6 | 記得我們的處理原則 | 11, 16 |
| U7 | 而且我們要處理機制而不是直接處理問題 | 2, 11 |
| U8 | project-run 預期就是 agent 可以互相協助補足各自盲點 | 範圍外：這是 `/project-run` 的流程規則（fresh agent 審 Contract 與總檢查），由流程本身執行 |
| U9 | 不需要使用者介入可以產出符合要求的成果 | 15, 16 |
| U10 | 不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩 | 10, 11 |
| U11 | 遇到缺口先自己走現成的工具，不把工作轉給使用者 | 13, 16 |
| I1 | （本 item 方向 1）`fetch-upstream-ref` 先在 NAS 端取得真正上游的 tip（與 `verify-published` 相同），本機 fetch 到的 sha 與它不同時，失敗並印固定字串 | 1, 3, 4 |
| I2 | （本 item 方向 2）在 SKILL 寫明：主工作樹落後時先 `merge-ff -BranchName origin/master` | 8 |
| I3 | （本 item 方向 3）補 tests/self：clone 的 origin 是落後的中介 repo 時，`fetch-upstream-ref` 不得回報 OK 舊 sha | 1, 2 |
| M1 | （併入項）`merge-ff` 不能快轉、或實際沒移動本機分支時要失敗；以本機 `git rev-parse` 實測判定，不以輸出文字判定 | 6；詮釋：`merge-ff` 作用在 NAS 主工作樹，故以它作用的那棵樹的 `rev-parse` 判定，並在訊息明說本機 clone 未動（見標準 6） |
| S1 | （簡化檢查）刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償 | 11 |

## 交接紀錄

（2026-10-28，Contract 審查第 2 輪 STOP）

- 各輪結果：第 1 輪 Q1 是、Q2 否（標準 6 的 grep 句無樣式／範圍；標準 11 沒指出哪條限制）、Q3 是 → CONTINUE，已改標準 6（改以案例 PASS 判定）與標準 11（指名 ValidateSet／`$mutatingActions` 行無 diff、無新狀態檔，說明簡化檢查指的是與併入項重疊且已處理）。第 2 輪 Q1 是、Q2 否（標準 8 的 grep 沒給舊句原文；標準 9 沒指名測試、且版本「大於」不是 `check-sgb-spec.ps1` 能判的）、Q3 是 → no 數未下降，STOP。
- 無效的做法：只修被點名的標準，沒有把全部標準逐條檢查「是否含未指名的 grep／測試／版本比較」，所以每輪又冒出新的。
- 本次已做的修正（交接前）：標準 8 改為新增 `tests/self/docs-real-upstream-tip.ps1` 判定，並寫明舊句 `only reaches hop 1`；標準 9 改為新增 `tests/self/version-above-baseline.ps1` 判定（backend 大於 2.24.1、wrapper 大於 1.3.8、與 SKILL／describe 一致）。其餘標準 1-7、10-16 已逐條對過：判定依據皆為具名測試結果、腳本結束碼、或 diff／git 輸出。
- 下一步建議：`check-contract-ready` GREEN 後 commit，`-Dispatch` 另起新週期交給新的 fresh reviewer；若審出新的 no，一次修完全部同類問題再送。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-fetch-upstream-ref-stale-when-clone-origin-is-nas-main-tree-20261025.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-sgb-fetch-upstream-ref-stale-when-clone | `delegate/ts-cls-sasm-sgb-fetch-upstream-ref-stale-when-clone/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-sgb-fetch-upstream-ref-stale-when-clone executor=mac-mini reason=retry cap: 3 rounds ran but gave a wrong or failed result; this task has done-criteria=5 expected-output-lines=16; hint: one behavior per task; add the failure reason to task.md, rewrite or split the task a） |

## State Tracker

- 流程：`/project-run`；Contract GREEN 已 commit（5a750c0 起，修訂至 f6eea33）；已轉資料夾 item（323d0ac）；Contract 審查 PASS（新週期第 1 輪三題全是，見 `## Contract review log`）；基準線已記（下一列）；`execute-division` 的 Reuse／Plan／Divide 已記在 `## Execute-division 紀錄`；上游基準 sha `22870c6567df7a38261b2d9375234d2173fa56cf`。
- 目前步驟：b1、b2、b3 COMPLETE，下一步：標準 10-16 的總檢查前驗證（回歸、真實遠端唯讀驗證、不碰範圍），再 /gate-qa。
- Branch 表：b1-backend-real-tip COMPLETE（機器紀錄 `b1-context-complete.record.json`，execution_id exec-20261028-sgb-real-upstream-tip，83 items 全 GREEN，audit 行已寫入）；b2-wrapper-base-real-tip COMPLETE（機器紀錄 `b2-context-complete.record.json`，execution_id exec-20261028-sgb-real-upstream-tip-b2，51 items 全 GREEN，audit 行已寫入）；b3-docs-versions COMPLETE（機器紀錄 `b3-context-complete.record.json`，execution_id exec-20261028-sgb-real-upstream-tip-b3，83 items 全 GREEN，audit 行已寫入）。
- 2026-10-28 基準線（Contract commit 之後、第一個 branch 之前）：backend `tests/run-offline.ps1` -> `OFFLINE-TESTS: run=21 green=21 red=0 skipped-live=13`、`OFFLINE-TESTS-EXIT: 0`；backend `run-self-tests.ps1` -> `SELF-TESTS: run=24 green=24 red=0`、`SELF-TESTS-EXIT: 0`；`check-sgb-spec.ps1 -SpecPath Synology-git-backend-SPEC.md` -> `SUMMARY mismatches=0`；wrapper `run-self-tests.ps1` -> `SELF-TESTS: run=14 green=8 red=6`、`SELF-TESTS-EXIT: 1`（原本就紅，不是本次造成：nas-leg-msys-warning、ps1-ascii-and-portability、readme-shared-config-backend-transport、skill-md-seven-classifications、synology-git-backend-invariants-reverified 等是 runner 的 lint 擋「讀 repo 外路徑／原始碼含 SSH、git fetch 字樣」，另開 todo、不擋 COMPLETE；本次在 wrapper 新增的測試要通過這個 lint，所以不讀 repo 外路徑、原始碼不寫 ssh／git fetch 字樣）。
- 本地佇列：已回收 0、待回收 0、BLOCKED 1、取消 0；已交接（`/local-item --handoff`），之後由 `/project-run` 自己做這些工作。
- 另開 todo：`items/todo-synology-agent-script-self-tests-lint-reds-20261028.md`（wrapper 6 項原本就紅）。

## 合併（2026-10-27，/auto-project-run 第 14 輪步驟 3）

併入 [merged-backend-fetch-upstream-ref-and-merge-ff-miss-published-commit-20261027.md](../archive/merged-backend-fetch-upstream-ref-and-merge-ff-miss-published-commit-20261027.md)：同一個機制缺口（fetch-upstream-ref 從落後的 NAS 主工作樹取 upstream，與 verify-published 結論矛盾）在 agent-framework 再次出現。併入項多出一條要處理的內容：

- `merge-ff` 不能快轉、或實際沒移動本機分支時要失敗；以本機 `git rev-parse` 實測判定，不以輸出文字判定（該次輸出 `OK merge-ff: master is now at 7583d76…`，本機仍停在 `33f9de5`、ahead 1 behind 6）。

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-sgb-fetch-upstream-ref-stale-when-clone-origin-is-nas-main-tree-20261025.md | simply-1 | no | evidence: item:17-21; items/todo-backend-fetch-upstream-ref-and-merge-ff-miss-published-commit-20261027.md:14 | deviation: This is the same fetch-upstream-ref vs verify-published mismatch, from the same lagging-origin cause, that the 2026-10-27 item already tracks, so merging the two replaces this one.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

本輪步驟 3 已把該重疊 item 併入本項（見上方「合併」段），重疊部分已處理。

## 再現（2026-10-27，/project-run 處理 todo-sgb-publish-contract-spec-20261020）

- 現場：`fetch-upstream-ref` 回報上游是 `20f141e`，`read -Ref origin/master` 讀到的上游實為 `3ba0760`（使用者在派工時指出）。
- 同一輪對 agent-space-rumi 實測：`read -Ref origin/master` 的 `ref-commit` 是 `750dbd68`，NAS 主工作樹 HEAD 卻停在 `3ba0760`；直接 `write-commit` 被 baseline 守衛拒絕（baseline 是上游的 b5bdd2a1…、NAS 樹檔案是 63478b82…）。用現成的 `merge-ff -BranchName origin/master`（`Updating 3ba0760..750dbd6`）快轉主工作樹後，不帶強制旗標即發布成功（`750dbd6..0bbcf63`）。
- 結論：同一機制缺口，三種「上游」說法（clone 的 origin＝落後的 NAS 主工作樹、`read -Ref`／`verify-published` 問的真上游、NAS 主工作樹本身）會各給不同 sha；發布時 `-BaseCommit` 一律取 `read -Ref` 印出的 `ref-commit`，且主工作樹落後時先 `merge-ff`。機制修法仍是上面「方向」1～3，不另開 item。

## Execute-division 紀錄

**Reuse 判斷（2026-10-28）**：重用並延伸既有資產，不建新資產、不新增 action。候選：`skill/synology-git-backend`（`upstream-baseline.ps1` 已有 `Get-UpstreamTip`／`Test-CommitPublished` 與固定字串，`nas-rev-sync` 已回 `upstream_sha`，`Invoke-FetchUpstreamRef` 與 `merge-ff` 已存在）、`skill/synology-agent-script`（`Get-NasLeg` 已呼叫 `nas-rev-sync`）。保留理由：缺的只是「真 tip 的比對」這一步，缺口小於新資產成本（Contract 標準 11）。

**Plan 與設計決定**：
- 真 tip 一律取 NAS 端讀法（`nas-rev-sync` 的 `upstream_sha`／與 `verify-published` 相同的讀法），本機 fetch 到的 sha 與它比：相等 -> OK；本機 tip 是真 tip 的祖先（落後）-> `MAIN TREE LAGS UPSTREAM` 並刪掉私有 ref；本機 tip 領先 -> `NOT PUSHED TO UPSTREAM`；取不到 -> fail closed「上游無法驗證」。
- 只有當 clone 的 origin 指向設定中的 NAS 主機／埠／主工作樹路徑時才做 NAS 端比對；其他 origin 維持 v2.22.1 本機專用行為（不讀 identity、不取鎖）。
- `merge-ff` 在 `--ff-only` 後 `rev-parse HEAD`，不等於目標 sha 就失敗；成功訊息明說快轉的是 NAS 主工作樹、本機 clone 需 `git fetch origin`。

**Branch 切分**（序列執行）：
- b1-backend-real-tip：`upstream-baseline.ps1`／`synology-git-backend.ps1` 的 `fetch-upstream-ref` 真 tip 判定與 `merge-ff` HEAD 核對 + `tests/self` 案例（標準 1–6，含再現案例、非 NAS origin 不變）。
- b2-wrapper-base-real-tip：`synology-agent-script.ps1` 的 `git-sync-upload-ahead` 以 `nas-rev-sync` 的 `upstream_sha` 為 `-BaseCommit`（標準 7）。
- b3-docs-versions：兩資產 SKILL／README、版本號、`docs-real-upstream-tip.ps1`／`version-above-baseline.ps1`（標準 8、9）。
- 標準 10–16 在總檢查前跑（回歸、真實遠端唯讀驗證、不碰範圍、衝突紀錄）。

**SPEC／TARGET 衝突紀錄（標準 14）**：目前讀到的 SPEC／TARGET 與本 item 舊描述無衝突。

## Session Log

- 2026-10-28 collect ts-cls-sasm-sgb-fetch-upstream-ref-stale-when-clone BLOCKED secs=183 model=ollama/qwen3.5-9b-16k J=0
- PROJECT-RUN-MARK: resume at=2026-10-28T12:07:51+08:00

## Contract review log

Dispatch issued for round 1.

### Contract review round 1

```text
contract-review-1 | yes | evidence: item.md `## Contract` correspondence table, rows U1..U11 (U5 and U8 are marked out of scope with reasons; the others point to criteria 1 to 16) | deviation:
contract-review-2 | no | evidence: item.md `## Contract` acceptance criteria 6 and 11 | deviation: Criterion 6 ends with a grep clause that names no pattern, file or scope, so two reviewers could run different greps and get different answers. Criterion 11 says the unsourced limits are handled but does not say which limit that is; the simplify-check section cites only item lines 17-21.
contract-review-3 | yes | evidence: item.md `## Contract` criteria 1-16 (each states an evidence location and a pass condition) | deviation:
```

Verdict: CONTINUE (round 1, no on question 2)
Script output (exit 1): CONTINUE: round 1, no on question 2; amend the Contract (SKILL section 15 point 6), run check-contract-ready.ps1, commit, then -Dispatch for a new fresh reviewer

Dispatch issued for round 2.

Dispatch issued for round 2.

### Contract review round 2

```text
contract-review-1 | yes | evidence: item.md `## Contract` correspondence table rows U1..U11 (U5 and U8 out of scope with reasons; the others point to criteria 1 to 16), plus I1..I3, M1 and S1 | deviation:
contract-review-2 | no | evidence: item.md `## Contract` acceptance criteria 8 and 9 | deviation: Criterion 8's grep clause does not name the exact old text that must not be found. Criterion 9 names no test file for the version consistency and ties the greater-than version check to check-sgb-spec.ps1 output, which does not decide greater-than.
contract-review-3 | yes | evidence: item.md `## Contract` criteria 1-16 | deviation:
```

Verdict: STOP (round 2, no on question 2; (a) the no count (1) is not lower than the previous round's (1))
Script output (exit 4): STOP: round 2, no on question 2; (a) the no count (1) is not lower than the previous round's (1); write the handoff record (SKILL section 16); do not judge this rule not applicable and do not dispatch another round

Takeover cycle 1 started.

Dispatch issued for round 1.

Dispatch issued for round 1.

### Contract review round 1

```text
contract-review-1 | yes | evidence: item.md `## Contract` correspondence table rows U1..U11 (U5 and U8 out of scope with reasons; every other row points to criteria 1-16), plus rows I1..I3, M1 and S1 | deviation:
contract-review-2 | yes | evidence: item.md `## Contract` criteria 1-16; each is decided by a named test PASS, a script exit code (criteria 5, 8, 9, 10), or a git diff, git log or output comparison naming its evidence location; no criterion makes the reviewer read a count from output | deviation:
contract-review-3 | yes | evidence: item.md `## Contract` criteria 11-14, 16 (judgment) and 15 (git log order); each names where to look and what counts as yes | deviation:
```

Verdict: PASS (round 1, all three questions yes)
Script output (exit 0): PASS: round 1, all three questions yes; the Contract is fixed for the run
- 2026-10-28 b1-backend-real-tip COMPLETE：execute-item 機器 COMPLETE 紀錄 = `b1-context-complete.record.json`（status COMPLETE、items=83、user_prompt_hash=413081f6）；新測試 fetch-upstream-ref-real-tip／merge-ff-head-verified 先 RED（EXIT=1）再 GREEN；backend run-self-tests run=26 green=26 red=0、SELF-TESTS-EXIT: 0；run-offline OFFLINE-TESTS-EXIT: 0；ValidateSet／mutatingActions 差異 0 行。
- 2026-10-28 b2-wrapper-base-real-tip COMPLETE：execute-item 機器 COMPLETE 紀錄 = `b2-context-complete.record.json`（status COMPLETE、items=51、user_prompt_hash=0a2aff39）；新測試 tests/self/upload-base-real-tip.ps1 先 RED（EXIT=1）再 GREEN；stub 案例 main-tree-lags-upstream-refused 與既有 base-commit-forwarded、diverged-refused、fetch-failed-refused、force-forwarded 全過；upload-guard-wrapper-base-commit PASS。
- 2026-10-28 b3-docs-versions COMPLETE：execute-item 機器 COMPLETE 紀錄 = `b3-context-complete.record.json`（status COMPLETE、items=83、user_prompt_hash=e9eb1fec）；新測試 tests/self/docs-real-upstream-tip.ps1 與 tests/self/version-above-baseline.ps1 先 RED（EXIT=1）再 GREEN；backend 2.25.0、wrapper 1.3.9（header／describe／SKILL frontmatter 一致）；backend SKILL／README 與 wrapper SKILL 寫明真上游 tip、MAIN TREE LAGS UPSTREAM、補救 merge-ff -BranchName origin/<branch>；script-version-v1-3-8.ps1 改為跟隨 header 版本（至少 1.3.8）。
