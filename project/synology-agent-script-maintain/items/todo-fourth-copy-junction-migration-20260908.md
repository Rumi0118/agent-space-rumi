---
source: STATE.md
source_heading: "2026-09-08 新增待辦：本機第四份副本應終局遷移成 Junction，收斂成單一 source of truth——以此為前提整理尚待裁決的子項"
original_date: 2026-09-08
status: todo
disposition_note: 2026-10-02 /project-run light path Tier2 子項1（move action port）QA全數PASS，commit 2f16905f（.ps1邏輯）+5275712e（README/SKILL.md文件）已push；子項1狀態改為完成，本檔案整體維持open待子項2（Junction化）
---

## 2026-09-08 新增待辦：本機第四份副本應終局遷移成 Junction，收斂成單一 source of truth——以此為前提整理尚待裁決的子項

**來源**：延續上方 2026-09-06「本機第四份路徑」發現段落（line 531）與 2026-09-07 F-O1b-2「minimal-fix，不同步升級」裁決（line 1052-1053）。另一 session（`07-plans/sgb-local-copy-publish-ignorenoise-expose/` Contract 執行完成後）使用者追問版號落差，實測發現比單一版本落差更根本的結構性事實：

- `01-intro/02-repo-clone/README.md` 本身已明載，`01-git-setup` 拷入的 seed 副本（包含 `synology-git-backend`）都應換成 Junction，否則會停在 seed 當下版本、不隨 pull 更新。
- `synology-agent-workspace.ps1`（`03-skills/tools/synology-agent-workspace/script/synology-agent-workspace.ps1` 第 73 行）內建 config 預設值本身就假設 `synologyGitBackendPath` 是 Junction 路徑。
- 但實測這台機器：`~/.claude/skills/` 底下其他 8 個 tool/behavior skill 全部正確 Junction 化，**唯獨 `synology-git-backend` 整個沒被裝進 `~/.claude/skills/`**（`Test-Path` 回 False），只存在 `~/.claude/tools/synology-git-backend/synology-git-backend.ps1` 這份獨立拷貝（非 Junction，`LinkType` 為空）；`%APPDATA%\synology-agent-workspace\config.json` 的 `synologyGitBackendPath` 被改成指向這份獨立拷貝以繞過缺失的 Junction。既有 MEMORY（`reference-synology-agent-workspace-config-paths`，2026-09-04 記錄）當時已寫下這一點，但選擇繞過而非補 Junction，一放就沒人回頭修。
- 使用者本次明確裁示：**這份獨立拷貝終局要換成 Junction**，不再維持「本機第四份副本」這條獨立於 canonical 的版本線；本待辦以此為既定前提整理，不重新討論要不要做，只整理「怎麼做才安全」尚待裁決的子項。

**與既有 F-O1b-2 裁決的關係（更新，非推翻）**：F-O1b-2 當時裁定「minimal-fix，不同步升級、保留本機獨有的 `move` action」，理由是「同步新 action 屬 scope creep，超出當次 quoting 修復任務範圍」——這個裁決在**當次任務範圍**內仍然正確，但不代表這是終局狀態。既然終局要收斂成 Junction（不再有第二份 source of truth），F-O1b-2 保留的兩項本機專屬能力必須先有明確去向，才能無損轉換：

1. **`move` action**（canonical 兩個部署點 `03-skills/tools/synology-git-backend/`、`06-utils/claude-tools/` 已移除，本機副本保留且已於 2026-09-07 O6 實際依賴它完成一次改名，commit `3381b2d`）。
2. **`Show-ProjectGovernanceReminder` / `$script:SgbLastCommittedPaths`**（v2.8.3 新增，本機專屬，canonical 完全沒有這段）。

