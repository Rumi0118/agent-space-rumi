# todo：execute-division build-execute-target.ps1 讀 STDIN JSON 遇 CJK 在 PowerShell 5.1 亂碼

來源：2026-10-07 `/close-check-rumi` 步驟 1（Intent 2，固定動作）。

## 現象
`build-execute-target.ps1` 從 STDIN 讀 JSON，Windows PowerShell 5.1 預設編碼會把 CJK 轉成亂碼，報「STDIN is not valid JSON」；使用者 prompt 含中文時必須手動改成純 ASCII payload 才能成功。

## 為什麼不是 LLM 工作
純編碼問題，修法固定：腳本讀 STDIN 時以 UTF-8 解碼（`[Console]::InputEncoding`／讀 raw bytes 再 `UTF8.GetString`），或提供 `-PayloadFile` 參數；不需判斷。

## 建議下一步
修腳本並加含 CJK payload 的回歸測試（先 RED 再 GREEN）。腳本屬 agent-framework 的 execute-division，修改走 `/asset-set` 流程。

---

## Tier 判定（2026-10-08，/project-run）

**Tier 1**。理由：目標 `execute-division`（`agent-framework/skills/execute-division/`）是共享治理資產，依使用者慣例走 `/asset-set` + `/execute-division`。選此項的依據：以 TARGET.md 為基準，修後每次 Tier 1 都不用再手動把中文 prompt 改成純 ASCII payload，且修法固定、改動很小。

## 現況確認（2026-10-08 實測）

`build-execute-target.ps1` 第 54 行為 `[Console]::In.ReadToEnd()`（依主控台碼頁解碼）。用 Bash `cat payload.json | powershell -File build-execute-target.ps1`（payload 含中文）實測：exit 2，`REFUSE: STDIN is not valid JSON`，內容已變 mojibake，與 item 描述一致。另補一個邊界：呼叫端若是 PowerShell 5.1 且以物件管線（`$str | powershell -File ...`）送字串，編碼由呼叫端的 `$OutputEncoding`（預設 ASCII）決定，中文在送出前就已變 `?`，被呼叫端無法修復；這類呼叫端需要 `-PayloadFile`。

## Contract

### Scope
只改 `agent-framework/skills/execute-division/` 下三處：`script/build-execute-target.ps1`、`tests/script/run-all.ps1`（加回歸案例）、`SKILL.md`（記錄 STDIN 為 UTF-8 與新參數，版本 0.5.0 → 0.5.1）。不改 `finalize-execute-target.ps1`、README、其他 skill；不改既有 STDIN JSON schema 與 fail-closed 行為。

### 驗收標準
  1. STDIN 以 UTF-8 位元組解碼，與主控台碼頁無關：以 UTF-8 位元組送入含中文的 payload，exit 0，產出的 execute-target JSON 中 `user_prompt`、branch `title`／`scope` 與原文逐字相同。
  2. STDIN 若帶 UTF-8 BOM 也能解析（BOM 被去除，不造成 JSON 錯誤）。
  3. 新增選用參數 `-PayloadFile <path>`：從檔案以 UTF-8 讀 payload（含 BOM 亦可），行為與 STDIN 路徑相同；檔案不存在或為空 → fail-closed（exit 2、不寫 execute-target）；未給 `-PayloadFile` 時沿用既有 STDIN 路徑；同時給 `-PayloadFile` 與 STDIN 時以檔案為準、忽略 STDIN。
  4. 既有 7 個案例（golden-path 與 6 個 refuse）全數維持 GREEN，fail-closed 行為（exit 2、不寫檔）不變。
  5. 新增回歸案例先 RED 再 GREEN：對修改前的腳本，中文 STDIN 案例與 `-PayloadFile` 案例必須 RED（證明有鑑別力）；修改後 GREEN。回歸套件 `run-all.ps1` 全綠。
  6. `SKILL.md` 的 Divide 節載明：STDIN 一律當 UTF-8 解碼、`-PayloadFile` 是 PowerShell 呼叫端的建議做法、兩者同給時以檔案為準；版本 0.5.1；`tests/self/` 既有檢查在改動前後失敗清單無新增（基準於 Execute 前先量）。
  7. 變更範圍只含 Scope 列的三個檔案（以 `git diff --stat` 為證）；`/project-run` §3 關聯檢查（`check-references.ps1`）已執行並逐一確認。
  8. 收尾：item 搬 archive、STATE.md 改列已完成、`check-state-items-consistency.ps1` exit 0；兩個 repo（agent-framework、agent-space-rumi）各自 commit；push 到 NAS 不在本 Contract 驗收內，QA 通過後另向使用者確認。

