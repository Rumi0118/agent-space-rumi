# skill-registry-migration-plan（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/skill-registry-migration-plan`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 個資已換成佔位符。

---

# Work Contract 導入 ＋ Skill Registry — 執行計畫

給 Claude Code 執行。對象 repo：~~`claude-skills`~~ → **實際執行於 `workflow-backup`**（見下方「執行進度」§ 適配說明）。

---

## 執行進度（2026-08-27 更新）

### 適配說明

原計畫寫給 `claude-skills` repo，該 repo 在本機不存在。使用者裁示「套用一樣的做法」到 `workflow-backup`，路徑對應：

| 計畫原文 | 實際位置 |
|---|---|
| `03-skills/` | `skills/` |
| `04-commands/` | `commands/`（新建，需先改 TAXONOMY 才能通過 NAS hook） |
| `07-plans/` | `plans/` |
| `synology-git-backend` hooks | `<NAS-WORK-SHARE>\claude-workflow-backup.git\hooks\` |

### Phase 狀態

| Phase | 狀態 | 主要 commit |
|---|---|---|
| P0 Contract + Freeze | ✅ 完成 | `4e7e40c` |
| P1 Inventory | ✅ 完成 | `2b4e526` |
| P2 Registry Schema + 白名單 | ✅ 完成 | `b4849bc` |
| P3 Ingest（產報告） | ✅ 完成 | `25986a8` |
| P3 Promote（處置落地） | ✅ 完成 | `54bb1c2` `6159e6b` `d262d8a` `2807673` |
| P4 Index Build | ✅ 完成 | `f0c1beb` |
| P5 Agent Discovery | ✅ 完成 | `ae20efc` |
| P6 Bucket 收斂 | ⏸ 未啟動（計畫本身標「可無限期延後」） | — |
| P7-A 義務搬遷 | ✅ 完成 | `4582b30` |
| P7-B execute-* 重新定位 | ⏸ 計畫明文「需重新討論後才執行，不要自行展開」 | — |

### 各 Phase 交付物

**P0** — `CONTRACT.md`、`CONTRACT.rules.json`、`TAXONOMY.md`、`TAXONOMY.rules.json`、`skills/_inbox/`、NAS `update` hook、`~/.claude/CLAUDE.md` 兩行指路。

**P1** — `skills/_registry/inventory.md`：38 個 skill，含初判與「含驗收標準 Y/N」（Y = 17 個）。

**P2** — `capabilities.yaml`（11 個，上限 15）、`registry.yaml`（38 張卡、每張 8 欄）、`scripts/lint.ps1`（檢查 a–g）。

**P3 報告** — `_registry/reports/<id>.md` × 38，固定六行格式。`commands/skill-ingest.md`、`commands/skill-promote.md`。

**P3 處置** — ACCEPT 29／TO-MEMORY 3／TO-WIKI 1／PARKED 4。刪除 39 個廢除檔。`extracted-obligations.md`（17 份義務原文 ＋ 4 份 CHECKLIST 全文附錄）。

**P4** — `scripts/build.ps1`、`generated/capability-index.json`、`generated/INDEX.md`。

### 對計畫的偏離（逐條記錄）

1. **新增第六種處置 `TO-MEMORY`**——計畫原文寫「五選一，沒有第六種」。`fishtank-status`／`fitness-baseline`／`home-balcony-succulent-status` 是**可變狀態**（世界變它就要變），既非 WIKI 也非 SKILL，五種處置都不合適。落點原為 `memory/home/project_longterm_*.md`；**2026-08-27 改置於 `project/longterm/`**——使用者原本要的就是實體資料夾三分類（longterm / repeatable / onetime），我當初誤用檔名前綴表達。且 memory 未來預定退場，project 內容獨立於 memory 才不會被連帶帶走。
2. **新增 `PARKED` 處置**——4 個 skill 的 frontmatter 結構損壞（缺 `name`/`description`，或 SKILL.md 根本是 PowerShell 腳本），promote 成 active 會是假的：registry 說 active，Claude Code 卻無從路由。移至 `skills/_inbox/` 待修。
3. **TAXONOMY 加 `commands/`**——P3 的兩個 command 觸發 NAS hook 拒絕，補 `R5` 規則後才通過（`1644e53`）。
4. **CHECKLIST.md 未依計畫拆分**——計畫要求「完成條件 → obligations；操作步驟 → SKILL.md」。實讀 4 份後確認**全是驗收條件**（檔案自述「這是驗收條件，不是步驟」），無操作步驟可回填，故整份逐字併入 obligations 附錄。
5. **P5 的前提不成立**——計畫假設要「改寫每個 skill 的 description」，實測 38 份中已有 20 份是合格 routing rule。實際缺口是 13 份不合格 ＋ 5 份完全沒有 description。

### 已知缺口

- ~~**NAS hook 仍是 C 級自檢**~~ **更正（2026-08-27）：hook 是 A 級關卡，已實際生效。** 先前的判斷錯誤——本 session 它兩次真的擋下 push 並回傳 `REFUSE` 訊息：(1) `commands/` 不在 TAXONOMY 允許清單（補 R5 後才通過）；(2) 中文檔名 `開啟免費遊戲清單.bat` 因 `core.quotepath` 預設值被誤判為未宣告的 root 目錄（已於 hook 內補 `-c core.quotepath=false` 修正）。`ls -l` 也顯示 `-rwxr-xr-x`。
- **P0 bootstrap commit 夾帶他人檔案**——`4e7e40c` 含兩個另一個 session 已 staged 的 memory 檔。已推送，不做 force-push 回溯。
- **本計畫檔本身違反自己訂的 TAXONOMY R3**——TAXONOMY 規定 `plans/` 採目錄形式（`plans/<name>/<name>.md` ＋ `evidence/`），但 `plans/` 底下 8 份全是扁平 `.md`。`lint.ps1` 目前不檢查 R3，所以沒被抓出來。

### P5 的解決過程（已完成）

**阻塞點比表面嚴重。** 改 SKILL.md 依 `feedback-use-skill-manager` 必須走 `skill-manager.ps1`，但該 script 沒有 description-only 動作。進一步查證發現：`edit-skill -Description` 會呼叫 `Build-FrontMatter`，而該函式只產出 `name` + `description` 兩欄——對實際 skill 執行會**靜默刪除** `version`／`license`／`metadata.hermes.tags`／`related_skills`／`disable-model-invocation`。

也就是說，繞過規則直接用 Edit 不只是違規，**照當時的 script 用下去才是真的會毀資料**。

**解法**：`skill-manager.ps1` v3.5 新增 `-Action set-description`。不重建 frontmatter，而是在原始全文上對第一個 `---…---` 區塊做正則替換，只換 description（支援多行），其餘 key 與 body 逐位元組保留。驗收標準：`git diff` 顯示 `1 insertion(+), 1 deletion(-)`。

**範圍更正**：稽核原本標記 13 個要改，逐份細看後**只有 5 個真的需要**——其餘 6 個早已是合格 routing rule，是稽核 regex 沒涵蓋它們的寫法（`delegation-enhance` 直接列觸發語、`game-scheduler-index` 寫「開始動 game-scheduler 前先讀這份」、`start-mission` 點名 slash command、`game-sikulix-run-validate` 寫「改完任何一支 SikuliX 腳本後…」）。誤判的未動。

實際改寫 6 個（含 `game-sikulix-index`），另為 `wiki-save` 建立 YAML frontmatter（原本 routing 文字放在 markdown 粗體）。順帶移除 `permission-lifecycle/SKILL.md` 開頭的 UTF-8 BOM——BOM 在 byte 0 可能讓 frontmatter 解析失敗。

**未處理**：3 份描述超過 script 的 300 字指引（`execute-item` 432、`claude-backup` 420、`asset-set` 313）。實測在 skill 清單中完整顯示未被截斷，且修剪有損失觸發關鍵字的風險，故保留。

**Global discovery rule** 已加入 `~/.claude/CLAUDE.md`（三行指標，依計畫禁令不放 skill 清單／registry／白名單）。**注意：該檔的 git 備份 `settings/CLAUDE.md` 已與本機完全漂移，使用者裁示不處理**，因此這條規則目前只存在本機、無備份。

### P7-A 的執行結果（已完成）

**先修了一個 P3 造成的回歸**：P3 刪除 29 個 skill 的 `PURPOSE.md`／`CHECKLIST.md` 時，沒有更新那些指示 agent 去讀這些檔案的 SKILL.md，留下 **5 個 skill、21 處斷引用**（PURPOSE 10 處、CHECKLIST 11 處）。

**17 條義務的實際分佈與計畫預期不同**：沒有任何一條屬於「某個進行中／未來的具體工作」，全部是 skill 層級的規則。因此 `plans/<name>/` 的 Contract 落點在 P7-A **完全沒有用到**，TAXONOMY R3 也就不是實際前置。

三組處置（使用者裁示「改為指向 CONTRACT.md」——不刪除，改指標）：

| 組別 | 數量 | 處置 |
|---|---|---|
| 通用樣板（`Deliver only when the goal bullets are satisfied`） | 5 | 改指向 CONTRACT.md。原文所指的 goal bullets 在多個 skill 早已不存在 |
| 依賴已刪檔的 Completion 段 | 4 | **整段重寫**——外科式替換會留下斷編號與引用已刪檔的殘句 |
| 具體 skill 專屬機制 | 6 | **不動**。每次使用都適用的運作機制，非單次工作的驗收標準 |

**計畫的處置樹有缺口（記錄而非硬塞）**：三分支（屬於某次工作／通用做法／已失效）**沒有一格能放「附在可重用 skill 上的通用完成條件」**。第一組與第三組都落在框架外。

---

## 0. 背景與主要目標

現況：`TAXONOMY.md` + `TAXONOMY.rules.json` + `synology-git-backend` 已經解決「asset 放哪裡」。

**主要痛點（本次改造的唯一主因）**：
> 驗收標準寫在 SKILL 裡。SKILL 對 agent 是參考值，可選擇性採用，導致工作目標被拆散、遺漏、弱化，成果品質不良。

次要缺口：沒有一層回答「這個 SKILL 提供什麼能力、agent 什麼時候該用它」。

**主軸是 Contract，不是 Registry。** Registry / Ingest / Index / Discovery 都只是讓 Contract 架構能長期運作的配套——執行時若發現精力都花在 bucket、vocabulary、index 上，方向已經偏了。

因此本次做兩件事，**第一件優先**：

1. 把「這次必須完成什麼」從 SKILL 移出，改由 Contract 承擔，並讓它成為必須交出 evidence 的義務。
2. 補一層 semantic registry，讓 SKILL 可依「能力」被發現。

### 五個 boundary（全程不得互相侵犯）

| 層 | 回答什麼 | 現況 |
|---|---|---|
| CONTRACT — 專案層（`02-project/<proj>/CONTRACT.md`） | 這個專案什麼叫做完成（標準） | **P0 立刻定案** |
| CONTRACT — 執行層（`07-plans/<name>.md` 區塊） | **這次一定要完成什麼**（義務，附 evidence） | **P0 立刻定案** |
| TAXONOMY | asset 放哪裡 | 已有，微調 |
| REGISTRY | 這個 SKILL 提供什麼能力 | 本次建立 |
| SKILL frontmatter | agent 何時該載入它 | 本次補齊 |
| WIKI (`00-SNQ-wiki-Rumi/`) | 我們過去學到什麼 | 已有，不動 |

---

## 1. 硬性邊界（防止範圍擴大）

執行過程中若出現以下任何一項，**停下來問人，不要自行實作**：

- 新增 top-level 目錄（`00-`～`08-` 以外）
- registry schema 增加第 9 個欄位
- capability 白名單以外的字被寫進 `capabilities:`
- 出現第二個關係欄位（只准 `related`，不准 `depends_on`）
- bucket 出現第二層巢狀，或 bucket 數量超過 12
- 為 Contract 另建新的 hook / ECC / gate 基礎建設。I-1 五條規則應掛在**環境既有的**交付關卡上（本 repo 是 `synology-git-backend`，別的環境是 pre-commit 或 CI），不新造一套。
  ※ 這不禁止個別 outcome 的 verification 用 script。單一 outcome 寫「執行 `verify.ps1` 回傳 0」完全合理——verification 人工或程式都行，唯一要求是能產生足以支持判定的 evidence。
- **把 Contract 的規則本身寫進任何 SKILL**（規則進 `CONTRACT.md`，操作進 `04-commands/`）
- **root 級規範檔超過兩份**（只准 `TAXONOMY` 與 `CONTRACT`）。要開第三份，先說明它擋掉什麼
- 任何 graph database、governance framework、審核流程、owner/version 欄位
- 一次 phase 內同時修改「語意（registry）」與「檔案位置（filesystem）」

原則一句：**這一版只做 contract / intake / classify / index / discover 五件事，其餘一律不做。**

---

## 2. Phase 總覽

```
P0 Contract + Freeze  ← 立刻止血，不依賴任何前置
→ P1 Inventory  → P2 Registry  → P3 Ingest
→ P4 Index      → P5 Discovery → P6 Bucket 收斂
→ P7 既有義務搬遷 + execute-* 重新定位
```

### 優先級分三層（比重必須反映主軸）

| 層 | Phase | 說明 |
|---|---|---|
| **必做** | P0 → P1 → P3 → P7 | Contract 主線。解決「驗收標準被當參考值」的痛點 |
| **條件** | P2 / P4 / P5 | Registry 線。**由 P1 的 skill 數量決定做不做**（見 P1 決策點） |
| **可延** | P6 | 只解決「人找起來不順」，不解決「工作漏掉」。可無限期延後 |

若 P0 + P1 + P3 + P7 完成後痛點已解，**停在那裡是正確的**，不必為了完成度而做 Registry。

P0 一完成，**所有新工作立即走 Contract 規則**，不必等後續 phase。
後段順序不得調換，特別是 **P6 必須在 P4 之後**。

P1、P3、P6 結束需人工確認才進下一步。

---

## P0 — Contract 定案 + Freeze

本 phase 是止血點，優先度最高，不依賴 inventory。

### Contract Doctrine（寫在 `CONTRACT.md` 最前面）

```text
1. Contract 定義本次工作的義務；SKILL 不定義義務。
2. 每一項義務必須能被判定為 GREEN / RED。
3. Audit 的義務是窮盡發現問題，不是消滅問題。
   findings 本身就是交付物——即使一項都不修，工作仍可能 100% 完成。
