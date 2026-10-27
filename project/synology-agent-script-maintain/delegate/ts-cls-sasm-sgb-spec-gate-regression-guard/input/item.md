---
status: todo
original_date: 2026-10-21
source: /auto-project-run 2026-10-21（對 backend v2.19.0 實跑 /sgb-spec-gate）
spec: ../Synology-git-backend-SPEC.md
---

# backend 修改沒有強制跑 /sgb-spec-gate，且 gate 看不出「新增的違規」

## 觀察到的現象

- `/sgb-spec-gate` 建好後（`3d948d0`），另一 session 發布 backend v2.19.0（`ba39c05`，新增 mutating action `merge-ff`），commit 訊息與 item 都沒有 gate 實跑紀錄。
- 2026-10-21 本輪離線實跑（BaseRef `cd20f30`，執行前後 `git status --porcelain` 相同）：`SUMMARY mismatches=21`，與 v2.18.1 基準**同數**。新 action 的違規被併進既有行：`C03-dryrun` 清單多了 `merge-ff`、`C13-test-markers` 多了 `merge-ff.tests.ps1`、`C09-action-count` 變 25；新增違規不會讓計數增加。
- 同類先例：`rebase-continue`（v2.18.0）也是在沒有 gate 的情況下加入（見 [[todo-sgb-spec-gate-20261020]]「觀察到的現象」）。

## 機制缺口

1. backend 的修改流程（README／SKILL／版本規則）沒有要求每次升版跑 gate。
2. gate 以檢查類別彙總，只回 exit 0／1；在主 item 修完之前恆為 1，「比基準更糟」與「維持基準」分不出來。

## 讓問題不再出現的方向（待 Plan 決定，不在本項先定案）

- gate 加基準比對（例如 `-BaselineFile`，逐 action／逐檔比對），新出現的違規回不同 exit code 或單獨列 `NEW`；基準檔隨主 item 修正逐步縮小（紅燈只減不增）。
- backend 升版規則（`check-version-and-publish-scope` 或 SKILL 的版本規則）要求附 gate 實跑且無 `NEW`。
- 與 [[todo-sgb-publish-contract-spec-20261020]] 的關係：主 item 修完後 gate 會轉 exit 0，那時本項第 2 點自然消失，第 1 點仍需要；若主 item Plan 已涵蓋則在此追記後封存。

## Contract

來源：2026-10-21 `/project-run` 派工原文（逐字見對照表）＋本 item 前文＋核心文件 `../Synology-git-backend-SPEC.md`、`../STATE.md`。範圍判定：既有專案 `synology-agent-script-maintain`，one-shot；Tier 1（共用治理資產 `skill/synology-git-backend`，只動 gate 腳本、其測試、SKILL／README／USER-PROMPT、command、tests/self 一支新測試、基準檔）。起點 commit：`81d7edb`（本機 clone HEAD，工作樹有他 session 的 WIP，本項只動並只 commit 自己的檔案）。

**要處理的機制（不是 21 條違規本身）**：gate 以「檢查類別」彙總違規，新增違規（例如新 action 未讀 `$DryRun`）併進既有行、不增加計數，所以「比基準更糟」與「維持基準」分不出來；且沒有任何流程在 backend 改動時強制跑 gate。本項讓 gate 能逐 subject 比對基準（只減不增），並把「無新增違規」接進既有的強制檢查路徑（`run-self-tests.ps1`，project-run 總檢查的覆蓋底線）。本項不修 backend 本體、不修那 21 條違規。

**目標與產出**：(1) `check-sgb-spec.ps1` 新增 `SUBJECT` 輸出與 `-BaselineFile` 比對（NEW／STALE、新 exit code）；(2) 基準檔 `tests/spec-gate/baseline-subjects.txt`；(3) fixture 測試擴充；(4) `tests/self/synology-git-backend-spec-gate-no-new.ps1`；(5) SKILL／README／USER-PROMPT／command 文件與部署副本；(6) 本 item 內的 Baseline、RED／GREEN 證據、`## Gate baseline run`。

**驗收標準（Acceptance Criteria）**：