### 發布
「發布」在本項只指各 repo 本機 commit；push 屬對外動作，QA 通過後另向使用者確認，確認前不 push。

## Plan

### Reuse 決定（execute-division）
- 重用既有 `script/build-execute-target.ps1` 與 `tests/script/run-all.ps1`，原地最小修改；不新建 script。
- 跳過的候選：改在呼叫端（Bash／PowerShell）想辦法轉碼——每個呼叫端都要記得，且 PS 5.1 物件管線在送出前就已破壞中文，無法在被呼叫端修復；固定在腳本內處理才是單一修法。

### 設計
1. STDIN：改用 `[Console]::OpenStandardInput()` 讀全部位元組，以 `UTF8Encoding($false)` 解碼，並去除開頭 UTF-8 BOM（`EF BB BF`）。不再用 `[Console]::In.ReadToEnd()`。
2. 新增 `-PayloadFile <path>` 參數：給了就從該檔以相同函式解碼，不讀 STDIN；路徑不存在或內容空白 → `Fail`（exit 2）。未給時走 STDIN，既有行為不變。
3. 解碼後的後續驗證、輸出與錯誤訊息格式不動。
4. `SKILL.md`：Divide 第 2 步註明 STDIN 為 UTF-8（含／不含 BOM 皆可）、PowerShell 呼叫端建議用 `-PayloadFile`；frontmatter `version` 0.5.0 → 0.5.1。

### 驗證方法
在 `tests/script/run-all.ps1` 新增案例；輸入一律以位元組送入以繞過 PS 5.1 的 `$OutputEncoding`（用 `System.Diagnostics.Process` 直接寫入子行程 stdin 的 UTF-8 位元組，不經 PowerShell 物件管線）：
- `cjk-stdin`：payload 含中文、雙引號、換行、補充平面字元（emoji）；頂層 `user_prompt`、branch `title`／`scope`／branch 層 `user_prompt` 全部在輸出 JSON 逐字相同，`*-prompt-snapshot.txt` 與頂層 `user_prompt` 逐字相同。
- `bom-stdin`：**純 ASCII** payload 前面加 BOM，exit 0（用 ASCII 才能單獨鑑別 BOM；對舊腳本須 RED，因為 BOM 位元組會變成 JSON 開頭的雜訊）。
- `payload-file-cjk`：同一 payload 寫檔（含與不含 BOM 各一）以 `-PayloadFile` 傳入，exit 0 且內容相同。
- `payload-file-missing`、`payload-file-empty`、`payload-file-whitespace`（只有空白字元）、`payload-file-invalid-json`：exit 2 且不寫 execute-target（`Assert-NoFile`）。
- `payload-file-wins`：同時給 `-PayloadFile`（有效 payload）與 STDIN（亂碼／不同 payload），結果以檔案為準。
- 位元組輸入 helper：以 `System.Diagnostics.Process` 啟動 `powershell -File`，`RedirectStandardInput/Output/Error`，把 UTF-8 位元組寫進 `StandardInput.BaseStream`，並分別擷取 stdout（保留 `target-*.json` 路徑行供既有 postCheck 使用）與 stderr、exit code；既有 7 案例改走此 helper。證明不變：改前先跑原版 `run-all.ps1` 得 7 GREEN / 0 RED，改後 helper 版對**舊腳本**跑既有 7 案例仍 7 GREEN（只有新案例 RED），兩次結果記入 item。
- 測試檔編碼：`run-all.ps1` 必須維持 UTF-8 BOM（位元組檢查 `EF BB BF`），且新案例的中文／emoji 一律以 `[char]0x....`／`[char]::ConvertFromUtf32` 組出，不放 CJK 字面，避免檔案編碼被改壞時測試失去鑑別力；分支 1 與 3 各做一次 BOM 位元組檢查。
- 鑑別力：先把新案例對「修改前的腳本」（`git show HEAD:...` 暫存副本，以 `-Script` 參數指定）跑一次，`cjk-stdin`、`payload-file-*` 必須 RED；修改後全 GREEN。