**待辦（裁決順序，需依序處理，不可跳步）**：
1. 裁決上述兩項功能是否要正式吸收進兩個 canonical git-tracked 部署點：
   - 若吸收：分別評估 `move`（需要補齊上方 line 1193-1202 已記載的「`move`+`-Paths` scoped publish 會把 rename 拆成兩個 commit」已知陷阱，不能原封不動搬過去）與 `Show-ProjectGovernanceReminder` 兩項的實作方式，開一次獨立 `/project-run` Contract（targets 明確指向兩個 canonical 部署點），完成後兩個部署點與本機副本 capability 對齊。
   - 若不吸收（裁定這兩項本機專屬功能直接捨棄）：需先確認目前是否有其他 session/流程仍依賴 `move` action（上方記錄僅 2026-09-07 O6 一次實際使用案例，需要重新盤點是否還有其他呼叫點），確認捨棄不會造成既有流程斷裂。
2. 上述裁決完成、且必要的吸收 Contract（如果選擇吸收）已執行完畢後，才能安全執行 Junction 化本身：
   - 刪除 `~/.claude/tools/synology-git-backend/synology-git-backend.ps1` 這份獨立拷貝（先確認無其他 config/reference 仍指向它）。
   - 在 `~/.claude/skills/synology-git-backend` 建立指向 clone（`~/.claude/claude-skills/03-skills/tools/synology-git-backend/`）的 Windows Junction，比照其他 8 個已正確 Junction 化的 skill。
   - 修正 `%APPDATA%\synology-agent-workspace\config.json` 的 `synologyGitBackendPath` 欄位，改回 `synology-agent-workspace.ps1` 內建的預設 Junction 路徑，移除目前指向獨立拷貝的 override。
3. 完成後回頭確認：本檔案 2026-09-06（line 531）、2026-09-07 F-O4-1/F-O1b-2（line 1041）、2026-09-08「補 `-IgnoreNoise`」（line 1339）三段記錄的「本機第四份副本」問題應同步標記為「已隨 Junction 化收斂消失」，不需要再個別維護（quoting bug、版本號落差、`-IgnoreNoise` 缺口都是「存在第二份副本」這個根本問題的症狀，Junction 化後症狀連同根因一併消失）。

**與另一專案 TODO 的關係**：`02-project/repeatable/asset-maintain/claude-skills-install-method/STATE.md`（commit `03a266a`）已記錄同一事件的另一半——`04-skill-ref-check` 目前只做正向掃描（檢查已存在的 Junction 是否正確），抓不到「canonical 有、但 `~/.claude/skills/` 整個沒裝」這類缺口（`synology-git-backend` 正是此案例）；該專案負責「安裝驗收機制」本身的補強，本專案（`synology-agent-workspace-maintain`）負責「這個具體案例要怎麼安全轉換」的治理裁決，兩者分工不同，不重複。

**disposition**: 待裁決（子項 1 需要人工判斷是否吸收 `move`/`Show-ProjectGovernanceReminder`，非本次待辦記錄本身能決定）。

**Priority**：Medium-High（每多一次本機副本的功能/版本 backport，就多一次人工同步成本與版本標示不準確風險；且目前 `%APPDATA%` config override 讓這個缺口對 `04-skill-ref-check` 隱形）。

**補充提醒**（2026-09-09，`07-plans/sgb-readme-pitfall-consolidate/` QA 審核建議）：本機第四份副本的 README.md 已於同日補齊七則呼叫慣例／已知陷阱說明（見上方各對應段落的「已於本機 README.md 補充完成」記錄）；其中 6/7 項是通用工具知識（非本機副本專屬限制）。日後真正執行本節 Junction 化時，執行者應先檢查這份本機 README 裡的通用內容是否已同步流入 canonical 部署點（`03-skills/tools/synology-git-backend/README.md`／`06-utils/claude-tools/README.md`）的文件，避免 Junction 化收斂後遺漏這批知識。