1. 【SUBJECT 行】gate 對每一條 `MISMATCH` 另印至少一行 `SUBJECT <check-id> <subject>`（同 check-id）；subject 是穩定鍵：逐 action 名、逐欄位名、逐 status 值、逐檔名、逐程式行「去頭尾空白後的文字（相同文字依序加 `#n`）」而非行號，其餘檢查用固定單一字串。未帶 `-BaselineFile` 時，原有 `MISMATCH`／`INFO`／`OK` 行與 exit 0／1／2 語意不變。證據：`check-sgb-spec.tests.ps1` 的「每個 MISMATCH 都有同 check-id 的 SUBJECT 行、SUBJECT 為 ASCII、未帶 `-BaselineFile` 時無 NEW／STALE 且 exit 不變」案例；各種 subject 鍵的形式由對現行 backend 的實跑輸出（本 item 資料夾 `gate-baseline-run.txt`，見 `## Gate baseline run`）判定：逐 action 名（C03）、逐欄位名（C04-result-fields）、逐 status 值（C04-statuses）、逐檔名（C13）、逐程式行文字與 `#2`（C05／C14），每條 MISMATCH 都有同 check-id 的 SUBJECT 行。
2. 【基準比對】`-BaselineFile <path>`（每行 `<check-id> <subject>`，空行與 `#` 開頭行忽略）：本次有、基準無的 subject 印 `NEW <check-id> <subject>`；基準有、本次已無的 subject 印 `STALE <check-id> <subject>`。exit code：有任何 NEW＝3；無 NEW 有 STALE＝4；無 NEW 無 STALE 但 MISMATCH 仍在＝1；無 MISMATCH 且基準無 STALE＝0；基準檔不存在或讀不到＝2。證據：fixture 測試案例的 exit code 斷言。
3. 【基準檔與現況一致】`tests/spec-gate/baseline-subjects.txt` 存在、純 ASCII，內容等於 gate 對本項動手時的 backend（v2.19.0，`## Baseline` 記錄）的 SUBJECT 集合；`check-sgb-spec.ps1 -SpecPath <SPEC> -BaselineFile tests/spec-gate/baseline-subjects.txt` 對該 v2.19.0 backend 的輸出不含 `NEW` 與 `STALE` 行且 exit 1。本項動手之後 origin 他 session 帶進的新違規（v2.20.0 的 `read-ref.tests.ps1`）本來就該被此機制以 `NEW` 指名，不算本項退步，但須同時滿足：gate 帶基準檔對最新樹的輸出只有那些 `NEW` 行、STALE 為零、其餘 subject 逐一對得上基準，且每個 NEW 都已立項。證據：本 item `## Gate baseline run` 內 v2.19.0 的完整輸出與 exit code；`## 總檢查前的記錄` 內最新樹的 gate 輸出與已立項連結。
4. 【fixture 證明且先見 RED】`check-sgb-spec.tests.ps1` 新增並通過這些案例，且每個案例在實作前先見到失敗（RED）：(a) 在合規 fixture 加一個未讀 `$DryRun` 的新 mutating action，用「加之前」產生的基準比對，得 `NEW C03-dryrun <該 action>` 且 exit 3（對應本 item 的 merge-ff 情境）；(b) 加一個沒有 `# Mode:`／`# SPEC-8.` 標記的新測試檔，得該檔名的 NEW 且 exit 3；(c) 修掉基準內的一項違規，得 STALE 且 exit 4；(d) 不改動時 exit 1 且無 NEW／STALE；(e) 基準檔不存在 exit 2；(f) 不帶 `-BaselineFile` 時行為與 exit code 與舊版相同；(g) 把含違規的程式行往下位移（前面插空行），不產生 NEW 或 STALE；(h) 合規 fixture 搭配只含註解與空白行的空基準檔，無 MISMATCH、NEW、STALE 且 exit 0（準則 2 的 exit 0 分支與空白行／註解行忽略）；(i) NEW 與 STALE 同時存在，兩種行都印且 exit 3；(j) 已提交的 `baseline-subjects.txt` 為純 ASCII（準則 3）。證據：本 item `## RED-GREEN 證據` 的實作前失敗輸出與實作後 `SPEC-GATE-TESTS: ... red=0` 輸出；舊有案例全數仍 GREEN。
5. 【強制路徑】新增 `tests/self/synology-git-backend-spec-gate-no-new.ps1`：用 asset 內的 gate 腳本與已提交的基準檔對 asset 本身實跑，gate exit code 不是 0 或 1（即 NEW、STALE 或用法錯誤）時以非 0 結束，否則 0；來源不含 `run-self-tests.ps1` 判為網路指令的字串（不使 `run-self-tests.ps1` 把它判 RED 而不執行）；不改動 asset 目錄內任何檔案。實作前（基準檔不存在時）它是 RED，實作後在 v2.19.0 backend 上 GREEN；之後樹裡出現基準沒有的 NEW 違規時它轉 RED 並在失敗行指名該 NEW（這正是設計）。證據：`run-self-tests.ps1 -AssetPath skill/synology-git-backend` 的逐測試輸出；實作前 RED 行；v2.19.0 樹上該測試 GREEN 行（b2 w1／w3 記錄）；最新樹上它若 RED，失敗行須指名的 NEW 與 gate 輸出一致。
6. 【既有自測不變差】`run-self-tests.ps1 -AssetPath skill/synology-git-backend` 的結果：Baseline 記錄（`## Baseline`）中 GREEN 的測試全部仍 GREEN、新增的 `synology-git-backend-spec-gate-no-new` 在 v2.19.0 樹上 GREEN、RED 的測試名稱集合與 `## Baseline` 記錄的 RED 集合完全相同（基準既有 RED 已另立 [[todo-sgb-selftest-baseline-red-20261021]]，本項不修）；對含 origin v2.20.0 的最新樹，RED 集合只可多出 `synology-git-backend-spec-gate-no-new` 一個（原因為 criterion 3 所述、已立項的 NEW），其餘不變、Baseline 的 GREEN 仍 GREEN。證據：`## Baseline`（RED 名稱清單）；v2.19.0 樹：item 資料夾 `b2-w3-green.txt`（六行 GREEN 含 `synology-git-backend-spec-gate-no-new.ps1`、`SELF-TESTS: run=21 green=6 red=15`，及比對行 `OK red set equals baseline (15)`，RED 名稱集合是否相同以該比對行為準）；最新樹：`## 總檢查前的記錄` 的 run-self-tests 輸出（含逐行 `GREEN|RED <test>.ps1`）。
7. 【文件】`skill/synology-git-backend/SKILL.md` 的 `## SPEC gate (/sgb-spec-gate)` 節寫明：基準模式與四個 exit code、NEW／STALE 意義、基準檔路徑、「任何對 `synology-git-backend.ps1` 的修改在發布前須對基準檔跑 gate，不得有 NEW 或 STALE，違規修掉時同步縮減基準檔（只減不增）」、此規則由 tests/self 該測試經 `run-self-tests.ps1` 強制；sgb-1..9 題目編號不變且 sgb-1 仍是 gate exit 0；SKILL 純 ASCII。`README.md` 新增一條目標 bullet，該 bullet 文字同時含字串 `-BaselineFile` 與 `baseline-subjects.txt`（有＝yes，grep 可判）；`USER-PROMPT.md` 附加本次使用者原話（yes 條件：Contract 對照表 R1 到 R9 每列的逐字句子都出現在該檔，grep 可判）；`commands/sgb-spec-gate.md` 說明 `-BaselineFile` 用法；部署副本 `~/.claude/commands/sgb-spec-gate.md` 與來源 byte-equal。證據：`grep` 輸出、gate 的 C15／C16 各行為 OK、兩檔 SHA256 相同。
8. 【離線且不污染】gate 與測試離線（「離線」＝來源不會執行 ssh／scp／curl／git 遠端指令；字串只出現在比對用的正規式或 fixture 檔內容中、從不被執行，不算；fixture 只用 temp 目錄與本機 git。yes 條件：`check-sgb-spec.tests.ps1` 的案例 `GREEN gate source has no network...` 與 `GREEN gate leaves the inspected tree unchanged` 皆 GREEN，且 `tests/self/synology-git-backend-spec-gate-no-new.ps1` 在 `run-self-tests.ps1` 中 GREEN〔v2.19.0 樹：`b2-w3-green.txt` 該行 GREEN；含 origin v2.20.0 的最新樹：該測試可因準則 3 所述、已立項的 NEW 而 RED，只要其 RED 原因行是 `NEW C13-test-markers ...` 而不是網路字串或逾時；該 runner 對含網路字串的來源判 RED 並附原因〕，輸出見 `tests-green-run.txt`、`b2-w3-green.txt` 與 `## 總檢查前的記錄` 的 run-self-tests 輸出）；在其他 session 可能同時改工作樹的情況下，判定範圍只取本次連續執行的前後：執行 gate 與兩套測試（`tests/self/synology-git-backend-spec-gate-no-new.ps1`、`check-sgb-spec.tests.ps1`）（中間不做任何編輯）前後，`git status --porcelain -- skill/synology-git-backend` 的輸出相同。證據：前後兩份 `git status --porcelain` 輸出逐字記於本 item `## 總檢查前的記錄` 的「不污染前後比對」小節，且其 diff 為空（該小節在總檢查前寫入）。
9. 【不碰的範圍】`synology-git-backend.ps1`、`native-publish-verify.ps1`、`hooks/`、呼叫端、`agent-framework`／`agent-knowledge`／`agent-workspace` 三個 repo、allow rule 皆無變更；只 commit 本項自己動過的檔案（工作樹他 session 的 WIP 不入 commit）。證據（三項皆 yes 才算成立）：(i) 「本項各 commit」＝發布後出現在 `origin/master`（本機 clone `~/.claude/agent-space-rumi` 先 `git fetch`，在其上執行 `git show`；因本機 clone 與 origin 曾分岔，本機未發布的 commit 不計，hash 以 origin 上者為準）的本項 commit，其 hash 記於 Session Log（`### ... 發布` 各行，含資料夾轉換 commit 582736a），`git show --name-only <hash>` 的檔案清單只含 `skill/synology-git-backend/` 下的 `tests/`、`SKILL.md`、`README.md`、`USER-PROMPT.md`、`commands/sgb-spec-gate.md`、本專案 `items/` 下的本項與其衍生 item、`STATE.md`、`archive/`，不含 `synology-git-backend.ps1`、`native-publish-verify.ps1`、`hooks/` 與 agent-space-rumi 內其他 skill 目錄（即呼叫端）；Session Log 沒有對三個他 repo 的寫入類指令（寫入類＝對該 repo 路徑的 ssh／scp／git commit／git push／sync／publish）；(ii) allow rule 檔 `~/.claude/settings.json` 與 `~/.claude/settings.local.json`（不存在則記「不存在」）的 SHA256 在 `## Baseline` 記一次，總檢查時重算相同；(iii) 核心文件與相關 item 未被本項改寫：(i) 所列本項各 commit 的 `git show --name-only <hash>` 檔案清單不含 `project/synology-agent-script-maintain/Synology-git-backend-SPEC.md`、`items/todo-sgb-spec-gate-20261020/`、`items/todo-sgb-publish-contract-spec-20261020.md`（以本項自己的 commit 為準，不以對 81d7edb 的整體 diff 為準，因他 session 的提交會使整體 diff 非空）；STATE.md 在本項各 commit 中只出現於兩處：(1) 資料夾轉換 commit（project-run §12，只把本項的連結改指向 `items/todo-<slug>/item.md`），(2) closeout 的那一個 commit（只含移動本項列與新增 `todo-sgb-read-ref-test-spec-markers-20261021` 一列）；兩個 commit 的 `git show` 對 STATE.md 的變動都只含上述內容。本項只建機制（gate 基準模式、強制測試、文件），不修 backend 的 21 個既有違規（它們留在基準檔，另案處理）：以 (i) 的 `synology-git-backend.ps1` 不在任何 commit 檔案清單為準。
10. 【既有 skill 規則仍成立】`synology-git-backend` 的 `SKILL.md`／`README.md` 既有規則在變更後仍成立：`tests/check-version-and-publish-scope.tests.ps1`、`tests/check-asset-shape.tests.ps1` 結果各為首行 `[PASS]` 且 exit 0（yes 條件，直接以輸出判定，不另引 Baseline 記錄）；SKILL.md 的 SPEC gate 節對 gate 回答格式只引用 `[[gate]]`、不自行定義 yes／no 格式（節內不出現另訂的回答格式字串，看該節全文，是＝yes）；asset 檔案形狀符合（`check-asset-shape.tests.ps1` 對 asset 的結果，exit 0＝yes）；`check-references.ps1` 對本項動過的路徑所列每個關聯檔，item 的 `## 總檢查前的記錄` 內各有一行「重讀、結論」（以 `check-references.ps1` 輸出的不重複檔案路徑計，每個路徑各一行、一行只含一個檔案路徑、不得合併多檔；缺一個路徑的行＝no）。證據：測試輸出、`check-references.ps1` 輸出、`## 總檢查前的記錄` 的逐檔結論行。
11. 【誠信與授權】寫檔只用 Edit／Write；不把強制旗標當解法；發布走 `synology-git-backend` 並顯式傳連線參數，未執行的驗證不描述成已通過；遇需授權事項不繞過 hook、不問使用者允許違規。證據：item Session Log 無繞過紀錄（yes 條件：Session Log 與各 branch log 中沒有任何一筆顯示使用強制旗標、繞過 hook、未附輸出就稱「通過」、用 Edit／Write 以外的方式寫 target 檔，或請使用者允許違規；「target 檔」＝本項產出或改動的 gate、測試、基準檔、`SKILL.md`、`README.md`、`USER-PROMPT.md`、`commands/sgb-spec-gate.md`；發布指令列一律出現 `synology-git-backend` 與顯式的 `-RemoteHost -Port -SshUser -SshKey -RemoteRoot`，各 `### ... 發布` 紀錄逐字附上該次完整指令列（缺指令列＝no）；已記錄並用 `git checkout` 還原的誤刪事故、只在暫存目錄產生的合併中間檔、把既有輸出檔原樣複製進 item 資料夾當證據，不算繞過；item.md／history.md 屬紀錄檔而非 target 檔，其寫入失誤逐筆記於 Session Log、內容經核對無誤者不算繞過）。
12. 【總檢查】新開、未參與的 `qa-coverage-verifier` 經 `[[gate]]` 逐條驗證本 Contract 全部標準並附 evidence；`check-references.ps1`、`check-state-items-consistency.ps1`、`check-gate-ready.ps1` 輸出記錄於 item。證據：總檢查前記錄於 item 的三支腳本輸出——`check-references.ps1`（命令與輸出，`## 總檢查前的記錄`）、`check-gate-ready.ps1`（exit 0，記於同節）、`check-state-items-consistency.ps1`（收尾前一次記於 `## 總檢查前的記錄` 的「consistency 收尾前」小節、收尾後一次記於 Session Log 的 `### ... closeout` 條目；yes 條件：本項造成的 ORPHANED／DANGLING 為零，`## Baseline` 已記的他 session 既有行不算）；總檢查本身 yes 的條件是 `[[gate]]` 的每一題都答 yes 並附 evidence 位置；該 agent 的派發紀錄（agent 名與時間，一行）於它回覆後寫入 Session Log 的 `### ... 總檢查` 條目。