4. 每個 finding 必須被記錄，並有明示 disposition：fix / accept / defer。
5. 問題是否被發現，與問題是否被修正，是兩個獨立判定。
6. 「我檢查過了」不是覆蓋率的證據。scope 必須能算出總量，
   evidence 必須回報實際檢查數，兩者對不上即 RED。
7. Contract 區塊執行前寫定後不得修改——outcome 不得移除、scope 不得縮小、
   verification 不得放寬。確有必要修改時走 `contract-amend:` commit，留下痕跡。
8. scope 內的 finding 是既有 outcome 的 evidence，**永遠不新增 outcome**。
   只有超出 scope 的發現才需決定：擴大 Contract，或記為 out-of-scope。
```

第 3、4、5、6 條是本次架構與一般 task checklist 的根本差異，來自一句原則：

> **問題發現是強制義務；問題修正由 disposition 決定。**

它直接堵住舊架構的漏洞：SKILL 裡有 20 個品質要求 → agent 做了 15 個 → 剩下 5 個沒被指出 → 宣稱完成。

### 責任分配（先定死，否則會繞回原點）

| 東西 | 放哪 | 理由 |
|---|---|---|
| Contract 格式與規則 | `CONTRACT.md` + `CONTRACT.rules.json`（root 級） | 與 `TAXONOMY.md` 同構。規則放進 SKILL 就變成參考值，等於白做 |
| 強制力 | 五條結構檢查（見 I）掛在交付路徑；掛載點依環境 | 規則可攜，不綁特定工具 |
| 操作能力 | `04-commands/contract-init`、`04-commands/contract-check` | 使用者主動觸發，不是 agent 自行決定要不要參考 |
| 需不需要 Contract 的判斷 | `CONTRACT.md` 的一條門檻 | 不做成資產 |

### A. 建立 `CONTRACT.md` + `CONTRACT.rules.json`（root 級）

內容涵蓋 Doctrine 與 B–I 各節。

兩者關係不是字面同步（自然語言與 schema 不可能 1:1）：**`CONTRACT.md` 是規範本體，`CONTRACT.rules.json` 是其中「可機器判定規則」的投影**，供 lint 與 backend 使用。md 有而 json 沒有是正常的（例如 doctrine 敘述）；**json 有而 md 沒有則是錯誤**。

### B. 兩層 Contract

```
02-project/<proj>/CONTRACT.md          專案標準 —— 這個專案什麼叫做完成
        │  實例化（複製，不是引用）
        ▼