**2026-10-02 補充**（`synology-agent-script-maintain` 專案撰寫 `TARGET.md` 過程中重新量測）：實測本機第四份副本 `C:\Users\User\.claude\tools\synology-git-backend\synology-git-backend.ps1`，版本註解／`describe` 已來到 `v2.8.7`，`-Action` ValidateSet 仍缺 `write-commit`／`verify-published`／`delete-branch` 三個 action；同時對照 `C:\Users\User\.claude\agent-space-rumi\skill\synology-git-backend\SKILL.md`（canonical 文件，v2.11.4）記載這三個 action 皆已存在。此為**同一條已知落差**（F-O1b-2 2026-09-07 裁定的 minimal-fix 政策下的預期結果），不是新問題，只是落差隨時間繼續拉大（2026-09-08 當時量到的缺口是 v2.8.4，現在是 v2.8.7，缺口三項不變）。

本次僅重新量測與記錄現況，**未**逕自 backport 三個 action 或執行 Junction 化——理由：(a) 逕自 backport 等同重蹈 F-O1b-2 已明確裁定迴避的 scope creep；(b) Junction 化需先完成本檔案子項 1（`move`／`Show-ProjectGovernanceReminder` 兩項本機專屬能力的吸收裁決）才能安全執行，該裁決本身需要使用者裁示，非本次單一量測動作能代為決定。是否現在啟動裁決流程，待使用者回應。

**2026-10-02 裁決（使用者直接答覆）**：子項 1 兩項本機專屬能力**均選擇「吸收進 canonical」**——`move` action 與 `Show-ProjectGovernanceReminder` / `$script:SgbLastCommittedPaths` 都要正式搬進兩個 canonical 部署點（`03-skills/tools/synology-git-backend/`、`06-utils/claude-tools/`），不捨棄。

**狀態更新**：子項 1 的裁決本身已完成，disposition 由「待裁決」改為「待執行」。依上方既定順序，下一步是開一次獨立 `/project-run` Contract，targets 明確指向上述兩個 canonical 部署點，範圍涵蓋：
1. `move` action：需處理已知陷阱（`move` + `-Paths` 範圍化 publish 會把一次 rename 拆成兩個 commit，不能原封不動搬過去）。
2. `Show-ProjectGovernanceReminder` / `$script:SgbLastCommittedPaths`：本機 v2.8.3 新增、canonical 從未有過的功能，需設計如何併入。

Contract 完成、兩個 canonical 部署點與本機副本 capability 對齊後，才進入子項 2（刪除本機獨立拷貝 → 建立 Junction → 修正 `config.json` override）。本次僅記錄裁決，尚未啟動 `/project-run`。

## 2026-10-02 /project-run 啟動：路徑判斷 + Contract

**路徑判斷**：Light path, Tier 2。理由——

- 不符合 heavy path 觸發條件：這不是 agent-framework 的 SKILL.md/README.md/command 定義本身，也不是在設計新規則，純粹是把本機已經跑過、已驗證可用的程式碼原封不動搬到另外兩個部署點；用 git 完全可逆，不是高風險的結構性變更。
- 但也不是 Tier 3（單檔案、單步驟能決定）：這次要動兩個檔案（`03-skills/tools/synology-git-backend/synology-git-backend.ps1`、`06-utils/claude-tools/synology-git-backend.ps1`），且每個檔案要改好幾個地方（ValidateSet、capabilities 清單、mutatingActions 清單、新增 `-To` 參數、新增 `move` 動作區塊），所以歸 **Tier 2**：Execute 前要先把完整計畫寫進本檔案。

**重新查證結果（推翻 2026-09-08 當時的認定之一）**：實際抓了兩個 canonical 部署點的現況下來核對，發現：