### 分支
| order | branch_id | 內容 | depends_on | 對應 AC |
|---|---|---|---|---|
| 0 | baseline | 改動前量 `tests/self/` 全部檢查與 `tests/script/run-all.ps1` 的失敗清單，存到 execution 外的暫存檔；記錄 agent-framework HEAD 作為 AC-7 base（`skills/execute-division` 是 junction，實體在 agent-framework repo）（不改任何檔）。失敗清單格式：每行 `<檔名>	<exit code>`、依檔名排序的文字檔；每個失敗項再重跑一次，兩次結果不同者標記為不穩定並排除比對，記入 item | — | 4, 6, 7 |
| 1 | red-tests | 在 `run-all.ps1` 新增上述案例，對修改前的腳本 RED（`cjk-stdin`、`bom-stdin`、`payload-file-*`），既有 7 案例仍 GREEN | baseline | 1, 2, 3, 5 |
| 2 | fix-script | 修改 `build-execute-target.ps1` 使全部案例 GREEN；新案例 `payload-file-missing`／`payload-file-empty` 與既有 refuse 案例確認 fail-closed 不變 | red-tests | 1, 2, 3, 4, 5 |
| 3 | skill-doc | 更新 `SKILL.md`（`version` 與 Divide 說明）；跑 `tests/self/` 比對基準；文字檢查：`SKILL.md` 含 `version: 0.5.1`、UTF-8 解碼說明、`-PayloadFile` 建議三項（逐項 grep 並記錄）；跑 `check-references.ps1`，逐一列出其回報的關聯檔並確認語意仍成立，記入 item；在 agent-framework repo 以分支 0 記錄的 HEAD 為 base 跑 `git diff --stat <base>` 與 `git status --porcelain`，只能出現三個檔案；兩個 repo 各自 commit | fix-script | 6, 7 |

AC-8 屬 project-run 收尾，不另立分支：搬 archive、STATE.md 改列、`check-state-items-consistency.ps1` exit 0、兩個 repo 各自 commit（不 push）。

STDIN 若帶 UTF-8 BOM 也能解析（對應 AC-2，由 `bom-stdin` 驗）；既有 7 個案例（golden-path 與 6 個 refuse）維持 GREEN（對應 AC-4，由分支 2 驗）。

### Plan QA Gate 第 2 輪補充

- RED 鑑別力：子行程可能是 UTF-8 碼頁，使 `Console.In` 不出錯。helper 啟動子行程前以 `chcp 950` 包裝（`cmd /c chcp 950 >nul & powershell -File ...`）使輸入碼頁為非 UTF-8，且 RED 證據記錄子行程 `[Console]::InputEncoding.CodePage`。若無法造成非 UTF-8，改以明確標示「對舊腳本無鑑別力」並回報，不得宣稱 RED。
- `-PayloadFile` 與 STDIN 同時給時以檔案為準：寫進腳本 `.PARAMETER` 說明與 SKILL.md。
- 腳本自身說明（屬分支 2）：`.EXAMPLE` 改為安全寫法（`-PayloadFile` 或 UTF-8 位元組 STDIN），補 `-PayloadFile` 的 `.PARAMETER`。
- Completion 規則：USER-PROMPT.md 逐字追加只在使用者原話促成 skill 變更時適用；本 item 源自既有待辦、非使用者新原話，判定不適用，Scope 維持三檔。「PS 5.1 管線預先破壞 CJK」的踩雷以 `/wiki-save` 於收尾後記錄（wiki 屬另一 repo，不計入 AC-7 範圍）。
- 共用 repo 防護：分支 3 若 `git status`／diff 出現三檔以外的變更，先判定是否本分支造成；非本分支（peer session）者不處理、不還原，commit 一律用 `git commit --only -- <三個路徑>`。
- 治理流程：本改動全程在 project-run Tier 1（execute-division/execute-item）內執行，即為 SKILL.md 改動所走的治理流程。

## Execute 證據

執行方式：Tier 1，`execute-division` Divide 建 `target-20261008-stdin-cjk-fix`，`execute-item` 6 項（4 分支項＋scope-and-commit＋rollup），全程 RED→GREEN，完成後 `complete_context.ps1` 寫入 `_audit.log`。agent-framework 本機 commit `0a239c9`（基準 `0b6c343`，僅 3 檔，**尚未 push**）。

- baseline vs after：`tests/self` 失敗清單 8 = 8（無新增失敗）；`tests/script/run-all.ps1` 舊版 7/7 GREEN，新增 10 個 case 後舊 script 下 9 個 RED（child-codepage 為 harness 前置條件），新版 17 GREEN / 0 RED。
- 測試 harness 以 `chcp 950` 子行程餵 raw UTF-8 bytes，證明解碼不依賴 console code page；另以真實 Git Bash pipe e2e 驗證 CJK 正確。
- 三檔皆為「純 ASCII＋BOM＋CRLF」（asset-set#31）。
- check-references（§3）：對 3 個變更檔掃描，回報的關聯檔逐一重讀——
  - `skills/execute-division/SKILL.md`（Divide 步驟 2、script 契約段）：已同步更新為 UTF-8 STDIN／-PayloadFile，語意成立。
  - `skills/project-run/SKILL.md`、`commands/project-run.md`：僅以 `[[execute-division]]` 引用 Reuse→Plan→Divide→Dispatch 流程，未涉 STDIN 編碼細節，語意成立。
  - `skills/execute-item/*`、`skills/asset-set/*`、`close-session-check`、`framework-lifecycle` 等：命中的是 `README.md`/`SKILL.md` 一般字樣（basename 比對），與本變更無語意關聯。
  - `skills/project-run/tests/self/cov-execute-division-1.ps1`：守的是「project-run SKILL 不複述 build-execute-target 機制」，本變更未動 project-run，成立。
  - 其餘 repo 內 `build-execute-target` 引用：searched, 僅 execute-division 自身與上述 self test，無其他關聯。