07-plans/<name>.md 的 Contract 區塊    本次執行的義務 —— 唯一附 evidence 的地方
```

三條規則：

1. **專案層是標準，不是義務**。不附 evidence、不宣告完成、不能單獨結案。
2. **每次執行必須開一個 `07-plans/<name>/`**，把繼承來的 outcome **複製成本次的 O1..On**。**禁止寫「見專案 Contract」帶過** —— 少了這條就退化成參考值，等同 SKILL 的病。
3. **evidence 只跟著執行實例走**，一律在 `07-plans/<name>/evidence/`。專案層不放 evidence，否則第二次執行會覆蓋第一次。

補充：一個 `02-project/` 目錄 = 一個專案（可多次執行）；一個 `07-plans/` 檔案 = 一次執行。若某專案實際上只會執行一次，**不需要**專案層 CONTRACT.md，直接走 `07-plans/`。不要為了對稱補檔案。

### C. Contract 區塊格式（不新增任何目錄）

`07-plans/<name>.md` 內固定含一段：

**路徑統一**（沿用既有慣例的目錄形式，不再使用扁平 `07-plans/<name>.md`）：

```
07-plans/<name>/
├── <name>.md          ← Contract + Evidence 兩段
└── evidence/          ← 附件
```

**一個 execution directory = 一次執行。**

該檔內含**兩段**。分開的理由：Contract 是執行前的規格，Evidence 是執行後的結果——混在一起就無法回答「這條是當初寫的，還是做到一半補的」。

```markdown
## Contract        ← 執行前寫定，之後不得修改
objective: <一句話，這次工作要達成什麼>
inherits: 02-project/<proj>/CONTRACT.md    # 無專案層則省略
targets:                                   # 本次執行預期會寫入的路徑，可用萬用字元
  - src/**
  - docs/spec.md
outcomes:
  - id: O1
    kind: audit                  # fix | audit
    statement: <必須被窮盡檢查的範圍>
    scope: <檢查範圍與總量，audit 型必填>
    verification: <可判定的檢查>
  - id: O2
    kind: fix
    audit_ref: O1                # fix 專用，必填，指向對應的 audit outcome
    covers: all-fix-disposition  # fix 專用，必填：finding id 清單，或 all-fix-disposition
    statement: <必須成立的事實>
    verification: <可判定的檢查>
completion: all outcomes GREEN

## Evidence        ← 執行中／後才填
- outcome: O1
  checked: <實際檢查數，須與 scope 總量對帳>
  enumeration: <枚舉產物：檔案、指令輸出或人工清單>
  findings:
    - id: F1
      location: <位置>
      issue: <問題>
      disposition: fix | accept | defer     # 必填
- outcome: O2
  evidence: <證明>
```

**`targets` 的用途**：它是「這次工作會動到哪裡」的事前宣告，讓 I-1 規則 1(b) 有可計算的檔案集合——沒有它，gate 拿到的只是一份無邊界的 git diff，無從判斷哪些檔案屬於本次工作。

正常流程（判定只看本次交付範圍內的 commit）：

```
C1  contract:   07-plans/foo/foo.md（Contract 段）   ← 範圍內最早觸及 targets 的 commit
C2  implementation:  src/a.ps1, src/b.ps1            ← 晚於 C1，通過
C3  evidence:   07-plans/foo/foo.md（Evidence 段）   ← 晚於 C1，通過
```

`src/a.ps1` 若在半年前就已存在，不影響判定——比的是本次交付範圍內的變更，不是檔案的全部歷史。

**順手改到 targets 以外的檔案**：規則 6 會拒絕。補救成本很低——走一個 `contract-amend:` commit 把它加進 targets 即可。這條不是要卡住工作，是把「順手改了別的」從隱形變成明示。

**探索性工作事前寫不出 `targets` 時**：就留空，此時**規則 1(b) 不生效，只剩 (a)**，強制力降級。這要如實標註，不要假裝有覆蓋。事後新增 target 走 `contract-amend:`。

**Contract 區塊寫定後不再變動**，因此「有沒有被偷改」用 git diff 即可查核，不需要額外的狀態機。確有必要修改時，走獨立 commit 並以 `contract-amend:` 為訊息前綴（沿用既有的 `taxonomy:` 慣例）。

### C-2. 兩種 outcome（`kind`）

| kind | 完成條件 | 例 |
|---|---|---|
| `fix` | 某個狀態必須成立 | 所有空白儲存格皆為黃底 |
| `audit` | **檢查已窮盡執行，且問題全數列出** | 已逐格檢查空白儲存格的底色標示 |

**`audit` 型的 findings 非空，不等於 RED。** 問題被列出來就是 GREEN；**問題被漏掉才是 RED**。

這條是本次設計的重點之一。若所有 outcome 都只有 `fix` 一種，「發現問題」等於「這條沒 GREEN」，執行者會為了全綠而傾向少報問題——對 QA 而言這是比沒有 Contract 更糟的失敗模式。

其餘規則：

- **Audit-first**：對既有成果做品質判定的工作，**`fix` outcome 前面必須有對應的 `audit` outcome**。
  只寫 fix 的話，agent 直接改到「看起來都對了」就 GREEN，**原本有哪些問題完全沒被揭露**——對「發現本身就是交付物」的 QA 而言等於白做。
  修完要確認就再開一條 audit，不需要第三種 kind。
- `fix` 與 `audit` **必須是獨立 outcome**，合併就回到反向誘因。
- **`fix` 必填 `audit_ref`**，指向對應的 audit outcome。少了它，`O1 audit Excel` ＋ `O2 fix README` 形式上也是「audit 在前」，lint 無從判斷是否同一 scope。`audit_ref` 只允許出現在 `fix`。
- **`fix` 必須宣告涵蓋範圍**（`covers:`）：列出負責的 finding id，或寫 `all-fix-disposition`（表示涵蓋 audit_ref 中所有 `disposition: fix` 的 finding）。
  少了這條，`O1` 發現 37 個問題、`O2` 只修 2 個，`O2` 依然 GREEN。
  **完成規則**：所有 `disposition: fix` 的 finding 必須被某個 fix outcome 涵蓋，否則 RED。
- **`defer` 允許整體 GREEN**（它是明示的延後決定，不是遺漏）；但 defer 的 finding 必須在 Evidence 中保留，不得刪除。`accept` 同理——差別在 `accept` 不再是待辦，`defer` 仍是。
- `audit` 型 **`scope` 必填**。沒有範圍就無法判定「窮盡」，audit 會退化成「看過了」。
- **GREEN 判定綁在 scope，不綁在 findings。** verification 必須描述「scope 如何被完整走過」。

- **覆蓋率必須可對帳**（本架構最容易被繞過的一點）：

  | | 寫法 |
  |---|---|
  | 不合格 | 「已逐格檢查，發現 F12、F19 有問題」← 這是宣稱，不是 evidence |
  | 合格 | `scope: A1:F500`（3000 格）／ evidence: `checked: 3000, findings: 2` |

  **scope 要能算出總量，evidence 要回報實際檢查數，兩者對不上即 RED。**
  你無法驗證執行者的努力，但可以驗證產物。

- **`scope` 必須可重現展開**：寫到「兩個人各自展開會得到同一份清單」的程度。做不到就不合格——`scope: 所有相關的 skill` 仍然只是一句話，無從對帳。

  | | 例 |
  |---|---|
  | 不合格 | 「所有相關 skill」「03-skills 底下的 markdown」「主要的 test case」 |
  | 合格（檔案） | `03-skills/**/SKILL.md`，共 47 份 |
  | 合格（儲存格） | `Sheet1!A1:F500` 全部空白儲存格，共 312 格 |
  | 合格（項目） | spec v2.3 第 4 章列舉的 37 條需求 |

  重點是**可重現的展開規則 ＋ 總量**，不是特定的 YAML 結構。

- **`enumeration` 必填**：`checked: 312` 本身也只是一句宣稱，不能當成唯一證據。要求兩件事：
  1. **產物是逐項清單本身**（可逐條數），不是「已完成檢查」這種敘述
  2. **寫明清單怎麼產生的**——指令、篩選條件，或人工展開方式

  合格例：`enumeration: evidence/files.txt（由 git ls-files '03-skills/**/SKILL.md' 產生，47 行）`、`enumeration: evidence/blank-cells.md（篩選條件：ISBLANK，逐列展開 1-500 × A-F，312 項）`。

  不要求自動化——人工列舉完全可以，要求的是**清單存在且可數**。

- **無法窮盡時必須明示抽樣**：寫 `method: sample`，記樣本數與抽樣方式。
  **不得用「逐格檢查」的措辭掩蓋抽樣。** 抽樣本身沒問題，隱瞞抽樣才有問題。
- `disposition` 必填，三個值語意寫死：

  | 值 | 語意 |
  |---|---|
  | `fix` | 需要修正 |
  | `accept` | **決策者明確接受目前狀態，不修**——不是「看到了但懶得修」 |
  | `defer` | 已知問題，延後處理 |

  用意是讓「不修」成為**明示的決定**，而不是靜靜消失——這是稽核紀錄的價值所在。

### D. 門檻（防止全寫或全不寫）

> 需要 Contract 的工作 = **存在一項以上需要窮盡檢查、問題列舉或品質判定的義務**。
> 結果直接可見、無須判定的工作（改個 typo、查個 URL）不寫 Contract。

判準看**義務性質，不看步驟數量**。一份 4000 列 Excel 全檢在流程上只有一步，但明顯需要 Contract。

### E. 三條完成規則（書面 + lint；enforcement 見 I）

1. **開工前**：plan 必須有 Contract 區塊，每條 outcome 附 verification。缺 verification 的 outcome 不算數。
2. **verification 必須可判定**——判定準則明確 ＋ 範圍明確，執行者不需要再自行詮釋。

   **不要求自動化。人工目視完全算數**，QA 的細微品質要求（例如儲存格底色標示）本來就多半是人工判定。

   | | 例 |
   |---|---|
   | 不合格（需詮釋） | 「品質良好」「確認標示正確」「符合規範」 |
   | 合格（不需詮釋） | 「範圍 `A2:F200`，逐格檢查空白儲存格是否為黃底，不符者全數列入 findings」 |

   這條是本次改造成敗的關鍵——把不可判定的標準從 SKILL 搬到 Contract，並不會變好。
3. **宣稱完成前**必須逐條列出 `outcome → verification → evidence`。任一條缺 evidence，不得宣稱完成。

### F. 兩條 boundary 規則

> 同一份 plan 裡，Contract 區塊以外的都是「怎麼做」；Contract 區塊是「做到什麼才算完成」。
>
> **SKILL 不得寫入任何 outcome、驗收標準、完成條件。** SKILL 只描述能力與做法。

### G. 兩個 command（`04-commands/`，扁平 `<name>.md` 即可）

| command | 做什麼 |
|---|---|
| `contract-init` | 讀 `02-project/<proj>/CONTRACT.md`，實例化出本次 plan 的 Contract 區塊。實例化時**逐條檢查 verification 是否可機器判定**，不可判定者當場改寫 |
| `contract-check` | 完成前逐條列出 `outcome → verification → evidence`，任一條缺就回報未完成。`audit` 型另需確認 checked 與 scope 對帳、`enumeration` 存在、findings 每條有 disposition；`fix` 型確認 `audit_ref` 有效。與 I 的 backend 規則同一套判準，先在本地擋一次 |

兩者都是單一動作、明確入口，定位同 `/wiki-save`。**不做成 SKILL。**

### H. 一行 global rule

與 P5 的 discovery rule 放在一起：

```text
Non-trivial work requires a committed Contract block in 07-plans/<name>/ BEFORE any execution write.
```

### I. Enforcement point

分成兩層：**檢查規則可攜、掛載點依環境**。規則寫在 `CONTRACT.rules.json`，任何掛載點都消費同一份，不綁定特定工具。

#### I-1. 五條檢查規則（機器可判定，環境無關）

| # | 規則 | 擋掉什麼 |
|---|---|---|
| 1 | **判定範圍 = 本次交付所含的 commit**（branch 相對主線的差集，或上次交付至今）。在此範圍內，`## Contract` 的 commit 必須早於 (a) `## Evidence` 的 commit，**且 (b) 任何觸及 `targets` 的 commit**。`07-plans/<name>/` 本身不計入 (b) | 事後補 Contract。只驗 (a) 的話，agent 可以「做完 → 補 Contract → 補 Evidence」照樣通過；加上 (b)，工作產物的 commit 會早於 Contract 而被抓到。**範圍以外的歷史變更不計入**——否則既有檔案永遠不能當 target |
| 2 | 任一 outcome 缺 evidence、任一 finding 缺 disposition | 靜靜略過項目 |
| 3 | `audit` 型的 `checked` 與 scope 總量不符，或缺 `enumeration` | 宣稱窮盡但無枚舉產物 |
| 4 | `fix` 型缺 `audit_ref`，或所指 audit 不存在／不在其前 | 跳過揭露直接修 |
| 5 | Contract 區塊在 Evidence 出現後被修改，且 commit 前綴非 `contract-amend:` | 執行中偷改 scope |
| 6 | 交付範圍內實際變更的檔案若不屬於 `targets`（`07-plans/<name>/` 除外），除非已透過 `contract-amend:` 補進 targets，否則 REFUSE | `targets` 淪為「我自己挑要被檢查的部分」。對應 doctrine 第 8 條：超出 scope 的變更必須明示處理，不能靜靜混進交付 |

