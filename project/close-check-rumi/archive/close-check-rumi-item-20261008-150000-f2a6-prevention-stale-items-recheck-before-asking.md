# close-check-rumi-item-20261008-150000-f2a6：【預防方向】item 在別的 session 已被解決卻仍留在 items/，造成重複請使用者裁示

## 現象

2026-10-08 這輪逐條核對 items/，78（跨 repo inbox）、84（slides ORPHANED/DANGLING）、90（claude-md-section 未發布）、b7c2（victim.zip）四筆，其問題都已被後續 session 或使用者動作解掉，但沒人回頭關閉 item，留在待裁示清單。

## 預防方向

- `/close-check-rumi` 在向使用者呈現待審條目之前，對每筆 pending item 先重驗其「現象」是否仍成立（檔案是否還在、檢查腳本是否 rc=0、commit 是否已發布），已不成立者自行 rename-then-archive，不列入審核清單。
- 寫 item 時在「現象」附上一行可機械重驗的指令或檢查對象（例如要跑的 check 腳本、要看的路徑），讓日後重驗不必重新理解脈絡。
- 這是對 close-check-rumi.md 治理檔的改動建議，需走 asset-set + execute-division，本 item 只記方向，未改檔。

## 結果

本輪已手動依此方法重驗並封存 78、84、90，b7c2 補註「victim.zip 已不存在」。


---

## Contract

**Tier 判定**：Tier 1。理由：改動共享治理檔 `commands/close-check-rumi.md`（每次收尾都會執行的 command 定義），使用者已裁示走治理流程（asset-set + execute-division）。

**使用者原話**：「可以，f2a6 走治理流程」

**範圍**：
1. `commands/close-check-rumi.md` 步驟 5 新增「重驗既有待辦」規則：進入步驟 5 時，先對本輪之前已存在於 `items/` 的每筆待辦重驗其現象是否仍成立，已不成立者自行封存。
2. 步驟 5 同時規定新 item 的「現象」須附一行「重驗方式」。
3. 檔頭概述中對步驟 5 的那一句（目前描述為只記錄待辦）同步補上「會封存已解決的既有待辦」；其餘步驟文字與步驟數不動。
4. `project/close-check-rumi/USER-PROMPT.md` 追加使用者原話。
5. 本 item f2a6 於 QA 通過後封存並在 `STATE.md` 改為已解決。
6. 不做：不改 `close-session-check`、`framework-verify`、`space-verify` 本體；不改既有 item 檔格式；`*.basehash` 為被各處 ignore 的 sidecar 雜訊，不處理。

**驗收標準**：
  1. `commands/close-check-rumi.md` 步驟 5 含新段落，其標題或首句含 `重驗既有待辦`，且位於 `check-state-items-consistency.ps1` 一致性核對段落之前；在 NAS 的 `agent-space-rumi` 樹以 `git diff` 驗證，只顯示步驟 5 與檔頭步驟 5 概述句的變動。RED-first：在 NAS 樹改前 `grep -c` 該字串為 0，改後至少 1。
  2. 新段落明定：重驗只限唯讀指令；依 item「現象」所附 `重驗方式` 實際執行；舊 item 沒附者，僅在現象可由檔案是否存在、腳本 exit code、commit 是否已發布這類唯讀檢查判定時才自行推導，否則保留。現象已不成立且屬事實類 → 自行 `rename-then-archive`，並只修改該 item 自己在 `STATE.md` 的索引列為已解決並註明驗證依據（腳本 `-FixOrphan` 只補列、不改既有列，故此列由本規則手動改）。
  3. 新段落明定保留條件：現象仍成立、需使用者價值裁示、`無法機械重驗`、或該 item／索引列有他人併發未提交異動、歸屬不明（沿用步驟 2 的 `他人併發未提交內容一律不碰`，判不準視為可能還在寫）者一律保留，不得自行封存。
  4. 新段落明定新 item 的「現象」欄須附 `重驗方式` 一行（可機械重驗的唯讀指令、路徑或檢查對象）。
  5. 檔頭 `依序執行下列七步` 與七個步驟標題不變；新段落語氣不與步驟 5 既有 `不等待使用者確認` 衝突，且不使用要求使用者回覆的措辭。
  6. 新段落明定自行封存的 item 須在步驟 7 回報以 `STATE.md` 已解決列為佐證逐項列出（符合步驟 7 只引用已落地檔案的規定），封存與其 `STATE.md` 變更在同一個 `--only` commit 發布。
  7. `project/close-check-rumi/USER-PROMPT.md` 僅追加、不改既有內容，且含上述使用者原話。
  8. `check-references.ps1` 對 `commands/close-check-rumi.md` 已跑並記錄結果；closeout 後 `check-state-items-consistency.ps1 -ProjectPath close-check-rumi` rc=0。
  9. `git diff` 證明範圍外檔案未動；f2a6 已封存且 `STATE.md` 列為已解決。