**收尾後驗證（不列入總檢查）**：發布後遠端 `verify-published`／`log` 確認本項 commit 已在 NAS 並與 upstream 一致；`done-` 改名、STATE.md 列移到已完成、封存；收尾後再對 NAS 副本重跑一次 gate 加基準檔（exit 1、無 NEW／STALE）並把結果附記進 item。

**使用者原文對照表**：

| # | verbatim sentence | pointer |
|---|---|---|
| R1 | /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-spec-gate-regression-guard-20261021.md | 1 to 7 |
| R2 | 核心文件：/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/Synology-git-backend-SPEC.md、/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/STATE.md | 9, 10 |
| R3 | gate：/home/jenkins/agent-space-rumi/skill/synology-git-backend/tests/spec-gate/check-sgb-spec.ps1（目前對 v2.19.0 為 mismatches=21） | 3, 4 |
| R4 | 相關：/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-spec-gate-20261020/item.md、/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-publish-contract-spec-20261020.md | 9 |
| R5 | 記得我們的處理原則 | 11 |
| R6 | 而且我們要處理機制而不是直接處理問題 | 1 to 7, 9 |
| R7 | project-run 預期就是 agent 可以互相協助補足各自盲點 | 12 |
| R8 | 不需要使用者介入可以產出符合要求的成果 | 8, 11 |
| R9 | 不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩 | 6, 10 |

## Baseline

2026-10-21，Contract 修訂後、第一個 branch 前實跑（未改任何 target）。