五條全是**結構檢查**，不理解工作內容，因此可用任何能讀 git 與 YAML 的工具實作。

#### I-2. 掛載點：掛在交付路徑，不掛在起始路徑

先前各種嘗試都在攔「開始工作」，而開始工作的入口列不完；**交付的入口是有限的**。因此檢查一律掛在交付動作（publish / commit / PR）上。

依環境可用的掛載點，強制力由強到弱：

| 等級 | 掛載點 | 強制力 |
|---|---|---|
| **A. Gate** | 寫入層 fail-closed 攔截（本 repo 為 `synology-git-backend`；其他環境可用 pre-commit hook 或 CI required check） | 不合規無法交付 |
| **B. Advisory** | CI 非阻擋性檢查、PR 留言 | 不合規會被看見，但仍可交付 |
| **C. Self-check** | 僅 `contract-check` 手動執行 | 只在執行者主動跑時才發現 |

**本 repo 採 A 級**：`synology-git-backend` 每次 write 都重拉 rules.json 並 REFUSE 不合規路徑——Sonnet 反覆想建 `08-archived/` 就是被它擋下的，那是目前唯一被證實攔得住的地方。**其他環境沒有這個 backend 時，改掛 pre-commit hook 或 CI，規則本身不變。**

**降級時的最低保證**：即使只有 C 級，`contract-check` 的輸出**必須成為交付物的一部分**（寫進 `evidence/`）。否則沒跑過與跑了但沒過，在交付物上無法區分。

