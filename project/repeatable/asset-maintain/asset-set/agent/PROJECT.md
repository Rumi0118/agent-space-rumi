---
kind: project
snapshot_date: 2026-09-08
---

# PROJECT — 治理規則本體

> 移植自 `R:\claude-skills\02-project\repeatable\asset-maintain\asset-set\README.md`（2026-09-08 快照），依 workflow-backup 現況調整。R 版原文是扁平目的性條目清單（無次段落結構）；本檔保留同樣的扁平條列形式，只調整內容以符合本倉庫慣例。

## 目標

- 提供一個持續運作的專案，用來正確新增／修改／合併／刪除一個 SKILL 資產本身（依 `skills/asset-set` 檔案規格）
- 本專案只管「asset 本體怎麼做對」，不管 `_registry` 那條線（`skills/_inbox/` → `/skill-ingest` → `/skill-promote` 分類定案流程），也不管 SKILL 內容本身的寫作規範（那是 `meta-skill-writing-guide` 的職責）
- 每個經手的 asset 最終都符合其 kind 對應的檔案規格（functional / knowledge / project，見 `skills/asset-set/SKILL.md`）
- 每個經手的 asset 都能明確歸類到既有的 class（skill / command / subagent / script / cowork-skill / plugin / desktop-tool / knowledge），無法歸類時先停下確認
- **新增或合併一個 skill 時，依 `TAXONOMY.md` 的扁平命名規則放置**（`skills/<category>-<name>/SKILL.md`，不是 R 的巢狀 bucket）；不確定該用哪個分類前綴、或懷疑需要建立新的命名慣例時，先問 `meta-skill-taxonomy`，不擅自發明新前綴風格
- 新增一個 SKILL 時，先判斷其分類前綴是否已明確：明確時直接落地到對應命名；格式或分類不確定的新草稿，先進 `skills/_inbox/`，走 `/skill-ingest` → `/skill-promote` 分類流程定案（屬 `_registry` 線，不是本專案職責），本專案只接手已定案（`DISPOSITION` 已標注）的項目執行落地，不越權自行判斷分類
- 稽核或比對任何既有 asset 時，先直接用檔案系統檢查（如 `Glob`/`ls`）確認其 canonical local path（依其 class 對應的落地位置判斷，不僅限於 skill 類別的 `~/.claude/skills/<name>/`）確實存在於本機，此為進行任何 diff 之前的獨立必要前提；local 端完全缺席（尚未部署/尚未落地）與「內容不一致」是兩種不同的失敗模式，前者必須產生一條會 FAIL 的獨立檢查項，不能被下一條「不一致時由人決定」的規則吸收掩蓋而被跳過
- local canonical（`~/.claude/skills/<name>/`）與 remote 備份（workflow-backup repo 的 `skills/<name>/`）內容不一致時，先跑雙向 diff 攤開差異，由人決定以哪一份為準；不預設任一方自動優先
- asset 若透過 `[[slug]]` 等方式宣告對另一個 asset 的委派/依賴關係，該依賴目標的本機路徑必須被直接驗證確實存在且可解析，不能只憑依賴目標本身的 remote 檔案存在或形狀正確就推論其在本機同樣可用；依賴缺失屬阻斷性落差，須列為 coverage-pass 的 FAIL 項，不是備註
- 判斷 `dist/` 慣例是否適用於某個 desktop-tool asset 之前，先查核 `plans/` 與 repo 根目錄 `TODO.md` 是否已有該 asset 預定最終成品形態（如編譯成 `.exe`）的既存計畫；已有此類計畫的 asset，要以計畫中記載的最終形態判斷是否需要 `dist/`，不能只看目前尚在進行中的暫時形態（例如目前只是一支 `.ps1` 原始碼）就下結論
- 刪除一個 skill 資產時：remote 端依 `archive/` 慣例壓縮封存至 `archive/skill/<name>-archived-YYYYMMDD.zip`（不是直接 `git rm`）；本地端直接刪除來源檔案，不留本地 archive 副本
- asset 的新增/修改/合併/刪除過程走 `execute-division` 的 Reuse → Plan → Divide → Dispatch → Execute，不憑口頭宣稱完成
- 每個 branch 的實際落地驗證透過 `execute-item` 的 design/verify TDD 迴圈進行，全部 GREEN 才算完成
- 新增/修改前先檢查是否已有既有 asset 可重用或擴充，重用優先於新建（含檢查是否有同名/近似的舊資產已被歸檔於 `archive/skill/`，避免重複發明）
- 新增資產時若同分類前綴下已有結構相近的既有資產，優先沿用其命名先例，不擅自另創新命名風格；找不到先例才自行定案並在執行紀錄中說明理由
- coverage-pass 的驗證範圍必須完整覆蓋本次實際修改到的目標（所有被改動的檔案/欄位/規則），不能只驗證聲稱要改的子集或挑容易驗的部分；任何被實際修改但未被涵蓋進驗證範圍的部分，須列為 coverage-pass 的 FAIL 項
- 若本次修改的 asset 透過 `[[slug]]`、委派、繼承或明文引用關聯使用到其他 SKILL，coverage-pass 必須連同覆蓋這些關聯 SKILL 本身宣告的規則，逐項重新驗證它們在本次修改後依然被滿足，不能只驗證被直接修改的 asset 本身而略過關聯規則；此項檢查不得因範圍看似超出本次修改而被省略或跳過，漏驗屬阻斷性落差，須列為 coverage-pass 的 FAIL 項
- 過程中浮現的踩雷與非顯而易見的注意事項記錄到個人 LLM wiki（`/wiki-save` 寫入 `llm-wiki/inbox/`），不留在本專案檔案內、也不留在 asset 自己的檔案內（`skills/{asset-set,execute-division,execute-item}` 三個 skill 升版後不再使用 `KNOWLEDGE.md`，見下方「已知差異」）