## QA 結果（2026-10-08）

逐項 AC：

| AC | 結果 | 證據 |
|---|---|---|
| 1 | PASS | CP950 子行程下 `cjk-stdin` GREEN（逐字比對 user_prompt／title／scope／snapshot）；舊腳本同案例 RED；git-bash 真實 pipe e2e 亦正確 |
| 2 | PASS | `bom-stdin` 新 GREEN／舊 RED（JSON 解析失敗） |
| 3 | PASS | `payload-file-cjk`／`-cjk-bom`／`-wins` GREEN；缺檔、空檔、純空白、無效 JSON 皆 exit 2 且不寫檔 |
| 4 | PASS | 既有 7 案例新舊腳本皆 GREEN |
| 5 | PASS | 舊腳本 8 GREEN／9 RED，新腳本 17 GREEN／0 RED；`child-codepage-non-utf8` 證明 harness 有鑑別力 |
| 6 | PASS | SKILL.md 0.5.1 且載明三點；tests/self 失敗 8 = 基準 8（diff SAME） |
| 7 | PASS | `git diff --stat` 僅 3 檔；§3 check-references 已執行並逐一確認（見「Execute 證據」） |
| 8 | PASS | 收尾見 Session Log；`check-state-items-consistency.ps1` exit 0 |

§3、§11 皆通過。`qa-coverage-verifier` 事後審查第 1 輪：8 項 AC 全 PASS，另提出不屬本 Contract 的後續項（未修，另列）：

- M-1：`tests/self/finalize-diff.ps1`、`snapshot-emit.ps1` 寫死不存在的 `C:\Users\User\...` 路徑，改動前後皆失敗（既有缺陷），故對 finalize/snapshot 路徑無回歸覆蓋。
- M-2：`ConvertFrom-Utf8Bytes` 遇無效 UTF-8 位元組會靜默換成 U+FFFD；若落在字串欄位內 JSON 仍有效，違反 fail-closed 精神。建議後續改 `UTF8Encoding($false, $true)` 並補案例。
- m-1：`-PayloadFile` 排在 param 第一位（repo 內呼叫皆具名，無影響）。m-3：目錄路徑的錯誤訊息為 "does not exist"，不精確。

## State Tracker

- 目前目標：修 build-execute-target.ps1 讀 STDIN 的 UTF-8 解碼，並加 `-PayloadFile`
- 目前階段與進度：QA 完成（AC-1..8 全 PASS），closeout 完成
- 已完成：Tier 判定、現況確認、Contract、Plan、Plan QA Gate、Execute
- 阻塞：無
- 下一步：等使用者裁示 push（agent-framework、agent-space-rumi）
- 關鍵檔案：`agent-framework/skills/execute-division/script/build-execute-target.ps1`、`tests/script/run-all.ps1`、`SKILL.md`
- 待決：push 授權（agent-framework、agent-space-rumi）

## Session Log

- 2026-10-08 Contract：item 轉資料夾（§12），實測重現亂碼，寫 Contract。
- 2026-10-08 Plan：寫 Plan 與 4 分支；Plan QA Gate 3 輪（8 項→5 Minor→2 Minor 皆已修；第 3 輪補 AC-3/AC-6 同給以檔案為準，屬澄清非擴張）後 PASS。
- 2026-10-08 Execute：Divide→design→6 項 RED→GREEN；修 script（raw bytes UTF-8＋BOM 容忍＋-PayloadFile）、run-all 加 10 case、SKILL 0.5.1；§3 關聯檢查完成；agent-framework commit 0a239c9（未 push）。
- 2026-10-08 QA：AC-1..8 PASS；§3、§11 通過；qa-coverage-verifier 1 輪，提出 M-1/M-2 後續項（不屬 Contract，未修）。
- 2026-10-08 Closeout：改名 done-、搬 archive、STATE.md 改列已完成。