#### I-2b. REFUSE 訊息必須可操作

**這是 agent 在整個流程中唯一真的會讀到的文字。** 它多半不會讀 `CONTRACT.md`——強制力本來就不該依賴閱讀，而是靠 gate 擋、靠 `contract-init` 的模板欄位帶著走。因此 REFUSE 的訊息品質直接決定這套能不能運作。

每則 REFUSE 必須包含三件事：

```
REFUSE: I-1 規則 3（audit 覆蓋率）
  問題：outcome O1 宣告 scope 共 312 項，evidence 只有 checked: 40，且缺 enumeration
  修法：補完剩餘 272 項的檢查，或改寫 O1 為抽樣（method: sample + 樣本數），
        並在 evidence 附上逐項清單與其產生方式
```

1. **違反哪一條**（規則編號，可回查）
2. **具體缺什麼**（哪個 outcome、哪個欄位、差多少）
3. **怎麼補**（含合法的替代路徑，例如改抽樣、走 `contract-amend:`）

少了第 3 點，agent 會亂猜——最糟的情況是它把 Contract 刪掉重寫來繞過檢查。

#### I-3. 這套做得到與做不到的事（要分清楚）

- **做得到**：讓漏掉的工作**無法通過交付**（A 級），或至少在交付物上留下痕跡（B/C 級），且可回溯。規則 1(b) 讓「先做完再補 Contract」也一併被抓到。
- **做不到之一**：讓 agent 不可能跳過。沒有任何 gate 能知道它是否真的檢查了 3000 格。
- **做不到之二**：在**執行開始前**攔截。gate 看到的只是一次 file write，無法區分「改 typo」與「大工作的第一步」——要它判斷 triviality，等於要它理解工作內容。因此 admission 靠規則 1(b) 在交付時回溯驗證時間軸，而非在起始時攔截。
- **做不到之三**：`targets` 留空時（探索性工作），規則 1(b) 與 6 皆不生效。這是已知的降級模式，不是隱藏漏洞。有宣告 targets 時，規則 6 會擋下未宣告的變更，`targets` 不再是「自選檢查範圍」。

覆蓋率對帳的作用不是「攔」，是把**無法驗證的行為問題轉成可驗證的產物問題**——要交出 `checked: 3000` 加 `enumeration`，就必須真的產生枚舉。造假是另一個層次的問題，制度不處理。

最終判斷者仍是人。制度的價值是把「漏掉」從隱形變成顯形。

### J. Freeze

1. 建立 `03-skills/_inbox/`（含 `.gitkeep`）。
2. 修改 `TAXONOMY.rules.json`，新增一條 pattern 一次放行 `03-skills/_*/`（同時涵蓋 `_inbox/` 與後續 `_registry/`）。
3. `_inbox/` 底下**不套用** SKILL.md 格式檢查——收到什麼都收。
4. 修改 `TAXONOMY.md`：新資產一律先進 `_inbox/`；加入上述 C 的兩條 boundary 規則。
5. 停止新增「以一次性工作目標命名」的 SKILL。
6. **P0 自身豁免（限定範圍）**：P0 是 Contract 的 bootstrap phase，不需要自己的 Contract（否則遞迴）。
   **豁免僅適用於 P0 的 bootstrap commit**，不適用於「P0 期間碰過的檔案」。P0 完成 commit 之後，任何 non-trivial 執行都不得再援引此豁免。
7. **過渡規則（P0 完成即生效）**：**既有 SKILL 內的 outcome / 驗收標準即刻失去規則效力**，即使 P3 還沒把它抽出來、P7 還沒搬走。P0 到 P7 之間的新工作，義務一律由該次 Contract 明確承擔；舊 SKILL 裡的完成條件只能當背景參考，不得作為驗收依據。
   少了這條，P0 到 P7 是一段灰色期，「SKILL 不再定義義務」只是宣言。