- `Show-ProjectGovernanceReminder` 函式和 `$script:SgbLastCommittedPaths` 機制**兩個 canonical 部署點其實都已經有了**（`03-skills` copy 第 654 行、`06-utils` copy 第 659 行），而且三個呼叫點（`publish`/`remove-commit`/`push-files` 經由 `Invoke-PublishCore`，加上 `revert-and-sync` 自己的 `Show-ProjectGovernanceReminder -TouchedPaths @($touchedSet)`）都齊全。這點跟本檔案 2026-09-08 原始記錄（「canonical 完全沒有這段」）不符——應該是 2026-09-08 之後某次未被記錄進本檔案的改動補上的。
- 真正缺的**只有 `move` 這個動作**：兩個 canonical 部署點的 `-Action` ValidateSet（第 389 行）、`capabilities` 清單（第 428 行）、`$mutatingActions` 清單（第 1122/1127 行）都沒有 `move`，也沒有 `-To` 參數宣告，也沒有 `'move' { ... }` 這個 switch 區塊。

**結論**：本次 Contract 的實際範圍縮小成「只把 `move` 動作搬進兩個 canonical 部署點」，`Show-ProjectGovernanceReminder` 不需要動（已經在那裡了，不用重做）。

**關於「已知陷阱」的釐清**：原始記錄提到的陷阱是「操作面」的——用 `move` 這個動作去搬檔案時，若搭配 `-Paths` 範圍化的 `publish`，一次 rename 會被拆成兩個 commit。但**本次搬運工作本身不是用 `move` 去搬檔案**，而是用一般的 `write`/`publish` 把程式碼內容寫進兩個檔案（檔案本身沒有改名、沒有搬動路徑），所以這個陷阱**不適用於本次執行過程**。之所以還是要提它，是因為搬完之後 `move` 這個動作本身在 canonical 上線後，未來任何人用它搭配 `-Paths` 時都要記得這個既有限制——這是「搬進去的功能自帶的已知限制」，不是「搬運這個動作」這件事本身的執行風險。

**Contract**：

- **Scope**：在兩個 canonical 部署點的 `synology-git-backend.ps1` 各自新增 `move` 動作（含 `-To` 參數宣告、ValidateSet/capabilities/mutatingActions 三處清單登記、`'move' { ... }` 實作區塊），內容對齊本機 v2.8.7 副本第 1295-1336 行的既有實作（逐字照搬，不改邏輯）。不動 `Show-ProjectGovernanceReminder`（已存在，查證過）。
- **Goal**：兩個 canonical 部署點取得跟本機副本相同的 `move` 能力，為後續 Junction 化（子項 2）清除最後一項功能缺口。
- **Acceptance criteria**（QA 階段逐項核對）：
  1. 兩個 canonical 檔案的 `-Action` ValidateSet 都包含 `'move'`。
  2. 兩個 canonical 檔案的 `capabilities` 清單都包含 `'move'`。
  3. 兩個 canonical 檔案的 `$mutatingActions` 都包含 `'move'`。
  4. 兩個 canonical 檔案都有 `[string]$To` 參數宣告。
  5. 兩個 canonical 檔案都有 `'move' { ... }` switch 區塊，邏輯與本機 v2.8.7 第 1295-1336 行一致（含 taxonomy 檢查、`-Force` 覆蓋語意、`mkdir -p` + `git mv` 單次 SSH round trip、不自動 publish 的提示訊息）。
  6. `describe` 動作回傳的 JSON 兩邊都能看到 `move` 出現在 capabilities 裡（實際跑一次驗證，非只看原始碼）。
  7. 執行 section 3 的 `check-references.ps1` 關聯檢查，確認沒有遺漏需要同步更新的 SKILL.md/README.md。

## 2026-10-02 Plan（Tier 2，Execute 前先寫完整計畫）

兩個 canonical 檔案（`03-skills/tools/synology-git-backend/synology-git-backend.ps1`、`06-utils/claude-tools/synology-git-backend.ps1`，目前兩邊內容幾乎一致，只有 `06-utils` 多一個 `-Paths` 參數型別容錯，跟本次無關）各自做以下 5 處編輯，逐字對齊本機 v2.8.7 副本：