## 已知差異（2026-09-08 盤點時的快照 — 已執行完成，本段為歷史記錄，不代表現況）

> **2026-09-08 更新**：以下差異已全數執行完成（`execute-division` v0.5.0、`asset-set` v0.10.0、`execute-item` v0.8.0，KNOWLEDGE.md 已遷移進 wiki），見 `runtime/RESUME.md`。本段保留原文供追溯，讀者要確認現況請直接看各 skill `SKILL.md` 的 `version:` 欄位，不要採信本段數字。

以下規則在 R 現行版本（`asset-set` v0.10.0）已生效，但 workflow-backup 的 `skills/{asset-set,execute-division,execute-item}` 三個 skill 本體**尚未升版**（目前分別是 v0.7.5／v0.4.0／v0.7.0），本專案的治理規則已依 R 現行版本撰寫，執行時請注意規則與現況的落差：

- **`KNOWLEDGE.md` 已退役**：R 側改用「個人 LLM wiki + `/wiki-save`」承載踩雷記錄，三個 skill 的 README/SKILL.md 都已同步。我方三個 skill 目前仍有 `KNOWLEDGE.md`（`asset-set` 50 行、`execute-division` 27 行、`execute-item` 34 行，合計約 18+ 條記錄），升版時需先遷移進 `llm-wiki/wiki/`（新建對應頁面，目前不存在）才能刪除，不可直接砍。
- **`asset-set` kind 必要檔從 4 份降為 3 份**（拿掉 `KNOWLEDGE.md`）；新增 `tests/self/*.ps1` regression suite 規則（每條 README bullet 一份，由 `execute-item` 建立維護）；腳本規則從「不含 CJK」加嚴為「純 ASCII」；新增 desktop-tool `dist/` 資料夾慣例；新增腳本用環境變數解析機器特定路徑的規則。
- **`execute-item` 新增三個 design 階段 gate**：Authority-source inclusion（防「使用者說『依 X』但 X 的 README 沒被排進 coverage」）、Asset-shape basename detection（防「新建 asset 或依過期 plan 執行時 asset-set 規範被跳過」）、Asset self-test persistence（coverage verification 產出的 script 必須落地成 `tests/self/*.ps1` 永久保留）；新增 `script/coverage-pass.ps1` 把 coverage 檢查機械化（我方目前只有 `script/verify-asset-set-compliance.ps1`）。
- 完整差異清單、版本對照表見本專案所屬的上層追蹤專案：`project/one-shot/20260907-apply-claude-skills-workflow/runtime/RESUME.md`「待辦 5」小節。

## Boundary

- 本檔定義的是「怎麼正確經手一個 skill 資產」的治理規則，不是 `skills/asset-set` 這個 SKILL 本身的檔案規格（那份規格檔在 `skills/asset-set/SKILL.md`，本檔只是「呼叫者」層級的稽核紀律，兩者職責不同，比照 R 側同樣的分工）。
- 本檔不定義任何 outcome / 驗收標準 / 完成條件——那些屬於個別執行時開的 `plans/<name>/` Contract，依 `CONTRACT.md` 規則，本檔不得越權定義。