8. **在 `CLAUDE.md` 加兩行指標**（放指標，不搬內容）：

```text
Asset placement: see TAXONOMY.md before creating any file.
Completion criteria: see CONTRACT.md before starting non-trivial work.
```

理由：`TAXONOMY.md` 目前不會被 agent 自動載入——Claude Code 預設只讀 `CLAUDE.md` 與 skill frontmatter。所以現況是「機器那半有效（backend 拉 rules.json），人讀那半靠運氣」。first-upload 反覆創新目錄，有一半原因是它根本沒看到那份清單。

**驗收**
- write 格式不合規的檔案到 `03-skills/_inbox/foo/whatever.md`，backend 放行；write 到 `03-skills/foo/` 仍受既有規則管制。
- 刻意在同一個 commit 內同時寫入 Contract 與 Evidence，確認交付被拒（I-1 規則 1）。
- 刻意送出缺 `enumeration` 的 audit evidence，確認交付被拒（I-1 規則 3）。
- **正常流程必須通過**：先 commit Contract（含 `targets`）、再 commit 工作產物、最後 commit Evidence——確認交付被接受。這條是回歸測試，防止規則 1 把正常工作也擋掉。
- **既有檔案可當 target**：拿一個半年前就存在的檔案當 target，走正常流程，確認交付被接受（驗證判定範圍限定在本次交付，而非檔案全部歷史）。
- 刻意修改一個未宣告在 `targets` 的檔案，確認交付被拒（I-1 規則 6），再走 `contract-amend:` 補進 targets 後確認通過。
- 取一份進行中的工作，跑 `contract-init` 產出 Contract 區塊，再跑 `contract-check`，確認三條 enforcement 規則可執行。
- 確認 `CONTRACT.md` 與 `CONTRACT.rules.json` 內容一致。

**commit**：`contract: define two-tier contract and completion rules` / `commands: add contract-init and contract-check` / `taxonomy: add _inbox and _registry admission pattern`

---

## P1 — Inventory（不改任何原檔）

**做什麼**
掃描 `03-skills/**/SKILL.md`，產出 `03-skills/_registry/inventory.md`。每筆一列：

```
| id | 現有路徑 | 現有 bucket | 一句話這是什麼 | 初判 | 含驗收標準 |
```

- `初判` 四選一：`capability` / `workflow` / `wiki` / `contract`
- **`含驗收標準`**：`Y` / `N`。凡是 SKILL 內出現「必須通過」「所有項目要 GREEN」「完成前需確認」這類完成條件，一律標 `Y`。**這欄是本次改造的主要抓取目標**，不是附註。

**限制**
- 唯讀。除了新增 `inventory.md`，不得修改、移動、刪除任何既有檔案。
- 不做任何分類建議以外的重寫。

**停止點**：產出後停下等人確認。`含驗收標準 = Y` 的清單會直接決定 P7 的工作量。

### 決策點：Registry 線要不要做

**現在不決定，由 inventory 的實際數量決定。**

| skill 數量 | 決定 |
|---|---|
| 少於約 30 個 | **跳過 P2 / P4 / P5**。一份手寫 `03-skills/_registry/INDEX.md`（按 domain 與 capability 分組）＋ P0 的 `_inbox/` ＋ P3 的分類報告已經夠用。手寫索引在這個量級不會腐爛 |
| 超過約 30 個，或持續有人投稿 | 做 P2 / P4 / P5。手工索引在這個量級開始漂移，需要 registry 當 source of truth 並生成索引 |

在還不知道規模時就把整套 registry 設計完，是典型的過度設計。這個決策點的存在就是為了擋住它。

**commit**：`registry: skill inventory (read-only survey)`

---

## P2 — Registry Schema 與 Capability 白名單

建立 `03-skills/_registry/`：

```
_registry/
├── inventory.md          （P1 產出）
├── registry.yaml         （source of truth，每個 skill 一張卡）
├── capabilities.yaml     （受控白名單）
├── scripts/
└── generated/            （P4 產出，禁止手改）
```

### registry.yaml — 每張卡固定八個欄位，不多不少

```yaml
- id: execute-item
  mode: capability                # capability | workflow，只有兩種
  description: >                  # source of truth；SKILL.md frontmatter 由此同步
    Use when work must be executed as independently verifiable
    items driven from RED to GREEN with evidence.
  capabilities: [execution, verification]    # 必須來自白名單
  domains: [software-engineering]            # 對應 bucket；可多值
  triggers: [executable item, RED GREEN, verification loop]
  related: [execute-item-design, execute-item-verify]
  status: candidate               # candidate | active | deprecated
```

不得新增 `owner` / `version` / `created_at` / `source` / `confidence` / `depends_on`。

**Registry boundary**：registry 只回答「這個 Skill 是什麼、什麼時候找它」，**不得包含任何工作義務、驗收標準、完成條件或品質要求**。否則義務會從 SKILL 漏到 registry，又變成三個真相來源。

```
SKILL     = HOW / CAPABILITY
REGISTRY  = FIND ME
CONTRACT  = MUST BE TRUE
WIKI      = WHAT WE LEARNED
```

### capabilities.yaml — 是白名單，不是字典

純 flat list，不附 description：

```yaml
- execution
- verification
- planning
- testing
- knowledge-management
- browser-automation
```

規則：**不在清單內的字不能出現在任何卡片。要新增就加一行並 commit。** 沒有審核流程、沒有 deprecation policy。**初始清單由 P1 的 inventory 歸納產生，不是事前設計**，上限 15 個；超過表示切太細，回頭合併。

**驗收**：寫 lint script（`_registry/scripts/lint.ps1` 或同等），檢查
(a) 每張卡八個欄位齊全且無多餘欄位
(b) `mode` / `status` 值合法
(c) 所有 `capabilities` 在白名單內
(d) 所有 `related` 指向存在的 id
(e) **整個 skill 目錄內不含 outcome / 驗收標準**——掃全目錄，不只 `SKILL.md`，否則驗收標準只是搬到 `README.md`

**判準看受詞，不看語氣詞。** 禁的不是「必須／不得」這幾個字——「此工具不得用於 CSV」是方法限制，SKILL 本來就該寫。禁的是**對本次工作成果的義務**：

| | 例 |
|---|---|
| 允許（對工具／方法） | 「此工具只處理 XLSX，不得用於 CSV」「建議先掃描 workbook 再局部修改」 |
| 禁止（對工作成果） | 「本次必須檢查所有 worksheet」「所有空白儲存格都必須標黃」「完成前必須確認所有問題均已修正」 |

關鍵字掃描只當初篩，**命中後仍需逐條人工判定受詞**，避免誤傷方法限制。

因此這條的驗收分兩段：`lint` = 結構禁止檢查（可機器化）；`human review` = 受詞語意判定（不可機器化）。不要宣稱它是純 machine-enforceable。

**`USER-PROMPT` 豁免**——原始需求本來就充滿「必須…」，那是歷史紀錄的忠實內容。