---

## Plan

**Reuse 決定**：沿用 `commands/close-check-rumi.md` 步驟 5 與既有 `check-state-items-consistency.ps1`，不新增腳本或資產；封存動作沿用 asset-set 的 `rename-then-archive`；併發保護沿用步驟 2 既有規則。

**分支**（execute-division，依序）：
1. `step5-recheck-rule`（skills: asset-set, execute-item）：在 NAS 樹先 `grep -c` 確認 `重驗既有待辦` 不存在（RED），再在 `commands/close-check-rumi.md` 步驟 5 於一致性核對之前插入新段落，條文涵蓋：唯讀 `重驗方式`、舊 item 無此欄時的推導限制、`rename-then-archive`、`STATE.md` 自身索引列手改、保留條件含 `無法機械重驗` 與 `他人併發未提交內容一律不碰`、新 item 現象附 `重驗方式`、步驟 7 以已解決列為佐證、同一 `--only` commit；並補檔頭步驟 5 概述句。回頭 `grep` 轉 GREEN；保留原有換行字元。檔頭 `依序執行下列七步` 與步驟標題不動，新段落不使用要求使用者回覆的措辭，與 `不等待使用者確認` 一致。對應驗收 1、2、3、4、5、6。
2. `user-prompt-append`（skills: asset-set，depends_on step5-recheck-rule）：在 `project/close-check-rumi/USER-PROMPT.md` 末尾追加使用者原話。對應驗收 7。
3. `qa-closeout`（skills: project-run，depends_on user-prompt-append）：在本機以 fetch 對齊後的鏡像執行 `check-references.ps1` 並記錄、NAS 樹 `git diff` 範圍檢查、封存 f2a6 並在 `STATE.md` 改為已解決後，`check-state-items-consistency.ps1 -ProjectPath close-check-rumi` 須 rc=0。對應驗收 8、9。

**實作位置**：改動直接在 NAS 的 `agent-space-rumi` 樹進行（本機 clone 為唯讀鏡像），commit 用 `--only` 只帶自己的路徑後 push。

---

## QA（逐條驗收）

- 驗收 1 PASS：NAS 樹 RED `grep -c 重驗既有待辦`=0、改後=2；位置在一致性核對段之前；`git diff` 只動檔頭步驟 5 概述句與步驟 5 新段落（後續修正 e5966fb 另動「不手動編輯」一句與連結句，屬 QA 修正）。
- 驗收 2、3、4、5、6 PASS：qa-coverage-verifier 逐條對照條文行號確認。
- 驗收 7 PASS：USER-PROMPT.md 僅追加一行。
- QA 發現 Major：步驟 5 既有「索引列不手動編輯」與新規則互相矛盾 → 已修（e5966fb，加註例外並規定連結改指 archive/），grep 確認兩處皆已更新。
- 驗收 8：check-references 只命中專案 README 的範圍描述，仍成立。驗收 9：見 closeout 一致性腳本 rc。
- 揭露：此規則是對 LLM 行為的文字規範，無腳本可實測「執行時是否被正確套用」；修正後未重跑質性 QA subagent，只做機械 grep 確認。