1. **`-Action` ValidateSet**：在既有清單裡加入 `'move'`（本機副本第 274 行寫法：`...,'remove','move','publish',...`）。
2. **`-To` 參數宣告**：在 `[string]$RemotePath,` 那行後面加一行 `[string]$To,`。
3. **`capabilities` 清單**：在既有陣列裡加入 `'move'`。
4. **`$mutatingActions` 清單**：在既有陣列裡加入 `'move'`。
5. **`'move' { ... }` 動作區塊**：插入在 `'remove' { ... }` 區塊之後、`'archive-plan' { ... }` 之前，內容完整複製本機副本第 1295-1336 行（含開頭的 v2.8.0 說明註解、taxonomy 檢查、`-Force` 覆蓋語意、`mkdir -p` + `git mv` 單次 SSH round trip、結尾「staged 但未 commit，請另外 publish」的提示訊息），不做任何邏輯改動。

兩個檔案的編輯內容完全相同（因為兩邊現狀一致），差別只在各自檔案裡上述 5 個錨點的行號不同，用文字比對（不是行號）定位插入點。

**執行方式**：直接在本機已下載的 `C:\ClaudeCode\tmp_canon_skills.ps1`、`C:\ClaudeCode\tmp_canon_utils.ps1` 兩份暫存檔上各自編輯，編輯完用 `write` 寫回、`publish` 一次 commit 兩個檔案（因為是同一個邏輯變更的兩份部署點，合成一個 commit 比較清楚；不涉及任何 `move`/rename 操作，所以不會踩到「`move`+`-Paths` 拆兩個 commit」那個陷阱）。

## 2026-10-02 Execute：兩個 canonical 部署點完成 `move` 動作移植

依上方 Plan 的 5 處編輯點，對 `tmp_canon_skills.ps1`／`tmp_canon_utils.ps1` 逐字完成編輯（ValidateSet 加 `'move'`、新增 `[string]$To,` 參數、capabilities 清單加 `'move'`、`$mutatingActions` 清單加 `'move'`、插入完整 `'move' { ... }` 區塊，內容逐字複製本機 v2.8.7 第 1295-1336 行），兩份 AST parse 通過、`-Action describe` 本機直跑確認 capabilities 含 `"move"`。

寫回遠端時撞到另一個 session 在 `/home/jenkins/claude-skills` 留下的 181 個 noise 檔案（`02-project/repeatable/synocam/...` 底下的測試/證據檔），`publish` 預設拒絕；改用 `-IgnoreNoise` 只 commit 本次 `-Paths` 指定的兩個檔案，noise 原封不動。commit 本身成立（`2f16905f`），但 wrapper 內建的 `git pull --rebase` 因 noise 造成的 unstaged changes 無條件失敗（即使實際 0 commits behind、不需要真的 rebase）。比照既有 MEMORY 慣例（別人未解決的 dirty tree 不代為清理），用 `ssh` 直接 `git push origin master` 繞過 wrapper 的 pull-rebase 步驟，成功推上 `origin/master`（`2f16905f`），未動到任何一個 noise 檔案。

## 2026-10-02 QA：Section 3 關聯檢查 + 逐項驗收

**Section 3 執行範圍關聯檢查**：這台機器沒有 `claude-skills` repo 的本機 clone（唯一找到的本機 clone `agent-framework` 指向不同的遠端 `/home/jenkins/agent-framework`），改用 backend 自己的 `-Action grep -Pattern 'synology-git-backend'`／`'remove-commit'` 對 `/home/jenkins/claude-skills` repo 做關聯搜尋，取代原定的 `check-references.ps1`。結果：