(f) skill 目錄內不存在 `PURPOSE.md`、`CHECKLIST.md`、`CHANGELOG.md`（見 §3）
(g) `registry.yaml` 的 `description` 不含義務語氣（同 (e) 判準）

**commit**：`registry: schema and controlled capability vocabulary`

---

## P3 — Ingest（逐個舊 SKILL，先產報告不改檔）

對 inventory 每一筆，產出報告到 `_registry/reports/<id>.md`，格式固定六行：

```markdown
# <name>
判定: SKILL(capability) | SKILL(workflow) | WIKI | CONTRACT
capabilities: [...]
triggers: [...]
抽出到 wiki: <條列，或「無」>
抽出的驗收標準 / 完成條件: <逐條原文，或「無」>
建議路徑: 03-skills/<bucket>/<name>/
```

不加 `Why`、不加 `Confidence`、不加額外欄位。

**Review heuristic**（人工判斷用的提示，不是正式分類規則——正式判準是 P2 lint 的「受詞」標準）：對 SKILL 裡的每一句話問

> 這句話如果 agent 選擇不採用，會不會出事？

會 → 它不屬於 SKILL（是 Contract 或 root 級規則）。
不會 → 才留在 SKILL。

第五行「抽出的驗收標準」要**保留原文**，不要改寫成摘要——P7 要把它搬進 Contract，改寫會失真。

**最重要的一條**：本階段**只產報告，不寫任何 SKILL.md、不搬檔、不刪東西**。理由：讓模型自己判斷 → 自己拆 → 自己改寫，最常見的結果是把真正的規則當成 knowledge 丟掉。

### 兩個 command（`04-commands/`）

**不做成 SKILL**——理由同 Contract 那組：SKILL 是參考值，agent 可以不載入。

| command | 做什麼 |
|---|---|
| `skill-ingest <來源>` | 讀來源 → 產分類報告到 `_registry/reports/<name>.md`。**它沒有寫入 skill 的能力** |
| `skill-promote <name>` | 讀報告 ＋ 你標注的處置 → 依下表落地。未標處置則拒絕執行 |

分成兩個的用意同 `contract-init` / `contract-check`：把「不要讓 agent 自己拆、自己改寫」變成**結構上做不到**，而不是文件上要求不要。

兩者都吃來源參數，因此同一套邏輯涵蓋兩種情境：P3 的舊 skill 遷移（來源 `03-skills/**`），以及日後同事投稿的日常處理（來源 `03-skills/_inbox/`）。

### 處置與落點

每份報告五選一，沒有第六種：

| 處置 | 落到哪 |
|---|---|
| `ACCEPT` | `03-skills/<bucket>/<name>/`，registry `status: active` |
| `MERGE` | 併入既有 skill 的 `SKILL.md`，不新增卡片 |
| `SPLIT` | 拆成多個，各自產卡片 |
| `TO-WIKI` | 走 `/wiki-save` 進 `00-SNQ-wiki-Rumi/inbox/`，不進 registry |
| `REJECT` | 不落地 |

不論哪一種，**原始檔案移進 `03-skills/_inbox/_done/<name>/`**——不留在待處理區（避免重複 ingest），也不直接刪除（保留原文可回查）。

**同時處理廢除檔案**（見 §3）：
- `PURPOSE.md` → 能力邊界併入 registry `description`；設計理由併入 `README.md`；刪除原檔
- `CHECKLIST.md` → 條目逐一判定：完成條件 → `extracted-obligations.md`；操作步驟 → `SKILL.md`；刪除原檔
- skill 層 `CHANGELOG.md` → 直接刪除，歷史由 git log 承擔

**抽出的驗收標準** → 不論處置為何，一律集中收進 `_registry/extracted-obligations.md`，P7 處理。

**停止點**：全部報告產完後停下，等人逐筆處置。

**commit**：分批。`registry: ingest report for <batch>` / `registry: promote <ids>`

---

## P4 — Index Build

寫 build script（`_registry/scripts/build.ps1`），從 `registry.yaml` 產出：

```
generated/capability-index.json   capability → [skill id...]   ← agent 查詢用
generated/INDEX.md                按 domain 與 capability 分組  ← 人工瀏覽用
```

**刻意不產 `skill-index.json`**——它只是 `registry.yaml` 換個格式，沒有第三個消費者。

`capability-index.json` 是 agent 實際查的東西：

```json
{
  "verification": ["execute-item", "execute-item-verify", "testing"],
  "execution": ["execute-item", "execute-division"],
  "knowledge-management": ["wiki-save"]
}
```

`INDEX.md` 是給人的第二條導航路徑——目錄按 domain 排，索引可同時按 capability 排，兩者互補。這兩條就夠，不再另加手寫導覽檔。

**規則**
- `generated/` 一律禁止手改；build script 每次全量覆寫。
- `generated/README.md` 寫明這一點（一句話）。
- 與現有 `TAXONOMY.md` / `TAXONOMY.rules.json` 的人讀/機器讀關係一致。

**commit**：`registry: index build script and generated artifacts`

---

## P5 — Agent Discovery

1. **改寫每個 active skill 的 frontmatter `description`**，當 routing rule 寫，不是摘要。直接由 `registry.yaml` 的 `description` 同步。

   - 不好：`TDD execution workflow.`
   - 好：`Use when work must be executed as independently verifiable items and each item must be driven from RED to GREEN with evidence.`

2. **加一條 global discovery rule** 到最上層（CLAUDE.md 或同等），三行：

```text
Before non-trivial work:
1. Prefer an existing Skill over inventing a procedure.
2. If applicability is uncertain, consult 03-skills/_registry/generated/capability-index.json.
3. Load only the relevant Skill(s) before proceeding.
```

**明確禁止**：不要把 skill 清單、registry.yaml 或 capability 白名單塞進 system prompt。registry 是查詢對象，不是每次載入的內容。

**commit**：`discovery: frontmatter routing descriptions and global rule`

---

## P6 — Bucket 維度收斂（不是扁平化）｜**可無限期延後**

這個 phase 解決的是「人找起來不順」，不是「工作漏掉」。若時間有限，跳過它不會損害 Contract 主線。

**保留分層。** 目錄分層對人工 review 有真實價值；扁平化會讓清單越來越難找。

在 registry 建立之後，分類權威已移到 metadata，filesystem 不再承擔語意，因此目錄可以純粹為人服務。

### 規則

```
03-skills/<bucket>/<name>/SKILL.md       ← 兩級結構維持不變
```

- **bucket 收斂成單一維度：domain（產品域 / 工作域）**。`synocam/` `ds/` `srm/` `issue-verify/` `test-case/` `automation/` 這類保留。
- **撤掉「性質」維度的 bucket**：`behaviors/` `tools/` `docs/` `skills-manage/`。這幾個是混維度的來源，其語意改由 registry 的 `mode` 與 `capabilities` 承擔。裡面的 SKILL 依實際工作域重新落 bucket。
- **bucket 只有一層，不准巢狀。數量上限 12**，超過要合併。
- **衝突時以 registry 為準**。放錯 bucket 不影響 agent discovery（它走 capability index），只影響人找起來順不順——代價從「分類錯誤」降為「不太好找」。
- 每個 skill 的 bucket 名稱必須出現在其 registry card 的 `domains:` 中。

