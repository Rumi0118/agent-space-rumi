# CONTRACT — workflow-backup 完成標準規則

> **兩行指標**：
> 資產放置：開任何檔案前查 `TAXONOMY.md`。
> 完成標準：非瑣碎工作開始前查此文件。

---

## Contract Doctrine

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

---

## 兩層 Contract

```
memory/common/ 或 memory/home/ 的相關知識     ← 背景標準（不是義務）
                   ↓ 實例化（複製，不是引用）
plans/<name>/<name>.md 的 Contract 區塊        ← 本次執行的義務（唯一附 evidence 的地方）
```

三條規則：

1. **背景知識是參考，不是義務**。不附 evidence、不宣告完成、不能單獨結案。
2. **每次非瑣碎執行必須開一個 `plans/<name>/`**，把要達成的 outcome **明確寫成本次的 O1..On**。禁止只寫「見 SKILL」或「見 memory」帶過。
3. **evidence 只跟著執行實例走**，一律在 `plans/<name>/evidence/`。

---

## Contract 區塊格式

`plans/<name>/` 目錄結構：
```
plans/<name>/
├── <name>.md       ← Contract + Evidence 兩段
└── evidence/       ← 附件
```

`<name>.md` 內含**兩段**（執行前寫 Contract，執行中/後填 Evidence）：

```markdown
## Contract        ← 執行前寫定，之後不得修改
objective: <一句話，這次工作要達成什麼>
inherits: <若有對應的專案知識頁，在此標注；否則省略>
targets:                     # 本次執行預期會寫入的路徑，可用萬用字元
  - skills/**
  - plans/foo/foo.md
outcomes:
  - id: O1
    kind: audit              # fix | audit
    statement: <必須被窮盡檢查的範圍>
    scope: <檢查範圍與總量，audit 型必填>
    verification: <可判定的檢查>
  - id: O2
    kind: fix
    audit_ref: O1            # fix 型必填，指向對應的 audit outcome
    covers: all-fix-disposition
    statement: <必須成立的事實>
    verification: <可判定的檢查>
completion: all outcomes GREEN

## Evidence        ← 執行中／後才填
- outcome: O1
  checked: <實際檢查數>
  enumeration: <枚舉產物：檔案、指令輸出或人工清單>
  findings:
    - id: F1
      location: <位置>
      issue: <問題>
      disposition: fix | accept | defer
- outcome: O2
  evidence: <證明>
```

---

## 兩種 outcome（kind）

| kind | 完成條件 |
|---|---|
| `audit` | 檢查已窮盡執行，且問題全數列出（findings 非空 ≠ RED） |
| `fix` | 某個狀態必須成立 |

**Audit-first**：對既有成果做品質判定的工作，`fix` outcome 前面必須有對應的 `audit` outcome。

---

## 門檻（需要 Contract 的工作）

> 存在一項以上需要窮盡檢查、問題列舉或品質判定的義務。
> 結果直接可見、無須判定的工作（改 typo、查 URL）不寫 Contract。

---

## 三條完成規則

1. **開工前**：plan 必須有 Contract 區塊，每條 outcome 附可判定的 verification。
2. **verification 必須可判定**——判定準則明確 ＋ 範圍明確，不需要再詮釋。
3. **宣稱完成前**：逐條列出 `outcome → verification → evidence`。任一條缺 evidence，不得宣稱完成。

---

## Boundary 規則

> 同一份 plan 裡，Contract 區塊以外的都是「怎麼做」；Contract 區塊是「做到什麼才算完成」。
>
> **SKILL 不得寫入任何 outcome、驗收標準、完成條件。** SKILL 只描述能力與做法。

---

## Enforcement（I-1 五條規則）

規則寫於 `CONTRACT.rules.json`，掛在 NAS `claude-workflow-backup.git/hooks/update`（A 級 Gate）。

| # | 規則 |
|---|---|
| 1 | `## Contract` commit 必須早於 (a) `## Evidence` commit，且 (b) 任何觸及 `targets` 的 commit |
| 2 | 任一 outcome 缺 evidence、任一 finding 缺 disposition |
| 3 | `audit` 型的 `checked` 與 scope 總量不符，或缺 `enumeration` |
| 4 | `fix` 型缺 `audit_ref`，或所指 audit 不存在 |
| 5 | Contract 區塊在 Evidence 出現後被修改，且 commit 前綴非 `contract-amend:` |

---

## P0 自身豁免（限定）

P0 是 Contract 的 bootstrap phase，不需要自己的 Contract。
**豁免僅適用於 P0 的 bootstrap commit**。P0 完成後任何 non-trivial 執行不得再援引此豁免。