- 絕大多數命中是歷史 plan/evidence 檔（`07-plans/*/evidence/*.txt`）與個人 wiki inbox/summary 頁面，屬凍結歷史記錄，不需要同步更新。
- `01-intro/CLAUDE.md`、`01-intro/README.md`、`01-intro/1. git-setup/README.md` 等安裝/連線說明文件描述的是 Junction 安裝流程本身，與本次「新增一個 action」無關，語意仍然成立。
- **真的需要同步的地方找到了**：`03-skills/tools/synology-git-backend/README.md`、`03-skills/tools/synology-git-backend/SKILL.md`、`06-utils/claude-tools/SKILL.md`（`06-utils/claude-tools/README.md` 同樣命中）四個文件都寫死「18 個契約動作」的清單與計數，裡面沒有 `move`。已修正：清單加入 `move`、計數改為「19」，四個文件逐一用 `read -LocalFile`（重新取得 baseline）→ 編輯 →`write`→ 合併一次 `publish -IgnoreNoise` 送出（commit `5275712e`，同樣因為另一 session 的 noise 造成 pull-rebase 失敗，一樣改用直接 `ssh git push origin master` 推上，未動 noise 檔案）。
- 沒有發現其他命中屬於「需要同步更新但尚未處理」的情況。

**逐項驗收（對照上方 Contract 的 7 條 acceptance criteria）**：

1. 兩個 canonical 檔案 `-Action` ValidateSet 都包含 `'move'` —— **PASS**。`grep -Pattern "'move'"` 對兩個遠端檔案第 389 行均命中：`[ValidateSet('status','read','write','list','remove','move','publish',...)]`。
2. 兩個 canonical 檔案 `capabilities` 清單都包含 `'move'` —— **PASS**。兩邊第 429/434 行 `capabilities = @(...,'remove','move','publish',...)` 均命中。
3. 兩個 canonical 檔案 `$mutatingActions` 都包含 `'move'` —— **PASS**。兩邊第 1123/1128 行 `$mutatingActions = @('write', 'remove', 'move', 'publish', ...)` 均命中。
4. 兩個 canonical 檔案都有 `[string]$To` 參數宣告 —— **PASS**。本機暫存檔 `tmp_canon_skills.ps1`/`tmp_canon_utils.ps1` 第 401 行皆為 `[string]$To,`（已寫回並 push 到遠端，與遠端檔案內容一致）。
5. 兩個 canonical 檔案都有 `'move' { ... }` switch 區塊，邏輯與本機 v2.8.7 第 1295-1336 行一致 —— **PASS**。兩邊遠端檔案第 1467/1472 行起為 `'move' {` 區塊起點，內容於 Execute 階段逐字複製本機源碼並經 AST parse 驗證語法正確；區塊附近的註解（如「`'move'` can safely append '/'...」）與本機既有陷阱說明一致，未被改動邏輯。
6. `describe` 動作回傳的 JSON 兩邊都能看到 `move` 出現在 capabilities —— **PASS**。直接本機執行 `tmp_canon_skills.ps1 -Action describe` 與 `tmp_canon_utils.ps1 -Action describe`（此動作為本地靜態輸出、不需 SSH），兩邊輸出的 JSON 都含 `"move"`。
7. 執行 section 3 關聯檢查，確認沒有遺漏需要同步更新的 SKILL.md/README.md —— **PASS**（見上方關聯檢查段落）。找到的 4 處「18→19 個動作」文件落差已修正並 push 上 `origin/master`（commit `5275712e`）。

**結論**：7 條 acceptance criteria 全數 PASS。子項 1（`move` action 吸收進 canonical）的 Execute+QA 完整走完，這條子項視為完成。`Show-ProjectGovernanceReminder`/`$script:SgbLastCommittedPaths` 一項因查證時已確認 canonical 兩邊早已存在、不需動作，故子項 1 的兩項裁決（見上方「2026-10-02 裁決」段落）現已全部有明確去向並落地。

**狀態更新**：子項 1 的 disposition 由「待執行」改為「已完成」。依本檔案既定順序，下一步可進入子項 2（Junction 化三個機械步驟：刪除本機獨立拷貝 → 建立 Junction → 修正 `config.json` override），但子項 2 尚未啟動，本檔案整體維持 `todo` 狀態（不符合 `/project-run` 第 9 節整檔案改名 `done-*` 的時機，因為子項 2 仍待執行）。

---