### 執行

- 一次搬一批，每批對照 registry card 確認。
- 同步更新 `TAXONOMY.md` 的 `03-skills/` 章節（bucket 清單、first-upload 必查表）與 `TAXONOMY.rules.json`。
- 兩份 taxonomy 檔案必須同步——既有硬規則。

**停止點**：改 rules.json 前先確認全部 skill 已有 registry card，否則 backend 會擋掉尚未 promote 的東西。

**commit**：`taxonomy: converge skill buckets to single domain dimension`

---

## P7 — 既有義務搬遷 + execute-* 重新定位

### A. 義務搬遷（主線，優先）

取 `_registry/extracted-obligations.md`（P3 產出），逐條處置：

```
每條驗收標準 →
  ├─ 屬於某個進行中/未來工作 → 寫進該 plan 的 Contract 區塊
  ├─ 是通用做法而非完成條件   → 留在 SKILL（改寫成描述性語句，不用「必須」）
  └─ 已失效                  → 刪除，理由記 CHANGELOG
```

搬進 Contract 時，**逐條檢查 verification 是否可判定**（P0 規則 2），並標上 `kind`（`fix` / `audit`）。原本寫在 SKILL 裡的多半不可判定，這是重寫的重點，不是複製貼上。

完成後 lint 應通過：任何 SKILL.md 都不含 outcome / 完成條件。

### B. execute-* 重新定位（需另行討論）

`execute-division` / `execute-item` / `execute-item-design` / `execute-item-verify` / ECC / hooks / Plan Admission。

這幾個目前互相搶責任，是因為每一個都同時裝著能力＋流程＋義務＋知識。A 完成後再問：哪些是 capability、哪些是 workflow、哪些其實是 Contract、哪些只是 wiki knowledge。

**這部分需要重新討論後才執行，不要自行展開。**

---

## 3. SKILL 目錄內的檔案角色

驗收標準搬走之後，`README.md` 才終於可以正常寫——原本被寫成條列式，是因為它被迫兼差當檢查表，那是 outcome 沒地方放的副作用。現在 outcome 有 Contract 了，README 回到散文即可：背景、設計理由、限制、注意事項。

### 保留

| 檔案 | 角色 | 進 agent discovery？ |
|---|---|---|
| `SKILL.md` | 能力與做法 ＋ frontmatter routing rule | 是 |
| `README.md` | 給人看：背景、設計理由、限制。散文，不必條列 | 否 |
| `USER-PROMPT` | 給人看：原始需求原文，review 時對照「當初要什麼 vs 現在寫成什麼」 | 否 |
| `script/` | 附帶腳本 | — |

「否」= 不列入 discovery、**不具規則效力**。

`USER-PROMPT` 另加一條：**唯讀歷史，不具規則效力**。它是驗收標準最原始的來源，很容易被當成權威回頭引用——必須寫明白。

### 廢除

| 檔案 | 理由 | 內容去向 |
|---|---|---|
| `PURPOSE.md` | 語意上就是「這個 SKILL 要完成什麼」，正是要拆掉的容器；且與 registry `description` 重疊，形成雙真相來源 | 能力邊界 → registry `description`；設計理由 → `README.md` |
| `CHECKLIST.md` | 驗收標準的主要藏身處 | 完成條件 → Contract；操作步驟 → `SKILL.md` |
| skill 層 `CHANGELOG.md` | 沒有讀取時機、與 git log 重複。需人工維護又沒人讀的檔案會腐爛成錯的內容，錯的歷史比沒有歷史更糟 | 刪除，由 git log 承擔 |

於 P3 ingest 時順手處理，不另開工作。

### root `CHANGELOG.md`：保留，但收窄

與 skill 層不同——它記的是「為什麼廢除 `office/`、`meta/`」這類分類決策，git log 的 commit message 太零碎拼不回來，且同事投稿情境下這種理由不能只存在個人 wiki。

沒被讀的真正原因是缺明確時機，因此三條一起定：

- **只記規範變更**（`TAXONOMY` / `CONTRACT` 的規則改動及理由），不記一般變更
- **寫入時機**：改 `*.rules.json` 時強制附一條，併進既有的「擴充 taxonomy 兩步流程」
- **讀取時機**：有人問「為什麼不能放 X」時

---

## 4. 不在本次範圍內

明確排除，出現即停：

- 為 Contract 另建新的 hook / ECC / gate 基礎建設。I-1 五條規則應掛在**環境既有的**交付關卡上（本 repo 是 `synology-git-backend`，別的環境是 pre-commit 或 CI），不新造一套。
  ※ 這不禁止個別 outcome 的 verification 用 script。單一 outcome 寫「執行 `verify.ps1` 回傳 0」完全合理——verification 人工或程式都行，唯一要求是能產生足以支持判定的 evidence。
- 重寫 `asset-governance` 的 19 step / 4 CP 流程
- 改動 `00-SNQ-wiki-Rumi/` 結構或 `/wiki-save` 的四段式格式
- 改動 `01-intro` / `02-project` / `04-commands` / `05-agents` / `06-utils` / `08-archive`
- 為 registry 建 UI、搜尋服務、graph、CI pipeline
- 在 skill 數量尚未確認前就把 Registry 線做完（見 P1 決策點）
- 引入第三方 skill 管理工具
- 為 `07-plans/` 或 `02-project/` 的自由段落（「怎麼做」的部分）另立規範檔——規範「怎麼做」正是原本的病

---

## 5. 完成判準

全部 phase 結束時，以下八句必須為真：

1. **沒有任何 SKILL 目錄含 outcome、驗收標準或完成條件**；Contract 的規則本身也不在任何 SKILL 裡。（lint 做結構初篩，受詞判定需人工複核——這條不是純機器可驗。）
2. **每次執行是一個 `07-plans/<name>/` 目錄**，內含 Contract 與 Evidence 兩段；outcome 標有 `kind` 且 verification 可判定；`audit` 型有 scope、checked 對帳、`enumeration`；findings 每條有 disposition；`fix` 型有 `audit_ref` 與 `covers`，且所有 `disposition: fix` 的 finding 都被涵蓋。
3. `contract-init` / `contract-check` / `skill-ingest` / `skill-promote` 存在於 `04-commands/`；I-1 五條規則已寫入 `CONTRACT.rules.json`，並在當前環境掛上至少一個掛載點（本 repo 為 A 級）。
4. `03-skills/` 維持兩級結構，bucket 為單一 domain 維度、不超過 12 個、無巢狀。
5. 每個 skill 在 `registry.yaml` 有一張八欄位卡片。
6. `capability-index.json` 與 `INDEX.md` 可由 build script 從 registry 全量重生。
7. 同事把任意格式的東西丟進 `03-skills/_inbox/`，不會被 backend 擋，也不會直接汙染正式區。
8. 每個 skill 目錄只剩 `SKILL.md` / `README.md` / `USER-PROMPT` / `script/`；`CLAUDE.md` 有兩行指標；root 規範檔恰為兩份。

第 4、5 條在 Registry 線未做時，以決策點的手寫替代方案認定達成。
